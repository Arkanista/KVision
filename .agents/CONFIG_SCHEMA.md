# KVision Configuration Schema & Key Dictionary

Configuration uses **`QSettings::IniFormat`** on all platforms:
* **Linux**: `~/.config/KVision/KVision.conf`
* **Windows**: `%APPDATA%\KVision\KVision.ini`
* **Demo Mode (`--demo`)**: Isolated temporary INI under OS temp dir (`DemoMode::demoConfigPath()`)

*(Schema documented as of **v3.3.0-beta.3** on `feat/gpu-decoding-and-remote`.)*

---

## 1. Top-Level & General Settings (`[General]` / Root)

| Key | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `language` | `string` | `"system"` | UI language code (e.g. `"en"`, `"pl"`, or `"system"`). |
| `singleApplication` | `bool` | `true` | Enforce a single main instance per config path. |
| `auxiliaryLimit` | `int` | `1` | Max concurrent auxiliary multi-monitor windows (0–3). |
| `rememberWindowPlacement` | `bool` | `true` | Remember main & auxiliary window positions, monitors, states (`windowed`/`maximized`/`fullscreen`), and open auxiliary windows across restarts. |
| `rememberAuxiliaryLayouts` | `bool` | `true` | Automatically restore each auxiliary window's last loaded camera layout from `[AuxiliaryLayout_<id>]/currentIndex` when reopened or after restart. |
| `openAuxiliaryIds` | `string` | `""` | Comma-separated active auxiliary window IDs (e.g. `"1,2"`) restored automatically on startup when `rememberWindowPlacement == true`. |
| `placementResetEpoch` | `string` | `""` | Timestamp epoch written when resetting window placements so all running main/auxiliary processes reset to the primary monitor simultaneously. |
| `allowSwappingViewports` | `bool` | `true` | Enable drag-and-drop camera swapping between grid tiles. |
| `enableContextMenu` | `bool` | `true` | Master toggle for right-click context menu on camera tiles. |
| `enableRemoveCamera` | `bool` | `true` | Show remove/clear camera item in context menu. |
| `enableRenameCamera` | `bool` | `true` | Show rename camera item in context menu. |
| `enableChangeViewportSettings` | `bool` | `true` | Allow per-viewport settings modal. |
| `enableStreamSelection` | `bool` | `true` | Allow switching between Auto / Main / Sub streams in context menu. |
| `enableVideoFillMenu` | `bool` | `true` | Show Aspect Ratio / Video Fit submenu in context menu. |
| `enableMergeViewports` | `bool` | `true` | Allow merging and splitting viewports from context menu. |
| `enableAddCamera` | `bool` | `true` | Show "Add camera" item in context menu. |
| `lockGridSize` | `bool` | `true` | Lock matrix grid dimensions when switching views. |
| `snapshotPath` | `string` | `""` | Destination folder for snapshots (empty = OS default Pictures). |
| `videoPath` | `string` | `""` | Destination folder for MP4 exports (empty = OS default Videos). |
| `downloadTempMode` | `string` | `"default"` | `"default"` (OS temp) or `"custom"` temporary folder for downloads. |
| `downloadTempPath` | `string` | `""` | Custom temporary download directory when `downloadTempMode == "custom"`. |
| `disableAudio` | `bool` | `false` | Global audio muting toggle. |
| `playbackOffsetSeconds` | `int` | `120` | Default rewind offset (seconds) for Quick Playback / Archive open. |
| `playbackTimelineHours` | `int` | `2` | Visible time span (hours) on the archive timeline bar. |
| `playbackScrubPreview` | `bool` | `true` | Enables live frame preview and JPEG preview caching while dragging the Archive timeline playhead. |
| `quickPlaybackShowMotion` | `bool` | `true` | Shows the 2 px motion-detection lane above the viewport Quick Playback timeline (persisted when toggled). |
| `playbackPreviewWidth` | `int` | `640` | Maximum stored preview frame width in pixels (`160–1920`). |
| `playbackPreviewMemoryMb` | `int` | `64` | Maximum LRU preview cache memory per camera in MB (`8–1024`). |
| `pauseLargeGridsOnArchive` | `bool` | `false` | Pause live view on large grids while Archive Playback window is open. |
| `pauseLargeGridsThreshold` | `int` | `24` | Active camera threshold for `pauseLargeGridsOnArchive`. |
| `enableDiagnosticLogs` | `bool` | `false` | Write FFmpeg & debug logs to `<config_dir>/log/kvision_diagnostic.log`. |
| `checkForUpdatesEnabled` | `bool` | `true` | Enable periodic online update checks (every 12h). |
| `muteUpdateGlow` | `bool` | `false` | Suppress pulsing update-available highlight in UI. |
| `videoFillMode` | `string` | `"stretch"` | Global video fit mode: `"stretch"`, `"fit"`, or `"fill"`. |
| `preventSleep` | `bool` | `true` | Block idle/automatic system suspend while KVision runs. |
| `preventScreenBlanking` | `bool` | `true` | Block screen blanking and screensaver while KVision runs. |
| `videoDecodingMode` | `string` | `"cpu"` | Global decoding mode: `"cpu"` (default, opt-in) or `"auto"` (GPU). |
| `maxGpuStreams` | `int` | `8` | Auto-mode layout camera threshold before staying on CPU. |
| `maxGpuSlots` | `int` | `8` | Hard concurrent GPU decoder slot cap shared across all processes (`1–64`). Runtime changes trigger debounced (300 ms) live viewport rebalancing (upgrading waiting CPU cameras up to the limit / VRAM guard, or releasing excess GPU streams). |
| `allowGpuInAuxiliary` | `bool` | `false` | Allow auxiliary windows on extra monitors to use GPU decoding. |
| `performanceProfile` | `string` | `"normal"` | Performance profile for weaker machines (independent of CPU/GPU decoding): `"normal"`, `"eco"` (skip B-frames, fast CPU decode, configurable `ecoMaxFps` grid cap, `smooth: false`, >960px → 640px grid downscale), or `"ultra_eco"` (keyframes only on grids >4 cameras, CPU fallback for grid VRAM savings, `smooth: false`, >960px → 640px grid downscale). Full quality and smooth scaling restore on fullscreen/1:1/quick playback. |
| `ecoMaxFps` | `int` | `12` | Configurable grid presentation FPS limit used when `performanceProfile == "eco"` (UI presets: `5`, `8`, `10`, `12`, `15`; clamped `5..30` on load). |
| `pauseRenderWhenMinimized` | `bool` | `false` | Independently per window (main or auxiliary), pause video decoding (`QmlAVDemuxer::setVideoPaused`) and frame presentation while the window is minimized, unexposed, or Wayland-throttled (`WindowVisibilityWatcher`); RTSP sockets stay drained and connected until restored. |
| `liveStreamMode` | `string` | `"auto"` | Global stream override for Auto-mode viewports: `"auto"`, `"main"`, or `"sub"`. |
| `updateChannel` | `string` | `""` | Custom update source (empty = default `Arkanista/KVision`). |

