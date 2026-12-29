import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Utils 1.0
import CCTV_Viewer.Themes 1.0
import "imports/CCTV_Viewer/Themes/TopBarIcons.js" as TopBarIcons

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
    readonly property bool menuOpen: moreMenu.visible
    readonly property bool showToolLabels: Theme.topBarShowToolLabels && width >= Theme.topBarShowToolLabelsMinWidth
    readonly property real topInset: 0
    readonly property real contentViewsHeight: Math.ceil(viewsArea.contentHeight)
    readonly property real viewsSectionHeight: viewsArea.hasAnyViews
        ? Math.max(Theme.topBarHeight, contentViewsHeight + (Theme.badgeViewStyle === "tab" ? 0 : 14))
        : Theme.topBarHeight
    readonly property real pushBaseHeight: viewsSectionHeight
    readonly property real visiblePushHeight: Math.round(Math.max(0, y + pushBaseHeight))
    readonly property real maxViewsWidth: Math.max(150, width - rightControlsRow.implicitWidth - Theme.topBarPaddingX * 2 - 16)
    readonly property real nvrIndicatorCenterX: nvrStatusButton.visible ? nvrStatusButton.mapToItem(root, nvrStatusButton.width * 0.5, 0).x : width * 0.5
    readonly property real optionsIndicatorCenterX: optionsButton.mapToItem(root, optionsButton.width * 0.5, 0).x

    property bool animReady: false
    Component.onCompleted: Qt.callLater(function() { animReady = true; })

    x: 0
    width: containerWidth
    height: viewsSectionHeight
    y: isShown ? 0 : -height

    Behavior on y {
        enabled: root.animReady
        NumberAnimation {
            duration: Theme.topBarAnimDurationMs
            easing.type: Easing.OutCubic
        }
    }

    function containsPointInWindow(mx, my) {
        var fTop = isShown ? 0 : y;
        if (mx < 0 || mx > width || my < fTop) return false;
        return (my - fTop) <= height;
    }

    Rectangle {
        anchors.fill: parent
        visible: (root.y + root.height) > 0.5
        color: !Theme.topBarAllowTransparency
            ? Theme.topBarBgColor
            : Theme.rgba(Theme.topBarBgColor, Math.max(0.0, Math.min(1.0, (100 - root.topBarTransparency) / 100.0)))

        Rectangle {
            visible: Theme.topBarHasBottomBorder && (root.y + root.height) > 0.5
            anchors.bottom: parent.bottom
            width: parent.width
            height: 1
            color: Theme.topBarBorderColor
        }
    }

    // Absorb pointer events so underlying viewports don't react
    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.AllButtons
        onWheel: wheel.accepted = true
    }

    // Native RowLayout: physically prevents any overlap between tabs, tools, dividers, and window controls
    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: Theme.topBarPaddingX
        anchors.rightMargin: Theme.topBarPaddingX
        spacing: 8

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumWidth: 120
            visible: viewsArea.hasAnyViews

            TopBarViewsArea {
                id: viewsArea
                anchors.top: parent.top
                anchors.topMargin: Math.max(0, Math.round((Theme.topBarHeight - Theme.badgeViewHeight) * 0.5))
                anchors.left: parent.left
                sections: root.topBarSections
                currentLayoutIndex: root.currentLayoutIndex
                maxFlowWidth: root.maxViewsWidth
                alignRight: false
                barVisible: root.isShown
                onActivateLayout: function(layoutIndex) { root.activateLayout(layoutIndex); }
                onSetGroupCollapsedByDefault: function(groupName, collapsed) { root.setGroupCollapsedByDefault(groupName, collapsed); }
            }
        }

        Item {
            Layout.fillWidth: true
            visible: !viewsArea.hasAnyViews
        }

        Row {
            id: rightControlsRow
            Layout.alignment: Qt.AlignTop | Qt.AlignRight
            height: Theme.topBarHeight
            spacing: Theme.topBarSpacing

            TopBarToolButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "archive"
                iconColor: hovered ? Theme.iconArchiveHover : Theme.iconArchive
                labelText: qsTranslate("RootWindow", "LNG_01117")
                showLabel: root.showToolLabels
                toolTipText: qsTranslate("RootWindow", "LNG_00217")
                onClicked: root.openArchive()
            }

            TopBarToolButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "search"
                iconActive: root.searchWindowOpen
                selected: root.searchWindowOpen
                iconColor: root.searchWindowOpen ? Theme.iconSearchActive : (hovered ? Theme.iconSearchHover : Theme.iconSearch)
                labelText: qsTranslate("RootWindow", "LNG_01118")
                showLabel: root.showToolLabels
                toolTipText: qsTranslate("RootWindow", "LNG_00656") + " (Ctrl+F / Ctrl+S)"
                onClicked: root.toggleSearch()
            }

            TopBarToolButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "download"
                iconColor: hovered ? Theme.iconArchiveHover : Theme.iconArchive
                labelText: qsTranslate("RootWindow", "LNG_00021")
                showLabel: root.showToolLabels
                toolTipText: qsTranslate("RootWindow", "LNG_01121")
                onClicked: root.openDownload()
            }

            Item {
                width: Theme.topBarSpacing + 1 + Theme.topBarSpacing
                height: Theme.topBarHeight
                Rectangle {
                    anchors.centerIn: parent
                    width: 1
                    height: Theme.topBarDividerHeight
                    color: Theme.topBarDividerColor
                }
            }

            TopBarToolButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "stats"
                selected: root.systemStatsVisible
                iconColor: pressed ? Theme.iconHover : (root.systemStatsVisible ? Theme.iconStatsActive : (hovered ? Theme.iconStatsHover : Theme.iconStats))
                toolTipText: root.systemStatsVisible ? qsTranslate("RootWindow", "LNG_00216") : qsTranslate("RootWindow", "LNG_00215")
                onClicked: root.toggleStats()
            }

            TopBarToolButton {
                id: nvrStatusButton
                visible: root.nvrMonitoringEnabled && root.nvrHasConfigured
                anchors.verticalCenter: parent.verticalCenter
                iconName: "nvrStatus"
                iconColor: root.nvrHasErrors ? Theme.iconNvrStatus : Theme.iconNvrView
                showErrorPulse: root.nvrHasErrors
                bgColor: root.nvrHasErrors ? Theme.dangerDark : Theme.topBarButtonBg
                bgHoverColor: root.nvrHasErrors ? Theme.danger : Theme.topBarButtonBgHover
                bgPressedColor: root.nvrHasErrors ? Theme.dangerDeep : Theme.topBarButtonBgPressed
                borderIdleColor: root.nvrHasErrors ? Theme.danger : Theme.topBarButtonBorder
                borderHoverColor: root.nvrHasErrors ? Theme.danger : Theme.borderHover
                borderIdleWidth: root.nvrHasErrors ? 1 : Theme.topBarButtonBorderWidth
                toolTipText: root.nvrHasErrors ? qsTranslate("RootWindow", "LNG_00214") : qsTranslate("RootWindow", "LNG_00213")
                onClicked: root.openNvrStatus()
            }

            TopBarToolButton {
                id: optionsButton
                anchors.verticalCenter: parent.verticalCenter
                iconName: "options"
                selected: root.optionsVisible
                iconColor: hovered ? Theme.iconOptionsHover : Theme.iconOptions
                showUpdateDot: root.showUpdateGlow
                toolTipText: root.hasNewVersion
                    ? (qsTranslate("RootWindow", "LNG_00015") + "\n" + qsTranslate("RootWindow", "LNG_00309").arg(root.newVersionString))
                    : qsTranslate("RootWindow", "LNG_00015")
                onClicked: root.toggleOptions()
            }

            TopBarToolButton {
                id: moreButton
                anchors.verticalCenter: parent.verticalCenter
                iconName: "more"
                selected: moreMenu.visible
                iconColor: moreMenu.visible ? Theme.iconActive : (hovered ? Theme.iconHover : Theme.iconDefault)
                toolTipText: moreMenu.visible ? "" : qsTranslate("RootWindow", "LNG_01122")
                onClicked: moreMenu.visible ? moreMenu.close() : moreMenu.open()

                Popup {
                    id: moreMenu
                    x: moreButton.width - width
                    y: moreButton.height + 6
                    width: Math.min(360, Math.max(276, moreMenuCol.implicitWidth + leftPadding + rightPadding))
                    padding: 12
                    closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutsideParent

                    background: Rectangle {
                        color: Theme.bgPopup
                        border.color: Theme.borderStrong
                        border.width: 1
                        radius: Theme.radiusLg
                    }

                    contentItem: ColumnLayout {
                        id: moreMenuCol
                        spacing: 4

                        Button {
                            id: menuNewWinBtn
                            Layout.fillWidth: true
                            Layout.preferredHeight: 36
                            leftPadding: 10
                            rightPadding: 10
                            hoverEnabled: true
                            contentItem: RowLayout {
                                spacing: 10
                                Item {
                                    Layout.preferredWidth: 18
                                    Layout.preferredHeight: 18
                                    Image {
                                        anchors.centerIn: parent
                                        width: 18
                                        height: 18
                                        sourceSize: Qt.size(36, 36)
                                        fillMode: Image.PreserveAspectFit
                                        smooth: true
                                        mipmap: true
                                        source: TopBarIcons.svgUri("newWindow", Theme.svg(Theme.textPrimary), "minimal", false)
                                    }
                                }
                                Text { text: qsTranslate("RootWindow", "LNG_01123"); color: Theme.textPrimary; font.pixelSize: Theme.fontSizeMd; elide: Text.ElideRight; Layout.fillWidth: true }
                            }
                            background: Rectangle { radius: Theme.radiusMd; color: menuNewWinBtn.pressed ? Theme.bgPressed : (menuNewWinBtn.hovered ? Theme.bgHover : "transparent") }
                            onClicked: { moreMenu.close(); root.openNewWindow(); }
                        }

                        Button {
                            id: menuToolsBtn
                            Layout.fillWidth: true
                            Layout.preferredHeight: 36
                            leftPadding: 10
                            rightPadding: 10
                            hoverEnabled: true
                            contentItem: RowLayout {
                                spacing: 10
                                Item {
                                    Layout.preferredWidth: 18
                                    Layout.preferredHeight: 18
                                    Image {
                                        anchors.centerIn: parent
                                        width: 18
                                        height: 18
                                        sourceSize: Qt.size(36, 36)
                                        fillMode: Image.PreserveAspectFit
                                        smooth: true
                                        mipmap: true
                                        source: TopBarIcons.svgUri("layoutTools", Theme.svg(Theme.textPrimary), "minimal", false)
                                    }
                                }
                                Text { text: qsTranslate("RootWindow", "LNG_01125"); color: Theme.textPrimary; font.pixelSize: Theme.fontSizeMd; elide: Text.ElideRight; Layout.fillWidth: true }
                            }
                            background: Rectangle { radius: Theme.radiusMd; color: menuToolsBtn.pressed ? Theme.bgPressed : (menuToolsBtn.hovered ? Theme.bgHover : "transparent") }
                            onClicked: { moreMenu.close(); root.toggleTools(); }
                        }

                        Button {
                            id: menuManualBtn
                            Layout.fillWidth: true
                            Layout.preferredHeight: 36
                            leftPadding: 10
                            rightPadding: 10
                            hoverEnabled: true
                            contentItem: RowLayout {
                                spacing: 10
                                Item {
                                    Layout.preferredWidth: 18
                                    Layout.preferredHeight: 18
                                    Image {
                                        anchors.centerIn: parent
                                        width: 18
                                        height: 18
                                        sourceSize: Qt.size(36, 36)
                                        fillMode: Image.PreserveAspectFit
                                        smooth: true
                                        mipmap: true
                                        source: TopBarIcons.svgUri("instructions", Theme.svg(Theme.textPrimary), "minimal", false)
                                    }
                                }
                                Text { text: qsTr("LNG_01163"); color: Theme.textPrimary; font.pixelSize: Theme.fontSizeMd; elide: Text.ElideRight; Layout.fillWidth: true }
                            }
                            background: Rectangle { radius: Theme.radiusMd; color: menuManualBtn.pressed ? Theme.bgPressed : (menuManualBtn.hovered ? Theme.bgHover : "transparent") }
                            onClicked: { moreMenu.close(); root.openInstructions(); }
                        }

                        Text {
                            text: qsTranslate("RootWindow", "LNG_01124")
                            color: Theme.textMuted
                            font.pixelSize: Theme.fontSizeMd
                            Layout.topMargin: 8
                            Layout.leftMargin: 4
                            Layout.fillWidth: true
                        }

                        CheckBox {
                            text: qsTranslate("RootWindow", "LNG_00588")
                            font.pixelSize: Theme.fontSizeBase
                            checked: root.lockGridSize
                            Layout.fillWidth: true
                            onToggled: root.toggleLockGrid()
                        }

                        GridLayout {
                            columns: 3
                            rowSpacing: 6
                            columnSpacing: 6
                            Layout.fillWidth: true
                            Layout.topMargin: 4

                            Repeater {
                                model: [1, 2, 3, 4, 5, 6, 7, 8, 9]
                                delegate: Button {
                                    id: cloudGridBtn
                                    property int gridSize: modelData
                                    property bool isActive: {
                                        try {
                                            var curr = Utils.currentModel();
                                            return curr && curr.size.width === gridSize && curr.size.height === gridSize;
                                        } catch (e) {
                                            return false;
                                        }
                                    }
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 36
                                    enabled: !root.lockGridSize
                                    opacity: enabled ? 1.0 : 0.50
                                    hoverEnabled: true
                                    contentItem: Text {
                                        text: cloudGridBtn.gridSize + "x" + cloudGridBtn.gridSize
                                        font.pixelSize: Theme.fontSizeMd
                                        font.weight: cloudGridBtn.isActive ? Font.DemiBold : Font.Normal
                                        color: Theme.textPrimary
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        color: cloudGridBtn.isActive ? Theme.bgSelected : (cloudGridBtn.pressed ? Theme.bgPressed : (cloudGridBtn.hovered ? Theme.bgHover : "transparent"))
                                        radius: Theme.radiusMd
                                        border.color: cloudGridBtn.isActive ? Theme.accent : (cloudGridBtn.hovered ? Theme.borderHover : Theme.border)
                                        border.width: 1
                                    }
                                    onClicked: { root.setGridSize(cloudGridBtn.gridSize); moreMenu.close(); }
                                }
                            }
                        }
                    }
                }
            }

            Item {
                width: Theme.topBarSpacing + 1 + Theme.topBarSpacing
                height: Theme.topBarHeight
                Rectangle {
                    anchors.centerIn: parent
                    width: 1
                    height: Theme.topBarDividerHeight
                    color: Theme.topBarDividerColor
                }
            }

            TopBarToolButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "pin"
                iconActive: !root.barAutoCollapse
                selected: iconActive
                iconRotation: iconActive ? 0 : -45
                iconColor: iconActive ? Theme.iconPinActive : (hovered ? Theme.iconPinHover : Theme.iconPin)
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

            Button {
                id: quitButton
                padding: 0
                anchors.verticalCenter: parent.verticalCenter
                width: Theme.topBarButtonSize
                height: Theme.topBarButtonSize
                contentItem: Text {
                    text: "✕"
                    font.pixelSize: Theme.fontSizeBase + 2
                    color: (quitButton.hovered || quitButton.pressed) ? Theme.danger : Theme.textPrimary
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: quitButton.pressed ? Theme.topBarButtonBgPressed : (quitButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                    radius: Theme.topBarButtonRadius
                }
                onClicked: root.requestQuit()
                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: quitButton.hovered
                ToolTip.text: qsTranslate("RootWindow", "LNG_01127")
            }
        }
    }
}
