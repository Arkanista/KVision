pragma Singleton

import QtQuick 2.12
import CCTV_Viewer.Core 1.0
import "ThemePresets.js" as ThemePresets

QtObject {
    id: theme

    property string currentThemeId: ThemePresets.normalizeThemeId(String(Context.readSetting("View", "theme", "default")))
    property string webUiThemeId: ThemePresets.normalizeWebUiThemeId(String(Context.readSetting("View", "webUiTheme", "follow")))
    readonly property var spec: ThemePresets.resolveTheme(currentThemeId)
    readonly property var availableThemes: ThemePresets.listThemes()

    readonly property string themeName: spec.name
    readonly property bool isDark: spec.isDark !== false

    // ---- Palette: Surfaces ----
    readonly property color bgWindow: spec.palette.bgWindow
    readonly property color bgPanel: spec.palette.bgPanel
    readonly property color bgSurface: spec.palette.bgSurface
    readonly property color bgSurfaceAlt: spec.palette.bgSurfaceAlt
    readonly property color bgInput: spec.palette.bgInput
    readonly property color bgSidebar: spec.palette.bgSidebar
    readonly property color bgPopup: spec.palette.bgPopup
    readonly property color bgDialog: spec.palette.bgDialog
    readonly property color bgDialogHeader: spec.palette.bgDialogHeader
    readonly property color bgHover: spec.palette.bgHover
    readonly property color bgHoverSubtle: spec.palette.bgHoverSubtle
    readonly property color bgPressed: spec.palette.bgPressed
    readonly property color bgSelected: spec.palette.bgSelected
    readonly property color bgCanvas: spec.palette.bgCanvas
    readonly property color bgEmptyCanvas: spec.palette.bgEmptyCanvas

    // ---- Palette: Borders & Dividers ----
    readonly property color border: spec.palette.border
    readonly property color borderSubtle: spec.palette.borderSubtle
    readonly property color borderStrong: spec.palette.borderStrong
    readonly property color borderHover: spec.palette.borderHover
    readonly property color borderFocus: spec.palette.borderFocus
    readonly property color borderAccent: spec.palette.borderAccent
    readonly property color borderCard: spec.palette.borderCard
    readonly property color borderDivider: spec.palette.borderDivider

    // ---- Palette: Text ----
    readonly property color textPrimary: spec.palette.textPrimary
    readonly property color textBright: spec.palette.textBright
    readonly property color textSecondary: spec.palette.textSecondary
    readonly property color textMuted: spec.palette.textMuted
    readonly property color textSubtle: spec.palette.textSubtle
    readonly property color textDisabled: spec.palette.textDisabled
    readonly property color textOnAccent: spec.palette.textOnAccent
    readonly property color textOnPrimary: spec.palette.textOnPrimary
    readonly property color textOnDanger: spec.palette.textOnDanger
    readonly property color textOnOk: spec.palette.textOnOk

    // ---- Palette: Brand & Actions ----
    readonly property color accent: spec.palette.accent
    readonly property color accentHover: spec.palette.accentHover
    readonly property color accentPressed: spec.palette.accentPressed
    readonly property color accentMuted: spec.palette.accentMuted
    readonly property color accentTint: spec.palette.accentTint
    readonly property color accentBorder: spec.palette.accentBorder
    readonly property color primary: spec.palette.primary
    readonly property color primaryHover: spec.palette.primaryHover
    readonly property color primaryPressed: spec.palette.primaryPressed
    readonly property color primaryHighlight: spec.palette.primaryHighlight
    readonly property color primaryTextSoft: spec.palette.primaryTextSoft
    readonly property color primaryTint: spec.palette.primaryTint
    readonly property color btnOkBg: spec.palette.btnOkBg
    readonly property color btnOkHover: spec.palette.btnOkHover
    readonly property color btnOkPressed: spec.palette.btnOkPressed

    // ---- Palette: Semantic Status ----
    readonly property color ok: spec.palette.ok
    readonly property color okBright: spec.palette.okBright
    readonly property color okHover: spec.palette.okHover
    readonly property color okDark: spec.palette.okDark
    readonly property color okPressed: spec.palette.okPressed
    readonly property color okTint: spec.palette.okTint
    readonly property color okBorder: spec.palette.okBorder
    readonly property color warn: spec.palette.warn
    readonly property color warnBright: spec.palette.warnBright
    readonly property color warnHover: spec.palette.warnHover
    readonly property color warnTint: spec.palette.warnTint
    readonly property color warnBorder: spec.palette.warnBorder
    readonly property color danger: spec.palette.danger
    readonly property color dangerBase: spec.palette.dangerBase
    readonly property color dangerHover: spec.palette.dangerHover
    readonly property color dangerPressed: spec.palette.dangerPressed
    readonly property color dangerDark: spec.palette.dangerDark
    readonly property color dangerDeep: spec.palette.dangerDeep
    readonly property color dangerBright: spec.palette.dangerBright
    readonly property color dangerTint: spec.palette.dangerTint
    readonly property color dangerBorder: spec.palette.dangerBorder
    readonly property color info: spec.palette.info
    readonly property color infoBright: spec.palette.infoBright
    readonly property color infoHover: spec.palette.infoHover
    readonly property color infoTint: spec.palette.infoTint
    readonly property color purple: spec.palette.purple
    readonly property color purpleHover: spec.palette.purpleHover

    // ---- Palette: CheckBox / Slider / ScrollBar ----
    readonly property color checkBg: spec.palette.checkBg
    readonly property color checkBgHover: spec.palette.checkBgHover
    readonly property color checkBgChecked: spec.palette.checkBgChecked
    readonly property color checkBgDown: spec.palette.checkBgDown
    readonly property color checkBorder: spec.palette.checkBorder
    readonly property color checkBorderHover: spec.palette.checkBorderHover
    readonly property color checkBorderChecked: spec.palette.checkBorderChecked
    readonly property color checkMark: spec.palette.checkMark
    readonly property color sliderTrack: spec.palette.sliderTrack
    readonly property color sliderFill: spec.palette.sliderFill
    readonly property color sliderHandle: spec.palette.sliderHandle
    readonly property color sliderHandleHover: spec.palette.sliderHandleHover
    readonly property color sliderHandlePressed: spec.palette.sliderHandlePressed
    readonly property color sliderHandleBorder: spec.palette.sliderHandleBorder
    readonly property color scrollTrack: spec.palette.scrollTrack
    readonly property color scrollBorder: spec.palette.scrollBorder
    readonly property color scrollThumb: spec.palette.scrollThumb
    readonly property color scrollThumbHover: spec.palette.scrollThumbHover
    readonly property color scrollThumbPressed: spec.palette.scrollThumbPressed

    // ---- Palette: Charts / Stats / Timeline ----
    readonly property color chartCpu: spec.palette.chartCpu
    readonly property color chartCpuTotal: spec.palette.chartCpuTotal
    readonly property color chartGpu: spec.palette.chartGpu
    readonly property color chartGpuTotal: spec.palette.chartGpuTotal
    readonly property color chartVram: spec.palette.chartVram
    readonly property color chartNet: spec.palette.chartNet
    readonly property color timelineBg: spec.palette.timelineBg
    readonly property color timelineRecBar: spec.palette.timelineRecBar
    readonly property color timelineMotionBar: spec.palette.timelineMotionBar
    readonly property color timelinePlayhead: spec.palette.timelinePlayhead

    // ---- Badges: Top-bar View Button / Tab ----
    readonly property color badgeViewBg: spec.badges.viewBg
    readonly property color badgeViewBgHover: spec.badges.viewBgHover
    readonly property color badgeViewBgPressed: spec.badges.viewBgPressed
    readonly property color badgeViewBgActive: spec.badges.viewBgActive
    readonly property color badgeViewBorder: spec.badges.viewBorder
    readonly property color badgeViewBorderHover: spec.badges.viewBorderHover
    readonly property color badgeViewBorderActive: spec.badges.viewBorderActive
    readonly property color badgeViewSearchBorder: spec.badges.viewSearchBorder
    readonly property color badgeViewText: spec.badges.viewText
    readonly property color badgeViewTextHover: spec.badges.viewTextHover
    readonly property color badgeViewTextActive: spec.badges.viewTextActive
    readonly property color badgeViewTextCustom: spec.badges.viewTextCustom
    readonly property real badgeViewBorderWidth: spec.badges.viewBorderWidth
    readonly property real badgeViewSearchBorderWidth: spec.badges.viewSearchBorderWidth
    readonly property string badgeViewStyle: spec.badges.viewStyle
    readonly property real badgeViewRadius: spec.badges.viewRadius
    readonly property real badgeViewUnderlineHeight: spec.badges.viewUnderlineHeight
    readonly property bool badgeViewUppercase: spec.badges.viewUppercase
    readonly property bool badgeViewBold: spec.badges.viewBold
    readonly property int badgeViewFontSize: spec.badges.viewFontSize
    readonly property int badgeViewHeight: spec.badges.viewHeight
    readonly property int badgeViewPaddingX: spec.badges.viewPaddingX
    readonly property int badgeViewIconSpacing: spec.badges.viewIconSpacing
    readonly property real badgeViewCustomTintAlpha: spec.badges.viewCustomTintAlpha
    readonly property real badgeViewCustomTintHoverAlpha: spec.badges.viewCustomTintHoverAlpha

    // ---- Badges: Group Pill & Expanded Frame ----
    readonly property color badgeGroupPillBg: spec.badges.groupPillBg
    readonly property color badgeGroupPillBgHover: spec.badges.groupPillBgHover
    readonly property color badgeGroupPillBgActive: spec.badges.groupPillBgActive
    readonly property color badgeGroupPillBgActiveHover: spec.badges.groupPillBgActiveHover
    readonly property color badgeGroupPillBorder: spec.badges.groupPillBorder
    readonly property color badgeGroupPillBorderHover: spec.badges.groupPillBorderHover
    readonly property color badgeGroupPillBorderActive: spec.badges.groupPillBorderActive
    readonly property real badgeGroupPillBorderWidth: spec.badges.groupPillBorderWidth
    readonly property real badgeGroupPillRadius: spec.badges.groupPillRadius
    readonly property int badgeGroupPillHeight: spec.badges.groupPillHeight
    readonly property int badgeGroupPillPaddingX: spec.badges.groupPillPaddingX
    readonly property color badgeGroupTitleText: spec.badges.groupTitleText
    readonly property color badgeGroupTitleTextHover: spec.badges.groupTitleTextHover
    readonly property color badgeGroupTitleTextActive: spec.badges.groupTitleTextActive
    readonly property color badgeGroupSubtitleText: spec.badges.groupSubtitleText
    readonly property color badgeGroupChevron: spec.badges.groupChevron
    readonly property color badgeGroupChevronHover: spec.badges.groupChevronHover
    readonly property color badgeGroupFrameBorder: spec.badges.groupFrameBorder
    readonly property color badgeGroupFrameBorderHover: spec.badges.groupFrameBorderHover
    readonly property color badgeGroupFrameBorderActive: spec.badges.groupFrameBorderActive
    readonly property real badgeGroupFrameBorderWidth: spec.badges.groupFrameBorderWidth
    readonly property real badgeGroupFrameRadius: spec.badges.groupFrameRadius

    // ---- Badges: Generic / Status Chips ----
    readonly property color badgeChipBg: spec.badges.chipBg
    readonly property color badgeChipBorder: spec.badges.chipBorder
    readonly property real badgeChipBorderWidth: spec.badges.chipBorderWidth
    readonly property real badgeChipRadius: spec.badges.chipRadius
    readonly property color badgeChipText: spec.badges.chipText
    readonly property color badgeChipAccentBg: spec.badges.chipAccentBg
    readonly property color badgeChipAccentBorder: spec.badges.chipAccentBorder
    readonly property color badgeChipAccentText: spec.badges.chipAccentText
    readonly property color badgeChipOkBg: spec.badges.chipOkBg
    readonly property color badgeChipOkBorder: spec.badges.chipOkBorder
    readonly property color badgeChipOkText: spec.badges.chipOkText
    readonly property color badgeChipWarnBg: spec.badges.chipWarnBg
    readonly property color badgeChipWarnBorder: spec.badges.chipWarnBorder
    readonly property color badgeChipWarnText: spec.badges.chipWarnText
    readonly property color badgeChipDangerBg: spec.badges.chipDangerBg
    readonly property color badgeChipDangerBorder: spec.badges.chipDangerBorder
    readonly property color badgeChipDangerText: spec.badges.chipDangerText

    // ---- Icons: General & Specific SVG Colors ----
    readonly property color iconDefault: spec.icons.defaultColor
    readonly property color iconMuted: spec.icons.muted
    readonly property color iconHover: spec.icons.hover
    readonly property color iconActive: spec.icons.active
    readonly property color iconOnAccent: spec.icons.onAccent
    readonly property color iconOnDanger: spec.icons.onDanger
    readonly property color iconAccent: spec.icons.accent
    readonly property color iconPrimary: spec.icons.primary
    readonly property color iconOk: spec.icons.ok
    readonly property color iconWarn: spec.icons.warn
    readonly property color iconDanger: spec.icons.danger
    readonly property color iconInfo: spec.icons.info
    readonly property bool iconRecolorStaticSvgs: spec.icons.recolorStaticSvgs === true

    readonly property color iconQuit: spec.icons.quit
    readonly property color iconPin: spec.icons.pin
    readonly property color iconPinHover: spec.icons.pinHover
    readonly property color iconPinActive: spec.icons.pinActive
    readonly property color iconFullscreen: spec.icons.fullscreen
    readonly property color iconFullscreenActive: spec.icons.fullscreenActive
    readonly property color iconFullscreenHover: spec.icons.fullscreenHover
    readonly property color iconMinimize: spec.icons.minimize
    readonly property color iconMinimizeHover: spec.icons.minimizeHover
    readonly property color iconOptions: spec.icons.options
    readonly property color iconOptionsHover: spec.icons.optionsHover
    readonly property color iconOptionsUpdate: spec.icons.optionsUpdate
    readonly property color iconOptionsUpdateHover: spec.icons.optionsUpdateHover
    readonly property color iconNewWindow: spec.icons.newWindow
    readonly property color iconNewWindowHover: spec.icons.newWindowHover
    readonly property color iconArchive: spec.icons.archive
    readonly property color iconArchiveHover: spec.icons.archiveHover
    readonly property color iconInstructions: spec.icons.instructions
    readonly property color iconInstructionsHover: spec.icons.instructionsHover
    readonly property color iconStats: spec.icons.stats
    readonly property color iconStatsActive: spec.icons.statsActive
    readonly property color iconStatsHover: spec.icons.statsHover
    readonly property color iconNvrStatus: spec.icons.nvrStatus
    readonly property color iconNvrView: spec.icons.nvrView
    readonly property color iconNvrViewCustom: spec.icons.nvrViewCustom
    readonly property color iconNvrViewHover: spec.icons.nvrViewHover
    readonly property color iconNvrViewLed: spec.icons.nvrViewLed
    readonly property color iconGroup: spec.icons.group
    readonly property color iconGroupActive: spec.icons.groupActive
    readonly property color iconGroupHover: spec.icons.groupHover
    readonly property color iconGroupAccent: spec.icons.groupAccent
    readonly property color iconSearch: spec.icons.search
    readonly property color iconSearchActive: spec.icons.searchActive
    readonly property color iconSearchHover: spec.icons.searchHover
    readonly property color iconGridToggle: spec.icons.gridToggle
    readonly property color iconGridToggleActive: spec.icons.gridToggleActive
    readonly property color iconGridToggleHover: spec.icons.gridToggleHover
    readonly property color iconMoreTools: spec.icons.moreTools
    readonly property color iconMoreToolsHover: spec.icons.moreToolsHover
    readonly property color iconSidebar: spec.icons.sidebar
    readonly property color iconSidebarHover: spec.icons.sidebarHover
    readonly property color iconSidebarActive: spec.icons.sidebarActive

    // ---- Top Bar Layout & Behavior ----
    readonly property string topBarStyle: spec.topBar.style
    readonly property string topBarDefaultOverlapMode: spec.topBar.defaultOverlapMode
    readonly property string topBarViewsAlignment: spec.topBar.viewsAlignment
    readonly property bool topBarShowToolLabels: spec.topBar.showToolLabels === true
    readonly property int topBarShowToolLabelsMinWidth: spec.topBar.showToolLabelsMinWidth
    readonly property bool topBarAllowTransparency: spec.topBar.allowTransparency !== false
    readonly property string topBarMainComponent: spec.topBar.mainComponent
    readonly property string topBarArchiveComponent: spec.topBar.archiveComponent
    readonly property string topBarIconPack: spec.topBar.iconPack
    readonly property string topBarUpdateIndicatorStyle: spec.topBar.updateIndicatorStyle
    readonly property string topBarQuitStyle: spec.topBar.quitStyle
    readonly property color topBarBgColor: spec.topBar.bgColor
    readonly property color topBarBorderColor: spec.topBar.borderColor
    readonly property color topBarDividerColor: spec.topBar.dividerColor
    readonly property int topBarDividerHeight: spec.topBar.dividerHeight
    readonly property bool topBarHasBottomBorder: spec.topBar.hasBottomBorder === true
    readonly property int topBarHeight: spec.topBar.height
    readonly property int topBarAuxHeight: spec.topBar.auxHeight
    readonly property int topBarTopHiddenInset: spec.topBar.topHiddenInset
    readonly property real topBarRadius: spec.topBar.radius
    readonly property int topBarPaddingX: spec.topBar.paddingX
    readonly property int topBarSpacing: spec.topBar.spacing
    readonly property int topBarViewsHGap: spec.topBar.viewsHGap
    readonly property int topBarViewsVGap: spec.topBar.viewsVGap
    readonly property int topBarButtonSize: spec.topBar.buttonSize
    readonly property real topBarButtonRadius: spec.topBar.buttonRadius
    readonly property color topBarButtonBg: spec.topBar.buttonBg
    readonly property color topBarButtonBgHover: spec.topBar.buttonBgHover
    readonly property color topBarButtonBgPressed: spec.topBar.buttonBgPressed
    readonly property color topBarButtonText: spec.topBar.buttonText
    readonly property color topBarButtonTextHover: spec.topBar.buttonTextHover
    readonly property color topBarButtonBorder: spec.topBar.buttonBorder
    readonly property real topBarButtonBorderWidth: spec.topBar.buttonBorderWidth
    readonly property int topBarButtonIconSize: spec.topBar.buttonIconSize
    readonly property int topBarGridButtonSize: spec.topBar.gridButtonSize
    readonly property int topBarGridSpacing: spec.topBar.gridSpacing
    readonly property int topBarAnimDurationMs: spec.topBar.animDurationMs

    // ---- Video Overlay (OSD) ----
    readonly property color osdBg: spec.osd.bg
    readonly property color osdBgStrong: spec.osd.bgStrong
    readonly property color osdBorder: spec.osd.border
    readonly property color osdBorderAccent: spec.osd.borderAccent
    readonly property real osdBorderWidth: spec.osd.borderWidth
    readonly property real osdRadius: spec.osd.radius
    readonly property color osdText: spec.osd.text
    readonly property color osdTextMuted: spec.osd.textMuted
    readonly property color osdAccent: spec.osd.accent
    readonly property color osdOk: spec.osd.ok
    readonly property color osdWarn: spec.osd.warn
    readonly property color osdDanger: spec.osd.danger
    readonly property color osdActionIcon: spec.osd.actionIcon
    readonly property color osdActionBarBgBase: spec.osd.actionBarBgBase
    readonly property color osdActionBarBorderBase: spec.osd.actionBarBorderBase
    readonly property color osdPtzBg: spec.osd.ptzBg
    readonly property color osdPtzBorder: spec.osd.ptzBorder
    readonly property color osdBadgeBg: spec.osd.badgeBg
    readonly property int osdBadgePadX: spec.osd.badgePadX
    readonly property color osdBadgeMainText: spec.osd.badgeMainText
    readonly property color osdBadgeSubText: spec.osd.badgeSubText
    readonly property color osdBadgeDividerMain: spec.osd.badgeDividerMain
    readonly property color osdBadgeDividerSub: spec.osd.badgeDividerSub

    // ---- Typography ----
    readonly property string fontFamily: spec.typography.fontFamily
    readonly property int fontSizeXs: spec.typography.sizeXs
    readonly property int fontSizeSm: spec.typography.sizeSm
    readonly property int fontSizeBase: spec.typography.sizeBase
    readonly property int fontSizeMd: spec.typography.sizeMd
    readonly property int fontSizeLg: spec.typography.sizeLg
    readonly property int fontSizeTitle: spec.typography.sizeTitle
    readonly property int fontSizeHero: spec.typography.sizeHero

    // ---- Metrics: Spacing, Radii, Heights, Structural ----
    readonly property real spacingXs: spec.metrics.spacingXs
    readonly property real spacingSm: spec.metrics.spacingSm
    readonly property real spacingMd: spec.metrics.spacingMd
    readonly property real spacingLg: spec.metrics.spacingLg
    readonly property real spacingXl: spec.metrics.spacingXl
    readonly property real buttonPadding: spec.metrics.buttonPadding
    readonly property real contentPadding: spec.metrics.contentPadding
    readonly property real panelPadding: spec.metrics.panelPadding
    readonly property real dialogPadding: spec.metrics.dialogPadding

    readonly property real radiusXs: spec.metrics.radiusXs
    readonly property real radiusSm: spec.metrics.radiusSm
    readonly property real radiusMd: spec.metrics.radiusMd
    readonly property real radiusLg: spec.metrics.radiusLg
    readonly property real radiusXl: spec.metrics.radiusXl
    readonly property real buttonRadius: spec.metrics.buttonRadius
    readonly property real cardRadius: spec.metrics.cardRadius
    readonly property real dialogRadius: spec.metrics.dialogRadius
    readonly property real inputRadius: spec.metrics.inputRadius

    readonly property int controlHeightMini: spec.metrics.controlHeightMini
    readonly property int controlHeightSm: spec.metrics.controlHeightSm
    readonly property int controlHeight: spec.metrics.controlHeight
    readonly property int controlHeightLg: spec.metrics.controlHeightLg
    readonly property int inputHeight: spec.metrics.inputHeight
    readonly property int dialogHeaderHeight: spec.metrics.dialogHeaderHeight
    readonly property int dialogFooterHeight: spec.metrics.dialogFooterHeight

    readonly property int settingsSidebarWidth: spec.metrics.settingsSidebarWidth
    readonly property int settingsNavItemHeight: spec.metrics.settingsNavItemHeight
    readonly property int settingsNavIndicatorWidth: spec.metrics.settingsNavIndicatorWidth
    readonly property int playbackSidebarWidth: spec.metrics.playbackSidebarWidth
    readonly property int playbackTimelineHeight: spec.metrics.playbackTimelineHeight

    readonly property int scrollbarWidth: spec.metrics.scrollbarWidth
    readonly property int scrollbarThumbWidth: spec.metrics.scrollbarThumbWidth
    readonly property real scrollbarRadius: spec.metrics.scrollbarRadius
    readonly property real scrollbarTrackRadius: spec.metrics.scrollbarTrackRadius

    readonly property int iconSizeSm: spec.metrics.iconSizeSm
    readonly property int iconSizeMd: spec.metrics.iconSizeMd
    readonly property int iconSizeLg: spec.metrics.iconSizeLg
    readonly property int iconSizeXl: spec.metrics.iconSizeXl

    readonly property int gridCellSpacing: spec.metrics.gridCellSpacing
    readonly property real gridCellBorderWidth: spec.metrics.gridCellBorderWidth
    readonly property real gridCellSelectedBorderWidth: spec.metrics.gridCellSelectedBorderWidth
    readonly property color gridCellEmptyBorder: spec.metrics.gridCellEmptyBorder
    readonly property color gridCellSelectedBorder: spec.metrics.gridCellSelectedBorder
    readonly property color gridCellHoverBorder: spec.metrics.gridCellHoverBorder
    readonly property real gridCellRadius: spec.metrics.gridCellRadius

    readonly property int toolTipDelay: spec.metrics.toolTipDelay
    readonly property int toolTipTimeout: spec.metrics.toolTipTimeout

    // ---- Settings Panel Layout & Typography ----
    readonly property string settingsStyle: spec.settings.style
    readonly property bool settingsHeaderCompact: spec.settings.headerCompact === true
    readonly property int settingsSidebarSpacing: spec.settings.sidebarSpacing
    readonly property int settingsSidebarPadding: spec.settings.sidebarPadding
    readonly property int settingsNavSpacing: spec.settings.navSpacing
    readonly property int settingsNavSubItemHeight: spec.settings.navSubItemHeight
    readonly property int settingsNavNestedItemHeight: spec.settings.navNestedItemHeight
    readonly property int settingsNavSubIndent: spec.settings.navSubIndent
    readonly property int settingsNavNestedIndent: spec.settings.navNestedIndent
    readonly property int settingsNavNestedTopMargin: spec.settings.navNestedTopMargin
    readonly property int settingsNavLeftPad: spec.settings.navLeftPad
    readonly property int settingsNavSubLeftPad: spec.settings.navSubLeftPad
    readonly property int settingsNavSpacingInner: spec.settings.navSpacingInner
    readonly property int settingsNavSubSpacingInner: spec.settings.navSubSpacingInner
    readonly property int settingsNavNestedSpacingInner: spec.settings.navNestedSpacingInner
    readonly property int settingsNavIconSize: spec.settings.navIconSize
    readonly property int settingsNavSubIconSize: spec.settings.navSubIconSize
    readonly property int settingsNavNestedIconSize: spec.settings.navNestedIconSize
    readonly property bool settingsNavShowLeftStripe: spec.settings.navShowLeftStripe !== false
    readonly property color settingsNavActiveBg: resolveRole(spec.settings.navActiveBgRole)
    readonly property color settingsNavHoverBg: resolveRole(spec.settings.navHoverBgRole)
    readonly property color settingsNavActiveText: resolveRole(spec.settings.navActiveTextRole)
    readonly property color settingsNavActiveIcon: resolveRole(spec.settings.navActiveIconRole)
    readonly property color settingsNavHoverIcon: resolveRole(spec.settings.navHoverIconRole)
    readonly property string settingsNavRunningIndicator: spec.settings.navRunningIndicator
    readonly property bool settingsNavShowUpdateRing: spec.settings.navShowUpdateRing !== false
    readonly property int settingsButtonFontSize: spec.settings.buttonFontSize
    readonly property color settingsToggleActiveText: resolveRole(spec.settings.toggleActiveTextRole)
    readonly property int settingsNavFontSize: spec.settings.navFontSize
    readonly property int settingsNavSubFontSize: spec.settings.navSubFontSize
    readonly property int settingsPageTitleSize: spec.settings.pageTitleSize
    readonly property color settingsPageTitleColor: spec.settings.pageTitleUseAccent ? accent : textPrimary
    readonly property int settingsSectionTitleSize: spec.settings.sectionTitleSize
    readonly property color settingsSectionTitleColor: spec.settings.sectionTitleUseAccent ? accent : textPrimary
    readonly property bool settingsSectionTitleInsideCard: spec.settings.sectionTitleInsideCard === true
    readonly property int settingsBodyFontSize: spec.settings.bodyFontSize
    readonly property int settingsHintFontSize: spec.settings.hintFontSize
    readonly property int settingsCardPadding: spec.settings.cardPadding
    readonly property real settingsCardRadius: spec.settings.cardRadius
    readonly property int settingsPageMarginX: spec.settings.pageMarginX
    readonly property int settingsPageSpacing: spec.settings.pageSpacing
    readonly property bool settingsRecorderCardFramed: spec.settings.recorderCardFramed === true
    readonly property int settingsRecorderCardSpacing: spec.settings.recorderCardSpacing
    readonly property int settingsRecorderCardPadX: spec.settings.recorderCardPadX
    readonly property int settingsRecorderCardPadY: spec.settings.recorderCardPadY
    readonly property bool settingsRecorderFactsAsChips: spec.settings.recorderFactsAsChips === true
    readonly property string settingsRecorderViewBtnVariant: spec.settings.recorderViewBtnVariant
    readonly property bool settingsRecorderMoreBtnFramed: spec.settings.recorderMoreBtnFramed === true

    function resolveRole(roleName) {
        if (roleName === "bgSelected") return bgSelected;
        if (roleName === "bgSurface") return bgSurface;
        if (roleName === "bgHover") return bgHover;
        if (roleName === "bgPanel") return bgPanel;
        if (roleName === "textPrimary") return textPrimary;
        if (roleName === "textMuted") return textMuted;
        if (roleName === "iconHover") return iconHover;
        if (roleName === "iconAccent") return iconAccent;
        if (roleName === "iconMuted") return iconMuted;
        return accent;
    }

    // ---- Theme Control & Helpers ----
    function setTheme(themeId) {
        var normalized = ThemePresets.normalizeThemeId(themeId);
        if (currentThemeId !== normalized) {
            currentThemeId = normalized;
        }
        Context.writeSetting("View", "theme", normalized);
    }

    function setWebUiTheme(themeId) {
        var normalized = ThemePresets.normalizeWebUiThemeId(themeId);
        if (webUiThemeId !== normalized) {
            webUiThemeId = normalized;
        }
        Context.writeSetting("View", "webUiTheme", normalized);
    }

    function effectiveWebUiThemeId() {
        if (webUiThemeId === "follow" || webUiThemeId === "") {
            return currentThemeId;
        }
        return ThemePresets.normalizeThemeId(webUiThemeId);
    }

    function webUiTokensFor(themeId) {
        return ThemePresets.toWebUiTokens(themeId);
    }

    function allWebUiThemeSpecs() {
        return ThemePresets.allWebUiTokens();
    }

    function reloadFromConfig() {
        var normalized = ThemePresets.normalizeThemeId(String(Context.readSetting("View", "theme", "default")));
        if (currentThemeId !== normalized) {
            currentThemeId = normalized;
        }
        var normalizedWeb = ThemePresets.normalizeWebUiThemeId(String(Context.readSetting("View", "webUiTheme", "follow")));
        if (webUiThemeId !== normalizedWeb) {
            webUiThemeId = normalizedWeb;
        }
    }

    function rgba(c, alpha) {
        var col = Qt.colorEqual(c, c) ? c : Qt.rgba(0, 0, 0, 1);
        var a = Math.max(0.0, Math.min(1.0, Number(alpha)));
        return Qt.rgba(col.r, col.g, col.b, isNaN(a) ? col.a : a);
    }

    function tint(baseColor, tintColor, alpha) {
        var a = Math.max(0.0, Math.min(1.0, Number(alpha)));
        return Qt.tint(baseColor, Qt.rgba(tintColor.r, tintColor.g, tintColor.b, isNaN(a) ? tintColor.a : a));
    }

    function _toHexByte(v) {
        var n = Math.max(0, Math.min(255, Math.round(v * 255)));
        var s = n.toString(16);
        return s.length < 2 ? ("0" + s) : s;
    }

    function svgHex(c) {
        var s = String(c || "#000000");
        if (s.charAt(0) === "#") {
            if (s.length === 7) {
                return s.toLowerCase();
            }
            if (s.length === 9) {
                return "#" + s.slice(3).toLowerCase();
            }
            if (s.length === 4) {
                return "#" + s.charAt(1) + s.charAt(1) + s.charAt(2) + s.charAt(2) + s.charAt(3) + s.charAt(3);
            }
        }
        try {
            return "#" + _toHexByte(c.r) + _toHexByte(c.g) + _toHexByte(c.b);
        } catch (e) {
            return "#ffffff";
        }
    }

    function svg(c) {
        return "%23" + svgHex(c).slice(1);
    }

    function isLightColor(c) {
        try {
            return (0.299 * c.r + 0.587 * c.g + 0.114 * c.b) > 0.55;
        } catch (e) {
            return false;
        }
    }
}
