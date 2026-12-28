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
        chipDangerText: "#ef4444"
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

var THEMES = {
    "default": DEFAULT_THEME
};

var THEME_ORDER = ["default"];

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
