# KVision Theming & Layout Authoring Guide

This guide documents KVision's centralized Theme & Layout Engine introduced on `feat/theme-support`. Every visual aspect of the application — colors, **badge/pill border colors and widths**, **SVG icon colors**, typography, corner radii, control heights, structural dimensions, and **top bar style/overlap behavior** — is driven by a single declarative preset definition.

---

## 1. Architecture Overview

### Built-in Themes
- **`"default"` — KVision Dark**: Original deep navy-slate palette with cyan/orange accents and centered stepped dock bar (`overlay`).
- **`"kvision-grey"` — KVision Grey**: Balanced intermediate neutral mid-gray palette with softened borders and teal/amber accents.
- **`"kvision-light"` — KVision Light**: Bright white/light-slate palette with darkened high-contrast inks, borders, icons, and accents. Video overlays (`osd`) remain light-on-dark so captions over camera feeds stay legible.
- **`"cloud-dark"` — Cloud Dark**: Neutral achromatic dark-gray palette inspired by `cloudit24/KVision`, with calm monochrome icons, sky-blue (`#57c0e6`) accent, left-aligned flat tab views, and full-width `push` top bar.
- **`"cloud-light"` — Cloud Light**: Neutral achromatic light-gray palette inspired by `cloudit24/KVision`, with calm monochrome icons, deep sky-blue (`#005e8f`) accent, left-aligned flat tab views, and full-width `push` top bar. Video overlays (`osd`) stay light-on-dark.

### Settings UI
All theme controls live under **Settings → User Interface → Color Themes** (nested sub-tab `btnColorThemes`, `pagesStack` index `12`):
- **Desktop UI Theme** (`[View]/theme`)
- **WebUI Theme** (`[View]/webUiTheme`, `"follow"` or any registered theme ID)
- **Live Palette Preview** swatch row
- **Top Bar Display Mode** (`[View]/topBarOverlapMode`: `"theme"` | `"overlay"` | `"push"`, applying consistently across `RootWindow`, `AuxiliaryWindow`, and `PlaybackWindow`).

### WebUI Theme Propagation (`src/remote.html`)
`ThemePresets.js` is the single source of truth for both desktop QML and the LAN WebUI:
- `toWebUiTokens(themeId)` converts any resolved theme into flat CSS-variable tokens (`--bg`, `--card`, `--ctrl`, `--input-bg`, `--border`, `--text`, `--muted`, `--accent`, `--warn`, `--ok`, `--err`, `--info`, `--chart-*`, `--backdrop`, `--shadow`, radii).
- `RootWindow.qml` includes `theme`, `webUiTheme`, `effectiveWebUiTheme`, `availableThemes`, `webUiThemeTokens`, and `allWebUiThemeTokens` in `RemoteControl.setStatus(...)`, and handles `set-theme`, `set-webui-theme`, and `top-bar-overlap-mode` commands.
- `src/remote.html` applies tokens immediately via `applyWebUiTheme()`, caches them in `localStorage` (`kvision_webui_theme_tokens`) to avoid a flash of the wrong theme on reload, sets `data-theme-mode="light"|"dark"`, and reads live CSS variables inside `renderStatsCharts()` / `drawChartGrid()`.

```text
src/imports/CCTV_Viewer/Themes/
├── qmldir              # Registers Compact, Theme, ThemeIcon, ThemedWindow
├── ThemePresets.js     # Declarative theme registry, DEFAULT_THEME, deepMerge(), resolveTheme()
├── TopBarIcons.js      # .pragma library SVG icon URI provider switched by topBar.iconPack ("classic" vs "minimal")
├── Theme.qml           # Singleton exposing flat typed readonly tokens + resolveRole() + helpers + persistence
├── ThemeIcon.qml       # Reusable SVG icon (static .svg + optional ColorOverlay OR inline svgBody)
├── ThemedWindow.qml    # ApplicationWindow base with reactive Qt Quick Controls 2 palette
├── Compact.qml         # Bridges legacy Compact.* metrics to Theme.*
└── Compact/            # Styled Qt Quick Controls 2 templates bound to Theme.*
    ├── Button.qml
    ├── CheckBox.qml
    ├── Frame.qml
    ├── GroupBox.qml
    ├── TextField.qml
    └── ToolTip.qml

Modular themed UI components (`src/`):
├── SettingsNavButton.qml     # Sidebar nav button (indentLevel 0/1/2, running badge, role-based colors)
├── SettingsCard.qml          # Reusable GroupBox card with optional headerExtra Component
├── SettingsButton.qml        # Standardized action/toggle button bound to Theme.settingsButtonFontSize & role colors
├── TopBarToolButton.qml      # HiDPI top bar icon/label button with update dot/glow & error pulse
├── MainTopBarDock.qml        # Centered stepped Shape main top bar (loaded via Theme.topBarMainComponent)
├── MainTopBarFullWidth.qml   # Full-width native RowLayout main top bar (loaded via Theme.topBarMainComponent)
├── ArchiveTopBarDock.qml     # Centered archive top bar (loaded via Theme.topBarArchiveComponent)
└── ArchiveTopBarFullWidth.qml# Full-width native RowLayout archive top bar (loaded via Theme.topBarArchiveComponent)
```

