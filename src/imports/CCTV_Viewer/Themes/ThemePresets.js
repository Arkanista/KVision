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
        viewBg: "#484848",
        viewBgHover: "#5e5e5e",
        viewBgPressed: "#262626",
        viewBgActive: "#2dd4bf",
        viewBorder: "#6c6c6c",
        viewBorderHover: "#a6a6a6",
        viewBorderActive: "#2dd4bf",
        viewSearchBorder: "#2dd4bf",
        viewText: "#dcdcdc",
        viewTextHover: "#ffffff",
        viewTextActive: "#1a1a1a",
        viewTextCustom: "#eeeeee",
        groupPillBg: "#404040",
        groupPillBgHover: "#545454",
        groupPillBgActive: "#344a48",
        groupPillBgActiveHover: "#3c5654",
        groupPillBorder: "#7a7a7a",
        groupPillBorderHover: "#fbbf24",
        groupPillBorderActive: "#2dd4bf",
        groupTitleText: "#eeeeee",
        groupTitleTextHover: "#ffffff",
        groupTitleTextActive: "#2dd4bf",
        groupSubtitleText: "#99f6e4",
        groupChevron: "#cccccc",
        groupChevronHover: "#2dd4bf",
        groupFrameBorder: "#7a7a7a",
        groupFrameBorderHover: "#a6a6a6",
        groupFrameBorderActive: "#2dd4bf",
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
        info: "#38bdf8",
        quit: "#ffffff",
        pin: "#cccccc",
        pinHover: "#ffffff",
        pinActive: "#2dd4bf",
        fullscreen: "#4ade80",
        fullscreenActive: "#86efac",
        fullscreenHover: "#86efac",
        minimize: "#38bdf8",
        minimizeHover: "#7dd3fc",
        options: "#f59e0b",
        optionsHover: "#fbbf24",
        optionsUpdate: "#4ade80",
        optionsUpdateHover: "#86efac",
        newWindow: "#c084fc",
        newWindowHover: "#d8b4fe",
        archive: "#2dd4bf",
        archiveHover: "#5eead4",
        instructions: "#fbbf24",
        instructionsHover: "#fde047",
        stats: "#cccccc",
        statsActive: "#4ade80",
        statsHover: "#ffffff",
        nvrStatus: "#1a1a1a",
        nvrView: "#cccccc",
        nvrViewCustom: "#eeeeee",
        nvrViewHover: "#ffffff",
        nvrViewLed: "#2dd4bf",
        group: "#cccccc",
        groupActive: "#2dd4bf",
        groupHover: "#ffffff",
        groupAccent: "#f59e0b",
        search: "#cccccc",
        searchActive: "#2dd4bf",
        searchHover: "#2dd4bf",
        gridToggle: "#cccccc",
        gridToggleActive: "#1a1a1a",
        gridToggleHover: "#ffffff",
        moreTools: "#cccccc",
        moreToolsHover: "#ffffff",
        sidebar: "#cccccc",
        sidebarHover: "#ffffff",
        sidebarActive: "#2dd4bf"
    },

    topBar: {
        bgColor: "#2c2c2c",
        borderColor: "#5e5e5e",
        dividerColor: "#5e5e5e",
        buttonBg: "#484848",
        buttonBgHover: "#5e5e5e",
        buttonBgPressed: "#262626",
        buttonBorder: "#6c6c6c"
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
        viewBg: "#f1f5f9",
        viewBgHover: "#e2e8f0",
        viewBgPressed: "#cbd5e1",
        viewBgActive: "#0f766e",
        viewBorder: "#cbd5e1",
        viewBorderHover: "#64748b",
        viewBorderActive: "#0f766e",
        viewSearchBorder: "#0f766e",
        viewText: "#334155",
        viewTextHover: "#0f172a",
        viewTextActive: "#ffffff",
        viewTextCustom: "#0f172a",
        groupPillBg: "#f1f5f9",
        groupPillBgHover: "#e2e8f0",
        groupPillBgActive: "#ccfbf1",
        groupPillBgActiveHover: "#99f6e4",
        groupPillBorder: "#94a3b8",
        groupPillBorderHover: "#c2410c",
        groupPillBorderActive: "#0f766e",
        groupTitleText: "#1e293b",
        groupTitleTextHover: "#0f172a",
        groupTitleTextActive: "#0f766e",
        groupSubtitleText: "#115e59",
        groupChevron: "#475569",
        groupChevronHover: "#0f766e",
        groupFrameBorder: "#94a3b8",
        groupFrameBorderHover: "#475569",
        groupFrameBorderActive: "#0f766e",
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
        info: "#0369a1",
        quit: "#ffffff",
        pin: "#475569",
        pinHover: "#0f172a",
        pinActive: "#0f766e",
        fullscreen: "#15803d",
        fullscreenActive: "#166534",
        fullscreenHover: "#166534",
        minimize: "#0369a1",
        minimizeHover: "#075985",
        options: "#c2410c",
        optionsHover: "#9a3412",
        optionsUpdate: "#15803d",
        optionsUpdateHover: "#166534",
        newWindow: "#7c3aed",
        newWindowHover: "#6d28d9",
        archive: "#0f766e",
        archiveHover: "#115e59",
        instructions: "#b45309",
        instructionsHover: "#92400e",
        stats: "#475569",
        statsActive: "#15803d",
        statsHover: "#0f172a",
        nvrStatus: "#ffffff",
        nvrView: "#475569",
        nvrViewCustom: "#1e293b",
        nvrViewHover: "#0f172a",
        nvrViewLed: "#0f766e",
        group: "#475569",
        groupActive: "#0f766e",
        groupHover: "#0f172a",
        groupAccent: "#c2410c",
        search: "#475569",
        searchActive: "#0f766e",
        searchHover: "#0f766e",
        gridToggle: "#475569",
        gridToggleActive: "#ffffff",
        gridToggleHover: "#0f172a",
        moreTools: "#475569",
        moreToolsHover: "#0f172a",
        sidebar: "#475569",
        sidebarHover: "#0f172a",
        sidebarActive: "#0f766e"
    },

    topBar: {
        bgColor: "#ffffff",
        borderColor: "#cbd5e1",
        dividerColor: "#cbd5e1",
        hasBottomBorder: true,
        buttonBg: "#f1f5f9",
        buttonBgHover: "#e2e8f0",
        buttonBgPressed: "#cbd5e1",
        buttonBorder: "#cbd5e1"
    },

    metrics: {
        gridCellEmptyBorder: "#7b8794",
        gridCellSelectedBorder: "#0f766e",
        gridCellHoverBorder: "#c2410c"
    }
};

var THEMES = {
    "default": DEFAULT_THEME,
    "kvision-grey": KVISION_GREY_THEME,
    "kvision-light": KVISION_LIGHT_THEME
};

var THEME_ORDER = ["default", "kvision-grey", "kvision-light"];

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
        tableStripe: dark ? (spec.id === "kvision-grey" ? "#424242" : "#151d24") : "#f1f5f9",
        tableHover: dark ? (spec.id === "kvision-grey" ? "#5a5a5a" : "#1f2b37") : "#e2e8f0",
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
