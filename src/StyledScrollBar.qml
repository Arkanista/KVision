import QtQuick 2.12
import QtQuick.Controls 2.12
import CCTV_Viewer.Themes 1.0

ScrollBar {
    id: control

    // Set scrollView when attached to a QtQuick.Controls ScrollView (which does
    // not auto-position overridden ScrollBars the way Flickable/ListView does).
    property Item scrollView: null

    width: Theme.scrollbarWidth
    padding: 2
    z: 10
    policy: ScrollBar.AsNeeded
    visible: policy === ScrollBar.AlwaysOn || (policy !== ScrollBar.AlwaysOff && size > 0 && size < 1.0)

    Component.onCompleted: {
        if (scrollView) {
            x = Qt.binding(function() { return scrollView.width - width - 6; });
            y = Qt.binding(function() { return scrollView.topPadding + 4; });
            height = Qt.binding(function() { return Math.max(0, scrollView.availableHeight - 8); });
        }
    }

    contentItem: Rectangle {
        implicitWidth: Theme.scrollbarThumbWidth
        radius: Theme.scrollbarRadius
        color: control.pressed ? Theme.scrollThumbPressed : (control.hovered ? Theme.scrollThumbHover : Theme.scrollThumb)
    }

    background: Rectangle {
        implicitWidth: Theme.scrollbarWidth
        radius: Theme.scrollbarTrackRadius
        color: Theme.scrollTrack
        border.color: Theme.scrollBorder
        border.width: 1
    }
}
