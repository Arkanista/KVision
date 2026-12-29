import QtQml 2.12
import QtQuick 2.12
import QtQuick.Shapes 1.12
import QtQuick.Window 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtQuick.Dialogs 1.3
import Qt.labs.settings 1.0
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Models 1.0
import CCTV_Viewer.Utils 1.0
import CCTV_Viewer.Themes 1.0
import CCTV_Viewer.Hikvision 1.0
import Qt.labs.platform 1.1 as Platform

ApplicationWindow {
    id: rootWindow

    title: (Context.isAuxiliary ? qsTr("LNG_00018") : qsTr("LNG_00003")) + " " + Qt.application.version

    visible: false
    property bool placementRestored: false
    property string lastHandledPlacementResetEpoch: String(Context.readSetting("", "placementResetEpoch", "") || "")
    readonly property string windowPlacementCategory: Context.isAuxiliary ? ("AuxiliaryWindow_" + Context.auxiliaryId) : "RootWindow"

    WindowVisibilityWatcher {
        id: windowVisibilityWatcher
        target: rootWindow
        enabled: rootWindow.isStartupComplete && generalSettings.pauseRenderWhenMinimized
    }

    property bool isWindowMinimized: rootWindow.visibility === Window.Minimized
    readonly property bool isEffectivelyMinimized: windowVisibilityWatcher.paused
    property int lastNonMinimizedVisibility: Window.Windowed
    property bool closeAccepted: false
    property string lastLoadedModelsJson: ""
    property string lastSavedModelsJson: ""
    property string lastLoadedRecordersJson: Context.readSetting("Hikvision", "recordersJson", "[]")
    property string lastSavedRecordersJson: Context.readSetting("Hikvision", "recordersJson", "[]")
    property double lastRecordersSaveTime: 0
    property bool isSyncing: false
    property bool topBarAutoCollapse: !viewSettings.showTopBarByDefault
    readonly property string effectiveTopBarOverlapMode: (viewSettings.topBarOverlapMode === "overlay" || viewSettings.topBarOverlapMode === "push") ? viewSettings.topBarOverlapMode : Theme.topBarDefaultOverlapMode
    readonly property bool isPlaybackWindowOpen: Boolean(playbackWindowLoader.active && playbackWindowLoader.item && playbackWindowLoader.item.visible)

    color: Theme.bgWindow
    font.pixelSize: Theme.fontSizeBase
    palette {
        window: Theme.bgWindow
        windowText: Theme.textPrimary
        base: Theme.bgInput
        alternateBase: Theme.bgPanel
        text: Theme.textPrimary
        button: Theme.bgSurface
        buttonText: Theme.textPrimary
        brightText: Theme.textPrimary
        highlight: Theme.accent
        highlightedText: Theme.textOnAccent
        light: Theme.bgSurface
        midlight: Theme.bgHover
        mid: Theme.border
        dark: Theme.bgSidebar
        shadow: "black"
        toolTipBase: Theme.bgPopup
        toolTipText: Theme.textPrimary
    }

    onClosing: {
        if (!closeAccepted) {
            close.accepted = false;
            quitConfirmDialog.open();
        }
    }

    Timer {
        id: restoreVisibilityTimer
        interval: 150
        repeat: false
        property int targetVisibility: Window.Windowed
        onTriggered: {
            if (targetVisibility === Window.FullScreen) {
                rootWindow.showFullScreen();
            } else if (targetVisibility === Window.Maximized) {
                rootWindow.showMaximized();
            } else {
                rootWindow.showNormal();
            }
        }
    }

    Timer {
        id: saveTimer
        interval: 350
        repeat: false
        onTriggered: {
            if (rootWindow.isSyncing) return;
            if (!Context.isAuxiliary && rootWindow.isStartupComplete && stackLayout.currentIndex >= 0 && rootWindow.isLayoutIndexVisible(stackLayout.currentIndex)) {
                rootWindow.lastSavedCurrentIndex = stackLayout.currentIndex;
                Context.writeSetting("MainLayout", "currentIndex", stackLayout.currentIndex);
            }
            var json = JSON.stringify(layoutsCollectionModel.toJSValue());
            rootWindow.lastSavedModelsJson = json;
            layoutsCollectionSettings.models = json;
            Context.writeSetting("ViewportsLayoutsCollection", "models", json);
            console.log("[Sync] Debounced layouts save completed.");
        }
    }

    Timer {
        id: syncEndTimer
        interval: 500
        repeat: false
        onTriggered: {
            rootWindow.isSyncing = false;
            rootWindow.ensureActiveLayoutIsVisible();
            console.log("[Sync] isSyncing set to false after safety delay.");
        }
    }

    onVisibilityChanged: {
        if (!placementRestored) {
            return;
        }
        if (visibility === Window.Minimized) {
            isWindowMinimized = true;
            return;
        }

        if (isWindowMinimized) {
            if (!Context.config.fullScreen) {
                isWindowMinimized = false;
            } else {
                return;
            }
        }

        if (visibility === Window.FullScreen) {
            Context.config.fullScreen = true;
        } else if (visibility === Window.Windowed || visibility === Window.Maximized) {
            lastNonMinimizedVisibility = visibility;
            if (active) {
                Context.config.fullScreen = false;
            }
        }
        if (placementRestored && generalSettings.rememberWindowPlacement) {
            savePlacementTimer.restart();
        }
    }

    Connections {
        target: Context.config
        function onFullScreenChanged() {
            if (!rootWindow.placementRestored) {
                return;
            }
            if (Context.config.fullScreen) {
                rootWindow.visibility = Window.FullScreen;
            } else {
                rootWindow.visibility = (rootWindow.lastNonMinimizedVisibility === Window.Maximized) ? Window.Maximized : Window.Windowed;
            }
        }
    }

    Connections {
        target: WindowPlacement
        function onPlacementSettled(win, finalState) {
            if (win !== rootWindow) {
                return;
            }
            Context.config.fullScreen = (finalState === "fullscreen");
            rootWindow.lastNonMinimizedVisibility = (finalState === "maximized") ? Window.Maximized : Window.Windowed;
            rootWindow.placementRestored = true;
        }
    }

    width: 1328
    height: 720

    // Right-to-left User Interfaces support
    LayoutMirroring.enabled: Qt.application.layoutDirection == Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    Timer {
        id: savePlacementTimer
        interval: 350
        repeat: false
        onTriggered: {
            if (rootWindow.placementRestored && generalSettings.rememberWindowPlacement) {
                WindowPlacement.savePlacement(rootWindow, rootWindow.windowPlacementCategory, Context.config.fullScreen);
            }
        }
    }
    Timer {
        id: restoreAuxWindowsTimer
        interval: 250
        repeat: false
        onTriggered: {
            if (Context.isAuxiliary || !generalSettings.rememberWindowPlacement) {
                return;
            }
            var savedIds = Context.savedOpenAuxiliaryIds();
            var limit = Math.max(0, Math.min(3, generalSettings.auxiliaryLimit));
            var spawned = 0;
            for (var i = 0; i < savedIds.length && spawned < limit; ++i) {
                var auxId = parseInt(savedIds[i], 10);
                if (!isNaN(auxId) && auxId >= 1 && auxId <= 3) {
                    Context.startAuxiliaryProcess(auxId);
                    spawned++;
                }
            }
        }
    }
    onXChanged: {
        if (placementRestored && generalSettings.rememberWindowPlacement) {
            savePlacementTimer.restart();
        }
    }
    onYChanged: {
        if (placementRestored && generalSettings.rememberWindowPlacement) {
            savePlacementTimer.restart();
        }
    }
    onScreenChanged: {
        if (placementRestored && generalSettings.rememberWindowPlacement) {
            savePlacementTimer.restart();
        }
    }
    onWidthChanged: {
        if (placementRestored && generalSettings.rememberWindowPlacement) {
            savePlacementTimer.restart();
        }
    }
    onHeightChanged: {
        if (placementRestored && generalSettings.rememberWindowPlacement) {
            savePlacementTimer.restart();
        }
    }

    property string hikvisionRecordersJson: Context.readSetting("Hikvision", "recordersJson", "[]")
    onHikvisionRecordersJsonChanged: {
        if (hikvisionRecordersJson !== lastSavedRecordersJson) {
            lastSavedRecordersJson = hikvisionRecordersJson;
            lastLoadedRecordersJson = hikvisionRecordersJson;
            lastRecordersSaveTime = Date.now();
            Context.writeSetting("Hikvision", "recordersJson", hikvisionRecordersJson);
        }
        HikvisionISAPI.clearPtzCapabilityCache();
        NvrStatusManager.onRecordersChanged(hikvisionRecordersJson);
        Qt.callLater(rootWindow.rebuildTopBarEntries);
        if (rootWindow.isStartupComplete) {
            rootWindow.reportCurrentWindowLayout();
        }
    }
    property alias viewGroupOrderJson: layoutsCollectionSettings.groupOrder
    property alias viewGroupMetaJson: layoutsCollectionSettings.groupMeta
    property alias layoutRepeater: layoutRepeater
    property alias layoutIndex: stackLayout.currentIndex
    property alias generalSettings: generalSettings
    property alias viewSettings: viewSettings
    property alias remoteSettings: remoteSettings
    property alias layoutsCollectionModel: layoutsCollectionModel
    property var auxWindowsList: []
    property var activeLayoutWindow: rootWindow
    
    // Permanent caches for NVR searches to avoid constantly reloading from network
    property var monthAvailabilitiesCache: ({})
    property var playbackSegmentsCache: ({})
    property var recordTimeSpanCache: ({})
    property var playbackMotionCache: ({})
    property var motionChannelStatusCache: ({})
    property var recorderRetentionCache: ({})
    property var recorderMotionScanned: ({})
    property var recorderClockOffsetCache: ({})

    Connections {
        target: HikvisionISAPI
        function onRecorderClockOffsetReady(recorderIp, offsetMs, success) {
            if (!recorderIp) return;
            var updated = Object.assign({}, rootWindow.recorderClockOffsetCache);
            if (success || updated[recorderIp] === undefined) {
                updated[recorderIp] = offsetMs;
                rootWindow.recorderClockOffsetCache = updated;
            }
        }
    }

    // Multi-stage Deferred Garbage Collection and Memory Trimming to prevent memory accumulation / leaks
    Timer {
        id: gcTimer
        interval: 1000
        repeat: true
        property int tickCount: 0
        onTriggered: {
            tickCount++;
            console.log("[Root] Multi-stage deferred GC and memory trim (tick " + tickCount + "/5)...");
            gc();
            Context.trimMemory();
            if (tickCount >= 5) {
                stop();
            }
        }
        function restartGC() {
            tickCount = 0;
            restart();
        }
    }
    function triggerGcDeferred() {
        gcTimer.restartGC();
    }

    // Periodic Memory Housekeeping: runs once an hour to collect QML garbage and release free heap memory to the OS
    Timer {
        id: periodicTrimTimer
        interval: 3600000 // 1 hour in milliseconds
        running: true
        repeat: true
        triggeredOnStart: false
        onTriggered: {
            console.log("[Root] Performing scheduled periodic memory trim...");
            gc();
            Context.trimMemory();
        }
    }

    onActiveChanged: {
        if (active) {
            rootWindow.activeLayoutWindow = rootWindow;
            
            if (isWindowMinimized) {
                isWindowMinimized = false;
                if (Context.config.fullScreen) {
                    restoreVisibilityTimer.targetVisibility = Window.FullScreen;
                    restoreVisibilityTimer.start();
                }
            }
        }
    }

    property bool hasNewVersion: false
    readonly property bool showUpdateGlow: rootWindow.hasNewVersion && !generalSettings.muteUpdateGlow
    property string newVersionString: ""
    property string newVersionUrl: "https://github.com/Arkanista/KVision/releases/latest"
    property bool isCheckingUpdates: false
    property string updateCheckStatus: ""

    function parseVersion(vStr) {
        var clean = String(vStr || "").trim().replace(/^v/i, "");
        var match = clean.match(/^(\d+(?:\.\d+)*)(?:-(\d+))?/);
        if (!match) {
            return { base: [0], rel: 0 };
        }
        var baseParts = match[1].split(".").map(Number);
        var rel = match[2] ? Number(match[2]) : 0;
        return { base: baseParts, rel: rel };
    }

    function compareVersions(v1, v2) {
        var parsed1 = parseVersion(v1);
        var parsed2 = parseVersion(v2);
        var len = Math.max(parsed1.base.length, parsed2.base.length);
        for (var i = 0; i < len; ++i) {
            var p1 = parsed1.base[i] || 0;
            var p2 = parsed2.base[i] || 0;
            if (p1 !== p2) {
                return p1 - p2;
            }
        }
        return parsed1.rel - parsed2.rel;
    }

    function effectiveCurrentVersion() {
        var mocked = String(Context.mockCurrentVersion || "").trim();
        return mocked !== "" ? mocked : String(Qt.application.version || "0.0.0");
    }

    function isValidUpdateChannel(raw) {
        var ch = String(raw || "").trim();
        if (ch === "") return true;
        if (/^[A-Za-z0-9._-]+\/[A-Za-z0-9._-]+$/.test(ch)) return true;
        if (ch.indexOf("https://") === 0 && ch.length > 10) return true;
        return false;
    }

    function setUpdateChannel(raw) {
        var ch = String(raw || "").trim();
        if (!isValidUpdateChannel(ch)) {
            return false;
        }
        generalSettings.updateChannel = ch;
        Context.writeSetting("", "updateChannel", ch);
        return true;
    }

    function resolveUpdateChannelEndpoints() {
        var ch = String(generalSettings.updateChannel || "").trim();
        if (ch === "") {
            ch = "Arkanista/KVision";
        }
        if (ch.indexOf("https://") === 0) {
            return {
                versionJsonUrl: ch,
                legacyApiUrl: "",
                defaultReleaseUrl: ch
            };
        }
        return {
            versionJsonUrl: "https://github.com/" + ch + "/releases/latest/download/version.json",
            legacyApiUrl: "https://api.github.com/repos/" + ch + "/releases/latest",
            defaultReleaseUrl: "https://github.com/" + ch + "/releases/latest"
        };
    }

    function applyUpdateCheckResult(latestVersion, releaseUrl) {
        var latest = String(latestVersion || "").trim();
        if (latest === "") {
            return false;
        }
        var endpoints = resolveUpdateChannelEndpoints();
        var current = effectiveCurrentVersion();
        var cmp = compareVersions(latest, current);
        if (Context.mockCurrentVersion !== "" || Context.enableLogs) {
            console.log("[Update] Comparing remote version", latest, "vs current", current, "-> diff:", cmp);
        }
        if (cmp > 0) {
            hasNewVersion = true;
            newVersionString = latest;
            var url = String(releaseUrl || "").trim();
            newVersionUrl = /^https?:\/\//i.test(url) ? url : endpoints.defaultReleaseUrl;
            updateCheckStatus = "available";
        } else {
            hasNewVersion = false;
            newVersionString = "";
            newVersionUrl = endpoints.defaultReleaseUrl;
            updateCheckStatus = "up_to_date";
        }
        isCheckingUpdates = false;
        lastUpdateCheckMs = Date.now();
        return true;
    }

    // Legacy fallback to GitHub Releases REST API — keep for ~3 releases for backwards compatibility
    function checkForUpdatesLegacy(isManual) {
        var endpoints = resolveUpdateChannelEndpoints();
        if (endpoints.legacyApiUrl === "") {
            updateCheckStatus = "error";
            isCheckingUpdates = false;
            lastUpdateCheckMs = Date.now();
            return;
        }
        if (Context.mockCurrentVersion !== "" || Context.enableLogs) {
            console.log("[Update] Falling back to legacy GitHub Releases API check:", endpoints.legacyApiUrl);
        }
        var xhr = new XMLHttpRequest();
        xhr.open("GET", endpoints.legacyApiUrl, true);
        xhr.setRequestHeader("Accept", "application/vnd.github+json");
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    try {
                        var response = JSON.parse(xhr.responseText);
                        if (!applyUpdateCheckResult(response.tag_name, response.html_url)) {
                            updateCheckStatus = "error";
                            isCheckingUpdates = false;
                            lastUpdateCheckMs = Date.now();
                        }
                    } catch (e) {
                        console.error("[Update] Failed to parse legacy GitHub API update response:", e);
                        updateCheckStatus = "error";
                        isCheckingUpdates = false;
                        lastUpdateCheckMs = Date.now();
                    }
                } else {
                    if (Context.mockCurrentVersion !== "" || Context.enableLogs || isManual) {
                        console.log("[Update] Legacy GitHub API check failed with HTTP status:", xhr.status);
                    }
                    updateCheckStatus = "error";
                    isCheckingUpdates = false;
                    lastUpdateCheckMs = Date.now();
                }
            }
        };
        xhr.send();
    }

    function checkForUpdates(isManual) {
        var endpoints = resolveUpdateChannelEndpoints();
        if (Context.mockNewVersion) {
            hasNewVersion = true;
            newVersionString = "v9.9.9 (MOCK)";
            newVersionUrl = endpoints.defaultReleaseUrl;
            updateCheckStatus = "available";
            isCheckingUpdates = false;
            return;
        }
        if (!isManual && !Context.mockCurrentVersion && (Context.isAuxiliary || Context.isFlatpak || !generalSettings.checkForUpdatesEnabled)) {
            return;
        }
        if (isCheckingUpdates) {
            return;
        }
        isCheckingUpdates = true;
        updateCheckStatus = "checking";

        var xhr = new XMLHttpRequest();
        xhr.open("GET", endpoints.versionJsonUrl, true);
        xhr.onreadystatechange = function() {
            if (xhr.readyState === XMLHttpRequest.DONE) {
                if (xhr.status === 200) {
                    try {
                        var response = JSON.parse(xhr.responseText);
                        var latestVersion = response.tag || response.version || response.tag_name || "";
                        var relUrl = response.releaseUrl || response.html_url || endpoints.defaultReleaseUrl;
                        if (applyUpdateCheckResult(latestVersion, relUrl)) {
                            return;
                        }
                    } catch (e) {
                        console.warn("[Update] Failed to parse version.json, trying legacy API fallback:", e);
                    }
                } else if (Context.mockCurrentVersion !== "" || Context.enableLogs) {
                    console.log("[Update] version.json returned HTTP", xhr.status, "- trying legacy API fallback");
                }
                checkForUpdatesLegacy(isManual);
            }
        };
        xhr.send();
    }

    Timer {
        id: updateCheckStartupTimer
        interval: 2000
        repeat: false
        running: !Context.mockNewVersion && !Context.isFlatpak && (!Context.isAuxiliary || Context.mockCurrentVersion !== "")
        onTriggered: rootWindow.checkForUpdates(false)
    }

    Timer {
        id: updateCheckPeriodicTimer
        interval: 12 * 60 * 60 * 1000 // 12 hours
        repeat: true
        running: !Context.isAuxiliary && !Context.isFlatpak && generalSettings.checkForUpdatesEnabled
        onTriggered: rootWindow.checkForUpdates(false)
    }

    QtObject {
        id: generalSettings

        property bool singleApplication: true
        property bool allowSwappingViewports: true
        property bool enableContextMenu: true
        property bool enableRemoveCamera: true
        property bool enableChangeViewportSettings: true
        property bool enableRenameCamera: true
        property bool enableStreamSelection: true
        property bool enableVideoFillMenu: true
        property bool enableMergeViewports: true
        property bool enableAddCamera: true
        property bool lockGridSize: true
        property string snapshotPath: ""
        property string videoPath: ""
        property string downloadTempMode: "default" // "default" | "custom"
        property string downloadTempPath: ""
        property bool disableAudio: false
        property int auxiliaryLimit: 1
        property bool rememberWindowPlacement: true
        property bool rememberAuxiliaryLayouts: true
        property int playbackOffsetSeconds: 120
        property int playbackTimelineHours: 2
        property bool pauseLargeGridsOnArchive: false
        property int pauseLargeGridsThreshold: 24
        property bool enableDiagnosticLogs: false
        property bool checkForUpdatesEnabled: true
        property bool muteUpdateGlow: false
        property string videoFillMode: "stretch"   // "stretch" | "fit" | "fill"
        property bool preventSleep: true
        property bool preventScreenBlanking: true
        // GPU hardware decoding: strictly opt-in ("cpu" default so upgrades never change existing behavior)
        property string videoDecodingMode: "cpu" // "cpu" | "auto"
        property int maxGpuStreams: 8            // Auto-mode layout camera threshold
        property int maxGpuSlots: 8              // Hard concurrent GPU decoder slot cap in C++
        onMaxGpuSlotsChanged: {
            if (rootWindow.isStartupComplete) {
                gpuSlotRebalanceTimer.restart();
            }
        }
        property bool allowGpuInAuxiliary: false
        // Performance profile for weaker machines (independent of CPU/GPU decoding!)
        property string performanceProfile: "normal" // "normal" | "eco" | "ultra_eco"
        property int ecoMaxFps: 12                   // Configurable grid FPS cap in Eco mode (5/8/10/12/15)
        property bool pauseRenderWhenMinimized: false
        // Global live stream preference for viewports with streamMode === 0 (Auto)
        property string liveStreamMode: "auto"   // "auto" | "main" | "sub"
        // Custom update channel ("" = default Arkanista/KVision)
        property string updateChannel: ""

        Component.onCompleted: rootWindow.loadGeneralSettings()
    }

    Settings {
        id: remoteSettings
        fileName: Context.config.fileName
        category: "RemoteControl"
        property bool enabled: false
        property string username: ""
        property string password: ""
        property string passwordHash: ""
        property int port: 8787
        property bool useHttps: true
        property string certPath: ""
        property string keyPath: ""
        property string stationName: ""
        property bool allowPrivateNetworks: true
        property bool allowLoopback: true
        property string allowedIps: ""
        property string blockedIps: ""
        property int auditLogRetentionDays: 30

        Component.onCompleted: rootWindow.loadRemoteSettings()
    }

    function computeLayoutActiveCameraCount(layoutModel) {
        if (!layoutModel) {
            return 0;
        }
        var total = (typeof layoutModel.count === "function")
            ? layoutModel.count()
            : Number(layoutModel.count || 0);
        if (isNaN(total) || total <= 0) {
            return 0;
        }
        var active = 0;
        for (var i = 0; i < total; ++i) {
            var item = layoutModel.get(i);
            if (!item) continue;
            if (item.visible === ViewportsLayoutItem.Hidden) continue;
            if (String(item.url || "").trim() !== "") {
                active++;
            }
        }
        return active;
    }

    function maybeStartGpuProbe() {
        if (VideoDecoding.checked || VideoDecoding.checking || VideoDecoding.probeCrashed) {
            return;
        }
        if (Context.isAuxiliary && !generalSettings.allowGpuInAuxiliary) {
            return;
        }
        var needsProbe = (generalSettings.videoDecodingMode === "auto");
        if (!needsProbe) {
            for (var gi = 0; gi < layoutsCollectionModel.count; ++gi) {
                var gm = layoutsCollectionModel.get(gi);
                if (gm && gm.videoDecodingMode === "gpu") {
                    needsProbe = true;
                    break;
                }
            }
        }
        if (needsProbe) {
            VideoDecoding.check();
        }
    }

    function reportCurrentWindowLayout() {
        var idx = stackLayout.currentIndex;
        var name = "";
        if (idx >= 0 && idx < layoutsCollectionModel.count) {
            var m = layoutsCollectionModel.get(idx);
            if (m) {
                name = rootWindow.formatLayoutViewLabel(idx, m);
            }
        }
        Context.reportActiveLayout(idx, name, Context.config.fullScreen);
    }

    Connections {
        target: Context.config
        function onFullScreenChanged() {
            if (rootWindow.isStartupComplete) {
                rootWindow.reportCurrentWindowLayout();
            }
        }
    }

    function resolveEffectiveHwAccel(layoutModel, isFullScreen) {
        if (VideoDecoding.probeCrashed) {
            return "none";
        }
        var layoutMode = (layoutModel && layoutModel.videoDecodingMode) ? String(layoutModel.videoDecodingMode) : "";
        if (layoutMode === "cpu") {
            return "none";
        }
        if (Context.isAuxiliary && !generalSettings.allowGpuInAuxiliary) {
            return "none";
        }
        var count = computeLayoutActiveCameraCount(layoutModel);
        if (!isFullScreen && generalSettings.performanceProfile === "ultra_eco" && count > 4) {
            return "none";
        }
        if (layoutMode === "gpu") {
            if (!VideoDecoding.checked && !VideoDecoding.checking) {
                VideoDecoding.check();
            }
            return (VideoDecoding.checked && VideoDecoding.hardwareDecoder !== "") ? "auto" : "none";
        }
        if (generalSettings.videoDecodingMode !== "auto") {
            return "none";
        }
        if (!isFullScreen && count > generalSettings.maxGpuStreams) {
            return "none";
        }
        if (!VideoDecoding.checked && !VideoDecoding.checking) {
            VideoDecoding.check();
        }
        return (VideoDecoding.checked && VideoDecoding.hardwareDecoder !== "") ? "auto" : "none";
    }

    function setLiveStreamModeForAll(mode) {
        if (mode !== "main" && mode !== "sub") {
            mode = "auto";
        }
        generalSettings.liveStreamMode = mode;
        Context.writeSetting("", "liveStreamMode", mode);
    }

    function loadRemoteSettings() {
        var rawEnabled = Context.readSetting("RemoteControl", "enabled", false);
        var diskEnabled = (rawEnabled === true || String(rawEnabled).toLowerCase() === "true");
        if (remoteSettings.enabled !== diskEnabled) {
            remoteSettings.enabled = diskEnabled;
        }
        var diskUser = String(Context.readSetting("RemoteControl", "username", "") || "");
        if (remoteSettings.username !== diskUser) {
            remoteSettings.username = diskUser;
        }
        var diskPass = String(Context.readSetting("RemoteControl", "password", "") || "");
        if (remoteSettings.password !== diskPass) {
            remoteSettings.password = diskPass;
        }
        var diskHash = String(Context.readSetting("RemoteControl", "passwordHash", "") || "");
        if (remoteSettings.passwordHash !== diskHash) {
            remoteSettings.passwordHash = diskHash;
        }
        var diskPort = parseInt(Context.readSetting("RemoteControl", "port", 8787), 10);
        if (isNaN(diskPort) || diskPort < 1024 || diskPort > 65535) {
            diskPort = 8787;
        }
        if (remoteSettings.port !== diskPort) {
            remoteSettings.port = diskPort;
        }
        var rawHttps = Context.readSetting("RemoteControl", "useHttps", true);
        var diskHttps = (rawHttps === undefined || rawHttps === null || String(rawHttps) === "")
            ? true
            : (rawHttps === true || String(rawHttps).toLowerCase() === "true");
        if (remoteSettings.useHttps !== diskHttps) {
            remoteSettings.useHttps = diskHttps;
        }
        var diskCert = String(Context.readSetting("RemoteControl", "certPath", "") || "");
        if (remoteSettings.certPath !== diskCert) {
            remoteSettings.certPath = diskCert;
        }
        var diskKey = String(Context.readSetting("RemoteControl", "keyPath", "") || "");
        if (remoteSettings.keyPath !== diskKey) {
            remoteSettings.keyPath = diskKey;
        }
        var diskStation = String(Context.readSetting("RemoteControl", "stationName", "") || "");
        if (remoteSettings.stationName !== diskStation) {
            remoteSettings.stationName = diskStation;
        }
        var rawAllowPriv = Context.readSetting("RemoteControl", "allowPrivateNetworks", true);
        var diskAllowPriv = (rawAllowPriv === undefined || rawAllowPriv === null || String(rawAllowPriv) === "")
            ? true
            : (rawAllowPriv === true || String(rawAllowPriv).toLowerCase() === "true");
        if (remoteSettings.allowPrivateNetworks !== diskAllowPriv) {
            remoteSettings.allowPrivateNetworks = diskAllowPriv;
        }
        var rawAllowLoop = Context.readSetting("RemoteControl", "allowLoopback", true);
        var diskAllowLoop = (rawAllowLoop === undefined || rawAllowLoop === null || String(rawAllowLoop) === "")
            ? true
            : (rawAllowLoop === true || String(rawAllowLoop).toLowerCase() === "true");
        if (remoteSettings.allowLoopback !== diskAllowLoop) {
            remoteSettings.allowLoopback = diskAllowLoop;
        }
        var diskAllowedIps = String(Context.readSetting("RemoteControl", "allowedIps", "") || "");
        if (remoteSettings.allowedIps !== diskAllowedIps) {
            remoteSettings.allowedIps = diskAllowedIps;
        }
        var diskBlockedIps = String(Context.readSetting("RemoteControl", "blockedIps", "") || "");
        if (remoteSettings.blockedIps !== diskBlockedIps) {
            remoteSettings.blockedIps = diskBlockedIps;
        }
        RemoteControl.setAccessPolicy(diskAllowPriv, diskAllowLoop, diskAllowedIps, diskBlockedIps);
        var rawRetention = Context.readSetting("RemoteControl", "auditLogRetentionDays", -1);
        var diskRetention = parseInt(rawRetention, 10);
        if (isNaN(diskRetention) || diskRetention < 1) {
            diskRetention = 30;
            Context.writeSetting("RemoteControl", "auditLogRetentionDays", 30);
        } else if (diskRetention > 3650) {
            diskRetention = 3650;
        }
        if (remoteSettings.auditLogRetentionDays !== diskRetention) {
            remoteSettings.auditLogRetentionDays = diskRetention;
        }
        RemoteControl.setAuditLogRetentionDays(diskRetention);
    }

    function saveRemoteStationName(name) {
        var trimmed = String(name || "").trim();
        remoteSettings.stationName = trimmed;
        Context.writeSetting("RemoteControl", "stationName", trimmed);
    }

    function saveRemoteAccessPolicy(allowPrivate, allowLoopback, allowRules, blockRules) {
        var priv = !!allowPrivate;
        var loop = !!allowLoopback;
        var aRules = String(allowRules || "");
        var bRules = String(blockRules || "");
        remoteSettings.allowPrivateNetworks = priv;
        remoteSettings.allowLoopback = loop;
        remoteSettings.allowedIps = aRules;
        remoteSettings.blockedIps = bRules;
        Context.writeSetting("RemoteControl", "allowPrivateNetworks", priv);
        Context.writeSetting("RemoteControl", "allowLoopback", loop);
        Context.writeSetting("RemoteControl", "allowedIps", aRules);
        Context.writeSetting("RemoteControl", "blockedIps", bRules);
        RemoteControl.setAccessPolicy(priv, loop, aRules, bRules);
    }

    function saveRemoteFormDraft(username, password, port, useHttps, certPath, keyPath) {
        var u = String(username || "").trim();
        var pw = String(password || "");
        var tls = (useHttps === undefined) ? true : !!useHttps;
        var cp = String(certPath || "").trim();
        var kp = String(keyPath || "").trim();
        var p = parseInt(port, 10);

        if (u !== remoteSettings.username) {
            remoteSettings.passwordHash = "";
            Context.writeSetting("RemoteControl", "passwordHash", "");
        }
        remoteSettings.username = u;
        remoteSettings.password = pw;
        remoteSettings.useHttps = tls;
        remoteSettings.certPath = cp;
        remoteSettings.keyPath = kp;
        Context.writeSetting("RemoteControl", "username", u);
        Context.writeSetting("RemoteControl", "password", pw);
        Context.writeSetting("RemoteControl", "useHttps", tls);
        Context.writeSetting("RemoteControl", "certPath", cp);
        Context.writeSetting("RemoteControl", "keyPath", kp);

        if (!isNaN(p) && p >= 1024 && p <= 65535) {
            remoteSettings.port = p;
            Context.writeSetting("RemoteControl", "port", p);
        }
    }

    function enableRemoteControl(username, password, port, useHttps, certPath, keyPath) {
        var u = String(username || "").trim();
        var pw = String(password || "");
        var p = parseInt(port, 10);
        var tls = (useHttps === undefined) ? true : !!useHttps;
        var cp = String(certPath || "").trim();
        var kp = String(keyPath || "").trim();
        if (u === "" || isNaN(p) || p < 1024 || p > 65535) {
            return false;
        }
        var hash = remoteSettings.passwordHash;
        if (pw !== "" || u !== remoteSettings.username) {
            if (pw.length < 8) {
                return false;
            }
            hash = RemoteControl.hashPassword(u, pw);
        }
        if (hash.length !== 32) {
            return false;
        }
        if (!RemoteControl.start(p, u, hash, tls, cp, kp)) {
            return false;
        }
        remoteSettings.username = u;
        if (pw !== "") {
            remoteSettings.password = pw;
        }
        remoteSettings.passwordHash = hash;
        remoteSettings.port = p;
        remoteSettings.useHttps = tls;
        remoteSettings.certPath = cp;
        remoteSettings.keyPath = kp;
        remoteSettings.enabled = true;
        Context.writeSetting("RemoteControl", "username", u);
        Context.writeSetting("RemoteControl", "password", remoteSettings.password);
        Context.writeSetting("RemoteControl", "passwordHash", hash);
        Context.writeSetting("RemoteControl", "port", p);
        Context.writeSetting("RemoteControl", "useHttps", tls);
        Context.writeSetting("RemoteControl", "certPath", cp);
        Context.writeSetting("RemoteControl", "keyPath", kp);
        Context.writeSetting("RemoteControl", "enabled", true);
        return true;
    }

    function disableRemoteControl() {
        RemoteControl.stop();
        remoteSettings.enabled = false;
        Context.writeSetting("RemoteControl", "enabled", false);
    }

    property bool remoteStatsActive: false
    property double lastUpdateCheckMs: 0
    onRemoteStatsActiveChanged: updateSystemStatsActive()
    function updateSystemStatsActive() {
        SystemStats.active = statsPanel.visible || rootWindow.remoteStatsActive;
    }

    function saveAuxiliaryLayoutIndex() {
        if (!Context.isAuxiliary || Context.auxiliaryId <= 0) {
            return;
        }
        var idx = (stackLayout.currentIndex >= 0 && rootWindow.isLayoutIndexVisible(stackLayout.currentIndex))
            ? stackLayout.currentIndex
            : -1;
        windowLayoutSettings.currentIndex = idx;
        Context.writeSetting("AuxiliaryLayout_" + Context.auxiliaryId, "currentIndex", idx);
    }

    function performCleanRestart(skipFlush) {
        if (!skipFlush) {
            rootWindow.flushSettingsToDisk();
            if (generalSettings.rememberWindowPlacement) {
                WindowPlacement.savePlacement(rootWindow, rootWindow.windowPlacementCategory, Context.config.fullScreen);
                if (!Context.isAuxiliary) {
                    RemoteControl.broadcastAuxiliaryCommand("save-placement", 400);
                    Context.prepareForExitOrRestart();
                }
            } else if (!Context.isAuxiliary) {
                Context.clearSavedOpenAuxiliaryIds();
            }
        }
        if (!Context.isAuxiliary) {
            RemoteControl.broadcastAuxiliaryCommand("close", 300);
        }
        Context.restartApplication();
    }

    function performCleanQuit() {
        if (!Context.isAuxiliary && !rootWindow.isSyncing) {
            rootWindow.flushSettingsToDisk();
        } else if (saveTimer.running) {
            saveTimer.stop();
            if (!rootWindow.isSyncing) {
                var json = JSON.stringify(layoutsCollectionModel.toJSValue());
                rootWindow.lastSavedModelsJson = json;
                layoutsCollectionSettings.models = json;
                console.log("[Sync] Emergency immediate layouts save completed on close.");
            }
        }
        if (generalSettings.rememberWindowPlacement) {
            WindowPlacement.savePlacement(rootWindow, rootWindow.windowPlacementCategory, Context.config.fullScreen);
            if (!Context.isAuxiliary) {
                RemoteControl.broadcastAuxiliaryCommand("save-placement", 400);
                Context.prepareForExitOrRestart();
            }
        } else if (!Context.isAuxiliary) {
            Context.clearSavedOpenAuxiliaryIds();
        }
        if (Context.isAuxiliary && generalSettings.rememberAuxiliaryLayouts) {
            rootWindow.saveAuxiliaryLayoutIndex();
        }
        if (!Context.isAuxiliary) {
            RemoteControl.broadcastAuxiliaryCommand("close", 300);
        }
        rootWindow.closeAccepted = true;
        rootWindow.hide();
        Qt.quit();
    }

    function applyLocalWindowPlacementReset() {
        savePlacementTimer.stop();
        rootWindow.placementRestored = false;
        Context.config.fullScreen = false;
        rootWindow.lastNonMinimizedVisibility = Window.Windowed;
        WindowPlacement.resetWindowToDefault(rootWindow);
    }

    function resetAllWindowPlacements() {
        savePlacementTimer.stop();
        WindowPlacement.clearAllSavedPlacements();
        Context.clearSavedOpenAuxiliaryIds();
        var epoch = String(Date.now());
        rootWindow.lastHandledPlacementResetEpoch = epoch;
        Context.writeSetting("", "placementResetEpoch", epoch);
        rootWindow.applyLocalWindowPlacementReset();
        if (!Context.isAuxiliary) {
            RemoteControl.broadcastAuxiliaryCommand("reset-placement", 400);
        }
    }

    Timer {
        id: remoteRestartTimer
        interval: 250
        repeat: false
        property bool skipFlush: false
        onTriggered: rootWindow.performCleanRestart(remoteRestartTimer.skipFlush)
    }

    Timer {
        id: gpuSlotRebalanceTimer
        interval: 300
        repeat: false
        onTriggered: {
            VideoDecoding.maxHwDecoders = generalSettings.maxGpuSlots;
            var activeView = (stackLayout.currentIndex >= 0 && stackLayout.currentIndex < layoutRepeater.count)
                ? layoutRepeater.itemAt(stackLayout.currentIndex)
                : null;
            if (activeView && typeof activeView.rebalanceGpuSlots === "function") {
                activeView.rebalanceGpuSlots();
            }
        }
    }

    Timer {
        id: remoteStatsLeaseTimer
        interval: 8000
        repeat: false
        onTriggered: rootWindow.remoteStatsActive = false
    }

    Connections {
        target: RemoteControl
        enabled: true
        function onRemoteConfigChangedByCli() {
            rootWindow.loadRemoteSettings();
        }
        function onStatusRequested() {
            VideoDecoding.refreshStats();
            var layoutsList = [];
            for (var i = 0; i < layoutsCollectionModel.count; ++i) {
                var m = layoutsCollectionModel.get(i);
                if (!m || !m.visible) continue;
                layoutsList.push({
                    index: i,
                    name: rootWindow.formatLayoutViewLabel(i, m),
                    badgeColor: (m.badgeColor && m.badgeColor !== "") ? String(m.badgeColor) : Theme.accent,
                    videoDecodingMode: (m.videoDecodingMode ? String(m.videoDecodingMode) : "")
                });
            }
            var mainCurrentLayoutName = "";
            var mainCurrentLayoutBadgeColor = Theme.accent;
            if (stackLayout.currentIndex >= 0 && stackLayout.currentIndex < layoutsCollectionModel.count) {
                var curM = layoutsCollectionModel.get(stackLayout.currentIndex);
                if (curM) {
                    mainCurrentLayoutName = rootWindow.formatLayoutViewLabel(stackLayout.currentIndex, curM);
                    mainCurrentLayoutBadgeColor = (curM.badgeColor && curM.badgeColor !== "") ? String(curM.badgeColor) : Theme.accent;
                }
            }
            var mainGpuActive = 0;
            var auxWindows = [];
            var allWins = Context.activeWindows();
            for (var wi = 0; wi < allWins.length; ++wi) {
                var w = allWins[wi];
                if (!w) continue;
                if (!w.isAuxiliary) {
                    mainGpuActive = w.activeHwDecoders || 0;
                    continue;
                }
                var auxLayoutIdx = (w.layoutIndex !== undefined) ? w.layoutIndex : -1;
                var auxLayoutName = w.layoutName ? String(w.layoutName) : "";
                if (auxLayoutIdx >= 0 && auxLayoutIdx < layoutsCollectionModel.count) {
                    var auxM = layoutsCollectionModel.get(auxLayoutIdx);
                    if (auxM) {
                        auxLayoutName = rootWindow.formatLayoutViewLabel(auxLayoutIdx, auxM);
                    }
                }
                auxWindows.push({
                    auxId: w.auxId,
                    layoutIndex: auxLayoutIdx,
                    layoutName: auxLayoutName,
                    gpuActive: w.activeHwDecoders || 0,
                    fullScreen: !!w.fullScreen
                });
            }
            RemoteControl.setStatus({
                name: "KVision VMS",
                stationName: (remoteSettings.stationName && remoteSettings.stationName.trim() !== "")
                    ? remoteSettings.stationName.trim()
                    : RemoteControl.defaultStationName,
                version: Qt.application.version,
                protocol: RemoteControl.useHttps ? "HTTPS" : "HTTP",
                updateText: rootWindow.hasNewVersion ? qsTr("LNG_00885").arg(rootWindow.newVersionString) : "",
                updateStatus: rootWindow.updateCheckStatus,
                updateUrl: rootWindow.newVersionUrl,
                lastUpdateCheckMs: rootWindow.lastUpdateCheckMs,
                updateChannel: generalSettings.updateChannel !== "" ? generalSettings.updateChannel : "Arkanista/KVision",
                isCustomUpdateChannel: generalSettings.updateChannel !== "",
                layouts: layoutsList,
                auxiliaryWindows: auxWindows,
                auxiliaryLimit: generalSettings.auxiliaryLimit,
                rememberWindowPlacement: generalSettings.rememberWindowPlacement,
                rememberAuxiliaryLayouts: generalSettings.rememberAuxiliaryLayouts,
                enableDiagnosticLogs: generalSettings.enableDiagnosticLogs,
                diagnosticLog: Context.diagnosticLogInfo(),
                nvr: {
                    monitoringEnabled: NvrStatusManager.monitoringEnabled,
                    hasConfiguredRecorders: NvrStatusManager.hasConfiguredRecorders,
                    isChecking: NvrStatusManager.isChecking,
                    hasErrors: NvrStatusManager.hasErrors,
                    totalCount: NvrStatusManager.checkedRecorders.length,
                    errorCount: NvrStatusManager.errors.length
                },
                mainGpuActive: mainGpuActive,
                currentLayout: stackLayout.currentIndex,
                currentLayoutName: mainCurrentLayoutName,
                currentLayoutBadgeColor: mainCurrentLayoutBadgeColor,
                streamMode: generalSettings.liveStreamMode,
                videoDecodingMode: generalSettings.videoDecodingMode,
                performanceProfile: generalSettings.performanceProfile,
                ecoMaxFps: generalSettings.ecoMaxFps,
                maxGpuSlots: generalSettings.maxGpuSlots,
                allowGpuInAuxiliary: generalSettings.allowGpuInAuxiliary,
                gpuSlotsUsed: VideoDecoding.activeHwDecoders,
                vramGuardActive: VideoDecoding.vramGuardActive,
                hwDecoder: VideoDecoding.hardwareDecoder || "",
                fullScreen: Context.config.fullScreen,
                view: {
                    showTopBarByDefault: viewSettings.showTopBarByDefault,
                    topBarOverlapMode: viewSettings.topBarOverlapMode,
                    showChannelStatus: viewSettings.showChannelStatus,
                    showCameraInfo: viewSettings.showCameraInfo,
                    showDecodingDetails: viewSettings.showDecodingDetails,
                    hoverControlIcons: viewSettings.hoverControlIcons,
                    showInfoOnHoverOnly: viewSettings.showInfoOnHoverOnly,
                    viewportBadgeFontSize: viewSettings.viewportBadgeFontSize
                },
                theme: Theme.currentThemeId,
                webUiTheme: Theme.webUiThemeId,
                effectiveWebUiTheme: Theme.effectiveWebUiThemeId(),
                availableThemes: Theme.availableThemes,
                webUiThemeTokens: Theme.webUiTokensFor(Theme.effectiveWebUiThemeId()),
                allWebUiThemeTokens: Theme.allWebUiThemeSpecs(),
                contextMenu: {
                    enableContextMenu: generalSettings.enableContextMenu,
                    allowSwappingViewports: generalSettings.allowSwappingViewports,
                    enableRemoveCamera: generalSettings.enableRemoveCamera,
                    enableRenameCamera: generalSettings.enableRenameCamera,
                    enableChangeViewportSettings: generalSettings.enableChangeViewportSettings,
                    enableStreamSelection: generalSettings.enableStreamSelection,
                    enableVideoFillMenu: generalSettings.enableVideoFillMenu,
                    enableMergeViewports: generalSettings.enableMergeViewports,
                    enableAddCamera: generalSettings.enableAddCamera
                },
                labels: {
                    layouts: qsTr("LNG_00878"),
                    streams: qsTr("LNG_00861"),
                    auto: qsTr("LNG_00862"),
                    main: qsTr("LNG_00863"),
                    sub: qsTr("LNG_00864"),
                    globalDecodingLabel: qsTranslate("OptionsPanel", "LNG_00837"),
                    globalDecodingCpu: qsTranslate("OptionsPanel", "LNG_00838"),
                    globalDecodingAuto: qsTranslate("OptionsPanel", "LNG_00839"),
                    perfProfileLabel: qsTranslate("OptionsPanel", "LNG_00957"),
                    perfNormal: qsTranslate("OptionsPanel", "LNG_00958"),
                    perfEco: qsTranslate("OptionsPanel", "LNG_00959"),
                    ecoMaxFpsLabel: qsTranslate("OptionsPanel", "LNG_00989"),
                    perfUltraEco: qsTranslate("OptionsPanel", "LNG_00960"),
                    applyAllLayoutsDecoding: qsTr("LNG_00954"),
                    maxGpuSlots: qsTr("LNG_00891"),
                    allowGpuInAux: qsTr("LNG_00841"),
                    auxWindowLabel: qsTr("LNG_00940"),
                    auxNoLayout: qsTr("LNG_00941"),
                    mainWindowLabel: qsTr("LNG_00942"),
                    clearLayout: qsTr("LNG_00943"),
                    layoutDecodingSection: qsTr("LNG_00944"),
                    modeDefault: qsTr("LNG_00856"),
                    modeGpu: qsTr("LNG_00857"),
                    modeCpu: qsTr("LNG_00858"),
                    displaySection: qsTr("LNG_00930"),
                    showTopBar: qsTr("LNG_00255"),
                    showChannelStatus: qsTr("LNG_00259"),
                    showCameraInfo: qsTr("LNG_00258"),
                    showDecodingDetails: qsTr("LNG_00860"),
                    hoverControlIcons: qsTr("LNG_00257"),
                    showInfoOnHoverOnly: qsTr("LNG_00256"),
                    configSection: qsTr("LNG_00931"),
                    exportConfig: qsTr("LNG_00932"),
                    importConfig: qsTr("LNG_00933"),
                    restartAfterImport: qsTr("LNG_00934"),
                    importConfirm: qsTr("LNG_00935"),
                    importSuccess: qsTr("LNG_00936"),
                    importError: qsTr("LNG_00937"),
                    chooseFile: qsTr("LNG_00938"),
                    noFileSelected: qsTr("LNG_00939"),
                    contextMenuSection: qsTr("LNG_00266"),
                    cmEnable: qsTr("LNG_00265"),
                    cmSwap: qsTr("LNG_00264"),
                    cmRemove: qsTr("LNG_00263"),
                    cmRename: qsTr("LNG_00675"),
                    cmViewportSettings: qsTr("LNG_00262"),
                    cmStreamSelect: qsTr("LNG_00261"),
                    cmVideoFill: qsTr("LNG_00814"),
                    cmMerge: qsTr("LNG_00591"),
                    cmAddCamera: qsTr("LNG_00643"),
                    program: qsTr("LNG_00879"),
                    fullScreen: qsTr("LNG_00880"),
                    checkUpdates: qsTr("LNG_00881"),
                    restart: qsTr("LNG_00882"),
                    restartConfirm: qsTr("LNG_00883"),
                    offline: qsTr("LNG_00884"),
                    gridPreview: qsTr("LNG_00912"),
                    gridFlowing: qsTr("LNG_00913"),
                    stateFlowing: qsTr("LNG_00914"),
                    stateConnecting: qsTr("LNG_00915"),
                    stateError: qsTr("LNG_00916"),
                    statePaused: qsTr("LNG_00917"),
                    stateEmpty: qsTr("LNG_00918"),
                    close: qsTr("LNG_00886"),
                    gridNoVideoNotice: qsTr("LNG_00926"),
                    captureFrames: qsTr("LNG_00927"),
                    capturingFrames: qsTr("LNG_00928"),
                    clearFrames: qsTr("LNG_00929"),
                    systemStats: qsTr("LNG_00208"),
                    statsRam: qsTr("LNG_00206"),
                    statsVram: qsTr("LNG_00205"),
                    statsCpu: qsTr("LNG_00204"),
                    statsGpu: qsTr("LNG_00203"),
                    statsNet: qsTr("LNG_00202"),
                    statsTotal: qsTr("LNG_00925"),
                    unlockChannel: qsTr("LNG_00893"),
                    channelHint: qsTr("LNG_00894"),
                    save: qsTr("LNG_00895"),
                    resetDefault: qsTr("LNG_00896"),
                    channelSaved: qsTr("LNG_00897"),
                    channelInvalid: qsTr("LNG_00898"),
                    updChecking: qsTr("LNG_00697"),
                    updLatest: qsTr("LNG_00698"),
                    updError: qsTr("LNG_00699"),
                    nvrStatus: qsTranslate("NvrStatusDialog", "LNG_00110"),
                    nvrChecking: qsTranslate("NvrStatusDialog", "LNG_00109"),
                    nvrMute: qsTranslate("NvrStatusDialog", "LNG_00106"),
                    nvrErrorBadge: qsTranslate("NvrStatusDialog", "LNG_00105"),
                    nvrOkBadge: qsTranslate("NvrStatusDialog", "LNG_00104"),
                    nvrCheckNow: qsTranslate("NvrStatusDialog", "LNG_00101"),
                    enableDiagLogs: qsTranslate("OptionsPanel", "LNG_00549"),
                    viewportBadgeFontSize: qsTranslate("OptionsPanel", "LNG_00654"),
                    themeSection: qsTranslate("OptionsPanel", "LNG_01101"),
                    uiTheme: qsTranslate("OptionsPanel", "LNG_01102"),
                    webUiTheme: qsTranslate("OptionsPanel", "LNG_01110"),
                    followDesktopTheme: qsTranslate("OptionsPanel", "LNG_01111"),
                    topBarOverlapMode: qsTranslate("OptionsPanel", "LNG_01104"),
                    topBarModeTheme: qsTranslate("OptionsPanel", "LNG_01105"),
                    topBarModeOverlay: qsTranslate("OptionsPanel", "LNG_01106"),
                    topBarModePush: qsTranslate("OptionsPanel", "LNG_01107"),
                    themeShort: qsTr("LNG_01116"),
                    rememberWindowPlacement: qsTranslate("OptionsPanel", "LNG_01006"),
                    rememberAuxiliaryLayouts: qsTranslate("OptionsPanel", "LNG_01013"),
                    resetWindowPlacements: qsTranslate("OptionsPanel", "LNG_01008"),
                    resetWindowPlacementsDone: qsTranslate("OptionsPanel", "LNG_01009"),
                    windowsSection: qsTr("LNG_01016"),
                    openAuxWindow: qsTr("LNG_01017"),
                    closeWindow: qsTr("LNG_01018"),
                    closeAuxConfirm: qsTr("LNG_01019"),
                    identifyMonitors: qsTr("LNG_01020"),
                    resetPlacementsConfirm: qsTr("LNG_01021"),
                    diagnosticsSection: qsTr("LNG_01022"),
                    downloadDiagLog: qsTr("LNG_01023"),
                    noLogFile: qsTr("LNG_01024"),
                    auditLog: qsTr("LNG_01025"),
                    auditAll: qsTr("LNG_01026"),
                    auditLogins: qsTr("LNG_01027"),
                    auditActions: qsTr("LNG_01028"),
                    auditBlocked: qsTr("LNG_01029"),
                    auditSystem: qsTr("LNG_01030"),
                    searchPlaceholder: qsTr("LNG_01031"),
                    refresh: qsTr("LNG_01032"),
                    backups: qsTr("LNG_01033"),
                    manageBackups: qsTr("LNG_01034"),
                    createBackupNow: qsTr("LNG_01035"),
                    restoreBackup: qsTr("LNG_01036"),
                    downloadSanitized: qsTr("LNG_01037"),
                    downloadFull: qsTr("LNG_01038"),
                    backupPasswordNotice: qsTr("LNG_01039"),
                    backupHttpsOnly: qsTr("LNG_01040"),
                    restoreDialogTitle: qsTr("LNG_01041"),
                    restoreStep1Text: qsTr("LNG_01042"),
                    restoreContinue: qsTr("LNG_01043"),
                    restoreStep2Text: qsTr("LNG_01044"),
                    restoreFinalConfirm: qsTr("LNG_01045"),
                    cancel: qsTr("LNG_01046"),
                    downloadFullConfirm: qsTr("LNG_01047"),
                    noBackupsFound: qsTr("LNG_01048"),
                    hideBadges: qsTr("LNG_01049"),
                    showBadges: qsTr("LNG_01050"),
                    collapseAll: qsTr("LNG_01051"),
                    expandAll: qsTr("LNG_01052"),
                    backupSourceService: qsTr("LNG_01053"),
                    backupSourceAuto: qsTr("LNG_01054"),
                    noAuditEntries: qsTr("LNG_01055"),
                    noRecordersChecked: qsTr("LNG_01056"),
                    backupCreatedMsg: qsTr("LNG_01057"),
                    backupRestoredMsg: qsTr("LNG_01058"),
                    auditRetention: qsTr("LNG_01059"),
                    opFailed: qsTr("LNG_01060"),
                    restartAfterRestore: qsTr("LNG_01061"),
                    nvrNavShort: qsTr("LNG_01062"),
                    statsNavShort: qsTr("LNG_01063"),
                    appUptime: qsTr("LNG_01067"),
                    systemUptime: qsTr("LNG_01068"),
                    auditColTime: qsTr("LNG_01069"),
                    auditColType: qsTr("LNG_01070"),
                    auditColIp: qsTr("LNG_01071"),
                    auditColUser: qsTr("LNG_01072"),
                    auditColAction: qsTr("LNG_01073"),
                    auditColDetail: qsTr("LNG_01074")
                }
            });
        }
        function onGridRequested() {
            var activeView = (stackLayout.currentIndex >= 0 && stackLayout.currentIndex < layoutRepeater.count)
                ? layoutRepeater.itemAt(stackLayout.currentIndex)
                : null;
            if (activeView && typeof activeView.getGridSnapshot === "function") {
                RemoteControl.setGridStatus(activeView.getGridSnapshot());
            } else {
                RemoteControl.setGridStatus({
                    layoutName: "",
                    columns: 1,
                    rows: 1,
                    summary: { total: 0, active: 0, flowing: 0, connecting: 0, error: 0, gpu: 0, cpu: 0, vramMB: 0 },
                    cells: []
                });
            }
        }
        function onStatsRequested() {
            rootWindow.remoteStatsActive = true;
            remoteStatsLeaseTimer.restart();
            VideoDecoding.refreshStats();
            RemoteControl.setStatsStatus({
                cpu: SystemStats.cpuUsage,
                totalCpu: SystemStats.totalCpuUsage,
                gpu: SystemStats.gpuUsage,
                totalGpu: SystemStats.totalGpuUsage,
                ram: SystemStats.ramUsage,
                vram: SystemStats.vramUsage,
                totalVram: SystemStats.totalVramUsage,
                vramCapacity: SystemStats.vramCapacity,
                net: SystemStats.netUsage,
                systemUptimeSeconds: SystemStats.systemUptimeSeconds,
                gpuSlotsUsed: VideoDecoding.activeHwDecoders,
                gpuSlotsMax: VideoDecoding.maxHwDecoders,
                vramGuardActive: VideoDecoding.vramGuardActive,
                hwDecoder: VideoDecoding.hardwareDecoder || "",
                gpus: VideoDecoding.graphicsCards || []
            });
        }
        function onGridSnapshotsRequested(requestId) {
            var activeView = (stackLayout.currentIndex >= 0 && stackLayout.currentIndex < layoutRepeater.count)
                ? layoutRepeater.itemAt(stackLayout.currentIndex)
                : null;
            if (activeView && typeof activeView.captureGridSnapshots === "function") {
                activeView.captureGridSnapshots(requestId);
            } else {
                RemoteControl.finishGridSnapshots(requestId);
            }
        }
        function onConfigExportRequested() {
            rootWindow.flushSettingsToDisk();
        }
        function onConfigImportRequested(tempFilePath, restartAfter) {
            var ok = Context.importSettings(tempFilePath);
            RemoteControl.setConfigImportResult(ok);
            if (ok) {
                rootWindow.lastRecordersSaveTime = 0;
                rootWindow.lastSavedRecordersJson = "";
                rootWindow.lastLoadedRecordersJson = "";
            }
            if (ok && restartAfter) {
                remoteRestartTimer.skipFlush = true;
                remoteRestartTimer.restart();
            }
        }
        function onCommandReceived(name, value) {
            if (name === "layout") {
                var idx = parseInt(value, 10);
                if (Context.isAuxiliary && idx === -1) {
                    stackLayout.currentIndex = -1;
                } else if (!isNaN(idx) && idx >= 0 && idx < layoutsCollectionModel.count && rootWindow.isLayoutIndexVisible(idx)) {
                    stackLayout.currentIndex = idx;
                }
            } else if (name === "layout-decoding") {
                var parts = String(value || "").split(":");
                if (parts.length === 2) {
                    var lIdx = parseInt(parts[0], 10);
                    var lMode = parts[1];
                    if (!isNaN(lIdx) && lIdx >= 0 && lIdx < layoutsCollectionModel.count
                        && (lMode === "" || lMode === "gpu" || lMode === "cpu")) {
                        var lm = layoutsCollectionModel.get(lIdx);
                        if (lm) {
                            lm.videoDecodingMode = lMode;
                            if (lMode === "gpu" && !VideoDecoding.checked && !VideoDecoding.checking) {
                                VideoDecoding.check();
                            }
                        }
                    }
                }
            } else if (name === "video-decoding-mode") {
                if (value === "cpu" || value === "auto") {
                    generalSettings.videoDecodingMode = value;
                    Context.writeSetting("", "videoDecodingMode", value);
                    if (value === "auto" && !VideoDecoding.checked && !VideoDecoding.checking) {
                        VideoDecoding.check();
                    }
                }
            } else if (name === "performance-profile") {
                if (value === "normal" || value === "eco" || value === "ultra_eco") {
                    generalSettings.performanceProfile = value;
                    Context.writeSetting("", "performanceProfile", value);
                }
            } else if (name === "eco-max-fps") {
                var ef = parseInt(value, 10);
                if (ef === 5 || ef === 8 || ef === 10 || ef === 12 || ef === 15) {
                    generalSettings.ecoMaxFps = ef;
                    Context.writeSetting("", "ecoMaxFps", ef);
                }
            } else if (name === "all-layouts-decoding") {
                if (value === "" || value === "gpu" || value === "cpu") {
                    for (var ai = 0; ai < layoutsCollectionModel.count; ++ai) {
                        var am = layoutsCollectionModel.get(ai);
                        if (am) {
                            am.videoDecodingMode = value;
                        }
                    }
                    if (value === "gpu" && !VideoDecoding.checked && !VideoDecoding.checking) {
                        VideoDecoding.check();
                    }
                }
            } else if (name === "max-gpu-slots") {
                var slots = parseInt(value, 10);
                if (!isNaN(slots)) {
                    slots = Math.max(1, Math.min(64, slots));
                    generalSettings.maxGpuSlots = slots;
                    Context.writeSetting("", "maxGpuSlots", slots);
                    VideoDecoding.maxHwDecoders = slots;
                }
            } else if (name === "allow-gpu-aux") {
                var onAux = (value === "on");
                generalSettings.allowGpuInAuxiliary = onAux;
                Context.writeSetting("", "allowGpuInAuxiliary", onAux);
            } else if (name === "view-toggle") {
                var vParts = String(value || "").split(":");
                if (vParts.length === 2) {
                    var vKey = vParts[0];
                    var vOn = (vParts[1] === "on");
                    var allowed = ["showTopBarByDefault", "showChannelStatus", "showCameraInfo",
                                   "showDecodingDetails", "hoverControlIcons", "showInfoOnHoverOnly"];
                    if (allowed.indexOf(vKey) !== -1) {
                        viewSettings[vKey] = vOn;
                        Context.writeSetting("View", vKey, vOn);
                    }
                }
            } else if (name === "context-menu-toggle") {
                var cmParts = String(value || "").split(":");
                if (cmParts.length === 2) {
                    var cmKey = cmParts[0];
                    var cmOn = (cmParts[1] === "on");
                    var cmAllowed = ["enableContextMenu", "allowSwappingViewports", "enableRemoveCamera",
                                     "enableRenameCamera", "enableChangeViewportSettings", "enableStreamSelection",
                                     "enableVideoFillMenu", "enableMergeViewports", "enableAddCamera"];
                    if (cmAllowed.indexOf(cmKey) !== -1) {
                        generalSettings[cmKey] = cmOn;
                        Context.writeSetting("", cmKey, cmOn);
                    }
                }
            } else if (name === "stream") {
                if (value === "auto" || value === "main" || value === "sub") {
                    rootWindow.setLiveStreamModeForAll(value);
                }
            } else if (name === "fullscreen") {
                Context.config.fullScreen = (value === "on");
            } else if (name === "save-placement") {
                if (generalSettings.rememberWindowPlacement) {
                    WindowPlacement.savePlacement(rootWindow, rootWindow.windowPlacementCategory, Context.config.fullScreen);
                }
                if (Context.isAuxiliary && generalSettings.rememberAuxiliaryLayouts) {
                    rootWindow.saveAuxiliaryLayoutIndex();
                }
            } else if (name === "reset-placement") {
                var diskEpoch = String(Context.readSetting("", "placementResetEpoch", "") || "");
                if (diskEpoch !== "") {
                    rootWindow.lastHandledPlacementResetEpoch = diskEpoch;
                }
                rootWindow.applyLocalWindowPlacementReset();
            } else if (name === "check-updates") {
                rootWindow.checkForUpdates(true);
            } else if (name === "set-update-channel") {
                rootWindow.setUpdateChannel(value);
            } else if (name === "nvr-check") {
                NvrStatusManager.checkNow();
            } else if (name === "nvr-mute") {
                var muteStr = String(value || "");
                var sepIdx = muteStr.lastIndexOf(":");
                if (sepIdx > 0) {
                    var recName = muteStr.substring(0, sepIdx);
                    var muteOn = (muteStr.substring(sepIdx + 1) === "on");
                    NvrStatusManager.setRecorderMuted(recName, muteOn);
                }
            } else if (name === "diagnostic-logs") {
                var diagOn = (value === "on");
                generalSettings.enableDiagnosticLogs = diagOn;
                Context.writeSetting("", "enableDiagnosticLogs", diagOn);
                Context.setDiagnosticLoggingEnabled(diagOn);
            } else if (name === "open-aux") {
                if (!Context.isAuxiliary) {
                    var winsList = Context.activeWindows();
                    var auxOpenCount = 0;
                    for (var ow = 0; ow < winsList.length; ++ow) {
                        if (winsList[ow] && winsList[ow].isAuxiliary) auxOpenCount++;
                    }
                    var auxMax = Math.max(0, Math.min(3, generalSettings.auxiliaryLimit));
                    if (auxOpenCount < auxMax) {
                        Context.startAuxiliaryProcess();
                    }
                }
            } else if (name === "close") {
                if (Context.isAuxiliary) {
                    if (saveTimer.running) {
                        saveTimer.stop();
                        if (!rootWindow.isSyncing) {
                            var closeJson = JSON.stringify(layoutsCollectionModel.toJSValue());
                            rootWindow.lastSavedModelsJson = closeJson;
                            layoutsCollectionSettings.models = closeJson;
                        }
                    }
                    if (generalSettings.rememberWindowPlacement) {
                        WindowPlacement.savePlacement(rootWindow, rootWindow.windowPlacementCategory, Context.config.fullScreen);
                    }
                    if (generalSettings.rememberAuxiliaryLayouts) {
                        rootWindow.saveAuxiliaryLayoutIndex();
                    }
                    rootWindow.closeAccepted = true;
                    Qt.callLater(function() {
                        rootWindow.hide();
                        Qt.quit();
                    });
                }
            } else if (name === "identify-monitors") {
                rootWindow.showMonitorIdentify();
                if (!Context.isAuxiliary) {
                    RemoteControl.broadcastAuxiliaryCommand("identify", 300);
                }
            } else if (name === "identify") {
                rootWindow.showMonitorIdentify();
            } else if (name === "remember-window-placement") {
                var rwpOn = (value === "on");
                generalSettings.rememberWindowPlacement = rwpOn;
                Context.writeSetting("", "rememberWindowPlacement", rwpOn);
            } else if (name === "remember-auxiliary-layouts") {
                var ralOn = (value === "on");
                generalSettings.rememberAuxiliaryLayouts = ralOn;
                Context.writeSetting("", "rememberAuxiliaryLayouts", ralOn);
            } else if (name === "reset-window-placements") {
                rootWindow.resetAllWindowPlacements();
            } else if (name === "viewport-badge-font-size") {
                var fsVal = parseInt(value, 10);
                if (!isNaN(fsVal)) {
                    fsVal = Math.max(1, Math.min(72, fsVal));
                    viewSettings.viewportBadgeFontSize = fsVal;
                    Context.writeSetting("View", "viewportBadgeFontSize", fsVal);
                }
            } else if (name === "set-theme") {
                Theme.setTheme(value);
            } else if (name === "set-webui-theme") {
                Theme.setWebUiTheme(value);
            } else if (name === "top-bar-overlap-mode") {
                if (value === "theme" || value === "overlay" || value === "push") {
                    viewSettings.topBarOverlapMode = value;
                    Context.writeSetting("View", "topBarOverlapMode", value);
                }
            } else if (name === "restart") {
                remoteRestartTimer.skipFlush = false;
                rootWindow.performCleanRestart(false);
            }
        }
    }

    // Only the main window holds the keep-awake inhibitors; auxiliary windows are separate processes.
    Binding {
        target: SystemIntegration
        property: "preventSleep"
        value: generalSettings.preventSleep && !Context.isAuxiliary
    }
    Binding {
        target: SystemIntegration
        property: "preventScreenBlanking"
        value: generalSettings.preventScreenBlanking && !Context.isAuxiliary
    }

    function loadGeneralSettings() {
        var diskSingleApp = Context.readSetting("", "singleApplication", true);
        if (generalSettings.singleApplication !== diskSingleApp) {
            generalSettings.singleApplication = diskSingleApp;
        }
        var diskAllowSwapping = Context.readSetting("", "allowSwappingViewports", true);
        if (generalSettings.allowSwappingViewports !== diskAllowSwapping) {
            generalSettings.allowSwappingViewports = diskAllowSwapping;
        }
        var diskEnableChangeViewport = Context.readSetting("", "enableChangeViewportSettings", true);
        if (generalSettings.enableChangeViewportSettings !== diskEnableChangeViewport) {
            generalSettings.enableChangeViewportSettings = diskEnableChangeViewport;
        }
        var diskEnableRenameCamera = Context.readSetting("", "enableRenameCamera", true);
        if (generalSettings.enableRenameCamera !== diskEnableRenameCamera) {
            generalSettings.enableRenameCamera = diskEnableRenameCamera;
        }
        var diskEnableStreamSel = Context.readSetting("", "enableStreamSelection", true);
        if (generalSettings.enableStreamSelection !== diskEnableStreamSel) {
            generalSettings.enableStreamSelection = diskEnableStreamSel;
        }
        var diskEnableVideoFillMenu = Context.readSetting("", "enableVideoFillMenu", true);
        if (generalSettings.enableVideoFillMenu !== diskEnableVideoFillMenu) {
            generalSettings.enableVideoFillMenu = diskEnableVideoFillMenu;
        }
        var diskEnableMergeViewports = Context.readSetting("", "enableMergeViewports", true);
        if (generalSettings.enableMergeViewports !== diskEnableMergeViewports) {
            generalSettings.enableMergeViewports = diskEnableMergeViewports;
        }
        var diskEnableAddCamera = Context.readSetting("", "enableAddCamera", true);
        if (generalSettings.enableAddCamera !== diskEnableAddCamera) {
            generalSettings.enableAddCamera = diskEnableAddCamera;
        }
        var rawSnapshotPath = Context.readSetting("", "snapshotPath", "");
        var diskSnapshotPath = Context.sanitizePlatformPath(rawSnapshotPath, Context.defaultPicturesPath());
        if (generalSettings.snapshotPath !== diskSnapshotPath) {
            generalSettings.snapshotPath = diskSnapshotPath;
        }
        var rawVideoPath = Context.readSetting("", "videoPath", "");
        var diskVideoPath = Context.sanitizePlatformPath(rawVideoPath, Context.defaultMoviesPath());
        if (generalSettings.videoPath !== diskVideoPath) {
            generalSettings.videoPath = diskVideoPath;
        }
        var diskDownloadTempMode = String(Context.readSetting("", "downloadTempMode", "default"));
        if (diskDownloadTempMode !== "custom") {
            diskDownloadTempMode = "default";
        }
        if (generalSettings.downloadTempMode !== diskDownloadTempMode) {
            generalSettings.downloadTempMode = diskDownloadTempMode;
        }
        var rawDownloadTempPath = String(Context.readSetting("", "downloadTempPath", ""));
        var diskDownloadTempPath = rawDownloadTempPath.trim() !== ""
            ? Context.sanitizePlatformPath(rawDownloadTempPath, "")
            : "";
        if (generalSettings.downloadTempPath !== diskDownloadTempPath) {
            generalSettings.downloadTempPath = diskDownloadTempPath;
        }
        var diskEnableContextMenu = Context.readSetting("", "enableContextMenu", true);
        if (generalSettings.enableContextMenu !== diskEnableContextMenu) {
            generalSettings.enableContextMenu = diskEnableContextMenu;
        }
        var diskEnableRemoveCamera = Context.readSetting("", "enableRemoveCamera", true);
        if (generalSettings.enableRemoveCamera !== diskEnableRemoveCamera) {
            generalSettings.enableRemoveCamera = diskEnableRemoveCamera;
        }
        var diskLockGridSize = Context.readSetting("", "lockGridSize", true);
        if (generalSettings.lockGridSize !== diskLockGridSize) {
            generalSettings.lockGridSize = diskLockGridSize;
        }
        var diskAuxiliaryLimit = Context.readSetting("", "auxiliaryLimit", 1);
        if (diskAuxiliaryLimit < 0) diskAuxiliaryLimit = 0;
        if (diskAuxiliaryLimit > 3) diskAuxiliaryLimit = 3;
        if (generalSettings.auxiliaryLimit !== diskAuxiliaryLimit) {
            generalSettings.auxiliaryLimit = diskAuxiliaryLimit;
        }
        var rawRememberPlacement = Context.readSetting("", "rememberWindowPlacement", true);
        var diskRememberPlacement = (rawRememberPlacement === undefined || rawRememberPlacement === null || String(rawRememberPlacement) === "")
            ? true
            : (rawRememberPlacement === true || String(rawRememberPlacement).toLowerCase() === "true");
        if (generalSettings.rememberWindowPlacement !== diskRememberPlacement) {
            generalSettings.rememberWindowPlacement = diskRememberPlacement;
        }
        var rawRememberAuxLayouts = Context.readSetting("", "rememberAuxiliaryLayouts", true);
        var diskRememberAuxLayouts = (rawRememberAuxLayouts === undefined || rawRememberAuxLayouts === null || String(rawRememberAuxLayouts) === "")
            ? true
            : (rawRememberAuxLayouts === true || String(rawRememberAuxLayouts).toLowerCase() === "true");
        if (generalSettings.rememberAuxiliaryLayouts !== diskRememberAuxLayouts) {
            generalSettings.rememberAuxiliaryLayouts = diskRememberAuxLayouts;
        }
        var diskPlaybackOffsetSeconds = Context.readSetting("", "playbackOffsetSeconds", 120);
        if (generalSettings.playbackOffsetSeconds !== diskPlaybackOffsetSeconds) {
            generalSettings.playbackOffsetSeconds = diskPlaybackOffsetSeconds;
        }
        var diskPlaybackTimelineHours = Context.readSetting("", "playbackTimelineHours", 2);
        if (diskPlaybackTimelineHours < 1) diskPlaybackTimelineHours = 1;
        if (diskPlaybackTimelineHours > 24) diskPlaybackTimelineHours = 24;
        if (generalSettings.playbackTimelineHours !== diskPlaybackTimelineHours) {
            generalSettings.playbackTimelineHours = diskPlaybackTimelineHours;
        }
        var diskPauseLargeGrids = Context.readSetting("", "pauseLargeGridsOnArchive", false);
        if (generalSettings.pauseLargeGridsOnArchive !== diskPauseLargeGrids) {
            generalSettings.pauseLargeGridsOnArchive = diskPauseLargeGrids;
        }
        var diskPauseLargeThreshold = Context.readSetting("", "pauseLargeGridsThreshold", 24);
        if (diskPauseLargeThreshold < 1) diskPauseLargeThreshold = 1;
        if (diskPauseLargeThreshold > 64) diskPauseLargeThreshold = 64;
        if (generalSettings.pauseLargeGridsThreshold !== diskPauseLargeThreshold) {
            generalSettings.pauseLargeGridsThreshold = diskPauseLargeThreshold;
        }
        var diskDisableAudio = Context.readSetting("", "disableAudio", false);
        if (generalSettings.disableAudio !== diskDisableAudio) {
            generalSettings.disableAudio = diskDisableAudio;
        }
        var diskEnableDiagnosticLogs = Context.readSetting("", "enableDiagnosticLogs", false);
        if (generalSettings.enableDiagnosticLogs !== diskEnableDiagnosticLogs) {
            generalSettings.enableDiagnosticLogs = diskEnableDiagnosticLogs;
            Context.setDiagnosticLoggingEnabled(diskEnableDiagnosticLogs);
        }
        var diskCheckForUpdatesEnabled = Context.readSetting("", "checkForUpdatesEnabled", true);
        if (generalSettings.checkForUpdatesEnabled !== diskCheckForUpdatesEnabled) {
            generalSettings.checkForUpdatesEnabled = diskCheckForUpdatesEnabled;
        }
        var diskMuteUpdateGlow = Context.readSetting("", "muteUpdateGlow", false);
        if (generalSettings.muteUpdateGlow !== diskMuteUpdateGlow) {
            generalSettings.muteUpdateGlow = diskMuteUpdateGlow;
        }
        var diskVideoFillMode = String(Context.readSetting("", "videoFillMode", "stretch"));
        if (diskVideoFillMode !== "fill" && diskVideoFillMode !== "fit") {
            diskVideoFillMode = "stretch";
        }
        if (generalSettings.videoFillMode !== diskVideoFillMode) {
            generalSettings.videoFillMode = diskVideoFillMode;
        }
        var diskPreventSleep = Context.readSetting("", "preventSleep", true);
        if (generalSettings.preventSleep !== diskPreventSleep) {
            generalSettings.preventSleep = diskPreventSleep;
        }
        var diskPreventScreenBlanking = Context.readSetting("", "preventScreenBlanking", true);
        if (generalSettings.preventScreenBlanking !== diskPreventScreenBlanking) {
            generalSettings.preventScreenBlanking = diskPreventScreenBlanking;
        }
        var diskVideoDecodingMode = String(Context.readSetting("", "videoDecodingMode", "cpu"));
        if (diskVideoDecodingMode !== "auto") {
            diskVideoDecodingMode = "cpu";
        }
        if (generalSettings.videoDecodingMode !== diskVideoDecodingMode) {
            generalSettings.videoDecodingMode = diskVideoDecodingMode;
        }
        var diskMaxGpuStreams = parseInt(Context.readSetting("", "maxGpuStreams", 8), 10);
        if (isNaN(diskMaxGpuStreams) || diskMaxGpuStreams < 1) diskMaxGpuStreams = 8;
        if (diskMaxGpuStreams > 64) diskMaxGpuStreams = 64;
        if (generalSettings.maxGpuStreams !== diskMaxGpuStreams) {
            generalSettings.maxGpuStreams = diskMaxGpuStreams;
        }
        var diskMaxGpuSlots = parseInt(Context.readSetting("", "maxGpuSlots", diskMaxGpuStreams), 10);
        if (isNaN(diskMaxGpuSlots) || diskMaxGpuSlots < 1) diskMaxGpuSlots = 8;
        if (diskMaxGpuSlots > 64) diskMaxGpuSlots = 64;
        if (generalSettings.maxGpuSlots !== diskMaxGpuSlots) {
            generalSettings.maxGpuSlots = diskMaxGpuSlots;
        }
        VideoDecoding.maxHwDecoders = diskMaxGpuSlots;
        var diskAllowGpuAux = Context.readSetting("", "allowGpuInAuxiliary", false);
        if (generalSettings.allowGpuInAuxiliary !== diskAllowGpuAux) {
            generalSettings.allowGpuInAuxiliary = diskAllowGpuAux;
        }
        var diskPerfProfile = String(Context.readSetting("", "performanceProfile", "normal"));
        if (diskPerfProfile !== "eco" && diskPerfProfile !== "ultra_eco") {
            diskPerfProfile = "normal";
        }
        if (generalSettings.performanceProfile !== diskPerfProfile) {
            generalSettings.performanceProfile = diskPerfProfile;
        }
        var diskEcoMaxFps = parseInt(Context.readSetting("", "ecoMaxFps", 12), 10);
        if (isNaN(diskEcoMaxFps) || diskEcoMaxFps < 5) diskEcoMaxFps = 12;
        if (diskEcoMaxFps > 30) diskEcoMaxFps = 30;
        if (generalSettings.ecoMaxFps !== diskEcoMaxFps) {
            generalSettings.ecoMaxFps = diskEcoMaxFps;
        }
        var rawPauseMin = Context.readSetting("", "pauseRenderWhenMinimized", false);
        var diskPauseMin = (rawPauseMin === true || String(rawPauseMin).toLowerCase() === "true");
        if (generalSettings.pauseRenderWhenMinimized !== diskPauseMin) {
            generalSettings.pauseRenderWhenMinimized = diskPauseMin;
        }
        var diskLiveStreamMode = String(Context.readSetting("", "liveStreamMode", "auto"));
        if (diskLiveStreamMode !== "main" && diskLiveStreamMode !== "sub") {
            diskLiveStreamMode = "auto";
        }
        if (generalSettings.liveStreamMode !== diskLiveStreamMode) {
            generalSettings.liveStreamMode = diskLiveStreamMode;
        }
        var diskUpdateChannel = String(Context.readSetting("", "updateChannel", "")).trim();
        if (generalSettings.updateChannel !== diskUpdateChannel) {
            generalSettings.updateChannel = diskUpdateChannel;
        }
        rootWindow.maybeStartGpuProbe();
    }

    function loadViewSettings() {
        var diskHideCursor = Context.readSetting("View", "hideCursorWhenFullScreen", true);
        if (viewSettings.hideCursorWhenFullScreen !== diskHideCursor) {
            viewSettings.hideCursorWhenFullScreen = diskHideCursor;
        }
        var diskShowChannelStatus = Context.readSetting("View", "showChannelStatus", true);
        if (viewSettings.showChannelStatus !== diskShowChannelStatus) {
            viewSettings.showChannelStatus = diskShowChannelStatus;
        }
        var diskShowCameraInfo = Context.readSetting("View", "showCameraInfo", true);
        if (viewSettings.showCameraInfo !== diskShowCameraInfo) {
            viewSettings.showCameraInfo = diskShowCameraInfo;
        }
        var diskHoverControlIcons = Context.readSetting("View", "hoverControlIcons", true);
        if (viewSettings.hoverControlIcons !== diskHoverControlIcons) {
            viewSettings.hoverControlIcons = diskHoverControlIcons;
        }
        var diskShowInfoOnHoverOnly = Context.readSetting("View", "showInfoOnHoverOnly", false);
        if (viewSettings.showInfoOnHoverOnly !== diskShowInfoOnHoverOnly) {
            viewSettings.showInfoOnHoverOnly = diskShowInfoOnHoverOnly;
        }
        var diskShowTopBarByDefault = Context.readSetting("View", "showTopBarByDefault", true);
        if (viewSettings.showTopBarByDefault !== diskShowTopBarByDefault) {
            viewSettings.showTopBarByDefault = diskShowTopBarByDefault;
        }
        var diskTopBarTriggerHeight = parseInt(Context.readSetting("View", "topBarTriggerHeight", 12));
        if (isNaN(diskTopBarTriggerHeight) || diskTopBarTriggerHeight < 1) diskTopBarTriggerHeight = 12;
        if (diskTopBarTriggerHeight > 200) diskTopBarTriggerHeight = 200;
        if (viewSettings.topBarTriggerHeight !== diskTopBarTriggerHeight) {
            viewSettings.topBarTriggerHeight = diskTopBarTriggerHeight;
        }
        var diskTopBarPersistenceMs = parseInt(Context.readSetting("View", "topBarPersistenceMs", 500));
        if (isNaN(diskTopBarPersistenceMs) || diskTopBarPersistenceMs < 0) diskTopBarPersistenceMs = 500;
        if (diskTopBarPersistenceMs > 10000) diskTopBarPersistenceMs = 10000;
        if (viewSettings.topBarPersistenceMs !== diskTopBarPersistenceMs) {
            viewSettings.topBarPersistenceMs = diskTopBarPersistenceMs;
        }
        var diskTopBarBgTransparency = parseInt(Context.readSetting("View", "topBarBgTransparency", 40));
        if (isNaN(diskTopBarBgTransparency) || diskTopBarBgTransparency < 0) diskTopBarBgTransparency = 0;
        if (diskTopBarBgTransparency > 100) diskTopBarBgTransparency = 100;
        if (viewSettings.topBarBgTransparency !== diskTopBarBgTransparency) {
            viewSettings.topBarBgTransparency = diskTopBarBgTransparency;
        }
        if (rootWindow.liveTopBarBgTransparency !== diskTopBarBgTransparency) {
            rootWindow.liveTopBarBgTransparency = diskTopBarBgTransparency;
        }
        var diskActionBarBgTransparency = parseInt(Context.readSetting("View", "actionBarBgTransparency", 20));
        if (isNaN(diskActionBarBgTransparency) || diskActionBarBgTransparency < 0) diskActionBarBgTransparency = 0;
        if (diskActionBarBgTransparency > 100) diskActionBarBgTransparency = 100;
        if (viewSettings.actionBarBgTransparency !== diskActionBarBgTransparency) {
            viewSettings.actionBarBgTransparency = diskActionBarBgTransparency;
        }
        if (rootWindow.liveActionBarBgTransparency !== diskActionBarBgTransparency) {
            rootWindow.liveActionBarBgTransparency = diskActionBarBgTransparency;
        }
        var diskDisableViewportZoomAnimation = Context.readSetting("View", "disableViewportZoomAnimation", false);
        if (viewSettings.disableViewportZoomAnimation !== diskDisableViewportZoomAnimation) {
            viewSettings.disableViewportZoomAnimation = diskDisableViewportZoomAnimation;
        }
        var diskViewportBadgeFontSize = parseInt(Context.readSetting("View", "viewportBadgeFontSize", 8));
        if (isNaN(diskViewportBadgeFontSize) || diskViewportBadgeFontSize < 1) diskViewportBadgeFontSize = 8;
        if (diskViewportBadgeFontSize > 72) diskViewportBadgeFontSize = 72;
        if (viewSettings.viewportBadgeFontSize !== diskViewportBadgeFontSize) {
            viewSettings.viewportBadgeFontSize = diskViewportBadgeFontSize;
        }
        var diskShowDecodingDetails = Context.readSetting("View", "showDecodingDetails", false);
        if (viewSettings.showDecodingDetails !== diskShowDecodingDetails) {
            viewSettings.showDecodingDetails = diskShowDecodingDetails;
        }
        var diskTopBarOverlapMode = String(Context.readSetting("View", "topBarOverlapMode", "theme"));
        if (diskTopBarOverlapMode !== "theme" && diskTopBarOverlapMode !== "overlay" && diskTopBarOverlapMode !== "push") {
            diskTopBarOverlapMode = "theme";
        }
        if (viewSettings.topBarOverlapMode !== diskTopBarOverlapMode) {
            viewSettings.topBarOverlapMode = diskTopBarOverlapMode;
        }
    }

    function loadViewportSettings() {
        var diskNoUnmuteWhenFullScreen = Context.readSetting("Viewport", "noUnmuteWhenFullScreen", false);
        if (viewportSettings.noUnmuteWhenFullScreen !== diskNoUnmuteWhenFullScreen) {
            viewportSettings.noUnmuteWhenFullScreen = diskNoUnmuteWhenFullScreen;
        }
    }


    readonly property string ungroupedOrderKey: "__UNGROUPED__"
    property var topBarSections: []
    property var topBarEntries: []
    property string _topBarEntriesSig: ""
    property bool hasAnyGroupedViews: false
    property bool isMovingLayout: false
    property var movingActiveLayoutModel: null
    property int lastSavedCurrentIndex: -1
    property bool isStartupComplete: false

    function isLayoutIndexVisible(idx) {
        if (typeof idx !== "number" || isNaN(idx)) return false;
        if (idx < 0 || idx >= layoutsCollectionModel.count) return false;
        var layout = layoutsCollectionModel.get(idx);
        if (!layout) return false;
        return layout.visible !== false;
    }

    function findFirstVisibleLayoutIndex() {
        for (var i = 0; i < layoutsCollectionModel.count; ++i) {
            var l = layoutsCollectionModel.get(i);
            if (l && l.visible !== false) {
                return i;
            }
        }
        return -1;
    }

    function getVisibleLayoutIndices() {
        var list = [];
        for (var i = 0; i < layoutsCollectionModel.count; ++i) {
            var l = layoutsCollectionModel.get(i);
            if (l && l.visible !== false) {
                list.push(i);
            }
        }
        return list;
    }

    function stepVisibleLayout(forward) {
        var vis = getVisibleLayoutIndices();
        if (vis.length === 0) return;
        var cur = stackLayout.currentIndex;
        var currentVisIdx = vis.indexOf(cur);
        if (forward) {
            if (currentVisIdx >= 0) {
                if (currentVisIdx + 1 < vis.length) {
                    stackLayout.currentIndex = vis[currentVisIdx + 1];
                }
            } else {
                for (var i = 0; i < vis.length; ++i) {
                    if (vis[i] > cur) {
                        stackLayout.currentIndex = vis[i];
                        return;
                    }
                }
                stackLayout.currentIndex = vis[0];
            }
        } else {
            if (currentVisIdx >= 0) {
                if (currentVisIdx - 1 >= 0) {
                    stackLayout.currentIndex = vis[currentVisIdx - 1];
                }
            } else {
                for (var j = vis.length - 1; j >= 0; --j) {
                    if (vis[j] < cur) {
                        stackLayout.currentIndex = vis[j];
                        return;
                    }
                }
                stackLayout.currentIndex = vis[vis.length - 1];
            }
        }
    }

    function ensureActiveLayoutIsVisible() {
        if (!rootWindow.isStartupComplete || rootWindow.isSyncing || layoutsCollectionModel.count <= 0) return;
        if (Context.isAuxiliary) {
            if (stackLayout.currentIndex !== -1 && !isLayoutIndexVisible(stackLayout.currentIndex)) {
                stackLayout.currentIndex = -1;
            }
        } else {
            if (!isLayoutIndexVisible(stackLayout.currentIndex)) {
                var targetIdx = findFirstVisibleLayoutIndex();
                stackLayout.currentIndex = targetIdx;
                lastSavedCurrentIndex = targetIdx;
                windowLayoutSettings.currentIndex = targetIdx;
                Context.writeSetting("MainLayout", "currentIndex", targetIdx);
            }
        }
    }

    function extractHostFromUrl(urlStr) {
        var s = String(urlStr || "").trim();
        var schemeIdx = s.indexOf("://");
        if (schemeIdx === -1) return "";
        var rest = s.substring(schemeIdx + 3);
        var slashIdx = rest.indexOf("/");
        var addrPart = slashIdx !== -1 ? rest.substring(0, slashIdx) : rest;
        var atIdx = addrPart.lastIndexOf("@");
        var hostPort = atIdx !== -1 ? addrPart.substring(atIdx + 1) : addrPart;
        return (hostPort.split(":")[0] || "").trim();
    }

    function findRecorderByIp(ip) {
        var needle = String(ip || "").trim();
        var hostNeedle = needle.split(":")[0].trim();
        if (hostNeedle === "") return null;
        try {
            var list = JSON.parse(rootWindow.hikvisionRecordersJson || "[]");
            for (var i = 0; i < list.length; ++i) {
                var recIp = String(list[i].ip || "").trim();
                if (recIp === needle || recIp.split(":")[0].trim() === hostNeedle) {
                    return list[i];
                }
            }
        } catch(e) {
            console.log("[RootWindow Error] Failed to parse recorders JSON:", e);
        }
        return null;
    }

    function findRecorderByUrl(urlStr) {
        return findRecorderByIp(extractHostFromUrl(urlStr));
    }

    function resolveLayoutNvrIp(layout) {
        if (!layout) return "";
        if (layout.nvrIp && String(layout.nvrIp).trim() !== "") {
            return String(layout.nvrIp).trim();
        }
        if (layout.isNvr) {
            var vpCount = typeof layout.count === "function" ? layout.count() : (layout.count || 0);
            var urlProps = ["url", "secondaryUrl"];
            var schemes = ["hikvision://", "rtsp://"];
            for (var si = 0; si < schemes.length; ++si) {
                var scheme = schemes[si];
                for (var i = 0; i < vpCount; ++i) {
                    var vp = layout.get(i);
                    if (!vp) continue;
                    for (var pi = 0; pi < urlProps.length; ++pi) {
                        var u = vp[urlProps[pi]] ? String(vp[urlProps[pi]]).trim() : "";
                        if (u.indexOf(scheme) === 0) {
                            var host = extractHostFromUrl(u);
                            if (host !== "") {
                                return host;
                            }
                        }
                    }
                }
            }
        }
        return "";
    }

    // Hikvision "Stream Encryption" verification code for a recorder ("" when not set).
    // Accepts "ip" or "ip:port". Reads hikvisionRecordersJson, so bindings re-evaluate on edits.
    function getRecorderStreamKey(ip) {
        var _dep = rootWindow.hikvisionRecordersJson;
        var rec = findRecorderByIp(ip);
        return rec ? (rec.streamKey || "") : "";
    }

    // Count manual per-viewport videoFillMode overrides (single layoutModel, or all layouts when null).
    function countViewportFillOverrides(layoutModel) {
        var cnt = 0;
        if (layoutModel) {
            for (var i = 0; i < layoutModel.count; ++i) {
                var it = layoutModel.get(i);
                if (it && String(it.videoFillMode || "") !== "") {
                    cnt++;
                }
            }
            return cnt;
        }
        if (typeof layoutsCollectionModel !== "undefined" && layoutsCollectionModel) {
            for (var l = 0; l < layoutsCollectionModel.count; ++l) {
                var m = layoutsCollectionModel.get(l);
                if (m) {
                    cnt += countViewportFillOverrides(m);
                }
            }
        }
        return cnt;
    }

    // Reset manual per-viewport videoFillMode overrides (single layoutModel, or all layouts when null).
    function resetViewportFillOverrides(layoutModel) {
        if (layoutModel) {
            for (var i = 0; i < layoutModel.count; ++i) {
                var it = layoutModel.get(i);
                if (it && String(it.videoFillMode || "") !== "") {
                    it.videoFillMode = "";
                }
            }
            return;
        }
        if (typeof layoutsCollectionModel !== "undefined" && layoutsCollectionModel) {
            for (var l = 0; l < layoutsCollectionModel.count; ++l) {
                var m = layoutsCollectionModel.get(l);
                if (m) {
                    resetViewportFillOverrides(m);
                }
            }
        }
    }

    // Per-camera video fit override ("fill" | "fit" | "stretch" | "" for global default).
    function getRecorderCameraFillMode(ip, channelId) {
        var _dep = rootWindow.hikvisionRecordersJson;
        var rec = findRecorderByIp(ip);
        if (!rec || !rec.cameras) return "";
        var cid = parseInt(channelId);
        for (var j = 0; j < rec.cameras.length; ++j) {
            if (rec.cameras[j] && parseInt(rec.cameras[j].channelId) === cid) {
                var m = String(rec.cameras[j].videoFillMode || "");
                return (m === "fill" || m === "fit" || m === "stretch") ? m : "";
            }
        }
        return "";
    }

    function getRecorderName(ip) {
        var rec = findRecorderByIp(ip);
        if (rec && rec.name && rec.name.trim() !== "") {
            return rec.name;
        }
        return ip;
    }

    function remapIndexAfterMove(cur, from, to) {
        if (cur < 0) return cur;
        if (cur === from) return to;
        if (from < cur && cur <= to) return cur - 1;
        if (to <= cur && cur < from) return cur + 1;
        return cur;
    }

    function moveLayout(from, to) {
        if (from < 0 || to < 0 || from >= layoutsCollectionModel.count || to >= layoutsCollectionModel.count || from === to) {
            return false;
        }
        var newIdx = remapIndexAfterMove(stackLayout.currentIndex, from, to);
        movingActiveLayoutModel = (stackLayout.currentIndex >= 0 && stackLayout.currentIndex < layoutsCollectionModel.count)
                                  ? layoutsCollectionModel.get(stackLayout.currentIndex)
                                  : null;
        isMovingLayout = true;
        var ok = layoutsCollectionModel.move(from, to);
        if (ok && newIdx !== stackLayout.currentIndex) {
            stackLayout.currentIndex = newIdx;
        }
        if (ok && !Context.isAuxiliary) {
            lastSavedCurrentIndex = stackLayout.currentIndex;
            windowLayoutSettings.currentIndex = stackLayout.currentIndex;
            Context.writeSetting("MainLayout", "currentIndex", stackLayout.currentIndex);
        }
        isMovingLayout = false;
        movingActiveLayoutModel = null;
        return ok;
    }

    function formatLayoutViewLabel(layoutIndex, layout) {
        if (layout) {
            if (layout.isNvr) {
                var nvrIp = resolveLayoutNvrIp(layout);
                var recName = getRecorderName(nvrIp);
                if (recName && recName !== nvrIp) {
                    return recName;
                }
                if (layout.name && layout.name.trim() !== "" && layout.name.trim() !== nvrIp) {
                    return layout.name;
                }
                return recName || nvrIp || ("NVR " + (layoutIndex + 1));
            }
            if (layout.name && layout.name.trim() !== "") {
                return layout.name;
            }
            var count = 1;
            for (var i = 0; i < layoutIndex; ++i) {
                var l = layoutsCollectionModel.get(i);
                if (l && !l.isNvr) count++;
            }
            return "Widok " + count;
        }
        return "Widok " + (layoutIndex + 1);
    }

    function getViewGroupMeta() {
        try {
            var parsed = JSON.parse(layoutsCollectionSettings.groupMeta || "{}");
            if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
                return parsed;
            }
        } catch(e) {}
        return ({});
    }

    function setViewGroupMeta(metaObj) {
        var json = JSON.stringify(metaObj || ({}));
        if (layoutsCollectionSettings.groupMeta !== json) {
            layoutsCollectionSettings.groupMeta = json;
        }
        Context.writeSetting("ViewportsLayoutsCollection", "groupMeta", json);
        Qt.callLater(rootWindow.rebuildTopBarEntries);
    }

    function setGroupCollapsedByDefault(groupName, collapsed) {
        var g = String(groupName || "").trim();
        if (g === "") return;
        var next = Object.assign({}, getViewGroupMeta());
        var entry = next[g] ? Object.assign({}, next[g]) : ({});
        entry.collapsedByDefault = !!collapsed;
        next[g] = entry;
        setViewGroupMeta(next);
    }

    function getViewGroupOrder() {
        try {
            var parsed = JSON.parse(layoutsCollectionSettings.groupOrder || "[]");
            if (Array.isArray(parsed)) {
                var out = [];
                var seen = Object.create(null);
                for (var i = 0; i < parsed.length; ++i) {
                    var g = String(parsed[i] || "").trim();
                    if (g === "") continue;
                    // Normalize legacy bare group names (except __UNGROUPED__ and prefixed tokens)
                    if (g !== ungroupedOrderKey && g.indexOf("group:") !== 0 && g.indexOf("layout:") !== 0 && g.indexOf("sep:") !== 0) {
                        g = "group:" + g;
                    }
                    if (!seen[g]) {
                        seen[g] = true;
                        out.push(g);
                    }
                }
                return out;
            }
        } catch(e) {}
        return [];
    }

    function setViewGroupOrder(orderArray) {
        var clean = [];
        var seen = Object.create(null);
        if (Array.isArray(orderArray)) {
            for (var i = 0; i < orderArray.length; ++i) {
                var g = String(orderArray[i] || "").trim();
                if (g !== "" && !seen[g]) {
                    seen[g] = true;
                    clean.push(g);
                }
            }
        }
        var json = JSON.stringify(clean);
        if (layoutsCollectionSettings.groupOrder !== json) {
            layoutsCollectionSettings.groupOrder = json;
        }
        Context.writeSetting("ViewportsLayoutsCollection", "groupOrder", json);
        Qt.callLater(rootWindow.rebuildTopBarEntries);
    }

    function resolveTopLevelTokens() {
        var ungroupedMap = Object.create(null);
        var ungroupedList = [];
        var groupMap = Object.create(null);
        var discoveredGroups = [];
        for (var i = 0; i < layoutsCollectionModel.count; ++i) {
            var layout = layoutsCollectionModel.get(i);
            if (!layout || !layout.visible) {
                continue;
            }
            var uid = String(layout.uid || "");
            if (uid === "") {
                uid = "idx_" + i;
            }
            var showNvrIcon = !!layout.isNvr;
            var badgeColor = layout.badgeColor ? String(layout.badgeColor) : "";
            var label = formatLayoutViewLabel(i, layout);
            var rawGroups = layout.groups ? layout.groups : [];
            var assignedGroupCount = 0;
            for (var gIdx = 0; gIdx < rawGroups.length; ++gIdx) {
                var grp = String(rawGroups[gIdx] || "").trim();
                if (grp === "") continue;
                assignedGroupCount++;
                if (!groupMap[grp]) {
                    groupMap[grp] = [];
                    discoveredGroups.push(grp);
                }
                groupMap[grp].push({
                    layoutIndex: i,
                    label: label,
                    showNvrIcon: showNvrIcon,
                    badgeColor: badgeColor
                });
            }
            if (layout.showUngrouped !== false || assignedGroupCount === 0) {
                var layoutTok = "layout:" + uid;
                var lObj = {
                    token: layoutTok,
                    uid: uid,
                    layoutIndex: i,
                    label: label,
                    showNvrIcon: showNvrIcon,
                    badgeColor: badgeColor
                };
                ungroupedMap[layoutTok] = lObj;
                ungroupedList.push(lObj);
            }
        }

        return {
            ungroupedMap: ungroupedMap,
            ungroupedList: ungroupedList,
            groupMap: groupMap,
            discoveredGroups: discoveredGroups
        };
    }

    function rebuildTopBarEntries() {
        var resolved = resolveTopLevelTokens();
        var ungroupedMap = resolved.ungroupedMap;
        var ungroupedList = resolved.ungroupedList;
        var groupMap = resolved.groupMap;
        var discoveredGroups = resolved.discoveredGroups;
        var meta = getViewGroupMeta();

        var preferredOrder = getViewGroupOrder();
        var sectionList = [];
        var addedTokens = Object.create(null);
        var hasExplicitLayoutTokens = false;
        for (var c = 0; c < preferredOrder.length; ++c) {
            if (preferredOrder[c].indexOf("layout:") === 0) {
                hasExplicitLayoutTokens = true;
                break;
            }
        }

        function appendGroup(grpName) {
            var gTok = "group:" + grpName;
            if (addedTokens[gTok] || !groupMap[grpName]) return;
            addedTokens[gTok] = true;
            var gMeta = meta[grpName] || ({});
            sectionList.push({
                sectionType: "group",
                itemType: "group",
                key: gTok,
                isGroup: true,
                groupName: grpName,
                collapsedByDefault: !!gMeta.collapsedByDefault,
                items: groupMap[grpName]
            });
        }

        function appendLayout(uObj) {
            if (!uObj || addedTokens[uObj.token]) return;
            addedTokens[uObj.token] = true;
            sectionList.push({
                sectionType: "layout",
                itemType: "layout",
                key: uObj.token,
                uid: uObj.uid,
                isGroup: false,
                layoutIndex: uObj.layoutIndex,
                label: uObj.label,
                showNvrIcon: uObj.showNvrIcon,
                badgeColor: uObj.badgeColor
            });
        }

        // If config had no ungrouped anchor and no explicit layout tokens yet, place ungrouped items first
        if (!hasExplicitLayoutTokens && preferredOrder.indexOf(ungroupedOrderKey) === -1) {
            for (var u0 = 0; u0 < ungroupedList.length; ++u0) {
                appendLayout(ungroupedList[u0]);
            }
        }

        for (var p = 0; p < preferredOrder.length; ++p) {
            var pk = preferredOrder[p];
            if (pk === ungroupedOrderKey) {
                for (var u1 = 0; u1 < ungroupedList.length; ++u1) {
                    if (preferredOrder.indexOf(ungroupedList[u1].token) === -1) {
                        appendLayout(ungroupedList[u1]);
                    }
                }
            } else if (pk.indexOf("layout:") === 0) {
                if (ungroupedMap[pk]) {
                    appendLayout(ungroupedMap[pk]);
                }
            } else if (pk.indexOf("group:") === 0) {
                var grpName = pk.substring(6);
                appendGroup(grpName);
            } else if (pk.indexOf("sep:") === 0) {
                if (!addedTokens[pk]) {
                    addedTokens[pk] = true;
                    sectionList.push({
                        sectionType: "separator",
                        itemType: "separator",
                        key: pk,
                        isGroup: false,
                        isSeparator: true
                    });
                }
            }
        }

        // Append newly added ungrouped layouts and discovered groups not yet in groupOrder
        for (var u2 = 0; u2 < ungroupedList.length; ++u2) {
            appendLayout(ungroupedList[u2]);
        }
        for (var d = 0; d < discoveredGroups.length; ++d) {
            appendGroup(discoveredGroups[d]);
        }

        hasAnyGroupedViews = discoveredGroups.length > 0;
        var sig = JSON.stringify(sectionList);
        if (sig !== _topBarEntriesSig) {
            _topBarEntriesSig = sig;
            topBarSections = sectionList;
            topBarEntries = sectionList;
        }
    }

    Timer {
        id: keepVisibleTimer
        interval: Math.max(1, viewSettings.topBarPersistenceMs)
        repeat: false
    }

    function triggerTopBarHideDelay() {
        if (viewSettings.topBarPersistenceMs > 0) {
            keepVisibleTimer.start();
        } else {
            keepVisibleTimer.stop();
        }
    }

    Settings {
        id: windowLayoutSettings
        fileName: Context.config.fileName
        category: Context.isAuxiliary ? "AuxiliaryLayout_" + Context.auxiliaryId : "MainLayout"
        property int currentIndex: -1
    }

    Connections {
        target: Context
        property bool isHandlingConfigChange: false
        function onConfigFileChanged() {
            if (isHandlingConfigChange) {
                return;
            }
            isHandlingConfigChange = true;
            try {
            // 1. Check and live-reload Hikvision NVR/Cameras recorders list
            var diskRecorders = Context.readSetting("Hikvision", "recordersJson", "[]");
            if (diskRecorders !== "") {
                if (diskRecorders === rootWindow.lastSavedRecordersJson) {
                    // Disk has caught up to our latest save, or we are in sync.
                    rootWindow.lastLoadedRecordersJson = diskRecorders;
                } else if (diskRecorders === rootWindow.lastLoadedRecordersJson) {
                    // Disk is still showing the old state before our latest save. Ignore it.
                } else if (Date.now() - rootWindow.lastRecordersSaveTime < 2500) {
                    console.log("[Sync] Ignoring disk recorders echo right after local save (within grace period).");
                } else {
                    try {
                        var parsedDisk = JSON.parse(diskRecorders);
                        if (Array.isArray(parsedDisk)) {
                            console.log("[Sync] Live-reloading NVR Recorders list due to external change (" + parsedDisk.length + " recorders)...");
                            rootWindow.lastLoadedRecordersJson = diskRecorders;
                            rootWindow.lastSavedRecordersJson = diskRecorders;
                            rootWindow.hikvisionRecordersJson = diskRecorders;
                        }
                    } catch(e) {
                        console.log("[Sync] Ignoring malformed disk recorders JSON:", e);
                    }
                }
            }

            // 2. Check and live-reload Viewport Layouts definitions
            var diskModels = Context.readSetting("ViewportsLayoutsCollection", "models", "");
            if (diskModels !== "") {
                if (diskModels === rootWindow.lastSavedModelsJson) {
                    // Disk has caught up to our latest save, or we are in sync.
                    rootWindow.lastLoadedModelsJson = diskModels;
                } else if (diskModels === rootWindow.lastLoadedModelsJson) {
                    // Disk is still showing the old state before our latest save. Ignore it.
                } else {
                    // External change!
                    console.log("[Sync] Live-reloading Viewports Layouts list due to external change...");
                    saveTimer.stop();
                    rootWindow.lastLoadedModelsJson = diskModels;
                    rootWindow.lastSavedModelsJson = diskModels;
                    layoutsCollectionSettings.models = diskModels;
                    rootWindow.isSyncing = true;
                    try {
                        layoutsCollectionModel.fromJSValue(JSON.parse(diskModels));
                    } catch(e) {
                        console.log("[Sync] Error parsing updated layouts:", e);
                    } finally {
                        syncEndTimer.restart();
                    }
                }
            }

            // 3. Check and live-reload General Settings
            rootWindow.loadGeneralSettings();
            var diskResetEpoch = String(Context.readSetting("", "placementResetEpoch", "") || "");
            if (diskResetEpoch !== "" && diskResetEpoch !== rootWindow.lastHandledPlacementResetEpoch) {
                rootWindow.lastHandledPlacementResetEpoch = diskResetEpoch;
                rootWindow.applyLocalWindowPlacementReset();
            }
            rootWindow.loadRemoteSettings();
            if (rootWindow.isStartupComplete && !Context.isAuxiliary) {
                RemoteControl.syncWithConfig();
            }
            if (!Context.isAuxiliary) {
                var diskCurrentIndex = parseInt(Context.readSetting("MainLayout", "currentIndex", windowLayoutSettings.currentIndex), 10);
                if (!isNaN(diskCurrentIndex) && layoutsCollectionModel.count > 0) {
                    var targetIdx = rootWindow.isLayoutIndexVisible(diskCurrentIndex)
                        ? diskCurrentIndex
                        : rootWindow.findFirstVisibleLayoutIndex();
                    if (targetIdx !== rootWindow.lastSavedCurrentIndex) {
                        rootWindow.lastSavedCurrentIndex = targetIdx;
                        if (windowLayoutSettings.currentIndex !== targetIdx) {
                            windowLayoutSettings.currentIndex = targetIdx;
                        }
                        if (stackLayout.currentIndex !== targetIdx) {
                            stackLayout.currentIndex = targetIdx;
                        }
                    }
                }
            }

            // 4. Check and live-reload Theme & View Settings
            Theme.reloadFromConfig();
            rootWindow.loadViewSettings();
            rootWindow.loadViewportSettings();
            var defaultStr = "{\"analyzeduration\":100000,\"probesize\":500000,\"fflags\":\"nobuffer\",\"flags\":\"low_delay\",\"stimeout\":5000000,\"rtsp_transport\":\"tcp\"}";
            var hasMigratedLowLatency = Context.readSetting("ViewportsLayoutsCollection", "migratedLowLatencyFlags", false);
            var hasMigratedAnalyzeduration = Context.readSetting("ViewportsLayoutsCollection", "migratedAnalyzeduration100ms", false);
            var hasMigratedSTimeout = Context.readSetting("ViewportsLayoutsCollection", "migratedTimeout5s_v2", false);
            var hasMigratedRtspTcp = Context.readSetting("ViewportsLayoutsCollection", "migratedRtspTcp", false);
            var diskDefaultAVFormatOptions = Context.readSetting("ViewportsLayoutsCollection", "defaultAVFormatOptions", defaultStr);

            if (!hasMigratedLowLatency || !hasMigratedAnalyzeduration || !hasMigratedSTimeout || !hasMigratedRtspTcp) {
                var optionsUpdated = false;
                try {
                    var opts = JSON.parse(diskDefaultAVFormatOptions);
                    if (!hasMigratedLowLatency) {
                        if (opts["fflags"] === undefined) {
                            opts["fflags"] = "nobuffer";
                            optionsUpdated = true;
                        }
                        if (opts["flags"] === undefined) {
                            opts["flags"] = "low_delay";
                            optionsUpdated = true;
                        }
                    }
                    if (!hasMigratedAnalyzeduration && opts["analyzeduration"] == 0) {
                        opts["analyzeduration"] = 100000;
                        optionsUpdated = true;
                    }
                    if (!hasMigratedSTimeout) {
                        ["stimeout", "timeout", "rw_timeout"].forEach(function(key) {
                            if (opts[key] === undefined) {
                                opts[key] = 5000000;
                                optionsUpdated = true;
                            }
                        });
                    }
                    if (!hasMigratedRtspTcp && opts["rtsp_transport"] === undefined) {
                        opts["rtsp_transport"] = "tcp";
                        optionsUpdated = true;
                    }
                    if (optionsUpdated) {
                        diskDefaultAVFormatOptions = JSON.stringify(opts);
                    }
                } catch(err) {
                    console.warn("Failed to migrate AV format options");
                }

                // Persist migration flags before writing defaultAVFormatOptions to prevent any re-entrant loop
                if (!hasMigratedLowLatency) Context.writeSetting("ViewportsLayoutsCollection", "migratedLowLatencyFlags", true);
                if (!hasMigratedAnalyzeduration) Context.writeSetting("ViewportsLayoutsCollection", "migratedAnalyzeduration100ms", true);
                if (!hasMigratedSTimeout) Context.writeSetting("ViewportsLayoutsCollection", "migratedTimeout5s_v2", true);
                if (!hasMigratedRtspTcp) Context.writeSetting("ViewportsLayoutsCollection", "migratedRtspTcp", true);
                if (optionsUpdated) {
                    Context.writeSetting("ViewportsLayoutsCollection", "defaultAVFormatOptions", diskDefaultAVFormatOptions);
                }
            }

            if (layoutsCollectionSettings.defaultAVFormatOptions !== diskDefaultAVFormatOptions) {
                layoutsCollectionSettings.defaultAVFormatOptions = diskDefaultAVFormatOptions;
            }

            var diskGroupOrder = Context.readSetting("ViewportsLayoutsCollection", "groupOrder", "[]");
            if (layoutsCollectionSettings.groupOrder !== diskGroupOrder) {
                layoutsCollectionSettings.groupOrder = diskGroupOrder;
                Qt.callLater(rootWindow.rebuildTopBarEntries);
            }

            var diskGroupMeta = Context.readSetting("ViewportsLayoutsCollection", "groupMeta", "{}");
            if (layoutsCollectionSettings.groupMeta !== diskGroupMeta) {
                layoutsCollectionSettings.groupMeta = diskGroupMeta;
                Qt.callLater(rootWindow.rebuildTopBarEntries);
            }


            // 6. Check and live-reload Application Language
            var diskLang = Context.readSetting("", "language", "system");
            if (Context.getLanguage() !== diskLang) {
                console.log("[Sync] Live-reloading language to:", diskLang);
                Context.setLanguage(diskLang);
            }

            // 7. Live-reload NVR Status Manager settings
            NvrStatusManager.reloadSettings();
            } finally {
                isHandlingConfigChange = false;
            }
        }
    }

    Settings {
        id: layoutsCollectionSettings

        fileName: Context.config.fileName
        category: "ViewportsLayoutsCollection"

        property string models
        property string groupOrder: "[]"
        property string groupMeta: "{}"
        property string defaultAVFormatOptions: "{\"analyzeduration\":100000,\"probesize\":500000,\"fflags\":\"nobuffer\",\"flags\":\"low_delay\",\"stimeout\":5000000,\"rtsp_transport\":\"tcp\"}"
        onGroupOrderChanged: Qt.callLater(rootWindow.rebuildTopBarEntries)
        onGroupMetaChanged: Qt.callLater(rootWindow.rebuildTopBarEntries)

        function toJSValue(key) {
            var obj = {};

            try {
                obj = JSON.parse(layoutsCollectionSettings[String(key)]);
            } catch(err) {
                Utils.log_error(qsTr("LNG_00219"));
            }

            return obj;
        }
    }

    property int liveTopBarBgTransparency: 40
    property int liveActionBarBgTransparency: 20

    function actionBarBgColor() {
        var alpha = Math.max(0.0, Math.min(1.0, (100 - rootWindow.liveActionBarBgTransparency) / 100.0));
        return Theme.rgba(Theme.osdActionBarBgBase, alpha);
    }

    function actionBarBorderColor() {
        var t = Math.max(0.0, Math.min(1.0, (100 - rootWindow.liveActionBarBgTransparency) / 100.0));
        var alpha = (t <= 0.001) ? 0.0 : Math.max(0.18, t * 0.75);
        return Theme.rgba(Theme.osdActionBarBorderBase, alpha);
    }

    QtObject {
        id: viewSettings

        property bool hideCursorWhenFullScreen: true
        property bool showChannelStatus: true
        property bool showCameraInfo: true
        property bool hoverControlIcons: true
        property bool showInfoOnHoverOnly: false
        property bool showTopBarByDefault: true
        property int topBarTriggerHeight: 12
        property int topBarPersistenceMs: 500
        property int topBarBgTransparency: 40
        property int actionBarBgTransparency: 20
        property bool disableViewportZoomAnimation: false
        property int viewportBadgeFontSize: 8
        property bool showDecodingDetails: false
        property string topBarOverlapMode: "theme" // "theme" | "overlay" | "push"
        onTopBarBgTransparencyChanged: rootWindow.liveTopBarBgTransparency = topBarBgTransparency
        onActionBarBgTransparencyChanged: rootWindow.liveActionBarBgTransparency = actionBarBgTransparency
        Component.onCompleted: {
            rootWindow.loadViewSettings();
            rootWindow.liveTopBarBgTransparency = topBarBgTransparency;
            rootWindow.liveActionBarBgTransparency = actionBarBgTransparency;
        }
    }

    QtObject {
        id: viewportSettings

        property bool noUnmuteWhenFullScreen: false
        Component.onCompleted: rootWindow.loadViewportSettings()
    }

    Shortcut {
        sequence: "M"
        onActivated: {
            var activeLayout = Utils.currentLayout();
            var activeModel = Utils.currentModel();
            if (activeLayout && activeModel && activeLayout.focusIndex >= 0) {
                var item = activeModel.get(activeLayout.focusIndex);
                var viewport = activeLayout.get(activeLayout.focusIndex);

                if (viewport && viewport.hasAudio) {
                    if (item.volume > 0) {
                        item.volume = 0;
                    } else {
                        item.volume = 1;
                    }
                }
            }
        }
    }
    Shortcut {
        sequence: "Alt+Right"
        onActivated: rootWindow.stepVisibleLayout(true)
    }
    Shortcut {
        sequence: "Alt+Left"
        onActivated: rootWindow.stepVisibleLayout(false)
    }
    // Shortcuts for the first 9 visible presets (Alt + 1, Alt + 2, ..., Alt + 9)
    Repeater {
        model: Context.config.kioskMode ? 0 : 9

        Item {
            Shortcut {
                sequence: "Alt+" + (index + 1)
                onActivated: {
                    var vis = rootWindow.getVisibleLayoutIndices();
                    if (index < vis.length) {
                        stackLayout.currentIndex = vis[index];
                    }
                }
            }
        }
    }
    Shortcut {
        sequences: ["F11", StandardKey.FullScreen]
        onActivated: toggleFullScreen()
        onActivatedAmbiguously: toggleFullScreen()

        function toggleFullScreen() {
            Context.config.fullScreen = !Context.config.fullScreen;
        }
    }
    Shortcut {
        sequences: ["Ctrl+F", "Ctrl+S"]
        onActivated: rootWindow.toggleCameraSearchWindow()
    }
    Shortcut {
        sequence: StandardKey.Quit
        onActivated: rootWindow.performCleanQuit()
    }

    Shortcut {
        sequence: "Ctrl+N"
        onActivated: rootWindow.openAuxiliaryWindow()
    }

    function setRootWindowRatio(ratio) {
        var model = Utils.currentModel();
        if (!model) return;
        var horzRatio = model.size.width * ratio.width;
        var vertRatio = model.size.height * ratio.height;
        var pixels = Math.round(rootWindow.width / horzRatio);

        if (!Context.config.fullScreen) {
            rootWindow.width = horzRatio * pixels;
            rootWindow.height = vertRatio * pixels;
        }
    }

    function openAuxiliaryWindow(initialState) {
        loadingTimer.start();
        Context.startAuxiliaryProcess();
    }

    function openPlaybackWindow(recInfo, channelId, cameraName) {
        if (playbackWindowLoader.active) {
            if (playbackWindowLoader.item) {
                playbackWindowLoader.item.loadSingleCamera(recInfo, channelId, cameraName);
                playbackWindowLoader.item.show();
                playbackWindowLoader.item.raise();
            }
        } else {
            playbackWindowLoader.setSource("qrc:/src/PlaybackWindow.qml", {
                "recorderInfo": recInfo,
                "channelId": channelId,
                "cameraName": cameraName,
                "width": rootWindow.width * 0.9,
                "height": rootWindow.height * 0.9
            });
            playbackWindowLoader.active = true;
        }
    }

    function openPlaybackWindowEmpty() {
        openPlaybackWindow(null, -1, "");
    }

    function openDownloadDialog() {
        var cams = [];
        var seen = {};
        var model = Utils.currentModel();
        if (model) {
            var count = (typeof model.count === "function") ? model.count() : (model.count || 0);
            for (var i = 0; i < count; ++i) {
                var vp = model.get(i);
                if (!vp) continue;
                var rawUrl = String(vp.url || "").trim();
                if (rawUrl.indexOf("hikvision://") !== 0) {
                    rawUrl = String(vp.secondaryUrl || "").trim();
                }
                if (rawUrl.indexOf("hikvision://") !== 0) continue;
                var rest = rawUrl.substring(12);
                var slashIdx = rest.indexOf("/");
                if (slashIdx === -1) continue;
                var recIp = rest.substring(0, slashIdx).trim();
                var chId = parseInt(rest.substring(slashIdx + 1), 10);
                if (recIp === "" || isNaN(chId)) continue;
                var key = recIp + "/" + chId;
                if (seen[key]) continue;
                seen[key] = true;
                var rec = findRecorderByIp(recIp);
                if (!rec) continue;
                var camName = "Ch " + chId;
                if (rec.cameras) {
                    for (var c = 0; c < rec.cameras.length; ++c) {
                        if (String(rec.cameras[c].channelId) === String(chId)) {
                            var cn = String(rec.cameras[c].customName || "").trim();
                            var nm = String(rec.cameras[c].name || "").trim();
                            camName = cn !== "" ? cn : (nm !== "" ? nm : camName);
                            break;
                        }
                    }
                }
                var sdkPort = parseInt(rec.sdkPort || rec.port || 8000, 10) || 8000;
                var httpPort = parseInt(rec.httpPort || (rec.port == 8000 ? 80 : rec.port) || 80, 10) || 80;
                var rtspPort = parseInt(rec.rtspPort || 554, 10) || 554;
                if (!rec.ip || String(rec.ip).trim() === "") continue;
                cams.push({
                    ip: String(rec.ip).trim(),
                    port: sdkPort,
                    sdkPort: sdkPort,
                    httpPort: httpPort,
                    rtspPort: rtspPort,
                    remoteRecorder: !!rec.remoteRecorder,
                    username: rec.username || "",
                    password: rec.password || "",
                    channelId: chId,
                    recorderName: (rec.name && String(rec.name).trim() !== "") ? String(rec.name).trim() : recIp,
                    cameraName: camName,
                    downloadEnabled: true
                });
            }
        }
        if (cams.length > 0) {
            liveDownloadDialog.activeCamerasList = cams;
            liveDownloadDialog.targetDate = new Date();
            liveDownloadDialog.open();
        } else {
            openPlaybackWindowEmpty();
        }
    }

    Component {
        id: nvrCamerasWindowComponent
        NvrCamerasWindow {}
    }

    function openNvrCamerasWindow(recorderData) {
        if (!recorderData) return null;
        var win = nvrCamerasWindowComponent.createObject(rootWindow);
        if (win) {
            win.recorder = JSON.parse(JSON.stringify(recorderData));
            win.show();
            win.raise();
        }
        return win;
    }

    property var cameraSearchWindowInstance: null
    property var renameWindowsByCamera: ({})
    property string highlightedCameraUrl: ""
    property var highlightedLayoutIndices: ([])

    Timer {
        id: searchHighlightTimer
        interval: 5000
        repeat: false
        onTriggered: {
            rootWindow.highlightedCameraUrl = "";
            rootWindow.highlightedLayoutIndices = [];
        }
    }

    function clearCameraSearchHighlight() {
        searchHighlightTimer.stop();
        highlightedCameraUrl = "";
        highlightedLayoutIndices = [];
    }

    function highlightCameraInLayouts(cameraUrl) {
        var u = String(cameraUrl || "").trim();
        if (u === "") return;
        highlightedCameraUrl = u;

        var otherIndices = [];
        for (var li = 0; li < layoutsCollectionModel.count; ++li) {
            if (li === stackLayout.currentIndex) continue;
            var layout = layoutsCollectionModel.get(li);
            if (!layout || layout.visible === false) continue;
            var vpCount = typeof layout.count === "function" ? layout.count() : (layout.count || 0);
            for (var vi = 0; vi < vpCount; ++vi) {
                var vp = layout.get(vi);
                if (vp && (String(vp.url || "").trim() === u || String(vp.secondaryUrl || "").trim() === u)) {
                    otherIndices.push(li);
                    break;
                }
            }
        }
        highlightedLayoutIndices = otherIndices;
        if (otherIndices.length > 0 && topBarAutoCollapse) {
            keepVisibleTimer.restart();
        }
        searchHighlightTimer.restart();
    }

    Component {
        id: cameraRenameWindowComponent
        CameraRenameWindow {}
    }

    function openCameraRenameWindow(cameraUrl) {
        var u = String(cameraUrl || "").trim();
        if (u.indexOf("hikvision://") !== 0) return null;
        var rest = u.substring(12);
        var slashIdx = rest.indexOf("/");
        if (slashIdx === -1) return null;
        var recIp = rest.substring(0, slashIdx).trim();
        var chId = parseInt(rest.substring(slashIdx + 1));
        if (recIp === "" || isNaN(chId)) return null;

        var key = recIp + "_" + chId;
        if (renameWindowsByCamera[key]) {
            var existing = renameWindowsByCamera[key];
            existing.show();
            existing.raise();
            existing.requestActivate();
            return existing;
        }

        var origName = "";
        var custName = "";
        try {
            var list = JSON.parse(rootWindow.hikvisionRecordersJson || "[]");
            for (var i = 0; i < list.length; ++i) {
                if (list[i] && list[i].ip === recIp && list[i].cameras) {
                    for (var j = 0; j < list[i].cameras.length; ++j) {
                        if (String(list[i].cameras[j].channelId) === String(chId)) {
                            origName = list[i].cameras[j].name || "";
                            custName = list[i].cameras[j].customName || "";
                            break;
                        }
                    }
                    break;
                }
            }
        } catch (e) {}

        var win = cameraRenameWindowComponent.createObject(rootWindow, {
            "recorderIp": recIp,
            "channelId": chId,
            "originalName": origName,
            "currentCustomName": custName
        });
        if (win) {
            renameWindowsByCamera[key] = win;
            win.show();
            win.raise();
            win.requestActivate();
        }
        return win;
    }

    Component {
        id: cameraSearchWindowComponent
        CameraSearchWindow {}
    }

    function toggleCameraSearchWindow() {
        if (cameraSearchWindowInstance) {
            cameraSearchWindowInstance.close();
        } else {
            openCameraSearchWindow();
        }
    }

    function openCameraSearchWindow() {
        if (cameraSearchWindowInstance) {
            cameraSearchWindowInstance.show();
            cameraSearchWindowInstance.raise();
            cameraSearchWindowInstance.requestActivate();
            return cameraSearchWindowInstance;
        }
        var win = cameraSearchWindowComponent.createObject(rootWindow);
        if (win) {
            cameraSearchWindowInstance = win;
            win.show();
            win.raise();
            win.requestActivate();
        }
        return win;
    }



    ViewportsLayoutsCollectionModel {
        id: layoutsCollectionModel

        // Demo group
        ViewportsLayoutModel {
            size: Qt.size(2, 2)
        }
        ViewportsLayoutModel {
            size: Qt.size(3, 3)
        }
        ViewportsLayoutModel {
            size: Qt.size(1, 1)
        }

        onCountChanged: {
            if (rootWindow.isStartupComplete && !rootWindow.isSyncing && stackLayout.currentIndex >= 0) {
                if (stackLayout.currentIndex >= layoutsCollectionModel.count) {
                    stackLayout.currentIndex = rootWindow.findFirstVisibleLayoutIndex();
                } else if (!rootWindow.isLayoutIndexVisible(stackLayout.currentIndex)) {
                    rootWindow.ensureActiveLayoutIsVisible();
                }
            }
            Qt.callLater(rootWindow.rebuildTopBarEntries);
        }
        onLayoutMoved: {
            if (!rootWindow.isMovingLayout) {
                stackLayout.currentIndex = rootWindow.remapIndexAfterMove(stackLayout.currentIndex, from, to);
            }
            Qt.callLater(rootWindow.rebuildTopBarEntries);
        }
        Component.onCompleted: {
            // Demo streams
            get(0).get(0).url = "rtmp://live.a71.ru/demo/0";
            get(0).get(1).url = "rtmp://live.a71.ru/demo/1";

            var initialModels = "";
            rootWindow.isSyncing = true;
            try {
                if (!layoutsCollectionSettings.models.isEmpty()) {
                    initialModels = layoutsCollectionSettings.models;
                    var parsedModels = JSON.parse(initialModels);
                    
                    // Migrate hikvision URLs to strip credentials and port
                    for (var i = 0; i < parsedModels.length; i++) {
                        var model = parsedModels[i];
                        if (model.items) {
                            for (var j = 0; j < model.items.length; j++) {
                                var item = model.items[j];
                                ["url", "secondaryUrl"].forEach(function(prop) {
                                    if (item[prop] && item[prop].indexOf("hikvision://") === 0) {
                                        var uri = item[prop];
                                        var content = uri.substring(12);
                                        var chanIdx = content.indexOf("/");
                                        var chanId = chanIdx !== -1 ? content.substring(chanIdx) : "/1";
                                        var addrPart = content.substring(0, chanIdx !== -1 ? chanIdx : content.length);
                                        var ipPort = addrPart.split("@").pop().split(":");
                                        var ip = ipPort[0] || "";
                                        item[prop] = "hikvision://" + ip + chanId;
                                    }
                                });
                            }
                        }
                    }
                    
                    fromJSValue(parsedModels);
                }
            } catch(err) {
                Utils.log_error(qsTr("LNG_00219"));
            } finally {
                rootWindow.isSyncing = false;
            }
            rootWindow.lastLoadedModelsJson = initialModels;
            rootWindow.lastSavedModelsJson = initialModels;
            var initialRecorders = Context.readSetting("Hikvision", "recordersJson", "[]");
            rootWindow.lastLoadedRecordersJson = initialRecorders;
            rootWindow.lastSavedRecordersJson = initialRecorders;
            NvrStatusManager.onRecordersChanged(rootWindow.hikvisionRecordersJson);

            layoutsCollectionModel.changed.connect(function () {
                Qt.callLater(rootWindow.rebuildTopBarEntries);
                Qt.callLater(rootWindow.reportCurrentWindowLayout);
                if (rootWindow.isSyncing) return;
                rootWindow.ensureActiveLayoutIsVisible();
                saveTimer.restart();
            });
            rootWindow.rebuildTopBarEntries();
            rootWindow.loadGeneralSettings();
            rootWindow.loadRemoteSettings();

            if (Context.isAuxiliary) {
                var auxFinalIndex = -1;
                if (generalSettings.rememberAuxiliaryLayouts && Context.auxiliaryId > 0) {
                    var auxDiskIdx = parseInt(Context.readSetting("AuxiliaryLayout_" + Context.auxiliaryId, "currentIndex", -1), 10);
                    if (!isNaN(auxDiskIdx) && auxDiskIdx >= 0 && rootWindow.isLayoutIndexVisible(auxDiskIdx)) {
                        auxFinalIndex = auxDiskIdx;
                    }
                }
                stackLayout.currentIndex = auxFinalIndex;
                windowLayoutSettings.currentIndex = auxFinalIndex;
            } else {
                var candidateIndex = -1;
                if (Context.config.currentIndex >= 0) {
                    candidateIndex = Context.config.currentIndex;
                } else {
                    var diskIdx = parseInt(Context.readSetting("MainLayout", "currentIndex", -1), 10);
                    if (!isNaN(diskIdx) && diskIdx >= 0) {
                        candidateIndex = diskIdx;
                    } else if (windowLayoutSettings.currentIndex >= 0) {
                        candidateIndex = windowLayoutSettings.currentIndex;
                    }
                }

                var finalIndex = 0;
                if (rootWindow.isLayoutIndexVisible(candidateIndex)) {
                    finalIndex = candidateIndex;
                } else {
                    finalIndex = rootWindow.findFirstVisibleLayoutIndex();
                }

                stackLayout.currentIndex = finalIndex;
                rootWindow.lastSavedCurrentIndex = finalIndex;
                windowLayoutSettings.currentIndex = finalIndex;
                Context.writeSetting("MainLayout", "currentIndex", finalIndex);
            }
            rootWindow.isStartupComplete = true;
            rootWindow.reportCurrentWindowLayout();
            // Only probe GPU on startup if the user explicitly opted into GPU decoding
            rootWindow.maybeStartGpuProbe();
            // Start local headless CLI control IPC bridge for the primary instance (independent of WebUI state)
            if (!Context.isAuxiliary) {
                RemoteControl.startControlBridge();
            }
            // Start LAN remote control ONLY if explicitly enabled by the user
            if (!Context.isAuxiliary && remoteSettings.enabled && remoteSettings.username !== "" && remoteSettings.passwordHash.length === 32) {
                RemoteControl.start(remoteSettings.port, remoteSettings.username, remoteSettings.passwordHash,
                                    remoteSettings.useHttps, remoteSettings.certPath, remoteSettings.keyPath);
            } else if (Context.isAuxiliary && Context.auxiliaryId > 0) {
                RemoteControl.startAuxiliaryBridge(Context.auxiliaryId);
            }
        }
    }

    property bool pointerInTopBar: false

    // Track pointer across the full window (including child Buttons that swallow MouseArea hover)
    EventFilter {
        id: topBarPointerFilter
        target: rootWindow
        eventTypes: ["MouseMove", "MouseButtonRelease", "Leave"]
        onEventFiltered: {
            if (properties.type === "Leave") {
                viewsArea.clearPointer();
                if (rootWindow.pointerInTopBar) {
                    rootWindow.pointerInTopBar = false;
                    if (rootWindow.topBarAutoCollapse && !hoverArea.containsMouse) {
                        rootWindow.triggerTopBarHideDelay();
                    }
                }
                return;
            }
            if (properties.type === "MouseButtonRelease") {
                viewsArea.scheduleSceneClick(properties.x, properties.y);
                return;
            }
            var mx = properties.x;
            var my = properties.y;
            var insideTopTrigger = (my >= 0 && my <= viewSettings.topBarTriggerHeight);
            var insideBar = topToolBar.containsPointInWindow(mx, my);
            viewsArea.updatePointerScenePos(mx, my, insideBar);
            var nowInside = insideTopTrigger || insideBar;
            if (nowInside !== rootWindow.pointerInTopBar) {
                rootWindow.pointerInTopBar = nowInside;
                if (nowInside) {
                    keepVisibleTimer.stop();
                } else if (rootWindow.topBarAutoCollapse && !hoverArea.containsMouse) {
                    rootWindow.triggerTopBarHideDelay();
                }
            }
        }
    }

    // Hover area at the very top edge of the window to slide down the top bar
    MouseArea {
        id: hoverArea
        height: viewSettings.topBarTriggerHeight
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        z: 9998
        onContainsMouseChanged: {
            if (containsMouse) {
                keepVisibleTimer.stop();
            } else if (!rootWindow.pointerInTopBar) {
                rootWindow.triggerTopBarHideDelay();
            }
        }
    }

    // Sleek horizontal top bar supporting both "dock" (centered stepped Shape) and "fullwidth" modes
    Item {
        id: topToolBar
        readonly property bool isFullWidthBar: Theme.topBarStyle === "fullwidth"
        readonly property bool viewsOnLeft: isFullWidthBar && Theme.topBarViewsAlignment === "left"
        readonly property bool showToolLabels: isFullWidthBar && Theme.topBarShowToolLabels && width >= Theme.topBarShowToolLabelsMinWidth
        readonly property real topInset: isFullWidthBar ? 0 : Theme.topBarTopHiddenInset
        readonly property real radiusVal: Theme.topBarRadius
        readonly property real leftSectionHeight: Theme.topBarHeight + topInset
        readonly property bool hasGridExtension: !viewsOnLeft && !generalSettings.lockGridSize
        readonly property real quitBtnWidth: Theme.topBarButtonSize
        readonly property real winControlsWidth: windowControlsRow.width
        readonly property real moreBtnWidth: viewsOnLeft ? Theme.topBarButtonSize : 0
        readonly property real dockToolsWidth: dockToolsRow.width
        readonly property real statusToolsWidth: statusToolsRow.width
        readonly property real labeledToolsWidth: cloudLabeledToolsRow.width
        readonly property real cloudWinDividerSpace: viewsOnLeft ? (Theme.topBarSpacing + 1 + Theme.topBarSpacing) : 0
        readonly property real cloudToolsDividerSpace: viewsOnLeft ? (Theme.topBarSpacing + 1 + Theme.topBarSpacing) : 0
        readonly property real leftSectionWidth: Theme.topBarPaddingX + quitBtnWidth + Theme.topBarSpacing + winControlsWidth + Theme.topBarSpacing + dockToolsWidth + Theme.topBarSpacing + statusToolsWidth + Theme.topBarSpacing + labeledToolsWidth + (hasGridExtension ? 4 : (viewsArea.hasAnyViews ? 4 : Theme.topBarPaddingX))

        readonly property real gridButtonSize: Theme.topBarGridButtonSize
        readonly property real gridSpacing: Theme.topBarGridSpacing
        readonly property real contentGridWidth: 3 * gridButtonSize + 2 * gridSpacing
        readonly property real contentGridHeight: Theme.topBarButtonSize + 4 + Theme.topBarButtonSize + 4 + (3 * gridButtonSize + 2 * gridSpacing)
        readonly property real gridSectionWidth: viewsOnLeft ? 0 : (hasGridExtension ? (contentGridWidth + 22) : (Theme.topBarButtonSize + 12))
        readonly property real gridSectionHeight: hasGridExtension ? (contentGridHeight + (isFullWidthBar ? 14 : 26)) : leftSectionHeight

        readonly property real xGrid: isFullWidthBar
            ? (viewsOnLeft ? width : leftSectionWidth)
            : leftSectionWidth
        readonly property real xViews: isFullWidthBar
            ? (viewsOnLeft ? 0 : (leftSectionWidth + gridSectionWidth))
            : (xGrid + gridSectionWidth)

        // Dynamic views width: available space in window before hitting margins
        readonly property real rightControlsTotalWidth: Theme.topBarPaddingX + quitBtnWidth + Theme.topBarSpacing + winControlsWidth + cloudWinDividerSpace + moreBtnWidth + Theme.topBarSpacing + dockToolsWidth + Theme.topBarSpacing + statusToolsWidth + cloudToolsDividerSpace + labeledToolsWidth
        readonly property real availViewsWidth: isFullWidthBar
            ? Math.max(150, rootWindow.width - (viewsOnLeft ? rightControlsTotalWidth : (leftSectionWidth + gridSectionWidth)) - Theme.topBarPaddingX * 2 - 16)
            : Math.max(150, (rootWindow.width - 48) - xViews - 36)
        // Wrapping threshold: wrap dynamically when hitting available width or a comfortable ratio
        readonly property real maxViewsWidth: isFullWidthBar
            ? availViewsWidth
            : Math.max(150, Math.min(availViewsWidth, Math.max(500, rootWindow.width * 0.55)))

        readonly property real contentViewsWidth: Math.ceil(viewsArea.contentWidth)
        readonly property real contentViewsHeight: Math.ceil(viewsArea.contentHeight)

        readonly property real viewsSectionHeight: viewsArea.hasAnyViews
            ? Math.max(leftSectionHeight, contentViewsHeight + ((isFullWidthBar && Theme.badgeViewStyle === "tab") ? 0 : (isFullWidthBar ? 14 : 26)))
            : leftSectionHeight
        readonly property bool hasExtension: viewsArea.hasAnyViews && viewsSectionHeight > leftSectionHeight
        readonly property real viewsSectionWidth: viewsArea.hasAnyViews ? (contentViewsWidth + (hasExtension ? 22 : 16)) : 0
        readonly property real endHeight: viewsArea.hasAnyViews ? viewsSectionHeight : gridSectionHeight

        // When topBarOverlapMode === "push", shrink the camera grid by this live visible height
        // (for stepped dock, only the base row pushes down when grid extension isn't open so we don't waste huge space;
        // for fullwidth, the full visible bar height pushes down cleanly).
        readonly property real pushBaseHeight: isFullWidthBar
            ? (viewsArea.hasAnyViews ? Math.max(leftSectionHeight, viewsSectionHeight) : leftSectionHeight)
            : Math.max(leftSectionHeight, viewsArea.hasAnyViews ? viewsSectionHeight : leftSectionHeight)
        readonly property real visiblePushHeight: Math.max(0, y + pushBaseHeight)

        x: isFullWidthBar ? 0 : (parent.width - width) * 0.5
        width: isFullWidthBar ? parent.width : (xViews + viewsSectionWidth)
        height: isFullWidthBar
            ? Math.max(leftSectionHeight, viewsSectionHeight)
            : Math.max(leftSectionHeight, Math.max(gridSectionHeight, viewsSectionHeight))
        z: 9999

        function containsPointInWindow(mx, my) {
            if (isFullWidthBar) {
                var fTop = isShown ? 0 : topToolBar.y;
                if (mx < 0 || mx > topToolBar.width || my < fTop) {
                    return false;
                }
                var relY = my - fTop;
                if (topToolBar.hasGridExtension && mx >= topToolBar.xGrid && mx <= topToolBar.xGrid + topToolBar.gridSectionWidth) {
                    return relY <= topToolBar.gridSectionHeight;
                }
                return relY <= topToolBar.height;
            }
            var activeTop = (hoverArea.containsMouse || rootWindow.pointerInTopBar || keepVisibleTimer.running) ? -topInset : topToolBar.y;
            var lx = mx - topToolBar.x;
            var ly = my - activeTop;
            if (lx < 0 || lx > topToolBar.width || ly < 0) {
                return false;
            }
            if (viewsArea.hasAnyViews && lx >= topToolBar.xViews) {
                return ly <= topToolBar.viewsSectionHeight;
            }
            if (topToolBar.hasGridExtension && lx >= topToolBar.xGrid) {
                return ly <= topToolBar.gridSectionHeight;
            }
            return ly <= topToolBar.leftSectionHeight;
        }

        // In dock mode slides down to y: -topInset so top rounded corners stay off-screen;
        // in fullwidth mode slides cleanly to y: 0.
        readonly property bool isShown: !rootWindow.topBarAutoCollapse || hoverArea.containsMouse || rootWindow.pointerInTopBar || keepVisibleTimer.running || cloudMoreMenu.visible
        y: isShown ? -topInset : -height

        Behavior on y {
            NumberAnimation {
                duration: Theme.topBarAnimDurationMs
                easing.type: Easing.OutCubic
            }
        }

        // Full-width bar background (used when Theme.topBarStyle === "fullwidth")
        Rectangle {
            id: fullWidthBarBg
            visible: topToolBar.isFullWidthBar
            anchors.fill: parent
            color: (!Theme.topBarAllowTransparency || rootWindow.effectiveTopBarOverlapMode === "push")
                ? Theme.topBarBgColor
                : Theme.rgba(Theme.topBarBgColor, Math.max(0.0, Math.min(1.0, (100 - rootWindow.liveTopBarBgTransparency) / 100.0)))

            Rectangle {
                visible: Theme.topBarHasBottomBorder
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: Theme.topBarBorderColor
            }
        }

        Shape {
            id: topToolBarShape
            visible: !topToolBar.isFullWidthBar
            anchors.fill: parent
            layer.enabled: true
            layer.samples: 4

            ShapePath {
                id: topToolBarPath
                readonly property real inset: 0
                readonly property real w: topToolBar.width
                readonly property real h1: topToolBar.leftSectionHeight
                readonly property real h2: topToolBar.gridSectionHeight
                readonly property real h3: topToolBar.endHeight
                readonly property real x1: topToolBar.xGrid
                readonly property real x2: topToolBar.xViews
                readonly property real r: topToolBar.radiusVal

                readonly property bool hasStepV: viewsArea.hasAnyViews && Math.abs(h3 - h2) > 0.5
                readonly property bool stepVUp: h3 > h2
                readonly property real crV: hasStepV ? Math.min(r, Math.abs(h3 - h2) / 2) : 0.01

                readonly property bool hasStepG: topToolBar.hasGridExtension && Math.abs(h2 - h1) > 0.5
                readonly property real crG: hasStepG ? Math.min(r, Math.abs(h2 - h1) / 2) : 0.01

                readonly property real idleX2: Math.min(w - r, Math.max(r + inset, x1 + topToolBar.gridSectionWidth / 2))

                strokeWidth: -1
                strokeColor: "transparent"
                fillColor: !Theme.topBarAllowTransparency
                    ? Theme.topBarBgColor
                    : Theme.rgba(Theme.topBarBgColor, Math.max(0.0, Math.min(1.0, (100 - rootWindow.liveTopBarBgTransparency) / 100.0)))
                capStyle: ShapePath.RoundCap
                joinStyle: ShapePath.RoundJoin

                startX: topToolBarPath.inset
                startY: 0

                // Top edge
                PathLine { x: topToolBarPath.w; y: 0 }

                // Right edge down
                PathLine { x: topToolBarPath.w; y: topToolBarPath.h3 - topToolBarPath.r }

                // Bottom-right outer corner
                PathArc {
                    x: topToolBarPath.w - topToolBarPath.r
                    y: topToolBarPath.h3
                    radiusX: topToolBarPath.r
                    radiusY: topToolBarPath.r
                    direction: PathArc.Clockwise
                }

                // Bottom edge of views tray to boundary x2
                PathLine {
                    x: topToolBarPath.hasStepV ? (topToolBarPath.x2 + topToolBarPath.crV) : topToolBarPath.idleX2
                    y: topToolBarPath.hasStepV ? topToolBarPath.h3 : topToolBarPath.h2
                }

                // Transition corner 1 at x2 (outer clockwise if stepping up, inner concave if stepping down)
                PathArc {
                    x: topToolBarPath.hasStepV ? topToolBarPath.x2 : topToolBarPath.idleX2
                    y: topToolBarPath.hasStepV ? (topToolBarPath.stepVUp ? (topToolBarPath.h3 - topToolBarPath.crV) : (topToolBarPath.h3 + topToolBarPath.crV)) : topToolBarPath.h2
                    radiusX: topToolBarPath.crV
                    radiusY: topToolBarPath.crV
                    direction: (!topToolBarPath.hasStepV || topToolBarPath.stepVUp) ? PathArc.Clockwise : PathArc.Counterclockwise
                }

                // Vertical segment at x2
                PathLine {
                    x: topToolBarPath.hasStepV ? topToolBarPath.x2 : topToolBarPath.idleX2
                    y: topToolBarPath.hasStepV ? (topToolBarPath.stepVUp ? (topToolBarPath.h2 + topToolBarPath.crV) : (topToolBarPath.h2 - topToolBarPath.crV)) : topToolBarPath.h2
                }

                // Transition corner 2 at x2 into height h2
                PathArc {
                    x: topToolBarPath.hasStepV ? (topToolBarPath.x2 - topToolBarPath.crV) : topToolBarPath.idleX2
                    y: topToolBarPath.h2
                    radiusX: topToolBarPath.crV
                    radiusY: topToolBarPath.crV
                    direction: (!topToolBarPath.hasStepV || topToolBarPath.stepVUp) ? PathArc.Counterclockwise : PathArc.Clockwise
                }

                // Bottom edge of grid tray to boundary x1
                PathLine {
                    x: topToolBarPath.hasStepG ? (topToolBarPath.x1 + topToolBarPath.crG) : (topToolBarPath.r + topToolBarPath.inset)
                    y: topToolBarPath.h2
                }

                // Outer bottom-left corner of grid tray (when extended downwards)
                PathArc {
                    x: topToolBarPath.hasStepG ? topToolBarPath.x1 : (topToolBarPath.r + topToolBarPath.inset)
                    y: topToolBarPath.hasStepG ? (topToolBarPath.h2 - topToolBarPath.crG) : topToolBarPath.h2
                    radiusX: topToolBarPath.crG
                    radiusY: topToolBarPath.crG
                    direction: PathArc.Clockwise
                }

                // Vertical left edge of grid tray going up
                PathLine {
                    x: topToolBarPath.hasStepG ? topToolBarPath.x1 : (topToolBarPath.r + topToolBarPath.inset)
                    y: topToolBarPath.hasStepG ? (topToolBarPath.h1 + topToolBarPath.crG) : topToolBarPath.h1
                }

                // Inner concave rounded transition into bottom of left section
                PathArc {
                    x: topToolBarPath.hasStepG ? (topToolBarPath.x1 - topToolBarPath.crG) : (topToolBarPath.r + topToolBarPath.inset)
                    y: topToolBarPath.h1
                    radiusX: topToolBarPath.crG
                    radiusY: topToolBarPath.crG
                    direction: PathArc.Counterclockwise
                }

                // Bottom edge of left section
                PathLine { x: topToolBarPath.r + topToolBarPath.inset; y: topToolBarPath.h1 }

                // Bottom-left outer corner
                PathArc {
                    x: topToolBarPath.inset
                    y: topToolBarPath.h1 - topToolBarPath.r
                    radiusX: topToolBarPath.r
                    radiusY: topToolBarPath.r
                    direction: PathArc.Clockwise
                }

                // Left edge up
                PathLine { x: topToolBarPath.inset; y: 0 }
            }
        }

        // Absorb hover, clicks & wheel on the painted dock sections so underlying viewports don't react
        MouseArea {
            x: 0
            y: 0
            width: topToolBar.leftSectionWidth
            height: topToolBar.leftSectionHeight
            hoverEnabled: true
            acceptedButtons: Qt.AllButtons
            onWheel: wheel.accepted = true
        }

        MouseArea {
            x: topToolBar.xGrid
            y: 0
            width: topToolBar.gridSectionWidth
            height: topToolBar.gridSectionHeight
            visible: !topToolBar.viewsOnLeft && topToolBar.hasGridExtension
            hoverEnabled: true
            acceptedButtons: Qt.AllButtons
            onWheel: wheel.accepted = true
        }

        MouseArea {
            x: topToolBar.xViews
            y: 0
            width: topToolBar.viewsSectionWidth
            height: topToolBar.viewsSectionHeight
            visible: viewsArea.hasAnyViews
            hoverEnabled: true
            acceptedButtons: Qt.AllButtons
            onWheel: wheel.accepted = true
        }

        // Quit button: far-left solid red pill in KVision dock; far-right quiet button (red on hover) in Cloud fullwidth
        Button {
            id: quitButton
            padding: 0
            x: topToolBar.viewsOnLeft ? (topToolBar.width - Theme.topBarPaddingX - width) : Theme.topBarPaddingX
            y: topToolBar.topInset + Math.round((Theme.topBarHeight - Theme.topBarButtonSize) * 0.5)
            width: Theme.topBarButtonSize
            height: Theme.topBarButtonSize

            contentItem: Text {
                text: "✕"
                font.bold: !topToolBar.viewsOnLeft
                font.pixelSize: Theme.fontSizeBase + 2
                color: topToolBar.viewsOnLeft
                    ? (quitButton.hovered || quitButton.pressed ? Theme.danger : Theme.textPrimary)
                    : Theme.textOnDanger
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }

            background: Rectangle {
                color: topToolBar.viewsOnLeft
                    ? (quitButton.pressed ? Theme.topBarButtonBgPressed : (quitButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg))
                    : (quitButton.pressed ? Theme.dangerPressed : (quitButton.hovered ? Theme.dangerHover : Theme.dangerBase))
                radius: Theme.topBarButtonRadius
            }

            onClicked: {
                quitConfirmDialog.open();
            }

            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: quitButton.hovered
            ToolTip.text: qsTr("LNG_01127")
        }

        // Window controls row: always [Pin] [Full] [Min] left-to-right (matching cloudit24 & KVision)
        Row {
            id: windowControlsRow
            x: topToolBar.viewsOnLeft ? (quitButton.x - Theme.topBarSpacing - width) : (quitButton.x + quitButton.width + Theme.topBarSpacing)
            y: topToolBar.topInset
            height: Theme.topBarHeight
            spacing: Theme.topBarSpacing

            Button {
                id: pinButton
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                width: Theme.topBarButtonSize
                height: Theme.topBarButtonSize
                anchors.verticalCenter: parent.verticalCenter

                property bool isPinned: !rootWindow.topBarAutoCollapse

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: Theme.topBarButtonIconSize
                        height: Theme.topBarButtonIconSize
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        rotation: pinButton.isPinned ? 0 : -45

                        Behavior on rotation {
                            NumberAnimation { duration: 150; easing.type: Easing.InOutQuad }
                        }

                        source: {
                            var colorStr = Theme.svg(pinButton.isPinned ? Theme.iconPinActive : (pinButton.hovered ? Theme.iconPinHover : Theme.iconPin));
                            if (pinButton.isPinned) {
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + colorStr + "' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><line x1='12' x2='12' y1='17' y2='22'></line><path d='M5 17h14v-1.76a2 2 0 0 0-.44-1.24l-2.78-3.56A2 2 0 0 1 15 9.2V5a2 2 0 0 0-2-2h-2a2 2 0 0 0-2 2v4.2a2 2 0 0 1-.78 1.24L5.44 14a2 2 0 0 0-.44 1.24Z'></path></svg>";
                            } else {
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><line x1='12' x2='12' y1='17' y2='22'></line><path d='M5 17h14v-1.76a2 2 0 0 0-.44-1.24l-2.78-3.56A2 2 0 0 1 15 9.2V5a2 2 0 0 0-2-2h-2a2 2 0 0 0-2 2v4.2a2 2 0 0 1-.78 1.24L5.44 14a2 2 0 0 0-.44 1.24Z'></path></svg>";
                            }
                        }
                    }
                }

                background: Rectangle {
                    color: (topToolBar.viewsOnLeft && pinButton.isPinned)
                        ? Theme.bgSelected
                        : (pinButton.pressed ? Theme.topBarButtonBgPressed : (pinButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg))
                    radius: Theme.topBarButtonRadius
                    border.color: (topToolBar.viewsOnLeft && pinButton.isPinned)
                        ? Theme.accent
                        : (pinButton.hovered ? Theme.borderHover : Theme.topBarButtonBorder)
                    border.width: (topToolBar.viewsOnLeft && pinButton.isPinned) ? 1 : Theme.topBarButtonBorderWidth
                }

                onClicked: {
                    rootWindow.topBarAutoCollapse = !rootWindow.topBarAutoCollapse;
                    if (rootWindow.topBarAutoCollapse) {
                        keepVisibleTimer.restart();
                    }
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: pinButton.hovered
                ToolTip.text: pinButton.isPinned ? qsTr("LNG_00120") : qsTr("LNG_00119")
            }

            Button {
                id: fullScreenBtn
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                width: Theme.topBarButtonSize
                height: Theme.topBarButtonSize
                anchors.verticalCenter: parent.verticalCenter

                property bool isActive: Context.config.fullScreen

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: Theme.topBarButtonIconSize
                        height: Theme.topBarButtonIconSize
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        source: {
                            var colorStr = Theme.svg(fullScreenBtn.hovered ? Theme.iconFullscreenHover : (fullScreenBtn.isActive ? Theme.iconFullscreenActive : Theme.iconFullscreen));
                            if (fullScreenBtn.isActive) {
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><path d='m14 10 7-7m-7 7h6m-6 0V4M10 14 3 21m7-7H4m6 0v6M14 14l7 7m-7-7v6m0-6h6M10 10 3 3m7 7V4m0 6H4'></path></svg>";
                            } else {
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><path d='m21 21-6-6m6 6V15m0 6h-6M3 3l6 6M3 3v6M3 3h6M3 21l6-6M3 21v-6M3 21h6M21 3l-6 6M21 3v6M21 3h-6'></path></svg>";
                            }
                        }
                    }
                }

                background: Rectangle {
                    color: fullScreenBtn.pressed ? Theme.topBarButtonBgPressed : (fullScreenBtn.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                    radius: Theme.topBarButtonRadius
                    border.color: fullScreenBtn.hovered ? Theme.okBright : Theme.topBarButtonBorder
                    border.width: Theme.topBarButtonBorderWidth
                }

                onClicked: {
                    Context.config.fullScreen = !Context.config.fullScreen;
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: fullScreenBtn.hovered
                ToolTip.text: qsTr("LNG_00011")
            }

            Button {
                id: minimizeButton
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                width: Theme.topBarButtonSize
                height: Theme.topBarButtonSize
                anchors.verticalCenter: parent.verticalCenter

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: Theme.topBarButtonIconSize
                        height: Theme.topBarButtonIconSize
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        source: {
                            var colorStr = Theme.svg(minimizeButton.hovered ? Theme.iconMinimizeHover : Theme.iconMinimize);
                            if (topToolBar.viewsOnLeft) {
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><path d='M5 18h14'></path></svg>";
                            }
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><line x1='5' y1='19' x2='19' y2='19'></line><line x1='12' y1='5' x2='12' y2='14'></line><polyline points='7 10 12 15 17 10'></polyline></svg>";
                        }
                    }
                }

                background: Rectangle {
                    color: minimizeButton.pressed ? Theme.topBarButtonBgPressed : (minimizeButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                    radius: Theme.topBarButtonRadius
                    border.color: minimizeButton.hovered ? Theme.infoBright : Theme.topBarButtonBorder
                    border.width: Theme.topBarButtonBorderWidth
                }

                onClicked: {
                    rootWindow.showMinimized();
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: minimizeButton.hovered
                ToolTip.text: qsTr("LNG_00218")
            }
        }

        // Divider between tool icons and window controls in Cloud fullwidth mode
        Rectangle {
            id: cloudWinDivider
            visible: topToolBar.viewsOnLeft
            x: windowControlsRow.x - Theme.topBarSpacing - 1
            y: topToolBar.topInset + Math.round((Theme.topBarHeight - Theme.topBarDividerHeight) * 0.5)
            width: 1
            height: Theme.topBarDividerHeight
            color: Theme.topBarDividerColor
        }

        // Cloud "More" button (•••) opening Action + Grid size popup menu
        Button {
            id: moreButton
            padding: 0
            visible: topToolBar.viewsOnLeft
            x: cloudWinDivider.x - Theme.topBarSpacing - width
            y: topToolBar.topInset + Math.round((Theme.topBarHeight - Theme.topBarButtonSize) * 0.5)
            width: Theme.topBarButtonSize
            height: Theme.topBarButtonSize
            hoverEnabled: true

            contentItem: Item {
                Image {
                    anchors.centerIn: parent
                    width: Theme.topBarButtonIconSize
                    height: Theme.topBarButtonIconSize
                    sourceSize: Qt.size(width * 2, height * 2)
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    mipmap: true
                    source: {
                        var colorStr = Theme.svg(cloudMoreMenu.visible ? Theme.iconActive : (moreButton.hovered ? Theme.iconHover : Theme.iconDefault));
                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + colorStr + "'><circle cx='5' cy='12' r='1.7'/><circle cx='12' cy='12' r='1.7'/><circle cx='19' cy='12' r='1.7'/></svg>";
                    }
                }
            }

            background: Rectangle {
                color: cloudMoreMenu.visible
                    ? Theme.bgSelected
                    : (moreButton.pressed ? Theme.topBarButtonBgPressed : (moreButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg))
                radius: Theme.topBarButtonRadius
                border.color: cloudMoreMenu.visible
                    ? Theme.accent
                    : (moreButton.hovered ? Theme.borderHover : Theme.topBarButtonBorder)
                border.width: cloudMoreMenu.visible ? 1 : Theme.topBarButtonBorderWidth
            }

            onClicked: {
                if (cloudMoreMenu.visible) {
                    cloudMoreMenu.close();
                } else {
                    cloudMoreMenu.open();
                }
            }

            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: moreButton.hovered && !cloudMoreMenu.visible
            ToolTip.text: qsTr("LNG_01122")

            Popup {
                id: cloudMoreMenu
                x: moreButton.width - width
                y: moreButton.height + 6
                width: 256
                padding: 12
                closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

                background: Rectangle {
                    color: Theme.bgPopup
                    border.color: Theme.borderStrong
                    border.width: 1
                    radius: Theme.radiusLg
                }

                contentItem: ColumnLayout {
                    spacing: 4

                    // New window
                    Button {
                        id: menuNewWinBtn
                        Layout.fillWidth: true
                        Layout.preferredHeight: 36
                        leftPadding: 8
                        rightPadding: 8
                        hoverEnabled: true

                        contentItem: RowLayout {
                            spacing: 10
                            Item {
                                Layout.preferredWidth: 18
                                Layout.preferredHeight: 18
                                Image {
                                    anchors.centerIn: parent
                                    width: 18
                                    height: 18
                                    sourceSize: Qt.size(36, 36)
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    mipmap: true
                                    source: {
                                        var c = Theme.svg(Theme.textPrimary);
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='7' width='12' height='10' rx='1.5'/><path d='M9 7V5.5A1.5 1.5 0 0 1 10.5 4h9A1.5 1.5 0 0 1 21 5.5v7A1.5 1.5 0 0 1 19.5 14H15'/></svg>";
                                    }
                                }
                            }
                            Text {
                                text: qsTr("LNG_01123")
                                color: Theme.textPrimary
                                font.pixelSize: Theme.fontSizeMd
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        background: Rectangle {
                            radius: Theme.radiusMd
                            color: menuNewWinBtn.pressed ? Theme.bgPressed : (menuNewWinBtn.hovered ? Theme.bgHover : "transparent")
                        }

                        onClicked: {
                            cloudMoreMenu.close();
                            rootWindow.openAuxiliaryWindow();
                        }
                    }

                    // Layout tools
                    Button {
                        id: menuToolsBtn
                        Layout.fillWidth: true
                        Layout.preferredHeight: 36
                        leftPadding: 8
                        rightPadding: 8
                        hoverEnabled: true

                        contentItem: RowLayout {
                            spacing: 10
                            Item {
                                Layout.preferredWidth: 18
                                Layout.preferredHeight: 18
                                Image {
                                    anchors.centerIn: parent
                                    width: 18
                                    height: 18
                                    sourceSize: Qt.size(36, 36)
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    mipmap: true
                                    source: {
                                        var c = Theme.svg(Theme.textPrimary);
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='3' width='18' height='18' rx='2'/><line x1='12' y1='3' x2='12' y2='21'/><line x1='3' y1='12' x2='21' y2='12'/></svg>";
                                    }
                                }
                            }
                            Text {
                                text: qsTr("LNG_01125")
                                color: Theme.textPrimary
                                font.pixelSize: Theme.fontSizeMd
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        background: Rectangle {
                            radius: Theme.radiusMd
                            color: menuToolsBtn.pressed ? Theme.bgPressed : (menuToolsBtn.hovered ? Theme.bgHover : "transparent")
                        }

                        onClicked: {
                            cloudMoreMenu.close();
                            toolsWindow.visible = !toolsWindow.visible;
                            if (toolsWindow.visible) {
                                toolsWindow.raise();
                                toolsWindow.requestActivate();
                            }
                        }
                    }

                    // Program user manual
                    Button {
                        id: menuManualBtn
                        Layout.fillWidth: true
                        Layout.preferredHeight: 36
                        leftPadding: 8
                        rightPadding: 8
                        hoverEnabled: true

                        contentItem: RowLayout {
                            spacing: 10
                            Item {
                                Layout.preferredWidth: 18
                                Layout.preferredHeight: 18
                                Image {
                                    anchors.centerIn: parent
                                    width: 18
                                    height: 18
                                    sourceSize: Qt.size(36, 36)
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    mipmap: true
                                    source: {
                                        var c = Theme.svg(Theme.textPrimary);
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'><path d='M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z'/><path d='M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z'/></svg>";
                                    }
                                }
                            }
                            Text {
                                text: qsTr("LNG_00013")
                                color: Theme.textPrimary
                                font.pixelSize: Theme.fontSizeMd
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                        }

                        background: Rectangle {
                            radius: Theme.radiusMd
                            color: menuManualBtn.pressed ? Theme.bgPressed : (menuManualBtn.hovered ? Theme.bgHover : "transparent")
                        }

                        onClicked: {
                            cloudMoreMenu.close();
                            instructionsWindow.show();
                            instructionsWindow.raise();
                            instructionsWindow.requestActivate();
                        }
                    }

                    // Grid size section heading (no divider, matching cloudit24)
                    Text {
                        text: qsTr("LNG_01124")
                        color: Theme.textMuted
                        font.pixelSize: Theme.fontSizeMd
                        Layout.topMargin: 8
                        Layout.leftMargin: 4
                        Layout.fillWidth: true
                    }

                    // Lock grid options checkbox
                    CheckBox {
                        id: cloudLockGridCheck
                        text: qsTr("LNG_00588")
                        font.pixelSize: Theme.fontSizeBase
                        checked: generalSettings.lockGridSize
                        Layout.fillWidth: true
                        onToggled: {
                            generalSettings.lockGridSize = checked;
                            Context.writeSetting("", "lockGridSize", checked);
                        }
                    }

                    // 3x3 Grid size matrix
                    GridLayout {
                        columns: 3
                        rowSpacing: 6
                        columnSpacing: 6
                        Layout.fillWidth: true
                        Layout.topMargin: 4

                        Repeater {
                            model: [1, 2, 3, 4, 5, 6, 7, 8, 9]
                            delegate: Button {
                                id: cloudGridBtn
                                property int gridSize: modelData
                                property bool isActive: {
                                    try {
                                        var curr = Utils.currentModel();
                                        return curr && curr.size.width === gridSize && curr.size.height === gridSize;
                                    } catch(e) {
                                        return false;
                                    }
                                }
                                Layout.fillWidth: true
                                Layout.preferredHeight: 36
                                enabled: !generalSettings.lockGridSize
                                opacity: enabled ? 1.0 : 0.50
                                hoverEnabled: true

                                contentItem: Text {
                                    text: cloudGridBtn.gridSize + "x" + cloudGridBtn.gridSize
                                    font.pixelSize: Theme.fontSizeMd
                                    font.weight: cloudGridBtn.isActive ? Font.DemiBold : Font.Normal
                                    color: Theme.textPrimary
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }

                                background: Rectangle {
                                    color: cloudGridBtn.isActive
                                        ? Theme.bgSelected
                                        : (cloudGridBtn.pressed ? Theme.bgPressed : (cloudGridBtn.hovered ? Theme.bgHover : "transparent"))
                                    radius: Theme.radiusMd
                                    border.color: cloudGridBtn.isActive
                                        ? Theme.accent
                                        : (cloudGridBtn.hovered ? Theme.borderHover : Theme.border)
                                    border.width: 1
                                }

                                onClicked: {
                                    try {
                                        var curr = Utils.currentModel();
                                        if (curr) {
                                            curr.size = Qt.size(cloudGridBtn.gridSize, cloudGridBtn.gridSize);
                                        }
                                    } catch(e) {
                                        console.log("[Grid Selector Error] Failed to change grid size:", e);
                                    }
                                    cloudMoreMenu.close();
                                }
                            }
                        }
                    }
                }
            }
        }

        // Dock tools row: Options (always visible), New Window & Instructions (KVision dock only; in Cloud they live inside cloudMoreMenu)
        Row {
            id: dockToolsRow
            x: topToolBar.viewsOnLeft ? (moreButton.x - Theme.topBarSpacing - width) : (windowControlsRow.x + windowControlsRow.width + Theme.topBarSpacing)
            y: topToolBar.topInset
            height: Theme.topBarHeight
            spacing: Theme.topBarSpacing

            Button {
                id: optionsButton
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                width: Theme.topBarButtonSize
                height: Theme.topBarButtonSize
                anchors.verticalCenter: parent.verticalCenter
                z: (!topToolBar.viewsOnLeft && rootWindow.showUpdateGlow) ? 2 : 0

                contentItem: Item {

                    // Outer green pulsing glow wave when a new version is available (KVision dock only)
                    Rectangle {
                        id: optionsUpdateGlowOuter
                        anchors.centerIn: parent
                        width: 30
                        height: 30
                        radius: 15
                        color: Theme.ok
                        opacity: 0.0
                        visible: !topToolBar.viewsOnLeft && rootWindow.showUpdateGlow

                        SequentialAnimation on scale {
                            running: !topToolBar.viewsOnLeft && rootWindow.showUpdateGlow
                            loops: Animation.Infinite
                            PropertyAnimation { from: 1.0; to: 2.1; duration: 900; easing.type: Easing.OutQuad }
                            PropertyAnimation { from: 2.1; to: 1.0; duration: 900; easing.type: Easing.InQuad }
                        }

                        SequentialAnimation on opacity {
                            running: !topToolBar.viewsOnLeft && rootWindow.showUpdateGlow
                            loops: Animation.Infinite
                            PropertyAnimation { from: 0.75; to: 0.0; duration: 900; easing.type: Easing.OutQuad }
                            PropertyAnimation { from: 0.0; to: 0.75; duration: 900; easing.type: Easing.InQuad }
                        }
                    }

                    // Inner bright emerald halo (KVision dock only)
                    Rectangle {
                        id: optionsUpdateGlowInner
                        anchors.centerIn: parent
                        width: 30
                        height: 30
                        radius: 15
                        color: Theme.okHover
                        opacity: 0.0
                        visible: !topToolBar.viewsOnLeft && rootWindow.showUpdateGlow

                        SequentialAnimation on scale {
                            running: !topToolBar.viewsOnLeft && rootWindow.showUpdateGlow
                            loops: Animation.Infinite
                            PropertyAnimation { from: 1.0; to: 1.45; duration: 700; easing.type: Easing.OutQuad }
                            PropertyAnimation { from: 1.45; to: 1.0; duration: 700; easing.type: Easing.InQuad }
                        }

                        SequentialAnimation on opacity {
                            running: !topToolBar.viewsOnLeft && rootWindow.showUpdateGlow
                            loops: Animation.Infinite
                            PropertyAnimation { from: 0.55; to: 0.12; duration: 700; easing.type: Easing.OutQuad }
                            PropertyAnimation { from: 0.12; to: 0.55; duration: 700; easing.type: Easing.InQuad }
                        }
                    }

                    Image {
                        id: optionsGearIcon
                        anchors.centerIn: parent
                        width: Theme.topBarButtonIconSize
                        height: Theme.topBarButtonIconSize
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        source: {
                            var colorStr = Theme.svg(rootWindow.showUpdateGlow && !topToolBar.viewsOnLeft
                                ? (optionsButton.hovered ? Theme.iconOptionsUpdateHover : Theme.iconOptionsUpdate)
                                : (optionsButton.hovered ? Theme.iconOptionsHover : Theme.iconOptions));
                            if (topToolBar.viewsOnLeft) {
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><path d='M4 7h9M17 7h3M4 17h3M11 17h9'/><circle cx='15' cy='7' r='2'/><circle cx='9' cy='17' r='2'/></svg>";
                            }
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='3'></circle><path d='M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z'></path></svg>";
                        }

                        SequentialAnimation on opacity {
                            id: optionsGearPulseAnim
                            running: !topToolBar.viewsOnLeft && rootWindow.showUpdateGlow
                            loops: Animation.Infinite
                            onRunningChanged: {
                                if (!running) {
                                    optionsGearIcon.opacity = 1.0;
                                }
                            }
                            PropertyAnimation { from: 1.0; to: 0.55; duration: 700; easing.type: Easing.InOutQuad }
                            PropertyAnimation { from: 0.55; to: 1.0; duration: 700; easing.type: Easing.InOutQuad }
                        }
                    }

                    // Subtle 10px green update dot badge in Cloud mode
                    Rectangle {
                        visible: topToolBar.viewsOnLeft && rootWindow.showUpdateGlow
                        anchors.top: parent.top
                        anchors.right: parent.right
                        anchors.margins: 4
                        width: 10
                        height: 10
                        radius: 5
                        color: Theme.ok
                    }
                }

                background: Rectangle {
                    color: (!topToolBar.viewsOnLeft && rootWindow.showUpdateGlow)
                        ? (optionsButton.pressed ? Theme.okTint : (optionsButton.hovered ? Theme.rgba(Theme.ok, 0.30) : Theme.okTint))
                        : ((topToolBar.viewsOnLeft && optionsWindow.visible)
                            ? Theme.bgSelected
                            : (optionsButton.pressed ? Theme.topBarButtonBgPressed : (optionsButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)))
                    radius: Theme.topBarButtonRadius
                    border.color: (!topToolBar.viewsOnLeft && rootWindow.showUpdateGlow)
                        ? (optionsButton.hovered ? Theme.okHover : Theme.ok)
                        : ((topToolBar.viewsOnLeft && optionsWindow.visible)
                            ? Theme.accent
                            : (optionsButton.hovered ? (topToolBar.viewsOnLeft ? Theme.borderHover : Theme.primaryHighlight) : Theme.topBarButtonBorder))
                    border.width: (!topToolBar.viewsOnLeft && rootWindow.showUpdateGlow) ? 1.5 : ((topToolBar.viewsOnLeft && optionsWindow.visible) ? 1 : Theme.topBarButtonBorderWidth)
                }

                onClicked: {
                    optionsWindow.visible = !optionsWindow.visible;
                    if (optionsWindow.visible) {
                        optionsWindow.raise();
                        optionsWindow.requestActivate();
                    }
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: optionsButton.hovered
                ToolTip.text: rootWindow.hasNewVersion
                    ? (qsTr("LNG_00015") + "\n" + qsTr("LNG_00309").arg(rootWindow.newVersionString))
                    : qsTr("LNG_00015")
            }

            Button {
                id: newWindowButton
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                visible: !topToolBar.viewsOnLeft
                width: Theme.topBarButtonSize
                height: Theme.topBarButtonSize
                anchors.verticalCenter: parent.verticalCenter

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: Theme.topBarButtonIconSize
                        height: Theme.topBarButtonIconSize
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        source: {
                            var colorStr = Theme.svg(newWindowButton.hovered ? Theme.iconNewWindowHover : Theme.iconNewWindow);
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><rect x='2' y='3' width='14' height='12' rx='2' ry='2'></rect><path d='M8 21h8'></path><path d='M12 17v4'></path><path d='M22 8v10a2 2 0 0 1-2 2H10'></path></svg>";
                        }
                    }
                }

                background: Rectangle {
                    color: newWindowButton.pressed ? Theme.topBarButtonBgPressed : (newWindowButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                    radius: Theme.topBarButtonRadius
                    border.color: newWindowButton.hovered ? Theme.purpleHover : Theme.topBarButtonBorder
                    border.width: Theme.topBarButtonBorderWidth
                }

                onClicked: {
                    rootWindow.openAuxiliaryWindow();
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: newWindowButton.hovered
                ToolTip.text: qsTr("LNG_00014")
            }

            Button {
                id: instructionsButton
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                visible: !topToolBar.viewsOnLeft
                width: Theme.topBarButtonSize
                height: Theme.topBarButtonSize
                anchors.verticalCenter: parent.verticalCenter

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: Theme.topBarButtonIconSize
                        height: Theme.topBarButtonIconSize
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        source: {
                            var colorStr = Theme.svg(instructionsButton.hovered ? Theme.iconInstructionsHover : Theme.iconInstructions);
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><path d='M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z'></path><path d='M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z'></path></svg>";
                        }
                    }
                }

                background: Rectangle {
                    color: instructionsButton.pressed ? Theme.topBarButtonBgPressed : (instructionsButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                    radius: Theme.topBarButtonRadius
                    border.color: instructionsButton.hovered ? Theme.warnHover : Theme.topBarButtonBorder
                    border.width: Theme.topBarButtonBorderWidth
                }

                onClicked: {
                    instructionsWindow.show();
                    instructionsWindow.raise();
                    instructionsWindow.requestActivate();
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: instructionsButton.hovered
                ToolTip.text: qsTr("LNG_00013")
            }
        }

        // Status tools row: System Stats & NVR Status
        Row {
            id: statusToolsRow
            x: topToolBar.viewsOnLeft ? (dockToolsRow.x - Theme.topBarSpacing - width) : (dockToolsRow.x + dockToolsRow.width + Theme.topBarSpacing)
            y: topToolBar.topInset
            height: Theme.topBarHeight
            spacing: Theme.topBarSpacing

            Button {
                id: systemStatsSwitch
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                checkable: true
                checked: false
                width: Theme.topBarButtonSize
                height: Theme.topBarButtonSize
                anchors.verticalCenter: parent.verticalCenter

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: Theme.topBarButtonIconSize
                        height: Theme.topBarButtonIconSize
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        source: {
                            var colorStr = Theme.svg(systemStatsSwitch.pressed ? Theme.iconHover : (systemStatsSwitch.checked ? Theme.iconStatsActive : (systemStatsSwitch.hovered ? Theme.iconStatsHover : Theme.iconStats)));
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><line x1='18' y1='20' x2='18' y2='10'></line><line x1='12' y1='20' x2='12' y2='4'></line><line x1='6' y1='20' x2='6' y2='14'></line></svg>";
                        }
                    }
                }

                background: Rectangle {
                    color: (topToolBar.viewsOnLeft && systemStatsSwitch.checked)
                        ? Theme.bgSelected
                        : (systemStatsSwitch.pressed ? Theme.topBarButtonBgPressed : (systemStatsSwitch.checked ? (Theme.isDark ? Theme.rgba(Theme.okDark, 0.45) : Theme.okTint) : (systemStatsSwitch.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)))
                    radius: Theme.topBarButtonRadius
                    border.color: systemStatsSwitch.checked ? (topToolBar.viewsOnLeft ? Theme.accent : Theme.okBright) : (systemStatsSwitch.hovered ? Theme.borderHover : Theme.topBarButtonBorder)
                    border.width: (topToolBar.viewsOnLeft && systemStatsSwitch.checked) ? 1 : Theme.topBarButtonBorderWidth
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: systemStatsSwitch.hovered
                ToolTip.text: systemStatsSwitch.checked ? qsTr("LNG_00216") : qsTr("LNG_00215")
            }

            Button {
                id: nvrStatusButton
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                visible: NvrStatusManager.monitoringEnabled && NvrStatusManager.hasConfiguredRecorders
                width: Theme.topBarButtonSize
                height: Theme.topBarButtonSize
                anchors.verticalCenter: parent.verticalCenter

                contentItem: Item {

                    // Pulsing glow background when there are errors (Outer large wave)
                    Rectangle {
                        id: pulseGlow
                        anchors.centerIn: parent
                        width: 30
                        height: 30
                        radius: 15
                        color: Theme.danger
                        opacity: 0.0
                        visible: NvrStatusManager.hasErrors

                        SequentialAnimation on scale {
                            running: NvrStatusManager.hasErrors
                            loops: Animation.Infinite
                            PropertyAnimation { from: 1.0; to: 2.3; duration: 800; easing.type: Easing.OutQuad }
                            PropertyAnimation { from: 2.3; to: 1.0; duration: 800; easing.type: Easing.InQuad }
                        }

                        SequentialAnimation on opacity {
                            running: NvrStatusManager.hasErrors
                            loops: Animation.Infinite
                            PropertyAnimation { from: 0.85; to: 0.0; duration: 800; easing.type: Easing.OutQuad }
                            PropertyAnimation { from: 0.0; to: 0.85; duration: 800; easing.type: Easing.InQuad }
                        }
                    }

                    // Secondary pulsing glow (Inner fast ripple)
                    Rectangle {
                        id: pulseGlowInner
                        anchors.centerIn: parent
                        width: 30
                        height: 30
                        radius: 15
                        color: Theme.danger
                        opacity: 0.0
                        visible: NvrStatusManager.hasErrors

                        SequentialAnimation on scale {
                            running: NvrStatusManager.hasErrors
                            loops: Animation.Infinite
                            PropertyAnimation { from: 1.0; to: 1.6; duration: 600; easing.type: Easing.OutQuad }
                            PropertyAnimation { from: 1.6; to: 1.0; duration: 600; easing.type: Easing.InQuad }
                        }

                        SequentialAnimation on opacity {
                            running: NvrStatusManager.hasErrors
                            loops: Animation.Infinite
                            PropertyAnimation { from: 0.6; to: 0.1; duration: 600; easing.type: Easing.OutQuad }
                            PropertyAnimation { from: 0.1; to: 0.6; duration: 600; easing.type: Easing.InQuad }
                        }
                    }

                    Image {
                        anchors.centerIn: parent
                        width: Theme.topBarButtonIconSize
                        height: Theme.topBarButtonIconSize
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        source: {
                            var colorStr = Theme.svg((topToolBar.viewsOnLeft && !NvrStatusManager.hasErrors) ? Theme.iconNvrView : Theme.iconNvrStatus);
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><rect x='2' y='2' width='20' height='8' rx='2' ry='2'></rect><rect x='2' y='14' width='20' height='8' rx='2' ry='2'></rect><line x1='6' y1='6' x2='6.01' y2='6'></line><line x1='6' y1='18' x2='6.01' y2='18'></line></svg>";
                        }
                    }
                }

                background: Rectangle {
                    color: {
                        if (NvrStatusManager.hasErrors) {
                            return nvrStatusButton.pressed ? Theme.dangerDeep : (nvrStatusButton.hovered ? Theme.danger : Theme.dangerDark);
                        } else if (topToolBar.viewsOnLeft) {
                            return nvrStatusButton.pressed ? Theme.topBarButtonBgPressed : (nvrStatusButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg);
                        } else {
                            return nvrStatusButton.pressed ? Theme.okPressed : (nvrStatusButton.hovered ? Theme.ok : Theme.okDark);
                        }
                    }
                    radius: Theme.topBarButtonRadius
                    border.color: NvrStatusManager.hasErrors ? Theme.danger : (topToolBar.viewsOnLeft ? Theme.topBarButtonBorder : Theme.ok)
                    border.width: NvrStatusManager.hasErrors ? 1 : (topToolBar.viewsOnLeft ? Theme.topBarButtonBorderWidth : 1)
                }

                onClicked: {
                    nvrStatusDialog.open();
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: nvrStatusButton.hovered
                ToolTip.text: NvrStatusManager.hasErrors ? qsTr("LNG_00214") : qsTr("LNG_00213")
            }
        }

        // Divider between labeled primary tools and status tools in Cloud fullwidth mode
        Rectangle {
            id: cloudToolsDivider
            visible: topToolBar.viewsOnLeft
            x: statusToolsRow.x - Theme.topBarSpacing - 1
            y: topToolBar.topInset + Math.round((Theme.topBarHeight - Theme.topBarDividerHeight) * 0.5)
            width: 1
            height: Theme.topBarDividerHeight
            color: Theme.topBarDividerColor
        }

        // Primary labeled tools row (Recordings, Find camera, Download — Download visible in BOTH KVision & Cloud!)
        Row {
            id: cloudLabeledToolsRow
            x: topToolBar.viewsOnLeft ? (cloudToolsDivider.x - Theme.topBarSpacing - width) : (statusToolsRow.x + statusToolsRow.width + Theme.topBarSpacing)
            y: topToolBar.topInset
            height: Theme.topBarHeight
            spacing: Theme.topBarSpacing

            Button {
                id: archiveButton
                padding: 0
                verticalPadding: 0
                leftPadding: topToolBar.showToolLabels ? 12 : 0
                rightPadding: topToolBar.showToolLabels ? 12 : 0
                width: topToolBar.showToolLabels ? (archiveBtnRow.implicitWidth + leftPadding + rightPadding) : Theme.topBarButtonSize
                height: Theme.topBarButtonSize
                anchors.verticalCenter: parent.verticalCenter

                contentItem: Item {
                    Row {
                        id: archiveBtnRow
                        anchors.centerIn: parent
                        spacing: topToolBar.showToolLabels ? 6 : 0
                        Image {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Theme.topBarButtonIconSize
                        height: Theme.topBarButtonIconSize
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        source: {
                            var colorStr = Theme.svg(archiveButton.hovered ? Theme.iconArchiveHover : Theme.iconArchive);
                            if (topToolBar.viewsOnLeft) {
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.1' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='9'/><path d='M12 7v5l3.5 2'/></svg>";
                            }
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><path d='M3 12a9 9 0 1 0 3-6.7L3 8'/><path d='M3 3v5h5'/><polygon points='10,8.5 16,12 10,15.5' fill='" + colorStr + "' stroke='" + colorStr + "' stroke-width='1.2' stroke-linejoin='round'/></svg>";
                        }
                    }
                    Text {
                        visible: topToolBar.showToolLabels
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("LNG_01117")
                        font.pixelSize: Theme.fontSizeMd
                        color: Theme.textPrimary
                    }
                    }
                }

                background: Rectangle {
                    color: archiveButton.pressed ? Theme.topBarButtonBgPressed : (archiveButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                    radius: Theme.topBarButtonRadius
                    border.color: archiveButton.hovered ? Theme.borderHover : Theme.topBarButtonBorder
                    border.width: Theme.topBarButtonBorderWidth
                }

                onClicked: {
                    rootWindow.openPlaybackWindowEmpty();
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: archiveButton.hovered
                ToolTip.text: qsTr("LNG_00217")
            }

            Button {
                id: topBarSearchBtn
                padding: 0
                verticalPadding: 0
                leftPadding: topToolBar.showToolLabels ? 12 : 0
                rightPadding: topToolBar.showToolLabels ? 12 : 0
                width: topToolBar.showToolLabels ? (searchBtnRow.implicitWidth + leftPadding + rightPadding) : Theme.topBarButtonSize
                height: Theme.topBarButtonSize
                anchors.verticalCenter: parent.verticalCenter
                readonly property bool isActive: rootWindow.cameraSearchWindowInstance !== null

                contentItem: Item {
                    Row {
                        id: searchBtnRow
                        anchors.centerIn: parent
                        spacing: topToolBar.showToolLabels ? 6 : 0

                        Image {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Theme.topBarButtonIconSize
                        height: Theme.topBarButtonIconSize
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        source: {
                            var colorStr = Theme.svg(topBarSearchBtn.isActive ? Theme.iconSearchActive : (topBarSearchBtn.hovered ? Theme.iconSearchHover : Theme.iconSearch));
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><circle cx='11' cy='11' r='8'/><line x1='21' y1='21' x2='16.65' y2='16.65'/></svg>";
                        }
                    }
                    Text {
                        visible: topToolBar.showToolLabels
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("LNG_01118")
                        font.pixelSize: Theme.fontSizeMd
                        color: Theme.textPrimary
                    }
                    }
                }

                background: Rectangle {
                    color: (topToolBar.viewsOnLeft && topBarSearchBtn.isActive)
                        ? Theme.bgSelected
                        : (topBarSearchBtn.pressed ? Theme.topBarButtonBgPressed : (topBarSearchBtn.isActive ? Theme.accentTint : (topBarSearchBtn.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)))
                    radius: Theme.topBarButtonRadius
                    border.color: (topBarSearchBtn.isActive || topBarSearchBtn.hovered) ? (topToolBar.viewsOnLeft && topBarSearchBtn.isActive ? Theme.accent : Theme.accentBorder) : Theme.topBarButtonBorder
                    border.width: (topToolBar.viewsOnLeft && topBarSearchBtn.isActive) ? 1 : Theme.topBarButtonBorderWidth
                }

                onClicked: rootWindow.toggleCameraSearchWindow()

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: topBarSearchBtn.hovered
                ToolTip.text: qsTr("LNG_00656") + " (Ctrl+F / Ctrl+S)"
            }

            Button {
                id: topBarDownloadBtn
                padding: 0
                verticalPadding: 0
                leftPadding: topToolBar.showToolLabels ? 12 : 0
                rightPadding: topToolBar.showToolLabels ? 12 : 0
                width: topToolBar.showToolLabels ? (downloadBtnRow.implicitWidth + leftPadding + rightPadding) : Theme.topBarButtonSize
                height: Theme.topBarButtonSize
                anchors.verticalCenter: parent.verticalCenter
                hoverEnabled: true

                contentItem: Item {
                    Row {
                        id: downloadBtnRow
                        anchors.centerIn: parent
                        spacing: topToolBar.showToolLabels ? 6 : 0

                        Image {
                        anchors.verticalCenter: parent.verticalCenter
                        width: Theme.topBarButtonIconSize
                        height: Theme.topBarButtonIconSize
                        sourceSize: Qt.size(width * 2, height * 2)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        source: {
                            var colorStr = Theme.svg(topBarDownloadBtn.hovered ? Theme.iconArchiveHover : Theme.iconArchive);
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.1' stroke-linecap='round' stroke-linejoin='round'><path d='M12 4v11m-5-4.5 5 5 5-5M4 20h16'/></svg>";
                        }
                    }
                    Text {
                        visible: topToolBar.showToolLabels
                        anchors.verticalCenter: parent.verticalCenter
                        text: qsTr("LNG_00021")
                        font.pixelSize: Theme.fontSizeMd
                        color: Theme.textPrimary
                    }
                    }
                }

                background: Rectangle {
                    color: topBarDownloadBtn.pressed ? Theme.topBarButtonBgPressed : (topBarDownloadBtn.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                    radius: Theme.topBarButtonRadius
                    border.color: topBarDownloadBtn.hovered ? (topToolBar.viewsOnLeft ? Theme.borderHover : Theme.accentBorder) : Theme.topBarButtonBorder
                    border.width: Theme.topBarButtonBorderWidth
                }

                onClicked: rootWindow.openDownloadDialog()

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: topBarDownloadBtn.hovered
                ToolTip.text: qsTr("LNG_01121")
            }
        }

        // Grid expand chevron in top row + 4 expanded rows (KVision dock only; hidden in Cloud where it lives inside cloudMoreMenu)
        Item {
            id: gridContainer
            visible: !topToolBar.viewsOnLeft
            x: topToolBar.xGrid
            y: topToolBar.topInset
            width: topToolBar.gridSectionWidth
            height: topToolBar.hasGridExtension ? (topToolBar.contentGridHeight + 14) : Theme.topBarHeight
            z: topToolBar.hasGridExtension ? 2 : 0

            // Extended dropdown tray backing in fullwidth mode
            Rectangle {
                visible: topToolBar.isFullWidthBar && topToolBar.hasGridExtension
                anchors.fill: parent
                color: (!Theme.topBarAllowTransparency || rootWindow.effectiveTopBarOverlapMode === "push")
                    ? Theme.topBarBgColor
                    : Theme.rgba(Theme.topBarBgColor, Math.max(0.0, Math.min(1.0, (100 - rootWindow.liveTopBarBgTransparency) / 100.0)))
                border.color: Theme.topBarHasBottomBorder ? Theme.topBarBorderColor : "transparent"
                border.width: Theme.topBarHasBottomBorder ? 1 : 0
                radius: Theme.radiusMd
                z: -1
            }

            Column {
                id: gridColumn
                anchors.top: parent.top
                anchors.topMargin: Math.round((Theme.topBarHeight - Theme.topBarButtonSize) * 0.5)
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 4

                Button {
                    id: lockGridSwitch
                    property bool expanded: !generalSettings.lockGridSize
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: Theme.topBarButtonSize
                    height: Theme.topBarButtonSize

                    contentItem: Item {
                        Image {
                            anchors.centerIn: parent
                            width: Theme.topBarButtonIconSize
                            height: Theme.topBarButtonIconSize
                            sourceSize: Qt.size(width * 2, height * 2)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                            source: {
                                var colorStr = Theme.svg(lockGridSwitch.expanded ? Theme.iconGridToggleActive : (lockGridSwitch.hovered ? Theme.iconGridToggleHover : Theme.iconGridToggle));
                                if (lockGridSwitch.expanded) {
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='18 15 12 9 6 15'></polyline></svg>";
                                }
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='6 9 12 15 18 9'></polyline></svg>";
                            }
                        }
                    }

                    background: Rectangle {
                        color: lockGridSwitch.expanded ? Theme.primary : (lockGridSwitch.pressed ? Theme.topBarButtonBgPressed : (lockGridSwitch.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg))
                        radius: Theme.topBarButtonRadius
                        border.color: lockGridSwitch.expanded ? Theme.primaryHighlight : (lockGridSwitch.hovered ? Theme.borderHover : Theme.topBarButtonBorder)
                        border.width: Theme.topBarButtonBorderWidth
                    }

                    onClicked: {
                        generalSettings.lockGridSize = !generalSettings.lockGridSize;
                        Context.writeSetting("", "lockGridSize", generalSettings.lockGridSize);
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: lockGridSwitch.hovered
                    ToolTip.text: lockGridSwitch.expanded ? qsTr("LNG_00588") : qsTr("LNG_00589")
                }

                Button {
                    id: moreOptionsButton
                    visible: topToolBar.hasGridExtension
                    width: Theme.topBarButtonSize
                    height: Theme.topBarButtonSize
                    anchors.horizontalCenter: parent.horizontalCenter

                    contentItem: Item {
                        Image {
                            anchors.centerIn: parent
                            width: Theme.topBarButtonIconSize
                            height: Theme.topBarButtonIconSize
                            sourceSize: Qt.size(width * 2, height * 2)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                            source: {
                                var colorStr = Theme.svg(moreOptionsButton.hovered ? Theme.iconMoreToolsHover : Theme.iconMoreTools);
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><line x1='3' y1='12' x2='21' y2='12'></line><line x1='3' y1='6' x2='21' y2='6'></line><line x1='3' y1='18' x2='21' y2='18'></line></svg>";
                            }
                        }
                    }

                    background: Rectangle {
                        color: moreOptionsButton.pressed ? Theme.topBarButtonBgPressed : (moreOptionsButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                        radius: Theme.topBarButtonRadius
                        border.color: moreOptionsButton.hovered ? Theme.primaryHighlight : Theme.topBarButtonBorder
                        border.width: Theme.topBarButtonBorderWidth
                    }

                    onClicked: {
                        toolsWindow.visible = !toolsWindow.visible;
                        if (toolsWindow.visible) {
                            toolsWindow.raise();
                            toolsWindow.requestActivate();
                        }
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: moreOptionsButton.hovered
                    ToolTip.text: qsTr("LNG_00009")
                }

                Grid {
                    id: gridSizeMatrix
                    visible: topToolBar.hasGridExtension
                    anchors.horizontalCenter: parent.horizontalCenter
                    columns: 3
                    rows: 3
                    spacing: topToolBar.gridSpacing

                Repeater {
                    model: [1, 2, 3, 4, 5, 6, 7, 8, 9]
                    delegate: Button {
                        id: gridBtn
                        property int gridSize: modelData
                        text: gridSize + "x" + gridSize
                        width: topToolBar.gridButtonSize
                        height: topToolBar.gridButtonSize

                        // Highlight if this is the current active size!
                        property bool isActive: {
                            try {
                                var curr = Utils.currentModel();
                                return curr && curr.size.width === gridSize && curr.size.height === gridSize;
                            } catch(e) {
                                return false;
                            }
                        }

                        contentItem: Text {
                            text: gridBtn.text
                            font.bold: true
                            font.pixelSize: 10
                            color: gridBtn.isActive ? Theme.textOnPrimary : (gridBtn.hovered ? Theme.badgeViewTextHover : Theme.badgeViewText)
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            color: gridBtn.isActive ? Theme.primary : (gridBtn.pressed ? Theme.topBarButtonBgPressed : (gridBtn.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg))
                            radius: Theme.topBarButtonRadius
                            border.color: gridBtn.isActive ? Theme.primaryHighlight : (gridBtn.hovered ? Theme.borderHover : Theme.topBarButtonBorder)
                            border.width: (gridBtn.isActive || gridBtn.hovered) ? 1 : Theme.topBarButtonBorderWidth
                        }

                        onClicked: {
                            try {
                                var curr = Utils.currentModel();
                                if (curr) {
                                    curr.size = Qt.size(gridSize, gridSize);
                                }
                            } catch(e) {
                                console.log("[Grid Selector Error] Failed to change grid size:", e);
                            }
                        }
                    }
                }
            }
        }
        }

        Rectangle {
            id: viewsDivider
            x: topToolBar.xViews - (topToolBar.hasGridExtension ? 0 : 1)
            y: topToolBar.topInset + Math.round((Theme.topBarHeight - Theme.topBarDividerHeight) * 0.5)
            width: 1
            height: Theme.topBarDividerHeight
            color: Theme.topBarDividerColor
            visible: viewsArea.hasAnyViews && !topToolBar.viewsOnLeft
        }

        Item {
            id: viewsContainer
            x: topToolBar.isFullWidthBar
                ? (topToolBar.viewsOnLeft ? Theme.topBarPaddingX : (topToolBar.xViews + 8))
                : (topToolBar.xViews + (topToolBar.hasExtension ? 10 : 8))
            y: topToolBar.topInset
            width: topToolBar.contentViewsWidth
            height: (topToolBar.isFullWidthBar && Theme.badgeViewStyle === "tab") ? topToolBar.contentViewsHeight : (topToolBar.contentViewsHeight + 14)
            visible: viewsArea.hasAnyViews

            TopBarViewsArea {
                id: viewsArea
                anchors.top: parent.top
                anchors.topMargin: Math.max(0, Math.round((Theme.topBarHeight - Theme.badgeViewHeight) * 0.5))
                anchors.left: parent.left
                sections: rootWindow.topBarSections
                currentLayoutIndex: stackLayout.currentIndex
                maxFlowWidth: topToolBar.maxViewsWidth
                alignRight: !topToolBar.viewsOnLeft
                barVisible: topToolBar.isShown
                onActivateLayout: function(layoutIndex) {
                    if (!rootWindow.isLayoutIndexVisible(layoutIndex)) return;
                    if (stackLayout.currentIndex === layoutIndex) {
                        stackLayout.currentIndex = -1;
                    }
                    stackLayout.currentIndex = layoutIndex;
                }
                onSetGroupCollapsedByDefault: function(groupName, collapsed) {
                    rootWindow.setGroupCollapsedByDefault(groupName, collapsed);
                }
            }
        }
    }

    // Protruding error indicator at the top edge of the window when top bar is hidden
    Rectangle {
        id: topEdgeErrorIndicator
        width: 54
        height: 28
        x: topToolBar.x + statusToolsRow.x + nvrStatusButton.x + nvrStatusButton.width / 2 - width / 2
        anchors.top: parent.top
        color: "transparent"
        z: 100000 // On top of everything

        visible: NvrStatusManager.monitoringEnabled && NvrStatusManager.hasConfiguredRecorders && NvrStatusManager.hasErrors
        opacity: (topToolBar.y < -topToolBar.topInset) ? 1.0 : 0.0
        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }

        Rectangle {
            id: indicatorCircle
            width: 54
            height: 54
            radius: 27
            color: errorEdgeMouseArea.containsMouse ? Theme.danger : Theme.dangerDark
            border.width: 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: -28 // Leaves 26px cleanly visible below the top edge

            // Dual pulsing glows
            Rectangle {
                id: indicatorGlow1
                width: 54
                height: 54
                radius: 27
                color: Theme.danger
                anchors.centerIn: parent
                z: -1

                SequentialAnimation on scale {
                    running: topEdgeErrorIndicator.visible && (topToolBar.y < -topToolBar.topInset)
                    loops: Animation.Infinite
                    PropertyAnimation { from: 1.0; to: 2.3; duration: 800; easing.type: Easing.OutQuad }
                    PropertyAnimation { from: 2.3; to: 1.0; duration: 800; easing.type: Easing.InQuad }
                }

                SequentialAnimation on opacity {
                    running: topEdgeErrorIndicator.visible && (topToolBar.y < -topToolBar.topInset)
                    loops: Animation.Infinite
                    PropertyAnimation { from: 0.85; to: 0.0; duration: 800; easing.type: Easing.OutQuad }
                    PropertyAnimation { from: 0.0; to: 0.85; duration: 800; easing.type: Easing.InQuad }
                }
            }

            Rectangle {
                id: indicatorGlow2
                width: 54
                height: 54
                radius: 27
                color: Theme.danger
                anchors.centerIn: parent
                z: -2

                SequentialAnimation on scale {
                    running: topEdgeErrorIndicator.visible && (topToolBar.y < -topToolBar.topInset)
                    loops: Animation.Infinite
                    PropertyAnimation { from: 1.0; to: 1.6; duration: 600; easing.type: Easing.OutQuad }
                    PropertyAnimation { from: 1.6; to: 1.0; duration: 600; easing.type: Easing.InQuad }
                }

                SequentialAnimation on opacity {
                    running: topEdgeErrorIndicator.visible && (topToolBar.y < -topToolBar.topInset)
                    loops: Animation.Infinite
                    PropertyAnimation { from: 0.6; to: 0.1; duration: 600; easing.type: Easing.OutQuad }
                    PropertyAnimation { from: 0.1; to: 0.6; duration: 600; easing.type: Easing.InQuad }
                }
            }

            Image {
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 4
                width: 19
                height: 19
                sourceSize.width: 38
                sourceSize.height: 38
                fillMode: Image.PreserveAspectFit
                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24'><path d='M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z' fill='" + Theme.svg(Theme.iconHover) + "'/><rect x='11' y='8.5' width='2' height='6' rx='1' fill='" + Theme.svg(Theme.dangerDark) + "'/><circle cx='12' cy='17.2' r='1.2' fill='" + Theme.svg(Theme.dangerDark) + "'/></svg>"
            }

            MouseArea {
                id: errorEdgeMouseArea
                anchors.fill: parent
                enabled: topToolBar.y < -topToolBar.topInset
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    nvrStatusDialog.open();
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: containsMouse
                ToolTip.text: qsTr("LNG_00211")
            }
        }
    }

    // Gentle protruding green update indicator at the top edge under the Options button when top bar is hidden
    Rectangle {
        id: topEdgeUpdateIndicator
        width: 54
        height: 28
        x: topToolBar.x + dockToolsRow.x + optionsButton.x + optionsButton.width / 2 - width / 2
        anchors.top: parent.top
        color: "transparent"
        z: 100000

        visible: rootWindow.showUpdateGlow
        opacity: (topToolBar.y < -topToolBar.topInset) ? 1.0 : 0.0
        Behavior on opacity {
            NumberAnimation { duration: 200 }
        }

        Rectangle {
            id: updateIndicatorCircle
            width: 54
            height: 54
            radius: 27
            color: updateEdgeMouseArea.containsMouse ? Theme.ok : Theme.okDark
            border.width: 0
            anchors.horizontalCenter: parent.horizontalCenter
            y: -28 // Leaves 26px cleanly visible below the top edge

            // Gentle dual green pulsing glows
            Rectangle {
                id: updateIndicatorGlow1
                width: 54
                height: 54
                radius: 27
                color: Theme.ok
                anchors.centerIn: parent
                z: -1

                SequentialAnimation on scale {
                    running: topEdgeUpdateIndicator.visible && (topToolBar.y < -topToolBar.topInset)
                    loops: Animation.Infinite
                    PropertyAnimation { from: 1.0; to: 2.0; duration: 1100; easing.type: Easing.OutQuad }
                    PropertyAnimation { from: 2.0; to: 1.0; duration: 1100; easing.type: Easing.InQuad }
                }

                SequentialAnimation on opacity {
                    running: topEdgeUpdateIndicator.visible && (topToolBar.y < -topToolBar.topInset)
                    loops: Animation.Infinite
                    PropertyAnimation { from: 0.65; to: 0.0; duration: 1100; easing.type: Easing.OutQuad }
                    PropertyAnimation { from: 0.0; to: 0.65; duration: 1100; easing.type: Easing.InQuad }
                }
            }

            Rectangle {
                id: updateIndicatorGlow2
                width: 54
                height: 54
                radius: 27
                color: Theme.okHover
                anchors.centerIn: parent
                z: -2

                SequentialAnimation on scale {
                    running: topEdgeUpdateIndicator.visible && (topToolBar.y < -topToolBar.topInset)
                    loops: Animation.Infinite
                    PropertyAnimation { from: 1.0; to: 1.45; duration: 850; easing.type: Easing.OutQuad }
                    PropertyAnimation { from: 1.45; to: 1.0; duration: 850; easing.type: Easing.InQuad }
                }

                SequentialAnimation on opacity {
                    running: topEdgeUpdateIndicator.visible && (topToolBar.y < -topToolBar.topInset)
                    loops: Animation.Infinite
                    PropertyAnimation { from: 0.5; to: 0.1; duration: 850; easing.type: Easing.OutQuad }
                    PropertyAnimation { from: 0.1; to: 0.5; duration: 850; easing.type: Easing.InQuad }
                }
            }

            Image {
                id: updateEdgeIcon
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 4
                width: 18
                height: 18
                sourceSize.width: 36
                sourceSize.height: 36
                fillMode: Image.PreserveAspectFit
                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconHover) + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><path d='M12 4v12'/><polyline points='7 11 12 16 17 11'/><line x1='5' y1='20' x2='19' y2='20'/></svg>"

                SequentialAnimation on opacity {
                    running: topEdgeUpdateIndicator.visible && (topToolBar.y < -topToolBar.topInset)
                    loops: Animation.Infinite
                    onRunningChanged: {
                        if (!running) {
                            updateEdgeIcon.opacity = 1.0;
                        }
                    }
                    PropertyAnimation { from: 1.0; to: 0.5; duration: 850; easing.type: Easing.InOutQuad }
                    PropertyAnimation { from: 0.5; to: 1.0; duration: 850; easing.type: Easing.InOutQuad }
                }
            }

            MouseArea {
                id: updateEdgeMouseArea
                anchors.fill: parent
                enabled: topToolBar.y < -topToolBar.topInset
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    optionsWindow.visible = true;
                    optionsWindow.raise();
                    optionsWindow.requestActivate();
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: containsMouse
                ToolTip.text: qsTr("LNG_00309").arg(rootWindow.newVersionString)
            }
        }
    }

    Item {
        anchors.fill: parent

        // Canvas backdrop so pushing down a centered dock bar never reveals unstyled space
        Rectangle {
            anchors.fill: parent
            color: (rootWindow.effectiveTopBarOverlapMode === "push") ? Theme.topBarBgColor : Theme.bgCanvas
        }

        // Dark fallback canvas when no visible view is active in main window
        Rectangle {
            anchors.fill: parent
            anchors.topMargin: rootWindow.effectiveTopBarOverlapMode === "push" ? topToolBar.visiblePushHeight : 0
            color: Theme.bgEmptyCanvas
            visible: !Context.isAuxiliary && stackLayout.currentIndex === -1
        }

        // Placeholder when no view is selected in auxiliary window
        Rectangle {
            anchors.fill: parent
            anchors.topMargin: rootWindow.effectiveTopBarOverlapMode === "push" ? topToolBar.visiblePushHeight : 0
            color: Theme.bgEmptyCanvas
            visible: Context.isAuxiliary && stackLayout.currentIndex === -1

            // Accent frame inside empty placeholder
            Rectangle {
                anchors.fill: parent
                anchors.margins: 16
                color: "transparent"
                border.color: Theme.accent
                border.width: 1.5
                radius: Theme.cardRadius
            }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 12

                Image {
                    Layout.preferredWidth: 64
                    Layout.preferredHeight: 64
                    Layout.alignment: Qt.AlignHCenter
                    sourceSize: Qt.size(64, 64)
                    fillMode: Image.PreserveAspectFit
                    source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.accent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='2' y='3' width='20' height='14' rx='2' ry='2'></rect><line x1='8' y1='21' x2='16' y2='21'></line><line x1='12' y1='17' x2='12' y2='21'></line></svg>"
                }

                Text {
                    text: qsTr("LNG_00017")
                    color: Theme.accent
                    font.bold: true
                    font.pixelSize: Theme.fontSizeTitle
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: qsTr("LNG_00016")
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeBase
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        Item {
            id: stackLayout

            visible: false
            property int currentIndex: -1
            readonly property int count: layoutRepeater.count
            anchors.fill: parent
            anchors.topMargin: rootWindow.effectiveTopBarOverlapMode === "push" ? topToolBar.visiblePushHeight : 0

            onCurrentIndexChanged: {
                if (rootWindow.isStartupComplete && !rootWindow.isMovingLayout) {
                    rootWindow.reportCurrentWindowLayout();
                }
                if (!rootWindow.isStartupComplete || rootWindow.isMovingLayout || rootWindow.isSyncing) {
                    return;
                }
                if (Context.isAuxiliary) {
                    if (generalSettings.rememberAuxiliaryLayouts) {
                        rootWindow.saveAuxiliaryLayoutIndex();
                    }
                    rootWindow.triggerGcDeferred();
                    return;
                }
                if (currentIndex >= 0 && rootWindow.isLayoutIndexVisible(currentIndex)) {
                    rootWindow.lastSavedCurrentIndex = currentIndex;
                    windowLayoutSettings.currentIndex = currentIndex;
                    Context.writeSetting("MainLayout", "currentIndex", currentIndex);
                }
                rootWindow.triggerGcDeferred();
            }

            Repeater {
                id: layoutRepeater
                model: layoutsCollectionModel

                ViewportsLayout {
                    anchors.fill: parent
                    model: layoutModel
                    visible: rootWindow.isMovingLayout
                             ? (model === rootWindow.movingActiveLayoutModel)
                             : (index === stackLayout.currentIndex)
                    focus: visible
                }
            }
        }
    }

    // Separate utility Window for options (OptionsPanel contents)
    ThemedWindow {
        id: optionsWindow
        title: qsTr("LNG_00210")
        width: Math.round(rootWindow.width * 0.85)
        height: Math.round(rootWindow.height * 0.85)
        visible: false
        color: Theme.bgWindow
    font.pixelSize: Theme.fontSizeBase

        onVisibleChanged: {
            if (optionsPanelLoader.item) {
                try {
                    if (!visible) {
                        optionsPanelLoader.item.commitPendingTempPath();
                        optionsPanelLoader.item.commitPendingRemoteAcl();
                    }
                    optionsPanelLoader.item.resetPathChangesCheckbox();
                } catch(e) {}
            }
            if (visible) {
                if (optionsPanelLoader.source == "" && !Context.config.kioskMode) {
                    optionsPanelLoader.source = "OptionsPanel.qml";
                } else if (optionsPanelLoader.item) {
                    try {
                        rootWindow.loadRemoteSettings();
                        optionsPanelLoader.item.syncRemoteSettingsForm();
                    } catch(e) {}
                }
                var defaultWidth = Math.round(rootWindow.width * 0.85);
                var defaultHeight = Math.round(rootWindow.height * 0.85);
                if (optionsWindow.width === 320 || optionsWindow.width <= 0) {
                    optionsWindow.width = defaultWidth;
                }
                if (optionsWindow.height === 750 || optionsWindow.height <= 0) {
                    optionsWindow.height = defaultHeight;
                }
                optionsWindow.x = Math.round(rootWindow.x + (rootWindow.width - optionsWindow.width) / 2);
                optionsWindow.y = Math.round(rootWindow.y + (rootWindow.height - optionsWindow.height) / 2);
                optionsKeyScope.forceActiveFocus();
            }
        }

        Settings {
            id: optionsWindowSettings
            fileName: Context.config.fileName
            // Legacy QSettings category kept for backwards compatibility with existing user configs
            category: "SidebarWindow"
            property int x: -1
            property int y: -1
            property int width: -1
            property int height: -1
        }

        Component.onCompleted: {
            var defaultWidth = Math.round(rootWindow.width * 0.85);
            var defaultHeight = Math.round(rootWindow.height * 0.85);
            var defaultX = Math.round(rootWindow.x + (rootWindow.width - defaultWidth) / 2);
            var defaultY = Math.round(rootWindow.y + (rootWindow.height - defaultHeight) / 2);

            optionsWindow.width = (optionsWindowSettings.width > 0 && optionsWindowSettings.width !== 320) ? optionsWindowSettings.width : defaultWidth;
            optionsWindow.height = (optionsWindowSettings.height > 0 && optionsWindowSettings.height !== 750) ? optionsWindowSettings.height : defaultHeight;
            optionsWindow.x = (optionsWindowSettings.x >= 0 && optionsWindowSettings.x !== 100) ? optionsWindowSettings.x : defaultX;
            optionsWindow.y = (optionsWindowSettings.y >= 0 && optionsWindowSettings.y !== 100) ? optionsWindowSettings.y : defaultY;
            optionsWindow.visible = false;

            if (!Context.isAuxiliary) {
                optionsWindow.xChanged.connect(saveGeometry);
                optionsWindow.yChanged.connect(saveGeometry);
                optionsWindow.widthChanged.connect(saveGeometry);
                optionsWindow.heightChanged.connect(saveGeometry);
            }
        }

        function saveGeometry() {
            optionsWindowSettings.x = optionsWindow.x;
            optionsWindowSettings.y = optionsWindow.y;
            optionsWindowSettings.width = optionsWindow.width;
            optionsWindowSettings.height = optionsWindow.height;
        }

        FocusScope {
            id: optionsKeyScope
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: optionsWindow.close()

            Loader {
                id: optionsPanelLoader
                anchors.fill: parent
                focus: true
                onLoaded: optionsKeyScope.forceActiveFocus()
            }
        }
    }

    Connections {
        target: SingleApplication
        function onMessageReceived(message) {
            if (message === "openNewWindow") {
                rootWindow.openAuxiliaryWindow();
            }
        }
    }

    function findNvrLayoutIndex(ip) {
        var needle = String(ip || "").trim();
        if (needle === "") return -1;
        for (var li = 0; li < layoutsCollectionModel.count; ++li) {
            var l = layoutsCollectionModel.get(li);
            if (l && l.isNvr && resolveLayoutNvrIp(l) === needle) {
                return li;
            }
        }
        // Legacy fallback for upgraded configs where isNvr layout has empty nvrIp and empty slots
        var rec = findRecorderByIp(needle);
        var recName = (rec && rec.name) ? String(rec.name).trim() : "";
        for (var lj = 0; lj < layoutsCollectionModel.count; ++lj) {
            var l2 = layoutsCollectionModel.get(lj);
            if (l2 && l2.isNvr && resolveLayoutNvrIp(l2) === "") {
                var lname = String(l2.name || "").trim();
                if (lname === needle || (recName !== "" && lname === recName)) {
                    return lj;
                }
            }
        }
        return -1;
    }

    function upsertRecorderLayout(recorder, options) {
        var opts = options || ({});
        var targetIp = String((recorder && recorder.ip) || "").trim();
        if (!recorder || targetIp === "") return -1;

        var lookupIp = String(opts.oldIp || targetIp).trim();
        var createIfMissing = opts.createIfMissing !== false;
        var overwriteExisting = !!opts.overwriteExisting;
        var defaultVisible = opts.defaultVisible !== undefined ? !!opts.defaultVisible : false;
        var activate = !!opts.activate;
        var forceRefresh = !!opts.forceRefresh;
        var flush = opts.flush !== false;

        var cameras = recorder.cameras || [];
        var enabledCams = [];
        for (var ci = 0; ci < cameras.length; ++ci) {
            if (cameras[ci] && cameras[ci].disabled !== true) {
                enabledCams.push(cameras[ci]);
            }
        }
        var displayName = (recorder.name && String(recorder.name).trim() !== "") ? String(recorder.name).trim() : targetIp;
        var existingIdx = findNvrLayoutIndex(lookupIp);

        function populateNvrLayoutSlots(layout) {
            var numCams = enabledCams.length;
            var gridSize = Math.max(1, Math.ceil(Math.sqrt(numCams)));
            layout.size = Qt.size(gridSize, gridSize);
            layout.name = displayName;
            layout.isNvr = true;
            layout.nvrIp = targetIp;
            if (!layout.groups || layout.groups.length === 0) {
                layout.showUngrouped = true;
            }
            for (var i = 0; i < numCams; ++i) {
                var vp = layout.get(i);
                if (vp) {
                    var newUrl = "hikvision://" + targetIp + "/" + enabledCams[i].channelId;
                    if (forceRefresh && vp.url === newUrl) {
                        vp.url = ""; // force refresh in case only RTSP/HTTP ports changed
                    }
                    vp.url = newUrl;
                    vp.secondaryUrl = newUrl;
                    vp.volume = 0;
                }
            }
            var vpCount = typeof layout.count === "function" ? layout.count() : (layout.count || 0);
            for (var ke = numCams; ke < vpCount; ++ke) {
                var vpExtra = layout.get(ke);
                if (vpExtra) {
                    vpExtra.url = "";
                    vpExtra.secondaryUrl = "";
                }
            }
        }

        if (existingIdx >= 0) {
            var existing = layoutsCollectionModel.get(existingIdx);
            if (!overwriteExisting) {
                if (existing && (!existing.nvrIp || String(existing.nvrIp).trim() === "")) {
                    existing.nvrIp = targetIp;
                    if (flush) {
                        rootWindow.flushSettingsToDisk();
                    }
                }
                if (activate && existing && existing.visible !== false) {
                    stackLayout.currentIndex = existingIdx;
                }
                return existingIdx;
            }
            populateNvrLayoutSlots(existing);
            if (activate && existing && existing.visible !== false) {
                stackLayout.currentIndex = existingIdx;
            }
            if (flush) {
                rootWindow.flushSettingsToDisk();
            }
            return existingIdx;
        }

        if (!createIfMissing || enabledCams.length === 0) return -1;

        var newLayout = layoutsCollectionModel.append();
        var newIndex = layoutsCollectionModel.count - 1;
        newLayout.visible = defaultVisible;
        newLayout.showUngrouped = true;
        populateNvrLayoutSlots(newLayout);
        if (activate && defaultVisible) {
            stackLayout.currentIndex = newIndex;
        }
        if (flush) {
            rootWindow.flushSettingsToDisk();
        }
        return newIndex;
    }

    function showRecorderView(ip) {
        var idx = findNvrLayoutIndex(ip);
        if (idx < 0) return false;
        var m = layoutsCollectionModel.get(idx);
        if (m && m.visible === false) {
            m.visible = true;
        }
        stackLayout.currentIndex = idx;
        if (typeof optionsWindow !== "undefined" && optionsWindow) {
            optionsWindow.close();
        }
        return true;
    }

    function restoreRecorderLayout(ip) {
        var needle = String(ip || "").trim();
        if (needle === "") return -1;
        var recorder = findRecorderByIp(needle);
        if (!recorder) return findNvrLayoutIndex(needle);
        return upsertRecorderLayout(recorder, {
            createIfMissing: true,
            overwriteExisting: false,
            defaultVisible: false,
            activate: false,
            forceRefresh: false,
            flush: true
        });
    }

    function flushSettingsToDisk() {
        if (saveTimer.running) {
            saveTimer.stop();
        }
        var modelsJson = JSON.stringify(layoutsCollectionModel.toJSValue());
        rootWindow.lastSavedModelsJson = modelsJson;
        layoutsCollectionSettings.models = modelsJson;

        Context.writeSetting("", "singleApplication", generalSettings.singleApplication);
        Context.writeSetting("", "allowSwappingViewports", generalSettings.allowSwappingViewports);
        Context.writeSetting("", "enableContextMenu", generalSettings.enableContextMenu);
        Context.writeSetting("", "enableRemoveCamera", generalSettings.enableRemoveCamera);
        Context.writeSetting("", "enableChangeViewportSettings", generalSettings.enableChangeViewportSettings);
        Context.writeSetting("", "enableRenameCamera", generalSettings.enableRenameCamera);
        Context.writeSetting("", "enableStreamSelection", generalSettings.enableStreamSelection);
        Context.writeSetting("", "enableVideoFillMenu", generalSettings.enableVideoFillMenu);
        Context.writeSetting("", "enableMergeViewports", generalSettings.enableMergeViewports);
        Context.writeSetting("", "enableAddCamera", generalSettings.enableAddCamera);
        Context.writeSetting("", "lockGridSize", generalSettings.lockGridSize);
        Context.writeSetting("", "snapshotPath", generalSettings.snapshotPath);
        Context.writeSetting("", "videoPath", generalSettings.videoPath);
        Context.writeSetting("", "downloadTempMode", generalSettings.downloadTempMode);
        Context.writeSetting("", "downloadTempPath", generalSettings.downloadTempPath);
        Context.writeSetting("", "disableAudio", generalSettings.disableAudio);
        Context.writeSetting("", "auxiliaryLimit", generalSettings.auxiliaryLimit);
        Context.writeSetting("", "rememberWindowPlacement", generalSettings.rememberWindowPlacement);
        Context.writeSetting("", "rememberAuxiliaryLayouts", generalSettings.rememberAuxiliaryLayouts);
        Context.writeSetting("", "playbackOffsetSeconds", generalSettings.playbackOffsetSeconds);
        Context.writeSetting("", "playbackTimelineHours", generalSettings.playbackTimelineHours);
        Context.writeSetting("", "pauseLargeGridsOnArchive", generalSettings.pauseLargeGridsOnArchive);
        Context.writeSetting("", "pauseLargeGridsThreshold", generalSettings.pauseLargeGridsThreshold);
        Context.writeSetting("", "enableDiagnosticLogs", generalSettings.enableDiagnosticLogs);
        Context.writeSetting("", "checkForUpdatesEnabled", generalSettings.checkForUpdatesEnabled);
        Context.writeSetting("", "muteUpdateGlow", generalSettings.muteUpdateGlow);
        Context.writeSetting("", "videoFillMode", generalSettings.videoFillMode);
        Context.writeSetting("", "preventSleep", generalSettings.preventSleep);
        Context.writeSetting("", "preventScreenBlanking", generalSettings.preventScreenBlanking);
        Context.writeSetting("", "videoDecodingMode", generalSettings.videoDecodingMode);
        Context.writeSetting("", "maxGpuStreams", generalSettings.maxGpuStreams);
        Context.writeSetting("", "maxGpuSlots", generalSettings.maxGpuSlots);
        Context.writeSetting("", "allowGpuInAuxiliary", generalSettings.allowGpuInAuxiliary);
        Context.writeSetting("", "performanceProfile", generalSettings.performanceProfile);
        Context.writeSetting("", "ecoMaxFps", generalSettings.ecoMaxFps);
        Context.writeSetting("", "pauseRenderWhenMinimized", generalSettings.pauseRenderWhenMinimized);
        Context.writeSetting("", "liveStreamMode", generalSettings.liveStreamMode);
        Context.writeSetting("", "updateChannel", generalSettings.updateChannel);
        Context.writeSetting("", "language", Context.getLanguage());

        Context.writeSetting("Hikvision", "recordersJson", rootWindow.hikvisionRecordersJson);
        rootWindow.lastSavedRecordersJson = rootWindow.hikvisionRecordersJson;
        rootWindow.lastLoadedRecordersJson = rootWindow.hikvisionRecordersJson;
        rootWindow.lastRecordersSaveTime = Date.now();

        Context.writeSetting("ViewportsLayoutsCollection", "models", modelsJson);
        Context.writeSetting("ViewportsLayoutsCollection", "groupOrder", layoutsCollectionSettings.groupOrder);
        Context.writeSetting("ViewportsLayoutsCollection", "groupMeta", layoutsCollectionSettings.groupMeta);
        Context.writeSetting("ViewportsLayoutsCollection", "defaultAVFormatOptions", layoutsCollectionSettings.defaultAVFormatOptions);

        Context.writeSetting("View", "hideCursorWhenFullScreen", viewSettings.hideCursorWhenFullScreen);
        Context.writeSetting("View", "showChannelStatus", viewSettings.showChannelStatus);
        Context.writeSetting("View", "showCameraInfo", viewSettings.showCameraInfo);
        Context.writeSetting("View", "hoverControlIcons", viewSettings.hoverControlIcons);
        Context.writeSetting("View", "showInfoOnHoverOnly", viewSettings.showInfoOnHoverOnly);
        Context.writeSetting("View", "showTopBarByDefault", viewSettings.showTopBarByDefault);
        Context.writeSetting("View", "topBarTriggerHeight", viewSettings.topBarTriggerHeight);
        Context.writeSetting("View", "topBarPersistenceMs", viewSettings.topBarPersistenceMs);
        Context.writeSetting("View", "topBarBgTransparency", viewSettings.topBarBgTransparency);
        Context.writeSetting("View", "actionBarBgTransparency", viewSettings.actionBarBgTransparency);
        Context.writeSetting("View", "disableViewportZoomAnimation", viewSettings.disableViewportZoomAnimation);
        Context.writeSetting("View", "viewportBadgeFontSize", viewSettings.viewportBadgeFontSize);
        Context.writeSetting("View", "showDecodingDetails", viewSettings.showDecodingDetails);
        Context.writeSetting("View", "topBarOverlapMode", viewSettings.topBarOverlapMode);
        Context.writeSetting("View", "theme", Theme.currentThemeId);
        Context.writeSetting("View", "webUiTheme", Theme.webUiThemeId);

        Context.writeSetting("Viewport", "noUnmuteWhenFullScreen", viewportSettings.noUnmuteWhenFullScreen);

        Context.writeSetting("RemoteControl", "enabled", remoteSettings.enabled);
        Context.writeSetting("RemoteControl", "username", remoteSettings.username);
        Context.writeSetting("RemoteControl", "password", remoteSettings.password);
        Context.writeSetting("RemoteControl", "passwordHash", remoteSettings.passwordHash);
        Context.writeSetting("RemoteControl", "port", remoteSettings.port);
        Context.writeSetting("RemoteControl", "useHttps", remoteSettings.useHttps);
        Context.writeSetting("RemoteControl", "certPath", remoteSettings.certPath);
        Context.writeSetting("RemoteControl", "keyPath", remoteSettings.keyPath);
        Context.writeSetting("RemoteControl", "stationName", remoteSettings.stationName);
        Context.writeSetting("RemoteControl", "allowPrivateNetworks", remoteSettings.allowPrivateNetworks);
        Context.writeSetting("RemoteControl", "allowLoopback", remoteSettings.allowLoopback);
        Context.writeSetting("RemoteControl", "allowedIps", remoteSettings.allowedIps);
        Context.writeSetting("RemoteControl", "blockedIps", remoteSettings.blockedIps);
        Context.writeSetting("RemoteControl", "auditLogRetentionDays", remoteSettings.auditLogRetentionDays);

        if (!Context.isAuxiliary) {
            if (rootWindow.isStartupComplete && stackLayout.currentIndex >= 0 && rootWindow.isLayoutIndexVisible(stackLayout.currentIndex)) {
                Context.writeSetting("MainLayout", "currentIndex", stackLayout.currentIndex);
            }
            if (generalSettings.rememberWindowPlacement) {
                WindowPlacement.savePlacement(rootWindow, rootWindow.windowPlacementCategory, Context.config.fullScreen);
            }
        }
    }

    Component.onCompleted: {
        stackLayout.visible = true;
        rootWindow.loadGeneralSettings();

        var restoredState = WindowPlacement.restoreAndShow(
            rootWindow,
            rootWindow.windowPlacementCategory,
            generalSettings.rememberWindowPlacement,
            Context.config.fullScreen
        );
        Context.config.fullScreen = (restoredState === "fullscreen");
        rootWindow.lastNonMinimizedVisibility = (restoredState === "maximized") ? Window.Maximized : Window.Windowed;

        if (!Context.isAuxiliary && generalSettings.rememberWindowPlacement) {
            restoreAuxWindowsTimer.start();
        }

        var snapPath = Context.sanitizePlatformPath(generalSettings.snapshotPath, Context.defaultPicturesPath());
        if (generalSettings.snapshotPath !== snapPath) {
            generalSettings.snapshotPath = snapPath;
        }
        Context.mkpath(snapPath);

        var vidPath = Context.sanitizePlatformPath(generalSettings.videoPath, Context.defaultMoviesPath());
        if (generalSettings.videoPath !== vidPath) {
            generalSettings.videoPath = vidPath;
        }
        Context.mkpath(vidPath);

        if (Context.isFirstRun && !Context.isAuxiliary) {
            firstRunHelpTimer.start();
        }

        if (Context.mockNewVersion) {
            rootWindow.checkForUpdates(false);
        }
    }


    InstructionsWindow {
        id: instructionsWindow
        visible: false
    }

    Timer {
        id: firstRunHelpTimer
        interval: 350
        repeat: false
        onTriggered: {
            instructionsWindow.show();
            instructionsWindow.raise();
            instructionsWindow.requestActivate();
        }
    }

    ConfirmDialog {
        id: quitConfirmDialog
        title: Context.isAuxiliary ? qsTr("LNG_00121") : qsTr("LNG_00007")
        message: Context.isAuxiliary ? qsTr("LNG_00209") : qsTr("LNG_00006")
        confirmButtonText: qsTr("LNG_00005")
        cancelButtonText: qsTr("LNG_00004")
        isDanger: true
        onAccepted: rootWindow.performCleanQuit()
    }

    NvrStatusDialog {
        id: nvrStatusDialog
    }

    ToolsWindow {
        id: toolsWindow
        visible: false
    }

    DownloadDialog {
        id: liveDownloadDialog
        parent: Overlay.overlay
    }

    // Premium semi-transparent draggable panel for system stats
    Rectangle {
        id: statsPanel
        width: 400
        height: 410
        x: 20
        y: 60
        color: Theme.rgba(Theme.osdActionBarBgBase, 0.35) // 35% opacity dark background for better readability
        border.color: Theme.osdOk
        border.width: 1
        radius: 8
        z: 99999
        visible: systemStatsSwitch.checked

        property int minWidth: 250
        property int minHeight: 280

        property var cpuHistory: []
        property var cpuTotalHistory: []
        property var gpuHistory: []
        property var gpuTotalHistory: []
        property var vramTotalHistory: []
        property var vramAppHistory: []
        property var netHistory: []

        function formatVram(mb) {
            if (mb >= 1024.0) {
                return (mb / 1024.0).toFixed(2) + " GB";
            }
            return mb.toFixed(0) + " MB";
        }

        function formatUptime(sec) {
            var s = Math.max(0, Math.floor(Number(sec || 0)));
            var d = Math.floor(s / 86400);
            var h = Math.floor((s % 86400) / 3600);
            var m = Math.floor((s % 3600) / 60);
            var r = s % 60;
            if (d > 0) return d + "d " + h + "h " + m + "m " + r + "s";
            if (h > 0) return h + "h " + m + "m " + r + "s";
            if (m > 0) return m + "m " + r + "s";
            return r + "s";
        }

        function resetData() {
            var arr = [];
            for (var i = 0; i < 360; ++i) arr.push(0);
            statsPanel.cpuHistory = arr.slice();
            statsPanel.cpuTotalHistory = arr.slice();
            statsPanel.gpuHistory = arr.slice();
            statsPanel.gpuTotalHistory = arr.slice();
            statsPanel.vramTotalHistory = arr.slice();
            statsPanel.vramAppHistory = arr.slice();
            statsPanel.netHistory = arr.slice();
            cpuCanvas.requestPaint();
            gpuCanvas.requestPaint();
            vramCanvas.requestPaint();
            netCanvas.requestPaint();
        }

        Component.onCompleted: {
            resetData();
            rootWindow.updateSystemStatsActive();
        }

        onVisibleChanged: {
            rootWindow.updateSystemStatsActive();
            if (!visible) {
                resetData();
                gc(); // Optionally trigger garbage collection to free memory immediately
            }
        }

        Connections {
            target: SystemStats
            function onStatsChanged() {
                var cpu = SystemStats.cpuUsage;
                var cpuTotal = SystemStats.totalCpuUsage;
                var gpu = SystemStats.gpuUsage;
                var gpuTotal = SystemStats.totalGpuUsage;
                var vramTotal = SystemStats.totalVramUsage;
                var vramApp = SystemStats.vramUsage;
                var net = SystemStats.netUsage;

                var newCpu = statsPanel.cpuHistory.slice();
                newCpu.push(cpu);
                if (newCpu.length > 360) newCpu.shift();
                statsPanel.cpuHistory = newCpu;

                var newCpuTotal = statsPanel.cpuTotalHistory.slice();
                newCpuTotal.push(cpuTotal);
                if (newCpuTotal.length > 360) newCpuTotal.shift();
                statsPanel.cpuTotalHistory = newCpuTotal;

                var newGpu = statsPanel.gpuHistory.slice();
                newGpu.push(gpu);
                if (newGpu.length > 360) newGpu.shift();
                statsPanel.gpuHistory = newGpu;

                var newGpuTotal = statsPanel.gpuTotalHistory.slice();
                newGpuTotal.push(gpuTotal);
                if (newGpuTotal.length > 360) newGpuTotal.shift();
                statsPanel.gpuTotalHistory = newGpuTotal;

                var newVramTotal = statsPanel.vramTotalHistory.slice();
                newVramTotal.push(vramTotal);
                if (newVramTotal.length > 360) newVramTotal.shift();
                statsPanel.vramTotalHistory = newVramTotal;

                var newVramApp = statsPanel.vramAppHistory.slice();
                newVramApp.push(vramApp);
                if (newVramApp.length > 360) newVramApp.shift();
                statsPanel.vramAppHistory = newVramApp;

                var newNet = statsPanel.netHistory.slice();
                newNet.push(net);
                if (newNet.length > 360) newNet.shift();
                statsPanel.netHistory = newNet;

                cpuCanvas.requestPaint();
                gpuCanvas.requestPaint();
                vramCanvas.requestPaint();
                netCanvas.requestPaint();
            }
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 8

            RowLayout {
                Layout.fillWidth: true
                
                Text {
                    text: qsTr("LNG_00208")
                    color: Theme.osdOk
                    font.bold: true
                    font.pixelSize: 13
                    Layout.fillWidth: true
                }

                Image {
                    id: dragHandle
                    width: 24
                    height: 24
                    sourceSize.width: 24
                    sourceSize.height: 24
                    fillMode: Image.PreserveAspectFit
                    source: {
                        var colorStr = dragArea.pressed ? Theme.svg(Theme.osdText) : (dragArea.containsMouse ? Theme.svg(Theme.osdAccent) : Theme.svg(Theme.osdOk));
                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><circle cx='9' cy='5' r='1.5'></circle><circle cx='9' cy='12' r='1.5'></circle><circle cx='9' cy='19' r='1.5'></circle><circle cx='15' cy='5' r='1.5'></circle><circle cx='15' cy='12' r='1.5'></circle><circle cx='15' cy='19' r='1.5'></circle></svg>";
                    }

                    MouseArea {
                        id: dragArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.SizeAllCursor

                        property point clickPos: "0,0"
                        onPressed: {
                            clickPos = Qt.point(mouse.x, mouse.y)
                        }
                        onPositionChanged: {
                            if (pressed) {
                                var delta = Qt.point(mouse.x - clickPos.x, mouse.y - clickPos.y)
                                statsPanel.x = Math.max(0, Math.min(rootWindow.width - statsPanel.width, statsPanel.x + delta.x))
                                statsPanel.y = Math.max(50, Math.min(rootWindow.height - statsPanel.height, statsPanel.y + delta.y))
                            }
                        }
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: dragArea.containsMouse
                    ToolTip.text: qsTr("LNG_00207")
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 20

                Text {
                    text: qsTr("LNG_00206") + SystemStats.ramUsage.toFixed(1) + " MB"
                    color: Theme.osdOk
                    font.pixelSize: 11
                    font.bold: true
                }

                Text {
                    text: qsTr("LNG_00205") + SystemStats.vramUsage.toFixed(1) + " MB"
                    color: Theme.osdOk
                    font.pixelSize: 11
                    font.bold: true
                }
            }

            Text {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: qsTr("LNG_01068") + ": " + statsPanel.formatUptime(SystemStats.systemUptimeSeconds)
                color: Theme.osdOk
                font.pixelSize: 11
                font.bold: true
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: qsTr("LNG_00204")
                    color: Theme.osdOk
                    font.pixelSize: 11
                    font.bold: true
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: 7
                    height: 7
                    radius: 3.5
                    color: Theme.osdWarn
                }

                Text {
                    text: qsTr("LNG_00925") + ": " + SystemStats.totalCpuUsage.toFixed(1) + "%"
                    color: Theme.osdWarn
                    font.pixelSize: 10
                    font.bold: true
                }

                Rectangle {
                    width: 7
                    height: 7
                    radius: 3.5
                    color: Theme.osdOk
                    Layout.leftMargin: 6
                }

                Text {
                    text: "KVision: " + SystemStats.cpuUsage.toFixed(1) + "%"
                    color: Theme.osdOk
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            Canvas {
                id: cpuCanvas
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: 28
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);

                    // Draw bright and thin background border
                    ctx.strokeStyle = "rgba(0, 255, 102, 0.7)";
                    ctx.lineWidth = 0.8;
                    ctx.strokeRect(0, 0, width, height);

                    // Draw faint gridlines
                    ctx.beginPath();
                    ctx.strokeStyle = "rgba(0, 255, 102, 0.15)";
                    ctx.lineWidth = 0.8;
                    // Horizontal gridlines
                    var hStep = height / 4;
                    for (var y = hStep; y < height; y += hStep) {
                        ctx.moveTo(0, y);
                        ctx.lineTo(width, y);
                    }
                    // Vertical gridlines every 1 minute (60 seconds / 60 points)
                    var colWidth = width / 6;
                    for (var col = 1; col < 6; ++col) {
                        var xv = col * colWidth;
                        ctx.moveTo(xv, 0);
                        ctx.lineTo(xv, height);
                    }
                    ctx.stroke();

                    function drawCpuSeries(series, strokeColor, gradTop, gradBottom) {
                        if (!series || series.length <= 1) return;
                        var step = width / (360 - 1);
                        var startX = width - (series.length - 1) * step;

                        ctx.beginPath();
                        ctx.moveTo(startX, height);
                        for (var i = 0; i < series.length; i++) {
                            var x = startX + i * step;
                            var yVal = height - (series[i] / 100.0) * height;
                            yVal = Math.max(1, Math.min(height - 1, yVal));
                            ctx.lineTo(x, yVal);
                        }
                        ctx.lineTo(width, height);
                        ctx.closePath();

                        var gradient = ctx.createLinearGradient(0, 0, 0, height);
                        gradient.addColorStop(0, gradTop);
                        gradient.addColorStop(1, gradBottom);
                        ctx.fillStyle = gradient;
                        ctx.fill();

                        ctx.beginPath();
                        ctx.strokeStyle = strokeColor;
                        ctx.lineWidth = 1.8;
                        ctx.moveTo(startX, Math.max(1, Math.min(height - 1, height - (series[0] / 100.0) * height)));
                        for (var j = 1; j < series.length; j++) {
                            var xj = startX + j * step;
                            var yj = height - (series[j] / 100.0) * height;
                            yj = Math.max(1, Math.min(height - 1, yj));
                            ctx.lineTo(xj, yj);
                        }
                        ctx.stroke();
                    }

                    // Global system CPU (orange) behind KVision CPU (green)
                    drawCpuSeries(statsPanel.cpuTotalHistory, Theme.osdWarn, "rgba(255, 159, 28, 0.22)", "rgba(255, 159, 28, 0.02)");
                    drawCpuSeries(statsPanel.cpuHistory, Theme.osdOk, "rgba(0, 255, 102, 0.35)", "rgba(0, 255, 102, 0.03)");
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: qsTr("LNG_00203")
                    color: Theme.osdOk
                    font.pixelSize: 11
                    font.bold: true
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: 7
                    height: 7
                    radius: 3.5
                    color: Theme.osdWarn
                }

                Text {
                    text: qsTr("LNG_00925") + ": " + SystemStats.totalGpuUsage.toFixed(1) + "%"
                    color: Theme.osdWarn
                    font.pixelSize: 10
                    font.bold: true
                }

                Rectangle {
                    width: 7
                    height: 7
                    radius: 3.5
                    color: Theme.osdOk
                    Layout.leftMargin: 6
                }

                Text {
                    text: "KVision: " + SystemStats.gpuUsage.toFixed(1) + "%"
                    color: Theme.osdOk
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            Canvas {
                id: gpuCanvas
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: 28
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);

                    // Draw bright and thin background border
                    ctx.strokeStyle = "rgba(0, 255, 102, 0.7)";
                    ctx.lineWidth = 0.8;
                    ctx.strokeRect(0, 0, width, height);

                    // Draw faint gridlines
                    ctx.beginPath();
                    ctx.strokeStyle = "rgba(0, 255, 102, 0.15)";
                    ctx.lineWidth = 0.8;
                    // Horizontal gridlines
                    var hStep = height / 4;
                    for (var y = hStep; y < height; y += hStep) {
                        ctx.moveTo(0, y);
                        ctx.lineTo(width, y);
                    }
                    // Vertical gridlines every 1 minute (60 seconds / 60 points)
                    var colWidth = width / 6;
                    for (var col = 1; col < 6; ++col) {
                        var xv = col * colWidth;
                        ctx.moveTo(xv, 0);
                        ctx.lineTo(xv, height);
                    }
                    ctx.stroke();

                    function drawGpuSeries(series, strokeColor, gradTop, gradBottom) {
                        if (!series || series.length <= 1) return;
                        var step = width / (360 - 1);
                        var startX = width - (series.length - 1) * step;

                        ctx.beginPath();
                        ctx.moveTo(startX, height);
                        for (var i = 0; i < series.length; i++) {
                            var x = startX + i * step;
                            var yVal = height - (series[i] / 100.0) * height;
                            yVal = Math.max(1, Math.min(height - 1, yVal));
                            ctx.lineTo(x, yVal);
                        }
                        ctx.lineTo(width, height);
                        ctx.closePath();

                        var gradient = ctx.createLinearGradient(0, 0, 0, height);
                        gradient.addColorStop(0, gradTop);
                        gradient.addColorStop(1, gradBottom);
                        ctx.fillStyle = gradient;
                        ctx.fill();

                        ctx.beginPath();
                        ctx.strokeStyle = strokeColor;
                        ctx.lineWidth = 1.8;
                        ctx.moveTo(startX, Math.max(1, Math.min(height - 1, height - (series[0] / 100.0) * height)));
                        for (var j = 1; j < series.length; j++) {
                            var xj = startX + j * step;
                            var yj = height - (series[j] / 100.0) * height;
                            yj = Math.max(1, Math.min(height - 1, yj));
                            ctx.lineTo(xj, yj);
                        }
                        ctx.stroke();
                    }

                    // Global system GPU (orange) behind KVision GPU (green)
                    drawGpuSeries(statsPanel.gpuTotalHistory, Theme.osdWarn, "rgba(255, 159, 28, 0.22)", "rgba(255, 159, 28, 0.02)");
                    drawGpuSeries(statsPanel.gpuHistory, Theme.osdOk, "rgba(0, 255, 102, 0.35)", "rgba(0, 255, 102, 0.03)");
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: qsTr("LNG_00205")
                    color: Theme.osdOk
                    font.pixelSize: 11
                    font.bold: true
                }

                Item { Layout.fillWidth: true }

                Rectangle {
                    width: 7
                    height: 7
                    radius: 3.5
                    color: Theme.osdWarn
                }

                Text {
                    text: qsTr("LNG_00925") + ": " + statsPanel.formatVram(SystemStats.totalVramUsage) +
                          (SystemStats.vramCapacity > 0 ? " / " + statsPanel.formatVram(SystemStats.vramCapacity) : "")
                    color: Theme.osdWarn
                    font.pixelSize: 10
                    font.bold: true
                }

                Rectangle {
                    width: 7
                    height: 7
                    radius: 3.5
                    color: Theme.osdOk
                    Layout.leftMargin: 6
                }

                Text {
                    text: "KVision: " + statsPanel.formatVram(SystemStats.vramUsage)
                    color: Theme.osdOk
                    font.pixelSize: 10
                    font.bold: true
                }
            }

            Canvas {
                id: vramCanvas
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: 32
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);

                    // Draw bright and thin background border
                    ctx.strokeStyle = "rgba(0, 255, 102, 0.7)";
                    ctx.lineWidth = 0.8;
                    ctx.strokeRect(0, 0, width, height);

                    // Draw faint gridlines
                    ctx.beginPath();
                    ctx.strokeStyle = "rgba(0, 255, 102, 0.15)";
                    ctx.lineWidth = 0.8;
                    var hStep = height / 4;
                    for (var y = hStep; y < height; y += hStep) {
                        ctx.moveTo(0, y);
                        ctx.lineTo(width, y);
                    }
                    var colWidth = width / 6;
                    for (var col = 1; col < 6; ++col) {
                        var xv = col * colWidth;
                        ctx.moveTo(xv, 0);
                        ctx.lineTo(xv, height);
                    }
                    ctx.stroke();

                    // Dynamic Y-axis scale across both VRAM series
                    var peak = 0.0;
                    var i;
                    if (statsPanel.vramTotalHistory) {
                        for (i = 0; i < statsPanel.vramTotalHistory.length; i++) {
                            if (statsPanel.vramTotalHistory[i] > peak) peak = statsPanel.vramTotalHistory[i];
                        }
                    }
                    if (statsPanel.vramAppHistory) {
                        for (i = 0; i < statsPanel.vramAppHistory.length; i++) {
                            if (statsPanel.vramAppHistory[i] > peak) peak = statsPanel.vramAppHistory[i];
                        }
                    }
                    var maxVal = Math.max(256.0, peak * 1.15);
                    if (SystemStats.vramCapacity > 0 && maxVal > SystemStats.vramCapacity) {
                        maxVal = SystemStats.vramCapacity;
                    }

                    function drawSeries(series, strokeColor, fillTop, fillBottom) {
                        if (!series || series.length <= 1) return;
                        var step = width / (360 - 1);
                        var startX = width - (series.length - 1) * step;

                        ctx.beginPath();
                        ctx.moveTo(startX, height);
                        for (var k = 0; k < series.length; k++) {
                            var x = startX + k * step;
                            var yVal = height - (series[k] / maxVal) * height;
                            yVal = Math.max(1, Math.min(height - 1, yVal));
                            ctx.lineTo(x, yVal);
                        }
                        ctx.lineTo(width, height);
                        ctx.closePath();

                        var gradient = ctx.createLinearGradient(0, 0, 0, height);
                        gradient.addColorStop(0, fillTop);
                        gradient.addColorStop(1, fillBottom);
                        ctx.fillStyle = gradient;
                        ctx.fill();

                        ctx.beginPath();
                        ctx.strokeStyle = strokeColor;
                        ctx.lineWidth = 1.8;
                        var y0 = Math.max(1, Math.min(height - 1, height - (series[0] / maxVal) * height));
                        ctx.moveTo(startX, y0);
                        for (var m = 1; m < series.length; m++) {
                            var xm = startX + m * step;
                            var ym = Math.max(1, Math.min(height - 1, height - (series[m] / maxVal) * height));
                            ctx.lineTo(xm, ym);
                        }
                        ctx.stroke();
                    }

                    // 1. Total GPU VRAM (orange) drawn first
                    drawSeries(statsPanel.vramTotalHistory, Theme.osdWarn, "rgba(255, 159, 28, 0.22)", "rgba(255, 159, 28, 0.02)");
                    // 2. KVision VRAM (green) drawn on top
                    drawSeries(statsPanel.vramAppHistory, Theme.osdOk, "rgba(0, 255, 102, 0.30)", "rgba(0, 255, 102, 0.03)");

                    // Subtle top-right scale label
                    ctx.fillStyle = "rgba(255, 255, 255, 0.55)";
                    ctx.font = "9px sans-serif";
                    ctx.textAlign = "right";
                    ctx.textBaseline = "top";
                    ctx.fillText(statsPanel.formatVram(maxVal), width - 4, 2);
                }
            }

            Text {
                text: qsTr("LNG_00202") + (SystemStats.netUsage >= 1.0 ? SystemStats.netUsage.toFixed(1) + " Mbps" : (SystemStats.netUsage * 1000.0).toFixed(0) + " kbps")
                color: Theme.osdOk
                font.pixelSize: 11
                font.bold: true
            }

            Canvas {
                id: netCanvas
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.preferredHeight: 28
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);

                    // Draw bright and thin background border
                    ctx.strokeStyle = "rgba(0, 255, 102, 0.7)";
                    ctx.lineWidth = 0.8;
                    ctx.strokeRect(0, 0, width, height);

                    // Draw faint gridlines
                    ctx.beginPath();
                    ctx.strokeStyle = "rgba(0, 255, 102, 0.15)";
                    ctx.lineWidth = 0.8;
                    // Horizontal gridlines
                    var hStep = height / 4;
                    for (var y = hStep; y < height; y += hStep) {
                        ctx.moveTo(0, y);
                        ctx.lineTo(width, y);
                    }
                    // Vertical gridlines every 1 minute
                    var colWidth = width / 6;
                    for (var col = 1; col < 6; ++col) {
                        var xv = col * colWidth;
                        ctx.moveTo(xv, 0);
                        ctx.lineTo(xv, height);
                    }
                    ctx.stroke();

                    // Find max value in history to scale Y-axis
                    var maxVal = 4.0; // minimum scale is 4.0 Mbps
                    if (statsPanel.netHistory) {
                        for (var i = 0; i < statsPanel.netHistory.length; i++) {
                            if (statsPanel.netHistory[i] > maxVal) {
                                maxVal = statsPanel.netHistory[i];
                            }
                        }
                    }

                    // Draw Network line & fill
                    if (statsPanel.netHistory && statsPanel.netHistory.length > 1) {
                        var step = width / (360 - 1);
                        var startX = width - (statsPanel.netHistory.length - 1) * step;

                        // 1. Draw gradient area under the curve
                        ctx.beginPath();
                        ctx.moveTo(startX, height);
                        for (var i = 0; i < statsPanel.netHistory.length; i++) {
                            var x = startX + i * step;
                            var yVal = height - (statsPanel.netHistory[i] / maxVal) * height;
                            yVal = Math.max(1, Math.min(height - 1, yVal));
                            ctx.lineTo(x, yVal);
                        }
                        ctx.lineTo(width, height);
                        ctx.closePath();
                        
                        var gradient = ctx.createLinearGradient(0, 0, 0, height);
                        gradient.addColorStop(0, "rgba(0, 255, 102, 0.35)");
                        gradient.addColorStop(1, "rgba(0, 255, 102, 0.03)");
                        ctx.fillStyle = gradient;
                        ctx.fill();

                        // 2. Stroke graph line on top
                        ctx.beginPath();
                        ctx.strokeStyle = Theme.svgHex(Theme.osdOk);
                        ctx.lineWidth = 1.8; // thicker line for visibility
                        ctx.moveTo(startX, height - (statsPanel.netHistory[0] / maxVal) * height);
                        for (var i = 1; i < statsPanel.netHistory.length; i++) {
                            var x = startX + i * step;
                            var yVal = height - (statsPanel.netHistory[i] / maxVal) * height;
                            yVal = Math.max(1, Math.min(height - 1, yVal));
                            ctx.lineTo(x, yVal);
                        }
                        ctx.stroke();
                    }
                }
            }
        }

        // Resize Handlers (Self-contained self-mapping MouseAreas)
        MouseArea {
            id: resizeLeft
            width: 6
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.topMargin: 6
            anchors.bottomMargin: 6
            cursorShape: Qt.SizeHorCursor
            z: 10
            property real clickX: 0
            property real initX: 0
            property real initW: 0
            onPressed: {
                var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                clickX = p.x
                initX = statsPanel.x
                initW = statsPanel.width
            }
            onPositionChanged: {
                if (pressed) {
                    var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                    var deltaX = p.x - clickX
                    var newWidth = initW - deltaX
                    if (newWidth >= statsPanel.minWidth) {
                        statsPanel.x = initX + deltaX
                        statsPanel.width = newWidth
                    }
                }
            }
        }

        MouseArea {
            id: resizeRight
            width: 6
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            anchors.topMargin: 6
            anchors.bottomMargin: 6
            cursorShape: Qt.SizeHorCursor
            z: 10
            property real clickX: 0
            property real initW: 0
            onPressed: {
                var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                clickX = p.x
                initW = statsPanel.width
            }
            onPositionChanged: {
                if (pressed) {
                    var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                    var deltaX = p.x - clickX
                    var newWidth = initW + deltaX
                    if (newWidth >= statsPanel.minWidth) {
                        statsPanel.width = newWidth
                    }
                }
            }
        }

        MouseArea {
            id: resizeTop
            height: 6
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            cursorShape: Qt.SizeVerCursor
            z: 10
            property real clickY: 0
            property real initY: 0
            property real initH: 0
            onPressed: {
                var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                clickY = p.y
                initY = statsPanel.y
                initH = statsPanel.height
            }
            onPositionChanged: {
                if (pressed) {
                    var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                    var deltaY = p.y - clickY
                    var newHeight = initH - deltaY
                    if (newHeight >= statsPanel.minHeight) {
                        statsPanel.y = initY + deltaY
                        statsPanel.height = newHeight
                    }
                }
            }
        }

        MouseArea {
            id: resizeBottom
            height: 6
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            anchors.leftMargin: 6
            anchors.rightMargin: 6
            cursorShape: Qt.SizeVerCursor
            z: 10
            property real clickY: 0
            property real initH: 0
            onPressed: {
                var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                clickY = p.y
                initH = statsPanel.height
            }
            onPositionChanged: {
                if (pressed) {
                    var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                    var deltaY = p.y - clickY
                    var newHeight = initH + deltaY
                    if (newHeight >= statsPanel.minHeight) {
                        statsPanel.height = newHeight
                    }
                }
            }
        }

        MouseArea {
            id: resizeTopLeft
            width: 8
            height: 8
            anchors.left: parent.left
            anchors.top: parent.top
            cursorShape: Qt.SizeFDiagCursor
            z: 10
            property real clickX: 0
            property real clickY: 0
            property real initX: 0
            property real initY: 0
            property real initW: 0
            property real initH: 0
            onPressed: {
                var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                clickX = p.x
                clickY = p.y
                initX = statsPanel.x
                initY = statsPanel.y
                initW = statsPanel.width
                initH = statsPanel.height
            }
            onPositionChanged: {
                if (pressed) {
                    var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                    var deltaX = p.x - clickX
                    var deltaY = p.y - clickY
                    var newWidth = initW - deltaX
                    var newHeight = initH - deltaY
                    if (newWidth >= statsPanel.minWidth) {
                        statsPanel.x = initX + deltaX
                        statsPanel.width = newWidth
                    }
                    if (newHeight >= statsPanel.minHeight) {
                        statsPanel.y = initY + deltaY
                        statsPanel.height = newHeight
                    }
                }
            }
        }

        MouseArea {
            id: resizeTopRight
            width: 8
            height: 8
            anchors.right: parent.right
            anchors.top: parent.top
            cursorShape: Qt.SizeBDiagCursor
            z: 10
            property real clickX: 0
            property real clickY: 0
            property real initY: 0
            property real initW: 0
            property real initH: 0
            onPressed: {
                var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                clickX = p.x
                clickY = p.y
                initY = statsPanel.y
                initW = statsPanel.width
                initH = statsPanel.height
            }
            onPositionChanged: {
                if (pressed) {
                    var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                    var deltaX = p.x - clickX
                    var deltaY = p.y - clickY
                    var newWidth = initW + deltaX
                    var newHeight = initH - deltaY
                    if (newWidth >= statsPanel.minWidth) {
                        statsPanel.width = newWidth
                    }
                    if (newHeight >= statsPanel.minHeight) {
                        statsPanel.y = initY + deltaY
                        statsPanel.height = newHeight
                    }
                }
            }
        }

        MouseArea {
            id: resizeBottomLeft
            width: 8
            height: 8
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            cursorShape: Qt.SizeBDiagCursor
            z: 10
            property real clickX: 0
            property real clickY: 0
            property real initX: 0
            property real initW: 0
            property real initH: 0
            onPressed: {
                var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                clickX = p.x
                clickY = p.y
                initX = statsPanel.x
                initW = statsPanel.width
                initH = statsPanel.height
            }
            onPositionChanged: {
                if (pressed) {
                    var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                    var deltaX = p.x - clickX
                    var deltaY = p.y - clickY
                    var newWidth = initW - deltaX
                    var newHeight = initH + deltaY
                    if (newWidth >= statsPanel.minWidth) {
                        statsPanel.x = initX + deltaX
                        statsPanel.width = newWidth
                    }
                    if (newHeight >= statsPanel.minHeight) {
                        statsPanel.height = newHeight
                    }
                }
            }
        }

        MouseArea {
            id: resizeBottomRight
            width: 8
            height: 8
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            cursorShape: Qt.SizeFDiagCursor
            z: 10
            property real clickX: 0
            property real clickY: 0
            property real initW: 0
            property real initH: 0
            onPressed: {
                var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                clickX = p.x
                clickY = p.y
                initW = statsPanel.width
                initH = statsPanel.height
            }
            onPositionChanged: {
                if (pressed) {
                    var p = mapToItem(statsPanel.parent, mouse.x, mouse.y)
                    var deltaX = p.x - clickX
                    var deltaY = p.y - clickY
                    var newWidth = initW + deltaX
                    var newHeight = initH + deltaY
                    if (newWidth >= statsPanel.minWidth) {
                        statsPanel.width = newWidth
                    }
                    if (newHeight >= statsPanel.minHeight) {
                        statsPanel.height = newHeight
                    }
                }
            }
        }
    }

    // Loading overlay for auxiliary window
    Rectangle {
        id: loadingOverlay
        anchors.centerIn: parent
        width: loadingRow.implicitWidth + 40
        height: loadingRow.implicitHeight + 24
        color: Theme.bgPressed
        border.color: Theme.accent
        border.width: 1.5
        radius: 8
        z: 999999
        visible: loadingTimer.running

        RowLayout {
            id: loadingRow
            anchors.centerIn: parent
            spacing: 16

            Image {
                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2.5' stroke-linecap='round'><path d='M12 2a10 10 0 1 0 10 10'></path></svg>"
                Layout.preferredWidth: 24
                Layout.preferredHeight: 24
                fillMode: Image.PreserveAspectFit

                RotationAnimation on rotation {
                    from: 0
                    to: 360
                    duration: 1000
                    loops: Animation.Infinite
                    running: loadingOverlay.visible
                }
            }

            Text {
                text: qsTr("LNG_00201")
                color: Theme.textPrimary
                font.bold: true
                font.pixelSize: 13
            }
        }
    }

    Timer {
        id: loadingTimer
        interval: 2000
        repeat: false
    }

    Loader {
        id: playbackWindowLoader
        active: false
        onLoaded: {
            item.show();
            item.raise();
        }
    }

    function showMonitorIdentify() {
        identifyMonitorOverlay.visible = true;
        identifyMonitorTimer.restart();
    }

    Rectangle {
        id: identifyMonitorOverlay
        anchors.centerIn: parent
        z: 9999
        visible: false
        enabled: false
        width: Math.min(parent.width * 0.72, 560)
        height: 210
        radius: 14
        color: Theme.rgba(Theme.bgWindow, 0.90)
        border.color: Theme.accent
        border.width: 3

        ColumnLayout {
            anchors.centerIn: parent
            spacing: 8
            width: parent.width - 36

            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: Context.isAuxiliary ? ("#" + Context.auxiliaryId) : "MAIN"
                color: Theme.accent
                font.pixelSize: 64
                font.bold: true
            }
            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: Context.isAuxiliary
                    ? (qsTr("LNG_00940").arg(Context.auxiliaryId))
                    : qsTr("LNG_00942")
                color: Theme.textPrimary
                font.pixelSize: 18
                font.bold: true
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                text: (rootWindow.screen ? rootWindow.screen.name : "")
                    + (rootWindow.screen ? ("  •  " + rootWindow.screen.width + "×" + rootWindow.screen.height) : "")
                color: Theme.textMuted
                font.pixelSize: 13
                elide: Text.ElideRight
            }
        }
    }

    Timer {
        id: identifyMonitorTimer
        interval: 3000
        repeat: false
        onTriggered: identifyMonitorOverlay.visible = false
    }

    CursorShape {
        id: cursorShape

        autoHide: rootWindow.activeFocusItem != null && // Disabled when ApplicationWindow is't active
                  Context.config.fullScreen && viewSettings.hideCursorWhenFullScreen
        autoHideTimeout: 3000
        anchors.fill: parent
    }

}
