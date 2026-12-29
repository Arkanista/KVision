import QtQuick 2.12
import QtQuick.Templates 2.12 as T
import QtQuick.Controls 2.12
import CCTV_Viewer.Themes 1.0

T.Switch {
    id: control

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding,
                             implicitIndicatorHeight + topPadding + bottomPadding)

    padding: 4
    spacing: Compact.spacing
    hoverEnabled: true

    indicator: Rectangle {
        implicitWidth: 40
        implicitHeight: 22
        x: control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        radius: height / 2
        opacity: control.enabled ? 1.0 : 0.45

        color: control.checked
            ? (control.down ? Theme.accentPressed : (control.hovered ? Theme.accentHover : Theme.accent))
            : (control.down ? Theme.bgPressed : (control.hovered ? Theme.bgHover : Theme.bgSurface))
        border.color: control.checked
            ? Theme.accent
            : ((control.hovered || control.visualFocus) ? Theme.borderHover : Theme.borderStrong)
        border.width: 1

        Rectangle {
            x: control.checked ? parent.width - width - 3 : 3
            y: 3
            width: 16
            height: 16
            radius: 8
            color: control.checked ? Theme.textOnAccent : Theme.textMuted

            Behavior on x {
                NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
            }
        }
    }

    contentItem: Text {
        leftPadding: control.indicator && !control.mirrored ? control.indicator.width + control.spacing : 0
        rightPadding: control.indicator && control.mirrored ? control.indicator.width + control.spacing : 0

        text: control.text
        font.pixelSize: Theme.settingsBodyFontSize
        font.weight: control.checked ? Font.DemiBold : Font.Normal
        color: control.checked ? Theme.accent : Theme.textPrimary
        opacity: control.enabled ? 1.0 : 0.45
        wrapMode: Text.WordWrap
        verticalAlignment: Text.AlignVCenter
    }
}
