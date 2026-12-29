# KVision VMS

[![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](https://www.gnu.org/licenses/gpl-3.0)
[![Buy Me A Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-Donate-yellow.svg?style=flat&logo=buy-me-a-coffee&logoColor=black)](https://buymeacoffee.com/arkanis)

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **Support KVision:** If you find this software useful and enjoy using it, you can support its development by [buying me a coffee](https://buymeacoffee.com/arkanis)! ☕

> [!IMPORTANT]
> **Important Disclaimer & User Information:**
> * **Original Author:** This project is a fork and modification of the original [cctv-viewer](https://github.com/iEvgeny/cctv-viewer) created by **Evgeny S. Maksimov** ([@iEvgeny](https://github.com/iEvgeny)).
> * **Built with AI Assistance:** This version has been heavily modified and built using **Gemini** and **Claude** AI assistants.
> * **Not a Professional Programmer:** I am not a professional software developer. This is a personal project created for my own needs.
> * **Use At Your Own Risk:** The program is provided "as is", without warranty of any kind. You use this software entirely at your own responsibility and risk.
> * **Do Not Contact Me for Support:** Please do not contact me with support questions, bug reports, or help requests. I cannot and will not provide technical support.
> * **NEVER Run As Root:** For security and safety reasons, **NEVER run this program as root or with administrator privileges**. 
>
> **Project Goal:** This project was created for the sole purpose of allowing me to completely abandon Windows on my system by replacing the essential camera viewing and playback functionality of the Hikvision iVMS-4200 software on Linux.

---

## About KVision VMS

**KVision VMS** is a high-performance VMS (Video Management System) class desktop application designed for simultaneous viewing of live video feeds (RTSP/ONVIF) and deep integration with Hikvision NVR/DVR video recorders (both Live view and synchronized Playback archives).

It is designed for Linux users who need a robust, lightweight, and smooth alternative to bloated proprietary software.

---

## Detailed Application Features

### 📺 Live View Grid & Viewport Interactions
* **Camera Assignment (Drag & Drop or Click-to-Add)**: Drag and drop any camera directly from the Recorder camera list or Camera Search window onto any viewport in the Live View grid, or select a viewport and click the **"+" (Add)** button.
* **Viewport Swapping (Drag & Drop or Context Menu)**: Drag any camera tile directly onto another slot in the Live View grid (with a grabbing-hand cursor and visual target highlight) to swap their positions instantly, or use the **"Swap viewports"** option in the right-click context menu.
* **Camera Removal**: Quickly clear/remove a camera stream from any grid viewport using the right-click context menu (**"Remove camera"**) with a safety confirmation dialog.
* **Double-Click to Maximize**: Double-click any camera viewport in the grid to maximize it to full screen. Double-click again to restore the grid layout.
* **Individual Viewport Settings**: Customize RTSP transport protocols, volume levels, and display properties for each viewport individually via the context menu (**"Change settings"**).
* **Multi-Monitor & Auxiliary Windows**: Spawn multiple independent auxiliary viewport windows (via the **"New Window"** button or `Ctrl+N` shortcut) to display different camera grid layouts simultaneously across multiple screens or monitors.
* **Real-Time Bidirectional Configuration Sync**: Instantly synchronizes NVR settings, local camera names, and layouts collection definitions bidirectionally in real-time between the main window and all open auxiliary windows using high-performance file watching (`QFileSystemWatcher`). Window positioning and active layout selection indices remain strictly isolated per window via dynamic, automatic unique window ID allocation.


### 🔍 Advanced Image Controls & Zooming
* **Interactive Viewport Zooming (Region Selection)**: Enter zoom mode by clicking the magnifying glass icon on any viewport. Click and drag a rectangular marquee over the video stream to crop and zoom into that specific region. Click the icon again to reset the zoom.
* **Proportional Zoom Selection**: Hold the `Shift` key while drawing the zoom rectangle to lock the selection to a 16:9 aspect ratio, preventing distorted crops.
* **Pan Zoom**: Click and hold the middle mouse button (scroll wheel) and drag to freely pan the zoomed-in video stream around the viewport.
* **1:1 Pixel Mapping Mode**: View camera streams in their native pixel-to-pixel resolution without any scaling distortion.
* **Mouse Wheel Zoom (Fullscreen)**: Scale the stream dynamically in fullscreen mode by holding the `Ctrl` key and scrolling the mouse wheel.

### 🔌 Hikvision NVR/DVR Deep Integration
* **Auto-Discovery (ISAPI + Hybrid SDK Fallback)**: Enter your NVR/DVR IP or hostname and credentials to automatically discover and list all active camera channels (analog BNC/coax channels on Hybrid DVRs and IP channels via `NET_DVR_GET_IPPARACFG_V40` when HTTP ISAPI is unavailable).
* **Built-in TCP Port Reachability Verifier**: Click **"Test Ports"** inside NVR Settings to run concurrent TCP connectivity probes for the **SDK** (`8000`), **RTSP** (`554`), and **HTTP** (`80`) ports with latency measurements (ms) and per-port guidance. Viewports also display explicit OSD diagnostics when Live View fails due to an unreachable RTSP port.
* **Remote Recorder (WAN / NAT) Mode**: Dedicated per-recorder toggle for remote sites accessed over the Internet/VPN/NAT. Enabling it automatically enforces **RTSP over TCP**, extends FFmpeg probe buffers and timeouts (`3s` analyzeduration, `2 MB` probesize, `15s` socket timeout, `20s` demuxer timeout without `nobuffer`), uses Sub-Stream (`02`) in multi-camera grids and seamlessly switches to Main Stream (`01`) when enlarged or in `1x1` view (unless Sub-Stream is manually forced), staggers multi-camera startup, applies exponential reconnect backoff, and locks manual viewport FFmpeg overrides so global LAN defaults cannot break WAN streams.
* **Automatic NVR Preset Grid**: Click **"Generate Grid"** in the recorders panel to automatically generate a tailored viewport layout (preset) mapping all discovered cameras to an optimal grid size.
* **Dynamic Quality Selection**: Manually toggle between **Main Stream** (high resolution) and **Sub Stream** (low bandwidth/CPU load) for any viewport via the context menu to save system resources and network bandwidth.
* **Local Camera Renaming (Custom Names)**: Clicking the edit icon (pencil) on a camera tile in the recorder channel list allows setting a custom, local name for that camera. The name update is immediately reflected on the tile, live players, and playback timeline. Custom names are saved locally in the settings JSON and do not alter the physical NVR device. The custom name can be reset to the NVR default at any time.
* **Disable Inactive Channels**: Toggle unused DVR/NVR channels individually or in bulk in the recorder camera list so they stay hidden from the Archive Playback sidebar (skipping unnecessary retention/motion lookups), Camera Search, thumbnail generation, and NVR preset grid generation, while preserving your custom settings across re-discovery.
* **PTZ Pan / Tilt / Zoom Control**: Automatically detects PTZ-capable Hikvision channels via ISAPI (per IP and HTTP port) and displays a responsive, draggable 8-direction D-pad overlay with speed control (`1–7`), optical zoom (`+` / `−`), arrow-key navigation, fail-safe movement stop, and quick per-recorder / per-camera PTZ disable toggles for fixed analog channels (with interactive virtual PTZ simulation in `--demo` mode).

### ⏱️ Synchronized Playback Archive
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

### 📸 Snapshot Capture & Path Configuration
* **Instant Snapshot Capturing**: Take high-quality, virtually lossless snapshots (JPEG format, quality 98) directly from any active viewport in both Live View and Playback Archive.
* **Camera Icon Overlay**: Viewports feature a subtle camera overlay icon in the toolbar. Clicking it flashes the icon orange (`#ff7a00`) for exactly 1 second to confirm successful capture.
* **High-Resolution Archive Captures**: Playback snapshots are captured at the stream's full native source resolution directly from the decoded frame buffer in memory, bypassing any display scaling or window size constraints.
* **Custom Paths Configuration**: Configure default storage paths for snapshots (`~/Obrazy/CCTV` by default) and downloaded videos (`~/Wideo/CCTV` by default) inside the **"Saving" ("Zapis")** section of the Settings panel.
* **Native KDE Directory Browser**: Click the `...` browser buttons to open a native-style KDE directory selector. The dialog opens precisely at the folder currently shown in the text input, falling back to the user's home folder (`~/`) if the field is empty or points to a non-existent path.

### 📥 Archive Recording Downloader
* **Direct MP4 Downloader**: Export archived footage segments simultaneously for multiple selected cameras directly to local MP4 files using unified dark rounded cards, per-camera color stripes, aligned output path rows, and consistent `CctvButton` controls.
* **Flexible Timeframe Range & Presets**: Pick exact start/end times or click quick duration presets (`+15m`, `+30m`, `+1h`, `+2h`) with a live duration badge and one-click **Select all / Deselect** channel controls.
* **Visual Progress Bar**: Track the download process in real-time, with download bandwidth correctly accounted for in the System Statistics panel.

### 📊 Multi-Threaded System Statistics Panel
* **Slide-Out Overlay**: Hover and slide the left edge of the screen to reveal a diagnostic monitoring overlay.
* **Metrics Tracked**:
  * **CPU & RAM**: Total system CPU load (%) and the memory consumed by `kvision` and its download subprocesses.
  * **GPU & VRAM**: Core graphics card utilization and video memory usage (real-time XML parsing of `nvidia-smi` data, filtering only relevant process allocations).
  * **Network Bandwidth**: Live download speed aggregated from all active video players and download subprocesses.
* **Pin Feature**: Click the pin icon to keep the stats panel locked open, or let it slide away automatically.
* **Stutter-Free Video Rendering**: Calculations are performed on a separate thread (`StatsWorker`) to guarantee zero frames are dropped during 60 FPS video rendering.

### 🛠️ Global Application Settings & UI
* **Auto-Collapsing Top Bar & Adjustable Transparency**: The top options toolbar automatically collapses when the mouse leaves its boundary to maximize video workspace. This behavior is toggleable in Settings or directly using the pin icon on the top bar, and the top bar background transparency can be tuned (`0%–100%`) in **Interface Settings**.
* **View Groups & Collapsible Top Bar Organization**: Organize custom views and NVR grid buttons into named collapsible groups in **Settings → Layout Groups**, reorder buttons and groups cleanly via drag-and-drop, insert line-break separators (`↵`) between expanded rows, pin open or default-collapse individual groups directly from their title bar, and keep the active inner view subtitle visible right on collapsed group pills.
* **Top Bar Controls**: Compact layout controls on the top bar: fullscreen button (with green visual state), window minimize button (with cyan/blue icon), grid locking switch, options, and a hamburger menu for advanced options.
* **Close Confirmation**: Intercepts both system window close buttons and exit button actions, requesting a Polish/English confirmation before quitting.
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

### 🗂️ How Layout Grouping Works (`Settings → Layout Groups`)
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
   * Drag view rows vertically in **Presets**, or drag group cards, group members, and chips inside **Main top bar sequence** to set the exact left-to-right top-bar layout — live camera streams keep running smoothly during reorders (`holdActiveDuringMove`).
   * Insert **Line break (`↵`)** separators to split rows neatly: collapsed group pills stay inline on the same row, while expanded groups trigger clean row breaks around the separator. All groups, pins, visibility flags, and ordering sync live to **Auxiliary (`New Window`)** monitors.

### 💻 Headless CLI Remote Control & Live Inspection (SSH / Console)
You can inspect a running KVision instance and configure or toggle the built-in LAN **Web Remote Control** panel directly from SSH or a terminal **without `DISPLAY` or Wayland**. Commands talk to the running desktop instance over a user-scoped local IPC socket (`kvision-ctl-<hash>`) as the same OS user (or `sudo -u <user>`), and work identically with installed packages and `.AppImage` binaries (supporting `--config <path>` and `--demo`). On Linux, `libPlayCtrl.so` is lazy-loaded so CLI output and `--json` stay completely clean without `XOpenDisplay` noise.

```bash
# Check binary version and the actually running instance version (PID, uptime, mismatch warning)
kvision version
kvision version --running          # print only the running version (exits 1 if not running)
kvision version --running --json

# Show running instance status, station name, config path, and WebUI URLs
kvision status
kvision status --json

# Show live WebUI Remote Control status (or saved KVision.conf if not running)
kvision remote status
kvision remote status --json --require-running

# Interactive terminal setup wizard (hidden password input — ideal over SSH)
kvision remote setup

# Configure and enable WebUI in one command (safe password input via stdin)
printf 'StrongPass123\n' | kvision remote enable --user admin --port 8787 --https --station-name "Gate" --password-stdin

# Update IP ACL rules or regenerate self-signed TLS cert live
kvision remote config --allow-private true --allow-ip "10.0.0.0/24" --block-ip "192.168.1.99"
kvision remote config --regen-cert

# Disable WebUI immediately (the CLI IPC bridge stays active)
kvision remote disable
```

* When KVision is **not** running, `kvision remote enable|config|disable` validates your settings and writes them offline to `KVision.conf` (including the Digest `passwordHash`) so they apply on next start — pass `--require-running` in scripts to fail instead.
* When KVision **is** running, changes take effect immediately and sync live to the desktop *Settings → Remote Control* panel.

#### Remote Launch / Stop over SSH on a Selected User Account (Linux)
To start, stop, restart, or inspect the KVision desktop GUI over SSH inside any logged-in Linux user's graphical session (Wayland or X11 — Arch, Debian, Ubuntu, Fedora, Rocky/EL9, NixOS, Flatpak, or AppImage), install `kvision-ctl` globally directly from GitHub:

```bash
# Global system-wide install (Arch, Debian, Ubuntu, Fedora, Rocky/EL9)
curl -fsSL https://raw.githubusercontent.com/Arkanista/KVision/master/tools/kvision-ctl.sh | bash

# User-local install without sudo (e.g. NixOS):
curl -fsSL https://raw.githubusercontent.com/Arkanista/KVision/master/tools/kvision-ctl.sh | bash -s -- --local

# Or from a cloned repository:
sudo ./tools/kvision-ctl.sh install
```

Once installed, run `kvision-ctl` from anywhere without specifying paths:

```bash
kvision-ctl -u user start -- -f -k      # Launch fullscreen/kiosk in user 'user' GUI session
kvision-ctl -u user status              # Check running status and detected Wayland/X11 session
kvision-ctl -u user --activate restart  # Restart and switch active VT/monitor to user 'user'
kvision-ctl -u user stop                # Graceful shutdown (--force for SIGKILL fallback)
kvision-ctl update                      # Update to the latest version from GitHub
kvision-ctl uninstall                   # Remove installed kvision-ctl
```

---

## Screenshots

| Live View Grid (3x3) & Layout Groups | Synchronized Archive Playback & Timeline |
| :---: | :---: |
| <a href="images/screenshot_main_grid.png"><img src="images/screenshot_main_grid.png" width="350" alt="Live View Grid (3x3) & Layout Groups"/></a> | <a href="images/screenshot_archive_playback.png"><img src="images/screenshot_archive_playback.png" width="350" alt="Synchronized Archive Playback & Timeline"/></a> |

| NVR Camera List & Thumbnails | Hikvision NVR Recorders Manager |
| :---: | :---: |
| <a href="images/screenshot_nvr_cameras.png"><img src="images/screenshot_nvr_cameras.png" width="350" alt="NVR Camera List & Thumbnails"/></a> | <a href="images/screenshot_nvr_settings.png"><img src="images/screenshot_nvr_settings.png" width="350" alt="Hikvision NVR Recorders Manager"/></a> |

| Presets & Custom Badge Colors | Layout Groups & Top-Bar Ordering |
| :---: | :---: |
| <a href="images/screenshot_presets.png"><img src="images/screenshot_presets.png" width="350" alt="Presets & Custom Badge Colors"/></a> | <a href="images/screenshot_layout_groups.png"><img src="images/screenshot_layout_groups.png" width="350" alt="Layout Groups & Top-Bar Ordering"/></a> |

| System & Monitoring Settings | User Interface & Context Menu Settings |
| :---: | :---: |
| <a href="images/screenshot_app_settings.png"><img src="images/screenshot_app_settings.png" width="350" alt="System & Monitoring Settings"/></a> | <a href="images/screenshot_ui_settings.png"><img src="images/screenshot_ui_settings.png" width="350" alt="User Interface & Context Menu Settings"/></a> |

| Archive Recording Downloader (MP4 Export) |
| :---: |
| <a href="images/screenshot_download_recordings.png"><img src="images/screenshot_download_recordings.png" width="350" alt="Archive Recording Downloader (MP4 Export)"/></a> |

---

## System Requirements & Dependencies

### Hardware Environment (Tested On)
The application has been extensively developed and tested across multiple hardware configurations on CachyOS (Arch Linux derivative) running **KDE Plasma 6.6.5 on Wayland**:

**Machine 1 (High-end Desktop):**
- **Operating System:** CachyOS Linux x86_64
- **Kernel:** Linux 7.0.11-1-cachyos
- **Desktop Environment:** KDE Plasma 6.6.5 (KWin Wayland)
- **CPU:** AMD Ryzen 9 5950X (16 Cores / 32 Threads)
- **System Memory:** 64 GB RAM
- **Graphics Card:** NVIDIA GeForce RTX 5070 Ti (16 GB VRAM)

**Machine 2 (Production Environment):**
- **Operating System:** CachyOS Linux x86_64
- **Kernel:** Linux 7.0.11-1-cachyos
- **Desktop Environment:** KDE Plasma 6.6.5 (KWin Wayland)
- **CPU:** Intel Core i7-9700F (8 Cores @ 4.70 GHz)
- **System Memory:** 16 GB RAM
- **Graphics Card:** NVIDIA GeForce GTX 1070 Ti (8 GB VRAM)
- **Performance Details:** Running on a 4K monitor displaying a 30-camera grid view.
  - **CPU System Usage:** ~20%
  - **GPU Utilization:** 25-30%
  - **Total System RAM Usage:** ~5 GB (Application consumes ~2-2.5 GB)
  - **VRAM Usage:** 1-2 GB

**Machine 3:**
- **Operating System:** CachyOS Linux x86_64
- **Kernel:** Linux 7.0.11-1-cachyos
- **Desktop Environment:** KDE Plasma 6.6.5 (KWin Wayland)
- **CPU:** AMD Ryzen 5 5600X (6 Cores / 12 Threads @ 4.65 GHz)
- **System Memory:** 64 GB RAM
- **Graphics Card:** NVIDIA GeForce RTX 3060 Ti (8 GB VRAM)

### Software Dependencies
To build and run the application, the following packages are required:

* **Runtime Dependencies:**
  - `qt5-declarative` (Qt5 QML & `QtQuick.Shapes` modules; on Debian/Ubuntu `QtQuick.Shapes` is packaged separately as `qml-module-qtquick-shapes`)
  - `qt5-multimedia` (Qt5 Multimedia module)
  - `qt5-quickcontrols` (Qt5 Quick Controls 1)
  - `qt5-quickcontrols2` (Qt5 Quick Controls 2)
  - `qt5-graphicaleffects` (Qt5 Graphical Effects)
  - `qt5-svg` (Qt5 SVG icon rendering)
  - `ffmpeg` (>= 5.0 recommended for advanced RTSP network timeout features)
  - `qt5-wayland` *(optional, for native Wayland support)*
  - `plasma5-integration` *(optional but recommended on KDE Plasma 6; restores your system cursor theme and Qt 5 desktop integration — see [System Cursor Theme & Qt 5 Desktop Integration](#system-cursor-theme--qt-5-desktop-integration))*
  - *Note: Hikvision SDK shared libraries are pre-bundled under `src/hikvision_sdk/lib/` and automatically set up via the build configuration or Pacman package.*

* **Build Dependencies:**
  - `cmake` (>= 3.10)
  - `qt5-tools` (for translation compilation `lrelease`)
  - `git`

---

## Getting Started

To clone this repository, make sure you include the submodules:
```bash
git clone --recurse-submodules https://github.com/arkanista/kvision.git
```

### Pre-compiled Packages (`v3.4.1` & Automated Rolling Builds)

Pre-built binary packages for **Windows x64**, **Arch Linux / CachyOS**, **Debian / Ubuntu / Linux Mint (`.deb`)**, and **Universal Linux (`AppImage`)** are attached directly to the [v3.4.1 Release](https://github.com/Arkanista/KVision/releases/tag/v3.4.1) (latest automated builds from `master` are also published under [`linux-latest`](https://github.com/Arkanista/KVision/releases/tag/linux-latest) and [`windows-latest`](https://github.com/Arkanista/KVision/releases/tag/windows-latest)).

#### 1. Universal Linux (`AppImage`) — Works on Any Modern Distribution
Best if you want a zero-dependency single-file executable that works across Debian, Ubuntu, Linux Mint, Fedora, Arch, etc. (`glibc >= 2.35`, i.e., Ubuntu 22.04+, Debian 12+, Linux Mint 21+):
* **[Download KVision-3.4.1-x86_64.AppImage](https://github.com/Arkanista/KVision/releases/download/v3.4.1/KVision-3.4.1-x86_64.AppImage)**
```bash
chmod +x KVision-3.4.1-x86_64.AppImage
./KVision-3.4.1-x86_64.AppImage
```

> [!NOTE]
> **AppImage runtime notes:**
> * **Ubuntu 22.04 / 24.04+ (missing FUSE 2):** Fresh Ubuntu installations do not ship `libfuse2` by default. If launching the AppImage fails with a FUSE error, either install FUSE 2 (`sudo apt install libfuse2` on Ubuntu 22.04 or `sudo apt install libfuse2t64` on Ubuntu 24.04+) or run it directly without FUSE via `./KVision-3.4.1-x86_64.AppImage --appimage-extract-and-run`.
> * **Display server:** The AppImage bundles Qt platform plugins for both **X11 / XWayland (`xcb`)** and **native Wayland (`wayland`)**.

#### 2. Flatpak (`x86_64`)
* **[Download KVision-3.4.1-x86_64.flatpak](https://github.com/Arkanista/KVision/releases/download/v3.4.1/KVision-3.4.1-x86_64.flatpak)**
```bash
flatpak install --user KVision-3.4.1-x86_64.flatpak
flatpak run io.github.arkanista.KVision
```

#### 3. Fedora, RHEL & Rocky Linux (DNF Repository & `.rpm`)

**Official Signed DNF/RPM Repository (Recommended — Automatic Updates):**
```bash
curl -fsSL https://arkanista.github.io/KVision/rpm/install.sh | sudo bash
```
Once added, KVision stays up to date automatically via `sudo dnf upgrade`.

Or download and install the matching `.rpm` manually:

| Package File (`v3.4.1`) | Compatible Distributions |
| :--- | :--- |
| [`kvision-3.4.1-1.fc44.x86_64.rpm`](https://github.com/Arkanista/KVision/releases/download/v3.4.1/kvision-3.4.1-1.fc44.x86_64.rpm) | **Fedora 44** |
| [`kvision-3.4.1-1.fc45.x86_64.rpm`](https://github.com/Arkanista/KVision/releases/download/v3.4.1/kvision-3.4.1-1.fc45.x86_64.rpm) | **Fedora 45** |
| [`kvision-3.4.1-1.el9.x86_64.rpm`](https://github.com/Arkanista/KVision/releases/download/v3.4.1/kvision-3.4.1-1.el9.x86_64.rpm) | **RHEL 9 / Rocky Linux 9 / AlmaLinux 9** |

```bash
sudo dnf install ./kvision-3.4.1-1.<distro>.x86_64.rpm
```

#### 4. Debian, Ubuntu & Linux Mint (APT Repository & `.deb` Downloads)

**Official Signed APT Repository (Recommended — Automatic Updates):**
```bash
curl -fsSL https://arkanista.github.io/KVision/apt/install.sh | sudo bash
```
Once added, KVision stays up to date automatically via `sudo apt update && sudo apt upgrade` (supports `amd64` on Ubuntu 22.04/24.04/26.04/26.10, Debian 12/13, and Linux Mint 21.x/22.x/23.x). Public key and manual DEB822 setup are also available at **[arkanista.github.io/KVision](https://arkanista.github.io/KVision/)**.

Or download the `.deb` file matching your base distribution manually (native `.deb` packages link dynamically against your distribution's system FFmpeg ABI):

| Package File (`v3.4.1`) | Compatible Distributions |
| :--- | :--- |
| [`kvision_3.4.1-1_debian12_amd64.deb`](https://github.com/Arkanista/KVision/releases/download/v3.4.1/kvision_3.4.1-1_debian12_amd64.deb) | **Debian 12 (`bookworm`)**, **LMDE 6 (`Faye`)** |
| [`kvision_3.4.1-1_debian13_amd64.deb`](https://github.com/Arkanista/KVision/releases/download/v3.4.1/kvision_3.4.1-1_debian13_amd64.deb) | **Debian 13 (`trixie`)**, **LMDE 7 (`Gigi`)** |
| [`kvision_3.4.1-1_ubuntu22.04_amd64.deb`](https://github.com/Arkanista/KVision/releases/download/v3.4.1/kvision_3.4.1-1_ubuntu22.04_amd64.deb) | **Ubuntu 22.04 LTS (`jammy`)**, **Linux Mint 21.x** (`Vanessa` / `Vera` / `Victoria` / `Virginia`) |
| [`kvision_3.4.1-1_ubuntu24.04_amd64.deb`](https://github.com/Arkanista/KVision/releases/download/v3.4.1/kvision_3.4.1-1_ubuntu24.04_amd64.deb) | **Ubuntu 24.04 LTS (`noble`)**, **Linux Mint 22.x** (`Wilma` / `Xia` / `Zena`) |
| [`kvision_3.4.1-1_ubuntu26.04_amd64.deb`](https://github.com/Arkanista/KVision/releases/download/v3.4.1/kvision_3.4.1-1_ubuntu26.04_amd64.deb) | **Ubuntu 26.04 LTS (`resolute`)**, **Linux Mint 23.x** |
| [`kvision_3.4.1-1_ubuntu26.10_amd64.deb`](https://github.com/Arkanista/KVision/releases/download/v3.4.1/kvision_3.4.1-1_ubuntu26.10_amd64.deb) | **Ubuntu 26.10** |

To install the matching `.deb` package (use `apt install ./file.deb` rather than `dpkg -i` so all Qt5/QML and FFmpeg runtime dependencies are pulled automatically; on Ubuntu make sure the `universe` repository is enabled):
```bash
sudo apt update
sudo apt install ./kvision_3.4.1-1_<distro>_amd64.deb
```
*(You can also build `.deb` or `AppImage` packages locally with `./tools/build_deb.sh` and `./tools/build_appimage.sh`.)*

#### 5. Arch Linux / CachyOS / Manjaro (`Pacman` Repository & Manual Install)

**Official Signed Pacman Repository (Recommended — Automatic Updates):**
```bash
curl -fsSL https://arkanista.github.io/KVision/arch/install.sh | sudo bash
```
Once added, KVision stays up to date automatically via `sudo pacman -Syu`.

Or download and install the package manually:
* **[Download kvision-3.4.1-1-x86_64.pkg.tar.zst](https://github.com/Arkanista/KVision/releases/download/v3.4.1/kvision-3.4.1-1-x86_64.pkg.tar.zst)**

To install the downloaded package:
```bash
sudo pacman -U kvision-3.4.1-1-x86_64.pkg.tar.zst
```

> [!NOTE]
> The Arch Linux package is built automatically in CI using `archlinux:latest` (and `./tools/build_arch.sh`) with modern system libraries including FFmpeg 9 (`libavutil.so.61` / `libavformat.so.63`) on Arch Linux / CachyOS.

#### 6. NixOS / Nix Flakes (`x86_64-linux`)
Run directly without installing:
```bash
nix run github:Arkanista/KVision
```
Or add to your NixOS configuration `flake.nix`:
```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    kvision.url = "github:Arkanista/KVision";
    kvision.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nixpkgs, kvision, ... }: {
    nixosConfigurations.<hostname> = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [{
        environment.systemPackages = [
          kvision.packages.x86_64-linux.default
        ];
      }];
    };
  };
}
```

#### 7. Windows 10 / 11 (x64 Installer & Portable ZIP)
* **Installer (`.exe`):** **[Download KVision-windows-x64-setup.exe (v3.4.1)](https://github.com/Arkanista/KVision/releases/download/v3.4.1/KVision-windows-x64-setup.exe)** — Inno Setup wizard with Start Menu / Desktop shortcuts, per-user or system-wide install, and an uninstaller.
* **Portable (`.zip`):** **[Download KVision-windows-x64.zip (v3.4.1)](https://github.com/Arkanista/KVision/releases/download/v3.4.1/KVision-windows-x64.zip)** — compiled with MSVC 2022, Qt 5.15.2, FFmpeg 8.1.4 (trimmed), and Hikvision SDK. Extract anywhere and run `kvision.exe`.

> [!NOTE]
> The Windows builds are currently unsigned; on first launch Windows SmartScreen may show an *"Unknown publisher"* warning (*More info → Run anyway*).

### Building from Source (Arch Linux / CachyOS)

The easiest and recommended way to build and install the application from source on Arch-based distributions is by using `makepkg`, which automatically resolves and installs all required dependencies.

1. Navigate to the Arch packaging directory:
   ```bash
   cd kvision/packaging/arch
   ```
2. Build the package (the `-s` flag will automatically download and install all missing dependencies via `pacman`, and `-i` will install the built package):
   ```bash
   makepkg -si
   ```

### Building on Ubuntu / Debian (and other derivatives)

KVision is fully compatible with Ubuntu, Debian, and other derivatives. The build system dynamically configures the shared library search paths (RPATH) based on your system's library directory layout (e.g., `/usr/lib/x86_64-linux-gnu` under Ubuntu's multi-arch layout vs `/usr/lib` on Arch Linux).

> [!NOTE]
> Starting from version 2.2.7, you **do not** need to manually configure `/etc/ld.so.conf.d/` or run `ldconfig` to fix missing `libhcnetsdk.so` errors. The build system automatically sets the correct RPATH, resolving library paths seamlessly!

Here is the step-by-step installation guide:

#### Option A: Quick Automated Installer (Recommended)
You can build and install KVision with all dependencies in a single step using the provided setup script:
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### Option B: Manual Step-by-Step Installation

1. **Enable the Universe repository and install required dependencies:**
   *(Note: On Ubuntu 22.04 / 24.04 LTS, Qt5 multimedia packages are hosted in the `universe` repository).*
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
     qtwayland5 # optional for native Wayland support
   ```

2. **Clone the repository with submodules:**
   ```bash
   git clone --recurse-submodules https://github.com/Arkanista/KVision.git
   cd KVision
   ```

3. **Configure and build the application:**
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```

4. **Install the application:**
   ```bash
   sudo cmake --install build
   ```

5. **Run KVision:**
   ```bash
   kvision
   ```

### 🌐 Remote Recorders (WAN / NAT / Internet) & Port Forwarding Guide

> [!WARNING]
> **Security Best Practice — Prefer a VPN Over Opening NVR Ports:**
> * Exposing DVR/NVR ports (`8000` SDK, `554` RTSP, `80`/`443` HTTP) directly to the public Internet is strongly discouraged — even if vendor "Stream Encryption" is enabled. Encrypting the media payload alone does not protect the recorder's exposed web server, RTSP daemon, SDK listener, or login surface against unauthenticated firmware exploits, *Illegal Login Lock* DoS attacks, or closed-source vendor implementation bugs.
> * Whenever infrastructure permits, **tunnel traffic through a VPN** (e.g., **WireGuard**, **Tailscale**, **OpenVPN**, or **IPsec**). A VPN keeps all recorder ports closed to the Internet, avoids NAT/ALG and multi-port forwarding headaches, and encrypts **all** traffic (video, audio, Digest Auth credentials, ISAPI, PTZ, and SDK) using audited cryptography instead of relying on proprietary NVR firmware security. *(You can still enable **"Remote recorder (WAN / NAT)"** over a VPN tunnel when operating across high-latency WAN or cellular links.)*
> * If port forwarding is strictly unavoidable, lock forwarded ports down on the router firewall to a strict **source IP allowlist** rather than exposing them to the open Internet (`0.0.0.0/0`).

If you are migrating from **Hikvision iVMS-4200**, note a critical architectural difference when connecting to remote sites behind a router/NAT:

* **iVMS-4200** tunnels almost everything (login, Live View, and playback) over a single proprietary **SDK port (`8000`)**.
* **KVision** separates traffic into three standard ports:

| Port | Default | Purpose in KVision | Required for Remote Live View? |
| :--- | :---: | :--- | :---: |
| **SDK** | `8000` | Authentication, NVR status, fallback channel discovery, archive timeline fallback (`NET_DVR_FindFile_V40`), archive playback & downloads | **Required** |
| **RTSP** | `554` | **All Live View video streaming** (via FFmpeg / `QmlAV`) | **REQUIRED** (forward on router!) |
| **HTTP / ISAPI** | `80` | Fast XML camera discovery & primary archive timeline search | Optional (falls back to SDK when closed) |

#### Checklist for Remote NVR / DVR Sites
1. **Verify Port Reachability:** Open **NVR Settings** (gear icon), enter your remote IP/domain and ports, and click **"Test Ports"**.
   * Both **SDK** (default `8000`) and **RTSP** (default `554`) must show **Open**.
   * If **SDK** is open but **RTSP** is unreachable, KVision will log in and discover cameras, but Live View tiles will show **`RTSP port (554) unreachable`** — you must forward the RTSP port (`554` or your custom external RTSP port mapped to the recorder's internal `554`) on the remote router or connect over a VPN (e.g., WireGuard / Tailscale / OpenVPN).
   * Note that if you remap RTSP externally on your router (e.g., external `10554` → internal `554`), enter `10554` in the recorder's **RTSP Port** field in KVision.
2. **Enable "Remote recorder (WAN / NAT)":**
   * Check **"Remote recorder (WAN / NAT)"** in the recorder's settings panel.
   * KVision will automatically enforce `TCP` RTSP transport, use larger WAN-safe FFmpeg probe buffers and timeouts (`15s`–`20s`), stream Sub-Stream (`02`) in multi-camera grids while seamlessly switching to Main Stream (`01`) when a camera is enlarged (unless Sub-Stream is manually forced), stagger multi-camera startup, and use exponential reconnect backoff.
3. **Avoid Port Scanning Lockouts (*Illegal Login Lock*):**
   * Hikvision firmware locks accounts for ~30 minutes after several consecutive failed logins (`HTTP 401`). Double-check your username and password before clicking **Discover Cameras**.

---

### 🔧 Troubleshooting: Video Streams & Ubuntu / Debian Setup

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

### Manual Build using CMake (Any Linux distribution)

If you are not using Arch Linux or Ubuntu, you can build the application manually using CMake.

1. **Install Dependencies:** Ensure you have installed all required runtime and build dependencies listed above using your distribution's package manager.
   For Arch/CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
   *(Note: `qt5-wayland` or `qtwayland5` is highly recommended for native Wayland support).*
2. **Configure the build directory:**
   ```bash
   cd kvision
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. **Compile the project:**
   ```bash
   cmake --build build -j$(nproc)
   ```
4. **Install the application:**
   ```bash
   sudo cmake --install build
   ```

### Building on Windows (x64)

KVision supports native 64-bit Windows builds using **MSVC 2022**, **Qt 5.15.2**, **FFmpeg**, and the **Hikvision Windows SDK (`EN-HCNetSDK`)**:
- **Automated CI Build:** Use the included GitHub Actions workflow (`.github/workflows/build-windows.yml`) to automatically compile KVision and produce a portable `KVision-Windows-x64.zip` bundle with all required DLLs.
- **Local Build & Configuration Guide:** See [BUILD_WINDOWS.md](BUILD_WINDOWS.md) for complete step-by-step instructions on building locally with CMake/Ninja/MSVC, deploying with `windeployqt`, locating `%APPDATA%\KVision\KVision.ini`, and migrating settings between Linux and Windows.

For detailed usage instructions, check out the documentation files:
- [English User Manual (INSTRUCTIONS.md)](INSTRUCTIONS.md)
- [Polish User Manual (INSTRUKCJA.md)](INSTRUKCJA.md)
- [Windows Build Guide (BUILD_WINDOWS.md)](BUILD_WINDOWS.md)

---

## 🖥️ Desktop Scaling on KDE Plasma

Starting from version 2.4.4, KVision automatically detects and correctly applies fractional desktop scaling (e.g., 125%, 145%, 150%) configured in KDE Plasma settings by enforcing native High DPI pass-through policies in Qt. The user interface should now scale correctly out-of-the-box without any manual intervention.

### Native Wayland Support

To ensure the best scaling experience and performance under Wayland, make sure you have the optional `qt5-wayland` package installed on your system. This allows KVision to run natively on Wayland instead of falling back to XWayland.

For Arch Linux / Manjaro / CachyOS:
```bash
sudo pacman -S qt5-wayland
```

For Debian / Ubuntu / Linux Mint:
```bash
sudo apt install qtwayland5
```

### System Cursor Theme & Qt 5 Desktop Integration

KVision is built on Qt 5. On KDE Plasma 6 (and other modern desktops) a Qt 5 application that cannot find the Qt 5 platform theme plugin falls back to a generic cursor instead of your system cursor theme. Installing the Qt 5 integration package for your desktop fixes this and also makes KVision pick up your system style, fonts, and file dialogs:

| Distribution | Command |
| :--- | :--- |
| **Arch Linux / CachyOS / Manjaro** | `sudo pacman -S plasma5-integration` |
| **Fedora / RHEL / Rocky Linux** | `sudo dnf install plasma-integration-qt5` |
| **Debian 13+ / Ubuntu 24.10+ (KDE)** | `sudo apt install plasma5-integration` |
| **Debian 12 / Ubuntu 22.04–24.04 (KDE)** | `sudo apt install plasma-integration` |
| **openSUSE Tumbleweed / Leap** | `sudo zypper install plasma5-integration-plugin` |

On GNOME / GTK desktops (or if the cursor theme is still not inherited), set it explicitly, e.g. `XCURSOR_THEME=Adwaita XCURSOR_SIZE=24 kvision`, or configure `qt5ct` and launch with `QT_QPA_PLATFORMTHEME=qt5ct`. The AppImage and Flatpak builds bundle their own Qt and are not affected by this note.

### Manual Scaling Override (Legacy/Fallback)

If you are running an older version, an unusual configuration, or simply wish to manually force a different scaling factor than the rest of the system, you can still override the application scaling using environment variables.

For example, to force **150%** scaling, launch the application from the terminal with:
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

*(You can permanently apply this by editing the application launcher `kvision.desktop` in the KDE menu editor and adding these variables to the "Environment variables" field).*

---

## 💡 Recommended FFmpeg Options

For Hikvision and general low-latency camera streaming over RTSP, we recommend configuring new streams with the following FFmpeg Override settings in the app:

```text
-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay -rtsp_transport tcp
```

> **[RECOMMENDATION]** If you are migrating from an older version (prior to v2.6.0), it is highly recommended to change `-analyzeduration 0` to `-analyzeduration 100000`. Setting `0` on streams without an audio track causes delays in switching because FFmpeg will block for a hardcoded 5-second timeout waiting for audio packets. Setting a very low value (e.g., 100000 microseconds = 0.1s) completely resolves this issue while maintaining instant switching.

These parameters provide the lowest latency, fastest stream connection, and maximum stability over RTSP, preventing the camera streams from falling behind (drift) over long operational periods. The `-rtsp_transport tcp` option forces TCP transport instead of UDP for maximum stream stability on standard networks.

### What are the effects of these low-latency flags?
1. **`-fflags nobuffer`**: Instructs FFmpeg to process and output packets immediately without waiting to analyze and buffer the stream.
   - *Advantage*: Prevents video streams from accumulating delay over time.
   - *Side effect*: Disabling the packet buffer makes the stream more sensitive to network stutters. If the connection is unstable, you may experience minor frame stutters.
2. **`-flags low_delay`**: Prevents the decoder from waiting for out-of-order frames, forcing it to decode and present frames as soon as they arrive.
   - *Advantage*: Reduces decoding latency by a few frames.
   - *Side effect*: If your camera is configured to produce B-frames (highly compressed bidirectional frames), you might experience brief visual smearing or artifacts during rapid movement.

### How to manage or disable these options:
- **Global configuration**: You can edit the global default FFmpeg command-line options in the **Settings** tab (Gear icon).
- **Bulk Update**: You can apply your modified global settings to all active viewports by clicking the **"Update all cameras"** button in the settings window.
- **Viewport override**: If you have a specific camera on a bad network connection that suffers from stuttering, you can exclude it from global settings. Open the individual **Viewport Settings** dialog, check the **"Do not include global FFmpeg settings changes"** checkbox, and edit its options independently (e.g. remove `-fflags nobuffer`).

---

## License

This project is licensed under the GPL v3 License.