### Runtime & Multi-Process Sync Flow
1. Active theme ID is persisted under `[View]` → `theme` in `KVision.conf` / `KVision.ini` (default: `"default"`).
2. Top bar overlap mode override is persisted under `[View]` → `topBarOverlapMode` (`"theme"` | `"overlay"` | `"push"`, default: `"theme"`).
3. When a user switches the theme in **Settings → User Interface → Theme & Appearance**:
   - `Theme.setTheme(id)` validates the ID via `ThemePresets.normalizeThemeId()`, updates `Theme.currentThemeId`, and writes `[View]/theme`.
   - Every QML binding referencing `Theme.*` updates live without restarting KVision.
   - `InstructionsWindow.qml` re-renders its RichText/HTML/base64-SVG manual on `Theme.currentThemeIdChanged`.
   - Auxiliary processes (`--auxiliary`) listen to `Context.configFileChanged` and call `Theme.reloadFromConfig()` so multi-monitor setups stay synchronized in real time.

---

## 2. How to Add a New Theme (Step-by-Step)

1. Open [src/imports/CCTV_Viewer/Themes/ThemePresets.js](../src/imports/CCTV_Viewer/Themes/ThemePresets.js).
2. Define a new preset object containing **only the keys you want to override** — `resolveTheme()` automatically deep-merges your object on top of `DEFAULT_THEME`.
   ```javascript
   var MY_GRAY_THEME = {
       id: "neutral-gray",
       name: "Neutral Gray",
       isDark: true,
       palette: {
           bgWindow: "#1f1f1f",
           accent: "#57c0e6"
       },
       badges: {
           viewStyle: "tab",
           viewBorderWidth: 0
       },
       topBar: {
           style: "fullwidth",
           defaultOverlapMode: "push",
           viewsAlignment: "left"
       }
   };
   ```
3. Register it in `THEMES` and `THEME_ORDER`:
   ```javascript
   var THEMES = {
       "default": DEFAULT_THEME,
       "neutral-gray": MY_GRAY_THEME
   };

   var THEME_ORDER = ["default", "neutral-gray"];
   ```
4. Rebuild (`cmake --build build -j$(nproc)`). Your theme immediately appears in **Settings → User Interface → UI Theme** (`Theme.availableThemes`).
5. *(Optional)* To localize the display name, use a translation key and resolve it when rendering `optionsThemeCombo` in `OptionsPanel.qml`.

> [!IMPORTANT]
> **Qt 5.12–5.15 `qmlcachegen` Compatibility**: Keep `ThemePresets.js` strictly **ES5-compatible**! Do **not** use object spread (`{...base}`), optional chaining (`?.`), nullish coalescing (`??`), or `let`/`const` arrow functions. Always check `Object.prototype.hasOwnProperty.call(...)`.

---

## 3. Complete Token Reference

All keys below live inside `DEFAULT_THEME` in `ThemePresets.js` and are exposed as flat `readonly` properties on the `Theme` singleton.

### 3.1 `palette` — Core Colors

#### Surfaces
| Preset Key | `Theme` Property | Default | Usage |
| :--- | :--- | :--- | :--- |
| `bgWindow` | `Theme.bgWindow` | `#0f151b` | Window backgrounds (`RootWindow`, `ToolsWindow`, `Options`, etc.) |
| `bgPanel` | `Theme.bgPanel` | `#141a21` | Raised group boxes, section panels, cards |
| `bgSurface` | `Theme.bgSurface` | `#1c242c` | Standard buttons, elevated cards |
| `bgSurfaceAlt` | `Theme.bgSurfaceAlt` | `#151d24` | ComboBoxes, alternate rows, recessed cards |
| `bgInput` | `Theme.bgInput` | `#0f151b` | TextFields, SpinBoxes, search inputs |
| `bgSidebar` | `Theme.bgSidebar` | `#0b0f13` | Settings & Playback sidebars |
| `bgPopup` | `Theme.bgPopup` | `#141a21` | Popups, context menus, tooltips |
| `bgDialog` | `Theme.bgDialog` | `#1c242c` | Dialog container backgrounds |
| `bgDialogHeader` | `Theme.bgDialogHeader` | `#0f151b` | Dialog header & footer bars |
| `bgHover` | `Theme.bgHover` | `#3a4550` | Standard hovered control surface |
| `bgHoverSubtle` | `Theme.bgHoverSubtle` | `#222c36` | Subtle hovered row / secondary button |
| `bgPressed` | `Theme.bgPressed` | `#cc121214` | Pressed control surface |
| `bgSelected` | `Theme.bgSelected` | `#122b2e` | Selected item/row background |
| `bgCanvas` | `Theme.bgCanvas` | `#000000` | Backdrop behind the camera grid (visible when dock bar pushes down) |
| `bgEmptyCanvas` | `Theme.bgEmptyCanvas` | `#0f151b` | Empty viewport / no-layout placeholder background |

