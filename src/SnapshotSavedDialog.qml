import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Themes 1.0

Item {
    id: rootOverlay
    anchors.centerIn: parent
    width: parent ? Math.min(parent.width - 24, 380) : 380
    height: contentColumn.implicitHeight + 24
    visible: false

    property string filePath: ""

    function open() {
        visible = true;
        autoCloseTimer.restart();
    }

    function close() {
        visible = false;
        autoCloseTimer.stop();
    }

    // Block mouse clicks/hovers from passing through to the video viewport underneath
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onClicked: {}
    }

    Timer {
        id: autoCloseTimer
        interval: 10000 // 10 seconds auto-dismiss
        repeat: false
        onTriggered: rootOverlay.close()
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.bgDialog
        border.color: Theme.accent
        border.width: 1.5
        radius: Theme.dialogRadius
    }

    ColumnLayout {
        id: contentColumn
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 12
        spacing: 12

        // Header
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Image {
                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.iconAccent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M23 19a2 2 0 0 1-2 2H3a2 2 0 0 1-2-2V8a2 2 0 0 1 2-2h4l2-3h6l2 3h4a2 2 0 0 1 2 2z'></path><circle cx='12' cy='13' r='4'></circle></svg>"
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
                fillMode: Image.PreserveAspectFit
            }

            Text {
                text: qsTr("LNG_00457")
                color: Theme.accent
                font.bold: true
                font.pixelSize: Theme.fontSizeBase
                Layout.fillWidth: true
            }
        }

        // Divider
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.border
        }

        // Content Path Text
        Text {
            text: qsTr("LNG_00456") + rootOverlay.filePath
            color: Theme.textPrimary
            font.pixelSize: 11
            wrapMode: Text.WrapAnywhere
            Layout.fillWidth: true
            maximumLineCount: 2
            elide: Text.ElideMiddle
        }

        // Action Buttons Footer
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Item { Layout.fillWidth: true }

            Button {
                id: browseBtn
                text: qsTr("LNG_00455")
                leftPadding: 14
                rightPadding: 14
                Layout.minimumWidth: 84
                Layout.preferredHeight: 28

                contentItem: Text {
                    text: browseBtn.text
                    font.bold: true
                    color: Theme.textOnAccent
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: browseBtn.pressed ? Theme.accentPressed : (browseBtn.hovered ? Theme.accentHover : Theme.accent)
                    radius: Theme.radiusSm
                }
                onClicked: {
                    if (rootOverlay.filePath !== "") {
                        Context.openLocalFolder(rootOverlay.filePath);
                    }
                    rootOverlay.close();
                }
            }

            Button {
                id: exitBtn
                text: qsTr("LNG_00454")
                leftPadding: 14
                rightPadding: 14
                Layout.minimumWidth: 76
                Layout.preferredHeight: 28

                contentItem: Text {
                    text: exitBtn.text
                    font.bold: true
                    color: Theme.textPrimary
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: exitBtn.pressed ? Theme.border : (exitBtn.hovered ? Theme.bgHover : Theme.bgHoverSubtle)
                    radius: Theme.radiusSm
                    border.color: Theme.border
                    border.width: 1
                }
                onClicked: rootOverlay.close()
            }
        }
    }
}
