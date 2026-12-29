[← Back to README](../README.md)

# Detailed Application Features

## 📺 Live View Grid & Viewport Interactions
* **Camera Assignment (Drag & Drop or Click-to-Add)**: Drag and drop any camera directly from the Recorder camera list or Camera Search window onto any viewport in the Live View grid, or select a viewport and click the **"+" (Add)** button.
* **Viewport Swapping (Drag & Drop or Context Menu)**: Drag any camera tile directly onto another slot in the Live View grid (with a grabbing-hand cursor and visual target highlight) to swap their positions instantly, or use the **"Swap viewports"** option in the right-click context menu.
* **Camera Removal**: Quickly clear/remove a camera stream from any grid viewport using the right-click context menu (**"Remove camera"**) with a safety confirmation dialog.
* **Double-Click to Maximize**: Double-click any camera viewport in the grid to maximize it to full screen. Double-click again to restore the grid layout.
* **Individual Viewport Settings**: Customize RTSP transport protocols, volume levels, and display properties for each viewport individually via the context menu (**"Change settings"**).
* **Video Fit / Aspect Ratio Controls**: Choose between *Keep aspect ratio*, *Fill / Crop*, and *Stretch* globally, per camera, or per viewport.
* **Multi-Monitor & Auxiliary Windows**: Spawn multiple independent auxiliary viewport windows (via the **"New Window"** button or `Ctrl+N` shortcut) to display different camera grid layouts simultaneously across multiple screens or monitors.
* **Real-Time Bidirectional Configuration Sync**: Instantly synchronizes NVR settings, local camera names, and layouts collection definitions bidirectionally in real-time between the main window and all open auxiliary windows using high-performance file watching (`QFileSystemWatcher`). Window positioning and active layout selection indices remain strictly isolated per window via dynamic, automatic unique window ID allocation.

---

## 🔍 Advanced Image Controls & Zooming
* **Interactive Viewport Zooming (Region Selection)**: Enter zoom mode by clicking the magnifying glass icon on any viewport. Click and drag a rectangular marquee over the video stream to crop and zoom into that specific region. Click the icon again to reset the zoom.
* **Proportional Zoom Selection**: Hold the `Shift` key while drawing the zoom rectangle to lock the selection to a 16:9 aspect ratio, preventing distorted crops.
* **Pan Zoom**: Click and hold the middle mouse button (scroll wheel) and drag to freely pan the zoomed-in video stream around the viewport.
* **1:1 Pixel Mapping Mode**: View camera streams in their native pixel-to-pixel resolution without any scaling distortion.
* **Mouse Wheel Zoom (Fullscreen)**: Scale the stream dynamically in fullscreen mode by holding the `Ctrl` key and scrolling the mouse wheel.

---

## 🔌 Hikvision NVR/DVR Deep Integration
* **Auto-Discovery (ISAPI + Hybrid SDK Fallback)**: Enter your NVR/DVR IP or hostname and credentials to automatically discover and list all active camera channels (analog BNC/coax channels on Hybrid DVRs and IP channels via `NET_DVR_GET_IPPARACFG_V40` when HTTP ISAPI is unavailable).
* **Built-in TCP Port Reachability Verifier**: Click **"Test Ports"** inside NVR Settings to run concurrent TCP connectivity probes for the **SDK** (`8000`), **RTSP** (`554`), and **HTTP** (`80`) ports with latency measurements (ms) and per-port guidance. Viewports also display explicit OSD diagnostics when Live View fails due to an unreachable RTSP port.
* **Remote Recorder (WAN / NAT) Mode**: Dedicated per-recorder toggle for remote sites accessed over the Internet/VPN/NAT. Enabling it automatically enforces **RTSP over TCP**, extends FFmpeg probe buffers and timeouts (`3s` analyzeduration, `2 MB` probesize, `15s` socket timeout, `20s` demuxer timeout without `nobuffer`), uses Sub-Stream (`02`) in multi-camera grids and seamlessly switches to Main Stream (`01`) when enlarged or in `1x1` view (unless Sub-Stream is manually forced), staggers multi-camera startup, applies exponential reconnect backoff, and locks manual viewport FFmpeg overrides so global LAN defaults cannot break WAN streams.
* **Encrypted Hikvision Streams (Stream Encryption Key)**: Supports decrypting encrypted Hikvision streams across live view, archive playback, thumbnails, and on-the-fly MP4 exports when the recorder's stream key is configured.
* **Automatic NVR Preset Grid**: Click **"Generate Grid"** in the recorders panel to automatically generate a tailored viewport layout (preset) mapping all discovered cameras to an optimal grid size.
* **Dynamic Quality Selection**: Manually toggle between **Main Stream** (high resolution) and **Sub Stream** (low bandwidth/CPU load) for any viewport via the context menu to save system resources and network bandwidth.
* **Local Camera Renaming (Custom Names)**: Clicking the edit icon (pencil) on a camera tile in the recorder channel list allows setting a custom, local name for that camera. The name update is immediately reflected on the tile, live players, and playback timeline. Custom names are saved locally in the settings JSON and do not alter the physical NVR device. The custom name can be reset to the NVR default at any time.
* **Disable Inactive Channels**: Toggle unused DVR/NVR channels individually or in bulk in the recorder camera list so they stay hidden from the Archive Playback sidebar (skipping unnecessary retention/motion lookups), Camera Search, thumbnail generation, and NVR preset grid generation, while preserving your custom settings across re-discovery.
* **Animated Reordering & Collapsible Recorder Thumbnails**: Drag and drop recorders with smooth animated push-aside reordering, and collapse or expand camera thumbnails globally or per recorder (persisted across restarts).
* **PTZ Pan / Tilt / Zoom Control**: Automatically detects PTZ-capable Hikvision channels via ISAPI (per IP and HTTP port) and displays a responsive, draggable 8-direction D-pad overlay with speed control (`1–7`), optical zoom (`+` / `−`), arrow-key navigation, fail-safe movement stop, and quick per-recorder / per-camera PTZ disable toggles for fixed analog channels (with interactive virtual PTZ simulation in `--demo` mode).

