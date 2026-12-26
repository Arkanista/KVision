# KVision Architecture & Technical Specification

KVision is a cross-platform (**Linux** and **Windows x64**), multi-monitor Video Management System (VMS) client built with **Qt 5.15+ (Quick/QML)**, **C++17**, **FFmpeg**, and **Hikvision HCNetSDK / ISAPI**. It is packaged for Arch (`.pkg.tar.zst`), Debian/Ubuntu (`.deb`), Fedora/EL (`.rpm`), AppImage, Flatpak (Flathub-compatible), Nix Flakes, and Windows x64 (`MSVC 2022` installer & portable `.zip`).

---

## 1. System Technology Stack

```text
+---------------------------------------------------------------------------------------+
|                                    User Interface                                     |
|                       Qt Quick 2.12 / QML / Qt Graphical Effects                      |
|     (RootWindow, AuxiliaryWindow, PlaybackWindow, ToolsWindow, ViewportsLayout)       |
+---------------------------------------------------------------------------------------+
                                           |
                                QML / C++ MetaObject Bridge
                                           |
+---------------------------------------------------------------------------------------+
|                                      C++ Core                                         |
|  Context | SingleApplication | SystemStats | SystemIntegration | DemoMode             |
|  NvrStatusManager | ViewportsLayoutModel | ViewportsLayoutsCollectionModel            |
|  ThumbnailProvider (image://thumbnail/...)                                            |
+---------------------------------------------------------------------------------------+
                |                                                  |
                v                                                  v
+--------------------------------------+   +--------------------------------------------+
|        QmlAV Multimedia Engine       |   |       Hikvision Subsystem (SDK & ISAPI)    |
| - QmlAVDemuxer (libavformat)         |   | - HikvisionManager (Session pool & PTZ)    |
| - QmlAVDecoder (libavcodec)          |   | - HikvisionPlayer / ArchivePlayer (SDK)    |
| - QmlAVAudioIODevice (QAudioOutput)  |   | - HikvisionISAPI (Digest REST & PTZ probe) |
| - QmlAVHWOutput (VAAPI / GLX)        |   | - HikvisionDownloader (GetFile / transcode)|
| - Bounded queues & low-latency sync  |   | - hikvisionsdkopenssl.h & utils.h          |
+--------------------------------------+   +--------------------------------------------+
                |                                                  |
                v                                                  v
+--------------------------------------+   +--------------------------------------------+
|         FFmpeg (4.x–7.x+)            |   |     libhcnetsdk.so / HCNetSDK.dll          |
|  (libavformat, libavcodec, libavutil |   |  (libHCCore, libPlayCtrl, private          |
|   libswscale, libswresample)         |   |   hik-openssl/ libcrypto/libssl 1.1)       |
+--------------------------------------+   +--------------------------------------------+
```

---

## 2. Multi-Process Architecture & IPC

KVision uses a multi-process model so each monitor gets an independent QML engine and graphics context:

1. **Primary Instance**:
   * Acquires [`SingleApplication`](../src/singleapplication.h) lock scoped to the resolved config path (so `--demo` and custom `--config` instances stay isolated).
   * Hosts main controls, `OptionsPanel.qml`, `PlaybackWindow.qml`, `NvrStatusManager`, and primary grid matrix.
2. **Auxiliary Windows (`--auxiliary [--auxiliary-id <id>]`)**:
   * Spawned via `Context::startAuxiliaryProcess(requestedId)`. Active IDs are persisted in `openAuxiliaryIds` and automatically restored when `rememberWindowPlacement` is enabled.
   * Acquires one of `auxiliaryLimit` (0–3) slot lock files via `QLockFile` in `main.cpp::acquireAuxiliarySlot()` (cross-platform on Linux and Windows; no `/proc` process counting).
   * If no slot is available, loads `AuxiliaryLimitWarning.qml`.
   * [`WindowPlacement`](../src/windowplacement.h) starts main & auxiliary windows with `visible: false`, matches the saved monitor (serial → name → unique model → index → primary), clamps normal geometry inside `availableGeometry()`, and calls `QWindow::setScreen()` before the first `showNormal()` / `showMaximized()` / `showFullScreen()` (supporting native `xdg_toplevel.set_fullscreen(wl_output)` on Linux Wayland and full geometry restoration on X11/Windows).