#### Borders & Dividers
| Preset Key | `Theme` Property | Default | Usage |
| :--- | :--- | :--- | :--- |
| `border` | `Theme.border` | `#2a3540` | Standard borders |
| `borderSubtle` | `Theme.borderSubtle` | `#1e2730` | Quiet hairline borders |
| `borderStrong` | `Theme.borderStrong` | `#3a4856` | Prominent control borders |
| `borderHover` | `Theme.borderHover` | `#8898a6` | Hovered control border |
| `borderFocus` | `Theme.borderFocus` | `#ff7a00` | Focused input / active focus ring |
| `borderAccent` | `Theme.borderAccent` | `#00f5d4` | Accent-highlighted border |
| `borderCard` | `Theme.borderCard` | `#2a3540` | GroupBox / Frame / card borders |
| `borderDivider` | `Theme.borderDivider` | `#2a3540` | Panel / sidebar dividers |

#### Text
| Preset Key | `Theme` Property | Default | Usage |
| :--- | :--- | :--- | :--- |
| `textPrimary` | `Theme.textPrimary` | `#ffffff` | Primary readable text |
| `textBright` | `Theme.textBright` | `#eeeeee` | Body text, lists, manual text |
| `textSecondary` | `Theme.textSecondary` | `#cfd8dc` | Secondary labels & icons |
| `textMuted` | `Theme.textMuted` | `#8898a6` | Hints, subtitles, inactive items |
| `textSubtle` | `Theme.textSubtle` | `#788896` | Low-emphasis metadata |
| `textDisabled` | `Theme.textDisabled` | `#5a6b7c` | Disabled text/controls |
| `textOnAccent` | `Theme.textOnAccent` | `#121214` | Text drawn on `accent` fills |
| `textOnPrimary` | `Theme.textOnPrimary` | `#ffffff` | Text drawn on `primary` fills |
| `textOnDanger` | `Theme.textOnDanger` | `#ffffff` | Text drawn on `danger*` fills |

#### Brand, Actions, Semantic Status & Controls
- **Brand**: `accent`, `accentHover`, `accentPressed`, `accentMuted`, `accentTint`, `accentBorder`, `primary`, `primaryHover`, `primaryPressed`, `primaryHighlight`, `primaryTextSoft`, `primaryTint`.
- **Semantic Status**:
  - OK: `ok`, `okBright`, `okHover`, `okDark`, `okPressed`, `okTint`, `okBorder`
  - Warning: `warn`, `warnBright`, `warnHover`, `warnTint`, `warnBorder`
  - Danger: `danger`, `dangerBase`, `dangerHover`, `dangerPressed`, `dangerDark`, `dangerDeep`, `dangerBright`, `dangerTint`, `dangerBorder`
  - Info / Accent 2: `info`, `infoBright`, `infoHover`, `infoTint`, `purple`, `purpleHover`
- **Form Controls**:
  - CheckBox: `checkBg`, `checkBgHover`, `checkBgChecked`, `checkBgDown`, `checkBorder`, `checkBorderHover`, `checkBorderChecked`, `checkMark`
  - Slider: `sliderTrack`, `sliderFill`, `sliderHandle`, `sliderHandleHover`, `sliderHandlePressed`, `sliderHandleBorder`
  - ScrollBar: `scrollTrack`, `scrollBorder`, `scrollThumb`, `scrollThumbHover`, `scrollThumbPressed`
- **Charts & Timeline**: `chartCpu`, `chartCpuTotal`, `chartGpu`, `chartGpuTotal`, `chartVram`, `chartNet`, `timelineBg`, `timelineRecBar`, `timelineMotionBar`, `timelinePlayhead`.

---

### 3.2 `badges` — Badge & Pill Fill, Border Color, Border Width, and Style

KVision explicitly separates badge/pill styling so themes can customize **badge border colors, border thickness, radius, uppercase/bold rules, and pill vs. flat-tab shape** independently of general panels.

