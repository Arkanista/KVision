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

This section describes the meaning of all graphical icons and buttons used in the application.

### Top Tool Bar
* {ICON:quit} **Close Window**: Prompts for confirmation and closes the active window or application.
* {ICON:pin} **Pin Bar**: Locks the top bar in an expanded state or enables auto-collapsing.
* {ICON:fullscreen} **Full Screen**: Toggles the active window into fullscreen mode.
* {ICON:minimize} **Minimize**: Minimizes the application window to the system taskbar.
* {ICON:options} **Options**: Opens or closes the configuration options window (settings and recorders).
* {ICON:new_window} **New Window**: Opens a new, independent auxiliary window for camera streams.
* {ICON:archive} **Archive**: Opens the playback recordings archive window (timeline and calendar).
* {ICON:instructions} **Instructions**: Opens this user manual and technical assistance window.
* {ICON:stats} **Stats**: Toggles the sliding system statistics panel (CPU, RAM, GPU, Net).
* {ICON:lock} **Grid Lock**: Disables grid division adjustments to protect your active layout.
* {ICON:hamburger} **More Options**: Opens the sliding toolbox for advanced division sizes, ratios, and cell merging.

### Viewport Overlays (Cameras)
* {ICON:snapshot} **Snapshot**: Captures a lossless full-resolution image and saves it as a JPEG file.
* {ICON:play} **Camera Archive**: Launches the timeline playback window for this camera (15 minutes backward).
* {ICON:quick_play} **Quick Playback (Miniplayer)**: Initiates an in-viewport archive playback of the last 30 minutes, allowing you to quickly review recent footage directly in the camera tile without leaving Live view.
* {ICON:grid_1x1} **Try 1:1**: Displays the video stream in its original, native resolution without stretching.
* {ICON:zoom_in} **Interactive Zoom**: Toggles click-and-drag magnification for a selected marquee region.
* {ICON:zoom_out} **Reset Zoom**: Resets the digital magnification and restores the full camera field of view.
* {ICON:speaker_unmute} **Mute Audio**: Represents an unmuted audio stream; clicking it mutes the stream.
* {ICON:speaker_mute} **Unmute Audio**: Represents a muted audio stream; clicking it unmutes the stream.

### Playback Window Controls

**Top Bar Controls:**
* {ICON:close} **Close**: Closes the playback archive player window.
* {ICON:pin} **Pin Bar**: Locks the top bar in an expanded state or enables auto-collapsing.
* {ICON:fullscreen} **Full Screen**: Toggles the playback window into fullscreen mode.
* {ICON:sidebar} **Show/Hide Sidebar**: Toggles the visibility of the left sidebar containing cameras and recorders.
* {ICON:timeline_show} / {ICON:timeline_hide} **Show/Hide Timeline**: Shows or hides the bottom panel containing the timeline and playback controls.
* {ICON:video_folder} **Video Folder**: Opens the local system folder containing downloaded video clips.
* {ICON:photo_folder} **Snapshot Folder**: Opens the local system folder containing captured snapshots.
* grid buttons `1x1`, `1x2`, `2x1`, `2x2`: Switches the camera display layout of the playback window to 1, 2 (vertical/horizontal) or 4 concurrent views.

**Bottom Bar & Timeline Controls:**
* {ICON:prev_day} **Previous Day**: Navigates to recordings of the previous calendar day.
* {ICON:calendar_select} **Date Picker**: Opens a calendar dialog to select a specific date for playback.
* {ICON:next_day} **Next Day**: Navigates to recordings of the next calendar day.
* {ICON:today} **Today**: Instantly shifts the playback focus to the current calendar day.
* {ICON:refresh_recordings} **Refresh recordings**: Refreshes and re-queries available recording segments from the device.
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **Timeline Zoom Presets**: Scales the visible window of the timeline (to 1 hour, 8 hours, or 24 hours) for high-precision navigation.
* {ICON:timeline_center} **Center Timeline**: Centers the timeline view precisely around the current playback timestamp.
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **Playback Speed**: Adjusts the video playback multiplier (standard 1x speed, 2x accelerated, or 4x rapid play).
* {ICON:download} **Download**: Opens the download tool to export a defined video segment from the device.
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **Jump Backward**: Rewinds the playback timestamp by 60, 45, or 15 seconds.
* {ICON:play} / {ICON:pause} **Play / Pause**: Initiates or pauses the archive video stream playback.
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **Jump Forward**: Advances the playback timestamp by 15, 45, or 60 seconds.

**Other Diagnostic & General Icons:**
* {ICON:calendar} **Calendar**: Represents calendar/scheduling configurations.
* {ICON:clock} **Time**: Represents clock or temporal status indicators.
* {ICON:zoom} **Zoom**: Represents scaling or digital zoom configurations.
* {ICON:timeline_toggle} **Timeline Toggle**: Represents toggling or refreshing of chronological views.
* {ICON:trash} **Delete**: Safely removes configured recorders or layouts with confirmation.
* {ICON:warning} **Warning**: Displayed in dialog boxes for irreversible actions or delete warnings.

---

## 2. Installation and Launching

