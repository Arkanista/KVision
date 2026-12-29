pragma Singleton

import QtQml 2.12
import QtQuick 2.12
import CCTV_Viewer.Themes 1.0

QtObject {
    readonly property real radius: Theme.radiusSm
    readonly property real spacing: Theme.spacingSm
    readonly property real buttonPadding: Theme.buttonPadding
    readonly property real contentPadding: Theme.contentPadding

    readonly property int toolTipDelay: Theme.toolTipDelay
    readonly property int toolTipTimeout: Theme.toolTipTimeout
}