#### Top-Bar View Badges (`TopBarViewButton.qml`)
| Preset Key | `Theme` Property | Default | Description |
| :--- | :--- | :--- | :--- |
| `viewStyle` | `Theme.badgeViewStyle` | `"pill"` | `"pill"` (rounded button badge) or `"tab"` (flat tab with bottom accent bar) |
| `viewBg` / `viewBgHover` / `viewBgPressed` / `viewBgActive` | `Theme.badgeViewBg*` | `#1c242c` / `#3a4550` / `#cc121214` / `#00f5d4` | View badge background colors |
| `viewBorder` / `viewBorderHover` / `viewBorderActive` | `Theme.badgeViewBorder*` | `#2a3540` / `#8898a6` / `#00f5d4` | View badge border colors (in `"tab"` mode, `viewBorderActive` colors the bottom underline) |
| `viewBorderWidth` | `Theme.badgeViewBorderWidth` | `1` | Badge border thickness in px (`0` for borderless tabs) |
| `viewSearchBorder` / `viewSearchBorderWidth` | `Theme.badgeViewSearchBorder*` | `#00f5d4` / `2` | Highlighted pulsing aura border when located from Camera Search |
| `viewText` / `viewTextHover` / `viewTextActive` / `viewTextCustom` | `Theme.badgeViewText*` | `#8898a6` / `#ffffff` / `#121214` / `#e0e6ed` | Badge text colors |
| `viewRadius` | `Theme.badgeViewRadius` | `-1` | `-1` = auto (`height/2` for pill, `0` for tab); `>= 0` = explicit px radius |
| `viewUnderlineHeight` | `Theme.badgeViewUnderlineHeight` | `3` | Active bottom bar height in `"tab"` mode |
| `viewUppercase` / `viewBold` / `viewFontSize` | `Theme.badgeView*` | `true` / `true` / `10` | Text casing, weight, and size |
| `viewHeight` / `viewPaddingX` / `viewIconSpacing` | `Theme.badgeView*` | `30` / `12` / `6` | Badge geometry |
| `viewCustomTintAlpha` / `viewCustomTintHoverAlpha` | `Theme.badgeViewCustomTint*` | `0.22` / `0.36` | Tint intensity for user-assigned view badge colors |

#### Group Pills & Expanded Group Frames (`TopBarViewDelegate.qml`)
- Pill: `groupPillBg`, `groupPillBgHover`, `groupPillBgActive`, `groupPillBgActiveHover`, `groupPillBorder`, `groupPillBorderHover`, `groupPillBorderActive`, `groupPillBorderWidth`, `groupPillRadius`, `groupPillHeight`, `groupPillPaddingX`.
- Title & chevron: `groupTitleText`, `groupTitleTextHover`, `groupTitleTextActive`, `groupSubtitleText`, `groupChevron`, `groupChevronHover`.
- Expanded frame outline (`Canvas`): `groupFrameBorder`, `groupFrameBorderHover`, `groupFrameBorderActive`, `groupFrameBorderWidth`, `groupFrameRadius`.

#### Generic / Status Chips
- Neutral: `chipBg`, `chipBorder`, `chipBorderWidth`, `chipRadius`, `chipText`.
- Semantic: `chipAccent*`, `chipOk*`, `chipWarn*`, `chipDanger*` (`Bg`, `Border`, `Text`).

---

### 3.3 `icons` — SVG Icon Colors & Static SVG Policy

Every SVG icon color is controlled via dedicated tokens so a theme can either keep KVision's signature multi-colored top bar icons or unify everything into calm monochrome gray/ink (like `cloudit24`).

- **General roles**: `defaultColor`, `muted`, `hover`, `active`, `onAccent`, `onDanger`, `accent`, `primary`, `ok`, `warn`, `danger`, `info`.
- **Static SVG tint policy**: `recolorStaticSvgs` (default `false`). When `false`, multi-color static assets like `images/icon-warning.svg` retain their native colors. Set to `true` in a theme to tint all static `ThemeIcon` SVGs uniformly.
- **Per-control toolbar & navigation roles**:
  - `quit`
  - `pin`, `pinHover`, `pinActive`
  - `fullscreen`, `fullscreenActive`, `fullscreenHover`
  - `minimize`, `minimizeHover`
  - `options`, `optionsHover`, `optionsUpdate`, `optionsUpdateHover`
  - `newWindow`, `newWindowHover`
  - `archive`, `archiveHover`
  - `instructions`, `instructionsHover`
  - `stats`, `statsActive`, `statsHover`
  - `nvrStatus`, `nvrView`, `nvrViewCustom`, `nvrViewHover`, `nvrViewLed`
  - `group`, `groupActive`, `groupHover`, `groupAccent`
  - `search`, `searchActive`, `searchHover`
  - `gridToggle`, `gridToggleActive`, `gridToggleHover`
  - `moreTools`, `moreToolsHover`
  - `sidebar`, `sidebarHover`, `sidebarActive`

