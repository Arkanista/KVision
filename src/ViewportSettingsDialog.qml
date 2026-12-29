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
    width: 420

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

        // Prevent bottom corners from rounding in the header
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
            text: viewportSettingsDialog.title + (index >= 0 ? " #" + (index + 1) : "")
            color: Theme.accent
            font.bold: true
            font.pixelSize: 13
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
        GroupBox {
            title: qsTr("LNG_00305")
            Layout.fillWidth: true

            background: Rectangle {
                color: Theme.bgPanel
                border.color: Theme.border
                border.width: 1
                radius: 8
            }
            label: Text {
                text: parent.title
                color: Theme.accent
                font.bold: true
                font.pixelSize: 12
            }

            ColumnLayout {
                anchors.fill: parent
                spacing: 10

                ColumnLayout {
                    spacing: 4
                    Layout.fillWidth: true
                    Label {
                        text: qsTr("LNG_00304")
                        color: Theme.textMuted
                        font.pixelSize: 11
                    }
                    TextField {
                        id: primaryUrlField
                        selectByMouse: true
                        Layout.fillWidth: true
                        color: Theme.textPrimary
                        font.pixelSize: 12
                        placeholderText: "rtsp://..."
                        onTextChanged: {
                            var rec = viewportSettingsDialog.findRecorderForUrl(text);
                            viewportSettingsDialog.isRemoteRecorderViewport = !!(rec && rec.remoteRecorder);
                        }
                        background: Rectangle {
                            color: Theme.bgWindow
                            radius: 4
                            border.color: primaryUrlField.activeFocus ? Theme.primary : Theme.border
                        }
                    }
                }

                ColumnLayout {
                    spacing: 4
                    Layout.fillWidth: true
                    Label {
                        text: qsTr("LNG_00303")
                        color: Theme.textMuted
                        font.pixelSize: 11
                    }
                    TextField {
                        id: secondaryUrlField
                        selectByMouse: true
                        Layout.fillWidth: true
                        color: Theme.textPrimary
                        font.pixelSize: 12
                        placeholderText: "rtsp://..."
                        background: Rectangle {
                            color: Theme.bgWindow
                            radius: 4
                            border.color: secondaryUrlField.activeFocus ? Theme.primary : Theme.border
                        }
                    }
                }
            }
        }

        // Channel Viewport Settings
        GroupBox {
            title: qsTr("LNG_00462")
            Layout.fillWidth: true

            background: Rectangle {
                color: Theme.bgPanel
                border.color: Theme.border
                border.width: 1
                radius: 8
            }
            label: Text {
                text: parent.title
                color: Theme.accent
                font.bold: true
                font.pixelSize: 12
            }

            ColumnLayout {
                anchors.fill: parent
                spacing: 12

                ColumnLayout {
                    spacing: 4
                    Layout.fillWidth: true

                    Label {
                        text: qsTr("LNG_00461")
                        color: Theme.textMuted
                        font.pixelSize: 11
                    }

                    TextField {
                        id: channelAVFormatOptions
                        selectByMouse: true
                        enabled: !viewportSettingsDialog.isRemoteRecorderViewport
                        Layout.fillWidth: true
                        color: enabled ? Theme.textPrimary : Theme.textDisabled
                        font.pixelSize: 12
                        background: Rectangle {
                            color: channelAVFormatOptions.enabled ? Theme.bgWindow : Theme.bgSurfaceAlt
                            radius: 4
                            border.color: channelAVFormatOptions.activeFocus ? Theme.primary : Theme.border
                        }
                    }

                    Text {
                        visible: viewportSettingsDialog.isRemoteRecorderViewport
                        text: qsTr("LNG_00584")
                        color: Theme.accent
                        font.pixelSize: 10
                        wrapMode: Text.Wrap
                        Layout.fillWidth: true
                    }

                    CheckBox {
                        id: channelIgnoreGlobalAVFormatOptions
                        text: qsTr("LNG_00460")
                        enabled: !viewportSettingsDialog.isRemoteRecorderViewport
                        checked: false
                        opacity: enabled ? 1.0 : 0.45
                        contentItem: Text {
                            text: channelIgnoreGlobalAVFormatOptions.text
                            font.pixelSize: 12
                            color: Theme.textMuted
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
                        color: Theme.textMuted
                        font.pixelSize: 11
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 6

                        Repeater {
                            model: [
                                { mode: "", label: QT_TR_NOOP("LNG_00821") },
                                { mode: "fill", label: QT_TR_NOOP("LNG_00786") },
                                { mode: "fit", label: QT_TR_NOOP("LNG_00787") },
                                { mode: "stretch", label: QT_TR_NOOP("LNG_00788") }
                            ]
                            delegate: Button {
                                id: vpFillModeBtn
                                text: qsTr(modelData.label)
                                highlighted: viewportSettingsDialog.selectedVideoFillMode === modelData.mode
                                Layout.fillWidth: true
                                Layout.preferredWidth: 1
                                Layout.minimumWidth: 0
                                implicitHeight: 30
                                contentItem: Text {
                                    text: vpFillModeBtn.text
                                    color: vpFillModeBtn.highlighted ? Theme.accent : Theme.textSecondary
                                    font.bold: vpFillModeBtn.highlighted
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    radius: 5
                                    implicitHeight: 30
                                    color: vpFillModeBtn.down ? Theme.bgPressed : (vpFillModeBtn.highlighted ? Theme.bgSelected : (vpFillModeBtn.hovered ? Theme.bgHover : Theme.bgWindow))
                                    border.color: vpFillModeBtn.highlighted ? Theme.accent : (vpFillModeBtn.hovered ? Theme.borderStrong : Theme.border)
                                    border.width: vpFillModeBtn.highlighted ? 1.5 : 1
                                }
                                onClicked: viewportSettingsDialog.selectedVideoFillMode = modelData.mode
                            }
                        }
                    }
                }
            }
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

            Item { Layout.fillWidth: true }

            Button {
                id: cancelBtn
                text: qsTr("LNG_00059")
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
                    color: cancelBtn.pressed ? Theme.bgPressed : (cancelBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                    radius: 4
                    border.color: Theme.border
                }
                onClicked: viewportSettingsDialog.reject()
            }

            Button {
                id: confirmBtn
                text: qsTr("LNG_00058")
                leftPadding: 14
                rightPadding: 14
                Layout.minimumWidth: 84
                Layout.preferredHeight: 30

                contentItem: Text {
                    text: confirmBtn.text
                    font.bold: true
                    color: Theme.topBarBgColor
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: confirmBtn.pressed ? Theme.accentMuted : (confirmBtn.hovered ? Theme.accentHover : Theme.accent)
                    radius: 4
                }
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
