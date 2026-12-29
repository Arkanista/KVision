import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Utils 1.0
import CCTV_Viewer.Themes 1.0

ThemedWindow {
    id: camerasWin

    width: 900
    height: 840
    color: Theme.bgWindow
    title: (recorder && recorder.ip) ? (recorder.name ? qsTr("LNG_00074").arg(recorder.name) : qsTr("LNG_00074").arg(recorder.ip)) : qsTr("LNG_00073")

    property var recorder: ({})

    Component.onCompleted: camerasKeyScope.forceActiveFocus()
    onVisibleChanged: {
        if (visible) {
            camerasKeyScope.forceActiveFocus();
        }
    }

    onClosing: {
        camerasWin.destroy();
        if (typeof rootWindow !== "undefined" && rootWindow) {
            rootWindow.triggerGcDeferred();
        }
    }

    // Track thumbnail refresh counters per cache key
    property var refreshCounters: ({})

    // Track selected cameras: { "channelId": true }
    property var selectedChannels: ({})
    property bool showDisabledChannels: true

    readonly property var disabledChannelsMap: {
        var _dep = (typeof rootWindow !== "undefined" && rootWindow) ? rootWindow.hikvisionRecordersJson : "";
        var map = {};
        try {
            var data = JSON.parse(_dep || "[]");
            for (var i = 0; i < data.length; i++) {
                if (data[i] && data[i].ip === recorder.ip && (!recorder.port || String(data[i].port) === String(recorder.port))) {
                    var cams = data[i].cameras || [];
                    for (var j = 0; j < cams.length; j++) {
                        if (cams[j] && cams[j].disabled === true) {
                            map[String(cams[j].channelId)] = true;
                        }
                    }
                    break;
                }
            }
        } catch (e) {
            var fallbackCams = (recorder && recorder.cameras) ? recorder.cameras : [];
            for (var k = 0; k < fallbackCams.length; k++) {
                if (fallbackCams[k] && fallbackCams[k].disabled === true) {
                    map[String(fallbackCams[k].channelId)] = true;
                }
            }
        }
        return map;
    }

    readonly property bool recorderPtzDisabled: {
        var _dep = (typeof rootWindow !== "undefined" && rootWindow) ? rootWindow.hikvisionRecordersJson : "";
        try {
            var data = JSON.parse(_dep || "[]");
            for (var i = 0; i < data.length; i++) {
                if (data[i] && data[i].ip === recorder.ip && (!recorder.port || String(data[i].port) === String(recorder.port))) {
                    return data[i].disablePtz === true;
                }
            }
        } catch (e) {}
        return !!(recorder && recorder.disablePtz);
    }

    readonly property var ptzDisabledChannelsMap: {
        var _dep = (typeof rootWindow !== "undefined" && rootWindow) ? rootWindow.hikvisionRecordersJson : "";
        var map = {};
        try {
            var data = JSON.parse(_dep || "[]");
            for (var i = 0; i < data.length; i++) {
                if (data[i] && data[i].ip === recorder.ip && (!recorder.port || String(data[i].port) === String(recorder.port))) {
                    var cams = data[i].cameras || [];
                    for (var j = 0; j < cams.length; j++) {
                        if (cams[j] && cams[j].disablePtz === true) {
                            map[String(cams[j].channelId)] = true;
                        }
                    }
                    break;
                }
            }
        } catch (e) {
            var fallbackCams = (recorder && recorder.cameras) ? recorder.cameras : [];
            for (var k = 0; k < fallbackCams.length; k++) {
                if (fallbackCams[k] && fallbackCams[k].disablePtz === true) {
                    map[String(fallbackCams[k].channelId)] = true;
                }
            }
        }
        return map;
    }

    readonly property var channelFillModeMap: {
        var _dep = (typeof rootWindow !== "undefined" && rootWindow) ? rootWindow.hikvisionRecordersJson : "";
        var map = {};
        try {
            var data = JSON.parse(_dep || "[]");
            for (var i = 0; i < data.length; i++) {
                if (data[i] && data[i].ip === recorder.ip && (!recorder.port || String(data[i].port) === String(recorder.port))) {
                    var cams = data[i].cameras || [];
                    for (var j = 0; j < cams.length; j++) {
                        if (cams[j]) {
                            var m = String(cams[j].videoFillMode || "");
                            if (m === "fill" || m === "fit" || m === "stretch") {
                                map[String(cams[j].channelId)] = m;
                            }
                        }
                    }
                    break;
                }
            }
        } catch (e) {}
        return map;
    }

    readonly property int totalChannelCount: (recorder && recorder.cameras) ? recorder.cameras.length : 0
    readonly property int activeChannelCount: {
        var cams = (recorder && recorder.cameras) ? recorder.cameras : [];
        var active = 0;
        for (var i = 0; i < cams.length; i++) {
            if (cams[i] && !disabledChannelsMap[String(cams[i].channelId)]) {
                active++;
            }
        }
        return active;
    }
    readonly property int selectedActiveCount: {
        var cams = (recorder && recorder.cameras) ? recorder.cameras : [];
        var count = 0;
        for (var i = 0; i < cams.length; i++) {
            var cid = String(cams[i].channelId);
            if (selectedChannels[cid] && !disabledChannelsMap[cid]) count++;
        }
        return count;
    }
    readonly property int selectedDisabledCount: {
        var cams = (recorder && recorder.cameras) ? recorder.cameras : [];
        var count = 0;
        for (var i = 0; i < cams.length; i++) {
            var cid = String(cams[i].channelId);
            if (selectedChannels[cid] && disabledChannelsMap[cid]) count++;
        }
        return count;
    }

    function isChannelDisabled(channelId) {
        return !!disabledChannelsMap[String(channelId)];
    }

    function isChannelPtzDisabled(channelId) {
        return !!ptzDisabledChannelsMap[String(channelId)];
    }

    function getChannelFillMode(channelId) {
        return channelFillModeMap[String(channelId)] || "";
    }

    function nextFillMode(cur) {
        if (cur === "") return "fill";
        if (cur === "fill") return "fit";
        if (cur === "fit") return "stretch";
        return "";
    }

    function fillModeIconSource(mode, colorStr) {
        var c = colorStr || Theme.svg(Theme.iconMuted);
        if (mode === "fill") {
            // 4 outward expand arrows (crop to fill)
            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polyline points='15 3 21 3 21 9'/><polyline points='9 21 3 21 3 15'/><line x1='21' y1='3' x2='14' y2='10'/><line x1='3' y1='21' x2='10' y2='14'/></svg>";
        }
        if (mode === "fit") {
            // Outer frame with letterbox horizontal bars
            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='2' y='4' width='20' height='16' rx='2'/><rect x='2' y='8' width='20' height='8'/></svg>";
        }
        if (mode === "stretch") {
            // Outer frame with horizontal & vertical stretch arrows
            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='2' y='4' width='20' height='16' rx='2'/><polyline points='8 9 5 12 8 15'/><polyline points='16 9 19 12 16 15'/><line x1='5' y1='12' x2='19' y2='12'/></svg>";
        }
        // Global / default: outer frame with inner dashed box
        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='2' y='4' width='20' height='16' rx='2'/><rect x='7' y='8' width='10' height='8' rx='1' stroke-dasharray='2 2'/></svg>";
    }

    function isChannelSelected(channelId) {
        return !!selectedChannels[String(channelId)];
    }

    function toggleChannelSelection(channelId) {
        var s = Object.assign({}, selectedChannels);
        var key = String(channelId);
        if (s[key]) {
            delete s[key];
        } else {
            s[key] = true;
        }
        selectedChannels = s;
    }

    function toggleSelectAllVisible() {
        var cams = recorder.cameras || [];
        var visibleIds = [];
        var allSelected = true;
        for (var i = 0; i < cams.length; i++) {
            var cid = String(cams[i].channelId);
            if (!showDisabledChannels && isChannelDisabled(cid)) continue;
            visibleIds.push(cid);
            if (!selectedChannels[cid]) {
                allSelected = false;
            }
        }
        if (visibleIds.length === 0) return;
        var s = Object.assign({}, selectedChannels);
        for (var j = 0; j < visibleIds.length; j++) {
            if (allSelected) {
                delete s[visibleIds[j]];
            } else {
                s[visibleIds[j]] = true;
            }
        }
        selectedChannels = s;
    }

    function getSelectedCount() {
        return Object.keys(selectedChannels).length;
    }

    function addAllChannelsToActiveLayout() {
        var cams = recorder.cameras || [];
        var active = [];
        for (var i = 0; i < cams.length; ++i) {
            if (!isChannelDisabled(cams[i].channelId)) {
                active.push(cams[i]);
            }
        }
        addCamerasToActiveLayout(active);
    }

    function addSelectedChannelsToActiveLayout() {
        var cams = recorder.cameras || [];
        var selected = [];
        for (var i = 0; i < cams.length; ++i) {
            if (isChannelSelected(cams[i].channelId) && !isChannelDisabled(cams[i].channelId)) {
                selected.push(cams[i]);
            }
        }
        addCamerasToActiveLayout(selected);
    }

    function setSelectedChannelsDisabled(disabled) {
        var cams = recorder.cameras || [];
        var ids = [];
        for (var i = 0; i < cams.length; ++i) {
            var cid = cams[i].channelId;
            if (isChannelSelected(cid)) {
                ids.push(cid);
            }
        }
        if (ids.length > 0) {
            setChannelsDisabled(ids, disabled);
            selectedChannels = ({});
        }
    }

    function setSelectedChannelsFillMode(mode) {
        var cams = recorder.cameras || [];
        var ids = [];
        for (var i = 0; i < cams.length; ++i) {
            var cid = cams[i].channelId;
            if (isChannelSelected(cid)) {
                ids.push(cid);
            }
        }
        if (ids.length > 0) {
            setChannelsFillMode(ids, mode);
        }
    }

    function addCamerasToActiveLayout(camerasList) {
        if (!camerasList || camerasList.length === 0) return;
        var activeLayoutModel = Utils.currentModel();
        if (!activeLayoutModel || activeLayoutModel.count === 0) return;

        // Collect all unfilled viewports (where url is empty or whitespace)
        var emptyIndices = [];
        for (var i = 0; i < activeLayoutModel.count; ++i) {
            var vp = activeLayoutModel.get(i);
            if (!vp.url || String(vp.url).trim() === "") {
                emptyIndices.push(i);
            }
        }

        var addedCount = 0;
        var camIdx = 0;

        // 1. Fill empty viewports first
        while (camIdx < camerasList.length && emptyIndices.length > 0) {
            var targetIdx = emptyIndices.shift();
            var cam = camerasList[camIdx++];
            var targetVp = activeLayoutModel.get(targetIdx);
            if (targetVp) {
                var camUrl = "hikvision://" + recorder.ip + "/" + cam.channelId;
                targetVp.url = camUrl;
                targetVp.secondaryUrl = camUrl;
                targetVp.streamMode = 0;
                addedCount++;
            }
        }

        // 2. If there are still cameras to add and no empty slots left, overwrite starting from 0
        var overwriteIdx = 0;
        while (camIdx < camerasList.length && overwriteIdx < activeLayoutModel.count) {
            var cam2 = camerasList[camIdx++];
            var targetVp2 = activeLayoutModel.get(overwriteIdx++);
            if (targetVp2) {
                var camUrl2 = "hikvision://" + recorder.ip + "/" + cam2.channelId;
                targetVp2.url = camUrl2;
                targetVp2.secondaryUrl = camUrl2;
                targetVp2.streamMode = 0;
                addedCount++;
            }
        }

        if (addedCount > 0) {
            Utils.log_info(qsTr("LNG_00648").arg(addedCount));
        }
    }

    // Helper to build the RTSP sub-stream URL for thumbnails
    function subStreamUrl(rec, cam) {
        var creds = "";
        if (rec.username) {
            creds = encodeURIComponent(rec.username) + (rec.password ? (":" + encodeURIComponent(rec.password)) : "") + "@";
        }
        return "rtsp://" + creds + rec.ip + ":" + (rec.rtspPort || 554) + "/Streaming/Channels/" + cam.channelId + "02";
    }

    // Helper to build the cache key for a camera
    function cacheKeyFor(rec, cam) {
        return rec.ip + "_" + cam.channelId;
    }

    function generateThumbnails() {
        var cams = recorder.cameras || [];
        var enabledCams = [];
        for (var i = 0; i < cams.length; i++) {
            if (!isChannelDisabled(cams[i].channelId)) {
                enabledCams.push(cams[i]);
            }
        }
        if (enabledCams.length === 0) return;
        var recMap = {
            "ip": recorder.ip,
            "port": recorder.sdkPort || recorder.port || 8000,
            "sdkPort": recorder.sdkPort || recorder.port || 8000,
            "httpPort": recorder.httpPort || (recorder.port == 8000 ? 80 : recorder.port) || 80,
            "rtspPort": recorder.rtspPort || 554,
            "username": recorder.username,
            "password": recorder.password,
            "streamKey": (typeof rootWindow !== "undefined" && rootWindow && rootWindow.getRecorderStreamKey)
                ? rootWindow.getRecorderStreamKey(recorder.ip) : (recorder.streamKey || ""),
            "cameras": enabledCams
        };
        ThumbnailProvider.generateThumbnails(recMap);
    }

    // Listen for thumbnail ready signals
    Connections {
        target: ThumbnailProvider

        function onThumbnailReady(cacheKey) {
            var val = camerasWin.refreshCounters[cacheKey] || 0;
            var newCounters = {}
            for (var k in camerasWin.refreshCounters) {
                newCounters[k] = camerasWin.refreshCounters[k];
            }
            newCounters[cacheKey] = val + 1;
            camerasWin.refreshCounters = newCounters; // trigger binding update
        }
    }

    FocusScope {
        id: camerasKeyScope
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: camerasWin.close()

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 14
            spacing: 12

        // Header Section
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Image {
                width: 24
                height: 24
                sourceSize.width: 24
                sourceSize.height: 24
                Layout.alignment: Qt.AlignVCenter
                source: "data:image/svg+xml;utf8," +
                        "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none'>" +
                        "<rect x='2' y='6' width='20' height='11' rx='2' stroke='" + Theme.svg(Theme.iconDefault) + "' stroke-width='2'/>" +
                        "<line x1='2' y1='12.5' x2='22' y2='12.5' stroke='" + Theme.svg(Theme.iconDefault) + "' stroke-width='1.3'/>" +
                        "<circle cx='5.5' cy='9.2' r='1.2' fill='" + Theme.svg(Theme.iconAccent) + "'/>" +
                        "<circle cx='8.5' cy='9.2' r='1.0' fill='" + Theme.svg(Theme.iconDefault) + "'/>" +
                        "<line x1='12' y1='9.2' x2='19' y2='9.2' stroke='" + Theme.svg(Theme.iconDefault) + "' stroke-width='1.7' stroke-linecap='round'/>" +
                        "<line x1='5' y1='14.8' x2='9' y2='14.8' stroke='" + Theme.svg(Theme.iconDefault) + "' stroke-width='1.4' stroke-linecap='round'/>" +
                        "<line x1='15' y1='14.8' x2='19' y2='14.8' stroke='" + Theme.svg(Theme.iconDefault) + "' stroke-width='1.4' stroke-linecap='round'/>" +
                        "<line x1='5.5' y1='17' x2='5.5' y2='19.2' stroke='" + Theme.svg(Theme.iconDefault) + "' stroke-width='2' stroke-linecap='round'/>" +
                        "<line x1='18.5' y1='17' x2='18.5' y2='19.2' stroke='" + Theme.svg(Theme.iconDefault) + "' stroke-width='2' stroke-linecap='round'/>" +
                        "</svg>"
            }

            ColumnLayout {
                spacing: 1
                Layout.fillWidth: true

                Text {
                    text: recorder.name ? recorder.name : (recorder.ip ? recorder.ip : "")
                    color: Theme.textPrimary
                    font.bold: true
                    font.pixelSize: 13
                }

                Text {
                    text: {
                        if (!recorder || !recorder.ip) return "";
                        if (camerasWin.activeChannelCount < camerasWin.totalChannelCount) {
                            return qsTr("LNG_00766").arg(recorder.ip).arg(recorder.port || 0).arg(camerasWin.activeChannelCount).arg(camerasWin.totalChannelCount);
                        }
                        return qsTr("LNG_00072").arg(recorder.ip).arg(recorder.port || 0).arg(camerasWin.totalChannelCount);
                    }
                    color: Theme.textMuted
                    font.pixelSize: 9
                }
            }

            Item { Layout.fillWidth: true }

            // Select / deselect all visible channels
            Button {
                id: selectAllBtn
                implicitWidth: 38
                implicitHeight: 38
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0

                background: Rectangle {
                    color: selectAllBtn.pressed ? Theme.bgPressed : (selectAllBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                    radius: 6
                    border.color: selectAllBtn.hovered ? Theme.accent : Theme.border
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 150 } }
                }

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        fillMode: Image.PreserveAspectFit
                        sourceSize: Qt.size(40, 40)
                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='3' width='14' height='14' rx='2'/><polyline points='6.5 10 9 12.5 14 7.5'/><path d='M7 21h12a2 2 0 0 0 2-2V7'/></svg>"
                    }
                }

                onClicked: camerasWin.toggleSelectAllVisible()

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: selectAllBtn.hovered
                ToolTip.text: qsTr("LNG_00767")
            }

            // Disable selected channels
            Button {
                id: disableSelectedBtn
                implicitWidth: 38
                implicitHeight: 38
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                enabled: camerasWin.selectedActiveCount > 0
                opacity: enabled ? 1.0 : 0.4

                background: Rectangle {
                    color: disableSelectedBtn.pressed ? Theme.primaryTint : (disableSelectedBtn.hovered ? Theme.warnTint : Theme.bgSurface)
                    radius: 6
                    border.color: disableSelectedBtn.hovered ? Theme.primary : Theme.border
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        fillMode: Image.PreserveAspectFit
                        sourceSize: Qt.size(40, 40)
                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconPrimary) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24'/><line x1='1' y1='1' x2='23' y2='23'/></svg>"
                    }
                }

                onClicked: camerasWin.setSelectedChannelsDisabled(true)

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: disableSelectedBtn.hovered
                ToolTip.text: qsTr("LNG_00763")
            }

            // Enable selected channels
            Button {
                id: enableSelectedBtn
                implicitWidth: 38
                implicitHeight: 38
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                enabled: camerasWin.selectedDisabledCount > 0
                opacity: enabled ? 1.0 : 0.4

                background: Rectangle {
                    color: enableSelectedBtn.pressed ? Theme.okTint : (enableSelectedBtn.hovered ? Theme.accentTint : Theme.bgSurface)
                    radius: 6
                    border.color: enableSelectedBtn.hovered ? Theme.accent : Theme.border
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        fillMode: Image.PreserveAspectFit
                        sourceSize: Qt.size(40, 40)
                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z'/><circle cx='12' cy='12' r='3'/></svg>"
                    }
                }

                onClicked: camerasWin.setSelectedChannelsDisabled(false)

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: enableSelectedBtn.hovered
                ToolTip.text: qsTr("LNG_00764")
            }

            // Bulk video fit selector for selected channels
            Button {
                id: bulkFillModeBtn
                implicitWidth: 38
                implicitHeight: 38
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                enabled: Object.keys(camerasWin.selectedChannels).length > 0
                opacity: enabled ? 1.0 : 0.4

                background: Rectangle {
                    color: bulkFillModePopup.opened
                           ? Theme.bgSelected
                           : (bulkFillModeBtn.pressed ? Theme.bgPressed : (bulkFillModeBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                    radius: 6
                    border.color: (bulkFillModePopup.opened || bulkFillModeBtn.hovered) ? Theme.accent : Theme.border
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        fillMode: Image.PreserveAspectFit
                        sourceSize: Qt.size(40, 40)
                        source: camerasWin.fillModeIconSource("fit", (bulkFillModePopup.opened || bulkFillModeBtn.hovered) ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconInfo))
                    }
                }

                onClicked: {
                    if (bulkFillModePopup.opened) {
                        bulkFillModePopup.close();
                    } else {
                        bulkFillModePopup.open();
                    }
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: bulkFillModeBtn.hovered && !bulkFillModePopup.opened
                ToolTip.text: qsTr("LNG_00805")

                Popup {
                    id: bulkFillModePopup
                    x: parent.width - width
                    y: parent.height + 4
                    padding: 6
                    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
                    onClosed: camerasKeyScope.forceActiveFocus()

                    background: Rectangle {
                        color: Theme.bgSurfaceAlt
                        border.color: Theme.border
                        border.width: 1
                        radius: 8
                    }

                    contentItem: ColumnLayout {
                        spacing: 4

                        Repeater {
                            model: [
                                { mode: "", label: QT_TR_NOOP("LNG_00806"), color: Theme.textMuted, svgColor: Theme.svg(Theme.iconMuted) },
                                { mode: "fill", label: QT_TR_NOOP("LNG_00786"), color: Theme.accent, svgColor: Theme.svg(Theme.iconAccent) },
                                { mode: "fit", label: QT_TR_NOOP("LNG_00787"), color: Theme.info, svgColor: Theme.svg(Theme.iconInfo) },
                                { mode: "stretch", label: QT_TR_NOOP("LNG_00788"), color: Theme.primary, svgColor: Theme.svg(Theme.iconPrimary) }
                            ]
                            delegate: Button {
                                id: bulkModeOptionBtn
                                Layout.fillWidth: true
                                implicitWidth: 190
                                implicitHeight: 30
                                leftPadding: 8
                                rightPadding: 10
                                topPadding: 0
                                bottomPadding: 0

                                background: Rectangle {
                                    radius: 5
                                    color: bulkModeOptionBtn.pressed ? Theme.bgPressed : (bulkModeOptionBtn.hovered ? Theme.bgHover : "transparent")
                                    border.color: bulkModeOptionBtn.hovered ? modelData.color : "transparent"
                                    border.width: 1
                                }

                                contentItem: RowLayout {
                                    spacing: 8

                                    Image {
                                        width: 15
                                        height: 15
                                        Layout.preferredWidth: 15
                                        Layout.preferredHeight: 15
                                        fillMode: Image.PreserveAspectFit
                                        sourceSize: Qt.size(30, 30)
                                        source: camerasWin.fillModeIconSource(modelData.mode, modelData.svgColor)
                                    }

                                    Text {
                                        text: qsTr(modelData.label)
                                        color: bulkModeOptionBtn.hovered ? Theme.textPrimary : Theme.textSecondary
                                        font.pixelSize: 11
                                        font.bold: bulkModeOptionBtn.hovered
                                        Layout.fillWidth: true
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                }

                                onClicked: {
                                    camerasWin.setSelectedChannelsFillMode(modelData.mode);
                                    bulkFillModePopup.close();
                                }
                            }
                        }
                    }
                }
            }

            // Toggle showing disabled channels in this list
            Button {
                id: toggleShowDisabledBtn
                implicitWidth: 38
                implicitHeight: 38
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                visible: camerasWin.activeChannelCount < camerasWin.totalChannelCount

                background: Rectangle {
                    color: camerasWin.showDisabledChannels
                           ? (toggleShowDisabledBtn.hovered ? Theme.bgHover : Theme.bgSelected)
                           : (toggleShowDisabledBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                    radius: 6
                    border.color: camerasWin.showDisabledChannels ? Theme.accent : (toggleShowDisabledBtn.hovered ? Theme.textMuted : Theme.border)
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 150 } }
                }

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: 20
                        height: 20
                        fillMode: Image.PreserveAspectFit
                        sourceSize: Qt.size(40, 40)
                        source: camerasWin.showDisabledChannels
                                ? "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z'/><circle cx='12' cy='12' r='3'/></svg>"
                                : "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconMuted) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24'/><line x1='1' y1='1' x2='23' y2='23'/></svg>"
                    }
                }

                onClicked: camerasWin.showDisabledChannels = !camerasWin.showDisabledChannels

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: toggleShowDisabledBtn.hovered
                ToolTip.text: qsTr("LNG_00765")
            }

            // Add all channels to active layout
            Button {
                id: addAllChannelsBtn
                implicitWidth: 38
                implicitHeight: 38
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                enabled: camerasWin.activeChannelCount > 0
                opacity: enabled ? 1.0 : 0.4

                background: Rectangle {
                    color: addAllChannelsBtn.pressed ? Theme.accentMuted : (addAllChannelsBtn.hovered ? Theme.accentHover : Theme.accent)
                    radius: 6
                    border.color: addAllChannelsBtn.hovered ? Theme.accentHover : Theme.accentMuted
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 150 } }
                }

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: 22
                        height: 22
                        fillMode: Image.PreserveAspectFit
                        sourceSize: Qt.size(44, 44)
                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.bgWindow) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='3' width='7' height='7'/><rect x='14' y='3' width='7' height='7'/><rect x='3' y='14' width='7' height='7'/><path d='M14 17.5h7M17.5 14v7'/></svg>"
                    }
                }

                onClicked: camerasWin.addAllChannelsToActiveLayout()

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: addAllChannelsBtn.hovered
                ToolTip.text: qsTr("LNG_00644")
            }

            // Add selected channels to active layout
            Button {
                id: addSelectedChannelsBtn
                implicitWidth: 38
                implicitHeight: 38
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0
                enabled: camerasWin.selectedActiveCount > 0
                opacity: enabled ? 1.0 : 0.4

                background: Rectangle {
                    color: addSelectedChannelsBtn.pressed ? Theme.accentMuted : (addSelectedChannelsBtn.hovered ? Theme.accentHover : Theme.accent)
                    radius: 6
                    border.color: addSelectedChannelsBtn.hovered ? Theme.accentHover : Theme.accentMuted
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 150 } }
                    Behavior on opacity { NumberAnimation { duration: 150 } }
                }

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: 22
                        height: 22
                        fillMode: Image.PreserveAspectFit
                        sourceSize: Qt.size(44, 44)
                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.bgWindow) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M11 6h10M11 12h10M11 18h5'/><polyline points='3 5 5 7 8 4'/><polyline points='3 11 5 13 8 10'/><path d='M19 16v6M16 19h6'/></svg>"
                    }
                }

                onClicked: camerasWin.addSelectedChannelsToActiveLayout()

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: addSelectedChannelsBtn.hovered
                ToolTip.text: qsTr("LNG_00645")
            }

            // Generate thumbnails button
            Button {
                id: generateThumbnailsBtn
                implicitWidth: 38
                implicitHeight: 38
                padding: 0
                horizontalPadding: 0
                verticalPadding: 0

                background: Rectangle {
                    color: generateThumbnailsBtn.pressed ? Theme.accentMuted : (generateThumbnailsBtn.hovered ? Theme.accentHover : Theme.accent)
                    radius: 6
                    border.color: generateThumbnailsBtn.hovered ? Theme.accentHover : Theme.accentMuted
                    border.width: 1

                    Behavior on color { ColorAnimation { duration: 150 } }
                }

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: 24
                        height: 24
                        fillMode: Image.PreserveAspectFit
                        sourceSize: Qt.size(48, 48)
                        source: {
                            var strokeColor = Theme.svg(Theme.bgWindow); // Dark color for high contrast on bright celadon background
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + strokeColor + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z'></path><circle cx='12' cy='13' r='4'></circle><path d='M21 2a3 3 0 1 0 2.6 1.8M23 1v3h-3'></path></svg>";
                        }
                    }
                }

                onClicked: camerasWin.generateThumbnails()

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: generateThumbnailsBtn.hovered
                ToolTip.text: qsTr("LNG_00071")
            }
        }

        // Divider
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.border
        }

        // Scrollable Tile Container
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            Flickable {
                contentWidth: parent.width
                contentHeight: flowGrid.implicitHeight
                boundsBehavior: Flickable.StopAtBounds

                GridLayout {
                    id: flowGrid
                    width: parent.width
                    columns: Math.max(2, Math.floor((width + 6) / 210))
                    rowSpacing: 6
                    columnSpacing: 6

                    Repeater {
                        id: cameraRepeater
                        model: recorder.cameras || []
                        delegate: Item {
                            id: tileWrapper
                            Layout.fillWidth: true
                            height: visible ? 154 : 0
                            visible: camerasWin.showDisabledChannels || !isDisabled

                            property string cameraUrl: "hikvision://" + recorder.ip + "/" + modelData.channelId
                            // Read name directly from global JSON so it stays in sync even when the
                            // Repeater reuses this delegate instead of recreating it.
                            property string cameraName: {
                                // Establish a reactive binding on the global settings string.
                                // Whenever hikvisionRecordersJson changes this expression re-evaluates.
                                var _dep = rootWindow.hikvisionRecordersJson;
                                try {
                                    var _data = JSON.parse(rootWindow.hikvisionRecordersJson || "[]");
                                    for (var _i = 0; _i < _data.length; _i++) {
                                        if (_data[_i].ip === recorder.ip) {
                                            var _cams = _data[_i].cameras || [];
                                            for (var _j = 0; _j < _cams.length; _j++) {
                                                if (String(_cams[_j].channelId) === String(modelData.channelId)) {
                                                    return _cams[_j].customName || _cams[_j].name || "";
                                                }
                                            }
                                        }
                                    }
                                } catch(_e) {}
                                return modelData.customName || modelData.name || "";
                            }
                            property string cameraCustomName: {
                                var _dep = rootWindow.hikvisionRecordersJson;
                                try {
                                    var _data = JSON.parse(rootWindow.hikvisionRecordersJson || "[]");
                                    for (var _i = 0; _i < _data.length; _i++) {
                                        if (_data[_i].ip === recorder.ip) {
                                            var _cams = _data[_i].cameras || [];
                                            for (var _j = 0; _j < _cams.length; _j++) {
                                                if (String(_cams[_j].channelId) === String(modelData.channelId)) {
                                                    return _cams[_j].customName || "";
                                                }
                                            }
                                        }
                                    }
                                } catch(_e) {}
                                return modelData.customName || "";
                            }
                            property string channelId: String(modelData.channelId)
                            property string thumbnailCacheKey: camerasWin.cacheKeyFor(recorder, modelData)

                            // React to refresh counter changes
                            property int refreshCount: camerasWin.refreshCounters[thumbnailCacheKey] || 0
                            property bool isSelected: camerasWin.isChannelSelected(modelData.channelId)
                            readonly property bool isDisabled: camerasWin.isChannelDisabled(modelData.channelId)
                            readonly property bool isPtzDisabled: camerasWin.isChannelPtzDisabled(modelData.channelId)
                            readonly property string cameraFillMode: camerasWin.getChannelFillMode(modelData.channelId)

                            Rectangle {
                                id: tile
                                anchors.fill: parent
                                readonly property bool isTileHovered: tileMouseArea.containsMouse || selectCheckMouse.containsMouse || addBtn.hovered || editNameBtn.hovered || refreshBtn.hovered || cycleFillModeBtn.hovered || togglePtzBtn.hovered || toggleDisabledBtn.hovered
                                color: tileWrapper.isSelected
                                       ? Theme.rgba(Theme.accent, 0.13)
                                       : (tileWrapper.isDisabled
                                          ? Theme.bgSurfaceAlt
                                          : (tile.isTileHovered ? Theme.rgba(Theme.accent, 0.10) : Theme.bgSurface))
                                radius: 8
                                border.color: tileWrapper.isSelected
                                              ? Theme.accent
                                              : (tileWrapper.isDisabled
                                                 ? Theme.borderSubtle
                                                 : (tile.isTileHovered ? Theme.accent : Theme.border))
                                border.width: tileWrapper.isSelected ? 2 : 1
                                clip: true

                                Behavior on color { ColorAnimation { duration: 120 } }
                                Behavior on border.color { ColorAnimation { duration: 120 } }

                                ColumnLayout {
                                    anchors.fill: parent
                                    spacing: 0
                                    opacity: tileWrapper.isDisabled ? 0.35 : 1.0

                                    // Thumbnail area
                                    Item {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 104

                                        // Thumbnail image from disk
                                        Image {
                                            id: thumbnailImage
                                            anchors.fill: parent
                                            fillMode: Image.PreserveAspectCrop
                                            // The refreshCount in the URL forces QML to reload when thumbnail updates
                                            source: "image://thumbnail/" + tileWrapper.thumbnailCacheKey + "?v=" + tileWrapper.refreshCount
                                            cache: false
                                            asynchronous: true
                                            smooth: true
                                        }



                                        // Placeholder for missing/loading thumbnails
                                        Rectangle {
                                            anchors.fill: parent
                                            visible: thumbnailImage.status === Image.Error || thumbnailImage.status === Image.Null
                                            color: Theme.bgSurfaceAlt

                                            Rectangle {
                                                anchors.centerIn: parent
                                                width: 20
                                                height: 14
                                                color: Theme.border
                                                radius: 2
                                                
                                                Rectangle {
                                                    anchors.centerIn: parent
                                                    width: 8
                                                    height: 8
                                                    radius: 4
                                                    color: Theme.bgWindow
                                                }
                                            }
                                        }

                                        // Gradient overlay at the bottom of thumbnail for smooth transition
                                        Rectangle {
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.bottom: parent.bottom
                                            height: 20
                                            gradient: Gradient {
                                                GradientStop { position: 0.0; color: "transparent" }
                                                GradientStop { position: 1.0; color: Theme.bgSurface }
                                            }
                                        }

                                        // "No signal" text overlay if desired, but camera icon is enough for ungenerated.
                                        // Let's remove the old BusyIndicator and Error overlay completely
                                        // since manual generation might not have a "failed" state easily distinct from "not generated yet".
                                    }

                                    // Camera info bar at the bottom
                                    RowLayout {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 50
                                        Layout.leftMargin: 8
                                        Layout.rightMargin: 8
                                        Layout.bottomMargin: 4
                                        spacing: 8

                                        // Channel Badge
                                        Rectangle {
                                            width: 24
                                            height: 24
                                            color: Theme.border
                                            radius: 4
                                            Layout.alignment: Qt.AlignVCenter

                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData.channelId
                                                color: Theme.accent
                                                font.bold: true
                                                font.pixelSize: 10
                                            }
                                        }

                                        // Camera Details
                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 1
                                            Layout.alignment: Qt.AlignVCenter

                                            Text {
                                                text: (recorder.name ? recorder.name : recorder.ip) + " Ch. " + modelData.channelId
                                                color: Theme.textMuted
                                                font.pixelSize: 8
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }

                                            Text {
                                                text: tileWrapper.cameraName || qsTr("LNG_00070").arg(modelData.channelId)
                                                color: Theme.textPrimary
                                                font.bold: true
                                                font.pixelSize: 10
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }
                                        }
                                    }
                                }



                                MouseArea {
                                    id: tileMouseArea
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton
                                    preventStealing: true
                                    cursorShape: tileWrapper.isDisabled ? Qt.ArrowCursor : (pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor)

                                    property real pressX: 0
                                    property real pressY: 0
                                    property bool dragStarted: false

                                    onPressed: {
                                        pressX = mouse.x;
                                        pressY = mouse.y;
                                        dragStarted = false;
                                    }

                                    onPositionChanged: {
                                        if (!tileWrapper.isDisabled && pressed && !dragStarted && (mouse.buttons & Qt.LeftButton)) {
                                            var dx = mouse.x - pressX;
                                            var dy = mouse.y - pressY;
                                            if (dx * dx + dy * dy >= 10 * 10) {
                                                dragStarted = true;
                                                var label = (tileWrapper.cameraName && tileWrapper.cameraName !== "")
                                                            ? tileWrapper.cameraName
                                                            : ("CH " + tileWrapper.channelId);
                                                Context.startCameraDrag(tile, tileWrapper.cameraUrl, label);
                                                dragStarted = false;
                                            }
                                        }
                                    }

                                    onReleased: dragStarted = false
                                    onCanceled: dragStarted = false
                                }
                                Rectangle {
                                    visible: tileWrapper.isDisabled
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    anchors.top: parent.top
                                    anchors.topMargin: 44
                                    z: 9
                                    radius: 4
                                    color: "#d9141c24"
                                    border.color: Theme.borderStrong
                                    border.width: 1
                                    width: disabledBadgeText.implicitWidth + 14
                                    height: disabledBadgeText.implicitHeight + 6

                                    Text {
                                        id: disabledBadgeText
                                        anchors.centerIn: parent
                                        text: qsTr("LNG_00762")
                                        color: "#9aaab8"
                                        font.bold: true
                                        font.pixelSize: 9
                                    }
                                }
                                // Checkbox for selecting camera
                                Rectangle {
                                    id: selectCheck
                                    anchors.top: parent.top
                                    anchors.left: parent.left
                                    anchors.margins: 5
                                    width: 20
                                    height: 20
                                    radius: 4
                                    z: 12
                                    color: tileWrapper.isSelected ? Theme.accent : (selectCheckMouse.containsMouse ? Theme.bgHover : Theme.rgba(Theme.bgSurface, 0.84))
                                    border.color: tileWrapper.isSelected ? Theme.accent : (selectCheckMouse.containsMouse ? Theme.accent : Theme.borderStrong)
                                    border.width: 1.5

                                    Image {
                                        anchors.centerIn: parent
                                        width: 12
                                        height: 12
                                        fillMode: Image.PreserveAspectFit
                                        sourceSize: Qt.size(24, 24)
                                        visible: tileWrapper.isSelected
                                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.bgWindow) + "' stroke-width='3.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='20 6 9 17 4 12'/></svg>"
                                    }

                                    MouseArea {
                                        id: selectCheckMouse
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        onClicked: camerasWin.toggleChannelSelection(modelData.channelId)
                                    }

                                    ToolTip.delay: Compact.toolTipDelay
                                    ToolTip.timeout: Compact.toolTipTimeout
                                    ToolTip.visible: selectCheckMouse.containsMouse
                                    ToolTip.text: qsTr("LNG_00647")
                                }

                                // Non-intrusive badge indicating PTZ is disabled on this channel/recorder
                                Rectangle {
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.margins: 6
                                    width: 20
                                    height: 20
                                    radius: 5
                                    z: 9
                                    visible: !tileActionRow.visible && !tileWrapper.isDisabled && (tileWrapper.isPtzDisabled || camerasWin.recorderPtzDisabled)
                                    color: "#cc2a1518"
                                    border.color: "#ccff4d4d"
                                    border.width: 1

                                    Image {
                                        anchors.centerIn: parent
                                        width: 12
                                        height: 12
                                        fillMode: Image.PreserveAspectFit
                                        sourceSize: Qt.size(24, 24)
                                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconMuted) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>" +
                                                "<polyline points='5 9 2 12 5 15'></polyline><polyline points='9 5 12 2 15 5'></polyline>" +
                                                "<polyline points='15 19 12 22 9 19'></polyline><polyline points='19 9 22 12 19 15'></polyline>" +
                                                "<line x1='2' y1='12' x2='22' y2='12'></line><line x1='12' y1='2' x2='12' y2='22'></line>" +
                                                "<line x1='3' y1='3' x2='21' y2='21' stroke='" + Theme.svg(Theme.iconDanger) + "' stroke-width='2.5'></line></svg>"
                                    }
                                }

                                // Action buttons overlay
                                Row {
                                    id: tileActionRow
                                    anchors.top: parent.top
                                    anchors.right: parent.right
                                    anchors.margins: 4
                                    spacing: 2
                                    visible: tile.isTileHovered || tileWrapper.isDisabled
                                    z: 10

                                    // Add to viewport button
                                    Button {
                                        id: addBtn
                                        width: 24
                                        height: 24
                                        padding: 0
                                        horizontalPadding: 0
                                        verticalPadding: 0
                                        visible: !tileWrapper.isDisabled

                                        contentItem: Item {
                                            Image {
                                                anchors.centerIn: parent
                                                width: 14
                                                height: 14
                                                fillMode: Image.PreserveAspectFit
                                                sourceSize: Qt.size(28, 28)
                                                source: {
                                                    var colorStr = addBtn.hovered ? Theme.svg(Theme.iconFullscreenActive) : Theme.svg(Theme.iconMuted);
                                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><line x1='12' y1='5' x2='12' y2='19'></line><line x1='5' y1='12' x2='19' y2='12'></line></svg>";
                                                }
                                            }
                                        }

                                        background: Rectangle {
                                            color: addBtn.pressed ? Theme.bgPressed : (addBtn.hovered ? Theme.bgHover : Theme.rgba(Theme.bgSurface, 0.84))
                                            radius: 6
                                            border.color: addBtn.hovered ? Theme.okBright : Theme.border
                                            border.width: 1
                                        }

                                        onClicked: {
                                            var currentLayoutItem = Utils.currentLayout();
                                            var activeLayoutModel = Utils.currentModel();
                                            var focusIdx = currentLayoutItem ? currentLayoutItem.focusIndex : 0;
                                            if (focusIdx < 0) focusIdx = 0;

                                            var vp = activeLayoutModel.get(focusIdx);
                                            if (vp) {
                                                vp.url = tileWrapper.cameraUrl;
                                                vp.secondaryUrl = tileWrapper.cameraUrl;
                                                vp.streamMode = 0;
                                                Utils.log_info(qsTr("LNG_00069").arg(recorder.name || recorder.ip).arg(modelData.channelId).arg(focusIdx + 1));
                                            }
                                        }

                                        ToolTip.delay: Compact.toolTipDelay
                                        ToolTip.timeout: Compact.toolTipTimeout
                                        ToolTip.visible: addBtn.hovered
                                        ToolTip.text: qsTr("LNG_00068")
                                    }

                                    // Edit camera name button
                                    Button {
                                        id: editNameBtn
                                        width: 24
                                        height: 24
                                        padding: 0
                                        horizontalPadding: 0
                                        verticalPadding: 0

                                        contentItem: Item {
                                            Image {
                                                anchors.centerIn: parent
                                                width: 14
                                                height: 14
                                                fillMode: Image.PreserveAspectFit
                                                sourceSize: Qt.size(28, 28)
                                                source: {
                                                    var colorStr = editNameBtn.hovered ? Theme.svg(Theme.iconPrimary) : Theme.svg(Theme.iconMuted);
                                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polygon points='16 3 21 8 8 21 3 21 3 16 16 3'></polygon></svg>";
                                                }
                                            }
                                        }

                                        background: Rectangle {
                                            color: editNameBtn.pressed ? Theme.bgPressed : (editNameBtn.hovered ? Theme.bgHover : Theme.rgba(Theme.bgSurface, 0.84))
                                            radius: 6
                                            border.color: editNameBtn.hovered ? Theme.primary : Theme.border
                                            border.width: 1
                                        }

                                        onClicked: {
                                            camerasWin.openEditName(modelData.channelId, modelData.name, tileWrapper.cameraCustomName);
                                        }

                                        ToolTip.delay: Compact.toolTipDelay
                                        ToolTip.timeout: Compact.toolTipTimeout
                                        ToolTip.visible: editNameBtn.hovered
                                        ToolTip.text: qsTr("LNG_00067")
                                    }

                                    // Refresh thumbnail button
                                    Button {
                                        id: refreshBtn
                                        width: 24
                                        height: 24
                                        padding: 0
                                        horizontalPadding: 0
                                        verticalPadding: 0
                                        visible: !tileWrapper.isDisabled

                                        contentItem: Item {
                                            Image {
                                                anchors.centerIn: parent
                                                width: 14
                                                height: 14
                                                fillMode: Image.PreserveAspectFit
                                                sourceSize: Qt.size(28, 28)
                                                source: {
                                                    var colorStr = refreshBtn.hovered ? Theme.svg(Theme.iconMinimize) : Theme.svg(Theme.iconMuted);
                                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><polyline points='23 4 23 10 17 10'></polyline><polyline points='1 20 1 14 7 14'></polyline><path d='M3.51 9a9 9 0 0 1 14.85-3.36L23 10M1 14l4.64 4.36A9 9 0 0 0 20.49 15'></path></svg>";
                                                }
                                            }
                                        }

                                        background: Rectangle {
                                            color: refreshBtn.pressed ? Theme.bgPressed : (refreshBtn.hovered ? Theme.bgHover : Theme.rgba(Theme.bgSurface, 0.84))
                                            radius: 6
                                            border.color: refreshBtn.hovered ? Theme.infoBright : Theme.border
                                            border.width: 1
                                        }

                                        onClicked: {
                                            ThumbnailProvider.generateSingleThumbnail(
                                                {
                                                    "ip": recorder.ip,
                                                    "port": recorder.sdkPort || recorder.port || 8000,
                                                    "sdkPort": recorder.sdkPort || recorder.port || 8000,
                                                    "httpPort": recorder.httpPort || (recorder.port == 8000 ? 80 : recorder.port) || 80,
                                                    "rtspPort": recorder.rtspPort || 554,
                                                    "username": recorder.username,
                                                    "password": recorder.password,
                                                    "streamKey": (typeof rootWindow !== "undefined" && rootWindow && rootWindow.getRecorderStreamKey)
                                                        ? rootWindow.getRecorderStreamKey(recorder.ip) : (recorder.streamKey || "")
                                                },
                                                modelData.channelId
                                            );
                                        }

                                        ToolTip.delay: Compact.toolTipDelay
                                        ToolTip.timeout: Compact.toolTipTimeout
                                        ToolTip.visible: refreshBtn.hovered
                                        ToolTip.text: qsTr("LNG_00066")
                                    }

                                    // Cycle per-camera video fit mode: Global -> Fill -> Fit -> Stretch -> Global
                                    Button {
                                        id: cycleFillModeBtn
                                        width: 24
                                        height: 24
                                        padding: 0
                                        horizontalPadding: 0
                                        verticalPadding: 0
                                        focusPolicy: Qt.NoFocus
                                        visible: !tileWrapper.isDisabled
                                        readonly property string mode: tileWrapper.cameraFillMode

                                        contentItem: Item {
                                            Image {
                                                anchors.centerIn: parent
                                                width: 14
                                                height: 14
                                                fillMode: Image.PreserveAspectFit
                                                sourceSize: Qt.size(28, 28)
                                                source: {
                                                    var m = cycleFillModeBtn.mode;
                                                    var c = m === "fill" ? Theme.svg(Theme.iconAccent)
                                                          : (m === "fit" ? Theme.svg(Theme.iconInfo)
                                                          : (m === "stretch" ? Theme.svg(Theme.iconPrimary)
                                                          : (cycleFillModeBtn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted))));
                                                    return camerasWin.fillModeIconSource(m, c);
                                                }
                                            }
                                        }

                                        background: Rectangle {
                                            readonly property string m: cycleFillModeBtn.mode
                                            color: cycleFillModeBtn.pressed
                                                   ? Theme.bgPressed
                                                   : (m === "fill" ? (cycleFillModeBtn.hovered ? Theme.accentTint : Theme.rgba(Theme.bgSelected, 0.90))
                                                   : (m === "fit" ? (cycleFillModeBtn.hovered ? Theme.infoTint : Theme.rgba(Theme.infoTint, 0.90))
                                                   : (m === "stretch" ? (cycleFillModeBtn.hovered ? Theme.primaryTint : Theme.rgba(Theme.primaryTint, 0.90))
                                                   : (cycleFillModeBtn.hovered ? Theme.bgHover : Theme.rgba(Theme.bgSurface, 0.84)))))
                                            radius: 6
                                            border.color: m === "fill" ? Theme.accent
                                                        : (m === "fit" ? Theme.info
                                                        : (m === "stretch" ? Theme.primary
                                                        : (cycleFillModeBtn.hovered ? Theme.accent : Theme.border)))
                                            border.width: 1
                                        }

                                        onClicked: camerasWin.setChannelsFillMode([modelData.channelId], camerasWin.nextFillMode(tileWrapper.cameraFillMode))

                                        ToolTip.delay: Compact.toolTipDelay
                                        ToolTip.timeout: Compact.toolTipTimeout
                                        ToolTip.visible: cycleFillModeBtn.hovered
                                        ToolTip.text: {
                                            var m = cycleFillModeBtn.mode;
                                            if (m === "fill") return qsTr("LNG_00802");
                                            if (m === "fit") return qsTr("LNG_00803");
                                            if (m === "stretch") return qsTr("LNG_00804");
                                            return qsTr("LNG_00801");
                                        }
                                    }

                                    // Enable / disable PTZ for this channel button
                                    Button {
                                        id: togglePtzBtn
                                        width: 24
                                        height: 24
                                        padding: 0
                                        horizontalPadding: 0
                                        verticalPadding: 0
                                        focusPolicy: Qt.NoFocus
                                        visible: !tileWrapper.isDisabled
                                        enabled: !camerasWin.recorderPtzDisabled
                                        opacity: enabled ? 1.0 : 0.55
                                        readonly property bool ptzOff: tileWrapper.isPtzDisabled || camerasWin.recorderPtzDisabled

                                        contentItem: Item {
                                            Image {
                                                anchors.centerIn: parent
                                                width: 14
                                                height: 14
                                                fillMode: Image.PreserveAspectFit
                                                sourceSize: Qt.size(28, 28)
                                                source: {
                                                    var colorStr = togglePtzBtn.ptzOff
                                                        ? Theme.svg(Theme.iconMuted)
                                                        : (togglePtzBtn.hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted));
                                                    var slash = togglePtzBtn.ptzOff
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

                                        background: Rectangle {
                                            color: togglePtzBtn.pressed
                                                   ? Theme.bgPressed
                                                   : (togglePtzBtn.ptzOff
                                                      ? (togglePtzBtn.hovered ? Theme.dangerTint : Theme.rgba(Theme.dangerTint, 0.90))
                                                      : (togglePtzBtn.hovered ? Theme.bgHover : Theme.rgba(Theme.bgSurface, 0.84)))
                                            radius: 6
                                            border.color: togglePtzBtn.ptzOff
                                                          ? Theme.dangerHover
                                                          : (togglePtzBtn.hovered ? Theme.accent : Theme.border)
                                            border.width: 1
                                        }

                                        onClicked: camerasWin.setChannelPtzDisabled(modelData.channelId, !tileWrapper.isPtzDisabled)

                                        ToolTip.delay: Compact.toolTipDelay
                                        ToolTip.timeout: Compact.toolTipTimeout
                                        ToolTip.visible: togglePtzBtn.hovered
                                        ToolTip.text: camerasWin.recorderPtzDisabled
                                                      ? qsTr("LNG_00774")
                                                      : (tileWrapper.isPtzDisabled ? qsTr("LNG_00776") : qsTr("LNG_00775"))
                                    }

                                    // Enable / disable channel button
                                    Button {
                                        id: toggleDisabledBtn
                                        width: 24
                                        height: 24
                                        padding: 0
                                        horizontalPadding: 0
                                        verticalPadding: 0

                                        contentItem: Item {
                                            Image {
                                                anchors.centerIn: parent
                                                width: 14
                                                height: 14
                                                fillMode: Image.PreserveAspectFit
                                                sourceSize: Qt.size(28, 28)
                                                source: {
                                                    if (tileWrapper.isDisabled) {
                                                        var enableCol = toggleDisabledBtn.hovered ? Theme.svg(Theme.accentHover) : Theme.svg(Theme.iconAccent);
                                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + enableCol + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M1 12s4-8 11-8 11 8 11 8-4 8-11 8-11-8-11-8z'/><circle cx='12' cy='12' r='3'/></svg>";
                                                    }
                                                    var disableCol = toggleDisabledBtn.hovered ? Theme.svg(Theme.iconPrimary) : Theme.svg(Theme.iconMuted);
                                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + disableCol + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19m-6.72-1.07a3 3 0 1 1-4.24-4.24'/><line x1='1' y1='1' x2='23' y2='23'/></svg>";
                                                }
                                            }
                                        }

                                        background: Rectangle {
                                            color: toggleDisabledBtn.pressed
                                                   ? Theme.bgPressed
                                                   : (tileWrapper.isDisabled
                                                      ? (toggleDisabledBtn.hovered ? Theme.okTint : Theme.rgba(Theme.okTint, 0.90))
                                                      : (toggleDisabledBtn.hovered ? Theme.bgHover : Theme.rgba(Theme.bgSurface, 0.84)))
                                            radius: 6
                                            border.color: tileWrapper.isDisabled
                                                          ? Theme.accent
                                                          : (toggleDisabledBtn.hovered ? Theme.primary : Theme.border)
                                            border.width: 1
                                        }

                                        onClicked: camerasWin.setChannelsDisabled([modelData.channelId], !tileWrapper.isDisabled)

                                        ToolTip.delay: Compact.toolTipDelay
                                        ToolTip.timeout: Compact.toolTipTimeout
                                        ToolTip.visible: toggleDisabledBtn.hovered
                                        ToolTip.text: tileWrapper.isDisabled ? qsTr("LNG_00761") : qsTr("LNG_00760")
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

    function setChannelsDisabled(channelIdsList, disabled) {
        if (!channelIdsList || channelIdsList.length === 0) return;
        try {
            var jsonStr = rootWindow.hikvisionRecordersJson;
            if (!jsonStr) return;
            var targetSet = {};
            for (var t = 0; t < channelIdsList.length; ++t) {
                targetSet[String(channelIdsList[t])] = true;
            }
            var recordersList = JSON.parse(jsonStr);
            var changed = false;
            for (var i = 0; i < recordersList.length; ++i) {
                var rec = recordersList[i];
                if (rec.ip === recorder.ip && (!recorder.port || String(rec.port) === String(recorder.port))) {
                    if (rec.cameras) {
                        for (var j = 0; j < rec.cameras.length; ++j) {
                            var cam = rec.cameras[j];
                            if (cam && targetSet[String(cam.channelId)]) {
                                if (disabled) {
                                    if (cam.disabled !== true) {
                                        cam.disabled = true;
                                        changed = true;
                                    }
                                } else {
                                    if (cam.disabled !== undefined) {
                                        delete cam.disabled;
                                        changed = true;
                                    }
                                }
                            }
                        }
                    }
                    break;
                }
            }
            if (changed) {
                rootWindow.hikvisionRecordersJson = JSON.stringify(recordersList);
            }
        } catch (e) {
            console.log("[setChannelsDisabled] Exception:", e);
        }
    }

    function setChannelsFillMode(channelIdsList, mode) {
        if (!channelIdsList || channelIdsList.length === 0) return;
        var validMode = (mode === "fill" || mode === "fit" || mode === "stretch") ? mode : "";
        try {
            var jsonStr = rootWindow.hikvisionRecordersJson;
            if (!jsonStr) return;
            var targetSet = {};
            for (var t = 0; t < channelIdsList.length; ++t) {
                targetSet[String(channelIdsList[t])] = true;
            }
            var recordersList = JSON.parse(jsonStr);
            var changed = false;
            for (var i = 0; i < recordersList.length; ++i) {
                var rec = recordersList[i];
                if (rec.ip === recorder.ip && (!recorder.port || String(rec.port) === String(recorder.port))) {
                    if (rec.cameras) {
                        for (var j = 0; j < rec.cameras.length; ++j) {
                            var cam = rec.cameras[j];
                            if (cam && targetSet[String(cam.channelId)]) {
                                if (validMode === "") {
                                    if (cam.videoFillMode !== undefined) {
                                        delete cam.videoFillMode;
                                        changed = true;
                                    }
                                } else if (cam.videoFillMode !== validMode) {
                                    cam.videoFillMode = validMode;
                                    changed = true;
                                }
                            }
                        }
                    }
                    break;
                }
            }
            if (changed) {
                rootWindow.hikvisionRecordersJson = JSON.stringify(recordersList);
                if (rootWindow && rootWindow.flushSettingsToDisk) {
                    rootWindow.flushSettingsToDisk();
                }
            }
        } catch (e) {
            console.log("[setChannelsFillMode] Exception:", e);
        }
    }

    function setChannelPtzDisabled(channelId, disabled) {
        try {
            var jsonStr = rootWindow.hikvisionRecordersJson;
            if (!jsonStr) return;
            var recordersList = JSON.parse(jsonStr);
            var changed = false;
            for (var i = 0; i < recordersList.length; ++i) {
                var rec = recordersList[i];
                if (rec.ip === recorder.ip && (!recorder.port || String(rec.port) === String(recorder.port))) {
                    if (rec.cameras) {
                        for (var j = 0; j < rec.cameras.length; ++j) {
                            var cam = rec.cameras[j];
                            if (cam && String(cam.channelId) === String(channelId)) {
                                if (disabled) {
                                    if (cam.disablePtz !== true) {
                                        cam.disablePtz = true;
                                        changed = true;
                                    }
                                } else {
                                    if (cam.disablePtz !== undefined) {
                                        delete cam.disablePtz;
                                        changed = true;
                                    }
                                }
                                break;
                            }
                        }
                    }
                    break;
                }
            }
            if (changed) {
                rootWindow.hikvisionRecordersJson = JSON.stringify(recordersList);
                if (rootWindow && rootWindow.flushSettingsToDisk) {
                    rootWindow.flushSettingsToDisk();
                }
            }
        } catch (e) {
            console.log("[setChannelPtzDisabled] Exception:", e);
        }
    }

    function saveCustomName(channelId, newCustomName) {
        try {
            var jsonStr = rootWindow.hikvisionRecordersJson;
            if (!jsonStr) return;
            var recordersList = JSON.parse(jsonStr);
            var updatedRecorder = null;
            for (var i = 0; i < recordersList.length; ++i) {
                var rec = recordersList[i];
                if (rec.ip === recorder.ip && String(rec.port) === String(recorder.port)) {
                    if (rec.cameras) {
                        for (var j = 0; j < rec.cameras.length; ++j) {
                            if (rec.cameras[j].channelId === channelId) {
                                if (newCustomName === null || newCustomName === undefined) {
                                    delete rec.cameras[j].customName;
                                } else {
                                    rec.cameras[j].customName = newCustomName;
                                }
                                break;
                            }
                        }
                    }
                    updatedRecorder = rec;
                    break;
                }
            }
            if (updatedRecorder) {
                // Updating the JSON is enough — each tile's cameraName property has a
                // reactive binding on rootWindow.hikvisionRecordersJson and will re-read
                // the new name automatically without any Repeater model rebuild.
                //
                // Do NOT assign recorder = updatedRecorder here.  Doing so swaps the
                // model array reference and forces the Repeater to destroy every delegate
                // and recreate them from scratch.  Freshly-created delegates start with
                // containsMouse = false, so hover never fires, icons stay hidden, and the
                // tiles appear completely frozen until the mouse leaves and re-enters.
                rootWindow.hikvisionRecordersJson = JSON.stringify(recordersList);
            }
        } catch (e) {
            console.log("[saveCustomName] Exception:", e);
        }
    }

    function openEditName(channelId, origName, custName) {
        editNameDialog.targetChannelId = channelId;
        editNameDialog.originalName = origName || "";
        editNameDialog.currentCustomName = custName || "";
        customNameField.text = custName || origName || "";
        editNameDialog.open();
    }

    Dialog {
        id: editNameDialog
        modal: true
        title: qsTr("LNG_00065")
        anchors.centerIn: parent
        width: 380

        // Restore mouse and keyboard focus to this window after the modal overlay is removed.
        onClosed: {
            camerasWin.requestActivate();
            camerasKeyScope.forceActiveFocus();
        }

        property int targetChannelId: -1
        property string originalName: ""
        property string currentCustomName: ""

        background: Rectangle {
            color: Theme.bgSurface
            border.color: Theme.border
            border.width: 1
            radius: 8
        }

        header: Rectangle {
            color: Theme.bgWindow
            height: 42
            implicitHeight: 42
            radius: 8

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 4
                color: Theme.bgWindow
            }

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: Theme.border
            }

            Text {
                anchors.fill: parent
                anchors.leftMargin: 16
                text: editNameDialog.title
                color: Theme.accent
                font.bold: true
                font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
            }
        }

        contentItem: ColumnLayout {
            spacing: 12

            Text {
                text: qsTr("LNG_00064").arg(editNameDialog.targetChannelId)
                color: Theme.textMuted
                font.pixelSize: 11
            }

            Text {
                text: qsTr("LNG_00063").arg(editNameDialog.originalName ? editNameDialog.originalName : qsTr("LNG_00062"))
                color: Theme.textMuted
                font.pixelSize: 11
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            TextField {
                id: customNameField
                placeholderText: qsTr("LNG_00061")
                selectByMouse: true
                Layout.fillWidth: true
                color: Theme.textPrimary
                background: Rectangle {
                    color: Theme.bgWindow
                    radius: 4
                    border.color: customNameField.activeFocus ? Theme.accent : Theme.border
                }
            }
        }

        footer: Rectangle {
            implicitHeight: 48
            color: Theme.bgWindow
            border.color: Theme.border
            border.width: 1
            radius: 8

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 1
                height: 4
                color: Theme.bgWindow
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 8

                Button {
                    id: resetBtn
                    text: qsTr("LNG_00060")
                    Layout.preferredWidth: 80
                    Layout.preferredHeight: 30

                    contentItem: Text {
                        text: resetBtn.text
                        font.bold: true
                        color: resetBtn.pressed ? Theme.textMuted : Theme.textPrimary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: resetBtn.pressed ? Theme.border : (resetBtn.hovered ? Theme.bgHover : Theme.bgHoverSubtle)
                        radius: 6
                        border.color: Theme.border
                    }
                    onClicked: {
                        var cid = editNameDialog.targetChannelId;
                        editNameDialog.accept(); // closes synchronously, overlay removed
                        camerasWin.saveCustomName(cid, null);
                    }
                }

                Item { Layout.fillWidth: true }

                Button {
                     id: cancelBtn
                     text: qsTr("LNG_00059")
                     Layout.preferredWidth: 80
                     Layout.preferredHeight: 30

                     contentItem: Text {
                         text: cancelBtn.text
                         font.bold: true
                         color: cancelBtn.pressed ? Theme.textMuted : Theme.textPrimary
                         horizontalAlignment: Text.AlignHCenter
                         verticalAlignment: Text.AlignVCenter
                     }
                     background: Rectangle {
                         color: cancelBtn.pressed ? Theme.border : (cancelBtn.hovered ? Theme.bgHover : Theme.bgHoverSubtle)
                         radius: 6
                         border.color: Theme.border
                     }
                     onClicked: editNameDialog.reject()
                }

                Button {
                     id: saveBtn
                     text: qsTr("LNG_00058")
                     Layout.preferredWidth: 80
                     Layout.preferredHeight: 30

                     contentItem: Text {
                         text: saveBtn.text
                         font.bold: true
                         color: Theme.textOnAccent
                         horizontalAlignment: Text.AlignHCenter
                         verticalAlignment: Text.AlignVCenter
                     }
                     background: Rectangle {
                         color: saveBtn.pressed ? Theme.accentMuted : (saveBtn.hovered ? Theme.accentHover : Theme.accent)
                         radius: 6
                     }
                     onClicked: {
                         var cid = editNameDialog.targetChannelId;
                         var val = customNameField.text.trim();
                         var orig = editNameDialog.originalName;
                         editNameDialog.accept(); // closes synchronously, overlay removed
                         camerasWin.saveCustomName(cid, (val === "" || val === orig) ? null : val);
                     }
                }
            }
        }
    }
}
