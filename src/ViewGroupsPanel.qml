import QtQuick 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import CCTV_Viewer.Themes 1.0

ColumnLayout {
    id: rootPanel

    spacing: 14
    Layout.fillWidth: true

    readonly property string ungroupedKey: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.ungroupedOrderKey)
                                           ? rootWindow.ungroupedOrderKey : "__UNGROUPED__"
    property int revision: 0
    property var pendingEmptyGroups: []
    property string selectedViewKey: "__ALL__"   // "__ALL__" | "__HIDDEN__" | "group:<name>"
    property string renameDraftText: ""

    function bumpRevision() {
        revision++;
        prunePopulatedPendingGroups();
        if (selectedViewKey.indexOf("group:") === 0) {
            var gName = selectedViewKey.substring(6);
            if (allGroupNames.indexOf(gName) === -1) {
                selectedViewKey = "__ALL__";
            }
        } else if (selectedViewKey === "__HIDDEN__" && hiddenLayoutIndices.length === 0) {
            selectedViewKey = "__ALL__";
        }
    }

    function selectKey(key) {
        selectedViewKey = key;
        if (key.indexOf("group:") === 0) {
            renameDraftText = key.substring(6);
        } else {
            renameDraftText = "";
        }
    }

    function groupNetworkIconSvg(colorHex) {
        var c = colorHex || Theme.svg(Theme.primaryTextSoft);
        return "data:image/svg+xml;utf8," +
               "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none'>" +
               "<rect x='5.5' y='2' width='13' height='6.5' rx='1.5' stroke='" + c + "' stroke-width='2'/>" +
               "<circle cx='8.5' cy='5.25' r='1.1' fill='" + Theme.svg(Theme.iconPrimary) + "'/>" +
               "<line x1='11.5' y1='5.25' x2='15.5' y2='5.25' stroke='" + c + "' stroke-width='1.6' stroke-linecap='round'/>" +
               "<line x1='12' y1='8.5' x2='12' y2='12' stroke='" + c + "' stroke-width='1.8'/>" +
               "<line x1='6' y1='12' x2='18' y2='12' stroke='" + c + "' stroke-width='1.8' stroke-linecap='round'/>" +
               "<line x1='6' y1='12' x2='6' y2='15' stroke='" + c + "' stroke-width='1.8'/>" +
               "<line x1='18' y1='12' x2='18' y2='15' stroke='" + c + "' stroke-width='1.8'/>" +
               "<rect x='1.5' y='15' width='9' height='6.5' rx='1.5' stroke='" + c + "' stroke-width='2'/>" +
               "<circle cx='4.5' cy='18.25' r='1.1' fill='" + Theme.svg(Theme.iconPrimary) + "'/>" +
               "<rect x='13.5' y='15' width='9' height='6.5' rx='1.5' stroke='" + c + "' stroke-width='2'/>" +
               "<circle cx='16.5' cy='18.25' r='1.1' fill='" + Theme.svg(Theme.iconPrimary) + "'/>" +
               "</svg>";
    }

    function layoutCategoryKind(layout) {
        if (!layout) return "regular";
        if (layout.isNvr) return "nvr";
        if (layout.isNvrPreset) return "preset";
        return "regular";
    }

    function kindBadgeText(kind) {
        if (kind === "nvr") return qsTr("LNG_00619");
        if (kind === "preset") return qsTr("LNG_00613");
        return qsTr("LNG_00612");
    }

    function layoutLabelFor(idx, layout) {
        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.formatLayoutViewLabel) {
            return rootWindow.formatLayoutViewLabel(idx, layout);
        }
        return (layout && layout.name && String(layout.name).trim() !== "") ? String(layout.name).trim() : ("#" + (idx + 1));
    }

    function layoutUidFor(idx, layout) {
        var uid = (layout && layout.uid) ? String(layout.uid).trim() : "";
        return uid !== "" ? uid : ("idx_" + idx);
    }

    function cleanGroupsList(rawList) {
        var out = [];
        var seen = Object.create(null);
        if (!rawList) return out;
        for (var i = 0; i < rawList.length; ++i) {
            var g = String(rawList[i] || "").trim();
            if (g !== "" && !seen[g]) {
                seen[g] = true;
                out.push(g);
            }
        }
        return out;
    }

    function currentGroupMeta() {
        var _r = rootPanel.revision;
        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.getViewGroupMeta) {
            return rootWindow.getViewGroupMeta();
        }
        return ({});
    }

    function isGroupCollapsedByDefault(groupName) {
        var meta = currentGroupMeta();
        return !!(meta[groupName] && meta[groupName].collapsedByDefault);
    }

    function setGroupCollapsedByDefault(groupName, collapsed) {
        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.setGroupCollapsedByDefault) {
            rootWindow.setGroupCollapsedByDefault(groupName, collapsed);
        }
        bumpRevision();
    }

    function groupMembersFor(groupName) {
        var _r = rootPanel.revision;
        var out = [];
        if (typeof layoutsCollectionModel === "undefined" || !layoutsCollectionModel) return out;
        for (var i = 0; i < layoutsCollectionModel.count; ++i) {
            var layout = layoutsCollectionModel.get(i);
            if (!layout) continue;
            var grpList = cleanGroupsList(layout.groups);
            if (grpList.indexOf(groupName) !== -1) {
                out.push({
                    layoutIndex: i,
                    layout: layout,
                    label: layoutLabelFor(i, layout),
                    kind: layoutCategoryKind(layout),
                    isVisibleInBar: !!layout.visible,
                    badgeColor: layout.badgeColor ? String(layout.badgeColor) : ""
                });
            }
        }
        return out;
    }

    readonly property var computedModel: {
        var _r = rootPanel.revision;
        var groupCounts = Object.create(null);
        var discoveredGroups = [];
        var ungroupedMap = Object.create(null);
        var ungroupedList = [];
        var visLayoutIndices = [];
        var hidLayoutIndices = [];

        if (typeof layoutsCollectionModel !== "undefined" && layoutsCollectionModel) {
            for (var i = 0; i < layoutsCollectionModel.count; ++i) {
                var layout = layoutsCollectionModel.get(i);
                if (!layout) continue;

                if (layout.visible) {
                    visLayoutIndices.push(i);
                } else {
                    hidLayoutIndices.push(i);
                }

                var grpList = cleanGroupsList(layout.groups);
                if (layout.visible && (layout.showUngrouped !== false || grpList.length === 0)) {
                    var uid = layoutUidFor(i, layout);
                    var tok = "layout:" + uid;
                    var uObj = {
                        itemType: "layout",
                        token: tok,
                        uid: uid,
                        layoutIndex: i,
                        label: layoutLabelFor(i, layout),
                        kind: layoutCategoryKind(layout),
                        badgeColor: layout.badgeColor ? String(layout.badgeColor) : ""
                    };
                    ungroupedMap[tok] = uObj;
                    ungroupedList.push(uObj);
                }

                for (var j = 0; j < grpList.length; ++j) {
                    var g = grpList[j];
                    if (groupCounts[g] === undefined) {
                        groupCounts[g] = 0;
                        discoveredGroups.push(g);
                    }
                    groupCounts[g] = groupCounts[g] + 1;
                }
            }
        }

        var meta = currentGroupMeta();
        var savedOrder = (typeof rootWindow !== "undefined" && rootWindow && rootWindow.getViewGroupOrder)
                ? rootWindow.getViewGroupOrder() : [];

        for (var sg = 0; sg < savedOrder.length; ++sg) {
            var sTok = savedOrder[sg];
            if (sTok.indexOf("group:") === 0) {
                var sgName = sTok.substring(6).trim();
                if (sgName !== "" && groupCounts[sgName] === undefined) {
                    groupCounts[sgName] = 0;
                    discoveredGroups.push(sgName);
                }
            }
        }

        for (var e = 0; e < pendingEmptyGroups.length; ++e) {
            var eg = String(pendingEmptyGroups[e] || "").trim();
            if (eg !== "" && groupCounts[eg] === undefined) {
                groupCounts[eg] = 0;
                discoveredGroups.push(eg);
            }
        }

        var hasExplicitLayoutTokens = false;
        for (var c = 0; c < savedOrder.length; ++c) {
            if (savedOrder[c].indexOf("layout:") === 0) {
                hasExplicitLayoutTokens = true;
                break;
            }
        }

        var topLevel = [];
        var groupsOnly = [];
        var addedTokens = Object.create(null);

        function pushLayoutItem(uObj) {
            if (!uObj || addedTokens[uObj.token]) return;
            addedTokens[uObj.token] = true;
            topLevel.push(uObj);
        }

        function pushGroupItem(grpName) {
            var gTok = "group:" + grpName;
            if (addedTokens[gTok] || groupCounts[grpName] === undefined) return;
            addedTokens[gTok] = true;
            var collapsedDef = !!(meta[grpName] && meta[grpName].collapsedByDefault);
            var gObj = {
                itemType: "group",
                token: gTok,
                key: grpName,
                name: grpName,
                label: grpName,
                memberCount: groupCounts[grpName],
                collapsedByDefault: collapsedDef
            };
            topLevel.push(gObj);
            groupsOnly.push(gObj);
        }

        if (!hasExplicitLayoutTokens && savedOrder.indexOf(ungroupedKey) === -1) {
            for (var u0 = 0; u0 < ungroupedList.length; ++u0) {
                pushLayoutItem(ungroupedList[u0]);
            }
        }

        for (var p = 0; p < savedOrder.length; ++p) {
            var pk = savedOrder[p];
            if (pk === ungroupedKey) {
                for (var u1 = 0; u1 < ungroupedList.length; ++u1) {
                    if (savedOrder.indexOf(ungroupedList[u1].token) === -1) {
                        pushLayoutItem(ungroupedList[u1]);
                    }
                }
            } else if (pk.indexOf("layout:") === 0) {
                if (ungroupedMap[pk]) {
                    pushLayoutItem(ungroupedMap[pk]);
                }
            } else if (pk.indexOf("group:") === 0) {
                pushGroupItem(pk.substring(6));
            } else if (pk.indexOf("sep:") === 0) {
                if (!addedTokens[pk]) {
                    addedTokens[pk] = true;
                    topLevel.push({
                        itemType: "separator",
                        token: pk,
                        label: qsTr("LNG_00630")
                    });
                }
            }
        }

        for (var u2 = 0; u2 < ungroupedList.length; ++u2) {
            pushLayoutItem(ungroupedList[u2]);
        }
        for (var d = 0; d < discoveredGroups.length; ++d) {
            pushGroupItem(discoveredGroups[d]);
        }

        return {
            topLevel: topLevel,
            groupsOnly: groupsOnly,
            visibleLayoutIndices: visLayoutIndices,
            hiddenLayoutIndices: hidLayoutIndices
        };
    }

    readonly property var topLevelEntries: computedModel.topLevel
    readonly property var groupEntries: computedModel.groupsOnly
    readonly property var visibleLayoutIndices: computedModel.visibleLayoutIndices
    readonly property var hiddenLayoutIndices: computedModel.hiddenLayoutIndices
    readonly property bool isGroupSelected: selectedViewKey.indexOf("group:") === 0
    readonly property string activeGroupName: isGroupSelected ? selectedViewKey.substring(6) : ""

    readonly property var allGroupNames: {
        var names = [];
        for (var i = 0; i < groupEntries.length; ++i) {
            names.push(groupEntries[i].key);
        }
        return names;
    }

    function prunePopulatedPendingGroups() {
        var used = Object.create(null);
        if (typeof layoutsCollectionModel !== "undefined" && layoutsCollectionModel) {
            for (var i = 0; i < layoutsCollectionModel.count; ++i) {
                var l = layoutsCollectionModel.get(i);
                var list = cleanGroupsList(l ? l.groups : null);
                for (var j = 0; j < list.length; ++j) {
                    used[list[j]] = true;
                }
            }
        }
        var kept = [];
        for (var p = 0; p < pendingEmptyGroups.length; ++p) {
            var pg = pendingEmptyGroups[p];
            if (!used[pg]) kept.push(pg);
        }
        if (kept.length !== pendingEmptyGroups.length) {
            pendingEmptyGroups = kept;
        }
    }

    function mergeHiddenLayoutTokens(visibleTokens) {
        var out = visibleTokens ? visibleTokens.slice() : [];
        if (typeof rootWindow === "undefined" || !rootWindow || !rootWindow.getViewGroupOrder) {
            return out;
        }
        var hiddenEligible = Object.create(null);
        if (typeof layoutsCollectionModel !== "undefined" && layoutsCollectionModel) {
            for (var i = 0; i < layoutsCollectionModel.count; ++i) {
                var layout = layoutsCollectionModel.get(i);
                if (layout && !layout.visible && layout.showUngrouped !== false) {
                    hiddenEligible["layout:" + layoutUidFor(i, layout)] = true;
                }
            }
        }
        var inOut = Object.create(null);
        for (var j = 0; j < out.length; ++j) {
            inOut[out[j]] = true;
        }
        var prevOrder = rootWindow.getViewGroupOrder();
        for (var p = 0; p < prevOrder.length; ++p) {
            var tok = prevOrder[p];
            if (!hiddenEligible[tok] || inOut[tok]) continue;
            var insertAt = 0;
            for (var left = p - 1; left >= 0; --left) {
                var pos = out.indexOf(prevOrder[left]);
                if (pos !== -1) {
                    insertAt = pos + 1;
                    break;
                }
            }
            out.splice(insertAt, 0, tok);
            inOut[tok] = true;
        }
        return out;
    }

    function persistTokenOrder(tokens) {
        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.setViewGroupOrder) {
            rootWindow.setViewGroupOrder(mergeHiddenLayoutTokens(tokens));
        }
    }

    function currentTokens() {
        var tokens = [];
        for (var i = 0; i < topLevelEntries.length; ++i) {
            tokens.push(topLevelEntries[i].token);
        }
        return tokens;
    }

    function moveTopLevelToken(fromIdx, toIdx) {
        var tokens = currentTokens();
        if (fromIdx < 0 || toIdx < 0 || fromIdx === toIdx || fromIdx >= tokens.length || toIdx >= tokens.length) {
            return;
        }
        var moved = tokens.splice(fromIdx, 1)[0];
        tokens.splice(toIdx, 0, moved);
        persistTokenOrder(tokens);
        bumpRevision();
    }

    function createGroup(rawName) {
        var name = String(rawName || "").trim();
        if (name === "" || name === ungroupedKey) return;
        for (var i = 0; i < allGroupNames.length; ++i) {
            if (allGroupNames[i] === name) {
                newGroupField.text = "";
                selectKey("group:" + name);
                return;
            }
        }
        var nextEmpty = pendingEmptyGroups.slice();
        nextEmpty.push(name);
        pendingEmptyGroups = nextEmpty;

        var tokens = currentTokens();
        tokens.push("group:" + name);
        persistTokenOrder(tokens);
        newGroupField.text = "";
        bumpRevision();
        selectKey("group:" + name);
    }

    function addSeparator() {
        var tokens = currentTokens();
        var used = Object.create(null);
        for (var i = 0; i < tokens.length; ++i) {
            used[tokens[i]] = true;
        }
        var n = 1;
        while (used["sep:" + n]) {
            n++;
        }
        tokens.push("sep:" + n);
        persistTokenOrder(tokens);
        bumpRevision();
    }

    function removeSeparator(sepToken) {
        var tokens = currentTokens();
        var filtered = [];
        for (var i = 0; i < tokens.length; ++i) {
            if (tokens[i] !== sepToken) {
                filtered.push(tokens[i]);
            }
        }
        persistTokenOrder(filtered);
        bumpRevision();
    }

    function toggleLayoutInGroup(layoutIndex, groupName) {
        if (typeof layoutsCollectionModel === "undefined" || !layoutsCollectionModel) return;
        if (layoutIndex < 0 || layoutIndex >= layoutsCollectionModel.count) return;
        var layout = layoutsCollectionModel.get(layoutIndex);
        if (!layout) return;
        var g = String(groupName || "").trim();
        if (g === "") return;

        var current = cleanGroupsList(layout.groups);
        var idx = current.indexOf(g);
        if (idx === -1) {
            var wasUngroupedOnly = (current.length === 0 && layout.showUngrouped !== false);
            current.push(g);
            layout.groups = current;
            if (wasUngroupedOnly) {
                layout.showUngrouped = false;
            }
        } else {
            if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.getViewGroupOrder) {
                var existingOrder = rootWindow.getViewGroupOrder();
                var groupTok = "group:" + g;
                if (existingOrder.indexOf(groupTok) === -1) {
                    var tokensBefore = currentTokens();
                    if (tokensBefore.indexOf(groupTok) === -1) {
                        tokensBefore.push(groupTok);
                    }
                    persistTokenOrder(tokensBefore);
                }
            }
            current.splice(idx, 1);
            layout.groups = current;
            if (current.length === 0 && !layout.showUngrouped) {
                layout.showUngrouped = true;
            }
        }
        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.rebuildTopBarEntries) {
            Qt.callLater(rootWindow.rebuildTopBarEntries);
        }
        bumpRevision();
    }

    function setLayoutVisibilityState(layoutIndex, mode) {
        // mode: "hidden" | "group" | "bar"
        if (typeof layoutsCollectionModel === "undefined" || !layoutsCollectionModel) return;
        if (layoutIndex < 0 || layoutIndex >= layoutsCollectionModel.count) return;
        var layout = layoutsCollectionModel.get(layoutIndex);
        if (!layout) return;
        var groups = cleanGroupsList(layout.groups);
        if (mode === "hidden") {
            layout.visible = false;
            if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.ensureActiveLayoutIsVisible) {
                rootWindow.ensureActiveLayoutIsVisible();
            }
        } else if (mode === "group") {
            if (groups.length === 0) return;
            layout.visible = true;
            layout.showUngrouped = false;
        } else {
            layout.visible = true;
            layout.showUngrouped = true;
        }
        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.rebuildTopBarEntries) {
            Qt.callLater(rootWindow.rebuildTopBarEntries);
        }
        bumpRevision();
    }

    function renameGroup(oldName, rawNewName) {
        var oldN = String(oldName || "").trim();
        var newN = String(rawNewName || "").trim();
        if (oldN === "" || newN === "" || oldN === newN || newN === ungroupedKey) return;

        if (typeof layoutsCollectionModel !== "undefined" && layoutsCollectionModel) {
            for (var i = 0; i < layoutsCollectionModel.count; ++i) {
                var layout = layoutsCollectionModel.get(i);
                if (!layout) continue;
                var list = cleanGroupsList(layout.groups);
                var idx = list.indexOf(oldN);
                if (idx !== -1) {
                    if (list.indexOf(newN) === -1) {
                        list[idx] = newN;
                    } else {
                        list.splice(idx, 1);
                    }
                    layout.groups = list;
                }
            }
        }

        var nextPending = pendingEmptyGroups.slice();
        var pIdx = nextPending.indexOf(oldN);
        if (pIdx !== -1) {
            if (nextPending.indexOf(newN) === -1) {
                nextPending[pIdx] = newN;
            } else {
                nextPending.splice(pIdx, 1);
            }
            pendingEmptyGroups = nextPending;
        }

        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.getViewGroupMeta && rootWindow.setViewGroupMeta) {
            var nextMeta = Object.assign({}, rootWindow.getViewGroupMeta());
            if (nextMeta.hasOwnProperty(oldN)) {
                if (!nextMeta.hasOwnProperty(newN)) {
                    nextMeta[newN] = nextMeta[oldN];
                }
                delete nextMeta[oldN];
                rootWindow.setViewGroupMeta(nextMeta);
            }
        }

        var tokens = currentTokens();
        var oldTok = "group:" + oldN;
        var newTok = "group:" + newN;
        var outTokens = [];
        var seen = Object.create(null);
        for (var j = 0; j < tokens.length; ++j) {
            var mapped = (tokens[j] === oldTok) ? newTok : tokens[j];
            if (!seen[mapped]) {
                seen[mapped] = true;
                outTokens.push(mapped);
            }
        }
        persistTokenOrder(outTokens);
        if (selectedViewKey === "group:" + oldN) {
            selectedViewKey = "group:" + newN;
            renameDraftText = newN;
        }
        bumpRevision();
    }

    function ungroupAll(groupName) {
        var target = String(groupName || "").trim();
        if (typeof layoutsCollectionModel !== "undefined" && layoutsCollectionModel) {
            for (var i = 0; i < layoutsCollectionModel.count; ++i) {
                var layout = layoutsCollectionModel.get(i);
                if (!layout) continue;
                var list = cleanGroupsList(layout.groups);
                var idx = list.indexOf(target);
                if (idx !== -1) {
                    list.splice(idx, 1);
                    layout.groups = list;
                    if (list.length === 0 && !layout.showUngrouped) {
                        layout.showUngrouped = true;
                    }
                }
            }
        }

        var nextPending = [];
        for (var j = 0; j < pendingEmptyGroups.length; ++j) {
            if (pendingEmptyGroups[j] !== target) {
                nextPending.push(pendingEmptyGroups[j]);
            }
        }
        pendingEmptyGroups = nextPending;

        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.getViewGroupMeta && rootWindow.setViewGroupMeta) {
            var nextMeta = Object.assign({}, rootWindow.getViewGroupMeta());
            if (nextMeta.hasOwnProperty(target)) {
                delete nextMeta[target];
                rootWindow.setViewGroupMeta(nextMeta);
            }
        }

        var tokens = currentTokens();
        var delTok = "group:" + target;
        var outTokens = [];
        for (var k = 0; k < tokens.length; ++k) {
            if (tokens[k] !== delTok) {
                outTokens.push(tokens[k]);
            }
        }
        persistTokenOrder(outTokens);
        if (selectedViewKey === "group:" + target) {
            selectKey("__ALL__");
        }
        bumpRevision();
    }

    function moveGlobalLayout(fromIdx, toIdx) {
        if (fromIdx === toIdx) return;
        if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.moveLayout) {
            rootWindow.moveLayout(fromIdx, toIdx);
        } else if (typeof layoutsCollectionModel !== "undefined" && layoutsCollectionModel) {
            layoutsCollectionModel.move(fromIdx, toIdx);
        }
        bumpRevision();
    }

    Component.onCompleted: bumpRevision()

    Connections {
        target: (typeof layoutsCollectionModel !== "undefined" && layoutsCollectionModel) ? layoutsCollectionModel : null
        function onChanged() { rootPanel.bumpRevision(); }
        function onCountChanged() { rootPanel.bumpRevision(); }
        function onLayoutMoved(from, to) { rootPanel.bumpRevision(); }
    }

    Connections {
        target: (typeof rootWindow !== "undefined" && rootWindow) ? rootWindow : null
        function onViewGroupOrderJsonChanged() { rootPanel.bumpRevision(); }
        function onViewGroupMetaJsonChanged() { rootPanel.bumpRevision(); }
    }

    // 1) Interactive Live Top-Bar Preview & Order Strip
    Frame {
        Layout.fillWidth: true
        padding: 12
        background: Rectangle {
            color: Theme.bgPanel
            border.color: Theme.border
            border.width: 1
            radius: 8
        }

        ColumnLayout {
            width: parent.width
            spacing: 10

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: qsTr("LNG_00982")
                    color: Theme.settingsSectionTitleColor
                    font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                    font.pixelSize: Theme.settingsSectionTitleSize
                    Layout.fillWidth: true
                }

                SettingsButton {
                    id: addSeparatorBtn
                    variant: "secondary"
                    size: "sm"
                    text: "+ " + qsTr("LNG_00629")
                    onClicked: rootPanel.addSeparator()
                }
            }

            Rectangle {
                id: previewBarContainer
                Layout.fillWidth: true
                implicitHeight: Math.max(previewFlow.implicitHeight, topDragState.active ? topDragState.simulatedHeight : 0) + 16
                radius: Theme.settingsCardRadius
                color: Theme.bgSidebar
                border.color: Theme.borderSubtle
                border.width: 1

                QtObject {
                    id: topDragState
                    property int sourceIdx: -1
                    property int targetIdx: -1
                    property real sourceOrigX: 0
                    property real sourceOrigY: 0
                    property real draggedW: 40
                    property real draggedH: 28
                    property real grabOffsetX: 0
                    property real grabOffsetY: 0
                    property real draggedCurrentX: 0
                    property real draggedCurrentY: 0
                    property real targetSlotX: 0
                    property real targetSlotY: 0
                    property real simulatedHeight: 28
                    property var origRects: []
                    property var slotRects: []
                    property var simOffsets: ({})
                    readonly property bool active: sourceIdx !== -1

                    function buildOrder(count, fromI, toI) {
                        var ord = [];
                        for (var i = 0; i < count; ++i) ord.push(i);
                        if (fromI >= 0 && fromI < count && toI >= 0 && toI < count && fromI !== toI) {
                            var moved = ord.splice(fromI, 1)[0];
                            ord.splice(toI, 0, moved);
                        }
                        return ord;
                    }

                    function simulateOrder(orderIndices, rects, flowW, sp) {
                        var pos = {};
                        var curX = 0;
                        var curY = 0;
                        var rowH = 0;
                        for (var k = 0; k < orderIndices.length; ++k) {
                            var idx = orderIndices[k];
                            var r = rects[idx];
                            if (!r) continue;
                            if (curX > 0 && curX + r.w > flowW + 0.5) {
                                curX = 0;
                                curY += rowH + sp;
                                rowH = 0;
                            }
                            pos[idx] = { x: curX, y: curY };
                            curX += r.w + sp;
                            if (r.h > rowH) rowH = r.h;
                        }
                        return { pos: pos, totalHeight: curY + rowH };
                    }

                    function begin(idx, origX, origY, w, h, pressFlowX, pressFlowY) {
                        var count = previewRepeater.count;
                        var rects = [];
                        for (var i = 0; i < count; ++i) {
                            var ch = previewRepeater.itemAt(i);
                            rects.push(ch ? { x: ch.x, y: ch.y, w: ch.width, h: ch.height } : { x: 0, y: 0, w: 40, h: 28 });
                        }
                        var flowW = previewFlow.width;
                        var sp = previewFlow.spacing;
                        var slots = [];
                        for (var t = 0; t < count; ++t) {
                            var sim = simulateOrder(buildOrder(count, idx, t), rects, flowW, sp);
                            var p = sim.pos[idx] || { x: origX, y: origY };
                            slots.push({ x: p.x, y: p.y, w: w, h: h, cx: p.x + w * 0.5, cy: p.y + h * 0.5 });
                        }
                        origRects = rects;
                        slotRects = slots;
                        sourceOrigX = origX;
                        sourceOrigY = origY;
                        draggedW = w;
                        draggedH = h;
                        grabOffsetX = pressFlowX - origX;
                        grabOffsetY = pressFlowY - origY;
                        draggedCurrentX = origX;
                        draggedCurrentY = origY;
                        targetIdx = idx;
                        targetSlotX = origX;
                        targetSlotY = origY;
                        simulatedHeight = previewFlow.height;
                        simOffsets = ({});
                        // Set sourceIdx LAST so Behavior on x/y never animates on drag start
                        sourceIdx = idx;
                    }

                    function updatePointer(pfX, pfY) {
                        if (sourceIdx === -1) return;
                        var maxX = Math.max(0, previewFlow.width - draggedW);
                        var maxY = Math.max(0, Math.max(previewFlow.height, simulatedHeight) - draggedH);
                        var desiredX = Math.max(-4, Math.min(maxX + 4, pfX - grabOffsetX));
                        var desiredY = Math.max(-4, Math.min(maxY + 4, pfY - grabOffsetY));
                        draggedCurrentX = desiredX;
                        draggedCurrentY = desiredY;

                        var cx = desiredX + draggedW * 0.5;
                        var cy = desiredY + draggedH * 0.5;
                        var bestIdx = targetIdx;
                        var bestScore = 1e9;
                        for (var t = 0; t < slotRects.length; ++t) {
                            var sr = slotRects[t];
                            var dy = Math.abs(cy - sr.cy);
                            var dx = Math.abs(cx - sr.cx);
                            var score = (dy <= sr.h * 0.65 ? 0 : dy * 6.0) + dx;
                            if (score < bestScore) {
                                bestScore = score;
                                bestIdx = t;
                            }
                        }

                        if (bestIdx !== targetIdx) {
                            targetIdx = bestIdx;
                            var sim = simulateOrder(buildOrder(origRects.length, sourceIdx, bestIdx), origRects, previewFlow.width, previewFlow.spacing);
                            var slotPos = sim.pos[sourceIdx] || { x: sourceOrigX, y: sourceOrigY };
                            targetSlotX = slotPos.x;
                            targetSlotY = slotPos.y;
                            simulatedHeight = sim.totalHeight;
                            var nextOffsets = {};
                            for (var i = 0; i < origRects.length; ++i) {
                                if (i === sourceIdx) continue;
                                var np = sim.pos[i];
                                if (np) {
                                    nextOffsets[i] = { dx: np.x - origRects[i].x, dy: np.y - origRects[i].y };
                                }
                            }
                            simOffsets = nextOffsets;
                        }
                    }

                    function reset() {
                        // Set sourceIdx FIRST so Behavior on x/y disables before coordinates reset
                        sourceIdx = -1;
                        targetIdx = -1;
                        sourceOrigX = 0;
                        sourceOrigY = 0;
                        draggedW = 40;
                        draggedH = 28;
                        grabOffsetX = 0;
                        grabOffsetY = 0;
                        draggedCurrentX = 0;
                        draggedCurrentY = 0;
                        targetSlotX = 0;
                        targetSlotY = 0;
                        simulatedHeight = 28;
                        origRects = [];
                        slotRects = [];
                        simOffsets = ({});
                    }
                }

                Text {
                    visible: rootPanel.topLevelEntries.length === 0
                    anchors.centerIn: parent
                    text: qsTr("LNG_00608")
                    color: Theme.textSubtle
                    font.pixelSize: 11
                    font.italic: true
                }

                Rectangle {
                    id: topDropPlaceholder
                    visible: topDragState.active
                    enabled: false
                    z: 1
                    x: previewFlow.x + topDragState.targetSlotX
                    y: previewFlow.y + topDragState.targetSlotY
                    width: topDragState.draggedW
                    height: topDragState.draggedH
                    radius: 6
                    color: Theme.bgHoverSubtle
                    border.color: Theme.accent
                    border.width: 1
                    opacity: 0.7

                    Behavior on x {
                        enabled: topDragState.active
                        NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                    }
                    Behavior on y {
                        enabled: topDragState.active
                        NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                    }
                }

                Flow {
                    id: previewFlow
                    z: 2
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 8
                    spacing: 6

                    Repeater {
                        id: previewRepeater
                        model: rootPanel.topLevelEntries
                        delegate: Rectangle {
                            id: previewChip
                            readonly property int itemIdx: index
                            readonly property string itemType: modelData.itemType
                            readonly property string token: modelData.token
                            readonly property bool isGroup: itemType === "group"
                            readonly property bool isSep: itemType === "separator"
                            readonly property bool isSelected: isGroup && rootPanel.selectedViewKey === ("group:" + modelData.key)
                            readonly property bool isDragged: topDragState.sourceIdx === itemIdx
                            readonly property string badgeHex: modelData.badgeColor ? String(modelData.badgeColor) : Theme.accent
                            readonly property real dragOffsetX: {
                                var s = topDragState.sourceIdx;
                                if (s === -1) return 0;
                                if (itemIdx === s) return topDragState.draggedCurrentX - topDragState.sourceOrigX;
                                var off = topDragState.simOffsets[itemIdx];
                                return off ? off.dx : 0;
                            }
                            readonly property real dragOffsetY: {
                                var s = topDragState.sourceIdx;
                                if (s === -1) return 0;
                                if (itemIdx === s) return topDragState.draggedCurrentY - topDragState.sourceOrigY;
                                var off = topDragState.simOffsets[itemIdx];
                                return off ? off.dy : 0;
                            }
                            readonly property bool animateDragOffset: topDragState.active && !isDragged

                            height: 28
                            implicitWidth: isSep ? (sepRow.implicitWidth + 10) : (chipRow.implicitWidth + 16)
                            radius: isSep ? 4 : 6
                            z: isDragged ? 100 : 1
                            opacity: isDragged ? 0.96 : 1.0
                            color: isSep ? Theme.bgSurfaceAlt : (isGroup ? (isSelected ? Theme.primaryTint : Theme.badgeGroupPillBg) : Theme.badgeChipBg)
                            border.color: isDragged ? Theme.accent : (isSep ? Theme.borderStrong : (isGroup ? (isSelected ? Theme.primary : Theme.badgeGroupPillBorder) : badgeHex))
                            border.width: (isSelected || isDragged) ? 1.5 : 1

                            transform: Translate {
                                x: previewChip.dragOffsetX
                                y: previewChip.dragOffsetY
                                Behavior on x {
                                    enabled: previewChip.animateDragOffset
                                    NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                                }
                                Behavior on y {
                                    enabled: previewChip.animateDragOffset
                                    NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                                }
                            }

                            // Click or drag to reorder
                            MouseArea {
                                id: chipMa
                                anchors.fill: parent
                                anchors.rightMargin: previewChip.isSep ? 20 : 0
                                hoverEnabled: true
                                preventStealing: true
                                cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
                                property real pressX: 0
                                property real pressY: 0
                                property real pressFlowX: 0
                                property real pressFlowY: 0
                                property bool moved: false

                                onPressed: {
                                    pressX = mouse.x;
                                    pressY = mouse.y;
                                    var pf = chipMa.mapToItem(previewFlow, mouse.x, mouse.y);
                                    pressFlowX = pf.x;
                                    pressFlowY = pf.y;
                                    moved = false;
                                }
                                onPositionChanged: {
                                    if (!pressed) return;
                                    if (!moved && (Math.abs(mouse.x - pressX) > 4 || Math.abs(mouse.y - pressY) > 4)) {
                                        moved = true;
                                        topDragState.begin(
                                            previewChip.itemIdx,
                                            previewChip.x,
                                            previewChip.y,
                                            previewChip.width,
                                            previewChip.height,
                                            pressFlowX,
                                            pressFlowY
                                        );
                                    }
                                    if (moved) {
                                        var pf = chipMa.mapToItem(previewFlow, mouse.x, mouse.y);
                                        topDragState.updatePointer(pf.x, pf.y);
                                    }
                                }
                                onReleased: {
                                    if (moved) {
                                        var from = topDragState.sourceIdx;
                                        var to = topDragState.targetIdx;
                                        topDragState.reset();
                                        if (from !== -1 && to !== -1 && from !== to) {
                                            rootPanel.moveTopLevelToken(from, to);
                                        }
                                    } else {
                                        if (previewChip.isGroup) {
                                            rootPanel.selectKey("group:" + modelData.key);
                                        } else if (!previewChip.isSep) {
                                            rootPanel.selectKey("__ALL__");
                                        }
                                    }
                                    moved = false;
                                }
                                onCanceled: {
                                    topDragState.reset();
                                    moved = false;
                                }
                            }

                            Row {
                                id: sepRow
                                visible: previewChip.isSep
                                anchors.centerIn: parent
                                spacing: 4
                                Rectangle {
                                    width: 2
                                    height: 14
                                    radius: 1
                                    color: Theme.borderStrong
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Button {
                                    id: delSepBtn
                                    implicitWidth: 16
                                    implicitHeight: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    contentItem: Text {
                                        text: "✕"
                                        color: delSepBtn.hovered ? Theme.dangerHover : Theme.textMuted
                                        font.pixelSize: 9
                                        font.bold: true
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle { color: "transparent" }
                                    onClicked: rootPanel.removeSeparator(previewChip.token)
                                }
                            }

                            Row {
                                id: chipRow
                                visible: !previewChip.isSep
                                anchors.centerIn: parent
                                spacing: 6

                                Image {
                                    visible: previewChip.isGroup
                                    width: 13
                                    height: 13
                                    sourceSize.width: 16
                                    sourceSize.height: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    source: rootPanel.groupNetworkIconSvg(Theme.svg(Theme.primaryTextSoft))
                                }
                                Rectangle {
                                    visible: !previewChip.isGroup
                                    width: 7
                                    height: 7
                                    radius: 3.5
                                    color: previewChip.badgeHex
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Text {
                                    text: modelData.label
                                    color: previewChip.isGroup ? Theme.primaryTextSoft : Theme.textSecondary
                                    font.pixelSize: 11
                                    font.bold: true
                                    anchors.verticalCenter: parent.verticalCenter
                                }
                                Rectangle {
                                    visible: previewChip.isGroup
                                    implicitWidth: grpCntTxt.implicitWidth + 8
                                    implicitHeight: 16
                                    radius: 8
                                    color: Theme.rgba(Theme.primary, Theme.isDark ? 0.22 : 0.16)
                                    anchors.verticalCenter: parent.verticalCenter
                                    Text {
                                        id: grpCntTxt
                                        anchors.centerIn: parent
                                        text: String(modelData.memberCount)
                                        color: Theme.primaryTextSoft
                                        font.pixelSize: 9
                                        font.bold: true
                                    }
                                }
                            }
                        }
                    }
                }
            }

            Text {
                text: qsTr("LNG_00601")
                color: Theme.textMuted
                font.pixelSize: Theme.settingsHintFontSize
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }
        }
    }

    // 2) Master-Detail area: Left = Categories & Groups, Right = Active Editor
    RowLayout {
        Layout.fillWidth: true
        spacing: 12
        Layout.alignment: Qt.AlignTop

        // Left pane
        Frame {
            Layout.preferredWidth: 230
            Layout.minimumWidth: 190
            Layout.alignment: Qt.AlignTop
            padding: 10
            background: Rectangle {
                color: Theme.bgPanel
                border.color: Theme.border
                border.width: 1
                radius: 8
            }

            ColumnLayout {
                width: parent.width
                spacing: 8

                // Compact create group row
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 6

                    TextField {
                        id: newGroupField
                        placeholderText: qsTr("LNG_00602")
                        selectByMouse: true
                        Layout.fillWidth: true
                        implicitHeight: 30
                        color: Theme.textPrimary
                        font.pixelSize: 11
                        background: Rectangle {
                            color: Theme.bgWindow
                            radius: 5
                            border.color: newGroupField.activeFocus ? Theme.accent : Theme.border
                        }
                        onAccepted: rootPanel.createGroup(newGroupField.text)
                    }

                    SettingsButton {
                        id: createGroupBtn
                        variant: "primary"
                        size: "sm"
                        text: "+"
                        enabled: newGroupField.text.trim() !== ""
                        implicitWidth: 32
                        leftPadding: 0
                        rightPadding: 0
                        onClicked: rootPanel.createGroup(newGroupField.text)
                        ToolTip.delay: Compact.toolTipDelay
                        ToolTip.timeout: Compact.toolTipTimeout
                        ToolTip.visible: createGroupBtn.hovered
                        ToolTip.text: qsTr("LNG_00603")
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Theme.borderSubtle
                }

                // "All layouts" item
                Button {
                    id: allNavBtn
                    Layout.fillWidth: true
                    implicitHeight: 32
                    onClicked: rootPanel.selectKey("__ALL__")
                    background: Rectangle {
                        radius: 6
                        color: rootPanel.selectedViewKey === "__ALL__" ? Theme.bgSelected : (allNavBtn.hovered ? Theme.bgSurface : "transparent")
                        border.color: rootPanel.selectedViewKey === "__ALL__" ? Theme.accent : "transparent"
                        border.width: 1
                    }
                    contentItem: RowLayout {
                        spacing: 6
                        Text {
                            text: qsTr("LNG_00983")
                            color: rootPanel.selectedViewKey === "__ALL__" ? Theme.accent : Theme.textSecondary
                            font.pixelSize: 11
                            font.bold: true
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: String(rootPanel.visibleLayoutIndices.length)
                            color: Theme.textMuted
                            font.pixelSize: Theme.settingsHintFontSize
                            font.bold: true
                        }
                    }
                }

                // Groups list
                Repeater {
                    model: rootPanel.groupEntries
                    delegate: Button {
                        id: grpNavBtn
                        readonly property bool isActive: rootPanel.selectedViewKey === ("group:" + modelData.key)
                        Layout.fillWidth: true
                        implicitHeight: 32
                        onClicked: rootPanel.selectKey("group:" + modelData.key)
                        background: Rectangle {
                            radius: 6
                            color: grpNavBtn.isActive ? Theme.primaryTint : (grpNavBtn.hovered ? Theme.bgSurface : "transparent")
                            border.color: grpNavBtn.isActive ? Theme.primary : "transparent"
                            border.width: 1
                        }
                        contentItem: RowLayout {
                            spacing: 6
                            Image {
                                width: 13
                                height: 13
                                sourceSize.width: 16
                                sourceSize.height: 16
                                source: rootPanel.groupNetworkIconSvg(grpNavBtn.isActive ? Theme.svg(Theme.primaryTextSoft) : Theme.svg(Theme.iconMuted))
                            }
                            Text {
                                text: modelData.name
                                color: grpNavBtn.isActive ? Theme.primaryTextSoft : Theme.textSecondary
                                font.pixelSize: 11
                                font.bold: grpNavBtn.isActive
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }
                            Text {
                                text: String(modelData.memberCount)
                                color: grpNavBtn.isActive ? Theme.primaryTextSoft : Theme.textMuted
                                font.pixelSize: 10
                                font.bold: true
                            }
                        }
                    }
                }

                // "Hidden layouts" item
                Button {
                    id: hidNavBtn
                    visible: rootPanel.hiddenLayoutIndices.length > 0
                    Layout.fillWidth: true
                    implicitHeight: 32
                    onClicked: rootPanel.selectKey("__HIDDEN__")
                    background: Rectangle {
                        radius: 6
                        color: rootPanel.selectedViewKey === "__HIDDEN__" ? Theme.bgSurface : (hidNavBtn.hovered ? Theme.bgSurface : "transparent")
                        border.color: rootPanel.selectedViewKey === "__HIDDEN__" ? Theme.borderHover : "transparent"
                        border.width: 1
                    }
                    contentItem: RowLayout {
                        spacing: 6
                        Text {
                            text: qsTr("LNG_00639")
                            color: rootPanel.selectedViewKey === "__HIDDEN__" ? Theme.textPrimary : Theme.textMuted
                            font.pixelSize: 11
                            font.bold: rootPanel.selectedViewKey === "__HIDDEN__"
                            elide: Text.ElideRight
                            Layout.fillWidth: true
                        }
                        Text {
                            text: String(rootPanel.hiddenLayoutIndices.length)
                            color: Theme.textMuted
                            font.pixelSize: Theme.settingsHintFontSize
                            font.bold: true
                        }
                    }
                }
            }
        }

        // Right pane
        Frame {
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignTop
            padding: 12
            background: Rectangle {
                color: Theme.bgPanel
                border.color: Theme.border
                border.width: 1
                radius: 8
            }

            ColumnLayout {
                width: parent.width
                spacing: 10

                // --- Mode A: Group Editor ---
                ColumnLayout {
                    visible: rootPanel.isGroupSelected
                    Layout.fillWidth: true
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        Image {
                            width: 16
                            height: 16
                            sourceSize.width: 18
                            sourceSize.height: 18
                            source: rootPanel.groupNetworkIconSvg(Theme.svg(Theme.primaryTextSoft))
                        }

                        TextField {
                            id: renameGroupField
                            Layout.fillWidth: true
                            implicitHeight: 30
                            color: Theme.textPrimary
                            font.pixelSize: 12
                            font.bold: true
                            selectByMouse: true
                            text: rootPanel.renameDraftText
                            onTextEdited: rootPanel.renameDraftText = text
                            onAccepted: rootPanel.renameGroup(rootPanel.activeGroupName, renameGroupField.text)
                            Connections {
                                target: rootPanel
                                function onRenameDraftTextChanged() {
                                    if (renameGroupField.text !== rootPanel.renameDraftText) {
                                        renameGroupField.text = rootPanel.renameDraftText;
                                    }
                                }
                            }
                            background: Rectangle {
                                color: Theme.bgWindow
                                radius: 5
                                border.color: renameGroupField.activeFocus ? Theme.primary : Theme.border
                            }
                        }

                        SettingsButton {
                            id: saveRenameBtn
                            variant: "primary"
                            size: "sm"
                            text: "✓"
                            enabled: renameGroupField.text.trim() !== "" && renameGroupField.text.trim() !== rootPanel.activeGroupName
                            implicitWidth: 32
                            leftPadding: 0
                            rightPadding: 0
                            onClicked: rootPanel.renameGroup(rootPanel.activeGroupName, renameGroupField.text)
                        }

                        Button {
                            id: delGroupBtn
                            implicitWidth: Math.max(30, Theme.controlHeightSm)
                            implicitHeight: Math.max(30, Theme.controlHeightSm)
                            contentItem: Image {
                                anchors.centerIn: parent
                                width: 14
                                height: 14
                                sourceSize: Qt.size(28, 28)
                                smooth: true
                                mipmap: true
                                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(delGroupBtn.hovered ? Theme.iconDanger : Theme.iconMuted) + "' stroke-width='2.3' stroke-linecap='round' stroke-linejoin='round'><polyline points='3 6 5 6 21 6'></polyline><path d='M19 6v14a2 2 0 0 1-2 2H7a2 2 0 0 1-2-2V6m3 0V4a2 2 0 0 1 2-2h4a2 2 0 0 1 2 2v2'></path></svg>"
                            }
                            background: Rectangle {
                                radius: Theme.radiusMd
                                color: delGroupBtn.hovered ? Theme.dangerTint : "transparent"
                                border.color: delGroupBtn.hovered ? Theme.dangerHover : Theme.border
                            }
                            onClicked: {
                                deleteGroupConfirmDialog.targetGroupName = rootPanel.activeGroupName;
                                deleteGroupConfirmDialog.open();
                            }
                            ToolTip.delay: Compact.toolTipDelay
                            ToolTip.timeout: Compact.toolTipTimeout
                            ToolTip.visible: delGroupBtn.hovered
                            ToolTip.text: qsTr("LNG_00605")
                        }
                    }

                    CheckBox {
                        text: qsTr("LNG_00623")
                        checked: rootPanel.isGroupSelected ? rootPanel.isGroupCollapsedByDefault(rootPanel.activeGroupName) : false
                        palette.highlight: Theme.accent
                        onToggled: {
                            rootPanel.setGroupCollapsedByDefault(rootPanel.activeGroupName, checked);
                            checked = Qt.binding(function() {
                                return rootPanel.isGroupSelected ? rootPanel.isGroupCollapsedByDefault(rootPanel.activeGroupName) : false;
                            });
                        }
                    }

                    // Draggable members order strip
                    Text {
                        text: qsTr("LNG_00987")
                        color: Theme.textMuted
                        font.pixelSize: Theme.settingsHintFontSize
                        font.bold: true
                    }

                    Rectangle {
                        id: memberBarContainer
                        Layout.fillWidth: true
                        implicitHeight: Math.max(memberFlow.implicitHeight, memberDragState.active ? memberDragState.simulatedHeight : 0) + 14
                        radius: 6
                        color: Theme.bgSidebar
                        border.color: Theme.borderSubtle

                        readonly property var activeMembers: rootPanel.isGroupSelected ? rootPanel.groupMembersFor(rootPanel.activeGroupName) : []

                        QtObject {
                            id: memberDragState
                            property int sourceIdx: -1
                            property int targetIdx: -1
                            property real sourceOrigX: 0
                            property real sourceOrigY: 0
                            property real draggedW: 40
                            property real draggedH: 24
                            property real grabOffsetX: 0
                            property real grabOffsetY: 0
                            property real draggedCurrentX: 0
                            property real draggedCurrentY: 0
                            property real targetSlotX: 0
                            property real targetSlotY: 0
                            property real simulatedHeight: 24
                            property var origRects: []
                            property var slotRects: []
                            property var simOffsets: ({})
                            readonly property bool active: sourceIdx !== -1

                            function buildOrder(count, fromI, toI) {
                                var ord = [];
                                for (var i = 0; i < count; ++i) ord.push(i);
                                if (fromI >= 0 && fromI < count && toI >= 0 && toI < count && fromI !== toI) {
                                    var moved = ord.splice(fromI, 1)[0];
                                    ord.splice(toI, 0, moved);
                                }
                                return ord;
                            }

                            function simulateOrder(orderIndices, rects, flowW, sp) {
                                var pos = {};
                                var curX = 0;
                                var curY = 0;
                                var rowH = 0;
                                for (var k = 0; k < orderIndices.length; ++k) {
                                    var idx = orderIndices[k];
                                    var r = rects[idx];
                                    if (!r) continue;
                                    if (curX > 0 && curX + r.w > flowW + 0.5) {
                                        curX = 0;
                                        curY += rowH + sp;
                                        rowH = 0;
                                    }
                                    pos[idx] = { x: curX, y: curY };
                                    curX += r.w + sp;
                                    if (r.h > rowH) rowH = r.h;
                                }
                                return { pos: pos, totalHeight: curY + rowH };
                            }

                            function begin(idx, origX, origY, w, h, pressFlowX, pressFlowY) {
                                var count = memberRepeater.count;
                                var rects = [];
                                for (var i = 0; i < count; ++i) {
                                    var ch = memberRepeater.itemAt(i);
                                    rects.push(ch ? { x: ch.x, y: ch.y, w: ch.width, h: ch.height } : { x: 0, y: 0, w: 40, h: 24 });
                                }
                                var flowW = memberFlow.width;
                                var sp = memberFlow.spacing;
                                var slots = [];
                                for (var t = 0; t < count; ++t) {
                                    var sim = simulateOrder(buildOrder(count, idx, t), rects, flowW, sp);
                                    var p = sim.pos[idx] || { x: origX, y: origY };
                                    slots.push({ x: p.x, y: p.y, w: w, h: h, cx: p.x + w * 0.5, cy: p.y + h * 0.5 });
                                }
                                origRects = rects;
                                slotRects = slots;
                                sourceOrigX = origX;
                                sourceOrigY = origY;
                                draggedW = w;
                                draggedH = h;
                                grabOffsetX = pressFlowX - origX;
                                grabOffsetY = pressFlowY - origY;
                                draggedCurrentX = origX;
                                draggedCurrentY = origY;
                                targetIdx = idx;
                                targetSlotX = origX;
                                targetSlotY = origY;
                                simulatedHeight = memberFlow.height;
                                simOffsets = ({});
                                // Set sourceIdx LAST so Behavior on x/y never animates on drag start
                                sourceIdx = idx;
                            }

                            function updatePointer(pfX, pfY) {
                                if (sourceIdx === -1) return;
                                var maxX = Math.max(0, memberFlow.width - draggedW);
                                var maxY = Math.max(0, Math.max(memberFlow.height, simulatedHeight) - draggedH);
                                var desiredX = Math.max(-4, Math.min(maxX + 4, pfX - grabOffsetX));
                                var desiredY = Math.max(-4, Math.min(maxY + 4, pfY - grabOffsetY));
                                draggedCurrentX = desiredX;
                                draggedCurrentY = desiredY;

                                var cx = desiredX + draggedW * 0.5;
                                var cy = desiredY + draggedH * 0.5;
                                var bestIdx = targetIdx;
                                var bestScore = 1e9;
                                for (var t = 0; t < slotRects.length; ++t) {
                                    var sr = slotRects[t];
                                    var dy = Math.abs(cy - sr.cy);
                                    var dx = Math.abs(cx - sr.cx);
                                    var score = (dy <= sr.h * 0.65 ? 0 : dy * 6.0) + dx;
                                    if (score < bestScore) {
                                        bestScore = score;
                                        bestIdx = t;
                                    }
                                }

                                if (bestIdx !== targetIdx) {
                                    targetIdx = bestIdx;
                                    var sim = simulateOrder(buildOrder(origRects.length, sourceIdx, bestIdx), origRects, memberFlow.width, memberFlow.spacing);
                                    var slotPos = sim.pos[sourceIdx] || { x: sourceOrigX, y: sourceOrigY };
                                    targetSlotX = slotPos.x;
                                    targetSlotY = slotPos.y;
                                    simulatedHeight = sim.totalHeight;
                                    var nextOffsets = {};
                                    for (var i = 0; i < origRects.length; ++i) {
                                        if (i === sourceIdx) continue;
                                        var np = sim.pos[i];
                                        if (np) {
                                            nextOffsets[i] = { dx: np.x - origRects[i].x, dy: np.y - origRects[i].y };
                                        }
                                    }
                                    simOffsets = nextOffsets;
                                }
                            }

                            function reset() {
                                // Set sourceIdx FIRST so Behavior on x/y disables before coordinates reset
                                sourceIdx = -1;
                                targetIdx = -1;
                                sourceOrigX = 0;
                                sourceOrigY = 0;
                                draggedW = 40;
                                draggedH = 24;
                                grabOffsetX = 0;
                                grabOffsetY = 0;
                                draggedCurrentX = 0;
                                draggedCurrentY = 0;
                                targetSlotX = 0;
                                targetSlotY = 0;
                                simulatedHeight = 24;
                                origRects = [];
                                slotRects = [];
                                simOffsets = ({});
                            }
                        }

                        Text {
                            visible: parent.activeMembers.length === 0
                            anchors.centerIn: parent
                            text: qsTr("LNG_00609")
                            color: Theme.textSubtle
                            font.pixelSize: 10
                            font.italic: true
                        }

                        Rectangle {
                            id: memberDropPlaceholder
                            visible: memberDragState.active
                            enabled: false
                            z: 1
                            x: memberFlow.x + memberDragState.targetSlotX
                            y: memberFlow.y + memberDragState.targetSlotY
                            width: memberDragState.draggedW
                            height: memberDragState.draggedH
                            radius: 5
                            color: Theme.bgHoverSubtle
                            border.color: Theme.accent
                            border.width: 1
                            opacity: 0.7

                            Behavior on x {
                                enabled: memberDragState.active
                                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                            }
                            Behavior on y {
                                enabled: memberDragState.active
                                NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                            }
                        }

                        Flow {
                            id: memberFlow
                            z: 2
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 7
                            spacing: 6

                            Repeater {
                                id: memberRepeater
                                model: memberBarContainer.activeMembers
                                delegate: Rectangle {
                                    id: memberChip
                                    readonly property int itemIdx: index
                                    readonly property bool isDragged: memberDragState.sourceIdx === itemIdx
                                    readonly property real dragOffsetX: {
                                        var s = memberDragState.sourceIdx;
                                        if (s === -1) return 0;
                                        if (itemIdx === s) return memberDragState.draggedCurrentX - memberDragState.sourceOrigX;
                                        var off = memberDragState.simOffsets[itemIdx];
                                        return off ? off.dx : 0;
                                    }
                                    readonly property real dragOffsetY: {
                                        var s = memberDragState.sourceIdx;
                                        if (s === -1) return 0;
                                        if (itemIdx === s) return memberDragState.draggedCurrentY - memberDragState.sourceOrigY;
                                        var off = memberDragState.simOffsets[itemIdx];
                                        return off ? off.dy : 0;
                                    }
                                    readonly property bool animateDragOffset: memberDragState.active && !isDragged

                                    height: 24
                                    implicitWidth: mChipRow.implicitWidth + 12
                                    radius: 5
                                    z: isDragged ? 100 : 1
                                    opacity: isDragged ? 0.96 : 1.0
                                    color: Theme.badgeChipBg
                                    border.color: isDragged ? Theme.accent : (modelData.badgeColor ? modelData.badgeColor : Theme.accent)
                                    border.width: isDragged ? 1.5 : 1

                                    transform: Translate {
                                        x: memberChip.dragOffsetX
                                        y: memberChip.dragOffsetY
                                        Behavior on x {
                                            enabled: memberChip.animateDragOffset
                                            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                                        }
                                        Behavior on y {
                                            enabled: memberChip.animateDragOffset
                                            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                                        }
                                    }

                                    MouseArea {
                                        id: memberChipMa
                                        anchors.fill: parent
                                        anchors.rightMargin: 20
                                        hoverEnabled: true
                                        preventStealing: true
                                        cursorShape: memberBarContainer.activeMembers.length > 1 ? (pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor) : Qt.ArrowCursor
                                        property real pressX: 0
                                        property real pressY: 0
                                        property real pressFlowX: 0
                                        property real pressFlowY: 0
                                        property bool moved: false

                                        onPressed: {
                                            pressX = mouse.x;
                                            pressY = mouse.y;
                                            var pf = memberChipMa.mapToItem(memberFlow, mouse.x, mouse.y);
                                            pressFlowX = pf.x;
                                            pressFlowY = pf.y;
                                            moved = false;
                                        }
                                        onPositionChanged: {
                                            if (!pressed || memberBarContainer.activeMembers.length <= 1) return;
                                            if (!moved && (Math.abs(mouse.x - pressX) > 4 || Math.abs(mouse.y - pressY) > 4)) {
                                                moved = true;
                                                memberDragState.begin(
                                                    memberChip.itemIdx,
                                                    memberChip.x,
                                                    memberChip.y,
                                                    memberChip.width,
                                                    memberChip.height,
                                                    pressFlowX,
                                                    pressFlowY
                                                );
                                            }
                                            if (moved) {
                                                var pf = memberChipMa.mapToItem(memberFlow, mouse.x, mouse.y);
                                                memberDragState.updatePointer(pf.x, pf.y);
                                            }
                                        }
                                        onReleased: {
                                            if (moved) {
                                                var from = memberDragState.sourceIdx;
                                                var to = memberDragState.targetIdx;
                                                var members = memberBarContainer.activeMembers;
                                                var fromLayoutIdx = (from >= 0 && from < members.length) ? members[from].layoutIndex : -1;
                                                var toLayoutIdx = (to >= 0 && to < members.length) ? members[to].layoutIndex : -1;
                                                memberDragState.reset();
                                                if (from !== -1 && to !== -1 && from !== to && fromLayoutIdx !== -1 && toLayoutIdx !== -1) {
                                                    rootPanel.moveGlobalLayout(fromLayoutIdx, toLayoutIdx);
                                                }
                                            }
                                            moved = false;
                                        }
                                        onCanceled: {
                                            memberDragState.reset();
                                            moved = false;
                                        }
                                    }

                                    Row {
                                        id: mChipRow
                                        anchors.centerIn: parent
                                        spacing: 5
                                        Text {
                                            text: modelData.label
                                            color: Theme.textPrimary
                                            font.pixelSize: 10
                                            font.bold: true
                                            anchors.verticalCenter: parent.verticalCenter
                                        }
                                        Button {
                                            id: rmMemBtn
                                            implicitWidth: 16
                                            implicitHeight: 16
                                            anchors.verticalCenter: parent.verticalCenter
                                            contentItem: Text {
                                                text: "✕"
                                                color: rmMemBtn.hovered ? Theme.dangerHover : Theme.textMuted
                                                font.pixelSize: 9
                                                font.bold: true
                                                horizontalAlignment: Text.AlignHCenter
                                                verticalAlignment: Text.AlignVCenter
                                            }
                                            background: Rectangle { color: "transparent" }
                                            onClicked: rootPanel.toggleLayoutInGroup(modelData.layoutIndex, rootPanel.activeGroupName)
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Clean single-row membership checklist
                    Text {
                        text: qsTr("LNG_00988")
                        color: Theme.textMuted
                        font.pixelSize: Theme.settingsHintFontSize
                        font.bold: true
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 4

                        Repeater {
                            model: rootPanel.isGroupSelected ? rootPanel.visibleLayoutIndices : []
                            delegate: Rectangle {
                                readonly property int lIdx: modelData
                                readonly property var lObj: {
                                    var _r = rootPanel.revision;
                                    return (typeof layoutsCollectionModel !== "undefined" && layoutsCollectionModel && lIdx >= 0 && lIdx < layoutsCollectionModel.count)
                                        ? layoutsCollectionModel.get(lIdx) : null;
                                }
                                readonly property var lGroups: rootPanel.cleanGroupsList(lObj ? lObj.groups : null)
                                readonly property bool inActiveGroup: lGroups.indexOf(rootPanel.activeGroupName) !== -1
                                readonly property string lKind: rootPanel.layoutCategoryKind(lObj)

                                Layout.fillWidth: true
                                implicitHeight: 34
                                radius: 6
                                color: inActiveGroup ? Theme.bgSelected : Theme.bgWindow
                                border.color: inActiveGroup ? Theme.accent : Theme.borderSubtle

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 8
                                    anchors.rightMargin: 8
                                    spacing: 8

                                    CheckBox {
                                        checked: inActiveGroup
                                        palette.highlight: Theme.accent
                                        onToggled: rootPanel.toggleLayoutInGroup(lIdx, rootPanel.activeGroupName)
                                    }

                                    Rectangle {
                                        implicitWidth: chkKindTxt.implicitWidth + 8
                                        implicitHeight: 16
                                        radius: 4
                                        color: lKind === "nvr" ? Theme.primaryTint : (lKind === "preset" ? Theme.accentTint : Theme.badgeChipBg)
                                        border.color: lKind === "nvr" ? Theme.primary : (lKind === "preset" ? Theme.accent : Theme.borderHover)
                                        Text {
                                            id: chkKindTxt
                                            anchors.centerIn: parent
                                            text: rootPanel.kindBadgeText(lKind)
                                            color: lKind === "nvr" ? Theme.primaryTextSoft : (lKind === "preset" ? Theme.accent : Theme.textSecondary)
                                            font.pixelSize: 9
                                            font.bold: true
                                        }
                                    }

                                    Text {
                                        text: rootPanel.layoutLabelFor(lIdx, lObj)
                                        color: Theme.textPrimary
                                        font.pixelSize: 11
                                        font.bold: inActiveGroup
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }
                                }
                            }
                        }
                    }
                }

                // --- Mode B: All / Hidden Layouts (clean 3-state visibility selector) ---
                ColumnLayout {
                    visible: !rootPanel.isGroupSelected
                    Layout.fillWidth: true
                    spacing: 6

                    Text {
                        text: rootPanel.selectedViewKey === "__HIDDEN__" ? qsTr("LNG_00639") : qsTr("LNG_00983")
                        color: Theme.accent
                        font.pixelSize: 12
                        font.bold: true
                    }

                    Text {
                        readonly property var targetList: rootPanel.selectedViewKey === "__HIDDEN__" ? rootPanel.hiddenLayoutIndices : rootPanel.visibleLayoutIndices
                        visible: targetList.length === 0
                        text: rootPanel.selectedViewKey === "__HIDDEN__" ? qsTr("LNG_00640") : qsTr("LNG_00608")
                        color: Theme.textSubtle
                        font.pixelSize: 11
                        font.italic: true
                    }

                    Repeater {
                        model: rootPanel.selectedViewKey === "__HIDDEN__" ? rootPanel.hiddenLayoutIndices : (rootPanel.selectedViewKey === "__ALL__" ? rootPanel.visibleLayoutIndices : [])
                        delegate: Rectangle {
                            readonly property int lIdx: modelData
                            readonly property var lObj: {
                                var _r = rootPanel.revision;
                                return (typeof layoutsCollectionModel !== "undefined" && layoutsCollectionModel && lIdx >= 0 && lIdx < layoutsCollectionModel.count)
                                    ? layoutsCollectionModel.get(lIdx) : null;
                            }
                            readonly property var lGroups: rootPanel.cleanGroupsList(lObj ? lObj.groups : null)
                            readonly property string lKind: rootPanel.layoutCategoryKind(lObj)
                            readonly property bool isVis: lObj ? !!lObj.visible : true
                            readonly property bool isUngrouped: lObj ? (lObj.showUngrouped !== false || lGroups.length === 0) : true
                            readonly property string visState: !isVis ? "hidden" : (isUngrouped ? "bar" : "group")

                            Layout.fillWidth: true
                            implicitHeight: cardCol.implicitHeight + 14
                            radius: 6
                            color: Theme.bgWindow
                            border.color: Theme.border

                            ColumnLayout {
                                id: cardCol
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 7
                                spacing: 6

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Rectangle {
                                        implicitWidth: rowK.implicitWidth + 8
                                        implicitHeight: 16
                                        radius: 4
                                        color: lKind === "nvr" ? Theme.primaryTint : (lKind === "preset" ? Theme.accentTint : Theme.badgeChipBg)
                                        border.color: lKind === "nvr" ? Theme.primary : (lKind === "preset" ? Theme.accent : Theme.borderHover)
                                        Text {
                                            id: rowK
                                            anchors.centerIn: parent
                                            text: rootPanel.kindBadgeText(lKind)
                                            color: lKind === "nvr" ? Theme.primaryTextSoft : (lKind === "preset" ? Theme.accent : Theme.textSecondary)
                                            font.pixelSize: 9
                                            font.bold: true
                                        }
                                    }

                                    Text {
                                        text: rootPanel.layoutLabelFor(lIdx, lObj)
                                        color: Theme.textPrimary
                                        font.pixelSize: 12
                                        font.bold: true
                                        elide: Text.ElideRight
                                        Layout.fillWidth: true
                                    }

                                    // 3-state visibility selector: Hidden | Group only | On bar
                                    Row {
                                        spacing: 0

                                        Repeater {
                                            model: [
                                                { key: "hidden", label: qsTr("LNG_00984"), activeBg: Theme.dangerTint, activeBorder: Theme.danger, activeFg: Theme.dangerHover, reqGroup: false },
                                                { key: "group", label: qsTr("LNG_00985"), activeBg: Theme.primaryTint, activeBorder: Theme.primary, activeFg: Theme.primaryTextSoft, reqGroup: true },
                                                { key: "bar", label: qsTr("LNG_00986"), activeBg: Theme.bgSelected, activeBorder: Theme.accent, activeFg: Theme.accent, reqGroup: false }
                                            ]
                                            delegate: Button {
                                                id: visSegBtn
                                                readonly property bool isActive: visState === modelData.key
                                                enabled: !modelData.reqGroup || lGroups.length > 0
                                                implicitWidth: Math.max(54, segTxt.implicitWidth + 14)
                                                implicitHeight: 24
                                                opacity: enabled ? 1.0 : 0.4
                                                onClicked: rootPanel.setLayoutVisibilityState(lIdx, modelData.key)
                                                contentItem: Text {
                                                    id: segTxt
                                                    text: modelData.label
                                                    font.pixelSize: 10
                                                    font.bold: visSegBtn.isActive
                                                    color: visSegBtn.isActive ? modelData.activeFg : Theme.textMuted
                                                    horizontalAlignment: Text.AlignHCenter
                                                    verticalAlignment: Text.AlignVCenter
                                                }
                                                background: Rectangle {
                                                    radius: 4
                                                    color: visSegBtn.isActive ? modelData.activeBg : (visSegBtn.hovered && visSegBtn.enabled ? Theme.bgHover : Theme.bgSurfaceAlt)
                                                    border.color: visSegBtn.isActive ? modelData.activeBorder : Theme.border
                                                    border.width: 1
                                                }
                                            }
                                        }
                                    }
                                }

                                // Compact inline group tags (only shown if groups exist)
                                Flow {
                                    visible: rootPanel.allGroupNames.length > 0
                                    Layout.fillWidth: true
                                    spacing: 5

                                    Repeater {
                                        model: rootPanel.allGroupNames
                                        delegate: Button {
                                            id: grpPillBtn
                                            readonly property bool inGrp: lGroups.indexOf(modelData) !== -1
                                            implicitWidth: grpPillTxt.implicitWidth + 14
                                            implicitHeight: 20
                                            onClicked: rootPanel.toggleLayoutInGroup(lIdx, modelData)
                                            contentItem: Text {
                                                id: grpPillTxt
                                                text: (grpPillBtn.inGrp ? "✓ " : "+ ") + modelData
                                                font.pixelSize: 9
                                                font.bold: grpPillBtn.inGrp
                                                color: grpPillBtn.inGrp ? Theme.textOnPrimary : Theme.textMuted
                                                horizontalAlignment: Text.AlignHCenter
                                                verticalAlignment: Text.AlignVCenter
                                            }
                                            background: Rectangle {
                                                radius: 4
                                                color: grpPillBtn.inGrp ? Theme.primary : (grpPillBtn.hovered ? Theme.bgHover : Theme.bgSurfaceAlt)
                                                border.color: grpPillBtn.inGrp ? Theme.primary : Theme.border
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    ConfirmDialog {
        id: deleteGroupConfirmDialog
        property string targetGroupName: ""
        title: qsTr("LNG_00605")
        iconSource: "qrc:/images/icon-warning.svg"
        message: qsTr("LNG_00626").arg(targetGroupName)

        onAccepted: {
            if (targetGroupName !== "") {
                rootPanel.ungroupAll(targetGroupName);
                targetGroupName = "";
            }
        }
        onRejected: targetGroupName = ""
    }
}
