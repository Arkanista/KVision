import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Hikvision 1.0
import QtQuick.Window 2.12
import CCTV_Viewer.Themes 1.0

Dialog {
    id: nvrStatusDialog
    modal: true
    anchors.centerIn: parent
    width: Math.min(parent ? Math.max(400, parent.width - 32) : 580, 580)
    height: Math.min(Math.max(implicitHeight, 380), Screen.height * 0.85)

    leftPadding: 16
    rightPadding: 16
    topPadding: 16
    bottomPadding: 16

    onAboutToShow: {
        NvrStatusManager.reorderCheckedRecorders();
        if (!NvrStatusManager.isChecking && NvrStatusManager.monitoringEnabled && NvrStatusManager.hasConfiguredRecorders) {
            NvrStatusManager.checkNow();
        }
    }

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
            anchors.left: parent.left
            anchors.leftMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            text: qsTr("LNG_00110")
            color: Theme.settingsSectionTitleColor
            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
            font.pixelSize: Theme.settingsSectionTitleSize
        }
    }

    contentItem: ColumnLayout {
        spacing: 12

        // Checking / Loading State Indicator
        RowLayout {
            visible: NvrStatusManager.isChecking
            Layout.fillWidth: true
            spacing: 8
            Layout.alignment: Qt.AlignHCenter

            BusyIndicator {
                id: checkingSpinner
                running: NvrStatusManager.isChecking
                Layout.preferredWidth: 20
                Layout.preferredHeight: 20
            }

            Text {
                text: qsTr("LNG_00109")
                color: Theme.textMuted
                font.pixelSize: Theme.settingsHintFontSize
            }
        }

        // List Frame when recorders are present
        Frame {
            visible: recorderListView.count > 0
            Layout.fillWidth: true
            Layout.fillHeight: true
            implicitHeight: recorderListView.contentHeight + topPadding + bottomPadding
            background: Rectangle {
                color: Theme.bgWindow
                border.color: Theme.borderSubtle
                border.width: 1
                radius: Theme.settingsCardRadius
            }
            padding: 6

            ListView {
                id: recorderListView
                anchors.fill: parent
                clip: true
                model: NvrStatusManager.checkedRecorders
                spacing: 8

                ScrollBar.vertical: StyledScrollBar {
                    id: recorderScrollBar
                }

                delegate: Rectangle {
                    width: recorderListView.width - (recorderScrollBar.visible ? 16 : 0)
                    implicitHeight: recorderColumn.implicitHeight + 20
                    color: Theme.bgPanel
                    border.color: modelData.hasError ? Theme.danger : Theme.borderCard
                    border.width: 1
                    radius: Theme.settingsCardRadius

                    ColumnLayout {
                        id: recorderColumn
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 10
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10

                            // Status Dot
                            Rectangle {
                                width: 8
                                height: 8
                                radius: 4
                                color: modelData.hasError ? Theme.danger : Theme.ok
                                Layout.alignment: Qt.AlignVCenter
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Layout.alignment: Qt.AlignVCenter

                                Text {
                                    text: modelData.name + " (" + modelData.ip + ")"
                                    color: Theme.textPrimary
                                    font.bold: true
                                    font.pixelSize: Theme.settingsBodyFontSize
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: qsTr("LNG_00108") + (modelData.lastCheck ? modelData.lastCheck : qsTr("LNG_00107"))
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.settingsHintFontSize
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }

                            CheckBox {
                                text: qsTr("LNG_00106")
                                font.pixelSize: Theme.settingsHintFontSize
                                checked: modelData.muted
                                onClicked: {
                                    NvrStatusManager.setRecorderMuted(modelData.name, checked)
                                }
                                Layout.alignment: Qt.AlignVCenter
                            }

                            // OK / BŁĄD Badge
                            Rectangle {
                                implicitWidth: Math.max(54, statusBadgeText.implicitWidth + 16)
                                implicitHeight: 22
                                radius: Theme.badgeChipRadius
                                color: modelData.hasError ? Theme.badgeChipDangerBg : Theme.badgeChipOkBg
                                border.color: modelData.hasError ? Theme.badgeChipDangerBorder : Theme.badgeChipOkBorder
                                border.width: Theme.badgeChipBorderWidth
                                Layout.alignment: Qt.AlignVCenter

                                Text {
                                    id: statusBadgeText
                                    anchors.centerIn: parent
                                    text: modelData.hasError ? qsTr("LNG_00105") : qsTr("LNG_00104")
                                    color: modelData.hasError ? Theme.badgeChipDangerText : Theme.badgeChipOkText
                                    font.bold: true
                                    font.pixelSize: Theme.fontSizeSm
                                }
                            }
                        }

                        // Specific recorder errors
                        Repeater {
                            model: modelData.hasError ? modelData.errors : []
                            delegate: RowLayout {
                                Layout.fillWidth: true
                                Layout.leftMargin: 18
                                spacing: 6

                                Text {
                                    text: "•"
                                    color: Theme.danger
                                    font.bold: true
                                    font.pixelSize: Theme.settingsHintFontSize
                                }

                                Text {
                                    text: modelData.target ? (modelData.target + ": " + modelData.details) : modelData.details
                                    color: Theme.danger
                                    font.pixelSize: Theme.settingsHintFontSize
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }
                }

                ScrollIndicator.vertical: ScrollIndicator {}
            }
        }

        // Placeholder State when there are no records
        ColumnLayout {
            visible: recorderListView.count === 0 && !NvrStatusManager.isChecking
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 12
            Layout.alignment: Qt.AlignVCenter

            Rectangle {
                Layout.alignment: Qt.AlignHCenter
                width: 48
                height: 48
                radius: 24
                color: Theme.bgWindow
                border.color: Theme.border
                border.width: 2

                Text {
                    anchors.centerIn: parent
                    text: "i"
                    color: Theme.textMuted
                    font.bold: true
                    font.pixelSize: 24
                }
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                text: qsTr("LNG_00103")
                color: Theme.textPrimary
                font.pixelSize: Theme.settingsBodyFontSize
                font.bold: true
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
            }

            Text {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: true
                text: qsTr("LNG_00102")
                color: Theme.textMuted
                font.pixelSize: Theme.settingsHintFontSize
                wrapMode: Text.WordWrap
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    footer: Rectangle {
        implicitHeight: Theme.dialogFooterHeight
        color: Theme.bgDialogHeader
        border.color: Theme.border
        border.width: 1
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

            SettingsButton {
                id: checkNowBtn
                variant: "primary"
                size: "md"
                text: qsTr("LNG_00101")
                enabled: !NvrStatusManager.isChecking
                onClicked: NvrStatusManager.checkNow()
            }

            Item { Layout.fillWidth: true }

            SettingsButton {
                id: closeBtn
                variant: "secondary"
                size: "md"
                text: qsTr("LNG_00100")
                Layout.minimumWidth: 88
                onClicked: nvrStatusDialog.close()
            }
        }
    }
}
