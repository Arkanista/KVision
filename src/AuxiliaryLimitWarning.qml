import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Themes 1.0

ThemedWindow {
    id: warningWindow
    visible: true
    width: 380
    height: 150
    minimumWidth: 380
    minimumHeight: 150
    maximumWidth: 380
    maximumHeight: 150
    color: Theme.bgDialog
    title: qsTr("LNG_00003")

    flags: Qt.Window | Qt.CustomizeWindowHint | Qt.WindowTitleHint | Qt.WindowCloseButtonHint

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        // Header
        Rectangle {
            Layout.fillWidth: true
            height: Theme.dialogHeaderHeight
            color: Theme.bgDialogHeader

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: Theme.border
            }

            Text {
                anchors.fill: parent
                anchors.leftMargin: 16
                text: warningWindow.title
                color: Theme.accent
                font.bold: true
                font.pixelSize: Theme.fontSizeMd
                verticalAlignment: Text.AlignVCenter
            }
        }

        // Content
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.margins: 16
            spacing: 16

            Image {
                source: "qrc:/images/icon-warning.svg"
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
                fillMode: Image.PreserveAspectFit
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                text: qsTr("LNG_00002")
                color: Theme.textPrimary
                font.pixelSize: Theme.fontSizeBase
                wrapMode: Text.Wrap
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }
        }

        // Footer
        Rectangle {
            Layout.fillWidth: true
            height: Theme.dialogFooterHeight
            color: Theme.bgDialogHeader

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
                anchors.topMargin: 8
                anchors.bottomMargin: 8

                Item { Layout.fillWidth: true }

                Button {
                    id: closeBtn
                    text: qsTr("LNG_00001")
                    Layout.preferredWidth: 80
                    Layout.preferredHeight: Theme.controlHeightSm

                    contentItem: Text {
                        text: closeBtn.text
                        font.bold: true
                        color: Theme.textOnDanger
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    background: Rectangle {
                        color: closeBtn.pressed ? Theme.dangerPressed : (closeBtn.hovered ? Theme.dangerHover : Theme.dangerBase)
                        radius: Theme.radiusSm
                    }

                    onClicked: {
                        Qt.quit();
                    }
                }
            }
        }
    }
}
