import QtQuick 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtGraphicalEffects 1.12
import CCTV_Viewer.Themes 1.0

Button {
    id: control

    property int pageIndex: -1
    property int activeIndex: -1
    // 0 = top-level, 1 = sub-tab, 2 = nested sub-tab
    property int indentLevel: 0
    // Static SVG resource path (tinted with ColorOverlay)
    property string iconSource: ""
    // Inline SVG inner elements (without outer <svg> tag; color injected automatically)
    property string inlineSvgBody: ""
    // Optional indicator for running background service (e.g., RemoteControl)
    property bool showRunningBadge: false
    property bool selectable: true

    readonly property bool isSelected: selectable && pageIndex >= 0 && activeIndex === pageIndex
    readonly property int resolvedHeight: indentLevel === 2
        ? Theme.settingsNavNestedItemHeight
        : (indentLevel === 1 ? Theme.settingsNavSubItemHeight : Theme.settingsNavItemHeight)
    readonly property int resolvedIndent: indentLevel === 2
        ? Theme.settingsNavNestedIndent
        : (indentLevel === 1 ? Theme.settingsNavSubIndent : 0)
    readonly property int resolvedTopMargin: indentLevel === 2 ? Theme.settingsNavNestedTopMargin : 0
    readonly property int resolvedLeftPad: indentLevel === 0 ? Theme.settingsNavLeftPad : Theme.settingsNavSubLeftPad
    readonly property int resolvedSpacing: indentLevel === 2
        ? Theme.settingsNavNestedSpacingInner
        : (indentLevel === 1 ? Theme.settingsNavSubSpacingInner : Theme.settingsNavSpacingInner)
    readonly property int resolvedIconSize: indentLevel === 2
        ? Theme.settingsNavNestedIconSize
        : (indentLevel === 1 ? Theme.settingsNavSubIconSize : Theme.settingsNavIconSize)
    readonly property int resolvedFontSize: indentLevel === 0 ? Theme.settingsNavFontSize : Theme.settingsNavSubFontSize
    readonly property color resolvedTextColor: isSelected
        ? Theme.settingsNavActiveText
        : (hovered ? Theme.textPrimary : Theme.textMuted)
    readonly property color resolvedIconColor: isSelected
        ? Theme.settingsNavActiveIcon
        : (hovered ? Theme.settingsNavHoverIcon : Theme.textMuted)

    Layout.fillWidth: true
    Layout.leftMargin: resolvedIndent
    Layout.topMargin: resolvedTopMargin
    Layout.rightMargin: isSelected ? 0 : (Theme.settingsSidebarPadding + 10)
    Layout.preferredHeight: resolvedHeight
    implicitHeight: resolvedHeight
    padding: 0
    topPadding: 0
    bottomPadding: 0
    leftPadding: 0
    rightPadding: 0
    hoverEnabled: true

    background: Rectangle {
        color: control.isSelected
            ? Theme.settingsNavActiveBg
            : (control.hovered ? Theme.settingsNavHoverBg : "transparent")
        radius: Theme.radiusMd

        Rectangle {
            anchors.left: parent.left
            width: Theme.settingsNavIndicatorWidth
            height: parent.height
            color: Theme.accent
            visible: Theme.settingsNavShowLeftStripe && control.isSelected
        }
    }

    contentItem: Item {
        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: control.resolvedLeftPad
            anchors.rightMargin: control.isSelected ? (Theme.settingsSidebarPadding + 14) : 10
            spacing: control.resolvedSpacing

            Item {
                visible: control.iconSource !== ""
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: control.resolvedIconSize
                implicitHeight: control.resolvedIconSize

                Image {
                    id: staticIcon
                    source: control.iconSource
                    anchors.fill: parent
                    fillMode: Image.PreserveAspectFit
                    sourceSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                    smooth: true
                    mipmap: true
                    layer.enabled: true
                    layer.textureSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                }

                ColorOverlay {
                    anchors.fill: staticIcon
                    source: staticIcon
                    color: control.resolvedIconColor
                    cached: true
                }
            }

            Image {
                visible: control.inlineSvgBody !== ""
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredWidth: control.resolvedIconSize
                Layout.preferredHeight: control.resolvedIconSize
                sourceSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                smooth: true
                mipmap: true
                fillMode: Image.PreserveAspectFit
                source: {
                    if (control.inlineSvgBody === "") return "";
                    var c = Theme.svg(control.resolvedIconColor);
                    var body = control.inlineSvgBody.split("{c}").join(c);
                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>" + body + "</svg>";
                }
            }

            Text {
                text: control.text
                color: control.resolvedTextColor
                font.pixelSize: control.resolvedFontSize
                font.weight: control.isSelected ? Font.DemiBold : Font.Normal
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignVCenter
            }

            Image {
                visible: control.showRunningBadge && Theme.settingsNavRunningIndicator === "check"
                Layout.alignment: Qt.AlignVCenter
                Layout.preferredWidth: 15
                Layout.preferredHeight: 15
                sourceSize: Qt.size(30, 30)
                smooth: true
                mipmap: true
                fillMode: Image.PreserveAspectFit
                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.ok) + "' stroke-width='2.6' stroke-linecap='round' stroke-linejoin='round'><polyline points='20 6 9 17 4 12'/></svg>"
            }

            Rectangle {
                visible: control.showRunningBadge && Theme.settingsNavRunningIndicator !== "check"
                Layout.alignment: Qt.AlignVCenter
                width: 7
                height: 7
                radius: 3.5
                color: Theme.ok
            }
        }
    }
}