---

## ⏱️ Synchronized Playback Archive
* **Multi-Camera Synchronization**: Play back archived video recordings from multiple Hikvision recorders/cameras simultaneously in perfect time synchronization.
* **Drag & Drop Archive Layout**: Drag cameras from the archive sidebar onto any player slot (including empty slots) without interrupting already playing streams, or drag between player slots in the grid to rearrange and swap views.
* **Classic Motion Detection Timeline Markers (`#ffe600`)**: Displays a thin bright neon-yellow (`#ffe600`) line directly above recording bars in both the **Archive Playback** timeline and the **30-minute Quick Playback** timeline. Supports all Hikvision NVR recording modes (24/7 continuous + motion events via SDK `NET_DVR_FindFileByEvent_V40` / ISAPI fallback, motion-only recording with zero extra queries, and mixed schedules), automatically pre-checks and caches disabled/unsupported channels (`NET_DVR_GET_PICCFG_V40`) to avoid wasted requests, and provides a toolbar toggle button to show or hide motion markers.
* **Archive Sidebar Motion Badges & Recorder Retention Pills**: Expanding a recorder in the Archive sidebar lazily checks its channels in the background and shows a yellow motion badge next to channels with active classic motion detection, while collapsible recorder headers show a compact retention pill (calculated from the median of sampled channels so single stale clips never skew recorder retention) with a full earliest-recording tooltip on hover.
* **Color-Coded Multi-Camera Viewports & Calendar Dots**: Each loaded Archive viewport is framed with a 1 px border matching its timeline bar color. The Archive calendar fetches monthly availability for all loaded cameras, marks available days with per-camera colored dots under each date, and summarizes retention duration and the earliest recording timestamp per camera in the calendar header.
* **Interactive Timeline, Playhead Dragging & Time Jump**: Drag the timeline horizontally to navigate through time, grab and drag the red playhead indicator directly (including across midnight), jump immediately to any `HH:mm` time via the toolbar input, or scale smoothly with the mouse wheel (from a 7-day view down to 30-minute resolution). Crossing midnight (`00:00`) dynamically pre-fetches and repaints visible days across all loaded cameras with smooth debounced scrolling.
* **Fast Footage Availability Cache**: Monthly calendar lookups use fast ISAPI `dailyDistribution` / SDK `NET_DVR_GET_MONTHLY_RECORD_DISTRIBUTION` (with `byQuickSearch=1` fallback), while recording bars coalesce only NVR file-split seams (`<= 2 s`) so real recording gaps remain clearly visible.
* **Timeline Auto-Follow**: The timeline view automatically scrolls to keep the red playback indicator centered, pausing intelligently when the user drags the timeline manually.
* **Manual Re-Center**: Click the **"Center"** button to instantly snap the timeline back to center around the active playback indicator.
* **Quick Playback**: Click the archive icon next to a camera or recorder in Live View to immediately inspect the last 30 minutes of footage (with recording and motion markers and a high-contrast red close pill).

---

## 📸 Snapshot Capture & Path Configuration
* **Instant Snapshot Capturing**: Take high-quality, virtually lossless snapshots (JPEG format, quality 98) directly from any active viewport in both Live View and Playback Archive.
* **Camera Icon Overlay**: Viewports feature a subtle camera overlay icon in the toolbar. Clicking it flashes the icon orange (`#ff7a00`) for exactly 1 second to confirm successful capture.
* **High-Resolution Archive Captures**: Playback snapshots are captured at the stream's full native source resolution directly from the decoded frame buffer in memory, bypassing any display scaling or window size constraints.
* **Custom Paths Configuration**: Configure default storage paths for snapshots (`~/Obrazy/CCTV` by default) and downloaded videos (`~/Wideo/CCTV` by default) inside the **"Saving" ("Zapis")** section of the Settings panel.
* **Native KDE Directory Browser**: Click the `...` browser buttons to open a native-style KDE directory selector. The dialog opens precisely at the folder currently shown in the text input, falling back to the user's home folder (`~/`) if the field is empty or points to a non-existent path.