### Installing on Arch Linux (Pacman)
To install the program from the prepared binary package, go to the `packaging/arch/` directory and run:
```bash
sudo pacman -U kvision-2.8.5-1-x86_64.pkg.tar.zst
```
The package will automatically install the program, the `.desktop` activation file, and the required Hikvision SDK libraries to the system path `/usr/lib/kvision`.

### Manual Compilation (from source code)
If you want to compile the program manually (e.g., on another Linux distribution) instead of using the ready-made package:

1. Install the required build and runtime dependencies using your package manager. For Arch Linux / CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. Configure the project using CMake:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. Compile the code:
   ```bash
   cmake --build build -j$(nproc)
   ```
4. Install the application in the system:
   ```bash
   sudo cmake --install build
   ```

### Installing on Ubuntu / Debian (and derivatives)

#### Option A: Quick Automated Installer (Recommended)
You can compile and install KVision with all dependencies in a single step using the provided setup script:
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Option B: Manual Step-by-Step Installation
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
2. Configure and compile the project:
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. Install into the system:
   ```bash
   sudo cmake --install build
   ```

### Launching
The program can be launched from the system menu or by typing in the terminal:
```bash
kvision
```

### 🔧 Troubleshooting: Video Streams & Ubuntu Setup

#### Cameras are discovered, but Live View shows a black screen or exclamation mark
If KVision connects to your NVR, retrieves the camera names, but the video feeds fail to play:

1. **Missing QtMultimedia runtime plugins (Ubuntu/Debian):**
   Make sure runtime multimedia plugins are installed (these are separate from development headers):
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   Without `libqt5multimedia5-plugins`, Qt Quick's `VideoOutput` engine cannot render decoded video frames onto the screen.

2. **RTSP Transport Protocol (UDP vs TCP):**
   By default, RTSP stream negotiation may attempt UDP. Most network firewalls, routers with port forwarding (NAT), and many Hikvision units drop UDP packets.
   * In KVision, open **NVR Settings** (gear icon) and edit your recorder.
   * Set **RTSP Transport** to **`TCP`** (instead of Auto or UDP).

3. **Ensure full installation (`sudo cmake --install build`):**
   Do not run the binary directly from the `build/` folder without installation. Running `sudo cmake --install build` installs the Hikvision SDK binary components into the system multi-arch path (`/usr/lib/x86_64-linux-gnu/kvision`), which is required for playback and archive features to locate auxiliary renderers.

4. **Verify RTSP stream outside KVision:**
   You can verify whether your camera's RTSP feed is reachable on your system by running:
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   If `ffplay` streams video properly with `-rtsp_transport tcp`, but KVision displays a black screen, verify that `libqt5multimedia5-plugins` is installed.

5. **Isolate Network/Router vs Local Issues using the Mock NVR Server:**
   You can run a local simulated Hikvision NVR to test streaming and custom ports in a completely isolated environment (no external network, router, or physical NVR needed):
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   Then in KVision, add a new NVR with:
   * **IP:** `127.0.0.1`
   * **HTTP Port:** `17080`
   * **RTSP Port:** `17554`
   * **Username:** `admin`
   * **Password:** `12345`
   * **RTSP Transport:** `TCP`
   
   Click **"Discover Cameras"** and add. If video plays with the mock server, KVision and custom port handling are functioning properly on your system, and any streaming failure with your real NVR is due to network/NAT/firewall routing or physical device configuration.

### Troubleshooting System Scaling (KDE Plasma)

Starting from version 2.4.4, KVision automatically detects and correctly applies fractional desktop scaling (e.g., 125%, 145%, 150%) configured in KDE Plasma settings by enforcing native High DPI pass-through policies in Qt. The user interface should now scale correctly out-of-the-box without any manual intervention.

#### Native Wayland Support

To ensure the best scaling experience and performance under Wayland, make sure you have the optional `qt5-wayland` package installed on your system. This allows KVision to run natively on Wayland instead of falling back to XWayland.

For Arch Linux / Manjaro / CachyOS:
```bash
sudo pacman -S qt5-wayland
```

For Debian / Ubuntu / Linux Mint:
```bash
sudo apt install qtwayland5
```

#### Manual Scaling Override (Legacy/Fallback)

If you are running an older version, an unusual configuration, or simply wish to manually force a different scaling factor than the rest of the system, you can still override the application scaling using environment variables.

For example, to force **150%** scaling, launch the application from the terminal with:
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

*(You can permanently apply this by editing the application launcher `kvision.desktop` in the KDE menu editor and adding these variables to the "Environment variables" field).*

---

## 3. Managing NVR/DVR Recorders

To configure the connection to a Hikvision recorder:
1. Open the options window and go to the **Recorders** tab (server icon).
2. Enter the device access details:
   * **IP Address**: The network address of the recorder.
   * **Port**: The SDK network port (default is `8000`).
   * **Username**: User name (e.g., `admin`).
   * **Password**: Password to access the recorder.
