import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Themes 1.0

// One recorder card on the Recorders page: status, thumbnails of enabled cameras, and actions.
Item {
    id: root

    property var recorder: ({})
    property int position: 0
    property int count: 1
    property bool signedIn: false
    property var status: null            // entry of NvrStatusManager.checkedRecorders, or null
    property var thumbnailProgress: null // { completed, total, percent } while thumbnails are being generated
    property bool canCreateView: false
    property Item dragWrapper: null
    property bool isBeingDragged: false
    property real dragOffsetY: 0
    property bool animateDragOffset: false
    property bool thumbnailsCollapsed: false
    property bool collapseAnimReady: false

    signal openView()
    signal openCameraList()
    signal openWebPage()
    signal edit()
    signal createView()
    signal togglePtz()
    signal toggleThumbnails()
    signal move(int offset)
    signal removeRequested()
    signal dragStarted(real cardTopY, real pointerY)
    signal dragMoved(real pointerY)
    signal dragFinished()
    signal dragCanceled()

    Component.onCompleted: Qt.callLater(function() { root.collapseAnimReady = true; })

    readonly property var cameras: {
        var list = (recorder && recorder.cameras) ? recorder.cameras : [];
        var out = [];
        for (var i = 0; i < list.length; ++i) {
            if (list[i] && list[i].disabled !== true) {
                out.push(list[i]);
            }
        }
        return out;
    }
    readonly property bool encrypted: String((recorder && recorder.streamKey) ? recorder.streamKey : "").trim() !== ""
    readonly property bool hasProblem: !!(status && status.hasError)
    readonly property real innerWidth: Math.max(80, width - Theme.settingsRecorderCardPadX * 2)
    readonly property int tileColumns: Math.max(2, Math.floor((Math.max(280, innerWidth) + 4) / 144))
    readonly property int shownTiles: cameras.length <= tileColumns * 2 ? cameras.length : tileColumns * 2 - 1

    implicitHeight: body.implicitHeight + Theme.settingsRecorderCardPadY * 2 + (Theme.settingsRecorderCardFramed ? 0 : 4)
    height: implicitHeight
    opacity: isBeingDragged ? 0.96 : 1.0
    z: isBeingDragged ? 100 : 1

    transform: Translate {
        y: root.dragOffsetY
        Behavior on y {
            enabled: root.animateDragOffset
            NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: Theme.settingsRecorderCardFramed || root.isBeingDragged
        color: root.isBeingDragged ? Theme.bgSurface : Theme.bgPanel
        border.color: root.isBeingDragged ? Theme.accent : Theme.borderCard
        border.width: root.isBeingDragged ? 1.5 : 1
        radius: Theme.settingsCardRadius
    }

    Rectangle {
        visible: !Theme.settingsRecorderCardFramed && !root.isBeingDragged
        width: parent.width
        height: 1
        color: Theme.borderDivider
    }

    ColumnLayout {
        id: body
        x: Theme.settingsRecorderCardPadX
        y: Theme.settingsRecorderCardPadY
        width: Math.max(0, parent.width - Theme.settingsRecorderCardPadX * 2)
        spacing: 0

        // Header: drag grip + recorder name + IP on left, [View] [Edit] [•••] on right
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Item {
                id: dragGripHandle
                visible: root.count > 1
                Layout.preferredWidth: 24
                Layout.preferredHeight: 32
                Layout.alignment: Qt.AlignVCenter

                Image {
                    anchors.centerIn: parent
                    width: 14
                    height: 14
                    sourceSize: Qt.size(28, 28)
                    smooth: true
                    mipmap: true
                    fillMode: Image.PreserveAspectFit
                    source: {
                        var c = (dragGripMouse.containsMouse || root.isBeingDragged) ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.textMuted);
                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + c + "'>" +
                               "<circle cx='9' cy='5' r='1.8'/><circle cx='15' cy='5' r='1.8'/>" +
                               "<circle cx='9' cy='12' r='1.8'/><circle cx='15' cy='12' r='1.8'/>" +
                               "<circle cx='9' cy='19' r='1.8'/><circle cx='15' cy='19' r='1.8'/></svg>";
                    }
                }

                MouseArea {
                    id: dragGripMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    preventStealing: true
                    cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                    onPressed: {
                        if (!root.dragWrapper) return;
                        var ptrPt = dragGripMouse.mapToItem(root.dragWrapper, mouse.x, mouse.y);
                        root.dragStarted(root.y, ptrPt.y);
                    }
                    onPositionChanged: {
                        if (!pressed || !root.dragWrapper) return;
                        var ptrPt = dragGripMouse.mapToItem(root.dragWrapper, mouse.x, mouse.y);
                        root.dragMoved(ptrPt.y);
                    }
                    onReleased: root.dragFinished()
                    onCanceled: root.dragCanceled()

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: dragGripMouse.containsMouse && !root.isBeingDragged
                    ToolTip.text: qsTr("LNG_00631")
                }
            }

            ColumnLayout {
                spacing: 2
                Layout.fillWidth: true

                Text {
                    text: (root.recorder && root.recorder.name && String(root.recorder.name).trim() !== "")
                        ? root.recorder.name
                        : (root.recorder ? (root.recorder.ip || "") : "")
                    color: Theme.settingsSectionTitleColor
                    font.pixelSize: Math.max(14, Theme.settingsSectionTitleSize)
                    font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
                Text {
                    visible: !!(root.recorder && root.recorder.name && String(root.recorder.name).trim() !== "")
                    text: root.recorder ? (root.recorder.ip || "") : ""
                    color: Theme.textMuted
                    font.pixelSize: Theme.settingsHintFontSize
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }
            }

            SettingsButton {
                id: viewBtn
                variant: Theme.settingsRecorderViewBtnVariant
                size: "sm"
                text: qsTr("LNG_01135")
                enabled: root.cameras.length > 0
                Layout.alignment: Qt.AlignTop
                onClicked: root.openView()
            }

            SettingsButton {
                id: editBtn
                variant: "secondary"
                size: "sm"
                text: qsTr("LNG_01136")
                Layout.alignment: Qt.AlignTop
                onClicked: root.edit()
            }

            Button {
                id: toggleThumbsBtn
                visible: root.cameras.length > 0
                padding: 0
                implicitWidth: Math.max(30, Theme.controlHeight - 2)
                implicitHeight: Math.max(30, Theme.controlHeight - 2)
                Layout.alignment: Qt.AlignTop
                hoverEnabled: true

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        sourceSize: Qt.size(32, 32)
                        smooth: true
                        mipmap: true
                        fillMode: Image.PreserveAspectFit
                        rotation: root.thumbnailsCollapsed ? 0 : 180
                        Behavior on rotation {
                            enabled: root.collapseAnimReady
                            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                        }
                        source: {
                            var c = Theme.svg(toggleThumbsBtn.hovered ? Theme.textPrimary : Theme.textMuted);
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2.1' stroke-linecap='round' stroke-linejoin='round'><polyline points='6 9 12 15 18 9'/></svg>";
                        }
                    }
                }
                background: Rectangle {
                    radius: Theme.radiusMd
                    color: toggleThumbsBtn.pressed ? Theme.bgPressed : (toggleThumbsBtn.hovered ? Theme.bgHover : (Theme.settingsRecorderMoreBtnFramed ? Theme.bgSurface : "transparent"))
                    border.color: toggleThumbsBtn.hovered ? Theme.borderHover : (Theme.settingsRecorderMoreBtnFramed ? Theme.border : "transparent")
                    border.width: Theme.settingsRecorderMoreBtnFramed ? 1 : 0
                }
                onClicked: root.toggleThumbnails()

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: toggleThumbsBtn.hovered
                ToolTip.text: root.thumbnailsCollapsed ? qsTr("LNG_01160") : qsTr("LNG_01159")
            }

            Button {
                id: moreBtn
                padding: 0
                implicitWidth: Math.max(30, Theme.controlHeight - 2)
                implicitHeight: Math.max(30, Theme.controlHeight - 2)
                Layout.alignment: Qt.AlignTop
                hoverEnabled: true

                contentItem: Item {
                    Image {
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        sourceSize: Qt.size(32, 32)
                        smooth: true
                        mipmap: true
                        fillMode: Image.PreserveAspectFit
                        source: {
                            var c = Theme.svg(moreMenu.visible ? Theme.accent : (moreBtn.hovered ? Theme.textPrimary : Theme.textMuted));
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + c + "'><circle cx='5' cy='12' r='1.8'/><circle cx='12' cy='12' r='1.8'/><circle cx='19' cy='12' r='1.8'/></svg>";
                        }
                    }
                }
                background: Rectangle {
                    radius: Theme.radiusMd
                    color: moreMenu.visible ? Theme.bgSelected : (moreBtn.pressed ? Theme.bgPressed : (moreBtn.hovered ? Theme.bgHover : (Theme.settingsRecorderMoreBtnFramed ? Theme.bgSurface : "transparent")))
                    border.color: moreMenu.visible ? Theme.accent : (moreBtn.hovered ? Theme.borderHover : (Theme.settingsRecorderMoreBtnFramed ? Theme.border : "transparent"))
                    border.width: (moreMenu.visible || Theme.settingsRecorderMoreBtnFramed) ? 1 : 0
                }
                onClicked: {
                    if (moreMenu.visible) {
                        moreMenu.close();
                    } else if (Date.now() - moreMenu.lastClosedMs > 200) {
                        moreMenu.updatePosition();
                        moreMenu.open();
                    }
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: moreBtn.hovered && !moreMenu.visible
                ToolTip.text: qsTr("LNG_01122")

                Popup {
                    id: moreMenu
                    parent: Overlay.overlay
                    property double lastClosedMs: 0
                    width: Math.min(540, Math.max(280, Math.ceil(moreMenuCol.implicitWidth) + leftPadding + rightPadding))
                    padding: 6
                    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

                    function updatePosition() {
                        var overlay = Overlay.overlay;
                        if (!overlay) return;
                        var btnPos = moreBtn.mapToItem(overlay, 0, 0);
                        var margin = 8;
                        var gap = 4;
                        var menuW = Math.min(540, Math.max(280, Math.ceil(moreMenuCol.implicitWidth) + leftPadding + rightPadding));
                        var menuH = Math.ceil(moreMenuCol.implicitHeight) + topPadding + bottomPadding;
                        var targetX = Math.max(margin, Math.min(overlay.width - menuW - margin, btnPos.x + moreBtn.width - menuW));
                        var spaceBelow = overlay.height - (btnPos.y + moreBtn.height + gap) - margin;
                        var spaceAbove = (btnPos.y - gap) - margin;
                        var targetY = (spaceBelow >= menuH || spaceBelow >= spaceAbove)
                            ? (btnPos.y + moreBtn.height + gap)
                            : (btnPos.y - menuH - gap);
                        targetY = Math.max(margin, Math.min(overlay.height - menuH - margin, targetY));
                        x = Math.round(targetX);
                        y = Math.round(targetY);
                    }

                    onAboutToShow: updatePosition()
                    onClosed: lastClosedMs = Date.now()

                    background: Rectangle {
                        color: Theme.bgPopup
                        border.color: Theme.borderStrong
                        border.width: 1
                        radius: Theme.radiusLg
                    }

                    contentItem: ColumnLayout {
                        id: moreMenuCol
                        spacing: 2
                        onImplicitHeightChanged: {
                            if (moreMenu.visible) moreMenu.updatePosition();
                        }

                        Repeater {
                            model: [
                                {
                                    label: qsTr("LNG_00081"),
                                    visibleItem: true,
                                    danger: false,
                                    svg: "<rect x='2' y='6' width='15' height='12' rx='2'/><path d='m22 8-5 4 5 4V8z'/>",
                                    actionId: "cams"
                                },
                                {
                                    label: qsTr("LNG_00783"),
                                    visibleItem: root.canCreateView,
                                    danger: false,
                                    svg: "<rect x='3' y='3' width='18' height='18' rx='2'/><line x1='12' y1='3' x2='12' y2='21'/><line x1='3' y1='12' x2='21' y2='12'/>",
                                    actionId: "createView"
                                },
                                {
                                    label: qsTr("LNG_00082"),
                                    visibleItem: true,
                                    danger: false,
                                    svg: "<path d='M18 13v6a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h6'/><polyline points='15 3 21 3 21 9'/><line x1='10' y1='14' x2='21' y2='3'/>",
                                    actionId: "web"
                                },
                                {
                                    label: (root.recorder && root.recorder.disablePtz) ? qsTr("LNG_01149") : qsTr("LNG_01150"),
                                    visibleItem: true,
                                    danger: false,
                                    svg: "<circle cx='12' cy='12' r='3'/><path d='M12 2v4M12 18v4M2 12h4M18 12h4'/>",
                                    actionId: "ptz"
                                },
                                {
                                    label: qsTr("LNG_01146"),
                                    visibleItem: root.position > 0,
                                    danger: false,
                                    svg: "<polyline points='18 15 12 9 6 15'/>",
                                    actionId: "up"
                                },
                                {
                                    label: qsTr("LNG_01147"),
                                    visibleItem: root.position < root.count - 1,
                                    danger: false,
                                    svg: "<polyline points='6 9 12 15 18 9'/>",
                                    actionId: "down"
                                },
                                {
                                    label: qsTr("LNG_01148"),
                                    visibleItem: true,
                                    danger: true,
                                    svg: "<polyline points='3 6 5 6 21 6'/><path d='M19 6l-1 14a2 2 0 0 1-2 2H8a2 2 0 0 1-2-2L5 6m5 0V4a1 1 0 0 1 1-1h2a1 1 0 0 1 1 1v2'/>",
                                    actionId: "delete"
                                }
                            ]
                            delegate: Button {
                                id: menuActionBtn
                                visible: modelData.visibleItem
                                Layout.fillWidth: true
                                implicitWidth: Math.max(240, Math.ceil(actionLabel.implicitWidth) + 52)
                                implicitHeight: 34
                                padding: 0
                                leftPadding: 0
                                rightPadding: 0
                                hoverEnabled: true

                                contentItem: Item {
                                    implicitHeight: 34

                                    RowLayout {
                                        id: actionRow
                                        anchors.fill: parent
                                        anchors.leftMargin: 12
                                        anchors.rightMargin: 12
                                        spacing: 10

                                        Image {
                                            Layout.preferredWidth: 15
                                            Layout.preferredHeight: 15
                                            Layout.alignment: Qt.AlignVCenter
                                            sourceSize: Qt.size(30, 30)
                                            smooth: true
                                            mipmap: true
                                            fillMode: Image.PreserveAspectFit
                                            source: {
                                                var col = Theme.svg(modelData.danger ? Theme.danger : Theme.textPrimary);
                                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + col + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>" + modelData.svg + "</svg>";
                                            }
                                        }
                                        Text {
                                            id: actionLabel
                                            text: modelData.label
                                            color: modelData.danger ? Theme.danger : Theme.textPrimary
                                            font.pixelSize: Theme.settingsBodyFontSize
                                            verticalAlignment: Text.AlignVCenter
                                            Layout.alignment: Qt.AlignVCenter
                                            Layout.fillWidth: true
                                            elide: Text.ElideRight
                                        }
                                    }
                                }
                                background: Rectangle {
                                    radius: Theme.radiusSm
                                    color: menuActionBtn.pressed ? Theme.bgPressed : (menuActionBtn.hovered ? Theme.bgHover : "transparent")
                                }
                                onClicked: {
                                    moreMenu.close();
                                    var act = modelData.actionId;
                                    if (act === "cams") root.openCameraList();
                                    else if (act === "createView") root.createView();
                                    else if (act === "web") root.openWebPage();
                                    else if (act === "ptz") root.togglePtz();
                                    else if (act === "up") root.move(-1);
                                    else if (act === "down") root.move(1);
                                    else if (act === "delete") root.removeRequested();
                                }
                            }
                        }
                    }
                }
            }
        }

        // Facts row: status, camera count, stream key encryption, thumbnail generation progress
        Flow {
            Layout.fillWidth: true
            Layout.topMargin: 12
            spacing: Theme.settingsRecorderFactsAsChips ? 8 : 18

            Rectangle {
                implicitWidth: statusFactRow.implicitWidth + (Theme.settingsRecorderFactsAsChips ? 16 : 0)
                implicitHeight: Theme.settingsRecorderFactsAsChips ? 24 : statusFactRow.implicitHeight
                radius: Theme.badgeChipRadius
                color: !Theme.settingsRecorderFactsAsChips ? "transparent"
                    : (root.hasProblem ? Theme.badgeChipDangerBg : (root.signedIn ? Theme.badgeChipOkBg : Theme.badgeChipBg))
                border.color: !Theme.settingsRecorderFactsAsChips ? "transparent"
                    : (root.hasProblem ? Theme.badgeChipDangerBorder : (root.signedIn ? Theme.badgeChipOkBorder : Theme.badgeChipBorder))
                border.width: Theme.settingsRecorderFactsAsChips ? Theme.badgeChipBorderWidth : 0

                Row {
                    id: statusFactRow
                    anchors.centerIn: parent
                    spacing: 6
                    Image {
                        width: 14
                        height: 14
                        sourceSize: Qt.size(28, 28)
                        smooth: true
                        mipmap: true
                        fillMode: Image.PreserveAspectFit
                        anchors.verticalCenter: parent.verticalCenter
                        source: {
                            var col = Theme.svg(root.hasProblem
                                ? (Theme.settingsRecorderFactsAsChips ? Theme.badgeChipDangerText : Theme.danger)
                                : (root.signedIn ? (Theme.settingsRecorderFactsAsChips ? Theme.badgeChipOkText : Theme.ok) : Theme.textMuted));
                            var bodySvg = root.hasProblem
                                ? "<path d='M10.29 3.86L1.82 18a2 2 0 0 0 1.71 3h16.94a2 2 0 0 0 1.71-3L13.71 3.86a2 2 0 0 0-3.42 0z'/><line x1='12' y1='9' x2='12' y2='13'/><circle cx='12' cy='17' r='0.5' fill='" + col + "'/>"
                                : (root.signedIn
                                    ? "<polyline points='20 6 9 17 4 12'/>"
                                    : "<circle cx='12' cy='12' r='9'/><line x1='12' y1='8' x2='12' y2='12'/><circle cx='12' cy='16' r='0.5' fill='" + col + "'/>");
                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + col + "' stroke-width='2.1' stroke-linecap='round' stroke-linejoin='round'>" + bodySvg + "</svg>";
                        }
                    }
                    Text {
                        text: root.hasProblem ? qsTr("LNG_01139") : (root.signedIn ? qsTr("LNG_01137") : qsTr("LNG_01138"))
                        color: root.hasProblem
                            ? (Theme.settingsRecorderFactsAsChips ? Theme.badgeChipDangerText : Theme.danger)
                            : (root.signedIn ? (Theme.settingsRecorderFactsAsChips ? Theme.badgeChipOkText : Theme.ok) : (Theme.settingsRecorderFactsAsChips ? Theme.badgeChipText : Theme.textMuted))
                        font.pixelSize: Theme.settingsRecorderFactsAsChips ? Theme.fontSizeSm : Theme.settingsBodyFontSize
                        font.bold: Theme.settingsRecorderFactsAsChips
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            Rectangle {
                id: camsChip
                implicitWidth: camsFactRow.implicitWidth + (Theme.settingsRecorderFactsAsChips ? 16 : 0)
                implicitHeight: Theme.settingsRecorderFactsAsChips ? 24 : camsFactRow.implicitHeight
                radius: Theme.badgeChipRadius
                color: !Theme.settingsRecorderFactsAsChips ? "transparent"
                    : (camsChipMouse.containsMouse ? Theme.bgSelected : Theme.badgeChipAccentBg)
                border.color: !Theme.settingsRecorderFactsAsChips ? "transparent"
                    : (camsChipMouse.containsMouse ? Theme.accent : Theme.badgeChipAccentBorder)
                border.width: Theme.settingsRecorderFactsAsChips ? Theme.badgeChipBorderWidth : 0

                Row {
                    id: camsFactRow
                    anchors.centerIn: parent
                    spacing: 6
                    Image {
                        width: 14
                        height: 14
                        sourceSize: Qt.size(28, 28)
                        smooth: true
                        mipmap: true
                        fillMode: Image.PreserveAspectFit
                        anchors.verticalCenter: parent.verticalCenter
                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.settingsRecorderFactsAsChips ? Theme.badgeChipAccentText : Theme.textPrimary) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='2' y='6' width='15' height='12' rx='2'/><path d='m22 8-5 4 5 4V8z'/></svg>"
                    }
                    Text {
                        text: qsTr("LNG_01140").arg(root.cameras.length)
                        color: Theme.settingsRecorderFactsAsChips ? Theme.badgeChipAccentText : Theme.textPrimary
                        font.pixelSize: Theme.settingsRecorderFactsAsChips ? Theme.fontSizeSm : Theme.settingsBodyFontSize
                        font.bold: Theme.settingsRecorderFactsAsChips
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                MouseArea {
                    id: camsChipMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.openCameraList()
                }
            }

            Rectangle {
                visible: root.encrypted
                implicitWidth: encFactRow.implicitWidth + (Theme.settingsRecorderFactsAsChips ? 16 : 0)
                implicitHeight: Theme.settingsRecorderFactsAsChips ? 24 : encFactRow.implicitHeight
                radius: Theme.badgeChipRadius
                color: Theme.settingsRecorderFactsAsChips ? Theme.badgeChipWarnBg : "transparent"
                border.color: Theme.settingsRecorderFactsAsChips ? Theme.badgeChipWarnBorder : "transparent"
                border.width: Theme.settingsRecorderFactsAsChips ? Theme.badgeChipBorderWidth : 0

                Row {
                    id: encFactRow
                    anchors.centerIn: parent
                    spacing: 6
                    Image {
                        width: 14
                        height: 14
                        sourceSize: Qt.size(28, 28)
                        smooth: true
                        mipmap: true
                        fillMode: Image.PreserveAspectFit
                        anchors.verticalCenter: parent.verticalCenter
                        source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.settingsRecorderFactsAsChips ? Theme.badgeChipWarnText : Theme.textPrimary) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='5' y='11' width='14' height='10' rx='2'/><path d='M8 11V7a4 4 0 0 1 8 0v4'/></svg>"
                    }
                    Text {
                        text: qsTr("LNG_01142")
                        color: Theme.settingsRecorderFactsAsChips ? Theme.badgeChipWarnText : Theme.textPrimary
                        font.pixelSize: Theme.settingsRecorderFactsAsChips ? Theme.fontSizeSm : Theme.settingsBodyFontSize
                        font.bold: Theme.settingsRecorderFactsAsChips
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }

            Rectangle {
                visible: !!root.thumbnailProgress
                implicitWidth: thumbFactRow.implicitWidth + (Theme.settingsRecorderFactsAsChips ? 16 : 0)
                implicitHeight: Theme.settingsRecorderFactsAsChips ? 24 : thumbFactRow.implicitHeight
                radius: Theme.badgeChipRadius
                color: Theme.settingsRecorderFactsAsChips ? Theme.badgeChipBg : "transparent"
                border.color: Theme.settingsRecorderFactsAsChips ? Theme.badgeChipBorder : "transparent"
                border.width: Theme.settingsRecorderFactsAsChips ? Theme.badgeChipBorderWidth : 0

                Row {
                    id: thumbFactRow
                    anchors.centerIn: parent
                    spacing: 6
                    Rectangle {
                        width: 8
                        height: 8
                        radius: 4
                        color: Theme.accent
                        anchors.verticalCenter: parent.verticalCenter
                    }
                    Text {
                        text: root.thumbnailProgress
                            ? qsTr("LNG_00646").arg(root.thumbnailProgress.completed).arg(root.thumbnailProgress.total).arg(root.thumbnailProgress.percent)
                            : ""
                        color: Theme.settingsRecorderFactsAsChips ? Theme.badgeChipText : Theme.textMuted
                        font.pixelSize: Theme.settingsRecorderFactsAsChips ? Theme.fontSizeSm : Theme.settingsHintFontSize
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        // Detailed NVR error messages when status check reports issues
        Repeater {
            model: root.hasProblem && root.status && root.status.errors ? root.status.errors : []
            delegate: Text {
                text: (modelData.target ? modelData.target + ": " : "") + (modelData.details || "")
                color: Theme.danger
                font.pixelSize: Theme.settingsHintFontSize
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
                Layout.topMargin: 8
            }
        }

        // Camera thumbnails grid (up to 2 rows) — plain Grid avoids stale nested Layout geometry
        Item {
            id: thumbContainer
            visible: root.cameras.length > 0
            clip: true
            Layout.fillWidth: true
            readonly property real expandedHeight: root.cameras.length > 0 ? (thumbGrid.implicitHeight + 12) : 0
            Layout.preferredHeight: root.thumbnailsCollapsed ? 0 : expandedHeight
            implicitHeight: Layout.preferredHeight

            Behavior on Layout.preferredHeight {
                enabled: root.collapseAnimReady && !root.isBeingDragged
                NumberAnimation { duration: 180; easing.type: Easing.OutCubic }
            }

            Grid {
                id: thumbGrid
                x: 0
                y: 12
                width: parent.width
                visible: thumbContainer.height > 1
                columns: root.tileColumns
                columnSpacing: 4
                rowSpacing: 4

            readonly property real tileW: Math.floor(Math.max(80, (root.innerWidth - 4 * (root.tileColumns - 1)) / root.tileColumns))
            readonly property real tileH: Math.round(tileW * 9 / 16)

            Repeater {
                model: root.shownTiles
                delegate: Rectangle {
                    readonly property var camera: root.cameras[index]

                    width: thumbGrid.tileW
                    height: thumbGrid.tileH
                    radius: 4
                    color: Theme.bgSidebar
                    border.color: Theme.borderSubtle
                    border.width: 1
                    clip: true

                    Text {
                        anchors.fill: parent
                        anchors.margins: 8
                        visible: picture.status !== Image.Ready
                        text: parent.camera ? (parent.camera.customName || parent.camera.name || parent.camera.channelId) : ""
                        color: Theme.textMuted
                        font.pixelSize: Theme.settingsHintFontSize
                        wrapMode: Text.Wrap
                        maximumLineCount: 2
                        elide: Text.ElideRight
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    Image {
                        id: picture
                        anchors.fill: parent
                        fillMode: Image.PreserveAspectCrop
                        sourceSize.width: 320
                        cache: false
                        source: parent.camera && root.recorder
                            ? "image://thumbnail/" + root.recorder.ip + "_" + parent.camera.channelId
                              + "?v=" + (root.thumbnailProgress ? root.thumbnailProgress.completed : 0)
                            : ""
                    }
                }
            }

            Button {
                id: allCamsBtn
                visible: root.cameras.length > root.shownTiles
                width: thumbGrid.tileW
                height: thumbGrid.tileH
                padding: 6
                hoverEnabled: true

                contentItem: Text {
                    text: qsTr("LNG_01141").arg(root.cameras.length)
                    color: allCamsBtn.hovered ? Theme.accent : Theme.textPrimary
                    font.pixelSize: Theme.settingsBodyFontSize
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: Theme.radiusMd
                    color: allCamsBtn.pressed ? Theme.bgPressed : (allCamsBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                    border.color: allCamsBtn.hovered ? Theme.accent : Theme.border
                    border.width: 1
                }
                onClicked: root.openCameraList()
            }
            }
        }
    }
}