---

## 2. View & Viewport Preferences (`[View]` and `[Viewport]`)

| Section | Key | Type | Default | Description |
| :--- | :--- | :--- | :--- | :--- |
| `[View]` | `hideCursorWhenFullScreen` | `bool` | `true` | Auto-hide cursor during inactive fullscreen. |
| `[View]` | `showChannelStatus` | `bool` | `true` | Show connection status badge on tiles. |
| `[View]` | `showCameraInfo` | `bool` | `true` | Display camera name and stream bitrate overlay. |
| `[View]` | `hoverControlIcons` | `bool` | `true` | Show hover action buttons on tiles. |
| `[View]` | `showInfoOnHoverOnly` | `bool` | `false` | Hide camera info badge unless hovered. |
| `[View]` | `showTopBarByDefault` | `bool` | `true` | Keep top navigation bar visible at startup (mutually exclusive with `rememberTopBarPin`). |
| `[View]` | `rememberTopBarPin` | `bool` | `false` | Persist and restore the last top bar pin/unpin state across restarts and synced processes (mutually exclusive with `showTopBarByDefault`). |
| `[View]` | `topBarAutoCollapse` | `bool` | `!showTopBarByDefault` | Last remembered Live top bar auto-collapse state (Main + Auxiliary windows; `true` = auto-hide/unpinned, `false` = pinned), used when `rememberTopBarPin=true`. |
| `[View]` | `archiveTopBarAutoCollapse` | `bool` | `!showTopBarByDefault` | Last remembered Archive (`PlaybackWindow`) top bar auto-collapse state (`true` = auto-hide/unpinned, `false` = pinned), stored independently from Live when `rememberTopBarPin=true`. |
| `[View]` | `topBarOverlapMode` | `string` | `"theme"` | Top bar overlap mode: `"theme"` (follow active theme default), `"overlay"` (float over camera grid), or `"push"` (shrink camera grid proportionally without covering cameras). |
| `[View]` | `theme` | `string` | `"default"` | Active UI theme ID registered in `ThemePresets.js` (`"default"`, `"kvision-grey"`, `"kvision-light"`). Syncs live across main and auxiliary processes. |
| `[View]` | `webUiTheme` | `string` | `"follow"` | LAN WebUI theme ID: `"follow"` (automatically matches `[View]/theme`) or any registered theme ID (`"default"`, `"kvision-grey"`, `"kvision-light"`). |
| `[View]` | `topBarTriggerHeight` | `int` | `12` | Top-edge hover trigger height (px, 1–200) for auto-hidden top bar. |
| `[View]` | `topBarPersistenceMs` | `int` | `500` | Hide delay (ms, 0–10000) after leaving auto-hidden top bar. |
| `[View]` | `topBarBgTransparency` | `int` | `40` | Top bar background transparency percentage. |
| `[View]` | `disableViewportZoomAnimation` | `bool` | `false` | Disable transition animation on viewport zoom/fullscreen. |
| `[View]` | `viewportBadgeFontSize` | `int` | `8` | Font size (pt/px) for viewport overlay badges. |
| `[View]` | `actionBarBgTransparency` | `int` | `20` | Background transparency percentage (`0–100`) for unified viewport action & volume bars in live and archive viewports. |
| `[View]` | `showDecodingDetails` | `bool` | `false` | Show decoding driver and estimated VRAM badge in top-left corner of viewports. |
| `[View]` | `recordersThumbnailsCollapsedDefault` | `bool` | `false` | Default collapsed state for camera thumbnails on the Settings → Recorders page (`false` = expanded by default; toggled by the global Collapse/Expand thumbnails button). |
| `[View]` | `recordersCollapsedThumbnailsJson` | `string` | `"{}"` | JSON map of per-recorder thumbnail collapsed overrides keyed by recorder IP (e.g. `{"192.168.1.100": true}`); missing entries inherit `recordersThumbnailsCollapsedDefault`. |
| `[Viewport]` | `noUnmuteWhenFullScreen` | `bool` | `false` | Do not automatically unmute audio when entering fullscreen. |

