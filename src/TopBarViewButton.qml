import QtQuick 2.12
import QtQuick.Controls 2.12
import CCTV_Viewer.Themes 1.0

Button {
    id: control
    focusPolicy: Qt.NoFocus
    property int layoutIndex: -1
    property bool isActive: false
    property bool showNvrIcon: false
    property string badgeColor: ""
    property bool isSearchHighlighted: false
    property int buttonHeight: Theme.badgeViewHeight
    property int horizontalPad: Theme.badgeViewPaddingX

    implicitHeight: buttonHeight
    height: buttonHeight
    topPadding: 0
    bottomPadding: 0
    leftPadding: horizontalPad
    rightPadding: horizontalPad

    readonly property bool isTabStyle: Theme.badgeViewStyle === "tab"
    readonly property bool hasCustomColor: badgeColor !== ""
    readonly property color customQColor: hasCustomColor ? badgeColor : Theme.accent
    readonly property bool customIsLight: hasCustomColor && Theme.isLightColor(customQColor)
    readonly property color activeTextColor: isTabStyle
        ? Theme.badgeViewTextActive
        : (hasCustomColor ? (customIsLight ? Theme.textOnAccent : Theme.textPrimary) : Theme.badgeViewTextActive)
    readonly property string activeIconColorStr: Theme.svg(activeTextColor)

    readonly property string iconColorStr: control.isActive
        ? activeIconColorStr
        : (control.hovered ? Theme.svg(Theme.iconNvrViewHover) : (hasCustomColor ? Theme.svg(Theme.iconNvrViewCustom) : Theme.svg(Theme.iconNvrView)))
    readonly property string iconLedStr: control.isActive
        ? activeIconColorStr
        : (hasCustomColor ? Theme.svg(control.customQColor) : Theme.svg(Theme.iconNvrViewLed))

    readonly property real resolvedRadius: Theme.badgeViewRadius >= 0
        ? Theme.badgeViewRadius
        : (isTabStyle ? 0 : (control.buttonHeight / 2))

    contentItem: Row {
        spacing: Theme.badgeViewIconSpacing
        Image {
            visible: control.showNvrIcon
            width: Theme.iconSizeSm
            height: Theme.iconSizeSm
            sourceSize.width: Theme.iconSizeSm * 2
            sourceSize.height: Theme.iconSizeSm * 2
            anchors.verticalCenter: parent.verticalCenter
            source: "data:image/svg+xml;utf8," +
                    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none'>" +
                    "<rect x='2' y='6' width='20' height='11' rx='2' stroke='" + control.iconColorStr + "' stroke-width='2'/>" +
                    "<line x1='2' y1='12.5' x2='22' y2='12.5' stroke='" + control.iconColorStr + "' stroke-width='1.3'/>" +
                    "<circle cx='5.5' cy='9.2' r='1.2' fill='" + control.iconLedStr + "'/>" +
                    "<circle cx='8.5' cy='9.2' r='1.0' fill='" + control.iconColorStr + "'/>" +
                    "<line x1='12' y1='9.2' x2='19' y2='9.2' stroke='" + control.iconColorStr + "' stroke-width='1.7' stroke-linecap='round'/>" +
                    "<line x1='5' y1='14.8' x2='9' y2='14.8' stroke='" + control.iconColorStr + "' stroke-width='1.4' stroke-linecap='round'/>" +
                    "<line x1='15' y1='14.8' x2='19' y2='14.8' stroke='" + control.iconColorStr + "' stroke-width='1.4' stroke-linecap='round'/>" +
                    "<line x1='5.5' y1='17' x2='5.5' y2='19.2' stroke='" + control.iconColorStr + "' stroke-width='2' stroke-linecap='round'/>" +
                    "<line x1='18.5' y1='17' x2='18.5' y2='19.2' stroke='" + control.iconColorStr + "' stroke-width='2' stroke-linecap='round'/>" +
                    "</svg>"
        }
        Text {
            text: Theme.badgeViewUppercase ? control.text.toUpperCase() : control.text
            font.bold: Theme.badgeViewBold
            font.pixelSize: Theme.badgeViewFontSize
            color: control.isActive
                ? control.activeTextColor
                : (control.hovered ? Theme.badgeViewTextHover : (control.hasCustomColor ? Theme.badgeViewTextCustom : Theme.badgeViewText))
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    background: Rectangle {
        color: {
            if (control.isTabStyle) {
                if (control.isActive) return Theme.badgeViewBgActive;
                if (control.pressed) return Theme.badgeViewBgPressed;
                return control.hovered ? Theme.badgeViewBgHover : Theme.badgeViewBg;
            }
            if (control.isActive) {
                return control.hasCustomColor ? control.badgeColor : Theme.badgeViewBgActive;
            }
            if (control.pressed) return Theme.badgeViewBgPressed;
            if (control.hasCustomColor) {
                return Theme.tint(Theme.badgeViewBg, control.customQColor, control.hovered ? Theme.badgeViewCustomTintHoverAlpha : Theme.badgeViewCustomTintAlpha);
            }
            return control.hovered ? Theme.badgeViewBgHover : Theme.badgeViewBg;
        }
        radius: control.resolvedRadius
        border.color: {
            if (control.isSearchHighlighted) {
                return Theme.badgeViewSearchBorder;
            }
            if (control.isTabStyle) {
                return Theme.badgeViewBorder;
            }
            if (control.isActive) {
                return control.hasCustomColor ? control.badgeColor : Theme.badgeViewBorderActive;
            }
            if (control.hasCustomColor) {
                return control.badgeColor;
            }
            return control.hovered ? Theme.badgeViewBorderHover : Theme.badgeViewBorder;
        }
        border.width: control.isSearchHighlighted ? Theme.badgeViewSearchBorderWidth : Theme.badgeViewBorderWidth

        // Bottom accent underline used when badgeViewStyle === "tab"
        Rectangle {
            visible: control.isTabStyle && (control.isActive || control.hasCustomColor)
            anchors.bottom: parent.bottom
            width: parent.width
            height: Theme.badgeViewUnderlineHeight
            color: control.hasCustomColor ? control.badgeColor : Theme.badgeViewBorderActive
        }

        // Pulsing aura ring when highlighted from camera search
        Rectangle {
            visible: control.isSearchHighlighted
            anchors.fill: parent
            anchors.margins: -4
            radius: control.resolvedRadius + 4
            color: "transparent"
            border.color: Theme.badgeViewSearchBorder
            border.width: Theme.badgeViewSearchBorderWidth

            SequentialAnimation on opacity {
                running: control.isSearchHighlighted
                loops: Animation.Infinite
                NumberAnimation { from: 0.95; to: 0.20; duration: 420; easing.type: Easing.InOutQuad }
                NumberAnimation { from: 0.20; to: 0.95; duration: 420; easing.type: Easing.InOutQuad }
            }
        }
    }
}
