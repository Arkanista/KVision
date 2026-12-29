import QtQuick 2.12
import QtGraphicalEffects 1.12
import CCTV_Viewer.Themes 1.0

// Reusable SVG icon supporting both static .svg resources (with optional ColorOverlay tinting)
// and inline SVG path markup (automatically themed with Theme.svg(color)).
Item {
    id: root

    // Static resource URL (e.g. "qrc:/images/menu-settings.svg")
    property string source: ""
    // Inline SVG body markup (e.g. "<path d='...'/>")
    property string svgBody: ""
    property string viewBox: "0 0 24 24"
    property real strokeWidth: 2.0
    property string strokeColor: ""
    property string fillColor: "none"
    property color color: Theme.iconDefault
    property int size: Theme.iconSizeMd
    // When empty source is not used, tint static SVGs when explicitly enabled or Theme.iconRecolorStaticSvgs is true
    property bool tintEnabled: Theme.iconRecolorStaticSvgs

    implicitWidth: size
    implicitHeight: size

    readonly property bool usingInlineSvg: root.svgBody !== ""
    readonly property string resolvedInlineSource: {
        if (!usingInlineSvg) {
            return "";
        }
        var sCol = root.strokeColor !== "" ? root.strokeColor : Theme.svg(root.color);
        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='"
            + root.viewBox + "' fill='" + root.fillColor + "' stroke='" + sCol
            + "' stroke-width='" + root.strokeWidth + "' stroke-linecap='round' stroke-linejoin='round'>"
            + root.svgBody + "</svg>";
    }

    Image {
        id: img
        anchors.fill: parent
        sourceSize: Qt.size(Math.max(1, Math.round(root.width * 2)), Math.max(1, Math.round(root.height * 2)))
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        source: root.usingInlineSvg ? root.resolvedInlineSource : root.source
        visible: root.usingInlineSvg || !root.tintEnabled
        layer.enabled: !root.usingInlineSvg && root.tintEnabled
        layer.textureSize: Qt.size(Math.max(1, Math.round(root.width * 2)), Math.max(1, Math.round(root.height * 2)))
    }

    ColorOverlay {
        anchors.fill: img
        source: img
        color: root.color
        cached: true
        visible: !root.usingInlineSvg && root.tintEnabled && root.source !== ""
    }
}
