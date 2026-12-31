import QtQuick 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import Qt.labs.settings 1.0
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Hikvision 1.0
import CCTV_Viewer.Utils 1.0
import CCTV_Viewer.Themes 1.0

ColumnLayout {
    id: rootPanel

    spacing: 12
    Layout.fillWidth: true
    Layout.margins: 10

    // Persist active recorders in application settings as JSON
    // Format: [{"ip":"...", "port":8000, "username":"...", "password":"...", "cameras":[{"channelId":1, "name":"..."}]}]
    property var recorders: []

    // Map of active session IPs (IP -> bool)
    property var activeSessionIps: ({})

    // Map of thumbnail generation progress per NVR IP: { "192.168.1.100": { completed: 2, total: 8, percent: 25 } }
    property var thumbnailProgressMap: ({})

    property int layoutRevision: 0
    property bool revealStreamKey: false

    property bool isDraggingRecorder: false
    property bool thumbnailsCollapsedDefault: false
    property var collapsedThumbnailsMap: ({})
    readonly property bool hasAnyRecorderWithCameras: {
        var recs = rootPanel.recorders || [];
        for (var i = 0; i < recs.length; ++i) {
            if (recs[i] && rootPanel.countActiveCameras(recs[i].cameras) > 0) {
                return true;
            }
        }
        return false;
    }
    readonly property bool allThumbnailsCollapsed: {
        var recs = rootPanel.recorders || [];
        var defCollapsed = rootPanel.thumbnailsCollapsedDefault;
        var map = rootPanel.collapsedThumbnailsMap || {};
        var anyWithCams = false;
        for (var i = 0; i < recs.length; ++i) {
            var r = recs[i];
            if (!r || rootPanel.countActiveCameras(r.cameras) === 0) continue;
            anyWithCams = true;
            var ip = r.ip || "";
            var isCollapsed = Object.prototype.hasOwnProperty.call(map, ip) ? !!map[ip] : defCollapsed;
            if (!isCollapsed) return false;
        }
        return anyWithCams;
    }
    property bool formOpen: false
    readonly property bool formVisible: formOpen || editingIndex !== -1 || recorders.length === 0
    readonly property bool sideBySide: width >= 820
    signal scrollToTopRequested()

    function normalizeHost(rawIp) {
        var s = String(rawIp || "").trim();
        var schemeIdx = s.indexOf("://");
        if (schemeIdx >= 0) {
            s = s.substring(schemeIdx + 3);
        }
        var slashIdx = s.indexOf("/");
        if (slashIdx >= 0) {
            s = s.substring(0, slashIdx);
        }
        var atIdx = s.lastIndexOf("@");
        if (atIdx >= 0) {
            s = s.substring(atIdx + 1);
        }
        if (s.length > 0 && s.charAt(0) === "[") {
            var closeBracket = s.indexOf("]");
            if (closeBracket > 1) {
                return s.substring(1, closeBracket).trim();
            }
        } else {
            var parts = s.split(":");
            if (parts.length === 2) {
                s = parts[0];
            }
        }
        return s.trim();
    }

    function rewriteLayoutViewportUrls(layout, oldIp, newIp) {
        if (!layout) return;
        var oldNorm = normalizeHost(oldIp).toLowerCase();
        var newNorm = normalizeHost(newIp);
        if (oldNorm === "" || newNorm === "") return;
        var urlHost = newNorm.indexOf(":") !== -1 ? ("[" + newNorm + "]") : newNorm;
        var vpCount = typeof layout.count === "function" ? layout.count() : (layout.count || 0);
        for (var k = 0; k < vpCount; ++k) {
            var vp = layout.get(k);
            if (!vp || !vp.url) continue;
            var uriStr = String(vp.url);
            if (uriStr.indexOf("hikvision://") === -1) continue;
            var vpIp = normalizeHost(uriStr).toLowerCase();
            if (vpIp === oldNorm) {
                var idx = uriStr.indexOf("hikvision://");
                var content = uriStr.substring(idx + 12);
                var slashIdx = content.indexOf("/");
                var chanId = (slashIdx !== -1 && slashIdx + 1 < content.length) ? content.substring(slashIdx + 1) : "1";
                var newUrl = "hikvision://" + urlHost + "/" + chanId;
                if (vp.url === newUrl) {
                    vp.url = ""; // force refresh
                }
                vp.url = newUrl;
                if (vp.secondaryUrl && String(vp.secondaryUrl).indexOf("hikvision://") !== -1) {
                    vp.secondaryUrl = newUrl;
                }
            }
        }
    }

    function rewriteCustomLayoutsRecorderIp(oldIp, newIp) {
        if (typeof layoutsCollectionModel === "undefined" || !layoutsCollectionModel) return;
        for (var j = 0; j < layoutsCollectionModel.count; ++j) {
            var l = layoutsCollectionModel.get(j);
            if (l && !l.isNvr) {
                rewriteLayoutViewportUrls(l, oldIp, newIp);
            }
        }
    }

    function resetFormFields() {
        rootPanel.editingIndex = -1;
        rootPanel.formOpen = false;
        nameField.text = "";
        ipField.text = "";
        portField.text = "8000";
        httpPortField.text = "80";
        rtspPortField.text = "554";
        userField.text = "admin";
        passField.text = "";
        streamKeyField.text = "";
        rootPanel.revealStreamKey = false;
        rtspTransportField.currentIndex = 0;
        remoteRecorderCheckBox.checked = false;
        rootPanel.hasPortTestResult = false;
        rootPanel.testedSdkLoginStatus = "";
        rootPanel.testedSdkLoginMs = -1;
        rootPanel.testedSdkLoginError = 0;
        rootPanel.statusMessage = "";
    }

    function saveEditedRecorderWithoutDiscovery() {
        if (editingIndex < 0 || editingIndex >= recorders.length) return;
        var newIp = normalizeHost(ipField.text);
        if (newIp === "" || passField.text === "") {
            statusColor = Theme.dangerBright;
            statusMessage = qsTr("LNG_00089");
            return;
        }
        var oldRec = recorders[editingIndex];
        var oldIp = oldRec.ip || "";
        var oldNorm = normalizeHost(oldIp).toLowerCase();
        var hostChanged = (oldNorm !== newIp.toLowerCase());
        var oldSdkP = parseInt(oldRec.sdkPort || oldRec.port, 10) || 8000;
        var sdkP = parseInt(portField.text, 10) || 8000;
        var httpP = parseInt(httpPortField.text, 10) || 80;
        var rtspP = parseInt(rtspPortField.text, 10) || 554;
        var newUser = userField.text.trim();
        var newPass = passField.text;
        var rtspTransport = rtspTransportField.currentText === "TCP" ? "tcp" : (rtspTransportField.currentText === "UDP" ? "udp" : "");

        if (hostChanged || oldSdkP !== sdkP || String(oldRec.username || "") !== newUser || String(oldRec.password || "") !== newPass) {
            HikvisionManager.logout(oldIp);
        }

        var updatedCameras = [];
        var srcCams = oldRec.cameras || [];
        for (var ci = 0; ci < srcCams.length; ++ci) {
            var camCopy = Object.assign({}, srcCams[ci]);
            if (hostChanged) {
                camCopy.recorderIp = newIp;
            }
            updatedCameras.push(camCopy);
        }

        var arr = recorders.slice();
        arr[editingIndex] = {
            name: nameField.text.trim(),
            ip: newIp,
            port: sdkP,
            sdkPort: sdkP,
            httpPort: httpP,
            rtspPort: rtspP,
            username: newUser,
            password: newPass,
            streamKey: streamKeyField.text,
            cameras: updatedCameras,
            rtspTransport: rtspTransport,
            remoteRecorder: remoteRecorderCheckBox.checked,
            disablePtz: !!oldRec.disablePtz
        };
        recorders = arr;
        saveRecorders();
        migrateCollapsedThumbnailIp(oldIp, newIp);

        var trimmedName = nameField.text.trim();
        var nvrIdx = (typeof rootWindow !== "undefined" && rootWindow && rootWindow.findNvrLayoutIndex)
            ? rootWindow.findNvrLayoutIndex(oldIp)
            : -1;
        if (nvrIdx >= 0) {
            var target = layoutsCollectionModel.get(nvrIdx);
            if (target) {
                target.nvrIp = newIp;
                target.name = trimmedName || newIp;
                if (hostChanged) {
                    rewriteLayoutViewportUrls(target, oldIp, newIp);
                }
            }
        } else {
            for (var j = 0; j < layoutsCollectionModel.count; ++j) {
                var l = layoutsCollectionModel.get(j);
                if (l && l.isNvr && normalizeHost(l.nvrIp).toLowerCase() === oldNorm) {
                    l.nvrIp = newIp;
                    l.name = trimmedName || newIp;
                    if (hostChanged) {
                        rewriteLayoutViewportUrls(l, oldIp, newIp);
                    }
                }
            }
        }
        if (hostChanged) {
            rewriteCustomLayoutsRecorderIp(oldIp, newIp);
        }
        rootPanel.layoutRevision++;
        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.flushSettingsToDisk) {
            rootWindow.flushSettingsToDisk();
        }
        resetFormFields();
    }

    // Live UX feedback state
    property string statusMessage: ""
    property string statusColor: Theme.primary

    // Track NVR editing state
    property int editingIndex: -1
    property bool isDiscovering: false
    property bool isTestingPorts: false
    property bool hasPortTestResult: false
    property int testedSdkPort: 8000
    property int testedHttpPort: 80
    property int testedRtspPort: 554
    property bool testedSdkOpen: false
    property bool testedHttpOpen: false
    property bool testedRtspOpen: false
    property int testedSdkMs: -1
    property int testedHttpMs: -1
    property int testedRtspMs: -1
    property string testedSdkLoginStatus: ""
    property int testedSdkLoginMs: -1
    property int testedSdkLoginError: 0
    property string lastDiscoveredIp: ""
    property int lastDiscoveredRtspPort: 554

    // ── NvrCamerasWindow Component ──────────────────────────────────────
    // Declared here (outside the Repeater) so its QML creation context
    // belongs to rootPanel, NOT to any Repeater delegate.  When the
    // Repeater rebuilds its delegates (e.g. after loadRecorders()),
    // already-opened NvrCamerasWindow instances keep a valid context
    // because rootPanel is never destroyed.
    Component {
        id: nvrCamerasWindowComponent
        NvrCamerasWindow {}
    }

    function openCamerasWindow(recorderData) {
        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.openNvrCamerasWindow) {
            rootWindow.openNvrCamerasWindow(recorderData);
        } else {
            var win = nvrCamerasWindowComponent.createObject(rootWindow);
            win.recorder = JSON.parse(JSON.stringify(recorderData));
            win.show();
        }
    }

    Component.onCompleted: {
        loadRecorders();
        loadThumbnailCollapseState();
    }

    onVisibleChanged: {
        if (visible) {
            refreshRecorders();
            rootPanel.layoutRevision++;
        }
    }

    Connections {
        target: ThumbnailProvider
        function onThumbnailProgress(ip, completed, total) {
            var m = Object.assign({}, rootPanel.thumbnailProgressMap);
            var pct = (total > 0) ? Math.round((completed * 100) / total) : 0;
            m[ip] = { completed: completed, total: total, percent: pct };
            rootPanel.thumbnailProgressMap = m;
        }
        function onThumbnailFinished(ip) {
            var m = Object.assign({}, rootPanel.thumbnailProgressMap);
            delete m[ip];
            rootPanel.thumbnailProgressMap = m;
        }
    }

    Connections {
        target: (typeof rootWindow !== "undefined" && rootWindow) ? rootWindow : null
        function onHikvisionRecordersJsonChanged() {
            if (!rootPanel.isDraggingRecorder) {
                var cur = JSON.stringify(rootPanel.recorders);
                if (cur !== rootWindow.hikvisionRecordersJson) {
                    rootPanel.loadRecorders();
                }
            }
        }
    }

    Connections {
        target: (typeof layoutsCollectionModel !== "undefined" && layoutsCollectionModel) ? layoutsCollectionModel : null
        function onChanged() {
            rootPanel.layoutRevision++;
        }
        function onCountChanged() {
            rootPanel.layoutRevision++;
        }
        function onLayoutMoved(from, to) {
            rootPanel.layoutRevision++;
        }
    }

    Connections {
        target: HikvisionManager
        function onSessionStatusChanged(ip, loggedIn) {
            var key = rootPanel.normalizeHost(ip);
            if (key === "") return;
            var states = Object.assign({}, rootPanel.activeSessionIps);
            states[key] = loggedIn;
            rootPanel.activeSessionIps = states;
        }

        function onSdkLoginTestFinished(ip, status, elapsedMs, errorCode) {
            if (!rootPanel.isTestingPorts) return;
            rootPanel.testedSdkLoginStatus = status;
            rootPanel.testedSdkLoginMs = elapsedMs;
            rootPanel.testedSdkLoginError = errorCode;
        }

        function onPortsTestFinished(ip, sdkOpen, httpOpen, rtspOpen, sdkMs, httpMs, rtspMs) {
            if (!rootPanel.isTestingPorts) return;
            rootPanel.isTestingPorts = false;
            rootPanel.hasPortTestResult = true;
            rootPanel.testedSdkOpen = sdkOpen;
            rootPanel.testedHttpOpen = httpOpen;
            rootPanel.testedRtspOpen = rtspOpen;
            rootPanel.testedSdkMs = sdkMs;
            rootPanel.testedHttpMs = httpMs;
            rootPanel.testedRtspMs = rtspMs;
        }

        function onRtspPortChecked(ip, rtspPort, open) {
            if (!open && rootPanel.lastDiscoveredIp !== ""
                    && ip === rootPanel.lastDiscoveredIp
                    && rtspPort === rootPanel.lastDiscoveredRtspPort) {
                rootPanel.statusColor = Theme.sliderHandleHover;
                rootPanel.statusMessage = qsTr("LNG_00580").arg(rtspPort);
                rootPanel.lastDiscoveredIp = "";
            }
        }

        function onDiscoveryFinished(ip, cameras, success, errorMsg) {
            if (!rootPanel.isDiscovering) return;
            rootPanel.isDiscovering = false;

            if (!success) {
                rootPanel.statusColor = Theme.dangerBright;
                rootPanel.statusMessage = errorMsg || qsTr("LNG_00099");
                return;
            }

            var sdkP = parseInt(portField.text) || 8000;
            var httpP = parseInt(httpPortField.text) || 80;
            var rtspP = parseInt(rtspPortField.text) || 554;
            var rtspTransport = rtspTransportField.currentText === "TCP" ? "tcp" : (rtspTransportField.currentText === "UDP" ? "udp" : "");

            if (rootPanel.editingIndex !== -1 && rootPanel.recorders[rootPanel.editingIndex] && rootPanel.recorders[rootPanel.editingIndex].cameras) {
                var prevCams = rootPanel.recorders[rootPanel.editingIndex].cameras;
                var prevMeta = {};
                for (var pm = 0; pm < prevCams.length; ++pm) {
                    if (prevCams[pm]) {
                        prevMeta[String(prevCams[pm].channelId)] = prevCams[pm];
                    }
                }
                for (var nc = 0; nc < cameras.length; ++nc) {
                    var meta = prevMeta[String(cameras[nc].channelId)];
                    if (meta) {
                        if (meta.customName !== undefined && meta.customName !== "") {
                            cameras[nc].customName = meta.customName;
                        }
                        if (meta.disabled === true) {
                            cameras[nc].disabled = true;
                        }
                        if (meta.disablePtz === true) {
                            cameras[nc].disablePtz = true;
                        }
                        if (meta.videoFillMode === "fill" || meta.videoFillMode === "fit" || meta.videoFillMode === "stretch") {
                            cameras[nc].videoFillMode = meta.videoFillMode;
                        }
                    }
                }
            }

            var prevDisablePtz = false;
            if (rootPanel.editingIndex !== -1 && rootPanel.recorders[rootPanel.editingIndex]) {
                prevDisablePtz = !!rootPanel.recorders[rootPanel.editingIndex].disablePtz;
            } else {
                for (var dp = 0; dp < rootPanel.recorders.length; ++dp) {
                    if (rootPanel.recorders[dp] && rootPanel.recorders[dp].ip === ip) {
                        prevDisablePtz = !!rootPanel.recorders[dp].disablePtz;
                        break;
                    }
                }
            }

            var newRecorder = {
                name: nameField.text.trim(),
                ip: ip,
                port: sdkP,
                sdkPort: sdkP,
                httpPort: httpP,
                rtspPort: rtspP,
                username: userField.text.trim(),
                password: passField.text,
                streamKey: streamKeyField.text,
                cameras: cameras,
                rtspTransport: rtspTransport,
                remoteRecorder: remoteRecorderCheckBox.checked,
                disablePtz: prevDisablePtz
            };

            if (rootPanel.editingIndex === -1) {
                // ADD MODE
                var arr = rootPanel.recorders.slice();
                // Check if already added
                for (var idx = 0; idx < arr.length; idx++) {
                    if (arr[idx].ip === ip) {
                        arr.splice(idx, 1); // overwrite
                        break;
                    }
                }

                arr.push(newRecorder);
                rootPanel.recorders = arr;
                saveRecorders();
                ThumbnailProvider.generateThumbnails(newRecorder);

                // Generate or update dynamic preset layout containing all enabled cameras
                if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.upsertRecorderLayout) {
                    rootWindow.upsertRecorderLayout(newRecorder, {
                        createIfMissing: true,
                        overwriteExisting: true,
                        defaultVisible: true,
                        activate: true,
                        forceRefresh: false,
                        flush: true
                    });
                }
                rootPanel.layoutRevision++;

            } else {
                // EDIT MODE
                var arr2 = rootPanel.recorders.slice();
                var oldIp = arr2[rootPanel.editingIndex].ip;
                arr2[rootPanel.editingIndex] = newRecorder;
                rootPanel.recorders = arr2;
                saveRecorders();
                migrateCollapsedThumbnailIp(oldIp, newRecorder.ip);

                // Update corresponding NVR view layout and any custom layouts
                if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.upsertRecorderLayout) {
                    rootWindow.upsertRecorderLayout(newRecorder, {
                        oldIp: oldIp,
                        createIfMissing: false,
                        overwriteExisting: true,
                        activate: false,
                        forceRefresh: true,
                        flush: false
                    });
                }
                rewriteCustomLayoutsRecorderIp(oldIp, newRecorder.ip);
                rootPanel.editingIndex = -1;
                rootPanel.layoutRevision++;

                if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.flushSettingsToDisk) {
                    rootWindow.flushSettingsToDisk();
                }
            }

            // Clear fields & status, then verify RTSP port reachability for live view diagnostics
            resetFormFields();
            rootPanel.lastDiscoveredIp = ip;
            rootPanel.lastDiscoveredRtspPort = rtspP;
            HikvisionManager.checkRtspPortAsync(ip, rtspP);
        }
    }

    function initializeActiveSessions() {
        var states = {};
        for (var i = 0; i < recorders.length; i++) {
            var key = normalizeHost(recorders[i].ip);
            if (key !== "") {
                states[key] = HikvisionManager.isLogged(key);
            }
        }
        activeSessionIps = states;
    }

    function loadRecorders() {
        try {
            var data = (typeof rootWindow !== "undefined" && rootWindow) ? rootWindow.hikvisionRecordersJson : "";
            if (!data || data === "[]" || data.trim() === "") {
                data = Context.readSetting("Hikvision", "recordersJson", "[]");
                if (data && data !== "[]" && data.trim() !== "" && typeof rootWindow !== "undefined" && rootWindow) {
                    rootWindow.hikvisionRecordersJson = data;
                }
            }
            if (data && data.trim() !== "") {
                var parsed = JSON.parse(data);
                rootPanel.recorders = [];
                rootPanel.recorders = parsed;
            } else {
                rootPanel.recorders = [];
            }
            initializeActiveSessions();
        } catch(e) {
            console.log("[Hikvision QML Error] Failed to load recorders:", e);
            rootPanel.recorders = [];
        }
    }

    function loadThumbnailCollapseState() {
        try {
            var rawDef = Context.readSetting("View", "recordersThumbnailsCollapsedDefault", false);
            rootPanel.thumbnailsCollapsedDefault = (rawDef === true || rawDef === "true" || rawDef === 1 || rawDef === "1");
            var rawJson = Context.readSetting("View", "recordersCollapsedThumbnailsJson", "{}");
            var parsed = (rawJson && String(rawJson).trim() !== "") ? JSON.parse(rawJson) : {};
            if (parsed && typeof parsed === "object" && !Array.isArray(parsed)) {
                rootPanel.collapsedThumbnailsMap = parsed;
            } else {
                rootPanel.collapsedThumbnailsMap = ({});
            }
        } catch(e) {
            rootPanel.thumbnailsCollapsedDefault = false;
            rootPanel.collapsedThumbnailsMap = ({});
        }
    }

    function saveThumbnailCollapseState() {
        try {
            Context.writeSetting("View", "recordersThumbnailsCollapsedDefault", rootPanel.thumbnailsCollapsedDefault);
            Context.writeSetting("View", "recordersCollapsedThumbnailsJson", JSON.stringify(rootPanel.collapsedThumbnailsMap || {}));
            if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.flushSettingsToDisk) {
                rootWindow.flushSettingsToDisk();
            }
        } catch(e) {
            console.log("[Hikvision QML Error] Failed to save thumbnail collapse state:", e);
        }
    }

    function isRecorderThumbnailsCollapsed(ip) {
        var map = rootPanel.collapsedThumbnailsMap || {};
        if (ip && Object.prototype.hasOwnProperty.call(map, ip)) {
            return !!map[ip];
        }
        return rootPanel.thumbnailsCollapsedDefault;
    }

    function toggleRecorderThumbnailsCollapsed(ip) {
        if (!ip || rootPanel.isDraggingRecorder) return;
        var next = Object.assign({}, rootPanel.collapsedThumbnailsMap || {});
        next[ip] = !rootPanel.isRecorderThumbnailsCollapsed(ip);
        rootPanel.collapsedThumbnailsMap = next;
        saveThumbnailCollapseState();
    }

    function toggleAllThumbnailsCollapsed() {
        if (rootPanel.isDraggingRecorder) return;
        var collapseAll = !rootPanel.allThumbnailsCollapsed;
        rootPanel.thumbnailsCollapsedDefault = collapseAll;
        rootPanel.collapsedThumbnailsMap = ({});
        saveThumbnailCollapseState();
    }

    function migrateCollapsedThumbnailIp(oldIp, newIp) {
        if (!oldIp || !newIp || oldIp === newIp) return;
        var map = rootPanel.collapsedThumbnailsMap || {};
        if (Object.prototype.hasOwnProperty.call(map, oldIp)) {
            var next = Object.assign({}, map);
            next[newIp] = next[oldIp];
            delete next[oldIp];
            rootPanel.collapsedThumbnailsMap = next;
            saveThumbnailCollapseState();
        }
    }

    function removeCollapsedThumbnailIp(ip) {
        if (!ip) return;
        var map = rootPanel.collapsedThumbnailsMap || {};
        if (Object.prototype.hasOwnProperty.call(map, ip)) {
            var next = Object.assign({}, map);
            delete next[ip];
            rootPanel.collapsedThumbnailsMap = next;
            saveThumbnailCollapseState();
        }
    }

    function refreshRecorders() {
        if (rootPanel.isDraggingRecorder) return;
        loadRecorders();
        loadThumbnailCollapseState();
    }

    function saveRecorders() {
        try {
            var jsonStr = JSON.stringify(rootPanel.recorders);
            if (typeof rootWindow !== "undefined" && rootWindow) {
                rootWindow.lastSavedRecordersJson = jsonStr;
                rootWindow.lastLoadedRecordersJson = jsonStr;
                rootWindow.lastRecordersSaveTime = Date.now();
                rootWindow.hikvisionRecordersJson = jsonStr;
            }
            Context.writeSetting("Hikvision", "recordersJson", jsonStr);
        } catch(e) {
            console.log("[Hikvision QML Error] Failed to save recorders:", e);
        }
    }

    function moveRecorderOrder(fromIdx, toIdx) {
        if (fromIdx < 0 || toIdx < 0 || fromIdx === toIdx ||
            fromIdx >= rootPanel.recorders.length || toIdx >= rootPanel.recorders.length) {
            return;
        }
        var list = rootPanel.recorders.slice();
        var moved = list.splice(fromIdx, 1)[0];
        list.splice(toIdx, 0, moved);

        if (rootPanel.editingIndex !== -1) {
            if (rootPanel.editingIndex === fromIdx) {
                rootPanel.editingIndex = toIdx;
            } else if (fromIdx < toIdx && rootPanel.editingIndex > fromIdx && rootPanel.editingIndex <= toIdx) {
                rootPanel.editingIndex--;
            } else if (toIdx < fromIdx && rootPanel.editingIndex >= toIdx && rootPanel.editingIndex < fromIdx) {
                rootPanel.editingIndex++;
            }
        }

        rootPanel.recorders = [];
        rootPanel.recorders = list;
        rootPanel.saveRecorders();
        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.flushSettingsToDisk) {
            rootWindow.flushSettingsToDisk();
        }
    }

    function toggleRecorderPtz(idx) {
        if (idx < 0 || idx >= rootPanel.recorders.length || !rootPanel.recorders[idx]) {
            return;
        }
        var arr = rootPanel.recorders.slice();
        var updated = Object.assign({}, arr[idx]);
        updated.disablePtz = !updated.disablePtz;
        arr[idx] = updated;
        rootPanel.recorders = arr;
        rootPanel.saveRecorders();
        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.flushSettingsToDisk) {
            rootWindow.flushSettingsToDisk();
        }
    }

    function countActiveCameras(cams) {
        if (!cams) return 0;
        var active = 0;
        for (var i = 0; i < cams.length; ++i) {
            if (cams[i] && cams[i].disabled !== true) active++;
        }
        return active;
    }

    function getRecorderLayoutState(ip) {
        if (typeof rootWindow === "undefined" || !rootWindow || !rootWindow.findNvrLayoutIndex) {
            return { index: -1, exists: false };
        }
        var idx = rootWindow.findNvrLayoutIndex(ip);
        return { index: idx, exists: idx >= 0 };
    }

    function formatCameraCountLabel(cams) {
        if (!cams) return "0";
        var total = cams.length;
        var active = countActiveCameras(cams);
        return (active < total) ? (active + "/" + total) : String(total);
    }

    function statusOf(rec) {
        if (!rec || typeof NvrStatusManager === "undefined" || !NvrStatusManager) return null;
        var list = NvrStatusManager.checkedRecorders || [];
        var recNorm = normalizeHost(rec.ip);
        for (var i = 0; i < list.length; ++i) {
            if (list[i] && (list[i].ip === rec.ip || (recNorm !== "" && normalizeHost(list[i].ip) === recNorm))) {
                return list[i];
            }
        }
        return null;
    }

    function startAdding() {
        resetFormFields();
        formOpen = true;
        scrollToTopRequested();
        nameField.forceActiveFocus();
    }

    function startEditing(index) {
        var rec = recorders[index];
        if (!rec) return;
        nameField.text = rec.name || "";
        ipField.text = rec.ip || "";
        portField.text = rec.sdkPort || rec.port || "8000";
        httpPortField.text = rec.httpPort || (rec.port == 8000 ? "80" : rec.port) || "80";
        rtspPortField.text = rec.rtspPort || "554";
        userField.text = rec.username || "admin";
        passField.text = rec.password || "";
        streamKeyField.text = rec.streamKey || "";
        revealStreamKey = false;
        rtspTransportField.currentIndex = rec.rtspTransport === "tcp" ? 1 : (rec.rtspTransport === "udp" ? 2 : 0);
        remoteRecorderCheckBox.checked = !!rec.remoteRecorder;
        hasPortTestResult = false;
        testedSdkLoginStatus = "";
        testedSdkLoginMs = -1;
        testedSdkLoginError = 0;
        statusMessage = "";
        editingIndex = index;
        formOpen = true;
        scrollToTopRequested();
        nameField.forceActiveFocus();
    }

    function cancelForm() {
        resetFormFields();
    }

    function formatSdkLoginTestText() {
        var st = rootPanel.testedSdkLoginStatus;
        if (st === "ok") return qsTr("LNG_01180").arg(rootPanel.testedSdkLoginMs);
        if (st === "active") return qsTr("LNG_01181");
        if (st === "skipped_no_password") return qsTr("LNG_01182");
        if (st === "skipped_port_closed") return qsTr("LNG_01183");
        if (st === "failed") {
            var err = rootPanel.testedSdkLoginError;
            if (err === -1) return qsTr("LNG_01184");
            if (err === 1 || err === 47) return qsTr("LNG_01185").arg(err);
            if (err === 153) return qsTr("LNG_01186").arg(err);
            if (err === 7 || err === 10) return qsTr("LNG_01187").arg(err);
            if (err === 52) return qsTr("LNG_01188").arg(err);
            return qsTr("LNG_01189").arg(err);
        }
        return "";
    }

    function testPorts() {
        var ip = ipField.text.trim();
        if (ip === "") {
            statusColor = Theme.dangerBright;
            statusMessage = qsTr("LNG_00573");
            return;
        }
        testedSdkPort = parseInt(portField.text, 10) || 8000;
        testedHttpPort = parseInt(httpPortField.text, 10) || 80;
        testedRtspPort = parseInt(rtspPortField.text, 10) || 554;
        testedSdkLoginStatus = "";
        testedSdkLoginMs = -1;
        testedSdkLoginError = 0;
        statusMessage = "";
        isTestingPorts = true;
        HikvisionManager.testPortsAsync(ip, testedSdkPort, testedHttpPort, testedRtspPort, userField.text.trim(), passField.text);
    }

    function connectRecorder() {
        if (ipField.text.trim() === "" || passField.text === "") {
            statusColor = Theme.dangerBright;
            statusMessage = qsTr("LNG_00089");
            return;
        }
        statusColor = Theme.textPrimary;
        statusMessage = qsTr("LNG_00088");
        isDiscovering = true;
        HikvisionManager.discoverCamerasAsync(
            ipField.text.trim(),
            parseInt(portField.text, 10) || 8000,
            parseInt(httpPortField.text, 10) || 80,
            userField.text.trim(),
            passField.text,
            remoteRecorderCheckBox.checked
        );
    }

    // Top Header: title + "+ Add recorder" button when form is closed
    RowLayout {
        Layout.fillWidth: true
        spacing: 12

        Text {
            text: qsTr("LNG_00291")
            color: Theme.settingsPageTitleColor
            font.pixelSize: Theme.settingsPageTitleSize
            font.bold: true
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        SettingsButton {
            id: toggleAllThumbnailsBtn
            variant: "secondary"
            size: "md"
            visible: rootPanel.recorders.length > 0 && rootPanel.hasAnyRecorderWithCameras
            text: rootPanel.allThumbnailsCollapsed ? qsTr("LNG_01160") : qsTr("LNG_01159")
            iconSize: 15
            iconSource: {
                var c = Theme.svg(Theme.textPrimary);
                var paths = rootPanel.allThumbnailsCollapsed
                    ? "<polyline points='7 13 12 18 17 13'/><polyline points='7 6 12 11 17 6'/>"
                    : "<polyline points='17 11 12 6 7 11'/><polyline points='17 18 12 13 7 18'/>";
                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'>" + paths + "</svg>";
            }
            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: toggleAllThumbnailsBtn.hovered
            ToolTip.text: rootPanel.allThumbnailsCollapsed ? qsTr("LNG_01162") : qsTr("LNG_01161")
            onClicked: rootPanel.toggleAllThumbnailsCollapsed()
        }

        SettingsButton {
            id: addRecorderHeaderBtn
            variant: "primary"
            size: "md"
            visible: !rootPanel.formVisible
            text: qsTr("LNG_01133")
            iconSize: 15
            iconSource: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.textOnAccent) + "' stroke-width='2.4' stroke-linecap='round' stroke-linejoin='round'><line x1='12' y1='5' x2='12' y2='19'/><line x1='5' y1='12' x2='19' y2='12'/></svg>"
            onClicked: rootPanel.startAdding()
        }
    }

    // Responsive 2-column / 1-column layout:
    // - Wide (>= 820px): cards left (col 0, row 0), add/edit form right (col 1, row 0)
    // - Narrow (< 820px): add/edit form ALWAYS ON TOP (col 0, row 0), cards below (col 0, row 1)
    GridLayout {
        columns: (rootPanel.sideBySide && rootPanel.formVisible && rootPanel.recorders.length > 0) ? 2 : 1
        columnSpacing: 24
        rowSpacing: 20
        Layout.fillWidth: true

        // Recorder Cards List (with global drag-and-drop reordering across all themes)
        Item {
            id: recordersDragWrapper
            visible: rootPanel.recorders.length > 0
            implicitHeight: recordersListCol.implicitHeight
            height: implicitHeight
            Layout.row: (rootPanel.formVisible && !rootPanel.sideBySide) ? 1 : 0
            Layout.column: 0
            Layout.fillWidth: true
            Layout.preferredWidth: 1
            Layout.preferredHeight: implicitHeight
            Layout.alignment: Qt.AlignTop

            QtObject {
                id: recorderDragState
                property int sourceIdx: -1
                property int targetIdx: -1
                property real grabOffsetY: 0
                property real sourceOrigY: 0
                property real draggedHeight: 64
                property real draggedCurrentTopY: 0
                property var otherHeights: []
                property real targetSlotY: 0
                readonly property bool active: sourceIdx !== -1
                readonly property real stepHeight: draggedHeight + Theme.settingsRecorderCardSpacing

                function computeSlotTop(tIdx) {
                    var sp = Theme.settingsRecorderCardSpacing;
                    var acc = 0;
                    for (var k = 0; k < tIdx && k < otherHeights.length; ++k) {
                        acc += otherHeights[k] + sp;
                    }
                    return acc;
                }

                function computeTargetIndex(desiredTopY) {
                    var sp = Theme.settingsRecorderCardSpacing;
                    var accY = 0;
                    var t = 0;
                    for (var k = 0; k < otherHeights.length; ++k) {
                        var h = otherHeights[k];
                        if (desiredTopY > accY + (h + sp) * 0.5) {
                            t = k + 1;
                            accY += h + sp;
                        } else {
                            break;
                        }
                    }
                    return t;
                }

                function begin(idx, cardTopY, pointerY, cardHeight) {
                    var heights = [];
                    for (var i = 0; i < recordersRepeater.count; ++i) {
                        if (i === idx) continue;
                        var ch = recordersRepeater.itemAt(i);
                        heights.push(ch ? ch.height : 64);
                    }
                    otherHeights = heights;
                    sourceOrigY = cardTopY;
                    draggedHeight = cardHeight;
                    grabOffsetY = pointerY - cardTopY;
                    draggedCurrentTopY = cardTopY;
                    targetIdx = idx;
                    targetSlotY = cardTopY;
                    // Set sourceIdx LAST so Behavior on y never animates on drag start
                    sourceIdx = idx;
                    rootPanel.isDraggingRecorder = true;
                }

                function updatePointer(pointerY) {
                    if (sourceIdx === -1) return;
                    var maxY = Math.max(0, recordersListCol.height - draggedHeight);
                    var desiredTop = Math.max(0, Math.min(maxY, pointerY - grabOffsetY));
                    draggedCurrentTopY = desiredTop;
                    var newTarget = computeTargetIndex(desiredTop);
                    if (newTarget !== targetIdx) {
                        targetIdx = newTarget;
                        targetSlotY = computeSlotTop(newTarget);
                    }
                }

                function reset() {
                    // Set sourceIdx FIRST so Behavior on y disables before coordinates reset
                    sourceIdx = -1;
                    targetIdx = -1;
                    grabOffsetY = 0;
                    sourceOrigY = 0;
                    draggedHeight = 64;
                    draggedCurrentTopY = 0;
                    otherHeights = [];
                    targetSlotY = 0;
                    rootPanel.isDraggingRecorder = false;
                }
            }

            // Subtle placeholder showing the destination slot while neighbor cards shift aside
            Rectangle {
                id: recorderDropPlaceholder
                visible: recorderDragState.active
                enabled: false
                z: 1
                x: 0
                width: recordersDragWrapper.width
                y: recorderDragState.targetSlotY
                height: recorderDragState.draggedHeight
                radius: Theme.settingsCardRadius
                color: Theme.bgHoverSubtle
                border.color: Theme.accent
                border.width: 1
                opacity: 0.65

                Behavior on y {
                    enabled: recorderDragState.active
                    NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
                }
            }

            Column {
                id: recordersListCol
                z: 2
                width: parent.width
                spacing: Theme.settingsRecorderCardSpacing

                Repeater {
                    id: recordersRepeater
                    model: rootPanel.recorders
                    delegate: RecorderCard {
                        width: recordersListCol.width
                        recorder: modelData
                        position: index
                        count: rootPanel.recorders.length
                        signedIn: !!rootPanel.activeSessionIps[rootPanel.normalizeHost(modelData.ip)]
                        status: rootPanel.statusOf(modelData)
                        thumbnailProgress: rootPanel.thumbnailProgressMap[modelData.ip] || null
                        thumbnailsCollapsed: {
                            var _def = rootPanel.thumbnailsCollapsedDefault;
                            var _map = rootPanel.collapsedThumbnailsMap;
                            return rootPanel.isRecorderThumbnailsCollapsed(modelData.ip);
                        }
                        canCreateView: {
                            var _rev = rootPanel.layoutRevision;
                            return !rootPanel.getRecorderLayoutState(modelData.ip).exists && rootPanel.countActiveCameras(modelData.cameras) > 0;
                        }
                        dragWrapper: recordersDragWrapper
                        isBeingDragged: recorderDragState.sourceIdx === index
                        dragOffsetY: {
                            var s = recorderDragState.sourceIdx;
                            if (s === -1) return 0;
                            if (index === s) return recorderDragState.draggedCurrentTopY - recorderDragState.sourceOrigY;
                            var t = recorderDragState.targetIdx;
                            if (s < t && index > s && index <= t) return -recorderDragState.stepHeight;
                            if (s > t && index >= t && index < s) return recorderDragState.stepHeight;
                            return 0;
                        }
                        animateDragOffset: recorderDragState.active && recorderDragState.sourceIdx !== index
                        onDragStarted: function(cardTopY, pointerY) {
                            recorderDragState.begin(index, cardTopY, pointerY, height);
                        }
                        onDragMoved: function(pointerY) {
                            recorderDragState.updatePointer(pointerY);
                        }
                        onDragFinished: {
                            var fromI = recorderDragState.sourceIdx;
                            var toI = recorderDragState.targetIdx;
                            recorderDragState.reset();
                            if (fromI !== -1 && toI !== -1 && fromI !== toI) {
                                rootPanel.moveRecorderOrder(fromI, toI);
                            }
                        }
                        onDragCanceled: recorderDragState.reset()
                        onToggleThumbnails: rootPanel.toggleRecorderThumbnailsCollapsed(modelData.ip)
                        onOpenView: {
                            if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.showRecorderView) {
                                if (!rootWindow.showRecorderView(modelData.ip)) {
                                    rootPanel.openCamerasWindow(modelData);
                                }
                            } else {
                                rootPanel.openCamerasWindow(modelData);
                            }
                        }
                        onOpenCameraList: rootPanel.openCamerasWindow(modelData)
                        onOpenWebPage: {
                            var httpPort = modelData.httpPort || (modelData.port == 8000 ? 80 : modelData.port) || 80;
                            Qt.openUrlExternally("http://" + modelData.ip + (httpPort == 80 ? "" : ":" + httpPort));
                        }
                        onEdit: rootPanel.startEditing(index)
                        onCreateView: {
                            if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.restoreRecorderLayout) {
                                rootWindow.restoreRecorderLayout(modelData.ip);
                            }
                            rootPanel.layoutRevision++;
                        }
                        onTogglePtz: rootPanel.toggleRecorderPtz(index)
                        onMove: function(offset) {
                            rootPanel.moveRecorderOrder(index, index + offset);
                        }
                        onRemoveRequested: {
                            deleteConfirmDialog1.targetIndex = index;
                            deleteConfirmDialog1.targetIp = modelData.ip;
                            deleteConfirmDialog1.open();
                        }
                    }
                }
            }
        }

        // Add / Edit Recorder Form Card (ALWAYS row 0 — top of page when narrow, top-right when wide!)
        Rectangle {
            id: formCard
            visible: rootPanel.formVisible
            color: Theme.bgPanel
            border.color: Theme.borderCard
            border.width: 1
            radius: Theme.settingsCardRadius
            implicitHeight: formCol.implicitHeight + 40
            Layout.row: 0
            Layout.column: (rootPanel.sideBySide && rootPanel.recorders.length > 0) ? 1 : 0
            Layout.preferredWidth: rootPanel.sideBySide ? 400 : -1
            Layout.maximumWidth: rootPanel.sideBySide ? 420 : 16777215
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop

            ColumnLayout {
                id: formCol
                anchors.fill: parent
                anchors.margins: 20
                spacing: 12
                enabled: !rootPanel.isDiscovering && !rootPanel.isTestingPorts

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Text {
                        text: rootPanel.editingIndex === -1 ? qsTr("LNG_01133") : qsTr("LNG_01134")
                        color: Theme.settingsSectionTitleColor
                        font.pixelSize: Theme.settingsSectionTitleSize
                        font.weight: Font.DemiBold
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    Button {
                        id: closeFormBtn
                        visible: rootPanel.recorders.length > 0
                        padding: 0
                        implicitWidth: 28
                        implicitHeight: 28
                        hoverEnabled: true

                        contentItem: Text {
                            text: "✕"
                            color: closeFormBtn.hovered ? Theme.textPrimary : Theme.textMuted
                            font.pixelSize: 13
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: Theme.radiusSm
                            color: closeFormBtn.hovered ? Theme.bgHover : "transparent"
                        }
                        onClicked: rootPanel.cancelForm()
                    }
                }

                // Friendly Name
                ColumnLayout {
                    spacing: 4
                    Layout.fillWidth: true
                    Text {
                        text: qsTr("LNG_00097")
                        color: Theme.textPrimary
                        font.pixelSize: Theme.settingsBodyFontSize
                    }
                    TextField {
                        id: nameField
                        placeholderText: qsTr("LNG_00097")
                        selectByMouse: true
                        implicitHeight: Math.max(34, Theme.inputHeight)
                        font.pixelSize: Theme.settingsBodyFontSize
                        Layout.fillWidth: true
                        onTextChanged: rootPanel.statusMessage = ""
                    }
                }

                // IP / Host
                ColumnLayout {
                    spacing: 4
                    Layout.fillWidth: true
                    Text {
                        text: qsTr("LNG_00096")
                        color: Theme.textPrimary
                        font.pixelSize: Theme.settingsBodyFontSize
                    }
                    TextField {
                        id: ipField
                        placeholderText: "192.168.1.100"
                        selectByMouse: true
                        implicitHeight: Math.max(34, Theme.inputHeight)
                        font.pixelSize: Theme.settingsBodyFontSize
                        Layout.fillWidth: true
                        onTextChanged: {
                            rootPanel.statusMessage = "";
                            rootPanel.hasPortTestResult = false;
                        }
                    }
                }

                // Username & Password side-by-side
                RowLayout {
                    spacing: 10
                    Layout.fillWidth: true

                    ColumnLayout {
                        spacing: 4
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Text {
                            text: qsTr("LNG_00094")
                            color: Theme.textPrimary
                            font.pixelSize: Theme.settingsBodyFontSize
                        }
                        TextField {
                            id: userField
                            text: "admin"
                            selectByMouse: true
                            implicitHeight: Math.max(34, Theme.inputHeight)
                            font.pixelSize: Theme.settingsBodyFontSize
                            Layout.fillWidth: true
                            onTextChanged: {
                                rootPanel.statusMessage = "";
                                rootPanel.hasPortTestResult = false;
                            }
                        }
                    }

                    ColumnLayout {
                        spacing: 4
                        Layout.fillWidth: true
                        Layout.preferredWidth: 1
                        Text {
                            text: qsTr("LNG_00093")
                            color: Theme.textPrimary
                            font.pixelSize: Theme.settingsBodyFontSize
                        }
                        TextField {
                            id: passField
                            echoMode: TextInput.Password
                            selectByMouse: true
                            implicitHeight: Math.max(34, Theme.inputHeight)
                            font.pixelSize: Theme.settingsBodyFontSize
                            Layout.fillWidth: true
                            onTextChanged: {
                                rootPanel.statusMessage = "";
                                rootPanel.hasPortTestResult = false;
                            }
                        }
                    }
                }

                // Stream Encryption Key + Show/Hide
                RowLayout {
                    spacing: 8
                    Layout.fillWidth: true

                    ColumnLayout {
                        spacing: 4
                        Layout.fillWidth: true
                        Text {
                            text: qsTr("LNG_00795")
                            color: Theme.textPrimary
                            font.pixelSize: Theme.settingsBodyFontSize
                        }
                        TextField {
                            id: streamKeyField
                            echoMode: rootPanel.revealStreamKey ? TextInput.Normal : TextInput.Password
                            selectByMouse: true
                            implicitHeight: Math.max(34, Theme.inputHeight)
                            font.pixelSize: Theme.settingsBodyFontSize
                            Layout.fillWidth: true
                            onTextChanged: rootPanel.statusMessage = ""
                        }
                    }

                    SettingsButton {
                        id: revealKeyBtn
                        variant: "secondary"
                        size: "md"
                        text: rootPanel.revealStreamKey ? qsTr("LNG_01145") : qsTr("LNG_01144")
                        Layout.alignment: Qt.AlignBottom
                        ToolTip.delay: Compact.toolTipDelay
                        ToolTip.timeout: Compact.toolTipTimeout
                        ToolTip.visible: revealKeyBtn.hovered
                        ToolTip.text: qsTr("LNG_00800")
                        onClicked: rootPanel.revealStreamKey = !rootPanel.revealStreamKey
                    }
                }

                Text {
                    text: streamKeyField.text === "" ? qsTr("LNG_01151") : qsTr("LNG_00807")
                    color: Theme.textMuted
                    font.pixelSize: Theme.settingsHintFontSize
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }

                // Collapsible Advanced Settings
                Button {
                    id: advancedToggleBtn
                    property bool open: false
                    padding: 0
                    leftPadding: 4
                    rightPadding: 8
                    implicitHeight: 30
                    implicitWidth: advRow.implicitWidth + leftPadding + rightPadding
                    hoverEnabled: true

                    contentItem: Item {
                        Row {
                            id: advRow
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 6
                            Image {
                                width: 14
                                height: 14
                                sourceSize: Qt.size(28, 28)
                                smooth: true
                                mipmap: true
                                anchors.verticalCenter: parent.verticalCenter
                                source: {
                                    var c = Theme.svg(advancedToggleBtn.hovered ? Theme.textPrimary : Theme.textMuted);
                                    var poly = advancedToggleBtn.open ? "18 15 12 9 6 15" : "6 9 12 15 18 9";
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><polyline points='" + poly + "'/></svg>";
                                }
                            }
                            Text {
                                text: qsTr("LNG_01143")
                                color: advancedToggleBtn.hovered ? Theme.textPrimary : Theme.textMuted
                                font.pixelSize: Theme.settingsBodyFontSize
                                font.weight: Font.DemiBold
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }
                    }
                    background: Rectangle {
                        radius: Theme.radiusSm
                        color: advancedToggleBtn.hovered ? Theme.bgHoverSubtle : "transparent"
                    }
                    onClicked: open = !open
                }

                ColumnLayout {
                    visible: advancedToggleBtn.open
                    spacing: 12
                    Layout.fillWidth: true

                    RowLayout {
                        spacing: 8
                        Layout.fillWidth: true

                        ColumnLayout {
                            spacing: 4
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Text { text: "SDK"; color: Theme.textPrimary; font.pixelSize: Theme.settingsBodyFontSize }
                            TextField {
                                id: portField
                                text: "8000"
                                selectByMouse: true
                                validator: IntValidator { bottom: 1; top: 65535 }
                                implicitHeight: Math.max(32, Theme.inputHeight)
                                font.pixelSize: Theme.settingsBodyFontSize
                                Layout.fillWidth: true
                                onTextChanged: rootPanel.hasPortTestResult = false
                            }
                        }

                        ColumnLayout {
                            spacing: 4
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Text { text: "HTTP"; color: Theme.textPrimary; font.pixelSize: Theme.settingsBodyFontSize }
                            TextField {
                                id: httpPortField
                                text: "80"
                                selectByMouse: true
                                validator: IntValidator { bottom: 1; top: 65535 }
                                implicitHeight: Math.max(32, Theme.inputHeight)
                                font.pixelSize: Theme.settingsBodyFontSize
                                Layout.fillWidth: true
                                onTextChanged: rootPanel.hasPortTestResult = false
                            }
                        }

                        ColumnLayout {
                            spacing: 4
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Text { text: "RTSP"; color: Theme.textPrimary; font.pixelSize: Theme.settingsBodyFontSize }
                            TextField {
                                id: rtspPortField
                                text: "554"
                                selectByMouse: true
                                validator: IntValidator { bottom: 1; top: 65535 }
                                implicitHeight: Math.max(32, Theme.inputHeight)
                                font.pixelSize: Theme.settingsBodyFontSize
                                Layout.fillWidth: true
                                onTextChanged: rootPanel.hasPortTestResult = false
                            }
                        }
                    }

                    ColumnLayout {
                        spacing: 4
                        Layout.fillWidth: true

                        Text {
                            text: "RTSP Transport"
                            color: Theme.textPrimary
                            font.pixelSize: Theme.settingsBodyFontSize
                        }

                        ComboBox {
                            id: rtspTransportField
                            Layout.fillWidth: true
                            model: ["Auto (Global)", "TCP", "UDP"]

                            background: Rectangle {
                                implicitHeight: Math.max(32, Theme.inputHeight)
                                color: Theme.bgInput
                                border.color: rtspTransportField.activeFocus ? Theme.borderFocus : Theme.border
                                border.width: 1
                                radius: Theme.inputRadius
                            }

                            contentItem: Text {
                                text: rtspTransportField.displayText
                                color: Theme.textPrimary
                                font.pixelSize: Theme.settingsBodyFontSize
                                verticalAlignment: Text.AlignVCenter
                                leftPadding: 12
                                rightPadding: 28
                            }

                            indicator: Image {
                                x: rtspTransportField.width - width - 10
                                y: rtspTransportField.topPadding + (rtspTransportField.availableHeight - height) / 2
                                width: 12
                                height: 14
                                sourceSize: Qt.size(24, 28)
                                smooth: true
                                mipmap: true
                                source: {
                                    var c = Theme.svg((rtspTransportField.hovered || rtspTransportField.popup.visible) ? Theme.iconAccent : Theme.iconDefault);
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='7 9 12 4 17 9'/><polyline points='7 15 12 20 17 15'/></svg>";
                                }
                            }

                            delegate: ItemDelegate {
                                width: rtspTransportField.width
                                height: 34
                                leftPadding: 12
                                rightPadding: 12
                                topPadding: 4
                                bottomPadding: 4
                                contentItem: Text {
                                    text: modelData
                                    color: hovered ? Theme.accent : Theme.textPrimary
                                    font.pixelSize: Theme.settingsBodyFontSize
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    color: hovered ? Theme.bgHover : "transparent"
                                    border.color: hovered ? Theme.accent : "transparent"
                                    border.width: 1
                                    radius: Theme.radiusSm
                                }
                            }
                        }
                    }

                    CheckBox {
                        id: remoteRecorderCheckBox
                        text: qsTr("LNG_00569")
                        font.pixelSize: Theme.settingsBodyFontSize
                        Layout.fillWidth: true
                        onCheckedChanged: {
                            if (checked && rtspTransportField.currentIndex === 0) {
                                rtspTransportField.currentIndex = 1;
                            }
                        }
                        ToolTip.delay: Compact.toolTipDelay
                        ToolTip.timeout: Compact.toolTipTimeout
                        ToolTip.visible: hovered
                        ToolTip.text: qsTr("LNG_00570")
                    }

                    SettingsButton {
                        id: testPortsBtn
                        variant: "secondary"
                        size: "sm"
                        text: rootPanel.isTestingPorts ? qsTr("LNG_00572") : qsTr("LNG_00571")
                        Layout.fillWidth: true
                        onClicked: rootPanel.testPorts()
                    }

                    ColumnLayout {
                        visible: rootPanel.hasPortTestResult
                        spacing: 4
                        Layout.fillWidth: true

                        Text {
                            text: "SDK (" + rootPanel.testedSdkPort + "): " + (rootPanel.testedSdkOpen ? qsTr("LNG_00574").arg(rootPanel.testedSdkMs) : qsTr("LNG_00575"))
                            color: rootPanel.testedSdkOpen ? Theme.ok : Theme.danger
                            font.pixelSize: Theme.settingsHintFontSize
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                        Text {
                            text: "RTSP (" + rootPanel.testedRtspPort + "): " + (rootPanel.testedRtspOpen ? qsTr("LNG_00576").arg(rootPanel.testedRtspMs) : qsTr("LNG_00577"))
                            color: rootPanel.testedRtspOpen ? Theme.ok : Theme.danger
                            font.pixelSize: Theme.settingsHintFontSize
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                        Text {
                            text: "HTTP (" + rootPanel.testedHttpPort + "): " + (rootPanel.testedHttpOpen ? qsTr("LNG_00578").arg(rootPanel.testedHttpMs) : qsTr("LNG_00579"))
                            color: rootPanel.testedHttpOpen ? Theme.ok : (rootPanel.testedSdkOpen ? Theme.warn : Theme.danger)
                            font.pixelSize: Theme.settingsHintFontSize
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                        Text {
                            visible: rootPanel.testedSdkLoginStatus !== ""
                            text: rootPanel.formatSdkLoginTestText()
                            color: (rootPanel.testedSdkLoginStatus === "ok" || rootPanel.testedSdkLoginStatus === "active")
                                ? Theme.ok
                                : (rootPanel.testedSdkLoginStatus === "failed" ? Theme.danger : Theme.textMuted)
                            font.pixelSize: Theme.settingsHintFontSize
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                    }
                }

                // Live discovery / validation message
                Text {
                    text: rootPanel.statusMessage
                    color: rootPanel.statusColor
                    visible: text !== ""
                    font.pixelSize: Theme.settingsBodyFontSize
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }

                // Form action buttons
                Flow {
                    Layout.fillWidth: true
                    spacing: 8

                    SettingsButton {
                        id: connectBtn
                        variant: "primary"
                        size: "md"
                        text: rootPanel.isDiscovering ? qsTr("LNG_00092") : (rootPanel.editingIndex === -1 ? qsTr("LNG_00091") : qsTr("LNG_00090"))
                        onClicked: rootPanel.connectRecorder()
                    }

                    SettingsButton {
                        id: saveOnlyBtn
                        variant: "secondary"
                        size: "md"
                        visible: rootPanel.editingIndex !== -1
                        text: qsTr("LNG_00632")
                        onClicked: rootPanel.saveEditedRecorderWithoutDiscovery()
                    }

                    SettingsButton {
                        id: cancelFormBtn
                        variant: "ghost"
                        size: "md"
                        visible: rootPanel.recorders.length > 0
                        text: qsTr("LNG_01152")
                        onClicked: rootPanel.cancelForm()
                    }
                }
            }
        }
    }

    ConfirmDialog {
        id: deleteConfirmDialog1
        title: qsTr("LNG_00078")
        iconSource: "qrc:/images/icon-warning.svg"
        message: qsTr("LNG_00077")
        property int targetIndex: -1
        property string targetIp: ""
        
        onAccepted: {
            deleteConfirmDialog2.targetIndex = targetIndex;
            deleteConfirmDialog2.targetIp = targetIp;
            deleteConfirmDialog2.open();
        }
    }

    ConfirmDialog {
        id: deleteConfirmDialog2
        title: qsTr("LNG_00076")
        iconSource: "qrc:/images/icon-warning.svg"
        message: qsTr("LNG_00075")
        property int targetIndex: -1
        property string targetIp: ""
        
        onAccepted: {
            var delIdx = -1;
            for (var idx = 0; idx < rootPanel.recorders.length; ++idx) {
                if (rootPanel.recorders[idx] && rootPanel.recorders[idx].ip === targetIp) {
                    delIdx = idx;
                    break;
                }
            }
            if (delIdx === -1 && targetIndex >= 0 && targetIndex < rootPanel.recorders.length) {
                delIdx = targetIndex;
            }
            if (delIdx >= 0 && delIdx < rootPanel.recorders.length) {
                var deletedIp = targetIp || (rootPanel.recorders[delIdx] ? rootPanel.recorders[delIdx].ip : "");
                var deletedName = (rootPanel.recorders[delIdx] && rootPanel.recorders[delIdx].name) ? rootPanel.recorders[delIdx].name : "";

                HikvisionManager.logout(deletedIp);

                // 1. Delete all disk and memory cached thumbnails for this NVR
                ThumbnailProvider.deleteRecorderThumbnails(deletedIp);

                // 2. Unmute recorder in NvrStatusManager
                if (typeof NvrStatusManager !== "undefined" && NvrStatusManager) {
                    if (deletedName) NvrStatusManager.setRecorderMuted(deletedName, false);
                    NvrStatusManager.setRecorderMuted(deletedIp, false);
                }

                // 3. Clear playback caches for this deleted recorder
                if (typeof rootWindow !== "undefined" && rootWindow) {
                    if (rootWindow.monthAvailabilitiesCache) {
                        var mCache = Object.assign({}, rootWindow.monthAvailabilitiesCache);
                        for (var mk in mCache) {
                            if (mk.indexOf(deletedIp) !== -1) {
                                delete mCache[mk];
                            }
                        }
                        rootWindow.monthAvailabilitiesCache = mCache;
                    }
                    if (rootWindow.playbackSegmentsCache) {
                        var sCache = Object.assign({}, rootWindow.playbackSegmentsCache);
                        for (var sk in sCache) {
                            if (sk.indexOf(deletedIp) !== -1) {
                                delete sCache[sk];
                            }
                        }
                        rootWindow.playbackSegmentsCache = sCache;
                    }
                }

                // 4. Remove from active recorders list
                var arr = rootPanel.recorders.slice();
                arr.splice(delIdx, 1);
                rootPanel.recorders = arr;
                rootPanel.saveRecorders();
                rootPanel.removeCollapsedThumbnailIp(deletedIp);

                // 5. Automatically remove corresponding NVR view layout(s)
                for (var j = layoutsCollectionModel.count - 1; j >= 0; --j) {
                    var l = layoutsCollectionModel.get(j);
                    var lIp = (typeof rootWindow !== "undefined" && rootWindow && rootWindow.resolveLayoutNvrIp)
                        ? rootWindow.resolveLayoutNvrIp(l)
                        : (l ? l.nvrIp : "");
                    if (l && l.isNvr && lIp === deletedIp) {
                        layoutsCollectionModel.remove(j);
                    }
                }

                // 6. Clean up any viewports in custom layouts that reference this NVR
                for (var m = 0; m < layoutsCollectionModel.count; ++m) {
                    var lay = layoutsCollectionModel.get(m);
                    if (!lay || lay.isNvr) continue;
                    for (var v = 0; v < lay.count; ++v) {
                        var vp = lay.get(v);
                        if (vp && vp.url) {
                            var u = String(vp.url);
                            if (u.indexOf("hikvision://" + deletedIp + "/") !== -1 ||
                                u.indexOf("@" + deletedIp + ":") !== -1 ||
                                u.indexOf("://" + deletedIp + ":") !== -1 ||
                                u.indexOf("@" + deletedIp + "/") !== -1 ||
                                u.indexOf("://" + deletedIp + "/") !== -1) {
                                vp.url = "";
                                vp.secondaryUrl = "";
                                vp.streamMode = 0;
                                vp.volume = 0;
                                vp.avFormatOptions = {};
                            }
                        }
                    }
                }

                // 7. Reset form fields if they match the deleted recorder
                if (rootPanel.editingIndex === delIdx || ipField.text.trim() === deletedIp) {
                    rootPanel.resetFormFields();
                }

                // 8. Flush settings to disk
                if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.flushSettingsToDisk) {
                    rootWindow.flushSettingsToDisk();
                }
            }
        }
    }
}
