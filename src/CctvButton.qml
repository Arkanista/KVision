import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Themes 1.0

Button {
    id: control
    property bool isPrimary: false
    property bool isCeladon: false
    property bool isSmall: false
    property bool isMini: false
    property bool isTransparent: false
    property string iconSource: ""
    property real cornerRadius: -1

    implicitHeight: isMini ? Theme.controlHeightMini : (isSmall ? Theme.controlHeightSm : Theme.controlHeight)
    implicitWidth: text === "" ? implicitHeight : (leftPadding + contentItem.implicitWidth + rightPadding)

    // Layout properties to maintain size in layout containers
    Layout.minimumWidth: implicitWidth
    Layout.minimumHeight: implicitHeight
    Layout.preferredWidth: implicitWidth
    Layout.preferredHeight: implicitHeight
    Layout.fillWidth: false
    Layout.fillHeight: false

    // Add extra padding for pill shape if it contains both text and icon
    leftPadding: text !== "" ? (iconSource !== "" ? (isMini ? 8 : (isSmall ? 12 : 14)) : (isMini ? 10 : 14)) : 0
    rightPadding: text !== "" ? (isMini ? 10 : 14) : 0
    topPadding: text !== "" ? (isMini ? 4 : (isSmall ? 6 : 0)) : 0
    bottomPadding: text !== "" ? (isMini ? 4 : (isSmall ? 6 : 0)) : 0

    contentItem: Item {
        implicitWidth: contentRow.implicitWidth
        implicitHeight: contentRow.implicitHeight

        Row {
            id: contentRow
            spacing: isMini ? 2 : 4
            anchors.centerIn: parent

            Image {
                source: control.iconSource
                visible: control.iconSource !== ""
                width: control.text !== "" ? (control.isMini ? 10 : (control.isSmall ? 12 : Theme.iconSizeMd)) : (control.isMini ? 16 : (control.isSmall ? 22 : Theme.iconSizeXl))
                height: control.text !== "" ? (control.isMini ? 10 : (control.isSmall ? 12 : Theme.iconSizeMd)) : (control.isMini ? 16 : (control.isSmall ? 22 : Theme.iconSizeXl))
                sourceSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                smooth: true
                mipmap: true
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: control.text
                visible: control.text !== ""
                font.bold: true
                font.pixelSize: control.isMini ? Theme.fontSizeXs : (control.isSmall ? Theme.fontSizeSm : Theme.fontSizeMd)
                color: control.isCeladon ? Theme.textOnAccent : (control.isPrimary ? Theme.textOnPrimary : Theme.textPrimary)
                verticalAlignment: Text.AlignVCenter
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    background: Rectangle {
        color: control.isTransparent
            ? (control.pressed ? Theme.rgba(Theme.textPrimary, 0.15) : (control.hovered ? Theme.rgba(Theme.textPrimary, 0.1) : "transparent"))
            : (control.pressed
                ? (control.isCeladon ? Theme.accentPressed : (control.isPrimary ? Theme.primaryPressed : Theme.bgPressed))
                : (control.hovered
                    ? (control.isCeladon ? Theme.accentHover : (control.isPrimary ? Theme.primaryHover : Theme.bgHover))
                    : (control.isCeladon ? Theme.accent : (control.isPrimary ? Theme.primary : Theme.bgSurface))))
        radius: control.cornerRadius >= 0
            ? control.cornerRadius
            : (Theme.buttonRadius >= 0 ? Theme.buttonRadius : height / 2)
        border.color: control.isTransparent
            ? (control.hovered ? Theme.rgba(Theme.textPrimary, 0.35) : Theme.rgba(Theme.textPrimary, 0.12))
            : (control.hovered
                ? (control.isCeladon ? Theme.accentHover : (control.isPrimary ? Theme.primaryHighlight : Theme.borderHover))
                : (control.isCeladon ? Theme.accentBorder : (control.isPrimary ? Theme.primary : Theme.border)))
        border.width: 1
    }
}
