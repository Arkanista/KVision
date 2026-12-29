import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Hikvision 1.0
import QtGraphicalEffects 1.12
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Utils 1.0
import CCTV_Viewer.Themes 1.0
import Qt.labs.settings 1.0
import Qt.labs.platform 1.1 as Platform


ThemedWindow {
    id: playbackWindow
    width: 950
    height: 650
    title: qsTr("LNG_00186") + cameraName

    property var recorderInfo
    property int channelId: 1
    property string cameraName: ""

    property date currentDate: new Date()
    property real playheadTimeMs: 0
    readonly property real currentPlayheadMs: playheadTimeMs - currentDate.getTime()
    property real zoomHours: (typeof rootWindow !== "undefined" && rootWindow.generalSettings) ? rootWindow.generalSettings.playbackTimelineHours : 2
    property real panOffsetMs: 0
    property bool isPlaying: false
    property bool autoFollowEnabled: true
    property int playbackSpeed: 1
    property bool playbackStoppedForDownload: false

    property bool sidebarVisible: true
    property bool topBarAutoCollapse: (typeof rootWindow !== "undefined" && rootWindow) ? !rootWindow.viewSettings.showTopBarByDefault : false
    property bool pointerInTopBar: false
    property bool hideTimelineOption: false
    readonly property bool isBottomPanelFloating: (fullScreenPlayerIndex !== -1) || (playbackWindow.visibility === Window.FullScreen)

    function triggerTopBarHideDelay() {
        var persistenceMs = (typeof rootWindow !== "undefined" && rootWindow && rootWindow.viewSettings) ? rootWindow.viewSettings.topBarPersistenceMs : 500;
        if (persistenceMs > 0) {
            keepVisibleTimer.start();
        } else {
            keepVisibleTimer.stop();
        }
    }

    EventFilter {
        id: playbackTopBarPointerFilter
        target: playbackWindow
        eventTypes: ["MouseMove", "Leave"]
        onEventFiltered: {
            if (properties.type === "Leave") {
                if (playbackWindow.pointerInTopBar) {
                    playbackWindow.pointerInTopBar = false;
                    if (playbackWindow.topBarAutoCollapse && !hoverArea.containsMouse && !topToolBarMouseArea.containsMouse) {
                        playbackWindow.triggerTopBarHideDelay();
                    }
                }
                return;
            }
            var mx = properties.x;
            var my = properties.y;
            var triggerH = (typeof rootWindow !== "undefined" && rootWindow && rootWindow.viewSettings) ? rootWindow.viewSettings.topBarTriggerHeight : 12;
            var activeTop = (hoverArea.containsMouse || playbackWindow.pointerInTopBar || topToolBarMouseArea.containsMouse || keepVisibleTimer.running) ? -topToolBar.topInset : topToolBar.y;
            var insideTopTrigger = (my >= 0 && my <= triggerH);
            var insideBar = (mx >= topToolBar.x && mx <= topToolBar.x + topToolBar.width && my >= activeTop && my <= activeTop + topToolBar.height);
            var nowInside = insideTopTrigger || insideBar;
            if (nowInside !== playbackWindow.pointerInTopBar) {
                playbackWindow.pointerInTopBar = nowInside;
                if (nowInside) {
                    keepVisibleTimer.stop();
                } else if (playbackWindow.topBarAutoCollapse && !hoverArea.containsMouse && !topToolBarMouseArea.containsMouse) {
                    playbackWindow.triggerTopBarHideDelay();
                }
            }
        }
    }

    Timer {
        id: keepVisibleTimer
        interval: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.viewSettings) ? Math.max(1, rootWindow.viewSettings.topBarPersistenceMs) : 500
        repeat: false
    }
    Timer {
        id: bottomKeepVisibleTimer
        interval: 350
        repeat: false
    }
    readonly property bool isBottomPanelShowed: !playbackWindow.hideTimelineOption || bottomHoverArea.containsMouse || bottomPanelMouseArea.containsMouse || bottomKeepVisibleTimer.running
    property int fullScreenPlayerIndex: -1

    QtObject {
        id: archiveDrag
        property bool active: false
        onActiveChanged: Context.setDragCursorActive(active)
        Component.onDestruction: Context.setDragCursorActive(false)
        property string mode: "" // "sidebar" | "viewport"
        property int sourceIndex: -1
        property var sourceRecorder: null
        property var sourceCamera: null
        property int targetIndex: -1
        property real pointerX: 0
        property real pointerY: 0
        property string label: ""

        function reset() {
            active = false;
            mode = "";
            sourceIndex = -1;
            sourceRecorder = null;
            sourceCamera = null;
            targetIndex = -1;
            label = "";
        }
    }

    onGridLayoutColumnsChanged: {
        fullScreenPlayerIndex = -1;
        archiveDrag.reset();
    }
    onGridLayoutRowsChanged: {
        fullScreenPlayerIndex = -1;
        archiveDrag.reset();
    }
    onFullScreenPlayerIndexChanged: archiveDrag.reset()
    onVisibleChanged: {
        if (!visible) {
            archiveDrag.reset();
        }
    }
    onActiveChanged: {
        if (!active) {
            archiveDrag.reset();
        }
    }

    Shortcut {
        sequence: "Escape"
        enabled: archiveDrag.active
        onActivated: archiveDrag.reset()
    }

    function toggleWindowFullScreen() {
        if (playbackWindow.visibility === Window.FullScreen) {
            playbackWindow.visibility = Window.Windowed;
        } else {
            playbackWindow.visibility = Window.FullScreen;
        }
    }

    function getSnapshotPath() {
        if (typeof rootWindow !== "undefined" && rootWindow.generalSettings) {
            return rootWindow.generalSettings.snapshotPath;
        }
        return "";
    }

    function getVideoPath() {
        if (typeof rootWindow !== "undefined" && rootWindow.generalSettings) {
            return rootWindow.generalSettings.videoPath;
        }
        return "";
    }

    function showSnapshotSaved(path) {
        rootSnapshotSavedDialog.filePath = path;
        rootSnapshotSavedDialog.open();
    }


    Shortcut {
        sequences: ["F11", StandardKey.FullScreen]
        onActivated: toggleWindowFullScreen()
        onActivatedAmbiguously: toggleWindowFullScreen()
    }

    Shortcut {
        sequences: ["F9", "Ctrl+B"]
        onActivated: sidebarVisible = !sidebarVisible
    }

    property var daysWithRecords: {
        if (typeof rootWindow === 'undefined' || !rootWindow || !recorderInfo) return [];
        var key = recorderInfo.ip + "_" + channelId + "_" + currentDate.getFullYear() + "-" + currentDate.getMonth();
        return rootWindow.monthAvailabilitiesCache[key] || [];
    }
    property int fetchedYear: -1
    property int fetchedMonth: -1

    color: Theme.bgWindow

    property var monthNames: [qsTr("LNG_00185"), qsTr("LNG_00184"), qsTr("LNG_00183"), qsTr("LNG_00182"), qsTr("LNG_00181"), qsTr("LNG_00180"), qsTr("LNG_00179"), qsTr("LNG_00178"), qsTr("LNG_00177"), qsTr("LNG_00176"), qsTr("LNG_00175"), qsTr("LNG_00174")]

    property bool isSearchingRecordings: false
    property var monthAvailabilityFetching: ({})
    property var recordTimeSpanFetching: ({})
    property var recorderRetentionFetching: ({})
    property var recorderMotionFetching: ({})
    property var recorderClockOffsetFetching: ({})
    property var pendingInitialSeekSegments: ({})
    property bool isSearchingMonth: Object.keys(monthAvailabilityFetching).length > 0

    function getRecorderClockOffsetMs(ip) {
        if (!ip || typeof rootWindow === "undefined" || !rootWindow || !rootWindow.recorderClockOffsetCache) {
            return 0;
        }
        var val = rootWindow.recorderClockOffsetCache[ip];
        return (val !== undefined && !isNaN(Number(val))) ? Number(val) : 0;
    }

    function ensureRecorderClockOffset(recInfo) {
        if (!recInfo || !recInfo.ip || typeof rootWindow === "undefined" || !rootWindow) {
            return;
        }
        if (rootWindow.recorderClockOffsetCache[recInfo.ip] !== undefined || recorderClockOffsetFetching[recInfo.ip] === true) {
            return;
        }
        var tempClockFetch = Object.assign({}, recorderClockOffsetFetching);
        tempClockFetch[recInfo.ip] = true;
        recorderClockOffsetFetching = tempClockFetch;
        HikvisionISAPI.queryRecorderClockOffset({
            "ip": recInfo.ip,
            "port": recInfo.sdkPort || recInfo.port || 8000,
            "sdkPort": recInfo.sdkPort || recInfo.port || 8000,
            "httpPort": recInfo.httpPort || (recInfo.port == 8000 ? 80 : recInfo.port) || 80,
            "rtspPort": recInfo.rtspPort || 554,
            "remoteRecorder": !!recInfo.remoteRecorder,
            "username": recInfo.username || "",
            "password": recInfo.password || ""
        });
    }

    onIsSearchingRecordingsChanged: {
        timeline.requestPaint()
    }

    // Multi-camera grid and sidebar properties
    property var activePlayersList: []
    onActivePlayersListChanged: {
        timeline.requestPaint();
        prefetchActiveCameras();
    }
    property int selectedPlayerIndex: 0
    readonly property var channelColors: Theme.isDark
        ? [Theme.svgHex(Theme.accent), "#e0aaff", "#70e000", "#ff5c8a"]
        : [Theme.svgHex(Theme.accent), "#7c3aed", "#15803d", "#db2777"]
    property var recordersList: []
    property var pendingInitialSeek: ({})
    property var activeFastSearches: ({})
    
    // User selected layout columns/rows (max 2x2, default 2x2)
    property int gridLayoutColumns: 2
    property int gridLayoutRows: 2
    
    // Cached segments for all active viewports (keyed by recorderIp_channelId_dateKey)
    property var activePlayersFetching: ({})
    property var activeDaySearchStarts: ({})
    property var activePlayersSearchFailed: ({})
    property bool showMotionOverlay: true
    property var activeMotionFetching: ({})
    property var activeMotionSearchStarts: ({})

    onShowMotionOverlayChanged: {
        if (showMotionOverlay) {
            refreshMotionForLoadedCameras();
        }
        timeline.requestPaint();
    }

    Timer {
        id: panSearchDebounceTimer
        interval: 160
        repeat: false
        onTriggered: searchRecordingsForDate(currentDate)
    }
    
    function getDateKey(date) {
        if (!date) return "";
        return date.getFullYear() + "-" + date.getMonth() + "-" + date.getDate();
    }
    
    onSelectedPlayerIndexChanged: {
        updateActiveCameraProperties();
    }
    
    function loadRecordersList() {
        try {
            var jsonStr = rootWindow.hikvisionRecordersJson;
            if (jsonStr) {
                recordersList = JSON.parse(jsonStr);
                fetchAllRecordersRetention();
            }
        } catch (e) {
            console.log("Error parsing recorders in PlaybackWindow:", e);
        }
    }

    Connections {
        target: rootWindow
        function onHikvisionRecordersJsonChanged() {
            loadRecordersList();
        }
    }

    function isCameraInGrid(ip, channelId) {
        for (var i = 0; i < activePlayersList.length; i++) {
            if (activePlayersList[i] && activePlayersList[i].ip === ip && activePlayersList[i].channelId === channelId) {
                return true;
            }
        }
        return false;
    }

    function isRecorderInGrid(ip) {
        for (var i = 0; i < activePlayersList.length; i++) {
            if (activePlayersList[i] && activePlayersList[i].ip === ip) {
                return true;
            }
        }
        return false;
    }

    function cameraMatches(cameraObj, query, recorderObj) {
        if (!cameraObj || cameraObj.disabled === true) return false;
        if (!query) return true;
        if (recorderObj) {
            var recName = (recorderObj.name || "").toLowerCase();
            var recIp = (recorderObj.ip || "").toLowerCase();
            if (recName.indexOf(query) !== -1 || recIp.indexOf(query) !== -1) {
                return true;
            }
        }
        var name = (cameraObj.customName || cameraObj.name || "").toLowerCase();
        var defaultName = ("kamera " + cameraObj.channelId).toLowerCase();
        var chName = "ch " + (cameraObj.channelId < 10 ? "0" + cameraObj.channelId : cameraObj.channelId);
        var chSimple = "ch" + cameraObj.channelId;
        var chNum = "" + cameraObj.channelId;
        return name.indexOf(query) !== -1 ||
               defaultName.indexOf(query) !== -1 ||
               chName.indexOf(query) !== -1 ||
               chSimple.indexOf(query) !== -1 ||
               chNum.indexOf(query) !== -1;
    }

    function hasMatchingCameras(recorderObj, query) {
        if (!recorderObj) return false;
        var cams = recorderObj.cameras || [];
        var hasActive = false;
        for (var a = 0; a < cams.length; a++) {
            if (cams[a] && cams[a].disabled !== true) {
                hasActive = true;
                break;
            }
        }
        if (cams.length > 0 && !hasActive) return false;
        if (!query) return true;
        var recName = (recorderObj.name || "").toLowerCase();
        var recIp = (recorderObj.ip || "").toLowerCase();
        if (recName.indexOf(query) !== -1 || recIp.indexOf(query) !== -1) {
            return true;
        }
        for (var i = 0; i < cams.length; i++) {
            if (cameraMatches(cams[i], query, recorderObj)) {
                return true;
            }
        }
        return false;
    }

    function isAnyCameraSearching() {
        for (var i = 0; i < activePlayersList.length; i++) {
            var cam = activePlayersList[i];
            if (!cam) continue;
            var key = cam.ip + "_" + cam.channelId + "_" + getDateKey(currentDate);
            if (activePlayersFetching[key] === true) {
                return true;
            }
        }
        return false;
    }

    function getSlotColor(slotIndex) {
        if (slotIndex < 0) return Theme.bgSurface;
        return channelColors[slotIndex % channelColors.length];
    }

    function getLoadedCameraEntries() {
        var list = [];
        for (var i = 0; i < activePlayersList.length; i++) {
            var cam = activePlayersList[i];
            if (cam !== null && cam !== undefined) {
                list.push({
                    "slotIndex": i,
                    "cam": cam,
                    "color": getSlotColor(i)
                });
            }
        }
        return list;
    }

    function getLoadedCameras() {
        var list = [];
        for (var i = 0; i < activePlayersList.length; i++) {
            var cam = activePlayersList[i];
            if (cam !== null && cam !== undefined) {
                list.push(cam);
            }
        }
        return list;
    }

    function resizeActivePlayersList(newSize) {
        var list = [];
        // Copy existing elements up to newSize
        for (var i = 0; i < Math.min(activePlayersList.length, newSize); i++) {
            list.push(activePlayersList[i]);
        }
        // Stop any players that are being removed
        if (activePlayersList.length > newSize) {
            for (var j = newSize; j < activePlayersList.length; j++) {
                var item = gridRepeater.itemAt(j);
                if (item && item.playerInstance) {
                    item.playerInstance.stop();
                }
                var removedCam = activePlayersList[j];
                if (removedCam) {
                    var key = removedCam.ip + "_" + removedCam.channelId;
                    var tempFetching = Object.assign({}, activePlayersFetching);
                    delete tempFetching[key];
                    activePlayersFetching = tempFetching;
                }
            }
        }
        // Pad with nulls if expanding
        while (list.length < newSize) {
            list.push(null);
        }
        activePlayersList = list;
        
        // Ensure selectedPlayerIndex is within range
        if (selectedPlayerIndex >= newSize) {
            selectedPlayerIndex = newSize - 1;
        }
        updateActiveCameraProperties();
    }

    function addCameraToGrid(rec, cam) {
        // Check if already in grid
        for (var i = 0; i < activePlayersList.length; i++) {
            if (activePlayersList[i] && activePlayersList[i].ip === rec.ip && activePlayersList[i].channelId === cam.channelId) {
                selectedPlayerIndex = i;
                updateActiveCameraProperties();
                return;
            }
        }
        
        // Ensure selectedPlayerIndex is valid and within bounds
        if (selectedPlayerIndex < 0 || selectedPlayerIndex >= activePlayersList.length) {
            var firstEmpty = -1;
            for (var k = 0; k < activePlayersList.length; k++) {
                if (!activePlayersList[k]) {
                    firstEmpty = k;
                    break;
                }
            }
            if (firstEmpty !== -1) {
                selectedPlayerIndex = firstEmpty;
            } else {
                selectedPlayerIndex = 0;
            }
        }
        
        // Check whether any OTHER slot already has a loaded camera
        var hasOtherLoadedCameras = false;
        for (var m = 0; m < activePlayersList.length; m++) {
            if (m !== selectedPlayerIndex && activePlayersList[m]) {
                hasOtherLoadedCameras = true;
                break;
            }
        }

        // Stop existing player in this slot if any
        var existingItem = gridRepeater.itemAt(selectedPlayerIndex);
        if (existingItem && existingItem.playerInstance) {
            existingItem.playerInstance.lastPlayedKey = "";
            existingItem.playerInstance.stop();
        }
        if (activePlayersList[selectedPlayerIndex]) {
            var oldCam = activePlayersList[selectedPlayerIndex];
            var oldKey = oldCam.ip + "_" + oldCam.channelId;
            var tempFetching = Object.assign({}, activePlayersFetching);
            delete tempFetching[oldKey];
            activePlayersFetching = tempFetching;
        }
        
        var list = [];
        for (var j = 0; j < activePlayersList.length; j++) {
            list.push(activePlayersList[j]);
        }
        
        list[selectedPlayerIndex] = {
            "ip": rec.ip,
            "port": rec.sdkPort || rec.port || 8000,
            "sdkPort": rec.sdkPort || rec.port || 8000,
            "httpPort": rec.httpPort || (rec.port == 8000 ? 80 : rec.port) || 80,
            "rtspPort": rec.rtspPort || 554,
            "remoteRecorder": !!rec.remoteRecorder,
            "username": rec.username,
            "password": rec.password,
            "channelId": cam.channelId,
            "cameraName": cam.customName || cam.name || ("Kamera " + cam.channelId),
            "recorderName": rec.name || rec.ip
        };
        ensureRecorderClockOffset(list[selectedPlayerIndex]);
        
        if (!hasOtherLoadedCameras) {
            var seekKey = rec.ip + "_" + cam.channelId;
            var tempSeek = Object.assign({}, pendingInitialSeek);
            tempSeek[seekKey] = true;
            pendingInitialSeek = tempSeek;
            initialSeekTimeoutTimer.restart();

            startFastSeekSearch({
                "ip": rec.ip,
                "port": rec.sdkPort || rec.port || 8000,
                "sdkPort": rec.sdkPort || rec.port || 8000,
                "httpPort": rec.httpPort || (rec.port == 8000 ? 80 : rec.port) || 80,
                "rtspPort": rec.rtspPort || 554,
                "remoteRecorder": !!rec.remoteRecorder,
                "username": rec.username,
                "password": rec.password,
                "channelId": cam.channelId
            });
        }

        activePlayersList = list;
        updateActiveCameraProperties();
        timeline.requestPaint();
    }

    function findGridSlotAt(winX, winY) {
        if (!playbackWindow.contentItem) {
            return -1;
        }
        if (fullScreenPlayerIndex >= 0) {
            var fsPt = playbackWindow.contentItem.mapToItem(videoContainer, winX, winY);
            if (fsPt.x >= 0 && fsPt.x <= videoContainer.width && fsPt.y >= 0 && fsPt.y <= videoContainer.height) {
                return fullScreenPlayerIndex;
            }
            return -1;
        }
        for (var i = 0; i < gridRepeater.count; ++i) {
            var tile = gridRepeater.itemAt(i);
            if (!tile || !tile.visible) {
                continue;
            }
            var localPt = playbackWindow.contentItem.mapToItem(tile, winX, winY);
            if (localPt.x >= 0 && localPt.x <= tile.width && localPt.y >= 0 && localPt.y <= tile.height) {
                return i;
            }
        }
        return -1;
    }

    function swapArchiveViewports(sourceIndex, targetIndex) {
        if (sourceIndex === targetIndex || sourceIndex < 0 || targetIndex < 0 ||
                sourceIndex >= activePlayersList.length || targetIndex >= activePlayersList.length) {
            return;
        }
        var itemA = gridRepeater.itemAt(sourceIndex);
        if (itemA && itemA.playerInstance) {
            itemA.playerInstance.lastPlayedKey = "";
            itemA.playerInstance.stop();
        }
        var itemB = gridRepeater.itemAt(targetIndex);
        if (itemB && itemB.playerInstance) {
            itemB.playerInstance.lastPlayedKey = "";
            itemB.playerInstance.stop();
        }

        var list = [];
        for (var i = 0; i < activePlayersList.length; i++) {
            list.push(activePlayersList[i]);
        }
        var tmp = list[sourceIndex];
        list[sourceIndex] = list[targetIndex];
        list[targetIndex] = tmp;

        selectedPlayerIndex = targetIndex;
        activePlayersList = list;
        updateActiveCameraProperties();
        timeline.requestPaint();
    }

    function addCameraToSlot(rec, cam, targetIndex) {
        if (!rec || !cam || targetIndex < 0 || targetIndex >= activePlayersList.length) {
            return;
        }
        for (var i = 0; i < activePlayersList.length; i++) {
            if (activePlayersList[i] && activePlayersList[i].ip === rec.ip && activePlayersList[i].channelId === cam.channelId) {
                if (i === targetIndex) {
                    selectedPlayerIndex = targetIndex;
                    updateActiveCameraProperties();
                    return;
                }
                swapArchiveViewports(i, targetIndex);
                return;
            }
        }
        selectedPlayerIndex = targetIndex;
        addCameraToGrid(rec, cam);
    }

    function removeCameraFromGrid(index) {
        if (index < 0 || index >= activePlayersList.length) {
            return;
        }
        
        if (fullScreenPlayerIndex === index) {
            fullScreenPlayerIndex = -1;
        }
        
        var removedCam = activePlayersList[index];
        if (!removedCam) {
            return;
        }
        
        var item = gridRepeater.itemAt(index);
        if (item && item.playerInstance) {
            item.playerInstance.lastPlayedKey = "";
            item.playerInstance.stop();
        }
        
        // Remove from fetching state
        var fetchKey = removedCam.ip + "_" + removedCam.channelId + "_" + getDateKey(currentDate);
        var tempFetching = Object.assign({}, activePlayersFetching);
        delete tempFetching[fetchKey];
        activePlayersFetching = tempFetching;

        var tempStarts = Object.assign({}, activeDaySearchStarts);
        delete tempStarts[fetchKey];
        activeDaySearchStarts = tempStarts;

        var tempSearchFailed = Object.assign({}, activePlayersSearchFailed);
        delete tempSearchFailed[fetchKey];
        activePlayersSearchFailed = tempSearchFailed;
        
        var list = [];
        for (var i = 0; i < activePlayersList.length; i++) {
            if (i === index) {
                list.push(null);
            } else {
                list.push(activePlayersList[i]);
            }
        }
        
        activePlayersList = list;
        updateActiveCameraProperties();
        timeline.requestPaint();
    }

    function updateActiveCameraProperties() {
        if (selectedPlayerIndex >= 0 && selectedPlayerIndex < activePlayersList.length) {
            var data = activePlayersList[selectedPlayerIndex];
            if (data) {
                playbackWindow.recorderInfo = {
                    "ip": data.ip,
                    "port": data.sdkPort || data.port || 8000,
                    "sdkPort": data.sdkPort || data.port || 8000,
                    "httpPort": data.httpPort || (data.port == 8000 ? 80 : data.port) || 80,
                    "rtspPort": data.rtspPort || 554,
                    "remoteRecorder": !!data.remoteRecorder,
                    "username": data.username,
                    "password": data.password,
                    "name": data.recorderName
                };
                playbackWindow.channelId = data.channelId;
                playbackWindow.cameraName = data.cameraName;
                
                var dateKey = getDateKey(currentDate);
                var cacheKey = data.ip + "_" + data.channelId + "_" + dateKey;
                var fetchKey = data.ip + "_" + data.channelId + "_" + dateKey;
                 if (rootWindow.playbackSegmentsCache[cacheKey] !== undefined && activePlayersFetching[fetchKey] !== true) {
                    playbackWindow.isSearchingRecordings = isAnyCameraSearching();
                    timeline.segments = rootWindow.playbackSegmentsCache[cacheKey];
                    timeline.requestPaint();
                    fetchMonthAvailability(currentDate.getFullYear(), currentDate.getMonth());
                    if (rootWindow.playbackSegmentsCache[cacheKey].length > 0) {
                        searchMotionForCamera(data, currentDate);
                    }

                    // Already cached! Run initial seek check if pending
                    checkInitialSeek(data.ip, data.channelId, rootWindow.playbackSegmentsCache[cacheKey]);
                } else {
                    timeline.segments = rootWindow.playbackSegmentsCache[cacheKey] || [];
                    playbackWindow.isSearchingRecordings = isAnyCameraSearching();
                    timeline.requestPaint();
                    
                    if (rootWindow.playbackSegmentsCache[cacheKey] === undefined && activePlayersFetching[fetchKey] !== true) {
                        searchRecordingsForCamera(data, currentDate);
                    } else {
                        // It is fetching or already cached, fetch month availability
                        fetchMonthAvailability(currentDate.getFullYear(), currentDate.getMonth());

                        // If already cached/fetching is done but cache is not undefined
                        if (rootWindow.playbackSegmentsCache[cacheKey] !== undefined) {
                            if (rootWindow.playbackSegmentsCache[cacheKey].length > 0) {
                                searchMotionForCamera(data, currentDate);
                            }
                            checkInitialSeek(data.ip, data.channelId, rootWindow.playbackSegmentsCache[cacheKey]);
                        }
                    }
                }
            } else {
                // Empty slot selected
                playbackWindow.recorderInfo = null;
                playbackWindow.channelId = -1;
                playbackWindow.cameraName = "";
                timeline.segments = [];
                playbackWindow.isSearchingRecordings = isAnyCameraSearching();
                timeline.requestPaint();
            }
        }
    }

    function forEachPlayer(callback) {
        for (var i = 0; i < gridRepeater.count; ++i) {
            var item = gridRepeater.itemAt(i);
            if (item && item.playerInstance) {
                callback(item.playerInstance);
            }
        }
    }

    function getSelectedPlayer() {
        if (selectedPlayerIndex >= 0 && selectedPlayerIndex < gridRepeater.count) {
            var item = gridRepeater.itemAt(selectedPlayerIndex);
            if (item) return item.playerInstance;
        }
        return null;
    }

    function stopAllPlayers() {
        forEachPlayer(function(p) {
            p.lastPlayedKey = "";
            p.stop();
        });
    }

    Connections {
        target: HikvisionISAPI
        function onRecorderClockOffsetReady(recorderIp, offsetMs, success) {
            if (!recorderIp) return;
            if (recorderClockOffsetFetching[recorderIp] === true) {
                var tempClockDone = Object.assign({}, recorderClockOffsetFetching);
                delete tempClockDone[recorderIp];
                recorderClockOffsetFetching = tempClockDone;
            }
            if (typeof rootWindow !== "undefined" && rootWindow) {
                var updatedCache = Object.assign({}, rootWindow.recorderClockOffsetCache);
                if (success || updatedCache[recorderIp] === undefined) {
                    updatedCache[recorderIp] = offsetMs;
                    rootWindow.recorderClockOffsetCache = updatedCache;
                }
            }
            timeline.requestPaint();

            var prefix = recorderIp + "_";
            var pendingKeys = Object.keys(pendingInitialSeekSegments);
            var resolvedKeys = {};
            if (pendingKeys.length > 0) {
                var tempPendingSegs = Object.assign({}, pendingInitialSeekSegments);
                for (var pk = 0; pk < pendingKeys.length; pk++) {
                    var sk = pendingKeys[pk];
                    if (sk.indexOf(prefix) === 0) {
                        var savedSegs = tempPendingSegs[sk];
                        delete tempPendingSegs[sk];
                        pendingInitialSeekSegments = tempPendingSegs;
                        if (pendingInitialSeek[sk] === true) {
                            var chStr = sk.substring(prefix.length);
                            var chNum = parseInt(chStr);
                            resolvedKeys[sk] = true;
                            checkInitialSeek(recorderIp, chNum, savedSegs);
                        }
                    }
                }
            }

            if (offsetMs !== 0) {
                forEachPlayer(function(p) {
                    var pKey = p.recorderIp + "_" + p.channelId;
                    if (p.recorderIp === recorderIp && p.lastPlayedKey !== "" &&
                        pendingInitialSeek[pKey] !== true && !resolvedKeys[pKey]) {
                        if (p.forcePlayAtTime) {
                            p.forcePlayAtTime(new Date(playheadTimeMs));
                        }
                    }
                });
            }
        }
        function onSearchFinished(recorderIp, channelId, startTime, segments) {
            var reqStartMs = new Date(startTime).getTime();
            var fastKey = recorderIp + "_" + channelId;
            if (activeFastSearches[fastKey] !== undefined && Math.abs(reqStartMs - activeFastSearches[fastKey]) < 2000) {
                var tempFast = Object.assign({}, activeFastSearches);
                delete tempFast[fastKey];
                activeFastSearches = tempFast;

                var fastAdjustedSegments = [];
                if (segments) {
                    for (var i = 0; i < segments.length; i++) {
                        var seg = segments[i];
                        var localOffsetMs = new Date(seg.startTime).getTimezoneOffset() * 60000;
                        fastAdjustedSegments.push({
                            "startTime": seg.startTime + localOffsetMs,
                            "endTime": seg.endTime + localOffsetMs
                        });
                    }
                }

                if (fastAdjustedSegments.length > 0) {
                    checkInitialSeek(recorderIp, channelId, fastAdjustedSegments);
                    return; // Return early, let the main search cache day segments
                } else {
                    return; // Return early, fall back to main search
                }
            }

            var targetDate = new Date(reqStartMs + 6 * 3600000);
            var dateKey = getDateKey(targetDate);
            var cacheKey = recorderIp + "_" + channelId + "_" + dateKey;
            var fetchKey = recorderIp + "_" + channelId + "_" + dateKey;

            if (activeDaySearchStarts[fetchKey] === undefined || Math.abs(reqStartMs - activeDaySearchStarts[fetchKey]) >= 2000) {
                return;
            }
            
            var tempFetching = Object.assign({}, activePlayersFetching);
            delete tempFetching[fetchKey];
            activePlayersFetching = tempFetching;

            var tempStarts = Object.assign({}, activeDaySearchStarts);
            delete tempStarts[fetchKey];
            activeDaySearchStarts = tempStarts;

            if (activePlayersSearchFailed[cacheKey] === true) {
                var tempSearchClear = Object.assign({}, activePlayersSearchFailed);
                delete tempSearchClear[cacheKey];
                activePlayersSearchFailed = tempSearchClear;
            }

            // Adjust segments timezone offset to align with local timezone of the client
            var adjustedSegments = [];
            if (segments) {
                for (var i = 0; i < segments.length; i++) {
                    var seg = segments[i];
                    var localOffsetMs = new Date(seg.startTime).getTimezoneOffset() * 60000;
                    adjustedSegments.push({
                        "startTime": seg.startTime + localOffsetMs,
                        "endTime": seg.endTime + localOffsetMs
                    });
                }
            }

            var tempSegments = Object.assign({}, rootWindow.playbackSegmentsCache);
            tempSegments[cacheKey] = adjustedSegments;
            rootWindow.playbackSegmentsCache = tempSegments;

            if (showMotionOverlay && adjustedSegments.length > 0 && rootWindow.playbackMotionCache[cacheKey] === undefined) {
                for (var cIdx = 0; cIdx < activePlayersList.length; cIdx++) {
                    var candidateCam = activePlayersList[cIdx];
                    if (candidateCam && candidateCam.ip === recorderIp && candidateCam.channelId === channelId) {
                        searchMotionForCamera(candidateCam, targetDate);
                        break;
                    }
                }
            }

            timeline.requestPaint();
            if (dateKey === getDateKey(currentDate)) {
                if (playbackWindow.recorderInfo && recorderIp === playbackWindow.recorderInfo.ip && channelId === playbackWindow.channelId) {
                    timeline.segments = adjustedSegments
                }
            }

            playbackWindow.isSearchingRecordings = isAnyCameraSearching();

            // Run initial seek check if pending
            checkInitialSeek(recorderIp, channelId, adjustedSegments);
        }
        function onSearchFailed(recorderIp, channelId, startTime, error) {
            var reqStartMs = new Date(startTime).getTime();
            var fastFailedKey = recorderIp + "_" + channelId;
            if (activeFastSearches[fastFailedKey] !== undefined && Math.abs(reqStartMs - activeFastSearches[fastFailedKey]) < 2000) {
                var tempFastFailed = Object.assign({}, activeFastSearches);
                delete tempFastFailed[fastFailedKey];
                activeFastSearches = tempFastFailed;

                var currentCacheKey = recorderIp + "_" + channelId + "_" + getDateKey(currentDate);
                if (activePlayersFetching[currentCacheKey] !== true) {
                    var tempFastFailState = Object.assign({}, activePlayersSearchFailed);
                    tempFastFailState[currentCacheKey] = true;
                    activePlayersSearchFailed = tempFastFailState;
                }
                checkInitialSeek(recorderIp, channelId, []);
                return;
            }
            var targetDate = new Date(reqStartMs + 6 * 3600000);
            var dateKey = getDateKey(targetDate);
            var cacheKey = recorderIp + "_" + channelId + "_" + dateKey;
            var fetchKey = recorderIp + "_" + channelId + "_" + dateKey;

            if (activeDaySearchStarts[fetchKey] === undefined || Math.abs(reqStartMs - activeDaySearchStarts[fetchKey]) >= 2000) {
                return;
            }
            
            var tempFetching = Object.assign({}, activePlayersFetching);
            delete tempFetching[fetchKey];
            activePlayersFetching = tempFetching;

            var tempStarts = Object.assign({}, activeDaySearchStarts);
            delete tempStarts[fetchKey];
            activeDaySearchStarts = tempStarts;

            var tempFailed = Object.assign({}, activePlayersSearchFailed);
            tempFailed[cacheKey] = true;
            activePlayersSearchFailed = tempFailed;

            timeline.requestPaint();
            if (dateKey === getDateKey(currentDate)) {
                if (playbackWindow.recorderInfo && recorderIp === playbackWindow.recorderInfo.ip && channelId === playbackWindow.channelId) {
                    timeline.segments = []
                }
            }

            playbackWindow.isSearchingRecordings = isAnyCameraSearching();

            // Clear pendingInitialSeek and trigger fallback playback if it was still pending
            checkInitialSeek(recorderIp, channelId, []);
        }
        function onMotionSearchFinished(recorderIp, channelId, startTime, motionSegments, status) {
            var reqStartMs = new Date(startTime).getTime();
            var targetDate = new Date(reqStartMs + 6 * 3600000);
            var dateKey = getDateKey(targetDate);
            var cacheKey = recorderIp + "_" + channelId + "_" + dateKey;
            var chanKey = recorderIp + "_" + channelId;

            var matchesMotionReq = (activeMotionSearchStarts[cacheKey] !== undefined && Math.abs(reqStartMs - activeMotionSearchStarts[cacheKey]) < 2000);
            var matchesDayReq = (activeDaySearchStarts[cacheKey] !== undefined && Math.abs(reqStartMs - activeDaySearchStarts[cacheKey]) < 2000);
            if (!matchesMotionReq && !matchesDayReq) {
                return;
            }

            if (activeMotionFetching[cacheKey] !== undefined) {
                var tempMotFetch = Object.assign({}, activeMotionFetching);
                delete tempMotFetch[cacheKey];
                activeMotionFetching = tempMotFetch;
            }
            if (activeMotionSearchStarts[cacheKey] !== undefined) {
                var tempMotStarts = Object.assign({}, activeMotionSearchStarts);
                delete tempMotStarts[cacheKey];
                activeMotionSearchStarts = tempMotStarts;
            }

            if (status === "disabled" || status === "unsupported" || status === "ok") {
                var tempStatus = Object.assign({}, rootWindow.motionChannelStatusCache);
                tempStatus[chanKey] = status;
                rootWindow.motionChannelStatusCache = tempStatus;
            }

            if (status !== "failed") {
                var adjustedMotion = [];
                if (motionSegments) {
                    for (var i = 0; i < motionSegments.length; i++) {
                        var seg = motionSegments[i];
                        var localOffsetMs = new Date(seg.startTime).getTimezoneOffset() * 60000;
                        adjustedMotion.push({
                            "startTime": seg.startTime + localOffsetMs,
                            "endTime": seg.endTime + localOffsetMs
                        });
                    }
                }
                var tempMotion = Object.assign({}, rootWindow.playbackMotionCache);
                tempMotion[cacheKey] = adjustedMotion;
                rootWindow.playbackMotionCache = tempMotion;
            }

            timeline.requestPaint();
        }
        function onMonthAvailabilityFinished(recorderIp, channelId, year, month, daysWithRecords, success) {
            var key = recorderIp + "_" + channelId + "_" + year + "-" + (month - 1);
            
            var tempFetching = Object.assign({}, monthAvailabilityFetching);
            delete tempFetching[key];
            monthAvailabilityFetching = tempFetching;

            if (success === false) {
                return;
            }

            var tempAvails = Object.assign({}, rootWindow.monthAvailabilitiesCache);
            tempAvails[key] = daysWithRecords;
            rootWindow.monthAvailabilitiesCache = tempAvails;
            
            timeline.requestPaint();

            prefetchActiveCameras();
        }
        function onRecordTimeSpanFinished(recorderIp, channelId, earliestMs, latestMs, success) {
            var key = recorderIp + "_" + channelId;
            var tempFetching = Object.assign({}, recordTimeSpanFetching);
            delete tempFetching[key];
            recordTimeSpanFetching = tempFetching;

            if (!success) {
                return;
            }

            var tempSpans = Object.assign({}, rootWindow.recordTimeSpanCache);
            tempSpans[key] = { "earliestMs": earliestMs, "latestMs": latestMs };
            rootWindow.recordTimeSpanCache = tempSpans;
        }
        function onRecorderRetentionFinished(recorderIp, earliestMs, latestMs, success) {
            if (recorderRetentionFetching[recorderIp] !== undefined) {
                var tempRetFetch = Object.assign({}, recorderRetentionFetching);
                delete tempRetFetch[recorderIp];
                recorderRetentionFetching = tempRetFetch;
            }
            if (!success || earliestMs <= 0) {
                return;
            }
            var tempRet = Object.assign({}, rootWindow.recorderRetentionCache);
            tempRet[recorderIp] = { "earliestMs": earliestMs, "latestMs": latestMs };
            rootWindow.recorderRetentionCache = tempRet;
        }
        function onRecorderMotionChannelsFinished(recorderIp, channelStates) {
            if (recorderMotionFetching[recorderIp] !== undefined) {
                var tempMotFetch = Object.assign({}, recorderMotionFetching);
                delete tempMotFetch[recorderIp];
                recorderMotionFetching = tempMotFetch;
            }
            var tempScanned = Object.assign({}, rootWindow.recorderMotionScanned);
            tempScanned[recorderIp] = true;
            rootWindow.recorderMotionScanned = tempScanned;

            if (channelStates) {
                var tempStatus = Object.assign({}, rootWindow.motionChannelStatusCache);
                var changed = false;
                for (var chId in channelStates) {
                    var chanKey = recorderIp + "_" + chId;
                    var existing = tempStatus[chanKey];
                    if (existing === undefined || existing === "enabled" || existing === "disabled") {
                        if (existing !== channelStates[chId]) {
                            tempStatus[chanKey] = channelStates[chId];
                            changed = true;
                        }
                    }
                }
                if (changed) {
                    rootWindow.motionChannelStatusCache = tempStatus;
                }
            }
        }
    }

    Component.onCompleted: {
        // Set default playback start time to configured offset before now
        var now = new Date()
        var offsetSeconds = 120
        if (typeof rootWindow !== "undefined" && rootWindow.generalSettings) {
            offsetSeconds = rootWindow.generalSettings.playbackOffsetSeconds
        }
        var targetTime = new Date(now.getTime() - offsetSeconds * 1000)
        var dStart = new Date(targetTime)
        dStart.setHours(0, 0, 0, 0)
        currentDate = dStart
        playheadTimeMs = targetTime.getTime()
        
        var viewDurationMs = zoomHours * 3600000
        panOffsetMs = currentPlayheadMs - viewDurationMs / 2
        
        loadRecordersList();
        
        if (recorderInfo) {
            loadSingleCamera(recorderInfo, playbackWindow.channelId, playbackWindow.cameraName);
        } else {
            // When opened empty, pad the active players list to grid size with nulls
            resizeActivePlayersList(gridLayoutColumns * gridLayoutRows);
            // Auto-start playing so newly added cameras play instantly
            playbackWindow.isPlaying = true
        }
    }

    function loadSingleCamera(recInfo, chId, camName) {
        if (!recInfo) return;
        stopAllPlayers();
        playbackWindow.recorderInfo = recInfo;
        playbackWindow.channelId = chId;
        playbackWindow.cameraName = camName;

        var recName = recInfo.name || recInfo.ip;
        var initialSeekKey = recInfo.ip + "_" + chId;
        var tempSeek = {};
        tempSeek[initialSeekKey] = true;
        pendingInitialSeek = tempSeek;

        var camItem = {
            "ip": recInfo.ip,
            "port": recInfo.sdkPort || recInfo.port || 8000,
            "sdkPort": recInfo.sdkPort || recInfo.port || 8000,
            "httpPort": recInfo.httpPort || (recInfo.port == 8000 ? 80 : recInfo.port) || 80,
            "rtspPort": recInfo.rtspPort || 554,
            "remoteRecorder": !!recInfo.remoteRecorder,
            "username": recInfo.username,
            "password": recInfo.password,
            "channelId": chId,
            "cameraName": camName,
            "recorderName": recName
        };

        selectedPlayerIndex = 0;
        gridLayoutColumns = 1;
        gridLayoutRows = 1;
        activePlayersList = [camItem];
        playbackWindow.isPlaying = true;

        ensureRecorderClockOffset(camItem);
        initialSeekTimeoutTimer.restart();
        startFastSeekSearch(camItem);
        searchRecordingsForDate(currentDate);
    }

    onClosing: {
        panSearchDebounceTimer.stop();
        initialSeekTimeoutTimer.stop();
        archiveDrag.reset();
        stopAllPlayers();
        activePlayersList = [];
        selectedPlayerIndex = -1;
        activePlayersFetching = {};
        activeDaySearchStarts = {};
        activeMotionFetching = {};
        activeMotionSearchStarts = {};
        activeFastSearches = {};
        HikvisionISAPI.cancelAllSearches();
        HikvisionISAPI.clearMotionStatusCache();
        recordTimeSpanFetching = {};
        recorderRetentionFetching = {};
        recorderMotionFetching = {};
        recorderClockOffsetFetching = {};
        pendingInitialSeekSegments = {};
        rootWindow.playbackSegmentsCache = {};
        rootWindow.playbackMotionCache = {};
        rootWindow.motionChannelStatusCache = {};
        rootWindow.monthAvailabilitiesCache = {};
        rootWindow.recordTimeSpanCache = {};
        rootWindow.recorderRetentionCache = {};
        rootWindow.recorderMotionScanned = {};
        // We defer the loader unloading and GC triggering to ensure the close sequence finishes cleanly.
        Qt.callLater(function() {
            if (typeof playbackWindowLoader !== "undefined" && playbackWindowLoader) {
                playbackWindowLoader.active = false;
            }
            if (typeof rootWindow !== "undefined" && rootWindow) {
                rootWindow.triggerGcDeferred();
            }
        });
    }

    Component.onDestruction: {
        activePlayersList = [];
        selectedPlayerIndex = -1;
    }

    DownloadDialog {
        id: downloadDialog
        onDownloadStarted: {
            playbackStoppedForDownload = true;
            forEachPlayer(function(p) { p.stop(); });
            isPlaying = false;
        }
        onClosed: {
            if (downloadDialog.isAnyDownloading()) {
                downloadDialog.stopAllDownloads();
            }
            if (playbackStoppedForDownload) {
                playbackStoppedForDownload = false;
                playAtTime(currentDate, currentPlayheadMs);
            }
        }
    }

    Timer {
        id: initialSeekTimeoutTimer
        interval: 6000
        repeat: false
        running: Object.keys(playbackWindow.pendingInitialSeek).length > 0
        onTriggered: {
            var keys = Object.keys(playbackWindow.pendingInitialSeek);
            for (var i = 0; i < keys.length; i++) {
                var key = keys[i];
                if (playbackWindow.pendingInitialSeek[key] !== true) continue;
                var idx = key.lastIndexOf("_");
                if (idx <= 0) continue;
                var ip = key.substring(0, idx);
                var ch = parseInt(key.substring(idx + 1));
                if (playbackWindow.recorderClockOffsetFetching[ip] === true) {
                    var tmpFetch = Object.assign({}, playbackWindow.recorderClockOffsetFetching);
                    delete tmpFetch[ip];
                    playbackWindow.recorderClockOffsetFetching = tmpFetch;
                }
                if (playbackWindow.playheadTimeMs <= 0) {
                    var off = 120;
                    if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.generalSettings) {
                        off = rootWindow.generalSettings.playbackOffsetSeconds;
                    }
                    playbackWindow.playheadTimeMs = Date.now() - off * 1000;
                }
                var savedSegs = playbackWindow.pendingInitialSeekSegments[key] || [];
                if (playbackWindow.pendingInitialSeekSegments[key] !== undefined) {
                    var tmpSegs = Object.assign({}, playbackWindow.pendingInitialSeekSegments);
                    delete tmpSegs[key];
                    playbackWindow.pendingInitialSeekSegments = tmpSegs;
                }
                playbackWindow.checkInitialSeek(ip, ch, savedSegs);
            }
        }
    }

    Timer {
        id: playbackTimer
        interval: 1000
        running: playbackWindow.isPlaying
        repeat: true
        onTriggered: {
            if (playbackSpeed > 0) {
                playheadTimeMs += (1000 * playbackSpeed)
            } else {
                playheadTimeMs -= (1000 * Math.abs(playbackSpeed))
            }
            if (currentPlayheadMs >= 86400000) {
                // Next day!
                var dNext = new Date(currentDate.getTime() + 86400000)
                dNext.setHours(0, 0, 0, 0)
                currentDate = dNext
                panOffsetMs -= 86400000
                searchRecordingsForDate(currentDate)
                playAtTime(currentDate, playheadTimeMs - currentDate.getTime())
            } else if (currentPlayheadMs < 0) {
                // Previous day!
                var dPrev = new Date(currentDate.getTime() - 86400000)
                dPrev.setHours(0, 0, 0, 0)
                currentDate = dPrev
                panOffsetMs += 86400000
                searchRecordingsForDate(currentDate)
                playAtTime(currentDate, playheadTimeMs - currentDate.getTime())
            }
            
            // Auto-center timeline on the playhead if it goes out of view during playback (and autoFollow is enabled)
            var viewDurationMs = zoomHours * 3600000
            if (autoFollowEnabled && !mouseArea.isDraggingPlayhead && (currentPlayheadMs < panOffsetMs || currentPlayheadMs > panOffsetMs + viewDurationMs)) {
                panOffsetMs = currentPlayheadMs - viewDurationMs / 2
                searchRecordingsForDate(currentDate)
            }
            
            timeline.requestPaint()
        }
    }

    function fetchMonthAvailabilityForCamera(recInfo, chId, y, m) {
        if (!recInfo) return;
        var ip = recInfo.ip;
        var key = ip + "_" + chId + "_" + y + "-" + m;
        
        if (rootWindow.monthAvailabilitiesCache[key] !== undefined) {
            return;
        }
        
        if (monthAvailabilityFetching[key] === true) {
            return;
        }
        
        var tempFetching = Object.assign({}, monthAvailabilityFetching);
        tempFetching[key] = true;
        monthAvailabilityFetching = tempFetching;
        
        var recorderInfoForCam = {
            "ip": ip,
            "port": recInfo.sdkPort || recInfo.port || 8000,
            "sdkPort": recInfo.sdkPort || recInfo.port || 8000,
            "httpPort": recInfo.httpPort || (recInfo.port == 8000 ? 80 : recInfo.port) || 80,
            "rtspPort": recInfo.rtspPort || 554,
            "remoteRecorder": !!recInfo.remoteRecorder,
            "username": recInfo.username,
            "password": recInfo.password
        };
        
        HikvisionISAPI.searchMonthAvailability(recorderInfoForCam, chId, y, m + 1);
    }

    function continuePrefetchingForCamera(cam) {
        if (!cam) return;
        var now = new Date();
        var currentY = now.getFullYear();
        var currentM = now.getMonth();
        
        // Fetch up to 2 months (current and previous) backwards sequentially
        for (var i = 0; i < 2; i++) {
            var d = new Date(currentY, currentM - i, 1);
            var y = d.getFullYear();
            var m = d.getMonth();
            var key = cam.ip + "_" + cam.channelId + "_" + y + "-" + m;
            
            if (rootWindow.monthAvailabilitiesCache[key] !== undefined) {
                continue;
            }
            
            if (monthAvailabilityFetching[key] === true) {
                return;
            }
            
            fetchMonthAvailabilityForCamera(cam, cam.channelId, y, m);
            return;
        }
    }

    function prefetchActiveCameras() {
        for (var i = 0; i < activePlayersList.length; i++) {
            var cam = activePlayersList[i];
            if (cam) {
                continuePrefetchingForCamera(cam);
                fetchRecordTimeSpanForCamera(cam);
            }
        }
    }

    function fetchRecordTimeSpanForCamera(cam) {
        if (!cam) return;
        var key = cam.ip + "_" + cam.channelId;
        if (rootWindow.recordTimeSpanCache[key] !== undefined || recordTimeSpanFetching[key] === true) {
            return;
        }

        var tempFetching = Object.assign({}, recordTimeSpanFetching);
        tempFetching[key] = true;
        recordTimeSpanFetching = tempFetching;

        var recorderInfoForCam = {
            "ip": cam.ip,
            "port": cam.sdkPort || cam.port || 8000,
            "sdkPort": cam.sdkPort || cam.port || 8000,
            "httpPort": cam.httpPort || (cam.port == 8000 ? 80 : cam.port) || 80,
            "rtspPort": cam.rtspPort || 554,
            "remoteRecorder": !!cam.remoteRecorder,
            "username": cam.username,
            "password": cam.password
        };
        HikvisionISAPI.queryRecordTimeSpan(recorderInfoForCam, cam.channelId);
    }

    function fetchRecordTimeSpanForAllLoaded() {
        var entries = getLoadedCameraEntries();
        for (var i = 0; i < entries.length; i++) {
            fetchRecordTimeSpanForCamera(entries[i].cam);
        }
    }

    function formatRetentionText(earliestMs) {
        if (!earliestMs || earliestMs <= 0) return "—";
        var diffMs = Math.max(0, Date.now() - earliestMs);
        var totalHours = Math.round(diffMs / 3600000);
        var days = Math.floor(totalHours / 24);
        var hours = totalHours % 24;
        var ageStr = "";
        if (totalHours === 0) {
            ageStr = "< 1h";
        } else if (days > 0 && hours > 0) {
            ageStr = days + "d " + hours + "h";
        } else if (days > 0) {
            ageStr = days + "d";
        } else {
            ageStr = hours + "h";
        }
        var earliestStr = Qt.formatDateTime(new Date(earliestMs), "dd.MM.yyyy HH:mm");
        return ageStr + "  (" + earliestStr + ")";
    }

    function formatCompactRetention(earliestMs) {
        if (!earliestMs || earliestMs <= 0) return "—";
        var diffMs = Math.max(0, Date.now() - earliestMs);
        var totalHours = Math.round(diffMs / 3600000);
        if (totalHours === 0) return "<1h";
        var days = Math.floor(totalHours / 24);
        if (days > 0) return days + "d";
        return totalHours + "h";
    }

    function buildRecorderInfoObj(rec) {
        return {
            "ip": rec.ip,
            "port": rec.sdkPort || rec.port || 8000,
            "sdkPort": rec.sdkPort || rec.port || 8000,
            "httpPort": rec.httpPort || (rec.port == 8000 ? 80 : rec.port) || 80,
            "rtspPort": rec.rtspPort || 554,
            "remoteRecorder": !!rec.remoteRecorder,
            "username": rec.username || "",
            "password": rec.password || ""
        };
    }

    function extractRecorderChannelIds(rec) {
        var ids = [];
        if (rec && rec.cameras) {
            for (var i = 0; i < rec.cameras.length; i++) {
                if (rec.cameras[i] && rec.cameras[i].disabled !== true) {
                    var cid = rec.cameras[i].channelId;
                    if (cid > 0) ids.push(cid);
                }
            }
        }
        return ids;
    }

    function fetchRecorderRetention(rec) {
        if (!rec || !rec.ip) return;
        if (rootWindow.recorderRetentionCache[rec.ip] !== undefined || recorderRetentionFetching[rec.ip] === true) {
            return;
        }
        var tempFetching = Object.assign({}, recorderRetentionFetching);
        tempFetching[rec.ip] = true;
        recorderRetentionFetching = tempFetching;
        HikvisionISAPI.queryRecorderRetention(buildRecorderInfoObj(rec), extractRecorderChannelIds(rec));
    }

    function fetchAllRecordersRetention() {
        for (var i = 0; i < recordersList.length; i++) {
            fetchRecorderRetention(recordersList[i]);
        }
    }

    function fetchRecorderMotionChannels(rec) {
        if (!rec || !rec.ip) return;
        if (rootWindow.recorderMotionScanned[rec.ip] === true || recorderMotionFetching[rec.ip] === true) {
            return;
        }
        var chIds = extractRecorderChannelIds(rec);
        if (chIds.length === 0) return;

        var tempFetching = Object.assign({}, recorderMotionFetching);
        tempFetching[rec.ip] = true;
        recorderMotionFetching = tempFetching;
        HikvisionISAPI.queryRecorderMotionChannels(buildRecorderInfoObj(rec), chIds);
    }

    function fetchMonthAvailabilityForAllLoaded(y, m) {
        var entries = getLoadedCameraEntries();
        for (var i = 0; i < entries.length; i++) {
            fetchMonthAvailabilityForCamera(entries[i].cam, entries[i].cam.channelId, y, m);
        }
    }

    function clearCacheForCamera(ip, channelId) {
        var prefix = ip + "_" + channelId + "_";
        
        var tempAvails = Object.assign({}, rootWindow.monthAvailabilitiesCache);
        var changedAvails = false;
        for (var key in tempAvails) {
            if (key.indexOf(prefix) === 0) {
                delete tempAvails[key];
                changedAvails = true;
            }
        }
        if (changedAvails) {
            rootWindow.monthAvailabilitiesCache = tempAvails;
        }
        
        var tempSegments = Object.assign({}, rootWindow.playbackSegmentsCache);
        var changedSegments = false;
        for (var key2 in tempSegments) {
            if (key2.indexOf(prefix) === 0) {
                delete tempSegments[key2];
                changedSegments = true;
            }
        }
        if (changedSegments) {
            rootWindow.playbackSegmentsCache = tempSegments;
        }

        var tempMotions = Object.assign({}, rootWindow.playbackMotionCache);
        var changedMotions = false;
        for (var keyM in tempMotions) {
            if (keyM.indexOf(prefix) === 0) {
                delete tempMotions[keyM];
                changedMotions = true;
            }
        }
        if (changedMotions) {
            rootWindow.playbackMotionCache = tempMotions;
        }

        var chanKey = ip + "_" + channelId;
        if (rootWindow.motionChannelStatusCache[chanKey] !== undefined) {
            var tempStatusClear = Object.assign({}, rootWindow.motionChannelStatusCache);
            delete tempStatusClear[chanKey];
            rootWindow.motionChannelStatusCache = tempStatusClear;
        }
        HikvisionISAPI.clearMotionStatusCache(ip, channelId);

        var spanKey = ip + "_" + channelId;
        if (rootWindow.recordTimeSpanCache[spanKey] !== undefined) {
            var tempSpans = Object.assign({}, rootWindow.recordTimeSpanCache);
            delete tempSpans[spanKey];
            rootWindow.recordTimeSpanCache = tempSpans;
        }
    }

    function startFastSeekSearch(cam) {
        if (!cam) return;
        var key = cam.ip + "_" + cam.channelId;
        
        var end = new Date();
        // Add 2 hours margin for timezone differences and NVR clock discrepancies
        end.setHours(end.getHours() + 2);
        
        var start = new Date(end.getTime() - 24 * 3600 * 1000); // Past 24 hours

        var tempFast = Object.assign({}, activeFastSearches);
        tempFast[key] = start.getTime();
        activeFastSearches = tempFast;
        
        var recorderInfoForCam = {
            "ip": cam.ip,
            "port": cam.sdkPort || cam.port || 8000,
            "sdkPort": cam.sdkPort || cam.port || 8000,
            "httpPort": cam.httpPort || (cam.port == 8000 ? 80 : cam.port) || 80,
            "rtspPort": cam.rtspPort || 554,
            "remoteRecorder": !!cam.remoteRecorder,
            "username": cam.username,
            "password": cam.password
        };
        
        HikvisionISAPI.searchRecordings(recorderInfoForCam, cam.channelId, start, end);
    }

    function checkInitialSeek(recorderIp, channelId, segments) {
        var seekKey = recorderIp + "_" + channelId;
        if (pendingInitialSeek[seekKey] === true) {
            if (typeof rootWindow !== "undefined" && rootWindow &&
                rootWindow.recorderClockOffsetCache[recorderIp] === undefined &&
                recorderClockOffsetFetching[recorderIp] === true) {
                var tempPending = Object.assign({}, pendingInitialSeekSegments);
                tempPending[seekKey] = segments || [];
                pendingInitialSeekSegments = tempPending;
                return;
            }
            if (segments && segments.length > 0) {
                var maxEndTime = 0;
                for (var sIdx = 0; sIdx < segments.length; sIdx++) {
                    if (segments[sIdx].endTime > maxEndTime) {
                        maxEndTime = segments[sIdx].endTime;
                    }
                }
                if (maxEndTime > 0) {
                    var offsetSeconds = 120;
                    if (typeof rootWindow !== "undefined" && rootWindow.generalSettings) {
                        offsetSeconds = rootWindow.generalSettings.playbackOffsetSeconds;
                    }
                    var camClockOffsetMs = getRecorderClockOffsetMs(recorderIp);
                    var shiftedMaxEndTime = maxEndTime + camClockOffsetMs;
                    var nowMs = Date.now();
                    if (shiftedMaxEndTime > nowMs) {
                        shiftedMaxEndTime = nowMs;
                    }
                    var targetTimeMs = shiftedMaxEndTime - offsetSeconds * 1000;
                    
                    var targetDate = new Date(targetTimeMs);
                    var dStart = new Date(targetDate);
                    dStart.setHours(0, 0, 0, 0);
                    
                    currentDate = dStart;
                    playheadTimeMs = targetTimeMs;
                    
                    var viewDurationMs = zoomHours * 3600000;
                    panOffsetMs = (targetTimeMs - dStart.getTime()) - viewDurationMs / 2;
                    
                    if (playbackWindow.recorderInfo && recorderIp === playbackWindow.recorderInfo.ip && channelId === playbackWindow.channelId) {
                        timeline.segments = segments;
                    }

                    // Clear pending initial seek AFTER playheadTimeMs/currentDate update so playerStatusMessage never evaluates against stale pre-seek time
                    var tempSeekDone = Object.assign({}, pendingInitialSeek);
                    delete tempSeekDone[seekKey];
                    pendingInitialSeek = tempSeekDone;
                    
                    playAtTime(currentDate, playheadTimeMs - currentDate.getTime());
                    return;
                }
            }

            // Clear pending initial seek before fallback playback
            var tempSeek = Object.assign({}, pendingInitialSeek);
            delete tempSeek[seekKey];
            pendingInitialSeek = tempSeek;

            // Fallback: if no segments or maxEndTime is 0, play at the current playhead time
            var fallbackDate = new Date(playheadTimeMs);
            var fStart = new Date(fallbackDate);
            fStart.setHours(0, 0, 0, 0);
            playAtTime(fStart, playheadTimeMs - fStart.getTime());
        }
    }

    function fetchMonthAvailability(y, m) {
        prefetchActiveCameras();
    }

    function searchMotionForCamera(cam, date) {
        if (!showMotionOverlay || !cam || !date) return;
        var dateKey = getDateKey(date);
        var cacheKey = cam.ip + "_" + cam.channelId + "_" + dateKey;
        var chanKey = cam.ip + "_" + cam.channelId;

        if (rootWindow.playbackMotionCache[cacheKey] !== undefined || activeMotionFetching[cacheKey] === true) {
            return;
        }
        var chStatus = rootWindow.motionChannelStatusCache[chanKey];
        if (chStatus === "disabled" || chStatus === "unsupported") {
            return;
        }
        var daySegments = rootWindow.playbackSegmentsCache[cacheKey];
        if (daySegments !== undefined && daySegments.length === 0) {
            var tempMotEmpty = Object.assign({}, rootWindow.playbackMotionCache);
            tempMotEmpty[cacheKey] = [];
            rootWindow.playbackMotionCache = tempMotEmpty;
            return;
        }

        var dayStart = new Date(date);
        dayStart.setHours(0, 0, 0, 0);
        var start = new Date(dayStart.getTime() - 2 * 3600000);
        var end = new Date(dayStart.getTime() + 26 * 3600000 - 1);

        var tempMotFetch = Object.assign({}, activeMotionFetching);
        tempMotFetch[cacheKey] = true;
        activeMotionFetching = tempMotFetch;

        var tempMotStarts = Object.assign({}, activeMotionSearchStarts);
        tempMotStarts[cacheKey] = start.getTime();
        activeMotionSearchStarts = tempMotStarts;

        var recorderInfoForCam = {
            "ip": cam.ip,
            "port": cam.sdkPort || cam.port || 8000,
            "sdkPort": cam.sdkPort || cam.port || 8000,
            "httpPort": cam.httpPort || (cam.port == 8000 ? 80 : cam.port) || 80,
            "rtspPort": cam.rtspPort || 554,
            "remoteRecorder": !!cam.remoteRecorder,
            "username": cam.username,
            "password": cam.password
        };
        HikvisionISAPI.searchMotionEvents(recorderInfoForCam, cam.channelId, start, end);
    }

    function refreshMotionForLoadedCameras() {
        if (!showMotionOverlay) return;
        var entries = getLoadedCameraEntries();
        if (entries.length === 0) return;

        var viewDurationMs = zoomHours * 3600000;
        var sodTime = currentDate.getTime();
        var startDate = new Date(sodTime + panOffsetMs);
        startDate.setHours(0, 0, 0, 0);
        var endDate = new Date(sodTime + panOffsetMs + viewDurationMs);
        endDate.setHours(0, 0, 0, 0);

        for (var i = 0; i < entries.length; i++) {
            var cam = entries[i].cam;
            if (!cam) continue;
            for (var d = new Date(startDate); d.getTime() <= endDate.getTime(); d.setDate(d.getDate() + 1)) {
                var cacheKey = cam.ip + "_" + cam.channelId + "_" + getDateKey(d);
                var segs = rootWindow.playbackSegmentsCache[cacheKey];
                if (segs !== undefined && segs.length > 0) {
                    searchMotionForCamera(cam, d);
                }
            }
        }
    }

    function searchRecordingsForCamera(cam, date) {
        ensureRecorderClockOffset(cam);
        var dateKey = getDateKey(date);
        var cacheKey = cam.ip + "_" + cam.channelId + "_" + dateKey;
        var fetchKey = cam.ip + "_" + cam.channelId + "_" + dateKey;
        if (activePlayersFetching[fetchKey] === true) {
            return;
        }
        
        var tempFetching = Object.assign({}, activePlayersFetching);
        tempFetching[fetchKey] = true;
        activePlayersFetching = tempFetching;

        if (activePlayersSearchFailed[cacheKey] === true) {
            var tempSearchClearCam = Object.assign({}, activePlayersSearchFailed);
            delete tempSearchClearCam[cacheKey];
            activePlayersSearchFailed = tempSearchClearCam;
        }
        
        playbackWindow.isSearchingRecordings = isAnyCameraSearching();
        prefetchActiveCameras();
        
        var monthKey = cam.ip + "_" + cam.channelId + "_" + date.getFullYear() + "-" + date.getMonth();
        var monthAvail = rootWindow.monthAvailabilitiesCache[monthKey];
        if (monthAvail !== undefined) {
            if (monthAvail.indexOf(date.getDate()) === -1) {
                var tempSegments = Object.assign({}, rootWindow.playbackSegmentsCache);
                tempSegments[cacheKey] = [];
                rootWindow.playbackSegmentsCache = tempSegments;
                
                var tempFetching2 = Object.assign({}, activePlayersFetching);
                delete tempFetching2[fetchKey];
                activePlayersFetching = tempFetching2;

                var tempStarts2 = Object.assign({}, activeDaySearchStarts);
                delete tempStarts2[fetchKey];
                activeDaySearchStarts = tempStarts2;
                
                playbackWindow.isSearchingRecordings = isAnyCameraSearching();
                timeline.requestPaint();
                return;
            }
        }
        
        var dayStart = new Date(date);
        dayStart.setHours(0, 0, 0, 0);
        var start = new Date(dayStart.getTime() - 2 * 3600000);
        var end = new Date(dayStart.getTime() + 26 * 3600000 - 1);

        var tempStarts = Object.assign({}, activeDaySearchStarts);
        tempStarts[fetchKey] = start.getTime();
        activeDaySearchStarts = tempStarts;
        
        var recorderInfoForCam = {
            "ip": cam.ip,
            "port": cam.sdkPort || cam.port || 8000,
            "sdkPort": cam.sdkPort || cam.port || 8000,
            "httpPort": cam.httpPort || (cam.port == 8000 ? 80 : cam.port) || 80,
            "rtspPort": cam.rtspPort || 554,
            "remoteRecorder": !!cam.remoteRecorder,
            "username": cam.username,
            "password": cam.password
        };
        HikvisionISAPI.searchRecordings(recorderInfoForCam, cam.channelId, start, end);
    }

    function searchRecordingsForDate(date) {
        var dateKey = getDateKey(date);
        
        if (playbackWindow.recorderInfo) {
            var activeCacheKey = playbackWindow.recorderInfo.ip + "_" + playbackWindow.channelId + "_" + dateKey;
            timeline.segments = rootWindow.playbackSegmentsCache[activeCacheKey] || [];
        } else {
            timeline.segments = [];
        }
        
        var viewDurationMs = zoomHours * 3600000;
        var sodTime = currentDate.getTime();
        
        var startDate = new Date(sodTime + panOffsetMs);
        startDate.setHours(0, 0, 0, 0);
        var endDate = new Date(sodTime + panOffsetMs + viewDurationMs);
        endDate.setHours(0, 0, 0, 0);
        
        var datesToSearch = [];
        var targetD = new Date(date);
        targetD.setHours(0, 0, 0, 0);
        datesToSearch.push(targetD);
        
        for (var d = new Date(startDate); d.getTime() <= endDate.getTime(); d.setDate(d.getDate() + 1)) {
            var exists = false;
            for (var j = 0; j < datesToSearch.length; j++) {
                if (datesToSearch[j].getTime() === d.getTime()) {
                    exists = true;
                    break;
                }
            }
            if (!exists) {
                datesToSearch.push(new Date(d));
            }
        }

        // Prefetch 1 adjacent left day when near midnight boundary
        if (panOffsetMs < 4 * 3600000) {
            var prevDay = new Date(startDate.getTime() - 86400000);
            prevDay.setHours(0, 0, 0, 0);
            var prevExists = false;
            for (var pj = 0; pj < datesToSearch.length; pj++) {
                if (datesToSearch[pj].getTime() === prevDay.getTime()) {
                    prevExists = true;
                    break;
                }
            }
            if (!prevExists) {
                datesToSearch.push(prevDay);
            }
        }
        
        // Ensure all active cameras pre-fetch their availability in the background
        prefetchActiveCameras();
        
        var tempFetching = Object.assign({}, activePlayersFetching);
        var changedFetching = false;
        var tempStarts = Object.assign({}, activeDaySearchStarts);
        var changedStarts = false;
        var tempSearchClearDate = Object.assign({}, activePlayersSearchFailed);
        var changedSearchClearDate = false;
        
        for (var dIdx = 0; dIdx < datesToSearch.length; dIdx++) {
            var currentSearchDate = datesToSearch[dIdx];
            var searchDateKey = getDateKey(currentSearchDate);
            
            for (var i = 0; i < activePlayersList.length; i++) {
                var cam = activePlayersList[i];
                if (!cam) continue;
                
                var cacheKey = cam.ip + "_" + cam.channelId + "_" + searchDateKey;
                var fetchKey = cam.ip + "_" + cam.channelId + "_" + searchDateKey;
                
                if (rootWindow.playbackSegmentsCache[cacheKey] !== undefined) {
                    if (showMotionOverlay && rootWindow.playbackSegmentsCache[cacheKey].length > 0 && rootWindow.playbackMotionCache[cacheKey] === undefined) {
                        searchMotionForCamera(cam, currentSearchDate);
                    }
                    continue;
                }
                if (tempFetching[fetchKey] === true) {
                    continue;
                }
                
                // Optimize: If month availability is cached and has no records for this day, skip search!
                var monthKey = cam.ip + "_" + cam.channelId + "_" + currentSearchDate.getFullYear() + "-" + currentSearchDate.getMonth();
                var monthAvail = rootWindow.monthAvailabilitiesCache[monthKey];
                if (monthAvail !== undefined) {
                    if (monthAvail.indexOf(currentSearchDate.getDate()) === -1) {
                        var tempSegments = Object.assign({}, rootWindow.playbackSegmentsCache);
                        tempSegments[cacheKey] = [];
                        rootWindow.playbackSegmentsCache = tempSegments;
                        var tempMotionsSkip = Object.assign({}, rootWindow.playbackMotionCache);
                        tempMotionsSkip[cacheKey] = [];
                        rootWindow.playbackMotionCache = tempMotionsSkip;
                        continue;
                    }
                }
                
                tempFetching[fetchKey] = true;
                changedFetching = true;
                if (tempSearchClearDate[cacheKey] === true) {
                    delete tempSearchClearDate[cacheKey];
                    changedSearchClearDate = true;
                }
                
                var dayStart = new Date(currentSearchDate);
                dayStart.setHours(0, 0, 0, 0);
                var start = new Date(dayStart.getTime() - 2 * 3600000);
                var end = new Date(dayStart.getTime() + 26 * 3600000 - 1);

                tempStarts[fetchKey] = start.getTime();
                changedStarts = true;
                
                var recorderInfoForCam = {
                    "ip": cam.ip,
                    "port": cam.sdkPort || cam.port || 8000,
                    "sdkPort": cam.sdkPort || cam.port || 8000,
                    "httpPort": cam.httpPort || (cam.port == 8000 ? 80 : cam.port) || 80,
                    "rtspPort": cam.rtspPort || 554,
                    "remoteRecorder": !!cam.remoteRecorder,
                    "username": cam.username,
                    "password": cam.password
                };
                ensureRecorderClockOffset(recorderInfoForCam);
                HikvisionISAPI.searchRecordings(recorderInfoForCam, cam.channelId, start, end);
            }
        }
        
        if (changedSearchClearDate) {
            activePlayersSearchFailed = tempSearchClearDate;
        }
        if (changedStarts) {
            activeDaySearchStarts = tempStarts;
        }
        if (changedFetching) {
            activePlayersFetching = tempFetching;
            playbackWindow.isSearchingRecordings = isAnyCameraSearching();
        }
        
        if (playbackWindow.recorderInfo) {
            var activeCacheKey = playbackWindow.recorderInfo.ip + "_" + playbackWindow.channelId + "_" + dateKey;
            timeline.segments = rootWindow.playbackSegmentsCache[activeCacheKey] || [];
        }
    }

    function playAtTime(date, msSinceMidnight) {
        var d = new Date(date)
        d.setHours(0, 0, 0, 0)
        var targetTime = new Date(d.getTime() + msSinceMidnight)
        
        forEachPlayer(function(p) {
            if (p.forcePlayAtTime) {
                p.forcePlayAtTime(targetTime);
            } else {
                p.playAtTime(targetTime);
            }
        });
        isPlaying = true
        playheadTimeMs = targetTime.getTime()
        timeline.requestPaint()
    }

    function jumpTime(offsetMs) {
        playheadTimeMs += offsetMs
        var d = new Date(playheadTimeMs)
        d.setHours(0, 0, 0, 0)
        currentDate = d
        playAtTime(currentDate, playheadTimeMs - d.getTime())
    }

    function normalizePanOffset(skipImmediateSearch) {
        var shiftMs = 0
        while (panOffsetMs < -43200000) {
            var dPrev = new Date(currentDate.getTime() - 86400000)
            dPrev.setHours(0, 0, 0, 0)
            currentDate = dPrev
            panOffsetMs += 86400000
            shiftMs += 86400000
        }
        while (panOffsetMs > 86400000 + 43200000) {
            var dNext = new Date(currentDate.getTime() + 86400000)
            dNext.setHours(0, 0, 0, 0)
            currentDate = dNext
            panOffsetMs -= 86400000
            shiftMs -= 86400000
        }
        if (shiftMs !== 0 && !skipImmediateSearch) {
            searchRecordingsForDate(currentDate)
        }
        return shiftMs
    }

    function togglePlayPause() {
        if (isPlaying) {
            forEachPlayer(function(p) { p.pause(); });
            isPlaying = false
        } else {
            var selPlayer = getSelectedPlayer();
            if (selPlayer && selPlayer.hasActiveStream() && selPlayer.hasReceivedFrames()) {
                forEachPlayer(function(p) { p.resume(); });
                isPlaying = true
            } else {
                playAtTime(currentDate, currentPlayheadMs)
            }
        }
    }

    function zoomToLast(hours) {
        var now = new Date()
        var d = new Date(now)
        d.setHours(0, 0, 0, 0)
        currentDate = d
        
        var msSinceMidnight = now.getHours() * 3600000 + now.getMinutes() * 60000 + now.getSeconds() * 1000
        zoomHours = hours
        var viewDurationMs = zoomHours * 3600000
        panOffsetMs = msSinceMidnight - viewDurationMs
        
        searchRecordingsForDate(currentDate)
        playAtTime(currentDate, msSinceMidnight)
    }

    Popup {
        id: calendarPopup
        width: 620
        readonly property var loadedCamEntries: {
            var players = playbackWindow.activePlayersList;
            return playbackWindow.getLoadedCameraEntries();
        }
        height: 410 + (loadedCamEntries.length > 0 ? (loadedCamEntries.length * 22 + 20) : 0)
        background: Rectangle { 
            color: Theme.bgSurfaceAlt
            border.color: Theme.accent
            border.width: 1
            radius: 6
        }
        
        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 150; easing.type: Easing.OutQuad }
            NumberAnimation { property: "scale"; from: 0.95; to: 1.0; duration: 150; easing.type: Easing.OutQuad }
        }
        exit: Transition {
            NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 100; easing.type: Easing.InQuad }
            NumberAnimation { property: "scale"; from: 1.0; to: 0.95; duration: 100; easing.type: Easing.InQuad }
        }
        
        property int viewYear: currentDate.getFullYear()
        property int viewMonth: currentDate.getMonth()
        
        readonly property int rightYear: viewYear
        readonly property int rightMonth: viewMonth
        readonly property int leftYear: rightMonth === 0 ? rightYear - 1 : rightYear
        readonly property int leftMonth: rightMonth === 0 ? 11 : rightMonth - 1

        function getDaysModel(year, month) {
            var firstDay = new Date(year, month, 1)
            var lastDay = new Date(year, month + 1, 0)
            var startOffset = firstDay.getDay() === 0 ? 6 : firstDay.getDay() - 1 // 0 = Mon
            var totalDays = lastDay.getDate()
            
            var cells = []
            for (var i = 0; i < startOffset; i++) cells.push(0)
            for (var d = 1; d <= totalDays; d++) cells.push(d)
            while (cells.length % 7 !== 0) cells.push(0)
            return cells
        }

        function updateDaysModel() {
            leftDaysRepeater.model = getDaysModel(leftYear, leftMonth)
            rightDaysRepeater.model = getDaysModel(rightYear, rightMonth)
        }

        onOpened: {
            viewYear = currentDate.getFullYear()
            viewMonth = currentDate.getMonth()
            updateDaysModel()
            playbackWindow.fetchMonthAvailabilityForAllLoaded(leftYear, leftMonth)
            playbackWindow.fetchMonthAvailabilityForAllLoaded(rightYear, rightMonth)
            playbackWindow.fetchRecordTimeSpanForAllLoaded()
        }
        
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 15
            spacing: 10
            
            RowLayout {
                Layout.fillWidth: true
                
                CctvButton {
                    text: ""
                    isSmall: true
                    iconSource: {
                        var colorStr = hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='15 18 9 12 15 6'></polyline></svg>"
                    }
                    onClicked: {
                        if (calendarPopup.viewMonth === 0) { 
                            calendarPopup.viewMonth = 11; 
                            calendarPopup.viewYear--; 
                        } else { 
                            calendarPopup.viewMonth--; 
                        }
                        calendarPopup.updateDaysModel()
                        playbackWindow.fetchMonthAvailabilityForAllLoaded(calendarPopup.leftYear, calendarPopup.leftMonth)
                        playbackWindow.fetchMonthAvailabilityForAllLoaded(calendarPopup.rightYear, calendarPopup.rightMonth)
                    }
                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: hovered
                    ToolTip.text: qsTr("LNG_00041")
                }
                
                Text {
                    text: qsTr("LNG_00173")
                    color: Theme.textMuted
                    font.bold: true
                    font.pixelSize: 15
                    Layout.fillWidth: true
                    horizontalAlignment: Text.AlignHCenter
                }
                
                CctvButton {
                    text: ""
                    isSmall: true
                    iconSource: {
                        var colorStr = hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='9 18 15 12 9 6'></polyline></svg>"
                    }
                    onClicked: {
                        if (calendarPopup.viewMonth === 11) { 
                            calendarPopup.viewMonth = 0; 
                            calendarPopup.viewYear++; 
                        } else { 
                            calendarPopup.viewMonth++; 
                        }
                        calendarPopup.updateDaysModel()
                        playbackWindow.fetchMonthAvailabilityForAllLoaded(calendarPopup.leftYear, calendarPopup.leftMonth)
                        playbackWindow.fetchMonthAvailabilityForAllLoaded(calendarPopup.rightYear, calendarPopup.rightMonth)
                    }
                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: hovered
                    ToolTip.text: qsTr("LNG_00040")
                }
            }

            Rectangle {
                Layout.fillWidth: true
                visible: calendarPopup.loadedCamEntries.length > 0
                implicitHeight: retentionCol.implicitHeight + 12
                color: Theme.bgWindow
                border.color: Theme.border
                border.width: 1
                radius: 6

                ColumnLayout {
                    id: retentionCol
                    anchors {
                        left: parent.left
                        right: parent.right
                        verticalCenter: parent.verticalCenter
                        leftMargin: 8
                        rightMargin: 8
                    }
                    spacing: 4

                    Repeater {
                        model: calendarPopup.loadedCamEntries
                        delegate: RowLayout {
                            Layout.fillWidth: true
                            implicitHeight: 18
                            spacing: 8

                            Rectangle {
                                width: 8
                                height: 8
                                radius: 4
                                color: modelData.color
                                Layout.alignment: Qt.AlignVCenter
                            }

                            Text {
                                text: modelData.cam.cameraName || ("CH " + modelData.cam.channelId)
                                color: Theme.textSecondary
                                font.pixelSize: 11
                                font.bold: true
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter
                            }

                            Text {
                                readonly property string spanKey: modelData.cam.ip + "_" + modelData.cam.channelId
                                readonly property var spanData: rootWindow.recordTimeSpanCache[spanKey]
                                readonly property bool isFetching: playbackWindow.recordTimeSpanFetching[spanKey] === true
                                text: {
                                    if (spanData !== undefined) {
                                        return (spanData.earliestMs > 0) ? playbackWindow.formatRetentionText(spanData.earliestMs) : "—";
                                    }
                                    return isFetching ? "..." : "—";
                                }
                                color: (spanData !== undefined && spanData.earliestMs > 0) ? modelData.color : Theme.textMuted
                                font.pixelSize: 11
                                font.bold: (spanData !== undefined && spanData.earliestMs > 0)
                                Layout.alignment: Qt.AlignVCenter
                            }
                        }
                    }
                }
            }
            
            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 15
                
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    
                    Text {
                        text: playbackWindow.monthNames[calendarPopup.leftMonth] + " " + calendarPopup.leftYear
                        color: Theme.textPrimary
                        font.bold: true
                        font.pixelSize: 16
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                    }
                    
                    GridLayout {
                        columns: 7
                        rowSpacing: 4
                        columnSpacing: 4
                        Layout.alignment: Qt.AlignHCenter
                        
                        Repeater {
                            model: [QT_TR_NOOP("LNG_00172"), QT_TR_NOOP("LNG_00171"), QT_TR_NOOP("LNG_00170"), QT_TR_NOOP("LNG_00169"), QT_TR_NOOP("LNG_00168"), QT_TR_NOOP("LNG_00167"), QT_TR_NOOP("LNG_00166")]
                            Text { 
                                text: qsTr(modelData); color: Theme.textMuted; font.bold: true; 
                                horizontalAlignment: Text.AlignHCenter; 
                                Layout.preferredWidth: 34
                            }
                        }
                        
                        Repeater {
                            id: leftDaysRepeater
                            model: []
                            
                            Rectangle {
                                id: leftDayCell
                                Layout.preferredWidth: 34
                                Layout.preferredHeight: 34
                                readonly property var availableColors: {
                                    if (modelData === 0) return [];
                                    var availsCache = rootWindow.monthAvailabilitiesCache;
                                    var players = playbackWindow.activePlayersList;
                                    var result = [];
                                    for (var i = 0; i < players.length; i++) {
                                        var cam = players[i];
                                        if (!cam) continue;
                                        var key = cam.ip + "_" + cam.channelId + "_" + calendarPopup.leftYear + "-" + calendarPopup.leftMonth;
                                        var monthAvail = availsCache[key];
                                        if (Array.isArray(monthAvail) && monthAvail.indexOf(modelData) !== -1) {
                                            result.push(playbackWindow.getSlotColor(i));
                                        }
                                    }
                                    return result;
                                }
                                color: {
                                    if (modelData === 0) return "transparent"
                                    var isCurrent = (calendarPopup.leftYear === currentDate.getFullYear() && calendarPopup.leftMonth === currentDate.getMonth() && modelData === currentDate.getDate())
                                    if (isCurrent) return Theme.bgSelected
                                    return leftDayMouseArea.containsMouse ? Theme.bgHover : "transparent"
                                }
                                border.color: "transparent"
                                border.width: 0
                                radius: 4
                                
                                Text {
                                    text: modelData > 0 ? modelData : ""
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.top: parent.top
                                    anchors.topMargin: 5
                                    color: leftDayCell.availableColors.length > 0 ? Theme.textPrimary : Theme.textMuted
                                    font.bold: leftDayCell.availableColors.length > 0
                                }

                                Row {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 4
                                    spacing: 3
                                    visible: leftDayCell.availableColors.length > 0

                                    Repeater {
                                        model: leftDayCell.availableColors
                                        Rectangle {
                                            width: 5
                                            height: 5
                                            radius: 2.5
                                            color: modelData
                                        }
                                    }
                                }
                                
                                MouseArea {
                                    id: leftDayMouseArea
                                    anchors.fill: parent
                                    enabled: modelData > 0
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        var d = new Date(calendarPopup.leftYear, calendarPopup.leftMonth, modelData)
                                        d.setHours(0, 0, 0, 0)
                                        var timeOfDay = currentPlayheadMs
                                        currentDate = d
                                        searchRecordingsForDate(currentDate)
                                        playAtTime(currentDate, timeOfDay)
                                        calendarPopup.close()
                                    }
                                }
                            }
                        }
                    }
                }
                
                Rectangle {
                    width: 1
                    Layout.fillHeight: true
                    color: Theme.borderStrong
                }
                
                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 8
                    
                    Text {
                        text: playbackWindow.monthNames[calendarPopup.rightMonth] + " " + calendarPopup.rightYear
                        color: Theme.textPrimary
                        font.bold: true
                        font.pixelSize: 16
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                    }
                    
                    GridLayout {
                        columns: 7
                        rowSpacing: 4
                        columnSpacing: 4
                        Layout.alignment: Qt.AlignHCenter
                        
                        Repeater {
                            model: [QT_TR_NOOP("LNG_00172"), QT_TR_NOOP("LNG_00171"), QT_TR_NOOP("LNG_00170"), QT_TR_NOOP("LNG_00169"), QT_TR_NOOP("LNG_00168"), QT_TR_NOOP("LNG_00167"), QT_TR_NOOP("LNG_00166")]
                            Text { 
                                text: qsTr(modelData); color: Theme.textMuted; font.bold: true; 
                                horizontalAlignment: Text.AlignHCenter; 
                                Layout.preferredWidth: 34
                            }
                        }
                        
                        Repeater {
                            id: rightDaysRepeater
                            model: []
                            
                            Rectangle {
                                id: rightDayCell
                                Layout.preferredWidth: 34
                                Layout.preferredHeight: 34
                                readonly property var availableColors: {
                                    if (modelData === 0) return [];
                                    var availsCache = rootWindow.monthAvailabilitiesCache;
                                    var players = playbackWindow.activePlayersList;
                                    var result = [];
                                    for (var i = 0; i < players.length; i++) {
                                        var cam = players[i];
                                        if (!cam) continue;
                                        var key = cam.ip + "_" + cam.channelId + "_" + calendarPopup.rightYear + "-" + calendarPopup.rightMonth;
                                        var monthAvail = availsCache[key];
                                        if (Array.isArray(monthAvail) && monthAvail.indexOf(modelData) !== -1) {
                                            result.push(playbackWindow.getSlotColor(i));
                                        }
                                    }
                                    return result;
                                }
                                color: {
                                    if (modelData === 0) return "transparent"
                                    var isCurrent = (calendarPopup.rightYear === currentDate.getFullYear() && calendarPopup.rightMonth === currentDate.getMonth() && modelData === currentDate.getDate())
                                    if (isCurrent) return Theme.bgSelected
                                    return rightDayMouseArea.containsMouse ? Theme.bgHover : "transparent"
                                }
                                border.color: "transparent"
                                border.width: 0
                                radius: 4
                                
                                Text {
                                    text: modelData > 0 ? modelData : ""
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.top: parent.top
                                    anchors.topMargin: 5
                                    color: rightDayCell.availableColors.length > 0 ? Theme.textPrimary : Theme.textMuted
                                    font.bold: rightDayCell.availableColors.length > 0
                                }

                                Row {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.bottom: parent.bottom
                                    anchors.bottomMargin: 4
                                    spacing: 3
                                    visible: rightDayCell.availableColors.length > 0

                                    Repeater {
                                        model: rightDayCell.availableColors
                                        Rectangle {
                                            width: 5
                                            height: 5
                                            radius: 2.5
                                            color: modelData
                                        }
                                    }
                                }
                                
                                MouseArea {
                                    id: rightDayMouseArea
                                    anchors.fill: parent
                                    enabled: modelData > 0
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        var d = new Date(calendarPopup.rightYear, calendarPopup.rightMonth, modelData)
                                        d.setHours(0, 0, 0, 0)
                                        var timeOfDay = currentPlayheadMs
                                        currentDate = d
                                        searchRecordingsForDate(currentDate)
                                        playAtTime(currentDate, timeOfDay)
                                        calendarPopup.close()
                                    }
                                }
                            }
                        }
                    }
                }
            }
            
            Item {
                Layout.preferredHeight: 18
                Layout.alignment: Qt.AlignHCenter
                
                RowLayout {
                    anchors.centerIn: parent
                    spacing: 6
                    visible: playbackWindow.isSearchingMonth
                    
                    Text {
                        text: "⚡"
                        color: Theme.accent
                        font.pixelSize: 11
                    }
                    Text {
                        text: qsTr("LNG_00165")
                        color: Theme.textMuted
                        font.pixelSize: 11
                    }
                }
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.topMargin: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.effectiveTopBarOverlapMode === "push") ? topToolBar.visiblePushHeight : 0
        spacing: 0

        // Left Sidebar: Camera List
        Rectangle {
            id: sidebarPanel
            Layout.fillHeight: true
            width: sidebarVisible ? Theme.playbackSidebarWidth : 0
            visible: sidebarVisible
            color: Theme.bgSidebar
            
            // Separation line
            Rectangle {
                anchors.right: parent.right
                width: 1
                height: parent.height
                color: Theme.borderDivider
            }
            
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                anchors.topMargin: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.effectiveTopBarOverlapMode === "push") ? 10 : (topToolBar.isShown ? Theme.topBarHeight : 10)
                spacing: 8
                
                Text {
                    text: qsTr("LNG_00164")
                    color: Theme.textPrimary
                    font.bold: true
                    font.pixelSize: 13
                    Layout.fillWidth: true
                }
                
                
                RowLayout {
                    Layout.fillWidth: true
                    Layout.topMargin: 4
                    Layout.bottomMargin: 4
                    spacing: 8

                    TextField {
                        id: cameraSearchField
                        Layout.fillWidth: true
                        Layout.preferredHeight: 30
                        placeholderText: qsTr("LNG_00163")
                        selectByMouse: true
                        color: Theme.textPrimary
                        font.pixelSize: 11
                        
                        background: Rectangle {
                            color: Theme.bgWindow
                            radius: 4
                            border.color: cameraSearchField.activeFocus ? Theme.accent : Theme.border
                            border.width: 1
                        }
                    }

                    Button {
                        id: clearSearchButton
                        Layout.preferredWidth: 30
                        Layout.preferredHeight: 30
                        Layout.alignment: Qt.AlignVCenter
                        enabled: cameraSearchField.text.trim() !== ""

                        contentItem: Item {
                            Image {
                                anchors.centerIn: parent
                                width: 14
                                height: 14
                                sourceSize: Qt.size(width * 2, height * 2)
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                                mipmap: true
                                source: {
                                    var colorStr = !clearSearchButton.enabled ? Theme.svg(Theme.textDisabled) : (clearSearchButton.hovered ? Theme.svg(Theme.iconDanger) : Theme.svg(Theme.iconMuted));
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><line x1='18' y1='6' x2='6' y2='18'></line><line x1='6' y1='6' x2='18' y2='18'></line></svg>";
                                }
                            }
                        }

                        background: Rectangle {
                            color: !clearSearchButton.enabled ? "transparent" : (clearSearchButton.pressed ? Theme.bgPressed : (clearSearchButton.hovered ? Theme.dangerTint : Theme.bgSurface))
                            radius: 15
                            border.color: !clearSearchButton.enabled ? "transparent" : (clearSearchButton.hovered ? Theme.dangerHover : Theme.border)
                            border.width: 1
                        }

                        onClicked: {
                            cameraSearchField.text = "";
                            cameraSearchField.forceActiveFocus();
                        }

                        ToolTip.delay: Compact.toolTipDelay
                        ToolTip.timeout: Compact.toolTipTimeout
                        ToolTip.visible: clearSearchButton.hovered && clearSearchButton.enabled
                        ToolTip.text: qsTr("LNG_00162")
                    }
                }
                
                ScrollView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    
                    ColumnLayout {
                        width: parent.width - 15
                        spacing: 12
                        
                        Repeater {
                            model: recordersList
                            
                            delegate: ColumnLayout {
                                id: recorderGroup
                                Layout.fillWidth: true
                                spacing: 4
                                visible: hasMatchingCameras(recorderObj, cameraSearchField.text.trim().toLowerCase())
                                
                                property var recorderObj: modelData
                                property bool userExpanded: isRecorderInGrid(recorderObj.ip)
                                property bool userCollapsedDuringSearch: false
                                
                                property bool expanded: {
                                    var query = cameraSearchField.text.trim().toLowerCase();
                                    if (query !== "") {
                                        return hasMatchingCameras(recorderObj, query) && !userCollapsedDuringSearch;
                                    }
                                    return userExpanded;
                                }

                                onExpandedChanged: {
                                    if (expanded) {
                                        fetchRecorderMotionChannels(recorderObj);
                                    }
                                }

                                Component.onCompleted: {
                                    if (expanded) {
                                        fetchRecorderMotionChannels(recorderObj);
                                    }
                                }
                                
                                Connections {
                                    target: cameraSearchField
                                    function onTextChanged() {
                                        if (cameraSearchField.text.trim() === "") {
                                            recorderGroup.userCollapsedDuringSearch = false;
                                        }
                                    }
                                }
                                
                                // Recorder Section Header with Click to Expand/Collapse
                                Rectangle {
                                    id: headerRect
                                    Layout.fillWidth: true
                                    height: 28
                                    color: headerMouseArea.containsMouse ? Theme.bgHover : Theme.bgSurface
                                    border.color: headerMouseArea.containsMouse ? Theme.borderHover : Theme.border
                                    border.width: 1
                                    radius: 4

                                    readonly property var retData: rootWindow.recorderRetentionCache[recorderObj.ip]
                                    readonly property bool hasRetention: !!(retData && retData.earliestMs > 0)

                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 8
                                        anchors.rightMargin: 6
                                        spacing: 6

                                        Text {
                                            text: recorderGroup.expanded ? "▼" : "▶"
                                            color: headerMouseArea.containsMouse ? Theme.accent : Theme.textMuted
                                            font.pixelSize: 10
                                            Layout.alignment: Qt.AlignVCenter
                                        }

                                        Text {
                                            text: (recorderObj.name ? recorderObj.name : recorderObj.ip) + " (" + recorderObj.ip + ")"
                                            color: headerMouseArea.containsMouse ? Theme.textPrimary : Theme.textSecondary
                                            font.bold: true
                                            font.pixelSize: 11
                                            elide: Text.ElideRight
                                            Layout.fillWidth: true
                                            Layout.alignment: Qt.AlignVCenter
                                        }

                                        Rectangle {
                                            visible: headerRect.hasRetention
                                            implicitWidth: retRow.implicitWidth + 10
                                            implicitHeight: 18
                                            radius: 4
                                            color: Theme.badgeChipAccentBg
                                            border.color: Theme.badgeChipAccentBorder
                                            border.width: 1
                                            Layout.alignment: Qt.AlignVCenter

                                            Row {
                                                id: retRow
                                                anchors.centerIn: parent
                                                spacing: 4

                                                Image {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    width: 10
                                                    height: 10
                                                    sourceSize: Qt.size(width * 2, height * 2)
                                                    smooth: true
                                                    mipmap: true
                                                    source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='10'></circle><polyline points='12 6 12 12 16 14'></polyline></svg>"
                                                }

                                                Text {
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    text: headerRect.hasRetention ? formatCompactRetention(headerRect.retData.earliestMs) : ""
                                                    color: Theme.accent
                                                    font.pixelSize: 9
                                                    font.bold: true
                                                }
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: headerMouseArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: {
                                            var query = cameraSearchField.text.trim().toLowerCase();
                                            if (query !== "") {
                                                recorderGroup.userCollapsedDuringSearch = !recorderGroup.userCollapsedDuringSearch;
                                            } else {
                                                recorderGroup.userExpanded = !recorderGroup.userExpanded;
                                            }
                                        }

                                        ToolTip.delay: Compact.toolTipDelay
                                        ToolTip.timeout: Compact.toolTipTimeout
                                        ToolTip.visible: headerMouseArea.containsMouse && headerRect.hasRetention
                                        ToolTip.text: headerRect.hasRetention ? qsTr("LNG_00739").arg(formatRetentionText(headerRect.retData.earliestMs)) : ""
                                    }
                                }
                                
                                // Camera items for this recorder
                                Repeater {
                                    model: recorderGroup.recorderObj.cameras || []
                                    
                                    delegate: Rectangle {
                                        Layout.fillWidth: true
                                        visible: recorderGroup.expanded && cameraMatches(modelData, cameraSearchField.text.trim().toLowerCase(), recorderGroup.recorderObj)
                                        height: visible ? 62 : 0
                                        color: itemMouseArea.containsMouse ? Theme.bgHover : "transparent"
                                        radius: 4
                                        
                                        property var parentRecorder: recorderGroup.recorderObj
                                        
                                        MouseArea {
                                            id: itemMouseArea
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            acceptedButtons: Qt.LeftButton
                                            preventStealing: true
                                            cursorShape: (archiveDrag.active && archiveDrag.mode === "sidebar")
                                                         ? Qt.ClosedHandCursor
                                                         : (containsMouse ? Qt.OpenHandCursor : Qt.ArrowCursor)

                                            property real pressX: 0
                                            property real pressY: 0
                                            property bool dragCandidate: false

                                            onPressed: {
                                                archiveDrag.reset();
                                                pressX = mouse.x;
                                                pressY = mouse.y;
                                                dragCandidate = true;
                                            }

                                            onPositionChanged: {
                                                if (dragCandidate && !archiveDrag.active && (mouse.buttons & Qt.LeftButton)) {
                                                    var dx = mouse.x - pressX;
                                                    var dy = mouse.y - pressY;
                                                    if (dx * dx + dy * dy >= 10 * 10) {
                                                        archiveDrag.active = true;
                                                        archiveDrag.mode = "sidebar";
                                                        archiveDrag.sourceIndex = -1;
                                                        archiveDrag.sourceRecorder = parentRecorder;
                                                        archiveDrag.sourceCamera = modelData;
                                                        archiveDrag.label = modelData.customName || modelData.name || ("CH " + modelData.channelId);
                                                    }
                                                }
                                                if (archiveDrag.active && archiveDrag.mode === "sidebar" && playbackWindow.contentItem) {
                                                    var pt = itemMouseArea.mapToItem(playbackWindow.contentItem, mouse.x, mouse.y);
                                                    archiveDrag.pointerX = pt.x;
                                                    archiveDrag.pointerY = pt.y;
                                                    archiveDrag.targetIndex = playbackWindow.findGridSlotAt(pt.x, pt.y);
                                                }
                                            }

                                            onReleased: {
                                                var didDrag = archiveDrag.active && archiveDrag.mode === "sidebar";
                                                var rec = archiveDrag.sourceRecorder;
                                                var cam = archiveDrag.sourceCamera;
                                                var dst = archiveDrag.targetIndex;
                                                dragCandidate = false;
                                                if (didDrag) {
                                                    archiveDrag.reset();
                                                    if (dst >= 0 && rec && cam) {
                                                        playbackWindow.addCameraToSlot(rec, cam, dst);
                                                    }
                                                }
                                            }

                                            onCanceled: {
                                                dragCandidate = false;
                                                if (archiveDrag.mode === "sidebar") {
                                                    archiveDrag.reset();
                                                }
                                            }
                                        }
                                        
                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.margins: 4
                                            spacing: 8
                                            
                                            // Thumbnail wrapper
                                            Rectangle {
                                                width: 96
                                                height: 54
                                                color: Theme.bgCanvas
                                                radius: 3
                                                clip: true
                                                
                                                Image {
                                                    anchors.fill: parent
                                                    source: "image://thumbnail/" + parentRecorder.ip + "_" + modelData.channelId
                                                    fillMode: Image.PreserveAspectCrop
                                                    opacity: status === Image.Ready ? 1.0 : 0.2
                                                }
                                                
                                                Rectangle {
                                                    anchors.fill: parent
                                                    color: Theme.rgba(Theme.accent, 0.20)
                                                    visible: isCameraInGrid(parentRecorder.ip, modelData.channelId)
                                                    border.color: Theme.accent
                                                    border.width: 1
                                                    radius: 3
                                                }
                                            }
                                            
                                            ColumnLayout {
                                                Layout.fillWidth: true
                                                spacing: 2
                                                                                   Text {
                                                     text: modelData.customName || modelData.name || ("Kamera " + modelData.channelId)
                                                     color: isCameraInGrid(parentRecorder.ip, modelData.channelId) ? Theme.accent : Theme.textPrimary
                                                     font.pixelSize: 11
                                                     font.bold: isCameraInGrid(parentRecorder.ip, modelData.channelId)
                                                     wrapMode: Text.Wrap
                                                     maximumLineCount: 2
                                                     elide: Text.ElideRight
                                                     Layout.fillWidth: true
                                                 }
                                                 
                                                 RowLayout {
                                                     spacing: 5

                                                     Text {
                                                         text: "CH " + (modelData.channelId < 10 ? "0" + modelData.channelId : modelData.channelId)
                                                         color: Theme.textMuted
                                                         font.pixelSize: 9
                                                         Layout.alignment: Qt.AlignVCenter
                                                     }

                                                     Rectangle {
                                                         readonly property string motionStatus: rootWindow.motionChannelStatusCache[parentRecorder.ip + "_" + modelData.channelId] || ""
                                                         visible: motionStatus === "enabled" || motionStatus === "ok"
                                                         implicitWidth: 16
                                                         implicitHeight: 14
                                                         radius: 3
                                                         color: Theme.warnTint
                                                         border.color: Theme.warnBorder
                                                         border.width: 1
                                                         Layout.alignment: Qt.AlignVCenter

                                                         Image {
                                                             anchors.centerIn: parent
                                                             width: 10
                                                             height: 10
                                                             sourceSize: Qt.size(width * 2, height * 2)
                                                             smooth: true
                                                             mipmap: true
                                                             source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.warnHover) + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='5' r='2'></circle><path d='m9 20 2-6 3 2 2 4'></path><path d='M7 11l4-2 3 2 3-2'></path><path d='M3 7c1-1.5 2.5-1.5 3.5 0'></path><path d='M17.5 7c1-1.5 2.5-1.5 3.5 0'></path></svg>"
                                                         }

                                                         MouseArea {
                                                             id: motionBadgeHover
                                                             anchors.fill: parent
                                                             hoverEnabled: true
                                                             acceptedButtons: Qt.NoButton

                                                             ToolTip.delay: Compact.toolTipDelay
                                                             ToolTip.timeout: Compact.toolTipTimeout
                                                             ToolTip.visible: motionBadgeHover.containsMouse
                                                             ToolTip.text: qsTr("LNG_00738")
                                                         }
                                                     }
                                                 }
                                             }

                                             // Dedicated "+" button to add camera to selected viewport in the grid
                                             Button {
                                                 id: addButton
                                                 Layout.preferredWidth: 28
                                                 Layout.preferredHeight: 28
                                                 Layout.alignment: Qt.AlignVCenter
                                                 Layout.rightMargin: 6

                                                 contentItem: Item {
                                                     Image {
                                                         anchors.centerIn: parent
                                                         width: 15
                                                         height: 15
                                                         sourceSize: Qt.size(width * 2, height * 2)
                                                         fillMode: Image.PreserveAspectFit
                                                         smooth: true
                                                         mipmap: true
                                                         source: {
                                                             var colorStr = addButton.hovered ? Theme.svg(Theme.badgeChipOkText) : Theme.svg(Theme.iconMuted);
                                                             return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><line x1='12' y1='5' x2='12' y2='19'></line><line x1='5' y1='12' x2='19' y2='12'></line></svg>";
                                                         }
                                                     }
                                                 }

                                                 background: Rectangle {
                                                     color: addButton.pressed ? Theme.bgPressed : (addButton.hovered ? Theme.bgHover : Theme.bgSurface)
                                                     radius: 6
                                                     border.color: addButton.hovered ? Theme.okBorder : Theme.border
                                                     border.width: 1
                                                 }

                                                 onClicked: {
                                                     addCameraToGrid(parentRecorder, modelData);
                                                 }

                                                 ToolTip.delay: Compact.toolTipDelay
                                                 ToolTip.timeout: Compact.toolTipTimeout
                                                 ToolTip.visible: addButton.hovered
                                                 ToolTip.text: qsTr("LNG_00068")
                                             }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }

        // Right Area: Grid of Players & Controls
        Item {
            id: rightArea
            Layout.fillWidth: true
            Layout.fillHeight: true

            // Video Grid Area
            Rectangle {
                id: videoGridWrapper
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                color: Theme.bgWindow
                
                Item {
                    id: videoContainer
                    anchors.fill: parent
                    clip: true

                    GridLayout {
                        id: playerGrid
                        anchors.fill: parent
                        anchors.margins: 4
                        columns: gridLayoutColumns
                        rows: gridLayoutRows
                        rowSpacing: 4
                        columnSpacing: 4
                        
                        Repeater {
                            id: gridRepeater
                            model: gridLayoutColumns * gridLayoutRows
                            
                            delegate: Rectangle {
                                id: tileContainer
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                color: slotData ? Theme.bgCanvas : Theme.bgEmptyCanvas
                                border.color: slotData ? playbackWindow.getSlotColor(index) : ((index === selectedPlayerIndex) ? Theme.accent : Theme.border)
                                border.width: slotData ? 1 : ((index === selectedPlayerIndex) ? 1 : 0)
                                z: fullScreen ? 100 : 1
                                
                                property bool isDestroying: false
                                Component.onDestruction: isDestroying = true
                                
                                readonly property var slotData: (index >= 0 && index < activePlayersList.length) ? activePlayersList[index] : null
                                onSlotDataChanged: {
                                    if (!slotData) {
                                        if (playerItem) {
                                            playerItem.lastPlayedKey = "";
                                        }
                                        isOneToOne = false;
                                        isZoomed = false;
                                        isZoomSelectionMode = false;
                                        userMuted = false;
                                    }
                                }
                                property alias playerInstance: playerItem
                                property bool isSelected: index === selectedPlayerIndex
                                property bool userMuted: false
                                readonly property bool isAudible: {
                                    if (typeof generalSettings !== "undefined" && generalSettings.disableAudio) {
                                        return false;
                                    }
                                    // Jeśli jest powiększenie pełnoekranowe, dźwięk ma tylko powiększona kamera
                                    if (fullScreenPlayerIndex !== -1) {
                                        return fullScreen;
                                    }
                                    // Jeśli jesteśmy w siatce 1x1, jedyna kamera automatycznie odtwarza dźwięk i sterowanie głośnością
                                    if (gridLayoutColumns === 1 && gridLayoutRows === 1) {
                                        return true;
                                    }
                                    // Jeśli siatka jest większa (np. 2x2), dźwięk odtwarza i sterowanie ma tylko aktualnie zaznaczona kamera
                                    return isSelected;
                                }
                                
                                property bool isOneToOne: false
                                property real oneToOneX: 0
                                property real oneToOneY: 0
                                property bool isZoomed: false
                                property bool isZoomSelectionMode: false
                                property real zoomX: 0
                                property real zoomY: 0
                                property real zoomWidth: 1.0
                                property real zoomHeight: 1.0
                                property bool fullScreen: index === fullScreenPlayerIndex && slotData !== null
                                readonly property real bottomOverlap: (fullScreen || (Math.floor(index / gridLayoutColumns) === gridLayoutRows - 1)) ? Math.max(0, rightArea.height - bottomPanel.y) : 0

                                onIsOneToOneChanged: {
                                    if (isOneToOne) {
                                        var videoW = (playerItem && playerItem.videoWidth > 0) ? playerItem.videoWidth : videoWrapper.width;
                                        var videoH = (playerItem && playerItem.videoHeight > 0) ? playerItem.videoHeight : videoWrapper.height;
                                        oneToOneX = Math.min(0, (videoWrapper.width - videoW) / 2);
                                        oneToOneY = Math.min(0, (videoWrapper.height - videoH) / 2);
                                    } else {
                                        oneToOneX = 0;
                                        oneToOneY = 0;
                                    }
                                }

                                Item {
                                    id: tileContent
                                    width: parent.width
                                    height: parent.height

                                    states: [
                                        State {
                                            name: "fullScreen"
                                            when: tileContainer.fullScreen

                                            PropertyChanges {
                                                target: tileContent
                                                x: -tileContainer.x
                                                y: -tileContainer.y
                                                width: playerGrid.width
                                                height: playerGrid.height
                                                z: 100
                                            }
                                        }
                                    ]

                                    transitions: [
                                        Transition {
                                            enabled: typeof rootWindow !== "undefined" && rootWindow.viewSettings ? !rootWindow.viewSettings.disableViewportZoomAnimation : true
                                            ParallelAnimation {
                                                PropertyAnimation {
                                                    properties: "x, y, width, height"
                                                    easing.type: Easing.OutQuad
                                                    duration: 200
                                                }
                                            }
                                        }
                                    ]
                                
                                MouseArea {
                                    id: tileMouseArea
                                    anchors.fill: parent
                                    acceptedButtons: Qt.LeftButton
                                    enabled: !tileContainer.isZoomSelectionMode
                                    preventStealing: archiveDrag.active && archiveDrag.mode === "viewport" && archiveDrag.sourceIndex === index
                                    cursorShape: (archiveDrag.active && archiveDrag.mode === "viewport" && archiveDrag.sourceIndex === index)
                                                 ? Qt.ClosedHandCursor
                                                 : Qt.ArrowCursor

                                    property real pressX: 0
                                    property real pressY: 0
                                    property bool dragCandidate: false
                                    property bool suppressDrag: false

                                    onPressed: {
                                        archiveDrag.reset();
                                        pressX = mouse.x;
                                        pressY = mouse.y;
                                        suppressDrag = false;
                                        dragCandidate = (slotData !== null
                                                         && !tileContainer.fullScreen
                                                         && fullScreenPlayerIndex < 0
                                                         && (gridLayoutColumns > 1 || gridLayoutRows > 1)
                                                         && !tileContainer.isZoomSelectionMode);
                                    }

                                    onPositionChanged: {
                                        if (!suppressDrag && dragCandidate && !archiveDrag.active && (mouse.buttons & Qt.LeftButton)) {
                                            var dx = mouse.x - pressX;
                                            var dy = mouse.y - pressY;
                                            if (dx * dx + dy * dy >= 15 * 15) {
                                                archiveDrag.active = true;
                                                archiveDrag.mode = "viewport";
                                                archiveDrag.sourceIndex = index;
                                                archiveDrag.targetIndex = index;
                                                archiveDrag.sourceRecorder = null;
                                                archiveDrag.sourceCamera = null;
                                                archiveDrag.label = slotData ? (slotData.cameraName || ("CH " + slotData.channelId)) : ("#" + (index + 1));
                                            }
                                        }
                                        if (archiveDrag.active && archiveDrag.mode === "viewport" && archiveDrag.sourceIndex === index && playbackWindow.contentItem) {
                                            var pt = tileMouseArea.mapToItem(playbackWindow.contentItem, mouse.x, mouse.y);
                                            archiveDrag.pointerX = pt.x;
                                            archiveDrag.pointerY = pt.y;
                                            archiveDrag.targetIndex = playbackWindow.findGridSlotAt(pt.x, pt.y);
                                        }
                                    }

                                    onReleased: {
                                        var didDrag = archiveDrag.active && archiveDrag.mode === "viewport" && archiveDrag.sourceIndex === index;
                                        var src = archiveDrag.sourceIndex;
                                        var dst = archiveDrag.targetIndex;
                                        dragCandidate = false;
                                        suppressDrag = false;
                                        if (didDrag) {
                                            archiveDrag.reset();
                                            if (dst >= 0 && dst !== src) {
                                                playbackWindow.swapArchiveViewports(src, dst);
                                            }
                                        } else {
                                            selectedPlayerIndex = index;
                                        }
                                    }

                                    onCanceled: {
                                        dragCandidate = false;
                                        suppressDrag = false;
                                        if (archiveDrag.mode === "viewport" && archiveDrag.sourceIndex === index) {
                                            archiveDrag.reset();
                                        }
                                    }

                                    onDoubleClicked: {
                                        dragCandidate = false;
                                        suppressDrag = true;
                                        archiveDrag.reset();
                                        selectedPlayerIndex = index;
                                        if (slotData !== null) {
                                            if (fullScreenPlayerIndex === index) {
                                                fullScreenPlayerIndex = -1;
                                            } else {
                                                fullScreenPlayerIndex = index;
                                            }
                                        }
                                    }
                                }
                                
                                Item {
                                    id: videoWrapper
                                    anchors.fill: parent
                                    anchors.margins: 1
                                    clip: true
                                    visible: slotData !== null
                                    
                                    HikvisionArchivePlayer {
                                        id: playerItem
                                        x: tileContainer.isOneToOne ? tileContainer.oneToOneX : (tileContainer.isZoomed ? -tileContainer.zoomX * width : 0)
                                        y: tileContainer.isOneToOne ? tileContainer.oneToOneY : (tileContainer.isZoomed ? -tileContainer.zoomY * height : 0)
                                        width: tileContainer.isOneToOne ? ((playerItem.videoWidth > 0) ? playerItem.videoWidth : videoWrapper.width) : (videoWrapper.width / Math.max(0.001, tileContainer.zoomWidth))
                                        height: tileContainer.isOneToOne ? ((playerItem.videoHeight > 0) ? playerItem.videoHeight : videoWrapper.height) : (videoWrapper.height / Math.max(0.001, tileContainer.zoomHeight))
                                        recorderIp: slotData ? slotData.ip : ""
                                        username: slotData ? slotData.username : ""
                                        password: slotData ? slotData.password : ""
                                        streamKey: (slotData && typeof rootWindow !== "undefined" && rootWindow && rootWindow.getRecorderStreamKey) ? rootWindow.getRecorderStreamKey(slotData.ip) : ""
                                        channelId: slotData ? slotData.channelId : 1
                                        port: slotData ? (slotData.port || 8000) : 8000
                                        muted: !tileContainer.isAudible || tileContainer.userMuted
                                         playerStatusMessage: {
                                              if (typeof tileContainer === "undefined" || !tileContainer || tileContainer.isDestroying || !tileContainer.slotData || recorderIp === "") {
                                                  return "";
                                              }
                                              var cacheKey = recorderIp + "_" + channelId + "_" + getDateKey(currentDate);
                                              if (playerItem.sdkLoginFailed || playbackWindow.activePlayersSearchFailed[cacheKey] === true) {
                                                  return qsTr("LNG_00725");
                                              }
                                              var seekKey = recorderIp + "_" + channelId;
                                              if (playbackWindow.pendingInitialSeek[seekKey] === true) {
                                                  return qsTr("LNG_00161");
                                              }
                                              if (playerItem.isPlaying) {
                                                  return qsTr("LNG_00159");
                                              }
                                              if (playbackWindow.activePlayersFetching[cacheKey] === true ||
                                                  rootWindow.playbackSegmentsCache[cacheKey] === undefined) {
                                                  return qsTr("LNG_00160");
                                              }
                                              var segments = rootWindow.playbackSegmentsCache[cacheKey] || [];
                                              var camClockOffsetMs = playbackWindow.getRecorderClockOffsetMs(recorderIp);
                                              for (var i = 0; i < segments.length; i++) {
                                                  if (playheadTimeMs >= (segments[i].startTime + camClockOffsetMs - 5000) &&
                                                      playheadTimeMs <= (segments[i].endTime + camClockOffsetMs + 5000)) {
                                                      return qsTr("LNG_00159");
                                                  }
                                              }
                                              return qsTr("LNG_00158");
                                          }
                                         playerStatusIsError: {
                                              if (typeof tileContainer === "undefined" || !tileContainer || tileContainer.isDestroying || !tileContainer.slotData || recorderIp === "") {
                                                  return false;
                                              }
                                              var cacheKey = recorderIp + "_" + channelId + "_" + getDateKey(currentDate);
                                              if (playerItem.sdkLoginFailed || playbackWindow.activePlayersSearchFailed[cacheKey] === true) {
                                                  return true;
                                              }
                                              var seekKey = recorderIp + "_" + channelId;
                                              if (playbackWindow.pendingInitialSeek[seekKey] === true || playerItem.isPlaying) {
                                                  return false;
                                              }
                                              if (playbackWindow.activePlayersFetching[cacheKey] === true ||
                                                  rootWindow.playbackSegmentsCache[cacheKey] === undefined) {
                                                  return false;
                                              }
                                              var segments = rootWindow.playbackSegmentsCache[cacheKey] || [];
                                              var camClockOffsetMs = playbackWindow.getRecorderClockOffsetMs(recorderIp);
                                              for (var i = 0; i < segments.length; i++) {
                                                  if (playheadTimeMs >= (segments[i].startTime + camClockOffsetMs - 5000) &&
                                                      playheadTimeMs <= (segments[i].endTime + camClockOffsetMs + 5000)) {
                                                      return false;
                                                  }
                                              }
                                              return true;
                                          }
                                        
                                        property string lastPlayedKey: ""
                                         
                                         function forcePlayAtTime(targetTime) {
                                             if (typeof tileContainer === "undefined" || !tileContainer || tileContainer.isDestroying || !tileContainer.slotData || recorderIp === "" || username === "" || password === "") {
                                                 return;
                                             }
                                             var currentKey = recorderIp + ":" + port + ":" + channelId;
                                             lastPlayedKey = currentKey;
                                             var nvrTargetTime = new Date(targetTime.getTime() - playbackWindow.getRecorderClockOffsetMs(recorderIp));
                                             playerItem.playAtTime(nvrTargetTime);
                                             playerItem.setPlaybackSpeed(playbackSpeed);
                                         }
                                         
                                         function checkAndPlay() {
                                             if (typeof tileContainer === "undefined" || !tileContainer || tileContainer.isDestroying || !tileContainer.slotData || recorderIp === "" || username === "" || password === "") {
                                                 lastPlayedKey = "";
                                                 return;
                                             }
                                             var seekKey = recorderIp + "_" + channelId;
                                             if (pendingInitialSeek[seekKey] === true) {
                                                 // Don't play yet, wait until initial seek is resolved!
                                                 return;
                                             }
                                             var currentKey = recorderIp + ":" + port + ":" + channelId;
                                             if (lastPlayedKey === currentKey) {
                                                 return;
                                             }
                                             lastPlayedKey = currentKey;
                                             
                                             var targetTime = new Date(playheadTimeMs - playbackWindow.getRecorderClockOffsetMs(recorderIp))
                                             playerItem.playAtTime(targetTime)
                                             playerItem.setPlaybackSpeed(playbackSpeed)
                                             if (!playbackWindow.isPlaying) {
                                                 playerItem.pause();
                                             }
                                         }
                                        
                                        onRecorderIpChanged: Qt.callLater(checkAndPlay)
                                        onUsernameChanged: Qt.callLater(checkAndPlay)
                                        onPasswordChanged: Qt.callLater(checkAndPlay)
                                        onPortChanged: Qt.callLater(checkAndPlay)
                                        onChannelIdChanged: Qt.callLater(checkAndPlay)
                                        
                                        onVideoWidthChanged: {
                                            if (tileContainer.isOneToOne) {
                                                tileContainer.oneToOneX = Math.min(0, (videoWrapper.width - playerItem.videoWidth) / 2);
                                            }
                                        }
                                        onVideoHeightChanged: {
                                            if (tileContainer.isOneToOne) {
                                                tileContainer.oneToOneY = Math.min(0, (videoWrapper.height - playerItem.videoHeight) / 2);
                                            }
                                        }
                                        
                                        Component.onCompleted: {
                                            Qt.callLater(checkAndPlay);
                                        }
                                        
                                        onPlayingChanged: {
                                            if (isSelected) {
                                                playbackWindow.isPlaying = playerItem.isPlaying
                                            }
                                        }
                                    }

                                    // Zoom MouseArea
                                    MouseArea {
                                        id: zoomMouseArea
                                        anchors.fill: parent
                                        enabled: tileContainer.isZoomSelectionMode
                                        hoverEnabled: true
                                        cursorShape: Qt.CrossCursor

                                        property real startX: 0
                                        property real startY: 0
                                        property real currentX: 0
                                        property real currentY: 0
                                        property bool isDragging: false

                                        onPressed: {
                                            startX = mouse.x;
                                            startY = mouse.y;
                                            currentX = mouse.x;
                                            currentY = mouse.y;
                                            isDragging = true;
                                        }

                                        onPositionChanged: {
                                            if (isDragging) {
                                                var mx = Math.max(0, Math.min(mouse.x, parent.width));
                                                var my = Math.max(0, Math.min(mouse.y, parent.height));

                                                if (mouse.modifiers & Qt.ShiftModifier && parent.height > 0) {
                                                    var dx = mx - startX;
                                                    var dy = my - startY;
                                                    var w = Math.abs(dx);
                                                    var h = Math.abs(dy);
                                                    var ratio = parent.width / parent.height;

                                                    if (h > 0) {
                                                        if (w / ratio > h) {
                                                            h = w / ratio;
                                                        } else {
                                                            w = h * ratio;
                                                        }

                                                        var targetX = startX + (dx >= 0 ? w : -w);
                                                        var targetY = startY + (dy >= 0 ? h : -h);

                                                        if (targetX < 0 || targetX > parent.width || targetY < 0 || targetY > parent.height) {
                                                            var maxW = dx >= 0 ? parent.width - startX : startX;
                                                            var maxH = dy >= 0 ? parent.height - startY : startY;

                                                            var scaleX = w > 0 ? maxW / w : 1.0;
                                                            var scaleY = h > 0 ? maxH / h : 1.0;
                                                            var scale = Math.min(scaleX, scaleY);

                                                            w *= scale;
                                                            h *= scale;
                                                            targetX = startX + (dx >= 0 ? w : -w);
                                                            targetY = startY + (dy >= 0 ? h : -h);
                                                        }

                                                        mx = targetX;
                                                        my = targetY;
                                                    }
                                                }
                                                currentX = mx;
                                                currentY = my;
                                            }
                                        }

                                        onReleased: {
                                            if (isDragging) {
                                                isDragging = false;
                                                var x1 = Math.min(startX, currentX);
                                                var y1 = Math.min(startY, currentY);
                                                var w = Math.abs(startX - currentX);
                                                var h = Math.abs(startY - currentY);

                                                if (w > 10 && h > 10) {
                                                    tileContainer.zoomX = x1 / parent.width;
                                                    tileContainer.zoomY = y1 / parent.height;
                                                    tileContainer.zoomWidth = w / parent.width;
                                                    tileContainer.zoomHeight = h / parent.height;
                                                    tileContainer.isZoomed = true;
                                                }
                                                tileContainer.isZoomSelectionMode = false;
                                            }
                                        }
                                    }

                                    // Selection rectangle
                                    Rectangle {
                                        id: selectionRect
                                        visible: zoomMouseArea.isDragging
                                        x: Math.min(zoomMouseArea.startX, zoomMouseArea.currentX)
                                        y: Math.min(zoomMouseArea.startY, zoomMouseArea.currentY)
                                        width: Math.abs(zoomMouseArea.startX - zoomMouseArea.currentX)
                                        height: Math.abs(zoomMouseArea.startY - zoomMouseArea.currentY)
                                        color: Theme.rgba(Theme.accent, 0.20)
                                        border.color: Theme.accent
                                        border.width: 1
                                    }

                                    // Middle-drag MouseArea for panning in 1:1 mode and zoom mode
                                    MouseArea {
                                        id: middleDragMouseArea
                                        anchors.fill: parent
                                        acceptedButtons: Qt.MiddleButton
                                        enabled: tileContainer.isOneToOne || tileContainer.isZoomed
                                        cursorShape: containsPress ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                                        property real lastX: 0
                                        property real lastY: 0

                                        onPressed: {
                                            lastX = mouse.x;
                                            lastY = mouse.y;
                                        }

                                        onPositionChanged: {
                                            if (pressed) {
                                                var dx = mouse.x - lastX;
                                                var dy = mouse.y - lastY;

                                                if (tileContainer.isOneToOne) {
                                                    var videoW = playerItem.videoWidth > 0 ? playerItem.videoWidth : videoWrapper.width;
                                                    var videoH = playerItem.videoHeight > 0 ? playerItem.videoHeight : videoWrapper.height;

                                                    tileContainer.oneToOneX = Math.min(0, Math.max(videoWrapper.width - videoW, tileContainer.oneToOneX + dx));
                                                    tileContainer.oneToOneY = Math.min(0, Math.max(videoWrapper.height - videoH, tileContainer.oneToOneY + dy));
                                                } else if (tileContainer.isZoomed && parent.width > 0 && parent.height > 0) {
                                                    var dZoomX = (dx / parent.width) * tileContainer.zoomWidth;
                                                    var dZoomY = (dy / parent.height) * tileContainer.zoomHeight;

                                                    tileContainer.zoomX = Math.max(0, Math.min(1.0 - tileContainer.zoomWidth, tileContainer.zoomX - dZoomX));
                                                    tileContainer.zoomY = Math.max(0, Math.min(1.0 - tileContainer.zoomHeight, tileContainer.zoomY - dZoomY));
                                                }

                                                lastX = mouse.x;
                                                lastY = mouse.y;
                                            }
                                        }
                                    }

                                    Item {
                                        id: playerHoverArea
                                        property bool isHovered: false
                                        function updateHoverState() {
                                             isHovered = playerHoverAreaMouseArea.containsMouse ||
                                                         snapshotMouseAreaBtn.containsMouse ||
                                                         oneToOneMouseAreaBtn.containsMouse ||
                                                         zoomMouseAreaBtn.containsMouse ||
                                                         fullScreenMouseAreaBtn.containsMouse ||
                                                         closeViewportMouseAreaBtn.containsMouse ||
                                                         (volumeControl.visible && (muteMouseArea.containsMouse || sliderMouseArea.containsMouse || maxVolMouseArea.containsMouse || volumeSlider.pressed));
                                         }
                                        Component.onCompleted: updateHoverState()
                                        Connections {
                                            target: playerHoverAreaMouseArea
                                            function onContainsMouseChanged() { playerHoverArea.updateHoverState() }
                                        }
                                        Connections {
                                            target: snapshotMouseAreaBtn
                                            function onContainsMouseChanged() { playerHoverArea.updateHoverState() }
                                        }
                                        Connections {
                                            target: oneToOneMouseAreaBtn
                                            function onContainsMouseChanged() { playerHoverArea.updateHoverState() }
                                        }
                                        Connections {
                                            target: zoomMouseAreaBtn
                                            function onContainsMouseChanged() { playerHoverArea.updateHoverState() }
                                        }
                                        Connections {
                                            target: fullScreenMouseAreaBtn
                                            function onContainsMouseChanged() { playerHoverArea.updateHoverState() }
                                        }
                                        Connections {
                                            target: closeViewportMouseAreaBtn
                                            function onContainsMouseChanged() { playerHoverArea.updateHoverState() }
                                        }
                                        Connections {
                                            target: tileContainer
                                            function onVisibleChanged() { playerHoverArea.updateHoverState() }
                                        }
                                        Connections {
                                            target: muteMouseArea
                                            function onContainsMouseChanged() { playerHoverArea.updateHoverState() }
                                        }
                                        Connections {
                                            target: sliderMouseArea
                                            function onContainsMouseChanged() { playerHoverArea.updateHoverState() }
                                        }
                                        Connections {
                                            target: maxVolMouseArea
                                            function onContainsMouseChanged() { playerHoverArea.updateHoverState() }
                                        }
                                        Connections {
                                            target: volumeSlider
                                            function onPressedChanged() { playerHoverArea.updateHoverState() }
                                        }
                                    }

                                    MouseArea {
                                        id: playerHoverAreaMouseArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        acceptedButtons: Qt.NoButton
                                    }

                                    // Unified segmented action bar overlay on the bottom right
                                    Row {
                                        anchors {
                                            right: parent.right
                                            bottom: parent.bottom
                                            rightMargin: 6
                                            bottomMargin: bottomOverlap + 6
                                        }
                                        spacing: 6
                                        z: 10
                                        visible: slotData !== null

                                        Rectangle {
                                            id: volumeControl
                                            height: 28
                                            width: volumeRow.implicitWidth + 8
                                            radius: 6
                                            color: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.actionBarBgColor) ? rootWindow.actionBarBgColor() : Theme.bgPressed
                                            border.color: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.actionBarBorderColor) ? rootWindow.actionBarBorderColor() : Theme.rgba(Theme.border, 0.60)
                                            border.width: Theme.osdBorderWidth
                                            visible: tileContainer.isAudible

                                            Row {
                                                id: volumeRow
                                                anchors.centerIn: parent
                                                spacing: 4
                                                height: 26

                                                Control {
                                                    id: muteButton
                                                    implicitWidth: 26
                                                    implicitHeight: 26
                                                    padding: 5

                                                    background: Item {
                                                        Rectangle {
                                                            anchors.fill: parent
                                                            anchors.margins: 1
                                                            radius: 4
                                                            color: muteMouseArea.pressed ? Theme.rgba(Theme.danger, 0.33) : (muteMouseArea.containsMouse ? "#38ef4444" : "transparent")
                                                            Behavior on color { ColorAnimation { duration: 110 } }
                                                        }
                                                    }

                                                    contentItem: Image {
                                                        sourceSize: Qt.size(32, 32)
                                                        fillMode: Image.PreserveAspectFit
                                                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconDanger) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polygon points='11 5 6 9 2 9 2 15 6 15 11 19 11 5'></polygon><line x1='23' y1='9' x2='17' y2='15'></line><line x1='17' y1='9' x2='23' y2='15'></line></svg>"
                                                    }

                                                    MouseArea {
                                                        id: muteMouseArea
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        cursorShape: Qt.PointingHandCursor
                                                        onClicked: {
                                                            tileContainer.userMuted = true;
                                                            playerItem.volume = 0.0;
                                                        }
                                                    }

                                                    ToolTip.delay: 500
                                                    ToolTip.timeout: 5000
                                                    ToolTip.visible: muteMouseArea.containsMouse
                                                    ToolTip.text: qsTr("LNG_00106")
                                                }

                                                Slider {
                                                    id: volumeSlider
                                                    width: 106
                                                    height: 26
                                                    padding: 0
                                                    from: 0.0
                                                    to: 1.0
                                                    value: playerItem.volume
                                                    onMoved: {
                                                        playerItem.volume = value;
                                                        if (value > 0.0) {
                                                            tileContainer.userMuted = false;
                                                        } else {
                                                            tileContainer.userMuted = true;
                                                        }
                                                    }

                                                    background: Rectangle {
                                                        x: volumeSlider.leftPadding
                                                        y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
                                                        implicitWidth: 106
                                                        implicitHeight: 4
                                                        width: volumeSlider.availableWidth
                                                        height: implicitHeight
                                                        radius: 2
                                                        color: Theme.bgSurface

                                                        Rectangle {
                                                            width: volumeSlider.visualPosition * parent.width
                                                            height: parent.height
                                                            color: Theme.accent
                                                            radius: 2
                                                            layer.enabled: true
                                                            layer.effect: Glow {
                                                                radius: 4
                                                                samples: 8
                                                                color: Theme.accent
                                                                transparentBorder: true
                                                            }
                                                        }
                                                    }

                                                    handle: Rectangle {
                                                        x: volumeSlider.leftPadding + volumeSlider.visualPosition * (volumeSlider.availableWidth - width)
                                                        y: volumeSlider.topPadding + volumeSlider.availableHeight / 2 - height / 2
                                                        implicitWidth: 12
                                                        implicitHeight: 12
                                                        radius: 6
                                                        color: volumeSlider.pressed ? Theme.sliderHandlePressed : (sliderMouseArea.containsMouse ? Theme.sliderHandleHover : Theme.primary)
                                                        border.color: Theme.textPrimary
                                                        border.width: volumeSlider.pressed ? 2 : 1
                                                    }

                                                    MouseArea {
                                                        id: sliderMouseArea
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        acceptedButtons: Qt.NoButton
                                                    }
                                                }

                                                Control {
                                                    id: maxVolButton
                                                    implicitWidth: 26
                                                    implicitHeight: 26
                                                    padding: 5

                                                    background: Item {
                                                        Rectangle {
                                                            anchors.fill: parent
                                                            anchors.margins: 1
                                                            radius: 4
                                                            color: maxVolMouseArea.pressed ? Theme.rgba(Theme.accent, 0.33) : (maxVolMouseArea.containsMouse ? Theme.rgba(Theme.accent, 0.22) : "transparent")
                                                            Behavior on color { ColorAnimation { duration: 110 } }
                                                        }
                                                    }

                                                    contentItem: Image {
                                                        sourceSize: Qt.size(32, 32)
                                                        fillMode: Image.PreserveAspectFit
                                                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polygon points='11 5 6 9 2 9 2 15 6 15 11 19 11 5'></polygon><path d='M19.07 4.93a10 10 0 0 1 0 14.14M15.54 8.46a5 5 0 0 1 0 7.07'></path></svg>"
                                                    }

                                                    MouseArea {
                                                        id: maxVolMouseArea
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        cursorShape: Qt.PointingHandCursor
                                                        onClicked: {
                                                            tileContainer.userMuted = false;
                                                            playerItem.volume = 1.0;
                                                        }
                                                    }

                                                    ToolTip.delay: 500
                                                    ToolTip.timeout: 5000
                                                    ToolTip.visible: maxVolMouseArea.containsMouse
                                                    ToolTip.text: qsTr("LNG_00157")
                                                }
                                            }
                                        }

                                        Rectangle {
                                            id: archiveActionBarContainer
                                            height: 28
                                            width: archiveActionBarRow.implicitWidth + 2
                                            radius: 6
                                            color: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.actionBarBgColor) ? rootWindow.actionBarBgColor() : Theme.bgPressed
                                            border.color: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.actionBarBorderColor) ? rootWindow.actionBarBorderColor() : Theme.rgba(Theme.border, 0.60)
                                            border.width: Theme.osdBorderWidth

                                            Row {
                                                id: archiveActionBarRow
                                                anchors.centerIn: parent
                                                spacing: 0
                                                height: 26

                                                Control {
                                                    id: snapshotBadge

                                                    property bool isSavingSnapshot: false

                                                    Timer {
                                                        id: snapshotBadgeTimer
                                                        interval: 1000
                                                        onTriggered: snapshotBadge.isSavingSnapshot = false
                                                    }

                                                    implicitWidth: 30
                                                    implicitHeight: 26
                                                    padding: 5

                                                    background: Item {
                                                        Rectangle {
                                                            anchors.fill: parent
                                                            anchors.margins: 1
                                                            radius: 4
                                                            color: (snapshotBadge.isSavingSnapshot || snapshotMouseAreaBtn.pressed) ? Theme.rgba(Theme.primary, 0.33) :
                                                                (snapshotMouseAreaBtn.containsMouse ? "#38ff7a00" : "transparent")
                                                            Behavior on color { ColorAnimation { duration: 110 } }
                                                        }
                                                        Rectangle {
                                                            visible: snapshotBadge.isSavingSnapshot
                                                            anchors.left: parent.left
                                                            anchors.right: parent.right
                                                            anchors.bottom: parent.bottom
                                                            anchors.leftMargin: 5
                                                            anchors.rightMargin: 5
                                                            anchors.bottomMargin: 1
                                                            height: 2
                                                            radius: 1
                                                            color: Theme.primary
                                                        }
                                                    }

                                                    contentItem: Image {
                                                        sourceSize: Qt.size(32, 32)
                                                        fillMode: Image.PreserveAspectFit
                                                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" +
                                                            ((snapshotBadge.isSavingSnapshot || snapshotMouseAreaBtn.pressed) ? Theme.svg(Theme.iconPrimary) :
                                                             (snapshotMouseAreaBtn.containsMouse ? Theme.svg(Theme.iconWarn) : Theme.svg(Theme.osdTextMuted))) +
                                                            "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z'></path><circle cx='12' cy='13' r='4'></circle></svg>"
                                                    }

                                                    MouseArea {
                                                        id: snapshotMouseAreaBtn
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        cursorShape: Qt.PointingHandCursor
                                                        onClicked: {
                                                            var d = new Date();
                                                            var dateStr = Qt.formatDateTime(d, "yyyy-MM-dd_HH-mm-ss");
                                                            var nativeWidth = playerItem.videoWidth > 0 ? playerItem.videoWidth : 1920;
                                                            var nativeHeight = playerItem.videoHeight > 0 ? playerItem.videoHeight : 1080;

                                                            var rawCamName = slotData ? (slotData.cameraName + "_CH" + slotData.channelId) : "Camera";
                                                            rawCamName = rawCamName.replace(/\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}/g, "");
                                                            rawCamName = rawCamName.replace(/([0-9a-fA-F]{1,4}:){7,7}[0-9a-fA-F]{1,4}/g, "");
                                                            rawCamName = rawCamName.trim().replace(/^[_-\s]+|[_-\s]+$/g, "");
                                                            var camName = rawCamName.replace(/ /g, "_").replace(/[^a-zA-Z0-9_\-\.]/g, "");

                                                            var path = "";
                                                            if (typeof rootWindow !== "undefined" && rootWindow.generalSettings && rootWindow.generalSettings.snapshotPath !== "") {
                                                                path = Context.sanitizePlatformPath(rootWindow.generalSettings.snapshotPath, Context.defaultPicturesPath());
                                                            } else {
                                                                path = Context.defaultPicturesPath();
                                                            }
                                                            Context.mkpath(path);
                                                            path = path + "/" + camName + "_ARCHIVE_" + dateStr + ".jpg";

                                                            snapshotBadge.isSavingSnapshot = true;
                                                            snapshotBadgeTimer.restart();

                                                            var saved = playerItem.saveCurrentFrame(path);
                                                            if (saved) {
                                                                console.log("Saved full frame snapshot directly to", path);
                                                                showSnapshotSaved(path);
                                                            } else {
                                                                console.log("Failed saving frame directly, falling back to grabToImage");
                                                                playerItem.grabToImage(function(result) {
                                                                    result.saveToFile(path);
                                                                    console.log("Saved snapshot (viewport fallback) to", path);
                                                                    showSnapshotSaved(path);
                                                                }, Qt.size(nativeWidth, nativeHeight));
                                                            }
                                                        }
                                                    }

                                                    ToolTip.delay: 500
                                                    ToolTip.timeout: 5000
                                                    ToolTip.visible: snapshotMouseAreaBtn.containsMouse
                                                    ToolTip.text: qsTr("LNG_00156")
                                                }

                                                Rectangle {
                                                    width: 1
                                                    height: 16
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    color: Theme.rgba(Theme.textMuted, 0.25)
                                                }

                                                Control {
                                                    id: oneToOneBadge
                                                    implicitWidth: 30
                                                    implicitHeight: 26
                                                    padding: 5

                                                    background: Item {
                                                        Rectangle {
                                                            anchors.fill: parent
                                                            anchors.margins: 1
                                                            radius: 4
                                                            color: tileContainer.isOneToOne ?
                                                                ((oneToOneMouseAreaBtn.pressed || oneToOneMouseAreaBtn.containsMouse) ? "#55a855f7" : "#40a855f7") :
                                                                (oneToOneMouseAreaBtn.pressed ? "#55a855f7" : (oneToOneMouseAreaBtn.containsMouse ? "#38a855f7" : "transparent"))
                                                            Behavior on color { ColorAnimation { duration: 110 } }
                                                        }
                                                        Rectangle {
                                                            visible: tileContainer.isOneToOne
                                                            anchors.left: parent.left
                                                            anchors.right: parent.right
                                                            anchors.bottom: parent.bottom
                                                            anchors.leftMargin: 5
                                                            anchors.rightMargin: 5
                                                            anchors.bottomMargin: 1
                                                            height: 2
                                                            radius: 1
                                                            color: Theme.purple
                                                        }
                                                    }

                                                    contentItem: Image {
                                                        sourceSize: Qt.size(32, 32)
                                                        fillMode: Image.PreserveAspectFit
                                                        source: (tileContainer.isOneToOne || oneToOneMouseAreaBtn.containsMouse || oneToOneMouseAreaBtn.pressed) ?
                                                            "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconNewWindowHover) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M6 8.5L8 7v10M16 8.5L18 7v10'></path><circle cx='12' cy='10' r='1' fill='" + Theme.svg(Theme.iconNewWindowHover) + "' stroke='none'></circle><circle cx='12' cy='14' r='1' fill='" + Theme.svg(Theme.iconNewWindowHover) + "' stroke='none'></circle></svg>" :
                                                            "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.osdTextMuted) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M6 8.5L8 7v10M16 8.5L18 7v10'></path><circle cx='12' cy='10' r='1' fill='" + Theme.svg(Theme.osdTextMuted) + "' stroke='none'></circle><circle cx='12' cy='14' r='1' fill='" + Theme.svg(Theme.osdTextMuted) + "' stroke='none'></circle></svg>"
                                                    }

                                                    MouseArea {
                                                        id: oneToOneMouseAreaBtn
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        cursorShape: Qt.PointingHandCursor
                                                        onClicked: {
                                                            tileContainer.isOneToOne = !tileContainer.isOneToOne;
                                                        }
                                                    }

                                                    ToolTip.delay: 500
                                                    ToolTip.timeout: 5000
                                                    ToolTip.visible: oneToOneMouseAreaBtn.containsMouse
                                                    ToolTip.text: tileContainer.isOneToOne ? qsTr("LNG_00155") : qsTr("LNG_00154")
                                                }

                                                Rectangle {
                                                    width: 1
                                                    height: 16
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    color: Theme.rgba(Theme.textMuted, 0.25)
                                                }

                                                Control {
                                                    id: zoomBadge
                                                    implicitWidth: 30
                                                    implicitHeight: 26
                                                    padding: 5

                                                    background: Item {
                                                        Rectangle {
                                                            anchors.fill: parent
                                                            anchors.margins: 1
                                                            radius: 4
                                                            color: tileContainer.isZoomed ?
                                                                (zoomMouseAreaBtn.pressed ? "#70ef4444" : (zoomMouseAreaBtn.containsMouse ? Theme.rgba(Theme.danger, 0.33) : "#38ef4444")) :
                                                                (tileContainer.isZoomSelectionMode ?
                                                                    ((zoomMouseAreaBtn.pressed || zoomMouseAreaBtn.containsMouse) ? Theme.rgba(Theme.accent, 0.33) : "#4000f5d4") :
                                                                    (zoomMouseAreaBtn.pressed ? Theme.rgba(Theme.accent, 0.33) : (zoomMouseAreaBtn.containsMouse ? Theme.rgba(Theme.accent, 0.22) : "transparent"))
                                                                )
                                                            Behavior on color { ColorAnimation { duration: 110 } }
                                                        }
                                                        Rectangle {
                                                            visible: tileContainer.isZoomed || tileContainer.isZoomSelectionMode
                                                            anchors.left: parent.left
                                                            anchors.right: parent.right
                                                            anchors.bottom: parent.bottom
                                                            anchors.leftMargin: 5
                                                            anchors.rightMargin: 5
                                                            anchors.bottomMargin: 1
                                                            height: 2
                                                            radius: 1
                                                            color: tileContainer.isZoomed ? Theme.danger : Theme.accent
                                                        }
                                                    }

                                                    contentItem: Image {
                                                        sourceSize: Qt.size(32, 32)
                                                        fillMode: Image.PreserveAspectFit
                                                        source: tileContainer.isZoomed ?
                                                            "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconDanger) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='11' cy='11' r='8'></circle><line x1='21' y1='21' x2='16.65' y2='16.65'></line><line x1='8' y1='11' x2='14' y2='11'></line></svg>" :
                                                            ((tileContainer.isZoomSelectionMode || zoomMouseAreaBtn.containsMouse || zoomMouseAreaBtn.pressed) ?
                                                                "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='11' cy='11' r='8'></circle><line x1='21' y1='21' x2='16.65' y2='16.65'></line><line x1='11' y1='8' x2='11' y2='14'></line><line x1='8' y1='11' x2='14' y2='11'></line></svg>" :
                                                                "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.osdTextMuted) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='11' cy='11' r='8'></circle><line x1='21' y1='21' x2='16.65' y2='16.65'></line><line x1='11' y1='8' x2='11' y2='14'></line><line x1='8' y1='11' x2='14' y2='11'></line></svg>"
                                                            )
                                                    }

                                                    MouseArea {
                                                        id: zoomMouseAreaBtn
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        cursorShape: Qt.PointingHandCursor
                                                        onClicked: {
                                                            if (tileContainer.isZoomed) {
                                                                tileContainer.isZoomed = false;
                                                                tileContainer.zoomX = 0;
                                                                tileContainer.zoomY = 0;
                                                                tileContainer.zoomWidth = 1.0;
                                                                tileContainer.zoomHeight = 1.0;
                                                                tileContainer.isZoomSelectionMode = false;
                                                            } else {
                                                                tileContainer.isZoomSelectionMode = !tileContainer.isZoomSelectionMode;
                                                            }
                                                        }
                                                    }

                                                    ToolTip.delay: 500
                                                    ToolTip.timeout: 5000
                                                    ToolTip.visible: zoomMouseAreaBtn.containsMouse
                                                    ToolTip.text: tileContainer.isZoomed ? qsTr("LNG_00153") : (tileContainer.isZoomSelectionMode ? qsTr("LNG_00152") : qsTr("LNG_00151"))
                                                }

                                                Rectangle {
                                                    width: 1
                                                    height: 16
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    color: Theme.rgba(Theme.textMuted, 0.25)
                                                }

                                                Control {
                                                    id: fullScreenBadge
                                                    implicitWidth: 30
                                                    implicitHeight: 26
                                                    padding: 5

                                                    background: Item {
                                                        Rectangle {
                                                            anchors.fill: parent
                                                            anchors.margins: 1
                                                            radius: 4
                                                            color: tileContainer.fullScreen ?
                                                                ((fullScreenMouseAreaBtn.pressed || fullScreenMouseAreaBtn.containsMouse) ? Theme.rgba(Theme.accent, 0.33) : "#4000f5d4") :
                                                                (fullScreenMouseAreaBtn.pressed ? Theme.rgba(Theme.accent, 0.33) : (fullScreenMouseAreaBtn.containsMouse ? Theme.rgba(Theme.accent, 0.22) : "transparent"))
                                                            Behavior on color { ColorAnimation { duration: 110 } }
                                                        }
                                                        Rectangle {
                                                            visible: tileContainer.fullScreen
                                                            anchors.left: parent.left
                                                            anchors.right: parent.right
                                                            anchors.bottom: parent.bottom
                                                            anchors.leftMargin: 5
                                                            anchors.rightMargin: 5
                                                            anchors.bottomMargin: 1
                                                            height: 2
                                                            radius: 1
                                                            color: Theme.accent
                                                        }
                                                    }

                                                    contentItem: Image {
                                                        sourceSize: Qt.size(32, 32)
                                                        fillMode: Image.PreserveAspectFit
                                                        source: tileContainer.fullScreen ?
                                                            "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M4 14h6v6m10-6h-6v6M4 10h6V4m10 6h-6V4'></path></svg>" :
                                                            ((fullScreenMouseAreaBtn.containsMouse || fullScreenMouseAreaBtn.pressed) ?
                                                                "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M8 3H5a2 2 0 0 0-2 2v3m18 0V5a2 2 0 0 0-2-2h-3m0 18h3a2 2 0 0 0 2-2v-3M3 16v3a2 2 0 0 0 2 2h3'></path></svg>" :
                                                                "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.osdTextMuted) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M8 3H5a2 2 0 0 0-2 2v3m18 0V5a2 2 0 0 0-2-2h-3m0 18h3a2 2 0 0 0 2-2v-3M3 16v3a2 2 0 0 0 2 2h3'></path></svg>"
                                                            )
                                                    }

                                                    MouseArea {
                                                        id: fullScreenMouseAreaBtn
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        cursorShape: Qt.PointingHandCursor
                                                        onClicked: {
                                                            selectedPlayerIndex = index;
                                                            if (fullScreenPlayerIndex === index) {
                                                                fullScreenPlayerIndex = -1;
                                                            } else {
                                                                fullScreenPlayerIndex = index;
                                                            }
                                                        }
                                                    }

                                                    ToolTip.delay: 500
                                                    ToolTip.timeout: 5000
                                                    ToolTip.visible: fullScreenMouseAreaBtn.containsMouse
                                                    ToolTip.text: tileContainer.fullScreen ? qsTr("LNG_00150") : qsTr("LNG_00149")
                                                }

                                                Rectangle {
                                                    width: 1
                                                    height: 16
                                                    anchors.verticalCenter: parent.verticalCenter
                                                    color: Theme.rgba(Theme.textMuted, 0.25)
                                                }

                                                Control {
                                                    id: closeViewportBadge
                                                    implicitWidth: 30
                                                    implicitHeight: 26
                                                    padding: 5

                                                    background: Item {
                                                        Rectangle {
                                                            anchors.fill: parent
                                                            anchors.margins: 1
                                                            radius: 4
                                                            color: closeViewportMouseAreaBtn.pressed ? Theme.rgba(Theme.danger, 0.40) : (closeViewportMouseAreaBtn.containsMouse ? "#44ef4444" : "transparent")
                                                            Behavior on color { ColorAnimation { duration: 110 } }
                                                        }
                                                    }

                                                    contentItem: Image {
                                                        sourceSize: Qt.size(32, 32)
                                                        fillMode: Image.PreserveAspectFit
                                                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" +
                                                            ((closeViewportMouseAreaBtn.containsMouse || closeViewportMouseAreaBtn.pressed) ? Theme.svg(Theme.iconDanger) : Theme.svg(Theme.osdTextMuted)) +
                                                            "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><line x1='18' y1='6' x2='6' y2='18'></line><line x1='6' y1='6' x2='18' y2='18'></line></svg>"
                                                    }

                                                    MouseArea {
                                                        id: closeViewportMouseAreaBtn
                                                        anchors.fill: parent
                                                        hoverEnabled: true
                                                        cursorShape: Qt.PointingHandCursor
                                                        onClicked: {
                                                            removeCameraFromGrid(index);
                                                        }
                                                    }

                                                    ToolTip.delay: 500
                                                    ToolTip.timeout: 5000
                                                    ToolTip.visible: closeViewportMouseAreaBtn.containsMouse
                                                    ToolTip.text: qsTr("LNG_00148")
                                                }
                                            }
                                        }
                                    }
                                }

                                // Premium Empty Viewport Placeholder
                                Rectangle {
                                    id: emptyPlaceholder
                                    anchors.fill: parent
                                    anchors.margins: isSelected ? 1 : 0
                                    visible: slotData === null
                                    color: isSelected ? Theme.bgSelected : Theme.bgEmptyCanvas
                                    
                                    Rectangle {
                                        anchors.fill: parent
                                        anchors.margins: 8
                                        color: "transparent"
                                        border.color: isSelected ? Theme.accent : Theme.border
                                        border.width: 1
                                        radius: 6
                                    }
                                    
                                    ColumnLayout {
                                        anchors.centerIn: parent
                                        spacing: 12
                                        
                                        Rectangle {
                                            id: placeholderAddButton
                                            width: 36
                                            height: 36
                                            radius: 18
                                            color: "transparent"
                                            border.color: isSelected ? Theme.accent : Theme.borderStrong
                                            border.width: 1
                                            Layout.alignment: Qt.AlignHCenter
                                            
                                            Text {
                                                text: "+"
                                                color: isSelected ? Theme.accent : Theme.textMuted
                                                font.pixelSize: 20
                                                font.bold: true
                                                anchors.centerIn: parent
                                                anchors.verticalCenterOffset: -1
                                            }
                                            
                                            MouseArea {
                                                anchors.fill: parent
                                                cursorShape: Qt.PointingHandCursor
                                                onClicked: {
                                                    selectedPlayerIndex = index;
                                                }
                                            }
                                        }
                                        
                                        Text {
                                            text: qsTr("LNG_00147")
                                            color: isSelected ? Theme.accent : Theme.textSecondary
                                            font.bold: true
                                            font.pixelSize: 12
                                            Layout.alignment: Qt.AlignHCenter
                                        }
                                        
                                        Text {
                                            text: qsTr("LNG_00146")
                                            color: Theme.textMuted
                                            font.pixelSize: 10
                                            Layout.alignment: Qt.AlignHCenter
                                            horizontalAlignment: Text.AlignHCenter
                                            wrapMode: Text.WordWrap
                                            Layout.preferredWidth: parent.parent.width - 40
                                        }
                                    }
                                }
                                // Discrete Camera Info Badge (matching LIVE mode design)
                                Rectangle {
                                    id: cameraInfoBadge
                                    anchors {
                                        top: parent.top
                                        left: parent.left
                                        margins: 6
                                    }
                                    z: 15
                                    visible: slotData !== null
                                    
                                    color: Theme.osdBorderWidth === 0 ? Theme.osdBg : Theme.osdBgStrong
                                    border {
                                        color: (index === selectedPlayerIndex) ? Theme.osdAccent : Theme.primary
                                        width: Theme.osdBorderWidth
                                    }
                                    radius: Theme.osdRadius
                                    
                                    implicitWidth: cameraInfoContent.implicitWidth + 12
                                    implicitHeight: cameraInfoContent.implicitHeight + 6
                                    
                                    RowLayout {
                                        id: cameraInfoContent
                                        anchors.centerIn: parent
                                        spacing: 6
                                        
                                        Rectangle {
                                            width: 6
                                            height: 6
                                            radius: 3
                                            color: (index === selectedPlayerIndex) ? Theme.osdAccent : Theme.osdTextMuted
                                        }
                                        
                                        Text {
                                            text: slotData ? (slotData.cameraName + " (" + slotData.recorderName + " CH " + (slotData.channelId < 10 ? "0" + slotData.channelId : slotData.channelId) + ")") : ""
                                            color: (index === selectedPlayerIndex) ? Theme.osdAccent : Theme.osdText
                                            font {
                                                pixelSize: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.viewSettings) ? rootWindow.viewSettings.viewportBadgeFontSize : 8
                                                bold: true
                                            }
                                        }
                                        
                                        Rectangle {
                                            width: 1
                                            height: Math.max(7, ((typeof rootWindow !== "undefined" && rootWindow && rootWindow.viewSettings) ? rootWindow.viewSettings.viewportBadgeFontSize : 8) - 1)
                                            color: (index === selectedPlayerIndex) ? Theme.rgba(Theme.osdAccent, 0.35) : Theme.rgba(Theme.osdTextMuted, 0.30)
                                            Layout.alignment: Qt.AlignVCenter
                                        }
                                        
                                        Text {
                                            text: (playerItem ? playerItem.fps : 0) + " FPS | HikSDK"
                                            color: Theme.osdText
                                            font {
                                                pixelSize: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.viewSettings) ? rootWindow.viewSettings.viewportBadgeFontSize : 8
                                                bold: true
                                            }
                                        }
                                    }
                                }


                                // Dynamic bottom-left green recording timestamp badge (styled like camera name but green and larger)
                                Rectangle {
                                    id: timestampBadge
                                    anchors {
                                        left: parent.left
                                        bottom: parent.bottom
                                        leftMargin: 6
                                        bottomMargin: bottomOverlap + 6
                                    }
                                    z: 15
                                    visible: slotData !== null
                                    
                                    color: Theme.osdBorderWidth === 0 ? Theme.osdBg : Theme.osdBgStrong
                                    border {
                                        color: Theme.osdOk
                                        width: Theme.osdBorderWidth
                                    }
                                    radius: Theme.osdRadius
                                    
                                    implicitWidth: timestampText.implicitWidth + 12
                                    implicitHeight: timestampText.implicitHeight + 6
                                    
                                    Text {
                                        id: timestampText
                                        anchors.centerIn: parent
                                        text: {
                                            var t = new Date(playheadTimeMs);
                                            return Qt.formatDateTime(t, "yyyy-MM-dd HH:mm:ss");
                                        }
                                        color: Theme.osdOk
                                        font {
                                            pixelSize: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.viewSettings) ? rootWindow.viewSettings.viewportBadgeFontSize : 11
                                            bold: true
                                        }
                                    }
                                }

                                // Drag source highlight (when swapping archive viewports)
                                Rectangle {
                                    anchors.fill: parent
                                    z: 95
                                    visible: archiveDrag.active && archiveDrag.mode === "viewport" && archiveDrag.sourceIndex === index
                                    color: Theme.rgba(Theme.bgSidebar, 0.33)
                                    border.color: Theme.primary
                                    border.width: 2
                                }

                                // Drop target highlight (sidebar camera drop or viewport swap target)
                                Rectangle {
                                    anchors.fill: parent
                                    z: 96
                                    readonly property bool isDropTarget: archiveDrag.active
                                                                         && archiveDrag.targetIndex === index
                                                                         && !(archiveDrag.mode === "viewport" && archiveDrag.sourceIndex === index)
                                    color: isDropTarget ? Theme.rgba(Theme.accent, 0.19) : "transparent"
                                    border.color: isDropTarget ? Theme.accent : "transparent"
                                    border.width: 2

                                    Behavior on color { ColorAnimation { duration: 120 } }
                                }
                            }
                        }
                        }
                    }
                }
            }

            Rectangle {
                id: bottomPanel
                anchors.left: parent.left
                anchors.right: parent.right
                y: isBottomPanelShowed ? (parent.height - height) : parent.height
                height: showMotionOverlay ? (74 + Math.max(0, (getLoadedCameras().length - 1) * 11)) : (70 + Math.max(0, (getLoadedCameras().length - 1) * 8))
                color: (playbackWindow.visibility === Window.FullScreen) ? Theme.rgba(Theme.bgPanel, 0.90) : Theme.bgPanel
                visible: true
                z: 200

                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 1
                    color: Theme.border
                    z: 2
                }

                Behavior on y {
                    NumberAnimation {
                        duration: 200
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    id: bottomPanelMouseArea
                    anchors.fill: parent
                    hoverEnabled: true
                    onContainsMouseChanged: {
                        if (containsMouse) {
                            bottomKeepVisibleTimer.stop();
                        } else if (!bottomHoverArea.containsMouse) {
                            bottomKeepVisibleTimer.start();
                        }
                    }

                    ColumnLayout {
                        anchors.fill: parent
                        spacing: 0
                    
                    RowLayout {
                        Layout.fillWidth: true
                        Layout.margins: 5
                        Layout.leftMargin: 15
                        Layout.rightMargin: 15
                        spacing: 15
                        opacity: 1.0
                        
                        // Date selector
                        RowLayout {
                            spacing: 5
                            Layout.fillWidth: false
                            CctvButton {
                                id: prevDayBtn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = prevDayBtn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='15 18 9 12 15 6'></polyline></svg>"
                                }
                                onClicked: {
                                    var d = new Date(currentDate.getTime() - 86400000)
                                    d.setHours(0, 0, 0, 0)
                                    var timeOfDay = currentPlayheadMs
                                    currentDate = d
                                    searchRecordingsForDate(currentDate)
                                    playAtTime(currentDate, timeOfDay)
                                }
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00145")
                            }
                            CctvButton {
                                id: calendarButton
                                text: Qt.formatDate(currentDate, "yyyy-MM-dd")
                                iconSource: {
                                    var colorStr = calendarButton.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='4' width='18' height='18' rx='2' ry='2'></rect><line x1='16' y1='2' x2='16' y2='6'></line><line x1='8' y1='2' x2='8' y2='6'></line><line x1='3' y1='10' x2='21' y2='10'></line><path d='M8 14h.01M12 14h.01M16 14h.01M8 18h.01M12 18h.01M16 18h.01'></path></svg>"
                                }
                                isSmall: true
                                onClicked: {
                                    var pt = mapToItem(null, 0, 0)
                                    calendarPopup.x = pt.x
                                    calendarPopup.y = pt.y - calendarPopup.height - 10
                                    calendarPopup.open()
                                }
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00144")
                            }
                            CctvButton {
                                id: nextDayBtn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = nextDayBtn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='9 18 15 12 9 6'></polyline></svg>"
                                }
                                onClicked: {
                                    var d = new Date(currentDate.getTime() + 86400000)
                                    d.setHours(0, 0, 0, 0)
                                    var timeOfDay = currentPlayheadMs
                                    currentDate = d
                                    searchRecordingsForDate(currentDate)
                                    playAtTime(currentDate, timeOfDay)
                                }
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00143")
                            }
                            CctvButton {
                                id: todayBtn
                                text: qsTr("LNG_00142")
                                iconSource: {
                                    var colorStr = todayBtn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='4' width='18' height='18' rx='2' ry='2'></rect><line x1='16' y1='2' x2='16' y2='6'></line><line x1='8' y1='2' x2='8' y2='6'></line><line x1='3' y1='10' x2='21' y2='10'></line><circle cx='12' cy='16' r='2' fill='" + colorStr + "'></circle></svg>"
                                }
                                isSmall: true
                                onClicked: {
                                    var d = new Date()
                                    d.setHours(0, 0, 0, 0)
                                    var timeOfDay = currentPlayheadMs
                                    currentDate = d
                                    searchRecordingsForDate(currentDate)
                                    playAtTime(currentDate, timeOfDay)
                                }
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00141")
                            }
                            CctvButton {
                                id: refreshBtn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = refreshBtn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><path d='M23 4v6h-6'></path><path d='M20.49 15a9 9 0 1 1-2.12-9.36L23 10'></path></svg>"
                                }
                                onClicked: {
                                    for (var i = 0; i < activePlayersList.length; i++) {
                                        var cam = activePlayersList[i];
                                        if (cam) {
                                            clearCacheForCamera(cam.ip, cam.channelId);
                                        }
                                    }
                                    searchRecordingsForDate(currentDate)
                                }
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00140")
                            }
                        }
                        
                        // Zoom shortcuts
                        RowLayout {
                            spacing: 5
                            Layout.fillWidth: false
                            CctvButton {
                                id: zoom1hBtn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = zoom1hBtn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='10'></circle><polyline points='12 6 12 12 14 14' opacity='0.4'></polyline><text x='12' y='15.5' font-family='sans-serif' font-size='9.5' font-weight='bold' fill='" + colorStr + "' stroke='none' text-anchor='middle'>1h</text></svg>"
                                }
                                onClicked: zoomToLast(1)
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00139")
                            }
                            CctvButton {
                                id: zoom8hBtn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = zoom8hBtn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='10'></circle><polyline points='12 6 12 12 14 14' opacity='0.4'></polyline><text x='12' y='15.5' font-family='sans-serif' font-size='9.5' font-weight='bold' fill='" + colorStr + "' stroke='none' text-anchor='middle'>8h</text></svg>"
                                }
                                onClicked: zoomToLast(8)
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00138")
                            }
                            CctvButton {
                                id: zoom24hBtn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = zoom24hBtn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='4' width='18' height='18' rx='2' ry='2'></rect><line x1='16' y1='2' x2='16' y2='6'></line><line x1='8' y1='2' x2='8' y2='6'></line><line x1='3' y1='10' x2='21' y2='10'></line><text x='12' y='18' font-family='sans-serif' font-size='8.5' font-weight='bold' fill='" + colorStr + "' stroke='none' text-anchor='middle'>24h</text></svg>"
                                }
                                onClicked: {
                                    zoomHours = 24
                                    panOffsetMs = 0
                                    timeline.requestPaint()
                                }
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00137")
                            }
                            CctvButton {
                                id: centerBtn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = centerBtn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='10'></circle><circle cx='12' cy='12' r='3'></circle><line x1='12' y1='1' x2='12' y2='4'></line><line x1='12' y1='20' x2='12' y2='23'></line><line x1='1' y1='12' x2='4' y2='12'></line><line x1='20' y1='12' x2='23' y2='12'></line></svg>"
                                }
                                onClicked: {
                                    autoFollowEnabled = true
                                    var viewDurationMs = zoomHours * 3600000
                                    panOffsetMs = currentPlayheadMs - viewDurationMs / 2
                                    normalizePanOffset()
                                    timeline.requestPaint()
                                }
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00136")
                            }
                            CctvButton {
                                id: motionOverlayBtn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = motionOverlayBtn.hovered ? Theme.svg(Theme.iconAccent) : (playbackWindow.showMotionOverlay ? Theme.svg(Theme.warnHover) : Theme.svg(Theme.iconMuted))
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='5' r='2'></circle><path d='m9 20 2-6 3 2 2 4'></path><path d='M7 11l4-2 3 2 3-2'></path><path d='M3 7c1-1.5 2.5-1.5 3.5 0'></path><path d='M17.5 7c1-1.5 2.5-1.5 3.5 0'></path></svg>"
                                }
                                onClicked: {
                                    playbackWindow.showMotionOverlay = !playbackWindow.showMotionOverlay
                                }
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: playbackWindow.showMotionOverlay ? qsTr("LNG_00736") : qsTr("LNG_00737")
                            }
                            TextField {
                                id: timeJumpField
                                Layout.preferredWidth: 64
                                Layout.preferredHeight: 30
                                hoverEnabled: true
                                leftPadding: 0
                                rightPadding: 0
                                topPadding: 0
                                bottomPadding: 0
                                placeholderText: "HH:mm"
                                validator: RegExpValidator { regExp: /^\d{0,2}:?\d{0,2}$/ }
                                selectByMouse: true
                                color: Theme.textPrimary
                                font.bold: true
                                font.pixelSize: 11
                                horizontalAlignment: TextInput.AlignHCenter
                                verticalAlignment: TextInput.AlignVCenter
                                function syncFromPlayhead() {
                                    text = Qt.formatTime(new Date(playbackWindow.playheadTimeMs), "HH:mm");
                                }
                                Component.onCompleted: syncFromPlayhead()
                                onActiveFocusChanged: {
                                    if (activeFocus) selectAll();
                                    else syncFromPlayhead();
                                }
                                Connections {
                                    target: playbackWindow
                                    function onPlayheadTimeMsChanged() {
                                        if (!timeJumpField.activeFocus) {
                                            timeJumpField.syncFromPlayhead();
                                        }
                                    }
                                }
                                background: Rectangle {
                                    radius: height / 2
                                    color: timeJumpField.activeFocus ? Theme.bgInput : (timeJumpField.hovered ? Theme.bgHover : Theme.bgSurface)
                                    border.color: timeJumpField.activeFocus ? Theme.accent : (timeJumpField.hovered ? Theme.textMuted : Theme.border)
                                    border.width: 1
                                }
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00751")
                                onAccepted: {
                                    var m = /^(\d{1,2}):?(\d{2})$/.exec(text.trim());
                                    if (!m || parseInt(m[1]) > 23 || parseInt(m[2]) > 59) return;
                                    var ms = (parseInt(m[1]) * 60 + parseInt(m[2])) * 60000;
                                    autoFollowEnabled = true;
                                    playbackWindow.playAtTime(currentDate, ms);
                                    panOffsetMs = ms - (zoomHours * 3600000) / 2;
                                    normalizePanOffset();
                                    timeline.requestPaint();
                                    focus = false;
                                }
                            }
                        }
                        
                        Item { Layout.fillWidth: true }
                        
                        // Playback speed shortcuts
                        RowLayout {
                            spacing: 3
                            Layout.fillWidth: false
                            Text { text: qsTr("LNG_00135"); color: Theme.textPrimary; font.bold: true; font.pixelSize: 10 }
                            
                            Repeater {
                                model: [1, 2, 4]
                                CctvButton {
                                    id: speedBtn
                                    text: ""
                                    isSmall: true
                                    iconSource: {
                                        var colorStr = playbackWindow.playbackSpeed === modelData ? Theme.svg(Theme.textOnPrimary) : (speedBtn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted))
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24'><text x='12' y='16' font-family='sans-serif' font-size='10.5' font-weight='bold' fill='" + colorStr + "' stroke='none' text-anchor='middle'>" + modelData + "x</text></svg>"
                                    }
                                    isPrimary: playbackWindow.playbackSpeed === modelData
                                    onClicked: {
                                        playbackWindow.playbackSpeed = modelData
                                        forEachPlayer(function(p) { p.setPlaybackSpeed(modelData); })
                                    }
                                    ToolTip.delay: Compact.toolTipDelay
                                    ToolTip.timeout: Compact.toolTipTimeout
                                    ToolTip.visible: hovered
                                    ToolTip.text: qsTr("LNG_00134").arg(modelData)
                                }
                            }
                        }
                        
                        // Download Controls
                        RowLayout {
                            spacing: 3
                            Layout.fillWidth: false
                            CctvButton {
                                text: qsTr("LNG_00021")
                                isSmall: true
                                isCeladon: true
                                iconSource: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconOnAccent) + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><path d='M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4'></path><polyline points='7 10 12 15 17 10'></polyline><line x1='12' y1='15' x2='12' y2='3'></line></svg>"
                                enabled: getLoadedCameras().length > 0
                                onClicked: {
                                    var entries = getLoadedCameraEntries();
                                    if (entries.length === 0) return;
                                    var camsForDownload = [];
                                    for (var i = 0; i < entries.length; i++) {
                                        var copyCam = Object.assign({}, entries[i].cam);
                                        copyCam.slotColor = entries[i].color;
                                        copyCam.slotIndex = entries[i].slotIndex;
                                        camsForDownload.push(copyCam);
                                    }
                                    downloadDialog.activeCamerasList = camsForDownload;
                                    downloadDialog.targetDate = currentDate;
                                    downloadDialog.open();
                                }
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00133")
                            }
                        }

                        Item { Layout.fillWidth: true }
                        
                        // VCR Controls
                        RowLayout {
                            spacing: 3
                            Layout.fillWidth: false
                            CctvButton {
                                id: rw60Btn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = rw60Btn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M12 3a9 9 0 1 0 6.36 2.64'></path><polyline points='12 7 12 3 8 3'></polyline><text x='12' y='15' font-family='sans-serif' font-size='9' font-weight='bold' fill='" + colorStr + "' stroke='none' text-anchor='middle'>60</text></svg>"
                                }
                                onClicked: jumpTime(-60000)
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00132")
                            }
                            CctvButton {
                                id: rw45Btn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = rw45Btn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M12 3a9 9 0 1 0 6.36 2.64'></path><polyline points='12 7 12 3 8 3'></polyline><text x='12' y='15' font-family='sans-serif' font-size='9' font-weight='bold' fill='" + colorStr + "' stroke='none' text-anchor='middle'>45</text></svg>"
                                }
                                onClicked: jumpTime(-45000)
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00131")
                            }
                            CctvButton {
                                id: rw15Btn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = rw15Btn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M12 3a9 9 0 1 0 6.36 2.64'></path><polyline points='12 7 12 3 8 3'></polyline><text x='12' y='15' font-family='sans-serif' font-size='9' font-weight='bold' fill='" + colorStr + "' stroke='none' text-anchor='middle'>15</text></svg>"
                                }
                                onClicked: jumpTime(-15000)
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00130")
                            }
                            CctvButton {
                                id: playPauseBtn
                                text: ""
                                isSmall: true
                                isPrimary: true
                                iconSource: {
                                    var colorStr = Theme.svg(Theme.textOnPrimary)
                                    if (isPlaying) {
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + colorStr + "' stroke='none'><rect x='6' y='4' width='4' height='16' rx='1'></rect><rect x='14' y='4' width='4' height='16' rx='1'></rect></svg>"
                                    } else {
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + colorStr + "' stroke='none'><polygon points='8 5 19 12 8 19 8 5'></polygon></svg>"
                                    }
                                }
                                onClicked: togglePlayPause()
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: isPlaying ? qsTr("LNG_00129") : qsTr("LNG_00128")
                            }
                            CctvButton {
                                id: ff15Btn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = ff15Btn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M12 3a9 9 0 1 1-6.36 2.64'></path><polyline points='12 7 12 3 16 3'></polyline><text x='12' y='15' font-family='sans-serif' font-size='9' font-weight='bold' fill='" + colorStr + "' stroke='none' text-anchor='middle'>15</text></svg>"
                                }
                                onClicked: jumpTime(15000)
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00127")
                            }
                            CctvButton {
                                id: ff45Btn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = ff45Btn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M12 3a9 9 0 1 1-6.36 2.64'></path><polyline points='12 7 12 3 16 3'></polyline><text x='12' y='15' font-family='sans-serif' font-size='9' font-weight='bold' fill='" + colorStr + "' stroke='none' text-anchor='middle'>45</text></svg>"
                                }
                                onClicked: jumpTime(45000)
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00126")
                            }
                            CctvButton {
                                id: ff60Btn
                                text: ""
                                isSmall: true
                                iconSource: {
                                    var colorStr = ff60Btn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted)
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M12 3a9 9 0 1 1-6.36 2.64'></path><polyline points='12 7 12 3 16 3'></polyline><text x='12' y='15' font-family='sans-serif' font-size='9' font-weight='bold' fill='" + colorStr + "' stroke='none' text-anchor='middle'>60</text></svg>"
                                }
                                onClicked: jumpTime(60000)
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: hovered
                                ToolTip.text: qsTr("LNG_00125")
                            }
                        }

                        Item { Layout.fillWidth: true }

                        Button {
                            id: bottomPinButton
                            Layout.preferredWidth: 30
                            Layout.preferredHeight: 30
                            Layout.alignment: Qt.AlignVCenter
                            hoverEnabled: true

                            property bool isPinned: !playbackWindow.hideTimelineOption

                            contentItem: Item {
                                Image {
                                    anchors.centerIn: parent
                                    width: 16
                                    height: 16
                                    sourceSize: Qt.size(width * 2, height * 2)
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    mipmap: true
                                    rotation: bottomPinButton.isPinned ? 0 : -45

                                    Behavior on rotation {
                                        NumberAnimation { duration: 150; easing.type: Easing.InOutQuad }
                                    }

                                    source: {
                                        var colorStr = bottomPinButton.isPinned
                                            ? (bottomPinButton.hovered ? Theme.svg(Theme.primaryHover) : Theme.svg(Theme.iconPrimary))
                                            : (bottomPinButton.hovered ? Theme.svg(Theme.iconHover) : Theme.svg(Theme.iconMuted));
                                        if (bottomPinButton.isPinned) {
                                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + colorStr + "' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><line x1='12' x2='12' y1='17' y2='22'></line><path d='M5 17h14v-1.76a2 2 0 0 0-.44-1.24l-2.78-3.56A2 2 0 0 1 15 9.2V5a2 2 0 0 0-2-2h-2a2 2 0 0 0-2 2v4.2a2 2 0 0 1-.78 1.24L5.44 14a2 2 0 0 0-.44 1.24Z'></path></svg>";
                                        } else {
                                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><line x1='12' x2='12' y1='17' y2='22'></line><path d='M5 17h14v-1.76a2 2 0 0 0-.44-1.24l-2.78-3.56A2 2 0 0 1 15 9.2V5a2 2 0 0 0-2-2h-2a2 2 0 0 0-2 2v4.2a2 2 0 0 1-.78 1.24L5.44 14a2 2 0 0 0-.44 1.24Z'></path></svg>";
                                        }
                                    }
                                }
                            }

                            background: Rectangle {
                                color: bottomPinButton.pressed ? Theme.bgPressed : (bottomPinButton.hovered ? Theme.bgHover : Theme.bgSurface)
                                radius: 15
                                border.color: bottomPinButton.isPinned
                                    ? (bottomPinButton.hovered ? Theme.primaryHover : Theme.primary)
                                    : (bottomPinButton.hovered ? Theme.borderHover : Theme.border)
                                border.width: 1
                            }

                            onClicked: {
                                playbackWindow.hideTimelineOption = !playbackWindow.hideTimelineOption;
                            }

                            ToolTip.delay: Compact.toolTipDelay
                            ToolTip.timeout: Compact.toolTipTimeout
                            ToolTip.visible: bottomPinButton.hovered
                            ToolTip.text: bottomPinButton.isPinned ? qsTr("LNG_00124") : qsTr("LNG_00123")
                        }
                    }
                    
                    // Timeline
                    Canvas {
                        id: timeline
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        visible: true
                        clip: true
                        
                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()

                        Connections {
                            target: Theme
                            function onCurrentThemeIdChanged() { timeline.requestPaint(); }
                        }
                        
                        property var segments: []
                        
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            
                            ctx.fillStyle = Theme.svgHex(Theme.timelineBg)
                            ctx.fillRect(0, 0, width, height)
                            
                            var viewDurationMs = zoomHours * 3600000
                            var msPerPixel = viewDurationMs / width
                            var sodTime = currentDate.getTime()
                             if (playbackWindow.recorderInfo) {
                                 ctx.fillStyle = Theme.rgba(Theme.accent, Theme.isDark ? 0.09 : 0.14)
                                 var bgStartDate = new Date(sodTime + panOffsetMs)
                                 bgStartDate.setHours(0, 0, 0, 0)
                                 var bgEndDate = new Date(sodTime + panOffsetMs + viewDurationMs)
                                 bgEndDate.setHours(0, 0, 0, 0)
                                 
                                 for (var d = new Date(bgStartDate); d.getTime() <= bgEndDate.getTime(); d.setDate(d.getDate() + 1)) {
                                     var key = playbackWindow.recorderInfo.ip + "_" + playbackWindow.channelId + "_" + d.getFullYear() + "-" + d.getMonth();
                                     var monthAvail = rootWindow.monthAvailabilitiesCache[key];
                                     if (Array.isArray(monthAvail) && monthAvail.indexOf(d.getDate()) !== -1) {
                                         var dayStartMs = d.getTime()
                                         var dayEndMs = dayStartMs + 86400000
                                         
                                         var x1m = (dayStartMs - sodTime - panOffsetMs) / msPerPixel
                                         var x2m = (dayEndMs - sodTime - panOffsetMs) / msPerPixel
                                         
                                         if (x2m >= 0 && x1m <= width) {
                                             var drawXm = Math.max(0, x1m)
                                             var drawWm = Math.min(width - drawXm, x2m - drawXm)
                                             if (drawWm > 0) {
                                                 ctx.fillRect(drawXm, 0, Math.max(1, drawWm), height)
                                             }
                                         }
                                     }
                                 }
                             }
                            
                            var activeEntries = getLoadedCameraEntries()
                            var N = activeEntries.length
                            var rowHeight = playbackWindow.showMotionOverlay ? 11 : 8
                            var barsTotalHeight = N * rowHeight
                            
                            // Find the start date and end date of the visible range
                            var startDate = new Date(sodTime + panOffsetMs)
                            startDate.setHours(0, 0, 0, 0)
                            var endDate = new Date(sodTime + panOffsetMs + viewDurationMs)
                            endDate.setHours(0, 0, 0, 0)
                            
                            // Draw stacked timeline segments for all active viewports
                            for (var i = 0; i < N; i++) {
                                var cam = activeEntries[i].cam
                                var barColor = activeEntries[i].color
                                var camClockOffsetMs = playbackWindow.getRecorderClockOffsetMs(cam.ip)
                                var rowTopY = height - (N - i) * rowHeight
                                var barY = playbackWindow.showMotionOverlay ? (rowTopY + 3) : rowTopY
                                
                                ctx.fillStyle = barColor
                                
                                // Loop through all visible days
                                for (var d = new Date(startDate); d.getTime() <= endDate.getTime(); d.setDate(d.getDate() + 1)) {
                                    var cacheKey = cam.ip + "_" + cam.channelId + "_" + getDateKey(d)
                                    var camSegments = rootWindow.playbackSegmentsCache[cacheKey]
                                    
                                    var dayStartMs = d.getTime()
                                    var dayEndMs = dayStartMs + 86400000
                                    
                                    if (camSegments === undefined) {
                                        var monthKey = cam.ip + "_" + cam.channelId + "_" + d.getFullYear() + "-" + d.getMonth();
                                        var monthAvail = rootWindow.monthAvailabilitiesCache[monthKey];
                                        if (Array.isArray(monthAvail) && monthAvail.indexOf(d.getDate()) !== -1) {
                                            var startOffset = dayStartMs - sodTime;
                                            var endOffset = dayEndMs - sodTime;
                                            var x1 = (startOffset - panOffsetMs) / msPerPixel;
                                            var x2 = (endOffset - panOffsetMs) / msPerPixel;
                                            
                                            if (x2 >= 0 && x1 <= width) {
                                                var drawX = Math.max(0, x1);
                                                var drawW = Math.max(1, Math.min(width - drawX, x2 - drawX));
                                                ctx.save();
                                                ctx.globalAlpha = 0.25;
                                                ctx.fillStyle = barColor;
                                                ctx.fillRect(drawX, barY, drawW, 6);
                                                ctx.restore();
                                            }
                                        }
                                        continue;
                                    }
                                    
                                    ctx.fillStyle = barColor
                                    for (var k = 0; k < camSegments.length; k++) {
                                        var seg = camSegments[k]
                                        var segStartMs = seg.startTime + camClockOffsetMs
                                        var segEndMs = seg.endTime + camClockOffsetMs
                                        // Draw segments overlapping this day, clamping midnight-crossing segments to [dayStartMs, dayEndMs]
                                        if (segEndMs <= dayStartMs || segStartMs >= dayEndMs) {
                                            continue
                                        }
                                        
                                        var clampedStart = Math.max(segStartMs, dayStartMs)
                                        var clampedEnd = Math.min(segEndMs, dayEndMs)
                                        var startOffset = clampedStart - sodTime
                                        var endOffset = clampedEnd - sodTime
                                        
                                        var x1 = (startOffset - panOffsetMs) / msPerPixel
                                        var x2 = (endOffset - panOffsetMs) / msPerPixel
                                        
                                        if (x2 >= 0 && x1 <= width) {
                                            var drawX = Math.max(0, x1)
                                            var drawW = Math.max(1, Math.min(width - drawX, x2 - drawX))
                                            ctx.fillRect(drawX, barY, drawW, 6)
                                        }
                                    }

                                    if (playbackWindow.showMotionOverlay) {
                                        var camMotion = rootWindow.playbackMotionCache[cacheKey]
                                        if (camMotion && camMotion.length > 0) {
                                            ctx.fillStyle = Theme.svgHex(Theme.timelineMotionBar)
                                            for (var mk = 0; mk < camMotion.length; mk++) {
                                                var mSeg = camMotion[mk]
                                                var mSegStartMs = mSeg.startTime + camClockOffsetMs
                                                var mSegEndMs = mSeg.endTime + camClockOffsetMs
                                                if (mSegEndMs <= dayStartMs || mSegStartMs >= dayEndMs) {
                                                    continue
                                                }
                                                var mClampedStart = Math.max(mSegStartMs, dayStartMs)
                                                var mClampedEnd = Math.min(mSegEndMs, dayEndMs)
                                                var mStartOffset = mClampedStart - sodTime
                                                var mEndOffset = mClampedEnd - sodTime
                                                var mx1 = (mStartOffset - panOffsetMs) / msPerPixel
                                                var mx2 = (mEndOffset - panOffsetMs) / msPerPixel
                                                if (mx2 >= 0 && mx1 <= width) {
                                                    var mDrawX = Math.max(0, mx1)
                                                    var mDrawW = Math.max(1.5, Math.min(width - mDrawX, mx2 - mDrawX))
                                                    ctx.fillRect(mDrawX, rowTopY, mDrawW, 2)
                                                }
                                            }
                                        }
                                    }
                                }
                                
                                // Draw themed backing tag and text label on the left
                                var labelText = cam.cameraName || ("CH " + cam.channelId)
                                ctx.font = "9px sans-serif"
                                var textW = ctx.measureText(labelText).width
                                ctx.fillStyle = Theme.rgba(Theme.bgPanel, 0.90)
                                ctx.fillRect(4, barY, textW + 8, 7)
                                ctx.fillStyle = Theme.svgHex(Theme.textPrimary)
                                ctx.fillText(labelText, 8, barY + 6)
                            }
                            
                            // Draw day boundaries
                            ctx.strokeStyle = Theme.svgHex(Theme.borderStrong)
                            ctx.lineWidth = 2
                            ctx.beginPath()
                            for (var dayOffset = -5; dayOffset <= 5; dayOffset++) {
                                var dayMs = dayOffset * 86400000
                                var dx = (dayMs - panOffsetMs) / msPerPixel
                                if (dx >= 0 && dx <= width) {
                                    ctx.moveTo(dx, 0)
                                    ctx.lineTo(dx, height)
                                    ctx.fillStyle = Theme.svgHex(Theme.primary)
                                    ctx.font = "12px sans-serif"
                                    var d = new Date(currentDate.getTime() + dayMs)
                                    ctx.fillText(Qt.formatDate(d, "yyyy-MM-dd"), dx + 5, 15)
                                }
                            }
                            ctx.stroke()
                            
                            // Draw hour markers (shifted up by barsTotalHeight)
                            ctx.fillStyle = Theme.svgHex(Theme.textSecondary)
                            ctx.font = "10px sans-serif"
                            var startHour = Math.floor(panOffsetMs / 3600000)
                            var endHour = Math.ceil((panOffsetMs + viewDurationMs) / 3600000)
                            
                            for (var h = startHour; h <= endHour; h++) {
                                var hMs = h * 3600000
                                var hx = (hMs - panOffsetMs) / msPerPixel
                                if (hx >= 0 && hx <= width) {
                                    ctx.fillRect(hx, height - barsTotalHeight - 15, 1, 15)
                                    var step = zoomHours > 12 ? 2 : (zoomHours > 6 ? 1 : 0.5)
                                    if (h % step === 0) {
                                        var displayH = ((h % 24) + 24) % 24
                                        ctx.fillText(displayH + ":00", hx + 3, height - barsTotalHeight - 5)
                                    }
                                }
                            }

                            // Minute ticks (shifted up by barsTotalHeight)
                            var minuteInterval = 0;
                            var labelInterval = 0;
                            if (zoomHours <= 1) {
                                minuteInterval = 1;
                                labelInterval = 5;
                            } else if (zoomHours <= 4) {
                                minuteInterval = 5;
                                labelInterval = 15;
                            } else if (zoomHours <= 12) {
                                minuteInterval = 10;
                                labelInterval = 30;
                            }

                            if (minuteInterval > 0) {
                                ctx.fillStyle = Theme.svgHex(Theme.borderStrong)
                                var startMin = Math.floor(panOffsetMs / 60000);
                                var endMin = Math.ceil((panOffsetMs + viewDurationMs) / 60000);
                                for (var m = startMin; m <= endMin; m++) {
                                    if (m % 60 === 0) continue; 
                                    if (m % minuteInterval !== 0) continue;
                                    
                                    var mMs = m * 60000;
                                    var mx = (mMs - panOffsetMs) / msPerPixel;
                                    if (mx >= 0 && mx <= width) {
                                        ctx.fillRect(mx, height - barsTotalHeight - 8, 1, 8);
                                        if (labelInterval > 0 && m % labelInterval === 0) {
                                            ctx.save();
                                            ctx.fillStyle = Theme.svgHex(Theme.textMuted);
                                            ctx.font = "8px sans-serif";
                                            var displayM = ((m % 60) + 60) % 60;
                                            var mStr = (displayM < 10 ? "0" : "") + displayM;
                                            ctx.fillText(":" + mStr, mx + 2, height - barsTotalHeight - 3);
                                            ctx.restore();
                                        }
                                    }
                                }
                            }
                            
                            // Draw playhead
                            var activePlayheadMs = currentPlayheadMs
                            if (mouseArea.isDraggingPlayhead) {
                                  activePlayheadMs = mouseArea.dragPlayheadMs
                            }
                            
                            if (activePlayheadMs !== undefined) {
                                var px = (activePlayheadMs - panOffsetMs) / msPerPixel
                                if (px >= 0 && px <= width) {
                                    ctx.fillStyle = Theme.svgHex(Theme.timelinePlayhead)
                                    ctx.fillRect(px, 0, 2, height)
                                    
                                    if (mouseArea.isDraggingPlayhead) {
                                        ctx.font = "bold 12px sans-serif"
                                        var pt = new Date(currentDate.getTime() + activePlayheadMs)
                                        var ptText = Qt.formatTime(pt, "hh:mm:ss")
                                        var ptW = ctx.measureText(ptText).width
                                        var ptY = Math.max(14, height - barsTotalHeight - 5)
                                        ctx.fillStyle = Theme.rgba(Theme.bgPopup, 0.92)
                                        ctx.fillRect(px + 3, ptY - 12, ptW + 8, 15)
                                        ctx.fillStyle = Theme.svgHex(Theme.textPrimary)
                                        ctx.fillText(ptText, px + 7, ptY)
                                    }
                                }
                            }

                            // Draw loading text overlay
                            if (playbackWindow.isSearchingRecordings) {
                                var isCompact = height < 44;
                                var boxW = isCompact ? 280 : 320;
                                var boxH = isCompact ? 20 : 40;
                                var boxX = width - boxW - 20;
                                var boxY = isCompact ? (height - boxH) / 2 : 20;
                                var r = isCompact ? 6 : 12;
                                
                                // Elegant themed background pill
                                ctx.fillStyle = Theme.rgba(Theme.bgPopup, 0.92)
                                ctx.strokeStyle = Theme.svgHex(Theme.accent)
                                ctx.lineWidth = 1
                                ctx.beginPath()
                                if (typeof ctx.roundRect === "function") {
                                    ctx.roundRect(boxX, boxY, boxW, boxH, r)
                                } else {
                                    ctx.moveTo(boxX + r, boxY)
                                    ctx.lineTo(boxX + boxW - r, boxY)
                                    ctx.arcTo(boxX + boxW, boxY, boxX + boxW, boxY + r, r)
                                    ctx.lineTo(boxX + boxW, boxY + boxH - r, boxY + r)
                                    ctx.arcTo(boxX + boxW, boxY + boxH, boxX + boxW - r, boxY + boxH, r)
                                    ctx.lineTo(boxX + r, boxY + boxH)
                                    ctx.arcTo(boxX, boxY + boxH, boxX, boxY + boxH - r, r)
                                    ctx.lineTo(boxX, boxY + r)
                                    ctx.arcTo(boxX, boxY, boxX + r, boxY, r)
                                    ctx.closePath()
                                }
                                ctx.fill()
                                ctx.stroke()

                                // Loading spinner
                                ctx.save()
                                ctx.translate(boxX + (isCompact ? 16 : 24), boxY + boxH / 2)
                                ctx.rotate(Date.now() / 150)
                                ctx.beginPath()
                                ctx.arc(0, 0, isCompact ? 5 : 8, 0, Math.PI * 1.5)
                                ctx.strokeStyle = Theme.svgHex(Theme.accent)
                                ctx.lineWidth = isCompact ? 1.5 : 2
                                ctx.stroke()
                                ctx.restore()

                                // Text inside pill
                                ctx.fillStyle = Theme.svgHex(Theme.accent)
                                ctx.font = isCompact ? "bold 8px sans-serif" : "bold 10px sans-serif"
                                var text = qsTr("LNG_00122")
                                var textW = ctx.measureText(text).width
                                ctx.fillText(text, boxX + (boxW - textW) / 2 + (isCompact ? 8 : 10), boxY + (isCompact ? 13 : 24))
                            }
                        }
                        
                        MouseArea {
                            id: mouseArea
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            cursorShape: (isDraggingPlayhead || isHoveringPlayhead) ? Qt.SizeHorCursor : (isPanning ? Qt.ClosedHandCursor : Qt.ArrowCursor)
                            property real lastMouseX: -1
                            property real pressX: -1
                            property real pressPanOffsetMs: 0
                            property bool isPanning: false
                            property bool isDraggingPlayhead: false
                            property bool isHoveringPlayhead: false
                            property real dragPlayheadMs: 0

                            onExited: {
                                isHoveringPlayhead = false
                            }

                            onPressed: {
                                if (mouse.button === Qt.RightButton) {
                                    lastMouseX = mouse.x
                                    autoFollowEnabled = false
                                } else if (mouse.button === Qt.LeftButton) {
                                    pressX = mouse.x
                                    pressPanOffsetMs = panOffsetMs
                                    isPanning = false
                                    isDraggingPlayhead = false
                                    autoFollowEnabled = false
                                    var pvMs = zoomHours * 3600000
                                    var pPx = (currentPlayheadMs - panOffsetMs) / (pvMs / width)
                                    if (Math.abs(mouse.x - pPx) <= 8) {
                                        isDraggingPlayhead = true
                                        dragPlayheadMs = currentPlayheadMs
                                        timeline.requestPaint()
                                    }
                                }
                            }
                            
                            onPositionChanged: {
                                 var viewDurationMs = zoomHours * 3600000
                                 var msPerPixel = viewDurationMs / width
                                 var hoverPlayheadPx = (currentPlayheadMs - panOffsetMs) / msPerPixel
                                 isHoveringPlayhead = (Math.abs(mouse.x - hoverPlayheadPx) <= 8)
                                 
                                 if (pressedButtons & Qt.RightButton && lastMouseX >= 0) {
                                     var dx = mouse.x - lastMouseX
                                     panOffsetMs -= dx * msPerPixel
                                     normalizePanOffset(true)
                                     panSearchDebounceTimer.restart()
                                     lastMouseX = mouse.x
                                     timeline.requestPaint()
                                 } else if ((pressedButtons & Qt.LeftButton) && isDraggingPlayhead) {
                                     dragPlayheadMs = panOffsetMs + mouse.x * msPerPixel
                                     timeline.requestPaint()
                                 } else if (pressedButtons & Qt.LeftButton && pressX >= 0) {
                                     var dxL = mouse.x - pressX
                                     if (Math.abs(dxL) > 5 || isPanning) {
                                         isPanning = true
                                         panOffsetMs = pressPanOffsetMs - dxL * msPerPixel
                                         var panShift = normalizePanOffset(true)
                                         if (panShift !== 0) {
                                             pressPanOffsetMs += panShift
                                         }
                                         panSearchDebounceTimer.restart()
                                         timeline.requestPaint()
                                     }
                                 }
                             }

                             onReleased: {
                                 if (mouse.button === Qt.LeftButton && isDraggingPlayhead) {
                                     isDraggingPlayhead = false
                                     pressX = -1
                                     var targetMs = currentDate.getTime() + dragPlayheadMs
                                     var dTarget = new Date(targetMs)
                                     dTarget.setHours(0, 0, 0, 0)
                                     if (dTarget.getTime() !== currentDate.getTime()) {
                                         var dayDiffMs = dTarget.getTime() - currentDate.getTime()
                                         currentDate = dTarget
                                         panOffsetMs -= dayDiffMs
                                         searchRecordingsForDate(currentDate)
                                     }
                                     playAtTime(currentDate, targetMs - currentDate.getTime())
                                     autoFollowEnabled = true
                                     timeline.requestPaint()
                                     return
                                 }
                                 if (mouse.button === Qt.LeftButton) {
                                     var isDrag = isPanning || (pressX >= 0 && Math.abs(mouse.x - pressX) > 5)
                                     if (!isDrag && pressX >= 0) {
                                         // Simple left-click: place the playhead!
                                         var viewDurationMs = zoomHours * 3600000
                                         var msPerPixel = viewDurationMs / width
                                         var clickedMs = panOffsetMs + (mouse.x * msPerPixel)
                                         
                                         playAtTime(currentDate, clickedMs)
                                         autoFollowEnabled = true
                                     } else if (isDrag && panSearchDebounceTimer.running) {
                                         panSearchDebounceTimer.stop()
                                         searchRecordingsForDate(currentDate)
                                     }
                                     isPanning = false
                                     pressX = -1
                                 }
                                 if (mouse.button === Qt.RightButton) {
                                     lastMouseX = -1
                                     if (panSearchDebounceTimer.running) {
                                         panSearchDebounceTimer.stop()
                                         searchRecordingsForDate(currentDate)
                                     }
                                 }
                             }

                             onWheel: {
                                 autoFollowEnabled = false
                                 var viewDurationMs = zoomHours * 3600000
                                 var msPerPixel = viewDurationMs / width
                                 var msAtMouse = panOffsetMs + (wheel.x * msPerPixel)
                                 
                                 if (wheel.angleDelta.y > 0) {
                                     zoomHours = Math.max(0.5, zoomHours * 0.8)
                                 } else {
                                     zoomHours = Math.min(24 * 7, zoomHours * 1.25)
                                 }
                                 
                                 var newMsPerPixel = (zoomHours * 3600000) / width
                                 panOffsetMs = msAtMouse - (wheel.x * newMsPerPixel)
                                 normalizePanOffset(true)
                                 panSearchDebounceTimer.restart()
                                 timeline.requestPaint()
                                 wheel.accepted = true
                             }
                        }
                    }
                }
                }
            }

            MouseArea {
                id: bottomHoverArea
                height: 12
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                hoverEnabled: true
                z: 199
                onContainsMouseChanged: {
                    if (containsMouse) {
                        bottomKeepVisibleTimer.stop();
                    } else if (!bottomPanelMouseArea.containsMouse) {
                        bottomKeepVisibleTimer.start();
                    }
                }
            }


        }
    }

    // Sleek horizontal top bar supporting both "dock" and "fullwidth" styles
    Rectangle {
        id: topToolBar
        readonly property bool isFullWidthBar: Theme.topBarStyle === "fullwidth"
        readonly property bool showToolLabels: isFullWidthBar && Theme.topBarShowToolLabels && width >= Theme.topBarShowToolLabelsMinWidth
        readonly property real topInset: isFullWidthBar ? 0 : Theme.topBarTopHiddenInset
        readonly property real dockDividerW: 1 + 12
        readonly property real dockTotalWidth: Theme.topBarPaddingX * 2 + closeButton.width + Theme.topBarSpacing + archiveWinControlsRow.implicitWidth + Theme.topBarSpacing + archiveToolsRow.implicitWidth + dockDividerW + archiveFoldersRow.implicitWidth + dockDividerW + archiveGridRow.implicitWidth
        height: Theme.topBarHeight + topInset
        width: isFullWidthBar ? parent.width : dockTotalWidth
        anchors.horizontalCenter: parent.horizontalCenter
        color: (!Theme.topBarAllowTransparency || (topToolBar.isFullWidthBar && typeof rootWindow !== "undefined" && rootWindow && rootWindow.effectiveTopBarOverlapMode === "push"))
            ? Theme.topBarBgColor
            : Theme.rgba(Theme.topBarBgColor, Math.max(0.0, Math.min(1.0, (100 - ((typeof rootWindow !== "undefined" && rootWindow) ? rootWindow.liveTopBarBgTransparency : 40)) / 100.0)))
        z: 9999
        radius: isFullWidthBar ? 0 : Theme.topBarRadius

        readonly property bool isShown: !playbackWindow.topBarAutoCollapse || hoverArea.containsMouse || playbackWindow.pointerInTopBar || topToolBarMouseArea.containsMouse || keepVisibleTimer.running
        readonly property real visiblePushHeight: Math.max(0, y + height)

        // In dock mode slides down to y: -topInset so top rounded corners stay off-screen;
        // in fullwidth mode slides cleanly to y: 0.
        y: isShown ? -topInset : -height

        Behavior on y {
            NumberAnimation {
                duration: Theme.topBarAnimDurationMs
                easing.type: Easing.OutCubic
            }
        }

        Rectangle {
            visible: topToolBar.isFullWidthBar && Theme.topBarHasBottomBorder
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Theme.topBarBorderColor
        }

        MouseArea {
            id: topToolBarMouseArea
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: Theme.topBarHeight
            hoverEnabled: true
            onContainsMouseChanged: {
                if (containsMouse) {
                    keepVisibleTimer.stop();
                } else if (!hoverArea.containsMouse && !playbackWindow.pointerInTopBar) {
                    playbackWindow.triggerTopBarHideDelay();
                }
            }

            readonly property real dockStartX: Theme.topBarPaddingX
            readonly property real dockWinX: dockStartX + closeButton.width + Theme.topBarSpacing
            readonly property real dockToolsX: dockWinX + archiveWinControlsRow.implicitWidth + Theme.topBarSpacing
            readonly property real dockFoldersX: dockToolsX + archiveToolsRow.implicitWidth + 13
            readonly property real dockGridX: dockFoldersX + archiveFoldersRow.implicitWidth + 13
            readonly property real fullWinRightX: parent.width - Theme.topBarPaddingX - closeButton.width - Theme.topBarSpacing - archiveWinControlsRow.implicitWidth
            readonly property real fullFoldersRightX: fullWinRightX - Theme.topBarSpacing - 1 - Theme.topBarSpacing - archiveFoldersRow.implicitWidth

            // Close button: far-left solid red pill in KVision dock; far-right quiet button (red on hover) in Cloud fullwidth
            Button {
                id: closeButton
                x: topToolBar.isFullWidthBar ? (parent.width - Theme.topBarPaddingX - width) : Theme.topBarPaddingX
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.topBarButtonSize
                height: Theme.topBarButtonSize

                contentItem: Text {
                    text: "✕"
                    font.bold: !topToolBar.isFullWidthBar
                    font.pixelSize: Theme.fontSizeBase + 2
                    color: topToolBar.isFullWidthBar
                        ? (closeButton.hovered || closeButton.pressed ? Theme.danger : Theme.textPrimary)
                        : Theme.textOnDanger
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }

                background: Rectangle {
                    color: topToolBar.isFullWidthBar
                        ? (closeButton.pressed ? Theme.topBarButtonBgPressed : (closeButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg))
                        : (closeButton.pressed ? Theme.dangerPressed : (closeButton.hovered ? Theme.dangerHover : Theme.dangerBase))
                    radius: Theme.topBarButtonRadius
                }

                onClicked: {
                    playbackWindow.close();
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: closeButton.hovered
                ToolTip.text: qsTr("LNG_00121")
            }

            // Window controls: always [Pin] [Fullscreen] left-to-right
            RowLayout {
                id: archiveWinControlsRow
                width: implicitWidth
                x: topToolBar.isFullWidthBar ? (closeButton.x - Theme.topBarSpacing - width) : (closeButton.x + closeButton.width + Theme.topBarSpacing)
                anchors.verticalCenter: parent.verticalCenter
                height: Theme.topBarHeight
                spacing: Theme.topBarSpacing

                Button {
                    id: pinButton
                    Layout.preferredWidth: Theme.topBarButtonSize
                    Layout.preferredHeight: Theme.topBarButtonSize
                    Layout.alignment: Qt.AlignVCenter
                    hoverEnabled: true

                    property bool isPinned: !playbackWindow.topBarAutoCollapse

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
                                var colorStr = pinButton.isPinned
                                    ? (topToolBar.isFullWidthBar ? Theme.svg(Theme.iconPinActive) : (pinButton.hovered ? Theme.svg(Theme.primaryHover) : Theme.svg(Theme.iconPrimary)))
                                    : (pinButton.hovered ? Theme.svg(Theme.iconPinHover) : Theme.svg(Theme.iconPin));
                                if (pinButton.isPinned) {
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + colorStr + "' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><line x1='12' x2='12' y1='17' y2='22'></line><path d='M5 17h14v-1.76a2 2 0 0 0-.44-1.24l-2.78-3.56A2 2 0 0 1 15 9.2V5a2 2 0 0 0-2-2h-2a2 2 0 0 0-2 2v4.2a2 2 0 0 1-.78 1.24L5.44 14a2 2 0 0 0-.44 1.24Z'></path></svg>";
                                } else {
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><line x1='12' x2='12' y1='17' y2='22'></line><path d='M5 17h14v-1.76a2 2 0 0 0-.44-1.24l-2.78-3.56A2 2 0 0 1 15 9.2V5a2 2 0 0 0-2-2h-2a2 2 0 0 0-2 2v4.2a2 2 0 0 1-.78 1.24L5.44 14a2 2 0 0 0-.44 1.24Z'></path></svg>";
                                }
                            }
                        }
                    }

                    background: Rectangle {
                        color: (topToolBar.isFullWidthBar && pinButton.isPinned)
                            ? Theme.bgSelected
                            : (pinButton.pressed ? Theme.topBarButtonBgPressed : (pinButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg))
                        radius: Theme.topBarButtonRadius
                        border.color: (topToolBar.isFullWidthBar && pinButton.isPinned)
                            ? Theme.accent
                            : (pinButton.isPinned
                                ? (pinButton.hovered ? Theme.primaryHover : Theme.primary)
                                : (pinButton.hovered ? Theme.borderHover : Theme.topBarButtonBorder))
                        border.width: pinButton.isPinned ? 1 : Theme.topBarButtonBorderWidth
                    }

                    onClicked: {
                        playbackWindow.topBarAutoCollapse = !playbackWindow.topBarAutoCollapse;
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: pinButton.hovered
                    ToolTip.text: pinButton.isPinned ? qsTr("LNG_00120") : qsTr("LNG_00119")
                }

                Button {
                    id: fullScreenBtn
                    Layout.preferredWidth: Theme.topBarButtonSize
                    Layout.preferredHeight: Theme.topBarButtonSize
                    Layout.alignment: Qt.AlignVCenter
                    hoverEnabled: true

                    property bool isActive: playbackWindow.visibility === Window.FullScreen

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
                                var colorStr = topToolBar.isFullWidthBar
                                    ? Theme.svg(fullScreenBtn.isActive ? Theme.iconFullscreenActive : (fullScreenBtn.hovered ? Theme.iconFullscreenHover : Theme.iconFullscreen))
                                    : (fullScreenBtn.hovered ? Theme.svg(Theme.iconAccent) : (fullScreenBtn.isActive ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconFullscreen)));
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
                        border.color: fullScreenBtn.hovered ? (topToolBar.isFullWidthBar ? Theme.borderHover : Theme.accent) : Theme.topBarButtonBorder
                        border.width: (!topToolBar.isFullWidthBar && fullScreenBtn.hovered) ? 1 : Theme.topBarButtonBorderWidth
                    }

                    onClicked: {
                        toggleWindowFullScreen();
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: fullScreenBtn.hovered
                    ToolTip.text: fullScreenBtn.isActive ? qsTr("LNG_00118") : qsTr("LNG_00117")
                }
            }

            Rectangle {
                id: archiveCloudWinDivider
                visible: topToolBar.isFullWidthBar
                x: archiveWinControlsRow.x - Theme.topBarSpacing - 1
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: Theme.topBarDividerHeight
                color: Theme.topBarDividerColor
            }

            // Folders row: Recordings & Snapshots
            RowLayout {
                id: archiveFoldersRow
                width: implicitWidth
                x: topToolBar.isFullWidthBar ? parent.fullFoldersRightX : parent.dockFoldersX
                anchors.verticalCenter: parent.verticalCenter
                height: Theme.topBarHeight
                spacing: Theme.topBarSpacing

                Button {
                    id: openRecordingsFolderBtn
                    padding: 0
                    leftPadding: topToolBar.showToolLabels ? 12 : 0
                    rightPadding: topToolBar.showToolLabels ? 12 : 0
                    implicitWidth: topToolBar.showToolLabels ? (recFolderRow.implicitWidth + leftPadding + rightPadding) : Theme.topBarButtonSize
                    Layout.preferredWidth: implicitWidth
                    Layout.preferredHeight: Theme.topBarButtonSize
                    Layout.alignment: Qt.AlignVCenter
                    hoverEnabled: true

                    contentItem: Item {
                        Row {
                            id: recFolderRow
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
                                var colorStr = topToolBar.isFullWidthBar
                                    ? Theme.svg(openRecordingsFolderBtn.hovered ? Theme.iconHover : Theme.iconDefault)
                                    : (openRecordingsFolderBtn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted));
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M23 7l-7 5 7 5V7z'></path><rect x='1' y='5' width='15' height='14' rx='2' ry='2'></rect></svg>";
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
                        color: openRecordingsFolderBtn.pressed ? Theme.topBarButtonBgPressed : (openRecordingsFolderBtn.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                        radius: Theme.topBarButtonRadius
                        border.color: openRecordingsFolderBtn.hovered ? (topToolBar.isFullWidthBar ? Theme.borderHover : Theme.accent) : Theme.topBarButtonBorder
                        border.width: (!topToolBar.isFullWidthBar && openRecordingsFolderBtn.hovered) ? 1 : Theme.topBarButtonBorderWidth
                    }

                    onClicked: {
                        var path = getVideoPath();
                        if (path !== "") {
                            Context.openLocalFolder(path);
                        }
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: openRecordingsFolderBtn.hovered
                    ToolTip.text: qsTr("LNG_00112")
                }

                Button {
                    id: openSnapshotsFolderBtn
                    padding: 0
                    leftPadding: topToolBar.showToolLabels ? 12 : 0
                    rightPadding: topToolBar.showToolLabels ? 12 : 0
                    implicitWidth: topToolBar.showToolLabels ? (snapFolderRow.implicitWidth + leftPadding + rightPadding) : Theme.topBarButtonSize
                    Layout.preferredWidth: implicitWidth
                    Layout.preferredHeight: Theme.topBarButtonSize
                    Layout.alignment: Qt.AlignVCenter
                    hoverEnabled: true

                    contentItem: Item {
                        Row {
                            id: snapFolderRow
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
                                var colorStr = topToolBar.isFullWidthBar
                                    ? Theme.svg(openSnapshotsFolderBtn.hovered ? Theme.iconHover : Theme.iconDefault)
                                    : (openSnapshotsFolderBtn.hovered ? Theme.svg(Theme.iconPrimary) : Theme.svg(Theme.iconMuted));
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z'></path><circle cx='12' cy='13' r='4'></circle></svg>";
                            }
                        }
                        Text {
                            visible: topToolBar.showToolLabels
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("LNG_01120")
                            font.pixelSize: Theme.fontSizeMd
                            color: Theme.textPrimary
                        }
                        }
                    }

                    background: Rectangle {
                        color: openSnapshotsFolderBtn.pressed ? Theme.topBarButtonBgPressed : (openSnapshotsFolderBtn.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                        radius: Theme.topBarButtonRadius
                        border.color: openSnapshotsFolderBtn.hovered ? (topToolBar.isFullWidthBar ? Theme.borderHover : Theme.primary) : Theme.topBarButtonBorder
                        border.width: (!topToolBar.isFullWidthBar && openSnapshotsFolderBtn.hovered) ? 1 : Theme.topBarButtonBorderWidth
                    }

                    onClicked: {
                        var path = getSnapshotPath();
                        if (path !== "") {
                            Context.openLocalFolder(path);
                        }
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: openSnapshotsFolderBtn.hovered
                    ToolTip.text: qsTr("LNG_00111")
                }
            }

            Rectangle {
                id: archiveToolsDivider
                x: topToolBar.isFullWidthBar
                    ? (parent.fullFoldersRightX - Theme.topBarSpacing - 1)
                    : (parent.dockFoldersX - 7)
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: Theme.topBarDividerHeight
                color: Theme.topBarDividerColor
            }

            // Toggle tools row: Sidebar & Timeline
            RowLayout {
                id: archiveToolsRow
                width: implicitWidth
                x: topToolBar.isFullWidthBar
                    ? (parent.fullFoldersRightX - Theme.topBarSpacing - 1 - Theme.topBarSpacing - width)
                    : parent.dockToolsX
                anchors.verticalCenter: parent.verticalCenter
                height: Theme.topBarHeight
                spacing: Theme.topBarSpacing

                Button {
                    id: sidebarToggleBtn
                    padding: 0
                    leftPadding: topToolBar.showToolLabels ? 12 : 0
                    rightPadding: topToolBar.showToolLabels ? 12 : 0
                    implicitWidth: topToolBar.showToolLabels ? (sidebarToggleRow.implicitWidth + leftPadding + rightPadding) : Theme.topBarButtonSize
                    Layout.preferredWidth: implicitWidth
                    Layout.preferredHeight: Theme.topBarButtonSize
                    Layout.alignment: Qt.AlignVCenter
                    hoverEnabled: true

                    contentItem: Item {
                        Row {
                            id: sidebarToggleRow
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
                                var colorStr = topToolBar.isFullWidthBar
                                    ? Theme.svg(playbackWindow.sidebarVisible ? Theme.iconSidebarActive : (sidebarToggleBtn.hovered ? Theme.iconHover : Theme.iconDefault))
                                    : (playbackWindow.sidebarVisible
                                        ? (sidebarToggleBtn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconSidebarActive))
                                        : (sidebarToggleBtn.hovered ? Theme.svg(Theme.iconSidebarHover) : Theme.svg(Theme.iconSidebar)));
                                if (playbackWindow.sidebarVisible) {
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='3' width='18' height='18' rx='2' ry='2'></rect><line x1='9' y1='3' x2='9' y2='21'></line><path d='M3 3h6v18H3z' fill='" + colorStr + "' fill-opacity='0.2'></path></svg>";
                                } else {
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='3' width='18' height='18' rx='2' ry='2' stroke-dasharray='4,3'></rect></svg>";
                                }
                            }
                        }
                        Text {
                            visible: topToolBar.showToolLabels
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("LNG_00164")
                            font.pixelSize: Theme.fontSizeMd
                            color: Theme.textPrimary
                        }
                        }
                    }

                    background: Rectangle {
                        color: (topToolBar.isFullWidthBar && playbackWindow.sidebarVisible)
                            ? Theme.bgSelected
                            : (sidebarToggleBtn.pressed ? Theme.topBarButtonBgPressed : (sidebarToggleBtn.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg))
                        radius: Theme.topBarButtonRadius
                        border.color: playbackWindow.sidebarVisible
                            ? (sidebarToggleBtn.hovered ? Theme.accentHover : Theme.accent)
                            : (sidebarToggleBtn.hovered ? Theme.borderHover : Theme.topBarButtonBorder)
                        border.width: (playbackWindow.sidebarVisible || (!topToolBar.isFullWidthBar && sidebarToggleBtn.hovered)) ? 1 : Theme.topBarButtonBorderWidth
                    }

                    onClicked: {
                        playbackWindow.sidebarVisible = !playbackWindow.sidebarVisible;
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: sidebarToggleBtn.hovered
                    ToolTip.text: playbackWindow.sidebarVisible ? qsTr("LNG_00116") : qsTr("LNG_00115")
                }

                Button {
                    id: timelineToggleBtn
                    padding: 0
                    leftPadding: topToolBar.showToolLabels ? 12 : 0
                    rightPadding: topToolBar.showToolLabels ? 12 : 0
                    implicitWidth: topToolBar.showToolLabels ? (timelineToggleRow.implicitWidth + leftPadding + rightPadding) : Theme.topBarButtonSize
                    Layout.preferredWidth: implicitWidth
                    Layout.preferredHeight: Theme.topBarButtonSize
                    Layout.alignment: Qt.AlignVCenter
                    hoverEnabled: true

                    contentItem: Item {
                        Row {
                            id: timelineToggleRow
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
                                var colorStr = topToolBar.isFullWidthBar
                                    ? Theme.svg(!playbackWindow.hideTimelineOption ? Theme.iconActive : (timelineToggleBtn.hovered ? Theme.iconHover : Theme.iconDefault))
                                    : (!playbackWindow.hideTimelineOption
                                        ? (timelineToggleBtn.hovered ? Theme.svg(Theme.okHover) : Theme.svg(Theme.ok))
                                        : (timelineToggleBtn.hovered ? Theme.svg(Theme.iconHover) : Theme.svg(Theme.iconMuted)));
                                if (!playbackWindow.hideTimelineOption) {
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='10'></circle><polyline points='12 6 12 12 16 14'></polyline></svg>";
                                } else {
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='10'></circle><polyline points='12 6 12 12 16 14'></polyline><line x1='4' y1='4' x2='20' y2='20'></line></svg>";
                                }
                            }
                        }
                        Text {
                            visible: topToolBar.showToolLabels
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("LNG_01119")
                            font.pixelSize: Theme.fontSizeMd
                            color: Theme.textPrimary
                        }
                        }
                    }

                    background: Rectangle {
                        color: (topToolBar.isFullWidthBar && !playbackWindow.hideTimelineOption)
                            ? Theme.bgSelected
                            : (timelineToggleBtn.pressed ? Theme.topBarButtonBgPressed : (timelineToggleBtn.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg))
                        radius: Theme.topBarButtonRadius
                        border.color: !playbackWindow.hideTimelineOption
                            ? (topToolBar.isFullWidthBar ? Theme.accent : (timelineToggleBtn.hovered ? Theme.okHover : Theme.okBorder))
                            : (timelineToggleBtn.hovered ? Theme.borderHover : Theme.topBarButtonBorder)
                        border.width: (!playbackWindow.hideTimelineOption || (!topToolBar.isFullWidthBar && timelineToggleBtn.hovered)) ? 1 : Theme.topBarButtonBorderWidth
                    }

                    onClicked: {
                        playbackWindow.hideTimelineOption = !playbackWindow.hideTimelineOption;
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: timelineToggleBtn.hovered
                    ToolTip.text: playbackWindow.hideTimelineOption ? qsTr("LNG_00114") : qsTr("LNG_00113")
                }
            }

            Rectangle {
                id: archiveGridDivider
                visible: !topToolBar.isFullWidthBar
                x: parent.dockGridX - 7
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: Theme.topBarDividerHeight
                color: Theme.topBarDividerColor
            }

            // Grid layout selector: flush flat tabs on left in Cloud fullwidth; rounded pills on right in KVision dock
            RowLayout {
                id: archiveGridRow
                width: implicitWidth
                x: topToolBar.isFullWidthBar ? Theme.topBarPaddingX : parent.dockGridX
                anchors.verticalCenter: parent.verticalCenter
                height: Theme.topBarHeight
                spacing: topToolBar.isFullWidthBar ? 0 : Theme.topBarSpacing

                Repeater {
                    model: ["1x1", "1x2", "2x1", "2x2"]
                    delegate: Button {
                        id: gridBtn
                        text: modelData
                        Layout.preferredWidth: topToolBar.isFullWidthBar ? 54 : Math.max(34, Theme.topBarButtonSize + 4)
                        Layout.preferredHeight: topToolBar.isFullWidthBar ? Theme.topBarHeight : Theme.topBarButtonSize
                        Layout.alignment: Qt.AlignVCenter
                        hoverEnabled: true

                        property bool isActive: {
                            if (modelData === "1x1") return gridLayoutColumns === 1 && gridLayoutRows === 1;
                            if (modelData === "1x2") return gridLayoutColumns === 1 && gridLayoutRows === 2;
                            if (modelData === "2x1") return gridLayoutColumns === 2 && gridLayoutRows === 1;
                            if (modelData === "2x2") return gridLayoutColumns === 2 && gridLayoutRows === 2;
                            return false;
                        }

                        contentItem: Text {
                            text: gridBtn.text
                            font.bold: !topToolBar.isFullWidthBar
                            font.pixelSize: topToolBar.isFullWidthBar ? Theme.badgeViewFontSize : 10
                            color: gridBtn.isActive ? Theme.badgeViewTextActive : (gridBtn.hovered ? Theme.badgeViewTextHover : Theme.badgeViewText)
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        background: Rectangle {
                            color: gridBtn.isActive
                                ? Theme.badgeViewBgActive
                                : (gridBtn.pressed ? Theme.topBarButtonBgPressed : (gridBtn.hovered ? Theme.topBarButtonBgHover : (topToolBar.isFullWidthBar ? "transparent" : Theme.topBarButtonBg)))
                            radius: topToolBar.isFullWidthBar ? 0 : Theme.topBarButtonRadius
                            border.color: topToolBar.isFullWidthBar ? "transparent" : (gridBtn.isActive ? Theme.badgeViewBorderActive : (gridBtn.hovered ? Theme.borderHover : Theme.topBarButtonBorder))
                            border.width: topToolBar.isFullWidthBar ? 0 : ((gridBtn.isActive || gridBtn.hovered) ? 1 : Theme.topBarButtonBorderWidth)

                            Rectangle {
                                visible: topToolBar.isFullWidthBar && gridBtn.isActive
                                anchors.bottom: parent.bottom
                                width: parent.width
                                height: Theme.badgeViewUnderlineHeight
                                color: Theme.badgeViewBorderActive
                            }
                        }

                        onClicked: {
                            if (modelData === "1x1") {
                                gridLayoutColumns = 1;
                                gridLayoutRows = 1;
                            } else if (modelData === "1x2") {
                                gridLayoutColumns = 1;
                                gridLayoutRows = 2;
                            } else if (modelData === "2x1") {
                                gridLayoutColumns = 2;
                                gridLayoutRows = 1;
                            } else if (modelData === "2x2") {
                                gridLayoutColumns = 2;
                                gridLayoutRows = 2;
                            }

                            var maxCams = gridLayoutColumns * gridLayoutRows;
                            resizeActivePlayersList(maxCams);
                        }
                    }
                }
            }
        }
    }

    // Top edge mouse detection area for sliding bar
    MouseArea {
        id: hoverArea
        height: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.viewSettings) ? rootWindow.viewSettings.topBarTriggerHeight : 12
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        z: 9998
        onContainsMouseChanged: {
            if (containsMouse) {
                keepVisibleTimer.stop();
            } else if (!topToolBarMouseArea.containsMouse && !playbackWindow.pointerInTopBar) {
                playbackWindow.triggerTopBarHideDelay();
            }
        }
    }

    Rectangle {
        id: archiveDragGhost
        z: 10000
        visible: archiveDrag.active
        x: Math.max(4, Math.min(playbackWindow.width - width - 4, archiveDrag.pointerX + 14))
        y: Math.max(4, Math.min(playbackWindow.height - height - 4, archiveDrag.pointerY + 14))
        width: archiveDragGhostRow.implicitWidth + 16
        height: archiveDragGhostRow.implicitHeight + 10
        radius: 6
        color: Theme.rgba(Theme.bgPopup, 0.94)
        border.width: 1
        border.color: (archiveDrag.targetIndex >= 0 && !(archiveDrag.mode === "viewport" && archiveDrag.targetIndex === archiveDrag.sourceIndex))
                      ? Theme.accent
                      : Theme.primary

        RowLayout {
            id: archiveDragGhostRow
            anchors.centerIn: parent
            spacing: 6

            Image {
                Layout.preferredWidth: 13
                Layout.preferredHeight: 13
                source: {
                    var validTarget = (archiveDrag.targetIndex >= 0 && !(archiveDrag.mode === "viewport" && archiveDrag.targetIndex === archiveDrag.sourceIndex));
                    var c = validTarget ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconPrimary);
                    if (archiveDrag.mode === "sidebar") {
                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2.1' stroke-linecap='round' stroke-linejoin='round'><path d='M23 7l-7 5 7 5V7z'/><rect x='1' y='5' width='15' height='14' rx='2' ry='2'/></svg>";
                    }
                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2.1' stroke-linecap='round' stroke-linejoin='round'><polyline points='16 3 21 3 21 8'/><line x1='4' y1='20' x2='21' y2='3'/><polyline points='21 16 21 21 16 21'/><line x1='15' y1='15' x2='21' y2='21'/><line x1='4' y1='4' x2='9' y2='9'/></svg>";
                }
            }

            Text {
                text: archiveDrag.label
                color: Theme.textBright
                font.pixelSize: 11
                font.bold: true
                elide: Text.ElideRight
                Layout.maximumWidth: 200
            }
        }
    }

    SnapshotSavedDialog {
        id: rootSnapshotSavedDialog
        z: 99999
    }
}
