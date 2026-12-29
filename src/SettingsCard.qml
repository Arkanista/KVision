import QtQuick 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import CCTV_Viewer.Themes 1.0

GroupBox {
    id: control

    property Component headerExtra: null
    property color cardBorderColor: Theme.border

    leftPadding: Theme.settingsCardPadding
    rightPadding: Theme.settingsCardPadding
    bottomPadding: Theme.settingsCardPadding
    topPadding: Theme.settingsSectionTitleInsideCard
        ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8))
        : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

    background: Rectangle {
        color: Theme.bgPanel
        border.color: control.cardBorderColor
        border.width: 1
        radius: Theme.settingsCardRadius
    }

    label: RowLayout {
        x: Theme.settingsSectionTitleInsideCard ? control.leftPadding : 6
        y: Theme.settingsSectionTitleInsideCard ? 12 : 0
        width: control.availableWidth
        spacing: 6

        Text {
            text: control.title
            color: Theme.settingsSectionTitleColor
            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
            font.pixelSize: Theme.settingsSectionTitleSize
            elide: Text.ElideRight
            Layout.fillWidth: control.headerExtra === null
        }

        Loader {
            sourceComponent: control.headerExtra
            visible: control.headerExtra !== null
            Layout.alignment: Qt.AlignVCenter
        }
    }
}
