import QtQuick 2.12
import QtQuick.Controls 2.12
import CCTV_Viewer.Themes 1.0

// ApplicationWindow base whose window background and Qt Quick Controls 2 palette
// reactively track the active KVision Theme.
ApplicationWindow {
    color: Theme.bgWindow
    font.pixelSize: Theme.fontSizeBase

    palette {
        window: Theme.bgWindow
        windowText: Theme.textPrimary
        base: Theme.bgInput
        alternateBase: Theme.bgPanel
        text: Theme.textPrimary
        button: Theme.bgSurface
        buttonText: Theme.textPrimary
        brightText: Theme.textPrimary
        highlight: Theme.accent
        highlightedText: Theme.textOnAccent
        light: Theme.bgSurface
        midlight: Theme.bgHover
        mid: Theme.border
        dark: Theme.bgSidebar
        shadow: "black"
        toolTipBase: Theme.bgPopup
        toolTipText: Theme.textPrimary
    }
}
