# KVision Codebase Map & Comprehensive API Reference

This document indexes C++ classes, QML singletons/components, properties, methods, signals, and relationships as of **v3.3.0-beta.3** (`feat/gpu-decoding-and-remote`).

---

## 1. Registered QML Module Types, Singletons & Providers

| QML Type Name | Registered Module | C++ Type | Kind | Header / Impl |
| :--- | :--- | :--- | :--- | :--- |
| `Context` | `CCTV_Viewer.Core 1.0` | [`Context`](../src/context.h) | Singleton | [`src/context.h`](../src/context.h) / [`src/context.cpp`](../src/context.cpp) |
| `SystemStats` | `CCTV_Viewer.Core 1.0` | [`SystemStats`](../src/systemstats.h) | Singleton | [`src/systemstats.h`](../src/systemstats.h) / [`src/systemstats.cpp`](../src/systemstats.cpp) |
| `SystemIntegration` | `CCTV_Viewer.Core 1.0` | [`SystemIntegration`](../src/systemintegration.h) | Singleton Instance | [`src/systemintegration.h`](../src/systemintegration.h) / [`src/systemintegration.cpp`](../src/systemintegration.cpp) |
| `VideoDecoding` | `CCTV_Viewer.Core 1.0` | [`VideoDecoding`](../src/videodecoding.h) | Singleton Instance | [`src/videodecoding.h`](../src/videodecoding.h) / [`src/videodecoding.cpp`](../src/videodecoding.cpp) |
| `RemoteControl` | `CCTV_Viewer.Core 1.0` | [`RemoteControl`](../src/remotecontrol.h) | Singleton Instance | [`src/remotecontrol.h`](../src/remotecontrol.h) / [`src/remotecontrol.cpp`](../src/remotecontrol.cpp) + [`src/remote.html`](../src/remote.html) |
| `WindowPlacement` | `CCTV_Viewer.Core 1.0` | [`WindowPlacement`](../src/windowplacement.h) | Singleton Instance | [`src/windowplacement.h`](../src/windowplacement.h) / [`src/windowplacement.cpp`](../src/windowplacement.cpp) |
| `Clipboard` | `CCTV_Viewer.Utils 1.0` | [`Clipboard`](../src/clipboard.h) | Singleton | [`src/clipboard.h`](../src/clipboard.h) |
| `EventFilter` | `CCTV_Viewer.Utils 1.0` | [`EventFilter`](../src/eventfilter.h) | Instantiable | [`src/eventfilter.h`](../src/eventfilter.h) / [`src/eventfilter.cpp`](../src/eventfilter.cpp) |
| `WindowVisibilityWatcher` | `CCTV_Viewer.Utils 1.0` | [`WindowVisibilityWatcher`](../src/windowvisibilitywatcher.h) | Instantiable | [`src/windowvisibilitywatcher.h`](../src/windowvisibilitywatcher.h) / [`src/windowvisibilitywatcher.cpp`](../src/windowvisibilitywatcher.cpp) |
| `ThumbnailProvider` | `CCTV_Viewer.Utils 1.0` | [`ThumbnailProvider`](../src/thumbnailprovider.h) | Singleton Instance | [`src/thumbnailprovider.h`](../src/thumbnailprovider.h) / [`src/thumbnailprovider.cpp`](../src/thumbnailprovider.cpp) |
| `HikvisionManager` | `CCTV_Viewer.Hikvision 1.0` | [`HikvisionManager`](../src/hikvisionmanager.h) | Singleton Instance | [`src/hikvisionmanager.h`](../src/hikvisionmanager.h) / [`src/hikvisionmanager.cpp`](../src/hikvisionmanager.cpp) |
| `NvrStatusManager` | `CCTV_Viewer.Hikvision 1.0` | [`NvrStatusManager`](../src/nvrstatusmanager.h) | Singleton Instance | [`src/nvrstatusmanager.h`](../src/nvrstatusmanager.h) / [`src/nvrstatusmanager.cpp`](../src/nvrstatusmanager.cpp) |
| `HikvisionISAPI` | `CCTV_Viewer.Hikvision 1.0` | [`HikvisionISAPI`](../src/hikvisionisapi.h) | Singleton | [`src/hikvisionisapi.h`](../src/hikvisionisapi.h) / [`src/hikvisionisapi.cpp`](../src/hikvisionisapi.cpp) |
| `HikvisionPlayer` | `CCTV_Viewer.Hikvision 1.0` | [`HikvisionPlayer`](../src/hikvisionplayer.h) | QuickPaintedItem | [`src/hikvisionplayer.h`](../src/hikvisionplayer.h) / [`src/hikvisionplayer.cpp`](../src/hikvisionplayer.cpp) |
| `HikvisionArchivePlayer` | `CCTV_Viewer.Hikvision 1.0` | [`HikvisionArchivePlayer`](../src/hikvisionarchiveplayer.h) | QuickPaintedItem | [`src/hikvisionarchiveplayer.h`](../src/hikvisionarchiveplayer.h) / [`src/hikvisionarchiveplayer.cpp`](../src/hikvisionarchiveplayer.cpp) |
| `HikvisionDownloader` | `CCTV_Viewer.Hikvision 1.0` | [`HikvisionDownloader`](../src/hikvisiondownloader.h) | Instantiable | [`src/hikvisiondownloader.h`](../src/hikvisiondownloader.h) / [`src/hikvisiondownloader.cpp`](../src/hikvisiondownloader.cpp) |
| `QmlAVPlayer` | `CCTV_Viewer.Multimedia 1.0` | [`QmlAVPlayer`](../src/qmlav/src/qmlavplayer.h) | Instantiable | [`src/qmlav/src/qmlavplayer.h`](../src/qmlav/src/qmlavplayer.h) / [`src/qmlav/src/qmlavplayer.cpp`](../src/qmlav/src/qmlavplayer.cpp) |
| `ViewportsLayoutItem` | `CCTV_Viewer.Models 1.0` | [`ViewportsLayoutItem`](../src/viewportslayoutmodel.h) | Instantiable | [`src/viewportslayoutmodel.h`](../src/viewportslayoutmodel.h) / [`src/viewportslayoutmodel.cpp`](../src/viewportslayoutmodel.cpp) |
| `ViewportsLayoutModel` | `CCTV_Viewer.Models 1.0` | [`ViewportsLayoutModel`](../src/viewportslayoutmodel.h) | ListModel | [`src/viewportslayoutmodel.h`](../src/viewportslayoutmodel.h) / [`src/viewportslayoutmodel.cpp`](../src/viewportslayoutmodel.cpp) |
| `ViewportsLayoutsCollectionModel` | `CCTV_Viewer.Models 1.0` | [`ViewportsLayoutsCollectionModel`](../src/viewportslayoutscollectionmodel.h) | ListModel | [`src/viewportslayoutscollectionmodel.h`](../src/viewportslayoutscollectionmodel.h) / [`src/viewportslayoutscollectionmodel.cpp`](../src/viewportslayoutscollectionmodel.cpp) |
| `SingleApplication` | Context Property | [`SingleApplication`](../src/singleapplication.h) | Instance | [`src/singleapplication.h`](../src/singleapplication.h) |
| `Theme` | `CCTV_Viewer.Themes 1.0` | QML Singleton | Singleton | [`src/imports/CCTV_Viewer/Themes/Theme.qml`](../src/imports/CCTV_Viewer/Themes/Theme.qml) + [`ThemePresets.js`](../src/imports/CCTV_Viewer/Themes/ThemePresets.js) |
| `ThemeIcon` | `CCTV_Viewer.Themes 1.0` | QML Component | Component | [`src/imports/CCTV_Viewer/Themes/ThemeIcon.qml`](../src/imports/CCTV_Viewer/Themes/ThemeIcon.qml) |
| `ThemedWindow` | `CCTV_Viewer.Themes 1.0` | QML ApplicationWindow | Component | [`src/imports/CCTV_Viewer/Themes/ThemedWindow.qml`](../src/imports/CCTV_Viewer/Themes/ThemedWindow.qml) |
| `image://thumbnail/...` | Image Provider | `ThumbnailImageProvider` | ImageProvider | [`src/thumbnailprovider.h`](../src/thumbnailprovider.h) / [`src/thumbnailprovider.cpp`](../src/thumbnailprovider.cpp) |

