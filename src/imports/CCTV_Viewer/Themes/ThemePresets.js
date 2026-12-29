.pragma library

// Central registry of KVision UI themes.
// Keep this file strictly ES5-compatible for Qt 5.12-5.15 qmlcachegen
// (no object spread {...}, no optional chaining ?., no nullish coalescing ??).
//
// Any theme added to THEMES only needs to override the keys it changes;
// resolveTheme() deep-merges it on top of DEFAULT_THEME.

var DEFAULT_THEME = {
    id: "default",
    name: "KVision Dark",
    isDark: true,

    palette: {
        // Surfaces
        bgWindow: "#0f151b",
        bgPanel: "#141a21",
        bgSurface: "#1c242c",
        bgSurfaceAlt: "#151d24",
        bgInput: "#0f151b",
        bgSidebar: "#0b0f13",
        bgPopup: "#141a21",
        bgDialog: "#1c242c",
        bgDialogHeader: "#0f151b",
        bgHover: "#3a4550",
        bgHoverSubtle: "#222c36",
        bgPressed: "#cc121214",
        bgSelected: "#122b2e",
        bgCanvas: "#000000",
        bgEmptyCanvas: "#0f151b",

        // Borders & dividers
        border: "#2a3540",
        borderSubtle: "#1e2730",
        borderStrong: "#3a4856",
        borderHover: "#8898a6",
        borderFocus: "#ff7a00",
        borderAccent: "#00f5d4",
        borderCard: "#2a3540",
        borderDivider: "#2a3540",

        // Text
        textPrimary: "#ffffff",
        textBright: "#eeeeee",
        textSecondary: "#cfd8dc",
        textMuted: "#8898a6",
        textSubtle: "#788896",
        textDisabled: "#5a6b7c",
        textOnAccent: "#121214",
        textOnPrimary: "#ffffff",
        textOnDanger: "#ffffff",
        textOnOk: "#ffffff",

        // Brand & actions
        accent: "#00f5d4",
        accentHover: "#33f7dd",
        accentPressed: "#00c2ad",
        accentMuted: "#00ccb0",
        accentTint: "#102a2a",
        accentBorder: "#00f5d4",
        primary: "#ff7a00",
        primaryHover: "#ff8c00",
        primaryPressed: "#d66600",
        primaryHighlight: "#ff9e00",
        primaryTextSoft: "#ffbe80",
        primaryTint: "#2b1c0e",
        btnOkBg: "#15803d",
        btnOkHover: "#166534",
        btnOkPressed: "#14532d",

        // Semantic status
        ok: "#22c55e",
        okBright: "#00ff66",
        okHover: "#4ade80",
        okDark: "#16a34a",
        okPressed: "#15803d",
        okTint: "#102819",
        okBorder: "#22c55e",
        warn: "#f59e0b",
        warnBright: "#eab308",
        warnHover: "#facc15",
        warnTint: "#2b2210",
        warnBorder: "#f59e0b",
        danger: "#ef4444",
        dangerBase: "#d63333",
        dangerHover: "#ff4d4d",
        dangerPressed: "#cc2929",
        dangerDark: "#dc2626",
        dangerDeep: "#b91c1c",
        dangerBright: "#ff3333",
        dangerTint: "#3a1616",
        dangerBorder: "#ef4444",
        info: "#38bdf8",
        infoBright: "#00c8ff",
        infoHover: "#33ccff",
        infoTint: "#0e2233",
        purple: "#a855f7",
        purpleHover: "#c084fc",

        // CheckBox / Slider / ScrollBar
        checkBg: "#0f151b",
        checkBgHover: "#162029",
        checkBgChecked: "#102a2a",
        checkBgDown: "#1c2833",
        checkBorder: "#3a4856",
        checkBorderHover: "#5a6b7c",
        checkBorderChecked: "#00f5d4",
        checkMark: "#00f5d4",
        sliderTrack: "#0f151b",
        sliderFill: "#00f5d4",
        sliderHandle: "#ff7a00",
        sliderHandleHover: "#ffaa00",
        sliderHandlePressed: "#ff9a00",
        sliderHandleBorder: "#ffffff",
        scrollTrack: "#0f151b",
        scrollBorder: "#2a3540",
        scrollThumb: "#5a6e7f",
        scrollThumbHover: "#33f7dc",
        scrollThumbPressed: "#00f5d4",

        // Charts / Stats / Timeline
        chartCpu: "#00f5d4",
        chartCpuTotal: "#38bdf8",
        chartGpu: "#22c55e",
        chartGpuTotal: "#a855f7",
        chartVram: "#ff7a00",
        chartNet: "#f59e0b",
        timelineBg: "#0f151b",
        timelineRecBar: "#00f5d4",
        timelineMotionBar: "#ff7a00",
        timelinePlayhead: "#ff3333"
    },

    badges: {
        // Top-bar view button / tab badges (TopBarViewButton.qml)
        viewBg: "#1c242c",
        viewBgHover: "#3a4550",
        viewBgPressed: "#cc121214",
        viewBgActive: "#00f5d4",
        viewBorder: "#2a3540",
        viewBorderHover: "#8898a6",
        viewBorderActive: "#00f5d4",
        viewSearchBorder: "#00f5d4",
        viewText: "#8898a6",
        viewTextHover: "#ffffff",
        viewTextActive: "#121214",
        viewTextCustom: "#e0e6ed",
        viewBorderWidth: 1,
        viewSearchBorderWidth: 2,
        viewStyle: "pill", // "pill" | "tab"
        viewRadius: -1, // -1 = height / 2, 0 = square/tab, > 0 = px
        viewUnderlineHeight: 3,
        viewUppercase: true,
        viewBold: true,
        viewFontSize: 10,
        viewHeight: 30,
        viewPaddingX: 12,
        viewIconSpacing: 6,
        viewCustomTintAlpha: 0.22,
        viewCustomTintHoverAlpha: 0.36,

        // Collapsed group pill & expanded group frame (TopBarViewDelegate.qml)
        groupPillBg: "#172028",
        groupPillBgHover: "#2a3846",
        groupPillBgActive: "#152d36",
        groupPillBgActiveHover: "#1b3a44",
        groupPillBorder: "#5e7f99",
        groupPillBorderHover: "#ff9e00",
        groupPillBorderActive: "#00f5d4",
        groupPillBorderWidth: 1,
        groupPillRadius: 15,
        groupPillHeight: 30,
        groupPillPaddingX: 12,
        groupTitleText: "#e2ecf5",
        groupTitleTextHover: "#ffffff",
        groupTitleTextActive: "#00f5d4",
        groupSubtitleText: "#9efcf0",
        groupChevron: "#9db0c0",
        groupChevronHover: "#00f5d4",
        groupFrameBorder: "#6c8ea8",
        groupFrameBorderHover: "#9fc2db",
        groupFrameBorderActive: "#00f5d4",
        groupFrameBorderWidth: 1,
        groupFrameRadius: 8,

        // Generic / status / info chips across panels & dialogs
        chipBg: "#1c242c",
        chipBorder: "#2a3540",
        chipBorderWidth: 1,
        chipRadius: 4,
        chipText: "#cfd8dc",
        chipAccentBg: "#102a2a",
        chipAccentBorder: "#00f5d4",
        chipAccentText: "#00f5d4",
        chipOkBg: "#102819",
        chipOkBorder: "#22c55e",
        chipOkText: "#22c55e",
        chipWarnBg: "#2b2210",
        chipWarnBorder: "#f59e0b",
        chipWarnText: "#f59e0b",
        chipDangerBg: "#3a1616",
        chipDangerBorder: "#ef4444",
        chipDangerText: "#f87171"
    },

    icons: {
        // General SVG icon roles
        defaultColor: "#cfd8dc",
        muted: "#8898a6",
        hover: "#ffffff",
        active: "#00f5d4",
        onAccent: "#121214",
        onDanger: "#ffffff",
        accent: "#00f5d4",
        primary: "#ff7a00",
        ok: "#22c55e",
        warn: "#eab308",
        danger: "#ef4444",
        info: "#38bdf8",

        // Static SVG policy: false preserves multi-color icons like icon-warning.svg
        recolorStaticSvgs: false,

        // Specific toolbar & navigation SVG icon colors
        quit: "#ffffff",
        pin: "#8898a6",
        pinHover: "#ffffff",
        pinActive: "#00f5d4",
        fullscreen: "#00cc52",
        fullscreenActive: "#00ff66",
        fullscreenHover: "#00ff66",
        minimize: "#00c8ff",
        minimizeHover: "#33ccff",
        options: "#ff7a00",
        optionsHover: "#ff9e00",
        optionsUpdate: "#4ade80",
        optionsUpdateHover: "#86efac",
        newWindow: "#a855f7",
        newWindowHover: "#c084fc",
        archive: "#00f5d4",
        archiveHover: "#5efce8",
        instructions: "#eab308",
        instructionsHover: "#facc15",
        stats: "#8898a6",
        statsActive: "#00ff66",
        statsHover: "#ffffff",
        nvrStatus: "#121214",
        nvrView: "#8898a6",
        nvrViewCustom: "#cfd8dc",
        nvrViewHover: "#ffffff",
        nvrViewLed: "#00f5d4",
        group: "#9db0c0",
        groupActive: "#00f5d4",
        groupHover: "#ffffff",
        groupAccent: "#ff7a00",
        search: "#8898a6",
        searchActive: "#00f5d4",
        searchHover: "#00f5d4",
        gridToggle: "#8898a6",
        gridToggleActive: "#ffffff",
        gridToggleHover: "#ffffff",
        moreTools: "#8898a6",
        moreToolsHover: "#ffffff",
        sidebar: "#8898a6",
        sidebarHover: "#ffffff",
        sidebarActive: "#00f5d4"
    },

    topBar: {
        style: "dock", // "dock" | "fullwidth"
        defaultOverlapMode: "overlay", // "overlay" | "push"
        viewsAlignment: "right", // "right" | "left"
        showToolLabels: false,
        showToolLabelsMinWidth: 1200,
        bgColor: "#121214",
        borderColor: "#2a3540",
        dividerColor: "#2a3540",
        dividerHeight: 20,
        hasBottomBorder: false,
        height: 44,
        auxHeight: 44,
        topHiddenInset: 12,
        radius: 12,
        paddingX: 12,
        spacing: 6,
        viewsHGap: 8,
        viewsVGap: 6,
        buttonSize: 30,
        buttonRadius: 15,
        buttonBg: "#1c242c",
        buttonBgHover: "#3a4550",
        buttonBgPressed: "#cc121214",
        buttonBorder: "#2a3540",
        buttonBorderWidth: 1,
        buttonIconSize: 16,
        gridButtonSize: 30,
        gridSpacing: 4,
        animDurationMs: 200
    },

    // Video overlay tokens: intentionally independent from window background
    // so text/controls drawn over video stay readable in both dark and light themes.
    osd: {
        bg: "#b80f151b",
        bgStrong: "#cc121214",
        border: "#2a3540",
        borderAccent: "#00f5d4",
        borderWidth: 1,
        radius: 4,
        text: "#ffffff",
        textMuted: "#cfd8dc",
        accent: "#00f5d4",
        ok: "#22c55e",
        warn: "#ff9f1c",
        danger: "#ef4444",
        actionBarBgBase: "#121214",
        actionBarBorderBase: "#2a3540",
        ptzBg: "#d9141a21",
        ptzBorder: "#00f5d4"
    },

    typography: {
        fontFamily: "",
        sizeXs: 9,
        sizeSm: 10,
        sizeBase: 12,
        sizeMd: 13,
        sizeLg: 16,
        sizeTitle: 18,
        sizeHero: 24
    },

    metrics: {
        spacingXs: 4,
        spacingSm: 6,
        spacingMd: 10,
        spacingLg: 16,
        spacingXl: 20,
        buttonPadding: 6,
        contentPadding: 10,
        panelPadding: 16,
        dialogPadding: 16,

        radiusXs: 2,
        radiusSm: 4,
        radiusMd: 6,
        radiusLg: 8,
        radiusXl: 12,
        buttonRadius: -1, // -1 = pill (height / 2); >= 0 = fixed radius in px
        cardRadius: 8,
        dialogRadius: 8,
        inputRadius: 4,

        controlHeightMini: 24,
        controlHeightSm: 30,
        controlHeight: 32,
        controlHeightLg: 40,
        inputHeight: 34,
        dialogHeaderHeight: 42,
        dialogFooterHeight: 48,

        settingsSidebarWidth: 220,
        settingsNavItemHeight: 40,
        settingsNavIndicatorWidth: 3,
        playbackSidebarWidth: 260,
        playbackTimelineHeight: 90,

        scrollbarWidth: 12,
        scrollbarThumbWidth: 8,
        scrollbarRadius: 4,
        scrollbarTrackRadius: 6,

        iconSizeSm: 14,
        iconSizeMd: 16,
        iconSizeLg: 20,
        iconSizeXl: 24,

        gridCellSpacing: 0,
        gridCellBorderWidth: 1,
        gridCellSelectedBorderWidth: 2,
        gridCellEmptyBorder: "#182026",
        gridCellSelectedBorder: "#00f5d4",
        gridCellHoverBorder: "#ff7a00",
        gridCellRadius: 0,

        toolTipDelay: 500,
        toolTipTimeout: 3000
    }
};

