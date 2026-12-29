import QtQuick 2.12
import QtQuick.Controls 2.12
import CCTV_Viewer.Themes 1.0

Button {
    id: control

    // Variants: "primary" | "accentTint" | "secondary" | "ghost" | "toggle" | "ok" | "warn" | "danger"
    property string variant: "secondary"
    // Sizes: "md" | "sm" | "xs"
    property string size: "md"
    // Active tone for variant === "toggle": "accent" | "ok" | "warn" | "primary"
    property string activeTone: "accent"
    property string iconSource: ""
    property int iconSize: size === "xs" ? 12 : (size === "sm" ? 13 : 15)
    property bool boldText: (variant === "primary" || variant === "accentTint" || isActive)

    readonly property bool isActive: checked || highlighted
    readonly property int resolvedFontSize: size === "xs"
        ? Theme.fontSizeXs
        : (size === "sm"
            ? Theme.fontSizeSm
            : Theme.settingsButtonFontSize)
    readonly property real resolvedRadius: size === "xs" ? Theme.radiusSm : Theme.radiusMd
    readonly property int resolvedHeight: size === "xs"
        ? 24
        : (size === "sm" ? Math.max(30, Theme.controlHeightSm) : Math.max(34, Theme.controlHeight))
    readonly property int minSquareSize: size === "xs" ? 24 : (size === "sm" ? 30 : 34)

    readonly property color resolvedBgColor: {
        if (!control.enabled) {
            if (control.variant === "toggle" && control.isActive) {
                if (control.activeTone === "ok") return Theme.okTint;
                if (control.activeTone === "warn") return Theme.warnTint;
                if (control.activeTone === "primary") return Theme.primaryTint;
                return Theme.bgSelected;
            }
            return Theme.bgSurfaceAlt;
        }
        if (control.variant === "primary") {
            return control.pressed ? Theme.accentPressed : (control.hovered ? Theme.accentHover : Theme.accent);
        }
        if (control.variant === "accentTint") {
            return control.pressed ? Theme.rgba(Theme.accent, 0.28) : (control.hovered ? Theme.bgSelected : Theme.accentTint);
        }
        if (control.variant === "ok") {
            return control.pressed ? Theme.btnOkPressed : (control.hovered ? Theme.btnOkHover : Theme.btnOkBg);
        }
        if (control.variant === "warn") {
            return control.pressed
                ? Theme.rgba(Theme.warn, 0.30)
                : (control.hovered ? Theme.rgba(Theme.warn, 0.22) : Theme.warnTint);
        }
        if (control.variant === "danger") {
            return control.pressed ? Theme.dangerPressed : (control.hovered ? Theme.dangerBase : Theme.dangerTint);
        }
        if (control.variant === "ghost") {
            return control.pressed ? Theme.bgPressed : (control.hovered ? Theme.bgHover : "transparent");
        }
        if (control.variant === "toggle" && control.isActive) {
            if (control.activeTone === "ok") {
                return control.pressed ? Theme.rgba(Theme.ok, 0.28) : Theme.okTint;
            }
            if (control.activeTone === "warn") {
                return control.pressed ? Theme.rgba(Theme.warn, 0.28) : Theme.warnTint;
            }
            if (control.activeTone === "primary") {
                return control.pressed ? Theme.rgba(Theme.primary, 0.28) : Theme.primaryTint;
            }
            return control.pressed ? Theme.rgba(Theme.accent, 0.28) : Theme.bgSelected;
        }
        // "secondary" or inactive "toggle"
        return control.pressed ? Theme.bgPressed : (control.hovered ? Theme.bgHover : Theme.bgSurface);
    }

    readonly property color resolvedBorderColor: {
        if (!control.enabled) {
            if (control.variant === "toggle" && control.isActive) {
                if (control.activeTone === "ok") return Theme.ok;
                if (control.activeTone === "warn") return Theme.warn;
                if (control.activeTone === "primary") return Theme.primary;
                return Theme.accent;
            }
            return Theme.border;
        }
        if (control.variant === "primary") {
            return control.hovered ? Theme.accentHover : Theme.accent;
        }
        if (control.variant === "accentTint") {
            return control.hovered ? Theme.accent : Theme.accentBorder;
        }
        if (control.variant === "ok") {
            return control.hovered ? Theme.okBright : Theme.btnOkHover;
        }
        if (control.variant === "warn") {
            return control.hovered ? Theme.warn : Theme.warnBorder;
        }
        if (control.variant === "danger") {
            return control.hovered ? Theme.dangerBase : Theme.dangerBorder;
        }
        if (control.variant === "toggle" && control.isActive) {
            if (control.activeTone === "ok") return Theme.ok;
            if (control.activeTone === "warn") return Theme.warn;
            if (control.activeTone === "primary") return Theme.primary;
            return Theme.accent;
        }
        return control.hovered ? Theme.borderHover : Theme.border;
    }

    readonly property color resolvedTextColor: {
        if (!control.enabled) {
            if (control.variant === "toggle" && control.isActive) {
                if (control.activeTone === "ok") return Theme.ok;
                if (control.activeTone === "warn") return Theme.warn;
                if (control.activeTone === "primary") return Theme.primaryTextSoft;
                return Theme.settingsToggleActiveText;
            }
            return Theme.textDisabled;
        }
        if (control.variant === "primary") return Theme.textOnAccent;
        if (control.variant === "accentTint") return Theme.accent;
        if (control.variant === "ok") return Theme.textOnOk;
        if (control.variant === "warn") return Theme.warn;
        if (control.variant === "danger") return (control.hovered || control.pressed) ? Theme.textOnDanger : Theme.danger;
        if (control.variant === "toggle") {
            if (control.isActive) {
                if (control.activeTone === "ok") return Theme.ok;
                if (control.activeTone === "warn") return Theme.warn;
                if (control.activeTone === "primary") return Theme.primaryTextSoft;
                return Theme.settingsToggleActiveText;
            }
            return control.hovered ? Theme.textPrimary : Theme.textSecondary;
        }
        return Theme.textPrimary;
    }

    padding: 0
    topPadding: 0
    bottomPadding: 0
    leftPadding: size === "xs" ? 8 : (size === "sm" ? 12 : 14)
    rightPadding: size === "xs" ? 8 : (size === "sm" ? 12 : 14)
    hoverEnabled: true
    opacity: control.enabled ? 1.0 : ((control.variant === "toggle" && control.isActive) ? 0.75 : 0.72)

    readonly property real resolvedContentWidth: (control.iconSource !== "" ? control.iconSize : 0)
        + ((control.iconSource !== "" && control.text !== "") ? 6 : 0)
        + (control.text !== "" ? contentLabel.implicitWidth : 0)

    implicitHeight: resolvedHeight
    implicitWidth: Math.max(minSquareSize, resolvedContentWidth + leftPadding + rightPadding)

    contentItem: Item {
        id: contentHost
        implicitWidth: control.resolvedContentWidth
        implicitHeight: Math.max(control.iconSource !== "" ? control.iconSize : 0, contentLabel.implicitHeight)

        Row {
            id: contentRow
            anchors.centerIn: parent
            width: Math.min(control.resolvedContentWidth, Math.max(0, contentHost.width))
            spacing: (control.iconSource !== "" && control.text !== "") ? 6 : 0

            Image {
                visible: control.iconSource !== ""
                source: control.iconSource
                width: control.iconSize
                height: control.iconSize
                sourceSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                id: contentLabel
                visible: control.text !== ""
                text: control.text
                color: control.resolvedTextColor
                font.pixelSize: control.resolvedFontSize
                font.weight: control.boldText ? Font.DemiBold : Font.Normal
                elide: Text.ElideRight
                maximumLineCount: 1
                width: Math.min(implicitWidth, Math.max(0, contentRow.width - (control.iconSource !== "" ? control.iconSize + contentRow.spacing : 0)))
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    background: Rectangle {
        radius: control.resolvedRadius
        color: control.resolvedBgColor
        border.color: control.resolvedBorderColor
        border.width: (control.variant === "toggle" && control.isActive) ? 1.5 : 1
    }
}