### Internal C++ Helpers (not directly registered in QML)
* [`IpAccessControl`](../src/ipaccesscontrol.h) / [`src/ipaccesscontrol.cpp`](../src/ipaccesscontrol.cpp) – Pure QtCore/QtNetwork IP/CIDR/IPv4-range access control engine (IPv4-mapped IPv6 normalization, loopback safeguard, blocklist-over-allowlist precedence, RFC 1918 private network matching, Default-Deny, rule validation, public/wildcard warning detection).
* [`ConfigBackup`](../src/configbackup.h) / [`src/configbackup.cpp`](../src/configbackup.cpp) – Cross-platform configuration backup manager discovering `backups/*.conf|*.ini` (from `scripts/setup-backup.sh`) and `<config>.bak`, creating timestamped backups (`0600`), safely resolving names against path traversal, and sanitizing passwords/streamKeys/RTSP URLs for redacted downloads.
* [`cli_control`](../src/cli_control.h) / [`src/cli_control.cpp`](../src/cli_control.cpp) – Pure QtCore/QtNetwork headless CLI runner (no X11/Wayland/GUI required; Windows parent-console attachment) implementing `kvision version`, `kvision status`, and `kvision remote <status|setup|enable|disable|config>` via `kvision-ctl-<sha256_16>` IPC with offline `KVision.conf` fallback.
* [`RemoteAuditLog`](../src/remoteauditlog.h) / [`src/remoteauditlog.cpp`](../src/remoteauditlog.cpp) – Pure QtCore persistent JSONL audit log (`remote_audit.jsonl`, owner-only permissions) for remote logins, blocked peers, server lifecycle, and menu actions with configurable retention (default 30 days, max 10,000 entries), atomic pruning, `--verbose` `[RemoteAudit]` logging, and read-only filtering/search queries.
* [`DemoMode`](../src/demomode.h) / [`src/demomode.cpp`](../src/demomode.cpp) – Isolated `--demo` mode controller: temporary INI config, CC0 sample media downloads, virtual PTZ cameras.
* [`hikvisionsdkopenssl.h`](../src/hikvisionsdkopenssl.h) – Configures private `hik-openssl/` OpenSSL 1.1 library paths via `NET_DVR_SetSDKInitCfg` before `NET_DVR_Init()` on Linux; on Windows configures `SetDllDirectoryW`, validates CP_ACP / `MAX_PATH` limits, sets `NET_SDK_INIT_CFG_SDK_PATH` to the parent folder containing `HCNetSDK.dll` (`HCCore.dll` appends `HCNetSDKCom/`), preloads key DLLs via Unicode `LoadLibraryExW`, and logs Win32/`NET_DVR_GetLastError()` diagnostics.
* [`hikvisionsdkutils.h`](../src/hikvisionsdkutils.h) – Shared cross-platform SDK helpers: `hikvisionEnsureSdkInitialized()`, `hikvisionComputeSdkChannel()` (supports >256 channels via `byHighDChanNum`), `hikvisionApplyStreamKey()` (AES-128 `PlayM4_SetSecretKey` with zeroing), and `hikvisionDetectPcmSampleRate()`.
* [`playctrl_loader.cpp`](../src/playctrl_loader.cpp) – Linux/Unix lazy `dlopen` loader for `libPlayCtrl.so` (23 `PlayM4_*` wrappers) so headless CLI commands never trigger `libSuperRender.so`'s `XOpenDisplay` static constructor; GUI startup still pre-warms it in `HikvisionManager`.
* [`hcnetsdk_compat.h`](../src/hcnetsdk_compat.h) – Cross-platform header shim for Hikvision HCNetSDK / PlayM4.
* [`QmlAVHWDevice`](../src/qmlav/src/qmlavhwoutput.h) – Shared HW device pool, cross-process GPU slot tracker, VRAM/RAM headroom safety guard (200 ms cached + 64 MB in-flight reservation), and 30 s allocation circuit breaker (`canAcquireSlot()`, `reportAllocationFailure()`, persistent `isVramGuardActive()` while `0 < active < max` and capped by VRAM/circuit breaker) — lives in [`src/qmlav/src/qmlavhwoutput.h`](../src/qmlav/src/qmlavhwoutput.h) / [`src/qmlav/src/qmlavhwoutput.cpp`](../src/qmlav/src/qmlavhwoutput.cpp) (there is **no** `qmlavhwdevice.cpp`).
* [`src/qmlav/`](../src/qmlav/) – FFmpeg-based live/media playback engine (`QmlAVDemuxer`, `QmlAVDecoder`, `QmlAVPlayer`, `QmlAVFrame`, `QmlAVVideoBuffer`, `QmlAVHWOutput`, `QmlAVResampler`, `QmlAVAudioIODevice`, `QmlAVOptions`, `QmlAVThread`).
* Diagnostic binaries: [`src/diagnose_live.cpp`](../src/diagnose_live.cpp), [`src/diagnose_archive.cpp`](../src/diagnose_archive.cpp), [`src/diagnose_compression.cpp`](../src/diagnose_compression.cpp).