3. **Cross-Process Configuration & State Sync**:
   * All instances share the INI config file (`~/.config/KVision/KVision.conf` on Linux, `%APPDATA%\KVision\KVision.ini` on Windows, or temp INI in `--demo` mode) using `QSettings::IniFormat`.
   * [`QFileSystemWatcher`](../src/context.cpp) detects edits and emits debounced `Context::configFileChanged()` so open windows hot-reload models and settings.
   * Shared cross-process GPU & window registry (`QmlAVHWDevice` in [`qmlavhwoutput.cpp`](../src/qmlav/src/qmlavhwoutput.cpp)): `<temp>/kvision-hwstate-<sha256_16>.json` + `.lock` tracks active HW decoders, active layout index/name, fullscreen state, and dead-PID reaping across main + all auxiliary processes.
   * Auxiliary IPC bridge (`RemoteControl`): each auxiliary window runs a `QLocalServer` on `kvision-aux-<sha256_16>-<auxId>` so the web panel can query per-window grids/snapshots and toggle layout/fullscreen on specific auxiliary monitors.
   * Headless CLI control IPC (`RemoteControl` + [`cli_control.cpp`](../src/cli_control.cpp)): the primary instance always opens a `UserAccessOption` `QLocalServer` on `kvision-ctl-<sha256_16>` (scoped by user + canonical config path, independent of whether WebUI is enabled). Running `kvision version`, `kvision status`, or `kvision remote <status|setup|enable|disable|config>` starts only `QCoreApplication` (no X11/Wayland required) to inspect the running instance version or configure/toggle WebUI live over SSH (with offline `KVision.conf` fallback when KVision is not running).

---

## 3. Multimedia & Desktop Integration Subsystems

### 3.1. `QmlAV` Engine (RTSP & FFmpeg)
* **Zero-Latency Realtime Pacing**: For live RTSP (`m_context->clock.realTime = true`), presentation delays are bypassed.
* **Bounded Queues**:
  * Packet queue limit: `PACKETS_LIMIT = 64`.
  * Video frame queue limit: `VIDEO_FRAMES_LIMIT = 8` for CPU decoding, tightened to `kHwVideoFramesLimit = 3` (`extra_hw_frames = 5`) for HW live streams to cut VRAM footprint.
  * Audio frame queue limit: `AUDIO_FRAMES_LIMIT = 32`.
  * Dropping overflowing frames (`m_counters.framesDiscarded++`) prevents unbounded RAM growth.
* **Single Thread per Decoder**: `m_avCodecCtx->thread_count = 1` prevents thread explosion on 16–36 camera walls.
* **Opt-In Hardware (GPU) Decoding Safety** (default: `"cpu"`):
  1. **Crash-isolated subprocess probe**: `VideoDecoding::check()` spawns `kvision --probe-gpu` with a 5s timeout before GPU decoding is ever activated (protecting native, AppImage, and Flatpak builds). If it crashes or times out, GPU decoding stays disabled for the session.
  2. **Shared `AVHWDeviceContext`, cross-process slot cap & live rebalancing**: `QmlAVHWDevice` opens one HW device per type (`VA-API`/`CUDA` on Linux, `D3D11VA`/`DXVA2` on Windows) and enforces `maxGpuSlots` globally across main + auxiliary processes via `kvision-hwstate-<hash>.json`. Fullscreen viewports get `hwAccelPriority` (`limit + 1`). Changing `maxGpuSlots` at runtime triggers a debounced (300 ms) `ViewportsLayout::rebalanceGpuSlots()` call that upgrades waiting CPU cameras or releases excess GPU streams (skipping fullscreen tiles).
  3. **Automatic VRAM/RAM safety guard & circuit breaker**: Before granting a slot, `QmlAVHWDevice` checks real available VRAM (NVIDIA NVML, Linux DRM sysfs, Windows DXGI via dynamic `QLibrary("dxgi")`) — or system RAM on iGPUs (`/proc/meminfo` via `readAll()`, Windows `GlobalMemoryStatusEx`) — cached for 200 ms with a 64 MB/slot virtual in-flight reservation (2 s window) so parallel startup stays fast without oversubscribing VRAM. On `avcodec_open2` failure or 12 consecutive HW decode errors, `reportAllocationFailure()` trips a 30 s circuit breaker (`softMax = active`) and latches `vramGuardActive` (`VRAM limit` indicator in Settings and Web Remote Control), which persists while `0 < active < max` and the circuit breaker or VRAM headroom guard is limiting slots (clearing when `active == 0`, `active >= max`, or `maxGpuSlots` changes).
  4. **Freeze-free live switching & readback**: `Player.qml` checks `VideoDecoding.canAllocateGpuSlot()` via `hwSwitchTimer` before calling `reload()`, leaving excess viewports seamlessly on CPU with zero reconnect/flicker while gently staggering switching tiles (`45 ms` upgrade / `30 ms` downgrade). Because Qt 5 uses no zero-copy EGL/DMABuf output here, `QmlAVVideoBuffer_GPU::map()` in [`qmlavvideobuffer.cpp`](../src/qmlav/src/qmlavvideobuffer.cpp) transfers decoded frames from VRAM back to RAM (`av_hwframe_transfer_data`) for Qt texture upload.