#### Writing New Themed SVG Icons
- Prefer `ThemeIcon` for new icons:
  ```qml
  // Inline SVG (automatically HiDPI + themed via Theme.svg(color))
  ThemeIcon {
      svgBody: "<circle cx='12' cy='12' r='8'/>"
      color: Theme.iconSearch
      size: Theme.topBarButtonIconSize
  }

  // Static SVG resource with optional ColorOverlay tinting
  ThemeIcon {
      source: "qrc:/images/menu-settings.svg"
      color: Theme.iconSidebar
      tintEnabled: true
      size: 14
  }
  ```
- Inside raw inline `data:image/svg+xml;utf8,...` strings, **always** pass colors through `Theme.svg(color)` (outputs `"%23rrggbb"`).
- Inside HTML/RichText or `Canvas` `ctx.strokeStyle` / `ctx.fillStyle`, **always** use `Theme.svgHex(color)` (outputs `"#rrggbb"`).

---

### 3.4 `topBar` — Layout, Style, Alignment & Overlap Behavior

| Preset Key | `Theme` Property | Default | Description |
| :--- | :--- | :--- | :--- |
| `mainComponent` | `Theme.topBarMainComponent` | `"qrc:/src/MainTopBarDock.qml"` | QML URL loaded dynamically by `RootWindow.qml` (`Loader`) |
| `archiveComponent` | `Theme.topBarArchiveComponent` | `"qrc:/src/ArchiveTopBarDock.qml"` | QML URL loaded dynamically by `PlaybackWindow.qml` (`Loader`) |
| `iconPack` | `Theme.topBarIconPack` | `"classic"` | SVG icon shape family used by `TopBarIcons.js` (`"classic"` vs `"minimal"`) |
| `updateIndicatorStyle` | `Theme.topBarUpdateIndicatorStyle` | `"glow"` | Update indicator style (`"glow"` halo vs `"dot"` badge) |
| `quitStyle` | `Theme.topBarQuitStyle` | `"solidDanger"` | Quit button visual treatment (`"solidDanger"` vs `"quietDangerHover"`) |
| `style` | `Theme.topBarStyle` | `"dock"` | `"dock"` = centered stepped `Shape` dock; `"fullwidth"` = full-width flat bar |
| `defaultOverlapMode` | `Theme.topBarDefaultOverlapMode` | `"overlay"` | `"overlay"` = floats over cameras; `"push"` = shrinks camera grid proportionally without covering cameras (can be overridden per-user in Settings → User Interface → Top bar display mode) |
| `viewsAlignment` | `Theme.topBarViewsAlignment` | `"right"` | `"right"` = controls left, views right; `"left"` = views left, controls right (in `"fullwidth"` mode) |
| `showToolLabels` | `Theme.topBarShowToolLabels` | `false` | Hook for themes showing text labels beside top bar icons |
| `showToolLabelsMinWidth` | `Theme.topBarShowToolLabelsMinWidth` | `1200` | Responsive width threshold for `showToolLabels` |
| `allowTransparency` | `Theme.topBarAllowTransparency` | `true` | Controls whether user top-bar transparency slider applies (`false` locks solid `bgColor` across all windows and disables the slider in Settings — e.g. Cloud themes) |
| `bgColor` | `Theme.topBarBgColor` | `#121214` | Base bar background color (combined with user transparency slider when `allowTransparency` is `true`) |
| `borderColor` | `Theme.topBarBorderColor` | `#2a3540` | Bottom border color in `"fullwidth"` mode |
| `hasBottomBorder` | `Theme.topBarHasBottomBorder` | `false` | Draw 1px bottom border under full-width bar |
| `dividerColor` / `dividerHeight` | `Theme.topBarDivider*` | `#2a3540` / `20` | Vertical divider between sections |
| `height` / `auxHeight` / `topHiddenInset` | `Theme.topBar*` | `44` / `44` / `12` | Visible bar row height, aux window bar height, and hidden top corner inset for `"dock"` |
| `radius` | `Theme.topBarRadius` | `12` | Corner radius for `"dock"` bar |
| `paddingX` / `spacing` / `viewsHGap` / `viewsVGap` | `Theme.topBar*` | `12` / `6` / `8` / `6` | Horizontal padding and item spacing |
| `buttonSize` / `buttonRadius` / `buttonIconSize` | `Theme.topBarButton*` | `30` / `15` / `16` | Toolbar button dimensions and rounding |
| `buttonBg` / `buttonBgHover` / `buttonBgPressed` / `buttonBorder` / `buttonBorderWidth` | `Theme.topBarButton*` | `#1c242c` / ... | Toolbar button fills & borders |
| `gridButtonSize` / `gridSpacing` | `Theme.topBarGrid*` | `30` / `4` | Grid size selector matrix metrics |
| `animDurationMs` | `Theme.topBarAnimDurationMs` | `200` | Slide animation duration in ms (used by both `"overlay"` and `"push"` grid shrink!) |

