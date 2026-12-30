import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Hikvision 1.0
import CCTV_Viewer.Utils 1.0
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Themes 1.0
import Qt.labs.platform 1.1 as Platform


Dialog {
    id: downloadDialog
    modal: true
    focus: true
    anchors.centerIn: parent
    width: parent ? Math.min(1020, Math.max(780, parent.width - 60)) : 1020
    height: parent ? Math.min(600, Math.max(460, parent.height - 60)) : 600
    leftPadding: 16
    rightPadding: 16
    topPadding: 14
    bottomPadding: 14
    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
    
    signal downloadStarted()

    // Backwards compatibility properties
    property var recorderInfo
    property int channelId: 0
    property string recorderName: ""
    property string cameraName: ""
    property var targetDate: new Date()
    property var initialStartTime: null
    property var initialEndTime: null
    property var startDate: new Date()
    property var endDate: new Date()
    property bool isSelectingStart: true

    // Multi-camera properties
    property var activeCamerasList: []
    property int activeCameraIndex: -1
    property int enabledCount: 0

    function updateCounts() {
        var count = 0;
        for (var i = 0; i < downloadModel.count; i++) {
            if (downloadModel.get(i).downloadEnabled) {
                count++;
            }
        }
        enabledCount = count;
    }

    function setAllCamerasEnabled(enabledVal) {
        if (isAnyDownloading()) return;
        for (var i = 0; i < downloadModel.count; i++) {
            downloadModel.setProperty(i, "downloadEnabled", !!enabledVal);
        }
        updateCounts();
    }

    function applyDurationPreset(minutes) {
        if (isAnyDownloading()) return;
        if (!validateDate(startDateField.text) || !validateTime(startTimeField.text)) {
            return;
        }
        var startDt = getStartDateTime();
        var endDt = new Date(startDt.getTime() + minutes * 60000);
        endDate = endDt;
        endDateField.text = Qt.formatDateTime(endDt, "dd.MM.yyyy");
        endTimeField.text = Qt.formatDateTime(endDt, "HH:mm:ss");
        endDateField.hasError = false;
        endDateField.customErrorText = "";
        endDateField.forceShow = false;
        endTimeField.hasError = false;
        endTimeField.customErrorText = "";
        endTimeField.forceShow = false;
    }

    readonly property int currentDurationMinutes: {
        var sd = startDateField.text;
        var st = startTimeField.text;
        var ed = endDateField.text;
        var et = endTimeField.text;
        if (!validateDate(sd) || !validateTime(st) || !validateDate(ed) || !validateTime(et)) {
            return -1;
        }
        var sDt = getStartDateTime();
        var eDt = getEndDateTime();
        var diffMs = eDt.getTime() - sDt.getTime();
        if (diffMs <= 0) return -1;
        return Math.round(diffMs / 60000);
    }

    readonly property string durationDisplayText: {
        var mins = currentDurationMinutes;
        if (mins < 0) return "—";
        var h = Math.floor(mins / 60);
        var m = mins % 60;
        if (h > 0 && m > 0) return h + "h " + (m < 10 ? "0" + m : m) + "m";
        if (h > 0) return h + "h";
        return m + "m";
    }

    property bool hasValidationErrors: {
        var e1 = false, e2 = false, e3 = false, e4 = false;
        try { e1 = startDateField.hasError; } catch(e) {}
        try { e2 = endDateField.hasError; } catch(e) {}
        try { e3 = startTimeField.hasError; } catch(e) {}
        try { e4 = endTimeField.hasError; } catch(e) {}
        return e1 || e2 || e3 || e4;
    }

    function validateAllFields() {
        startDateField.customErrorText = ""
        startTimeField.customErrorText = ""
        endDateField.customErrorText = ""
        endTimeField.customErrorText = ""
        
        startDateField.forceShow = false
        startTimeField.forceShow = false
        endDateField.forceShow = false
        endTimeField.forceShow = false

        var startDtValid = validateDate(startDateField.text)
        startDateField.hasError = !startDtValid
        
        var startTmValid = validateTime(startTimeField.text)
        startTimeField.hasError = !startTmValid
        
        var endDtValid = validateDate(endDateField.text)
        endDateField.hasError = !endDtValid
        
        var endTmValid = validateTime(endTimeField.text)
        endTimeField.hasError = !endTmValid
        
        if (!startDtValid) {
            startDateField.forceShow = true
            startDateField.forceActiveFocus()
            return false
        }
        if (!startTmValid) {
            startTimeField.forceShow = true
            startTimeField.forceActiveFocus()
            return false
        }
        if (!endDtValid) {
            endDateField.forceShow = true
            endDateField.forceActiveFocus()
            return false
        }
        if (!endTmValid) {
            endTimeField.forceShow = true
            endTimeField.forceActiveFocus()
            return false
        }
        
        var startDt = getStartDateTime()
        var endDt = getEndDateTime()
        if (startDt >= endDt) {
            endDateField.hasError = true
            endDateField.customErrorText = qsTr("LNG_00054")
            endDateField.forceShow = true
            
            endTimeField.hasError = true
            endTimeField.customErrorText = qsTr("LNG_00054")
            endTimeField.forceShow = true
            
            endDateField.forceActiveFocus()
            return false
        }
        
        return true
    }

    function validateDate(text) {
        var dateRegex = /^(0[1-9]|[12][0-9]|3[01])\.(0[1-9]|1[0-2])\.\d{4}$/;
        if (!dateRegex.test(text)) return false;
        var parts = text.split(".");
        var day = parseInt(parts[0]);
        var month = parseInt(parts[1]);
        var year = parseInt(parts[2]);
        var d = new Date(year, month - 1, day);
        return d.getFullYear() === year && d.getMonth() === month - 1 && d.getDate() === day;
    }

    function validateTime(text) {
        var timeRegex = /^([01]\d|2[0-3])[:.][0-5]\d[:.][0-5]\d$/;
        return timeRegex.test(text);
    }

    onOpened: {
        var baseDate = targetDate || new Date()
        var customStart = (initialStartTime instanceof Date && !isNaN(initialStartTime.getTime())) ? initialStartTime : null;
        var customEnd = (initialEndTime instanceof Date && !isNaN(initialEndTime.getTime())) ? initialEndTime : null;
        initialStartTime = null;
        initialEndTime = null;

        if (customStart && customEnd && customEnd.getTime() > customStart.getTime()) {
            startDate = new Date(customStart);
            endDate = new Date(customEnd);
            startDateField.text = Qt.formatDateTime(startDate, "dd.MM.yyyy");
            endDateField.text = Qt.formatDateTime(endDate, "dd.MM.yyyy");
            startTimeField.text = Qt.formatDateTime(startDate, "HH:mm:ss");
            endTimeField.text = Qt.formatDateTime(endDate, "HH:mm:ss");
        } else {
            startDate = new Date(baseDate)
            startDate.setHours(0, 0, 0, 0)
            
            endDate = new Date(baseDate)
            endDate.setHours(23, 59, 59, 0)
            
            startDateField.text = Qt.formatDateTime(startDate, "dd.MM.yyyy")
            endDateField.text = Qt.formatDateTime(endDate, "dd.MM.yyyy")
            startTimeField.text = "00:00:00"
            endTimeField.text = "01:00:00"
        }

        downloadModel.clear();
        for (var i = 0; i < activeCamerasList.length; i++) {
            var cam = activeCamerasList[i];
            if (!cam) continue;
            
            var d = Qt.formatDateTime(startDate, "yyyy-MM-dd");
            var cleanRecName = cam.recorderName || "";
            // Strip IPv4 and IPv6 addresses
            cleanRecName = cleanRecName.replace(/\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3}/g, "");
            cleanRecName = cleanRecName.replace(/([0-9a-fA-F]{1,4}:){7,7}[0-9a-fA-F]{1,4}/g, "");
            cleanRecName = cleanRecName.trim().replace(/^[_-\s]+|[_-\s]+$/g, "");
            
            var filename = "";
            if (cleanRecName !== "") {
                filename = cleanRecName + "_" + cam.channelId + "_" + cam.cameraName + "_" + d + ".mp4";
            } else {
                filename = cam.channelId + "_" + cam.cameraName + "_" + d + ".mp4";
            }
            filename = filename.replace(/ /g, "_").replace(/[^a-zA-Z0-9_\-\.]/g, "");
            
            var moviesPath = "";
            if (typeof rootWindow !== "undefined" && rootWindow.generalSettings && rootWindow.generalSettings.videoPath !== "") {
                moviesPath = Context.sanitizePlatformPath(rootWindow.generalSettings.videoPath, Context.defaultMoviesPath());
            } else {
                moviesPath = Context.defaultMoviesPath();
            }
            var defaultSavePath = moviesPath + "/" + filename;
            
            var slotColors = Theme.isDark
                ? [Theme.svgHex(Theme.accent), "#e0aaff", "#70e000", "#ff5c8a"]
                : [Theme.svgHex(Theme.accent), "#7c3aed", "#15803d", "#db2777"];
            var camColor = Theme.svgHex(cam.slotColor ? cam.slotColor : slotColors[i % slotColors.length]);

            downloadModel.append({
                "cameraIndex": i,
                "cameraName": cam.cameraName,
                "channelId": cam.channelId,
                "ip": cam.ip,
                "port": cam.port || 8000,
                "username": cam.username,
                "password": cam.password,
                "recorderName": cam.recorderName || "",
                "slotColor": camColor,
                "savePath": defaultSavePath,
                "downloadEnabled": true,
                "progress": 0,
                "overallProgress": 0,
                "isDownloading": false,
                "statusText": "",
                "downloadSuccess": false,
                "downloadFailed": false
            });
        }
        updateCounts();
    }
    
    onClosed: {
        stopAllDownloads()
    }

    function isAnyDownloading() {
        for (var i = 0; i < downloadModel.count; i++) {
            if (downloadModel.get(i).isDownloading) {
                return true;
            }
        }
        return false;
    }

    function isAnyEnabled() {
        for (var i = 0; i < downloadModel.count; i++) {
            if (downloadModel.get(i).downloadEnabled) {
                return true;
            }
        }
        return false;
    }

    function stopAllDownloads() {
        for (var i = 0; i < cameraRepeater.count; i++) {
            var delegateItem = cameraRepeater.itemAt(i);
            if (delegateItem && downloadModel.get(i).isDownloading) {
                delegateItem.stopRowDownload();
            }
        }
    }

    function getStartDateTime() {
        var partsDateStart = startDateField.text.split(".")
        var start = new Date()
        if (partsDateStart.length === 3) {
            start.setFullYear(parseInt(partsDateStart[2]), parseInt(partsDateStart[1])-1, parseInt(partsDateStart[0]))
        }
        var partsStart = startTimeField.text.split(/[:\.]/)
        start.setHours(parseInt(partsStart[0]||"0"), parseInt(partsStart[1]||"0"), parseInt(partsStart[2]||"0"), 0)
        return start
    }
    
    function getEndDateTime() {
        var partsDateEnd = endDateField.text.split(".")
        var end = new Date()
        if (partsDateEnd.length === 3) {
            end.setFullYear(parseInt(partsDateEnd[2]), parseInt(partsDateEnd[1])-1, parseInt(partsDateEnd[0]))
        }
        var partsEnd = endTimeField.text.split(/[:\.]/)
        end.setHours(parseInt(partsEnd[0]||"23"), parseInt(partsEnd[1]||"59"), parseInt(partsEnd[2]||"59"), 0)
        return end
    }

    background: Rectangle {
        color: Theme.bgSurface
        border.color: Theme.border
        border.width: 1
        radius: 8
    }

    header: Rectangle {
        color: Theme.bgWindow
        height: 48
        implicitHeight: 48
        radius: 8
        border.color: Theme.border
        border.width: 1

        Rectangle {
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.leftMargin: 1
            anchors.rightMargin: 1
            height: 8
            color: Theme.bgWindow
        }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Theme.border
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 12
            spacing: 10

            Rectangle {
                width: 28
                height: 28
                radius: 6
                color: Theme.accentTint
                border.color: Theme.accentBorder
                border.width: 1
                Layout.alignment: Qt.AlignVCenter

                Image {
                    anchors.centerIn: parent
                    width: 14
                    height: 14
                    sourceSize: Qt.size(14, 14)
                    source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><path d='M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4'></path><polyline points='7 10 12 15 17 10'></polyline><line x1='12' y1='15' x2='12' y2='3'></line></svg>"
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 1
                Layout.alignment: Qt.AlignVCenter

                Text {
                    text: qsTr("LNG_00034")
                    color: Theme.accent
                    font.pixelSize: 13
                    font.bold: true
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Text {
                    text: qsTr("LNG_00727")
                    color: Theme.textMuted
                    font.pixelSize: 10
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }

            CctvButton {
                id: headerCloseBtn
                focusPolicy: Qt.NoFocus
                isMini: true
                isTransparent: true
                iconSource: {
                    var colorStr = hovered ? Theme.svg(Theme.dangerHover) : Theme.svg(Theme.iconMuted);
                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><line x1='18' y1='6' x2='6' y2='18'></line><line x1='6' y1='6' x2='18' y2='18'></line></svg>";
                }
                onClicked: downloadDialog.close()
                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: hovered
                ToolTip.text: qsTr("LNG_00023")
            }
        }
    }

    contentItem: Item {
        ListModel {
            id: downloadModel
        }

        Popup {
        id: calendarPopup
        width: 320
        height: 380
        modal: true
        focus: true
        anchors.centerIn: parent
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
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
        
        property int viewYear: targetDate.getFullYear()
        property int viewMonth: targetDate.getMonth()
        property var monthNames: [qsTr("LNG_00053"), qsTr("LNG_00052"), qsTr("LNG_00051"), qsTr("LNG_00050"), qsTr("LNG_00049"), qsTr("LNG_00048"), qsTr("LNG_00047"), qsTr("LNG_00046"), qsTr("LNG_00045"), qsTr("LNG_00044"), qsTr("LNG_00043"), qsTr("LNG_00042")]
        
        function updateDaysModel() {
            var firstDay = new Date(viewYear, viewMonth, 1)
            var lastDay = new Date(viewYear, viewMonth + 1, 0)
            var startOffset = firstDay.getDay() === 0 ? 6 : firstDay.getDay() - 1
            var totalDays = lastDay.getDate()
            
            var cells = []
            for (var i = 0; i < startOffset; i++) cells.push(0)
            for (var d = 1; d <= totalDays; d++) cells.push(d)
            while (cells.length % 7 !== 0) cells.push(0)
            
            daysRepeater.model = cells
        }

        onOpened: {
            viewYear = targetDate.getFullYear()
            viewMonth = targetDate.getMonth()
            updateDaysModel()
        }
        
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 15
            
            Text {
                text: calendarPopup.monthNames[calendarPopup.viewMonth] + " " + calendarPopup.viewYear
                color: Theme.textPrimary
                font.bold: true
                font.pixelSize: 18
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
                Layout.bottomMargin: 10
            }
            
            GridLayout {
                columns: 7
                rowSpacing: 5
                columnSpacing: 5
                Layout.alignment: Qt.AlignHCenter
                
                Repeater {
                    model: [QT_TR_NOOP("LNG_00172"), QT_TR_NOOP("LNG_00171"), QT_TR_NOOP("LNG_00170"), QT_TR_NOOP("LNG_00169"), QT_TR_NOOP("LNG_00168"), QT_TR_NOOP("LNG_00167"), QT_TR_NOOP("LNG_00166")]
                    Text { 
                        text: qsTr(modelData); color: Theme.textMuted; font.bold: true; 
                        horizontalAlignment: Text.AlignHCenter; 
                        Layout.preferredWidth: 36 
                    }
                }
                
                Repeater {
                    id: daysRepeater
                    model: []
                    
                    Rectangle {
                        Layout.preferredWidth: 36
                        Layout.preferredHeight: 36
                        color: {
                            if (modelData === 0) return "transparent"
                            var isCurrent = (calendarPopup.viewYear === targetDate.getFullYear() && calendarPopup.viewMonth === targetDate.getMonth() && modelData === targetDate.getDate())
                            if (isCurrent) return Theme.bgSelected
                            return "transparent"
                        }
                        border.width: 0
                        radius: 4
                        
                        Text {
                            text: modelData > 0 ? modelData : ""
                            anchors.centerIn: parent
                            color: Theme.textPrimary
                        }
                        
                        MouseArea {
                            anchors.fill: parent
                            enabled: modelData > 0
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                var newDate = new Date(calendarPopup.viewYear, calendarPopup.viewMonth, modelData)
                                if (isSelectingStart) {
                                    startDate = newDate
                                    startDateField.text = Qt.formatDateTime(startDate, "dd.MM.yyyy")
                                } else {
                                    endDate = newDate
                                    endDateField.text = Qt.formatDateTime(endDate, "dd.MM.yyyy")
                                }
                                calendarPopup.close()
                            }
                        }
                    }
                }
            }
            
            Item { Layout.fillHeight: true }
            
            RowLayout {
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignHCenter
                spacing: 20
                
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
                    }
                    ToolTip.delay: 500
                    ToolTip.timeout: 5000
                    ToolTip.visible: hovered
                    ToolTip.text: qsTr("LNG_00041")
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
                    }
                    ToolTip.delay: 500
                    ToolTip.timeout: 5000
                    ToolTip.visible: hovered
                    ToolTip.text: qsTr("LNG_00040")
                }
            }
        }
    }

    Popup {
        id: timePickerPopup
        width: 320
        height: 320
        modal: true
        focus: true
        anchors.centerIn: parent
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        background: Rectangle { 
            color: Theme.bgSurfaceAlt
            border.color: Theme.border
            border.width: 1
            radius: 6
            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (timePickerContent) {
                        timePickerContent.forceActiveFocus()
                    }
                }
            }
        }
        
        enter: Transition {
            NumberAnimation { property: "opacity"; from: 0.0; to: 1.0; duration: 150; easing.type: Easing.OutQuad }
            NumberAnimation { property: "scale"; from: 0.95; to: 1.0; duration: 150; easing.type: Easing.OutQuad }
        }
        exit: Transition {
            NumberAnimation { property: "opacity"; from: 1.0; to: 0.0; duration: 100; easing.type: Easing.InQuad }
            NumberAnimation { property: "scale"; from: 1.0; to: 0.95; duration: 100; easing.type: Easing.InQuad }
        }

        property var targetField: null
        property int selectedHour: 0
        property int selectedMinute: 0
        property int selectedSecond: 0
        property int activeColumn: 0 // 0: Godziny, 1: Minuty, 2: Sekundy

        function changeSelectedValue(delta) {
            if (activeColumn === 0) {
                selectedHour = (selectedHour + delta + 24) % 24
                hourListView.positionViewAtIndex(selectedHour, ListView.Center)
            } else if (activeColumn === 1) {
                selectedMinute = (selectedMinute + delta + 60) % 60
                minuteListView.positionViewAtIndex(selectedMinute, ListView.Center)
            } else if (activeColumn === 2) {
                selectedSecond = (selectedSecond + delta + 60) % 60
                secondListView.positionViewAtIndex(selectedSecond, ListView.Center)
            }
        }

        function openTimePicker(field) {
            targetField = field
            var textVal = field.text
            var parts = textVal.split(/[:\.]/)
            var h = 0, m = 0, s = 0
            if (parts.length >= 3) {
                h = Math.max(0, Math.min(23, parseInt(parts[0]) || 0))
                m = Math.max(0, Math.min(59, parseInt(parts[1]) || 0))
                s = Math.max(0, Math.min(59, parseInt(parts[2]) || 0))
            }
            selectedHour = h
            selectedMinute = m
            selectedSecond = s
            activeColumn = 0
            
            open()
            
            Qt.callLater(function() {
                hourListView.positionViewAtIndex(h, ListView.Center)
                minuteListView.positionViewAtIndex(m, ListView.Center)
                secondListView.positionViewAtIndex(s, ListView.Center)
                if (timePickerContent) {
                    timePickerContent.forceActiveFocus()
                }
            })
        }

        function applyTime() {
            if (targetField) {
                var hStr = selectedHour < 10 ? "0" + selectedHour : selectedHour.toString()
                var mStr = selectedMinute < 10 ? "0" + selectedMinute : selectedMinute.toString()
                var sStr = selectedSecond < 10 ? "0" + selectedSecond : selectedSecond.toString()
                
                targetField.text = hStr + ":" + mStr + ":" + sStr
                targetField.hasError = false
            }
            close()
        }

        ColumnLayout {
            id: timePickerContent
            focus: true
            anchors.fill: parent
            anchors.margins: 15
            spacing: 15

            Keys.onLeftPressed: {
                timePickerPopup.activeColumn = (timePickerPopup.activeColumn - 1 + 3) % 3
            }
            Keys.onRightPressed: {
                timePickerPopup.activeColumn = (timePickerPopup.activeColumn + 1) % 3
            }
            Keys.onUpPressed: {
                timePickerPopup.changeSelectedValue(-1)
            }
            Keys.onDownPressed: {
                timePickerPopup.changeSelectedValue(1)
            }
            Keys.onReturnPressed: {
                timePickerPopup.applyTime()
            }
            Keys.onEnterPressed: {
                timePickerPopup.applyTime()
            }

            Text {
                text: qsTr("LNG_00039")
                color: Theme.textPrimary
                font.bold: true
                font.pixelSize: 16
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignHCenter
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 10

                // Hours Column
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 4
                    Text {
                        text: qsTr("LNG_00038")
                        color: timePickerPopup.activeColumn === 0 ? timePickerPopup.palette.highlight : Theme.textMuted
                        font.bold: true
                        Layout.alignment: Qt.AlignHCenter
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: timePickerPopup.palette.base
                        border.color: timePickerPopup.activeColumn === 0 ? timePickerPopup.palette.highlight : Theme.border
                        border.width: timePickerPopup.activeColumn === 0 ? 1.5 : 1
                        radius: Compact.radius
                        clip: true

                        ListView {
                            id: hourListView
                            anchors.fill: parent
                            model: 24
                            clip: true
                            ScrollBar.vertical: ScrollBar {
                                id: hourScrollBar
                                policy: ScrollBar.AlwaysOn
                                hoverEnabled: true
                                width: 16
                                padding: 4
                                contentItem: Rectangle {
                                    implicitWidth: 8
                                    radius: 4
                                    color: hourScrollBar.pressed ? Theme.accent : (hourScrollBar.hovered ? Theme.rgba(Theme.accent, 0.53) : "#4d5e6d")
                                    Behavior on color {
                                        ColorAnimation { duration: 150 }
                                    }
                                }
                                background: Rectangle {
                                    implicitWidth: 16
                                    color: "transparent"
                                }
                            }
                            delegate: Rectangle {
                                width: parent.width
                                height: 30
                                color: timePickerPopup.selectedHour === index ? Theme.rgba(Theme.accent, 0.08) : "transparent"
                                border.color: timePickerPopup.selectedHour === index ? Theme.rgba(Theme.accent, 0.27) : "transparent"
                                border.width: 1
                                radius: Compact.radius
                                Text {
                                    text: index < 10 ? "0" + index : index.toString()
                                    color: timePickerPopup.selectedHour === index ? Theme.accent : Theme.textMuted
                                    font.bold: timePickerPopup.selectedHour === index
                                    anchors.centerIn: parent
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        timePickerPopup.selectedHour = index
                                        timePickerPopup.activeColumn = 0
                                        timePickerContent.forceActiveFocus()
                                    }
                                }
                            }
                        }
                    }
                }

                // Minutes Column
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 4
                    Text {
                        text: qsTr("LNG_00037")
                        color: timePickerPopup.activeColumn === 1 ? timePickerPopup.palette.highlight : Theme.textMuted
                        font.bold: true
                        Layout.alignment: Qt.AlignHCenter
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: timePickerPopup.palette.base
                        border.color: timePickerPopup.activeColumn === 1 ? timePickerPopup.palette.highlight : Theme.border
                        border.width: timePickerPopup.activeColumn === 1 ? 1.5 : 1
                        radius: Compact.radius
                        clip: true

                        ListView {
                            id: minuteListView
                            anchors.fill: parent
                            model: 60
                            clip: true
                            ScrollBar.vertical: ScrollBar {
                                id: minuteScrollBar
                                policy: ScrollBar.AlwaysOn
                                hoverEnabled: true
                                width: 16
                                padding: 4
                                contentItem: Rectangle {
                                    implicitWidth: 8
                                    radius: 4
                                    color: minuteScrollBar.pressed ? Theme.accent : (minuteScrollBar.hovered ? Theme.rgba(Theme.accent, 0.53) : "#4d5e6d")
                                    Behavior on color {
                                        ColorAnimation { duration: 150 }
                                    }
                                }
                                background: Rectangle {
                                    implicitWidth: 16
                                    color: "transparent"
                                }
                            }
                            delegate: Rectangle {
                                width: parent.width
                                height: 30
                                color: timePickerPopup.selectedMinute === index ? Theme.rgba(Theme.accent, 0.08) : "transparent"
                                border.color: timePickerPopup.selectedMinute === index ? Theme.rgba(Theme.accent, 0.27) : "transparent"
                                border.width: 1
                                radius: Compact.radius
                                Text {
                                    text: index < 10 ? "0" + index : index.toString()
                                    color: timePickerPopup.selectedMinute === index ? Theme.accent : Theme.textMuted
                                    font.bold: timePickerPopup.selectedMinute === index
                                    anchors.centerIn: parent
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        timePickerPopup.selectedMinute = index
                                        timePickerPopup.activeColumn = 1
                                        timePickerContent.forceActiveFocus()
                                    }
                                }
                            }
                        }
                    }
                }

                // Seconds Column
                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: 4
                    Text {
                        text: qsTr("LNG_00036")
                        color: timePickerPopup.activeColumn === 2 ? timePickerPopup.palette.highlight : Theme.textMuted
                        font.bold: true
                        Layout.alignment: Qt.AlignHCenter
                    }
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        color: timePickerPopup.palette.base
                        border.color: timePickerPopup.activeColumn === 2 ? timePickerPopup.palette.highlight : Theme.border
                        border.width: timePickerPopup.activeColumn === 2 ? 1.5 : 1
                        radius: Compact.radius
                        clip: true

                        ListView {
                            id: secondListView
                            anchors.fill: parent
                            model: 60
                            clip: true
                            ScrollBar.vertical: ScrollBar {
                                id: secondScrollBar
                                policy: ScrollBar.AlwaysOn
                                hoverEnabled: true
                                width: 16
                                padding: 4
                                contentItem: Rectangle {
                                    implicitWidth: 8
                                    radius: 4
                                    color: secondScrollBar.pressed ? Theme.accent : (secondScrollBar.hovered ? Theme.rgba(Theme.accent, 0.53) : "#4d5e6d")
                                    Behavior on color {
                                        ColorAnimation { duration: 150 }
                                    }
                                }
                                background: Rectangle {
                                    implicitWidth: 16
                                    color: "transparent"
                                }
                            }
                            delegate: Rectangle {
                                width: parent.width
                                height: 30
                                color: timePickerPopup.selectedSecond === index ? Theme.rgba(Theme.accent, 0.08) : "transparent"
                                border.color: timePickerPopup.selectedSecond === index ? Theme.rgba(Theme.accent, 0.27) : "transparent"
                                border.width: 1
                                radius: Compact.radius
                                Text {
                                    text: index < 10 ? "0" + index : index.toString()
                                    color: timePickerPopup.selectedSecond === index ? Theme.accent : Theme.textMuted
                                    font.bold: timePickerPopup.selectedSecond === index
                                    anchors.centerIn: parent
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        timePickerPopup.selectedSecond = index
                                        timePickerPopup.activeColumn = 2
                                        timePickerContent.forceActiveFocus()
                                    }
                                }
                            }
                        }
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 10
                CctvButton {
                    text: qsTr("LNG_00023")
                    Layout.fillWidth: true
                    onClicked: timePickerPopup.close()
                }
                CctvButton {
                    text: qsTr("LNG_00035")
                    isPrimary: true
                    Layout.fillWidth: true
                    onClicked: timePickerPopup.applyTime()
                }
            }
        }
    }

        ColumnLayout {
            anchors.fill: parent
            spacing: 12

            // 1. Time Range Section Frame
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: timeCardCol.implicitHeight + 20
                color: Theme.bgWindow
                border.color: Theme.border
                border.width: 1
                radius: 6

                ColumnLayout {
                    id: timeCardCol
                    anchors {
                        left: parent.left
                        right: parent.right
                        top: parent.top
                        margins: 10
                    }
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            width: 3
                            height: 14
                            radius: 1.5
                            color: Theme.accent
                            Layout.alignment: Qt.AlignVCenter
                        }

                        Text {
                            text: qsTr("LNG_00728").toUpperCase()
                            color: Theme.accent
                            font.pixelSize: 11
                            font.bold: true
                            Layout.alignment: Qt.AlignVCenter
                        }

                        Item { Layout.fillWidth: true }

                        Repeater {
                            model: [
                                { "mins": 15, "label": "+15m" },
                                { "mins": 30, "label": "+30m" },
                                { "mins": 60, "label": "+1h" },
                                { "mins": 120, "label": "+2h" }
                            ]
                            delegate: CctvButton {
                                text: modelData.label
                                isMini: true
                                isCeladon: downloadDialog.currentDurationMinutes === modelData.mins
                                enabled: !downloadDialog.isAnyDownloading()
                                focusPolicy: Qt.NoFocus
                                onClicked: downloadDialog.applyDurationPreset(modelData.mins)
                            }
                        }

                        Rectangle {
                            implicitHeight: 24
                            implicitWidth: durationRow.implicitWidth + 16
                            radius: 12
                            color: Theme.primaryTint
                            border.color: Theme.primary
                            border.width: 1
                            Layout.alignment: Qt.AlignVCenter

                            RowLayout {
                                id: durationRow
                                anchors.centerIn: parent
                                spacing: 5

                                Image {
                                    width: 11
                                    height: 11
                                    sourceSize: Qt.size(11, 11)
                                    source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.primaryTextSoft) + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='10'></circle><polyline points='12 6 12 12 16 14'></polyline></svg>"
                                }

                                Text {
                                    text: qsTr("LNG_00729") + " " + downloadDialog.durationDisplayText
                                    color: Theme.primaryTextSoft
                                    font.pixelSize: 11
                                    font.bold: true
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        // START sub-card
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: startSubCol.implicitHeight + 20
                            color: Theme.bgSurface
                            border.color: Theme.border
                            border.width: 1
                            radius: 6

                            ColumnLayout {
                                id: startSubCol
                                anchors {
                                    left: parent.left
                                    right: parent.right
                                    top: parent.top
                                    margins: 10
                                }
                                spacing: 8

                                RowLayout {
                                    spacing: 6
                                    Rectangle {
                                        width: 7
                                        height: 7
                                        radius: 3.5
                                        color: Theme.accent
                                        Layout.alignment: Qt.AlignVCenter
                                    }
                                    Text {
                                        text: qsTr("LNG_00033")
                                        color: Theme.textSecondary
                                        font.pixelSize: 11
                                        font.bold: true
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 4
                                        TextField {
                                            id: startDateField
                                            Layout.fillWidth: true
                                            implicitHeight: 30
                                            color: Theme.textPrimary
                                            font.pixelSize: 12
                                            selectByMouse: true
                                            palette.highlight: Theme.accent
                                            palette.highlightedText: Theme.textOnAccent
                                            enabled: !downloadDialog.isAnyDownloading()

                                            property bool hasError: false
                                            property bool forceShow: false
                                            property string customErrorText: ""
                                            onTextChanged: {
                                                forceShow = false
                                                customErrorText = ""
                                                if (text.length === 10) {
                                                    hasError = !downloadDialog.validateDate(text)
                                                } else if (text.length > 10) {
                                                    hasError = true
                                                } else {
                                                    hasError = false
                                                }
                                            }
                                            onActiveFocusChanged: {
                                                if (!activeFocus) {
                                                    hasError = !downloadDialog.validateDate(text)
                                                }
                                            }

                                            background: Rectangle {
                                                color: Theme.bgSidebar
                                                radius: Compact.radius
                                                border.color: startDateField.hasError ? Theme.dangerBright : (startDateField.activeFocus ? Theme.accent : Theme.border)
                                                border.width: startDateField.activeFocus || startDateField.hasError ? 2 : 1
                                            }

                                            ToolTip {
                                                id: startDateFieldTip
                                                visible: startDateField.hasError && (startDateField.hovered || startDateField.activeFocus || startDateField.forceShow)
                                                text: startDateField.customErrorText !== "" ? startDateField.customErrorText : qsTr("LNG_00031")
                                                delay: 0
                                                timeout: 5000
                                                implicitWidth: Math.min(260, Math.ceil(startDateFieldTipMetrics.advanceWidth)) + leftPadding + rightPadding
                                                implicitHeight: startDateFieldTipText.contentHeight + topPadding + bottomPadding
                                                TextMetrics {
                                                    id: startDateFieldTipMetrics
                                                    font.bold: true
                                                    font.pixelSize: 11
                                                    text: startDateFieldTip.text
                                                }
                                                background: Rectangle {
                                                    color: Theme.dangerTint
                                                    border.color: Theme.dangerBright
                                                    radius: Compact.radius
                                                }
                                                contentItem: Text {
                                                    id: startDateFieldTipText
                                                    text: startDateFieldTip.text
                                                    width: startDateFieldTip.availableWidth
                                                    color: Theme.textPrimary
                                                    font.bold: true
                                                    font.pixelSize: 11
                                                    wrapMode: Text.WordWrap
                                                }
                                            }
                                        }
                                        CctvButton {
                                            iconSource: {
                                                var colorStr = hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconHover)
                                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='4' width='18' height='18' rx='2' ry='2'></rect><line x1='16' y1='2' x2='16' y2='6'></line><line x1='8' y1='2' x2='8' y2='6'></line><line x1='3' y1='10' x2='21' y2='10'></line><path d='M8 14h.01M12 14h.01M16 14h.01M8 18h.01M12 18h.01M16 18h.01'></path></svg>"
                                            }
                                            isSmall: true
                                            Layout.preferredWidth: 30
                                            enabled: !downloadDialog.isAnyDownloading()
                                            onClicked: {
                                                isSelectingStart = true
                                                var parts = startDateField.text.split(".")
                                                if (parts.length === 3) {
                                                    startDate.setFullYear(parseInt(parts[2]), parseInt(parts[1])-1, parseInt(parts[0]))
                                                }
                                                calendarPopup.viewYear = startDate.getFullYear()
                                                calendarPopup.viewMonth = startDate.getMonth()
                                                calendarPopup.updateDaysModel()
                                                calendarPopup.open()
                                            }
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 4
                                        TextField {
                                            id: startTimeField
                                            Layout.fillWidth: true
                                            implicitHeight: 30
                                            color: Theme.textPrimary
                                            font.pixelSize: 12
                                            selectByMouse: true
                                            palette.highlight: Theme.accent
                                            palette.highlightedText: Theme.textOnAccent
                                            enabled: !downloadDialog.isAnyDownloading()

                                            property bool hasError: false
                                            property bool forceShow: false
                                            property string customErrorText: ""
                                            onTextChanged: {
                                                forceShow = false
                                                customErrorText = ""
                                                if (text.length === 8) {
                                                    hasError = !downloadDialog.validateTime(text)
                                                } else if (text.length > 8) {
                                                    hasError = true
                                                } else {
                                                    hasError = false
                                                }
                                            }
                                            onActiveFocusChanged: {
                                                if (!activeFocus) {
                                                    hasError = !downloadDialog.validateTime(text)
                                                }
                                            }

                                            background: Rectangle {
                                                color: Theme.bgSidebar
                                                radius: Compact.radius
                                                border.color: startTimeField.hasError ? Theme.dangerBright : (startTimeField.activeFocus ? Theme.accent : Theme.border)
                                                border.width: startTimeField.activeFocus || startTimeField.hasError ? 2 : 1
                                            }

                                            ToolTip {
                                                id: startTimeFieldTip
                                                visible: startTimeField.hasError && (startTimeField.hovered || startTimeField.activeFocus || startTimeField.forceShow)
                                                text: startTimeField.customErrorText !== "" ? startTimeField.customErrorText : qsTr("LNG_00030")
                                                delay: 0
                                                timeout: 5000
                                                implicitWidth: Math.min(260, Math.ceil(startTimeFieldTipMetrics.advanceWidth)) + leftPadding + rightPadding
                                                implicitHeight: startTimeFieldTipText.contentHeight + topPadding + bottomPadding
                                                TextMetrics {
                                                    id: startTimeFieldTipMetrics
                                                    font.bold: true
                                                    font.pixelSize: 11
                                                    text: startTimeFieldTip.text
                                                }
                                                background: Rectangle {
                                                    color: Theme.dangerTint
                                                    border.color: Theme.dangerBright
                                                    radius: Compact.radius
                                                }
                                                contentItem: Text {
                                                    id: startTimeFieldTipText
                                                    text: startTimeFieldTip.text
                                                    width: startTimeFieldTip.availableWidth
                                                    color: Theme.textPrimary
                                                    font.bold: true
                                                    font.pixelSize: 11
                                                    wrapMode: Text.WordWrap
                                                }
                                            }
                                        }
                                        CctvButton {
                                            iconSource: {
                                                var colorStr = hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconHover)
                                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='10'></circle><polyline points='12 6 12 12 16 14'></polyline></svg>"
                                            }
                                            isSmall: true
                                            Layout.preferredWidth: 30
                                            enabled: !downloadDialog.isAnyDownloading()
                                            onClicked: {
                                                timePickerPopup.openTimePicker(startTimeField)
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        // Arrow Indicator
                        Rectangle {
                            width: 28
                            height: 28
                            radius: 14
                            color: Theme.bgSurface
                            border.color: Theme.border
                            border.width: 1
                            Layout.alignment: Qt.AlignVCenter

                            Image {
                                anchors.centerIn: parent
                                width: 14
                                height: 14
                                sourceSize: Qt.size(14, 14)
                                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><line x1='5' y1='12' x2='19' y2='12'></line><polyline points='12 5 19 12 12 19'></polyline></svg>"
                            }
                        }

                        // END sub-card
                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: endSubCol.implicitHeight + 20
                            color: Theme.bgSurface
                            border.color: Theme.border
                            border.width: 1
                            radius: 6

                            ColumnLayout {
                                id: endSubCol
                                anchors {
                                    left: parent.left
                                    right: parent.right
                                    top: parent.top
                                    margins: 10
                                }
                                spacing: 8

                                RowLayout {
                                    spacing: 6
                                    Rectangle {
                                        width: 7
                                        height: 7
                                        radius: 3.5
                                        color: Theme.primary
                                        Layout.alignment: Qt.AlignVCenter
                                    }
                                    Text {
                                        text: qsTr("LNG_00032")
                                        color: Theme.textSecondary
                                        font.pixelSize: 11
                                        font.bold: true
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 4
                                        TextField {
                                            id: endDateField
                                            Layout.fillWidth: true
                                            implicitHeight: 30
                                            color: Theme.textPrimary
                                            font.pixelSize: 12
                                            selectByMouse: true
                                            palette.highlight: Theme.accent
                                            palette.highlightedText: Theme.textOnAccent
                                            enabled: !downloadDialog.isAnyDownloading()

                                            property bool hasError: false
                                            property bool forceShow: false
                                            property string customErrorText: ""
                                            onTextChanged: {
                                                forceShow = false
                                                customErrorText = ""
                                                if (text.length === 10) {
                                                    hasError = !downloadDialog.validateDate(text)
                                                } else if (text.length > 10) {
                                                    hasError = true
                                                } else {
                                                    hasError = false
                                                }
                                            }
                                            onActiveFocusChanged: {
                                                if (!activeFocus) {
                                                    hasError = !downloadDialog.validateDate(text)
                                                }
                                            }

                                            background: Rectangle {
                                                color: Theme.bgSidebar
                                                radius: Compact.radius
                                                border.color: endDateField.hasError ? Theme.dangerBright : (endDateField.activeFocus ? Theme.accent : Theme.border)
                                                border.width: endDateField.activeFocus || endDateField.hasError ? 2 : 1
                                            }

                                            ToolTip {
                                                id: endDateFieldTip
                                                visible: endDateField.hasError && (endDateField.hovered || endDateField.activeFocus || endDateField.forceShow)
                                                text: endDateField.customErrorText !== "" ? endDateField.customErrorText : qsTr("LNG_00031")
                                                delay: 0
                                                timeout: 5000
                                                implicitWidth: Math.min(260, Math.ceil(endDateFieldTipMetrics.advanceWidth)) + leftPadding + rightPadding
                                                implicitHeight: endDateFieldTipText.contentHeight + topPadding + bottomPadding
                                                TextMetrics {
                                                    id: endDateFieldTipMetrics
                                                    font.bold: true
                                                    font.pixelSize: 11
                                                    text: endDateFieldTip.text
                                                }
                                                background: Rectangle {
                                                    color: Theme.dangerTint
                                                    border.color: Theme.dangerBright
                                                    radius: Compact.radius
                                                }
                                                contentItem: Text {
                                                    id: endDateFieldTipText
                                                    text: endDateFieldTip.text
                                                    width: endDateFieldTip.availableWidth
                                                    color: Theme.textPrimary
                                                    font.bold: true
                                                    font.pixelSize: 11
                                                    wrapMode: Text.WordWrap
                                                }
                                            }
                                        }
                                        CctvButton {
                                            iconSource: {
                                                var colorStr = hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconHover)
                                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='4' width='18' height='18' rx='2' ry='2'></rect><line x1='16' y1='2' x2='16' y2='6'></line><line x1='8' y1='2' x2='8' y2='6'></line><line x1='3' y1='10' x2='21' y2='10'></line><path d='M8 14h.01M12 14h.01M16 14h.01M8 18h.01M12 18h.01M16 18h.01'></path></svg>"
                                            }
                                            isSmall: true
                                            Layout.preferredWidth: 30
                                            enabled: !downloadDialog.isAnyDownloading()
                                            onClicked: {
                                                isSelectingStart = false
                                                var parts = endDateField.text.split(".")
                                                if (parts.length === 3) {
                                                    endDate.setFullYear(parseInt(parts[2]), parseInt(parts[1])-1, parseInt(parts[0]))
                                                }
                                                calendarPopup.viewYear = endDate.getFullYear()
                                                calendarPopup.viewMonth = endDate.getMonth()
                                                calendarPopup.updateDaysModel()
                                                calendarPopup.open()
                                            }
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 4
                                        TextField {
                                            id: endTimeField
                                            Layout.fillWidth: true
                                            implicitHeight: 30
                                            color: Theme.textPrimary
                                            font.pixelSize: 12
                                            selectByMouse: true
                                            palette.highlight: Theme.accent
                                            palette.highlightedText: Theme.textOnAccent
                                            enabled: !downloadDialog.isAnyDownloading()

                                            property bool hasError: false
                                            property bool forceShow: false
                                            property string customErrorText: ""
                                            onTextChanged: {
                                                forceShow = false
                                                customErrorText = ""
                                                if (text.length === 8) {
                                                    hasError = !downloadDialog.validateTime(text)
                                                } else if (text.length > 8) {
                                                    hasError = true
                                                } else {
                                                    hasError = false
                                                }
                                            }
                                            onActiveFocusChanged: {
                                                if (!activeFocus) {
                                                    hasError = !downloadDialog.validateTime(text)
                                                }
                                            }

                                            background: Rectangle {
                                                color: Theme.bgSidebar
                                                radius: Compact.radius
                                                border.color: endTimeField.hasError ? Theme.dangerBright : (endTimeField.activeFocus ? Theme.accent : Theme.border)
                                                border.width: endTimeField.activeFocus || endTimeField.hasError ? 2 : 1
                                            }

                                            ToolTip {
                                                id: endTimeFieldTip
                                                visible: endTimeField.hasError && (endTimeField.hovered || endTimeField.activeFocus || endTimeField.forceShow)
                                                text: endTimeField.customErrorText !== "" ? endTimeField.customErrorText : qsTr("LNG_00030")
                                                delay: 0
                                                timeout: 5000
                                                implicitWidth: Math.min(260, Math.ceil(endTimeFieldTipMetrics.advanceWidth)) + leftPadding + rightPadding
                                                implicitHeight: endTimeFieldTipText.contentHeight + topPadding + bottomPadding
                                                TextMetrics {
                                                    id: endTimeFieldTipMetrics
                                                    font.bold: true
                                                    font.pixelSize: 11
                                                    text: endTimeFieldTip.text
                                                }
                                                background: Rectangle {
                                                    color: Theme.dangerTint
                                                    border.color: Theme.dangerBright
                                                    radius: Compact.radius
                                                }
                                                contentItem: Text {
                                                    id: endTimeFieldTipText
                                                    text: endTimeFieldTip.text
                                                    width: endTimeFieldTip.availableWidth
                                                    color: Theme.textPrimary
                                                    font.bold: true
                                                    font.pixelSize: 11
                                                    wrapMode: Text.WordWrap
                                                }
                                            }
                                        }
                                        CctvButton {
                                            iconSource: {
                                                var colorStr = hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconHover)
                                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='10'></circle><polyline points='12 6 12 12 16 14'></polyline></svg>"
                                            }
                                            isSmall: true
                                            Layout.preferredWidth: 30
                                            enabled: !downloadDialog.isAnyDownloading()
                                            onClicked: {
                                                timePickerPopup.openTimePicker(endTimeField)
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // 2. Cameras & Output Files Section Frame
            Rectangle {
                Layout.fillWidth: true
                Layout.fillHeight: true
                color: Theme.bgWindow
                border.color: Theme.border
                border.width: 1
                radius: 6

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Rectangle {
                            width: 3
                            height: 14
                            radius: 1.5
                            color: Theme.accent
                            Layout.alignment: Qt.AlignVCenter
                        }

                        Text {
                            text: qsTr("LNG_00730").toUpperCase()
                            color: Theme.accent
                            font.pixelSize: 11
                            font.bold: true
                            Layout.alignment: Qt.AlignVCenter
                        }

                        Rectangle {
                            implicitHeight: 20
                            implicitWidth: selectedBadgeText.implicitWidth + 14
                            radius: 10
                            color: Theme.accentTint
                            Layout.alignment: Qt.AlignVCenter

                            Text {
                                id: selectedBadgeText
                                anchors.centerIn: parent
                                text: qsTr("LNG_00733").arg(downloadDialog.enabledCount).arg(downloadModel.count)
                                color: Theme.accent
                                font.pixelSize: 11
                                font.bold: true
                            }
                        }

                        Item { Layout.fillWidth: true }

                        CctvButton {
                            text: qsTr("LNG_00731")
                            isMini: true
                            enabled: !downloadDialog.isAnyDownloading() && downloadModel.count > 0
                            focusPolicy: Qt.NoFocus
                            onClicked: downloadDialog.setAllCamerasEnabled(true)
                        }

                        CctvButton {
                            text: qsTr("LNG_00732")
                            isMini: true
                            enabled: !downloadDialog.isAnyDownloading() && downloadDialog.enabledCount > 0
                            focusPolicy: Qt.NoFocus
                            onClicked: downloadDialog.setAllCamerasEnabled(false)
                        }
                    }

                    ScrollView {
                        id: cameraScroll
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true

                        ScrollBar.vertical: StyledScrollBar {
                            id: cameraScrollBar
                            scrollView: cameraScroll
                        }

                        ColumnLayout {
                            id: scrollColumn
                            width: Math.max(200, cameraScroll.width - (cameraScrollBar.visible ? 20 : 2))
                            spacing: 8

                            Repeater {
                                id: cameraRepeater
                                model: downloadModel

                                delegate: Rectangle {
                                    id: camCard
                                    Layout.fillWidth: true
                                    implicitHeight: cardInnerCol.implicitHeight + 20
                                    color: model.downloadEnabled ? Theme.bgSurface : Theme.bgSurfaceAlt
                                    opacity: model.downloadEnabled ? 1.0 : 0.55
                                    border.color: Theme.border
                                    border.width: 1
                                    radius: 6
                                    clip: true

                                    HikvisionDownloader {
                                        id: rowDownloader
                                        onStatusTextChanged: {
                                            if (rowDownloader.statusText !== "") {
                                                if (rowDownloader.isDownloading && rowDownloader.isConverting) {
                                                    model.statusText = rowDownloader.statusText + " (" + rowDownloader.overallProgress + "%)"
                                                } else {
                                                    model.statusText = rowDownloader.statusText
                                                }
                                            }
                                        }
                                        onProgressChanged: {
                                            model.progress = rowDownloader.overallProgress
                                            if (rowDownloader.isDownloading) {
                                                if (rowDownloader.isConverting) {
                                                    model.statusText = rowDownloader.statusText + " (" + rowDownloader.overallProgress + "%)"
                                                } else if (rowDownloader.statusText !== "") {
                                                    model.statusText = rowDownloader.statusText + " " + rowDownloader.progress + "% (" + qsTr("LNG_00029") + " " + rowDownloader.overallProgress + "%)"
                                                } else {
                                                    model.statusText = qsTr("LNG_00028") + " " + rowDownloader.overallProgress + "%"
                                                }
                                            }
                                        }
                                        onDownloadFinished: {
                                            model.isDownloading = false
                                            if (success) {
                                                model.statusText = message
                                                model.downloadSuccess = true
                                                model.downloadFailed = false
                                            } else {
                                                model.statusText = qsTr("LNG_00027") + " " + message
                                                model.downloadSuccess = false
                                                model.downloadFailed = true
                                            }
                                        }
                                    }

                                    function startRowDownload(recInfo, startDt, endDt) {
                                        model.downloadSuccess = false
                                        model.downloadFailed = false
                                        model.isDownloading = true
                                        model.statusText = qsTr("LNG_00026")
                                        rowDownloader.startDownload(recInfo, model.channelId, startDt, endDt, model.savePath)
                                    }

                                    function stopRowDownload() {
                                        rowDownloader.stopDownload()
                                        model.isDownloading = false
                                        model.downloadSuccess = false
                                        model.downloadFailed = false
                                        model.statusText = qsTr("LNG_00025")
                                    }

                                    // Inset rounded colored stripe matching archive viewport & timeline color
                                    Rectangle {
                                        anchors.left: parent.left
                                        anchors.leftMargin: 6
                                        anchors.top: parent.top
                                        anchors.bottom: parent.bottom
                                        anchors.topMargin: 8
                                        anchors.bottomMargin: 8
                                        width: 4
                                        radius: 2
                                        color: model.slotColor || Theme.accent
                                    }

                                    ColumnLayout {
                                        id: cardInnerCol
                                        anchors {
                                            left: parent.left
                                            right: parent.right
                                            top: parent.top
                                            leftMargin: 16
                                            rightMargin: 10
                                            topMargin: 10
                                        }
                                        spacing: 8

                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 10

                                            CheckBox {
                                                Layout.fillWidth: false
                                                Layout.preferredWidth: 26
                                                checked: model.downloadEnabled
                                                enabled: !downloadDialog.isAnyDownloading()
                                                onClicked: {
                                                    model.downloadEnabled = checked
                                                    downloadDialog.updateCounts()
                                                }
                                            }

                                            ColumnLayout {
                                                Layout.fillWidth: false
                                                Layout.preferredWidth: 190
                                                Layout.minimumWidth: 190
                                                Layout.maximumWidth: 190
                                                spacing: 2

                                                Text {
                                                    text: model.cameraName
                                                    color: Theme.textPrimary
                                                    font.pixelSize: 12
                                                    font.bold: true
                                                    elide: Text.ElideRight
                                                    Layout.fillWidth: true
                                                }

                                                RowLayout {
                                                    Layout.fillWidth: true
                                                    spacing: 5
                                                    Rectangle {
                                                        width: 6
                                                        height: 6
                                                        radius: 3
                                                        color: model.slotColor || Theme.accent
                                                        Layout.alignment: Qt.AlignVCenter
                                                    }
                                                    Text {
                                                        text: (model.recorderName ? (model.recorderName + " · ") : "") + "CH " + model.channelId
                                                        color: Theme.textMuted
                                                        font.pixelSize: 10
                                                        elide: Text.ElideRight
                                                        Layout.fillWidth: true
                                                    }
                                                }
                                            }

                                            TextField {
                                                id: savePathInput
                                                Layout.fillWidth: true
                                                Layout.minimumWidth: 180
                                                implicitHeight: 30
                                                color: Theme.textSecondary
                                                font.pixelSize: 11
                                                enabled: model.downloadEnabled && !downloadDialog.isAnyDownloading()
                                                selectByMouse: true
                                                palette.highlight: Theme.accent
                                                palette.highlightedText: Theme.textOnAccent
                                                onTextEdited: model.savePath = text

                                                Binding {
                                                    target: savePathInput
                                                    property: "text"
                                                    value: model.savePath
                                                    when: !savePathInput.activeFocus
                                                }

                                                background: Rectangle {
                                                    color: Theme.bgSidebar
                                                    radius: Compact.radius
                                                    border.color: savePathInput.activeFocus ? Theme.accent : Theme.border
                                                    border.width: savePathInput.activeFocus ? 1.5 : 1
                                                }
                                            }

                                            CctvButton {
                                                isSmall: true
                                                Layout.fillWidth: false
                                                Layout.preferredWidth: 32
                                                Layout.minimumWidth: 32
                                                Layout.maximumWidth: 32
                                                enabled: model.downloadEnabled && !downloadDialog.isAnyDownloading()
                                                iconSource: {
                                                    var colorStr = hovered ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconHover)
                                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z'></path></svg>"
                                                }
                                                onClicked: {
                                                    var p = model.savePath
                                                    activeCameraIndex = index
                                                    fileDialog.currentFile = p.indexOf("file://") === 0 ? p : Context.pathToUrl(p)
                                                    fileDialog.open()
                                                }
                                            }
                                        }

                                        // Divider above status/progress strip
                                        Rectangle {
                                            Layout.fillWidth: true
                                            height: 1
                                            color: Theme.borderSubtle
                                            visible: model.isDownloading || model.statusText !== ""
                                        }

                                        // Active downloading progress strip
                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 4
                                            visible: model.isDownloading

                                            RowLayout {
                                                Layout.fillWidth: true
                                                Text {
                                                    text: model.statusText
                                                    color: Theme.textSecondary
                                                    font.pixelSize: 11
                                                    elide: Text.ElideRight
                                                    Layout.fillWidth: true
                                                }
                                                Text {
                                                    text: model.progress + "%"
                                                    color: {
                                                        var c = model.slotColor ? model.slotColor : Theme.accent;
                                                        if (Theme.isDark && !Theme.isLightColor(c)) return Theme.accent;
                                                        if (!Theme.isDark && Theme.isLightColor(c)) return Theme.accent;
                                                        return c;
                                                    }
                                                    font.pixelSize: 11
                                                    font.bold: true
                                                }
                                            }

                                            ProgressBar {
                                                id: bar
                                                Layout.fillWidth: true
                                                implicitHeight: 7
                                                from: 0
                                                to: 100
                                                value: model.progress

                                                background: Rectangle {
                                                    implicitWidth: 200
                                                    implicitHeight: 7
                                                    color: Theme.bgSidebar
                                                    radius: 3.5
                                                }
                                                contentItem: Item {
                                                    implicitWidth: 200
                                                    implicitHeight: 7
                                                    Rectangle {
                                                        width: bar.visualPosition * parent.width
                                                        height: parent.height
                                                        radius: 3.5
                                                        color: model.slotColor || Theme.accent
                                                    }
                                                }
                                            }
                                        }

                                        // Finished / Error / Stopped status strip
                                        RowLayout {
                                            Layout.fillWidth: true
                                            spacing: 8
                                            visible: !model.isDownloading && model.statusText !== ""

                                            Rectangle {
                                                visible: !!model.downloadSuccess || !!model.downloadFailed
                                                implicitHeight: 18
                                                implicitWidth: statusPillLabel.implicitWidth + 12
                                                radius: 9
                                                color: model.downloadSuccess ? Theme.okTint : Theme.dangerTint
                                                border.color: model.downloadSuccess ? Theme.okBorder : Theme.dangerBorder
                                                border.width: 1
                                                Layout.alignment: Qt.AlignVCenter

                                                Text {
                                                    id: statusPillLabel
                                                    anchors.centerIn: parent
                                                    text: model.downloadSuccess ? "OK" : "!"
                                                    color: model.downloadSuccess ? Theme.ok : Theme.dangerHover
                                                    font.pixelSize: 10
                                                    font.bold: true
                                                }
                                            }

                                            Text {
                                                text: model.statusText
                                                color: model.downloadSuccess ? Theme.ok : (model.downloadFailed ? Theme.dangerHover : Theme.textSecondary)
                                                font.pixelSize: 11
                                                font.bold: !!model.downloadSuccess || !!model.downloadFailed
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                                Layout.alignment: Qt.AlignVCenter
                                            }

                                            CctvButton {
                                                text: qsTr("LNG_00024")
                                                isMini: true
                                                isCeladon: true
                                                visible: !!model.downloadSuccess
                                                onClicked: {
                                                    Context.openLocalFolder(model.savePath);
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
        }

        Platform.FileDialog {
            id: fileDialog
            title: "Zapisz jako"
            fileMode: Platform.FileDialog.SaveFile
            nameFilters: ["Filmy MP4 (*.mp4)", "Wszystkie pliki (*)"]
            defaultSuffix: "mp4"
            folder: {
                if (typeof rootWindow !== "undefined" && rootWindow.generalSettings && rootWindow.generalSettings.videoPath !== "") {
                    var vp = Context.sanitizePlatformPath(rootWindow.generalSettings.videoPath, Context.defaultMoviesPath());
                    Context.mkpath(vp);
                    return Context.pathToUrl(vp);
                }
                var defaultPath = Context.defaultMoviesPath();
                Context.mkpath(defaultPath);
                return Context.pathToUrl(defaultPath);
            }
            onAccepted: {
                var path = Context.urlToLocalFile(fileDialog.file.toString())
                if (activeCameraIndex >= 0 && activeCameraIndex < downloadModel.count) {
                    downloadModel.setProperty(activeCameraIndex, "savePath", path)
                }
            }
        }
    }

    footer: Rectangle {
        implicitHeight: 50
        color: Theme.bgWindow
        border.color: Theme.border
        border.width: 1
        radius: 8

        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 1
            height: 8
            color: Theme.bgWindow
        }

        Rectangle {
            anchors.top: parent.top
            width: parent.width
            height: 1
            color: Theme.border
        }

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 16
            anchors.rightMargin: 16
            spacing: 10

            Image {
                width: 15
                height: 15
                sourceSize: Qt.size(15, 15)
                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z'></path></svg>"
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: downloadDialog.enabledCount > 0
                      ? qsTr("LNG_00733").arg(downloadDialog.enabledCount).arg(downloadModel.count)
                      : qsTr("LNG_00734")
                color: Theme.textMuted
                font.pixelSize: 11
                elide: Text.ElideRight
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }

            CctvButton {
                text: qsTr("LNG_00023")
                onClicked: {
                    downloadDialog.close()
                }
            }

            CctvButton {
                id: primaryActionBtn
                text: downloadDialog.isAnyDownloading() ? qsTr("LNG_00022") : qsTr("LNG_00021")
                isPrimary: !downloadDialog.isAnyDownloading()
                iconSource: downloadDialog.isAnyDownloading()
                    ? "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconOnDanger) + "' stroke-width='2.4' stroke-linecap='round' stroke-linejoin='round'><rect x='6' y='6' width='12' height='12' rx='1'></rect></svg>"
                    : "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.textOnPrimary) + "' stroke-width='2.4' stroke-linecap='round' stroke-linejoin='round'><path d='M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4'></path><polyline points='7 10 12 15 17 10'></polyline><line x1='12' y1='15' x2='12' y2='3'></line></svg>"
                enabled: downloadDialog.isAnyDownloading() || downloadDialog.isAnyEnabled()
                topPadding: 0
                bottomPadding: 0
                contentItem: Item {
                    implicitWidth: primaryActionRow.implicitWidth
                    implicitHeight: primaryActionRow.implicitHeight
                    Row {
                        id: primaryActionRow
                        anchors.centerIn: parent
                        spacing: 6
                        Image {
                            source: primaryActionBtn.iconSource
                            width: Theme.iconSizeMd
                            height: Theme.iconSizeMd
                            sourceSize: Qt.size(width * 2, height * 2)
                            smooth: true
                            mipmap: true
                            fillMode: Image.PreserveAspectFit
                            anchors.verticalCenter: parent.verticalCenter
                        }
                        Text {
                            text: primaryActionBtn.text
                            font.bold: true
                            font.pixelSize: Theme.fontSizeMd
                            color: downloadDialog.isAnyDownloading() ? Theme.textOnDanger : Theme.textOnPrimary
                            verticalAlignment: Text.AlignVCenter
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }
                background: Rectangle {
                    color: downloadDialog.isAnyDownloading()
                        ? (primaryActionBtn.pressed ? Theme.dangerDeep : (primaryActionBtn.hovered ? Theme.dangerHover : Theme.dangerBase))
                        : (primaryActionBtn.pressed ? Theme.primaryPressed : (primaryActionBtn.hovered ? Theme.primaryHover : Theme.primary))
                    radius: primaryActionBtn.cornerRadius >= 0
                        ? primaryActionBtn.cornerRadius
                        : (Theme.buttonRadius >= 0 ? Theme.buttonRadius : height / 2)
                    border.color: downloadDialog.isAnyDownloading()
                        ? (primaryActionBtn.hovered ? Theme.dangerHover : Theme.dangerBorder)
                        : (primaryActionBtn.hovered ? Theme.primaryHighlight : Theme.primary)
                    border.width: 1
                    opacity: primaryActionBtn.enabled ? 1.0 : 0.45
                }
                onClicked: {
                    if (downloadDialog.isAnyDownloading()) {
                        downloadDialog.stopAllDownloads()
                    } else {
                        if (!downloadDialog.validateAllFields()) {
                            return
                        }

                        downloadStarted()

                        var startDt = downloadDialog.getStartDateTime()
                        var endDt = downloadDialog.getEndDateTime()

                        for (var i = 0; i < cameraRepeater.count; i++) {
                            var modelItem = downloadModel.get(i)
                            if (modelItem.downloadEnabled) {
                                var delegateItem = cameraRepeater.itemAt(i)
                                if (delegateItem) {
                                     var recStreamKey = (typeof rootWindow !== "undefined" && rootWindow && rootWindow.getRecorderStreamKey)
                                         ? rootWindow.getRecorderStreamKey(modelItem.ip) : "";
                                     var recInfo = {
                                         "ip": modelItem.ip,
                                         "port": modelItem.port,
                                         "username": modelItem.username,
                                         "password": modelItem.password,
                                         "streamKey": recStreamKey
                                     }
                                     var path = modelItem.savePath;
                                     var dirPath = path.substring(0, Math.max(path.lastIndexOf("/"), path.lastIndexOf("\\")));
                                     if (dirPath !== "") {
                                         Context.mkpath(dirPath);
                                     }
                                     var camOffsetMs = (typeof rootWindow !== "undefined" && rootWindow && rootWindow.recorderClockOffsetCache &&
                                                        rootWindow.recorderClockOffsetCache[modelItem.ip] !== undefined)
                                         ? rootWindow.recorderClockOffsetCache[modelItem.ip] : 0;
                                     var camStartDt = new Date(startDt.getTime() - camOffsetMs);
                                     var camEndDt = new Date(endDt.getTime() - camOffsetMs);
                                     delegateItem.startRowDownload(recInfo, camStartDt, camEndDt)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
