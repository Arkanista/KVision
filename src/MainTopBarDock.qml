import QtQuick 2.12
import QtQuick.Shapes 1.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Utils 1.0
import CCTV_Viewer.Themes 1.0

Item {
    id: root

    // Context injected by RootWindow
    property var hostWindow: null
    property real containerWidth: 1280
    property bool barAutoCollapse: false
    property bool pointerActive: false
    property bool isShown: true
    property real topBarTransparency: 40
    property bool lockGridSize: false
    property bool systemStatsVisible: false
    property bool hasNewVersion: false
    property string newVersionString: ""
    property bool showUpdateGlow: false
    property bool searchWindowOpen: false
    property bool optionsVisible: false
    property bool nvrMonitoringEnabled: false
    property bool nvrHasConfigured: false
    property bool nvrHasErrors: false
    property var topBarSections: []
    property int currentLayoutIndex: -1

    signal requestQuit()
    signal togglePin()
    signal toggleFullScreen()
    signal requestMinimize()
    signal toggleOptions()
    signal openNewWindow()
    signal openInstructions()
    signal toggleStats()
    signal openNvrStatus()
    signal openArchive()
    signal toggleSearch()
    signal openDownload()
    signal toggleLockGrid()
    signal toggleTools()
    signal setGridSize(int n)
    signal activateLayout(int layoutIndex)
    signal setGroupCollapsedByDefault(string groupName, bool collapsed)

    readonly property alias viewsAreaItem: viewsArea
    readonly property real topInset: Theme.topBarTopHiddenInset
    readonly property real radiusVal: Theme.topBarRadius
    readonly property real leftSectionHeight: Theme.topBarHeight + topInset
    readonly property bool hasGridExtension: !lockGridSize
    readonly property real quitBtnWidth: Theme.topBarButtonSize
    readonly property real leftSectionWidth: Theme.topBarPaddingX + quitBtnWidth + Theme.topBarSpacing + windowControlsRow.width + Theme.topBarSpacing + dockToolsRow.width + Theme.topBarSpacing + statusToolsRow.width + Theme.topBarSpacing + primaryToolsRow.width + (hasGridExtension ? 4 : (viewsArea.hasAnyViews ? 4 : Theme.topBarPaddingX))
    readonly property real gridButtonSize: Theme.topBarGridButtonSize
    readonly property real gridSpacing: Theme.topBarGridSpacing
    readonly property real contentGridWidth: 3 * gridButtonSize + 2 * gridSpacing
    readonly property real contentGridHeight: Theme.topBarButtonSize + 4 + Theme.topBarButtonSize + 4 + (3 * gridButtonSize + 2 * gridSpacing)
    readonly property real gridSectionWidth: hasGridExtension ? (contentGridWidth + 22) : (Theme.topBarButtonSize + 12)
    readonly property real gridSectionHeight: hasGridExtension ? (contentGridHeight + 26) : leftSectionHeight
    readonly property real xGrid: leftSectionWidth
    readonly property real xViews: xGrid + gridSectionWidth
    readonly property real availViewsWidth: Math.max(150, (containerWidth - 48) - xViews - 36)
    readonly property real maxViewsWidth: Math.max(150, Math.min(availViewsWidth, Math.max(500, containerWidth * 0.55)))
    readonly property real contentViewsWidth: Math.ceil(viewsArea.contentWidth)
    readonly property real contentViewsHeight: Math.ceil(viewsArea.contentHeight)
    readonly property real viewsSectionHeight: viewsArea.hasAnyViews
        ? Math.max(leftSectionHeight, contentViewsHeight + 26)
        : leftSectionHeight
    readonly property bool hasExtension: viewsArea.hasAnyViews && viewsSectionHeight > leftSectionHeight
    readonly property real viewsSectionWidth: viewsArea.hasAnyViews ? (contentViewsWidth + (hasExtension ? 22 : 16)) : 0
    readonly property real endHeight: viewsArea.hasAnyViews ? viewsSectionHeight : gridSectionHeight
    readonly property real pushBaseHeight: Math.max(leftSectionHeight, viewsArea.hasAnyViews ? viewsSectionHeight : leftSectionHeight)
    readonly property real visiblePushHeight: Math.round(Math.max(0, y + pushBaseHeight))
    readonly property real nvrIndicatorCenterX: x + statusToolsRow.x + nvrStatusButton.x + nvrStatusButton.width * 0.5
    readonly property real optionsIndicatorCenterX: x + dockToolsRow.x + optionsButton.x + optionsButton.width * 0.5

    property bool animReady: false
    Component.onCompleted: Qt.callLater(function() { animReady = true; })

    x: Math.round((containerWidth - width) * 0.5)
    width: xViews + viewsSectionWidth
    height: Math.max(leftSectionHeight, Math.max(gridSectionHeight, viewsSectionHeight))
    y: isShown ? -topInset : -height

    Behavior on y {
        enabled: root.animReady
        NumberAnimation {
            duration: Theme.topBarAnimDurationMs
            easing.type: Easing.OutCubic
        }
    }

    function containsPointInWindow(mx, my) {
        var activeTop = pointerActive ? -topInset : y;
        var lx = mx - x;
        var ly = my - activeTop;
        if (lx < 0 || lx > width || ly < 0) return false;
        if (viewsArea.hasAnyViews && lx >= xViews) return ly <= viewsSectionHeight;
        if (hasGridExtension && lx >= xGrid) return ly <= gridSectionHeight;
        return ly <= leftSectionHeight;
    }

    Shape {
        id: topToolBarShape
        anchors.fill: parent
        layer.enabled: true
        layer.samples: 4

        ShapePath {
            id: topToolBarPath
            readonly property real inset: 0
            readonly property real w: root.width
            readonly property real h1: root.leftSectionHeight
            readonly property real h2: root.gridSectionHeight
            readonly property real h3: root.endHeight
            readonly property real x1: root.xGrid
            readonly property real x2: root.xViews
            readonly property real r: root.radiusVal

            readonly property bool hasStepV: viewsArea.hasAnyViews && Math.abs(h3 - h2) > 0.5
            readonly property bool stepVUp: h3 > h2
            readonly property real crV: hasStepV ? Math.min(r, Math.abs(h3 - h2) / 2) : 0.01

            readonly property bool hasStepG: root.hasGridExtension && Math.abs(h2 - h1) > 0.5
            readonly property real crG: hasStepG ? Math.min(r, Math.abs(h2 - h1) / 2) : 0.01

            readonly property real idleX2: Math.min(w - r, Math.max(r + inset, x1 + root.gridSectionWidth / 2))

            strokeWidth: -1
            strokeColor: "transparent"
            fillColor: !Theme.topBarAllowTransparency
                ? Theme.topBarBgColor
                : Theme.rgba(Theme.topBarBgColor, Math.max(0.0, Math.min(1.0, (100 - root.topBarTransparency) / 100.0)))
            capStyle: ShapePath.RoundCap
            joinStyle: ShapePath.RoundJoin

            startX: topToolBarPath.inset
            startY: 0
            PathLine { x: topToolBarPath.w; y: 0 }
            PathLine { x: topToolBarPath.w; y: topToolBarPath.h3 - topToolBarPath.r }
            PathArc { x: topToolBarPath.w - topToolBarPath.r; y: topToolBarPath.h3; radiusX: topToolBarPath.r; radiusY: topToolBarPath.r; direction: PathArc.Clockwise }
            PathLine { x: topToolBarPath.hasStepV ? (topToolBarPath.x2 + topToolBarPath.crV) : topToolBarPath.idleX2; y: topToolBarPath.hasStepV ? topToolBarPath.h3 : topToolBarPath.h2 }
            PathArc { x: topToolBarPath.hasStepV ? topToolBarPath.x2 : topToolBarPath.idleX2; y: topToolBarPath.hasStepV ? (topToolBarPath.stepVUp ? (topToolBarPath.h3 - topToolBarPath.crV) : (topToolBarPath.h3 + topToolBarPath.crV)) : topToolBarPath.h2; radiusX: topToolBarPath.crV; radiusY: topToolBarPath.crV; direction: (!topToolBarPath.hasStepV || topToolBarPath.stepVUp) ? PathArc.Clockwise : PathArc.Counterclockwise }
            PathLine { x: topToolBarPath.hasStepV ? topToolBarPath.x2 : topToolBarPath.idleX2; y: topToolBarPath.hasStepV ? (topToolBarPath.stepVUp ? (topToolBarPath.h2 + topToolBarPath.crV) : (topToolBarPath.h2 - topToolBarPath.crV)) : topToolBarPath.h2 }
            PathArc { x: topToolBarPath.hasStepV ? (topToolBarPath.x2 - topToolBarPath.crV) : topToolBarPath.idleX2; y: topToolBarPath.h2; radiusX: topToolBarPath.crV; radiusY: topToolBarPath.crV; direction: (!topToolBarPath.hasStepV || topToolBarPath.stepVUp) ? PathArc.Counterclockwise : PathArc.Clockwise }
            PathLine { x: topToolBarPath.hasStepG ? (topToolBarPath.x1 + topToolBarPath.crG) : (topToolBarPath.r + topToolBarPath.inset); y: topToolBarPath.h2 }
            PathArc { x: topToolBarPath.hasStepG ? topToolBarPath.x1 : (topToolBarPath.r + topToolBarPath.inset); y: topToolBarPath.hasStepG ? (topToolBarPath.h2 - topToolBarPath.crG) : topToolBarPath.h2; radiusX: topToolBarPath.crG; radiusY: topToolBarPath.crG; direction: PathArc.Clockwise }
            PathLine { x: topToolBarPath.hasStepG ? topToolBarPath.x1 : (topToolBarPath.r + topToolBarPath.inset); y: topToolBarPath.hasStepG ? (topToolBarPath.h1 + topToolBarPath.crG) : topToolBarPath.h1 }
            PathArc { x: topToolBarPath.hasStepG ? (topToolBarPath.x1 - topToolBarPath.crG) : (topToolBarPath.r + topToolBarPath.inset); y: topToolBarPath.h1; radiusX: topToolBarPath.crG; radiusY: topToolBarPath.crG; direction: PathArc.Counterclockwise }
            PathLine { x: topToolBarPath.r + topToolBarPath.inset; y: topToolBarPath.h1 }
            PathArc { x: topToolBarPath.inset; y: topToolBarPath.h1 - topToolBarPath.r; radiusX: topToolBarPath.r; radiusY: topToolBarPath.r; direction: PathArc.Clockwise }
            PathLine { x: topToolBarPath.inset; y: 0 }
        }
    }

    // Absorb pointer events so underlying viewports don't react
    MouseArea { x: 0; y: 0; width: root.leftSectionWidth; height: root.leftSectionHeight; hoverEnabled: true; acceptedButtons: Qt.AllButtons; onWheel: wheel.accepted = true }
    MouseArea { x: root.xGrid; y: 0; width: root.gridSectionWidth; height: root.gridSectionHeight; visible: root.hasGridExtension; hoverEnabled: true; acceptedButtons: Qt.AllButtons; onWheel: wheel.accepted = true }
    MouseArea { x: root.xViews; y: 0; width: root.viewsSectionWidth; height: root.viewsSectionHeight; visible: viewsArea.hasAnyViews; hoverEnabled: true; acceptedButtons: Qt.AllButtons; onWheel: wheel.accepted = true }

    // Quit button (solid danger pill on left)
    Button {
        id: quitButton
        padding: 0
        x: Theme.topBarPaddingX
        y: root.topInset + Math.round((Theme.topBarHeight - Theme.topBarButtonSize) * 0.5)
        width: Theme.topBarButtonSize
        height: Theme.topBarButtonSize
        contentItem: Text {
            text: "✕"
            font.bold: true
            font.pixelSize: Theme.fontSizeBase + 2
            color: Theme.textOnDanger
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            color: quitButton.pressed ? Theme.dangerPressed : (quitButton.hovered ? Theme.dangerHover : Theme.dangerBase)
            radius: Theme.topBarButtonRadius
        }
        onClicked: root.requestQuit()
        ToolTip.delay: Compact.toolTipDelay
        ToolTip.timeout: Compact.toolTipTimeout
        ToolTip.visible: quitButton.hovered
        ToolTip.text: qsTranslate("RootWindow", "LNG_01127")
    }

    // Window controls: [Pin] [Full] [Min]
    Row {
        id: windowControlsRow
        x: quitButton.x + quitButton.width + Theme.topBarSpacing
        y: root.topInset
        height: Theme.topBarHeight
        spacing: Theme.topBarSpacing

        TopBarToolButton {
            anchors.verticalCenter: parent.verticalCenter
            iconName: "pin"
            iconActive: !root.barAutoCollapse
            iconRotation: iconActive ? 0 : -45
            iconColor: iconActive ? Theme.iconPinActive : (hovered ? Theme.iconPinHover : Theme.iconPin)
            borderHoverColor: Theme.borderHover
            toolTipText: iconActive ? qsTranslate("RootWindow", "LNG_00120") : qsTranslate("RootWindow", "LNG_00119")
            onClicked: root.togglePin()
        }

        TopBarToolButton {
            anchors.verticalCenter: parent.verticalCenter
            iconName: "fullscreen"
            iconActive: Context.config.fullScreen
            iconColor: hovered ? Theme.iconFullscreenHover : (iconActive ? Theme.iconFullscreenActive : Theme.iconFullscreen)
            borderHoverColor: Theme.okBright
            toolTipText: qsTranslate("RootWindow", "LNG_00011")
            onClicked: root.toggleFullScreen()
        }

        TopBarToolButton {
            anchors.verticalCenter: parent.verticalCenter
            iconName: "minimize"
            iconColor: hovered ? Theme.iconMinimizeHover : Theme.iconMinimize
            borderHoverColor: Theme.infoBright
            toolTipText: qsTranslate("RootWindow", "LNG_00218")
            onClicked: root.requestMinimize()
        }
    }

    // Dock tools: [Options] [New Window] [Instructions]
    Row {
        id: dockToolsRow
        x: windowControlsRow.x + windowControlsRow.width + Theme.topBarSpacing
        y: root.topInset
        height: Theme.topBarHeight
        spacing: Theme.topBarSpacing

        TopBarToolButton {
            id: optionsButton
            anchors.verticalCenter: parent.verticalCenter
            iconName: "options"
            iconColor: root.showUpdateGlow
                ? (hovered ? Theme.iconOptionsUpdateHover : Theme.iconOptionsUpdate)
                : (hovered ? Theme.iconOptionsHover : Theme.iconOptions)
            showUpdateGlow: root.showUpdateGlow
            bgColor: root.showUpdateGlow ? Theme.okTint : Theme.topBarButtonBg
            bgHoverColor: root.showUpdateGlow ? Theme.rgba(Theme.ok, 0.30) : Theme.topBarButtonBgHover
            bgPressedColor: root.showUpdateGlow ? Theme.okTint : Theme.topBarButtonBgPressed
            borderIdleColor: root.showUpdateGlow ? Theme.ok : Theme.topBarButtonBorder
            borderHoverColor: root.showUpdateGlow ? Theme.okHover : Theme.primaryHighlight
            borderIdleWidth: root.showUpdateGlow ? 1.5 : Theme.topBarButtonBorderWidth
            toolTipText: root.hasNewVersion
                ? (qsTranslate("RootWindow", "LNG_00015") + "\n" + qsTranslate("RootWindow", "LNG_00309").arg(root.newVersionString))
                : qsTranslate("RootWindow", "LNG_00015")
            onClicked: root.toggleOptions()
        }

        TopBarToolButton {
            anchors.verticalCenter: parent.verticalCenter
            iconName: "newWindow"
            iconColor: hovered ? Theme.iconNewWindowHover : Theme.iconNewWindow
            borderHoverColor: Theme.purpleHover
            toolTipText: qsTranslate("RootWindow", "LNG_00014")
            onClicked: root.openNewWindow()
        }

        TopBarToolButton {
            anchors.verticalCenter: parent.verticalCenter
            iconName: "instructions"
            iconColor: hovered ? Theme.iconInstructionsHover : Theme.iconInstructions
            borderHoverColor: Theme.warnHover
            toolTipText: qsTranslate("RootWindow", "LNG_00013")
            onClicked: root.openInstructions()
        }
    }

    // Status tools: [Stats] [NVR Status]
    Row {
        id: statusToolsRow
        x: dockToolsRow.x + dockToolsRow.width + Theme.topBarSpacing
        y: root.topInset
        height: Theme.topBarHeight
        spacing: Theme.topBarSpacing

        TopBarToolButton {
            anchors.verticalCenter: parent.verticalCenter
            iconName: "stats"
            iconColor: pressed ? Theme.iconHover : (root.systemStatsVisible ? Theme.iconStatsActive : (hovered ? Theme.iconStatsHover : Theme.iconStats))
            bgColor: root.systemStatsVisible ? (Theme.isDark ? Theme.rgba(Theme.okDark, 0.45) : Theme.okTint) : Theme.topBarButtonBg
            borderIdleColor: root.systemStatsVisible ? Theme.okBright : Theme.topBarButtonBorder
            borderHoverColor: root.systemStatsVisible ? Theme.okBright : Theme.borderHover
            toolTipText: root.systemStatsVisible ? qsTranslate("RootWindow", "LNG_00216") : qsTranslate("RootWindow", "LNG_00215")
            onClicked: root.toggleStats()
        }

        TopBarToolButton {
            id: nvrStatusButton
            visible: root.nvrMonitoringEnabled && root.nvrHasConfigured
            anchors.verticalCenter: parent.verticalCenter
            iconName: "nvrStatus"
            iconColor: Theme.iconNvrStatus
            showErrorPulse: root.nvrHasErrors
            bgColor: root.nvrHasErrors ? Theme.dangerDark : Theme.okDark
            bgHoverColor: root.nvrHasErrors ? Theme.danger : Theme.ok
            bgPressedColor: root.nvrHasErrors ? Theme.dangerDeep : Theme.okPressed
            borderIdleColor: root.nvrHasErrors ? Theme.danger : Theme.ok
            borderHoverColor: root.nvrHasErrors ? Theme.danger : Theme.ok
            borderIdleWidth: 1
            toolTipText: root.nvrHasErrors ? qsTranslate("RootWindow", "LNG_00214") : qsTranslate("RootWindow", "LNG_00213")
            onClicked: root.openNvrStatus()
        }
    }

    // Primary tools: [Archive] [Search] [Download]
    Row {
        id: primaryToolsRow
        x: statusToolsRow.x + statusToolsRow.width + Theme.topBarSpacing
        y: root.topInset
        height: Theme.topBarHeight
        spacing: Theme.topBarSpacing

        TopBarToolButton {
            anchors.verticalCenter: parent.verticalCenter
            iconName: "archive"
            iconColor: hovered ? Theme.iconArchiveHover : Theme.iconArchive
            borderHoverColor: Theme.borderHover
            toolTipText: qsTranslate("RootWindow", "LNG_00217")
            onClicked: root.openArchive()
        }

        TopBarToolButton {
            anchors.verticalCenter: parent.verticalCenter
            iconName: "search"
            iconActive: root.searchWindowOpen
            iconColor: iconActive ? Theme.iconSearchActive : (hovered ? Theme.iconSearchHover : Theme.iconSearch)
            bgColor: iconActive ? Theme.accentTint : Theme.topBarButtonBg
            borderIdleColor: iconActive ? Theme.accentBorder : Theme.topBarButtonBorder
            borderHoverColor: Theme.accentBorder
            toolTipText: qsTranslate("RootWindow", "LNG_00656") + " (Ctrl+F / Ctrl+S)"
            onClicked: root.toggleSearch()
        }

        TopBarToolButton {
            anchors.verticalCenter: parent.verticalCenter
            iconName: "download"
            iconColor: hovered ? Theme.iconArchiveHover : Theme.iconArchive
            borderHoverColor: Theme.accentBorder
            toolTipText: qsTranslate("RootWindow", "LNG_01121")
            onClicked: root.openDownload()
        }
    }

    // Hanging grid size tray
    Item {
        id: gridContainer
        x: root.xGrid
        y: root.topInset
        width: root.gridSectionWidth
        height: root.hasGridExtension ? (root.contentGridHeight + 14) : Theme.topBarHeight
        z: root.hasGridExtension ? 2 : 0

        Column {
            anchors.top: parent.top
            anchors.topMargin: Math.round((Theme.topBarHeight - Theme.topBarButtonSize) * 0.5)
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 4

            TopBarToolButton {
                anchors.horizontalCenter: parent.horizontalCenter
                iconName: "gridToggle"
                iconActive: !root.lockGridSize
                iconColor: iconActive ? Theme.iconGridToggleActive : (hovered ? Theme.iconGridToggleHover : Theme.iconGridToggle)
                bgColor: iconActive ? Theme.primary : Theme.topBarButtonBg
                borderIdleColor: iconActive ? Theme.primaryHighlight : Theme.topBarButtonBorder
                borderHoverColor: iconActive ? Theme.primaryHighlight : Theme.borderHover
                toolTipText: iconActive ? qsTranslate("RootWindow", "LNG_00588") : qsTranslate("RootWindow", "LNG_00589")
                onClicked: root.toggleLockGrid()
            }

            TopBarToolButton {
                visible: root.hasGridExtension
                anchors.horizontalCenter: parent.horizontalCenter
                iconName: "moreTools"
                iconColor: hovered ? Theme.iconMoreToolsHover : Theme.iconMoreTools
                borderHoverColor: Theme.primaryHighlight
                toolTipText: qsTranslate("RootWindow", "LNG_00009")
                onClicked: root.toggleTools()
            }

            Grid {
                visible: root.hasGridExtension
                anchors.horizontalCenter: parent.horizontalCenter
                columns: 3
                rows: 3
                spacing: root.gridSpacing

                Repeater {
                    model: [1, 2, 3, 4, 5, 6, 7, 8, 9]
                    delegate: Button {
                        id: gridBtn
                        padding: 0
                        property int gridSize: modelData
                        text: gridSize + "x" + gridSize
                        width: root.gridButtonSize
                        height: root.gridButtonSize
                        property bool isActive: {
                            try {
                                var curr = Utils.currentModel();
                                return curr && curr.size.width === gridSize && curr.size.height === gridSize;
                            } catch (e) {
                                return false;
                            }
                        }
                        contentItem: Text {
                            text: gridBtn.text
                            font.bold: true
                            font.pixelSize: 10
                            color: gridBtn.isActive ? Theme.textOnPrimary : (gridBtn.hovered ? Theme.topBarButtonTextHover : Theme.topBarButtonText)
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            color: gridBtn.isActive ? Theme.primary : (gridBtn.pressed ? Theme.topBarButtonBgPressed : (gridBtn.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg))
                            radius: Theme.topBarButtonRadius
                            border.color: gridBtn.isActive ? Theme.primaryHighlight : (gridBtn.hovered ? Theme.borderHover : Theme.topBarButtonBorder)
                            border.width: (gridBtn.isActive || gridBtn.hovered) ? 1 : Theme.topBarButtonBorderWidth
                        }
                        onClicked: root.setGridSize(gridBtn.gridSize)
                    }
                }
            }
        }
    }

    Rectangle {
        x: root.xViews - (root.hasGridExtension ? 0 : 1)
        y: root.topInset + Math.round((Theme.topBarHeight - Theme.topBarDividerHeight) * 0.5)
        width: 1
        height: Theme.topBarDividerHeight
        color: Theme.topBarDividerColor
        visible: viewsArea.hasAnyViews
    }

    Item {
        x: root.xViews + (root.hasExtension ? 10 : 8)
        y: root.topInset
        width: root.contentViewsWidth
        height: root.contentViewsHeight + 14
        visible: viewsArea.hasAnyViews

        TopBarViewsArea {
            id: viewsArea
            anchors.top: parent.top
            anchors.topMargin: Math.max(0, Math.round((Theme.topBarHeight - Theme.badgeViewHeight) * 0.5))
            anchors.left: parent.left
            sections: root.topBarSections
            currentLayoutIndex: root.currentLayoutIndex
            maxFlowWidth: root.maxViewsWidth
            alignRight: true
            barVisible: root.isShown
            onActivateLayout: function(layoutIndex) { root.activateLayout(layoutIndex); }
            onSetGroupCollapsedByDefault: function(groupName, collapsed) { root.setGroupCollapsedByDefault(groupName, collapsed); }
        }
    }
}