var KVISION_GREY_THEME = {
    id: "kvision-grey",
    name: "KVision Grey",
    isDark: true,

    palette: {
        // Pure neutral achromatic mid-gray surfaces (R == G == B, no navy cast)
        bgWindow: "#3e3e3e",
        bgPanel: "#4a4a4a",
        bgSurface: "#565656",
        bgSurfaceAlt: "#434343",
        bgInput: "#323232",
        bgSidebar: "#2e2e2e",
        bgPopup: "#4a4a4a",
        bgDialog: "#4a4a4a",
        bgDialogHeader: "#363636",
        bgHover: "#666666",
        bgHoverSubtle: "#525252",
        bgPressed: "#262626",
        bgSelected: "#364b49",
        bgCanvas: "#000000",
        bgEmptyCanvas: "#3e3e3e",

        // Neutral borders & dividers
        border: "#6c6c6c",
        borderSubtle: "#585858",
        borderStrong: "#828282",
        borderHover: "#a6a6a6",
        borderFocus: "#f59e0b",
        borderAccent: "#2dd4bf",
        borderCard: "#666666",
        borderDivider: "#606060",

        // Neutral text
        textPrimary: "#f5f5f5",
        textBright: "#ebebeb",
        textSecondary: "#d9d9d9",
        textMuted: "#cccccc",
        textSubtle: "#b8b8b8",
        textDisabled: "#8a8a8a",
        textOnAccent: "#1a1a1a",
        textOnPrimary: "#1a1a1a",
        textOnDanger: "#ffffff",
        textOnOk: "#ffffff",

        // Brand & actions
        accent: "#2dd4bf",
        accentHover: "#5eead4",
        accentPressed: "#14b8a6",
        accentMuted: "#14b8a6",
        accentTint: "#334745",
        accentBorder: "#2dd4bf",
        primary: "#f59e0b",
        primaryHover: "#fbbf24",
        primaryPressed: "#d97706",
        primaryHighlight: "#fbbf24",
        primaryTextSoft: "#fde68a",
        primaryTint: "#524228",
        btnOkBg: "#15803d",
        btnOkHover: "#166534",
        btnOkPressed: "#14532d",

        // Semantic status
        ok: "#4ade80",
        okBright: "#4ade80",
        okHover: "#86efac",
        okDark: "#16a34a",
        okPressed: "#15803d",
        okTint: "#2d4536",
        okBorder: "#4ade80",
        warn: "#fbbf24",
        warnBright: "#facc15",
        warnHover: "#fde047",
        warnTint: "#4f4326",
        warnBorder: "#fbbf24",
        danger: "#f87171",
        dangerBase: "#dc2626",
        dangerHover: "#ef4444",
        dangerPressed: "#b91c1c",
        dangerDark: "#dc2626",
        dangerDeep: "#991b1b",
        dangerBright: "#f87171",
        dangerTint: "#543032",
        dangerBorder: "#f87171",
        info: "#38bdf8",
        infoBright: "#38bdf8",
        infoHover: "#7dd3fc",
        infoTint: "#2c3f4d",
        purple: "#c084fc",
        purpleHover: "#d8b4fe",

        // CheckBox / Slider / ScrollBar
        checkBg: "#323232",
        checkBgHover: "#444444",
        checkBgChecked: "#334745",
        checkBgDown: "#282828",
        checkBorder: "#7a7a7a",
        checkBorderHover: "#a6a6a6",
        checkBorderChecked: "#2dd4bf",
        checkMark: "#2dd4bf",
        sliderTrack: "#323232",
        sliderFill: "#2dd4bf",
        sliderHandle: "#f59e0b",
        sliderHandleHover: "#fbbf24",
        sliderHandlePressed: "#d97706",
        sliderHandleBorder: "#f5f5f5",
        scrollTrack: "#323232",
        scrollBorder: "#5e5e5e",
        scrollThumb: "#7c7c7c",
        scrollThumbHover: "#5eead4",
        scrollThumbPressed: "#2dd4bf",

        // Charts / Stats / Timeline
        chartCpu: "#2dd4bf",
        chartCpuTotal: "#38bdf8",
        chartGpu: "#4ade80",
        chartGpuTotal: "#c084fc",
        chartVram: "#f59e0b",
        chartNet: "#fbbf24",
        timelineBg: "#333333",
        timelineRecBar: "#2dd4bf",
        timelineMotionBar: "#f59e0b",
        timelinePlayhead: "#f87171"
    },

    badges: {
        chipBg: "#525252",
        chipBorder: "#6c6c6c",
        chipText: "#eeeeee",
        chipAccentBg: "#334745",
        chipAccentBorder: "#2dd4bf",
        chipAccentText: "#5eead4",
        chipOkBg: "#2d4536",
        chipOkBorder: "#4ade80",
        chipOkText: "#86efac",
        chipWarnBg: "#4f4326",
        chipWarnBorder: "#fbbf24",
        chipWarnText: "#fde68a",
        chipDangerBg: "#543032",
        chipDangerBorder: "#f87171",
        chipDangerText: "#fecaca"
    },

    icons: {
        defaultColor: "#eeeeee",
        muted: "#cccccc",
        hover: "#ffffff",
        active: "#2dd4bf",
        onAccent: "#1a1a1a",
        onDanger: "#ffffff",
        accent: "#2dd4bf",
        primary: "#f59e0b",
        ok: "#4ade80",
        warn: "#fbbf24",
        danger: "#f87171",
        info: "#38bdf8"
    },

    metrics: {
        gridCellEmptyBorder: "#5c5c5c",
        gridCellSelectedBorder: "#2dd4bf",
        gridCellHoverBorder: "#f59e0b"
    }
};

