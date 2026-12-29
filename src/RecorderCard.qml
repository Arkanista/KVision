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

    signal openView()
    signal openCameraList()
    signal openWebPage()
    signal edit()
    signal createView()
    signal togglePtz()
    signal move(int offset)
    signal removeRequested()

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
    readonly property int tileColumns: Math.max(2, Math.floor((Math.max(280, width) + 4) / 144))
    readonly property int shownTiles: cameras.length <= tileColumns * 2 ? cameras.length : tileColumns * 2 - 1

    implicitHeight: body.implicitHeight + 36

    Rectangle {
        width: parent.width
        height: 1
        color: Theme.borderDivider
    }

    ColumnLayout {
        id: body
        y: 16
        width: parent.width
        spacing: 12

        // Header: recorder name + IP on left, [View] [Edit] [•••] on right
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            ColumnLayout {
                spacing: 2
                Layout.fillWidth: true

                Text {
                    text: (root.recorder && root.recorder.name && String(root.recorder.name).trim() !== "")
                        ? root.recorder.name
                        : (root.recorder ? (root.recorder.ip || "") : "")
                    color: Theme.textPrimary
                    font.pixelSize: Theme.settingsSectionTitleSize
                    font.weight: Font.DemiBold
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

            Button {
                id: viewBtn
                text: qsTr("LNG_01135")
                enabled: root.cameras.length > 0
                padding: 0
                leftPadding: 12
                rightPadding: 12
                implicitHeight: Math.max(30, Theme.controlHeight - 2)
                implicitWidth: viewBtnText.implicitWidth + leftPadding + rightPadding
                Layout.alignment: Qt.AlignTop
                hoverEnabled: true

                contentItem: Text {
                    id: viewBtnText
                    text: viewBtn.text
                    color: viewBtn.enabled ? Theme.textPrimary : Theme.textDisabled
                    font.pixelSize: Theme.settingsBodyFontSize
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: Theme.radiusMd
                    color: viewBtn.pressed ? Theme.bgPressed : (viewBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                    border.color: viewBtn.hovered ? Theme.borderHover : Theme.border
                    border.width: 1
                }
                onClicked: root.openView()
            }

            Button {
                id: editBtn
                text: qsTr("LNG_01136")
                padding: 0
                leftPadding: 12
                rightPadding: 12
                implicitHeight: Math.max(30, Theme.controlHeight - 2)
                implicitWidth: editBtnText.implicitWidth + leftPadding + rightPadding
                Layout.alignment: Qt.AlignTop
                hoverEnabled: true

                contentItem: Text {
                    id: editBtnText
                    text: editBtn.text
                    color: Theme.textPrimary
                    font.pixelSize: Theme.settingsBodyFontSize
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: Theme.radiusMd
                    color: editBtn.pressed ? Theme.bgPressed : (editBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                    border.color: editBtn.hovered ? Theme.borderHover : Theme.border
                    border.width: 1
                }
                onClicked: root.edit()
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
                    color: moreMenu.visible ? Theme.bgSelected : (moreBtn.pressed ? Theme.bgPressed : (moreBtn.hovered ? Theme.bgHover : "transparent"))
                    border.color: moreMenu.visible ? Theme.accent : "transparent"
                    border.width: moreMenu.visible ? 1 : 0
                }
                onClicked: moreMenu.visible ? moreMenu.close() : moreMenu.open()

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: moreBtn.hovered && !moreMenu.visible
                ToolTip.text: qsTr("LNG_01122")

                Popup {
                    id: moreMenu
                    x: moreBtn.width - width
                    y: moreBtn.height + 4
                    width: 248
                    padding: 6
                    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

                    background: Rectangle {
                        color: Theme.bgPopup
                        border.color: Theme.borderStrong
                        border.width: 1
                        radius: Theme.radiusLg
                    }

                    contentItem: ColumnLayout {
                        spacing: 2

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
                                implicitHeight: 34
                                padding: 0
                                leftPadding: 10
                                rightPadding: 10
                                hoverEnabled: true

                                contentItem: Item {
                                    RowLayout {
                                        anchors.fill: parent
                                        anchors.leftMargin: 10
                                        anchors.rightMargin: 10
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
            spacing: 18

            Row {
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
                        var col = Theme.svg(root.hasProblem ? Theme.danger : (root.signedIn ? Theme.ok : Theme.textMuted));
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
                    color: root.hasProblem ? Theme.danger : (root.signedIn ? Theme.ok : Theme.textMuted)
                    font.pixelSize: Theme.settingsBodyFontSize
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Row {
                spacing: 6
                Image {
                    width: 14
                    height: 14
                    sourceSize: Qt.size(28, 28)
                    smooth: true
                    mipmap: true
                    fillMode: Image.PreserveAspectFit
                    anchors.verticalCenter: parent.verticalCenter
                    source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.textPrimary) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='2' y='6' width='15' height='12' rx='2'/><path d='m22 8-5 4 5 4V8z'/></svg>"
                }
                Text {
                    text: qsTr("LNG_01140").arg(root.cameras.length)
                    color: Theme.textPrimary
                    font.pixelSize: Theme.settingsBodyFontSize
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Row {
                visible: root.encrypted
                spacing: 6
                Image {
                    width: 14
                    height: 14
                    sourceSize: Qt.size(28, 28)
                    smooth: true
                    mipmap: true
                    fillMode: Image.PreserveAspectFit
                    anchors.verticalCenter: parent.verticalCenter
                    source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.textPrimary) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='5' y='11' width='14' height='10' rx='2'/><path d='M8 11V7a4 4 0 0 1 8 0v4'/></svg>"
                }
                Text {
                    text: qsTr("LNG_01142")
                    color: Theme.textPrimary
                    font.pixelSize: Theme.settingsBodyFontSize
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Row {
                visible: !!root.thumbnailProgress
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
                    color: Theme.textMuted
                    font.pixelSize: Theme.settingsHintFontSize
                    anchors.verticalCenter: parent.verticalCenter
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
            }
        }

        // Camera thumbnails grid (up to 2 rows)
        GridLayout {
            visible: root.cameras.length > 0
            Layout.fillWidth: true
            columns: root.tileColumns
            columnSpacing: 4
            rowSpacing: 4

            Repeater {
                model: root.shownTiles
                delegate: Rectangle {
                    readonly property var camera: root.cameras[index]
                    readonly property real tileW: Math.max(80, (root.width - 4 * (root.tileColumns - 1)) / root.tileColumns)

                    Layout.preferredWidth: tileW
                    Layout.preferredHeight: tileW * 9 / 16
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
                readonly property real tileW: Math.max(80, (root.width - 4 * (root.tileColumns - 1)) / root.tileColumns)
                Layout.preferredWidth: tileW
                Layout.preferredHeight: tileW * 9 / 16
                padding: 6
                hoverEnabled: true

                contentItem: Text {
                    text: qsTr("LNG_01141").arg(root.cameras.length)
                    color: Theme.textPrimary
                    font.pixelSize: Theme.settingsBodyFontSize
                    wrapMode: Text.WordWrap
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    radius: 4
                    color: allCamsBtn.pressed ? Theme.bgPressed : (allCamsBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                    border.color: allCamsBtn.hovered ? Theme.borderHover : Theme.border
                    border.width: 1
                }
                onClicked: root.openCameraList()
            }
        }
    }
}