> [!TIP]
> **How `"push"` Mode Works**: In `RootWindow.qml`, `AuxiliaryWindow.qml`, and `PlaybackWindow.qml`, `stackLayout.anchors.topMargin` binds to the top bar's live animated visible height (`Math.max(0, topToolBar.y + pushBaseHeight)`). Because `ViewportsLayout.qml` preserves camera aspect ratio dynamically using `d.layoutRatio`, the entire camera grid smoothly shrinks proportionally as the top bar slides down — even when auto-hidden!

---

### 3.5 `osd` — Video Overlay Isolation (Light-Theme Safe)

When creating a **light theme**, window/dialog chrome becomes bright while video streams remain dark. All live camera overlays in `Player.qml` read from `Theme.osd*` instead of `Theme.bgWindow`/`Theme.textPrimary`, keeping captions, status pills, PTZ controls, and action bars crisp and legible on video:
`osdBg`, `osdBgStrong`, `osdBadgeBg`, `osdBadgePadX`, `osdBadgeMainText`, `osdBadgeSubText`, `osdBadgeDividerMain`, `osdBadgeDividerSub`, `osdBorder`, `osdBorderAccent`, `osdBorderWidth`, `osdRadius`, `osdText`, `osdTextMuted`, `osdAccent`, `osdOk`, `osdWarn`, `osdDanger`, `osdActionIcon`, `osdActionBarBgBase`, `osdActionBarBorderBase`, `osdPtzBg`, `osdPtzBorder`.

---

### 3.6 `typography`, `metrics` & `settings` — Sizes, Radii & Options Layout

