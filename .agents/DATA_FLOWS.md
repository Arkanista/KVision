# KVision Data Flows & Execution Lifecycles

This document details step-by-step execution flows across KVision as of **v3.3.0+** (`feat/cli-remote-control`).

---

## 1. Live Video Streaming, Video Fit & Encrypted SDK Flow

```text
[ User assigns camera to Player tile (or restores NVR layout) ]
                           |
                           v
      +--------------------+--------------------+
      | No streamKey (default)                  | streamKey configured (BETA)
      v                                         v
[ QmlAVPlayer (qmlAvPlayer1 / 2) ]      [ HikvisionArchivePlayer::playLive() ]
      |                                         |
      v                                         v
[ QmlAVDemuxer::load() -> FFmpeg ]      [ HikvisionManager::loginShared() ]
  - RTSP open/find_stream_info          [ NET_DVR_RealPlay_V40() ]
  - Bounded queues (64 pkts / 8 video)  [ PlayM4_SetSecretKey (AES-128) ]
  - Dual-player smooth Main/Sub switch  [ DecCallBack -> YV12 -> RGB32 ]
  - Backoff reconnect on failure        [ AudioCallBack -> QAudioOutput ]
```

### Video Fit / Aspect Ratio Precedence
Resolved per viewport in `Player.qml`:
1. **Viewport override**: `ViewportsLayoutItem.videoFillMode` (set via right-click submenu or `ToolsWindow.qml`)
2. **Per-camera setting**: `camera.videoFillMode` in `recordersJson` (set in `NvrCamerasWindow.qml`, single or bulk)
3. **Global default**: `generalSettings.videoFillMode` (`"stretch"` | `"fit"` | `"fill"`)

---

## 2. Archive Search, Clock Drift, Motion Markers & Playback Flow

```text
1. Search & Metadata Phase (PlaybackWindow.qml):
   [ queryRecorderClockOffset() ] ---> Compensates NVR clock drift vs local clock
   [ searchMonthAvailability() ]  ---> Highlights calendar days with recordings
   [ searchRecordings() ]         ---> Fetches 24h recording segments (ISAPI + SDK fallback)
   [ searchMotionEvents() ]       ---> Renders motion markers on timeline & sidebar badges
   (Optional: pauseLargeGridsOnArchive pauses live viewports when active count >= threshold)

2. Playback Phase (Quick Playback or PlaybackWindow):
   [ User clicks timeline / drags playhead (or opens Quick Playback with playbackOffsetSeconds) ]
                           |
                           v
   [ HikvisionArchivePlayer::playAtTime(adjustedTime) ]
                           |
                           v
   [ hikvisionComputeSdkChannel() ] -> Handles pure NVR, hybrid DVR, and >256 channels
   [ NET_DVR_PlayBackByTime_V40() ] -> Applies hikvisionApplyStreamKey() if encrypted
   [ PlayDataCallBack -> PlayM4 -> DecCallBack (YV12->RGB32) & AudioCallBack (PCM) ]
```

---

## 3. Video Clip Export / Download Flow (`DownloadDialog.qml`)

```text
[ User selects camera & time range in DownloadDialog.qml ]
                           |
                           v
[ HikvisionDownloader::startDownload(recorderInfo, ch, start, end, savePath) ]
                           |
      +--------------------+--------------------+
      | Unencrypted (no streamKey)              | Encrypted (streamKey set)
      v                                         v
[ NET_DVR_GetFileByTime_V40() ]         [ EncryptedTranscodeSession ]
  - Saves raw chunk to temp dir           - Streams via PlayM4 with streamKey
    (default OS tmp or custom path)       - Decodes YV12 + PCM on the fly
  - Polls progress every 500ms            - Pipes directly into FFmpeg MP4 encode
  - Runs: ffmpeg -y -i raw -c copy out    - Avoids leaving decrypted raw chunks
                           |
                           v
[ Removes temp files & emits downloadFinished(success, message) ]
```

