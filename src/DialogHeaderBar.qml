import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Themes 1.0

Rectangle {
    id: headerBar

    property string title: ""
    property string subtitle: ""
    property string iconSvgPath: ""
    property int barHeight: 48
    property int headerRadius: Theme.dialogRadius
    property string closeToolTip: qsTranslate("NvrStatusDialog", "LNG_00100")

    signal closeClicked()

    color: Theme.bgDialogHeader
    height: barHeight
    implicitHeight: barHeight
    radius: headerRadius
    border.color: Theme.border
    border.width: 1

    // Square off bottom corners so the header joins cleanly with the dialog body
    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 1
        anchors.rightMargin: 1
        height: Math.max(4, headerBar.headerRadius)
        color: Theme.bgDialogHeader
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
            visible: headerBar.iconSvgPath !== ""
            width: 28
            height: 28
            Layout.preferredWidth: 28
            Layout.preferredHeight: 28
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
                source: headerBar.iconSvgPath !== ""
                    ? ("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='"
                       + Theme.svg(Theme.iconAccent)
                       + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'>"
                       + headerBar.iconSvgPath
                       + "</svg>")
                    : ""
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Layout.alignment: Qt.AlignVCenter

            Text {
                text: headerBar.title
                color: Theme.accent
                font.pixelSize: 13
                font.bold: true
                elide: Text.ElideRight
                Layout.fillWidth: true
            }

            Text {
                visible: headerBar.subtitle !== ""
                text: headerBar.subtitle
                color: Theme.textMuted
                font.pixelSize: 10
                elide: Text.ElideRight
                Layout.fillWidth: true
            }
        }

        CctvButton {
            focusPolicy: Qt.NoFocus
            isMini: true
            isTransparent: true
            iconSource: {
                var colorStr = hovered ? Theme.svg(Theme.dangerHover) : Theme.svg(Theme.iconMuted);
                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='"
                    + colorStr
                    + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><line x1='18' y1='6' x2='6' y2='18'></line><line x1='6' y1='6' x2='18' y2='18'></line></svg>";
            }
            onClicked: headerBar.closeClicked()
            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: hovered
            ToolTip.text: headerBar.closeToolTip
        }
    }
}
