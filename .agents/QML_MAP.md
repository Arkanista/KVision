# KVision QML File Map & Section Landmarks

> **Agent token-saving guide:** Check this map first before reading or grepping across the 50 QML/JS files (~44,130 lines total). Line landmarks are approximate anchors verified as of `src/` layout on 2026-12-29.

---

## 1. "Where Is X?" Quick Lookup

| UI Element / Feature | Primary File | Anchor / Notes |
| :--- | :--- | :--- |
| Main top bar (KVision dock style) | [`src/MainTopBarDock.qml`](../src/MainTopBarDock.qml) | Centered stepped `Shape` dock; views via `TopBarViewsArea` |
| Main top bar (Cloud full-width style) | [`src/MainTopBarFullWidth.qml`](../src/MainTopBarFullWidth.qml) | Full-width `RowLayout`; `"..."` overflow menu (`moreMenu`, `menuManualBtn` / `LNG_01163`, 3×3 grid selector) |
| Archive top bar (KVision dock style) | [`src/ArchiveTopBarDock.qml`](../src/ArchiveTopBarDock.qml) | Dock variant loaded via `Theme.topBarArchiveComponent` |
| Archive top bar (Cloud full-width style) | [`src/ArchiveTopBarFullWidth.qml`](../src/ArchiveTopBarFullWidth.qml) | Full-width variant loaded via `Theme.topBarArchiveComponent` |
| Recorders list & drag-and-drop reorder | [`src/NvrSettingsPanel.qml`](../src/NvrSettingsPanel.qml) | `recordersDragWrapper`, `recorderDragState` push-aside animation, `toggleAllThumbnailsBtn`, add/edit form |
| Single recorder card & `"..."` menu | [`src/RecorderCard.qml`](../src/RecorderCard.qml) | Drag grip + `Translate`, `toggleThumbsBtn`, auto-sized `moreMenu`, facts chips, animated `thumbContainer`/`thumbGrid` |
| Standalone Layout & Grid Tools window | [`src/ToolsWindow.qml`](../src/ToolsWindow.qml) | Window size, Video Fit (global & 2×2 viewport override), per-layout GPU/CPU, grid division, merge/split, ratio |
| Viewport Settings dialog | [`src/ViewportSettingsDialog.qml`](../src/ViewportSettingsDialog.qml) | Stream URLs, FFmpeg options, ignore-global checkbox, 2×2 Video Fit selector |
| Live tile right-click context menu | [`src/ViewportsLayout.qml`](../src/ViewportsLayout.qml) | `id: contextMenu` (`L1522–L1576`); `swapViewports`/`mergeCells`/`splitAt` (`L3088–L3260`) |
| PTZ D-pad overlay | [`src/Player.qml`](../src/Player.qml) | PTZ helpers (`L286`), draggable D-pad UI (`L2966`) |
| Quick Playback in-tile overlay | [`src/Player.qml`](../src/Player.qml) | `quickPlaybackPlayerLoader` (`L1544`), `quickPlaybackControlsPanel` (`L3268`) |
| Settings window sidebar & all 13 pages | [`src/OptionsPanel.qml`](../src/OptionsPanel.qml) | Sidebar (`L1006–L1250`), `pagesStack` (`L1253+`); see Section 3 below |
| Theme presets & tokens | [`ThemePresets.js`](../src/imports/CCTV_Viewer/Themes/ThemePresets.js) / [`Theme.qml`](../src/imports/CCTV_Viewer/Themes/Theme.qml) | `default`, `kvision-grey`, `kvision-light`, `cloud-dark`, `cloud-light` |
| Top bar SVG icons | [`TopBarIcons.js`](../src/imports/CCTV_Viewer/Themes/TopBarIcons.js) | Minimal/filled icon packs (`fullscreen`, `newWindow`, `layoutTools`, `instructions`, etc.) |
| Compact QtQuickControls2 overrides | [`src/imports/CCTV_Viewer/Themes/Compact/`](../src/imports/CCTV_Viewer/Themes/Compact/) | `Button`, `CheckBox`, `Frame`, `GroupBox`, `Switch`, `TextField`, `ToolTip` |
| Archive timeline, calendar & sidebar | [`src/PlaybackWindow.qml`](../src/PlaybackWindow.qml) | `calendarPopup` (`L1981`), `sidebarPanel` (`L2433`), `calendarButton` (`L4268`), `timeline` (`L4729`) |
| Batch archive download modal | [`src/DownloadDialog.qml`](../src/DownloadDialog.qml) | Multi-camera export queue & `HikvisionDownloader` progress |
| Camera search / rename / NVR cameras | [`CameraSearchWindow.qml`](../src/CameraSearchWindow.qml) / [`CameraRenameWindow.qml`](../src/CameraRenameWindow.qml) / [`NvrCamerasWindow.qml`](../src/NvrCamerasWindow.qml) | Separate utility windows |
| System stats overlay | [`src/RootWindow.qml`](../src/RootWindow.qml) | Dual-line CPU/GPU/VRAM/NET overlay |