var KVISION_LIGHT_THEME = {
    id: "kvision-light",
    name: "KVision Light",
    isDark: false,

    palette: {
        // Bright white/light surfaces
        bgWindow: "#f3f5f8",
        bgPanel: "#ffffff",
        bgSurface: "#e8edf3",
        bgSurfaceAlt: "#f8fafc",
        bgInput: "#ffffff",
        bgSidebar: "#e9eef4",
        bgPopup: "#ffffff",
        bgDialog: "#ffffff",
        bgDialogHeader: "#f1f5f9",
        bgHover: "#dce4ee",
        bgHoverSubtle: "#eef2f6",
        bgPressed: "#cbd5e1",
        bgSelected: "#ccfbf1",
        bgCanvas: "#000000",
        bgEmptyCanvas: "#f3f5f8",

        // Crisp cool-gray borders
        border: "#cbd5e1",
        borderSubtle: "#e2e8f0",
        borderStrong: "#94a3b8",
        borderHover: "#64748b",
        borderFocus: "#c2410c",
        borderAccent: "#0f766e",
        borderCard: "#cbd5e1",
        borderDivider: "#cbd5e1",

        // High-contrast dark ink text
        textPrimary: "#0f172a",
        textBright: "#1e293b",
        textSecondary: "#334155",
        textMuted: "#475569",
        textSubtle: "#64748b",
        textDisabled: "#94a3b8",
        textOnAccent: "#ffffff",
        textOnPrimary: "#ffffff",
        textOnDanger: "#ffffff",
        textOnOk: "#ffffff",

        // Deepened high-contrast accents & semantic status
        accent: "#0f766e",
        accentHover: "#115e59",
        accentPressed: "#134e4a",
        accentMuted: "#0d9488",
        accentTint: "#ccfbf1",
        accentBorder: "#0f766e",
        primary: "#c2410c",
        primaryHover: "#ea580c",
        primaryPressed: "#9a3412",
        primaryHighlight: "#ea580c",
        primaryTextSoft: "#9a3412",
        primaryTint: "#ffedd5",
        btnOkBg: "#15803d",
        btnOkHover: "#166534",
        btnOkPressed: "#14532d",

        // Semantic status
        ok: "#15803d",
        okBright: "#16a34a",
        okHover: "#166534",
        okDark: "#15803d",
        okPressed: "#14532d",
        okTint: "#dcfce7",
        okBorder: "#16a34a",
        warn: "#b45309",
        warnBright: "#a16207",
        warnHover: "#92400e",
        warnTint: "#fef3c7",
        warnBorder: "#d97706",
        danger: "#dc2626",
        dangerBase: "#dc2626",
        dangerHover: "#b91c1c",
        dangerPressed: "#991b1b",
        dangerDark: "#b91c1c",
        dangerDeep: "#7f1d1d",
        dangerBright: "#dc2626",
        dangerTint: "#fee2e2",
        dangerBorder: "#dc2626",
        info: "#0369a1",
        infoBright: "#0284c7",
        infoHover: "#075985",
        infoTint: "#e0f2fe",
        purple: "#7c3aed",
        purpleHover: "#6d28d9",

        // CheckBox / Slider / ScrollBar
        checkBg: "#ffffff",
        checkBgHover: "#eef2f6",
        checkBgChecked: "#ccfbf1",
        checkBgDown: "#dce4ee",
        checkBorder: "#94a3b8",
        checkBorderHover: "#475569",
        checkBorderChecked: "#0f766e",
        checkMark: "#0f766e",
        sliderTrack: "#dce4ee",
        sliderFill: "#0f766e",
        sliderHandle: "#c2410c",
        sliderHandleHover: "#ea580c",
        sliderHandlePressed: "#9a3412",
        sliderHandleBorder: "#ffffff",
        scrollTrack: "#e9eef4",
        scrollBorder: "#cbd5e1",
        scrollThumb: "#94a3b8",
        scrollThumbHover: "#0f766e",
        scrollThumbPressed: "#115e59",

        // Charts / Stats / Timeline
        chartCpu: "#0f766e",
        chartCpuTotal: "#0369a1",
        chartGpu: "#15803d",
        chartGpuTotal: "#7c3aed",
        chartVram: "#c2410c",
        chartNet: "#b45309",
        timelineBg: "#e9eef4",
        timelineRecBar: "#0f766e",
        timelineMotionBar: "#d97706",
        timelinePlayhead: "#dc2626"
    },

    badges: {
        chipBg: "#eef2f6",
        chipBorder: "#cbd5e1",
        chipText: "#1e293b",
        chipAccentBg: "#ccfbf1",
        chipAccentBorder: "#0f766e",
        chipAccentText: "#115e59",
        chipOkBg: "#dcfce7",
        chipOkBorder: "#16a34a",
        chipOkText: "#166534",
        chipWarnBg: "#fef3c7",
        chipWarnBorder: "#d97706",
        chipWarnText: "#92400e",
        chipDangerBg: "#fee2e2",
        chipDangerBorder: "#dc2626",
        chipDangerText: "#991b1b"
    },

    icons: {
        defaultColor: "#334155",
        muted: "#475569",
        hover: "#0f172a",
        active: "#0f766e",
        onAccent: "#ffffff",
        onDanger: "#ffffff",
        accent: "#0f766e",
        primary: "#c2410c",
        ok: "#15803d",
        warn: "#b45309",
        danger: "#dc2626",
        info: "#0369a1"
    },

    metrics: {
        gridCellEmptyBorder: "#7b8794",
        gridCellSelectedBorder: "#0f766e",
        gridCellHoverBorder: "#c2410c"
    }
};