3. Click **Connect & Discover** (or **Save & Update**).
4. Upon successful connection, the application will automatically detect all active cameras (channels) connected to the NVR/DVR and add them to the list.
5. Clicking the **Generate Grid** button will automatically create a viewport layout (preset) containing all active cameras from that NVR in an optimal grid layout.
6. **Displaying Camera Lists (NvrCamerasWindow)**: Clicking the computer monitor icon button on any recorder's card opens a dedicated window showing all detected camera channels as interactive tiles.
7. **Generating Thumbnails (Generate thumbnails)**: In the NVR cameras list window, a *„Generate thumbnails”* button is available. Clicking it commands the application to pull single frames from each channel's Sub Stream in the background, setting them as the tile background thumbnails. This provides a quick visual preview of each camera without launching full live feeds.
8. **Assigning Cameras to Viewports (Drag & Drop or Click-and-Add)**: You can grab any camera tile in the NVR camera list window (or a result row in **Camera Search**) and drag and drop it directly onto any viewport in the Live View grid. Alternatively, left-click a viewport tile in the main grid to select it, then click the green **"+" (Assign to active viewport)** button on the desired camera — the stream will load instantly in that slot.
9. **SDK Session Status (Dot indicator)**: Beside each recorder's IP on the list, there is a colored status dot:
   * **Green (LOGGED IN)**: Represents an active Hikvision SDK session, which is required for PTZ control, timeline archive requests, and downloading.
   * **Red (NOT LOGGED IN)**: No active SDK session is currently established (e.g. before the first SDK request or after manual/automatic logout). Note that camera RTSP live feeds will continue to play independently of the SDK session status.
10. **Local Camera Renaming**: On any camera tile in the NVR cameras list, click the **Edit** (pencil) icon. This opens a dialog allowing you to set a custom name for the camera. This name is saved locally and instantly updates across the live players, timeline, and tile views without modifying the physical NVR device. You can reset it to the default name at any time.
11. **Removing a Recorder from List**: Beside each configured recorder on the list, there is a red trash can button. Clicking it initiates a two-stage security protocol designed to prevent accidental deletion:
    * **Step 1 (Confirmation)**: A dialog titled *“Confirm NVR Deletion”* appears, asking if you are sure you want to delete the recorder.
    * **Step 2 (Warning)**: A second warning dialog titled *“Warning!”* appears, asking if you are absolutely sure and aware of what you are doing.
    * **Effect of Deletion**: Upon accepting the second warning, the program logs out from that NVR in the background, deletes its entry from the application configuration, and **automatically sweeps the preset layouts list**, removing all dynamic grids generated for this NVR device.

---

## 4. Live View and Viewport Overlays

The main window of the program displays the live feed:
* **Camera Grid**: Displays RTSP streams or feeds directly from the Hikvision SDK.
* **Stream Quality Selection**: By right-clicking a camera viewport, you can select the **Main Stream** for highest resolution, or the **Sub Stream** to reduce network and graphics card load.
* **Double-Click Fullscreen Toggle**: Double-clicking with the left mouse button on any camera viewport instantly maximizes it to fill the entire active window area (single-viewport fullscreen). Double-clicking again restores the original multi-camera grid layout.
* **Auto-hiding Top Bar**: The top options toolbar (topToolBar) can automatically collapse to the top edge of the screen when the mouse cursor leaves its area (this option is configurable in Settings -> *„Automatically collapse top bar”* or directly using the pin icon on the top bar).
* **Multi-Monitor & Auxiliary Windows**: You can open independent additional (auxiliary) windows to run different grid layouts simultaneously on multiple screens or monitors. To open a new window, use the `Ctrl+N` keyboard shortcut, or click the **"New Window"** button on the hover-slide top toolbar. Each window can be configured with its own grid size and selected preset layout. To ensure maximum stability on multi-monitor configurations, all windows strictly launch centered on the primary display at 90% of its resolution.

### Viewport Overlay Buttons
In the bottom-right corner of each camera tile/viewport, a control panel with up to six functional icons is displayed when hovering the mouse cursor over it (depending on UI preferences):
1. **Camera Icon (Snapshot)**: Allows you to take a screenshot from the camera feed. The snapshot is saved in the full, native resolution of the stream directly from the decoder frame buffer, avoiding any losses due to the current size of the viewport tile or screen resolution scaling. Successful snapshot saving is confirmed by the camera icon flashing orange (`#ff7a00`) for exactly 1 second.
2. **Play Icon (Archive)**: Used to quickly open the recordings archive. Clicking this button automatically launches the timeline `PlaybackWindow` for this specific camera, starting the playback **exactly 15 minutes before the current system time** (a convenient quick backward offset).
3. **Circular Arrow Icon (Quick Playback / Miniplayer)**: Activates a quick in-viewport playback of camera archive recordings from the last 30 minutes directly inside the camera tile without leaving the live grid or launching the full archive window.
   * **Control Panel**: When active, a sliding control panel appears at the bottom of the viewport containing:
     * **Play/Pause**: Pauses or resumes the playback stream.
     * **Time & Offset Display**: Displays the current playback timestamp and its relative age compared to real time (e.g., `-12:34` represents 12 minutes and 34 seconds ago).
     * **Interactive Timeline Slider**: Allows clicking or dragging to seek anywhere within the 30-minute buffer. Available recording segments are highlighted with a teal background, and a red playhead marks the current position.
     * **Speed Multiplier**: Cycles through playback speeds (`1x`, `2x`, and `4x`) to scan footage rapidly.
     * **Close (✕)**: Closes the miniplayer and instantly returns the viewport to the live feed.
   * **Pannable Zoom support**: Just like in Live view, you can use the magnifying glass tool to zoom in on a region of the miniplayer, or hold the middle mouse button and drag to pan around.