---

## 2. Complete Catalog of All 50 QML & JS Files

### Primary & Utility Windows
| File | Lines | Purpose |
| :--- | ---: | :--- |
| [`src/RootWindow.qml`](../src/RootWindow.qml) | ~5,175 | Main application window, settings sync, loaders, window placement, stats overlay, IPC hooks |
| [`src/AuxiliaryWindow.qml`](../src/AuxiliaryWindow.qml) | ~747 | Multi-monitor auxiliary camera window (`--auxiliary`) |
| [`src/PlaybackWindow.qml`](../src/PlaybackWindow.qml) | ~5,403 | Archive playback window, calendar, channel sidebar, 24h gliding timeline, live scrubbing, motion markers |
| [`src/TimelineGlide.qml`](../src/TimelineGlide.qml) | ~104 | Pure QtQuick 2.12 inertia, smooth zoom, and edge auto-pan controller for the Archive timeline |
| [`src/QuickPlaybackBar.qml`](../src/QuickPlaybackBar.qml) | ~490 | Floating, vertically draggable 30-minute Quick Playback bar extracted from `Player.qml` (timeline Canvas, motion lane, editable time input, Archive/Download/speed/close controls) |
| [`src/ToolsWindow.qml`](../src/ToolsWindow.qml) | ~647 | Standalone Layout & Grid Tools window (`width: 560`, `minimumWidth: 500`) |
| [`src/NvrCamerasWindow.qml`](../src/NvrCamerasWindow.qml) | ~1,899 | Per-recorder camera management (thumbnails, enable/disable, PTZ, video fit, rename) |
| [`src/CameraSearchWindow.qml`](../src/CameraSearchWindow.qml) | ~648 | Global camera search & quick jump/assign window |
| [`src/CameraRenameWindow.qml`](../src/CameraRenameWindow.qml) | ~274 | Camera rename dialog |
| [`src/InstructionsWindow.qml`](../src/InstructionsWindow.qml) | ~329 | Built-in user manual window |

### Top Bars & View Navigation
| File | Lines | Purpose |
| :--- | ---: | :--- |
| [`src/MainTopBarDock.qml`](../src/MainTopBarDock.qml) | ~465 | KVision centered stepped dock main top bar |
| [`src/MainTopBarFullWidth.qml`](../src/MainTopBarFullWidth.qml) | ~476 | Cloud full-width main top bar with auto-sized `moreMenu` (`"..."`) & 3×3 grid selector |
| [`src/ArchiveTopBarDock.qml`](../src/ArchiveTopBarDock.qml) | ~224 | KVision dock archive top bar |
| [`src/ArchiveTopBarFullWidth.qml`](../src/ArchiveTopBarFullWidth.qml) | ~225 | Cloud full-width archive top bar |
| [`src/TopBarToolButton.qml`](../src/TopBarToolButton.qml) | ~212 | Shared top bar icon/label button with hover/active/pulse states |
| [`src/TopBarViewsArea.qml`](../src/TopBarViewsArea.qml) | ~548 | Scrollable/flowing layout view pills & group tabs area in top bar |
| [`src/TopBarViewDelegate.qml`](../src/TopBarViewDelegate.qml) | ~473 | Individual view/group tab delegate inside `TopBarViewsArea` |
| [`src/TopBarViewButton.qml`](../src/TopBarViewButton.qml) | ~139 | Reusable view selector pill/tab button |
| [`src/ViewGroupsPanel.qml`](../src/ViewGroupsPanel.qml) | ~1,539 | Layout groups manager (embedded in `OptionsPanel` Page 4) |