---

## 2. Core C++ Class API Reference

### [`Context`](../src/context.h) (`CCTV_Viewer.Core`)
* **Responsibilities**: App lifecycle & CLI parsing (`--config`, `--preset`, `--full-screen`, `--kiosk`, `--auxiliary`, `--auxiliary-id`, `--verbose`, `--debug-memory`, `--first-run`, `--mock-new-version`, `--mock-current-version`, `--demo`), config INI read/write + `QFileSystemWatcher` hot-reload, runtime localization, memory trimming, cross-platform paths/dialogs, import/export, drag-and-drop helpers, and auxiliary process spawning.
* **Q_PROPERTY**: `config`, `isAuxiliary`, `auxiliaryId`, `isFirstRun`, `isFlatpak`, `isDemoMode`, `demoMediaRevision`, `mockNewVersion`, `mockCurrentVersion`.
* **Key `Q_INVOKABLE` methods**:
  * Localization: `setLanguage(lang)`, `getLanguage()`.
  * Process & Memory: `startAuxiliaryProcess()`, `reportActiveLayout(idx, name, fullScreen)`, `activeWindows()`, `restartApplication()`, `restartRequested()`, `trimMemory()`.
  * Paths & Files: `mkpath()`, `dirExists()`, `homePath()`, `pathToUrl()`, `urlToLocalFile()`, `openLocalFolder()`, `isValidPlatformPath()`, `isUsableDirectoryPath()`, `sanitizePlatformPath()`, `defaultPicturesPath()`, `defaultMoviesPath()`, `configDirPath()`, `readLocalFile()`.
  * Dialogs & Settings: `selectFolder()`, `selectExportConfigFile()`, `selectImportConfigFile()`, `peekImportConfigPaths()`, `exportSettings()`, `importSettings(source, overrideSnapshot, overrideVideo)`, `readSetting()`, `writeSetting()`.
  * Demo & Drag: `demoMediaUrl(ip, ch)`, `demoMediaPath(ip, ch)`, `startCameraDrag(source, url, name)`, `setDragCursorActive(active)`.
