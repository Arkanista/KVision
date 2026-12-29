import QtQuick 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import QtQuick.Dialogs 1.3 as QuickDialogs
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Themes 1.0

Item {
    id: root
    Layout.fillWidth: true
    implicitHeight: rowLayout.implicitHeight

    property int globalIndex: -1
    property string category: "regular"
    property var layout: null
    property bool isCurrent: false
    property string placeholderText: ""
    property bool showDelete: true
    property string activateTooltip: ""
    property string deleteTooltip: ""
    property bool reorderEnabled: false
    property var dragState: null
    property Item dragParent: null
    property Item dragProxy: null
    property Item rowsContainer: null

    signal activateRequested()
    signal deleteRequested()

    readonly property bool isBeingDragged: dragState && dragState.sourceGlobalIndex === root.globalIndex && dragState.category === root.category
    readonly property bool isDropTarget: dragState && dragState.category === root.category && dragState.targetGlobalIndex === root.globalIndex && dragState.sourceGlobalIndex !== root.globalIndex
    readonly property bool dropAbove: isDropTarget && dragState.sourceGlobalIndex > root.globalIndex
    readonly property bool dropBelow: isDropTarget && dragState.sourceGlobalIndex < root.globalIndex

    opacity: isBeingDragged ? 0.35 : 1.0

    // Highlight background when hovered as a drop target
    Rectangle {
        anchors.fill: parent
        radius: 6
        color: root.isDropTarget ? Theme.bgSelected : "transparent"
    }

    // Drop indicator line (top or bottom edge)
    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: root.dropAbove ? parent.top : undefined
        anchors.bottom: root.dropBelow ? parent.bottom : undefined
        height: 2
        radius: 1
        color: Theme.accent
        visible: root.isDropTarget
        z: 5
    }

    RowLayout {
        id: rowLayout
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 10

        // Active view indicator
        Rectangle {
            width: 4
            height: 24
            radius: 2
            color: root.isCurrent ? Theme.accent : "transparent"
        }

        // Drag grip handle (only when reorderEnabled)
        Item {
            id: gripHandle
            visible: root.reorderEnabled
            width: visible ? 20 : 0
            height: 28

            Image {
                anchors.centerIn: parent
                width: 14
                height: 14
                sourceSize.width: 14
                sourceSize.height: 14
                source: {
                    var c = (dragMouseArea.containsMouse || root.isBeingDragged) ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.textDisabled);
                    return "data:image/svg+xml;utf8," +
                           "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + c + "'>" +
                           "<circle cx='9' cy='5' r='1.8'/><circle cx='15' cy='5' r='1.8'/>" +
                           "<circle cx='9' cy='12' r='1.8'/><circle cx='15' cy='12' r='1.8'/>" +
                           "<circle cx='9' cy='19' r='1.8'/><circle cx='15' cy='19' r='1.8'/>" +
                           "</svg>";
                }
            }

            MouseArea {
                id: dragMouseArea
                anchors.fill: parent
                hoverEnabled: true
                preventStealing: true
                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor

                function updateDropTarget(pointerYInParent) {
                    if (!root.rowsContainer || !root.dragParent) return;
                    var childrenList = root.rowsContainer.children;
                    var bestIdx = root.dragState.sourceGlobalIndex;
                    var bestDist = 1e9;
                    for (var i = 0; i < childrenList.length; ++i) {
                        var ch = childrenList[i];
                        if (!ch || !ch.visible || typeof ch.globalIndex !== "number" || ch.category !== root.category) {
                            continue;
                        }
                        var topY = ch.mapToItem(root.dragParent, 0, 0).y;
                        var bottomY = topY + ch.height;
                        if (pointerYInParent >= topY - 4 && pointerYInParent <= bottomY + 4) {
                            bestIdx = ch.globalIndex;
                            break;
                        }
                        var midY = (topY + bottomY) * 0.5;
                        var dist = Math.abs(pointerYInParent - midY);
                        if (dist < bestDist) {
                            bestDist = dist;
                            bestIdx = ch.globalIndex;
                        }
                    }
                    root.dragState.targetGlobalIndex = bestIdx;
                }

                onPressed: {
                    if (!root.dragState || !root.dragParent || !root.dragProxy) return;
                    var pt = gripHandle.mapToItem(root.dragParent, 0, 0);
                    root.dragProxy.x = pt.x;
                    root.dragProxy.y = pt.y;
                    root.dragState.sourceGlobalIndex = root.globalIndex;
                    root.dragState.targetGlobalIndex = root.globalIndex;
                    root.dragState.category = root.category;
                    root.dragState.previewText = (nameField.text && nameField.text.trim() !== "") ? nameField.text : root.placeholderText;
                }
                onPositionChanged: {
                    if (!pressed || !root.dragState || root.dragState.sourceGlobalIndex === -1 || !root.dragParent || !root.dragProxy) return;
                    var p = dragMouseArea.mapToItem(root.dragParent, mouse.x, mouse.y);
                    var maxY = Math.max(0, root.dragParent.height - root.dragProxy.height);
                    root.dragProxy.y = Math.max(0, Math.min(maxY, p.y - root.dragProxy.height * 0.5));
                    updateDropTarget(p.y);
                }
                onReleased: {
                    if (!root.dragState) return;
                    var fromIdx = root.dragState.sourceGlobalIndex;
                    var toIdx = root.dragState.targetGlobalIndex;
                    var sameCat = (root.dragState.category === root.category);
                    root.dragState.reset();
                    if (sameCat && fromIdx !== -1 && toIdx !== -1 && fromIdx !== toIdx) {
                        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.moveLayout) {
                            rootWindow.moveLayout(fromIdx, toIdx);
                        } else {
                            layoutsCollectionModel.move(fromIdx, toIdx);
                        }
                    }
                }
                onCanceled: {
                    if (root.dragState) {
                        root.dragState.reset();
                    }
                }

                ToolTip.delay: Compact.toolTipDelay
                ToolTip.timeout: Compact.toolTipTimeout
                ToolTip.visible: dragMouseArea.containsMouse && (!root.dragState || root.dragState.sourceGlobalIndex === -1)
                ToolTip.text: qsTr("LNG_00631")
            }
        }

        // Editable view name field
        TextField {
            id: nameField
            text: (root.layout && root.layout.name) ? root.layout.name : ""
            placeholderText: root.placeholderText
            selectByMouse: true
            Layout.fillWidth: true
            color: Theme.textPrimary
            background: Rectangle {
                color: Theme.bgWindow
                radius: 4
                border.color: nameField.activeFocus ? Theme.primary : Theme.border
            }
            onEditingFinished: {
                if (root.layout) {
                    root.layout.name = text;
                }
            }
        }

        // Group badge(s) (if assigned to one or more groups)
        Rectangle {
            readonly property string grpSummary: {
                if (!root.layout || !root.layout.groups || root.layout.groups.length === 0) return "";
                var parts = [];
                for (var i = 0; i < root.layout.groups.length; ++i) {
                    var g = String(root.layout.groups[i] || "").trim();
                    if (g !== "") parts.push(g);
                }
                return parts.join(", ");
            }
            visible: grpSummary !== ""
            implicitWidth: Math.min(180, rowGroupTxt.implicitWidth + 12)
            implicitHeight: 20
            radius: 6
            color: Theme.primaryTint
            border.color: Theme.primary
            border.width: 1
            Text {
                id: rowGroupTxt
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 6
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                text: parent.grpSummary
                color: Theme.primaryTextSoft
                font.pixelSize: 9
                font.bold: true
                elide: Text.ElideRight
                horizontalAlignment: Text.AlignHCenter
            }
        }

        // Color button
        Button {
            id: colorBtn
            implicitHeight: Math.max(28, Theme.controlHeightSm - 2)
            implicitWidth: colorBtnRow.implicitWidth + 16
            onClicked: {
                if (colorPopup.opened) {
                    colorPopup.close();
                } else {
                    colorPopup.open();
                }
            }
            contentItem: Row {
                id: colorBtnRow
                spacing: 6
                anchors.centerIn: parent
                Rectangle {
                    width: 12
                    height: 12
                    radius: 3
                    anchors.verticalCenter: parent.verticalCenter
                    color: (root.layout && root.layout.badgeColor && root.layout.badgeColor !== "") ? root.layout.badgeColor : Theme.accent
                    border.color: Theme.textPrimary
                    border.width: (root.layout && root.layout.badgeColor && root.layout.badgeColor !== "") ? 1 : 0
                    opacity: (root.layout && root.layout.badgeColor && root.layout.badgeColor !== "") ? 1.0 : 0.45
                }
                Text {
                    text: qsTr("LNG_00660")
                    font.pixelSize: 10
                    font.bold: true
                    color: colorBtn.hovered ? Theme.accent : Theme.textSecondary
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            background: Rectangle {
                color: colorBtn.pressed ? Theme.bgPressed : (colorBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                radius: Theme.radiusMd
                border.color: (root.layout && root.layout.badgeColor && root.layout.badgeColor !== "") ? root.layout.badgeColor : (colorBtn.hovered ? Theme.borderHover : Theme.border)
                border.width: 1
            }

            Popup {
                id: colorPopup
                parent: Overlay.overlay
                anchors.centerIn: parent
                modal: true
                focus: true
                padding: 12
                closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

                background: Rectangle {
                    color: Theme.bgSurfaceAlt
                    border.color: Theme.border
                    border.width: 1
                    radius: 8
                }

                contentItem: ColumnLayout {
                    spacing: 10

                    Text {
                        text: qsTr("LNG_00660")
                        color: Theme.accent
                        font.pixelSize: 12
                        font.bold: true
                    }

                    GridLayout {
                        columns: 6
                        rowSpacing: 8
                        columnSpacing: 8

                        Repeater {
                            model: [
                                "#00f5d4", "#ff7a00", "#2ecc71", "#3498db", "#9b59b6", "#e74c3c",
                                "#f1c40f", "#e91e63", "#1abc9c", "#ff5252", "#7f8c8d", "#ffffff"
                            ]
                            delegate: Rectangle {
                                width: 28
                                height: 28
                                radius: 6
                                color: modelData
                                border.color: (root.layout && root.layout.badgeColor === modelData) ? Theme.textPrimary : (swatchMouse.containsMouse ? Theme.accent : Theme.border)
                                border.width: (root.layout && root.layout.badgeColor === modelData) ? 2 : 1

                                MouseArea {
                                    id: swatchMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: {
                                        if (root.layout) {
                                            root.layout.badgeColor = modelData;
                                            if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.rebuildTopBarEntries) {
                                                rootWindow.rebuildTopBarEntries();
                                            }
                                        }
                                        colorPopup.close();
                                    }
                                }
                            }
                        }
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Button {
                            Layout.fillWidth: true
                            implicitHeight: Math.max(28, Theme.controlHeightSm - 2)
                            text: qsTr("LNG_00661")
                            contentItem: Text {
                                text: parent.text
                                color: Theme.textSecondary
                                font.pixelSize: 11
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                color: parent.hovered ? Theme.bgHover : Theme.bgSurface
                                border.color: parent.hovered ? Theme.borderHover : Theme.border
                                border.width: 1
                                radius: Theme.radiusMd
                            }
                            onClicked: {
                                if (root.layout) {
                                    root.layout.badgeColor = "";
                                    if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.rebuildTopBarEntries) {
                                        rootWindow.rebuildTopBarEntries();
                                    }
                                }
                                colorPopup.close();
                            }
                        }

                        Button {
                            Layout.fillWidth: true
                            implicitHeight: Math.max(28, Theme.controlHeightSm - 2)
                            text: qsTr("LNG_00662")
                            contentItem: Text {
                                text: parent.text
                                color: Theme.accent
                                font.pixelSize: 11
                                font.bold: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                            }
                            background: Rectangle {
                                color: parent.hovered ? Theme.bgHover : Theme.bgSurface
                                border.color: Theme.accent
                                border.width: 1
                                radius: Theme.radiusMd
                            }
                            onClicked: {
                                customColorDialog.color = (root.layout && root.layout.badgeColor && root.layout.badgeColor !== "") ? root.layout.badgeColor : Theme.accent;
                                colorPopup.close();
                                customColorDialog.open();
                            }
                        }
                    }
                }
            }

            QuickDialogs.ColorDialog {
                id: customColorDialog
                title: qsTr("LNG_00660")
                onAccepted: {
                    if (root.layout) {
                        root.layout.badgeColor = String(customColorDialog.color);
                        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.rebuildTopBarEntries) {
                            rootWindow.rebuildTopBarEntries();
                        }
                    }
                }
            }
        }

        // Per-layout GPU / CPU decoding override (cycles: "" default -> "gpu" -> "cpu")
        Button {
            id: hwDecodeBtn
            implicitWidth: 64
            implicitHeight: Math.max(28, Theme.controlHeightSm - 2)
            readonly property string mode: (root.layout && root.layout.videoDecodingMode) ? String(root.layout.videoDecodingMode) : ""
            readonly property string accentHex: mode === "gpu" ? Theme.ok : (mode === "cpu" ? Theme.textMuted : Theme.info)
            readonly property string strokeEnc: mode === "gpu" ? Theme.svg(Theme.iconOk) : (mode === "cpu" ? Theme.svg(Theme.textMuted) : Theme.svg(Theme.iconInfo))
            contentItem: RowLayout {
                anchors.centerIn: parent
                spacing: 4

                Image {
                    Layout.preferredWidth: 14
                    Layout.preferredHeight: 14
                    sourceSize.width: 14
                    sourceSize.height: 14
                    fillMode: Image.PreserveAspectFit
                    source: {
                        var c = hwDecodeBtn.strokeEnc;
                        if (hwDecodeBtn.mode === "gpu") {
                            // Checkmark icon (GPU explicitly enabled)
                            return "data:image/svg+xml;utf8," +
                                   "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2.6' stroke-linecap='round' stroke-linejoin='round'>" +
                                   "<polyline points='20 6 9 17 4 12'/></svg>";
                        }
                        if (hwDecodeBtn.mode === "cpu") {
                            // CPU microchip icon (die + pins on all sides)
                            return "data:image/svg+xml;utf8," +
                                   "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>" +
                                   "<rect x='6' y='6' width='12' height='12' rx='2'/>" +
                                   "<rect x='9.5' y='9.5' width='5' height='5' rx='0.5'/>" +
                                   "<path d='M9 2v4M15 2v4M9 18v4M15 18v4M2 9h4M2 15h4M18 9h4M18 15h4'/></svg>";
                        }
                        // Default/global inherit icon (circle arrows / auto)
                        return "data:image/svg+xml;utf8," +
                               "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>" +
                               "<path d='M21 12a9 9 0 1 1-2.64-6.36'/>" +
                               "<polyline points='21 3 21 9 15 9'/>" +
                               "<circle cx='12' cy='12' r='2.2'/></svg>";
                    }
                }

                Text {
                    text: hwDecodeBtn.mode === "cpu" ? "CPU" : "GPU"
                    color: hwDecodeBtn.accentHex
                    font.pixelSize: 10
                    font.bold: true
                }
            }
            background: Rectangle {
                color: hwDecodeBtn.mode === "gpu"
                    ? (hwDecodeBtn.hovered ? Theme.rgba(Theme.ok, 0.22) : Theme.okTint)
                    : (hwDecodeBtn.mode === "cpu"
                        ? (hwDecodeBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                        : (hwDecodeBtn.hovered ? Theme.bgSelected : Theme.infoTint))
                radius: Theme.radiusMd
                border.color: hwDecodeBtn.mode === "gpu"
                    ? Theme.ok
                    : (hwDecodeBtn.mode === "cpu"
                        ? (hwDecodeBtn.hovered ? Theme.borderHover : Theme.border)
                        : (hwDecodeBtn.hovered ? Theme.infoHover : Theme.info))
                border.width: hwDecodeBtn.mode === "" ? 1 : 1.2
            }
            onClicked: {
                if (!root.layout) return;
                var next = mode === "" ? "gpu" : (mode === "gpu" ? "cpu" : "");
                root.layout.videoDecodingMode = next;
                if (next === "gpu" && typeof VideoDecoding !== "undefined" && !VideoDecoding.checked && !VideoDecoding.checking) {
                    VideoDecoding.check();
                }
            }
            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: hwDecodeBtn.hovered
            ToolTip.text: qsTr("LNG_00859") + " (" + (mode === "gpu" ? qsTr("LNG_00857") : (mode === "cpu" ? qsTr("LNG_00858") : qsTr("LNG_00856"))) + ")"
        }

        // Visible Checkbox
        CheckBox {
            text: qsTr("LNG_00278")
            checked: root.layout ? root.layout.visible : true
            onCheckedChanged: {
                if (root.layout) {
                    root.layout.visible = checked;
                    if (checked) {
                        var hasGroup = false;
                        if (root.layout.groups) {
                            for (var gi = 0; gi < root.layout.groups.length; ++gi) {
                                if (String(root.layout.groups[gi] || "").trim() !== "") {
                                    hasGroup = true;
                                    break;
                                }
                            }
                        }
                        if (!hasGroup && root.layout.showUngrouped === false) {
                            root.layout.showUngrouped = true;
                            if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.rebuildTopBarEntries) {
                                Qt.callLater(rootWindow.rebuildTopBarEntries);
                            }
                        }
                    } else if (root.isCurrent && typeof rootWindow !== "undefined" && rootWindow && rootWindow.ensureActiveLayoutIsVisible) {
                        rootWindow.ensureActiveLayoutIsVisible();
                    }
                }
            }
            palette.highlight: Theme.accent
        }

        // Activate button
        Button {
            id: activateBtn
            implicitWidth: Math.max(28, Theme.controlHeightSm - 2)
            implicitHeight: Math.max(28, Theme.controlHeightSm - 2)
            enabled: root.layout ? !!root.layout.visible : true
            opacity: enabled ? 1.0 : 0.35
            highlighted: root.isCurrent
            onClicked: {
                if (root.layout && root.layout.visible) {
                    root.activateRequested();
                }
            }
            contentItem: Image {
                anchors.centerIn: parent
                width: 14
                height: 14
                source: {
                    var colorStr = !activateBtn.enabled ? Theme.svg(Theme.textDisabled) : (activateBtn.pressed ? Theme.svg(Theme.textOnPrimary) : (activateBtn.highlighted ? Theme.svg(Theme.textOnPrimary) : (activateBtn.hovered ? Theme.svg(Theme.iconHover) : Theme.svg(Theme.iconMuted))));
                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polygon points='6 3 20 12 6 21 6 3'></polygon></svg>";
                }
            }
            background: Rectangle {
                color: !activateBtn.enabled ? Theme.bgPanel : (activateBtn.pressed ? Theme.bgPressed : (activateBtn.highlighted ? Theme.primary : (activateBtn.hovered ? Theme.bgHover : Theme.bgSurface)))
                radius: Theme.radiusMd
                border.color: !activateBtn.enabled ? Theme.bgSurface : (activateBtn.highlighted ? Theme.primaryHighlight : (activateBtn.hovered ? Theme.borderHover : Theme.border))
                border.width: 1
            }
            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: activateBtn.hovered && activateBtn.enabled
            ToolTip.text: root.activateTooltip
        }

        // Delete button
        Button {
            id: delBtn
            implicitWidth: Math.max(28, Theme.controlHeightSm - 2)
            implicitHeight: Math.max(28, Theme.controlHeightSm - 2)
            visible: root.showDelete
            contentItem: Image {
                anchors.centerIn: parent
                width: 14
                height: 14
                source: {
                    var colorStr = delBtn.hovered ? Theme.svg(Theme.iconDanger) : Theme.svg(Theme.iconMuted);
                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + colorStr + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='3 6 5 6 21 6'></polyline><path d='M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2'></path><line x1='10' y1='11' x2='10' y2='17'></line><line x1='14' y1='11' x2='14' y2='17'></line></svg>";
                }
            }
            background: Rectangle {
                color: delBtn.pressed ? Theme.rgba(Theme.danger, 0.30) : (delBtn.hovered ? Theme.dangerTint : "transparent")
                radius: Theme.radiusMd
                border.color: delBtn.hovered ? Theme.dangerHover : Theme.border
                border.width: 1
            }
            onClicked: root.deleteRequested()
            ToolTip.delay: Compact.toolTipDelay
            ToolTip.timeout: Compact.toolTipTimeout
            ToolTip.visible: delBtn.hovered
            ToolTip.text: root.deleteTooltip
        }
    }
}
