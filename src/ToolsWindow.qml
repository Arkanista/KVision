import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import Qt.labs.settings 1.0
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Themes 1.0
import CCTV_Viewer.Utils 1.0

Window {
    id: toolsWindow
    title: qsTr("LNG_00299")
    width: 460
    height: Math.min((Screen.desktopAvailableHeight > 0 ? Screen.desktopAvailableHeight - 80 : 860), 820)
    minimumWidth: 420
    minimumHeight: 520
    color: "#0f151b"
    x: rootWindow.x + (rootWindow.width - width) / 2
    y: Math.max(24, rootWindow.y + (rootWindow.height - height) / 2)

    readonly property var activeLayout: Utils.currentLayout()
    readonly property var activeModel: Utils.currentModel()
    readonly property int activeVpIdx: (activeLayout && activeLayout.focusIndex >= 0) ? activeLayout.focusIndex : -1
    readonly property var activeItem: (activeModel && activeVpIdx >= 0 && activeVpIdx < activeModel.count) ? activeModel.get(activeVpIdx) : null
    readonly property bool isAuxActive: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.activeLayoutWindow && rootWindow.activeLayoutWindow !== rootWindow)
    readonly property bool isActiveWindowFullScreen: isAuxActive
        ? (rootWindow.activeLayoutWindow.visibility === Window.FullScreen)
        : Context.config.fullScreen

    property int overrideCount: 0

    function refreshOverrideCount() {
        overrideCount = (toolsWindow.activeModel && typeof rootWindow !== "undefined" && rootWindow)
            ? rootWindow.countViewportFillOverrides(toolsWindow.activeModel) : 0;
    }

    onActiveModelChanged: refreshOverrideCount()
    onVisibleChanged: {
        if (visible) {
            refreshOverrideCount();
            toolsKeyScope.forceActiveFocus();
        }
    }
    Component.onCompleted: refreshOverrideCount()

    Connections {
        target: toolsWindow.activeModel
        function onDataChanged() { toolsWindow.refreshOverrideCount(); }
        function onRowsInserted() { toolsWindow.refreshOverrideCount(); }
        function onRowsRemoved() { toolsWindow.refreshOverrideCount(); }
        function onModelReset() { toolsWindow.refreshOverrideCount(); }
    }

    Settings {
        id: optionsPanelSettings
        fileName: Context.config.fileName
        // Legacy QSettings category kept for backwards compatibility with existing user configs
        category: "SideBar"
        property string windowDivision
    }

    FocusScope {
        id: toolsKeyScope
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: toolsWindow.close()

        ScrollView {
            id: page1ScrollView
            anchors.fill: parent
            anchors.margins: 14
            clip: true
            contentWidth: availableWidth

        ScrollBar.vertical: StyledScrollBar {
            id: toolsScrollBar
            scrollView: page1ScrollView
        }

        ColumnLayout {
            id: page1Layout
            width: page1ScrollView.availableWidth - (toolsScrollBar.visible ? 16 : 0)
            spacing: 10

            // Header + active layout badge
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: qsTr("LNG_00299")
                    color: "#00f5d4"
                    font {
                        pixelSize: 16
                        bold: true
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: activeLayoutRow.implicitHeight + 10
                    radius: 6
                    color: "#141a21"
                    border.color: toolsWindow.activeModel ? "#1f4e52" : "#2a3540"
                    border.width: 1

                    RowLayout {
                        id: activeLayoutRow
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        spacing: 8

                        Rectangle {
                            width: 8
                            height: 8
                            radius: 4
                            color: toolsWindow.activeModel ? "#00f5d4" : "#6b7c8c"
                        }

                        Text {
                            Layout.fillWidth: true
                            text: {
                                if (!toolsWindow.activeModel) return qsTr("LNG_00817");
                                var modelName = (toolsWindow.activeModel.name && toolsWindow.activeModel.name !== "")
                                    ? toolsWindow.activeModel.name : qsTr("LNG_00299");
                                if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.formatLayoutViewLabel) {
                                    var foundIdx = -1;
                                    if (typeof layoutsCollectionModel !== "undefined" && layoutsCollectionModel) {
                                        for (var li = 0; li < layoutsCollectionModel.count; ++li) {
                                            if (layoutsCollectionModel.get(li) === toolsWindow.activeModel) {
                                                foundIdx = li;
                                                break;
                                            }
                                        }
                                    }
                                    modelName = rootWindow.formatLayoutViewLabel(foundIdx, toolsWindow.activeModel);
                                }
                                return modelName + "  •  " + toolsWindow.activeModel.size.width + "×" + toolsWindow.activeModel.size.height;
                            }
                            color: toolsWindow.activeModel ? "#e2e8f0" : "#8898a6"
                            font.pixelSize: 12
                            font.bold: toolsWindow.activeModel !== null
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            // Section 1: Video Fit / Aspect Ratio (always enabled, synced with OptionsPanel, right-click menu & ViewportSettingsDialog)
            GroupBox {
                title: qsTr("LNG_00785")
                Layout.fillWidth: true

                background: Rectangle {
                    color: "#141a21"
                    border.color: "#2a3540"
                    border.width: 1
                    radius: 8
                }
                label: Text {
                    text: parent.title
                    color: "#00f5d4"
                    font.bold: true
                    font.pixelSize: 12
                }

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 8

                    // Global default
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5

                        Text {
                            text: qsTr("LNG_00818")
                            color: "#a0aec0"
                            font.pixelSize: 11
                            font.bold: true
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Repeater {
                                model: [
                                    { mode: "fill", label: QT_TR_NOOP("LNG_00786") },
                                    { mode: "fit", label: QT_TR_NOOP("LNG_00787") },
                                    { mode: "stretch", label: QT_TR_NOOP("LNG_00788") }
                                ]
                                delegate: Button {
                                    id: globalFillBtn
                                    text: qsTr(modelData.label)
                                    highlighted: generalSettings.videoFillMode === modelData.mode
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1
                                    Layout.minimumWidth: 0
                                    implicitHeight: 32
                                    contentItem: Text {
                                        text: globalFillBtn.text
                                        color: globalFillBtn.highlighted ? "#00f5d4" : "#cfd8dc"
                                        font.bold: globalFillBtn.highlighted
                                        font.pixelSize: 11
                                        elide: Text.ElideRight
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        radius: 6
                                        implicitHeight: 32
                                        color: globalFillBtn.down ? "#cc121214" : (globalFillBtn.highlighted ? "#122b2e" : (globalFillBtn.hovered ? "#2a3540" : "#1c242c"))
                                        border.color: globalFillBtn.highlighted ? "#00f5d4" : (globalFillBtn.hovered ? "#4f6272" : "#2a3540")
                                        border.width: globalFillBtn.highlighted ? 1.5 : 1
                                    }
                                    onClicked: {
                                        generalSettings.videoFillMode = modelData.mode;
                                        Context.writeSetting("", "videoFillMode", modelData.mode);
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: "#22303c"
                    }

                    // Selected viewport override
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5

                        Text {
                            Layout.fillWidth: true
                            text: toolsWindow.activeItem
                                  ? qsTr("LNG_00819").arg(toolsWindow.activeVpIdx + 1)
                                  : qsTr("LNG_00820")
                            color: toolsWindow.activeItem ? "#e2e8f0" : "#788896"
                            font.pixelSize: 11
                            font.bold: toolsWindow.activeItem !== null
                            wrapMode: Text.WordWrap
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
                                    id: vpFillBtn
                                    text: qsTr(modelData.label)
                                    enabled: toolsWindow.activeItem !== null
                                    highlighted: toolsWindow.activeItem !== null && (String(toolsWindow.activeItem.videoFillMode || "") === modelData.mode)
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1
                                    Layout.minimumWidth: 0
                                    implicitHeight: 30
                                    opacity: enabled ? 1.0 : 0.45
                                    contentItem: Text {
                                        text: vpFillBtn.text
                                        color: vpFillBtn.highlighted ? "#00f5d4" : "#cfd8dc"
                                        font.bold: vpFillBtn.highlighted
                                        font.pixelSize: 10
                                        elide: Text.ElideRight
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        radius: 5
                                        implicitHeight: 30
                                        color: vpFillBtn.down ? "#cc121214" : (vpFillBtn.highlighted ? "#122b2e" : (vpFillBtn.hovered ? "#2a3540" : "#1c242c"))
                                        border.color: vpFillBtn.highlighted ? "#00f5d4" : (vpFillBtn.hovered ? "#4f6272" : "#2a3540")
                                        border.width: vpFillBtn.highlighted ? 1.5 : 1
                                    }
                                    onClicked: {
                                        if (toolsWindow.activeItem) {
                                            toolsWindow.activeItem.videoFillMode = modelData.mode;
                                            toolsWindow.refreshOverrideCount();
                                        }
                                    }
                                }
                            }
                        }

                        Button {
                            id: resetOverridesBtn
                            text: qsTr("LNG_00822").arg(toolsWindow.overrideCount)
                            visible: toolsWindow.overrideCount > 0
                            enabled: toolsWindow.activeModel !== null && toolsWindow.overrideCount > 0
                            Layout.fillWidth: true
                            implicitHeight: 28
                            Layout.topMargin: 2
                            contentItem: Text {
                                text: resetOverridesBtn.text
                                color: resetOverridesBtn.hovered ? "#ffffff" : "#ffb74d"
                                font.pixelSize: 11
                                font.bold: true
                                elide: Text.ElideRight
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                radius: 5
                                implicitHeight: 28
                                color: resetOverridesBtn.pressed ? "#3d2614" : (resetOverridesBtn.hovered ? "#4d2f18" : "#261b12")
                                border.color: resetOverridesBtn.hovered ? "#ff9e2c" : "#6b471e"
                                border.width: 1
                            }
                            onClicked: {
                                toolsWindow.refreshOverrideCount();
                                if (toolsWindow.activeModel && toolsWindow.overrideCount > 0) {
                                    resetLayoutOverridesDialog.open();
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        height: 1
                        color: "#22303c"
                    }

                    // Per-layout GPU / CPU decoding override
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5

                        Text {
                            Layout.fillWidth: true
                            text: qsTr("LNG_00887")
                            color: "#a0aec0"
                            font.pixelSize: 11
                            font.bold: true
                        }

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Repeater {
                                model: [
                                    { mode: "", label: QT_TR_NOOP("LNG_00856") },
                                    { mode: "gpu", label: QT_TR_NOOP("LNG_00857") },
                                    { mode: "cpu", label: QT_TR_NOOP("LNG_00858") }
                                ]
                                delegate: Button {
                                    id: layoutHwBtn
                                    text: qsTr(modelData.label)
                                    enabled: toolsWindow.activeModel !== null
                                    highlighted: toolsWindow.activeModel !== null && (String(toolsWindow.activeModel.videoDecodingMode || "") === modelData.mode)
                                    Layout.fillWidth: true
                                    Layout.preferredWidth: 1
                                    Layout.minimumWidth: 0
                                    implicitHeight: 30
                                    contentItem: Text {
                                        text: layoutHwBtn.text
                                        color: !layoutHwBtn.enabled ? "#55606d" : (layoutHwBtn.highlighted ? (modelData.mode === "gpu" ? "#22c55e" : "#00f5d4") : "#cfd8dc")
                                        font.bold: layoutHwBtn.highlighted
                                        font.pixelSize: 11
                                        elide: Text.ElideRight
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        radius: 6
                                        implicitHeight: 30
                                        color: layoutHwBtn.down ? "#cc121214" : (layoutHwBtn.highlighted ? (modelData.mode === "gpu" ? "#102819" : "#122b2e") : (layoutHwBtn.hovered ? "#2a3540" : "#1c242c"))
                                        border.color: !layoutHwBtn.enabled ? "#202a33" : (layoutHwBtn.highlighted ? (modelData.mode === "gpu" ? "#22c55e" : "#00f5d4") : (layoutHwBtn.hovered ? "#4f6272" : "#2a3540"))
                                        border.width: layoutHwBtn.highlighted ? 1.5 : 1
                                    }
                                    onClicked: {
                                        if (toolsWindow.activeModel) {
                                            toolsWindow.activeModel.videoDecodingMode = modelData.mode;
                                            if (modelData.mode === "gpu" && typeof VideoDecoding !== "undefined" && !VideoDecoding.checked && !VideoDecoding.checking) {
                                                VideoDecoding.check();
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // Unlock switch for destructive layout editing operations
            Switch {
                id: toolsUnlockSwitch
                text: qsTr("LNG_00298")
                checked: false
                Layout.fillWidth: true

                indicator: Rectangle {
                    implicitWidth: 40
                    implicitHeight: 20
                    x: toolsUnlockSwitch.leftPadding
                    y: parent.height / 2 - height / 2
                    radius: 10
                    color: toolsUnlockSwitch.checked ? "#ff7a00" : "#1c242c"
                    border.color: toolsUnlockSwitch.checked ? "#ff9e00" : "#2a3540"
                    border.width: 1

                    Rectangle {
                        x: toolsUnlockSwitch.checked ? parent.width - width - 2 : 2
                        y: 2
                        width: 16
                        height: 16
                        radius: 8
                        color: "white"

                        Behavior on x {
                            NumberAnimation { duration: 150 }
                        }
                    }
                }

                contentItem: Text {
                    text: toolsUnlockSwitch.text
                    font.pixelSize: 12
                    font.bold: true
                    color: toolsUnlockSwitch.checked ? "#ff7a00" : "#a0aec0"
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: toolsUnlockSwitch.indicator.width + toolsUnlockSwitch.spacing
                }
            }

            // Section 2: Window Division
            GroupBox {
                title: qsTr("LNG_00297")
                enabled: toolsUnlockSwitch.checked && toolsWindow.activeModel !== null && !(toolsWindow.activeLayout && toolsWindow.activeLayout.fullScreenIndex >= 0)
                Layout.fillWidth: true

                background: Rectangle {
                    color: "#141a21"
                    border.color: "#2a3540"
                    border.width: 1
                    radius: 8
                }
                label: Text {
                    text: parent.title
                    color: "#00f5d4"
                    font.bold: true
                    font.pixelSize: 12
                }

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 8

                    CheckBox {
                        id: unlockGridCheck
                        text: qsTr("LNG_00823")
                        checked: !generalSettings.lockGridSize
                        Layout.fillWidth: true
                        onToggled: {
                            generalSettings.lockGridSize = !checked;
                            Context.writeSetting("", "lockGridSize", generalSettings.lockGridSize);
                            checked = Qt.binding(function() { return !generalSettings.lockGridSize; });
                        }
                        contentItem: Text {
                            text: unlockGridCheck.text
                            color: unlockGridCheck.checked ? "#00f5d4" : "#a0aec0"
                            font.pixelSize: 11
                            font.bold: unlockGridCheck.checked
                            verticalAlignment: Text.AlignVCenter
                            leftPadding: unlockGridCheck.indicator.width + unlockGridCheck.spacing
                        }
                    }

                    GridLayout {
                        columns: 3
                        Layout.fillWidth: true
                        rowSpacing: 8
                        columnSpacing: 8

                        ListModel {
                            id: divisionModel

                            ListElement { size: "1x1" }
                            ListElement { size: "2x2" }
                            ListElement { size: "3x3" }
                            ListElement { size: "4x4" }
                            ListElement { size: "5x5" }
                            ListElement { size: "6x6" }
                            ListElement { size: "7x7" }
                            ListElement { size: "8x8" }
                            ListElement { size: "9x9" }

                            Component.onCompleted: {
                                fromJSValue(optionsPanelSettings.windowDivision);
                                divisionModel.dataChanged.connect(() => {
                                    optionsPanelSettings.windowDivision = JSON.stringify(toJSValue());
                                });
                            }

                            function fromJSValue(model) {
                                var arr;
                                try {
                                    if (model && model.length > 0) {
                                        arr = JSON.parse(model);
                                    }
                                } catch(err) {
                                    Utils.log_error(qsTr("LNG_00219"));
                                }

                                if (arr instanceof Array) {
                                    for (var i = 0; i < arr.length && i < divisionModel.count; ++i) {
                                        divisionModel.set(i, arr[i]);
                                    }
                                }
                            }

                            function toJSValue() {
                                var arr = [];
                                for (var i = 0; i < divisionModel.count; ++i) {
                                    arr[i] = divisionModel.get(i);
                                }
                                return arr;
                            }
                        }

                        Repeater {
                            model: divisionModel
                            delegate: Item {
                                id: divisionItem
                                implicitWidth: 100
                                implicitHeight: 30
                                Layout.fillWidth: true

                                Keys.onEscapePressed: {
                                    event.accepted = divisionTextField.visible;
                                    divisionTextField.cancel();
                                }
                                Keys.onPressed: {
                                    if (event.key === Qt.Key_F2) {
                                        divisionTextField.edit();
                                    }
                                }

                                Button {
                                    id: gridCellBtn
                                    text: size
                                    highlighted: toolsWindow.activeModel !== null && toolsWindow.activeModel.size === str2size(size)
                                    enabled: !generalSettings.lockGridSize
                                    anchors.fill: parent
                                    onClicked: {
                                        if (toolsWindow.activeModel) {
                                            toolsWindow.activeModel.size = str2size(size);
                                        }
                                    }
                                    onPressAndHold: divisionTextField.edit()

                                    background: Rectangle {
                                        color: gridCellBtn.pressed ? "#cc121214" : (gridCellBtn.highlighted ? "#ff7a00" : (gridCellBtn.hovered ? "#3a4550" : "#1c242c"))
                                        radius: 6
                                        border.color: gridCellBtn.highlighted ? "#ff9e00" : (gridCellBtn.hovered ? "#8898a6" : "#2a3540")
                                        border.width: 1
                                        opacity: gridCellBtn.enabled ? 1.0 : 0.4
                                    }
                                    contentItem: Text {
                                        text: gridCellBtn.text
                                        color: gridCellBtn.enabled ? (gridCellBtn.highlighted ? "#ffffff" : (gridCellBtn.hovered ? "#ffffff" : "#a0aec0")) : "#555555"
                                        font.bold: gridCellBtn.highlighted
                                        font.pixelSize: 11
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }

                                    ToolTip.delay: Compact.toolTipDelay
                                    ToolTip.timeout: Compact.toolTipTimeout
                                    ToolTip.visible: hovered
                                    ToolTip.text: qsTr("LNG_00296")
                                }

                                TextField {
                                    id: divisionTextField
                                    visible: false
                                    anchors.fill: parent
                                    horizontalAlignment: TextInput.AlignHCenter
                                    selectByMouse: true
                                    color: "white"
                                    background: Rectangle {
                                        color: "#0f151b"
                                        radius: 6
                                        border.color: "#ff7a00"
                                        border.width: 1
                                    }
                                    onEditingFinished: {
                                        visible = false;
                                        if (str2size(text)) {
                                            size = text;
                                        }
                                    }

                                    function edit() {
                                        text = size;
                                        visible = true;
                                        forceActiveFocus();
                                    }
                                    function cancel() {
                                        text = size;
                                        visible = false;
                                    }
                                }

                                function str2size(str) {
                                    var separatorTr = qsTr("LNG_00295");
                                    var regexp = new RegExp("^[1-9][x%1][1-9]$".arg(separatorTr));
                                    if (regexp.test(str)) {
                                        var parts = str.split(new RegExp("[x%1]".arg(separatorTr)));
                                        return Qt.size(parts[0], parts[1]);
                                    }
                                    return null;
                                }
                            }
                        }
                    }
                }
            }

            // Section 3: Grid Operations (Merge & Split)
            GroupBox {
                title: qsTr("LNG_00293")
                enabled: toolsUnlockSwitch.checked && toolsWindow.activeLayout !== null
                Layout.fillWidth: true

                background: Rectangle {
                    color: "#141a21"
                    border.color: "#2a3540"
                    border.width: 1
                    radius: 8
                }
                label: Text {
                    text: parent.title
                    color: "#00f5d4"
                    font.bold: true
                    font.pixelSize: 12
                }

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Button {
                            id: btnMergeCells
                            text: qsTr("LNG_00292")
                            enabled: toolsWindow.activeLayout ? toolsWindow.activeLayout.mergeCells(true) : false
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0
                            implicitHeight: 34
                            onClicked: if (toolsWindow.activeLayout) toolsWindow.activeLayout.mergeCells()
                            background: Rectangle {
                                color: !btnMergeCells.enabled ? "#cc1c242c" : (btnMergeCells.pressed ? "#cc121214" : (btnMergeCells.hovered ? "#059669" : "#10b981"))
                                radius: 6
                                border.color: !btnMergeCells.enabled ? "#2a3540" : (btnMergeCells.hovered ? "#34d399" : "#059669")
                                border.width: 1
                                opacity: btnMergeCells.enabled ? 1.0 : 0.45
                            }
                            contentItem: Text {
                                text: btnMergeCells.text
                                color: btnMergeCells.enabled ? "#ffffff" : "#6b7c8c"
                                font.bold: btnMergeCells.enabled
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }

                        Button {
                            id: btnSplitCell
                            text: qsTr("LNG_00824")
                            enabled: toolsWindow.activeItem !== null && (toolsWindow.activeItem.columnSpan > 1 || toolsWindow.activeItem.rowSpan > 1)
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0
                            implicitHeight: 34
                            onClicked: {
                                if (toolsWindow.activeLayout && toolsWindow.activeVpIdx >= 0) {
                                    toolsWindow.activeLayout.splitAt(toolsWindow.activeVpIdx);
                                }
                            }
                            background: Rectangle {
                                color: !btnSplitCell.enabled ? "#cc1c242c" : (btnSplitCell.pressed ? "#cc121214" : (btnSplitCell.hovered ? "#0284c7" : "#0369a1"))
                                radius: 6
                                border.color: !btnSplitCell.enabled ? "#2a3540" : (btnSplitCell.hovered ? "#38bdf8" : "#0284c7")
                                border.width: 1
                                opacity: btnSplitCell.enabled ? 1.0 : 0.45
                            }
                            contentItem: Text {
                                text: btnSplitCell.text
                                color: btnSplitCell.enabled ? "#ffffff" : "#6b7c8c"
                                font.bold: btnSplitCell.enabled
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }

                    Text {
                        text: qsTr("LNG_00825")
                        color: "#8a96a3"
                        font.pixelSize: 11
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
            }

            // Section 4: Geometry Ratio & Full Screen
            GroupBox {
                title: qsTr("LNG_00294")
                Layout.fillWidth: true

                background: Rectangle {
                    color: "#141a21"
                    border.color: "#2a3540"
                    border.width: 1
                    radius: 8
                }
                label: Text {
                    text: parent.title
                    color: "#00f5d4"
                    font.bold: true
                    font.pixelSize: 12
                }

                ColumnLayout {
                    anchors.fill: parent
                    spacing: 8

                    RowLayout {
                        spacing: 8
                        Layout.fillWidth: true
                        enabled: toolsUnlockSwitch.checked && toolsWindow.activeModel !== null

                        Button {
                            id: btn16_9
                            text: qsTr("LNG_00459")
                            highlighted: toolsWindow.activeModel !== null && toolsWindow.activeModel.aspectRatio === Qt.size(16, 9)
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0
                            implicitHeight: 32
                            opacity: enabled ? 1.0 : 0.45
                            onClicked: {
                                if (toolsWindow.activeModel) {
                                    toolsWindow.activeModel.aspectRatio = Qt.size(16, 9);
                                    rootWindow.setRootWindowRatio(toolsWindow.activeModel.aspectRatio);
                                }
                            }
                            background: Rectangle {
                                color: btn16_9.pressed ? "#cc121214" : (btn16_9.highlighted ? "#00b4d8" : (btn16_9.hovered ? "#3a4550" : "#1c242c"))
                                radius: 6
                                border.color: btn16_9.highlighted ? "#00f5d4" : (btn16_9.hovered ? "#8898a6" : "#2a3540")
                                border.width: 1
                            }
                            contentItem: Text {
                                text: btn16_9.text
                                color: btn16_9.highlighted ? "#ffffff" : (btn16_9.hovered ? "#ffffff" : "#a0aec0")
                                font.bold: btn16_9.highlighted
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                        Button {
                            id: btn4_3
                            text: qsTr("LNG_00458")
                            highlighted: toolsWindow.activeModel !== null && toolsWindow.activeModel.aspectRatio === Qt.size(4, 3)
                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.minimumWidth: 0
                            implicitHeight: 32
                            opacity: enabled ? 1.0 : 0.45
                            onClicked: {
                                if (toolsWindow.activeModel) {
                                    toolsWindow.activeModel.aspectRatio = Qt.size(4, 3);
                                    rootWindow.setRootWindowRatio(toolsWindow.activeModel.aspectRatio);
                                }
                            }
                            background: Rectangle {
                                color: btn4_3.pressed ? "#cc121214" : (btn4_3.highlighted ? "#00b4d8" : (btn4_3.hovered ? "#3a4550" : "#1c242c"))
                                radius: 6
                                border.color: btn4_3.highlighted ? "#00f5d4" : (btn4_3.hovered ? "#8898a6" : "#2a3540")
                                border.width: 1
                            }
                            contentItem: Text {
                                text: btn4_3.text
                                color: btn4_3.highlighted ? "#ffffff" : (btn4_3.hovered ? "#ffffff" : "#a0aec0")
                                font.bold: btn4_3.highlighted
                                font.pixelSize: 11
                                elide: Text.ElideRight
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }

                    Button {
                        id: btnFullScreen
                        text: qsTr("LNG_00011")
                        highlighted: toolsWindow.isActiveWindowFullScreen
                        Layout.fillWidth: true
                        implicitHeight: 32
                        onClicked: {
                            if (toolsWindow.isAuxActive) {
                                var aux = rootWindow.activeLayoutWindow;
                                aux.visibility = (aux.visibility === Window.FullScreen) ? Window.Windowed : Window.FullScreen;
                            } else {
                                Context.config.fullScreen = !Context.config.fullScreen;
                            }
                        }
                        background: Rectangle {
                            color: btnFullScreen.pressed ? "#cc121214" : (btnFullScreen.highlighted ? "#00b4d8" : (btnFullScreen.hovered ? "#3a4550" : "#1c242c"))
                            radius: 6
                            border.color: btnFullScreen.highlighted ? "#00f5d4" : (btnFullScreen.hovered ? "#8898a6" : "#2a3540")
                            border.width: 1
                        }
                        contentItem: Text {
                            text: btnFullScreen.text
                            color: btnFullScreen.highlighted ? "#ffffff" : (btnFullScreen.hovered ? "#ffffff" : "#a0aec0")
                            font.bold: btnFullScreen.highlighted
                            font.pixelSize: 11
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }
            }
        }
    }
    }

    ConfirmDialog {
        id: resetLayoutOverridesDialog
        title: qsTr("LNG_00827")
        iconSource: "qrc:/images/icon-warning.svg"
        message: qsTr("LNG_00830").arg(toolsWindow.overrideCount)
        onClosed: toolsKeyScope.forceActiveFocus()
        onAccepted: {
            if (toolsWindow.activeModel) {
                rootWindow.resetViewportFillOverrides(toolsWindow.activeModel);
                toolsWindow.refreshOverrideCount();
            }
        }
    }
}
