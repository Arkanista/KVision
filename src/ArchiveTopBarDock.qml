import QtQuick 2.12
import QtQuick.Controls 2.12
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
    readonly property real topInset: Theme.topBarTopHiddenInset
    readonly property real visiblePushHeight: Math.round(Math.max(0, y + height))

    property bool animReady: false
    Component.onCompleted: Qt.callLater(function() { animReady = true; })

    height: Theme.topBarHeight + topInset
    width: contentRow.implicitWidth + Theme.topBarPaddingX * 2
    x: Math.round((containerWidth - width) * 0.5)
    color: !Theme.topBarAllowTransparency
        ? Theme.topBarBgColor
        : Theme.rgba(Theme.topBarBgColor, Math.max(0.0, Math.min(1.0, (100 - root.topBarTransparency) / 100.0)))
    radius: Theme.topBarRadius
    y: isShown ? -topInset : -height

    Behavior on y {
        enabled: root.animReady
        NumberAnimation {
            duration: Theme.topBarAnimDurationMs
            easing.type: Easing.OutCubic
        }
    }

    MouseArea {
        id: barMouseArea
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: Theme.topBarHeight
        hoverEnabled: true

        Row {
            id: contentRow
            anchors.centerIn: parent
            height: Theme.topBarHeight
            spacing: Theme.topBarSpacing

            Button {
                id: closeButton
                padding: 0
                anchors.verticalCenter: parent.verticalCenter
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
                    color: closeButton.pressed ? Theme.dangerPressed : (closeButton.hovered ? Theme.dangerHover : Theme.dangerBase)
                    radius: Theme.topBarButtonRadius
                }
                onClicked: root.requestClose()
                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: closeButton.hovered
                ToolTip.text: qsTranslate("PlaybackWindow", "LNG_00121")
            }

            TopBarToolButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "pin"
                iconActive: !root.barAutoCollapse
                iconRotation: iconActive ? 0 : -45
                iconColor: iconActive ? Theme.iconPinActive : (hovered ? Theme.iconPinHover : Theme.iconPin)
                borderIdleColor: iconActive ? Theme.primary : Theme.topBarButtonBorder
                borderHoverColor: iconActive ? Theme.primaryHover : Theme.borderHover
                borderIdleWidth: iconActive ? 1 : Theme.topBarButtonBorderWidth
                toolTipText: iconActive ? qsTranslate("PlaybackWindow", "LNG_00120") : qsTranslate("PlaybackWindow", "LNG_00119")
                onClicked: root.togglePin()
            }

            TopBarToolButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "fullscreen"
                iconActive: root.isFullScreen
                iconColor: hovered ? Theme.iconAccent : (iconActive ? Theme.iconAccent : Theme.iconFullscreen)
                borderHoverColor: Theme.accent
                useCustomBorderOnHover: true
                toolTipText: iconActive ? qsTranslate("PlaybackWindow", "LNG_00118") : qsTranslate("PlaybackWindow", "LNG_00117")
                onClicked: root.toggleFullScreen()
            }

            TopBarToolButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "sidebar"
                iconActive: root.sidebarVisible
                iconColor: root.sidebarVisible
                    ? (hovered ? Theme.iconAccent : Theme.iconSidebarActive)
                    : (hovered ? Theme.iconSidebarHover : Theme.iconSidebar)
                borderIdleColor: root.sidebarVisible ? Theme.accent : Theme.topBarButtonBorder
                borderHoverColor: Theme.accent
                borderIdleWidth: root.sidebarVisible ? 1 : Theme.topBarButtonBorderWidth
                useCustomBorderOnHover: true
                toolTipText: root.sidebarVisible ? qsTranslate("PlaybackWindow", "LNG_00116") : qsTranslate("PlaybackWindow", "LNG_00115")
                onClicked: root.toggleSidebar()
            }

            TopBarToolButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "timeline"
                iconActive: !root.hideTimelineOption
                iconColor: !root.hideTimelineOption
                    ? (hovered ? Theme.okHover : Theme.ok)
                    : (hovered ? Theme.iconHover : Theme.iconMuted)
                borderIdleColor: !root.hideTimelineOption ? Theme.okBorder : Theme.topBarButtonBorder
                borderHoverColor: !root.hideTimelineOption ? Theme.okHover : Theme.borderHover
                borderIdleWidth: !root.hideTimelineOption ? 1 : Theme.topBarButtonBorderWidth
                useCustomBorderOnHover: true
                toolTipText: root.hideTimelineOption ? qsTranslate("PlaybackWindow", "LNG_00114") : qsTranslate("PlaybackWindow", "LNG_00113")
                onClicked: root.toggleTimeline()
            }

            Item {
                width: 13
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
                iconName: "recordingsFolder"
                iconColor: hovered ? Theme.iconAccent : Theme.iconMuted
                borderHoverColor: Theme.accent
                useCustomBorderOnHover: true
                toolTipText: qsTranslate("PlaybackWindow", "LNG_00112")
                onClicked: root.openRecordingsFolder()
            }

            TopBarToolButton {
                anchors.verticalCenter: parent.verticalCenter
                iconName: "snapshotsFolder"
                iconColor: hovered ? Theme.iconPrimary : Theme.iconMuted
                borderHoverColor: Theme.primary
                useCustomBorderOnHover: true
                toolTipText: qsTranslate("PlaybackWindow", "LNG_00111")
                onClicked: root.openSnapshotsFolder()
            }

            Item {
                width: 13
                height: Theme.topBarHeight
                Rectangle {
                    anchors.centerIn: parent
                    width: 1
                    height: Theme.topBarDividerHeight
                    color: Theme.topBarDividerColor
                }
            }

            Repeater {
                model: [
                    { label: "1x1", c: 1, r: 1 },
                    { label: "1x2", c: 1, r: 2 },
                    { label: "2x1", c: 2, r: 1 },
                    { label: "2x2", c: 2, r: 2 }
                ]
                delegate: Button {
                    id: gridBtn
                    padding: 0
                    horizontalPadding: 0
                    verticalPadding: 0
                    text: modelData.label
                    width: Math.max(34, Theme.topBarButtonSize + 4)
                    height: Theme.topBarButtonSize
                    anchors.verticalCenter: parent.verticalCenter
                    hoverEnabled: true
                    readonly property bool isActive: root.gridColumns === modelData.c && root.gridRows === modelData.r

                    contentItem: Text {
                        text: gridBtn.text
                        font.bold: true
                        font.pixelSize: 10
                        color: gridBtn.isActive ? Theme.badgeViewTextActive : (gridBtn.hovered ? Theme.badgeViewTextHover : Theme.badgeViewText)
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: gridBtn.isActive ? Theme.badgeViewBgActive : (gridBtn.pressed ? Theme.badgeViewBgPressed : (gridBtn.hovered ? Theme.badgeViewBgHover : Theme.badgeViewBg))
                        radius: Theme.topBarButtonRadius
                        border.color: gridBtn.isActive ? Theme.badgeViewBorderActive : (gridBtn.hovered ? Theme.badgeViewBorderHover : Theme.badgeViewBorder)
                        border.width: 1
                    }
                    onClicked: root.setGridDimensions(modelData.c, modelData.r)
                }
            }
        }
    }
}