* **Signals**: `languageChanged()`, `configFileChanged()`, `demoMediaRevisionChanged()`.

### [`SystemIntegration`](../src/systemintegration.h) (`CCTV_Viewer.Core`)
* **Responsibilities**: Unattended camera-station integration on Linux (XDG/D-Bus/logind, with `QDBusServiceWatcher` re-acquiring inhibitors if `ScreenSaver`, `SessionManager`, or `PowerManagement.Inhibit` starts late or restarts) and Windows (Win32 execution state & `HKCU` Run registry key).
* **Q_PROPERTY**: `preventSleep`, `preventScreenBlanking`, `keepAwakeActive` (read-only), `startAtLogin`, `startAtLoginSupported` (constant).
* **Signals**: `preventSleepChanged()`, `preventScreenBlankingChanged()`, `keepAwakeActiveChanged()`, `startAtLoginChanged()`.

### [`SystemStats`](../src/systemstats.h) (`CCTV_Viewer.Core`)
* **Responsibilities**: Background `StatsWorker` thread polling system-wide and KVision-only CPU, GPU, RAM, VRAM, and network bitrate across main and auxiliary PIDs (`/dev/shm` IPC on Linux, NVML, Windows PDH Dedicated/Local/Shared + engine buckets, Linux `/proc/stat`, `/sys/class/drm`, and Linux DRM `fdinfo` for `i915`/`xe`/`amdgpu`).
* **Q_PROPERTY**: `active`, `cpuUsage`, `totalCpuUsage`, `gpuUsage`, `totalGpuUsage`, `ramUsage`, `vramUsage`, `totalVramUsage`, `vramCapacity`, `netUsage`.

### [`VideoDecoding`](../src/videodecoding.h) (`CCTV_Viewer.Core`)
* **Responsibilities**: Manages crash-isolated `--probe-gpu` subprocess probing, detected GPU list, active HW decoder name, and cross-process concurrent GPU slot counts via `QmlAVHWDevice`.
* **Q_PROPERTY**: `graphicsCards`, `checked`, `checking`, `probeCrashed`, `isSandboxed`, `hardwareDecoder`, `activeHwDecoders`, `maxHwDecoders`, `vramGuardActive`.
* **Key `Q_INVOKABLE` methods**: `check()`, `activity()` (`"gpu"` | `"cpu"` | `"mixed"` | `""`), `refreshStats()`, `canAllocateGpuSlot(priority)`.