### Settings & Recorders
| File | Lines | Purpose |
| :--- | ---: | :--- |
| [`src/OptionsPanel.qml`](../src/OptionsPanel.qml) | ~7,619 | Main Settings window with left navigation sidebar & 13-page `StackLayout` |
| [`src/NvrSettingsPanel.qml`](../src/NvrSettingsPanel.qml) | ~1,551 | Recorders list, push-aside drag reorder, global thumbnail collapse toggle, add/edit form |
| [`src/RecorderCard.qml`](../src/RecorderCard.qml) | ~678 | Single recorder block, drag handle, per-recorder thumbnail chevron, auto-sized `moreMenu` |
| [`src/ReorderableViewRow.qml`](../src/ReorderableViewRow.qml) | ~576 | Reorderable row delegate for layout views in OptionsPanel Page 3 |
| [`src/SettingsButton.qml`](../src/SettingsButton.qml) | ~198 | Unified themed button (`primary`/`accentTint`/`secondary`/`ghost`/`toggle`/`ok`/`warn`/`danger`) |
| [`src/SettingsCard.qml`](../src/SettingsCard.qml) | ~47 | Unified themed section card container |
| [`src/SettingsNavButton.qml`](../src/SettingsNavButton.qml) | ~156 | Left sidebar navigation item in `OptionsPanel` |
| [`src/StyledScrollBar.qml`](../src/StyledScrollBar.qml) | ~39 | Themed vertical scrollbar for `ScrollView` containers |

### Live Grid & Video
| File | Lines | Purpose |
| :--- | ---: | :--- |
| [`src/ViewportsLayout.qml`](../src/ViewportsLayout.qml) | ~3,274 | Camera matrix container, drag-swap, cell merge/split, right-click `contextMenu` |
| [`src/Player.qml`](../src/Player.qml) | ~3,914 | Individual camera tile (dual `QmlAVPlayer`, `HikvisionPlayer`, OSD, zoom, PTZ, Quick Playback with live scrubbing preview) |
| [`src/ViewportSettingsDialog.qml`](../src/ViewportSettingsDialog.qml) | ~434 | Per-viewport stream URLs, FFmpeg options, 2×2 Video Fit modal |

### Modals, Dialogs & Helpers
| File | Lines | Purpose |
| :--- | ---: | :--- |
| [`src/DownloadDialog.qml`](../src/DownloadDialog.qml) | ~2,081 | Batch archive clip export modal |
| [`src/NvrStatusDialog.qml`](../src/NvrStatusDialog.qml) | ~343 | NVR health/diagnostic report dialog |
| [`src/ConfirmDialog.qml`](../src/ConfirmDialog.qml) | ~150 | Reusable themed confirmation dialog |
| [`src/DialogHeaderBar.qml`](../src/DialogHeaderBar.qml) | ~105 | Reusable modal dialog header bar with icon badge, title/subtitle, and close button |
| [`src/SnapshotSavedDialog.qml`](../src/SnapshotSavedDialog.qml) | ~154 | Snapshot saved confirmation modal |
| [`src/SingleInstanceWarning.qml`](../src/SingleInstanceWarning.qml) | ~122 | Single-instance warning modal |
| [`src/AuxiliaryLimitWarning.qml`](../src/AuxiliaryLimitWarning.qml) | ~122 | Auxiliary window limit warning modal |
| [`src/CctvButton.qml`](../src/CctvButton.qml) | ~83 | Legacy themed button helper |
| [`src/CursorShape.qml`](../src/CursorShape.qml) | ~64 | Cursor shape helper |