4. **1:1 Icon (Native Scale)**: Toggles pixel-to-pixel video display mode. When enabled, the video is not stretched or distorted to fill the tile boundaries, but is instead centered and shown in its original native resolution. When this mode is active, the button background and "1:1" text are highlighted in bright neon light-turquoise.
5. **Magnifying Glass Icon (Interactive Zoom)**: Allows you to magnify any specific region of the video feed:
   * **Activation**: Clicking the icon toggles it into an active state (turquoise highlight). The cursor changes shape, and a tooltip instructs: *“Click and drag on camera feed to zoom”*.
   * **Operation**: Left-click and drag a rectangular marquee region over the live feed. The viewport will automatically crop and scale the selected area to fill the entire tile.
     * **Proportional Zoom**: Hold down the **Shift** key while drawing the zoom rectangle to force the selection to lock into a 16:9 aspect ratio, strictly constrained to the viewport boundaries.
     * **Panning the Zoomed Image (Pan Zoom)**: Once zoomed in, you can hold down the **middle mouse button (scroll wheel)** and drag the cursor to freely pan the magnified view around the video field of view. This works in Live view, the Playback Archive, and the Mini-player.
   * **Reset**: When zoomed, the magnifying glass icon changes its icon (red border with a minus sign). Clicking it immediately resets the zoom, returning to the full camera feed.
6. **Four-Arrow Icon (PTZ Control)**: Shown only on channels that the recorder reports as PTZ-capable (detected automatically via ISAPI `PTZCtrlProxy` / `PTZCtrl` capabilities; if the capability cannot be determined, the icon is shown anyway). Can also be disabled per recorder in **Recorder Settings** or per camera in **Recorder Cameras** using the PTZ toggle icon (useful for analog DVRs with fixed cameras). Clicking it toggles an on-screen PTZ pad on the left side of the viewport:
   * **Direction Buttons**: Press and hold any of the eight arrows (up, down, left, right and diagonals) to move the camera; it stops as soon as the button is released.
   * **Speed (center)**: Shows the PTZ speed (`1–7`, default `4`). Left-click increases it, right-click decreases it.
   * **+ / −**: Optical zoom in / out while held.
   * **Reposition**: Drag the grip handle in the top-left corner of the pad to move it anywhere inside the viewport (double-click the handle to reset its position).
   * **Keyboard**: In full screen, a 1x1 layout, or whenever the PTZ pad is open, the arrow keys pan and tilt the camera while held (`Esc` closes the PTZ pad in grid view). Movement also stops automatically when leaving full screen, switching camera or losing focus.

---

## 5. Screen Layouts, Presets, and Toolbar

Layouts allow you to organize the arrangement of cameras on the screen. From the **Presets** tab (star icon) you can:
* **Create New Presets**: Add your own layout with any configuration of columns and rows (e.g., 2x2, 3x3, 4x4).
* **Assign & Swap Cameras**: Drag any camera from the NVR camera list or Camera Search window and drop it directly onto a viewport in the main grid (or select a viewport and click the green **"+"** button). To swap two cameras in Live View, grab a tile and drag it directly onto another slot in the grid — the cursor changes to a grabbing hand and highlights the target cell cleanly; the right-click context menu option **"Swap viewports"** remains available as well.

### Top Bar Buttons (Top Tool Bar)
The top sliding toolbar provides a comprehensive set of navigation and application control buttons:
1. **Close Window (Red ✕ Button)**: Closes the active window. To prevent accidental clicks, it intercepts the closing event and prompts you with a dialog box to confirm exiting the application.
2. **Pin Button**: Controls the auto-hiding behavior of the top toolbar. When the pin is pointing vertically (pinned state), the bar is locked in place and remains permanently visible. When the pin is rotated by -45 degrees (unpinned state), the bar automatically slides upward out of view when the mouse leaves its area.
3. **Full Screen (Green Arrows Icon)**: Instantly switches the active window into fullscreen mode and back. In fullscreen mode, the arrows point inward (collapse), and in windowed mode, they point outward (expand).
4. **Minimize (Cyan Minimization Icon)**: Minimizes the application window to the taskbar. Restoring it returns the window to its exact previous state (e.g. maximized or fullscreen).
5. **⚙️ OPTIONS (OPCJE)**: Toggles the configuration options window. If the window is already open, clicking this button closes it.
6. **📺 NEW WINDOW (NOWE OKNO)**: Opens a new, independent, and fully configurable `Auxiliary Window`, perfect for expanding your camera layouts across multiple monitor setups.
7. **ARCHIVE**: Opens an empty `PlaybackWindow` (recordings player) with active timeline and calendar, allowing manual stream and camera channel selections from any configured NVR via the sidebar list.
8. **INSTRUCTIONS (INSTRUKCJA)**: Opens this manual window, loading the complete user documentation in English or Polish depending on your active locale.
9. **📊 STATS (STATYSTYKI) Switch**: Toggle switch to slide out the System Statistics monitoring panel from the left screen edge.
10. **Grid Lock Switch (Padlock)**: Switch that, when turned ON (highlighted in bright orange), disables grid-resizing actions on the adjacent grid buttons, protecting your active camera layout from accidental changes.
11. **Grid Size Selectors (from 1x1 to 9x9)**: A row of nine buttons that lets you instantly define the row and column structure of your viewport (from a single camera 1x1 view up to 81 simultaneous camera feeds in a 9x9 layout). The currently active size highlights in bright orange.
12. **More Options (Hamburger Menu with three lines)**: Button opening the sliding `Layout & Grid Tools` toolbox for advanced grid tuning, geometry adjustments, and debugging options (detailed below).
13. **Preset/View Buttons**: Dynamically rendered buttons on the right side of the toolbar representing your configured and visible preset layouts (e.g. *📹 NVR*, *View 1*, etc.). Clicking a button immediately switches the grid. The active view highlights in bright light-turquoise.