### 3.1b. LAN Web Remote Control ([`RemoteControl`](../src/remotecontrol.h) + [`IpAccessControl`](../src/ipaccesscontrol.h) + [`remote.html`](../src/remote.html))
* Disabled by default; enforces configurable `IpAccessControl` (IP/CIDR/IPv4-range allowlist & blocklist, Default-Deny, private networks allowed by default, blocklist overrides allowlist, localhost safeguard) directly in `TlsTcpServer::incomingConnection()` **before** the TLS handshake, with rate-limited blocked-IP logging and desktop-only rule editing.
* Defaults to **HTTPS (TLS 1.2+)** using an auto-generated self-signed certificate (or user-provided `.crt`/`.key`), with HTTP Digest auth and 5-attempt / 60s IP lockout.
* Displays a configurable workstation name (defaults to `QSysInfo::machineHostName()` across Windows and Linux) in the header and page title.
* Exposes REST endpoints for status, layout switching (main & auxiliary), per-window fullscreen, live grid preview & on-demand snapshots (with aspect-ratio, `videoFillMode`, hide-badges toggle, and grid size/aspect controls), global stream/decoding/performance-profile controls, dual-line system stats, NVR status & muting (`/api/nvr-status`), diagnostic log toggle & download (`/api/diagnostic-log`), read-only audit log viewer (`/api/audit-log`), backup management (`/api/backups`, `/api/backups/create`, HTTPS-only sanitized/full `/api/backups/download`, double-confirmed `/api/backups/restore` with pre-restore backup), window open/close/identify/placement controls, viewport badge font size, config export/import, update checks, and clean restart.
* Also controllable headlessly over SSH via `kvision remote <status|setup|enable|disable|config>` (`kvision-ctl-<sha256_16>` IPC bridge, plus `syncWithConfig()` hot-reload for external `KVision.conf` edits).

### 3.1c. System Telemetry ([`SystemStats`](../src/systemstats.h))
* Reports both **total system** and **KVision-only** metrics for CPU %, GPU %, and VRAM (`totalCpuUsage`/`cpuUsage`, `totalGpuUsage`/`gpuUsage`, `totalVramUsage`/`vramUsage`/`vramCapacity`).
* Sources: NVIDIA NVML (`nvmlDeviceGetUtilizationRates` + per-process stats when supported), Windows PDH (`Dedicated`/`Local`/`Shared` memory + engine buckets), Linux `/proc/stat`, `/sys/class/drm`, and Linux DRM `/proc/<pid>/fdinfo` (`i915`, `xe`, `amdgpu`, including `drm-resident-system*` and `xe` `drm-cycles-*`/`drm-total-cycles-*`).

