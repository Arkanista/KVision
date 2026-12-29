import QtQuick 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import CCTV_Viewer.Themes 1.0

Dialog {
    id: renameDialog

    title: qsTr("LNG_00065")
    modal: true
    parent: Overlay.overlay
    anchors.centerIn: parent
    width: 420

    leftPadding: 16
    rightPadding: 16
    topPadding: 16
    bottomPadding: 16

    property string recorderIp: ""
    property string recorderName: ""
    property int channelId: -1
    property string originalName: ""
    property string currentCustomName: ""

    function openForUrl(cameraUrl) {
        if (opened) return;
        var u = String(cameraUrl || "").trim();
        if (u.indexOf("hikvision://") !== 0) return;
        var rest = u.substring(12);
        var slashIdx = rest.indexOf("/");
        if (slashIdx === -1) return;
        var recIp = rest.substring(0, slashIdx).trim();
        var chId = parseInt(rest.substring(slashIdx + 1));
        if (recIp === "" || isNaN(chId)) return;

        var recName = recIp;
        var origName = "";
        var custName = "";
        var rec = (typeof rootWindow !== "undefined" && rootWindow && rootWindow.findRecorderByIp)
            ? rootWindow.findRecorderByIp(recIp) : null;
        if (rec && rec.cameras) {
            recName = (rec.name && String(rec.name).trim() !== "") ? String(rec.name).trim() : recIp;
            for (var j = 0; j < rec.cameras.length; ++j) {
                if (String(rec.cameras[j].channelId) === String(chId)) {
                    origName = rec.cameras[j].name || "";
                    custName = rec.cameras[j].customName || "";
                    break;
                }
            }
        }

        recorderIp = recIp;
        recorderName = recName;
        channelId = chId;
        originalName = origName;
        currentCustomName = custName;
        customNameField.text = custName || origName || "";
        open();
        customNameField.forceActiveFocus();
        customNameField.selectAll();
    }

    function saveCustomName(newCustomName) {
        if (typeof rootWindow === "undefined" || !rootWindow) return;
        try {
            var jsonStr = rootWindow.hikvisionRecordersJson;
            if (!jsonStr) return;
            var recordersList = JSON.parse(jsonStr);
            var updated = false;
            for (var i = 0; i < recordersList.length; ++i) {
                var rec = recordersList[i];
                if (rec && rec.ip === recorderIp && rec.cameras) {
                    for (var j = 0; j < rec.cameras.length; ++j) {
                        if (String(rec.cameras[j].channelId) === String(channelId)) {
                            if (newCustomName === null || newCustomName === undefined) {
                                delete rec.cameras[j].customName;
                            } else {
                                rec.cameras[j].customName = newCustomName;
                            }
                            updated = true;
                            break;
                        }
                    }
                    if (updated) break;
                }
            }
            if (updated) {
                rootWindow.hikvisionRecordersJson = JSON.stringify(recordersList);
            }
        } catch (e) {
            console.log("[CameraRenameWindow.saveCustomName] Exception:", e);
        }
    }

    background: Rectangle {
        color: Theme.bgSurface
        border.color: Theme.border
        border.width: 1
        radius: 8
    }

    header: Rectangle {
        color: Theme.bgWindow
        height: 42
        implicitHeight: 42
        radius: 8

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 4
            color: Theme.bgWindow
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
            text: renameDialog.title
            color: Theme.accent
            font.bold: true
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
        }
    }

    contentItem: ColumnLayout {
        spacing: 10

        Text {
            text: (renameDialog.recorderName ? (renameDialog.recorderName + "  •  ") : "") + qsTr("LNG_00064").arg(renameDialog.channelId)
            color: Theme.textSecondary
            font.pixelSize: 12
            font.bold: true
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        Text {
            text: qsTr("LNG_00063").arg(renameDialog.originalName ? renameDialog.originalName : qsTr("LNG_00062"))
            color: Theme.textMuted
            font.pixelSize: 11
            elide: Text.ElideRight
            Layout.fillWidth: true
        }

        TextField {
            id: customNameField
            Layout.fillWidth: true
            Layout.preferredHeight: 36
            placeholderText: qsTr("LNG_00061")
            placeholderTextColor: Theme.textDisabled
            color: Theme.textPrimary
            font.pixelSize: 13
            selectByMouse: true
            background: Rectangle {
                color: Theme.bgWindow
                radius: 6
                border.color: customNameField.activeFocus ? Theme.primary : Theme.border
                border.width: 1
            }
            Keys.onReturnPressed: saveBtn.clicked()
            Keys.onEnterPressed: saveBtn.clicked()
        }
    }

    footer: Rectangle {
        implicitHeight: 48
        color: Theme.bgWindow
        border.color: Theme.border
        border.width: 1
        radius: 8

        // Round only bottom corners
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.margins: 1
            height: 4
            color: Theme.bgWindow
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 8

            Button {
                id: resetBtn
                text: qsTr("LNG_00060")
                leftPadding: 14
                rightPadding: 14
                Layout.preferredHeight: 30
                Layout.minimumWidth: 84
                contentItem: Text {
                    text: resetBtn.text
                    color: Theme.primary
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: resetBtn.pressed ? Theme.border : (resetBtn.hovered ? Theme.bgHover : Theme.bgHoverSubtle)
                    radius: 4
                    border.color: Theme.primary
                    border.width: 1
                }
                onClicked: {
                    customNameField.text = renameDialog.originalName || "";
                    customNameField.forceActiveFocus();
                    customNameField.selectAll();
                }
            }

            Item { Layout.fillWidth: true }

            Button {
                id: cancelBtn
                text: qsTr("LNG_00677")
                leftPadding: 14
                rightPadding: 14
                Layout.minimumWidth: 84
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
                    radius: 4
                    border.color: Theme.border
                }
                onClicked: renameDialog.reject()
            }

            Button {
                id: saveBtn
                text: qsTr("LNG_00676")
                leftPadding: 14
                rightPadding: 14
                Layout.minimumWidth: 84
                Layout.preferredHeight: 30
                contentItem: Text {
                    text: saveBtn.text
                    font.bold: true
                    color: Theme.topBarBgColor
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: saveBtn.pressed ? Theme.accentMuted : (saveBtn.hovered ? Theme.accentHover : Theme.accent)
                    radius: 4
                }
                onClicked: {
                    var trimmed = customNameField.text.trim();
                    var shouldClear = (trimmed === "" || trimmed === renameDialog.originalName);
                    renameDialog.saveCustomName(shouldClear ? null : trimmed);
                    renameDialog.accept();
                }
            }
        }
    }
}