var CLOUD_DARK_THEME = {
    id: "cloud-dark",
    name: "Cloud Dark",
    isDark: true,

    palette: {
        // Neutral achromatic grays inspired by cloudit24/KVision
        bgWindow: "#1f1f1f",
        bgPanel: "#2a2a2a",
        bgSurface: "#2a2a2a",
        bgSurfaceAlt: "#232323",
        bgInput: "#191919",
        bgSidebar: "#171717",
        bgPopup: "#2a2a2a",
        bgDialog: "#2a2a2a",
        bgDialogHeader: "#171717",
        bgHover: "#383838",
        bgHoverSubtle: "#313131",
        bgPressed: "#454545",
        bgSelected: "#203f4e",
        bgCanvas: "#000000",
        bgEmptyCanvas: "#171717",

        // Borders & dividers
        border: "#404040",
        borderSubtle: "#303030",
        borderStrong: "#747474",
        borderHover: "#8c8c8c",
        borderFocus: "#57c0e6",
        borderAccent: "#57c0e6",
        borderCard: "#404040",
        borderDivider: "#404040",

        // Text
        textPrimary: "#eeeeee",
        textBright: "#ffffff",
        textSecondary: "#d2d2d2",
        textMuted: "#b4b4b4",
        textSubtle: "#8e8e8e",
        textDisabled: "#6c6c6c",
        textOnAccent: "#081822",
        textOnPrimary: "#081822",
        textOnDanger: "#ffffff",
        textOnOk: "#ffffff",

        // Brand & actions
        accent: "#57c0e6",
        accentHover: "#77d2f5",
        accentPressed: "#3fa8cf",
        accentMuted: "#47aed4",
        accentTint: "#203f4e",
        accentBorder: "#57c0e6",
        primary: "#57c0e6",
        primaryHover: "#77d2f5",
        primaryPressed: "#3fa8cf",
        primaryHighlight: "#77d2f5",
        primaryTextSoft: "#8cd9f5",
        primaryTint: "#203f4e",
        btnOkBg: "#15803d",
        btnOkHover: "#166534",
        btnOkPressed: "#14532d",

        // Semantic status
        ok: "#6bd586",
        okBright: "#6bd586",
        okHover: "#86e09c",
        okDark: "#246635",
        okPressed: "#1c522a",
        okTint: "#1f3423",
        okBorder: "#6bd586",
        warn: "#edbb64",
        warnBright: "#edbb64",
        warnHover: "#f4cb82",
        warnTint: "#3a2e1b",
        warnBorder: "#edbb64",
        danger: "#f98f87",
        dangerBase: "#a92227",
        dangerHover: "#c83237",
        dangerPressed: "#8f1b20",
        dangerDark: "#a92227",
        dangerDeep: "#7f181c",
        dangerBright: "#f98f87",
        dangerTint: "#462623",
        dangerBorder: "#f98f87",
        info: "#57c0e6",
        infoBright: "#77d2f5",
        infoHover: "#77d2f5",
        infoTint: "#203f4e",
        purple: "#b794f4",
        purpleHover: "#d6bcfa",

        // CheckBox / Slider / ScrollBar
        checkBg: "#191919",
        checkBgHover: "#2a2a2a",
        checkBgChecked: "#203f4e",
        checkBgDown: "#383838",
        checkBorder: "#747474",
        checkBorderHover: "#8c8c8c",
        checkBorderChecked: "#57c0e6",
        checkMark: "#57c0e6",
        sliderTrack: "#191919",
        sliderFill: "#57c0e6",
        sliderHandle: "#57c0e6",
        sliderHandleHover: "#77d2f5",
        sliderHandlePressed: "#3fa8cf",
        sliderHandleBorder: "#eeeeee",
        scrollTrack: "#191919",
        scrollBorder: "#404040",
        scrollThumb: "#5c5c5c",
        scrollThumbHover: "#77d2f5",
        scrollThumbPressed: "#57c0e6",

        // Charts / Stats / Timeline
        chartCpu: "#57c0e6",
        chartCpuTotal: "#8cd9f5",
        chartGpu: "#6bd586",
        chartGpuTotal: "#b794f4",
        chartVram: "#edbb64",
        chartNet: "#f98f87",
        timelineBg: "#171717",
        timelineRecBar: "#57c0e6",
        timelineMotionBar: "#edbb64",
        timelinePlayhead: "#f98f87"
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
        viewSearchBorder: "#57c0e6",
        viewText: "#b4b4b4",
        viewTextHover: "#eeeeee",
        viewTextActive: "#eeeeee",
        viewTextCustom: "#eeeeee",
        viewBorderWidth: 0,
        viewRadius: 0,
        viewUnderlineHeight: 3,
        viewUppercase: false,
        viewBold: false,
        viewFontSize: 15,
        viewHeight: 52,
        viewPaddingX: 12,
        viewIconSpacing: 6,

        groupPillBg: "#2a2a2a",
        groupPillBgHover: "#383838",
        groupPillBgActive: "#203f4e",
        groupPillBgActiveHover: "#284e60",
        groupPillBorder: "#404040",
        groupPillBorderHover: "#747474",
        groupPillBorderActive: "#57c0e6",
        groupPillRadius: 6,
        groupPillHeight: 36,
        groupTitleText: "#eeeeee",
        groupTitleTextHover: "#ffffff",
        groupTitleTextActive: "#57c0e6",
        groupSubtitleText: "#8cd9f5",
        groupChevron: "#b4b4b4",
        groupChevronHover: "#57c0e6",
        groupFrameBorder: "#404040",
        groupFrameBorderHover: "#747474",
        groupFrameBorderActive: "#57c0e6",
        groupFrameRadius: 6,

        chipBg: "#2a2a2a",
        chipBorder: "#404040",
        chipText: "#d2d2d2",
        chipAccentBg: "#203f4e",
        chipAccentBorder: "#57c0e6",
        chipAccentText: "#77d2f5",
        chipOkBg: "#1f3423",
        chipOkBorder: "#6bd586",
        chipOkText: "#6bd586",
        chipWarnBg: "#3a2e1b",
        chipWarnBorder: "#edbb64",
        chipWarnText: "#edbb64",
        chipDangerBg: "#462623",
        chipDangerBorder: "#f98f87",
        chipDangerText: "#f98f87"
    },

    icons: {
        defaultColor: "#eeeeee",
        muted: "#b4b4b4",
        hover: "#ffffff",
        active: "#57c0e6",
        onAccent: "#081822",
        onDanger: "#ffffff",
        accent: "#57c0e6",
        primary: "#57c0e6",
        ok: "#6bd586",
        warn: "#edbb64",
        danger: "#f98f87",
        info: "#57c0e6",
        recolorStaticSvgs: true,

        quit: "#ffffff",
        pin: "#eeeeee",
        pinHover: "#ffffff",
        pinActive: "#57c0e6",
        fullscreen: "#eeeeee",
        fullscreenActive: "#57c0e6",
        fullscreenHover: "#ffffff",
        minimize: "#eeeeee",
        minimizeHover: "#ffffff",
        options: "#eeeeee",
        optionsHover: "#ffffff",
        optionsUpdate: "#6bd586",
        optionsUpdateHover: "#86e09c",
        newWindow: "#eeeeee",
        newWindowHover: "#ffffff",
        archive: "#eeeeee",
        archiveHover: "#ffffff",
        instructions: "#eeeeee",
        instructionsHover: "#ffffff",
        stats: "#eeeeee",
        statsActive: "#57c0e6",
        statsHover: "#ffffff",
        nvrStatus: "#081822",
        nvrView: "#eeeeee",
        nvrViewCustom: "#d2d2d2",
        nvrViewHover: "#ffffff",
        nvrViewLed: "#57c0e6",
        group: "#eeeeee",
        groupActive: "#57c0e6",
        groupHover: "#ffffff",
        groupAccent: "#57c0e6",
        search: "#eeeeee",
        searchActive: "#57c0e6",
        searchHover: "#ffffff",
        gridToggle: "#eeeeee",
        gridToggleActive: "#081822",
        gridToggleHover: "#ffffff",
        moreTools: "#eeeeee",
        moreToolsHover: "#ffffff",
        sidebar: "#eeeeee",
        sidebarHover: "#ffffff",
        sidebarActive: "#57c0e6"
    },

    topBar: {
        style: "fullwidth",
        defaultOverlapMode: "push",
        viewsAlignment: "left",
        showToolLabels: true,
        showToolLabelsMinWidth: 1200,
        bgColor: "#171717",
        borderColor: "#404040",
        dividerColor: "#404040",
        dividerHeight: 24,
        hasBottomBorder: true,
        height: 52,
        auxHeight: 52,
        topHiddenInset: 0,
        radius: 0,
        paddingX: 8,
        spacing: 4,
        buttonSize: 36,
        buttonRadius: 6,
        buttonBg: "transparent",
        buttonBgHover: "#383838",
        buttonBgPressed: "#454545",
        buttonBorder: "transparent",
        buttonBorderWidth: 0
    },

    osd: {
        bg: "#99121212",
        bgStrong: "#cc121212",
        border: "#404040",
        borderAccent: "#57c0e6",
        borderWidth: 0,
        radius: 4,
        text: "#eeeeee",
        textMuted: "#b4b4b4",
        accent: "#57c0e6",
        ok: "#6bd586",
        warn: "#edbb64",
        danger: "#f98f87",
        actionBarBgBase: "#171717",
        actionBarBorderBase: "#404040",
        ptzBg: "#d91f1f1f",
        ptzBorder: "#57c0e6"
    },

    typography: {
        sizeXs: 11,
        sizeSm: 12,
        sizeBase: 14,
        sizeMd: 15,
        sizeLg: 18,
        sizeTitle: 20,
        sizeHero: 24
    },

    metrics: {
        controlHeight: 36,
        inputHeight: 36,
        settingsSidebarWidth: 236,
        settingsNavItemHeight: 42,
        buttonRadius: 6,
        cardRadius: 6,
        dialogRadius: 6,
        inputRadius: 6,
        gridCellEmptyBorder: "#383838",
        gridCellActiveBorder: "#57c0e6"
    }
};

