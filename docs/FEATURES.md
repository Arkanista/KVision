[← Back to README](../README.md)

# Detailed Application Features

Complete feature reference for **KVision VMS** through **v3.4.4**.

**Contents**
- [Live View Grid, Layout Tools & Multi-Monitor](#-live-view-grid-layout-tools--multi-monitor)
- [Advanced Image Controls & Zooming](#-advanced-image-controls--zooming)
- [Color Themes & Top Bar Modes](#-color-themes--top-bar-modes)
- [Hikvision NVR/DVR Deep Integration & Health Monitoring](#-hikvision-nvrdvr-deep-integration--health-monitoring)
- [Synchronized Playback Archive](#-synchronized-playback-archive)
- [Snapshot Capture & MP4 Recording Downloader](#-snapshot-capture--mp4-recording-downloader)
- [Hardware (GPU) Video Decoding & Performance Profiles](#-hardware-gpu-video-decoding--performance-profiles)
- [HTTPS Web Remote Control & Security](#-https-web-remote-control--security)
- [Multi-Threaded System Statistics Panel](#-multi-threaded-system-statistics-panel)
- [System Integration, Settings, Shortcuts & Demo Mode](#-system-integration-settings-shortcuts--demo-mode)
- [How Layout Grouping Works](#-how-layout-grouping-works-settings--layout-groups)

---

## 📺 Live View Grid, Layout Tools & Multi-Monitor
* **Camera Assignment (Drag & Drop or Click-to-Add)**: Drag and drop any camera directly from the Recorder camera list or Camera Search window onto any viewport in the Live View grid, or select a viewport and click the **"+" (Add)** button.
* **Viewport Swapping (Drag & Drop or Context Menu)**: Drag any camera tile directly onto another slot in the Live View grid (with a grabbing-hand cursor and visual target highlight) to swap their positions instantly, or use the **"Swap viewports"** option in the right-click context menu.
* **Camera Removal**: Quickly clear/remove a camera stream from any grid viewport using the right-click context menu (**"Remove camera"**) with a safety confirmation dialog.
* **Double-Click to Maximize**: Double-click any camera viewport in the grid to maximize it to full screen. Double-click again to restore the grid layout.
* **Layout & Grid Tools**: Dedicated standalone window and Settings tab for grid resizing (`1×1`–`9×9`), cell merging, **Split Selected Cell**, custom aspect ratios, and Video Fit controls.
* **Individual Viewport Settings**: Customize RTSP transport protocols, volume levels, FFmpeg options, and display properties for each viewport individually via the context menu (**"Change settings"**).
* **Video Fit / Aspect Ratio Controls**: Choose between *Keep aspect ratio*, *Fill / Crop*, and *Stretch* globally, per camera, or per viewport, plus a **Reset viewports** action.
* **Quick Camera Search (`Ctrl+F` / `Ctrl+S`)**: Fast search across all configured recorders with instant drag-and-drop assignment to any viewport.
* **Multi-Monitor & Auxiliary Windows**: Spawn multiple independent auxiliary viewport windows (via the **"New Window"** button or `Ctrl+N` shortcut) to display different camera grid layouts simultaneously across multiple screens or monitors.
* **Real-Time Bidirectional Configuration Sync**: Instantly synchronizes NVR settings, local camera names, and layout collection definitions bidirectionally in real-time between the main window and all open auxiliary windows using `QFileSystemWatcher`. Window positioning and active layout selection indices remain isolated per window via automatic unique window ID allocation.
* **Multi-Monitor Window Placement & Auxiliary View Restoration**: Automatically remembers main and auxiliary window monitors (matched by serial number, output name, model, and index fallback), sizes, positions, states (`fullscreen`, `maximized`, or `windowed` — including Linux Wayland multi-monitor support via `wl_output` anchoring), open auxiliary windows, and the last loaded camera view in each auxiliary window (`rememberAuxiliaryLayouts`), with Settings toggles and a **Reset window positions to default** button.

---

## 🔍 Advanced Image Controls & Zooming
* **Interactive Viewport Zooming (Region Selection)**: Enter zoom mode by clicking the magnifying glass icon on any viewport. Click and drag a rectangular marquee over the video stream to crop and zoom into that specific region. Click the icon again to reset the zoom.
* **Proportional Zoom Selection**: Hold the `Shift` key while drawing the zoom rectangle to lock the selection to a 16:9 aspect ratio, preventing distorted crops.
* **Pan Zoom**: Click and hold the middle mouse button (scroll wheel) and drag to freely pan the zoomed-in video stream around the viewport.
* **1:1 Pixel Mapping Mode**: View camera streams in their native pixel-to-pixel resolution without any scaling distortion.
* **Mouse Wheel Zoom (Fullscreen)**: Scale the stream dynamically in fullscreen mode by holding the `Ctrl` key and scrolling the mouse wheel.

---

## 🎨 Color Themes & Top Bar Modes
* **5 Built-in Color Themes**: Switch live — without restarting — between **KVision Dark**, **KVision Grey**, **KVision Light**, **Cloud Dark**, and **Cloud Light** under **Settings → Color Themes**, complete with a live palette preview and matching modal dialogs (`Viewport Settings`, `Recorder Status`, `Layout Tools`).
* **Synchronized WebUI Theming**: The built-in HTTPS Web Remote Control panel can follow the desktop theme automatically or use an independent theme selection.
* **Overlay & Push Top Bar Modes**: Choose between **Overlay** (the bar floats over the video grid), **Push** (smoothly shrinks the camera grid proportionally as the bar slides down so top-row cameras are never covered), or follow the selected theme's default. Applied consistently across Main, Auxiliary, and Archive windows.
* **Remember Top Bar Pin State**: Optionally persist and restore the last top bar pin/unpin state across restarts (mutually exclusive with **Show top bar by default when opening window**). Live (Main + Auxiliary windows) and Archive Playback remember and toggle their pin states independently.
* **Docked vs. Full-Width Cloud Top Bar**: Auto-collapsing docked bar with adjustable background transparency (`0%–100%`) in KVision themes, or an edge-to-edge full-width opaque navigation bar with an integrated 3×3 grid size selector and overflow menu in Cloud themes. Both layouts include a direct **Download** shortcut and a **Back to live view** button inside Settings.

---

## 🔌 Hikvision NVR/DVR Deep Integration & Health Monitoring
* **Auto-Discovery (ISAPI + Hybrid SDK Fallback)**: Enter your NVR/DVR IP or hostname and credentials to automatically discover and list all active camera channels (analog BNC/coax channels on Hybrid DVRs and IP channels via `NET_DVR_GET_IPPARACFG_V40` when HTTP ISAPI is unavailable).
* **Built-in TCP Port Reachability & SDK Login Verifier**: Click **"Test Ports"** inside NVR Settings to run concurrent TCP connectivity probes for the **SDK** (`8000`), **RTSP** (`554`), and **HTTP** (`80`) ports with latency measurements (ms) and per-port guidance, plus a single-shot **Hikvision SDK Login check** (reusing an active session when credentials match, or performing one standalone login/logout probe and reporting exact SDK error codes such as invalid credentials, account lockout, or connection timeout). Viewports also display explicit OSD diagnostics when Live View fails due to an unreachable RTSP port.
* **Remote Recorder (WAN / NAT) Mode**: Dedicated per-recorder toggle for remote sites accessed over the Internet/VPN/NAT. Enabling it automatically enforces **RTSP over TCP**, extends FFmpeg probe buffers and timeouts (`3s` analyzeduration, `2 MB` probesize, `15s` socket timeout, `20s` demuxer timeout without `nobuffer`), uses Sub-Stream (`02`) in multi-camera grids and seamlessly switches to Main Stream (`01`) when enlarged or in `1x1` view (unless Sub-Stream is manually forced), staggers multi-camera startup, applies exponential reconnect backoff, and locks manual viewport FFmpeg overrides so global LAN defaults cannot break WAN streams.
* **Encrypted Hikvision Streams (Stream Encryption Key)**: Supports decrypting encrypted Hikvision streams across live view, archive playback, thumbnails, and on-the-fly MP4 exports when the recorder's stream verification key is configured.
* **Redesigned Recorders Manager**: At-a-glance recorder cards displaying connection status, clickable camera count (opening the full camera list), encryption indicator, thumbnail generation progress, and a 2-row live camera preview thumbnail grid. Supports **animated push-aside drag-and-drop reordering**, **collapsible thumbnails** (globally or per recorder, persisted across restarts), and responsive Add/Edit form placement.
* **NVR Health Status Monitoring**: Background connectivity monitoring with a live top-bar status indicator, detailed **Recorder Status** dialog, manual **Check now** refresh, and per-recorder alert muting.
* **Automatic NVR Preset Grid & Restore View**: Click **"Generate Grid"** in the recorders panel to automatically generate a tailored viewport layout (preset) mapping all discovered cameras to an optimal grid size, or use one-click **Restore NVR view** in Recorder Settings.
* **Dynamic Quality Selection & Stream Recovery**: Manually toggle between **Main Stream** (high resolution) and **Sub Stream** (low bandwidth/CPU load) for any viewport via the context menu, with tightened reconnection and recovery during SUB/MAIN switches.
* **Local Camera Renaming (Custom Names)**: Click the edit icon (pencil) on a camera tile in the recorder channel list to set a local custom name reflected immediately on tiles, live players, and the playback timeline without altering the physical NVR device. Can be reset to the NVR default at any time.
* **Disable Inactive Channels**: Toggle unused DVR/NVR channels individually or in bulk in the recorder camera list so they stay hidden from the Archive Playback sidebar (skipping unnecessary retention/motion lookups), Camera Search, thumbnail generation, and NVR preset grid generation, while preserving custom settings across re-discovery.
* **PTZ Pan / Tilt / Zoom Control**: Automatically detects PTZ-capable Hikvision channels via ISAPI (per IP and HTTP port) and displays a responsive, draggable 8-direction D-pad overlay with speed control (`1–7`), optical zoom (`+` / `−`), arrow-key navigation, fail-safe movement stop, and quick per-recorder / per-camera PTZ disable toggles for fixed analog channels (with interactive virtual PTZ simulation in `--demo` mode).

---

## ⏱️ Synchronized Playback Archive
* **Multi-Camera Synchronization**: Play back archived video recordings from multiple Hikvision recorders/cameras simultaneously in perfect time synchronization.
* **Automatic Per-NVR Clock Drift Compensation**: Automatically measures each NVR's clock offset (SDK `NET_DVR_GET_TIMECFG` with ISAPI `/ISAPI/System/time` fallback) so Archive and Quick Playback timelines stay aligned with PC time while seeks and downloads translate accurately back to each NVR's clock.
* **Drag & Drop Archive Layout**: Drag cameras from the archive sidebar onto any player slot (including empty slots) without interrupting already playing streams, or drag between player slots in the grid to rearrange and swap views.
* **Classic Motion Detection Timeline Markers (`#ffe600`)**: Displays a thin bright neon-yellow (`#ffe600`) line directly above recording bars in both the **Archive Playback** timeline and the **30-minute Quick Playback** timeline. Supports all Hikvision NVR recording modes (24/7 continuous + motion events via SDK `NET_DVR_FindFileByEvent_V40` / ISAPI fallback, motion-only recording with zero extra queries, and mixed schedules), automatically pre-checks and caches disabled/unsupported channels (`NET_DVR_GET_PICCFG_V40`), and provides a toolbar toggle button to show or hide motion markers.
* **Archive Sidebar Motion Badges & Recorder Retention Pills**: Expanding a recorder in the Archive sidebar lazily checks its channels in the background and shows a yellow motion badge next to channels with active classic motion detection, while collapsible recorder headers show a compact retention pill (calculated from the median of sampled channels so single stale clips never skew recorder retention) with a full earliest-recording tooltip on hover.
* **Color-Coded Multi-Camera Viewports & Calendar Dots**: Each loaded Archive viewport is framed with a 1 px border matching its timeline bar color. The Archive calendar fetches monthly availability for all loaded cameras, marks available days with per-camera colored dots under each date, and summarizes retention duration and the earliest recording timestamp per camera in the calendar header.
* **Interactive Timeline, Playhead Dragging & Time Jump**: Drag the timeline horizontally to navigate through time, grab and drag the red playhead indicator directly (including across midnight), jump immediately to any `HH:mm` time via the toolbar input, or scale smoothly with the mouse wheel (from a 7-day view down to 30-minute resolution). Crossing midnight (`00:00`) dynamically pre-fetches and repaints visible days across all loaded cameras with smooth debounced scrolling.
* **Live Picture While Dragging**: Dragging the red playhead shows the picture at that time on every loaded camera, displaying cached JPEG previews (roughly one per second of watched footage) immediately while the recorder delivers the decoded frame. KVision moves within the open recording via `NET_DVR_PLAYSETTIME` when the recorder supports it and automatically falls back to reopening the recording per position when it does not. Preview display, frame width (`160–1920 px`), and per-camera cache memory (`8–1024 MB`) are configurable under *Settings → Playback*. Note: responsiveness on uncached footage depends on NVR seek latency and keyframe intervals — your results may vary when using mechanical drives in NVRs (cached frames remain instant, and live preview can be disabled anytime).
* **Gliding Timeline**: The timeline keeps gliding with momentum after a drag release, zooms smoothly in small steps (ideal for touchpads), scrolls horizontally with a touchpad or `Shift` + mouse wheel, and auto-pans while the playhead is held near the left or right edge.
* **Fast Footage Availability Cache**: Monthly calendar lookups use fast ISAPI `dailyDistribution` / SDK `NET_DVR_GET_MONTHLY_RECORD_DISTRIBUTION` (with `byQuickSearch=1` fallback), while recording bars coalesce only NVR file-split seams (`<= 2 s`) so real recording gaps remain clearly visible.
* **Timeline Auto-Follow & Manual Re-Center**: The timeline automatically scrolls to keep the red playback indicator centered, pausing intelligently when dragged manually. Click **"Center"** to snap back instantly.
* **Quick Playback**: Click the archive icon next to a camera or recorder in Live View to immediately inspect the last 30 minutes of footage in a rounded, floating bar (2 px viewport margin) with a centered drag grip to move it vertically and reveal anything underneath (double-click to snap back to the bottom). Includes a `-6 h..+2 h` availability search (with one-time `-24 h..+2 h` fallback retry for extra-long continuous chunks), a dedicated 2 px theme-colored motion-detection lane above the timeline with a persisted toggle button (displaying a crossed-out icon when motion detection is disabled or unavailable, or click-to-retry on load failure), live scrubbing preview and cached frames while dragging the slider — controlled by the same *Settings → Playback* options — an editable `HH:mm:ss` time input validated against the visible 30-minute range, one-click buttons to open the camera in **Archive Playback (1×1)** at the current playhead time or open the **Download** dialog pre-selected for that camera only, and a high-contrast red close pill.
* **Pause Large Live Grids While Archive Is Open**: Optionally pause live view streams automatically when opening Archive Playback on layouts with at least a configurable number of active cameras (`1–64`), freeing CPU/GPU and network bandwidth until Archive is closed.

---

## 📸 Snapshot Capture & MP4 Recording Downloader

### Snapshot Capture & Path Configuration
* **Instant Snapshot Capturing**: Take high-quality, virtually lossless snapshots (JPEG format, quality 98) directly from any active viewport in both Live View and Playback Archive.
* **Camera Icon Overlay**: Viewports feature a subtle camera overlay icon in the toolbar. Clicking it flashes the icon orange (`#ff7a00`) for exactly 1 second to confirm successful capture.
* **High-Resolution Archive Captures**: Playback snapshots are captured at the stream's full native source resolution directly from the decoded frame buffer in memory, bypassing any display scaling or window size constraints.
* **Custom Paths Configuration**: Configure default storage paths for snapshots (`~/Obrazy/CCTV` by default) and downloaded videos (`~/Wideo/CCTV` by default) inside the **"Saving"** section of the Settings panel.
* **Native Directory Browser**: Click the `...` browser buttons to open a native directory selector opening at the folder currently shown in the text input, falling back to `~/` if empty or non-existent.

### Direct MP4 Downloader
* **Simultaneous Multi-Camera Export**: Export archived footage segments simultaneously for multiple selected cameras directly to local MP4 files using themed rounded cards, per-camera color stripes, aligned output path rows, and consistent controls.
* **Direct Top-Bar Shortcut & Quick Presets**: Open the downloader directly from the top bar in every theme, pick exact start/end times or click quick duration presets (`+15m`, `+30m`, `+1h`, `+2h`) with a live duration badge and one-click **Select all / Deselect** channel controls.
* **Custom Temporary Folder & Progress Tracking**: Configure a custom temporary download folder in Settings and track real-time progress with download bandwidth reflected in the System Statistics panel.

---

## ⚡ Hardware (GPU) Video Decoding & Performance Profiles
* **Opt-in GPU Video Decoding**: Hardware decoding (**VA-API** on Linux; **D3D11VA / DXVA2 / NVDEC** on Windows) configurable globally, per layout, and for auxiliary windows — disabled by default for maximum compatibility.
* **Automatic Safety Guards & Dynamic Rebalancing**: Built-in VRAM/RAM safety thresholds with automatic CPU fallback, freeze-free live switching, dynamic slot rebalancing, and per-viewport decoding badges showing active hardware/software paths.
* **Performance Profiles (`Normal` / `Eco` / `Ultra-Eco`)**: Switch between full-FPS **Normal** mode, **Eco** mode (configurable `5/8/10/12/15 FPS` cap and smart high-res grid downscaling), and **Ultra-Eco** (keyframes-only) for dense multi-camera walls.
* **Pause on Minimize**: Automatically pauses per-window decoding and rendering when a window is minimized (supported on Windows, X11, and Wayland).

---

## 🌐 HTTPS Web Remote Control & Security
* **Disabled by Default & Encrypted**: Opt-in LAN **HTTPS (TLS)** control panel with auto-generated self-signed certificate (or custom `.crt`/`.key` paths) and optional HTTP LAN-only mode, protected by HTTP Digest authentication (salted hash only).
* **Default-Deny IP/CIDR Access Control**: Desktop-only allowlist/blocklist (`IP`, `CIDR`, ranges, LAN/RFC 1918 & localhost toggles) enforced before TLS handshake.
* **30-Day Read-Only Audit Log**: Logs remote logins, actions, blocked IPs, and system events — searchable and filterable in both desktop Settings and WebUI across all 23 supported languages.
* **Full-Viewport Live Grid Preview**: On-demand snapshot grid capture supporting up to `9×9` (81 cameras) with preserved layout aspect ratios, video fit modes, and optional badge hiding.
* **Backup Manager & Safe Export/Import**: Discovers systemd backups and `KVision.conf.bak`, creates/restores backups locally with mandatory pre-restore/pre-import safety backups and double confirmation, and enforces HTTPS-only downloads (sanitized without passwords or full export with warning).
* **Remote Window, NVR & Diagnostics Controls**: Open/close auxiliary windows, trigger a 3-second **Identify Monitors** overlay (`MAIN` / `#1` / `#2`), view labeled active main and auxiliary views with enabled/active/quick-playback/error camera counts inside matching accent-framed panels, consistent highlighted **Close** buttons and built-in SVG icons across every theme, monitor NVR status and mute alerts, toggle/download live diagnostic logs, set workstation name, and configure a custom update channel.
* **Headless SSH / Console Control**: Configure and toggle the WebUI or start/stop KVision remotely without a display server — see **[Headless CLI & Remote Control](CLI_AND_REMOTE.md)**.

---

## 📊 Multi-Threaded System Statistics Panel
* **Slide-Out Overlay**: Hover and slide the left edge of the screen to reveal a diagnostic monitoring overlay.
* **Metrics Tracked**:
  * **CPU & RAM**: Total system CPU load (%) and dual-line charts tracking memory consumed by `kvision` and its download subprocesses.
  * **GPU & VRAM**: Core graphics card utilization and video memory usage via dual-line charts supporting NVIDIA (`nvidia-smi`) as well as integrated GPUs.
  * **Network Bandwidth**: Live download speed aggregated from all active video players and download subprocesses.
* **Pin Feature**: Click the pin icon to keep the stats panel locked open, or let it slide away automatically.
* **Stutter-Free Video Rendering**: Calculations run on a separate thread (`StatsWorker`) to guarantee zero dropped frames during 60 FPS video rendering.

---

## 🛠️ System Integration, Settings, Shortcuts & Demo Mode
* **Keep System Awake & Prevent Screen Blanking**: Cross-platform sleep/screen-blanking inhibitor (Windows and Linux/Flatpak D-Bus with automatic recovery after desktop shell/compositor restarts).
* **Autostart, Fullscreen Launch & Close Confirmation**: Optional autostart on login, start-in-fullscreen mode, and quit confirmation dialog to prevent accidental exits.
* **Multilingual UI & In-App User Manual**: Live language switching across **23 UI languages** (English plus 22 translations) and a built-in Markdown User Manual viewer (`InstructionsWindow`) with localized tables of contents.
* **Cross-Platform Settings Import / Export**: Dedicated **Import / Export** tab allowing one-click backup and migration of configuration files (`*.conf` / `*.ini`) between Linux (`~/.config/KVision/KVision.conf`) and Windows (`%APPDATA%\KVision\KVision.ini`), with automatic OS path adaptation and pre-import safety backups.
* **Custom Layout Presets**: Create custom layout presets with configurable row and column counts (e.g., 2x2, 3x3, 4x4) and custom badge colors.
* **Global Keyboard Shortcuts**:
  * `F11`: Toggle fullscreen.
  * `M`: Mute/unmute active viewport audio.
  * `Ctrl + N`: Open a new auxiliary window.
  * `Ctrl + F` / `Ctrl + S`: Open Quick Camera Search.
  * `Alt + Left` / `Alt + Right`: Switch layouts.
  * `Alt + 1` to `Alt + 9`: Instant preset switching.
  * `Esc`: Close secondary windows.
  * `Ctrl + Q`: Quit KVision.
* **Interactive Demo Mode (`kvision --demo`)**: Launch an isolated demo environment with sample camera scenes and interactive virtual PTZ simulation without modifying your real configuration.

---

## 🗂️ How Layout Grouping Works (`Settings → Layout Groups`)
When managing multiple NVRs, locations, or custom camera grids, **Layout Groups** keep the top toolbar clean while keeping your live video streams running without interruption:

1. **Create, Rename & Keep Groups Persistently**:
   * Open **Options → Layout Groups** (below **Presets**), enter a group name, and click **Create group** (or press **Enter**).
   * Click any group title field to rename it inline (`Enter` saves immediately).
   * Empty groups stay visible persistently until you explicitly delete them via the trash icon, or dissolve all groups at once with **Ungroup all** (all underlying layouts remain untouched).
2. **Assign Layouts, Dual Shortcut Mode & Hidden Layouts**:
   * Every **Custom Layout**, **NVR View**, and **NVR Grid** can be assigned to **one or multiple groups** at the same time from either a group card or the **All Layouts** list below.
   * Turn on **Show also as ungrouped** next to a grouped layout if you also want a standalone shortcut button directly on the top bar alongside the group.
   * Toggle **Visible** on any layout (or manage inactive views inside the default-collapsed **Hidden layouts** subsection) — hidden layouts are omitted from the top bar without losing their assigned slot or group membership.
3. **Collapsed Pills vs. Expanded Group Containers**:
   * **Collapsed**: Appears as a compact pill matching the height of regular view buttons, showing the recorder/network icon and uppercase group title. If any layout inside the group is active, the pill highlights in cyan and shows the **active inner view name as a smaller subtitle** below the group title.
   * **Expanded**: Click the collapsed pill to smoothly open a titled frame containing the group's view buttons; click the `▾` header chevron to collapse it manually.
4. **Pinning & Auto-Collapse Behavior**:
   * The **Pin** icon on the top-bar group title bar stays synced live with the **Collapsed by default** switch in **Layout Groups**:
     * **Pinned open (vertical cyan pin / Collapsed by default OFF)**: Stays expanded until collapsed manually or unpinned.
     * **Default-collapsed (tilted grey pin / Collapsed by default ON)**: Automatically collapses as soon as you click outside the group, move the cursor off the top bar, hide the top bar, or expand another default-collapsed group.
5. **Drag-and-Drop Ordering & Line-Break Separators (`↵`)**:
   * Drag view rows vertically in **Presets**, or drag group cards, group members, and chips inside **Main top bar sequence** with smooth push-aside animations to set the exact left-to-right top-bar layout — live camera streams keep running smoothly during reorders (`holdActiveDuringMove`).
   * Insert **Line break (`↵`)** separators to split rows neatly: collapsed group pills stay inline on the same row, while expanded groups trigger clean row breaks around the separator. All groups, pins, visibility flags, and ordering sync live to **Auxiliary (`New Window`)** monitors.