### [`RemoteControl`](../src/remotecontrol.h) (`CCTV_Viewer.Core`)
* **Responsibilities**: Disabled-by-default LAN-only HTTPS/HTTP web server serving [`src/remote.html`](../src/remote.html) with TLS 1.2+ (auto-generated self-signed or custom cert/key), HTTP Digest auth, pre-TLS `IpAccessControl` filtering (Default-Deny, rate-limited logging, recent blocked IP tracker), persistent `RemoteAuditLog` (`auditLogRetentionDays`, `auditLogCount`, `auditLogPath`, `setAuditLogRetentionDays()`, `queryAuditLogs()`, `reloadAuditLogs()`), workstation name (`QSysInfo::machineHostName()` fallback), IP lockout (5 failures -> 60s), `QLocalServer`/`QLocalSocket` auxiliary IPC bridge (`kvision-aux-<hash>-<id>`), and persistent headless CLI control IPC server (`kvision-ctl-<hash>`).
* **Q_PROPERTY**: `running`, `useHttps`, `sslSupported`, `addresses`, `lastError`, `certPath`, `certFingerprint`, `defaultStationName`, `recentBlockedIps`.
* **Key `Q_INVOKABLE` methods**: `hashPassword(user, pass)`, `start(port, user, passHash, useHttps, customCert, customKey)`, `stop()`, `startControlBridge()`, `shutdownControlBridge()`, `syncWithConfig()`, `startAuxiliaryBridge(auxId)`, `regenerateSelfSignedCert()`, `setAccessPolicy(allowPrivate, allowLoopback, allowRules, blockRules)`, `validateIpRules(rulesText)`, `testIpAddress(ipStr, allowPrivate, allowLoopback, allowRules, blockRules)`, `clearRecentBlockedIps()`, `setStatus(map)`, `setGridStatus(map)`, `setStatsStatus(map)`, `setConfigImportResult(ok)`, `addGridSnapshot(reqId, cellIdx, img)`, `finishGridSnapshots(reqId)`.
* **Static helpers**: `computePasswordHash(user, pass)`, `controlPipeName(configPath)`, `generateSelfSignedCert(certDir, outCertPath, outFingerprint, outError)`.
* **Signals**: `runningChanged`, `lastErrorChanged`, `certInfoChanged`, `recentBlockedIpsChanged`, `auditLogChanged`, `remoteConfigChangedByCli`, `statusRequested`, `gridRequested`, `statsRequested`, `configExportRequested`, `configImportRequested`, `gridSnapshotsRequested`, `commandReceived`.

### [`HikvisionManager`](../src/hikvisionmanager.h) (`CCTV_Viewer.Hikvision`)
* **Responsibilities**: Shared HCNetSDK session pooling (`loginShared` / `logoutShared` / `forceLogoutShared`), ref-counted safe lookup (`acquireSession` / `releaseSession`) and stale-session eviction (`invalidateSession`), auth-failure / lockout backoff via [`SdkLoginGuard`](../src/sdkloginguard.h), async camera discovery, async TCP port probing + single-shot SDK login check, background PTZ/I-frame worker queue.
* **Key `Q_INVOKABLE` methods**:
  * `discoverCameras(...)`, `discoverCamerasAsync(...)`
  * `testPortsAsync(ip, sdkPort, httpPort, rtspPort, username, password)`, `checkRtspPortAsync(ip, rtspPort)`
  * `logout(ip)`, `isLogged(ip)`
  * `ptzZoom(...)`, `ptzMove(ip, port, user, pass, channelId, command, stop, speed)` (speed 1–7)
  * `forceIFrame(ip, port, user, pass, channelId, isSubStream)`
* **Signals**: `sessionStatusChanged`, `discoveryFinished`, `portsTestFinished`, `sdkLoginTestFinished`, `rtspPortChecked`.

### [`SdkLoginGuard`](../src/sdkloginguard.h) (C++ helper)
* **Responsibilities**: Pure Qt5::Core cooldown and error-classification policy guarding automatic `acquireSession()` / `getSession()` / `loginShared()` retries after Hikvision auth/lockout errors (`1`, `47`, `153`) and classifying stale-session errors (`7`, `8`, `9`, `10`, `12`, `73`, `102`, `154`). Unit-tested in [`tests/test_sdk_login_guard.cpp`](../tests/test_sdk_login_guard.cpp).