---

## 📥 Archive Recording Downloader
* **Direct MP4 Downloader**: Export archived footage segments simultaneously for multiple selected cameras directly to local MP4 files using unified rounded cards, per-camera color stripes, aligned output path rows, and consistent `CctvButton` controls.
* **Flexible Timeframe Range & Presets**: Pick exact start/end times or click quick duration presets (`+15m`, `+30m`, `+1h`, `+2h`) with a live duration badge and one-click **Select all / Deselect** channel controls.
* **Visual Progress Bar**: Track the download process in real-time, with download bandwidth correctly accounted for in the System Statistics panel.

---

## 📊 Multi-Threaded System Statistics Panel
* **Slide-Out Overlay**: Hover and slide the left edge of the screen to reveal a diagnostic monitoring overlay.
* **Metrics Tracked**:
  * **CPU & RAM**: Total system CPU load (%) and the memory consumed by `kvision` and its download subprocesses.
  * **GPU & VRAM**: Core graphics card utilization and video memory usage (real-time XML parsing of `nvidia-smi` data, filtering only relevant process allocations).
  * **Network Bandwidth**: Live download speed aggregated from all active video players and download subprocesses.
* **Pin Feature**: Click the pin icon to keep the stats panel locked open, or let it slide away automatically.
* **Stutter-Free Video Rendering**: Calculations are performed on a separate thread (`StatsWorker`) to guarantee zero frames are dropped during 60 FPS video rendering.

---

## 🛠️ Global Application Settings, Themes & UI
* **5 Built-in Color Themes**: Switch live between **KVision Dark**, **KVision Grey**, **KVision Light**, **Cloud Dark**, and **Cloud Light** (including matching Web Remote Control theming) under **Settings → Color Themes**.
* **Auto-Collapsing Top Bar & Adjustable Transparency**: Choose between docked and full-width top bar modes; auto-collapses when the mouse leaves its boundary to maximize video workspace (toggleable via Settings or the top-bar pin icon). For KVision themes, top bar background transparency can be tuned (`0%–100%`) in **Interface Settings**.
* **View Groups & Collapsible Top Bar Organization**: Organize custom views and NVR grid buttons into named collapsible groups in **Settings → Layout Groups**, reorder buttons and groups cleanly via animated drag-and-drop, insert line-break separators (`↵`) between expanded rows, pin open or default-collapse individual groups directly from their title bar, and keep the active inner view subtitle visible right on collapsed group pills.
* **Performance Profiles & GPU Decoding**: Opt-in hardware (GPU) decoding globally, per layout, and for auxiliary windows with VRAM/RAM safety guards, plus **Normal**, **Eco**, and **Ultra-Eco** performance profiles and pause-on-minimize support.
* **HTTPS Web Remote Control**: Disabled-by-default LAN HTTPS control panel with live grid preview, on-demand frame capture, backup manager, NVR health status, IP/CIDR access control, and a read-only audit log (also manageable via [Headless CLI](CLI_AND_REMOTE.md)).
* **Top Bar Controls**: Compact layout controls on the top bar: fullscreen button, window minimize button, grid locking switch, options, and a hamburger menu for advanced options.
* **Close Confirmation**: Intercepts both system window close buttons and exit button actions, requesting confirmation before quitting.
* **Custom Layout Presets**: Create custom layout presets with configurable row and column counts (e.g., 2x2, 3x3, 4x4).
* **Global Shortcuts**: Complete control via keyboard hotkeys:
  * `F11`: Toggle fullscreen.
  * `M`: Mute/unmute active viewport audio.
  * `Alt + Left` / `Alt + Right`: Switch layouts.
  * `Alt + 1` to `Alt + 9`: Instant preset switching.
* **Pause Large Live Grids While Archive Is Open**: Optionally pause live view streams automatically when opening Archive Playback on layouts with at least a configurable number of active cameras (`1–64`), freeing CPU/GPU and network bandwidth until Archive is closed.
* **Multilingual UI**: Live language switching with 23 available UI languages (English plus 22 translations).
* **Cross-Platform Settings Import / Export**: Dedicated **Import / Export** tab in the side panel (below Settings) allowing one-click backup and migration of configuration files (`*.conf` / `*.ini`) between Linux (`~/.config/KVision/KVision.conf`) and Windows (`%APPDATA%\KVision\KVision.ini`), with automatic OS path adaptation for snapshot and video directories.
* **Multi-Monitor Window Placement & Auxiliary View Restoration**: Automatically remembers main and auxiliary window monitors (matched by serial number, output name, model, and index fallback), sizes, positions, states (`fullscreen`, `maximized`, or `windowed` — including Linux Wayland multi-monitor support via `wl_output` anchoring), open auxiliary windows, and the last loaded camera view in each auxiliary window (`rememberAuxiliaryLayouts`), with Settings toggles and a **Reset window positions to default** button.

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