var CLOUD_LIGHT_THEME = {
    id: "cloud-light",
    name: "Cloud Light",
    isDark: false,

    palette: {
        // Neutral light grays inspired by cloudit24/KVision (dark = false)
        bgWindow: "#f0f0f0",
        bgPanel: "#fdfdfd",
        bgSurface: "#ececec",
        bgSurfaceAlt: "#f5f5f5",
        bgInput: "#fdfdfd",
        bgSidebar: "#e3e3e3",
        bgPopup: "#fdfdfd",
        bgDialog: "#fdfdfd",
        bgDialogHeader: "#e3e3e3",
        bgHover: "#d7d7d7",
        bgHoverSubtle: "#e4e4e4",
        bgPressed: "#c6c6c6",
        bgSelected: "#b7daed",
        bgCanvas: "#000000",
        bgEmptyCanvas: "#f0f0f0",

        // Borders & dividers
        border: "#d1d1d1",
        borderSubtle: "#e0e0e0",
        borderStrong: "#7a7a7a",
        borderHover: "#5e5e5e",
        borderFocus: "#005e8f",
        borderAccent: "#005e8f",
        borderCard: "#d1d1d1",
        borderDivider: "#d1d1d1",

        // Text
        textPrimary: "#1d1d1d",
        textBright: "#111111",
        textSecondary: "#333333",
        textMuted: "#4d4d4d",
        textSubtle: "#5f5f5f",
        textDisabled: "#767676",
        textOnAccent: "#fcfcfc",
        textOnPrimary: "#fcfcfc",
        textOnDanger: "#ffffff",
        textOnOk: "#ffffff",

        // Brand & actions
        accent: "#005e8f",
        accentHover: "#004d7c",
        accentPressed: "#003d63",
        accentMuted: "#0e6fa1",
        accentTint: "#d5eaf6",
        accentBorder: "#005e8f",
        primary: "#005e8f",
        primaryHover: "#004d7c",
        primaryPressed: "#003d63",
        primaryHighlight: "#0073b0",
        primaryTextSoft: "#004d7c",
        primaryTint: "#d5eaf6",
        btnOkBg: "#09672e",
        btnOkHover: "#075325",
        btnOkPressed: "#06401d",

        // Semantic status
        ok: "#09672e",
        okBright: "#09672e",
        okHover: "#0d7d39",
        okDark: "#075325",
        okPressed: "#06401d",
        okTint: "#d6f0da",
        okBorder: "#09672e",
        warn: "#845000",
        warnBright: "#845000",
        warnHover: "#6b4100",
        warnTint: "#f8eace",
        warnBorder: "#b87a1a",
        danger: "#a92227",
        dangerBase: "#a92227",
        dangerHover: "#8f1b20",
        dangerPressed: "#761418",
        dangerDark: "#8f1b20",
        dangerDeep: "#6c1216",
        dangerBright: "#a92227",
        dangerTint: "#ffe4e1",
        dangerBorder: "#a92227",
        info: "#005e8f",
        infoBright: "#0073b0",
        infoHover: "#004d7c",
        infoTint: "#d5eaf6",
        purple: "#6d28d9",
        purpleHover: "#5b21b6",

        // CheckBox / Slider / ScrollBar
        checkBg: "#fdfdfd",
        checkBgHover: "#ececec",
        checkBgChecked: "#d5eaf6",
        checkBgDown: "#d7d7d7",
        checkBorder: "#7a7a7a",
        checkBorderHover: "#5e5e5e",
        checkBorderChecked: "#005e8f",
        checkMark: "#005e8f",
        sliderTrack: "#d1d1d1",
        sliderFill: "#005e8f",
        sliderHandle: "#005e8f",
        sliderHandleHover: "#004d7c",
        sliderHandlePressed: "#003d63",
        sliderHandleBorder: "#fcfcfc",
        scrollTrack: "#e3e3e3",
        scrollBorder: "#d1d1d1",
        scrollThumb: "#9e9e9e",
        scrollThumbHover: "#004d7c",
        scrollThumbPressed: "#005e8f",

        // Charts / Stats / Timeline
        chartCpu: "#005e8f",
        chartCpuTotal: "#0073b0",
        chartGpu: "#09672e",
        chartGpuTotal: "#6d28d9",
        chartVram: "#845000",
        chartNet: "#a92227",
        timelineBg: "#ececec",
        timelineRecBar: "#005e8f",
        timelineMotionBar: "#b87a1a",
        timelinePlayhead: "#a92227"
    },

    badges: {
        viewStyle: "tab",
        viewBg: "transparent",
        viewBgHover: "#e4e4e4",
        viewBgPressed: "#d4d4d4",
        viewBgActive: "#b7daed",
        viewBorder: "transparent",
        viewBorderHover: "transparent",
        viewBorderActive: "#005e8f",
        viewSearchBorder: "#005e8f",
        viewText: "#4d4d4d",
        viewTextHover: "#1d1d1d",
        viewTextActive: "#1d1d1d",
        viewTextCustom: "#1d1d1d",
        viewBorderWidth: 0,
        viewRadius: 0,
        viewUnderlineHeight: 3,
        viewUppercase: false,
        viewBold: false,
        viewFontSize: 15,
        viewHeight: 52,
        viewPaddingX: 12,
        viewIconSpacing: 6,

        groupPillBg: "#fdfdfd",
        groupPillBgHover: "#e4e4e4",
        groupPillBgActive: "#b7daed",
        groupPillBgActiveHover: "#a4cfe8",
        groupPillBorder: "#c4c4c4",
        groupPillBorderHover: "#7a7a7a",
        groupPillBorderActive: "#005e8f",
        groupPillRadius: 6,
        groupPillHeight: 36,
        groupTitleText: "#1d1d1d",
        groupTitleTextHover: "#111111",
        groupTitleTextActive: "#005e8f",
        groupSubtitleText: "#004d7c",
        groupChevron: "#4d4d4d",
        groupChevronHover: "#005e8f",
        groupFrameBorder: "#c4c4c4",
        groupFrameBorderHover: "#7a7a7a",
        groupFrameBorderActive: "#005e8f",
        groupFrameRadius: 6,

        chipBg: "#ececec",
        chipBorder: "#c4c4c4",
        chipText: "#1d1d1d",
        chipAccentBg: "#d5eaf6",
        chipAccentBorder: "#005e8f",
        chipAccentText: "#004d7c",
        chipOkBg: "#d6f0da",
        chipOkBorder: "#09672e",
        chipOkText: "#09672e",
        chipWarnBg: "#f8eace",
        chipWarnBorder: "#b87a1a",
        chipWarnText: "#845000",
        chipDangerBg: "#ffe4e1",
        chipDangerBorder: "#a92227",
        chipDangerText: "#a92227"
    },

    icons: {
        defaultColor: "#1d1d1d",
        muted: "#4d4d4d",
        hover: "#111111",
        active: "#005e8f",
        onAccent: "#fcfcfc",
        onDanger: "#ffffff",
        accent: "#005e8f",
        primary: "#005e8f",
        ok: "#09672e",
        warn: "#845000",
        danger: "#a92227",
        info: "#005e8f",
        recolorStaticSvgs: true,

        quit: "#ffffff",
        pin: "#1d1d1d",
        pinHover: "#111111",
        pinActive: "#005e8f",
        fullscreen: "#1d1d1d",
        fullscreenActive: "#005e8f",
        fullscreenHover: "#111111",
        minimize: "#1d1d1d",
        minimizeHover: "#111111",
        options: "#1d1d1d",
        optionsHover: "#111111",
        optionsUpdate: "#09672e",
        optionsUpdateHover: "#0d7d39",
        newWindow: "#1d1d1d",
        newWindowHover: "#111111",
        archive: "#1d1d1d",
        archiveHover: "#111111",
        instructions: "#1d1d1d",
        instructionsHover: "#111111",
        stats: "#1d1d1d",
        statsActive: "#005e8f",
        statsHover: "#111111",
        nvrStatus: "#fcfcfc",
        nvrView: "#1d1d1d",
        nvrViewCustom: "#1d1d1d",
        nvrViewHover: "#111111",
        nvrViewLed: "#005e8f",
        group: "#1d1d1d",
        groupActive: "#005e8f",
        groupHover: "#111111",
        groupAccent: "#005e8f",
        search: "#1d1d1d",
        searchActive: "#005e8f",
        searchHover: "#111111",
        gridToggle: "#1d1d1d",
        gridToggleActive: "#fcfcfc",
        gridToggleHover: "#111111",
        moreTools: "#1d1d1d",
        moreToolsHover: "#111111",
        sidebar: "#1d1d1d",
        sidebarHover: "#111111",
        sidebarActive: "#005e8f"
    },

    topBar: {
        style: "fullwidth",
        defaultOverlapMode: "push",
        viewsAlignment: "left",
        showToolLabels: true,
        showToolLabelsMinWidth: 1200,
        bgColor: "#f7f7f7",
        borderColor: "#d1d1d1",
        dividerColor: "#d1d1d1",
        dividerHeight: 24,
        hasBottomBorder: true,
        height: 52,
        auxHeight: 52,
        topHiddenInset: 0,
        radius: 0,
        paddingX: 8,
        spacing: 4,
        buttonSize: 36,
        buttonRadius: 6,
        buttonBg: "transparent",
        buttonBgHover: "#e4e4e4",
        buttonBgPressed: "#d4d4d4",
        buttonBorder: "transparent",
        buttonBorderWidth: 0
    },

    // Video overlays stay light-on-dark in both Cloud Dark and Cloud Light
    osd: {
        bg: "#99121212",
        bgStrong: "#cc121212",
        border: "#404040",
        borderAccent: "#57c0e6",
        borderWidth: 0,
        radius: 4,
        text: "#eeeeee",
        textMuted: "#b4b4b4",
        accent: "#57c0e6",
        ok: "#6bd586",
        warn: "#edbb64",
        danger: "#f98f87",
        actionBarBgBase: "#171717",
        actionBarBorderBase: "#404040",
        ptzBg: "#d91f1f1f",
        ptzBorder: "#57c0e6"
    },

    typography: {
        sizeXs: 11,
        sizeSm: 12,
        sizeBase: 14,
        sizeMd: 15,
        sizeLg: 18,
        sizeTitle: 20,
        sizeHero: 24
    },

    metrics: {
        controlHeight: 36,
        inputHeight: 36,
        settingsSidebarWidth: 236,
        settingsNavItemHeight: 42,
        buttonRadius: 6,
        cardRadius: 6,
        dialogRadius: 6,
        inputRadius: 6,
        gridCellEmptyBorder: "#c4c4c4",
        gridCellActiveBorder: "#005e8f"
    }
};