### Pure Utility Headers (tested by [`tests/test_session_and_utils.cpp`](../tests/test_session_and_utils.cpp))
* [`src/sdkportutils.h`](../src/sdkportutils.h): `resolveRecorderSdkPort()` (prefers numeric/string `sdkPort`, falls back to legacy `port` or `8000`).
* [`src/quickplaybacktime.h`](../src/quickplaybacktime.h): `parseAndValidateQuickPlaybackTime()` (validates `H:mm:ss`/`HH:mm:ss` against the 30-minute Quick Playback window including midnight wrap; exposed via `Context::parseQuickPlaybackTime`).
* [`src/sdksessionregistry.h`](../src/sdksessionregistry.h): SDK-independent ref-counted session registry (`SdkSessionRegistry<HandleT, PayloadT>`) used directly by [`HikvisionManager`](../src/hikvisionmanager.h) and verified under concurrency.
* [`src/sdkcomponentpath.h`](../src/sdkcomponentpath.h): Windows SDK component layout classification (`SdkComponentLayout`: `SubfolderCom` / `FlatRoot` / `Missing`) and `NET_DVR_LOCAL_SDK_PATH` / `MAX_PATH` length-budget validator (`sdkBasePathFits()`). Unit-tested in [`tests/test_sdk_component_path.cpp`](../tests/test_sdk_component_path.cpp).

### [`HikvisionISAPI`](../src/hikvisionisapi.h) (`CCTV_Viewer.Hikvision`)
* **Responsibilities**: Digest-authenticated HTTP REST queries with SDK fallbacks for archive search, motion events, retention, clock-drift compensation, monthly availability, and PTZ capability probing.
* **Key `Q_INVOKABLE` methods**:
  * `searchRecordings(...)`, `searchMotionEvents(...)`, `queryRecorderMotionChannels(...)`, `queryRecorderRetention(...)`
  * `queryRecorderClockOffset(recorderInfo)`, `getCachedClockOffsetMs(recorderIp)`
  * `searchMonthAvailability(...)`, `queryRecordTimeSpan(...)`, `cancelAllSearches()`, `clearMotionStatusCache(...)`
  * `ptzCapability(recorderIp, channelId, httpPort)`, `queryPtzCapability(recorderInfo, channelId)`, `clearPtzCapabilityCache(...)`
* **Signals**: `searchFinished`, `searchFailed`, `motionSearchFinished`, `recorderMotionChannelsFinished`, `recorderRetentionFinished`, `recorderClockOffsetReady`, `monthAvailabilityFinished`, `recordTimeSpanFinished`, `ptzCapabilityReady`.

### [`HikvisionArchivePlayer`](../src/hikvisionarchiveplayer.h) (`CCTV_Viewer.Hikvision`)
* **Inherits**: `QQuickPaintedItem`.
* **Responsibilities**: Hikvision SDK archive playback (`NET_DVR_PlayBackByTime_V40`), live timeline scrubbing (`NET_DVR_PLAYSETTIME` with automatic reopen fallback via [`PlaybackScrubber`](../src/playbackscrubber.h) and LRU JPEG preview cache via [`PreviewFrameCache`](../src/previewframecache.h)), and encrypted live view (`NET_DVR_RealPlay_V40`), with `PlayM4_SetSecretKey` decryption when `streamKey` is set.
* **Q_PROPERTY**: `recorderIp`, `channelId`, `port`, `username`, `password`, `streamKey`, `isLive`, `fillMode` (`"fit"` | `"fill"` | `"stretch"`), `currentPlayheadMs`, `isPlaying`, `videoWidth`, `videoHeight`, `fps`, `volume`, `muted`, `playerStatusMessage`, `playerStatusIsError`, `previewEnabled`, `previewWidth`, `previewMemoryMb`, `sdkLoginFailed`.
* **Key `Q_INVOKABLE` methods**: `playAtTime(dt)`, `scrubTo(dt, toleranceMs)`, `scrubToGap()`, `playLive(streamType)`, `setPlaybackSpeed(speed)` (`-8..+8`), `pause()`, `resume()`, `stop()`, `hasActiveStream()`, `hasReceivedFrames()`, `saveCurrentFrame(path)`.