---

## 4. PTZ Control Flow

```text
[ Player tile opened / recorder configured ]
                  |
                  v
[ HikvisionISAPI::queryPtzCapability(recorderInfo, channelId) ]
  - Cached per recorder/httpPort/channelId; cleared on recordersJson change
  - States: 1=supported, 0=unsupported (hide pad), -1=unknown, -2=unprobed
                  |
                  v
[ User presses on-screen PTZ pad or arrow keys / +/- zoom ]
                  |
                  v
[ HikvisionManager::ptzMove(ip, port, user, pass, ch, cmd, stop, speed 1..7) ]
  - Enqueued onto background ptzWorkerLoop thread (never blocks GUI)
  - Fail-safe stop command emitted on release, pad close, or focus loss
```

---

## 5. NVR Health Diagnostic Loop & Multi-Process Config Sync

* **Health Loop**: `NvrStatusManager` triggers `NvrStatusWorker` every 60s (or `checkNow()`), logs in via `HikvisionManager::getSession()`, checks `NET_DVR_GetDVRWorkState_V30` (`dwDeviceStatic`, `struHardDiskStatic`), filters `mutedRecorders`, and updates UI warning badges.
* **Config Sync**: `Context::writeSetting()` flushes `QSettings::IniFormat` to disk; every running process (main + auxiliary) watches the file with `QFileSystemWatcher` and emits debounced `Context::configFileChanged()` to hot-reload layouts and settings.

---

## 6. Hardware (GPU) Decoding Probe, Slot Acquisition & Fallback Flow

```text
[ global videoDecodingMode == "auto" OR any layout videoDecodingMode == "gpu" ]
                          |
                          v
[ VideoDecoding::check() ] ---> Spawns: kvision --probe-gpu (5s timeout)
                          |
        +-----------------+-----------------+
        | Crash / Timeout | Success ("vaapi" / "cuda" / "d3d11va" / "dxva2")
        v                 v
[ Stay on CPU ]   [ QmlAVHWDevice::setProbedType() ]
                          |
                          v
[ RootWindow::resolveEffectiveHwAccel(layoutModel, isFullScreen) ]
  - Checks: !probeCrashed, layout != "cpu", (!isAuxiliary || allowGpuInAuxiliary)
  - Respects layout override ("gpu" / "cpu" / "" = global) & maxGpuStreams threshold
  - Live maxGpuSlots change -> debounced 300ms ViewportsLayout::rebalanceGpuSlots()
    (upgrades waiting CPU tiles up to budget or downgrades excess non-fullscreen GPU tiles)
                          |
                          v
[ Player.qml hwSwitchTimer (45ms up / 30ms down stagger) ]
  - Pre-checks VideoDecoding.canAllocateGpuSlot(isFullScreen) BEFORE reload()
  - Excess tiles stay seamlessly on CPU with zero reconnect/flicker
                          |
                          v
[ QmlAVVideoDecoder::initVideoDecoder() ]
  - Calls QmlAVHWDevice::tryAcquireSlot(priority) against kvision-hwstate-<hash>.json
  - Checks VRAM/RAM headroom (NVML / DRM sysfs / DXGI / iGPU RAM, 200ms cache)
    + 64 MB/slot virtual in-flight reservation (2s window)
  - Checks 30s allocation-failure circuit breaker (soft cap = current active)
  - Fullscreen priority gets limit + 1; exhausted/guarded slots fall back to CPU
  - Shares single AVHWDeviceContext across streams; tightens queue to
    kHwVideoFramesLimit = 3 (extra_hw_frames = 5)
  - On avcodec_open2 failure or 12 consecutive decode errors ->
    QmlAVHWDevice::reportAllocationFailure() + reopenSoftwareCodec() (VIDEO_FRAMES_LIMIT = 8)
  - Decoded frames read back via av_hwframe_transfer_data() in qmlavvideobuffer.cpp
```