### Theme Engine, Compact Controls & JS Utils
| File | Lines | Purpose |
| :--- | ---: | :--- |
| [`src/imports/CCTV_Viewer/Themes/Theme.qml`](../src/imports/CCTV_Viewer/Themes/Theme.qml) | ~545 | `Theme` singleton exposing resolved color/font/metric/layout properties |
| [`src/imports/CCTV_Viewer/Themes/ThemePresets.js`](../src/imports/CCTV_Viewer/Themes/ThemePresets.js) | ~1,782 | All 5 theme specs (`default`, `kvision-grey`, `kvision-light`, `cloud-dark`, `cloud-light`) |
| [`src/imports/CCTV_Viewer/Themes/TopBarIcons.js`](../src/imports/CCTV_Viewer/Themes/TopBarIcons.js) | ~98 | SVG icon URI generator (`minimal` vs default packs) |
| [`src/imports/CCTV_Viewer/Themes/ThemeIcon.qml`](../src/imports/CCTV_Viewer/Themes/ThemeIcon.qml) | ~58 | Reusable themed SVG icon item |
| [`src/imports/CCTV_Viewer/Themes/ThemedWindow.qml`](../src/imports/CCTV_Viewer/Themes/ThemedWindow.qml) | ~30 | Base themed `ApplicationWindow` |
| [`src/imports/CCTV_Viewer/Themes/Compact.qml`](../src/imports/CCTV_Viewer/Themes/Compact.qml) | ~15 | Compact style spacing/tooltip constants singleton |
| [`Compact/Button.qml`](../src/imports/CCTV_Viewer/Themes/Compact/Button.qml) | ~82 | Themed QQC2 `Button` |
| [`Compact/CheckBox.qml`](../src/imports/CCTV_Viewer/Themes/Compact/CheckBox.qml) | ~103 | Themed QQC2 `CheckBox` |
| [`Compact/Frame.qml`](../src/imports/CCTV_Viewer/Themes/Compact/Frame.qml) | ~58 | Themed QQC2 `Frame` |
| [`Compact/GroupBox.qml`](../src/imports/CCTV_Viewer/Themes/Compact/GroupBox.qml) | ~78 | Themed QQC2 `GroupBox` |
| [`Compact/Switch.qml`](../src/imports/CCTV_Viewer/Themes/Compact/Switch.qml) | ~61 | Themed QQC2 `Switch` |
| [`Compact/TextField.qml`](../src/imports/CCTV_Viewer/Themes/Compact/TextField.qml) | ~93 | Themed QQC2 `TextField` (theme selection colors, I-beam cursor, `selectByMouse: true`) |
| [`Compact/TextArea.qml`](../src/imports/CCTV_Viewer/Themes/Compact/TextArea.qml) | ~57 | Themed QQC2 `TextArea` (theme selection colors, I-beam cursor, `selectByMouse: true`) |
| [`Compact/ToolTip.qml`](../src/imports/CCTV_Viewer/Themes/Compact/ToolTip.qml) | ~80 | Themed QQC2 `ToolTip` |
| [`src/imports/CCTV_Viewer/Utils/utils.js`](../src/imports/CCTV_Viewer/Utils/utils.js) | ~128 | Shared JS helpers (`currentLayout`, `currentModel`, `parseOptions`, `stringifyOptions`, etc.) |
| [`src/imports/CCTV_Viewer/Utils/HostUtils.js`](../src/imports/CCTV_Viewer/Utils/HostUtils.js) | ~75 | Shared `.pragma library` host normalization & `hikvision://` viewport URL rewriting helpers (`normalizeHost`, `normalizeHostKey`, `rewriteLayoutViewportUrls`, `rewriteCustomLayoutsRecorderIp`) |

---

## 3. Internal Section Maps (Large QML Files)

### `src/OptionsPanel.qml` (~7,619 lines)
* **L1006–L1250**: Left sidebar navigation (`ScrollView`, `pageIndex` buttons)
* **L1253**: `StackLayout { id: pagesStack }`
  * **Page 0 (`L1269`)**: Viewport settings (`page0ScrollView`) — streams (`L1320`), channel options (`L1359`)
  * **Page 1 (`L1475`)**: Tools & Layout Options (`page1ScrollView`) — division (`L1509`), ratio (`L1645`), grid ops (`L1702`)
  * **Page 2 (`L1727`)**: Recorders (`page2ScrollView`) — embeds `NvrSettingsPanel` (`L1756`)
  * **Page 3 (`L1769`)**: Presets & Views (`page3ScrollView`) — NVR layouts (`L1842`), user layouts (`L1922`), recorder views (`L1977`)
  * **Page 4 (`L2023`)**: Layout Groups Manager (`pageGroupsScrollView`) — embeds `ViewGroupsPanel`
  * **Page 5 (`L2056`)**: General Settings (`page4ScrollView`) — language, windows, paths, diagnostics, updates, keep-awake/autostart
  * **Page 6 (`L3123`)**: User Interface Settings (`pageUiSettingsScrollView`) — badges, top bar, context menu, hover icons
  * **Page 7 (`L4144`)**: Import / Export (`pageImportExportScrollView`) — export (`L4216`), import (`L4257`), backups (`L4304`)
  * **Page 8 (`L4344`)**: Changelog (`page5ScrollView`)
  * **Page 9 (`L4443`)**: Decoding & Quality (`pageDecodingScrollView`, `decodingPageLayout` `L4455`) — CPU/GPU (`L4469`), performance (`L4817`), stream mode (`L4914`)
  * **Page 10 (`L4955`)**: Remote Control & Audit Logs (`pageRemoteScrollView`, `remotePageCol` `L4967`) — `auditBadgeBg`/`auditBadgeBorder`, server (`L5242`), IP access (`L5384`), certs (`L5637`), audit log (`L5934`)
  * **Page 11 (`L6112`)**: About & Credits (`pageAboutScrollView`, `aboutCreditsCol` `L6249`)
  * **Page 12 (`L6690`)**: Color Themes & Top Bar Behavior (`pageColorThemesScrollView`) — desktop theme (`L6717`), WebUI theme (`L7045`)
* **L7250+**: Confirmation dialogs (`ConfirmDialog` instances)

