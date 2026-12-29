import QtQuick 2.12
import QtQuick.Controls 2.12
import CCTV_Viewer.Themes 1.0
import "imports/CCTV_Viewer/Themes/TopBarIcons.js" as TopBarIcons

Button {
    id: control

    property string iconName: ""
    property bool iconActive: false
    property real iconRotation: 0
    property color iconColor: Theme.iconDefault
    property string labelText: ""
    property bool showLabel: false
    property string toolTipText: ""
    property bool selected: false
    property bool showUpdateDot: false
    property bool showUpdateGlow: false
    property bool showErrorPulse: false
    property color bgColor: Theme.topBarButtonBg
    property color bgHoverColor: Theme.topBarButtonBgHover
    property color bgPressedColor: Theme.topBarButtonBgPressed
    property color borderIdleColor: Theme.topBarButtonBorder
    property color borderHoverColor: Theme.borderHover
    property real borderIdleWidth: Theme.topBarButtonBorderWidth
    property real borderActiveWidth: 1
    property bool useCustomBorderOnHover: false

    padding: 0
    horizontalPadding: 0
    verticalPadding: 0
    leftPadding: showLabel && labelText !== "" ? 12 : 0
    rightPadding: showLabel && labelText !== "" ? 12 : 0
    hoverEnabled: true

    readonly property real computedWidth: (showLabel && labelText !== "")
        ? (btnRow.implicitWidth + leftPadding + rightPadding)
        : Theme.topBarButtonSize
    implicitWidth: computedWidth
    implicitHeight: Theme.topBarButtonSize
    width: computedWidth
    height: Theme.topBarButtonSize
    z: showUpdateGlow ? 2 : 0

    contentItem: Item {
        // Optional pulsing halo waves (update indicator)
        Rectangle {
            anchors.centerIn: parent
            width: 30
            height: 30
            radius: 15
            color: Theme.ok
            opacity: 0.0
            visible: control.showUpdateGlow

            SequentialAnimation on scale {
                running: control.showUpdateGlow
                loops: Animation.Infinite
                PropertyAnimation { from: 1.0; to: 2.1; duration: 900; easing.type: Easing.OutQuad }
                PropertyAnimation { from: 2.1; to: 1.0; duration: 900; easing.type: Easing.InQuad }
            }
            SequentialAnimation on opacity {
                running: control.showUpdateGlow
                loops: Animation.Infinite
                PropertyAnimation { from: 0.75; to: 0.0; duration: 900; easing.type: Easing.OutQuad }
                PropertyAnimation { from: 0.0; to: 0.75; duration: 900; easing.type: Easing.InQuad }
            }
        }

        Rectangle {
            anchors.centerIn: parent
            width: 30
            height: 30
            radius: 15
            color: Theme.okHover
            opacity: 0.0
            visible: control.showUpdateGlow

            SequentialAnimation on scale {
                running: control.showUpdateGlow
                loops: Animation.Infinite
                PropertyAnimation { from: 1.0; to: 1.45; duration: 700; easing.type: Easing.OutQuad }
                PropertyAnimation { from: 1.45; to: 1.0; duration: 700; easing.type: Easing.InQuad }
            }
            SequentialAnimation on opacity {
                running: control.showUpdateGlow
                loops: Animation.Infinite
                PropertyAnimation { from: 0.55; to: 0.12; duration: 700; easing.type: Easing.OutQuad }
                PropertyAnimation { from: 0.12; to: 0.55; duration: 700; easing.type: Easing.InQuad }
            }
        }

        // Optional pulsing alert waves (NVR error state)
        Rectangle {
            anchors.centerIn: parent
            width: 30
            height: 30
            radius: 15
            color: Theme.danger
            opacity: 0.0
            visible: control.showErrorPulse

            SequentialAnimation on scale {
                running: control.showErrorPulse
                loops: Animation.Infinite
                PropertyAnimation { from: 1.0; to: 2.3; duration: 800; easing.type: Easing.OutQuad }
                PropertyAnimation { from: 2.3; to: 1.0; duration: 800; easing.type: Easing.InQuad }
            }
            SequentialAnimation on opacity {
                running: control.showErrorPulse
                loops: Animation.Infinite
                PropertyAnimation { from: 0.85; to: 0.0; duration: 800; easing.type: Easing.OutQuad }
                PropertyAnimation { from: 0.0; to: 0.85; duration: 800; easing.type: Easing.InQuad }
            }
        }

        Rectangle {
            anchors.centerIn: parent
            width: 30
            height: 30
            radius: 15
            color: Theme.danger
            opacity: 0.0
            visible: control.showErrorPulse

            SequentialAnimation on scale {
                running: control.showErrorPulse
                loops: Animation.Infinite
                PropertyAnimation { from: 1.0; to: 1.6; duration: 600; easing.type: Easing.OutQuad }
                PropertyAnimation { from: 1.6; to: 1.0; duration: 600; easing.type: Easing.InQuad }
            }
            SequentialAnimation on opacity {
                running: control.showErrorPulse
                loops: Animation.Infinite
                PropertyAnimation { from: 0.6; to: 0.1; duration: 600; easing.type: Easing.OutQuad }
                PropertyAnimation { from: 0.1; to: 0.6; duration: 600; easing.type: Easing.InQuad }
            }
        }

        Row {
            id: btnRow
            anchors.centerIn: parent
            spacing: (control.showLabel && control.labelText !== "") ? 6 : 0

            Image {
                id: iconImg
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.topBarButtonIconSize
                height: Theme.topBarButtonIconSize
                sourceSize: Qt.size(width * 2, height * 2)
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
                rotation: control.iconRotation
                source: TopBarIcons.svgUri(control.iconName, Theme.svg(control.iconColor), Theme.topBarIconPack, control.iconActive)

                Behavior on rotation {
                    NumberAnimation { duration: 150; easing.type: Easing.InOutQuad }
                }

                SequentialAnimation on opacity {
                    running: control.showUpdateGlow
                    loops: Animation.Infinite
                    onRunningChanged: {
                        if (!running) {
                            iconImg.opacity = 1.0;
                        }
                    }
                    PropertyAnimation { from: 1.0; to: 0.55; duration: 700; easing.type: Easing.InOutQuad }
                    PropertyAnimation { from: 0.55; to: 1.0; duration: 700; easing.type: Easing.InOutQuad }
                }
            }

            Text {
                visible: control.showLabel && control.labelText !== ""
                anchors.verticalCenter: parent.verticalCenter
                text: control.labelText
                font.pixelSize: Theme.fontSizeMd
                color: Theme.textPrimary
            }
        }

        Rectangle {
            visible: control.showUpdateDot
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
        color: control.selected
            ? Theme.bgSelected
            : (control.pressed ? control.bgPressedColor : (control.hovered ? control.bgHoverColor : control.bgColor))
        radius: Theme.topBarButtonRadius
        border.color: control.selected
            ? Theme.accent
            : (control.hovered ? control.borderHoverColor : control.borderIdleColor)
        border.width: control.selected
            ? control.borderActiveWidth
            : ((control.useCustomBorderOnHover && control.hovered) ? control.borderActiveWidth : control.borderIdleWidth)
    }

    ToolTip.delay: Compact.toolTipDelay
    ToolTip.timeout: Compact.toolTipTimeout
    ToolTip.visible: control.toolTipText !== "" && control.hovered
    ToolTip.text: control.toolTipText
}