### Advanced Grid Customization & Ratios (Layout & Grid Tools)
Opening the Hamburger (More Options) menu brings up a specialized layout toolbox. To activate its controls:
1. **Unlock tools pane**: Toggle the "Unlock tools pane" switch at the very top. This is an explicit safety measure to prevent accidental changes to complex layouts.
2. **Custom Window Division (F2 or Press-and-Hold)**: The toolbox displays grid division buttons from 1x1 to 9x9. An extremely advanced feature is the ability to **override and edit division sizes**. If you click-and-hold any grid button with the left mouse button (or focus it and press **F2**), a text box appears. You can type any custom or asymmetrical division (such as `2x3`, `1x4`, etc.) and press Enter. The button is instantly reprogrammed, and clicking it applies your custom layout to the main viewport.
3. **Geometry Ratios**: Allows forcing the grid display to specific aspect ratios:
   * **16:9 Aspect Ratio**: Locks and scales the grid container to widescreen 16:9 format (standard for modern IP cameras).
   * **4:3 Aspect Ratio**: Adapts the grid container to the traditional 4:3 ratio (common in legacy analog/IP cameras).
4. **Grid Operations (Merge Highlighted Cells)**: Access the asymmetric cell merging feature (detailed in Section 9.2).

### View Groups, Collapsible Dock Boxes & Drag-and-Drop Organization
When managing many camera layouts, **Layout Groups** keep the top bar clean by bundling related **Custom Layouts**, **NVR Views**, and **NVR Grids** inside labeled, collapsible frames without interrupting live video streams or switching layouts prematurely.

#### Creating, Renaming & Deleting Groups
1. Open the Options panel (**{ICON:options}**) and select **Layout Groups** (the fourth tab below **Presets**).
2. Type a name in the **New group name...** field and click **Create group** (or press **Enter**).
3. Click any group header field inside the list to edit its name inline and press **Enter** to save.
4. Click the trash icon next to a group to delete the group container — all layouts inside remain safe and unharmed. Using **Ungroup all** dissolves every group while keeping all layouts intact.

#### Assigning Layouts & "Show also as ungrouped"
* Expand the bottom **All Layouts** / **Ungrouped** pool or any group card to toggle membership.
* Any layout (**Layout**, **NVR View**, **NVR Grid**) can belong to one or multiple groups at the same time.
* Even when a layout belongs to a group, you can turn on **Show also as ungrouped** next to that layout so an extra standalone shortcut button also stays visible on the top bar outside the groups.

#### Collapsed Pill vs. Expanded Group Frame
* **Collapsed state**: Renders as a compact pill of the exact same height as a standard view button, showing the NVR network icon and the group name in uppercase. If a layout inside that group is currently active, the collapsed button turns cyan and displays the **active view's name as a smaller subtitle** directly underneath the group name. Click the collapsed pill to smoothly expand the group.
* **Expanded state**: Smoothly animates open into a framed dock box displaying the NVR network icon, uppercase title, Pin toggle, and all member view buttons inside. Click the collapse chevron (`▾`) on the left of the group header to fold it back manually.

#### Pinning Open & Auto-Collapse Behavior ({ICON:pin})
Each group has a **Collapsed by default** toggle in **Layout Groups** that stays synchronized in real time with the **{ICON:pin} Pin** icon on its top-bar title bar:
* **Pinned open (vertical cyan pin / "Collapsed by default" OFF)**: The group stays expanded permanently until you collapse it manually or toggle the pin off.
* **Default-collapsed (tilted grey pin / "Collapsed by default" ON)**: Expanding a default-collapsed group lets you browse its views temporarily, then it **automatically collapses** as soon as you click anywhere outside the group, move the mouse cursor out of the top bar area, collapse the top bar itself, or open another default-collapsed group. Unpinning an already open group marks it as default-collapsed immediately while leaving it open until you click elsewhere or leave the top bar.

#### Drag-and-Drop Ordering & Line-Break Separators (`↵`)
* **Top-bar master sequence**: At the top of **Settings → Layout Groups**, drag chips horizontally inside the **Main top bar sequence** box to set the exact left-to-right display order of standalone view buttons, groups, and separators.
* **Reordering groups & inner views**: Drag group cards vertically (or use the up/down arrows) to reorder the group list, and expand any group card in Settings to drag its member layouts into your preferred order.
* **Adding Line-Break Separators (`Add separator`)**: Click **Add separator** to insert a violet `↵ Line break` chip anywhere in the top-bar sequence (click its `×` icon to remove).
* **Smart Separator Rule**: When adjacent groups next to a separator are **collapsed**, collapsed group buttons stay together on the same row in their exact configured order; once either side around the separator contains an **expanded** group, the separator automatically breaks lines cleanly before and/or after the expanded group so multi-row toolbars stay neatly aligned.
* All top-bar and group changes update live across main and auxiliary (`New Window`) screens while keeping existing RTSP/NVR camera streams running smoothly.

