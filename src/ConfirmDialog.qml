import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Themes 1.0

Dialog {
    id: rootDialog
    modal: true
    parent: Overlay.overlay
    anchors.centerIn: parent
    width: 380

    leftPadding: 16
    rightPadding: 16
    topPadding: 16
    bottomPadding: 16

    property string message: ""
    property string iconSource: "qrc:/images/icon-warning.svg"
    property string confirmButtonText: qsTr("LNG_00020")
    property string cancelButtonText: qsTr("LNG_00019")
    property bool isDanger: true

    background: Rectangle {
        color: Theme.bgDialog
        border.color: Theme.border
        border.width: 1
        radius: Theme.dialogRadius
    }

    header: Rectangle {
        color: Theme.bgDialogHeader
        height: Theme.dialogHeaderHeight
        implicitHeight: Theme.dialogHeaderHeight
        radius: Theme.dialogRadius

        // Prevent bottom corners from rounding in the header
        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 4
            color: Theme.bgDialogHeader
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
            text: rootDialog.title
            color: Theme.accent
            font.bold: true
            font.pixelSize: Theme.fontSizeMd
            verticalAlignment: Text.AlignVCenter
        }
    }

    contentItem: RowLayout {
        spacing: 16

        Image {
            source: rootDialog.iconSource
            Layout.preferredWidth: 28
            Layout.preferredHeight: 28
            fillMode: Image.PreserveAspectFit
            Layout.alignment: Qt.AlignVCenter
        }

        Text {
            text: rootDialog.message
            color: Theme.textPrimary
            font.pixelSize: Theme.fontSizeBase
            wrapMode: Text.Wrap
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
        }
    }

    footer: Rectangle {
        implicitHeight: Theme.dialogFooterHeight
        color: Theme.bgDialogHeader
        border.color: Theme.border
        border.width: 1

        // Round only bottom corners
        radius: Theme.dialogRadius
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 1
            height: 4
            color: Theme.bgDialogHeader
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 8

            Item { Layout.fillWidth: true }

            Button {
                id: cancelBtn
                text: rootDialog.cancelButtonText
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
                    radius: Theme.radiusMd
                    border.color: Theme.border
                }
                onClicked: rootDialog.reject()
            }

            Button {
                id: confirmBtn
                text: rootDialog.confirmButtonText
                Layout.preferredWidth: 80
                Layout.preferredHeight: 30

                contentItem: Text {
                    text: confirmBtn.text
                    font.bold: true
                    color: rootDialog.isDanger ? Theme.textOnDanger : Theme.textOnAccent
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: confirmBtn.pressed ? (rootDialog.isDanger ? Theme.dangerPressed : Theme.accentMuted) : (confirmBtn.hovered ? (rootDialog.isDanger ? Theme.dangerHover : Theme.accentHover) : (rootDialog.isDanger ? Theme.dangerBase : Theme.accent))
                    radius: Theme.radiusMd
                }
                onClicked: rootDialog.accept()
            }
        }
    }
}
