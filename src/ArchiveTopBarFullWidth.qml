import QtQuick 2.12
import QtQuick.Controls 2.12
import QtQuick.Layouts 1.12
import CCTV_Viewer.Themes 1.0

Rectangle {
    id: root

    property real containerWidth: 1280
    property bool barAutoCollapse: false
    property bool sidebarVisible: true
    property bool hideTimelineOption: false
    property bool isFullScreen: false
    property int gridColumns: 2
    property int gridRows: 2
    property bool isShown: true
    property real topBarTransparency: 40

    signal requestClose()
    signal togglePin()
    signal toggleFullScreen()
    signal toggleSidebar()
    signal toggleTimeline()
    signal openRecordingsFolder()
    signal openSnapshotsFolder()
    signal setGridDimensions(int cols, int rows)

    readonly property bool barContainsMouse: barMouseArea.containsMouse
    readonly property bool showToolLabels: Theme.topBarShowToolLabels && width >= Theme.topBarShowToolLabelsMinWidth
    readonly property real topInset: 0
    readonly property real visiblePushHeight: Math.round(Math.max(0, y + height))

    property bool animReady: false
    Component.onCompleted: Qt.callLater(function() { animReady = true; })

    height: Theme.topBarHeight
    width: containerWidth
    color: !Theme.topBarAllowTransparency
        ? Theme.topBarBgColor
        : Theme.rgba(Theme.topBarBgColor, Math.max(0.0, Math.min(1.0, (100 - root.topBarTransparency) / 100.0)))
    opacity: (y + height) > 0.5 ? 1.0 : 0.0
    y: isShown ? 0 : -height

    Behavior on y {
        enabled: root.animReady
        NumberAnimation {
            duration: Theme.topBarAnimDurationMs
            easing.type: Easing.OutCubic
        }
    }

    Rectangle {
        visible: Theme.topBarHasBottomBorder && (root.y + root.height) > 0.5
        anchors.bottom: parent.bottom
        width: parent.width
        height: 1
        color: Theme.topBarBorderColor
    }

    MouseArea {
        id: barMouseArea
        anchors.fill: parent
        hoverEnabled: true

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: Theme.topBarPaddingX
            anchors.rightMargin: Theme.topBarPaddingX
            spacing: 0

            // Left: flush flat grid selector tabs
            Row {
                height: Theme.topBarHeight
                spacing: 0

                Repeater {
                    model: [
                        { label: "1x1", c: 1, r: 1 },
                        { label: "1x2", c: 1, r: 2 },
                        { label: "2x1", c: 2, r: 1 },
                        { label: "2x2", c: 2, r: 2 }
                    ]
                    delegate: Button {
                        id: gridTab
                        padding: 0
                        horizontalPadding: 0
                        verticalPadding: 0
                        text: modelData.label
                        width: 54
                        height: Theme.topBarHeight
                        hoverEnabled: true
                        readonly property bool isActive: root.gridColumns === modelData.c && root.gridRows === modelData.r

                        contentItem: Text {
                            text: gridTab.text
                            font.pixelSize: Theme.badgeViewFontSize
                            color: gridTab.isActive ? Theme.badgeViewTextActive : (gridTab.hovered ? Theme.badgeViewTextHover : Theme.badgeViewText)
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            color: gridTab.isActive ? Theme.badgeViewBgActive : (gridTab.pressed ? Theme.topBarButtonBgPressed : (gridTab.hovered ? Theme.topBarButtonBgHover : "transparent"))
                            Rectangle {
                                visible: gridTab.isActive
                                anchors.bottom: parent.bottom
                                width: parent.width
                                height: Theme.badgeViewUnderlineHeight
                                color: Theme.badgeViewBorderActive
                            }
                        }
                        onClicked: root.setGridDimensions(modelData.c, modelData.r)
                    }
                }
            }

            Item { Layout.fillWidth: true }

            // Right: tools + folders + window controls (zero manual x math)
            Row {
                height: Theme.topBarHeight
                spacing: Theme.topBarSpacing

                TopBarToolButton {
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: "sidebar"
                    iconActive: root.sidebarVisible
                    selected: root.sidebarVisible
                    iconColor: root.sidebarVisible ? Theme.iconSidebarActive : (hovered ? Theme.iconHover : Theme.iconDefault)
                    labelText: qsTranslate("PlaybackWindow", "LNG_00164")
                    showLabel: root.showToolLabels
                    toolTipText: root.sidebarVisible ? qsTranslate("PlaybackWindow", "LNG_00116") : qsTranslate("PlaybackWindow", "LNG_00115")
                    onClicked: root.toggleSidebar()
                }

                TopBarToolButton {
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: "timeline"
                    iconActive: !root.hideTimelineOption
                    selected: !root.hideTimelineOption
                    iconColor: !root.hideTimelineOption ? Theme.iconActive : (hovered ? Theme.iconHover : Theme.iconDefault)
                    labelText: qsTranslate("PlaybackWindow", "LNG_01119")
                    showLabel: root.showToolLabels
                    toolTipText: root.hideTimelineOption ? qsTranslate("PlaybackWindow", "LNG_00114") : qsTranslate("PlaybackWindow", "LNG_00113")
                    onClicked: root.toggleTimeline()
                }

                Item {
                    width: Theme.topBarSpacing + 1 + Theme.topBarSpacing
                    height: Theme.topBarHeight
                    Rectangle { anchors.centerIn: parent; width: 1; height: Theme.topBarDividerHeight; color: Theme.topBarDividerColor }
                }

                TopBarToolButton {
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: "recordingsFolder"
                    iconColor: hovered ? Theme.iconHover : Theme.iconDefault
                    labelText: qsTranslate("PlaybackWindow", "LNG_01117")
                    showLabel: root.showToolLabels
                    toolTipText: qsTranslate("PlaybackWindow", "LNG_00112")
                    onClicked: root.openRecordingsFolder()
                }

                TopBarToolButton {
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: "snapshotsFolder"
                    iconColor: hovered ? Theme.iconHover : Theme.iconDefault
                    labelText: qsTranslate("PlaybackWindow", "LNG_01120")
                    showLabel: root.showToolLabels
                    toolTipText: qsTranslate("PlaybackWindow", "LNG_00111")
                    onClicked: root.openSnapshotsFolder()
                }

                Item {
                    width: Theme.topBarSpacing + 1 + Theme.topBarSpacing
                    height: Theme.topBarHeight
                    Rectangle { anchors.centerIn: parent; width: 1; height: Theme.topBarDividerHeight; color: Theme.topBarDividerColor }
                }

                TopBarToolButton {
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: "pin"
                    iconActive: !root.barAutoCollapse
                    selected: iconActive
                    iconRotation: iconActive ? 0 : -45
                    iconColor: iconActive ? Theme.iconPinActive : (hovered ? Theme.iconPinHover : Theme.iconPin)
                    toolTipText: iconActive ? qsTranslate("PlaybackWindow", "LNG_00120") : qsTranslate("PlaybackWindow", "LNG_00119")
                    onClicked: root.togglePin()
                }

                TopBarToolButton {
                    anchors.verticalCenter: parent.verticalCenter
                    iconName: "fullscreen"
                    iconActive: root.isFullScreen
                    iconColor: hovered ? Theme.iconFullscreenHover : (iconActive ? Theme.iconFullscreenActive : Theme.iconFullscreen)
                    toolTipText: iconActive ? qsTranslate("PlaybackWindow", "LNG_00118") : qsTranslate("PlaybackWindow", "LNG_00117")
                    onClicked: root.toggleFullScreen()
                }

                Button {
                    id: closeButton
                    padding: 0
                    anchors.verticalCenter: parent.verticalCenter
                    width: Theme.topBarButtonSize
                    height: Theme.topBarButtonSize
                    contentItem: Text {
                        text: "✕"
                        font.pixelSize: Theme.fontSizeBase + 2
                        color: (closeButton.hovered || closeButton.pressed) ? Theme.danger : Theme.textPrimary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: closeButton.pressed ? Theme.topBarButtonBgPressed : (closeButton.hovered ? Theme.topBarButtonBgHover : Theme.topBarButtonBg)
                        radius: Theme.topBarButtonRadius
                    }
                    onClicked: root.requestClose()
                    ToolTip.delay: Compact.toolTipDelay
                    ToolTip.timeout: Compact.toolTipTimeout
                    ToolTip.visible: closeButton.hovered
                    ToolTip.text: qsTranslate("PlaybackWindow", "LNG_00121")
                }
            }
        }
    }
}