var THEMES = {
    "default": DEFAULT_THEME,
    "kvision-grey": KVISION_GREY_THEME,
    "kvision-light": KVISION_LIGHT_THEME,
    "cloud-dark": CLOUD_DARK_THEME,
    "cloud-light": CLOUD_LIGHT_THEME
};

var THEME_ORDER = ["default", "kvision-grey", "kvision-light", "cloud-dark", "cloud-light"];

function isPlainObject(val) {
    return val !== null && typeof val === "object" && !Array.isArray(val);
}

function deepMerge(base, override) {
    var result = {};
    var key;
    if (isPlainObject(base)) {
        for (key in base) {
            if (Object.prototype.hasOwnProperty.call(base, key)) {
                var bv = base[key];
                result[key] = isPlainObject(bv) ? deepMerge(bv, {}) : bv;
            }
        }
    }
    if (isPlainObject(override)) {
        for (key in override) {
            if (Object.prototype.hasOwnProperty.call(override, key)) {
                var ov = override[key];
                if (isPlainObject(ov) && isPlainObject(result[key])) {
                    result[key] = deepMerge(result[key], ov);
                } else {
                    result[key] = ov;
                }
            }
        }
    }
    return result;
}

function normalizeThemeId(themeId) {
    var key = String(themeId || "default");
    if (Object.prototype.hasOwnProperty.call(THEMES, key)) {
        return key;
    }
    return "default";
}

