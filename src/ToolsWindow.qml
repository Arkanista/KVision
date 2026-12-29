import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import Qt.labs.settings 1.0
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Themes 1.0
import CCTV_Viewer.Utils 1.0

ThemedWindow {
    id: toolsWindow
    title: qsTr("LNG_00299")
    width: 460
    height: Math.min((Screen.desktopAvailableHeight > 0 ? Screen.desktopAvailableHeight - 80 : 860), 820)
    minimumWidth: 420
    minimumHeight: 520
    color: Theme.bgWindow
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
            width: Math.max(0, page1ScrollView.availableWidth - 18)
            spacing: 10

            // Header + active layout badge
            ColumnLayout {
                Layout.fillWidth: true
                spacing: 6

                Text {
                    text: qsTr("LNG_00299")
                    color: Theme.settingsPageTitleColor
                    font {
                        pixelSize: Theme.settingsPageTitleSize
                        bold: true
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    implicitHeight: activeLayoutRow.implicitHeight + 12
                    radius: Theme.settingsCardRadius
                    color: Theme.bgPanel
                    border.color: toolsWindow.activeModel ? Theme.accent : Theme.border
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
                            color: toolsWindow.activeModel ? Theme.accent : Theme.textSubtle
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
                            color: toolsWindow.activeModel ? Theme.textSecondary : Theme.textMuted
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

                leftPadding: Theme.settingsCardPadding
                rightPadding: Theme.settingsCardPadding
                bottomPadding: Theme.settingsCardPadding
                topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                background: Rectangle {
                    color: Theme.bgPanel
                    border.color: Theme.border
                    border.width: 1
                    radius: Theme.settingsCardRadius
                }
                label: Text {
                    x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                    y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                    width: parent.availableWidth
                    text: parent.title
                    color: Theme.settingsSectionTitleColor
                    font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                    font.pixelSize: Theme.settingsSectionTitleSize
                    elide: Text.ElideRight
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
                            color: Theme.textMuted
                            font.pixelSize: Theme.settingsHintFontSize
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
                                        color: globalFillBtn.highlighted ? Theme.accent : Theme.textSecondary
                                        font.bold: globalFillBtn.highlighted
                                        font.pixelSize: 11
                                        elide: Text.ElideRight
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        radius: 6
                                        implicitHeight: 32
                                        color: globalFillBtn.down ? Theme.bgPressed : (globalFillBtn.highlighted ? Theme.bgSelected : (globalFillBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                        border.color: globalFillBtn.highlighted ? Theme.accent : (globalFillBtn.hovered ? Theme.borderStrong : Theme.border)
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
                        color: Theme.borderSubtle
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
                            color: toolsWindow.activeItem ? Theme.textSecondary : Theme.textSubtle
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
                                        color: vpFillBtn.highlighted ? Theme.accent : Theme.textSecondary
                                        font.bold: vpFillBtn.highlighted
                                        font.pixelSize: 10
                                        elide: Text.ElideRight
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        radius: 5
                                        implicitHeight: 30
                                        color: vpFillBtn.down ? Theme.bgPressed : (vpFillBtn.highlighted ? Theme.bgSelected : (vpFillBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                        border.color: vpFillBtn.highlighted ? Theme.accent : (vpFillBtn.hovered ? Theme.borderStrong : Theme.border)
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
                                color: resetOverridesBtn.hovered ? Theme.textPrimary : Theme.primaryHighlight
                                font.pixelSize: 11
                                font.bold: true
                                elide: Text.ElideRight
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                radius: 5
                                implicitHeight: 28
                                color: resetOverridesBtn.pressed ? Theme.primaryTint : (resetOverridesBtn.hovered ? Theme.primaryTint : Theme.primaryTint)
                                border.color: resetOverridesBtn.hovered ? Theme.primaryHighlight : Theme.warnBorder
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
                        color: Theme.borderSubtle
                    }

                    // Per-layout GPU / CPU decoding override
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 5

                        Text {
                            Layout.fillWidth: true
                            text: qsTr("LNG_00887")
                            color: Theme.textMuted
                            font.pixelSize: Theme.settingsHintFontSize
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
                                        color: !layoutHwBtn.enabled ? Theme.textDisabled : (layoutHwBtn.highlighted ? (modelData.mode === "gpu" ? Theme.ok : Theme.accent) : Theme.textSecondary)
                                        font.bold: layoutHwBtn.highlighted
                                        font.pixelSize: 11
                                        elide: Text.ElideRight
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        radius: 6
                                        implicitHeight: 30
                                        color: layoutHwBtn.down ? Theme.bgPressed : (layoutHwBtn.highlighted ? (modelData.mode === "gpu" ? Theme.okTint : Theme.bgSelected) : (layoutHwBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                        border.color: !layoutHwBtn.enabled ? Theme.bgSurface : (layoutHwBtn.highlighted ? (modelData.mode === "gpu" ? Theme.ok : Theme.accent) : (layoutHwBtn.hovered ? Theme.borderStrong : Theme.border))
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
                    color: toolsUnlockSwitch.checked ? Theme.primary : Theme.bgSurface
                    border.color: toolsUnlockSwitch.checked ? Theme.primaryHighlight : Theme.border
                    border.width: 1

                    Rectangle {
                        x: toolsUnlockSwitch.checked ? parent.width - width - 2 : 2
                        y: 2
                        width: 16
                        height: 16
                        radius: 8
                        color: Theme.textPrimary

                        Behavior on x {
                            NumberAnimation { duration: 150 }
                        }
                    }
                }

                contentItem: Text {
                    text: toolsUnlockSwitch.text
                    font.pixelSize: 12
                    font.bold: true
                    color: toolsUnlockSwitch.checked ? Theme.primary : Theme.textMuted
                    verticalAlignment: Text.AlignVCenter
                    leftPadding: toolsUnlockSwitch.indicator.width + toolsUnlockSwitch.spacing
                }
            }

            // Section 2: Window Division
            GroupBox {
                title: qsTr("LNG_00297")
                enabled: toolsUnlockSwitch.checked && toolsWindow.activeModel !== null && !(toolsWindow.activeLayout && toolsWindow.activeLayout.fullScreenIndex >= 0)
                Layout.fillWidth: true

                leftPadding: Theme.settingsCardPadding
                rightPadding: Theme.settingsCardPadding
                bottomPadding: Theme.settingsCardPadding
                topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                background: Rectangle {
                    color: Theme.bgPanel
                    border.color: Theme.border
                    border.width: 1
                    radius: Theme.settingsCardRadius
                }
                label: Text {
                    x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                    y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                    width: parent.availableWidth
                    text: parent.title
                    color: Theme.settingsSectionTitleColor
                    font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                    font.pixelSize: Theme.settingsSectionTitleSize
                    elide: Text.ElideRight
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
                            color: unlockGridCheck.checked ? Theme.accent : Theme.textMuted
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
                                        color: gridCellBtn.pressed ? Theme.bgPressed : (gridCellBtn.highlighted ? Theme.primary : (gridCellBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                        radius: 6
                                        border.color: gridCellBtn.highlighted ? Theme.primaryHighlight : (gridCellBtn.hovered ? Theme.textMuted : Theme.border)
                                        border.width: 1
                                        opacity: gridCellBtn.enabled ? 1.0 : 0.4
                                    }
                                    contentItem: Text {
                                        text: gridCellBtn.text
                                        color: gridCellBtn.enabled ? (gridCellBtn.highlighted ? Theme.textOnPrimary : (gridCellBtn.hovered ? Theme.textPrimary : Theme.textSecondary)) : Theme.textDisabled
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
                                    color: Theme.textPrimary
                                    background: Rectangle {
                                        color: Theme.bgWindow
                                        radius: 6
                                        border.color: Theme.primary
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

                leftPadding: Theme.settingsCardPadding
                rightPadding: Theme.settingsCardPadding
                bottomPadding: Theme.settingsCardPadding
                topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                background: Rectangle {
                    color: Theme.bgPanel
                    border.color: Theme.border
                    border.width: 1
                    radius: Theme.settingsCardRadius
                }
                label: Text {
                    x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                    y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                    width: parent.availableWidth
                    text: parent.title
                    color: Theme.settingsSectionTitleColor
                    font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                    font.pixelSize: Theme.settingsSectionTitleSize
                    elide: Text.ElideRight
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
                                color: !btnMergeCells.enabled ? Theme.bgSurfaceAlt : (btnMergeCells.pressed ? Theme.btnOkPressed : (btnMergeCells.hovered ? Theme.btnOkHover : Theme.btnOkBg))
                                radius: 6
                                border.color: !btnMergeCells.enabled ? Theme.border : (btnMergeCells.hovered ? Theme.okBright : Theme.btnOkHover)
                                border.width: 1
                                opacity: btnMergeCells.enabled ? 1.0 : 0.45
                            }
                            contentItem: Text {
                                text: btnMergeCells.text
                                color: btnMergeCells.enabled ? Theme.textOnOk : Theme.textDisabled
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
                                color: !btnSplitCell.enabled ? Theme.bgSurfaceAlt : (btnSplitCell.pressed ? Theme.infoHover : (btnSplitCell.hovered ? Theme.infoBright : Theme.info))
                                radius: 6
                                border.color: !btnSplitCell.enabled ? Theme.border : (btnSplitCell.hovered ? Theme.infoHover : Theme.info)
                                border.width: 1
                                opacity: btnSplitCell.enabled ? 1.0 : 0.45
                            }
                            contentItem: Text {
                                text: btnSplitCell.text
                                color: btnSplitCell.enabled ? (Theme.isDark ? Theme.textOnAccent : "#ffffff") : Theme.textDisabled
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
                        color: Theme.textMuted
                        font.pixelSize: Theme.settingsHintFontSize
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }
            }

            // Section 4: Geometry Ratio & Full Screen
            GroupBox {
                title: qsTr("LNG_00294")
                Layout.fillWidth: true

                leftPadding: Theme.settingsCardPadding
                rightPadding: Theme.settingsCardPadding
                bottomPadding: Theme.settingsCardPadding
                topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                background: Rectangle {
                    color: Theme.bgPanel
                    border.color: Theme.border
                    border.width: 1
                    radius: Theme.settingsCardRadius
                }
                label: Text {
                    x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                    y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                    width: parent.availableWidth
                    text: parent.title
                    color: Theme.settingsSectionTitleColor
                    font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                    font.pixelSize: Theme.settingsSectionTitleSize
                    elide: Text.ElideRight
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
                                color: btn16_9.pressed ? Theme.bgPressed : (btn16_9.highlighted ? Theme.infoBright : (btn16_9.hovered ? Theme.bgHover : Theme.bgSurface))
                                radius: 6
                                border.color: btn16_9.highlighted ? Theme.accent : (btn16_9.hovered ? Theme.textMuted : Theme.border)
                                border.width: 1
                            }
                            contentItem: Text {
                                text: btn16_9.text
                                color: btn16_9.highlighted ? (Theme.isDark ? Theme.textOnAccent : "#ffffff") : (btn16_9.hovered ? Theme.textPrimary : Theme.textMuted)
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
                                color: btn4_3.pressed ? Theme.bgPressed : (btn4_3.highlighted ? Theme.infoBright : (btn4_3.hovered ? Theme.bgHover : Theme.bgSurface))
                                radius: 6
                                border.color: btn4_3.highlighted ? Theme.accent : (btn4_3.hovered ? Theme.textMuted : Theme.border)
                                border.width: 1
                            }
                            contentItem: Text {
                                text: btn4_3.text
                                color: btn4_3.highlighted ? (Theme.isDark ? Theme.textOnAccent : "#ffffff") : (btn4_3.hovered ? Theme.textPrimary : Theme.textMuted)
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
                            color: btnFullScreen.pressed ? Theme.bgPressed : (btnFullScreen.highlighted ? Theme.infoBright : (btnFullScreen.hovered ? Theme.bgHover : Theme.bgSurface))
                            radius: 6
                            border.color: btnFullScreen.highlighted ? Theme.accent : (btnFullScreen.hovered ? Theme.textMuted : Theme.border)
                            border.width: 1
                        }
                        contentItem: Text {
                            text: btnFullScreen.text
                            color: btnFullScreen.highlighted ? (Theme.isDark ? Theme.textOnAccent : "#ffffff") : (btnFullScreen.hovered ? Theme.textPrimary : Theme.textMuted)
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