### `src/RootWindow.qml` (~5,175 lines)
* **L727–L920**: Remote settings (`loadRemoteSettings`, `saveRemoteStationName`, `saveRemoteAccessPolicy`, `saveRemoteFormDraft`), `saveAuxiliaryLayoutIndex`
* **L1597–L1875**: `loadGeneralSettings` (`L1597`), `loadViewSettings` (`L1794`), `loadViewportSettings` (`L1872`)
* **L2722–L2985**: Window openers (`toggleFullScreen`, `openAuxiliaryWindow`, `openPlaybackWindow`, `openDownloadDialog`, `openNvrCamerasWindow`, `openCameraRenameWindow`, `cameraSearchWindowComponent`, `openCameraSearchWindow`)
* **L3221**: `topBarLoader` (`Theme.topBarMainComponent`)
* **L3722–L3905**: `saveGeometry`, `optionsPanelLoader` (`L3736`), `upsertRecorderLayout` (`L3777`), `showRecorderView` (`L3872`), `restoreRecorderLayout` (`L3886`), `flushSettingsToDisk` (`L3901`)
* **L4069–L4075**: `nvrStatusDialog`, `toolsWindow`
* **L5097–L5110**: `playbackWindowLoader`, `showMonitorIdentify`

### `src/PlaybackWindow.qml` (~5,346 lines)
* **L1981**: `calendarPopup`
* **L2433**: `sidebarPanel` (recorder/camera tree with retention/motion badges)
* **L4268**: `calendarButton`
* **L4729**: `timeline` (draggable 24h timeline bar with motion markers)

### `src/Player.qml` (~3,868 lines)
* **L286**: PTZ control functions (`HikvisionManager.ptzMove`)
* **L892**: `hikPlayerSettings`
* **L1505**: `hikPlayerLoader` (encrypted live SDK stream)
* **L1522–L1544**: `quickPlaybackPlayerComponent` & `quickPlaybackPlayerLoader`
* **L1759 / L1835**: `qmlAvPlayer1` / `qmlAvPlayer2` (dual RTSP FFmpeg players)
* **L2532–L2730**: `actionBarContainer`, `actionBarRow`, `quickPlaybackToggleBadge`
* **L2966**: PTZ D-pad overlay
* **L3268–L3595**: `quickPlaybackControlsPanel` & `quickPlaybackTimer`

### `src/ViewportsLayout.qml` (~3,274 lines)
* **L1522–L1576**: Right-click `contextMenu` (`contextMenuBg`, `contextMenuColumn`)
* **L3088–L3260**: `swapViewports` (`L3088`), `mergeCells` (`L3140`), `mergeAt` (`L3223`), `splitAt` (`L3242`)
* **L3268**: `viewportSettingsDialog` instantiation

### `src/NvrSettingsPanel.qml` (~1,551 lines)
* Top properties & thumbnail collapse persistence (`thumbnailsCollapsedDefault`, `collapsedThumbnailsMap`, `hasAnyRecorderWithCameras`, `allThumbnailsCollapsed`, `loadThumbnailCollapseState`, `saveThumbnailCollapseState`, `toggleRecorderThumbnailsCollapsed`, `toggleAllThumbnailsCollapsed`, `migrateCollapsedThumbnailIp`, `removeCollapsedThumbnailIp`)
* Connections (`ThumbnailProvider`, `rootWindow`, `layoutsCollectionModel`, `HikvisionManager`)
* Header `RowLayout` with `toggleAllThumbnailsBtn` (`LNG_01159`–`LNG_01162`) and `addRecorderHeaderBtn`
* `recordersDragWrapper`: `recorderDragState` (monotonic snapshot-based push-aside drag), `recorderDropPlaceholder`, `recordersListCol` + `recordersRepeater`
* `formCard`: responsive add/edit recorder form (side-by-side when wide, top when narrow)
* `deleteConfirmDialog1` / `deleteConfirmDialog2`

### `src/RecorderCard.qml` (~678 lines)
* Root properties & `Translate { y: root.dragOffsetY }` with `Behavior on y`
* Drag grip handle (`dragGripHandle` / `dragGripMouse`) passing `root.y`
* Header `RowLayout`: name/IP, `viewBtn`, `editBtn`, `toggleThumbsBtn` (rotating chevron, `LNG_01159`/`LNG_01160`), `moreBtn` + auto-sized `moreMenu` (`width: Math.min(460, Math.max(280, ...))`)
* Facts chips row (`status`, `cameras`, `encrypted`, `thumbnailProgress`) & NVR error list
* Collapsible animated `thumbContainer` + `thumbGrid` (`columns: root.tileColumns`, up to 2 rows, `allCamsBtn`)