---

## 6. System Statistics Panel (System Stats)

Sliding out from the left edge of the Live View screen, this panel monitors the computer's health and the load generated by the application:
* **Monitored Parameters**:
  * **CPU / RAM**: Usage of the main processor (in % of all cores) and the RAM used directly by the `kvision` process and its related downloader subprocesses.
  * **GPU / VRAM**: Graphics card core utilization (in %) and the amount of VRAM graphic memory occupied by rendering and hardware decoding (supports full listing of GPU processes using the XML parser from `nvidia-smi`).
  * **NETWORK (Net)**: Actual download transfer speed of the application from all active live players, archive players, and recording download processes.
* **Multithreading (Stutter-Free)**: Process and GPU data collection runs on a separate system thread (`StatsWorker`). This prevents any micro-stuttering in video rendering (no frame drops).
* **Pin Feature**: Clicking the **"Pin"** button (pin icon) locks the panel in its expanded state.
* **Aesthetics**: The charts feature bright, neon-green borders, a gradient fill under the chart curve, and a balanced 35% background transparency to ensure text readability.

---

## 7. Playback Archive Player

Available by clicking the clock/play icon next to a specific camera or recorder. It allows for simultaneous viewing of archived recordings from multiple Hikvision cameras in full time synchronization.

### Timeline & Controls:
* **Quick Start (15 minutes back)**: When opening the archive from the live view, the player automatically starts from a moment falling **exactly 15 minutes before the current system time** (instead of starting at midnight). This allows for immediate viewing of an event that just occurred.
* **Navigation**: The timeline can be scrolled left and right by dragging it with the left mouse button.
* **Zoom (Scaling)**: You can smoothly change the timeline scale with the mouse scroll wheel (or Zoom buttons) – from viewing the entire day down to a precise 10-minute precision view.
* **Quick Zoom Shortcuts**: The bottom control bar features dedicated circular icon buttons to instantly scale the timeline view:
  * **„1h” icon**: Zooms the timeline in for detailed inspection over a 1-hour span.
  * **„8h” icon**: Zooms the timeline to display an 8-hour span.
  * **„24h” icon**: Resets zoom to fit the full 24-hour day on a single screen.
  * **Center (Target) icon**: Immediately centers the timeline so that the red playback indicator is exactly in the middle of the screen (replacing the old text button).