### [`PlaybackScrubber`](../src/playbackscrubber.h) & [`PreviewFrameCache`](../src/previewframecache.h) (C++ helpers)
* **`PlaybackScrubber`**: Pure Qt5::Core thread-safe state machine deciding when to seek in place (`NET_DVR_PLAYSETTIME`), reopen recordings on refusal/timeout/untrusted timestamps, and which decoded frames to show while scrubbing. Unit-tested in [`tests/test_scrubbing.cpp`](../tests/test_scrubbing.cpp).
* **`PreviewFrameCache`**: Thread-safe LRU JPEG preview cache (~1 frame/s spacing, scaling & JPEG compression outside `m_mutex`) for instant archive timeline scrubbing.

### [`HikvisionDownloader`](../src/hikvisiondownloader.h) (`CCTV_Viewer.Hikvision`)
* **Responsibilities**: Archive export via `NET_DVR_GetFileByTime_V40` + FFmpeg `-c copy` remux (unencrypted) or on-the-fly PlayM4 decode + FFmpeg MP4 encode (`EncryptedTranscodeSession`) when `streamKey` is set. Honors custom temp download directory.
* **Q_PROPERTY**: `isDownloading`, `isConverting`, `progress`, `overallProgress`, `statusText`.
* **Key `Q_INVOKABLE` methods**: `startDownload(recorderInfo, channelId, start, end, saveFilePath)`, `stopDownload()`.

### [`NvrStatusManager`](../src/nvrstatusmanager.h) (`CCTV_Viewer.Hikvision`)
* **Responsibilities**: Background health polling (60s interval) for offline cameras, high CPU, hardware errors, HDD S.M.A.R.T., unformatted drives, and full drives.
* **Q_PROPERTY**: `hasErrors`, `errors`, `checkedRecorders`, `isChecking`, `monitoringEnabled`, `checkOffline`, `checkCpu`, `checkHw`, `checkHdd`, `checkUnformatted`, `checkFull`.
* **Key `Q_INVOKABLE` methods**: `checkNow()`, `onRecordersChanged()`, `isRecorderMuted()`, `setRecorderMuted()`.

### [`ThumbnailProvider`](../src/thumbnailprovider.h) (`CCTV_Viewer.Utils`)
* **Responsibilities**: Sequential background thumbnail fetcher supporting both RTSP (FFmpeg decode with Sub-stream fallback) and encrypted Hikvision SDK snapshots (`fetchFrameSdk` with `streamKey`). Exposed to QML via `image://thumbnail/...`.
* **Key `Q_INVOKABLE` methods**: `requestThumbnail(...)`, `cancelAll()`, `generateThumbnails(recorderInfo)`, `generateSingleThumbnail(recorderInfo, channelId)`, `deleteRecorderThumbnails(ip)`, `isGenerating(ip)`, `thumbnailsDir()`.

### [`QmlAVPlayer`](../src/qmlav/src/qmlavplayer.h) (`CCTV_Viewer.Multimedia`)
* **Responsibilities**: Low-latency RTSP and local media playback via FFmpeg, with live zero-reconnect performance tuning (frame cap, grid downscaling, minimized video decode+render pause via `QmlAVDemuxer::setVideoPaused` / `QmlAVDecoder::requestResumeSync`, keyframe-only packet filter, fast CPU decode, non-ref skipping).
* **Q_PROPERTY**: `videoSurface`, `avOptions`, `autoLoad`, `autoPlay`, `loops`, `source`, `playbackState`, `status`, `bufferProgress`, `muted`, `volume`, `hasVideo`, `hasAudio`, `framePresented`, `fps`, `hwDecoding`, `hwDecoderName`, `videoCodecName`, `estimatedVramMB`, `hwAccelPriority`, `maxPresentationFps`, `maxPresentationWidth`, `pauseVideoPresentation`, `keyFramesOnly`, `fastDecode`, `skipNonRef`.
* **Invokables / Slots**: `play()`, `stop()`, `bytesRead()`.

### [`ViewportsLayoutItem`](../src/viewportslayoutmodel.h) & [`ViewportsLayoutModel`](../src/viewportslayoutmodel.h) (`CCTV_Viewer.Models`)
* **`ViewportsLayoutItem` properties**: `url`, `secondaryUrl`, `rowSpan`, `columnSpan`, `savedRowSpan`, `savedColumnSpan`, `visible`, `volume`, `avFormatOptions`, `streamMode`, `videoFillMode`, `noUnmute`, `ignoreGlobalAVFormatOptions`.
* **`ViewportsLayoutModel` properties**: `size`, `count`, `aspectRatio`, `uid`, `isNvr`, `nvrIp`, `isNvrPreset`, `name`, `groups`, `showUngrouped`, `visible`, `badgeColor`, `videoDecodingMode` (`""` | `"gpu"` | `"cpu"`).

