import QtQml 2.12
import QtQuick 2.12
import QtQuick.Window 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Utils 1.0
import CCTV_Viewer.Models 1.0
import CCTV_Viewer.Themes 1.0

ThemedWindow {
    id: auxWindow

    title: qsTr("LNG_00018") + " " + Qt.application.version
    width: 800
    height: 600
    color: Theme.bgWindow

    property bool closeAccepted: false

    onClosing: {
        if (!closeAccepted) {
            close.accepted = false;
            quitConfirmDialog.open();
        }
    }

    property var layoutsModel
    property var generalSettings
    property var layoutsCollectionSettings
    property var optionsWindow
    property var toolsWindow

    property int initialLayoutIndex: -1
    property int initialVisibility: Window.Windowed

    property alias layoutRepeater: layoutRepeater
    property alias stackLayout: stackLayout
    property alias layoutIndex: stackLayout.currentIndex
    property var selectedLayoutModel: null
    property bool topBarAutoCollapse: rootWindow ? !rootWindow.viewSettings.showTopBarByDefault : true

    onLayoutIndexChanged: {
        if (layoutIndex >= 0 && layoutIndex < layoutsModel.count) {
            selectedLayoutModel = layoutsModel.get(layoutIndex);
        } else {
            selectedLayoutModel = null;
        }
    }

    Connections {
        target: auxWindow.layoutsModel
        function onLayoutMoved(from, to) {
            if (rootWindow) {
                auxWindow.layoutIndex = rootWindow.remapIndexAfterMove(auxWindow.layoutIndex, from, to);
            }
        }
    }

    onActiveChanged: {
        if (active) {
            rootWindow.activeLayoutWindow = auxWindow;
        }
    }

    Component.onCompleted: {
        visibility = initialVisibility;
        if (initialLayoutIndex >= 0 && initialLayoutIndex < layoutsModel.count && (!rootWindow || rootWindow.isLayoutIndexVisible(initialLayoutIndex))) {
            layoutIndex = initialLayoutIndex;
        } else {
            layoutIndex = -1;
        }
    }

    function changeGridSize(gridSize) {
        if (selectedLayoutModel) {
            selectedLayoutModel.size = Qt.size(gridSize, gridSize);
        }
    }

    Shortcut {
        sequence: "M"
        onActivated: {
            var activeLayout = Utils.currentLayout();
            if (selectedLayoutModel && activeLayout && activeLayout.focusIndex >= 0) {
                var item = selectedLayoutModel.get(activeLayout.focusIndex);
                var viewport = activeLayout.get(activeLayout.focusIndex);

                if (viewport.hasAudio) {
                    if (item.volume > 0) {
                        item.volume = 0;
                    } else {
                        item.volume = 1;
                    }
                }
            }
        }
    }

    Shortcut {
        sequences: ["F11", StandardKey.FullScreen]
        onActivated: {
            if (visibility === Window.FullScreen) {
                visibility = Window.Windowed;
            } else {
                visibility = Window.FullScreen;
            }
        }
    }

    Shortcut {
        sequence: "Ctrl+N"
        onActivated: rootWindow.openAuxiliaryWindow()
    }

    Shortcut {
        sequences: ["Ctrl+F", "Ctrl+S"]
        onActivated: rootWindow.toggleCameraSearchWindow()
    }

    // Viewports Grid or Placeholder (fills the window)
    Item {
        anchors.fill: parent

        // Placeholder when no view is selected
        Rectangle {
            anchors.fill: parent
            anchors.topMargin: (rootWindow && rootWindow.effectiveTopBarOverlapMode === "push") ? Math.max(0, topToolBar.y + topToolBar.height) : 0
            color: Theme.bgEmptyCanvas
            visible: auxWindow.layoutIndex === -1

            // Accent frame inside empty placeholder
            Rectangle {
                anchors.fill: parent
                anchors.margins: 16
                color: "transparent"
                border.color: Theme.accent
                border.width: 1.5
                radius: Theme.cardRadius
            }

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 12

                Image {
                    Layout.preferredWidth: 64
                    Layout.preferredHeight: 64
                    Layout.alignment: Qt.AlignHCenter
                    sourceSize: Qt.size(64, 64)
                    fillMode: Image.PreserveAspectFit
                    source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.accent) + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><rect x='2' y='3' width='20' height='14' rx='2' ry='2'></rect><line x1='8' y1='21' x2='16' y2='21'></line><line x1='12' y1='17' x2='12' y2='21'></line></svg>"
                }

                Text {
                    text: qsTr("LNG_00017")
                    color: Theme.accent
                    font.bold: true
                    font.pixelSize: Theme.fontSizeTitle
                    Layout.alignment: Qt.AlignHCenter
                }

                Text {
                    text: qsTr("LNG_00016")
                    color: Theme.textMuted
                    font.pixelSize: Theme.fontSizeBase
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        // Viewports Layout container (preserves active streams continuously across layout reordering)
        Item {
            id: stackLayout
            anchors.fill: parent
            anchors.topMargin: (rootWindow && rootWindow.effectiveTopBarOverlapMode === "push") ? Math.max(0, topToolBar.y + topToolBar.height) : 0
            property int currentIndex: -1
            readonly property int count: layoutRepeater.count
            visible: auxWindow.layoutIndex !== -1

            Repeater {
                id: layoutRepeater
                model: layoutsModel

                ViewportsLayout {
                    anchors.fill: parent
                    model: layoutModel
                    visible: (rootWindow && rootWindow.isMovingLayout)
                             ? (model === auxWindow.selectedLayoutModel)
                             : (index === stackLayout.currentIndex)
                    focus: visible
                }
            }
        }
    }

    // --- Absolute positioned hover-slide toolbar ---

    Timer {
        id: keepVisibleTimer
        interval: (rootWindow && rootWindow.viewSettings) ? Math.max(1, rootWindow.viewSettings.topBarPersistenceMs) : 500
        repeat: false
    }

    function triggerTopBarHideDelay() {
        var persistenceMs = (rootWindow && rootWindow.viewSettings) ? rootWindow.viewSettings.topBarPersistenceMs : 500;
        if (persistenceMs > 0) {
            keepVisibleTimer.start();
        } else {
            keepVisibleTimer.stop();
        }
    }

    property bool pointerInTopBar: false

    EventFilter {
        id: auxTopBarPointerFilter
        target: auxWindow
        eventTypes: ["MouseMove", "MouseButtonRelease", "Leave"]
        onEventFiltered: {
            if (properties.type === "Leave") {
                auxViewsArea.clearPointer();
                if (auxWindow.pointerInTopBar) {
                    auxWindow.pointerInTopBar = false;
                    if (auxWindow.topBarAutoCollapse && !hoverArea.containsMouse) {
                        auxWindow.triggerTopBarHideDelay();
                    }
                }
                return;
            }
            if (properties.type === "MouseButtonRelease") {
                auxViewsArea.scheduleSceneClick(properties.x, properties.y);
                return;
            }
            var mx = properties.x;
            var my = properties.y;
            var activeTop = (hoverArea.containsMouse || auxWindow.pointerInTopBar || keepVisibleTimer.running) ? 0 : topToolBar.y;
            var triggerH = (rootWindow && rootWindow.viewSettings) ? rootWindow.viewSettings.topBarTriggerHeight : 12;
            var insideTopTrigger = (my >= 0 && my <= triggerH);
            var insideBar = (mx >= 0 && mx <= topToolBar.width && my >= activeTop && my <= activeTop + topToolBar.height);
            auxViewsArea.updatePointerScenePos(mx, my, insideBar);
            var nowInside = insideTopTrigger || insideBar;
            if (nowInside !== auxWindow.pointerInTopBar) {
                auxWindow.pointerInTopBar = nowInside;
                if (nowInside) {
                    keepVisibleTimer.stop();
                } else if (auxWindow.topBarAutoCollapse && !hoverArea.containsMouse) {
                    auxWindow.triggerTopBarHideDelay();
                }
            }
        }
    }

    // Hover area at the very top edge of the window to slide down the top bar
    MouseArea {
        id: hoverArea
        height: (rootWindow && rootWindow.viewSettings) ? rootWindow.viewSettings.topBarTriggerHeight : 12
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        hoverEnabled: true
        acceptedButtons: Qt.NoButton
        z: 99999
        onContainsMouseChanged: {
            if (containsMouse) {
                keepVisibleTimer.stop();
            } else if (!auxWindow.pointerInTopBar) {
                auxWindow.triggerTopBarHideDelay();
            }
        }
    }

    // Sleek horizontal top bar for settings and grid layout options
    Rectangle {
        id: topToolBar
        readonly property bool hasGridExtension: generalSettings ? !generalSettings.lockGridSize : false
        height: Math.max(Theme.topBarAuxHeight, Math.max(hasGridExtension ? (auxGridColumn.implicitHeight + 14) : Theme.topBarAuxHeight, Theme.badgeViewStyle === "tab" ? auxViewsArea.contentHeight : (auxViewsArea.contentHeight + 14)))
        anchors.left: parent.left
        anchors.right: parent.right
        color: (!Theme.topBarAllowTransparency || (rootWindow && rootWindow.effectiveTopBarOverlapMode === "push"))
            ? Theme.topBarBgColor
            : Theme.rgba(Theme.topBarBgColor, Math.max(0.0, Math.min(1.0, (100 - (rootWindow ? rootWindow.liveTopBarBgTransparency : 20)) / 100.0)))
        z: 9999

        // Slide animation based on hover states of the top edge or the bar itself
        readonly property bool isShown: !topBarAutoCollapse || hoverArea.containsMouse || auxWindow.pointerInTopBar || keepVisibleTimer.running
        y: isShown ? 0 : -height

        Behavior on y {
            NumberAnimation {
                duration: Theme.topBarAnimDurationMs
                easing.type: Easing.OutCubic
            }
        }

        Rectangle {
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Theme.topBarBorderColor
            z: 10
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            acceptedButtons: Qt.AllButtons
            onWheel: wheel.accepted = true

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 8
                anchors.rightMargin: 8
                spacing: Theme.topBarSpacing

                Button {
                    id: quitButton
                    Layout.preferredWidth: Theme.topBarButtonSize
                    Layout.preferredHeight: Theme.topBarButtonSize
                    Layout.alignment: Qt.AlignVCenter

                    contentItem: Text {
                        text: "✕"
                        font.bold: true
                        font.pixelSize: 14
                        color: Theme.iconQuit
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }

                    background: Rectangle {
                        color: quitButton.pressed ? Theme.dangerPressed : (quitButton.hovered ? Theme.dangerHover : Theme.dangerBase)
                        radius: Theme.topBarButtonRadius
                    }

                    onClicked: {
                        quitConfirmDialog.open();
                    }
                }

                Button {
                    id: optionsButton
                    Layout.preferredWidth: Theme.topBarButtonSize
                    Layout.preferredHeight: Theme.topBarButtonSize
                    Layout.alignment: Qt.AlignVCenter

                    contentItem: Item {
                        Image {
                            anchors.centerIn: parent
                            width: Theme.topBarButtonIconSize
                            height: Theme.topBarButtonIconSize
                            sourceSize: Qt.size(width * 2, height * 2)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                            source: {
                                var colorStr = Theme.svg(optionsButton.hovered ? Theme.iconOptionsHover : Theme.iconOptions);
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><circle cx='12' cy='12' r='3'></circle><path d='M19.4 15a1.65 1.65 0 0 0 .33 1.82l.06.06a2 2 0 0 1 0 2.83 2 2 0 0 1-2.83 0l-.06-.06a1.65 1.65 0 0 0-1.82-.33 1.65 1.65 0 0 0-1 1.51V21a2 2 0 0 1-2 2 2 2 0 0 1-2-2v-.09A1.65 1.65 0 0 0 9 19.4a1.65 1.65 0 0 0-1.82.33l-.06.06a2 2 0 0 1-2.83 0 2 2 0 0 1 0-2.83l.06-.06a1.65 1.65 0 0 0 .33-1.82 1.65 1.65 0 0 0-1.51-1H3a2 2 0 0 1-2-2 2 2 0 0 1 2-2h.09A1.65 1.65 0 0 0 4.6 9a1.65 1.65 0 0 0-.33-1.82l-.06-.06a2 2 0 0 1 0-2.83 2 2 0 0 1 2.83 0l.06.06a1.65 1.65 0 0 0 1.82.33H9a1.65 1.65 0 0 0 1-1.51V3a2 2 0 0 1 2-2 2 2 0 0 1 2 2v.09a1.65 1.65 0 0 0 1 1.51 1.65 1.65 0 0 0 1.82-.33l.06-.06a2 2 0 0 1 2.83 0 2 2 0 0 1 0 2.83l-.06.06a1.65 1.65 0 0 0-.33 1.82V9a1.65 1.65 0 0 0 1.51 1H21a2 2 0 0 1 2 2 2 2 0 0 1-2 2h-.09a1.65 1.65 0 0 0-1.51 1z'></path></svg>";
                            }
                        }
                    }

                    background: Rectangle {
                        color: optionsButton.pressed ? Theme.topBarButtonBgPressed : (optionsButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                        radius: Theme.topBarButtonRadius
                        border.color: optionsButton.hovered ? Theme.primaryHighlight : Theme.topBarButtonBorder
                        border.width: Theme.topBarButtonBorderWidth
                    }

                    onClicked: {
                        if (optionsWindow) {
                            optionsWindow.visible = !optionsWindow.visible;
                            if (optionsWindow.visible) {
                                optionsWindow.raise();
                                optionsWindow.requestActivate();
                            }
                        }
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: optionsButton.hovered
                    ToolTip.text: qsTr("LNG_00015")
                }

                Button {
                    id: newWindowButton
                    Layout.preferredWidth: Theme.topBarButtonSize
                    Layout.preferredHeight: Theme.topBarButtonSize
                    Layout.alignment: Qt.AlignVCenter

                    contentItem: Item {
                        Image {
                            anchors.centerIn: parent
                            width: Theme.topBarButtonIconSize
                            height: Theme.topBarButtonIconSize
                            sourceSize: Qt.size(width * 2, height * 2)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                            source: {
                                var colorStr = Theme.svg(newWindowButton.hovered ? Theme.iconNewWindowHover : Theme.iconNewWindow);
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><rect x='2' y='3' width='14' height='12' rx='2' ry='2'></rect><path d='M8 21h8'></path><path d='M12 17v4'></path><path d='M22 8v10a2 2 0 0 1-2 2H10'></path></svg>";
                            }
                        }
                    }

                    background: Rectangle {
                        color: newWindowButton.pressed ? Theme.topBarButtonBgPressed : (newWindowButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                        radius: Theme.topBarButtonRadius
                        border.color: newWindowButton.hovered ? Theme.purpleHover : Theme.topBarButtonBorder
                        border.width: Theme.topBarButtonBorderWidth
                    }

                    onClicked: {
                        rootWindow.openAuxiliaryWindow();
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: newWindowButton.hovered
                    ToolTip.text: qsTr("LNG_00014")
                }

                Button {
                    id: instructionsButton
                    Layout.preferredWidth: Theme.topBarButtonSize
                    Layout.preferredHeight: Theme.topBarButtonSize
                    Layout.alignment: Qt.AlignVCenter

                    contentItem: Item {
                        Image {
                            anchors.centerIn: parent
                            width: Theme.topBarButtonIconSize
                            height: Theme.topBarButtonIconSize
                            sourceSize: Qt.size(width * 2, height * 2)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                            source: {
                                var colorStr = Theme.svg(instructionsButton.hovered ? Theme.iconInstructionsHover : Theme.iconInstructions);
                                return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><path d='M2 3h6a4 4 0 0 1 4 4v14a3 3 0 0 0-3-3H2z'></path><path d='M22 3h-6a4 4 0 0 0-4 4v14a3 3 0 0 1 3-3h7z'></path></svg>";
                            }
                        }
                    }

                    background: Rectangle {
                        color: instructionsButton.pressed ? Theme.topBarButtonBgPressed : (instructionsButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                        radius: Theme.topBarButtonRadius
                        border.color: instructionsButton.hovered ? Theme.warnHover : Theme.topBarButtonBorder
                        border.width: Theme.topBarButtonBorderWidth
                    }

                    onClicked: {
                        instructionsWindow.show();
                    }

                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: instructionsButton.hovered
                    ToolTip.text: qsTr("LNG_00013")
                }

                Rectangle {
                    width: 1
                    height: Theme.topBarDividerHeight
                    color: Theme.topBarDividerColor
                    Layout.alignment: Qt.AlignVCenter
                }

                Text {
                    text: qsTr("LNG_00012")
                    color: Theme.textMuted
                    font.bold: true
                    font.pixelSize: 11
                    Layout.alignment: Qt.AlignVCenter
                }

                RowLayout {
                    spacing: 4

                    Button {
                        id: fullScreenBtn
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28

                        property bool isActive: auxWindow.visibility === Window.FullScreen

                        contentItem: Item {
                            Image {
                                anchors.centerIn: parent
                                width: 14
                                height: 14
                                sourceSize: Qt.size(width * 2, height * 2)
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                                mipmap: true
                                source: {
                                    var colorStr = Theme.svg(fullScreenBtn.isActive ? Theme.textOnPrimary : (fullScreenBtn.hovered ? Theme.iconHover : Theme.iconMuted));
                                    if (Theme.topBarIconPack === "minimal") {
                                        if (fullScreenBtn.isActive) {
                                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'><path d='M9 4v5H4M20 9h-5V4M15 20v-5h5M4 15h5v5'/></svg>";
                                        }
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='1.8' stroke-linecap='round' stroke-linejoin='round'><path d='M4 9V4h5M15 4h5v5M20 15v5h-5M9 20H4v-5'/></svg>";
                                    }
                                    if (fullScreenBtn.isActive) {
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><path d='M4 10h6V4m10 6h-6V4M4 14h6v6m10-6h-6v6'></path></svg>";
                                    } else {
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><path d='M8 3H5a2 2 0 0 0-2 2v3m18 0V5a2 2 0 0 0-2-2h-3m0 18h3a2 2 0 0 0 2-2v-3M3 16v3a2 2 0 0 0 2 2h3'></path></svg>";
                                    }
                                }
                            }
                        }

                        background: Rectangle {
                            color: fullScreenBtn.isActive ? Theme.primary : (fullScreenBtn.pressed ? Theme.topBarButtonBgPressed : (fullScreenBtn.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg))
                            radius: Theme.radiusSm
                            border.color: fullScreenBtn.isActive ? Theme.primaryHighlight : (fullScreenBtn.hovered ? Theme.borderHover : Theme.topBarButtonBorder)
                            border.width: Theme.topBarButtonBorderWidth
                        }

                        onClicked: {
                            if (auxWindow.visibility === Window.FullScreen) {
                                auxWindow.visibility = Window.Windowed;
                            } else {
                                auxWindow.visibility = Window.FullScreen;
                            }
                        }

                        ToolTip.delay: Compact.toolTipDelay
                        ToolTip.timeout: Compact.toolTipTimeout
                        ToolTip.visible: fullScreenBtn.hovered
                        ToolTip.text: qsTr("LNG_00011")
                    }

                    Column {
                        id: auxGridColumn
                        Layout.alignment: Qt.AlignTop
                        Layout.topMargin: 7
                        spacing: Theme.topBarGridSpacing

                        Button {
                            id: lockGridSwitch
                            property bool expanded: generalSettings ? !generalSettings.lockGridSize : false
                            width: Theme.topBarGridButtonSize
                            height: Theme.topBarGridButtonSize
                            anchors.horizontalCenter: parent.horizontalCenter

                            contentItem: Item {
                                Image {
                                    anchors.centerIn: parent
                                    width: Theme.topBarButtonIconSize
                                    height: Theme.topBarButtonIconSize
                                    sourceSize: Qt.size(width * 2, height * 2)
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    mipmap: true
                                    source: {
                                        var colorStr = Theme.svg(lockGridSwitch.expanded ? Theme.iconGridToggleActive : (lockGridSwitch.hovered ? Theme.iconGridToggleHover : Theme.iconGridToggle));
                                        if (lockGridSwitch.expanded) {
                                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='18 15 12 9 6 15'></polyline></svg>";
                                        }
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='6 9 12 15 18 9'></polyline></svg>";
                                    }
                                }
                            }

                            background: Rectangle {
                                color: lockGridSwitch.expanded ? Theme.primary : (lockGridSwitch.pressed ? Theme.topBarButtonBgPressed : (lockGridSwitch.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg))
                                radius: Theme.topBarButtonRadius
                                border.color: lockGridSwitch.expanded ? Theme.primaryHighlight : (lockGridSwitch.hovered ? Theme.borderHover : Theme.topBarButtonBorder)
                                border.width: Theme.topBarButtonBorderWidth
                            }

                            onClicked: {
                                if (generalSettings) {
                                    generalSettings.lockGridSize = !generalSettings.lockGridSize;
                                    Context.writeSetting("", "lockGridSize", generalSettings.lockGridSize);
                                }
                            }

                            ToolTip.delay: Compact.toolTipDelay
                            ToolTip.timeout: Compact.toolTipTimeout
                            ToolTip.visible: lockGridSwitch.hovered
                            ToolTip.text: lockGridSwitch.expanded ? qsTr("LNG_00588") : qsTr("LNG_00589")
                        }

                        Button {
                            id: moreOptionsButton
                            visible: lockGridSwitch.expanded
                            width: Theme.topBarGridButtonSize
                            height: Theme.topBarGridButtonSize
                            anchors.horizontalCenter: parent.horizontalCenter

                            contentItem: Item {
                                Image {
                                    anchors.centerIn: parent
                                    width: Theme.topBarButtonIconSize
                                    height: Theme.topBarButtonIconSize
                                    sourceSize: Qt.size(width * 2, height * 2)
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                    mipmap: true
                                    source: {
                                        var colorStr = Theme.svg(moreOptionsButton.hovered ? Theme.iconMoreToolsHover : Theme.iconMoreTools);
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><line x1='3' y1='12' x2='21' y2='12'></line><line x1='3' y1='6' x2='21' y2='6'></line><line x1='3' y1='18' x2='21' y2='18'></line></svg>";
                                    }
                                }
                            }

                            background: Rectangle {
                                color: moreOptionsButton.pressed ? Theme.topBarButtonBgPressed : (moreOptionsButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                                radius: Theme.topBarButtonRadius
                                border.color: moreOptionsButton.hovered ? Theme.primaryHighlight : Theme.topBarButtonBorder
                                border.width: Theme.topBarButtonBorderWidth
                            }

                            onClicked: {
                                if (toolsWindow) {
                                    toolsWindow.visible = !toolsWindow.visible;
                                    if (toolsWindow.visible) {
                                        toolsWindow.raise();
                                        toolsWindow.requestActivate();
                                    }
                                }
                            }

                            ToolTip.delay: Compact.toolTipDelay
                            ToolTip.timeout: Compact.toolTipTimeout
                            ToolTip.visible: moreOptionsButton.hovered
                            ToolTip.text: qsTr("LNG_00009")
                        }

                        Grid {
                            visible: lockGridSwitch.expanded
                            columns: 3
                            rows: 3
                            spacing: Theme.topBarGridSpacing

                            Repeater {
                                model: [1, 2, 3, 4, 5, 6, 7, 8, 9]
                                delegate: Button {
                                    id: gridBtn
                                    property int gridSize: modelData
                                    text: gridSize + "x" + gridSize
                                    enabled: lockGridSwitch.expanded && auxWindow.layoutIndex !== -1
                                    width: Theme.topBarGridButtonSize
                                    height: Theme.topBarGridButtonSize

                                    property bool isActive: {
                                        try {
                                            var curr = auxWindow.selectedLayoutModel;
                                            return curr && curr.size.width === gridSize && curr.size.height === gridSize;
                                        } catch(e) {
                                            return false;
                                        }
                                    }

                                    contentItem: Text {
                                        text: gridBtn.text
                                        font.bold: true
                                        font.pixelSize: 10
                                        color: gridBtn.enabled ? (gridBtn.isActive ? Theme.textOnPrimary : (gridBtn.hovered ? Theme.topBarButtonTextHover : Theme.topBarButtonText)) : Theme.textDisabled
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }

                                    background: Rectangle {
                                        color: gridBtn.isActive ? Theme.primary : (gridBtn.pressed ? Theme.topBarButtonBgPressed : (gridBtn.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg))
                                        radius: Theme.topBarButtonRadius
                                        border.color: gridBtn.isActive ? Theme.primaryHighlight : (gridBtn.hovered ? Theme.borderHover : Theme.topBarButtonBorder)
                                        border.width: Theme.topBarButtonBorderWidth
                                        opacity: gridBtn.enabled ? 1.0 : 0.4
                                    }

                                    onClicked: {
                                        auxWindow.changeGridSize(gridSize);
                                    }
                                }
                            }
                        }
                    }
                }

                Item {
                    Layout.fillWidth: true // Spacer to push existing views to the right
                }

                // Right-aligned Existing Views/Presets selector
                Text {
                    text: qsTr("LNG_00008")
                    color: Theme.badgeViewText
                    font.bold: true
                    font.pixelSize: 11
                    Layout.alignment: Qt.AlignVCenter
                }

                Item {
                    id: auxViewsWrap
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter
                    implicitHeight: auxViewsArea.contentHeight

                    TopBarViewsArea {
                        id: auxViewsArea
                        anchors.right: Theme.topBarViewsAlignment === "left" ? undefined : parent.right
                        anchors.left: Theme.topBarViewsAlignment === "left" ? parent.left : undefined
                        sections: rootWindow ? rootWindow.topBarSections : []
                        currentLayoutIndex: auxWindow.layoutIndex
                        maxFlowWidth: Math.max(150, auxViewsWrap.width)
                        alignRight: Theme.topBarViewsAlignment !== "left"
                        barVisible: topToolBar.isShown
                        onActivateLayout: function(layoutIndex) {
                            if (rootWindow && !rootWindow.isLayoutIndexVisible(layoutIndex)) return;
                            auxWindow.layoutIndex = layoutIndex;
                        }
                        onSetGroupCollapsedByDefault: function(groupName, collapsed) {
                            if (rootWindow) {
                                rootWindow.setGroupCollapsedByDefault(groupName, collapsed);
                            }
                        }
                    }
                }
            }
        }
    }

    InstructionsWindow {
        id: instructionsWindow
        visible: false
    }

    ConfirmDialog {
        id: quitConfirmDialog
        title: qsTr("LNG_00007")
        message: qsTr("LNG_00006")
        confirmButtonText: qsTr("LNG_00005")
        cancelButtonText: qsTr("LNG_00004")
        isDanger: true
        onAccepted: {
            auxWindow.closeAccepted = true;
            auxWindow.hide();
            Qt.quit();
        }
    }

}