---

## 3. NVR Health Monitoring (`[NvrMonitoring]`)

| Key | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `enabled` | `bool` | `true` | Master toggle for background health polling. |
| `checkOffline` | `bool` | `true` | Alert when cameras/channels go offline. |
| `checkCpu` | `bool` | `true` | Alert on high NVR CPU load (>90%). |
| `checkHw` | `bool` | `true` | Alert on NVR hardware faults. |
| `checkHdd` | `bool` | `true` | Alert on S.M.A.R.T. or HDD errors. |
| `checkUnformatted` | `bool` | `true` | Alert on unformatted storage drives. |
| `checkFull` | `bool` | `true` | Alert when HDD is full without overwrite. |
| `mutedRecorders` | `QStringList` | `[]` | Recorder names/IPs with suppressed alerts. |

---

## 3b. LAN Web Remote Control (`[RemoteControl]`)

| Key | Type | Default | Description |
| :--- | :--- | :--- | :--- |
| `enabled` | `bool` | `false` | Master switch for built-in LAN web server (disabled by default). |
| `username` | `string` | `""` | HTTP Digest auth username. |
| `password` | `string` | `""` | Saved password displayed masked in the desktop Remote Control form (with reveal toggle), stored alongside `passwordHash`. |
| `passwordHash` | `string` | `""` | Stored Digest HA1 hash used by the server for HTTP Digest authentication. |
| `port` | `int` | `8787` | Listening port on local/private network interfaces. |
| `useHttps` | `bool` | `true` | Serve over TLS 1.2+ (`true`) or plain HTTP (`false`). |
| `certPath` | `string` | `""` | Custom TLS certificate path (empty = auto-generated self-signed). |
| `keyPath` | `string` | `""` | Custom TLS private key path (empty = auto-generated self-signed). |
| `stationName` | `string` | `""` | Custom workstation name displayed in the web panel header (empty = OS hostname via `QSysInfo::machineHostName()`). |
| `allowPrivateNetworks` | `bool` | `true` | Allow private/local networks (RFC 1918, link-local, ULA). |
| `allowLoopback` | `bool` | `true` | Always allow localhost (`127.0.0.1` / `::1`). |
| `allowedIps` | `string` | `""` | Newline/comma-separated allowlist rules (IP, CIDR, or IPv4 range `A-B`). |
| `blockedIps` | `string` | `""` | Newline/comma-separated blocklist rules (always overrides allow rules). |
| `auditLogRetentionDays` | `int` | `30` | Retention period (days, clamped `1..3650`) for persistent remote access audit logs stored in `remote_audit.jsonl` alongside `KVision.conf`. Intentionally configurable only via the config file (not exposed in the UI). |

