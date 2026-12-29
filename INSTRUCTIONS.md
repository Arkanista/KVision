# User Manual for KVision

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Support KVision:** If you find this software useful and enjoy using it, you can support its development by [buying me a coffee](https://buymeacoffee.com/arkanis)! ☕

> [!NOTE]
> This instruction manual has been automatically translated and formatted with the assistance of Artificial Intelligence (AI).

**KVision** is an advanced VMS (Video Management System) class desktop application designed for simultaneous viewing of live video streams (RTSP/ONVIF) and integration with Hikvision NVR/DVR recorders (both in Live mode and Playback archive mode).

The program has been optimized for stability, smooth operation (60 FPS), and minimal system resource consumption.

---

## Table of Contents
1. [Description of Button Actions](#1-description-of-button-actions)
2. [Installation and Launching](#2-installation-and-launching)
3. [Managing NVR/DVR Recorders](#3-managing-nvrdvr-recorders)
4. [Live View and Viewport Overlays](#4-live-view-and-viewport-overlays)
5. [Screen Layouts, Presets, and Toolbar](#5-screen-layouts-presets-and-toolbar)
6. [System Statistics Panel (System Stats)](#6-system-statistics-panel-system-stats)
7. [Playback Archive Player](#7-playback-archive-player)
8. [Downloading Recordings (Downloader)](#8-downloading-recordings-downloader)
9. [Advanced Settings and Customization in Options Window](#9-advanced-settings-and-customization-in-options-window)
10. [Keyboard Shortcuts and Mouse Controls](#10-keyboard-shortcuts-and-mouse-controls)
11. [Taking Snapshots and Path Configuration](#11-taking-snapshots-and-path-configuration)
12. [Headless CLI Remote Control & Version Inspection (SSH / Console)](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. Description of Button Actions

This section describes the meaning of all icons and buttons used in the application.

### Top Tool Bar
* {ICON:quit} **Close Window**: Prompts for confirmation and exits the application cleanly.
* {ICON:pin} **Pin Bar**: Locks the top bar expanded or allows it to auto-hide when the pointer leaves.
* {ICON:fullscreen} **Full Screen**: Toggles full-screen mode for the active window.
* {ICON:minimize} **Minimize**: Minimizes the window to the system taskbar.
* {ICON:options} **Options**: Opens or closes the side panel with recorders, layouts, settings, and tools.
* {ICON:new_window} **New Window**: Opens an independent auxiliary window for multi-monitor camera viewing.
* {ICON:search} **Camera Search (`Ctrl+F` / `Ctrl+S`)**: Opens quick camera search by name or IP across all recorders and layouts.
* {ICON:nvr_status} **NVR Health Status**: Green (OK) or pulsing red (error) monitoring indicator — click to open `NvrStatusDialog`.
* {ICON:archive} **Archive**: Opens the Playback Archive window.
* {ICON:instructions} **Manual**: Opens this user manual window.
* {ICON:stats} **Statistics**: Toggles the left system monitoring panel (CPU, RAM, GPU, VRAM, Network).
* {ICON:lock} **Lock Grid**: Prevents accidental editing or resizing of the camera grid.
* {ICON:hamburger} **More Options**: Opens advanced Layout & Grid Tools (aspect ratio, decoding, asymmetric cell merging).

### Viewport Overlays (Cameras)
* {ICON:snapshot} **Snapshot**: Captures a full-resolution JPEG frame directly from the decoder.
* {ICON:play} **Camera Archive**: Opens archive playback for that camera with the configured rewind offset.
* {ICON:quick_play} **Quick Playback (Mini-player)**: Plays back the last 30 minutes directly inside the camera tile without leaving Live View or opening the full archive window.
* {ICON:grid_1x1} **1:1 Mode**: Displays the video at its native pixel resolution without stretching.
* {ICON:zoom_in} **Zoom In**: Enables interactive marquee zoom. Hold `Shift` while dragging to lock a 16:9 ratio. Hold and drag the middle mouse button to pan the zoomed view.
* {ICON:zoom_out} **Reset Zoom**: Exits digital zoom and restores the full camera frame.
* {ICON:ptz} **PTZ Control**: Opens the on-screen 8-way D-pad, speed selector (`1–7`), optical zoom (`+` / `−`), drag handle, and close button (`×`) for PTZ-capable Hikvision cameras.
* {ICON:speaker_unmute} **Mute Audio**: Indicates active audio; click to mute.
* {ICON:speaker_mute} **Unmute Audio**: Indicates muted audio; click to unmute.

### Playback Archive Window

**Top Bar:**
* {ICON:close} **Close**: Closes the Playback Archive window.
* {ICON:pin} **Pin Bar**: Locks the top bar expanded or allows auto-hide.
* {ICON:fullscreen} **Full Screen**: Toggles full-screen mode.
* {ICON:sidebar} **Show/Hide Sidebar**: Toggles the camera and recorder list sidebar.
* {ICON:timeline_show} / {ICON:timeline_hide} **Show/Hide Timeline**: Toggles the bottom timeline and navigation controls.
* {ICON:video_folder} **Videos Folder**: Opens the system folder containing downloaded MP4 clips.
* {ICON:photo_folder} **Snapshots Folder**: Opens the system folder containing saved snapshots.
* Grid buttons `1x1`, `1x2`, `2x1`, `2x2`: Switch simultaneous playback between 1, 2 (horizontal/vertical), or 4 cameras.

**Bottom Bar & Timeline:**
* {ICON:prev_day} **Previous Day**: Jumps to the previous day's recordings.
* {ICON:calendar_select} **Date Picker (Calendar)**: Opens an interactive calendar to pick a date.
* {ICON:next_day} **Next Day**: Jumps to the next day's recordings.
* {ICON:today} **Today**: Jumps straight back to today's recordings.
* {ICON:refresh_recordings} **Refresh Recordings**: Clears cache and re-queries the recorder for available segments.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Timeline Zoom**: Sets the visible timeline span to 1 hour, 8 hours, or 24 hours.
* {ICON:timeline_center} **Center Timeline**: Centers the timeline view on the current playhead.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Playback Speed**: Switches between 1x, 2x, and 4x speed.
* {ICON:download} **Download**: Opens the recording export tool to save a clip to disk.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Jump Back**: Rewinds by 60, 45, or 15 seconds.
* {ICON:play} / {ICON:pause} **Play / Pause**: Starts or pauses archive playback.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Jump Forward**: Skips forward by 15, 45, or 60 seconds.

**Other Diagnostic & Control Icons:**
* {ICON:calendar} **Calendar**: Calendar-related actions.
* {ICON:clock} **Time**: Time navigation and range selection.
* {ICON:zoom} **Scale**: Zooming views and timelines.
* {ICON:timeline_toggle} **Timeline Toggle**: Timeline visibility and refresh.
* {ICON:trash} **Delete**: Safely removes configured recorders or layouts.
* {ICON:warning} **Warning**: Important system notices and confirmation dialogs.

---

## 2. Installation and Launching

Pre-built packages for all supported platforms are published on [GitHub Releases](https://github.com/Arkanista/KVision/releases).

### Windows (x64)
* **Installer:** Download and run `KVision-windows-x64-setup.exe`.
* **Portable:** Extract `KVision-windows-x64.zip` to any folder and run `kvision.exe`.

### Arch Linux / CachyOS / Manjaro (Pacman)
To install from the pre-built package:
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
This installs the application, the `.desktop` launcher, and the Hikvision SDK libraries under `/usr/lib/kvision`.

### Debian / Ubuntu (pre-built `.deb`)
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora / RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux Portable (AppImage)
Make executable and run (delta updates supported via the accompanying `.zsync` file):
```bash
chmod +x KVision-<version>-x86_64.AppImage
./KVision-<version>-x86_64.AppImage
```

### Linux Flatpak
```bash
flatpak install --user KVision-<version>-x86_64.flatpak
flatpak run io.github.arkanista.KVision
```

### NixOS / Nix Flakes (`x86_64-linux`)
```bash
nix run github:Arkanista/KVision
```

### Building from Source (Linux)
If you prefer to build manually:

1. Install build and runtime dependencies. On Arch Linux / CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Configure with CMake:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Compile:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Install:
   ```bash
   sudo cmake --install build
   ```

### Building on Ubuntu / Debian (and Derivatives)

#### Option A: Quick Installer Script (Recommended)
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Option B: Manual Build Step-by-Step
1. Enable the `universe` repository (required on Ubuntu 22.04 / 24.04 for Qt5 multimedia packages) and install dependencies:
   ```bash
   sudo add-apt-repository -y universe
   sudo apt update
   sudo apt install -y cmake build-essential git ffmpeg \
     qtdeclarative5-dev qtmultimedia5-dev qtquickcontrols2-5-dev \
     libqt5svg5-dev libqt5multimedia5-plugins qttools5-dev libgtest-dev libva-dev \
     libavcodec-dev libavformat-dev libavutil-dev libswscale-dev libavdevice-dev \
     qml-module-qtgraphicaleffects qml-module-qtquick-controls2 \
     qml-module-qtquick-layouts qml-module-qtmultimedia \
     qml-module-qt-labs-platform qml-module-qt-labs-settings \
     qml-module-qt-labs-folderlistmodel qml-module-qtquick-dialogs \
     qml-module-qtquick-shapes \
     qtwayland5
   ```
2. Configure and build:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Install:
   ```bash
   sudo cmake --install build
   ```

### Launching & Useful CLI Flags
Launch KVision from your application menu or by running:
```bash
kvision
```

Common startup flags:
* `--full-screen` — start immediately in full-screen mode (also used by login autostart).
* `-c, --config <path>` — use a custom `KVision.conf` / `KVision.ini` configuration file.
* `--verbose` — print detailed diagnostic logs to the console (`[PTZ]`, GPU, WebUI, etc.).
* `--demo` — launch isolated Demo Mode with virtual cameras and PTZ simulation (does not touch your real configuration).
* `--auxiliary` — internal flag used when spawning auxiliary multi-monitor windows.

Headless CLI commands (`kvision version`, `kvision status`, `kvision remote ...`) that run without a display server are documented in [Section 12](#12-headless-cli-remote-control--version-inspection-ssh--console).

### Troubleshooting: Live View and Video Streams (Ubuntu / Debian)

#### Cameras are detected, but tiles show a black screen or exclamation mark
1. **Missing QtMultimedia plugins on Ubuntu:**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Without `libqt5multimedia5-plugins`, Qt Quick `VideoOutput` cannot render decoded frames.

2. **RTSP transport protocol (UDP blocked):**
   Most routers (especially with NAT/port forwarding) and many Hikvision recorders block UDP packets. Open **Recorders**, edit the recorder, and switch **RTSP Transport** from `Auto` or `UDP` to **`TCP`**.

3. **Full installation required (`sudo cmake --install build`):**
   Do not run KVision straight from `build/` without installing. `sudo cmake --install build` copies the Hikvision SDK libraries into `/usr/lib/x86_64-linux-gnu/kvision`, which is required for archive playback.

4. **Test the RTSP stream outside KVision:**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   If `ffplay` plays properly with `-rtsp_transport tcp` while KVision shows a black screen, install `libqt5multimedia5-plugins`.

5. **Test locally with the built-in NVR simulator:**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Add a recorder in KVision using IP `127.0.0.1`, HTTP port `17080`, RTSP port `17554`, user `admin`, password `12345`, and transport `TCP`, then click **Detect cameras** and save. If test charts with live clocks appear, KVision works correctly and the issue lies in the network or physical NVR settings.

### Display Scaling Troubleshooting (KDE Plasma)

Since v2.4.4, KVision automatically detects and applies fractional desktop scaling (125%, 145%, 150%) configured in KDE Plasma.

#### Native Wayland Support
For optimal scaling and performance under Wayland, install `qt5-wayland` (Arch / Manjaro / CachyOS) or `qtwayland5` (Debian / Ubuntu / Linux Mint):
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### Manual Scaling Override
To force a specific scale factor (e.g., **150%**):
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. Managing NVR/DVR Recorders

To configure a Hikvision recorder:
1. Open the side options panel and select the **Recorders** tab (server icon).
2. Enter the device connection settings:
   * **IP Address**: Recorder network address.
   * **SDK Port**: Hikvision SDK port (default `8000`).
   * **HTTP / ISAPI Port**: HTTP/ISAPI port for camera discovery and PTZ capability checks (default `80`).
   * **RTSP Port**: RTSP video streaming port (default `554`).
   * **RTSP Transport**: `TCP`, `UDP`, or `Auto` (`TCP` is recommended).
   * **Username**: Recorder username (e.g. `admin`).
   * **Password**: Recorder password.
   * **Stream Key (BETA, optional)**: For recorders with Hikvision *Stream Encryption* enabled, enter the case-sensitive verification code (includes a show/hide toggle). Enables AES-128 decryption for live view (via SDK), archive playback, thumbnails, and on-the-fly decrypted MP4 downloads. Because encrypted video is decoded on the CPU instead of the GPU, leave this field empty for unencrypted recorders.
   * **Disable PTZ toggle**: Hides PTZ controls for all channels on this recorder (useful for analog DVRs with fixed cameras).
3. Click **Connect** (or **Save**).
4. KVision automatically detects active cameras (channels) and adds them to the recorder list.
5. **Color-coded actions & Restore NVR layout**: Recorder card action buttons are color-coded for fast scanning. If a recorder's preset grid layout was deleted, click **Restore NVR layout** to recreate it (automatically disabled when a layout already exists, including hidden ones).
6. **Camera List Window (`NvrCamerasWindow`)**: Click the monitor icon on a recorder card to open the tiled camera list. From here you can:
   * **Generate thumbnails**: Fetches background snapshots from sub-streams so you can recognize cameras quickly.
   * **Disable inactive NVR/DVR channels**: Use per-channel or bulk toggles (*Select/deselect all*, *Show disabled channels*). Disabled channels are omitted from the Archive sidebar (skipping unnecessary retention and motion queries), Camera Search, batch thumbnail generation, *Add all channels*, and NVR preset grid sizing while preserving custom names across re-discovery.
   * **Disable PTZ per camera**: Quick toggle to hide PTZ controls for an individual channel.
   * **Per-camera Video Fit (`Fill` / `Fit` / `Stretch`)**: Single-tile toggle icon and bulk action for selected cameras.
   * **Assign cameras (Drag & Drop or Click & Assign)**: Drag any camera tile straight onto a viewport, or select a viewport and click the green **+** button.
   * **Rename cameras locally**: Click the pencil icon to assign a local alias without changing the NVR itself (click **Reset** to restore the default name).
7. **SDK Login Status Dot**:
   * **Green (LOGGED IN)**: Active Hikvision SDK session (needed for PTZ, archive playback, and downloads).
   * **Red (NOT LOGGED IN)**: No active SDK session. Unencrypted RTSP live streams still work independently (encrypted `streamKey` channels require SDK).
8. **NVR Health Status Monitoring (`NvrStatusDialog`)**: KVision polls recorders in the background for offline/login errors, CPU overload (>85%), hardware faults, HDD/S.M.A.R.T. errors, unformatted drives, and full drives without loop overwrite. Status is accessible from the top bar and WebUI, with per-recorder alert muting and manual **Check now**.
9. **Removing a recorder**: Click the red trash icon and complete the two-step confirmation (*Confirm NVR Deletion* -> *Warning!*). KVision logs out, removes the recorder from configuration, and cleans up its auto-generated preset grids.

---

## 4. Live View and Viewport Overlays

The main window renders live video streams:
* **Camera Grid**: Displays RTSP streams or direct Hikvision SDK streams simultaneously.
* **Stream Quality Selection**: Right-click a tile to choose **Main Stream** (highest quality) or **Sub Stream** (lower bandwidth and load). You can also switch all *Auto* cameras globally in *Settings → Decoding & Quality*.
* **Video Fit & Aspect Ratio (`Stretch` / `Fit` / `Fill`)**: Control how camera feeds fill their tiles at three levels:
  * **Globally** in *Settings → User Interface* and *Layout & Grid Tools*.
  * **Per camera** in *Recorder Cameras*.
  * **Per viewport** via the right-click **Aspect Ratio** submenu, *Viewport Settings*, or *Layout & Grid Tools* (with a **Reset viewports** button to clear manual viewport overrides without affecting recorder-level camera settings).
* **Camera Search (`Ctrl+F` / `Ctrl+S`)**: Search across all recorders and layouts by name or IP. Clicking a result jumps to its view and highlights the tile; you can also drag a result directly onto any viewport.
* **Quick Full-Screen Toggle (Double-Click)**: Double-click any camera tile to maximize it to full screen; double-click again to restore the grid.
* **Top Bar Auto-Hide**: Pin or auto-hide the top bar (configurable trigger height in px, hide delay in ms, and background transparency in *Settings → User Interface*).
* **Multi-Monitor & Auxiliary Windows**: Open independent auxiliary windows via `Ctrl+N` or **New Window** (limit `0–3`). KVision remembers each window's target monitor (matched by serial number, output name, model, or index — including Linux Wayland / KDE KWin / GNOME), normal dimensions, position, state (`windowed`/`maximized`/`fullscreen`), list of open auxiliary windows, and each auxiliary window's last loaded layout across restarts. Clicking **Reset window positions to default** moves the main window and all open auxiliary windows back to the primary monitor simultaneously without interrupting live streams.

### Viewport Control Overlays
In the bottom-right corner of each camera tile (always visible or on hover, depending on UI settings) sits a **unified segmented action bar** (with adjustable background transparency) containing up to six controls. The top-left corner can also display connection status and a **GPU/CPU decoding badge** (with optional driver and estimated VRAM details).

1. **Camera Icon (Snapshot)**: Captures a native-resolution JPEG frame (quality 98) straight from the decoder and flashes orange (`#ff7a00`) for 1 second.
2. **Play Icon (Archive)**: Opens `PlaybackWindow` for that camera starting at the configured rewind offset (*Settings → Playback*).
3. **Curved Arrow Icon (Quick Playback / Mini-player)**: Plays back the last 30 minutes directly inside the camera tile without leaving Live View.
   * **Controls**: Play/Pause, timestamp & relative offset (e.g. `-12:34`), interactive timeline slider with teal recording segments, speed toggle (`1x`, `2x`, `4x`), and close button (`✕`).
   * **Zoom & Pan**: Full interactive marquee zoom and middle-click pan work inside the mini-player.
4. **1:1 Icon (Native Scale)**: Displays video pixel-for-pixel at its native resolution without stretching (highlighted in bright teal when active).
5. **Magnifier Icon (Interactive Zoom)**: Drag a rectangle to digitally zoom into a region:
   * **Proportional zoom**: Hold **Shift** while dragging to lock a 16:9 aspect ratio.
   * **Pan Zoom**: Hold the **middle mouse button** and drag to pan around the zoomed image (Live, Archive, and Mini-player).
   * **Reset**: Click the red-bordered minus magnifier to return to the full frame.
6. **Four-Arrow Icon (PTZ Control)**: Shown only on PTZ-capable channels (auto-probed via ISAPI `PTZCtrlProxy` / `PTZCtrl`; stays visible if capabilities cannot be determined). Can be disabled per recorder or per camera. Click to toggle the on-screen PTZ pad:
   * **8-way D-pad**: Press and hold to pan/tilt/move diagonally; release to stop.
   * **Speed selector (center)**: `1–7` (default `4`). Left-click faster, right-click slower.
   * **+ / −**: Optical zoom in/out while held.
   * **Drag handle & Close button**: Drag the corner grip handle to reposition the pad (double-click to reset). Click the circular close (`×`) button in the top-right corner to stop movement, hide the pad, and return keyboard focus to the viewport.
   * **Keyboard**: Arrow keys pan/tilt while held in full screen, 1x1 layout, or when the PTZ pad is open (`Esc` closes the pad in grid view). Movement automatically stops on focus loss, source switch, or exiting full screen.

---

## 5. Screen Layouts, Presets, and Toolbar

Manage saved layouts in the **Presets** tab (star icon):
* **Create new presets**: Add custom layouts with any column/row count (e.g. 2x2, 3x3, 4x4).
* **Custom badge color & decoding mode**: Assign a custom badge color and override **Video Decoding (`Default` / `GPU` / `CPU`)** per layout.
* **Assign & swap cameras**: Drag cameras from *Recorder Cameras* or *Camera Search* onto any viewport (or select a tile and click **+**). Drag one viewport onto another to swap them, or use right-click **Swap viewports**.

### Top Tool Bar Controls
1. **Close Window (red ✕)**: Prompts for exit confirmation.
2. **Pin Bar**: Locks the top bar visible or enables auto-hide.
3. **Full Screen**: Toggles full-screen mode.
4. **Minimize**: Minimizes the window and restores its previous state.
5. **OPTIONS**: Opens the left side panel (recorders, layouts, groups, settings, import/export, changelog, about).
6. **NEW WINDOW**: Opens an auxiliary multi-monitor window.
7. **SEARCH**: Opens Camera Search (`Ctrl+F` / `Ctrl+S`).
8. **NVR STATUS**: Green or pulsing red health indicator opening `NvrStatusDialog`.
9. **ARCHIVE**: Opens the Playback Archive window.
10. **MANUAL**: Opens this documentation window.
11. **STATS**: Toggles the left System Statistics panel.
12. **Lock Grid (Padlock)**: Locks grid dimensions against accidental changes.
13. **Grid Size Buttons (1x1 to 9x9)**: Switches between 1 and 81 simultaneous tiles.
14. **More Options (Hamburger Menu)**: Opens `Layout & Grid Tools`.
15. **Preset / View & Group Buttons**: Dynamically rendered layout and group buttons.

### Layout & Grid Tools (`ToolsWindow`)
The refreshed `ToolsWindow` shows the active view header, supports full screen for auxiliary windows, and closes with `Esc`:
1. **Unlock tools pane**: Safety toggle preventing accidental edits.
2. **Custom Grid Division (`F2` / Hold)**: Press and hold a grid size button or select it and press **`F2`** to reprogram it with a custom asymmetric split (e.g. `2x3`, `1x4`).
3. **Geometry Ratio**: Force **16:9** or **4:3** grid geometry.
4. **Video Fit & Reset viewports**: Integrated `Stretch` / `Fit` / `Fill` selector and **Reset viewports** button.
5. **Per-layout Decoding Mode**: Switch the active layout between *Default*, *GPU*, and *CPU*.
6. **Grid Lock & Cell Operations**: Synced grid-lock toggle, **Merge Highlighted Cells**, and **Split Selected Cell**.

### Layout Groups, Collapsible Dock Boxes & Drag-and-Drop Ordering
The redesigned **Layout Groups** editor features a two-column layout with a **live top-bar preview**, drag-and-drop ordering, separators, and clear **Hidden / Group only / On bar** toggles.

#### Creating, Renaming, and Deleting Groups
1. Open Options (**{ICON:options}**) and select **Layout Groups** (below **Presets**).
2. Type a name in **New group name...** and click **Create group** (or press **Enter**).
3. Click the group name field to rename it and confirm with **Enter**.
4. The trash icon deletes only the group (layouts remain intact). **Dissolve group** removes all groups at once.

#### Assigning Layouts & "Show also as ungrouped"
* Any layout (**Custom**, **NVR View**, or **NVR Grid**) can belong to one or more groups.
* Enabling **Show also as ungrouped** keeps an independent button for that layout on the top bar in addition to its group membership.

#### Collapsed Button vs. Expanded Box
* **Collapsed**: Matches the height of a standard view button, displaying the group name in uppercase (plus the active view name underneath when a member view is active).
* **Expanded**: Smoothly animates into a bordered container with a pin icon, collapse arrow (`▾`), and buttons for all assigned views.

#### Pinning & "Collapsed by default" ({ICON:pin})
* **Pinned vertically (off)**: Remains expanded until manually collapsed.
* **Collapsed by default (on)**: Auto-collapses when clicking outside, moving off the top bar, hiding the top bar, or expanding another auto-collapsing group.

#### Drag-and-Drop Ordering & Line Break Separators (`↵`)
* Drag tiles horizontally in **Top bar order** to arrange ungrouped views, groups, and separators.
* Click **Add separator** to insert a `↵ New line` marker (splits rows when adjacent groups are expanded).
* All changes sync live between main and auxiliary windows without interrupting video streams.

---

## 6. System Statistics Panel (System Stats)

Slides out from the left edge of Live View to monitor computer health and application load:
* **Dual-Line Charts (Total System vs. KVision)**:
  * **CPU**: Overall system CPU usage alongside KVision's own process CPU usage.
  * **GPU / VRAM**: Graphics card core load and VRAM usage (total system vs. KVision), plus active GPU slots. Supports dedicated GPUs (NVIDIA NVML / `nvidia-smi`, AMD, Windows DXGI) and **integrated GPUs** (Intel `i915`/`xe`, AMD APU, Windows shared GPU memory).
  * **RAM**: Memory usage of `kvision` and child processes.
  * **Network**: Actual inbound bitrate across all active live, archive, and download sessions.
* **Multithreaded (`StatsWorker`)**: Data collection runs on a dedicated thread to avoid video frame drops.
* **Pin Toggle**: Click **Keep open** (pin icon) to lock the panel expanded.

---

## 7. Playback Archive Player

Open via the play/archive icon on any camera or recorder to review synchronized Hikvision recordings across multiple channels.

### Timeline & Controls:
* **Configurable Rewind Offset**: Opening archive playback from Live View jumps back by the offset configured in *Settings → Playback* (`playbackOffsetSeconds`).
* **Configurable Default Timeline Span**: Set the default visible timeline duration (`playbackTimelineHours`) in *Settings → Playback*.
* **Pause Large Grids on Archive**: Enable `pauseLargeGridsOnArchive` (with a camera threshold) to pause heavy live grids while reviewing archive footage.
* **Navigation & Zoom**: Drag the timeline left/right with the left mouse button; release while moving for smooth momentum gliding (click to stop). Use a touchpad or `Shift` + mouse wheel for horizontal scrolling, and scroll normally to zoom smoothly.
* **Live Preview While Dragging**: Drag the red playhead to preview frames across all loaded cameras in real time (holding it near an edge auto-pans the timeline). Already-seen frames are cached in memory for instant scrubbing; toggle the feature or adjust preview width (`160–1920 px`) and per-camera cache memory (`8–1024 MB`) under *Settings → Playback*. Note: your results may vary when using mechanical drives (HDD) in NVRs due to disk seek latency on uncached footage; cached frames remain instant.
* **Quick Zoom Shortcuts**: Round **1h**, **8h**, and **24h** buttons plus the **Center (crosshair)** icon.
* **Date Navigation**: **<** (previous day), **>** (next day), **Calendar**, **Refresh** (clears cache and re-queries), and **Today**.
* **Speed & VCR Jumps**: **1x**, **2x**, **4x** playback speeds and **15**, **45**, **60** second jump buttons.
* **Availability Bars & Auto-Follow**: Colored bars show recorded segments on disk. The red playhead is continuously tracked and auto-centers when exiting view (paused while dragging manually).

### Archive Camera Sidebar
Lists all active (non-disabled) channels across configured recorders:
* **Add & Swap (Drag & Drop or Click)**: Click a channel (or its **+** button) or drag it onto any player slot without interrupting running players. Drag players between slots to swap them.
* **Context Menu**: Right-click a slot to switch Main/Sub stream or close the player.

---

## 8. Downloading Recordings (Downloader)

Export selected recording ranges directly to MP4 from the Playback Archive window:
1. Click the download icon (down arrow) for the camera.
2. Select the start and end time range.
3. Choose the destination path.
4. Click **Download**.

### Advanced Download Features:
* **Sequential Segment Downloading (1 GB parts)**: Automatically splits long ranges into ~1 GB segments and downloads/remuxes them sequentially via temporary `.pspart` files into `.mp4`.
* **On-the-fly Decryption (Stream Encryption BETA)**: Recorders with a configured `streamKey` automatically decrypt and output playable `.mp4` files.
* **Custom Temporary Download Folder (`Default` / `Custom`)**: Choose a dedicated directory for temporary `.pspart` files in *Settings → Saving* — ideal for USB drives, NAS shares, or cloud-synced folders.
* **Overall Progress Visualization**: Displays both the current part progress and overall percentage across all segments.
* **Filename IP Cleaning**: Automatically strips recorder IP addresses from video and snapshot filenames (e.g. `4_Main_Entrance_2026-06-15.mp4`).

---

## 9. Advanced Settings and Customization in Options Window

The Options sidebar is organized into clear main tabs and sub-tabs (*Viewport Details* and *Layout & Grid Tools* open contextually via right-click or the hamburger menu):

### 1. Recorders (Server Icon)
Full Hikvision NVR/DVR connection manager including SDK/HTTP/RTSP ports, Stream Key, PTZ toggle, layout restore, and camera management with inactive channel toggling (see Section 3).

### 2. Presets / Views (Star Icon)
Create saved grid layouts, reorder via **drag-and-drop**, toggle top-bar visibility, pick a **badge color**, and override **Video Decoding (`Default` / `GPU` / `CPU`)** per layout.

#### 2a. Layout Groups (under Presets)
Two-column editor with live top-bar preview: collapsible framed groups, **Collapsed by default** / pin defaults, **Line break** (`↵`) separators, *Hidden / Group only / On bar* toggles, and drag-and-drop ordering (see Section 5).

### 3. Settings (Gear Icon)
* **General**:
  * **Allow running multiple application instances** (single-instance mode by default).
  * **Auxiliary window limit** (`0–3`).
  * **Remember window positions, monitors, and open windows after restart** (`rememberWindowPlacement`).
  * **Remember loaded view in auxiliary windows after restart** (`rememberAuxiliaryLayouts`).
  * **Reset window positions to default** — moves the main window and all open auxiliary windows back to the primary monitor without interrupting live streams.
  * **Generate full diagnostic logs** (`kvision_diagnostic.log`) — also toggleable live without restart from the WebUI.
  * **Automatically check for updates** (every 12 hours), **Mute pulsing update glow**, and **Custom update channel** (`updateChannel`).
* **Camera Station**:
  * **Prevent computer sleep while KVision is open** (enabled by default).
  * **Prevent screen blanking and screensaver while KVision is open** (enabled by default; on Linux, automatically re-acquires D-Bus inhibitors if desktop services start late or restart).
  * **Start KVision full screen when I log in** (Linux XDG autostart outside Flatpak; Windows `HKCU\...\Run` registry key; disabled by default).
* **Audio**:
  * **Disable audio entirely**.
  * **Maximizing camera to full screen does not unmute**.
* **NVR Status Monitoring (`NvrMonitoring`)**:
  * Individual toggles for offline/login errors, CPU overload (>85%), recorder hardware faults, HDD errors, unformatted drives, and full drives without loop overwrite.
* **Playback**:
  * Default rewind offset (`playbackOffsetSeconds`), default timeline span (`playbackTimelineHours`), and **Pause live view on large grids when Archive is open** (`pauseLargeGridsOnArchive` + threshold).
* **Saving**:
  * Default snapshots path, default recordings path, and **Temporary download folder (`Default` / `Custom`)** for `.pspart` files.
* **System Media Configuration (FFmpeg)**:
  * Global default FFmpeg options for new cameras (recommended: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`) and the **Update all cameras** button.
  * > [!TIP]
  * > On older configurations, change `-analyzeduration 0` to `-analyzeduration 100000` (0.1s) so cameras without audio tracks do not stall for FFmpeg's 5-second timeout.
  * `-fflags nobuffer` lowers latency but can stutter on unstable links; `-flags low_delay` speeds up rendering but may smear B-frame streams under fast motion.
  * Check **"Ignore global FFmpeg settings"** in an individual Viewport Settings dialog to exclude that tile from bulk updates.
* **Language**: System default plus **22 additional languages** (23 locales total).

#### 3a. User Interface (under Settings)
* **Context Menu Settings (9 toggles)**: Enable right-click menu, Allow swapping viewports, Enable *Remove camera*, Enable *Rename*, Allow changing viewport settings, Enable *Stream selection*, Allow changing viewport aspect ratio (*Video fit*), Enable merging & splitting viewports, and Enable *Add camera*.
* **Video Fit**: Global `Stretch` / `Fit` / `Fill` mode and **Reset viewports** button.
* **Viewport Overlays**: Channel status (top-left), camera info (bottom-left), **decoding details in badge**, control icons on hover only, info fields on hover only, **viewport badge font size (`viewportBadgeFontSize`)**, and **action & volume bar background transparency (`0%–100%`)**.
* **Top Bar & Window Behavior**: Show top bar by default, **hover trigger height (px)**, **hide delay (ms)**, **top bar background transparency (`0%–100%`)**, hide mouse cursor in full screen, and **disable viewport zoom animation**.

#### 3b. Decoding & Quality (under Settings)
Hardware acceleration is **strictly opt-in** — KVision defaults to CPU decoding:
* **Video Decoding (GPU / CPU)**:
  * Global mode: `CPU` (default) or `Auto (GPU)`.
  * Auto layout camera threshold (`maxGpuStreams`) and shared concurrent **GPU slot limit (`1–64`, `maxGpuSlots`)** across all windows (live changes rebalance smoothly after 300 ms).
  * **Full-screen priority** and automatic **VRAM / RAM safety guard** (NVML, Linux DRM sysfs, Windows DXGI) with a 30-second driver circuit breaker and `VRAM limit` status indicator.
  * **Allow GPU decoding in auxiliary windows** and **Show decoding details in viewport badge**.
  * Per-layout overrides (*Default / GPU / CPU*).
* **Performance Profile (Weak Hardware)** (independent of CPU/GPU decoding):
  * **Normal (Full)**: Native resolution, smooth scaling, uncapped FPS (default).
  * **Eco (Smooth)**: Configurable grid FPS cap (`5 / 8 / 10 / 12 / 15`), B-frame skipping, smart downscaling of streams wider than `960 px` to `640 px` (leaving regular sub-streams untouched), and disabled grid smoothing.
  * **Ultra-Eco (Keyframes)**: Keyframes only on grids with more than 4 cameras.
  * Full native quality and FPS automatically restore in full screen, 1:1 mode, and quick playback.
* **Pause video decoding & rendering when window is minimized**: Per-window pause across Windows, X11, and Wayland/KWin while keeping RTSP connections alive.
* **Global Camera Stream**: Switch all *Auto* cameras globally between `Auto`, `Main stream`, and `Sub-stream` (manually pinned cameras keep their choice).

#### 3c. Remote Control — LAN WebUI (under Settings)
Built-in local-network web control panel (**disabled by default**):
* **Protocol & Security**: Defaults to **HTTPS (TLS 1.2+)** with an auto-generated self-signed certificate (or custom `.crt`/`.key`), HTTP Digest authentication, configurable workstation name, and port (default `8787`).
* **WebUI Capabilities**:
  * Per-window controls for Main and each Auxiliary window (layout switch, fullscreen, open/close auxiliary windows, 3-second **Identify monitors** overlay, placement/view persistence toggles, reset window positions).
  * **Live Grid Preview**: Supports up to `9×9` (81 cameras), on-demand snapshots preserving aspect ratio & `Video fit`, and a **Hide badges** toggle.
  * Remote GPU/CPU, slot limits, performance profile, badge font size, overlay, and context menu controls.
  * Real-time dual-line Statistics charts (CPU/GPU/VRAM/RAM/network).
  * **NVR Status modal** (error details, per-recorder mute, *Check now*).
  * **Backup Manager (`ConfigBackup`) & Export/Import**: Discovers `backups/` and `KVision.conf.bak`, creates new backups (`0600`), supports local host-side restore and import with a **mandatory safety backup** and **double confirmation**. Downloads require **HTTPS** and offer **no passwords** (redacting WebUI passwords/hashes, NVR passwords, `streamKey`, and RTSP URL credentials) or **full** (after a security warning).
  * Live **Diagnostic Logging toggle** & log download, read-only **Audit Log viewer**, update check, and remote restart.
* **IP Access Control (desktop/CLI-only, Default-Deny)**: Allows private LAN networks (RFC 1918) and localhost by default. Supports individual IPs, CIDR subnets, and IPv4 ranges (blocklist always overrides allowlist), a live IP tester, public/wildcard warnings, and recently blocked IPs with one-click *+ Allow*.
* **30-Day Audit Log (`remote_audit.jsonl`)**: Persistent owner-only log of logins, lockouts, blocked IPs, server events, and WebUI actions with category filtering (*All / Logins / Actions / Blocked*) and search. Retention (default `30` days, range `1–3650`) is intentionally editable only via `KVision.conf` or CLI.

### 4. Import / Export (Backup Icon)
Transfer complete configurations (`KVision.conf` / `KVision.ini`) between Linux and Windows with automatic path sanitization, incompatible folder/TLS cert path cleanup, a safety backup before import, and active config file path info.

### 5. Changelog (Document/Clock Icon)
Interactive release history of KVision versions, new features, and bug fixes.

### 6. About (Info Icon)
Version info, author credits, original `cctv-viewer` credit, GitHub/support links, and links to helpful repository scripts under `tools/`.

---

## 10. Keyboard Shortcuts and Mouse Controls

### Keyboard Shortcuts:
| Key / Shortcut | Action |
|---|---|
| **F** / **F11** | Toggle Full Screen mode. |
| **M** | Mute / unmute audio (active camera with audio). |
| **Space** | Play / Pause in the Playback Archive window. |
| **Alt + 1** to **Alt + 9** | Switch to preset/layout index 1 through 9. |
| **Alt + Left Arrow** | Switch to previous preset/layout. |
| **Alt + Right Arrow** | Switch to next preset/layout. |
| **Arrow keys (Up/Down/Left/Right)** | Navigate active selection between camera viewports. |
| **Shift + Arrow keys** | Select multiple adjacent viewports (e.g. for cell merging). |
| **Ctrl + F** / **Ctrl + S** | Open / toggle Camera Search. |
| **Ctrl + N** | Open a new auxiliary window. |
| **Ctrl + Q** | Quit KVision (with confirmation prompt). |
| **F2** | Edit custom grid division in *Layout & Grid Tools*. |
| **+** / **-** | Optical zoom in / out (PTZ-capable Hikvision cameras). |
| **Arrow keys** (full screen / 1x1 / PTZ pad open) | Pan / tilt PTZ-capable Hikvision cameras while held; release to stop. |
| **Shift** (drag marquee) | Lock 16:9 aspect ratio during interactive zoom. |
| **Esc** | Exit full screen / dismiss active dialogs, close the PTZ pad, *Options/Settings*, *Recorder Cameras*, or *Layout & Grid Tools*. |

### Mouse Interaction:
* **Left mouse button**:
  * **Double-click** a camera tile to maximize it to full screen; double-click again to restore the grid.
  * Drag the timeline in Playback Archive for smooth navigation.
* **Middle mouse button (wheel click & drag)**:
  * Pan digitally zoomed video (Live, Archive, and Mini-player).
* **Right mouse button (Context Menu)**:
  * Opens quick actions for the clicked tile (remove, rename, add camera, Main/Sub stream selection, aspect ratio, merge/split, viewport settings).
* **Mouse scroll wheel**:
  * Zoom the timeline in Playback Archive.

---

## 11. Taking Snapshots and Path Configuration

Capture high-quality snapshots from any viewport in Live View or Playback Archive.

### Taking Snapshots:
1. Click the camera icon overlay in the bottom-right corner of any viewport.
2. The frame is saved as a JPEG (quality 98 — virtually lossless).
3. The camera icon flashes orange (`#ff7a00`) for 1 second to confirm.
4. **Full Resolution**: Archive snapshots are captured at the stream's full native decoder resolution regardless of tile size or display scaling.

### Saving Path Configurations:
1. Go to **Settings** (gear icon).
2. Under **Saving**, configure:
   * **Default snapshots path**: Folder for snapshots (defaults to the OS Pictures folder, e.g. `Pictures/CCTV`).
   * **Default recordings path**: Folder for downloaded MP4 clips (defaults to the OS Videos folder, e.g. `Videos/CCTV`).
   * **Temporary download folder (`Default` / `Custom`)**: Folder for temporary `.pspart` files created during MP4 exports.
3. Clicking `...` opens the native OS folder picker.
4. **Browser Button Behavior**: Opens at the configured path if it exists; otherwise falls back to your home directory.

### User Interface Settings (UI):
1. Go to **Settings → User Interface**.
2. Customize tile overlays and readability:
   * **Show channel status in the top left corner** (default enabled).
   * **Show camera info in the bottom left corner** (default enabled).
   * **Show decoding details in viewport badge** (default disabled) — shows GPU/CPU driver and estimated VRAM.
   * **Show control icons only when hovering** (default enabled).
   * **Show info fields only when hovering** (default disabled).
   * **Viewport badge font size** and **Action & volume bar background transparency** (`0%–100%`).

---

## 12. Headless CLI Remote Control & Version Inspection (SSH / Console)

KVision includes a headless console mode that runs **without a desktop display server (`DISPLAY` / Wayland)**, making it ideal for managing a camera workstation over SSH. It communicates with the running desktop instance over a user-scoped local IPC socket (`kvision-ctl-<hash>`) — on Linux, `libPlayCtrl.so` is lazy-loaded so stdout and `--json` output contain no `XOpenDisplay` noise.

### Basic Commands

```bash
# Check binary version and the running KVision instance version (PID, uptime)
kvision version
kvision version --running          # prints only the running version (exit 1 if stopped)
kvision version --running --json

# Show running instance status, station name, config file, and active WebUI URLs
kvision status
kvision status --json

# Inspect WebUI Remote Control status (live or saved KVision.conf if stopped)
kvision remote status
kvision remote status --json

# Interactive setup wizard in the terminal (hidden password prompt)
kvision remote setup

# Enable and configure WebUI in one command (recommended: --password-stdin)
printf 'StrongPass123\n' | kvision remote enable --user admin --port 8787 --https --station-name "Gate" --password-stdin

# Update IP access rules or regenerate the self-signed TLS certificate on the fly
kvision remote config --allow-private true --allow-ip "10.0.0.0/24" --block-ip "192.168.1.99"
kvision remote config --regen-cert

# Disable WebUI immediately (version/status/remote CLI remains available)
kvision remote disable
```

### Common Options

* `-c, --config <path>` — target a custom `KVision.conf` / `KVision.ini` file.
* `--demo` — target an isolated `--demo` mode instance.
* `--json` — output machine-readable JSON (works cleanly with `jq`).
* `--require-running` — exit with an error if no matching KVision instance is running.
* `-u, --user <name>` — HTTP Digest username.
* `--password-prompt` / `--password-stdin` — enter password safely without leaving it in shell history or `ps` (min 8 characters).
* `-p, --port <1024-65535>` — WebUI listening port (default `8787`).
* `--https` / `--http` — serve over TLS 1.2+ (default) or plain HTTP.
* `--cert <path>` / `--key <path>` / `--regen-cert` — use custom PEM certificate/key files or regenerate the auto self-signed certificate.
* `--station-name <name>` — custom workstation name shown in the WebUI header.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — toggle RFC 1918 LAN and localhost access.
* `--allow-ip <rules>` / `--block-ip <rules>` — IP/CIDR/IPv4-range allowlist and blocklist (blocklist always overrides allowlist).
* `--audit-retention <days>` — audit log retention period (`1–3650` days).

### Offline Fallback & Security Notes

* **When KVision is not running**, `kvision remote enable|config|disable` validates all inputs and saves them offline to `KVision.conf` (including the Digest `passwordHash`) so they apply automatically on the next startup. Pass `--require-running` in automation scripts to require a live instance.
* **When KVision is running**, updates apply immediately and synchronize live to *Settings → Remote Control* if the Settings window is open.
* **User ownership**: The local IPC socket is restricted to the same OS user running KVision on the desktop. If you connect via SSH as `root`, run `sudo -u <desktop-user> kvision remote ...`.
* Works identically with packaged binaries and `.AppImage` files (use the full path to the `.AppImage` if it is not in `$PATH`).
