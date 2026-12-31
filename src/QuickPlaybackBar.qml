import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Themes 1.0

// Floating, vertically draggable 30-minute Quick Playback controls bar extracted from Player.qml.
Rectangle {
    id: bar

    property bool isQuickPlayback: false
    property bool isFullScreen: false
    property bool isHikvision: false
    property string recorderIp: ""
    property var activationTime: null
    property int offsetSec: 1740
    property int speed: 1
    property bool isPaused: false
    property real barBottomRatio: 0
    property bool timeInputHasError: false
    property string timeInputErrorText: ""
    property var segments: []
    property var motionSegments: []
    property bool showMotionBar: true
    property string motionStatus: "idle"
    property bool motionUnavailable: false
    property bool motionFailed: false
    property bool showMotionLane: false
    property bool scrubPreview: true
    property double clockOffsetMs: 0

    readonly property bool isDraggingSlider: qpSlider.pressed
    readonly property real timelineWidth: qpSlider.width
    readonly property real edgeMargin: 2
    readonly property real maxTravel: Math.max(0, (parent ? parent.height : 0) - height - edgeMargin * 2)

    signal togglePauseRequested()
    signal dragStartRequested()
    signal seekRequested(double uiTimeMs, int offsetSec)
    signal scrubRequested(int offsetSec)
    signal seekTimeTextRequested(string rawText)
    signal clearTimeErrorRequested()
    signal barBottomRatioUpdated(real ratio)
    signal toggleMotionRequested()
    signal openArchiveRequested()
    signal openDownloadRequested()
    signal cycleSpeedRequested()
    signal closeRequested()
    signal viewportFocusRequested()

    function requestTimelinePaint() {
        qpTimelineCanvas.requestPaint();
    }

    function formatTime(date) {
        if (!date) return "--:--:--";
        return Qt.formatTime(date, "HH:mm:ss");
    }

    function formatRelativeTime(offsetSeconds) {
        var diff = 1800 - offsetSeconds;
        if (diff === 0) return "now";
        var m = Math.floor(diff / 60);
        var s = diff % 60;
        return "-" + (m < 10 ? "0" + m : m) + ":" + (s < 10 ? "0" + s : s);
    }

    x: edgeMargin
    width: Math.max(0, (parent ? parent.width : 0) - edgeMargin * 2)
    height: bar.showMotionLane ? 51 : 48
    y: Math.max(edgeMargin, Math.min((parent ? parent.height : 0) - height - edgeMargin,
                                     edgeMargin + maxTravel * (1 - bar.barBottomRatio)))
    radius: 7
    color: Theme.rgba(Theme.osdActionBarBgBase, bar.isFullScreen ? 0.88 : 0.82)
    border.color: (qpHandleDragArea.pressed || qpPanelDragArea.pressed) ? Theme.osdAccent : Theme.osdBorder
    border.width: 1
    visible: bar.isQuickPlayback

    MouseArea {
        id: qpPanelDragArea
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        property real grabOffsetY: 0
        onPressed: {
            mouse.accepted = true;
            var p = mapToItem(bar.parent, mouse.x, mouse.y);
            grabOffsetY = p.y - bar.y;
        }
        onPositionChanged: {
            if (!pressed || bar.maxTravel <= 0) return;
            var p = mapToItem(bar.parent, mouse.x, mouse.y);
            var desiredY = p.y - grabOffsetY;
            var ratio = 1 - ((desiredY - bar.edgeMargin) / bar.maxTravel);
            bar.barBottomRatioUpdated(Math.max(0, Math.min(1, ratio)));
        }
        onReleased: mouse.accepted = true
        onDoubleClicked: {
            mouse.accepted = true;
            bar.barBottomRatioUpdated(0);
        }
    }

    Slider {
        id: qpSlider
        anchors {
            left: parent.left
            right: parent.right
            top: parent.top
            leftMargin: 1
            rightMargin: 1
            topMargin: 1
        }
        height: bar.showMotionLane ? 21 : 18
        from: 0
        to: 1800
        stepSize: 1
        focusPolicy: Qt.NoFocus
        padding: 0
        leftPadding: 0
        rightPadding: 0
        topPadding: 0
        bottomPadding: 0
        leftInset: 0
        rightInset: 0
        topInset: 0
        bottomInset: 0

        Component.onCompleted: value = bar.offsetSec
        Connections {
            target: bar
            function onOffsetSecChanged() {
                if (!qpSlider.pressed) {
                    qpSlider.value = bar.offsetSec;
                }
            }
            function onIsQuickPlaybackChanged() {
                qpSlider.value = bar.offsetSec;
            }
        }

        onPressedChanged: {
            if (pressed) {
                bar.dragStartRequested();
                if (bar.scrubPreview) {
                    var pressedSec = Math.round(value);
                    bar.scrubRequested(pressedSec);
                }
            } else {
                var releasedSec = Math.round(value);
                if (bar.activationTime) {
                    var uiSeekMs = bar.activationTime.getTime() - (1800 - releasedSec) * 1000;
                    bar.seekRequested(uiSeekMs, releasedSec);
                }
            }
        }
        onMoved: {
            if (pressed) {
                bar.scrubRequested(Math.round(value));
            }
        }

        background: Rectangle {
            anchors.fill: parent
            radius: 6
            color: Theme.rgba(Theme.osdBgStrong, 0.85)

            // Square off the lower half where the timeline meets the controls row
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 6
                color: Theme.rgba(Theme.osdBgStrong, 0.85)
            }

            Canvas {
                id: qpTimelineCanvas
                anchors.fill: parent
                onPaint: {
                    var ctx = getContext("2d");
                    ctx.clearRect(0, 0, width, height);

                    var clockOffsetMs = bar.clockOffsetMs;
                    var showMotionLane = bar.showMotionLane;
                    var motionLaneH = showMotionLane ? 2 : 0;
                    var recTopY = showMotionLane ? 3 : 0;
                    var recH = Math.max(1, height - recTopY);

                    // 0. Dedicated motion detection lane above the recording bar (matches Archive: 2 px, Theme.timelineMotionBar)
                    if (showMotionLane) {
                        ctx.fillStyle = Theme.rgba(Theme.osdBgStrong, 0.94);
                        ctx.fillRect(0, 0, width, motionLaneH);
                        ctx.fillStyle = Theme.rgba(Theme.osdText, 0.14);
                        ctx.fillRect(0, motionLaneH, width, 1);

                        if (bar.activationTime && bar.motionSegments.length > 0) {
                            var mWindowStartMs = bar.activationTime.getTime() - 1800000;
                            var mWindowEndMs = bar.activationTime.getTime();
                            ctx.fillStyle = Theme.svgHex(Theme.timelineMotionBar);
                            for (var mk = 0; mk < bar.motionSegments.length; mk++) {
                                var mSeg = bar.motionSegments[mk];
                                if (!mSeg) continue;
                                var mSegStartMs = Math.max(mWindowStartMs, mSeg.startTime + clockOffsetMs);
                                var mSegEndMs = Math.min(mWindowEndMs, mSeg.endTime + clockOffsetMs);
                                if (mSegStartMs < mSegEndMs) {
                                    var mx1 = ((mSegStartMs - mWindowStartMs) / 1800000) * width;
                                    var mw = Math.max(1.5, ((mSegEndMs - mSegStartMs) / 1800000) * width);
                                    ctx.fillRect(mx1, 0, Math.min(width - mx1, mw), motionLaneH);
                                }
                            }
                        }
                    }

                    // 1. Availability segments
                    ctx.fillStyle = Theme.rgba(Theme.osdAccent, bar.isFullScreen ? 0.55 : 0.45);
                    for (var k = 0; k < bar.segments.length; k++) {
                        var seg = bar.segments[k];
                        if (!seg) continue;
                        var windowStartMs = bar.activationTime ? (bar.activationTime.getTime() - 1800000) : 0;
                        var windowEndMs = bar.activationTime ? bar.activationTime.getTime() : 0;
                        var segStartMs = Math.max(windowStartMs, seg.startTime + clockOffsetMs);
                        var segEndMs = Math.min(windowEndMs, seg.endTime + clockOffsetMs);
                        if (segStartMs < segEndMs && bar.activationTime) {
                            var x1 = ((segStartMs - windowStartMs) / 1800000) * width;
                            var w = ((segEndMs - segStartMs) / 1800000) * width;
                            ctx.fillRect(x1, recTopY, w, recH);
                        }
                    }

                    // 2. Timeline ticks & minute scale
                    var tWindowStartMs = bar.activationTime ? (bar.activationTime.getTime() - 1800000) : 0;
                    var tWindowEndMs = bar.activationTime ? bar.activationTime.getTime() : 0;
                    var startMinMs = Math.ceil(tWindowStartMs / 60000) * 60000;
                    var endMinMs = Math.floor(tWindowEndMs / 60000) * 60000;

                    for (var mMs = startMinMs; mMs <= endMinMs; mMs += 60000) {
                        var tx = ((mMs - tWindowStartMs) / 1800000) * width;
                        var d = new Date(mMs);
                        var isFiveMin = (d.getMinutes() % 5 === 0);

                        ctx.fillStyle = isFiveMin ? Theme.svgHex(Theme.osdText) : "rgba(255, 255, 255, 0.5)";
                        var tickHeight = isFiveMin ? 6 : 3;
                        ctx.fillRect(tx, height - tickHeight, 1, tickHeight);

                        if (isFiveMin) {
                            var displayH = d.getHours();
                            var displayM = d.getMinutes();
                            var timeStr = (displayH < 10 ? "0" : "") + displayH + ":" + (displayM < 10 ? "0" : "") + displayM;

                            ctx.font = "bold 9px sans-serif";
                            ctx.fillStyle = "#000000";
                            ctx.fillText(timeStr, tx - 12 + 1, height - 8 + 1);
                            ctx.fillStyle = Theme.svgHex(Theme.osdText);
                            ctx.fillText(timeStr, tx - 12, height - 8);
                        }
                    }
                }

                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()

                Connections {
                    target: Theme
                    function onCurrentThemeIdChanged() { qpTimelineCanvas.requestPaint(); }
                }

                Connections {
                    target: bar
                    function onSegmentsChanged() { qpTimelineCanvas.requestPaint(); }
                    function onMotionSegmentsChanged() { qpTimelineCanvas.requestPaint(); }
                    function onMotionStatusChanged() { qpTimelineCanvas.requestPaint(); }
                    function onShowMotionBarChanged() { qpTimelineCanvas.requestPaint(); }
                    function onShowMotionLaneChanged() { qpTimelineCanvas.requestPaint(); }
                    function onActivationTimeChanged() { qpTimelineCanvas.requestPaint(); }
                    function onClockOffsetMsChanged() {
                        if (bar.isQuickPlayback) qpTimelineCanvas.requestPaint();
                    }
                }
            }

            Rectangle {
                width: qpSlider.visualPosition * parent.width
                height: parent.height
                color: Theme.osdAccent
                opacity: 0.1
            }
        }

        handle: Rectangle {
            x: qpSlider.leftPadding + qpSlider.visualPosition * qpSlider.availableWidth - width / 2
            y: qpSlider.topPadding
            implicitWidth: 2
            implicitHeight: qpSlider.height
            color: Theme.osdDanger
        }
    }

    RowLayout {
        id: qpButtonsRow
        anchors {
            left: parent.left
            right: parent.right
            bottom: parent.bottom
            leftMargin: 8
            rightMargin: 8
            bottomMargin: 3
        }
        height: 24
        spacing: 6

        CctvButton {
            id: qpPlayPauseBtn
            focusPolicy: Qt.NoFocus
            isMini: true
            isTransparent: true
            iconSource: {
                var colorStr = Theme.svg(qpPlayPauseBtn.hovered ? Theme.osdAccent : Theme.osdText);
                if (bar.isPaused) {
                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + colorStr + "' stroke='none'><polygon points='8 5 19 12 8 19 8 5'></polygon></svg>";
                } else {
                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + colorStr + "' stroke='none'><rect x='6' y='4' width='4' height='16' rx='1'></rect><rect x='14' y='4' width='4' height='16' rx='1'></rect></svg>";
                }
            }
            background: Rectangle {
                color: qpPlayPauseBtn.pressed ? Theme.rgba(Theme.osdText, 0.22) : (qpPlayPauseBtn.hovered ? Theme.rgba(Theme.osdText, 0.14) : "transparent")
                radius: height / 2
                border.color: qpPlayPauseBtn.hovered ? Theme.osdAccent : Theme.rgba(Theme.osdText, 0.22)
                border.width: 1
            }
            onClicked: bar.togglePauseRequested()
            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: hovered
            ToolTip.text: bar.isPaused ? qsTranslate("Player", "LNG_00128") : qsTranslate("Player", "LNG_00129")
        }

        TextField {
            id: qpTimeInput
            Layout.preferredWidth: 66
            Layout.minimumWidth: 58
            Layout.preferredHeight: 20
            visible: parent.width > 220
            selectByMouse: true
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            leftPadding: 4
            rightPadding: 4
            topPadding: 0
            bottomPadding: 0
            font.pixelSize: 10
            font.bold: true
            color: bar.timeInputHasError ? Theme.osdDanger : Theme.osdText
            placeholderText: "HH:mm:ss"
            text: "--:--:--"
            function syncFromPlayhead() {
                if (!activeFocus) {
                    text = bar.activationTime
                        ? bar.formatTime(new Date(bar.activationTime.getTime() - (1800 - bar.offsetSec) * 1000))
                        : "--:--:--";
                }
            }
            Component.onCompleted: syncFromPlayhead()
            Connections {
                target: bar
                function onOffsetSecChanged() { qpTimeInput.syncFromPlayhead(); }
                function onActivationTimeChanged() { qpTimeInput.syncFromPlayhead(); }
            }
            background: Rectangle {
                color: qpTimeInput.activeFocus ? Theme.rgba(Theme.osdBgStrong, 0.96) : Theme.rgba(Theme.osdBgStrong, 0.65)
                radius: 4
                border.color: bar.timeInputHasError ? Theme.osdDanger : (qpTimeInput.activeFocus ? Theme.osdAccent : Theme.rgba(Theme.osdText, 0.28))
                border.width: 1
            }
            onActiveFocusChanged: {
                if (!activeFocus) {
                    bar.clearTimeErrorRequested();
                    qpTimeInput.syncFromPlayhead();
                }
            }
            onTextEdited: {
                if (bar.timeInputHasError) {
                    bar.clearTimeErrorRequested();
                }
            }
            onAccepted: {
                bar.seekTimeTextRequested(text);
                if (!bar.timeInputHasError) {
                    focus = false;
                    bar.viewportFocusRequested();
                    qpTimeInput.syncFromPlayhead();
                }
            }
            Keys.onEscapePressed: {
                bar.clearTimeErrorRequested();
                focus = false;
                bar.viewportFocusRequested();
                qpTimeInput.syncFromPlayhead();
            }
            ToolTip.delay: bar.timeInputHasError ? 0 : Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: hovered || (activeFocus && bar.timeInputHasError)
            ToolTip.text: {
                if (bar.timeInputHasError && bar.timeInputErrorText !== "") {
                    return bar.timeInputErrorText;
                }
                if (!bar.activationTime) return qsTranslate("Player", "LNG_01202");
                var wEnd = bar.activationTime;
                var wStart = new Date(wEnd.getTime() - 1800000);
                return qsTranslate("Player", "LNG_01204").arg(bar.formatTime(wStart)).arg(bar.formatTime(wEnd));
            }
        }

        Text {
            id: qpTimeDisplay
            color: Theme.osdTextMuted
            font.pixelSize: 10
            font.bold: true
            visible: parent.width > 300
            text: bar.activationTime ? ("(" + bar.formatRelativeTime(bar.offsetSec) + ")") : ""
        }

        Item { Layout.fillWidth: true }

        Rectangle {
            id: qpDragHandle
            Layout.preferredWidth: 44
            Layout.minimumWidth: 30
            Layout.preferredHeight: 18
            radius: 9
            color: qpHandleDragArea.pressed
                ? Theme.rgba(Theme.osdAccent, 0.25)
                : (qpHandleDragArea.containsMouse ? Theme.rgba(Theme.osdText, 0.16) : Theme.rgba(Theme.osdText, 0.08))
            border.color: (qpHandleDragArea.pressed || qpHandleDragArea.containsMouse)
                ? Theme.osdAccent
                : Theme.rgba(Theme.osdText, 0.20)
            border.width: 1

            Image {
                anchors.centerIn: parent
                width: 18
                height: 12
                sourceSize: Qt.size(36, 24)
                fillMode: Image.PreserveAspectFit
                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 12' fill='" +
                        Theme.svg((qpHandleDragArea.pressed || qpHandleDragArea.containsMouse) ? Theme.osdAccent : Theme.osdText) +
                        "'><circle cx='5' cy='3.5' r='1.5'></circle><circle cx='12' cy='3.5' r='1.5'></circle><circle cx='19' cy='3.5' r='1.5'></circle><circle cx='5' cy='8.5' r='1.5'></circle><circle cx='12' cy='8.5' r='1.5'></circle><circle cx='19' cy='8.5' r='1.5'></circle></svg>"
            }

            MouseArea {
                id: qpHandleDragArea
                anchors.fill: parent
                hoverEnabled: true
                preventStealing: true
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                property real grabOffsetY: 0
                onPressed: {
                    mouse.accepted = true;
                    var p = mapToItem(bar.parent, mouse.x, mouse.y);
                    grabOffsetY = p.y - bar.y;
                }
                onPositionChanged: {
                    if (!pressed || bar.maxTravel <= 0) return;
                    var p = mapToItem(bar.parent, mouse.x, mouse.y);
                    var desiredY = p.y - grabOffsetY;
                    var ratio = 1 - ((desiredY - bar.edgeMargin) / bar.maxTravel);
                    bar.barBottomRatioUpdated(Math.max(0, Math.min(1, ratio)));
                }
                onReleased: mouse.accepted = true
                onDoubleClicked: {
                    mouse.accepted = true;
                    bar.barBottomRatioUpdated(0);
                }
            }

            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: qpHandleDragArea.containsMouse && !qpHandleDragArea.pressed
            ToolTip.text: qsTranslate("Player", "LNG_01209")
        }

        Item { Layout.fillWidth: true }

        CctvButton {
            id: qpMotionBtn
            focusPolicy: Qt.NoFocus
            isMini: true
            isTransparent: true
            visible: bar.isHikvision && bar.recorderIp !== ""
            opacity: bar.motionUnavailable ? 0.65 : (bar.motionStatus === "loading" ? 0.75 : 1.0)
            readonly property bool showSlash: bar.motionUnavailable || bar.motionFailed || !bar.showMotionBar
            iconSource: {
                var isActive = !bar.motionUnavailable && !bar.motionFailed && bar.showMotionBar;
                var colorStr = bar.motionUnavailable
                    ? Theme.svg(Theme.osdTextMuted)
                    : (qpMotionBtn.hovered
                        ? Theme.svg(Theme.osdAccent)
                        : (isActive ? Theme.svg(Theme.timelineMotionBar) : Theme.svg(Theme.osdTextMuted)));
                var slashSvg = qpMotionBtn.showSlash
                    ? "<line x1='3' y1='3' x2='21' y2='21' stroke='" + colorStr + "' stroke-width='2.2'></line>"
                    : "";
                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='5' r='2'></circle><path d='m9 20 2-6 3 2 2 4'></path><path d='M7 11l4-2 3 2 3-2'></path><path d='M3 7c1-1.5 2.5-1.5 3.5 0'></path><path d='M17.5 7c1-1.5 2.5-1.5 3.5 0'></path>" + slashSvg + "</svg>";
            }
            background: Rectangle {
                readonly property bool isActive: !bar.motionUnavailable && !bar.motionFailed && bar.showMotionBar
                color: bar.motionUnavailable
                    ? "transparent"
                    : (qpMotionBtn.pressed
                        ? Theme.rgba(Theme.timelineMotionBar, 0.24)
                        : (qpMotionBtn.hovered
                            ? Theme.rgba(Theme.osdText, 0.14)
                            : (isActive ? Theme.rgba(Theme.timelineMotionBar, 0.14) : "transparent")))
                radius: height / 2
                border.color: bar.motionUnavailable
                    ? Theme.rgba(Theme.osdText, 0.16)
                    : (qpMotionBtn.hovered
                        ? Theme.osdAccent
                        : (isActive ? Theme.rgba(Theme.timelineMotionBar, 0.55) : Theme.rgba(Theme.osdText, 0.22)))
                border.width: 1
            }
            onClicked: bar.toggleMotionRequested()
            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: hovered
            ToolTip.text: {
                if (bar.motionStatus === "disabled") return qsTranslate("AuxiliaryLimitWarning", "LNG_01219");
                if (bar.motionStatus === "unsupported") return qsTranslate("AuxiliaryLimitWarning", "LNG_01220");
                if (bar.motionStatus === "failed") return qsTranslate("AuxiliaryLimitWarning", "LNG_01221");
                if (bar.motionStatus === "loading") return qsTranslate("AuxiliaryLimitWarning", "LNG_01222");
                return bar.showMotionBar ? qsTranslate("PlaybackWindow", "LNG_00736") : qsTranslate("PlaybackWindow", "LNG_00737");
            }
        }

        CctvButton {
            id: qpOpenArchiveBtn
            focusPolicy: Qt.NoFocus
            isMini: true
            isTransparent: true
            visible: bar.isHikvision && bar.recorderIp !== ""
            iconSource: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(qpOpenArchiveBtn.hovered ? Theme.osdAccent : Theme.osdText) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='3' y='3' width='18' height='18' rx='2'></rect><polygon points='10 8 16 12 10 16 10 8'></polygon></svg>"
            background: Rectangle {
                color: qpOpenArchiveBtn.pressed ? Theme.rgba(Theme.osdText, 0.22) : (qpOpenArchiveBtn.hovered ? Theme.rgba(Theme.osdText, 0.14) : "transparent")
                radius: height / 2
                border.color: qpOpenArchiveBtn.hovered ? Theme.osdAccent : Theme.rgba(Theme.osdText, 0.22)
                border.width: 1
            }
            onClicked: bar.openArchiveRequested()
            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: hovered
            ToolTip.text: qsTranslate("Player", "LNG_01200")
        }

        CctvButton {
            id: qpDownloadBtn
            focusPolicy: Qt.NoFocus
            isMini: true
            isTransparent: true
            visible: bar.isHikvision && bar.recorderIp !== ""
            iconSource: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(qpDownloadBtn.hovered ? Theme.osdAccent : Theme.osdText) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4'></path><polyline points='7 10 12 15 17 10'></polyline><line x1='12' y1='15' x2='12' y2='3'></line></svg>"
            background: Rectangle {
                color: qpDownloadBtn.pressed ? Theme.rgba(Theme.osdText, 0.22) : (qpDownloadBtn.hovered ? Theme.rgba(Theme.osdText, 0.14) : "transparent")
                radius: height / 2
                border.color: qpDownloadBtn.hovered ? Theme.osdAccent : Theme.rgba(Theme.osdText, 0.22)
                border.width: 1
            }
            onClicked: bar.openDownloadRequested()
            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: hovered
            ToolTip.text: qsTranslate("Player", "LNG_01201")
        }

        CctvButton {
            id: qpSpeedBtn
            focusPolicy: Qt.NoFocus
            text: bar.speed + "x"
            isMini: true
            isTransparent: true
            contentItem: Text {
                text: qpSpeedBtn.text
                color: qpSpeedBtn.hovered ? Theme.osdAccent : Theme.osdText
                font.bold: true
                font.pixelSize: Theme.fontSizeXs
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                color: qpSpeedBtn.pressed ? Theme.rgba(Theme.osdText, 0.22) : (qpSpeedBtn.hovered ? Theme.rgba(Theme.osdText, 0.14) : "transparent")
                radius: height / 2
                border.color: qpSpeedBtn.hovered ? Theme.osdAccent : Theme.rgba(Theme.osdText, 0.22)
                border.width: 1
            }
            onClicked: bar.cycleSpeedRequested()
            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: hovered
            ToolTip.text: qsTranslate("Player", "LNG_00188")
        }

        CctvButton {
            id: qpCloseBtn
            focusPolicy: Qt.NoFocus
            isMini: true
            isTransparent: false
            iconSource: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconOnDanger) + "' stroke-width='2.4' stroke-linecap='round' stroke-linejoin='round'><line x1='18' y1='6' x2='6' y2='18'></line><line x1='6' y1='6' x2='18' y2='18'></line></svg>"
            background: Rectangle {
                color: qpCloseBtn.pressed
                    ? Theme.rgba(Theme.osdDanger, 0.96)
                    : (qpCloseBtn.hovered ? Theme.rgba(Theme.osdDanger, 0.92) : Theme.rgba(Theme.osdDanger, 0.78))
                radius: height / 2
                border.color: qpCloseBtn.hovered ? Theme.osdText : Theme.osdDanger
                border.width: 1
            }
            onClicked: bar.closeRequested()
            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: hovered
            ToolTip.text: qsTranslate("Player", "LNG_00187")
        }
    }
}
