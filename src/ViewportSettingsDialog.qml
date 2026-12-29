import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Utils 1.0
import CCTV_Viewer.Themes 1.0

Dialog {
    id: viewportSettingsDialog
    title: qsTr("LNG_00463")
    modal: true
    anchors.centerIn: parent
    width: Math.min(parent ? Math.max(360, parent.width - 32) : 560, 560)

    leftPadding: 16
    rightPadding: 16
    topPadding: 16
    bottomPadding: 16

    property int index: -1
    property bool isRemoteRecorderViewport: false
    property string selectedVideoFillMode: ""

    function findRecorderForUrl(urlStr) {
        return (typeof rootWindow !== "undefined" && rootWindow && rootWindow.findRecorderByUrl)
            ? rootWindow.findRecorderByUrl(urlStr) : null;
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
            text: viewportSettingsDialog.title + (index >= 0 ? " #" + (index + 1) : "")
            color: Theme.settingsSectionTitleColor
            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
            font.pixelSize: Theme.settingsSectionTitleSize
            verticalAlignment: Text.AlignVCenter
        }
    }

    onVisibleChanged: {
        if (visible) {
            loadSettings();
        }
    }

    contentItem: ColumnLayout {
        spacing: 16

        // Camera Streams Configuration
        SettingsCard {
            title: qsTr("LNG_00305")
            Layout.fillWidth: true

            ColumnLayout {
                anchors.fill: parent
                spacing: 10

                ColumnLayout {
                    spacing: 4
                    Layout.fillWidth: true
                    Label {
                        text: qsTr("LNG_00304")
                        color: Theme.textPrimary
                        font.pixelSize: Theme.settingsBodyFontSize
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                    TextField {
                        id: primaryUrlField
                        selectByMouse: true
                        Layout.fillWidth: true
                        implicitHeight: Math.max(32, Theme.inputHeight)
                        font.pixelSize: Theme.settingsBodyFontSize
                        placeholderText: "rtsp://..."
                        onTextChanged: {
                            var rec = viewportSettingsDialog.findRecorderForUrl(text);
                            viewportSettingsDialog.isRemoteRecorderViewport = !!(rec && rec.remoteRecorder);
                        }
                    }
                }

                ColumnLayout {
                    spacing: 4
                    Layout.fillWidth: true
                    Label {
                        text: qsTr("LNG_00303")
                        color: Theme.textPrimary
                        font.pixelSize: Theme.settingsBodyFontSize
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                    TextField {
                        id: secondaryUrlField
                        selectByMouse: true
                        Layout.fillWidth: true
                        implicitHeight: Math.max(32, Theme.inputHeight)
                        font.pixelSize: Theme.settingsBodyFontSize
                        placeholderText: "rtsp://..."
                    }
                }
            }
        }

        // Channel Viewport Settings
        SettingsCard {
            title: qsTr("LNG_00462")
            Layout.fillWidth: true

            ColumnLayout {
                anchors.fill: parent
                spacing: 12

                ColumnLayout {
                    spacing: 4
                    Layout.fillWidth: true

                    Label {
                        text: qsTr("LNG_00461")
                        color: Theme.textPrimary
                        font.pixelSize: Theme.settingsBodyFontSize
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    TextField {
                        id: channelAVFormatOptions
                        selectByMouse: true
                        enabled: !viewportSettingsDialog.isRemoteRecorderViewport
                        Layout.fillWidth: true
                        implicitHeight: Math.max(32, Theme.inputHeight)
                        font.pixelSize: Theme.settingsBodyFontSize
                    }

                    Text {
                        visible: viewportSettingsDialog.isRemoteRecorderViewport
                        text: qsTr("LNG_00584")
                        color: Theme.accent
                        font.pixelSize: Theme.settingsHintFontSize
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }

                    CheckBox {
                        id: channelIgnoreGlobalAVFormatOptions
                        text: qsTr("LNG_00460")
                        enabled: !viewportSettingsDialog.isRemoteRecorderViewport
                        checked: false
                        opacity: enabled ? 1.0 : 0.45
                        font.pixelSize: Theme.settingsBodyFontSize
                        Layout.fillWidth: true
                        contentItem: Text {
                            text: channelIgnoreGlobalAVFormatOptions.text
                            font.pixelSize: Theme.settingsBodyFontSize
                            color: Theme.textPrimary
                            wrapMode: Text.WordWrap
                            verticalAlignment: Text.AlignVCenter
                            leftPadding: channelIgnoreGlobalAVFormatOptions.indicator.width + channelIgnoreGlobalAVFormatOptions.spacing
                        }
                    }
                }

                ColumnLayout {
                    spacing: 6
                    Layout.fillWidth: true

                    Label {
                        text: qsTr("LNG_00785")
                        color: Theme.textPrimary
                        font.pixelSize: Theme.settingsBodyFontSize
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    GridLayout {
                        columns: 2
                        Layout.fillWidth: true
                        rowSpacing: 6
                        columnSpacing: 6

                        Repeater {
                            model: [
                                { mode: "", label: QT_TR_NOOP("LNG_00821") },
                                { mode: "fill", label: QT_TR_NOOP("LNG_00786") },
                                { mode: "fit", label: QT_TR_NOOP("LNG_00787") },
                                { mode: "stretch", label: QT_TR_NOOP("LNG_00788") }
                            ]
                            delegate: SettingsButton {
                                id: vpFillModeBtn
                                variant: "toggle"
                                size: "md"
                                text: qsTr(modelData.label)
                                highlighted: viewportSettingsDialog.selectedVideoFillMode === modelData.mode
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                Layout.minimumWidth: 0
                                onClicked: viewportSettingsDialog.selectedVideoFillMode = modelData.mode
                            }
                        }
                    }
                }
            }
        }
    }

    footer: Rectangle {
        implicitHeight: Theme.dialogFooterHeight
        color: Theme.bgDialogHeader
        border.color: Theme.border
        border.width: 1
        radius: Theme.dialogRadius

        // Round only bottom corners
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

            SettingsButton {
                id: cancelBtn
                variant: "secondary"
                size: "md"
                text: qsTr("LNG_00059")
                Layout.minimumWidth: 92
                onClicked: viewportSettingsDialog.reject()
            }

            SettingsButton {
                id: confirmBtn
                variant: "primary"
                size: "md"
                text: qsTr("LNG_00058")
                Layout.minimumWidth: 92
                onClicked: {
                    saveSettings();
                    viewportSettingsDialog.accept();
                }
            }
        }
    }

    function loadSettings() {
        if (index >= 0) {
            var item = Utils.currentModel().get(index);
            if (item) {
                primaryUrlField.text = item.url;
                secondaryUrlField.text = item.secondaryUrl;

                var rec = findRecorderForUrl(item.url);
                isRemoteRecorderViewport = !!(rec && rec.remoteRecorder);

                var options = {};
                if (isRemoteRecorderViewport) {
                    var wanTransport = (rec && (rec.rtspTransport === "tcp" || rec.rtspTransport === "udp")) ? rec.rtspTransport : "tcp";
                    options = {
                        "analyzeduration": 3000000,
                        "probesize": 2000000,
                        "timeout": 15000000,
                        "rw_timeout": 15000000,
                        "demuxer_timeout": 20000000,
                        "flags": "low_delay",
                        "rtsp_transport": wanTransport
                    };
                } else {
                    options = Object.assign({}, item.avFormatOptions);
                    if (Object.keys(options).length === 0) {
                        options = layoutsCollectionSettings.toJSValue("defaultAVFormatOptions");
                    }
                    if (rec) {
                        var transport = rec.rtspTransport || "";
                        if (transport === "tcp" || transport === "udp") {
                            options["rtsp_transport"] = transport;
                        }
                    }
                }

                channelAVFormatOptions.text = Utils.stringifyOptions(options);
                channelIgnoreGlobalAVFormatOptions.checked = item.ignoreGlobalAVFormatOptions;
                selectedVideoFillMode = item.videoFillMode || "";
            } else {
                isRemoteRecorderViewport = false;
                primaryUrlField.text = "";
                secondaryUrlField.text = "";
                channelAVFormatOptions.text = "";
                channelIgnoreGlobalAVFormatOptions.checked = false;
                selectedVideoFillMode = "";
            }
        } else {
            isRemoteRecorderViewport = false;
            primaryUrlField.text = "";
            secondaryUrlField.text = "";
            channelAVFormatOptions.text = "";
            channelIgnoreGlobalAVFormatOptions.checked = false;
            selectedVideoFillMode = "";
        }
    }

    function saveSettings() {
        if (index >= 0) {
            var item = Utils.currentModel().get(index);
            if (item) {
                item.url = primaryUrlField.text;
                item.secondaryUrl = secondaryUrlField.text;
                item.videoFillMode = selectedVideoFillMode;

                if (isRemoteRecorderViewport) {
                    item.avFormatOptions = {};
                    item.ignoreGlobalAVFormatOptions = false;
                    return;
                }

                var options = Utils.parseOptions(channelAVFormatOptions.text);
                var defaultOpts = layoutsCollectionSettings.toJSValue("defaultAVFormatOptions");
                var identical = true;
                if (Object.keys(options).length === Object.keys(defaultOpts).length) {
                    for (var key in options) {
                        if (defaultOpts[key] === undefined || String(defaultOpts[key]) !== String(options[key])) {
                            identical = false;
                            break;
                        }
                    }
                } else {
                    identical = false;
                }
                item.avFormatOptions = identical ? {} : options;
                item.ignoreGlobalAVFormatOptions = channelIgnoreGlobalAVFormatOptions.checked;
            }
        }
    }
}