* **Date Navigation (Calendar & Days)**: Controls beside the displayed date allow rapid jumps:
  * **„<” (Previous Day)** and **„>” (Next Day)** buttons: Let you jump 24 hours back or forward instantly without opening the calendar dialog.
  * **Calendar icon**: Opens the calendar popup to select a specific date.
  * **Refresh icon**: Forces a fresh search of recordings. Clicking it sweeps the local cache of recording availability segments for all active channels and submits new queries to the NVR, which is highly useful to load files recorded just a few moments ago (replacing the old text button).
  * **Today (Today's date/number) icon**: Instantly jumps back to the current day (replacing the old text button).
* **Playback Speed Shortcuts**:
  * **„1x”, „2x”, and „4x” icons**: Instantly change the playback speed multiplier.
* **VCR Jump Buttons**:
  * **„15”, „45”, and „60” icons with circular arrows**: Let you quickly skip backward or forward by the specified number of seconds.
* **Recording Availability Bars**: Colored bars representing the found video segments on the recorder's disk are rendered below the timeline. A caching system prevents them from flickering while dragging.
* **Auto-follow (Indicator tracking)**: The playback indicator (vertical red line) is constantly monitored. If the indicator goes outside the visible range of the timeline, the view will automatically scroll to center it. This option is intelligently locked during manual indicator dragging by the user.

### Camera Side Panel in Playback Window
A vertical side list on the right edge of the player lists all configured NVRs and their camera channels:
* **Adding & Rearranging Channels (Drag & Drop & Click)**: Click a channel (or its **"+"** button) in the sidebar to add it to the active slot, or drag any camera directly onto any player slot (including empty slots) without interrupting or reloading already playing cameras. You can also drag player slots directly between each other on the archive grid to swap positions; clicking an active camera in the sidebar again removes it from the grid.
* **Channel Context Menu**: Right-clicking an active video slot in the playback grid opens a menu to:
  * Toggle video quality (Main Stream / Sub Stream).
  * Close/remove the active player from the archive playback.

---

## 8. Downloading Recordings (Downloader)

From the Playback Archive window, you can download selected segments of recordings directly to your computer's drive as MP4 files:
1. Click the download icon (downward arrow) next to the selected camera.
2. Select the time range (start and end of the recording).
3. Select the destination file save location.
4. Click **Download**.

### Advanced Download Features:
* **Sequential Segment Downloading (1GB parts)**: The program automatically splits your time range query into physical file segments (roughly 1GB each on the NVR drive) and downloads and converts them one by one (using temporary `.pspart` files that are converted directly to `.mp4` format). This ensures highly stable downloads of long duration ranges without memory overflow or FFmpeg conversion hangs.
* **Overall Progress Visualization**: The progress bar (bright teal color) displays the overall download progress for the camera across all segments. The status text overlaid on the progress bar shows the current part and percentages, e.g., `Downloading part 1 of 3... 45% (Overall: 15%)`, with an outline styling to guarantee legibility on any background.
* **Filename IP Cleaning**: Video filenames (and live/archive snapshots) are automatically stripped of NVR/DVR IP addresses to keep them clean and human-readable (e.g. `4_Wejscie_glowne_2026-06-15.mp4` instead of `<RECORDER_IP>_4_Wejscie...`).

---

## 9. Advanced Settings and Customization in Options Window

The options and configuration window (`SideBar`) consists of six dedicated tabs:

### 1. Viewport Details (Monitor Icon)
Displays advanced parameters of the currently selected grid tile. Allows you to:
* Type a custom **Primary Stream URL** (RTSP/ONVIF) and a **Secondary Backup URL** for manual configurations.
* Toggle muting/unmuting the audio channel of the selected camera feed.
* Input advanced decoder overrides in the **FFmpeg Options Override** text box.
  > [!TIP]
  > For the fastest stream connection and maximum stability over RTSP, the recommended parameters are:
  > ```ini
  > -analyzeduration 0 -probesize 500000 -fflags nobuffer -flags low_delay -rtsp_transport tcp
  > ```

### 2. Layout & Grid Tools (Sliders Icon)
Advanced screen grid customization options:
* Quick toggle for Full Screen mode.
* **Asymmetric Cell Merging (Merge Highlighted Cells)**: A highly advanced layout editor. Hold **Ctrl** or **Shift** and click to select multiple adjacent tiles on the grid, or use your keyboard by holding **Shift** and navigating with the **Arrow keys**, then click "Merge Highlighted Cells" to fuse them into a single larger viewport. This allows you to create fully custom asymmetric grid designs (e.g., one huge camera panel with smaller feeds surrounding it).

### 3. Recorders (Server Icon)
Full configuration manager for connections to Hikvision NVR/DVR devices (described in detail in Section 3).

### 4. Presets (Star Icon)
Manager for your saved grid layouts and camera assignments. Allows creating empty grid templates, reordering layouts by **drag-and-drop**, toggling their top-bar visibility (via the "Visible" switch), or activating them in the current window.

### 4a. Layout Groups (Groups Icon)
Dedicated workspace below **Presets** for grouping custom layouts, NVR views, and NVR grids into collapsible framed dock boxes on the top bar, configuring **Collapsed by default** / Pin defaults, inserting **Line break** separators (`↵`), toggling **Show also as ungrouped**, and customizing top-bar display order via drag-and-drop (described step-by-step in Section 5).

### 5. Settings (Gear Icon)
Allows adjusting global application settings:
* **Allow running multiple instances**: Checking this box allows launching multiple parallel copies of the KVision process (by default, it restricts runs to a single active instance).
* **Auto-collapse settings & Top bar transparency**: Customizes sliding animation timing for the top bar and statistics panel, plus the **Top bar background transparency (`0%–100%`)** slider (synced live across windows; `0%` = solid opaque dark surface, `100%` = fully transparent backdrop).
* **Allow swapping viewports**: The checkbox *„Allow swapping viewport places”* enables you to rearrange camera positions on the grid on the fly (Right-click source tile -> Choose "Swap viewports" -> Left-click target tile).
* **Right-click permissions**: Switches to lock/unlock interactive controls in the right-click context menu (Enable context menu, Allow swapping viewports, Enable 'Remove camera' option, Allow changing viewport settings, Enable stream Main/Sub quality selection).
* **Auto Unmute**: Automatically unmutes the audio stream of the active viewport when entering Full Screen mode.
* **Hide Cursor in Full Screen**: The checkbox *„Hide cursor in full screen mode”* automatically hides the mouse cursor after a brief inactivity period during fullscreen viewing to ensure an unobstructed view.
* **Language selection**: Instantly switches interface translation (System default, Polish, English).
* **UI Preferences**: Hide/show viewport status labels or control badges (such as auto-hiding the control overlays in the bottom right corner of tiles unless hovering).
* **Default FFmpeg Options & Bulk Update**: Allows configuring global FFmpeg options applied to new viewports (recommended: `-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`).
  * > **[RECOMMENDATION]** If you are migrating from an older version of KVision (prior to v2.4.5), it is highly recommended to change `-analyzeduration 0` to `-analyzeduration 100000` in the global settings and click "Update all cameras". Setting `0` on streams without an audio track causes delays in switching because FFmpeg will block for a hardcoded 5-second timeout waiting for audio packets. Setting a very low value (e.g., 100000 microseconds = 0.1s) completely resolves this issue while maintaining instant switching.
  * **Update all cameras button**: The button *„Zaktualizuj wszystkie kamery”* applies these global options to all configured viewports.
  * **Low-latency flags (`nobuffer`, `low_delay`)**:
    * `-fflags nobuffer` disables internal demuxer packet buffering to eliminate streaming lag over time, but might cause stuttering if your network connection to the camera is unstable.
    * `-flags low_delay` tells the decoder to output frames immediately, but can cause brief artifacts/smearing in streams that use B-frames under rapid movements.
  * **Override checkbox**: You can exclude specific viewports from global updates or dynamic defaults by checking **"Nie uwzględniaj zmian w globalnych ustawieniach FFMpeg"** in the individual Viewport Settings dialog. Useful for troubleshooting stuttering cameras.


### 6. Changelog (Clock/Document Icon)
Presents an interactive timeline showing the complete release history, updates, bug fixes, and feature additions of KVision, ensuring you have direct access to program updates details.

---

## 10. Keyboard Shortcuts and Mouse Controls

### Keyboard shortcuts:
| Key / Shortcut | Action |
|---|---|
| **F** / **F11** | Toggle Full Screen mode. |
| **M** | Mute / unmute audio (works for the active camera with audio). |
| **Space** | Play / Pause playback in the Playback Archive window. |
| **Alt + 1** to **Alt + 9** | Quick switch to a preset/layout at indices 1 to 9. |
| **Alt + Left Arrow** | Quick switch to the previous preset/layout in the collection. |
| **Alt + Right Arrow** | Quick switch to the next preset/layout in the collection. |
| **Arrow keys (Up/Down/Left/Right)** | Navigate and move the active focus/selection between camera viewports. |
| **Shift + Arrow keys** | Select multiple adjacent camera viewports simultaneously (used for cell merging, etc.). |
| **Ctrl + N** | Open a new, independent auxiliary window. |
| **+** / **-** | Zoom in / Zoom out (PTZ-capable Hikvision cameras). |
| **Arrow keys** (full screen / 1x1 / PTZ pad open) | Pan / tilt PTZ-capable Hikvision cameras while held; release to stop (`Esc` closes the PTZ pad). |
| **Shift** (drag marquee) | Force marquee selection to lock in a 16:9 aspect ratio during interactive zoom. |
| **Esc** | Exit Full Screen mode / cancel active viewport selection. |

### Mouse interaction:
* **Left mouse button**:
  * **Double-click** on a camera viewport in the grid maximizes it to full screen. Another double-click restores the grid view.
  * Drag the timeline in the Playback window to navigate.
* **Middle Mouse Button (Scroll wheel click & drag)**:
  * Drag to pan and move the digitally zoomed/magnified image around the viewport field of view (works in Live, Archive, and Mini-player).
* **Right mouse button (Context Menu)**:
  * Opens a quick settings menu for the selected viewport (allows removing the camera from the grid, changing between Main/Sub streams, or accessing individual display parameters).
* **Mouse Scroll Wheel**:
  * Adjusts scale (Zoom) of the timeline in the playback archive player.

---

## 11. Taking Snapshots and Path Configuration

The application allows you to quickly capture high-quality snapshots from any camera viewport in both Live View and Playback Archive mode.

### Taking Snapshots:
1. A camera icon overlay button is available in the bottom-right corner of each viewport (detailed in Section 4).
2. Clicking the camera icon captures the frame and saves it as a JPEG image (quality 98 - virtually lossless).
3. A successful capture is confirmed by the camera icon flashing orange (`#ff7a00`) for exactly 1 second.
4. **Full Resolution**: In Playback Archive mode, snapshots are saved at the stream's full native source resolution directly from the decoder's frame buffer, regardless of the active viewport size on screen or display scaling.

### Saving Path Configurations:
1. Go to the **Settings** tab (gear icon in the options window).
2. Under the **Saving** ("Zapis") section, you can configure the default paths:
   * **Default snapshots path**: Folder where snapshots will be saved (defaults to `~/Obrazy/CCTV`).
   * **Default recordings path**: Folder where downloaded MP4 videos will be saved (defaults to `~/Wideo/CCTV`).
3. Clicking the `...` browser button opens your operating system's native folder selector (Breeze in KDE).
4. **Browser Button Behavior**: The directory picker opens precisely at the path typed in the text field (if it exists). If the field is empty, invalid, or pointing to a folder you don't have access to, the dialog falls back and opens at your home directory (`~/`).

### User Interface Settings (UI):
1. Go to the **Settings** tab (gear icon in the options window) or open the **Options** ("Opcje") window.
2. In the **User Interface Settings** section, you can customize the visibility of elements overlaid on the camera kafelki/viewports:
   * **Show channel status in the top left corner of the viewport** (default enabled) — Displays stream loading, playing, and connection status information.
   * **Show camera info in the bottom left corner of the viewport** (default enabled) — Displays the camera name retrieved from the Hikvision recorder.
   * **Show control icons in the bottom right corner of the viewport only when hovering** (default enabled) — Automatically hides the control button panel (snapshot, archive, 1:1 pixel-to-pixel, region zoom) when the mouse cursor is outside of that specific camera viewport. The icons appear instantly as soon as you move your mouse over the viewport (no click required) and disappear when leaving, maximizing the visibility of your camera streams.
   * **Show info fields only when hovering** (default disabled) — Analogous option that hides the status on top-left and name on bottom-left of viewports, displaying a completely clean camera stream unless the cursor is moved over that specific camera tile.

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
