import QtQuick 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import Qt.labs.settings 1.0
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

    readonly property bool isDraggingRecorder: recorderDragState.sourceIdx !== -1

    function resetFormFields() {
        rootPanel.editingIndex = -1;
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
        rootPanel.statusMessage = "";
    }

    function saveEditedRecorderWithoutDiscovery() {
        if (editingIndex < 0 || editingIndex >= recorders.length) return;
        if (ipField.text.trim() === "" || passField.text === "") {
            statusColor = Theme.dangerBright;
            statusMessage = qsTr("LNG_00089");
            return;
        }
        var oldRec = recorders[editingIndex];
        var newIp = ipField.text.trim();
        var sdkP = parseInt(portField.text) || 8000;
        var httpP = parseInt(httpPortField.text) || 80;
        var rtspP = parseInt(rtspPortField.text) || 554;
        var rtspTransport = rtspTransportField.currentText === "TCP" ? "tcp" : (rtspTransportField.currentText === "UDP" ? "udp" : "");

        var arr = recorders.slice();
        arr[editingIndex] = {
            name: nameField.text.trim(),
            ip: newIp,
            port: sdkP,
            sdkPort: sdkP,
            httpPort: httpP,
            rtspPort: rtspP,
            username: userField.text.trim(),
            password: passField.text,
            streamKey: streamKeyField.text,
            cameras: oldRec.cameras || [],
            rtspTransport: rtspTransport,
            remoteRecorder: remoteRecorderCheckBox.checked,
            disablePtz: !!oldRec.disablePtz
        };
        recorders = arr;
        saveRecorders();

        var trimmedName = nameField.text.trim();
        var nvrIdx = (typeof rootWindow !== "undefined" && rootWindow && rootWindow.findNvrLayoutIndex)
            ? rootWindow.findNvrLayoutIndex(oldRec.ip)
            : -1;
        if (nvrIdx >= 0) {
            var target = layoutsCollectionModel.get(nvrIdx);
            if (target) {
                target.nvrIp = newIp;
                target.name = trimmedName || newIp;
            }
        } else {
            for (var j = 0; j < layoutsCollectionModel.count; ++j) {
                var l = layoutsCollectionModel.get(j);
                if (l && l.isNvr && l.nvrIp === oldRec.ip) {
                    l.nvrIp = newIp;
                    l.name = trimmedName || newIp;
                }
            }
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
            var states = Object.assign({}, rootPanel.activeSessionIps);
            states[ip] = loggedIn;
            rootPanel.activeSessionIps = states;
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
                for (var j = 0; j < layoutsCollectionModel.count; ++j) {
                    var l = layoutsCollectionModel.get(j);
                    if (l && !l.isNvr) {
                        // Update any standalone viewports in custom layouts
                        for (var k2 = 0; k2 < l.count; ++k2) {
                            var vp = l.get(k2);
                            if (vp && vp.url && vp.url.indexOf("hikvision://") !== -1) {
                                var uriStr = String(vp.url);
                                var idx = uriStr.indexOf("hikvision://");
                                var content = uriStr.substring(idx + 12);
                                var parts = content.split("/");
                                var mainPart = parts[0];
                                var addrParts = mainPart.split("@");
                                var addrPort = (addrParts.length > 1) ? addrParts[1] : addrParts[0];
                                var ipPort = addrPort.split(":");
                                var vpIp = ipPort[0] || "";

                                if (vpIp === oldIp) {
                                    var chanId = parts.length > 1 ? parts[1] : "1";
                                    var newUrl2 = "hikvision://" + newRecorder.ip + "/" + chanId;
                                    if (vp.url === newUrl2) {
                                        vp.url = ""; // force refresh
                                    }
                                    vp.url = newUrl2;
                                    if (String(vp.secondaryUrl).indexOf("hikvision://") !== -1) {
                                        vp.secondaryUrl = newUrl2;
                                    }
                                }
                            }
                        }
                    }
                }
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
            var ip = recorders[i].ip;
            states[ip] = HikvisionManager.isLogged(ip);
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

    function refreshRecorders() {
        if (rootPanel.isDraggingRecorder) return;
        loadRecorders();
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

    Text {
        text: qsTr("LNG_00098")
        color: Theme.textPrimary
        font {
            pixelSize: 13
            bold: true
        }
        Layout.fillWidth: true
    }

    Frame {
        Layout.fillWidth: true
        background: Rectangle {
            color: Theme.bgSurface
            radius: 8
            border.color: Theme.border
            border.width: 1
        }

        ColumnLayout {
            width: parent.width
            spacing: 8
            enabled: !rootPanel.isDiscovering && !rootPanel.isTestingPorts

            ColumnLayout {
                spacing: 2
                Layout.fillWidth: true

                Text {
                    text: qsTr("LNG_00097")
                    color: Theme.textMuted
                    font.pixelSize: 10
                }

                TextField {
                    id: nameField
                    placeholderText: qsTr("LNG_00097")
                    selectByMouse: true
                    Layout.fillWidth: true
                    color: Theme.textPrimary
                    background: Rectangle {
                        color: Theme.bgWindow
                        radius: 4
                        border.color: nameField.activeFocus ? Theme.primary : Theme.border
                    }
                    onTextChanged: rootPanel.statusMessage = ""
                }
            }

            ColumnLayout {
                spacing: 2
                Layout.fillWidth: true

                Text {
                    text: qsTr("LNG_00096")
                    color: Theme.textMuted
                    font.pixelSize: 10
                }

                TextField {
                    id: ipField
                    placeholderText: "192.168.1.100"
                    selectByMouse: true
                    Layout.fillWidth: true
                    color: Theme.textPrimary
                    background: Rectangle {
                        color: Theme.bgWindow
                        radius: 4
                        border.color: ipField.activeFocus ? Theme.primary : Theme.border
                    }
                    onTextChanged: {
                        rootPanel.statusMessage = "";
                        rootPanel.hasPortTestResult = false;
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 6

                ColumnLayout {
                    spacing: 2
                    Layout.fillWidth: true

                    Text {
                        text: qsTr("LNG_00532")
                        color: Theme.textMuted
                        font.pixelSize: 10
                    }

                    TextField {
                        id: portField
                        placeholderText: "8000"
                        text: "8000"
                        selectByMouse: true
                        Layout.fillWidth: true
                        color: Theme.textPrimary
                        background: Rectangle {
                            color: Theme.bgWindow
                            radius: 4
                            border.color: portField.activeFocus ? Theme.primary : Theme.border
                        }
                        onTextChanged: {
                            rootPanel.statusMessage = "";
                            rootPanel.hasPortTestResult = false;
                        }
                        ToolTip.delay: Compact.toolTipDelay
                        ToolTip.timeout: Compact.toolTipTimeout
                        ToolTip.visible: portField.hovered
                        ToolTip.text: "SDK / Server Port (default 8000)"
                    }
                }

                ColumnLayout {
                    spacing: 2
                    Layout.fillWidth: true

                    Text {
                        text: qsTr("LNG_00533")
                        color: Theme.textMuted
                        font.pixelSize: 10
                    }

                    TextField {
                        id: httpPortField
                        placeholderText: "80"
                        text: "80"
                        selectByMouse: true
                        Layout.fillWidth: true
                        color: Theme.textPrimary
                        background: Rectangle {
                            color: Theme.bgWindow
                            radius: 4
                            border.color: httpPortField.activeFocus ? Theme.primary : Theme.border
                        }
                        onTextChanged: {
                            rootPanel.statusMessage = "";
                            rootPanel.hasPortTestResult = false;
                        }
                        ToolTip.delay: Compact.toolTipDelay
                        ToolTip.timeout: Compact.toolTipTimeout
                        ToolTip.visible: httpPortField.hovered
                        ToolTip.text: "HTTP / ISAPI Port (default 80)"
                    }
                }

                ColumnLayout {
                    spacing: 2
                    Layout.fillWidth: true

                    Text {
                        text: qsTr("LNG_00534")
                        color: Theme.textMuted
                        font.pixelSize: 10
                    }

                    TextField {
                        id: rtspPortField
                        placeholderText: "554"
                        text: "554"
                        selectByMouse: true
                        Layout.fillWidth: true
                        color: Theme.textPrimary
                        background: Rectangle {
                            color: Theme.bgWindow
                            radius: 4
                            border.color: rtspPortField.activeFocus ? Theme.primary : Theme.border
                        }
                        onTextChanged: {
                            rootPanel.statusMessage = "";
                            rootPanel.hasPortTestResult = false;
                        }
                        ToolTip.delay: Compact.toolTipDelay
                        ToolTip.timeout: Compact.toolTipTimeout
                        ToolTip.visible: rtspPortField.hovered
                        ToolTip.text: "RTSP Port (default 554)"
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                ColumnLayout {
                    spacing: 2
                    Layout.fillWidth: true

                    Text {
                        text: qsTr("LNG_00094")
                        color: Theme.textMuted
                        font.pixelSize: 10
                    }

                    TextField {
                        id: userField
                        placeholderText: "admin"
                        text: "admin"
                        selectByMouse: true
                        Layout.fillWidth: true
                        color: Theme.textPrimary
                        background: Rectangle {
                            color: Theme.bgWindow
                            radius: 4
                            border.color: userField.activeFocus ? Theme.primary : Theme.border
                        }
                        onTextChanged: rootPanel.statusMessage = ""
                    }
                }

                ColumnLayout {
                    spacing: 2
                    Layout.fillWidth: true

                    Text {
                        text: qsTr("LNG_00093")
                        color: Theme.textMuted
                        font.pixelSize: 10
                    }

                    TextField {
                        id: passField
                        placeholderText: "••••••••"
                        echoMode: TextInput.Password
                        selectByMouse: true
                        Layout.fillWidth: true
                        color: Theme.textPrimary
                        background: Rectangle {
                            color: Theme.bgWindow
                            radius: 4
                            border.color: passField.activeFocus ? Theme.primary : Theme.border
                        }
                        onTextChanged: rootPanel.statusMessage = ""
                    }
                }
            }

            ColumnLayout {
                spacing: 2
                Layout.fillWidth: true

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: qsTr("LNG_00795")
                        color: Theme.textMuted
                        font.pixelSize: 10
                    }

                    Rectangle {
                        id: streamKeyBetaBadge
                        implicitWidth: streamKeyBetaRow.implicitWidth + 10
                        height: 16
                        radius: 4
                        color: streamKeyBetaHover.containsMouse ? Theme.primaryTint : Theme.primaryTint
                        border.color: Theme.primaryHighlight
                        border.width: 1

                        Row {
                            id: streamKeyBetaRow
                            anchors.centerIn: parent
                            spacing: 4

                            Image {
                                width: 10
                                height: 10
                                anchors.verticalCenter: parent.verticalCenter
                                fillMode: Image.PreserveAspectFit
                                sourceSize: Qt.size(20, 20)
                                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.primaryHighlight) + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><path d='M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z'/><line x1='12' y1='9' x2='12' y2='13'/><line x1='12' y1='17' x2='12.01' y2='17'/></svg>"
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "BETA"
                                color: Theme.primaryHighlight
                                font.pixelSize: 9
                                font.bold: true
                            }
                        }

                        MouseArea {
                            id: streamKeyBetaHover
                            anchors.fill: parent
                            hoverEnabled: true
                        }

                        ToolTip.delay: Compact.toolTipDelay
                        ToolTip.timeout: Compact.toolTipTimeout
                        ToolTip.visible: streamKeyBetaHover.containsMouse
                        ToolTip.text: qsTr("LNG_00826")
                    }

                    Item { Layout.fillWidth: true }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    TextField {
                        id: streamKeyField
                        placeholderText: qsTr("LNG_00796")
                        // Case-sensitive verification code (6-12 chars on current firmware); sent to the SDK as typed.
                        echoMode: rootPanel.revealStreamKey ? TextInput.Normal : TextInput.Password
                        selectByMouse: true
                        Layout.fillWidth: true
                        color: Theme.textPrimary
                        background: Rectangle {
                            color: Theme.bgWindow
                            radius: 4
                            border.color: streamKeyField.activeFocus ? Theme.primary : Theme.border
                        }
                        onTextChanged: rootPanel.statusMessage = ""

                        ToolTip.delay: Compact.toolTipDelay
                        ToolTip.timeout: Compact.toolTipTimeout
                        ToolTip.visible: streamKeyField.hovered
                        ToolTip.text: qsTr("LNG_00797")
                    }

                    Button {
                        id: streamKeyRevealBtn
                        implicitWidth: 30
                        implicitHeight: 30
                        padding: 0
                        horizontalPadding: 0
                        verticalPadding: 0
                        focusPolicy: Qt.NoFocus

                        contentItem: Item {
                            Image {
                                anchors.centerIn: parent
                                width: 16
                                height: 16
                                fillMode: Image.PreserveAspectFit
                                sourceSize: Qt.size(32, 32)
                                source: {
                                    var col = rootPanel.revealStreamKey
                                        ? (streamKeyRevealBtn.hovered ? Theme.svg(Theme.accentHover) : Theme.svg(Theme.iconAccent))
                                        : (streamKeyRevealBtn.hovered ? Theme.svg(Theme.primaryHighlight) : Theme.svg(Theme.iconMuted));
                                    if (rootPanel.revealStreamKey) {
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + col + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24'/><line x1='1' y1='1' x2='23' y2='23'/></svg>";
                                    }
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + col + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z'/><circle cx='12' cy='12' r='3'/></svg>";
                                }
                            }
                        }

                        background: Rectangle {
                            color: streamKeyRevealBtn.pressed
                                ? Theme.bgPressed
                                : (rootPanel.revealStreamKey
                                    ? (streamKeyRevealBtn.hovered ? Theme.bgHover : Theme.bgSelected)
                                    : (streamKeyRevealBtn.hovered ? Theme.bgHover : Theme.bgSurfaceAlt))
                            radius: 6
                            border.color: rootPanel.revealStreamKey
                                ? Theme.accent
                                : (streamKeyRevealBtn.hovered ? Theme.primary : Theme.border)
                            border.width: 1
                        }

                        onClicked: rootPanel.revealStreamKey = !rootPanel.revealStreamKey

                        ToolTip.delay: Compact.toolTipDelay
                        ToolTip.timeout: Compact.toolTipTimeout
                        ToolTip.visible: streamKeyRevealBtn.hovered
                        ToolTip.text: qsTr("LNG_00800")
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.topMargin: 4
                    implicitHeight: streamKeyWarnRow.implicitHeight + 12
                    radius: 6
                    color: streamKeyField.text.length > 0 ? Theme.warnTint : Theme.bgSurfaceAlt
                    border.color: streamKeyField.text.length > 0 ? Theme.primary : Theme.warnBorder
                    border.width: 1

                    RowLayout {
                        id: streamKeyWarnRow
                        anchors.fill: parent
                        anchors.margins: 6
                        spacing: 8

                        Image {
                            width: 14
                            height: 14
                            Layout.preferredWidth: 14
                            Layout.preferredHeight: 14
                            Layout.alignment: Qt.AlignTop
                            Layout.topMargin: 1
                            fillMode: Image.PreserveAspectFit
                            sourceSize: Qt.size(28, 28)
                            source: {
                                var col = streamKeyField.text.length > 0 ? Theme.svg(Theme.primaryHighlight) : Theme.svg(Theme.iconPrimary);
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + col + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z'/><line x1='12' y1='9' x2='12' y2='13'/><line x1='12' y1='17' x2='12.01' y2='17'/></svg>";
                            }
                        }

                        Text {
                            text: qsTr("LNG_00807")
                            color: streamKeyField.text.length > 0 ? Theme.primaryTextSoft : Theme.textMuted
                            font.pixelSize: 10
                            wrapMode: Text.WordWrap
                            Layout.fillWidth: true
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                ColumnLayout {
                    spacing: 2
                    Layout.fillWidth: true

                    Text {
                        text: "RTSP Transport"
                        color: Theme.textMuted
                        font.pixelSize: 10
                    }

                    ComboBox {
                        id: rtspTransportField
                        Layout.fillWidth: true
                        model: ["Auto (Global)", "TCP", "UDP"]
                        
                        background: Rectangle {
                            implicitHeight: 32
                            color: Theme.bgWindow
                            border.color: rtspTransportField.activeFocus ? Theme.primary : Theme.border
                            border.width: 1
                            radius: 6
                        }

                        contentItem: Text {
                            text: rtspTransportField.displayText
                            color: Theme.textPrimary
                            font.pixelSize: 11
                            verticalAlignment: Text.AlignVCenter
                            leftPadding: 10
                            rightPadding: 28
                        }

                        indicator: Image {
                            x: rtspTransportField.width - width - 10
                            y: rtspTransportField.topPadding + (rtspTransportField.availableHeight - height) / 2
                            width: 12
                            height: 14
                            sourceSize.width: 12
                            sourceSize.height: 14
                            source: {
                                var c = (rtspTransportField.hovered || rtspTransportField.popup.visible) ? Theme.svg(Theme.iconPrimary) : Theme.svg(Theme.iconDefault);
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='7 9 12 4 17 9'/><polyline points='7 15 12 20 17 15'/></svg>";
                            }
                        }

                        delegate: ItemDelegate {
                            width: rtspTransportField.width
                            height: 32
                            contentItem: Text {
                                text: modelData
                                color: hovered ? Theme.primary : Theme.textPrimary
                                font.pixelSize: 11
                                verticalAlignment: Text.AlignVCenter
                                leftPadding: 10
                            }
                            background: Rectangle {
                                color: hovered ? Theme.border : "transparent"
                                border.color: hovered ? Theme.primary : "transparent"
                                border.width: 1
                                radius: 4
                            }
                        }

                        popup: Popup {
                            y: rtspTransportField.height + 2
                            width: rtspTransportField.width
                            implicitHeight: Math.min(320, rtspTransportField.popup.visible ? contentItem.implicitHeight : 0)
                            padding: 4

                            contentItem: ListView {
                                clip: true
                                implicitHeight: contentHeight
                                model: rtspTransportField.popup.visible ? rtspTransportField.delegateModel : null
                                currentIndex: rtspTransportField.highlightedIndex
                            }

                            background: Rectangle {
                                color: Theme.bgWindow
                                border.color: Theme.primary
                                border.width: 1
                                radius: 6
                            }
                        }
                    }
                }
            }

            CheckBox {
                id: remoteRecorderCheckBox
                text: qsTr("LNG_00569")
                Layout.fillWidth: true
                onCheckedChanged: {
                    if (checked && rtspTransportField.currentIndex === 0) {
                        rtspTransportField.currentIndex = 1;
                    }
                }
                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: remoteRecorderCheckBox.hovered
                ToolTip.text: qsTr("LNG_00570")
            }

            Button {
                id: testPortsBtn
                text: rootPanel.isTestingPorts ? qsTr("LNG_00572") : qsTr("LNG_00571")
                Layout.fillWidth: true

                contentItem: RowLayout {
                    spacing: 6
                    Image {
                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='3' stroke-linecap='round'><path d='M12 2a10 10 0 1 0 10 10'></path></svg>"
                        Layout.preferredWidth: 14
                        Layout.preferredHeight: 14
                        visible: rootPanel.isTestingPorts
                        fillMode: Image.PreserveAspectFit

                        RotationAnimation on rotation {
                            from: 0
                            to: 360
                            duration: 1000
                            loops: Animation.Infinite
                            running: rootPanel.isTestingPorts
                        }
                    }
                    Text {
                        text: testPortsBtn.text
                        font.bold: true
                        font.pixelSize: 11
                        color: testPortsBtn.hovered ? Theme.accent : Theme.textSecondary
                        Layout.fillWidth: true
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }

                background: Rectangle {
                    implicitHeight: 30
                    color: testPortsBtn.pressed ? Theme.bgPressed : (testPortsBtn.hovered ? Theme.borderSubtle : Theme.bgSurfaceAlt)
                    border.color: testPortsBtn.hovered ? Theme.accent : Theme.border
                    border.width: 1
                    radius: 6
                }

                onClicked: {
                    var ip = ipField.text.trim();
                    if (ip === "") {
                        rootPanel.statusColor = Theme.dangerBright;
                        rootPanel.statusMessage = qsTr("LNG_00573");
                        return;
                    }
                    var sdkP = parseInt(portField.text) || 8000;
                    var httpP = parseInt(httpPortField.text) || 80;
                    var rtspP = parseInt(rtspPortField.text) || 554;

                    rootPanel.testedSdkPort = sdkP;
                    rootPanel.testedHttpPort = httpP;
                    rootPanel.testedRtspPort = rtspP;
                    rootPanel.statusMessage = "";
                    rootPanel.isTestingPorts = true;
                    HikvisionManager.testPortsAsync(ip, sdkP, httpP, rtspP);
                }
            }

            Rectangle {
                id: portTestResultBox
                visible: rootPanel.hasPortTestResult
                Layout.fillWidth: true
                implicitHeight: portTestResultCol.implicitHeight + 14
                color: Theme.bgWindow
                radius: 6
                border.color: (!rootPanel.testedRtspOpen || !rootPanel.testedSdkOpen) ? Theme.dangerHover : Theme.border
                border.width: 1

                ColumnLayout {
                    id: portTestResultCol
                    anchors.fill: parent
                    anchors.margins: 7
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Rectangle {
                            width: 8
                            height: 8
                            radius: 4
                            color: rootPanel.testedSdkOpen ? Theme.okBright : Theme.dangerHover
                        }
                        Text {
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            font.pixelSize: 10
                            color: rootPanel.testedSdkOpen ? Theme.okHover : Theme.dangerHover
                            text: "SDK (" + rootPanel.testedSdkPort + "): " + (rootPanel.testedSdkOpen ? qsTr("LNG_00574").arg(rootPanel.testedSdkMs) : qsTr("LNG_00575"))
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Rectangle {
                            width: 8
                            height: 8
                            radius: 4
                            color: rootPanel.testedRtspOpen ? Theme.okBright : Theme.dangerHover
                        }
                        Text {
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            font.pixelSize: 10
                            font.bold: !rootPanel.testedRtspOpen
                            color: rootPanel.testedRtspOpen ? Theme.okHover : Theme.danger
                            text: "RTSP (" + rootPanel.testedRtspPort + "): " + (rootPanel.testedRtspOpen ? qsTr("LNG_00576").arg(rootPanel.testedRtspMs) : qsTr("LNG_00577"))
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6
                        Rectangle {
                            width: 8
                            height: 8
                            radius: 4
                            color: rootPanel.testedHttpOpen ? Theme.okBright : (rootPanel.testedSdkOpen ? Theme.sliderHandleHover : Theme.dangerHover)
                        }
                        Text {
                            Layout.fillWidth: true
                            wrapMode: Text.Wrap
                            font.pixelSize: 10
                            color: rootPanel.testedHttpOpen ? Theme.okHover : (rootPanel.testedSdkOpen ? Theme.warn : Theme.dangerHover)
                            text: "HTTP (" + rootPanel.testedHttpPort + "): " + (rootPanel.testedHttpOpen ? qsTr("LNG_00578").arg(rootPanel.testedHttpMs) : qsTr("LNG_00579"))
                        }
                    }
                }
            }

            // Live status message feedback
            Text {
                text: rootPanel.statusMessage
                color: rootPanel.statusColor
                font.pixelSize: 10
                font.bold: true
                visible: text !== ""
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Button {
                    id: addBtn
                    text: rootPanel.isDiscovering ? qsTr("LNG_00092") : (rootPanel.editingIndex === -1 ? qsTr("LNG_00091") : qsTr("LNG_00090"))
                    Layout.fillWidth: true
                    highlighted: true

                    contentItem: RowLayout {
                        spacing: 8
                        Image {
                            source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.textOnPrimary) + "' stroke-width='3' stroke-linecap='round'><path d='M12 2a10 10 0 1 0 10 10'></path></svg>"
                            Layout.preferredWidth: 16
                            Layout.preferredHeight: 16
                            visible: rootPanel.isDiscovering
                            fillMode: Image.PreserveAspectFit

                            RotationAnimation on rotation {
                                from: 0
                                to: 360
                                duration: 1000
                                loops: Animation.Infinite
                                running: rootPanel.isDiscovering
                            }
                        }
                        Text {
                            text: addBtn.text
                            font.bold: true
                            color: Theme.textOnPrimary
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }

                    background: Rectangle {
                        color: addBtn.pressed ? Theme.primaryPressed : (addBtn.hovered ? Theme.primaryHover : Theme.primary)
                        radius: 6
                    }

                    onClicked: {
                        if (ipField.text === "" || passField.text === "") {
                            rootPanel.statusColor = Theme.dangerBright;
                            rootPanel.statusMessage = qsTr("LNG_00089");
                            return;
                        }

                        var ip = ipField.text.trim();
                        var sdkP = parseInt(portField.text) || 8000;
                        var httpP = parseInt(httpPortField.text) || 80;
                        var user = userField.text.trim();
                        var pass = passField.text;

                        rootPanel.statusColor = Theme.accent; // Cyan glowing text for loading
                        rootPanel.statusMessage = qsTr("LNG_00088");
                        rootPanel.isDiscovering = true;

                        // Log in and fetch camera channels from NVR asynchronously
                        HikvisionManager.discoverCamerasAsync(ip, sdkP, httpP, user, pass, remoteRecorderCheckBox.checked);
                    }
                }

                Button {
                    id: saveChangesBtn
                    text: qsTr("LNG_00632")
                    visible: rootPanel.editingIndex !== -1
                    implicitWidth: Math.max(96, saveChangesText.implicitWidth + 20)
                    Layout.fillHeight: true

                    contentItem: Text {
                        id: saveChangesText
                        text: saveChangesBtn.text
                        font.bold: true
                        color: Theme.textOnAccent
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    background: Rectangle {
                        color: saveChangesBtn.pressed ? Theme.accentPressed : (saveChangesBtn.hovered ? Theme.accentHover : Theme.accent)
                        radius: 6
                    }

                    onClicked: rootPanel.saveEditedRecorderWithoutDiscovery()
                }

                Button {
                    id: cancelBtn
                    text: qsTr("LNG_00059")
                    visible: rootPanel.editingIndex !== -1
                    implicitWidth: 80
                    Layout.fillHeight: true

                    contentItem: Text {
                        text: cancelBtn.text
                        font.bold: true
                        color: Theme.textPrimary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    background: Rectangle {
                        color: cancelBtn.pressed ? Theme.bgHoverSubtle : (cancelBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                        radius: 6
                        border.color: cancelBtn.hovered ? Theme.borderHover : Theme.border
                        border.width: 1
                    }

                    onClicked: rootPanel.resetFormFields()
                }
            }
        }
    }

    Text {
        text: qsTr("LNG_00087")
        color: Theme.textPrimary
        font {
            pixelSize: 13
            bold: true
        }
        Layout.fillWidth: true
        visible: rootPanel.recorders.length > 0
    }

    Item {
        id: recordersDragWrapper
        Layout.fillWidth: true
        implicitHeight: Math.max(recordersListColumn.implicitHeight, recordersListColumn.childrenRect.height)
        Layout.preferredHeight: implicitHeight
        height: implicitHeight
        visible: rootPanel.recorders.length > 0

        QtObject {
            id: recorderDragState
            property int sourceIdx: -1
            property int targetIdx: -1
            property string previewName: ""
            property string previewIp: ""
            property string previewCamCountLabel: "0"
            property real draggedHeight: 58
            function reset() {
                sourceIdx = -1;
                targetIdx = -1;
                previewName = "";
                previewIp = "";
                previewCamCountLabel = "0";
                draggedHeight = 58;
            }
        }

        Rectangle {
            id: recorderDragProxy
            visible: recorderDragState.sourceIdx !== -1
            enabled: false
            z: 9999
            width: recordersDragWrapper.width
            height: recorderDragState.draggedHeight
            radius: 8
            color: Theme.bgSurface
            border.color: Theme.accent
            border.width: 1.5
            opacity: 0.94

            RowLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 12

                Item {
                    width: 20
                    height: 28
                    Image {
                        anchors.centerIn: parent
                        width: 14
                        height: 14
                        sourceSize.width: 14
                        sourceSize.height: 14
                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + Theme.svg(Theme.iconAccent) + "'>" +
                               "<circle cx='9' cy='5' r='1.8'/><circle cx='15' cy='5' r='1.8'/>" +
                               "<circle cx='9' cy='12' r='1.8'/><circle cx='15' cy='12' r='1.8'/>" +
                               "<circle cx='9' cy='19' r='1.8'/><circle cx='15' cy='19' r='1.8'/>" +
                               "</svg>"
                    }
                }

                ColumnLayout {
                    spacing: 5
                    Layout.fillWidth: true

                    RowLayout {
                        spacing: 8
                        Layout.fillWidth: true

                        Text {
                            text: recorderDragState.previewName
                            color: Theme.textPrimary
                            font.bold: true
                            font.pixelSize: 12
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }

                        Text {
                            text: qsTr("LNG_00086").arg(recorderDragState.previewCamCountLabel)
                            color: Theme.textMuted
                            font.pixelSize: 10
                        }
                    }
                }
            }
        }

        ColumnLayout {
            id: recordersListColumn
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            spacing: 6

            function updateRecorderDropTarget(pointerYInWrapper) {
                var bestIdx = recorderDragState.sourceIdx;
                var bestDist = 1e9;
                for (var i = 0; i < recordersRepeater.count; ++i) {
                    var ch = recordersRepeater.itemAt(i);
                    if (!ch || !ch.visible) continue;
                    var topY = ch.mapToItem(recordersDragWrapper, 0, 0).y - (ch.pushOffsetY || 0);
                    var bottomY = topY + ch.height;
                    if (pointerYInWrapper >= topY - 4 && pointerYInWrapper <= bottomY + 4) {
                        bestIdx = i;
                        break;
                    }
                    var dist = Math.abs(pointerYInWrapper - (topY + bottomY) * 0.5);
                    if (dist < bestDist) {
                        bestDist = dist;
                        bestIdx = i;
                    }
                }
                recorderDragState.targetIdx = bestIdx;
            }

            Repeater {
                id: recordersRepeater
                model: rootPanel.recorders
                delegate: Rectangle {
                    id: card
                    property int recorderIndex: index
                    property var recorderData: modelData
                    readonly property bool isBeingDragged: recorderDragState.sourceIdx === recorderIndex
                    readonly property bool isDropTarget: recorderDragState.targetIdx === recorderIndex && recorderDragState.sourceIdx !== recorderIndex && recorderDragState.sourceIdx !== -1
                    readonly property bool dropAbove: isDropTarget && recorderDragState.sourceIdx > recorderIndex
                    readonly property bool dropBelow: isDropTarget && recorderDragState.sourceIdx < recorderIndex
                    readonly property real pushOffsetY: {
                        if (recorderDragState.sourceIdx === -1 || recorderDragState.targetIdx === -1 || recorderDragState.sourceIdx === recorderDragState.targetIdx)
                            return 0;
                        if (recorderDragState.sourceIdx === recorderIndex)
                            return 0;
                        if (recorderDragState.sourceIdx < recorderIndex && recorderIndex <= recorderDragState.targetIdx)
                            return -12;
                        if (recorderDragState.targetIdx <= recorderIndex && recorderIndex < recorderDragState.sourceIdx)
                            return 12;
                        return 0;
                    }

                    Layout.fillWidth: true
                    implicitHeight: Math.max(58, cardRow.implicitHeight + 16)
                    Layout.preferredHeight: implicitHeight
                    height: implicitHeight
                    color: isBeingDragged ? Theme.bgSelected : (isDropTarget ? Theme.accentTint : Theme.bgSurface)
                    radius: 8
                    border.color: isBeingDragged ? Theme.accent : (isDropTarget ? Theme.accent : Theme.border)
                    border.width: isBeingDragged ? 1.5 : 1
                    opacity: isBeingDragged ? 0.35 : 1.0
                    z: isBeingDragged ? 1 : 2

                    transform: Translate {
                        y: card.pushOffsetY
                        Behavior on y {
                            NumberAnimation { duration: 135; easing.type: Easing.OutCubic }
                        }
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: card.dropAbove ? parent.top : undefined
                        anchors.bottom: card.dropBelow ? parent.bottom : undefined
                        height: 3
                        radius: 1.5
                        color: Theme.accent
                        visible: card.isDropTarget
                        z: 5
                    }

                    RowLayout {
                        id: cardRow
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.margins: 10
                        spacing: 10

                        // Drag grip handle (only interactive when more than 1 recorder)
                        Item {
                            id: grpGrip
                            visible: rootPanel.recorders.length > 1
                            width: visible ? 32 : 0
                            height: 32
                            implicitWidth: width
                            implicitHeight: height
                            Layout.preferredWidth: width
                            Layout.preferredHeight: height
                            Layout.alignment: Qt.AlignVCenter

                            Image {
                                anchors.centerIn: parent
                                width: 14
                                height: 14
                                sourceSize.width: 14
                                sourceSize.height: 14
                                source: {
                                    var c = (grpDragMouse.containsMouse || card.isBeingDragged) ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.textDisabled);
                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + c + "'>" +
                                           "<circle cx='9' cy='5' r='1.8'/><circle cx='15' cy='5' r='1.8'/>" +
                                           "<circle cx='9' cy='12' r='1.8'/><circle cx='15' cy='12' r='1.8'/>" +
                                           "<circle cx='9' cy='19' r='1.8'/><circle cx='15' cy='19' r='1.8'/>" +
                                           "</svg>";
                                }
                            }

                            MouseArea {
                                id: grpDragMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                preventStealing: true
                                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                                onPressed: {
                                    var pt = card.mapToItem(recordersDragWrapper, 0, 0);
                                    recorderDragProxy.x = pt.x;
                                    recorderDragProxy.y = pt.y;
                                    recorderDragState.sourceIdx = card.recorderIndex;
                                    recorderDragState.targetIdx = card.recorderIndex;
                                    recorderDragState.previewName = card.recorderData ? ((card.recorderData.name ? card.recorderData.name + " (" + card.recorderData.ip + ")" : card.recorderData.ip)) : "";
                                    recorderDragState.previewIp = card.recorderData ? card.recorderData.ip : "";
                                    recorderDragState.previewCamCountLabel = rootPanel.formatCameraCountLabel(card.recorderData ? card.recorderData.cameras : null);
                                    recorderDragState.draggedHeight = card.height;
                                }

                                onPositionChanged: {
                                    if (!pressed || recorderDragState.sourceIdx === -1) return;
                                    var p = grpDragMouse.mapToItem(recordersDragWrapper, mouse.x, mouse.y);
                                    var totalH = Math.max(recordersDragWrapper.height, recordersListColumn.implicitHeight, recordersListColumn.childrenRect.height);
                                    var maxY = Math.max(0, totalH - recorderDragProxy.height);
                                    recorderDragProxy.y = Math.max(0, Math.min(maxY, p.y - recorderDragProxy.height * 0.5));
                                    recordersListColumn.updateRecorderDropTarget(p.y);
                                }

                                onReleased: {
                                    var fromI = recorderDragState.sourceIdx;
                                    var toI = recorderDragState.targetIdx;
                                    recorderDragState.reset();
                                    if (fromI !== -1 && toI !== -1 && fromI !== toI) {
                                        rootPanel.moveRecorderOrder(fromI, toI);
                                    }
                                }

                                onCanceled: recorderDragState.reset()

                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: grpDragMouse.containsMouse && recorderDragState.sourceIdx === -1
                                ToolTip.text: qsTr("LNG_00631")
                            }
                        }

                        ColumnLayout {
                            spacing: 5
                            Layout.fillWidth: true

                            RowLayout {
                                spacing: 8
                                Layout.fillWidth: true

                                Text {
                                    text: modelData.name ? modelData.name + " (" + modelData.ip + ")" : modelData.ip
                                    color: Theme.textPrimary
                                    font.bold: true
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: qsTr("LNG_00086").arg(rootPanel.formatCameraCountLabel(modelData.cameras))
                                    color: Theme.textMuted
                                    font.pixelSize: 10
                                }
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: 6

                                // SDK login status badge
                                Rectangle {
                                    id: sdkStatusBadge
                                    readonly property bool loggedIn: !!(rootPanel.activeSessionIps[modelData.ip])
                                    implicitWidth: sdkStatusRow.implicitWidth + 14
                                    height: 22
                                    radius: 6
                                    color: loggedIn ? Theme.okTint : Theme.dangerTint
                                    border.color: loggedIn ? Theme.okBorder : Theme.dangerBorder
                                    border.width: 1

                                    Row {
                                        id: sdkStatusRow
                                        anchors.centerIn: parent
                                        spacing: 5

                                        Rectangle {
                                            width: 7
                                            height: 7
                                            radius: 3.5
                                            antialiasing: true
                                            anchors.verticalCenter: parent.verticalCenter
                                            color: sdkStatusBadge.loggedIn ? Theme.okBright : Theme.danger
                                        }

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: sdkStatusBadge.loggedIn ? qsTr("LNG_00085") : qsTr("LNG_00084")
                                            color: sdkStatusBadge.loggedIn ? Theme.badgeChipOkText : Theme.badgeChipDangerText
                                            font.pixelSize: 10
                                            font.bold: true
                                        }
                                    }

                                    MouseArea {
                                        id: statusArea
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: recorderDragState.sourceIdx === -1
                                    }

                                    ToolTip.delay: Compact.toolTipDelay
                                    ToolTip.timeout: Compact.toolTipTimeout
                                    ToolTip.visible: statusArea.containsMouse
                                    ToolTip.text: qsTr("LNG_00083")
                                }

                                // WAN badge
                                Rectangle {
                                    visible: !!modelData.remoteRecorder
                                    implicitWidth: wanBadgeText.implicitWidth + 14
                                    height: 22
                                    radius: 6
                                    color: Theme.bgSelected
                                    border.color: Theme.accent
                                    border.width: 1

                                    Text {
                                        id: wanBadgeText
                                        anchors.centerIn: parent
                                        text: "WAN"
                                        color: Theme.accent
                                        font.pixelSize: 10
                                        font.bold: true
                                    }
                                }

                                // Encrypted stream BETA badge
                                Rectangle {
                                    id: streamKeyCardBetaBadge
                                    visible: !!(modelData.streamKey && String(modelData.streamKey).trim() !== "")
                                    implicitWidth: streamKeyCardBetaRow.implicitWidth + 14
                                    height: 22
                                    radius: 6
                                    color: streamKeyCardBetaHover.containsMouse ? Theme.primaryTint : Theme.primaryTint
                                    border.color: Theme.primaryHighlight
                                    border.width: 1

                                    Row {
                                        id: streamKeyCardBetaRow
                                        anchors.centerIn: parent
                                        spacing: 4

                                        Image {
                                            width: 11
                                            height: 11
                                            anchors.verticalCenter: parent.verticalCenter
                                            fillMode: Image.PreserveAspectFit
                                            sourceSize: Qt.size(22, 22)
                                            source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.primaryHighlight) + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='11' width='18' height='11' rx='2' ry='2'/><path d='M7 11V7a5 5 0 0 1 10 0v4'/></svg>"
                                        }

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: "BETA"
                                            color: Theme.primaryHighlight
                                            font.pixelSize: 10
                                            font.bold: true
                                        }
                                    }

                                    MouseArea {
                                        id: streamKeyCardBetaHover
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: recorderDragState.sourceIdx === -1
                                    }

                                    ToolTip.delay: Compact.toolTipDelay
                                    ToolTip.timeout: Compact.toolTipTimeout
                                    ToolTip.visible: streamKeyCardBetaHover.containsMouse
                                    ToolTip.text: qsTr("LNG_00826")
                                }

                                // Thumbnail generation progress badge
                                Rectangle {
                                    id: thumbProgressBadge
                                    property var prog: rootPanel.thumbnailProgressMap[modelData.ip]
                                    visible: !!prog
                                    implicitWidth: thumbProgressRow.implicitWidth + 14
                                    height: 22
                                    radius: 6
                                    color: Theme.infoTint
                                    border.color: Theme.infoBright
                                    border.width: 1

                                    Row {
                                        id: thumbProgressRow
                                        anchors.centerIn: parent
                                        spacing: 5

                                        BusyIndicator {
                                            width: 14
                                            height: 14
                                            running: thumbProgressBadge.visible
                                            anchors.verticalCenter: parent.verticalCenter
                                        }

                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: thumbProgressBadge.prog ? qsTr("LNG_00646").arg(thumbProgressBadge.prog.completed).arg(thumbProgressBadge.prog.total).arg(thumbProgressBadge.prog.percent) : ""
                                            color: Theme.info
                                            font.pixelSize: 10
                                            font.bold: true
                                        }
                                    }
                                }
                            }
                        }

                        // Right-aligned unified segmented action bar
                        Rectangle {
                            id: nvrActionBar
                            Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                            implicitWidth: nvrActionRow.implicitWidth + 2
                            implicitHeight: 30
                            height: 30
                            radius: 6
                            color: Theme.bgWindow
                            border.color: Theme.border
                            border.width: 1
                            enabled: recorderDragState.sourceIdx === -1

                            Row {
                                id: nvrActionRow
                                anchors.centerIn: parent
                                spacing: 0
                                height: 28

                                Button {
                                    id: webBtn
                                    implicitWidth: 30
                                    implicitHeight: 28
                                    padding: 0
                                    horizontalPadding: 0
                                    verticalPadding: 0

                                    contentItem: Item {
                                        Image {
                                            anchors.centerIn: parent
                                            width: 15
                                            height: 15
                                            fillMode: Image.PreserveAspectFit
                                            sourceSize: Qt.size(32, 32)
                                            source: {
                                                var colorStr = webBtn.hovered ? Theme.svg(Theme.infoHover) : Theme.svg(Theme.iconInfo);
                                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6'></path><polyline points='15 3 21 3 21 9'></polyline><line x1='10' y1='14' x2='21' y2='3'></line></svg>";
                                            }
                                        }
                                    }

                                    background: Item {
                                        Rectangle {
                                            anchors.fill: parent
                                            anchors.margins: 1
                                            radius: 4
                                            color: webBtn.pressed ? Theme.rgba(Theme.info, 0.33) : (webBtn.hovered ? "#3838bdf8" : "transparent")
                                            Behavior on color { ColorAnimation { duration: 110 } }
                                        }
                                    }

                                    onClicked: {
                                        var hPort = modelData.httpPort || (modelData.port == 8000 ? 80 : modelData.port) || 80;
                                        var url = "http://" + modelData.ip + (hPort == 80 ? "" : ":" + hPort);
                                        Qt.openUrlExternally(url);
                                    }

                                    ToolTip.delay: Compact.toolTipDelay
                                    ToolTip.timeout: Compact.toolTipTimeout
                                    ToolTip.visible: webBtn.hovered
                                    ToolTip.text: qsTr("LNG_00082")
                                }

                                Rectangle {
                                    width: 1
                                    height: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: Theme.rgba(Theme.textMuted, 0.25)
                                }

                                Item {
                                    id: layoutBtnWrap
                                    implicitWidth: 30
                                    implicitHeight: 28
                                    width: 30
                                    height: 28

                                    Button {
                                        id: layoutBtn
                                        anchors.fill: parent
                                        padding: 0
                                        horizontalPadding: 0
                                        verticalPadding: 0
                                        focusPolicy: Qt.NoFocus

                                        readonly property var layoutState: {
                                            var _r = rootPanel.layoutRevision;
                                            return rootPanel.getRecorderLayoutState(modelData.ip);
                                        }
                                        readonly property bool layoutExists: layoutState.exists
                                        readonly property bool canRestore: !layoutExists && rootPanel.countActiveCameras(modelData.cameras) > 0
                                        enabled: canRestore
                                        opacity: canRestore ? 1.0 : 0.55

                                        contentItem: Item {
                                            Image {
                                                anchors.centerIn: parent
                                                width: 15
                                                height: 15
                                                fillMode: Image.PreserveAspectFit
                                                sourceSize: Qt.size(32, 32)
                                                source: {
                                                    if (layoutBtn.layoutExists) {
                                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='3' width='7' height='7' rx='1'></rect><rect x='14' y='3' width='7' height='7' rx='1'></rect><rect x='3' y='14' width='7' height='7' rx='1'></rect><rect x='14' y='14' width='7' height='7' rx='1'></rect></svg>";
                                                    }
                                                    var restoreColor = layoutBtn.canRestore
                                                        ? (layoutBtn.hovered ? Theme.svg(Theme.primaryHighlight) : Theme.svg(Theme.iconWarn))
                                                        : Theme.svg(Theme.iconMuted);
                                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + restoreColor + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='3' width='7' height='7' rx='1'></rect><rect x='14' y='3' width='7' height='7' rx='1'></rect><rect x='3' y='14' width='7' height='7' rx='1'></rect><line x1='17.5' y1='14' x2='17.5' y2='21'></line><line x1='14' y1='17.5' x2='21' y2='17.5'></line></svg>";
                                                }
                                            }
                                        }

                                        background: Item {
                                            Rectangle {
                                                anchors.fill: parent
                                                anchors.margins: 1
                                                radius: 4
                                                color: layoutBtn.layoutExists
                                                    ? "#282dd4bf"
                                                    : (layoutBtn.canRestore
                                                        ? (layoutBtn.pressed ? Theme.rgba(Theme.primary, 0.33) : (layoutBtn.hovered ? "#38ff7a00" : "transparent"))
                                                        : "transparent")
                                                Behavior on color { ColorAnimation { duration: 110 } }
                                            }
                                            Rectangle {
                                                visible: layoutBtn.layoutExists
                                                anchors.left: parent.left
                                                anchors.right: parent.right
                                                anchors.bottom: parent.bottom
                                                anchors.leftMargin: 5
                                                anchors.rightMargin: 5
                                                anchors.bottomMargin: 1
                                                height: 2
                                                radius: 1
                                                color: "#2dd4bf"
                                            }
                                        }

                                        onClicked: {
                                            if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.restoreRecorderLayout) {
                                                rootWindow.restoreRecorderLayout(modelData.ip);
                                                rootPanel.layoutRevision++;
                                            }
                                        }
                                    }

                                    MouseArea {
                                        id: layoutBtnHover
                                        anchors.fill: parent
                                        visible: !layoutBtn.enabled
                                        hoverEnabled: true
                                        acceptedButtons: Qt.NoButton
                                    }

                                    ToolTip.delay: Compact.toolTipDelay
                                    ToolTip.timeout: Compact.toolTipTimeout
                                    ToolTip.visible: layoutBtnHover.containsMouse || layoutBtn.hovered
                                    ToolTip.text: layoutBtn.layoutExists
                                        ? qsTr("LNG_00782")
                                        : (layoutBtn.canRestore ? qsTr("LNG_00783") : qsTr("LNG_00784"))
                                }

                                Rectangle {
                                    width: 1
                                    height: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: Theme.rgba(Theme.textMuted, 0.25)
                                }

                                Button {
                                    id: listBtn
                                    implicitWidth: 30
                                    implicitHeight: 28
                                    padding: 0
                                    horizontalPadding: 0
                                    verticalPadding: 0

                                    contentItem: Item {
                                        Image {
                                            anchors.centerIn: parent
                                            width: 15
                                            height: 15
                                            fillMode: Image.PreserveAspectFit
                                            sourceSize: Qt.size(32, 32)
                                            source: {
                                                var colorStr = listBtn.hovered ? Theme.svg(Theme.purpleHover) : Theme.svg(Theme.purple);
                                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='2' y='3' width='20' height='14' rx='2' ry='2'></rect><line x1='8' y1='21' x2='16' y2='21'></line><line x1='12' y1='17' x2='12' y2='21'></line></svg>";
                                            }
                                        }
                                    }

                                    background: Item {
                                        Rectangle {
                                            anchors.fill: parent
                                            anchors.margins: 1
                                            radius: 4
                                            color: listBtn.pressed ? "#55a855f7" : (listBtn.hovered ? "#38a855f7" : "transparent")
                                            Behavior on color { ColorAnimation { duration: 110 } }
                                        }
                                    }

                                    onClicked: {
                                        rootPanel.openCamerasWindow(modelData);
                                    }

                                    ToolTip.delay: Compact.toolTipDelay
                                    ToolTip.timeout: Compact.toolTipTimeout
                                    ToolTip.visible: listBtn.hovered
                                    ToolTip.text: qsTr("LNG_00081")
                                }

                                Rectangle {
                                    width: 1
                                    height: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: Theme.rgba(Theme.textMuted, 0.25)
                                }

                                Button {
                                    id: ptzToggleBtn
                                    implicitWidth: 30
                                    implicitHeight: 28
                                    padding: 0
                                    horizontalPadding: 0
                                    verticalPadding: 0
                                    focusPolicy: Qt.NoFocus
                                    readonly property bool ptzDisabled: !!modelData.disablePtz

                                    contentItem: Item {
                                        Image {
                                            anchors.centerIn: parent
                                            width: 15
                                            height: 15
                                            fillMode: Image.PreserveAspectFit
                                            sourceSize: Qt.size(32, 32)
                                            source: {
                                                var colorStr = ptzToggleBtn.ptzDisabled
                                                    ? Theme.svg(Theme.danger)
                                                    : (ptzToggleBtn.hovered ? Theme.svg(Theme.okHover) : Theme.svg(Theme.ok));
                                                var slash = ptzToggleBtn.ptzDisabled
                                                    ? "<line x1='3' y1='3' x2='21' y2='21' stroke='" + Theme.svg(Theme.iconDanger) + "' stroke-width='2.5'></line>"
                                                    : "";
                                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>" +
                                                       "<polyline points='5 9 2 12 5 15'></polyline><polyline points='9 5 12 2 15 5'></polyline>" +
                                                       "<polyline points='15 19 12 22 9 19'></polyline><polyline points='19 9 22 12 19 15'></polyline>" +
                                                       "<line x1='2' y1='12' x2='22' y2='12'></line><line x1='12' y1='2' x2='12' y2='22'></line>" +
                                                       slash + "</svg>";
                                            }
                                        }
                                    }

                                    background: Item {
                                        Rectangle {
                                            anchors.fill: parent
                                            anchors.margins: 1
                                            radius: 4
                                            color: ptzToggleBtn.ptzDisabled
                                                ? ((ptzToggleBtn.pressed || ptzToggleBtn.hovered) ? Theme.rgba(Theme.danger, 0.33) : "#38ef4444")
                                                : (ptzToggleBtn.pressed ? "#5522c55e" : (ptzToggleBtn.hovered ? "#3822c55e" : "transparent"))
                                            Behavior on color { ColorAnimation { duration: 110 } }
                                        }
                                        Rectangle {
                                            visible: ptzToggleBtn.ptzDisabled
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.bottom: parent.bottom
                                            anchors.leftMargin: 5
                                            anchors.rightMargin: 5
                                            anchors.bottomMargin: 1
                                            height: 2
                                            radius: 1
                                            color: Theme.danger
                                        }
                                    }

                                    onClicked: {
                                        rootPanel.toggleRecorderPtz(index);
                                    }

                                    ToolTip.delay: Compact.toolTipDelay
                                    ToolTip.timeout: Compact.toolTipTimeout
                                    ToolTip.visible: ptzToggleBtn.hovered
                                    ToolTip.text: ptzToggleBtn.ptzDisabled ? qsTr("LNG_00774") : qsTr("LNG_00773")
                                }

                                Rectangle {
                                    width: 1
                                    height: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: Theme.rgba(Theme.textMuted, 0.25)
                                }

                                Button {
                                    id: editBtn
                                    implicitWidth: 30
                                    implicitHeight: 28
                                    padding: 0
                                    horizontalPadding: 0
                                    verticalPadding: 0
                                    readonly property bool isEditingThis: rootPanel.editingIndex === index

                                    contentItem: Item {
                                        Image {
                                            anchors.centerIn: parent
                                            width: 15
                                            height: 15
                                            fillMode: Image.PreserveAspectFit
                                            sourceSize: Qt.size(32, 32)
                                            source: {
                                                var colorStr = (editBtn.hovered || editBtn.isEditingThis) ? Theme.svg(Theme.primaryHighlight) : Theme.svg(Theme.iconPrimary);
                                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polygon points='16 3 21 8 8 21 3 21 3 16 16 3'></polygon></svg>";
                                            }
                                        }
                                    }

                                    background: Item {
                                        Rectangle {
                                            anchors.fill: parent
                                            anchors.margins: 1
                                            radius: 4
                                            color: editBtn.isEditingThis
                                                ? ((editBtn.pressed || editBtn.hovered) ? Theme.rgba(Theme.primary, 0.33) : "#40ff7a00")
                                                : (editBtn.pressed ? Theme.rgba(Theme.primary, 0.33) : (editBtn.hovered ? "#38ff7a00" : "transparent"))
                                            Behavior on color { ColorAnimation { duration: 110 } }
                                        }
                                        Rectangle {
                                            visible: editBtn.isEditingThis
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

                                    onClicked: {
                                        // Populate input fields for editing
                                        nameField.text = modelData.name || "";
                                        ipField.text = modelData.ip;
                                        portField.text = modelData.sdkPort || modelData.port || "8000";
                                        httpPortField.text = modelData.httpPort || (modelData.port == 8000 ? "80" : modelData.port) || "80";
                                        rtspPortField.text = modelData.rtspPort || "554";
                                        userField.text = modelData.username;
                                        passField.text = modelData.password;
                                        streamKeyField.text = modelData.streamKey || "";
                                        rootPanel.revealStreamKey = false;

                                        if (modelData.rtspTransport === "tcp") {
                                            rtspTransportField.currentIndex = 1;
                                        } else if (modelData.rtspTransport === "udp") {
                                            rtspTransportField.currentIndex = 2;
                                        } else {
                                            rtspTransportField.currentIndex = 0;
                                        }
                                        remoteRecorderCheckBox.checked = !!modelData.remoteRecorder;
                                        rootPanel.hasPortTestResult = false;
                                        rootPanel.statusMessage = "";

                                        rootPanel.editingIndex = index;
                                    }

                                    ToolTip.delay: Compact.toolTipDelay
                                    ToolTip.timeout: Compact.toolTipTimeout
                                    ToolTip.visible: editBtn.hovered
                                    ToolTip.text: qsTr("LNG_00080")
                                }

                                Rectangle {
                                    width: 1
                                    height: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    color: Theme.rgba(Theme.textMuted, 0.25)
                                }

                                Button {
                                    id: delBtn
                                    implicitWidth: 30
                                    implicitHeight: 28
                                    padding: 0
                                    horizontalPadding: 0
                                    verticalPadding: 0

                                    contentItem: Item {
                                        Image {
                                            anchors.centerIn: parent
                                            width: 15
                                            height: 15
                                            fillMode: Image.PreserveAspectFit
                                            sourceSize: Qt.size(32, 32)
                                            source: {
                                                var colorStr = delBtn.hovered ? Theme.svg(Theme.iconDanger) : Theme.svg(Theme.iconDanger);
                                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='3 6 5 6 21 6'></polyline><path d='M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2'></path><line x1='10' y1='11' x2='10' y2='17'></line><line x1='14' y1='11' x2='14' y2='17'></line></svg>";
                                            }
                                        }
                                    }

                                    background: Item {
                                        Rectangle {
                                            anchors.fill: parent
                                            anchors.margins: 1
                                            radius: 4
                                            color: delBtn.pressed ? Theme.rgba(Theme.danger, 0.40) : (delBtn.hovered ? "#44ef4444" : "transparent")
                                            Behavior on color { ColorAnimation { duration: 110 } }
                                        }
                                    }

                                    onClicked: {
                                        deleteConfirmDialog1.targetIndex = index;
                                        deleteConfirmDialog1.targetIp = modelData.ip;
                                        deleteConfirmDialog1.open();
                                    }

                                    ToolTip.delay: Compact.toolTipDelay
                                    ToolTip.timeout: Compact.toolTipTimeout
                                    ToolTip.visible: delBtn.hovered
                                    ToolTip.text: qsTr("LNG_00079")
                                }
                            }
                        }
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