function normalizeWebUiThemeId(themeId) {
    var key = String(themeId || "follow");
    if (key === "follow" || Object.prototype.hasOwnProperty.call(THEMES, key)) {
        return key;
    }
    return "follow";
}

function resolveTheme(themeId) {
    var key = normalizeThemeId(themeId);
    if (key === "default") {
        return DEFAULT_THEME;
    }
    return deepMerge(DEFAULT_THEME, THEMES[key]);
}

function listThemes() {
    var list = [];
    for (var i = 0; i < THEME_ORDER.length; ++i) {
        var id = THEME_ORDER[i];
        var t = THEMES[id];
        if (t) {
            list.push({
                id: t.id || id,
                name: t.name || id,
                isDark: t.isDark !== false
            });
        }
    }
    return list;
}

// Converts a theme spec into a flat dictionary of CSS custom properties for src/remote.html
function toWebUiTokens(themeId) {
    var spec = resolveTheme(themeId);
    var p = spec.palette;
    var b = spec.badges;
    var m = spec.metrics;
    var dark = spec.isDark !== false;
    return {
        id: spec.id,
        name: spec.name,
        isDark: dark,
        bg: p.bgWindow,
        sidebar: p.bgSidebar,
        card: p.bgPanel,
        ctrl: p.bgSurface,
        ctrlAlt: p.bgSurfaceAlt,
        ctrlHover: p.bgHover,
        inputBg: p.bgInput,
        border: p.border,
        borderSubtle: p.borderSubtle,
        borderStrong: p.borderStrong,
        borderHover: p.borderHover,
        text: p.textBright,
        textPrimary: p.textPrimary,
        textSecondary: p.textSecondary,
        muted: p.textMuted,
        subtle: p.textSubtle,
        onAccent: p.textOnAccent,
        onPrimary: p.textOnPrimary,
        onOk: p.textOnOk,
        btnOkBg: p.btnOkBg,
        btnOkHover: p.btnOkHover,
        tableStripe: dark ? (spec.id === "kvision-grey" ? "#424242" : (spec.id === "cloud-dark" ? "#242424" : "#151d24")) : (spec.id === "cloud-light" ? "#f3f3f3" : "#f1f5f9"),
        tableHover: dark ? (spec.id === "kvision-grey" ? "#5a5a5a" : (spec.id === "cloud-dark" ? "#383838" : "#1f2b37")) : (spec.id === "cloud-light" ? "#d7d7d7" : "#e2e8f0"),
        gridBorder: m.gridCellEmptyBorder,
        accent: p.accent,
        accentHover: p.accentHover,
        accentBg: p.accentTint,
        warn: p.primary,
        warnHover: p.primaryHover,
        warnBg: p.primaryTint,
        warnText: p.primaryTextSoft,
        ok: p.ok,
        okBright: p.okBright,
        okHover: p.okHover,
        okBg: p.okTint,
        err: p.danger,
        errBg: p.dangerTint,
        info: p.info,
        infoBg: p.infoTint,
        purple: p.purple,
        badgeBg: b.chipBg,
        badgeBorder: b.chipBorder,
        badgeText: b.chipText,
        chartBg: p.bgInput,
        chartGrid: p.borderSubtle,
        chartTotal: p.chartVram,
        chartApp: p.chartGpu,
        chartNet: p.chartCpu,
        backdrop: dark ? "rgba(0,0,0,0.68)" : "rgba(15,23,42,0.45)",
        shadow: dark ? "0 18px 48px rgba(0,0,0,0.55)" : "0 18px 48px rgba(15,23,42,0.18)",
        radiusCard: m.cardRadius + "px",
        radiusCtrl: m.radiusMd + "px"
    };
}

function allWebUiTokens() {
    var map = {};
    for (var i = 0; i < THEME_ORDER.length; ++i) {
        var id = THEME_ORDER[i];
        map[id] = toWebUiTokens(id);
    }
    return map;
}