- **`typography`**: `fontFamily`, `sizeXs` (9), `sizeSm` (10), `sizeBase` (12), `sizeMd` (13), `sizeLg` (16), `sizeTitle` (18), `sizeHero` (24).
- **`settings`**: Controls the Options window layout, navigation style, card titles, padding, button sizing, and role-based navigation colors (consumed directly by `SettingsNavButton.qml`, `SettingsCard.qml`, and `SettingsButton.qml` with zero hardcoded `settingsStyle` checks in QML):
  - Layout & cards: `style` (`Theme.settingsStyle`), `headerCompact`, `sidebarWidth`, `sidebarPadding`, `sidebarSpacing`, `pageTitleSize`, `pageTitleUseAccent` (`Theme.settingsPageTitleColor`), `sectionTitleSize`, `sectionTitleUseAccent` (`Theme.settingsSectionTitleColor`), `sectionTitleInsideCard`, `bodyFontSize`, `hintFontSize`, `buttonFontSize`, `toggleActiveTextRole` (`Theme.settingsToggleActiveText`), `cardPadding`, `cardRadius`, `pageMarginX`, `pageSpacing`.
  - Navigation (`SettingsNavButton.qml`): `navSpacing`, `navItemHeight`, `navSubItemHeight`, `navNestedItemHeight`, `navSubIndent`, `navNestedIndent`, `navNestedTopMargin`, `navLeftPad`, `navSubLeftPad`, `navSpacingInner`, `navSubSpacingInner`, `navNestedSpacingInner`, `navIconSize`, `navSubIconSize`, `navNestedIconSize`, `navFontSize`, `navSubFontSize`, `navShowLeftStripe`, `navRunningIndicator` (`"dot"` vs `"check"`), `navShowUpdateRing`, and palette role keys `navActiveBgRole`, `navHoverBgRole`, `navActiveTextRole`, `navActiveIconRole`, `navHoverIconRole` (resolved against the active theme's palette via `Theme.resolveRole(roleName)`).
  - Recorder cards (`RecorderCard.qml`, `NvrSettingsPanel.qml`): `recorderCardFramed`, `recorderCardSpacing`, `recorderCardPadX`, `recorderCardPadY`, `recorderFactsAsChips`, `recorderViewBtnVariant` (`"accentTint"` vs `"secondary"`), `recorderMoreBtnFramed`.
- **`metrics`**:
  - Spacing: `spacingXs`, `spacingSm`, `spacingMd`, `spacingLg`, `spacingXl`, `buttonPadding`, `contentPadding`, `panelPadding`, `dialogPadding`.
  - Radii: `radiusXs`, `radiusSm`, `radiusMd`, `radiusLg`, `radiusXl`, `buttonRadius` (`-1` = pill `height/2`, `>= 0` = fixed px like `6`), `cardRadius`, `dialogRadius`, `inputRadius`.
  - Control heights: `controlHeightMini`, `controlHeightSm`, `controlHeight`, `controlHeightLg`, `inputHeight`, `dialogHeaderHeight`, `dialogFooterHeight`.
  - Layout structure: `settingsSidebarWidth` (220), `settingsNavItemHeight` (40), `settingsNavIndicatorWidth` (3), `playbackSidebarWidth` (260), `playbackTimelineHeight` (90).
  - Scrollbars: `scrollbarWidth`, `scrollbarThumbWidth`, `scrollbarRadius`, `scrollbarTrackRadius`.
  - Icon sizes: `iconSizeSm`, `iconSizeMd`, `iconSizeLg`, `iconSizeXl`.
  - Grid cells: `gridCellSpacing`, `gridCellBorderWidth`, `gridCellSelectedBorderWidth`, `gridCellEmptyBorder`, `gridCellSelectedBorder`, `gridCellHoverBorder`, `gridCellRadius`.
  - Tooltips: `toolTipDelay`, `toolTipTimeout`.

---

## 4. Helper Functions on `Theme`

- `Theme.resolveRole(roleName)` — Resolves a semantic palette role string (e.g. `"bgSelected"`, `"accent"`, `"textPrimary"`) against the active theme's palette so inherited presets like `kvision-grey` / `kvision-light` always get their own palette colors.
- `Theme.setTheme(themeId)` — Switch theme live and persist to `[View]/theme`.
- `Theme.reloadFromConfig()` — Reload `[View]/theme` from disk (multi-process sync).
- `Theme.rgba(color, alpha)` — Returns `color` with alpha clamped to `0.0..1.0`.
- `Theme.tint(baseColor, tintColor, alpha)` — Safely blends a tint over a base color.
- `Theme.svg(color)` — Formats a color as `"%23rrggbb"` for inline SVG data URIs.
- `Theme.svgHex(color)` — Formats a color as `"#rrggbb"` for HTML/RichText and `Canvas`.
- `Theme.isLightColor(color)` — Returns `true` if perceived luminance `> 0.55`.

---

## 5. Blueprint: `cloudit24`-Style Neutral Gray Theme (Dark & Light)

Paste either (or both) into `src/imports/CCTV_Viewer/Themes/ThemePresets.js` and register in `THEMES` and `THEME_ORDER` to reproduce a neutral-gray, full-width, push-mode theme similar to `cloudit24/KVision`:

```javascript
var NEUTRAL_GRAY_DARK = {
    id: "neutral-gray-dark",
    name: "Neutral Gray (Dark)",
    isDark: true,
    palette: {
        bgWindow: "#1f1f1f",
        bgPanel: "#2a2a2a",
        bgSurface: "#2a2a2a",
        bgSurfaceAlt: "#232323",
        bgInput: "#191919",
        bgSidebar: "#171717",
        bgPopup: "#2a2a2a",
        bgDialog: "#2a2a2a",
        bgDialogHeader: "#1f1f1f",
        bgHover: "#383838",
        bgHoverSubtle: "#303030",
        bgPressed: "#454545",
        bgSelected: "#203f4e",
        bgCanvas: "#000000",
        bgEmptyCanvas: "#1f1f1f",
        border: "#404040",
        borderSubtle: "#333333",
        borderStrong: "#747474",
        borderHover: "#747474",
        borderFocus: "#57c0e6",
        borderAccent: "#57c0e6",
        borderCard: "#404040",
        borderDivider: "#404040",
        textPrimary: "#eeeeee",
        textBright: "#eeeeee",
        textSecondary: "#d0d0d0",
        textMuted: "#b4b4b4",
        textSubtle: "#909090",
        textDisabled: "#686868",
        textOnAccent: "#081822",
        textOnPrimary: "#081822",
        textOnDanger: "#ffffff",
        accent: "#57c0e6",
        accentHover: "#77d2f5",
        accentPressed: "#3fa8cf",
        accentMuted: "#4aa6c9",
        accentTint: "#203f4e",
        accentBorder: "#57c0e6",
        primary: "#57c0e6",
        primaryHover: "#77d2f5",
        primaryPressed: "#3fa8cf",
        primaryHighlight: "#77d2f5",
        primaryTextSoft: "#8fd9f5",
        primaryTint: "#203f4e",
        ok: "#6bd586",
        okTint: "#1f3423",
        okBorder: "#6bd586",
        warn: "#edbb64",
        warnTint: "#3a2e1b",
        warnBorder: "#edbb64",
        danger: "#f98f87",
        dangerBase: "#a92227",
        dangerHover: "#c83237",
        dangerPressed: "#8f1b20",
        dangerTint: "#462623",
        dangerBorder: "#f98f87",
        checkBg: "#191919",
        checkBgChecked: "#203f4e",
        checkBorder: "#747474",
        checkBorderChecked: "#57c0e6",
        checkMark: "#57c0e6",
        sliderTrack: "#191919",
        sliderFill: "#57c0e6",
        sliderHandle: "#57c0e6",
        sliderHandleHover: "#77d2f5",
        sliderHandlePressed: "#3fa8cf",
        scrollTrack: "#191919",
        scrollBorder: "#404040",
        scrollThumb: "#5c5c5c",
        scrollThumbHover: "#77d2f5",
        scrollThumbPressed: "#57c0e6"
    },
    badges: {
        viewStyle: "tab",
        viewBg: "transparent",
        viewBgHover: "#383838",
        viewBgPressed: "#454545",
        viewBgActive: "#203f4e",
        viewBorder: "transparent",
        viewBorderHover: "transparent",
        viewBorderActive: "#57c0e6",
        viewBorderWidth: 0,
        viewRadius: 0,
        viewUnderlineHeight: 3,
        viewUppercase: false,
        viewBold: false,
        viewFontSize: 13,
        viewHeight: 48,
        viewText: "#b4b4b4",
        viewTextHover: "#eeeeee",
        viewTextActive: "#eeeeee",
        groupPillBg: "#2a2a2a",
        groupPillBgHover: "#383838",
        groupPillBgActive: "#203f4e",
        groupPillBorder: "#404040",
        groupPillBorderHover: "#747474",
        groupPillBorderActive: "#57c0e6",
        groupPillRadius: 6,
        groupFrameBorder: "#404040",
        groupFrameBorderHover: "#747474",
        groupFrameBorderActive: "#57c0e6",
        groupFrameRadius: 6
    },
    icons: {
        defaultColor: "#eeeeee",
        muted: "#b4b4b4",
        hover: "#ffffff",
        active: "#57c0e6",
        accent: "#57c0e6",
        primary: "#57c0e6",
        recolorStaticSvgs: true,
        // Calm unified monochrome toolbar icons
        pin: "#b4b4b4", pinHover: "#eeeeee", pinActive: "#57c0e6",
        fullscreen: "#b4b4b4", fullscreenActive: "#57c0e6", fullscreenHover: "#eeeeee",
        minimize: "#b4b4b4", minimizeHover: "#eeeeee",
        options: "#b4b4b4", optionsHover: "#eeeeee",
        newWindow: "#b4b4b4", newWindowHover: "#eeeeee",
        archive: "#b4b4b4", archiveHover: "#eeeeee",
        instructions: "#b4b4b4", instructionsHover: "#eeeeee",
        stats: "#b4b4b4", statsActive: "#57c0e6", statsHover: "#eeeeee",
        search: "#b4b4b4", searchActive: "#57c0e6", searchHover: "#eeeeee",
        gridToggle: "#b4b4b4", gridToggleActive: "#eeeeee", gridToggleHover: "#eeeeee",
        moreTools: "#b4b4b4", moreToolsHover: "#eeeeee",
        nvrView: "#b4b4b4", nvrViewCustom: "#d0d0d0", nvrViewHover: "#eeeeee", nvrViewLed: "#57c0e6",
        group: "#b4b4b4", groupActive: "#57c0e6", groupHover: "#eeeeee", groupAccent: "#57c0e6"
    },
    topBar: {
        style: "fullwidth",
        defaultOverlapMode: "push",
        viewsAlignment: "left",
        showToolLabels: true,
        bgColor: "#171717",
        borderColor: "#404040",
        dividerColor: "#404040",
        hasBottomBorder: true,
        height: 48,
        auxHeight: 48,
        topHiddenInset: 0,
        radius: 0,
        buttonRadius: 6,
        buttonBg: "transparent",
        buttonBgHover: "#383838",
        buttonBgPressed: "#454545",
        buttonBorder: "transparent",
        buttonBorderWidth: 0
    },
    metrics: {
        buttonRadius: 6,
        cardRadius: 6,
        dialogRadius: 6,
        inputRadius: 6
    }
};
```

For a **Light** variant (`neutral-gray-light`), override `isDark: false`, flip surfaces (`bgWindow: "#f0f0f0"`, `bgSidebar: "#e3e3e3"`, `bgPanel: "#fdfdfd"`, `bgInput: "#fdfdfd"`, `border: "#d1d1d1"`, `borderStrong: "#7a7a7a"`, `textPrimary: "#1d1d1d"`, `textMuted: "#4d4d4d"`, `accent: "#005e8f"`, `accentInk/textOnAccent: "#fcfcfc"`), keep `osd` untouched so video overlays stay light-on-dark!

---

## 6. Cross-Platform & Packaging Notes

- All files in `src/imports/CCTV_Viewer/Themes/` must be registered in [kvision.qrc](../kvision.qrc).
- Keep `Style=Compact` in [qtquickcontrols2.conf](../qtquickcontrols2.conf) so Windows and Linux render identical control chrome.
- Never rely on Linux-only fonts for icons; use `ThemeIcon` / vector SVGs.
- Remember to test both `topBarOverlapMode=overlay` and `topBarOverlapMode=push` on main, auxiliary, and archive playback windows.