### 3.2. Hikvision HCNetSDK, OpenSSL 1.1 Isolation & ISAPI
* **Private OpenSSL 1.1 Isolation ([`hikvisionsdkopenssl.h`](../src/hikvisionsdkopenssl.h))**:
  * On Linux, Hikvision's bundled `libcrypto.so.1.1` / `libssl.so.1.1` live under `hik-openssl/` next to `libhcnetsdk.so`, NOT beside it.
  * `main.cpp` triggers `QSslSocket::supportsSsl()` **before** SDK initialization so Qt binds system OpenSSL 3.
  * `hikvisionConfigureSdkOpenSsl()` preloads `hik-openssl/libcrypto.so.1.1` with `RTLD_LOCAL` and points the SDK at both `.1.1` files via `NET_DVR_SetSDKInitCfg`.
* **Encrypted Stream Support (`streamKey`, BETA)**:
  * Recorders with Hikvision Stream Encryption configured route live view through `HikvisionArchivePlayer::playLive()`, archive playback through `HikvisionArchivePlayer::playAtTime()`, thumbnails through `ThumbnailFetchWorker::fetchFrameSdk()`, and downloads through `HikvisionDownloader`'s on-the-fly `EncryptedTranscodeSession`.
  * All call `hikvisionApplyStreamKey()` (`PlayM4_SetSecretKey`, AES-128, buffer wiped immediately after use).
* **Shared Session Pool ([`HikvisionManager`](../src/hikvisionmanager.h))**:
  * `loginShared()` reuses authenticated `lUserID` sessions across archive players, status polling, and downloads.
  * A background `ptzWorkerLoop` serializes PTZ pan/tilt/zoom commands (`ptzMove`, `ptzZoom`) and `forceIFrame()` calls off the GUI thread.
* **ISAPI Subsystem ([`HikvisionISAPI`](../src/hikvisionisapi.h))**:
  * Performs Digest-authenticated searches for recordings, monthly availability, daily distribution, motion events, recorder retention, NVR clock-drift offset (`queryRecorderClockOffset`), and per-port PTZ capability probing (`ptzCapability`).
  * Automatically falls back to SDK searches when HTTP ISAPI is unavailable or unsupported.

### 3.3. Desktop Integration ([`SystemIntegration`](../src/systemintegration.h))
* **Keep Awake & Prevent Screen Blanking**: Enabled by default (`preventSleep = true`, `preventScreenBlanking = true`).
  * Linux: D-Bus inhibitors (`org.freedesktop.ScreenSaver`, `org.gnome.SessionManager`, `org.freedesktop.PowerManagement.Inhibit`) + `systemd-logind` inhibitor FD. A `QDBusServiceWatcher` tracks registrations/owner changes for all three session-bus services and automatically re-acquires active inhibitors when a desktop service starts late (e.g. during autostart at login) or restarts.
  * Windows: `SetThreadExecutionState`.
* **Start at Login**: XDG `.desktop` autostart entry on Linux (outside Flatpak) or `HKCU\Software\Microsoft\Windows\CurrentVersion\Run` on Windows, launching fullscreen.

### 3.4. Isolated Demo Mode ([`DemoMode`](../src/demomode.h))
* Launching with `--demo` redirects config storage to an OS temp INI file, downloads CC0/public-domain sample feeds asynchronously, and simulates 6 virtual PTZ cameras without touching the user's real configuration.

---

## 4. Memory Management & Garbage Collection

1. **Explicit glibc Memory Purging (`Context::trimMemory()`)**: Calls `malloc_trim(0)` on Linux glibc (guarded with `#if defined(Q_OS_LINUX) && defined(__GLIBC__)`) when closing windows, switching layouts, or leaving fullscreen.
2. **Deferred QML GC**: Heavy modals (`NvrCamerasWindow.qml`, `DownloadDialog.qml`) trigger deferred `gc()` on close.
3. **Bounded Thumbnail & Frame Caches**: `ThumbnailProvider` fetches sequentially on one worker thread and caches active channel snapshots on disk/RAM; `HikvisionArchivePlayer` uses reusable frame buffers and background `YV12ToRGBTask` conversion.