---

## 3. QML Component Tree

> [!TIP]
> For the complete 50-file QML/JS catalog, "Where Is X?" lookup table, and internal line-range landmarks for large files (`OptionsPanel.qml`, `RootWindow.qml`, `PlaybackWindow.qml`, `Player.qml`, `ViewportsLayout.qml`, `NvrSettingsPanel.qml`, `RecorderCard.qml`), see [**QML_MAP.md**](./QML_MAP.md).

```text
RootWindow.qml (Primary Window) / AuxiliaryWindow.qml (Multi-Monitor Auxiliary Window)
├── Top Bar Loader (`Theme.topBarMainComponent`):
│   ├── MainTopBarDock.qml (Centered stepped `Shape` dock with TopBarToolButton.qml, TopBarViewsArea.qml, TopBarViewDelegate.qml, TopBarViewButton.qml, ViewGroupsPanel.qml)
│   └── MainTopBarFullWidth.qml (Full-width native `RowLayout` bar with TopBarIcons.js, TopBarToolButton.qml, overflow menu & 3x3 grid selector)
├── OptionsPanel.qml (Settings window with SettingsNavButton.qml, SettingsCard.qml, SettingsButton.qml, StyledScrollBar.qml & ReorderableViewRow.qml)
│   ├── General, UI/Video Fit, Keep-Awake/Autostart, Downloads/Temp Folder, Diagnostic Logs, Update settings (incl. custom updateChannel)
│   ├── Decoding & Quality tab (Global CPU/Auto GPU, maxGpuSlots, allowGpuInAuxiliary, showDecodingDetails, Global Auto/Main/Sub stream switch)
│   ├── Remote Control tab (HTTPS/HTTP toggle, port, credentials, custom cert/key, clickable LAN URLs, restart)
│   ├── Views & Layout Groups manager (per-layout Default/GPU/CPU toggle & Restore NVR view action)
│   └── Recorders list (NvrSettingsPanel.qml, RecorderCard.qml, NvrCamerasWindow.qml with live thumbnails, per-camera enable/disable, PTZ toggle, video fit toggle)
├── RootWindow.qml Stats Overlay (dual-line CPU %, GPU %, VRAM, and NET rolling charts)
├── remote.html (LAN Web Remote Control UI: main + per-aux-window cards, fullscreen, live grid preview & snapshots, per-layout decoding, dual-line stats modal, overlay/context-menu checkboxes, config export/import)
├── ToolsWindow.qml (Layout & Grid Tools with SettingsCard.qml: Video Fit sync/reset, Resize grid, Merge/Split Selected Cell, Esc-to-close)
├── ViewportsLayout.qml (Central matrix container with drag-and-drop swap/assign & cell merge/span support)
│   └── Player.qml (N tiles)
│       ├── qmlAvPlayer1 & qmlAvPlayer2 (Dual RTSP players for smooth stream switching)
│       ├── HikvisionPlayer / HikvisionArchivePlayer (SDK live stream for encrypted streamKey)
│       ├── QuickPlayback loader (In-tile instant rewind using playbackOffsetSeconds)
│       ├── On-screen draggable PTZ pad (8-direction D-pad, speed 1–7, zoom, close button)
│       ├── OSD Overlay (Camera name, FPS, Bitrate, status, Demo PTZ telemetry)
│       ├── Digital zoom & 1:1 crop container
│       └── Right-click ContextMenu (Stream, Aspect Ratio/Video Fit, Rename, Merge/Split, Add/Remove Camera, Snapshot)
├── PlaybackWindow.qml (Archive playback window: Loader via `Theme.topBarArchiveComponent` -> ArchiveTopBarDock.qml / ArchiveTopBarFullWidth.qml, channel sidebar with motion badges, calendar, draggable 24h timeline with motion markers, speed -8x..+8x, clock-drift compensation)
├── DownloadDialog.qml (Batch archive clip export modal with HikvisionDownloader progress)
├── CameraSearchWindow.qml / CameraRenameWindow.qml / ViewportSettingsDialog.qml
├── NvrStatusDialog.qml (Diagnostic report modal for NVR errors)
└── ConfirmDialog.qml / SnapshotSavedDialog.qml / InstructionsWindow.qml / SingleInstanceWarning.qml / AuxiliaryLimitWarning.qml
```
