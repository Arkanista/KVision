# Changelog

All notable changes to this project will be documented in this file.

## [3.4.6-beta.1] - 2027-01-02

KVision VMS **3.4.6-beta.1** fixes the Windows `HCNetSDK` component initialization path and adds Unicode module preloading and Win32 error diagnostics for portable network-share launches (#20), and introduces a global **Remember top bar pin state** option with reactive cross-window sync and clean hot-reload behavior.

### Windows HCNetSDK & Network-Share Diagnostics (#20)

* **Fixed `NET_SDK_INIT_CFG_SDK_PATH` base directory**: Always passes the parent directory containing `HCNetSDK.dll` and `HCNetSDKCom\` instead of `HCNetSDKCom` itself (since `HCCore.dll` / `Core_GetComPath` unconditionally appends `HCNetSDKCom/`), preventing doubled-path `SDK error 113` failures.
* **Unicode DLL preloading & exact Win32 diagnostics**: Preloads `libcrypto-1_1-x64.dll` / `libeay32.dll`, `libssl-1_1-x64.dll` / `ssleay32.dll`, `libiconv2.dll`, `HCCoreDevCfg.dll`, and `HCGeneralCfgMgr.dll` via `LoadLibraryExW(..., LOAD_WITH_ALTERED_SEARCH_PATH)` before `NET_DVR_Init()`, logging exact `GetLastError()` codes and `FormatMessageW` descriptions on failure. Also logs `NET_DVR_SetSDKInitCfg` results for `LIBEAY_PATH` and `SSLEAY_PATH`.
* **Path safety & cleaner DLL search**: Replaced `SetCurrentDirectoryW` with `SetDllDirectoryW`, added `usedDefaultChar` checks in `WideCharToMultiByte(CP_ACP, ...)` to catch non-ANSI paths on shares without 8.3 short names, fixed the missing backslash in component-existence logging, added `libcrypto`/`libssl` to the diagnostic check list, and added `sdkcomponentpath.h` layout/length-budget helpers (`tests/test_sdk_component_path.cpp`).

### Top Bar Pin Persistence

* **Global *Remember top bar pin state* option**: Added `View/rememberTopBarPin` with independent persisted states for Live (`View/topBarAutoCollapse`, shared across Main and Auxiliary windows) and Archive Playback (`View/archiveTopBarAutoCollapse`) under Settings → Top Bar Behavior. Mutually exclusive with **Show top bar by default when opening window**.
* **Independent Archive top bar behavior**: Pinning or unpinning the top bar inside the **Archive Playback** window no longer affects the Live windows (and vice versa). When **Remember top bar pin state** is enabled, Archive saves and restores its own state across restarts via `View/archiveTopBarAutoCollapse`; when disabled, both Live and Archive start from **Show top bar by default when opening window**, and toggling the pin in Archive only affects the Archive window locally. Also kept the Archive left sidebar stationary when the top bar auto-shows or auto-hides in all themes (Cloud and KVision, `overlay` and `push`).
* **Hot-reload, WebUI & UX fixes**: Guarded `loadViewSettings()` so unrelated INI hot-reloads or unchecking `rememberTopBarPin` no longer reset manual pin toggles (including in already-open auxiliary windows), seeded both remembered states from each window's live pin state when enabling the option so neither bar unexpectedly collapses, routed WebUI `showTopBarByDefault` toggles through `applyShowTopBarByDefault()` to preserve mutual exclusion, renamed `pinnedNow` to `autoCollapseNow` in `PlaybackWindow.qml`, and added full translations across all 23 languages.

### UI Consistency

* **Unified modal dialog headers (`DialogHeaderBar.qml`)**: Extracted the Download dialog's themed header bar (icon badge, accent title/subtitle, close `×` button with localized Close tooltip) into a reusable `src/DialogHeaderBar.qml` component and applied it across all modal dialogs (`DownloadDialog`, `ViewportSettingsDialog`, `NvrStatusDialog`, `CameraRenameWindow`, `NvrCamerasWindow` rename dialog, `OptionsPanel` import-paths and GPU-info modals), replacing duplicated headers and matching `Theme.dialogRadius` consistently across KVision and Cloud themes.
* **Accurate pre-release version display & comparison**: `CMakeLists.txt` now auto-detects the exact git tag (falling back to `GITHUB_REF` / `GITHUB_REF_NAME` in CI) so pre-release, beta, rc, and custom builds always display their full label (e.g. `3.4.6-beta.1`) in the About tab, window titles, logs, and `kvision version`. `RootWindow.qml`'s `parseVersion()` / `compareVersions()` now support SemVer pre-release ordering (`beta.1 < beta.2 < rc.1 < stable`).

## [3.4.5] - 2026-12-31

KVision VMS **3.4.5** restores reliable recording availability bars in viewport Quick Playback on Hikvision recorders with long continuous recording chunks, adds a dedicated motion-detection lane with a persisted toggle and unavailable-state icon, hardens Hikvision SDK session ref-counting via `SdkSessionRegistry`, improves Windows non-ASCII SDK path handling via 8.3 short paths, and extracts modular QML/JS/C++ components with unit tests.

### Quick Playback

* **Recording availability bar regression fixed**: Restored the `-6 h..+2 h` search window (matching `3.4.3`/`3.0.1`; motion-event lookup remains narrow at `-40 min..+15 min`) after the narrowed `-90 min..+10 min` window introduced in `3.4.4` caused Hikvision ISAPI to return `0` segments for active continuous recording chunks that started more than 90 minutes earlier.
* **Automatic `-24 h..+2 h` fallback retry for very long chunks**: If the initial `-6 h..+2 h` Quick Playback search returns `0` segments, KVision now retries once with a widened `-24 h..+2 h` window to catch extra-long continuous recording files (>6 hours).
* **Dedicated 2 px motion-detection bar & persisted toggle**: Added a dedicated 2 px motion-detection lane above the 30-minute Quick Playback recording bar (with a 1 px divider, `Theme.timelineMotionBar` color matching Archive Playback, and a full-height playhead). The new motion icon button toggles the bar on/off (remembered in `QSettings` via `quickPlaybackShowMotion` and kept in sync across open viewports), shows a crossed-out muted icon with an explanatory tooltip when motion detection is disabled or unavailable, and supports click-to-retry on failure.
* **Consistent signal matching, HTTP 401 SDK fallback & ISAPI diagnostics**: Normalized IP and numeric channel matching in Quick Playback `onMotionSearchFinished` (matching `onSearchFinished` / `onSearchFailed`), fixed translated tooltip/error contexts in `QuickPlaybackBar.qml` (`qsTranslate(...)`), allowed `HikvisionISAPI` to safely fall back to `NET_DVR_FindFile_V40` on HTTP `401`/`403` when an authenticated SDK session already matches the recorder (`hasMatchingSession` + `acquireSession`/`releaseSession`, zero extra logins and clearing cached auth on stale Digest nonces), added diagnostic logging (HTTP status, `responseStatusStrg`, time range, and XML snippet) when ISAPI returns zero matches, and themed the Quick Playback close button with `Theme.osdDanger` / `Theme.osdText` tokens.

### Reliability, Modularization & Tests

* **SDK session concurrency & registry unification**: Extracted `src/sdksessionregistry.h` (`SdkSessionRegistry<LONG, NET_DVR_DEVICEINFO_V40>`) and switched `HikvisionManager` to use it directly, unifying ref-counting and deferred logout retirement across both primary and shared sessions. Serialized `testPortsAsync()` SDK login probes with `LoginFlightGuard`, deduplicated `acquireSession()`/`getSession()`, restricted `HikvisionArchivePlayer` forced shared-session relogin strictly to stale-session errors (so device limit errors like `800` / `NET_DVR_DEV_NET_OVERFLOW` no longer tear down active shared sessions), skipped spurious `PlayM4_Stop`/`PlayM4_CloseStream` calls when playback is interrupted before `SYSHEAD`, and made recorder session/status host-key matching case-insensitive.
* **Windows non-ASCII SDK path fallback (`GetShortPathNameW`)**: Added a null `HCNetSDK.dll` module guard and preferred the 8.3 DOS short path before `CP_ACP` conversion in `hikvisionsdkopenssl.h` when configuring SDK module and OpenSSL paths.
* **Modular QML/JS extraction & unit tests**: Extracted `src/QuickPlaybackBar.qml` from `Player.qml`, shared `src/imports/CCTV_Viewer/Utils/HostUtils.js` from `NvrSettingsPanel.qml`, and pure C++ helpers `src/sdkportutils.h` and `src/quickplaybacktime.h` (exposed via `Context::parseQuickPlaybackTime`), covered by `tests/test_session_and_utils.cpp` (port resolution, time validation including midnight wrap, shared/primary retirement, and 8-thread concurrency).

## [3.4.4] - 2026-12-30

KVision VMS **3.4.4** hardens Hikvision SDK session lifetime and NVR/DVR status diagnostics following #20, adds a floating draggable viewport Quick Playback bar with direct time jump, Archive (`1×1`), and single-camera Download shortcuts, improves WebUI clarity and theme consistency, and restricts Snap Store publishing to stable releases.

### NVR/DVR Status & SDK Session Reliability

* **Exact SDK error codes on status read failures (#20)**: `NvrStatusWorker` now logs and displays `NET_DVR_GetLastError()` whenever `NET_DVR_GetDVRWorkState_V30` fails (instead of a generic message with no code), making permission, unsupported-command, timeout, and session errors directly diagnosable.
* **Ref-counted shared-session safety**: Added `HikvisionManager::acquireSession()` / `releaseSession()` and switched NVR status checks, PTZ/keyframe workers, and discovery warm-up to use them so reusing a shared session holds a reference and cannot be logged out underneath an active SDK call. Legacy `getSession()` no longer returns un-refcounted shared handles.
* **Automatic stale-session eviction & single retry**: Added `HikvisionManager::invalidateSession()` and `SdkLoginGuard::isStaleSessionError()` (`7, 8, 9, 10, 12, 73, 102, 154`) so dead or dropped SDK sessions are evicted (or safely retired for shared sessions) and retried once on NVR status checks instead of staying cached indefinitely.
* **SDK login lockout/auth-failure backoff (`SdkLoginGuard`)**: Automatic background login retries now back off after Hikvision authentication or lockout errors (`1, 47, 153`) to avoid exhausting the recorder's failed-login threshold or extending an existing lockout.

### Viewport Quick Playback

* **Floating & vertically draggable playback bar**: The Quick Playback module now floats with a 2 px viewport margin and rounded corners, and includes a centered drag grip to move it vertically (revealing video underneath; double-click to reset to the bottom).
* **Editable `HH:mm:ss` time input**: Type a time directly in Quick Playback (`H:mm:ss` or `HH:mm:ss`) and press `Enter` to seek, validated against the visible 30-minute timeline range (including midnight wrap).
* **Open in Archive (`1×1`) at playhead time**: New Quick Playback button opens the Archive Playback window in `1×1` mode positioned at the exact current playhead timestamp.
* **Single-camera Download shortcut**: New Quick Playback button opens the Download dialog pre-populated exclusively for that camera with a convenient range starting at the current playhead.
* **Localized status messages & faster, safer seeking**: Localized `"Connecting..."` and `"Loading archive..."` in `HikvisionArchivePlayer`, fixed `qpSlider` binding loss and early-seek race conditions when moving the playhead before availability finishes loading, narrowed the Quick Playback search window (`-90 min..+10 min` when clock offset is known, `-3 h..+1 h` otherwise) for faster availability bars, and normalized host/channel signal matching.

### WebUI Improvements

* **Highlighted Close buttons across all themes**: All modal **Close** buttons and auxiliary **Close window** actions now use semantic danger styling (`--err`, `--err-solid`, `--err-bg`, `--on-danger`) so they stay clearly highlighted in every theme, including Cloud Dark and Cloud Light.
* **Matching main window frame & cleaner header layout**: The main window panel shares the same accent border frame as auxiliary window panels. Both main and auxiliary headers explicitly label the **Active view** with status badges (**Enabled**, **Active**, **Quick playback**, **Errors**, **GPU**) stacked beneath and action buttons aligned cleanly to the right.
* **SVG icons on WebUI buttons**: Reused existing built-in vector icons across WebUI action buttons, modal controls, and dynamic Fullscreen / Hide badges toggles.

### CI & Packaging

* **Snap builds restricted to stable releases**: `release-tag.yml` now skips Snap Store builds and publishing on pre-release/beta tags.

## [3.4.3] - 2026-12-30

KVision VMS **3.4.3** fixes the bottom-clipped recorder actions dropdown menu reported in #20, adds real Hikvision SDK login verification to **Test Ports**, fixes Windows portable launches from SMB/UNC network shares, and improves reliability when editing recorders or checking NVR health status.

### Recorder Menu & Diagnostics

* **Recorders `•••` dropdown menu no longer clipped at the bottom (#20)**: The actions menu on recorder cards now opens in the window overlay, automatically flips upward when near the bottom edge of the Settings window, and stays clamped inside window bounds so **Delete** and every other action remain accessible.
* **Real Hikvision SDK login verification in Test Ports**: In addition to testing TCP reachability for the SDK, RTSP, and HTTP ports, **Test Ports** now performs a single-shot Hikvision SDK authentication check. When an active session already matches the entered address, port, and credentials it is reported immediately without an extra login attempt; otherwise a standalone login/logout probe runs and displays exact SDK error codes (wrong credentials, account lockout, connection timeout, user limit, or SDK initialization failure).

### Recorder Save & Status Fixes

* **Windows portable launches from SMB/UNC shares (#20)**: Explicitly configures HCNetSDK's module directory (`NET_SDK_INIT_CFG_SDK_PATH`) and OpenSSL DLL paths directly from `HCNetSDK.dll`'s own folder before `NET_DVR_Init()` so launching from network shares or shortcuts with a different working directory still locates `HCNetSDKCom\` and OpenSSL DLLs cleanly, and logs `NET_DVR_GetLastError()` if SDK initialization fails.
* **Cleaner edits via Save changes**: Saving changes without re-discovery now logs out stale SDK sessions when the address, port, or credentials change, normalizes host keys for status matching, and updates `hikvision://` viewport URLs across NVR and custom layouts when the recorder address changes.
* **Accurate SDK port in NVR health monitoring**: Background NVR status checks now prefer the configured `sdkPort` (including numeric strings) before falling back to the legacy `port` field or default `8000`.

## [3.4.2] - 2026-12-29

KVision VMS **3.4.2** makes reviewing recordings feel much faster and smoother, with live picture previews while dragging the timeline in both **Archive Playback** and **30-minute Quick Playback**, natural gliding timeline navigation, smoother mouse text selection across settings and dialogs, and general polish.

### Live Picture Previews While Dragging (Archive & Quick Playback)

* **See the footage as you drag**: Grabbing and dragging the red playhead in **Archive Playback** — or the 30-minute **Quick Playback** slider right inside a live camera tile — now shows the picture for that moment across all loaded cameras in real time, instead of waiting until you let go. Dragging over gaps without footage clears the image and shows a clear "no recording" notice.
* **Instant scrubbing over already-seen moments**: Frames you have already viewed are kept in memory so sliding back and forth over the same part of a recording responds immediately without waiting for the recorder (audio stays muted while dragging).
* **Faster jumps with automatic compatibility**: Where your recorder supports jumping directly within an open recording, KVision uses it for quicker updates; on older or stricter recorders, it automatically falls back to standard playback requests.
* **Customizable in Settings → Playback**: You can turn live preview while dragging on or off at any time, and adjust the preview image width (`160–1920 px`, default `640 px`) and preview memory per camera (`8–1024 MB`, default `64 MB`).
* **Note on NVRs with mechanical hard drives (HDD)**: Responsiveness when dragging across uncached footage depends on drive seek speed and recorder load — your results may vary when using mechanical drives in NVRs. Previously viewed moments in memory remain instant, and you can disable live preview anytime under *Settings → Playback* while keeping smooth timeline scrolling.

### Smooth, Gliding Archive Timeline

* **Natural momentum & gentle zooming**: Releasing the Archive timeline while dragging lets it glide smoothly and slow to a stop (click anywhere to stop it immediately). Zooming with the mouse wheel or touchpad now scales smoothly in fine steps around your cursor.
* **Easy horizontal scrolling & edge panning**: Scroll sideways using a touchpad or `Shift` + mouse wheel, and hold the dragged playhead near the left or right edge to automatically scroll further through the day.

### Smoother Text Selection & Everyday Polish

* **Reliable mouse text selection everywhere**: Fixed an issue where selecting text with the mouse inside scrollable settings pages could accidentally start scrolling instead of highlighting text. Text fields, multi-line boxes, numeric inputs, and group rename fields now show a proper text cursor and clear theme-matched selection highlights.
* **Cleaner built-in User Manual**: Fixed formatting of code blocks in the in-app manual and removed unwanted horizontal scrolling.
* **Packaging & developer improvements**: Hardened Linux AppImage packaging and added optional automated playback tests and a recorder simulator for testing without hardware.

### Acknowledgements

* Special thanks to **cloudit24/KVision** for the original live-scrubbing and gliding-timeline design adapted and expanded for KVision.

## [3.4.1] - 2026-12-29

KVision VMS **3.4.1** refines everyday comfort and visual consistency across every color theme. It introduces smooth, push-aside drag-and-drop animations for organizing recorders and layout groups, collapsible camera thumbnails that remember your preference, roomier menus and dialogs designed to fit Polish and other longer languages without clipping, and consistent styling across dialogs, settings navigation, and toolbar buttons.

### Animated Push-Aside Drag-and-Drop Reordering

* **Smooth reordering on the Recorders list**: Dragging a recorder card now gently pushes neighboring cards aside in real time to open up the exact landing spot, making it clear where the recorder will end up — even when some recorders have their thumbnails collapsed and others are expanded.
* **Animated reordering in Layout Groups**: Both the top-bar preview strip and the layout order strip inside each group now smoothly shift neighboring badges out of the way as you drag, including across wrapped multi-row layouts, so arranging tabs and groups feels natural and predictable.

### Collapsible Recorder Camera Thumbnails

* **Collapse or expand individually or all at once**: Each recorder card with cameras now includes a dedicated toggle button to smoothly fold away or reveal its thumbnail previews, and a new button in the Recorders header lets you collapse or expand thumbnails for every recorder in a single click.
* **Expanded by default and remembered automatically**: All camera thumbnails start expanded as before, and both your overall preference and any per-recorder overrides are saved automatically across restarts (and preserved if you edit a recorder's address).

### Roomier Menus, Buttons & Multi-Language Readability

* **No more cut-off menu labels**: The three-dots menu on recorder cards now automatically adapts its width to fit the longest option cleanly across all languages — including Polish — eliminating clipped text and tight side margins.
* **Roomier Cloud top-bar "More" menu**: The overflow menu in Cloud themes now sizes itself to fit its contents comfortably, and the manual shortcut uses a concise **"User manual"** label so it never overflows or gets truncated.
* **Larger Layout & Grid Tools window**: The standalone Layout & Grid Tools window is now wider, arranges the selected viewport's Video Fit options in a spacious 2×2 grid, gives button rows room proportional to their text, and wraps longer checkbox labels cleanly.
* **More comfortable Viewport Settings dialog**: Widened the Viewport Settings dialog, enlarged and wrapped field labels and the global FFmpeg checkbox text, and organized the Video Fit selector into a clean 2×2 button grid with clear contrast in every theme.

### Unified Theme Polish Across Modals, Controls & Settings

* **Consistent dialogs in Cloud and KVision themes**: Both the **Viewport Settings** and **Recorder Status** dialogs now match the active theme's window surfaces, headers, footers, section cards, borders, text fields, badges, and buttons across Cloud Dark, Cloud Light, KVision Dark, KVision Grey, and KVision Light.
* **Cleaner, uniform Settings sidebar**: Removed indentation before sub-pages in KVision themes, equalized font sizes, icon sizes, and row heights across every navigation item, and renamed **Settings** to **General settings** for clearer organization.
* **Stronger contrast where it mattered most**: Boosted active tab background contrast in **KVision Light** and **KVision Grey**, fixed inactive `1×1`–`9×9` grid-size button labels in **KVision Light** so they remain crisp against dark round buttons, adapted Audit Log badges and Layout Tools switches to every theme, and updated Cloud maximize/restore icons for a cleaner match.

### Acknowledgements & Documentation

* **Community credit in About**: Added a dedicated acknowledgement and clickable link for **cloudit24** in **Settings → About** for parallel fork development and inspiration behind several KVision features.
* **System cursor guidance**: Added documentation explaining which desktop integration packages keep your system cursor theme consistent on Linux/KDE desktops.

## [3.4.0] - 2026-12-29

KVision VMS **3.4.0** brings a complete visual overhaul with **five built-in color themes** for both the desktop app and the built-in Web Remote Control panel, a flexible **top bar display mode** that can slide down without covering your cameras, a **redesigned Recorders page** with live thumbnails and smooth drag-and-drop reordering, plus stronger live stream reliability and broad everyday polish.

### Five Color Themes & Synchronized Web Remote Control

* **Choose the look that fits your control room**: Switch instantly — without restarting — between **KVision Dark** (the classic dark slate look), **KVision Grey** (neutral balanced mid-gray), **KVision Light** (bright, high-contrast daytime theme), **Cloud Dark**, and **Cloud Light** (clean, calm neutral layouts with subtle borders and flat view tabs).
* **Dedicated Color Themes settings page**: All appearance options now live neatly under **Settings → User Interface → Color Themes**, complete with a live palette preview and wider dropdown menus where every option fits comfortably without clipping.
* **Consistent Web Remote Control theming**: Your browser-based remote panel can automatically follow your desktop theme or use its own independent theme selection, keeping cards, buttons, checkboxes, grid previews, audit log rows, and charts legible and visually matched across dark and light modes.
* **Dark, readable video overlays in every theme**: Camera titles, status labels, timestamps, quick playback controls, and PTZ overlays stay crisp and legible over live video even when using bright light themes.

### Flexible Top Bar Modes (Overlay & Push) and Cloud Layout

* **Never hide the top row of cameras**: Choose between **Overlay** (the bar floats over the top of the video grid), **Push** (the camera grid smoothly shrinks proportionally as the bar slides down so nothing is covered), or follow the selected theme's default. This behavior applies consistently across the main window, auxiliary multi-monitor windows, and the Archive playback window.
* **Cloud full-width navigation bar**: Cloud Dark and Cloud Light feature a streamlined edge-to-edge top bar with left-aligned view tabs, clear labeled shortcuts, a compact overflow menu with an integrated 3×3 grid size selector and lock toggle, and a solid opaque background for maximum clarity.
* **Direct Download shortcut everywhere**: A dedicated **Download** button is now immediately accessible from the main top bar in all themes, alongside a quick **Return to live view** shortcut inside Settings and clear **Layout Tools** access.

### Redesigned Recorders Management with Thumbnails & Drag-and-Drop

* **At-a-glance recorder cards**: Each configured recorder now shows its connection state, active camera count (clickable to open the full camera list), encryption indicator, thumbnail generation progress, and a two-row grid of live camera preview thumbnails.
* **Consistent styling per theme**: In KVision themes, recorder cards are framed with matching borders, accent headings, colored status and camera chips, and an accented **View** button; in Cloud themes, they keep a clean, borderless flat layout separated by subtle dividers.
* **Smooth drag-and-drop reordering across all themes**: Grab the 6-dot handle beside any recorder name to drag the entire card block into a new position. A crisp horizontal insertion bar clearly highlights the exact gap where the recorder will land, preventing cards from overlapping or jumping out of place.
* **Responsive Add / Edit form**: On wide windows the Add/Edit recorder form sits conveniently on the right side; on narrower windows it automatically moves to the top so you never have to scroll to the bottom of the list to edit a recorder.

### Stream Reliability, Playback & Everyday Polish

* **More reliable SUB/MAIN stream switching**: Tightened live stream handling and recovery so cameras switch smoothly between main and sub streams and reconnect reliably instead of occasionally showing video on only one stream.
* **Rock-solid enlarged camera positioning**: Fixed a subtle vertical shift that could leave an enlarged camera view offset by a few pixels after the top bar slid in and out in Push mode, and eliminated 1-pixel alignment seams along window edges when the bar is hidden.
* **Archive playback & download polish**: Matched empty viewport backgrounds, borders, timeline colors, and top bar layout inside the Archive window across light and dark themes, improved download progress text contrast for every recorder color, and fixed an issue where starting a download from the top bar button could report login error 7.
* **Sharper icons & cleaner dialogs**: Replaced pixelated icons in Cloud themes with crisp scalable vectors, added comfortable inner spacing in dropdown selections, refreshed contrast across the About tab, search highlights, and system stats panel, restored the native system cursor behavior, and resolved minor layout warnings.

### Thanks

* Special thanks to **cloudit24/KVision** for the inspiration behind the Cloud Dark and Cloud Light visual style, the full-width top bar layout, and the redesigned thumbnail-based Recorders page.

## [3.3.4] - 2026-12-28

KVision VMS **3.3.4** introduces significantly smaller Windows packages via a trimmed cross-compiled FFmpeg 8.1.4 build, fixes Markdown rendering and missing icons in the in-app User Manual window, refreshes all 22 language manuals through v3.3.3, strengthens Linux D-Bus keep-awake recovery, and fixes the GitHub button icon in the *About* tab.

### Smaller Windows Packages (Trimmed FFmpeg)

* **Trimmed cross-compiled FFmpeg 8.1.4 (`tools/build_ffmpeg_windows.sh`)**: Windows builds now use a dedicated FFmpeg cross-compile keeping all native decoders, demuxers, parsers, protocols, `libdav1d` AV1 decoding, D3D11VA/DXVA2/NVDEC/CUVID GPU decoding, TLS (`schannel`), and MP4 export encoders/muxers/filters (`libx264`, `aac`, `mpeg4`, `mjpeg`, `mp4`, `mov`, `matroska`, `mpegts`, `avi`, etc.), shrinking the unpacked Windows package from ~304 MB to ~136 MB and bundling FFmpeg/x264/dav1d licenses. Cached in CI on `debian:trixie`.

### Manual Window Rendering Fixes & Full 22-Language Documentation Refresh

* **Fixed Markdown rendering in `InstructionsWindow.qml`**: Properly renders `> [!NOTE]` / `> [!TIP]` callouts, Markdown tables, and `####` headings; strips standalone raw HTML badge lines; opens `http://`/`https://` links in the system browser with a pointer cursor on hover; and sets left alignment so RTL/Arabic rich text is no longer clipped.
* **Missing icons & localized Table of Contents jumps**: Added `{ICON:quick_play}`, `{ICON:ptz}`, `{ICON:search}`, and `{ICON:nvr_status}` SVGs and added a numbered-section fallback (`## N.`) in `findHeaderIndex()` so TOC links work across all 22 localized manuals.
* **Updated all 22 language manuals (`INSTRUKCJA.md`, `INSTRUCTIONS.md`, `INSTRUCTIONS_*.md`)**: Documented all features and options added through v3.3.3 (GPU decoding, performance profiles, HTTPS LAN WebUI, IP ACL, 30-day audit log, `ConfigBackup`, headless CLI, PTZ controls, Stream Encryption BETA, Video Fit, Camera Search, NVR health monitoring, disabled NVR channels, multi-monitor Wayland placement, and all package formats). Added reusable `tools/translate_instructions.py`.

### Linux D-Bus Keep-Awake & UI Polish

* **Stronger D-Bus service watcher (`SystemIntegration`)**: Upgraded Linux keep-awake monitoring from `WatchForRegistration` to `QDBusServiceWatcher::WatchForOwnerChange` (`serviceOwnerChanged`) so screen-blanking and sleep inhibitors recover even after in-place desktop shell or compositor restarts (`--replace`).
* **Fixed GitHub icon in *About* tab (`OptionsPanel.qml`)**: Replaced the squashed `180×50` wordmark SVG and `ColorOverlay` with a crisp `16×16` inline vector Octocat icon.

### Thanks

* Thanks to **cloudit24/KVision** for the trimmed Windows FFmpeg cross-compile script and the initial manual window rendering fixes.

## [3.3.3] - 2026-12-26

KVision VMS **3.3.3** is a stability and quality-of-life update focused on reliable configuration import across Windows and Linux, improved multi-monitor window reset, Web Remote Control fixes, and smoother video decoding and UI behavior.

### Stability & Multi-Window Reliability

* **Fixed unexpected app exits when opening auxiliary windows from WebUI**: Resolved a Linux crash where closing a remote connection while launching a secondary window could silently terminate KVision.
* **More reliable auxiliary windows & settings sync**: Prevented unnecessary configuration reloads during audit logging, fixed window ID conflicts and AppImage launches for auxiliary windows, improved clean shutdown behavior (`Ctrl+Q` and quit confirmation), and improved Hikvision SDK loading on Fedora/RHEL systems.

### Multi-Monitor Placement & Reset

* **Accurate primary monitor detection**: KVision now reliably detects your primary display across Windows, macOS, X11, and multi-monitor Linux Wayland desktops (KDE Plasma and GNOME) for startup placement, disconnected-monitor fallback, and resets.
* **Reset window positions moves all open windows back to the primary screen**: Clicking **Reset window positions to default** now resets both the main window and all open auxiliary windows at once and reliably returns them to the primary monitor — including on KDE Plasma Wayland, Windows, and X11 — without interrupting live streams.

### Configuration Import, Backups & WebUI Security

* **Reliable `.conf` import on Windows & Linux (GUI and WebUI)**: Fixed file-locking errors that broke WebUI configuration imports on Windows and caused occasional GUI import failures. KVision now safely imports read-only or BOM-encoded `.conf` files, retries automatically if another process briefly locks the config file, raises the WebUI upload limit to 8 MB, and automatically clears incompatible folder or TLS certificate paths when migrating configs between Linux and Windows.
* **Preserved NVR recorders & stronger WebUI security**: Fixed an issue where NVR settings could be lost on restart after restoring a backup or importing a config via WebUI, enforced HTTPS for WebUI config imports, improved password redaction for special characters (`@` and commas), tightened IP access control parsing, and fixed automatic self-signed HTTPS certificate generation on Windows (PowerShell 5.1).

### WebUI, Video Decoding & Desktop UI Improvements

* **Cleaner, localized WebUI Audit Log**: Widened the Audit Log dialog, prevented awkward line wrapping in the Time, Type, IP, User, and Action columns, fixed entry timestamps, and translated all column headers into all 23 supported languages.
* **Video decoding & Eco mode fixes**: Fixed Eco, Ultra-Eco, and Auto-GPU camera count thresholds (excluding single-camera `1×1` views from grid Eco mode), improved stream recovery when leaving keyframes-only mode, and prevented minimized windows from resuming decoding prematurely.
* **UI & Windows installer polish**: Fixed the **"Collapsed by default"** checkbox label in the Layout Groups editor, improved cross-process sync for diagnostic logging and WebUI settings, and fixed the Windows installer so it properly displays version **3.3.3**.

## [3.3.2] - 2026-12-26

KVision VMS **3.3.2** expands the built-in **Web Remote Control panel** with configuration backup management, NVR health monitoring, dynamic diagnostic logging, a read-only audit log viewer, auxiliary window & monitor controls, collapsible sections, and unified HTTPS-only security protections.

### WebUI Backup Manager & Consistent Export/Import Security

* **Automatic backup discovery & local restore (`ConfigBackup`)**: Detects configuration backups created by the systemd backup service (`backups/*.conf|*.ini` from `scripts/setup-backup.sh`) alongside the automatic `KVision.conf.bak` file. Create new timestamped backups (`0600`) and restore directly on the host machine (so passwords never leave the computer) with a **mandatory pre-restore safety backup** (`KVision_pre_restore_*.conf`) and **double confirmation**.
* **HTTPS-only downloads with password redaction**: Both **Backups** and **Configuration Export** now block downloads over plain HTTP (`403 https_required`) and offer two explicit options over HTTPS: **Download (no passwords)** (redacting WebUI passwords/hashes, NVR passwords, `streamKey`, and RTSP URL credentials) or **Download full (with passwords)** after a security warning. **Configuration Import** likewise requires double confirmation and creates a pre-import safety backup (`KVision_pre_import_*.conf`).
* **Safer Windows temp handling & `.bak` restore**: Uses `QTemporaryDir` for sanitized config generation (avoiding Windows `QSettings` share-lock conflicts) and copies backups into a temporary directory before restoring so restoring `KVision.conf.bak` never races with safety-backup rotation.

### WebUI NVR Status, Diagnostics & Audit Log

* **NVR status modal**: Inspect all checked recorders, error details, mute alerts per recorder, and trigger manual **Check now** refreshes directly from the WebUI (with a live OK/error indicator in the header).
* **Dynamic diagnostic logging**: Toggle `enableDiagnosticLogs` live without restarting KVision (thread-safe file handle switching) and download `kvision_diagnostic.log` (last 4 MB when large) from the browser.
* **Read-only audit log viewer**: Filter remote logins, actions, blocked IPs, and system events by category and search query (with `QUrl::FullyDecoded` handling for spaces and IPv6 addresses).

### WebUI Layout, Window Controls & Quality-of-Life

* **Redesigned 2-row header & compact labels**: Cleanly separated brand/collapse bar and equal-width 4-column icon navigation (`Statistics`, `NVR`, `Backups`, `Audit log`) with overflow-safe truncation so buttons fit cleanly across all 23 languages.
* **Windows & Placement controls**: Open auxiliary windows (up to `auxiliaryLimit`), close auxiliary windows remotely without blocking on the desktop confirmation dialog, trigger a 3-second **Identify monitors** overlay (`MAIN` / `#1` / `#2` + display name/resolution), toggle placement/view persistence, and reset window positions.
* **Collapsible sections, badge font size & preview badge toggle**: Collapse/expand any section (persisted in `localStorage`) with a **Collapse all / Expand all** toggle, adjust **Viewport badge font size** (`1–72`), and toggle **Hide badges** inside the live grid preview modal.

## [3.3.1] - 2026-12-26

KVision VMS **3.3.1** adds **headless SSH / console control** for the built-in Web Remote Control panel, **live running-instance version inspection**, and **cross-platform multi-monitor window placement & auxiliary view restoration** (including Linux Wayland).

### Headless CLI Remote Control & Live Version Inspection

* **Control WebUI from SSH / console (`kvision remote`)**: Run `kvision remote status`, `setup` (interactive wizard with hidden password input), `enable`, `disable`, and `config` to configure and toggle the LAN HTTPS/HTTP Web Remote Control panel on a running KVision instance — with automatic live sync to the Settings form. Also supports offline validation and saving to `KVision.conf` when KVision is not running (use `--require-running` to fail instead).
* **Inspect the running instance (`kvision version` & `kvision status`)**: Check both the binary version and the actually running KVision process version (plus PID, uptime, workstation name, and WebUI URLs), with `--running` and `--json` flags for scripting.
* **Clean headless output on Linux & AppImage support**: Linux now lazy-loads Hikvision `libPlayCtrl.so` only on first `PlayM4_*` call (pre-warmed in the background during GUI startup), eliminating `XOpenDisplay Fail` stdout noise from `libSuperRender.so` when `DISPLAY` is unset so `--json` pipes cleanly to `jq`. Works identically with the `.AppImage` binary (scoped by user UID and config path).

```bash
kvision version                           # binary + running instance version (PID, uptime)
kvision version --running --json          # running version only (exits 1 if stopped)
kvision status                            # running state, station name, config path, WebUI URLs
kvision remote status [--json]            # live WebUI status (or saved KVision.conf if offline)
kvision remote setup                      # interactive SSH wizard (hidden password prompt)
printf 'StrongPass123\n' | kvision remote enable --user admin --port 8787 --https --station-name "Gate" --password-stdin
kvision remote config --allow-private true --allow-ip "10.0.0.0/24" --block-ip "192.168.1.99"
kvision remote config --regen-cert        # regenerate self-signed TLS certificate
kvision remote disable                    # stop WebUI (CLI IPC bridge stays active)
```

### Multi-Monitor Window Placement & Auxiliary View Restoration

* **Remember monitors, window states, and open auxiliary windows across restarts**: Main and auxiliary windows now record their target monitor (matched by serial number, output name, unique manufacturer/model, and index fallback), normal dimensions, screen-relative position (safely clamped to `availableGeometry()`), and state (`windowed`, `maximized`, or `fullscreen`), and automatically reopen previously active auxiliary windows after restart.
* **Linux Wayland multi-monitor support**: Uses native `xdg_toplevel::set_fullscreen(wl_output)` binding for fullscreen windows and a brief fullscreen-anchor transition for multi-monitor maximized and windowed launches so compositors like KDE KWin assign each window to its saved output instead of the cursor screen.
* **Remember loaded view in auxiliary windows (`rememberAuxiliaryLayouts`)**: Auxiliary windows now persist and restore their last selected camera layout (`[AuxiliaryLayout_<id>]/currentIndex`) when reopened or after restart.
* **New Settings controls**: Added toggles to enable/disable window placement and auxiliary view restoration along with a **Reset window positions to default** button in *Settings → General*.

### WebUI & Stability Fixes

* **Capture all snapshots on large grids (up to 9×9 / 81 cameras)**: Removed the hardcoded 36-cell cap in WebUI live grid preview snapshot capture, added bounded capture concurrency (12 frames in flight) with adaptive thumbnail resolution and JPEG quality for dense grids, and raised capture/IPC timeouts and response buffer limits so every active tile loads reliably in both main and auxiliary windows.
* **Full-viewport WebUI grid preview modal with unified header & preserved aspect ratio**: Expanded the live grid preview modal to fill the entire browser viewport with a single compact header bar (info tooltip, capture timestamp, and actions), preserved the configured layout aspect ratio (`16:9` / `4:3`) and merged cell ratios, and respected each camera's `videoFillMode` (`fit` / `fill` / `stretch`) when rendering captured snapshots.

## [3.3.0] - 2026-12-25

KVision VMS **3.3.0** is a major release combining everything developed and tested across `v3.3.0-beta.1`, `beta.2`, and `beta.3` along with new security, performance, and interface improvements. All major new features — **hardware (GPU) video decoding** and the **Web Remote Control panel** — remain **opt-in and disabled by default**, so upgrading will never unexpectedly change your existing setup or open any network ports.

### Optional Hardware (GPU) Video Decoding & Stability Guards

* **Always opt-in & safe defaults**: After updating, KVision continues to use software (CPU) decoding exactly as before until you explicitly enable GPU acceleration in *Settings → Decoding & Quality*.
* **Flexible control per layout and window**: Turn GPU decoding on globally (*CPU only / Auto (GPU)*), choose a separate mode (*Default / GPU / CPU*) for each saved layout in *Views*, *Layout & Grid Tools*, or the web remote panel, and independently control whether auxiliary multi-monitor windows are allowed to use GPU decoding.
* **Best fit for hardware**: GPU decoding is most beneficial on systems with a weaker CPU and a dedicated graphics card (on high-end desktop CPUs, CPU usage differences may be modest while viewing small sub-streams).
* **Automatic memory protection & freeze-free switching**: Before assigning a stream to the GPU, KVision checks available graphics memory (or system RAM on integrated GPUs) and keeps extra tiles safely on CPU if memory runs low — without slowing down grid startup. Switching active layouts between CPU and GPU happens smoothly without disconnecting every camera at once, and raising or lowering the GPU slot limit dynamically rebalances active viewports in real time.
* **Lower VRAM usage & clear indicators**: Tighter hardware frame queues reduce memory usage per GPU stream, a 30-second safety breaker protects drivers if an allocation error occurs, and a persistent *VRAM limit* indicator appears in Settings and the web remote panel whenever memory protection is active. Optional detailed viewport badges show GPU/CPU status, decoder driver, and estimated VRAM per tile.
* **Global live stream switch**: Quickly switch cameras configured as *Auto* between *Auto*, *Main*, and *Sub* streams from one place.

### Built-in HTTPS LAN Web Remote Control Panel

* **Disabled by default & encrypted**: Enable it manually in *Settings → Remote Control*. Defaults to **HTTPS** (TLS 1.2+) with an automatically generated self-signed certificate (or your own `.crt`/`.key` files) and digest password authentication.
* **Per-window control & live grid preview**: Dedicated sections for the main window and each auxiliary window let you switch layouts, toggle fullscreen, and inspect a live status grid with optional on-demand frame snapshots (frames are only captured when requested to save resources).
* **Remote configuration & workstation name**: Control global and per-layout GPU/CPU decoding, GPU slot limits, performance profiles, Eco FPS limits, display overlays, and right-click menu options; check live system statistics charts; export or import settings (with optional restart); check for updates; and remotely restart KVision. Each instance shows a configurable workstation name (defaults to your computer's hostname on both Linux and Windows).
* **Remembered form & custom update channel**: Your remote control form settings (including port and HTTPS choice) are remembered across restarts, and a protected custom update channel field lets advanced users point update checks at their own repository.

### Remote Access Security: IP Access Control & 30-Day Audit Log

* **IP / CIDR Access Control (desktop-only, Default-Deny)**: Filter incoming remote control connections before the encrypted handshake begins. By default, only private/local networks (LAN) and localhost are allowed while everything else is denied. Supports individual IPs, CIDR subnets, and IPv4 ranges, with blocklist always taking priority over allowlist, a live IP tester, public/wildcard warnings, and a list of recently blocked addresses with one-click *+ Allow*.
* **Persistent 30-day audit log**: Remote logins (successful, failed, and locked out after repeated attempts), blocked IP connections, server start/stop events, and actions triggered from the web remote menu are permanently recorded to `remote_audit.jsonl` (owner-only permissions) and printed in `--verbose` logs. View, filter (*All / Logins / Actions / Blocked*), and search the history read-only in *Settings → Remote Control*. For safety, retention (default `30` days) is intentionally editable only via `[RemoteControl] auditLogRetentionDays` in `KVision.conf` and cannot be cleared from the interface.

### Performance Profiles for Weaker Hardware & Minimize Power Saving

* **Three performance profiles**: Choose between **Normal (Full)** (native resolution, smooth scaling, uncapped FPS — unchanged default), **Eco (Smooth)** (configurable grid FPS limit of `5 / 8 / 10 / 12 / 15` FPS, disabled grid smoothing, smart downscaling of high-resolution streams wider than `960 px` while leaving regular sub-streams untouched, and B-frame skipping), and **Ultra-Eco (Keyframes)** (keyframes only on grids with more than 4 cameras, significantly lowering CPU and VRAM usage). Opening any camera in fullscreen, 1:1, or quick playback automatically restores full native quality and frame rate.
* **True per-window pause when minimized**: Enabling *Pause video decoding & rendering when window is minimized* now pauses each window independently (main or auxiliary) across Windows, X11, and Linux Wayland/KWin (including hidden/unexposed windows), keeping camera connections alive in the background while cutting both CPU and GPU usage to near zero until the window is restored.

### Interface & Monitoring Improvements

* **Unified viewport & recorder action bars**: Action buttons in live viewports, archive playback, and the connected recorders list are now combined into a clean segmented toolbar with adjustable background transparency in Settings.
* **Redesigned Layout Groups editor**: Easier two-column layout with a live top-bar preview, drag-and-drop ordering, separators, and clearer *Hidden / Group only / On bar* toggles.
* **Dedicated Settings tabs & dual-line statistics**: Decoding & Quality and Remote Control now have their own tabs in Settings. System statistics include dual-line **CPU**, **GPU**, and **VRAM** charts comparing total system usage against KVision itself, including support for integrated GPUs (Intel, AMD, and Windows shared GPU memory).

### Reliability & Bug Fixes

* Automatically re-acquire Linux *Keep Awake* / *Prevent Screen Blanking* inhibitors if desktop screensaver or power services start late at login or restart during a session (credit to `cloudit24/KVision` commit `cc1579d8` for the initial fix).
* Fixed desktop interface freezes and crashes when switching languages.
* Fixed IP access control rules not displaying or persisting cleanly in the Settings form.
* Fixed un-minimizing sometimes failing to resume live playback until maximizing the window.
* Fixed remote restart triggering a false "already running" warning.
* Fixed auxiliary window GPU startup timing, default NVR layout naming in the web panel and Tools window, Settings sidebar version wrapping, and window size persistence across fullscreen and maximize transitions.

## [3.3.0-beta.3] - 2026-12-24

> [!NOTE]
> **This is Beta 3 of KVision VMS 3.3.0.** It builds directly on top of **[v3.3.0-beta.2](https://github.com/Arkanista/KVision/releases/tag/v3.3.0-beta.2)** (and **[v3.3.0-beta.1](https://github.com/Arkanista/KVision/releases/tag/v3.3.0-beta.1)**). This update improves unattended Linux desktop reliability when KVision starts automatically at login.

### Fixes & Improvements

* **Keep Screen Awake After Late-Starting or Restarted Desktop Services (Linux)**: When KVision launched automatically at login before the desktop's screensaver or power-management D-Bus service was ready — or when the desktop shell restarted during a session — the *Prevent screen blanking* / *Prevent sleep* inhibitor could be lost, allowing the screen to lock after idle timeout. KVision now watches D-Bus service registrations (`org.freedesktop.ScreenSaver`, `org.gnome.SessionManager`, and `org.freedesktop.PowerManagement.Inhibit`) and automatically re-acquires active inhibitors whenever a service appears or changes owner (credit to `cloudit24/KVision` commit `cc1579d8` for the initial screensaver fix).

## [3.3.0-beta.2] - 2026-12-22

> [!NOTE]
> **This is Beta 2 of KVision VMS 3.3.0.** It builds directly on top of **[v3.3.0-beta.1](https://github.com/Arkanista/KVision/releases/tag/v3.3.0-beta.1)** (see its release notes for the full overview of GPU decoding, the global stream switch, and the HTTPS LAN Web Remote Control panel). This update focuses on **stability and freeze prevention** when switching active camera walls to GPU decoding, especially on systems with limited graphics memory.

### New Features & Improvements

* **Automatic VRAM / Memory Safety Guard (zero slowdown on grid startup)**: Before assigning a camera stream to hardware decoding, KVision now checks real available graphics memory (NVIDIA NVML, Linux AMD/Intel sysfs, Windows DXGI) — or available system RAM on integrated GPUs — with a short in-flight reservation buffer so parallel camera startup never oversubscribes VRAM. Once free memory reaches the safety reserve (leaving breathing room for the KVision interface and desktop compositor), remaining viewports automatically and safely stay on CPU decoding even if your configured GPU slot limit is higher.
* **Smooth, Freeze-Free Live Layout Switching (`CPU ↔ GPU`) & Dynamic Slot Rebalancing**: Switching an already open multi-camera layout to GPU no longer disconnects and reloads every tile in a single burst. Viewports that cannot receive a GPU slot (because the slot cap or VRAM safety guard is active) stay seamlessly on CPU with zero flicker or RTSP reconnect, while tiles switching modes are gently staggered across frames to keep the UI completely responsive. Raising or lowering the **max GPU slots** limit now automatically rebalances active viewports in real time (after a short 300 ms debounce), upgrading waiting CPU cameras up to the new limit/VRAM reserve or releasing excess non-fullscreen GPU streams back to CPU.
* **Lower VRAM Footprint per GPU Stream & Allocation Circuit Breaker**: Tightened the hardware frame buffer queue (`extra_hw_frames`) to reduce per-camera GPU memory usage by roughly 25–40% and speed up decoder startup. If any graphics driver returns an allocation or repeated hardware decode error, an automatic 30-second circuit breaker immediately keeps remaining streams on CPU instead of overloading the driver.
* **Clear VRAM Limit Status Indicator**: When the VRAM safety guard or circuit breaker is actively protecting the system, both *Settings → Decoding & Quality* and the Web Remote Control panel highlight the GPU slot counter with a `VRAM limit` indicator so it is immediately clear why additional cameras remained on CPU.

## [3.3.0-beta.1] - 2026-12-22

> [!NOTE]
> **This is a Beta pre-release of KVision VMS 3.3.0.** It is intended for testing before the final 3.3.0 release and does not replace the stable **3.2.0** release. Both **hardware (GPU) video decoding** and the **Web Remote Control panel** are strictly **opt-in and turned off by default**, so upgrading will never unexpectedly change your existing setup or open any network ports.

### New Features & Improvements

* **Optional Hardware (GPU) Video Decoding**: Take advantage of your graphics card to lower processor usage when viewing multiple cameras, designed with safety in mind so dense camera walls stay stable:
  * **Always opt-in**: After updating, KVision continues to use software (CPU) decoding exactly as before until you explicitly enable GPU acceleration.
  * **Fine-grained control**: Turn GPU decoding on globally (*CPU / Auto (GPU)*), override it independently for each saved layout (*Default / GPU / CPU*) in *Views*, *Layout & Grid Tools*, or the web panel, and decide separately whether auxiliary windows on extra monitors are allowed to use the GPU.
  * **Shared GPU slot limit across all windows**: Set a maximum number of simultaneous camera streams allowed to use hardware decoding. That limit is shared across the main window and every open auxiliary window, preventing accidental graphics memory overload on multi-monitor stations.
  * **Full-screen priority & graceful fallback**: Opening a camera in full screen gives it priority for hardware decoding. Before GPU decoding is ever activated—including in portable AppImage and Flatpak builds—KVision tests your graphics driver safely in the background and automatically falls back to CPU decoding if a driver or stream encounters problems.
  * **Clear visibility into what's running**: Each viewport badge now distinguishes between **GPU** and **CPU** decoding, an optional **Show decoding details** checkbox reveals the active driver and estimated graphics memory per camera, and the *System Statistics* panel now features **dual-line CPU, GPU, and VRAM charts** (total system usage vs. KVision-only usage), including integrated GPU support (Intel `i915`/`xe`, AMD APU, and Windows shared GPU memory).
  * **Where it helps most**: Most beneficial on lower-power or older CPUs paired with a dedicated graphics card (or hardware-decoding integrated GPU), as well as when viewing high-resolution main streams (e.g., 4K / H.265). On powerful multi-core CPUs viewing low-resolution sub-streams, the CPU reduction may be minimal.

* **Global Live Stream Quality Switch**: Quickly switch every camera set to *Auto* mode between **Auto**, **Main stream** (highest quality), and **Sub-stream** (lower bandwidth and load) directly from Settings or the web remote panel. Cameras you have manually pinned to a specific stream keep their individual choice.

* **Built-in Web Remote Control for Your Local Network (HTTPS)**: Manage a running KVision monitoring station comfortably from a phone, tablet, or another computer on the same local network—no extra software required:
  * **Private & secure by default**: Disabled until you turn it on, restricted strictly to local/private networks, protected by a username and password, and served over **HTTPS** out of the box with an automatically generated certificate (with options to switch to HTTP or provide your own certificate).
  * **Dedicated section for every open window**: Control the **Main window** and each open **Auxiliary window** individually. Every window gets its own card showing its active layout and live GPU stream count, one-click layout switching (plus *Clear* on auxiliary windows), its own independent **Full Screen** toggle, and its own **Live Grid Preview**.
  * **Lightweight Live Grid Preview & optional snapshots**: Open a live visual overview of any window's camera grid without continuously streaming heavy video to your browser—tiles show live status, frame rate, bitrate, stream type, and GPU/CPU decoding info. When you want to check the actual picture, click **Capture frames to view** to grab a fresh snapshot on demand.
  * **Dedicated per-layout GPU / Default / CPU section**: Set which layouts should prefer GPU decoding, stick to CPU, or follow the global default from a clean, dedicated section in the web panel with clear three-way switches.
  * **Live System Statistics in your browser**: Monitor **dual-line CPU**, **dual-line GPU**, and **dual-line VRAM** (total system vs. KVision), RAM, network throughput, and active GPU slots in real time with smooth rolling charts.
  * **Quick display & menu checkboxes**: Toggle the top bar, camera info badges, stream status badges, detailed decoding badges, hover controls, and right-click context menu entries (including the master switch) using familiar checkboxes that mirror the desktop Settings window.
  * **Remote configuration backup & maintenance**: Export your current configuration file, upload a saved configuration with an optional automatic restart, check for KVision updates with live status feedback and clickable download links, and restart KVision remotely when needed.

* **Reorganized Settings & Custom Update Channel**:
  * Split the new capabilities into dedicated **Decoding & Quality** and **Remote Control** tabs in *Settings*, matching the margins and visual style of the rest of the app.
  * Added clear help popups explaining how GPU decoding works and its trade-offs, sleek dark `+ / −` numeric steppers, clickable local-network URLs in the Remote Control panel, and a protected **Custom update channel** option in both desktop Settings and the web panel.

### Fixes & Polish

* **Fixed desktop freezes and crashes when changing languages**: Switching the interface language no longer locks up or crashes the application (including on Wayland and when *Settings* or changelog views are open).
* **Fixed remote restart conflict**: Restarting KVision from the web remote panel now waits for the current instance to close cleanly instead of showing an "already running" warning.
* **Fixed auxiliary window GPU startup timing**: Auxiliary windows now reliably detect and enable GPU decoding on startup when allowed, even if the global decoding mode is left on CPU and only a specific layout is set to GPU.
* **Improved window size persistence & Settings polish**: Maximizing, minimizing, or toggling full screen no longer overwrites the saved normal window dimensions, long version labels now wrap cleanly inside the Settings sidebar, and deprecated binding warnings during startup/resize have been removed.
* **Fixed integrated GPU statistics & NVR layout naming**: Linux DRM statistics now reliably read `/proc/<pid>/fdinfo` on integrated GPUs (including Intel Iris Xe `i915`/`xe` shared memory and cycle utilization), and default NVR layouts now consistently display their recorder name across the web remote panel, Live Grid Preview, and *Layout & Grid Tools*.
* **Complete translations & interface polish**: Updated all 23 supported languages with full context synchronization, added the KVision favicon and header logo to the web panel, replaced the default browser file input with a styled file picker, and converted web panel overlay and menu toggles to clean checkboxes.

### Thanks

* Thanks to **cloudit24/KVision** for the initial inspiration behind automatic hardware decoding, global stream switching, and LAN remote control.

## [3.2.0] - 2026-12-21

### New Features & Improvements
* **Flexible video fit & aspect ratio controls**: Choose how camera feeds fill their tiles — **Fill (crop)**, **Fit (bars)**, or **Stretch** (default, matching previous behavior) — at three levels:
  * **Global default** in *Settings → User Interface Settings* and *Layout & Grid Tools*.
  * **Per camera** in the recorder's camera list (single-tile toggle icon and bulk action for selected cameras).
  * **Per viewport** via the new right-click **Aspect Ratio** submenu (with an option to hide/show this menu entry in Settings), *Viewport Settings*, and *Layout & Grid Tools*.
  * Added confirmation-protected **Reset viewports** buttons in both Settings and *Layout & Grid Tools* to clear manual per-viewport overrides without affecting recorder-level camera settings.
* **Camera station options**: Added dedicated settings in *Settings → General* to turn KVision into a smooth monitoring display:
  * **Prevent sleep** (enabled by default).
  * **Prevent screen blanking** (enabled by default).
  * **Start KVision full screen at login** (Linux outside Flatpak and Windows; disabled by default).
* **Hikvision Stream Encryption support (BETA)**: Added an optional **Stream key** field in recorder settings (with show/hide toggle, warning notice, and BETA badges) for recorders with *Stream Encryption* enabled. Supports live view, archive playback, thumbnails, and on-the-fly decrypted MP4 downloads. Because encrypted video is decoded on the CPU instead of the GPU, unencrypted recorders should leave this field empty for best performance.
* **Custom temporary download folder**: Added a **Default / Custom** folder selector in *Settings* for temporary `.pspart` files created during video downloads, making exports to USB drives, network shares, and cloud-synced folders faster and cleaner.
* **Refreshed Layout & Grid Tools window**: Larger, cleaner layout with active view header, integrated video fit controls, a synced grid-lock toggle, a **Split Selected Cell** button, and full-screen support for auxiliary windows.
* **Recorder management & navigation improvements**:
  * Added a **Restore NVR layout** button on recorder cards when a recorder's preset layout is missing (accurately disabled when a layout already exists, including hidden ones).
  * Color-coded all recorder card action buttons for quicker visual scanning.
  * Pressing **Esc** now closes the *Settings*, *Recorder Cameras*, and *Layout & Grid Tools* windows (while still dismissing open popups, dialogs, and inline edits first).

### Fixes
* **Fixed HTTPS / TLS connections on Linux**: Update checks and other HTTPS requests no longer fail when Hikvision SDK libraries are loaded, by isolating the SDK's bundled OpenSSL 1.1 libraries in a private folder.
* **Improved RTSP thumbnail reliability**: Fixed cases where camera thumbnails failed to decode on streams with audio, metadata, or longer keyframe intervals, and added automatic fallback to the sub-stream.
* **Fixed ungrouped layout visibility**: Visible layouts with no assigned group now reliably appear in the top bar.
* **Fixed camera tile hover flicker**: Hovering over the video-fit icon in the recorder camera list no longer causes rapid toolbar flickering.
* **Fixed right-click Aspect Ratio submenu**: Selecting any of the three aspect ratio options now properly updates the clicked viewport.
* **Fixed missing translations**: Resolved untranslated string IDs in *Layout & Grid Tools*, the right-click menu, dialogs, and status messages across all supported languages.

### Thanks
* Thanks to **cloudit24/KVision** for the Linux OpenSSL 1.1 isolation approach, the initial keep-awake / autostart implementation, and the groundwork for Hikvision stream encryption.

## [3.1.1] - 2026-12-19

### New Features & Improvements
* **PTZ Pad Close Button**: Added a circular close (`×`) button in the top-right corner of the on-screen PTZ pad, mirroring the existing drag handle on the left. Clicking it stops any active movement, hides the pad, and returns keyboard focus to the viewport; it moves and scales together with the pad and shows a localized *Close* tooltip.

## [3.1.0] - 2026-12-15

### New Features & Improvements
* **PTZ Pan / Tilt / Zoom Control (#19)**: Added full PTZ control for Hikvision channels, routed through the recorder SDK session (`NET_DVR_PTZControlWithSpeed_Other`) on the existing background PTZ worker thread via the new `HikvisionManager::ptzMove(...)` (pan, tilt, diagonals and optical zoom with speed `1–7`).
  * **On-screen PTZ Pad**: A new four-arrow overlay button toggles a press-and-hold D-pad (8 directions) with a centre speed selector (left-click faster / right-click slower), optical zoom `+` / `−` buttons, a corner grip handle to drag the pad anywhere inside the viewport (double-click to reset), and responsive scaling for dense grid tiles.
  * **Keyboard Control & Focus**: Arrow keys pan / tilt the camera while held in full screen, a 1x1 layout, or whenever the PTZ pad is open (`Esc` closes the pad in grid view). Unified `+` / `−` optical zoom with speed support and fallback for zoom-only cameras, plus TopBar/overlay focus retention fixes and `--verbose` `[PTZ]` diagnostics.
  * **Automatic PTZ Detection & Per-Recorder / Per-Channel Toggle**: New `HikvisionISAPI::queryPtzCapability(...)` probes `/ISAPI/ContentMgmt/PTZCtrlProxy/channels/<ch>/capabilities` and `/ISAPI/PTZCtrl/channels/<ch>/capabilities` per recorder IP and HTTP port, automatically invalidating cached results when recorder settings change; PTZ controls are hidden on channels explicitly reported as non-PTZ, and both Recorder Settings and the Recorder Cameras window include a quick PTZ enable/disable toggle (enabled by default, useful for analog DVRs with fixed cameras). Also fixed vertical icon stretching on toolbar/action buttons in Recorder Settings and Recorder Cameras.
  * **Fail-safe Stop**: Any active movement is stopped when the button / key is released, when leaving full screen, switching the viewport source, losing keyboard focus, or destroying the player.
  * **Demo Mode PTZ Simulation (`--demo`)**: Designated 6 outdoor demo channels as PTZ-capable with smooth virtual pan, tilt, diagonal, speed, and optical zoom simulation plus live `P/T/Zoom` telemetry readout (while non-PTZ demo channels demonstrate automatic button hiding).

## [3.0.4] - 2026-12-10

### New Features & Improvements
* **Disable Inactive NVR/DVR Channels (#18)**: Added per-channel and bulk enable/disable controls (along with *Select/deselect all* and a *Show disabled channels* toggle) in the Recorder Cameras window (`NvrCamerasWindow`). Disabled channels are omitted from the Archive Playback sidebar (also skipping unnecessary retention and motion queries), Camera Search results, batch thumbnail generation, *Add all channels*, and NVR preset grid sizing while preserving `customName` and `disabled` flags across recorder re-discovery.
* **Updated Documentation & Screenshots**: Added a new Archive Recording Downloader screenshot (`screenshot_download_recordings.png`) and documented disabling inactive channels in `README.md`.

### Performance & Code Quality
* **Avoid Redundant `sws_setColorspaceDetails` Calls**: `YV12ToRGBTask` in `hikvisionarchiveplayer.cpp` now calls `sws_setColorspaceDetails(...)` only when the `SwsContext` is newly created or video dimensions change, instead of on every frame.
* **Managed SDK Init Thread Lifecycle**: Replaced the detached SDK initialization thread in `HikvisionManager` with a joinable `std::thread` joined cleanly in `~HikvisionManager()`, and parented `HikvisionManager` to `QApplication` in `main.cpp`.

## [3.0.3] - 2026-12-10

### New Features & Improvements
* **Interactive Archive Timeline Playhead Dragging & Quick Time Jump**: Added direct mouse dragging of the playhead handle on the Archive timeline (with a horizontal resize cursor within 8 px, seamless day-boundary crossing across midnight, and automatic follow resumption on release), along with an `HH:mm` time-jump input field in the Archive toolbar (`Enter` seeks and centers the timeline immediately).
* **Pause Large Live Grids While Archive Playback Is Open**: Added a General Settings option (*Pause live view of large grids while Archive Playback is open*, with a configurable *Minimum number of active cameras in grid* threshold from `1–64`, default `24`, persisted immediately on input) to stop active live camera streams (RTSP, seamless switches, reconnect/stagger timers, and SDK/demo views) and display a pause overlay while the Archive window is open, resuming live feeds automatically when Archive closes.
* **Simplified Chinese Windows Installer**: Added Simplified Chinese (`ChineseSimplified.isl`) language support to the Inno Setup Windows installer (`packaging/windows/kvision.iss`).

### Performance & Bug Fixes
* **Faster Archive Video Decoding & Lower Idle CPU Usage**: Replaced the manual scalar YV12-to-BGRA frame conversion loop in the Archive player with SIMD-accelerated `libswscale` (`sws_scale`), pre-warmed the PlayM4 decoder library during background SDK initialization, and reduced background system-stats polling from 1 s to 10 s when the stats UI is inactive.
* **Archive Initial Seek Timeout Guard**: Added a 6-second fallback timer (`initialSeekTimeoutTimer`) in the Archive window so initial playback alignment and search completion do not hang if an NVR clock-offset response is delayed or lost.

## [3.0.2] - 2026-12-09

### Improvements & Bug Fixes
* **Automatic Per-NVR Clock Drift Compensation**: Added automatic NVR clock offset detection (`NET_DVR_GET_TIMECFG` via SDK with `/ISAPI/System/time` HTTP fallback, 5-minute cache, 3-second jitter deadzone, and ±24h sanity guard). Recording and motion timeline bars in both Quick Playback and Archive Playback now shift into real-world PC time so live feeds end cleanly at current time and multi-NVR views stay synchronized, while playback seeks (`playAtTime`) and recording exports (`DownloadDialog`) automatically translate UI timestamps back to each recorder's internal clock.
* **Quick Playback Start Offset Setting**: Quick Playback now honors the configured `playbackOffsetSeconds` setting ("Start playback back by seconds", clamped to the 30-minute bar window `0–1800 s`) instead of using a hardcoded 60-second offset.
* **Quick Playback Startup & Recent Footage Availability**: Widened the Quick Playback recording search window (`-6h` to `+2h`, while keeping the motion-event lookup narrow at `-40m` to `+15m`) so Hikvision ISAPI always matches active 1–2 hour continuous recording chunks whose start time precedes the 30-minute Quick Playback bar.
* **ISAPI Local Wall-Clock Search Windows**: Switched Hikvision ISAPI search query timestamps (`doSearchRequest`, `doMotionIsapiSearchRequest`, and earliest-recording fallback) from `.toUTC()` to local wall-clock time (`.toLocalTime()`), matching Hikvision NVR ISAPI timestamp semantics across all timezones and preventing end-of-day/recent-minute misses.

## [3.0.0] - 2026-12-08

### New Features
* **Classic Motion Detection Timeline Markers (`#ffe600`)**: Added a thin bright neon-yellow (`#ffe600`) motion event line directly above recording bars in both Archive Playback and Quick Playback (`-30m`). Works across all Hikvision NVR recording modes (24/7 continuous + motion events, motion-only with zero extra search requests, mixed schedules, and SDK/ISAPI fallbacks), skips disabled or unsupported channels via a fast capability pre-check cache, and includes a toolbar toggle button in the Archive timeline.
* **Archive Sidebar Motion Badges & Recorder Retention Pills**: Expanding a recorder in the Archive sidebar lazily checks its channels for active motion detection and displays a yellow motion badge next to enabled channels; collapsible recorder headers also display a compact retention pill (e.g., `29d`, calculated from the median of sampled channels so single stale clips do not skew recorder retention) with a full start-date tooltip on hover.
* **Multi-Camera Archive Color Coding, Calendar Dots & Retention Header**: Each loaded viewport in the Archive grid now gets a 1 px colored border matching its timeline bar (`#00f5d4`, `#e0aaff`, `#70e000`, `#ff5c8a`). The Archive calendar now fetches availability for all loaded cameras, marks available days with per-camera colored dots instead of single-camera borders, and displays each loaded camera's retention span and earliest recording date/time in the calendar header.

### UI & Usability Improvements
* **Redesigned Recording Download Dialog**: Rebuilt the Archive recording export window with a unified dark rounded card layout matching the NVR Status dialog, quick duration presets (`+15m`, `+30m`, `+1h`, `+2h`), a live duration pill, one-click Select All / Deselect controls, per-camera color-accented cards with aligned output path rows, and consistent `CctvButton` controls.
* **Quick Playback Visual Polish**: Highlighted the Quick Playback close button inside live viewports with a high-contrast red rounded pill so it remains clearly visible over bright or dark scenes.
* **Prominent Language Selector & Automatic English Fallback**: Moved the Language selector into its own dedicated top-level section in User Interface Settings, improved OS UI language matching (`QLocale::system().uiLanguages()`, including Norwegian `nb`/`nn` mapping), and added a permanent base English fallback translator so any missing key falls back to English instead of showing raw `LNG_XXXXX` identifiers.

### Performance & Bug Fixes
* **Faster Archive Timeline & Calendar Loading**: Switched monthly calendar lookups to fast ISAPI `dailyDistribution` / SDK `NET_DVR_GET_MONTHLY_RECORD_DISTRIBUTION` (with `byQuickSearch=1` fallback), narrowed day/quick-playback search windows, prevented cross-window search collisions, and coalesced only NVR file-split seams (`<= 2 s`) while preserving every real recording gap.
* **Seamless Midnight Panning & Multi-Camera Prefetch**: Fixed missing timeline repaints when panning across midnight (`00:00`) before `-12h`, enabled dynamic fetching of visible days for all loaded cameras (skipping empty days via the month cache and pre-fetching the adjacent previous day near midnight), fixed left-button drag jumps across the `-12h` boundary, and added a 160 ms pan/zoom debounce timer.

## [2.9.0] - 2026-12-05

### New Features
* **Drag & Drop Camera Swapping in Live View**: Drag any camera tile directly onto another slot in the Live View grid to swap their positions instantly, with a grabbing-hand cursor and clear visual highlights showing where the camera will land.
* **Drag & Drop from Recorder & Search Windows**: Drag cameras straight from the Recorder camera list or the Camera Search window into any Live View slot to start watching them right away.
* **Drag & Drop in Archive Playback**: Drag cameras from the archive sidebar onto any player slot (including empty slots), or drag between player slots in the archive grid to rearrange or swap views.

### Bug Fixes & Improvements
* **Uninterrupted Multi-Camera Archive Playback**: Adding another camera to the Archive Playback grid no longer disconnects or reloads cameras that are already playing.
* **Reliable Archive Playback Startup**: Fixed an issue where some Hikvision archive streams could remain stuck on loading instead of starting video playback.
* **Clear Archive Login Error Notice**: When SDK login to a recorder fails or recording details cannot be fetched, the Archive player now displays a clear red warning message instead of staying stuck on loading.

## [2.8.7] - 2026-12-04

### Bug Fixes
* **Prevent Accidental Multi-Camera Selection When Exiting Full-Screen:**
  * *Before:* Double-clicking a full-screen camera to return to the grid view could unintentionally highlight a rectangular range of cameras (just like `Shift+Click`), because the shrinking viewport moved out from under the cursor while the second click was still held down, and cached keyboard modifier state could occasionally remain stuck on `Shift` after focus changes.
  * *Now:* Drag-based range selection and drag-and-drop viewport swapping are suppressed during double-click gestures, full-screen transitions, right-clicks, and swap confirmations; selection resets cleanly whenever full-screen state changes; and `Shift` modifier checks read live mouse/key event modifiers directly. Intentional range selection via `Shift+Click`, `Shift+Arrow` keys, and grid drag selection remains fully preserved.

## [2.8.6] - 2026-12-03

### New Features & Packaging
* **Isolated Demo Mode (`--demo`):**
  * Added a `--demo` launch flag that creates a completely isolated temporary configuration (`KVision-demo.conf`) and media cache under the OS temporary directory, leaving your existing settings and thumbnails untouched.
  * Preloads 2 sample NVRs and 23 unique public-domain/CC0 camera scenes arranged across 4 mixed layouts (including a merged `1+5` view and layout groups), along with live camera thumbnails, simulated archive recording timelines and playback controls, and healthy NVR status monitoring.
* **Flatpak & Flathub Readiness:**
  * Upgraded the Flatpak KDE Qt5 runtime from EOL `org.kde.Platform//5.15-24.08` to the supported `org.kde.Platform//5.15-25.08` branch and replaced `--socket=x11` with `--socket=fallback-x11`.
  * Added AppStream metadata (`packaging/flatpak/io.github.arkanista.KVision.metainfo.xml`) with contrasting brand colors and updated screenshots, `flathub.json` (`x86_64`), and Flathub submission manifests (`packaging/flatpak/flathub/`).
  * Fixed Wayland taskbar/dock icon resolution inside Flatpak (`FLATPAK_ID`), suppressed background GitHub update nags inside Flatpak, honored `-DBUILD_TESTING=OFF` in `src/qmlav/CMakeLists.txt`, cleaned `kvision.desktop` categories, and added `flatpak-builder-lint` verification in CI.
* **Refreshed UI Screenshots & Thumbnail Path Fix:**
  * Replaced legacy README gallery screenshots with 8 up-to-date `v2.8.6` UI captures covering Live View, Archive Playback, NVR Management, Presets, Layout Groups, and Settings.
  * Fixed `ThumbnailProvider::thumbnailsDir()` so auxiliary windows consistently load thumbnails from the active configuration directory (`-c`/`--config` or `--demo`).

## [2.8.5] - 2026-11-27

### Enhancements & Refactoring
* **Improved Update Notifications & CI Version Manifest:**
  * Publishing a tag release now generates and attaches a static `version.json` asset after all binary packages are built, eliminating GitHub REST API rate limits (60 req/h) and preventing premature update banners.
  * Update checks now run in the main window (`RootWindow`), check every 12 hours for 24/7 sessions (skipping auxiliary windows), keep the GitHub Releases API as a legacy fallback, and add settings to check manually, toggle auto-checks, or mute the pulsing glow (live-synced across windows), plus `--test-update` and `--mock-current-version <ver>` CLI test switches.
* **Top-Bar & Edge Visual Polish:**
  * Added a green pulsing glow on the top-bar Options button and a subtle protruding green top-edge indicator when the top bar auto-hides (`RootWindow`).
  * Replaced the exclamation mark on the NVR error top-edge indicator with a larger, higher-contrast flat white SVG warning triangle.
  * Redesigned the top-bar Archive button with a unified dark pill style and a clean video-history playback SVG icon.
* **Storage Path Confirmation on Configuration Import:**
  * Importing a `.conf`/`.ini` configuration now opens a modal dialog to review, browse, or reset snapshot and video folders, automatically detecting incompatible paths from another OS, user account, or missing drive.
* **`OptionsPanel` Refactoring:**
  * Renamed the historical `SideBar.qml` module to `OptionsPanel.qml`, removed unused legacy `SideBarItem.qml`, migrated translation contexts across all 23 languages, and updated the Options tooltip while keeping `[SideBar]` and `[SidebarWindow]` `QSettings` categories backwards-compatible.
* **NixOS / Nix Flakes Support (#17) & KVision VMS Branding:**
  * Added verified Nix Flake packaging (`x86_64-linux`) and refreshed user-facing application display branding to **KVision VMS**.

## [2.8.4] - 2026-11-26

### Bug Fixes & Stability
* **Archive Playback Frame Safety (YV12 Buffer & Dimensions):**
  * *Before:* Corrupted, padded, or odd-dimension video frames from the Hikvision decoder could overflow the frame buffer and crash archive playback.
  * *Now:* Frame dimensions are strictly validated (bounded and even) using checked 64-bit math, memory allocation failures are caught safely, and only exact YV12 plane bytes are copied — preventing archive decoder memory corruption and crashes.
* **Reliable Multi-Camera Archive Sessions (Concurrent Login & Session Isolation):**
  * *Before:* Opening multiple archive cameras from the same NVR at the same time could trigger duplicate logins, leak NVR user slots, and leave wrong reference counts; an error on one camera could also force-logout the shared session and disconnect sibling archive windows.
  * *Now:* Concurrent logins to the same recorder are serialized into a single shared session, and failed sessions are retired safely without interrupting other active archive windows.
* **Immediate Recorder Credential Updates (Username & Password Cache):**
  * *Before:* Changing a recorder's username or password in settings kept reusing the old cached SDK session (matched only by IP and port) until KVision was restarted.
  * *Now:* Session lookup verifies IP, port, username, and password — credential changes take effect immediately without a restart.
* **Accurate Recording Download Error Detection & Startup Safety:**
  * *Before:* If a recording download failed mid-way with an SDK or network error (`pos < 0` or `pos == 200`), partial files larger than 4 KB were mistakenly marked as successful and converted into truncated MP4s; downloads started immediately at launch could also race SDK initialization, and search structs were uninitialized.
  * *Now:* SDK/network errors and mid-download stalls fail cleanly and remove incomplete temporary files (while keeping near-end NVR stall handling), downloads wait for SDK initialization, and search results are zero-initialized and date-validated.
* **Cross-Platform Auxiliary Window Limit & Custom Config (`-c`) Single-Instance Support:**
  * *Before:* The auxiliary window limit (`auxiliaryLimit`) relied on Linux `/proc` scanning, so it did not work on Windows and could race when opening windows rapidly; launching with `-c`/`--config` ignored `singleApplication` from that custom file.
  * *Now:* Auxiliary window slots use atomic cross-platform `QLockFile` locks that work identically on Windows and Linux (and recover cleanly after a crash), while keeping each auxiliary window as an independent process, and single-instance checks read the custom `-c`/`--config` file.
* **Smoother Archive Controls, FPS Counter & No Brief Red "No Recording" Flash:**
  * *Before:* Playback state (`isPlaying`), playback speed, and FPS counters were updated across threads without atomic synchronization, and synchronous multi-camera archive playback could briefly flash a red "No recording" banner before video appeared.
  * *Now:* Playback state, speed, and FPS updates are thread-safe (`std::atomic` with GUI-thread FPS resets), and archive status messages wait cleanly during initial seek, segment search, and active stream startup.
* **Lower Idle CPU Usage in Live View (Legacy Mock Player Cleanup):**
  * *Before:* Every camera tile created a hidden legacy `HikvisionPlayer` mock with a 25 Hz timer running continuously in the background (and its fallback path could invoke an invalid SDK handle or add synthetic network traffic).
  * *Now:* The mock player is loaded lazily only when real streams are explicitly disabled, stops its timer whenever hidden, and never touches real SDK handles or network statistics.
* **Linux Flatpak & RPM Packaging Fixes (included in `v2.8.4`):**
  * *Before:* Flatpak and RPM packages could fail to launch (`libhcnetsdk.so` `INSTALL_RPATH` pointed to `/app/app/lib/kvision` or `/usr/usr/lib64/kvision`), and Flatpak lacked H.265 (HEVC) decoding and SHA-256 RTSP Digest authentication due to the runtime's stripped FFmpeg 7.x (#16).
  * *Now:* `INSTALL_RPATH` resolves cleanly for all packaging prefixes, and Flatpak bundles full FFmpeg 9.1 with H.265/HEVC decoding, VAAPI hardware acceleration, and native SHA-256 RTSP Digest support.

## [2.8.3] - 2026-11-25

### Bug Fixes
* **Crash Fix During Thumbnail Generation:** Fixed memory alignment, frame format validation, and multi-thread cache/file access in `ThumbnailProvider` that could cause crashes on Windows (and Linux) when generating camera thumbnails while live view is active.
* **Clean Startup & Panel Window Fix:** Prevented the *Panel* settings window from auto-opening empty during startup before the main window finishes initializing (e.g., after an unexpected crash).

## [2.8.2] - 2026-11-24

### Bug Fixes
* **Reliable Settings Persistence & Multi-Window Sync:** Fixed an issue where settings such as *Disable audio handling completely* and *Disable viewport zoom animation* could revert to their default unchecked state when closing auxiliary windows or restarting after an update. Settings changed in any window now save directly and stay synchronized across all open windows.

## [2.8.1] - 2026-11-24

### Minor Enhancements
* **Rename Cameras Directly from Live View:** Added a *Rename* option to the camera right-click menu (for Hikvision cameras) with a clean popup dialog, plus a toggle in *Settings → User Interface → Context Menu Settings*.
* **Clearer Disabled Menu Options:** Improved the viewport right-click menu so unavailable options stay clearly readable in a dimmed gray shade instead of blending into the background, and unified the hover highlight color.
* **Improved Layouts Menu Organization:** Moved *Layout Groups* into a sub-tab under *Layouts* and placed *NVR Views Layouts (grid views)* at the top of the *Layouts* page for quicker access.
* **Translated Camera Count Label:** Localized the camera count label in the *Add camera* submenu across all supported languages.
* **Consistent Dialog Footers & Adaptive Buttons:** Unified the footer bar and button sizing across the Rename Camera, Viewport Settings, NVR Status, and Snapshot Saved dialogs so buttons automatically expand for longer translations, added the recorder name to the Rename Camera dialog, and updated Reset to preview the original name before confirming.

## [2.8.0] - 2026-11-23

### New Features & Improvements
* **Quick Camera Search (`Ctrl+F` / `Ctrl+S`):** Added a floating camera search window accessible from the top toolbar, the viewport context menu (*Add camera → Search...*), and `Ctrl+F` / `Ctrl+S`. Supports live filtering by camera name (custom or system), recorder name, and IP, showing thumbnails, assigned view names, and one-click actions to highlight the camera on layouts, open 1×1 archive playback, or assign it to the selected viewport.
* **Custom Layout Badge Colors:** Added a *Color* picker in *Layouts* allowing each layout button on the top bar (as well as badges in *Layout Groups* and search results) to use a custom accent color.
* **User Interface Sub-Tab & Badge Font Size:** Moved *Context Menu Settings* and *User Interface Settings* into a dedicated *User Interface* sub-tab under *Settings*, added a *Viewport info badge font size* (`1–72 px`) option applied to both live and archive viewports, and unified option label font sizes.
* **Archive & Context Menu Polish:** Updated the archive window top bar to respect the *Top bar background transparency* setting, modernized the `+` button in the archive camera list, and added icons to all items in the viewport right-click menu.

## [2.7.14] - 2026-11-22

### Localization & Bug Fixes
* **Translation Catalogs (`translations/*.ts`, `translations/*.qm`):**
  * Fixed camera viewport Stream selection labels where Polish text had leaked into non-Polish catalogs (#15).
  * Restored missing weekday abbreviations (`LNG_00166`–`LNG_00172`) in `DownloadDialog` and the recorder reorder tooltip (`LNG_00631`) in `NvrSettingsPanel`.
  * Repaired spaced Qt placeholders (such as `% 1`) so download progress, camera counts, and other dynamic values substitute properly.
  * Translated remaining untranslated English strings and improved Czech CCTV terminology across all 23 language catalogs.

## [2.7.13] - 2026-11-22

### Bug Fixes & Portability
* **AppImage RTSP SHA-256 Digest Authentication (`tools/build_appimage.sh`, `tools/patches/ffmpeg-4.4.6-digest.diff`):**
  * Backported RFC 7616 SHA-256 RTSP Digest authentication support to the bundled FFmpeg 4.4 `libavformat` library in AppImage builds, fixing `401 Unauthorized` ("No data to display") errors on Hikvision NVRs configured with SHA-256 or mixed MD5/SHA-256 Digest challenges (#14).
  * Added automated CI verification (`tools/test_rtsp_digest.py`) in `.github/workflows/build-appimage.yml` testing the extracted AppImage's bundled `ffmpeg` against MD5-only, SHA-256-only, and mixed Digest challenges.

## [2.7.12] - 2026-11-19

### Bug Fixes & Portability
* **Clean-Install Startup Crash (`RootWindow`, `Context`):**
  * Fixed a critical crash (`SIGSEGV` stack overflow) when launching KVision on a clean system or fresh user profile without an existing `KVision.conf` file (which also caused the `v2.7.11` AppImage verification to exit immediately before showing a window).
  * Deferred and coalesced `configFileChanged` notifications in `Context::scheduleConfigFileChanged()` onto the event loop instead of emitting synchronously inside `Context::writeSetting()`, added a re-entrancy guard in `RootWindow.qml`'s `onConfigFileChanged()`, and consolidated AV format option migrations so migration flags are persisted before updating `defaultAVFormatOptions`.
* **Linux & AppImage Portability (`CMakeLists.txt`, `qmlav`):**
  * Removed the unused `libavdevice` linkage (`avdevice_register_all()` on local files) from `QmlAVDemuxer`, CMake targets, and Debian/Ubuntu/AppImage dependency lists so `kvision` no longer pulls in `libjack.so.0` on minimal Linux installations or AppImage environments.

## [2.7.11] - 2026-11-18

### Features & Improvements
* **NVR Recorder Drag-and-Drop Reordering (`NvrSettingsPanel`, `ViewportsLayout`):**
  * Added animated drag-and-drop reordering for configured NVR recorders in *Settings → NVR Recorders* with live push-apart spacing and drop target boundaries.
  * Ensured instant drag handle readiness upon opening the settings panel using direct coordinate tracking.
  * Synchronized recorder order with the viewport right-click context menu under the **Add camera** submenu for immediate access to camera grids.
* **Camera Grid Multi-Selection & Batch Adding (`NvrCamerasWindow`):**
  * Added selection checkboxes to each camera tile in the NVR camera browser.
  * Added quick action buttons to batch add either all discovered channels or only selected channels to the active layout grid, prioritizing unfilled viewports.
* **Thumbnail Generation Progress & Cascading Cleanup (`ThumbnailProvider`, `NvrSettingsPanel`, `NvrCamerasWindow`):**
  * Added automatic background thumbnail generation upon adding a recorder, complete with live progress percentage indicators on recorder cards.
  * Added complete cascading recorder deletion that purges disk and memory thumbnails, un-mutes notification states, invalidates playback caches, and cleans custom viewports referencing the deleted IP.
* **Persistence & Synchronization Fixes (`RootWindow`, `context.cpp`, `nvrstatusmanager.cpp`):**
  * Fixed NVR recorder order persistence and prevented order reversion when opening the NVR Status dialog.
  * Synchronized recorder reordering instantly across auxiliary windows (`--auxiliary`) and external configuration watchers.
  * Eliminated conflicting `QML Settings` bindings that could overwrite `Hikvision/recordersJson` during application shutdown or settings sync.
  * Added deduplication when adding or modifying NVR recorders to reuse existing view layouts without creating duplicate tabs.

## [2.7.10] - 2026-11-18

### Bug Fixes & Versioning
* **Startup View Restoration & Strict Hidden-View Exclusion (`RootWindow`, `SideBar`, `ReorderableViewRow`, `ViewGroupsPanel`, `AuxiliaryWindow`):**
  * Fixed active layout restoration on application startup so KVision reliably opens the last active view instead of resetting to index `0`: guarded `onCountChanged`, `stackLayout.onCurrentIndexChanged`, `saveTimer`, and `flushSettingsToDisk()` behind `isStartupComplete`, read the persisted `MainLayout/currentIndex` directly before completion, and kept `windowLayoutSettings.currentIndex` synchronized during drag-and-drop `moveLayout()` reordering.
  * Enforced strict layout visibility rules across startup restoration, CLI `-p` selection, top-bar buttons, `SideBar` preset rows, `AuxiliaryWindow`, external config file synchronization (including `--auxiliary` windows via `syncEndTimer`), and `Alt+Left` / `Alt+Right` / `Alt+1..9` shortcuts: layouts marked with `visible: false` are never activated or proposed, falling back automatically to the first visible layout (or `-1` with dark canvas & null-safe `Utils.currentLayout()` / `Utils.currentModel()` guards if all layouts are hidden).
  * Disabled and dimmed the activate button (with hidden tooltip) for invisible layouts in `ReorderableViewRow` and immediately switched to the first visible layout when turning off visibility of the active view in `SideBar` or `ViewGroupsPanel`.
* **Patch Versioning Convention (`CMakeLists.txt`, `packaging/arch/PKGBUILD`):**
  * Dropped the `-X` release suffix from application versioning (`VER_REL=0` by default in `CMakeLists.txt` and removed `-DVER_REL` from `PKGBUILD`); all patch releases increment the third version number (`2.7.10`).

## [2.7.9] - 2026-11-17

### Features, UI & Documentation
* **View Groups, Collapsible Dock Boxes & Top Bar Sequence Customization (`ViewGroupsPanel`, `TopBarViewsArea`, `TopBarViewDelegate`, `TopBarViewButton`, `RootWindow`, `AuxiliaryWindow`):**
  * Added a dedicated **Layout Groups** tab in the Settings sidebar (`ViewGroupsPanel`) allowing custom layouts, NVR views, and auto-generated NVR camera grids to be grouped into one or multiple named groups, renamed inline, ordered vertically, kept persistently even when empty until explicitly deleted, and optionally displayed simultaneously as standalone buttons (*Show also as ungrouped*).
  * Rendered grouped views on the top toolbar inside titled framed boxes with a network/recorder icon, cyan highlight when any enclosed view is active, smooth animated expand/collapse transitions, and a compact standard-height collapsed group button showing the active inner view name underneath the group title.
  * Added a title-bar **Pin** button directly inside expanded groups synchronized bi-directionally with *Collapsed by default* (`collapsedByDefault`), and automatic collapse of unpinned/default-collapsed groups when clicking outside the group, leaving or collapsing the top bar, or opening another default-collapsed group.
  * Added inline **Line break** separators in the top-bar sequence editor: separators start a new visual row on the top bar when adjacent segments contain an expanded group, while collapsed groups stay inline on the same row in exact configured order.
* **Zero-Interruption Drag-and-Drop Reordering (`ReorderableViewRow`, `ViewportsLayoutModel`, `ViewportsLayoutCollectionModel`, `ViewportsLayout`):**
  * Added drag-and-drop reordering for views in Presets and for groups, group members, and top-bar items/separators in Layout Groups, keeping existing `QmlAVPlayer` streams alive cleanly (`holdActiveDuringMove`) and syncing group definitions, UUIDs, and ordering live across main and auxiliary windows.
* **Top Bar Transparency Slider & Settings / NVR Camera List UI Polish (`SideBar`, `NvrSettingsPanel`, `ViewGroupsPanel`, `NvrCamerasWindow`, `ConfirmDialog`, `CctvButton`):**
  * Added a configurable **Top bar background transparency (`0%–100%`, default `5%`)** slider in *Settings* synchronized live across main and auxiliary windows.
  * Added a **Save changes** action when editing existing NVR recorders to update settings without forcing camera re-discovery, unified corner radii across every Settings tab and the NVR Camera List window (`8 px` sections/cards/tiles/banners, `6 px` buttons/thumbnail generator/badges/chips/combos, `4 px` inputs/inner tags), and replaced the legacy header camera emoji in `NvrCamerasWindow` with the vector NVR recorder icon matching the top-bar NVR view button.
* **View Groups Documentation (`README.md`, `INSTRUCTIONS*.md`, `INSTRUKCJA.md`):**
  * Added detailed step-by-step documentation explaining group creation, assignment, top-bar expanding/collapsing, pinning, line separators, and drag-and-drop ordering.

## [2.7.8-3] - 2026-11-16

### Localization
* **Russian UI Localization (`kvision_ru_RU`, `Context`, `SideBar`, `translate_ts.py` — PR #10):**
  * Integrated the Russian Qt translation catalog contributed in PR #10 (`@demon-5656`), registered `translations/kvision_ru_RU.qm` in `kvision.qrc`, added the `{"ru", "kvision_ru_RU"}` language mapping in `src/context.cpp`, added `"Русский (ИИ)"` to the language selector in `src/SideBar.qml`, and added `kvision_ru_RU.ts` to `GOOGLE_LANG_MAP` in `tools/translate_ts.py`.
  * Translated all 30 missing post-PR UI and changelog keys (`LNG_00569`–`LNG_00598`, including `WAN/NAT` mode, port reachability tester, top bar auto-hide tuning, viewport merge/split, and settings persistence fix notes) into Russian and recompiled all `.qm` binaries.

## [2.7.8-2] - 2026-11-16

### Bug Fixes
* **Immediate Settings Persistence & Race Fix (`SideBar`, `RootWindow`, `AuxiliaryWindow`):**
  * Fixed a race condition between Qt Quick `Settings` (500 ms async flush timer) and `QFileSystemWatcher` / `RootWindow.onConfigFileChanged()` where changing `disableViewportZoomAnimation` ("Disable viewport zoom animation") or other settings checkboxes shortly before another config write (such as editing `topBarPersistenceMs`, toggling `lockGridSize`, closing Options, or exiting) could revert the option back to its previous value on disk.
  * Switched all persisted `SideBar` settings checkboxes (`View`, `Viewport`, and `General`) from `onCheckedChanged` to `onToggled` with immediate `Context.writeSetting()` disk writes and restored reactive `Qt.binding()` links so `CheckBox` states remain synced across imports and auxiliary windows.
  * Added immediate `Context.writeSetting()` persistence to `lockGridSwitch` in `RootWindow` and `AuxiliaryWindow`, grouped `disableViewportZoomAnimation` live-reload cleanly under View settings, preserved non-fullscreen window dimensions in `flushSettingsToDisk()`, and ensured both `quitConfirmDialog` and `Ctrl+Q` flush all settings before exiting.

## [2.7.8] - 2026-11-16

### Features, Improvements & Bug Fixes
* **Top Bar Grid Expander, Alignment & Auto-Hide Controls (`RootWindow`, `AuxiliaryWindow`, `PlaybackWindow`, `SideBar`):**
  * Replaced the grid unlock toggle switch with a compact `30x30` chevron expander button featuring dynamic lock/unlock tooltips (`"Unlock grid options"` / `"Lock grid options"`), placing the **More options** button in the first revealed row above a centered `3×3` grid size selector matrix (`1x1`–`9x9`) inside a 4-row downward dock protrusion.
  * Right-aligned multi-row view and recorder preset buttons in both the main window (`RootWindow`) and multi-monitor auxiliary windows (`AuxiliaryWindow`).
  * Added configurable **Top bar activation zone height (`px`)** (`topBarTriggerHeight`, default `12`, range `1–200`) and **Top bar persistence time (`ms`)** (`topBarPersistenceMs`, default `500`, range `0–10000`) settings in `SideBar` with live synchronization across Main, Auxiliary, and Playback windows.
* **Merged Viewport Preservation & Resize Crash Fix (`ViewportsLayoutModel`, `ViewportsLayout`):**
  * Added persistent `savedColumnSpan` and `savedRowSpan` properties to `ViewportsLayoutItem` so merged viewports are never destroyed when temporarily switching to smaller grids (e.g., `4x4 -> 3x3 -> 2x2 -> 1x1 -> 4x4`), including across configuration save/reload and legacy layout files.
  * Fixed a `nullptr` dereference segmentation fault in `ViewportsLayoutModel::data()` during `resize()` by allocating all `ViewportsLayoutItem` objects via `ensureItemsAllocated()` before emitting `beginInsertRows()` / `endInsertRows()`.
* **Right-Click Context Menu Merging & Splitting (`ViewportsLayout`, `SideBar`, `RootWindow`):**
  * Added ergonomic right-click context menu support for merging and splitting both occupied and empty grid tiles: one-click **Split viewports** on merged tiles, direct **Merge selected** on multi-cell selections, and a **Merge viewports** submenu (`2×2`–`8×8`) for single cells with live cyan cell highlighting on hover and automatic edge anchoring.
  * Added the **Enable merging and splitting viewports** (`enableMergeViewports`, default `true`) option in Settings synchronized across windows.
* **Localization & Release Pipeline (`tools/translate_ts.py`, `.github/workflows/`):**
  * Updated `tools/translate_ts.py` to auto-detect target QML `<context>` blocks from `src/`, added empty-result validation on translation fallback endpoints, and relocated keys `LNG_00585`–`LNG_00594` to their proper QML contexts across all 23 `.ts`/`.qm` files.
  * Unified tag-triggered GitHub Releases in `.github/workflows/release-tag.yml` (`deb`, `appimage`, `windows` feeding one `publish-release` job) so all platform packages are attached cleanly to version tags without race conditions.

## [2.7.7] - 2026-11-16

### Features, Improvements & Bug Fixes
* **Top Bar Rebuild, Dynamic Multi-line Views Wrapping & Auto-Hide Fix (`RootWindow`, `AuxiliaryWindow`, `EventFilter`):**
  * Rebuilt the top dock toolbar layout to dynamically wrap view and recorder buttons into multiple rows (`Flow` layout) based on available window width and button label lengths, completely eliminating button clipping/overflow when managing multiple NVRs or custom views.
  * Engineered a custom dock background using `QtQuick.Shapes` (`ShapePath`, `PathLine`, `PathArc`) with a clean vertical left step, uniform rounded corners on all bends, expanding downwards only under the views section while preserving standard single-row height (56px) for the left controls.
  * Added window-level pointer tracking via `EventFilter` (`target`, `MouseMove` / `Leave`) so hovering over any multi-row button keeps the auto-hide toolbar open until the cursor leaves the dock area.
  * Added dynamic wrapping, automatic height adjustment, and window-level pointer tracking in auxiliary multi-monitor windows (`AuxiliaryWindow`).
* **High-Contrast Vertical Scrollbars (`StyledScrollBar`, `SideBar`, `NvrStatusDialog`):**
  * Created a shared `StyledScrollBar` component with distinct track borders (`#2a3540` on `#0f151b`), prominent slate handles (`#5a6e7f`), persistent full opacity when scrolling is needed, and bright cyan hover/active highlights (`#33f7dc` / `#00f5d4`).
  * Added the vertical scrollbar to the recorder list in the NVR Status dialog (`NvrStatusDialog`) and fixed `ScrollView` scrollbar positioning and visibility across all seven settings tabs in the sidebar (`SideBar` - views, tools, recorders, general, performance, import/export, and changelog).

## [2.7.6-2] - 2026-11-13

### EN: Features, Improvements & Bug Fixes
* **TCP Port Reachability Verifier & "Remote Recorder (WAN / NAT)" Mode (`NvrSettingsPanel`, `HikvisionManager`, `Player`, `ViewportsLayout`):**
  * Added a **"Test Ports"** button in NVR Settings performing concurrent TCP reachability probes (`SDK`, `RTSP`, `HTTP`) with latency measurements and clear per-port diagnostic guidance explaining which ports are required for Live View vs SDK Login/Archive.
  * Added a per-recorder **"Remote recorder (WAN / NAT)"** option (`remoteRecorder` with a `WAN` indicator badge) that enforces `TCP` RTSP transport, extends FFmpeg probing and socket timeouts (`analyzeduration: 3s`, `probesize: 2MB`, `timeout/rw_timeout: 15s`, `demuxer_timeout: 20s`, without `nobuffer`), uses Sub-Stream (`02`) in multi-camera grids while seamlessly switching to Main Stream (`01`) when enlarged or in `1x1` view (unless Sub-Stream is manually forced), staggers multi-camera connection startup (`200 ms` steps), and applies exponential reconnect backoff (`3s` -> `6s` -> `12s` -> `15s`).
  * Added automatic RTSP port verification upon stream failure (`InvalidMedia`) to display an explicit `"RTSP port (554) unreachable"` message on the camera viewport instead of generic `"No media"`.
* **Remote / NAT Camera Discovery, Archive Search & FFmpeg Compatibility Fixes (Issue #9):**
  * Fixed SDK camera discovery fallback (`HikvisionManager::discoverCameras`) when the HTTP port (`80`) is closed behind NAT: properly discovers both analog/coax (`byChanNum` / `byAnalogChanEnable`) and IP (`NET_DVR_GET_IPPARACFG_V40`) channels on Hybrid DVRs and Pure NVRs, maps IP channels to valid RTSP channel IDs (`1..N` on NVRs, `byChanNum + 1..` on Hybrid DVRs instead of raw SDK `33+`), and fetches OSD channel names via `NET_DVR_GET_PICCFG_V40`/`V30`.
  * Fixed ISAPI XML channel ID collisions between `VideoInputChannel` and `InputProxyChannel` on Hybrid DVRs, replaced external `curl` invocations with native Qt networking (`QNetworkAccessManager` with HTTP->HTTPS redirect handling and fast TCP port pre-check), and added `HTTP 401` single-attempt abort protection against Hikvision's *Illegal Login Lock*.
  * Added automatic SDK `NET_DVR_FindFile_V40` fallback in `HikvisionISAPI` so Archive Timeline bars and Calendar recording indicators work over the SDK port (`8000`) even when the HTTP port (`80`) is not forwarded.
  * Fixed FFmpeg `< 5.0` vs `>= 5.0` (`LIBAVFORMAT_VERSION_MAJOR < 59`) RTSP `-timeout` / `-stimeout` option translation in `QmlAVOptions` (preventing passive `listen` mode failures on FFmpeg 4.x and ignored socket timeouts on FFmpeg 6/7+), preserved `InvalidMedia` status in `QmlAVPlayer` instead of overwriting it with `NoMedia` / 1-second reconnect loops, enabled asynchronous `NET_DVR_MakeKeyFrameSub` keyframe requests for sub-streams, and fixed automatic Sub-to-Main stream fallback for `hikvision://` channels.

### PL: Funkcje, Udoskonalenia i Poprawki Błędów
* **Weryfikator otwartości portów TCP oraz tryb „Zdalny rejestrator (WAN / NAT)” (`NvrSettingsPanel`, `HikvisionManager`, `Player`, `ViewportsLayout`):**
  * Dodano przycisk **„Sprawdź otwartość portów”** w panelu konfiguracji NVR wykonujący równoległy test połączenia TCP dla portów `SDK`, `RTSP` i `HTTP` wraz z pomiarem czasu odpowiedzi (`ms`) i czytelnym wskazaniem roli każdego portu.
  * Dodano przełącznik **„Zdalny rejestrator (WAN / NAT)”** (`remoteRecorder` z oznaczeniem `WAN` na liście rejestratorów), który automatycznie ustawia transport `TCP`, wydłuża bufory analizy i limity czasu FFmpeg (`analyzeduration: 3s`, `probesize: 2MB`, `timeout/rw_timeout: 15s`, `demuxer_timeout: 20s`, wyłączenie `nobuffer`), używa strumienia pomocniczego (`Sub`) w siatce wielokamerowej i płynnie przełącza na główny (`Main`) po powiększeniu kafelka lub w układzie `1x1` (chyba że `Sub` wymuszono ręcznie), kaskadowo otwiera kamery w siatce (co `200 ms`) oraz stosuje wykładniczy backoff ponawiania połączeń (`3s` -> `6s` -> `12s` -> `15s`).
  * Dodano automatyczną weryfikację portu RTSP przy błędzie strumienia i wyświetlanie precyzyjnego komunikatu **„Port RTSP (554) niedostępny”** bezpośrednio na kafelku kamery zamiast mylącego „Brak multimediów”.
* **Poprawki wykrywania kamer, osi czasu archiwum i zgodności FFmpeg dla połączeń zdalnych (Issue #9):**
  * Naprawiono zapasowe wykrywanie kamer przez SDK (`HikvisionManager::discoverCameras`) przy zamkniętym porcie HTTP (`80`) za NAT-em: poprawna obsługa zarówno kanałów analogowych BNC/coax (`byChanNum`), jak i kamer IP (`NET_DVR_GET_IPPARACFG_V40`) na rejestratorach hybrydowych i NVR, właściwe mapowanie numerów kanałów RTSP (`1..N` na NVR, `byChanNum + 1..` na hybrydach zamiast surowego `33+`) oraz odczyt nazw kamer OSD przez `NET_DVR_GET_PICCFG_V40`/`V30`.
  * Wyeliminowano kolizję identyfikatorów kanałów analogowych i IP w ISAPI XML na rejestratorach hybrydowych, zastąpiono wywołania zewnętrznego programu `curl` natywną obsługą sieci w Qt (`QNetworkAccessManager` z obsługą przekierowań HTTPS i szybkim testem TCP) oraz dodano zabezpieczenie przed blokadą konta na rejestratorze (*Illegal Login Lock*) przy błędzie `HTTP 401`.
  * Dodano automatyczny fallback wyszukiwania nagrań przez SDK (`NET_DVR_FindFile_V40`) w `HikvisionISAPI`, dzięki czemu paski nagrań na osi czasu oraz kropki w kalendarzu archiwum działają po samym porcie SDK (`8000`) nawet przy zamkniętym porcie HTTP (`80`).
  * Naprawiono translację opcji RTSP `-timeout` / `-stimeout` pomiędzy FFmpeg `< 5.0` i `>= 5.0` w `QmlAVOptions`, usunięto nadpisywanie błędu `InvalidMedia` statusem `NoMedia` i 1-sekundową pętlę reconnectów w `QmlAVPlayer`, dodano asynchroniczne wymuszanie klatek kluczowych dla podstrumieni (`NET_DVR_MakeKeyFrameSub`) oraz naprawiono automatyczne przełączanie awaryjne ze strumienia Sub na Main dla kanałów `hikvision://`.

## [2.7.5] - 2026-10-29

### EN: Features, Improvements & Bug Fixes
* **Windows System Statistics Panel (`SystemStats` / `StatsWorker`):**
  * Implemented native Win32 CPU and RAM usage monitoring in `StatsWorker::calculateCpuAndRam()` using `GetSystemTimes()`, `GetProcessTimes()`, and `K32GetProcessMemoryInfo()` (`WorkingSetSize`), fixing `0.0%` CPU and `0.0 MB` RAM readings on Windows.
  * Added Windows multi-process discovery in `StatsWorker::getProgramPids()` via `CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0)` to aggregate CPU, RAM, GPU, VRAM, and Network metrics across all `kvision.exe` instances (`--auxiliary` multi-monitor windows) and child processes (`ffmpeg.exe`).
  * Added Windows GPU & VRAM monitoring via both NVIDIA `nvml.dll` (`C:\Windows\System32\nvml.dll`, including `_v2` symbol resolution and `NVML_VALUE_NOT_AVAILABLE` WDDM filtering) and universal Windows Performance Data Helper (`pdh.dll`) counters (`\GPU Engine(*)\Utilization Percentage` and `\GPU Process Memory(*)\Dedicated Usage` / `Local Usage`) supporting NVIDIA, AMD, and Intel GPUs.
  * Stabilized 1-second network speed (`Mbps`) and CPU delta sampling when opening the System Statistics panel by keeping background sampling aligned to the 1000ms timer and immediately publishing the latest cached sample via `StatsWorker::emitLatest()`.

### PL: Funkcje, Udoskonalenia i Poprawki Błędów
* **Panel statystyk systemu na Windowsie (`SystemStats` / `StatsWorker`):**
  * Dodano natywny pomiar zużycia procesora (CPU) oraz pamięci RAM w `StatsWorker::calculateCpuAndRam()` z użyciem funkcji Win32 API `GetSystemTimes()`, `GetProcessTimes()` oraz `K32GetProcessMemoryInfo()` (`WorkingSetSize`), eliminując problem stałego wyświetlania `0.0%` CPU i `0.0 MB` RAM na systemie Windows.
  * Dodano wykrywanie procesów na Windowsie w `StatsWorker::getProgramPids()` przy pomocy `CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0)`, dzięki czemu statystyki CPU, RAM, GPU, VRAM oraz sieci sumują wszystkie okna `kvision.exe` (tryb wielomonitorowy `--auxiliary`) i procesy potomne (`ffmpeg.exe`).
  * Dodano odczyt obciążenia GPU i pamięci VRAM na Windowsie poprzez bibliotekę NVIDIA `nvml.dll` (`C:\Windows\System32\nvml.dll` z obsługą symboli `_v2` i filtrowaniem wartości `NVML_VALUE_NOT_AVAILABLE` na sterownikach WDDM) oraz uniwersalne liczniki systemowe Windows PDH (`pdh.dll`: `\GPU Engine(*)\Utilization Percentage` i `\GPU Process Memory(*)\Dedicated Usage` / `Local Usage`) działające na kartach NVIDIA, AMD oraz Intel.
  * Ustabilizowano 1-sekundowy takt pomiaru prędkości sieci (`Mbps`) oraz delty CPU przy otwieraniu panelu statystyk (`StatsWorker::emitLatest()`).

## [2.7.4] - 2026-10-29

### EN: Features, Improvements & Bug Fixes
* **Archive Video Download & Conversion Pipeline (`HikvisionDownloader`):**
  * Bundled `ffmpeg.exe` in the Windows x64 release package (`KVision-windows-x64.zip`) and added `resolveFfmpegExecutable()` so `HikvisionDownloader` automatically finds `ffmpeg.exe` next to `kvision.exe` without flashing a console window (`CREATE_NO_WINDOW`).
  * Implemented a 3-tier `.pspart` -> `.mp4` conversion pipeline: (1) `ffmpeg` CLI with video stream copy and AAC audio transcoding (`-c:v copy -c:a aac`), (2) automatic retry without audio (`-c:v copy -an`) when Hikvision PS audio streams are corrupted or unsupported, and (3) a built-in in-process `libavformat` remuxer fallback (`remuxPsToMp4InProcess`) that converts `.pspart` directly to `.mp4` without requiring an external process.
  * Fixed Windows NTFS directory entry caching during active `HCNetSDK.dll` downloads by reading uncached file sizes via file handle (`getActualFileSize()`), and added stall detection (`m_stalledTicks`) to cleanly finish SDK downloads and trigger MP4 conversion as soon as the stream ends instead of hitting an SDK timeout (`pos == 200`) and deleting `.pspart`.
  * Preserved `.pspart` files on disk if all conversion tiers ever fail so downloaded footage is never lost.
* **Windows Snapshot & Recording Folder Browsing (`SnapshotSavedDialog`, `Context`):**
  * Fixed the **"Browse"** (`Przeglądaj`) button in `SnapshotSavedDialog.qml` after taking a quick viewport snapshot by adding the missing `import CCTV_Viewer.Core 1.0` import.
  * Added `Context::openLocalFolder()` with automatic directory resolution and a native `explorer.exe` fallback on Windows across `SnapshotSavedDialog.qml`, `DownloadDialog.qml`, `PlaybackWindow.qml`, and `SideBar.qml`.
* **Windows Executable Icon & Resource Metadata (`kvision.rc`, `images/kvision.ico`):**
  * Embedded a multi-resolution (`256x256` down to `16x16`) application icon and Windows PE `VERSIONINFO` resource into `kvision.exe`.

### PL: Funkcje, Udoskonalenia i Poprawki Błędów
* **Pobieranie i konwersja nagrań z archiwum (`HikvisionDownloader`):**
  * Dołączono `ffmpeg.exe` do paczki wydania Windows x64 (`KVision-windows-x64.zip`) oraz dodano automatyczne wykrywanie `ffmpeg.exe` obok `kvision.exe` (z ukryciem okna konsoli `CREATE_NO_WINDOW`).
  * Wdrożono 3-poziomowy mechanizm konwersji `.pspart` -> `.mp4`: (1) `ffmpeg` CLI z kopiowaniem wideo i transkodowaniem dźwięku do AAC (`-c:v copy -c:a aac`), (2) automatyczne ponowienie bez ścieżki audio (`-c:v copy -an`) w przypadku uszkodzonego strumienia dźwięku z rejestratora, oraz (3) wbudowany remukser `libavformat` działający bezpośrednio w procesie aplikacji (`remuxPsToMp4InProcess`).
  * Naprawiono odczyt rzeczywistego rozmiaru pliku `.pspart` na systemie plików NTFS podczas pobierania przez `HCNetSDK.dll` oraz dodano detekcję zakończenia strumienia (`m_stalledTicks`), która natychmiast zamyka sesję pobierania i uruchamia konwersję do `.mp4` zamiast czekać na błąd timeout SDK (`pos == 200`) i usuwać plik `.pspart`.
  * Zabezpieczono plik `.pspart` przed usunięciem w razie niepowodzenia wszystkich metod konwersji.
* **Przeglądanie folderu stopklatek i nagrań na Windowsie (`SnapshotSavedDialog`, `Context`):**
  * Naprawiono niedziałający przycisk **„Przeglądaj”** po wykonaniu szybkiej stopklatki w viewporcie (`SnapshotSavedDialog.qml`) poprzez dodanie brakującego importu `import CCTV_Viewer.Core 1.0`.
  * Dodano metodę `Context::openLocalFolder()` z natywnym wsparciem `explorer.exe` na systemie Windows we wszystkich oknach programu (`SnapshotSavedDialog.qml`, `DownloadDialog.qml`, `PlaybackWindow.qml`, `SideBar.qml`).
* **Ikona programu Windows (`.exe`) i metadane wersji (`kvision.rc`, `images/kvision.ico`):**
  * Osadzono wielorozdzielczą (`256x256` – `16x16`) ikonę programu KVision oraz zasoby `VERSIONINFO` bezpośrednio w pliku wykonywalnym `kvision.exe`.

## [2.7.3] - 2026-10-28

### EN: Features, Improvements & Bug Fixes
* **Windows x64 Build Support & CI Workflow:** Integrated full Windows x64 compilation support (`MSVC 2022` / CMake / GitHub Actions CI, contributed by @kunxiang1 in PR #7) with automated artifact packaging (`windeployqt`, FFmpeg, Hikvision SDK, OpenSSL, and cURL DLLs) and multi-mirror HTTPS fallback for `aqtinstall`.
* **Cross-Platform Settings Import / Export:** Added a new **"Import / Export"** tab in the side panel allowing one-click export and import of the entire application configuration (`.conf` / `.ini`) between Linux and Windows, with automatic adaptation of snapshot and video recording paths to the target operating system and live hot-reload.
* **Windows Configuration File (`KVision.ini`) & Path Fixes:** Enforced `QSettings::IniFormat` on Windows so settings are stored in a standard file (`%APPDATA%\KVision\KVision.ini`) instead of the Windows Registry, and replaced fixed `.substring(7)` URL stripping with `QUrl::toLocalFile()` / `QUrl::fromLocalFile()` so Windows paths no longer start with a leading slash (`/C:/...`).
* **Unified Dark `Compact` Theme & `CheckBox` Visual Overhaul:** Fixed `CheckBox` controls on Windows where Qt's default light system palette caused black label text and oversized (`24x24`) white indicator boxes. Redesigned `Compact/CheckBox.qml` (`18x18` dark indicator, `#00f5d4` celadon accent border and vector SVG checkmark, crisp `#ffffff` label text) and configured a complete dark `[Compact\Palette]` in `qtquickcontrols2.conf` for consistent styling across Windows and Linux.

### PL: Funkcje, Udoskonalenia i Poprawki Błędów
* **Obsługa wersji Windows x64 i CI:** Wdrożono pełne wsparcie kompilacji dla systemu Windows x64 (`MSVC 2022` / CMake / GitHub Actions CI, współtworzone przez @kunxiang1 w PR #7) wraz z automatycznym pakowaniem bibliotek DLL oraz obsługą zapasowych serwerów lustrzanych HTTPS dla `aqtinstall`.
* **Wieloplatformowy Import / Eksport ustawień:** Dodano nową zakładkę **„Import / Eksport”** w panelu bocznym umożliwiającą eksport i import pełnej konfiguracji programu (`.conf` / `.ini`) pomiędzy systemami Linux i Windows wraz z automatycznym dopasowaniem ścieżek zapisu stopklatek i wideo do docelowego systemu oraz przeładowaniem na żywo.
* **Naprawa pliku konfiguracyjnego (`KVision.ini`) i ścieżek na Windowsie:** Wymuszono format `QSettings::IniFormat` na Windowsie (zapis w pliku `%APPDATA%\KVision\KVision.ini` zamiast w Rejestrze Windows) oraz wyeliminowano błędny początkowy ukośnik (`/C:/...`) w ścieżkach katalogów stopklatek i nagrań wideo poprzez użycie `QUrl::toLocalFile()` i `QUrl::fromLocalFile()`.
* **Poprawki wizualne ciemnego motywu `Compact` i pól wyboru (`CheckBox`):** Naprawiono wygląd pól wyboru (`CheckBox`) w wersji dla Windowsa, gdzie domyślna jasna paleta systemowa Qt powodowała czarny, nieczytelny tekst etykiet oraz nienaturalnie duże (`24x24`) białe kwadraty. Przeprojektowano `Compact/CheckBox.qml` (kompaktowy ciemny wskaźnik `18x18`, seledynowe obramowanie i wektorowy znacznik SVG `#00f5d4`, biały tekst `#ffffff`) oraz zdefiniowano pełną ciemną paletę `[Compact\Palette]` w `qtquickcontrols2.conf`.

## [2.7.2] - 2026-10-27

### EN: Features, Improvements & Bug Fixes
* **Chinese (`zh_CN`) Localization Overhaul:** Rewrote all active Simplified Chinese UI strings with proper, consistent video surveillance industry terminology (e.g., `摄像机`, `录像机/NVR`, `码流`, `主码流/子码流`, `窗格`, `回放`, `云台`) and fixed typographic conventions and format placeholders (contributed by @kunxiang1 in PR #6).
* **Ubuntu/Debian Automated Installer & Troubleshooting:** Added `tools/install_ubuntu.sh` for one-step dependency installation and compilation on Ubuntu/Debian derivatives, along with a comprehensive 5-point RTSP & QtMultimedia troubleshooting guide across all 22 localized instruction manuals.
* **Hardware Decoder Software Fallback:** Fixed an issue in `QmlAVVideoDecoder::initVideoDecoder` where a failed `av_hwdevice_ctx_create` call (e.g., unavailable GPU/VAAPI/CUDA context) aborted decoder initialization and caused a black viewport; it now gracefully falls back to CPU software decoding.
* **Hikvision Auto/Sub Stream Mode Fix:** Fixed `player.isSubStream` binding in `ViewportsLayout.qml` so `hikvision://` channels properly switch to sub-streams (`02` / `streamType: 1`) in Auto (multi-camera grid) and forced Sub modes even when `secondaryUrl` is empty.
* **Diagnostic Log Option Localization (`LNG_00549`):** Replaced the hardcoded Polish string for the diagnostic logs checkbox in `SideBar.qml` with translation key `LNG_00549` across all 22 supported languages.
* **Critical QML Load Error Logging:** Updated `customMessageHandler` in `main.cpp` to allow hard QML component errors (`is not a type`, `Cannot assign`, `is not defined`, `non-existent property`, `Unable to assign`) through to `stderr` even when diagnostic logging is disabled.
* **Explicit `AVDictionaryPtr` Deleter Type:** Replaced the generic lambda parameter `[](auto p)` with explicit `[](AVDictionary **p)` in `QmlAVOptions` (`qmlavoptions.h`) for stricter C++17 compiler compatibility.

### PL: Funkcje, Udoskonalenia i Poprawki Błędów
* **Przebudowa chińskiego tłumaczenia (`zh_CN`):** Przepisano wszystkie aktywne komunikaty interfejsu w języku chińskim uproszczonym z użyciem spójnej, profesjonalnej terminologii branży telewizji przemysłowej (CCTV) oraz poprawiono konwencje typograficzne i znaczniki formatowania (współtworzone przez @kunxiang1 w PR #6).
* **Automatyczny instalator Ubuntu/Debian i rozwiązywanie problemów:** Dodano skrypt `tools/install_ubuntu.sh` do jednoetapowej instalacji zależności i kompilacji na systemach z rodziny Ubuntu/Debian oraz rozbudowano 5-punktowy poradnik diagnostyki strumieni RTSP i wtyczek QtMultimedia we wszystkich 22 wersjach językowych instrukcji.
* **Awaryjne przełączanie dekodera sprzętowego na CPU:** Naprawiono błąd w `QmlAVVideoDecoder::initVideoDecoder`, w którym nieudana inicjalizacja urządzenia sprzętowego (`av_hwdevice_ctx_create`, np. przy braku dostępnego kontekstu VAAPI/CUDA/GPU) przerywała otwieranie dekodera i powodowała czarny ekran — teraz następuje płynne przełączenie na dekodowanie programowe (CPU).
* **Poprawa trybu Auto/Sub dla strumieni Hikvision:** Naprawiono wiązanie `player.isSubStream` w `ViewportsLayout.qml`, dzięki czemu kanały `hikvision://` poprawnie przełączają się na strumień pomocniczy (`02` / `streamType: 1`) w trybie Automatycznym (w siatce wielokamerowej) oraz wymuszonym Sub, nawet gdy pole `secondaryUrl` jest puste.
* **Lokalizacja opcji logów diagnostycznych (`LNG_00549`):** Zastąpiono zahardkodowany polski napis przy opcji pełnych logów diagnostycznych w `SideBar.qml` kluczem tłumaczenia `LNG_00549` we wszystkich 22 obsługiwanych językach.
* **Logowanie krytycznych błędów ładowania QML:** Zaktualizowano filtr `customMessageHandler` w `main.cpp`, aby przepuszczał twarde błędy kompilacji/ładowania komponentów QML (`is not a type`, `Cannot assign`, `is not defined`, `non-existent property`, `Unable to assign`) na `stderr` nawet przy wyłączonych pełnych logach diagnostycznych.
* **Jawne typowanie deletera `AVDictionaryPtr`:** Zastąpiono generyczny parametr lambdy `[](auto p)` jawnym typem `[](AVDictionary **p)` w `qmlavoptions.h` dla pełnej zgodności ze standardem C++17.

## [2.7.1-rc5] - 2026-08-27

### EN: Features & Bug Fixes
* **Custom Ports Live Streaming Fix:** Fixed an issue where custom HTTP/RTSP ports failed to stream video in Live View. Added dynamic reactivity in `Player.qml` to NVR settings changes, robust IP matching, and proper credential URL encoding.
* **ISAPI Discovery Architecture:** Overhauled camera channel discovery to query IP Proxy channels (`InputProxy/channels`), Analog channels (`Video/inputs/channels`), and Streaming channels (`Streaming/channels`) independently, ensuring pure IP NVRs, hybrid DVRs, and standalone IP cameras discover channels reliably.
* **Universal Authentication Negotiation:** Switched ISAPI communication to `--anyauth` in curl to automatically negotiate between Digest and Basic authentication.
* **FFmpeg Demuxer Credential Encoding:** Ensured percent-encoded credentials in RTSP URLs are preserved cleanly when loaded by QmlAV demuxer.
* **Mock Hikvision NVR Test Server:** Added `tools/mock_hikvision_server.py` supporting both ISAPI HTTP discovery and RTSP H.264 video streaming on custom ports for local development and verification.

### PL: Funkcje i Poprawki Błędów
* **Naprawa odtwarzania na niestandardowych portach:** Rozwiązano problem z brakiem obrazu na żywo przy konfiguracji niestandardowych portów HTTP/RTSP. Dodano dynamiczne odświeżanie widoków w `Player.qml` po zmianie ustawień rejestratora, ulepszono dopasowywanie adresów IP oraz dodano bezpieczne kodowanie poświadczeń w URL.
* **Usprawnienie wykrywania kanałów ISAPI:** Zreorganizowano proces wykrywania kanałów, aby niezależnie odpytywać kanały IP (`InputProxy/channels`), analogowe (`Video/inputs/channels`) oraz uniwersalne strumienie (`Streaming/channels`), gwarantując pełną zgodność z rejestratorami IP NVR, hybrydowymi DVR oraz kamerami IPC.
* **Automatyczna negocjacja autoryzacji:** Zastosowano opcję `--anyauth` w curl, co pozwala na automatyczny wybór pomiędzy Digest i Basic Authentication.
* **Kodowanie poświadczeń w demuxerze FFmpeg:** Zabezpieczono przekazywanie zakodowanych znaków w adresach RTSP bezpośrednio do demuxera QmlAV.
* **Symulator rejestratora do testów:** Dodano skrypt `tools/mock_hikvision_server.py` symulujący rejestrator Hikvision (ISAPI + RTSP H.264) na dowolnych portach do testów lokalnych.

## [2.7.1-rc4] - 2026-08-07

### EN: Features & Bug Fixes
* **URI Migration:** Added an automatic migration script at startup to clean up old saved `hikvision://` URIs in existing layouts, ensuring legacy saved layouts also benefit from the simplified and secure URI format (removing credentials and ports from the UI).

### PL: Funkcje i Poprawki Błędów
* **Migracja adresów URI:** Dodano automatyczny skrypt migracyjny przy starcie programu czyszczący stare zapisane adresy `hikvision://` w istniejących układach, dzięki czemu wcześniejsze układy również korzystają z uproszczonego i bezpieczniejszego formatu URI (usunięcie haseł i portów z interfejsu).

## [2.7.1-rc3] - 2026-08-07

### EN: Features & Bug Fixes
* **Simplified Internal URIs:** Removed credentials and port numbers from internal `hikvision://` URIs, cleaning up the configuration and improving internal URL generation logic.
* **Custom Ports Handling:** Fixed a bug where HTTP ISAPI searches would incorrectly fallback to port 80 or the SDK port instead of the configured HTTP port.

### PL: Funkcje i Poprawki Błędów
* **Uproszczenie wewnętrznych URI:** Usunięto dane logowania i numery portów z wewnętrznych adresów `hikvision://`, upraszczając konfigurację i poprawiając logikę generowania URL.
* **Obsługa niestandardowych portów:** Naprawiono błąd, przez który wyszukiwanie nagrań ISAPI HTTP niepoprawnie powracało do portu 80 lub portu SDK zamiast skonfigurowanego portu HTTP.

## [2.7.1-rc2] - 2026-08-07

### EN: Features & Diagnostics
* **Diagnostic Logs:** Introduced a new UI option to enable writing comprehensive diagnostic logs (including previously silenced FFmpeg and QML errors) to a dedicated `kvision_diagnostic.log` file in the application config directory. This assists in troubleshooting issues like memory leaks or silent decoding failures.

### PL: Funkcje i Diagnostyka
* **Logi diagnostyczne:** Wprowadzono nową opcję w interfejsie umożliwiającą zapis pełnych logów diagnostycznych (w tym wyciszonych wcześniej błędów FFmpeg i QML) do dedykowanego pliku `kvision_diagnostic.log` w katalogu konfiguracyjnym aplikacji. Pomaga to w diagnozowaniu problemów z wyciekami pamięci lub cichymi błędami dekodowania.

## [2.7.1-rc1] - 2026-08-04

### EN: Features & Bug Fixes
* **Per-NVR RTSP Transport:** Added a dedicated RTSP Transport setting (Auto/TCP/UDP) for each NVR recorder. This resolves recent connection issues over WAN/NAT by allowing users to force a specific protocol for Live View per device.
* **RTSP Transport UI Sync:** Fixed a visual bug in the viewport settings dialog and sidebar where the displayed `-rtsp_transport` FFmpeg option did not reflect the specific NVR override. The UI now accurately reads and displays the dynamically injected transport protocol.

### PL: Funkcje i Poprawki Błędów
* **Protokół RTSP per Rejestrator:** Dodano możliwość ręcznego wyboru protokołu RTSP (Auto/TCP/UDP) indywidualnie dla każdego rejestratora NVR. Rozwiązuje to ostatnie problemy z połączeniami przez WAN/NAT, umożliwiając wymuszenie protokołu dla wybranego urządzenia.
* **Synchronizacja interfejsu RTSP:** Naprawiono błąd wizualny w oknie ustawień viewportu i na pasku bocznym. Wyświetlane tam parametry FFmpeg (`-rtsp_transport`) poprawnie odzwierciedlają teraz nadpisany protokół (UDP lub TCP) przypisany do konkretnego rejestratora NVR.

## [2.7.0] - 2026-07-27

### EN: Features & Improvements
* **Hikvision Multi-Port Support:** Implemented independent port configuration for SDK, HTTP, and RTSP ports per NVR recorder, enabling seamless connection to recorders using non-standard or custom forwarded ports.
* **Settings UI/UX Enhancements:** Replaced implicit placeholder labels with permanent text headers above all port input fields in the NVR settings panel, ensuring context remains clear when fields are populated.
* **Multi-Language Support & Localization:** Updated all 22 supported languages with accurate localization strings for new port options.

### PL: Funkcje i Udoskonalenia
* **Obsługa wielu portów Hikvision:** Wdrożono niezależną konfigurację portów SDK, HTTP oraz RTSP dla każdego rejestratora NVR, co umożliwia prawidłowe połączenie z urządzeniami używającymi niestandardowych portów.
* **Udoskonalenia interfejsu ustawień NVR:** Zastąpiono znikające etykiety stałymi nagłówkami tekstowymi nad polami wprowadzania portów, co gwarantuje pełną czytelność po wpisaniu wartości.
* **Lokalizacja i wsparcie wielojęzyczne:** Zaktualizowano wszystkie 22 wspierane języki o przetłumaczone frazy dla opcji portów.

## [2.6.3] - 2026-07-08

### EN: Bug Fixes
* **Console Memory Reporting:** Enhanced the periodic memory reclaiming timer to log the exact amount of RAM (in MB) successfully returned to the operating system kernel via `malloc_trim(0)`. This message is always visible in standard console output without requiring `--verbose` mode.

### PL: Poprawki Błędów
* **Logowanie odzysku pamięci:** Ulepszono mechanizm okresowego zwalniania pamięci, dodając precyzyjną informację o dokładnej ilości pamięci RAM (w MB) pomyślnie zwróconej do jądra systemu za pomocą `malloc_trim(0)`. Komunikat ten jest zawsze widoczny na konsoli, również w trybie normalnym bez konieczności uruchamiania z flagą `--verbose`.

## [2.6.2] - 2026-07-08

### EN: Bug Fixes
* **Reduced Log Spam:** Suppressed repetitive QML/JS warnings, TypeErrors, and video packet decoding errors (e.g. "Unable send packet to decoder: Invalid data found...") from default output. These diagnostic logs are now only visible when running with `--verbose`.
* **Periodic Memory Reclaiming:** Added a background timer that runs once every hour to perform garbage collection and call `malloc_trim(0)`, releasing any unused heap memory back to the Linux kernel.

### PL: Poprawki Błędów
* **Ograniczenie hałasu w logach:** Wyciszono uciążliwe i powtarzające się błędy silnika QML (np. TypeError) oraz błędy dekodowania pakietów wideo ze standardowego wyjścia. Te komunikaty diagnostyczne są teraz wypisywane tylko przy uruchomieniu z parametrem `--verbose`.
* **Okresowe zwalnianie pamięci:** Dodano działający w tle zegar, który raz na godzinę wymusza odśmiecanie pamięci oraz wywołuje `malloc_trim(0)`, zwracając wszelkie nieużywane zasoby pamięci podręcznej sterty z powrotem do jądra systemu Linux.

## [2.6.1] - 2026-07-07

### EN: Bug Fixes
* **Fixed GPU Driver Memory Leak (NVIDIA/GLX):** Resolved a critical memory leak within the graphics driver stack (primarily affecting NVIDIA) by ensuring that the previous GLX texture image binding is explicitly released via `glXReleaseTexImageEXT` before drawing the next frame onto the X11 pixmap.
* **Thread Count Optimization:** Restricted FFmpeg decoding to a single thread per stream by default (setting `thread_count = 1` instead of `0` / auto-detect), preventing CPU thread explosion (e.g., 24 threads per camera on AMD Ryzen 9 24-core CPUs) and drastically reducing overall RAM usage and system context switching overhead.

### PL: Poprawki Błędów
* **Eliminacja wycieku pamięci w dekoderze (NVIDIA/GLX):** Naprawiono krytyczny wyciek pamięci na poziomie sterownika graficznego (szczególnie NVIDIA), powodowany brakiem zwalniania powiązania tekstury GLX (`glXReleaseTexImageEXT`) przed aktualizacją pixmapy X11 nową klatką wideo.
* **Ograniczenie liczby wątków dekodowania:** Ustawiono domyślną liczbę wątków dekodera FFmpeg na `1` dla każdego strumienia (zamiast `0` czyli auto-wykrywania), zapobiegając eksplozji wątków (np. 24 wątki na kamerę na 24-rdzeniowych procesorach AMD Ryzen 9) i drastycznie zmniejszając zużycie pamięci RAM oraz narzut przełączania kontekstu.

## [2.6.0] - 2026-07-03

### EN: New Features
* **Localization Expansion:** KVision is now fully localized into 20 new AI-translated languages, bringing the total number of supported languages to 22 (English, Polish, and 20 new languages). Both the entire application interface (UI) and the complete user manuals have been translated.
  * **Supported Languages:** Arabic (ar), Bulgarian (bg), Czech (cs), Danish (da), German (de), Greek (el), Spanish (es), Finnish (fi), French (fr), Hungarian (hu), Italian (it), Dutch (nl), Norwegian (no), Portuguese (pt), Romanian (ro), Slovak (sk), Swedish (sv), Turkish (tr), Ukrainian (uk), and Chinese (zh_CN).
* **Viewport Quick Playback documentation:** Added comprehensive documentation explaining the circular arrow overlay button (Miniplayer) and its detailed features in all 22 user manuals.

### PL: Nowe Funkcje
* **Rozszerzenie Lokalizacji:** KVision został w pełni przetłumaczony na 20 nowych języków wspomaganych przez AI, co daje łącznie 22 obsługiwane języki (angielski, polski oraz 20 nowych). Przetłumaczono zarówno cały interfejs aplikacji (UI), jak i pełne pliki instrukcji użytkownika.
  * **Obsługiwane języki:** arabski (ar), bułgarski (bg), czeski (cs), duński (da), niemiecki (de), grecki (el), hiszpański (es), fiński (fi), francuski (fr), węgierski (hu), włoski (it), holenderski (nl), norweski (no), portugalski (pt), rumuński (ro), słowacki (sk), szwedzki (sv), turecki (tr), ukraiński (uk) oraz chiński uproszczony (zh_CN).
* **Dokumentacja szybkiego podglądu:** Dodano szczegółowy opis nowej ikony szybkiego podglądu wstecz (Mini-odtwarzacza) oraz jej działania we wszystkich 22 plikach instrukcji użytkownika.

---

## [2.5.0] - 2026-07-03

### EN: New Features
* **Pan Zoom:** Added the ability to freely pan the zoomed-in video (Live, Mini-player, Archive) by holding down the middle mouse button (scroll wheel) and dragging the cursor.
* **Proportional Zoom Selection:** Introduced the `Shift` shortcut. Holding down the `Shift` key while drawing a zoom rectangle forces the selection to lock into a 16:9 aspect ratio, strictly constrained to the viewport boundaries.
* **Enforced Window Positioning:** Completely replaced the legacy window geometry saving mechanisms due to unresolvable multi-monitor projection issues in Qt. The application (both the main window and auxiliary windows) now strictly enforces launching centered on the primary monitor at 90% of its resolution, ensuring stability and predictability across all setups.
* **Localization Refactoring:** Replaced all hardcoded Polish and English strings embedded in the source code (`qsTr`, `tr`). Over 500 unique strings have been refactored into `LNG_XXXXX` identifiers, securely mapped via an improved `.ts`/`.qm` file system.
* **English-only CLI:** Command-line interface options and `--help` parameters are now permanently in English to prevent issues with delayed localization engine initialization.

### EN: Bug Fixes
* **Archive Aspect Ratio:** Fixed an issue where the aspect ratio of the video was distorted in the Archive player viewport. The `HikvisionArchivePlayer` component now correctly renders the original frame preserving its natural aspect ratio (letterboxing), instead of stretching the video to fit the UI boundaries.
* **Demuxer Memory Leaks:** Improved the object cleanup logic in the `QmlAVPlayer::stop()` routine, preventing "zombie" demuxer instances from accumulating in the background.
* **writeSetting Fix:** Added the missing implementation of the `writeSetting` method in the `Context` class, eliminating `TypeError`s and QML execution interruptions during settings migrations.

---

### PL: Nowe Funkcje
* **Przesuwanie powiększenia (Pan Zoom):** Dodano możliwość swobodnego przesuwania przybliżonego obrazu (Live, Mini-odtwarzacz, Archiwum) poprzez przytrzymanie wciśniętego środkowego przycisku myszy (kółka) i przesuwanie kursorem.
* **Proporcjonalne zaznaczanie powiększenia:** Wprowadzono skrót klawiszowy `Shift`. Trzymając wciśnięty klawisz `Shift` podczas rysowania prostokąta powiększenia (Lupka), zaznaczenie wymusza zablokowanie proporcji ekranu do 16:9, ograniczając ramkę do granic viewportu.
* **Wymuszone pozycjonowanie okien:** Zrezygnowano całkowicie z zapisywania geometrii okien po napotkaniu nieodwracalnych problemów Qt z poprawnym rzutowaniem na ekrany wielomonitorowe. Zamiast tego, aplikacja (zarówno okno główne, jak i okna pomocnicze) wymusza teraz otwieranie wyśrodkowane na głównym monitorze, w proporcjach 90% jego rozdzielczości, zapewniając stabilność i przewidywalność działania na każdym stanowisku.
* **Refaktoryzacja systemu tłumaczeń (Lokalizacja):** Zlikwidowano wszystkie sztywne polskie i angielskie teksty osadzone w kodzie źródłowym (`qsTr`, `tr`). Ponad 500 unikalnych ciągów zastąpiono jednolitymi identyfikatorami w formacie `LNG_XXXXX`, które są bezpiecznie mapowane przez ulepszony system plików `.ts`/`.qm`.
* **Wymuszony angielski w wierszu poleceń (CLI):** Opcje i parametry `--help` zostały zangielszczone na stałe, by uniknąć problemów z opóźnioną inicjalizacją mechanizmów lokalizacyjnych.

### PL: Poprawki
* **Zachowanie proporcji obrazu w Archiwum:** Naprawiono błąd zniekształcania proporcji obrazu w viewporcie odtwarzacza Archiwum. Komponent `HikvisionArchivePlayer` renderuje teraz oryginalną klatkę zachowując jej naturalny aspekt (dodając czarne paski), zamiast rozciągać wideo do wielkości okienka w interfejsie.
* **Wycieki pamięci Demuxerów:** Poprawiono logikę oczyszczania obiektów (cleanup) w procesie `QmlAVPlayer::stop()`, co zapobiega tworzeniu się "zombie" instancji demuxerów w tle.
* **Naprawa błędu writeSetting:** Dodano brakującą implementację metody `writeSetting` w klasie `Context`, co eliminuje błędy `TypeError` i przerywanie wykonywania kodu w QML przy migracjach ustawień.