---

## 4. Window Placement & Geometry (`[RootWindow]` / `[AuxiliaryWindow_<id>]`)

| Key | Type | Description |
| :--- | :--- | :--- |
| `hasSavedPlacement` | `bool` | Whether a valid window placement snapshot has been recorded. |
| `screenName` | `string` | Target monitor output/display name (`DP-1`, `HDMI-A-1`, `\\.\DISPLAY1`). |
| `screenManufacturer` | `string` | Monitor manufacturer (fallback matching). |
| `screenModel` | `string` | Monitor model (fallback matching). |
| `screenSerial` | `string` | Monitor serial number (highest-priority matching across port changes). |
| `screenIndex` | `int` | Saved screen list index (fallback). |
| `relX`, `relY` | `int` | Saved windowed position relative to target monitor `availableGeometry()`. |
| `x`, `y` | `int` | Saved global windowed coordinates (fallback if intersecting `availableGeometry()`). |
| `width`, `height` | `int` | Saved normal windowed dimensions (never overwritten while maximized/fullscreen/minimized). |
| `windowState` | `string` | `"windowed"`, `"maximized"`, or `"fullscreen"`. |
| `fullScreen` | `bool` | Legacy fullscreen mirror kept in sync with `windowState == "fullscreen"`. |

---

## 5. JSON Schemas for Encapsulated Keys

### `[Hikvision]` $\to$ `recordersJson`
```json
[
  {
    "name": "Warehouse NVR",
    "ip": "192.168.1.100",
    "port": 8000,
    "sdkPort": 8000,
    "httpPort": 80,
    "rtspPort": 554,
    "username": "admin",
    "password": "Password",
    "streamKey": "",
    "disablePtz": false,
    "cameras": [
      {
        "channelId": 1,
        "name": "Gate Entrance",
        "online": true,
        "enabled": true,
        "disabled": false,
        "disablePtz": false,
        "streamType": 0,
        "videoFillMode": ""
      }
    ]
  }
]
```

### `[ViewportsLayoutsCollection]` $\to$ `models`, `groupOrder`, `groupMeta`
```json
[
  {
    "uid": "uuid-or-id",
    "name": "Main 2x2",
    "isNvr": false,
    "nvrIp": "",
    "isNvrPreset": false,
    "groups": [],
    "showUngrouped": true,
    "visible": true,
    "badgeColor": "#00f5d4",
    "videoDecodingMode": "",
    "columns": 2,
    "rows": 2,
    "aspectRatio": "16:9",
    "items": [
      {
        "url": "rtsp://admin:pass@192.168.1.100:554/Streaming/Channels/101",
        "secondaryUrl": "rtsp://admin:pass@192.168.1.100:554/Streaming/Channels/102",
        "rowSpan": 1,
        "columnSpan": 1,
        "savedRowSpan": 1,
        "savedColumnSpan": 1,
        "visible": 0,
        "volume": 0.0,
        "streamMode": 0,
        "videoFillMode": "",
        "noUnmute": false,
        "ignoreGlobalAVFormatOptions": false
      }
    ]
  }
]
```
* `groupOrder`: JSON array of layout group names defining top-bar order.
* `groupMeta`: JSON object mapping group names to display metadata (e.g. badge/color/collapsed state).