---

## 7. LAN Web Remote Control & Auxiliary Window IPC Flow

```text
[ Browser on LAN ] --HTTPS/Digest--> [ RemoteControl (Main Process) ]
                                            |
        +-----------------------------------+-----------------------------------+
        | Main window / global              | Auxiliary window (window=N)       |
        v                                   v
[ Emits statusRequested / gridRequested /   [ Forwards JSON line over QLocalSocket ]
  statsRequested / commandReceived ]        [ to kvision-aux-<hash>-<auxId> ]
        |                                   |
        v                                   v
[ RootWindow.qml updates RemoteControl ]    [ AuxiliaryWindow responds with live grid,
  (formats NVR names via                      snapshots, layout switch, or fullscreen ]
   formatLayoutViewLabel)
```

---

## 8. Headless CLI Control & Live Version IPC Flow

```text
[ SSH / Console: kvision version | status | remote <...> ]
  - Detected in main() before QApplication (runs QCoreApplication only)
  - libPlayCtrl.so is NOT linked/loaded on Linux -> zero XOpenDisplay noise, clean --json
                          |
                          v
       +------------------+------------------+
       | Instance running                    | Instance NOT running
       v                                     v
[ QLocalSocket -> kvision-ctl-<sha256_16> ]  [ status / version --running: exit 1 ]
  (UserAccessOption, scoped by OS user       [ remote status/enable/config/disable:
   + canonical config path; stays alive        validates & writes KVision.conf offline
   even when WebUI is stopped)                 (incl. Digest passwordHash) unless
       |                                       --require-running is passed ]
       v
[ RemoteControl::handleControlSocket() ]
  - "version" / "info" -> version, PID, uptime, stationName, WebUI state/URLs
  - "remote.status"    -> live settings/URLs/cert fingerprint (no plaintext password)
  - "remote.configure" -> validates port/IP ACL/cert/password, starts/restarts/stops
                          WebUI live, writes KVision.conf, emits remoteConfigChangedByCli()
                          (syncs RootWindow.qml + open OptionsPanel.qml form immediately)
  - External KVision.conf edits -> QFileSystemWatcher -> RemoteControl::syncWithConfig()
```

---

## 9. Multi-Monitor Window Placement & Restoration Flow

```text
[ Startup: RootWindow.qml starts with visible: false ]
  - loadGeneralSettings() reads rememberWindowPlacement (default: true)
  - WindowPlacement.restoreAndShow(rootWindow, category, remember, -f flag)
    * Reads [RootWindow] or [AuxiliaryWindow_<id>] from KVision.conf
    * Matches monitor: name+serial -> serial -> name -> unique model -> index -> primary
    * Clamps normal rect into availableGeometry() (handles negative X/Y & detached monitors)
    * Calls setScreen(target) BEFORE first showNormal()/showMaximized()/showFullScreen()
      (Wayland: create() + setScreen() + showFullScreen() for native wl_output binding;
       multi-monitor maximized/windowed uses a 180ms fullscreen-anchor transition so
       compositors like KWin bind the window to the target output instead of cursor monitor)
  - WindowPlacement::placementSettled() sets placementRestored = true, enabling
    debounced savePlacementTimer (350ms) and onVisibilityChanged() updates
  - Auxiliary windows restore [AuxiliaryLayout_<id>]/currentIndex when
    rememberAuxiliaryLayouts == true
  - Main process only: restoreAuxWindowsTimer (250ms) re-spawns openAuxiliaryIds

[ Pre-Restart / Quit: performCleanRestart() / quitConfirmDialog.onAccepted ]
  - Saves main window placement (+ auxiliary layout index in aux windows)
  - Broadcasts {"cmd":"save-placement"} to active kvision-aux-<hash>-<id> sockets
  - Calls Context::prepareForExitOrRestart() (locks openAuxiliaryIds before terminating children)
```
