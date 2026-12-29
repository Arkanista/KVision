import QtQml 2.12
import QtQuick 2.12
import QtQuick.Layouts 1.12
import QtQuick.Controls 2.12
import Qt.labs.settings 1.0
import QtGraphicalEffects 1.12
import CCTV_Viewer.Core 1.0
import CCTV_Viewer.Themes 1.0
import CCTV_Viewer.Utils 1.0
import CCTV_Viewer.Hikvision 1.0
import Qt.labs.platform 1.1 as Platform
import QtQuick.Dialogs 1.3 as QuickDialogs

FocusScope {
    id: rootOptionsPanel

    anchors.fill: parent
    implicitWidth: 800
    implicitHeight: 600
    property int currentViewportIndex: Utils.currentLayout() ? Utils.currentLayout().focusIndex : -1
    property int viewportFillOverridesCount: 0

    function refreshViewportFillOverridesCount() {
        viewportFillOverridesCount = (typeof rootWindow !== "undefined" && rootWindow)
            ? rootWindow.countViewportFillOverrides(null) : 0;
    }

    function resetAllViewportFillOverrides() {
        if (typeof rootWindow !== "undefined" && rootWindow) {
            rootWindow.resetViewportFillOverrides(null);
        }
        refreshViewportFillOverridesCount();
    }

    function findRecorderForViewportUrl(urlStr) {
        return (typeof rootWindow !== "undefined" && rootWindow && rootWindow.findRecorderByUrl)
            ? rootWindow.findRecorderByUrl(urlStr) : null;
    }

    function isViewportUrlRemoteRecorder(urlStr) {
        var rec = findRecorderForViewportUrl(urlStr);
        return !!(rec && rec.remoteRecorder);
    }

    onVisibleChanged: {
        resetPathChangesCheckbox();
        if (visible) {
            refreshViewportFillOverridesCount();
            if (typeof remotePageCol !== "undefined" && remotePageCol) {
                remotePageCol.syncRemoteForm();
            }
        }
    }

    function resetPathChangesCheckbox() {
        if (typeof activatePathChangesCheckbox !== "undefined" && activatePathChangesCheckbox) {
            activatePathChangesCheckbox.checked = false;
        }
        if (typeof activateMediaChangesCheckbox !== "undefined" && activateMediaChangesCheckbox) {
            activateMediaChangesCheckbox.checked = false;
        }
        if (typeof unlockUpdateChannelCheckbox !== "undefined" && unlockUpdateChannelCheckbox) {
            unlockUpdateChannelCheckbox.checked = false;
        }
    }

    function syncRemoteSettingsForm() {
        if (typeof remotePageCol !== "undefined" && remotePageCol) {
            remotePageCol.syncRemoteForm();
        }
    }

    function commitPendingRemoteAcl() {
        if (typeof remotePageCol !== "undefined" && remotePageCol) {
            remotePageCol.commitAclIfValid(false);
        }
    }

    property var regularIndices: []
    property var nvrIndices: []
    property var nvrPresetIndices: []

    readonly property bool hasNewVersion: (typeof rootWindow !== "undefined" && rootWindow) ? rootWindow.hasNewVersion : false
    readonly property string newVersionString: (typeof rootWindow !== "undefined" && rootWindow) ? rootWindow.newVersionString : ""
    readonly property string newVersionUrl: (typeof rootWindow !== "undefined" && rootWindow && rootWindow.newVersionUrl) ? rootWindow.newVersionUrl : "https://github.com/Arkanista/KVision/releases/latest"

    function updateIndices() {
        var regs = [];
        var nvrs = [];
        var nvrPres = [];
        for (var i = 0; i < layoutsCollectionModel.count; ++i) {
            var layout = layoutsCollectionModel.get(i);
            if (layout) {
                if (layout.isNvr) {
                    nvrs.push(i);
                } else if (layout.isNvrPreset) {
                    nvrPres.push(i);
                } else {
                    regs.push(i);
                }
            }
        }
        regularIndices = regs;
        nvrIndices = nvrs;
        nvrPresetIndices = nvrPres;
    }

    Component.onCompleted: {
        layoutsCollectionModel.changed.connect(updateIndices);
        layoutsCollectionModel.changed.connect(refreshViewportFillOverridesCount);
        updateIndices();
        resetPathChangesCheckbox();
        refreshViewportFillOverridesCount();
    }

    function commitPendingTempPath() {
        if (typeof downloadTempPathField !== "undefined" && downloadTempPathField) {
            var trimmed = downloadTempPathField.text.trim();
            if (trimmed !== generalSettings.downloadTempPath) {
                setPersistedSetting(generalSettings, "", "downloadTempPath", trimmed);
                if (trimmed !== "") {
                    Context.mkpath(trimmed);
                }
            }
        }
    }

    property var changelogData: [
        {
            version: "v3.3.4",
            date: "28.12.2026",
            changes: [
                QT_TR_NOOP("LNG_01097"),
                QT_TR_NOOP("LNG_01098"),
                QT_TR_NOOP("LNG_01099"),
                QT_TR_NOOP("LNG_01100")
            ]
        },
        {
            version: "v3.3.3",
            date: "26.12.2026",
            changes: [
                QT_TR_NOOP("LNG_01075"),
                QT_TR_NOOP("LNG_01076"),
                QT_TR_NOOP("LNG_01077"),
                QT_TR_NOOP("LNG_01078")
            ]
        },
        {
            version: "v3.3.2",
            date: "26.12.2026",
            changes: [
                QT_TR_NOOP("LNG_01064"),
                QT_TR_NOOP("LNG_01065"),
                QT_TR_NOOP("LNG_01066")
            ]
        },
        {
            version: "v3.3.1",
            date: "26.12.2026",
            changes: [
                QT_TR_NOOP("LNG_01010"),
                QT_TR_NOOP("LNG_01011"),
                QT_TR_NOOP("LNG_01012"),
                QT_TR_NOOP("LNG_01015")
            ]
        },
        {
            version: "v3.3.0",
            date: "25.12.2026",
            changes: [
                QT_TR_NOOP("LNG_01000"),
                QT_TR_NOOP("LNG_01001"),
                QT_TR_NOOP("LNG_01002"),
                QT_TR_NOOP("LNG_01003"),
                QT_TR_NOOP("LNG_01004"),
                QT_TR_NOOP("LNG_01005")
            ]
        },
        {
            version: "v3.2.0",
            date: "21.12.2026",
            changes: [
                QT_TR_NOOP("LNG_00831"),
                QT_TR_NOOP("LNG_00832"),
                QT_TR_NOOP("LNG_00833"),
                QT_TR_NOOP("LNG_00834"),
                QT_TR_NOOP("LNG_00835"),
                QT_TR_NOOP("LNG_00836")
            ]
        },
        {
            version: "v3.1.1",
            date: "19.12.2026",
            changes: [
                QT_TR_NOOP("LNG_00781")
            ]
        },
        {
            version: "v3.1.0",
            date: "15.12.2026",
            changes: [
                QT_TR_NOOP("LNG_00777"),
                QT_TR_NOOP("LNG_00778"),
                QT_TR_NOOP("LNG_00779"),
                QT_TR_NOOP("LNG_00780")
            ]
        },
        {
            version: "v3.0.4",
            date: "10.12.2026",
            changes: [
                QT_TR_NOOP("LNG_00768"),
                QT_TR_NOOP("LNG_00769"),
                QT_TR_NOOP("LNG_00770")
            ]
        },
        {
            version: "v3.0.3",
            date: "10.12.2026",
            changes: [
                QT_TR_NOOP("LNG_00755"),
                QT_TR_NOOP("LNG_00756"),
                QT_TR_NOOP("LNG_00757"),
                QT_TR_NOOP("LNG_00758"),
                QT_TR_NOOP("LNG_00759")
            ]
        },
        {
            version: "v3.0.2",
            date: "09.12.2026",
            changes: [
                QT_TR_NOOP("LNG_00749"),
                QT_TR_NOOP("LNG_00750"),
                QT_TR_NOOP("LNG_00747"),
                QT_TR_NOOP("LNG_00748")
            ]
        },
        {
            version: "v3.0.0",
            date: "08.12.2026",
            changes: [
                QT_TR_NOOP("LNG_00740"),
                QT_TR_NOOP("LNG_00741"),
                QT_TR_NOOP("LNG_00742"),
                QT_TR_NOOP("LNG_00743"),
                QT_TR_NOOP("LNG_00744"),
                QT_TR_NOOP("LNG_00745"),
                QT_TR_NOOP("LNG_00746")
            ]
        },
        {
            version: "v2.9.0",
            date: "05.12.2026",
            changes: [
                QT_TR_NOOP("LNG_00721"),
                QT_TR_NOOP("LNG_00722"),
                QT_TR_NOOP("LNG_00723"),
                QT_TR_NOOP("LNG_00724"),
                QT_TR_NOOP("LNG_00726")
            ]
        },
        {
            version: "v2.8.7",
            date: "04.12.2026",
            changes: [
                QT_TR_NOOP("LNG_00720")
            ]
        },
        {
            version: "v2.8.6",
            date: "03.12.2026",
            changes: [
                QT_TR_NOOP("LNG_00717"),
                QT_TR_NOOP("LNG_00718"),
                QT_TR_NOOP("LNG_00719")
            ]
        },
        {
            version: "v2.8.5",
            date: "27.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00712"),
                QT_TR_NOOP("LNG_00713"),
                QT_TR_NOOP("LNG_00714"),
                QT_TR_NOOP("LNG_00715"),
                QT_TR_NOOP("LNG_00716")
            ]
        },
        {
            version: "v2.8.4",
            date: "26.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00687"),
                QT_TR_NOOP("LNG_00688"),
                QT_TR_NOOP("LNG_00689"),
                QT_TR_NOOP("LNG_00690"),
                QT_TR_NOOP("LNG_00691"),
                QT_TR_NOOP("LNG_00692"),
                QT_TR_NOOP("LNG_00693"),
                QT_TR_NOOP("LNG_00694")
            ]
        },
        {
            version: "v2.8.3",
            date: "25.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00685"),
                QT_TR_NOOP("LNG_00686")
            ]
        },
        {
            version: "v2.8.2",
            date: "24.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00684")
            ]
        },
        {
            version: "v2.8.1",
            date: "24.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00679"),
                QT_TR_NOOP("LNG_00680"),
                QT_TR_NOOP("LNG_00681"),
                QT_TR_NOOP("LNG_00682"),
                QT_TR_NOOP("LNG_00683")
            ]
        },
        {
            version: "v2.8.0",
            date: "23.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00666"),
                QT_TR_NOOP("LNG_00667"),
                QT_TR_NOOP("LNG_00668"),
                QT_TR_NOOP("LNG_00669")
            ]
        },
        {
            version: "v2.7.14",
            date: "22.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00652")
            ]
        },
        {
            version: "v2.7.13",
            date: "22.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00651")
            ]
        },
        {
            version: "v2.7.12",
            date: "19.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00650")
            ]
        },
        {
            version: "v2.7.11",
            date: "18.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00649")
            ]
        },
        {
            version: "v2.7.10",
            date: "18.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00641")
            ]
        },
        {
            version: "v2.7.9",
            date: "17.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00635"),
                QT_TR_NOOP("LNG_00636"),
                QT_TR_NOOP("LNG_00637"),
                QT_TR_NOOP("LNG_00638")
            ]
        },
        {
            version: "v2.7.8-3",
            date: "16.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00599")
            ]
        },
        {
            version: "v2.7.8-2",
            date: "16.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00598")
            ]
        },
        {
            version: "v2.7.8",
            date: "16.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00595"),
                QT_TR_NOOP("LNG_00596"),
                QT_TR_NOOP("LNG_00597")
            ]
        },
        {
            version: "v2.7.7",
            date: "16.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00585"),
                QT_TR_NOOP("LNG_00586")
            ]
        },
        {
            version: "v2.7.6",
            date: "13.11.2026",
            changes: [
                QT_TR_NOOP("LNG_00582"),
                QT_TR_NOOP("LNG_00583")
            ]
        },
        {
            version: "v2.7.5",
            date: "29.10.2026",
            changes: [
                QT_TR_NOOP("LNG_00568")
            ]
        },
        {
            version: "v2.7.4",
            date: "29.10.2026",
            changes: [
                QT_TR_NOOP("LNG_00565"),
                QT_TR_NOOP("LNG_00566"),
                QT_TR_NOOP("LNG_00567")
            ]
        },
        {
            version: "v2.7.3",
            date: "28.10.2026",
            changes: [
                QT_TR_NOOP("LNG_00564")
            ]
        },
        {
            version: "v2.7.2",
            date: "27.10.2026",
            changes: [
                QT_TR_NOOP("LNG_00547"),
                QT_TR_NOOP("LNG_00548"),
                QT_TR_NOOP("LNG_00550")
            ]
        },
        {
            version: "v2.7.1-rc5",
            date: "27.08.2026",
            changes: [
                QT_TR_NOOP("LNG_00544"),
                QT_TR_NOOP("LNG_00545")
            ]
        },
        {
            version: "v2.7.1-rc4",
            date: "07.08.2026",
            changes: [
                QT_TR_NOOP("LNG_00542")
            ]
        },
        {
            version: "v2.7.1-rc3",
            date: "07.08.2026",
            changes: [
                QT_TR_NOOP("LNG_00540"),
                QT_TR_NOOP("LNG_00541")
            ]
        },
        {
            version: "v2.7.1-rc2",
            date: "07.08.2026",
            changes: [
                QT_TR_NOOP("LNG_00543")
            ]
        },
        {
            version: "v2.7.1-rc1",
            date: "04.08.2026",
            changes: [
                QT_TR_NOOP("LNG_00538"),
                QT_TR_NOOP("LNG_00539")
            ]
        },
        {
            version: "v2.7.0",
            date: "27.07.2026",
            changes: [
                QT_TR_NOOP("LNG_00535"),
                QT_TR_NOOP("LNG_00536"),
                QT_TR_NOOP("LNG_00537")
            ]
        },
        {
            version: "v2.6.3",
            date: "08.07.2026",
            changes: [
                QT_TR_NOOP("LNG_00546")
            ]
        },
        {
            version: "v2.6.2",
            date: "08.07.2026",
            changes: [
                QT_TR_NOOP("LNG_00527"),
                QT_TR_NOOP("LNG_00528"),
                QT_TR_NOOP("LNG_00531")
            ]
        },
        {
            version: "v2.6.1",
            date: "07.07.2026",
            changes: [
                QT_TR_NOOP("LNG_00529"),
                QT_TR_NOOP("LNG_00530")
            ]
        },
        {
            version: "v2.6.0",
            date: "03.07.2026",
            changes: [
                QT_TR_NOOP("LNG_00517"),
                QT_TR_NOOP("LNG_00518")
            ]
        },
        {
            version: "v2.5.0",
            date: "03.07.2026",
            changes: [
                QT_TR_NOOP("LNG_00519"),
                QT_TR_NOOP("LNG_00520"),
                QT_TR_NOOP("LNG_00521"),
                QT_TR_NOOP("LNG_00522"),
                QT_TR_NOOP("LNG_00523"),
                QT_TR_NOOP("LNG_00524"),
                QT_TR_NOOP("LNG_00525"),
                QT_TR_NOOP("LNG_00526")
            ]
        },
        {
            version: "v2.4.6",
            date: "02.07.2026",
            changes: [
                QT_TR_NOOP("LNG_00452"),
                QT_TR_NOOP("LNG_00451")
            ]
        },
        {
            version: "v2.4.5",
            date: "02.07.2026",
            changes: [
                QT_TR_NOOP("LNG_00450"),
                QT_TR_NOOP("LNG_00449"),
                QT_TR_NOOP("LNG_00448"),
                QT_TR_NOOP("LNG_00447"),
                QT_TR_NOOP("LNG_00446")
            ]
        },
        {
            version: "v2.4.4",
            date: "02.07.2026",
            changes: [
                QT_TR_NOOP("LNG_00445")
            ]
        },
        {
            version: "v2.4.3",
            date: "01.07.2026",
            changes: [
                QT_TR_NOOP("LNG_00444"),
                QT_TR_NOOP("LNG_00443")
            ]
        },
        {
            version: "v2.4.2",
            date: "01.07.2026",
            changes: [
                QT_TR_NOOP("LNG_00442"),
                QT_TR_NOOP("LNG_00441")
            ]
        },
        {
            version: "v2.4.1",
            date: "01.07.2026",
            changes: [
                QT_TR_NOOP("LNG_00440"),
                QT_TR_NOOP("LNG_00439"),
                QT_TR_NOOP("LNG_00438"),
                QT_TR_NOOP("LNG_00437")
            ]
        },
        {
            version: "v2.4.0",
            date: "30.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00436")
            ]
        },
        {
            version: "v2.3.0",
            date: "30.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00435"),
                QT_TR_NOOP("LNG_00434"),
                QT_TR_NOOP("LNG_00433"),
                QT_TR_NOOP("LNG_00432"),
                QT_TR_NOOP("LNG_00431"),
                QT_TR_NOOP("LNG_00430"),
                QT_TR_NOOP("LNG_00429")
            ]
        },
        {
            version: "v2.2.8-2",
            date: "29.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00428"),
                QT_TR_NOOP("LNG_00427")
            ]
        },
        {
            version: "v2.2.8-1",
            date: "29.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00426"),
                QT_TR_NOOP("LNG_00425"),
                QT_TR_NOOP("LNG_00424"),
                QT_TR_NOOP("LNG_00423"),
                QT_TR_NOOP("LNG_00422"),
                QT_TR_NOOP("LNG_00421"),
                QT_TR_NOOP("LNG_00420"),
                QT_TR_NOOP("LNG_00419")
            ]
        },
        {
            version: "v2.2.7-5",
            date: "29.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00418")
            ]
        },
        {
            version: "v2.2.7-4",
            date: "29.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00417")
            ]
        },
        {
            version: "v2.2.7-3",
            date: "29.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00416"),
                QT_TR_NOOP("LNG_00415"),
                QT_TR_NOOP("LNG_00414"),
                QT_TR_NOOP("LNG_00413"),
                QT_TR_NOOP("LNG_00412"),
                QT_TR_NOOP("LNG_00411"),
                QT_TR_NOOP("LNG_00410"),
                QT_TR_NOOP("LNG_00409"),
                QT_TR_NOOP("LNG_00408"),
                QT_TR_NOOP("LNG_00407")
            ]
        },
        {
            version: "v2.2.6-3",
            date: "27.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00406"),
                QT_TR_NOOP("LNG_00405"),
                QT_TR_NOOP("LNG_00404"),
                QT_TR_NOOP("LNG_00403"),
                QT_TR_NOOP("LNG_00402"),
                QT_TR_NOOP("LNG_00401"),
                QT_TR_NOOP("LNG_00400"),
                QT_TR_NOOP("LNG_00399"),
                QT_TR_NOOP("LNG_00398"),
                QT_TR_NOOP("LNG_00397"),
                QT_TR_NOOP("LNG_00396"),
                QT_TR_NOOP("LNG_00395")
            ]
        },
        {
            version: "v2.2.5",
            date: "25.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00394"),
                QT_TR_NOOP("LNG_00393"),
                QT_TR_NOOP("LNG_00392"),
                QT_TR_NOOP("LNG_00391"),
                QT_TR_NOOP("LNG_00390"),
                QT_TR_NOOP("LNG_00389"),
                QT_TR_NOOP("LNG_00388"),
                QT_TR_NOOP("LNG_00387"),
                QT_TR_NOOP("LNG_00386")
            ]
        },
        {
            version: "v2.2.0",
            date: "24.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00385"),
                QT_TR_NOOP("LNG_00384"),
                QT_TR_NOOP("LNG_00383"),
                QT_TR_NOOP("LNG_00382"),
                QT_TR_NOOP("LNG_00381")
            ]
        },
        {
            version: "v2.1.9",
            date: "23.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00380"),
                QT_TR_NOOP("LNG_00379"),
                QT_TR_NOOP("LNG_00378"),
                QT_TR_NOOP("LNG_00377"),
                QT_TR_NOOP("LNG_00376"),
                QT_TR_NOOP("LNG_00375"),
                QT_TR_NOOP("LNG_00374"),
                QT_TR_NOOP("LNG_00373"),
                QT_TR_NOOP("LNG_00372")
            ]
        },
        {
            version: "v2.1.8",
            date: "23.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00371"),
                QT_TR_NOOP("LNG_00370"),
                QT_TR_NOOP("LNG_00369")
            ]
        },
        {
            version: "v2.1.7",
            date: "23.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00368")
            ]
        },
        {
            version: "v2.1.6",
            date: "23.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00367")
            ]
        },
        {
            version: "v2.1.5",
            date: "23.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00366"),
                QT_TR_NOOP("LNG_00365"),
                QT_TR_NOOP("LNG_00364")
            ]
        },
        {
            version: "v2.1.4",
            date: "23.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00363"),
                QT_TR_NOOP("LNG_00362"),
                QT_TR_NOOP("LNG_00361"),
                QT_TR_NOOP("LNG_00360")
            ]
        },
        {
            version: "v2.1.3",
            date: "22.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00359"),
                QT_TR_NOOP("LNG_00358"),
                QT_TR_NOOP("LNG_00357")
            ]
        },
        {
            version: "v2.1.2",
            date: "19.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00356")
            ]
        },
        {
            version: "v2.1.1",
            date: "19.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00355"),
                QT_TR_NOOP("LNG_00354"),
                QT_TR_NOOP("LNG_00353")
            ]
        },
        {
            version: "v2.1.0",
            date: "19.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00352"),
                QT_TR_NOOP("LNG_00351"),
                QT_TR_NOOP("LNG_00350"),
                QT_TR_NOOP("LNG_00349"),
                QT_TR_NOOP("LNG_00348"),
                QT_TR_NOOP("LNG_00347"),
                QT_TR_NOOP("LNG_00346"),
                QT_TR_NOOP("LNG_00345"),
                QT_TR_NOOP("LNG_00344"),
                QT_TR_NOOP("LNG_00343")
            ]
        },
        {
            version: "v2.0.9-2 (Patch)",
            date: "19.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00342"),
                QT_TR_NOOP("LNG_00341")
            ]
        },
        {
            version: "v2.0.9",
            date: "19.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00340"),
                QT_TR_NOOP("LNG_00339"),
                QT_TR_NOOP("LNG_00338"),
                QT_TR_NOOP("LNG_00337")
            ]
        },
        {
            version: "v2.0.7-8",
            date: "17.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00336"),
                QT_TR_NOOP("LNG_00335")
            ]
        },
        {
            version: "v2.0.6",
            date: "15.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00334"),
                QT_TR_NOOP("LNG_00333"),
                QT_TR_NOOP("LNG_00332"),
                QT_TR_NOOP("LNG_00331"),
                QT_TR_NOOP("LNG_00330"),
                QT_TR_NOOP("LNG_00329"),
                QT_TR_NOOP("LNG_00328"),
                QT_TR_NOOP("LNG_00327"),
                QT_TR_NOOP("LNG_00326")
            ]
        },
        {
            version: "v2.0.0",
            date: "05.06.2026",
            changes: [
                QT_TR_NOOP("LNG_00325"),
                QT_TR_NOOP("LNG_00324"),
                QT_TR_NOOP("LNG_00323"),
                QT_TR_NOOP("LNG_00322"),
                QT_TR_NOOP("LNG_00321"),
                QT_TR_NOOP("LNG_00320")
            ]
        }
    ]

    Settings {
        id: optionsPanelSettings
        fileName: Context.config.fileName
        // Legacy QSettings category kept for backwards compatibility with existing user configs
        category: "SideBar"
        property string windowDivision
    }

    function setPersistedSetting(settingsObj, category, key, value) {
        if (settingsObj) {
            settingsObj[key] = value;
        }
        Context.writeSetting(category, key, value);
    }

    function getRecorderName(ip) {
        try {
            var list = JSON.parse(rootWindow.hikvisionRecordersJson);
            for (var i = 0; i < list.length; ++i) {
                if (list[i].ip === ip) {
                    if (list[i].name && list[i].name.trim() !== "") {
                        return list[i].name;
                    }
                    break;
                }
            }
        } catch(e) {}
        return ip;
    }

    // Split Layout Container
    RowLayout {
        id: splitLayout
        anchors.fill: parent
        spacing: 0

        // Left Navigation Sidebar
        Rectangle {
            id: leftSidebar
            Layout.fillHeight: true
            Layout.preferredWidth: Theme.settingsSidebarWidth
            width: Theme.settingsSidebarWidth
            color: Theme.bgSidebar
            z: 2

            // Right separator (z: 1 so active tab highlight at z: 2 overlaps cleanly into right panel)
            Rectangle {
                anchors.right: parent.right
                width: 1
                height: parent.height
                color: Theme.borderDivider
                z: 1
            }

            ColumnLayout {
                z: 2
                anchors.fill: parent
                anchors.leftMargin: Theme.settingsSidebarPadding
                anchors.topMargin: Theme.settingsSidebarPadding
                anchors.bottomMargin: Theme.settingsSidebarPadding
                anchors.rightMargin: -10
                spacing: Theme.settingsStyle === "cloud" ? 12 : 16

                // Compact horizontal header (Cloud style)
                RowLayout {
                    visible: Theme.settingsStyle === "cloud"
                    Layout.fillWidth: true
                    Layout.margins: 4
                    Layout.rightMargin: Theme.settingsSidebarPadding + 14
                    spacing: 12

                    Image {
                        source: "qrc:/images/256.png"
                        sourceSize: Qt.size(72, 72)
                        Layout.preferredWidth: 36
                        Layout.preferredHeight: 36
                        fillMode: Image.PreserveAspectFit
                    }

                    Text {
                        text: qsTr("LNG_00003")
                        color: Theme.textPrimary
                        font.pixelSize: Theme.settingsNavFontSize
                        font.weight: Font.DemiBold
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }
                }

                // Classic vertical Logo/Header area (KVision style)
                ColumnLayout {
                    visible: Theme.settingsStyle !== "cloud"
                    Layout.fillWidth: true
                    Layout.rightMargin: Theme.settingsSidebarPadding + 10
                    spacing: 12

                    Image {
                        source: "qrc:/images/256.png"
                        Layout.preferredWidth: leftSidebar.width * 2 / 3
                        Layout.preferredHeight: leftSidebar.width * 2 / 3
                        Layout.alignment: Qt.AlignHCenter
                        fillMode: Image.PreserveAspectFit
                    }

                    Text {
                        text: qsTr("LNG_00003")
                        color: Theme.textPrimary
                        font {
                            pixelSize: 20
                            bold: true
                        }
                        horizontalAlignment: Text.AlignHCenter
                        Layout.fillWidth: true
                    }
                }

                Rectangle {
                    visible: Theme.settingsStyle !== "cloud"
                    Layout.fillWidth: true
                    Layout.rightMargin: Theme.settingsSidebarPadding + 10
                    height: 1
                    color: Theme.border
                }

                // Scrollable page selection list
                ScrollView {
                    id: tabsScroll
                    clip: true
                    contentWidth: availableWidth
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    ScrollBar.vertical: StyledScrollBar {
                        scrollView: tabsScroll
                    }

                    ColumnLayout {
                        id: tabsColumn
                        width: tabsScroll.availableWidth
                        spacing: Theme.settingsNavSpacing

                        property int activeIndex: 3

                        function selectTab(index) {
                            activeIndex = index;
                            pagesStack.currentIndex = index;
                            rootOptionsPanel.resetPathChangesCheckbox();
                            if (index === 2 && nvrSettingsPanel && typeof nvrSettingsPanel.refreshRecorders === "function") {
                                nvrSettingsPanel.refreshRecorders();
                            }
                        }

                        // Back to live view button (visible in BOTH KVision & Cloud themes)
                        Button {
                            id: btnBackToLive
                            Layout.fillWidth: true
                            Layout.rightMargin: Theme.settingsSidebarPadding + 10
                            Layout.bottomMargin: 8
                            height: Theme.settingsNavItemHeight
                            implicitHeight: Theme.settingsNavItemHeight
                            padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                            background: Rectangle {
                                color: btnBackToLive.hovered
                                    ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel)
                                    : "transparent"
                                radius: Theme.radiusMd
                            }

                            contentItem: Item {
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 12
                                anchors.rightMargin: 10
                                spacing: 12

                                Image {
                                Layout.alignment: Qt.AlignVCenter
                                Layout.preferredWidth: Theme.settingsStyle === "cloud" ? 16 : 14
                                    Layout.preferredHeight: Theme.settingsStyle === "cloud" ? 16 : 14
                                    sourceSize: Qt.size(width * 2, height * 2)
                                    smooth: true
                                    mipmap: true
                                    fillMode: Image.PreserveAspectFit
                                    source: {
                                        var c = Theme.svg(btnBackToLive.hovered ? Theme.textPrimary : Theme.textMuted);
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><polyline points='15 18 9 12 15 6'/></svg>";
                                    }
                                }

                                Text {
                                    text: qsTr("LNG_01130")
                                    color: btnBackToLive.hovered ? Theme.textPrimary : Theme.textMuted
                                    font.pixelSize: Theme.settingsNavFontSize
                                    font.weight: Font.Normal
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                verticalAlignment: Text.AlignVCenter
                                Layout.alignment: Qt.AlignVCenter
                                }
                            }
                        }


                            onClicked: {
                                if (typeof optionsWindow !== "undefined" && optionsWindow) {
                                    optionsWindow.close();
                                }
                            }
                        }

                        // Viewport Page Button (hidden legacy tab)
                    Button {
                        id: btnViewport
                        visible: false
                        Layout.fillWidth: true
                        Layout.rightMargin: tabsColumn.activeIndex === 0 ? 0 : (Theme.settingsSidebarPadding + 10)
                        height: Theme.settingsNavItemHeight
                        implicitHeight: Theme.settingsNavItemHeight
                        padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                        background: Rectangle {
                            color: tabsColumn.activeIndex === 0
                                ? (Theme.settingsStyle === "cloud" ? Theme.bgSelected : Theme.bgSurface)
                                : (btnViewport.hovered ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel) : "transparent")
                            radius: Theme.radiusMd

                            Rectangle {
                                anchors.left: parent.left
                                width: Theme.settingsNavIndicatorWidth
                                height: parent.height
                                color: Theme.accent
                                visible: Theme.settingsStyle !== "cloud" && tabsColumn.activeIndex === 0
                            }
                        }

                        contentItem: Item {
                            RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: tabsColumn.activeIndex === 0 ? (Theme.settingsSidebarPadding + 14) : 10
                            spacing: 12

                            Item {
                                Layout.alignment: Qt.AlignVCenter
                                implicitWidth: Theme.settingsStyle === "cloud" ? 16 : 14
                                implicitHeight: Theme.settingsStyle === "cloud" ? 16 : 14

                                Image {
                                    id: imgViewport
                                    source: "qrc:/images/menu-viewport.svg"
                                    anchors.fill: parent
                                    fillMode: Image.PreserveAspectFit
                                    sourceSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                    smooth: true
                                    mipmap: true
                                    layer.enabled: true
                                    layer.textureSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                }

                                ColorOverlay {
                                    anchors.fill: imgViewport
                                    source: imgViewport
                                    color: Theme.settingsStyle === "cloud"
                                        ? ((tabsColumn.activeIndex === 0 || btnViewport.hovered) ? Theme.textPrimary : Theme.textMuted)
                                        : (tabsColumn.activeIndex === 0 ? Theme.accent : (btnViewport.hovered ? Theme.iconHover : Theme.textMuted))
                                    cached: true
                                }
                            }

                            Text {
                                text: qsTr("LNG_00316").arg(rootOptionsPanel.currentViewportIndex >= 0 ? qsTr("LNG_00315").arg(rootOptionsPanel.currentViewportIndex + 1) : "")
                                color: Theme.settingsStyle === "cloud"
                                    ? ((tabsColumn.activeIndex === 0 || btnViewport.hovered) ? Theme.textPrimary : Theme.textMuted)
                                    : (tabsColumn.activeIndex === 0 ? Theme.accent : (btnViewport.hovered ? Theme.textPrimary : Theme.textMuted))
                                font {
                                    pixelSize: Theme.settingsNavFontSize
                                    weight: tabsColumn.activeIndex === 0 ? Font.DemiBold : Font.Normal
                                }
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                        }


                        onClicked: tabsColumn.selectTab(0)
                    }

                        // Recorders Page Button
                    Button {
                        id: btnRecorders
                        Layout.fillWidth: true
                        Layout.rightMargin: tabsColumn.activeIndex === 2 ? 0 : (Theme.settingsSidebarPadding + 10)
                        height: Theme.settingsNavItemHeight
                        implicitHeight: Theme.settingsNavItemHeight
                        padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                        background: Rectangle {
                            color: tabsColumn.activeIndex === 2
                                ? (Theme.settingsStyle === "cloud" ? Theme.bgSelected : Theme.bgSurface)
                                : (btnRecorders.hovered ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel) : "transparent")
                            radius: Theme.radiusMd

                            Rectangle {
                                anchors.left: parent.left
                                width: Theme.settingsNavIndicatorWidth
                                height: parent.height
                                color: Theme.accent
                                visible: Theme.settingsStyle !== "cloud" && tabsColumn.activeIndex === 2
                            }
                        }

                        contentItem: Item {
                            RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: tabsColumn.activeIndex === 2 ? (Theme.settingsSidebarPadding + 14) : 10
                            spacing: 12

                            Item {
                                Layout.alignment: Qt.AlignVCenter
                                implicitWidth: Theme.settingsStyle === "cloud" ? 16 : 14
                                implicitHeight: Theme.settingsStyle === "cloud" ? 16 : 14

                                Image {
                                    id: imgRecorders
                                    source: "qrc:/images/menu-recorders.svg"
                                    anchors.fill: parent
                                    fillMode: Image.PreserveAspectFit
                                    sourceSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                    smooth: true
                                    mipmap: true
                                    layer.enabled: true
                                    layer.textureSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                }

                                ColorOverlay {
                                    anchors.fill: imgRecorders
                                    source: imgRecorders
                                    color: Theme.settingsStyle === "cloud"
                                        ? ((tabsColumn.activeIndex === 2 || btnRecorders.hovered) ? Theme.textPrimary : Theme.textMuted)
                                        : (tabsColumn.activeIndex === 2 ? Theme.accent : (btnRecorders.hovered ? Theme.iconHover : Theme.textMuted))
                                    cached: true
                                }
                            }

                            Text {
                                text: qsTr("LNG_00313")
                                color: Theme.settingsStyle === "cloud"
                                    ? ((tabsColumn.activeIndex === 2 || btnRecorders.hovered) ? Theme.textPrimary : Theme.textMuted)
                                    : (tabsColumn.activeIndex === 2 ? Theme.accent : (btnRecorders.hovered ? Theme.textPrimary : Theme.textMuted))
                                font {
                                    pixelSize: Theme.settingsNavFontSize
                                    weight: tabsColumn.activeIndex === 2 ? Font.DemiBold : Font.Normal
                                }
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                        }


                        onClicked: tabsColumn.selectTab(2)
                    }

                        // Presets / Layouts Page Button
                    Button {
                        id: btnPresets
                        Layout.fillWidth: true
                        Layout.rightMargin: tabsColumn.activeIndex === 3 ? 0 : (Theme.settingsSidebarPadding + 10)
                        height: Theme.settingsNavItemHeight
                        implicitHeight: Theme.settingsNavItemHeight
                        padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                        background: Rectangle {
                            color: tabsColumn.activeIndex === 3
                                ? (Theme.settingsStyle === "cloud" ? Theme.bgSelected : Theme.bgSurface)
                                : (btnPresets.hovered ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel) : "transparent")
                            radius: Theme.radiusMd

                            Rectangle {
                                anchors.left: parent.left
                                width: Theme.settingsNavIndicatorWidth
                                height: parent.height
                                color: Theme.accent
                                visible: Theme.settingsStyle !== "cloud" && tabsColumn.activeIndex === 3
                            }
                        }

                        contentItem: Item {
                            RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: tabsColumn.activeIndex === 3 ? (Theme.settingsSidebarPadding + 14) : 10
                            spacing: 12

                            Item {
                                Layout.alignment: Qt.AlignVCenter
                                implicitWidth: Theme.settingsStyle === "cloud" ? 16 : 14
                                implicitHeight: Theme.settingsStyle === "cloud" ? 16 : 14

                                Image {
                                    id: imgPresets
                                    source: "qrc:/images/menu-presets.svg"
                                    anchors.fill: parent
                                    fillMode: Image.PreserveAspectFit
                                    sourceSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                    smooth: true
                                    mipmap: true
                                    layer.enabled: true
                                    layer.textureSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                }

                                ColorOverlay {
                                    anchors.fill: imgPresets
                                    source: imgPresets
                                    color: Theme.settingsStyle === "cloud"
                                        ? ((tabsColumn.activeIndex === 3 || btnPresets.hovered) ? Theme.textPrimary : Theme.textMuted)
                                        : (tabsColumn.activeIndex === 3 ? Theme.accent : (btnPresets.hovered ? Theme.iconHover : Theme.textMuted))
                                    cached: true
                                }
                            }

                            Text {
                                text: qsTr("LNG_00312")
                                color: Theme.settingsStyle === "cloud"
                                    ? ((tabsColumn.activeIndex === 3 || btnPresets.hovered) ? Theme.textPrimary : Theme.textMuted)
                                    : (tabsColumn.activeIndex === 3 ? Theme.accent : (btnPresets.hovered ? Theme.textPrimary : Theme.textMuted))
                                font {
                                    pixelSize: Theme.settingsNavFontSize
                                    weight: tabsColumn.activeIndex === 3 ? Font.DemiBold : Font.Normal
                                }
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                        }


                        onClicked: tabsColumn.selectTab(3)
                    }

                        // View / Layout Groups Button (indented in KVision, flush-left in Cloud)
                    Button {
                        id: btnViewGroups
                        Layout.fillWidth: true
                        Layout.rightMargin: tabsColumn.activeIndex === 4 ? 0 : (Theme.settingsSidebarPadding + 10)
                        Layout.leftMargin: Theme.settingsStyle === "cloud" ? 0 : 14
                        height: Theme.settingsStyle === "cloud" ? Theme.settingsNavItemHeight : Theme.settingsNavSubItemHeight
                        implicitHeight: Theme.settingsStyle === "cloud" ? Theme.settingsNavItemHeight : Theme.settingsNavSubItemHeight
                        padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                        background: Rectangle {
                            color: tabsColumn.activeIndex === 4
                                ? (Theme.settingsStyle === "cloud" ? Theme.bgSelected : Theme.bgSurface)
                                : (btnViewGroups.hovered ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel) : "transparent")
                            radius: Theme.radiusMd

                            Rectangle {
                                anchors.left: parent.left
                                width: Theme.settingsNavIndicatorWidth
                                height: parent.height
                                color: Theme.accent
                                visible: Theme.settingsStyle !== "cloud" && tabsColumn.activeIndex === 4
                            }
                        }

                        contentItem: Item {
                            RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Theme.settingsStyle === "cloud" ? 12 : 10
                            anchors.rightMargin: tabsColumn.activeIndex === 4 ? (Theme.settingsSidebarPadding + 14) : 10
                            spacing: Theme.settingsStyle === "cloud" ? 12 : 10

                            Item {
                                Layout.alignment: Qt.AlignVCenter
                                implicitWidth: Theme.settingsStyle === "cloud" ? 16 : 13
                                implicitHeight: Theme.settingsStyle === "cloud" ? 16 : 13

                                Image {
                                    id: imgViewGroups
                                    source: "qrc:/images/menu-groups.svg"
                                    anchors.fill: parent
                                    fillMode: Image.PreserveAspectFit
                                    sourceSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                    smooth: true
                                    mipmap: true
                                    layer.enabled: true
                                    layer.textureSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                }

                                ColorOverlay {
                                    anchors.fill: imgViewGroups
                                    source: imgViewGroups
                                    color: Theme.settingsStyle === "cloud"
                                        ? ((tabsColumn.activeIndex === 4 || btnViewGroups.hovered) ? Theme.textPrimary : Theme.textMuted)
                                        : (tabsColumn.activeIndex === 4 ? Theme.accent : (btnViewGroups.hovered ? Theme.iconHover : Theme.textMuted))
                                    cached: true
                                }
                            }

                            Text {
                                text: qsTr("LNG_00600")
                                color: Theme.settingsStyle === "cloud"
                                    ? ((tabsColumn.activeIndex === 4 || btnViewGroups.hovered) ? Theme.textPrimary : Theme.textMuted)
                                    : (tabsColumn.activeIndex === 4 ? Theme.accent : (btnViewGroups.hovered ? Theme.textPrimary : Theme.textMuted))
                                font {
                                    pixelSize: Theme.settingsNavSubFontSize
                                    weight: tabsColumn.activeIndex === 4 ? Font.DemiBold : Font.Normal
                                }
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                        }


                        onClicked: tabsColumn.selectTab(4)
                    }

                        // Layout Tools Page Button (visible in Cloud menu layout, matching cloudit24)
                    Button {
                        id: btnTools
                        visible: Theme.settingsStyle === "cloud"
                        Layout.fillWidth: true
                        Layout.rightMargin: tabsColumn.activeIndex === 1 ? 0 : (Theme.settingsSidebarPadding + 10)
                        height: Theme.settingsNavItemHeight
                        implicitHeight: Theme.settingsNavItemHeight
                        padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                        background: Rectangle {
                            color: tabsColumn.activeIndex === 1
                                ? (Theme.settingsStyle === "cloud" ? Theme.bgSelected : Theme.bgSurface)
                                : (btnTools.hovered ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel) : "transparent")
                            radius: Theme.radiusMd

                            Rectangle {
                                anchors.left: parent.left
                                width: Theme.settingsNavIndicatorWidth
                                height: parent.height
                                color: Theme.accent
                                visible: Theme.settingsStyle !== "cloud" && tabsColumn.activeIndex === 1
                            }
                        }

                        contentItem: Item {
                            RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: tabsColumn.activeIndex === 1 ? (Theme.settingsSidebarPadding + 14) : 10
                            spacing: 12

                            Item {
                                Layout.alignment: Qt.AlignVCenter
                                implicitWidth: Theme.settingsStyle === "cloud" ? 16 : 14
                                implicitHeight: Theme.settingsStyle === "cloud" ? 16 : 14

                                Image {
                                    id: imgTools
                                    source: "qrc:/images/menu-tools.svg"
                                    anchors.fill: parent
                                    fillMode: Image.PreserveAspectFit
                                    sourceSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                    smooth: true
                                    mipmap: true
                                    layer.enabled: true
                                    layer.textureSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                }

                                ColorOverlay {
                                    anchors.fill: imgTools
                                    source: imgTools
                                    color: Theme.settingsStyle === "cloud"
                                        ? ((tabsColumn.activeIndex === 1 || btnTools.hovered) ? Theme.textPrimary : Theme.textMuted)
                                        : (tabsColumn.activeIndex === 1 ? Theme.accent : (btnTools.hovered ? Theme.iconHover : Theme.textMuted))
                                    cached: true
                                }
                            }

                            Text {
                                text: qsTr("LNG_01125")
                                color: Theme.settingsStyle === "cloud"
                                    ? ((tabsColumn.activeIndex === 1 || btnTools.hovered) ? Theme.textPrimary : Theme.textMuted)
                                    : (tabsColumn.activeIndex === 1 ? Theme.accent : (btnTools.hovered ? Theme.textPrimary : Theme.textMuted))
                                font {
                                    pixelSize: Theme.settingsNavFontSize
                                    weight: tabsColumn.activeIndex === 1 ? Font.DemiBold : Font.Normal
                                }
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                        }


                        onClicked: tabsColumn.selectTab(1)
                    }

                        // General Settings Page Button
                    Button {
                        id: btnSettings
                        Layout.fillWidth: true
                        Layout.rightMargin: tabsColumn.activeIndex === 5 ? 0 : (Theme.settingsSidebarPadding + 10)
                        height: Theme.settingsNavItemHeight
                        implicitHeight: Theme.settingsNavItemHeight
                        padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                        background: Rectangle {
                            color: tabsColumn.activeIndex === 5
                                ? (Theme.settingsStyle === "cloud" ? Theme.bgSelected : Theme.bgSurface)
                                : (btnSettings.hovered ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel) : "transparent")
                            radius: Theme.radiusMd

                            Rectangle {
                                anchors.left: parent.left
                                width: Theme.settingsNavIndicatorWidth
                                height: parent.height
                                color: Theme.accent
                                visible: Theme.settingsStyle !== "cloud" && tabsColumn.activeIndex === 5
                            }
                        }

                        contentItem: Item {
                            RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: tabsColumn.activeIndex === 5 ? (Theme.settingsSidebarPadding + 14) : 10
                            spacing: 12

                            Item {
                                Layout.alignment: Qt.AlignVCenter
                                implicitWidth: Theme.settingsStyle === "cloud" ? 16 : 14
                                implicitHeight: Theme.settingsStyle === "cloud" ? 16 : 14

                                Image {
                                    id: imgSettings
                                    source: "qrc:/images/menu-settings.svg"
                                    anchors.fill: parent
                                    fillMode: Image.PreserveAspectFit
                                    sourceSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                    smooth: true
                                    mipmap: true
                                    layer.enabled: true
                                    layer.textureSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                }

                                ColorOverlay {
                                    anchors.fill: imgSettings
                                    source: imgSettings
                                    color: Theme.settingsStyle === "cloud"
                                        ? ((tabsColumn.activeIndex === 5 || btnSettings.hovered) ? Theme.textPrimary : Theme.textMuted)
                                        : (tabsColumn.activeIndex === 5 ? Theme.accent : (btnSettings.hovered ? Theme.iconHover : Theme.textMuted))
                                    cached: true
                                }
                            }

                            Text {
                                text: qsTr("LNG_00311")
                                color: Theme.settingsStyle === "cloud"
                                    ? ((tabsColumn.activeIndex === 5 || btnSettings.hovered) ? Theme.textPrimary : Theme.textMuted)
                                    : (tabsColumn.activeIndex === 5 ? Theme.accent : (btnSettings.hovered ? Theme.textPrimary : Theme.textMuted))
                                font {
                                    pixelSize: Theme.settingsNavFontSize
                                    weight: tabsColumn.activeIndex === 5 ? Font.DemiBold : Font.Normal
                                }
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                        }


                        onClicked: tabsColumn.selectTab(5)
                    }

                        // User Interface Button (indented in KVision, flush-left in Cloud)
                    Button {
                        id: btnUiSettings
                        Layout.fillWidth: true
                        Layout.rightMargin: tabsColumn.activeIndex === 6 ? 0 : (Theme.settingsSidebarPadding + 10)
                        Layout.leftMargin: Theme.settingsStyle === "cloud" ? 0 : 14
                        height: Theme.settingsStyle === "cloud" ? Theme.settingsNavItemHeight : Theme.settingsNavSubItemHeight
                        implicitHeight: Theme.settingsStyle === "cloud" ? Theme.settingsNavItemHeight : Theme.settingsNavSubItemHeight
                        padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                        background: Rectangle {
                            color: tabsColumn.activeIndex === 6
                                ? (Theme.settingsStyle === "cloud" ? Theme.bgSelected : Theme.bgSurface)
                                : (btnUiSettings.hovered ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel) : "transparent")
                            radius: Theme.radiusMd

                            Rectangle {
                                anchors.left: parent.left
                                width: Theme.settingsNavIndicatorWidth
                                height: parent.height
                                color: Theme.accent
                                visible: Theme.settingsStyle !== "cloud" && tabsColumn.activeIndex === 6
                            }
                        }

                        contentItem: Item {
                            RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Theme.settingsStyle === "cloud" ? 12 : 10
                            anchors.rightMargin: tabsColumn.activeIndex === 6 ? (Theme.settingsSidebarPadding + 14) : 10
                            spacing: Theme.settingsStyle === "cloud" ? 12 : 10

                            Item {
                                Layout.alignment: Qt.AlignVCenter
                                implicitWidth: Theme.settingsStyle === "cloud" ? 16 : 13
                                implicitHeight: Theme.settingsStyle === "cloud" ? 16 : 13

                                Image {
                                    id: imgUiSettings
                                    source: "qrc:/images/menu-ui.svg"
                                    anchors.fill: parent
                                    fillMode: Image.PreserveAspectFit
                                    sourceSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                    smooth: true
                                    mipmap: true
                                    layer.enabled: true
                                    layer.textureSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                }

                                ColorOverlay {
                                    anchors.fill: imgUiSettings
                                    source: imgUiSettings
                                    color: Theme.settingsStyle === "cloud"
                                        ? ((tabsColumn.activeIndex === 6 || btnUiSettings.hovered) ? Theme.textPrimary : Theme.textMuted)
                                        : (tabsColumn.activeIndex === 6 ? Theme.accent : (btnUiSettings.hovered ? Theme.iconHover : Theme.textMuted))
                                    cached: true
                                }
                            }

                            Text {
                                text: qsTr("LNG_00653")
                                color: Theme.settingsStyle === "cloud"
                                    ? ((tabsColumn.activeIndex === 6 || btnUiSettings.hovered) ? Theme.textPrimary : Theme.textMuted)
                                    : (tabsColumn.activeIndex === 6 ? Theme.accent : (btnUiSettings.hovered ? Theme.textPrimary : Theme.textMuted))
                                font {
                                    pixelSize: Theme.settingsNavSubFontSize
                                    weight: tabsColumn.activeIndex === 6 ? Font.DemiBold : Font.Normal
                                }
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                        }


                        onClicked: tabsColumn.selectTab(6)
                    }

                        // Color Themes Button (nested in KVision, flush-left in Cloud)
                    Button {
                        id: btnColorThemes
                        Layout.fillWidth: true
                        Layout.rightMargin: tabsColumn.activeIndex === 12 ? 0 : (Theme.settingsSidebarPadding + 10)
                        Layout.leftMargin: Theme.settingsStyle === "cloud" ? 0 : 28
                        Layout.topMargin: Theme.settingsStyle === "cloud" ? 0 : -3
                        height: Theme.settingsStyle === "cloud" ? Theme.settingsNavItemHeight : Theme.settingsNavNestedItemHeight
                        implicitHeight: Theme.settingsStyle === "cloud" ? Theme.settingsNavItemHeight : Theme.settingsNavNestedItemHeight
                        padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                        background: Rectangle {
                            color: tabsColumn.activeIndex === 12
                                ? (Theme.settingsStyle === "cloud" ? Theme.bgSelected : Theme.bgSurface)
                                : (btnColorThemes.hovered ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel) : "transparent")
                            radius: Theme.radiusMd

                            Rectangle {
                                anchors.left: parent.left
                                width: Theme.settingsNavIndicatorWidth
                                height: parent.height
                                color: Theme.accent
                                visible: Theme.settingsStyle !== "cloud" && tabsColumn.activeIndex === 12
                            }
                        }

                        contentItem: Item {
                            RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Theme.settingsStyle === "cloud" ? 12 : 10
                            anchors.rightMargin: tabsColumn.activeIndex === 12 ? (Theme.settingsSidebarPadding + 14) : 10
                            spacing: Theme.settingsStyle === "cloud" ? 12 : 8

                            Image {
                                Layout.alignment: Qt.AlignVCenter
                                Layout.preferredWidth: Theme.settingsStyle === "cloud" ? 16 : 12
                                Layout.preferredHeight: Theme.settingsStyle === "cloud" ? 16 : 12
                                sourceSize: Qt.size(width * 2, height * 2)
                                smooth: true
                                mipmap: true
                                fillMode: Image.PreserveAspectFit
                                source: {
                                    var c = Theme.svg(Theme.settingsStyle === "cloud"
                                        ? ((tabsColumn.activeIndex === 12 || btnColorThemes.hovered) ? Theme.textPrimary : Theme.textMuted)
                                        : (tabsColumn.activeIndex === 12 ? Theme.iconAccent : (btnColorThemes.hovered ? Theme.iconHover : Theme.iconMuted)));
                                    return "data:image/svg+xml;utf8," +
                                           "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>" +
                                           "<circle cx='13.5' cy='6.5' r='1.5' fill='" + c + "'/><circle cx='17.5' cy='10.5' r='1.5' fill='" + c + "'/><circle cx='8.5' cy='7.5' r='1.5' fill='" + c + "'/><circle cx='6.5' cy='12.5' r='1.5' fill='" + c + "'/><path d='M12 2C6.5 2 2 6.5 2 12s4.5 10 10 10c.93 0 1.65-.75 1.65-1.69 0-.44-.18-.84-.44-1.13-.29-.29-.44-.65-.44-1.13a1.64 1.64 0 0 1 1.67-1.67h2c3.05 0 5.55-2.5 5.55-5.55C21.97 6.01 17.46 2 12 2z'/></svg>";
                                }
                            }

                            Text {
                                text: qsTr("LNG_01109")
                                color: Theme.settingsStyle === "cloud"
                                    ? ((tabsColumn.activeIndex === 12 || btnColorThemes.hovered) ? Theme.textPrimary : Theme.textMuted)
                                    : (tabsColumn.activeIndex === 12 ? Theme.accent : (btnColorThemes.hovered ? Theme.textPrimary : Theme.textMuted))
                                font {
                                    pixelSize: Theme.settingsNavSubFontSize
                                    weight: tabsColumn.activeIndex === 12 ? Font.DemiBold : Font.Normal
                                }
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                        }


                        onClicked: tabsColumn.selectTab(12)
                    }

                        // Decoding & Quality Button (indented in KVision, flush-left in Cloud)
                    Button {
                        id: btnDecodingSettings
                        Layout.fillWidth: true
                        Layout.rightMargin: tabsColumn.activeIndex === 9 ? 0 : (Theme.settingsSidebarPadding + 10)
                        Layout.leftMargin: Theme.settingsStyle === "cloud" ? 0 : 14
                        height: Theme.settingsStyle === "cloud" ? Theme.settingsNavItemHeight : Theme.settingsNavSubItemHeight
                        implicitHeight: Theme.settingsStyle === "cloud" ? Theme.settingsNavItemHeight : Theme.settingsNavSubItemHeight
                        padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                        background: Rectangle {
                            color: tabsColumn.activeIndex === 9
                                ? (Theme.settingsStyle === "cloud" ? Theme.bgSelected : Theme.bgSurface)
                                : (btnDecodingSettings.hovered ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel) : "transparent")
                            radius: Theme.radiusMd

                            Rectangle {
                                anchors.left: parent.left
                                width: Theme.settingsNavIndicatorWidth
                                height: parent.height
                                color: Theme.accent
                                visible: Theme.settingsStyle !== "cloud" && tabsColumn.activeIndex === 9
                            }
                        }

                        contentItem: Item {
                            RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Theme.settingsStyle === "cloud" ? 12 : 10
                            anchors.rightMargin: tabsColumn.activeIndex === 9 ? (Theme.settingsSidebarPadding + 14) : 10
                            spacing: Theme.settingsStyle === "cloud" ? 12 : 10

                            Image {
                                Layout.alignment: Qt.AlignVCenter
                                Layout.preferredWidth: Theme.settingsStyle === "cloud" ? 16 : 13
                                Layout.preferredHeight: Theme.settingsStyle === "cloud" ? 16 : 13
                                sourceSize: Qt.size(width * 2, height * 2)
                                smooth: true
                                mipmap: true
                                fillMode: Image.PreserveAspectFit
                                source: {
                                    var c = Theme.svg(Theme.settingsStyle === "cloud"
                                        ? ((tabsColumn.activeIndex === 9 || btnDecodingSettings.hovered) ? Theme.textPrimary : Theme.textMuted)
                                        : (tabsColumn.activeIndex === 9 ? Theme.iconAccent : (btnDecodingSettings.hovered ? Theme.iconHover : Theme.iconMuted)));
                                    return "data:image/svg+xml;utf8," +
                                           "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>" +
                                           "<rect x='3' y='6' width='18' height='11' rx='2'/><circle cx='9.5' cy='11.5' r='2.5'/><circle cx='16.5' cy='11.5' r='1.5'/><path d='M7 17v2h4v-2'/></svg>";
                                }
                            }

                            Text {
                                text: qsTr("LNG_00889")
                                color: Theme.settingsStyle === "cloud"
                                    ? ((tabsColumn.activeIndex === 9 || btnDecodingSettings.hovered) ? Theme.textPrimary : Theme.textMuted)
                                    : (tabsColumn.activeIndex === 9 ? Theme.accent : (btnDecodingSettings.hovered ? Theme.textPrimary : Theme.textMuted))
                                font {
                                    pixelSize: Theme.settingsNavSubFontSize
                                    weight: tabsColumn.activeIndex === 9 ? Font.DemiBold : Font.Normal
                                }
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                        }


                        onClicked: tabsColumn.selectTab(9)
                    }

                        // Remote Control Button (indented in KVision, flush-left in Cloud)
                    Button {
                        id: btnRemoteControl
                        Layout.fillWidth: true
                        Layout.rightMargin: tabsColumn.activeIndex === 10 ? 0 : (Theme.settingsSidebarPadding + 10)
                        Layout.leftMargin: Theme.settingsStyle === "cloud" ? 0 : 14
                        height: Theme.settingsStyle === "cloud" ? Theme.settingsNavItemHeight : Theme.settingsNavSubItemHeight
                        implicitHeight: Theme.settingsStyle === "cloud" ? Theme.settingsNavItemHeight : Theme.settingsNavSubItemHeight
                        padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                        background: Rectangle {
                            color: tabsColumn.activeIndex === 10
                                ? (Theme.settingsStyle === "cloud" ? Theme.bgSelected : Theme.bgSurface)
                                : (btnRemoteControl.hovered ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel) : "transparent")
                            radius: Theme.radiusMd

                            Rectangle {
                                anchors.left: parent.left
                                width: Theme.settingsNavIndicatorWidth
                                height: parent.height
                                color: Theme.accent
                                visible: Theme.settingsStyle !== "cloud" && tabsColumn.activeIndex === 10
                            }
                        }

                        contentItem: Item {
                            RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Theme.settingsStyle === "cloud" ? 12 : 10
                            anchors.rightMargin: tabsColumn.activeIndex === 10 ? (Theme.settingsSidebarPadding + 14) : 10
                            spacing: Theme.settingsStyle === "cloud" ? 12 : 10

                            Image {
                                Layout.alignment: Qt.AlignVCenter
                                Layout.preferredWidth: Theme.settingsStyle === "cloud" ? 16 : 13
                                Layout.preferredHeight: Theme.settingsStyle === "cloud" ? 16 : 13
                                sourceSize: Qt.size(width * 2, height * 2)
                                smooth: true
                                mipmap: true
                                fillMode: Image.PreserveAspectFit
                                source: {
                                    var c = Theme.svg(Theme.settingsStyle === "cloud"
                                        ? ((tabsColumn.activeIndex === 10 || btnRemoteControl.hovered) ? Theme.textPrimary : Theme.textMuted)
                                        : (tabsColumn.activeIndex === 10 ? Theme.iconAccent : (btnRemoteControl.hovered ? Theme.iconHover : Theme.iconMuted)));
                                    return "data:image/svg+xml;utf8," +
                                           "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>" +
                                           "<circle cx='12' cy='12' r='9'/><line x1='3' y1='12' x2='21' y2='12'/><path d='M12 3a14 14 0 0 1 0 18M12 3a14 14 0 0 0 0 18'/></svg>";
                                }
                            }

                            Text {
                                text: qsTr("LNG_00890")
                                color: Theme.settingsStyle === "cloud"
                                    ? ((tabsColumn.activeIndex === 10 || btnRemoteControl.hovered) ? Theme.textPrimary : Theme.textMuted)
                                    : (tabsColumn.activeIndex === 10 ? Theme.accent : (btnRemoteControl.hovered ? Theme.textPrimary : Theme.textMuted))
                                font {
                                    pixelSize: Theme.settingsNavSubFontSize
                                    weight: tabsColumn.activeIndex === 10 ? Font.DemiBold : Font.Normal
                                }
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }

                            Image {
                                Layout.preferredWidth: 15
                                Layout.preferredHeight: 15
                                sourceSize: Qt.size(30, 30)
                                smooth: true
                                mipmap: true
                                fillMode: Image.PreserveAspectFit
                                visible: Theme.settingsStyle === "cloud" && RemoteControl.running
                                source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.ok) + "' stroke-width='2.6' stroke-linecap='round' stroke-linejoin='round'><polyline points='20 6 9 17 4 12'/></svg>"
                            }

                            Rectangle {
                                width: 7
                                height: 7
                                radius: 3.5
                                color: Theme.ok
                                visible: Theme.settingsStyle !== "cloud" && RemoteControl.running
                            }
                        }
                        }


                        onClicked: tabsColumn.selectTab(10)
                    }

                        // Import / Export Settings Page Button
                    Button {
                        id: btnImportExport
                        Layout.fillWidth: true
                        Layout.rightMargin: tabsColumn.activeIndex === 7 ? 0 : (Theme.settingsSidebarPadding + 10)
                        height: Theme.settingsNavItemHeight
                        implicitHeight: Theme.settingsNavItemHeight
                        padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                        background: Rectangle {
                            color: tabsColumn.activeIndex === 7
                                ? (Theme.settingsStyle === "cloud" ? Theme.bgSelected : Theme.bgSurface)
                                : (btnImportExport.hovered ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel) : "transparent")
                            radius: Theme.radiusMd

                            Rectangle {
                                anchors.left: parent.left
                                width: Theme.settingsNavIndicatorWidth
                                height: parent.height
                                color: Theme.accent
                                visible: Theme.settingsStyle !== "cloud" && tabsColumn.activeIndex === 7
                            }
                        }

                        contentItem: Item {
                            RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: tabsColumn.activeIndex === 7 ? (Theme.settingsSidebarPadding + 14) : 10
                            spacing: 12

                            Item {
                                Layout.alignment: Qt.AlignVCenter
                                implicitWidth: Theme.settingsStyle === "cloud" ? 16 : 14
                                implicitHeight: Theme.settingsStyle === "cloud" ? 16 : 14

                                Image {
                                    id: imgImportExport
                                    source: "qrc:/images/menu-backup.svg"
                                    anchors.fill: parent
                                    fillMode: Image.PreserveAspectFit
                                    sourceSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                    smooth: true
                                    mipmap: true
                                    layer.enabled: true
                                    layer.textureSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                }

                                ColorOverlay {
                                    anchors.fill: imgImportExport
                                    source: imgImportExport
                                    color: Theme.settingsStyle === "cloud"
                                        ? ((tabsColumn.activeIndex === 7 || btnImportExport.hovered) ? Theme.textPrimary : Theme.textMuted)
                                        : (tabsColumn.activeIndex === 7 ? Theme.accent : (btnImportExport.hovered ? Theme.iconHover : Theme.textMuted))
                                    cached: true
                                }
                            }

                            Text {
                                text: qsTr("LNG_00551")
                                color: Theme.settingsStyle === "cloud"
                                    ? ((tabsColumn.activeIndex === 7 || btnImportExport.hovered) ? Theme.textPrimary : Theme.textMuted)
                                    : (tabsColumn.activeIndex === 7 ? Theme.accent : (btnImportExport.hovered ? Theme.textPrimary : Theme.textMuted))
                                font {
                                    pixelSize: Theme.settingsNavFontSize
                                    weight: tabsColumn.activeIndex === 7 ? Font.DemiBold : Font.Normal
                                }
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                        }


                        onClicked: tabsColumn.selectTab(7)
                    }

                        // Changelog Page Button
                    Button {
                        id: btnChangelog
                        Layout.fillWidth: true
                        Layout.rightMargin: tabsColumn.activeIndex === 8 ? 0 : (Theme.settingsSidebarPadding + 10)
                        height: Theme.settingsNavItemHeight
                        implicitHeight: Theme.settingsNavItemHeight
                        padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                        background: Rectangle {
                            color: tabsColumn.activeIndex === 8
                                ? (Theme.settingsStyle === "cloud" ? Theme.bgSelected : Theme.bgSurface)
                                : (btnChangelog.hovered ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel) : "transparent")
                            radius: Theme.radiusMd

                            Rectangle {
                                anchors.left: parent.left
                                width: Theme.settingsNavIndicatorWidth
                                height: parent.height
                                color: Theme.accent
                                visible: Theme.settingsStyle !== "cloud" && tabsColumn.activeIndex === 8
                            }
                        }

                        contentItem: Item {
                            RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: tabsColumn.activeIndex === 8 ? (Theme.settingsSidebarPadding + 14) : 10
                            spacing: 12

                            Item {
                                Layout.alignment: Qt.AlignVCenter
                                implicitWidth: Theme.settingsStyle === "cloud" ? 16 : 14
                                implicitHeight: Theme.settingsStyle === "cloud" ? 16 : 14

                                Image {
                                    id: imgChangelog
                                    source: "qrc:/images/menu-changelog.svg"
                                    anchors.fill: parent
                                    fillMode: Image.PreserveAspectFit
                                    sourceSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                    smooth: true
                                    mipmap: true
                                    layer.enabled: true
                                    layer.textureSize: Qt.size(Math.max(1, Math.round(width * 2)), Math.max(1, Math.round(height * 2)))
                                }

                                ColorOverlay {
                                    anchors.fill: imgChangelog
                                    source: imgChangelog
                                    color: Theme.settingsStyle === "cloud"
                                        ? ((tabsColumn.activeIndex === 8 || btnChangelog.hovered) ? Theme.textPrimary : Theme.textMuted)
                                        : (tabsColumn.activeIndex === 8 ? Theme.accent : (btnChangelog.hovered ? Theme.iconHover : Theme.textMuted))
                                    cached: true
                                }
                            }

                            Text {
                                text: qsTr("LNG_00310")
                                color: Theme.settingsStyle === "cloud"
                                    ? ((tabsColumn.activeIndex === 8 || btnChangelog.hovered) ? Theme.textPrimary : Theme.textMuted)
                                    : (tabsColumn.activeIndex === 8 ? Theme.accent : (btnChangelog.hovered ? Theme.textPrimary : Theme.textMuted))
                                font {
                                    pixelSize: Theme.settingsNavFontSize
                                    weight: tabsColumn.activeIndex === 8 ? Font.DemiBold : Font.Normal
                                }
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                        }


                        onClicked: tabsColumn.selectTab(8)
                    }

                        // About Page Button
                    Button {
                        id: btnAbout
                        Layout.fillWidth: true
                        Layout.rightMargin: tabsColumn.activeIndex === 11 ? 0 : (Theme.settingsSidebarPadding + 10)
                        height: Theme.settingsNavItemHeight
                        implicitHeight: Theme.settingsNavItemHeight
                        padding: 0
                            topPadding: 0
                            bottomPadding: 0
                            leftPadding: 0
                            rightPadding: 0
                            hoverEnabled: true

                        background: Rectangle {
                            color: tabsColumn.activeIndex === 11
                                ? (Theme.settingsStyle === "cloud" ? Theme.bgSelected : Theme.bgSurface)
                                : (btnAbout.hovered ? (Theme.settingsStyle === "cloud" ? Theme.bgHover : Theme.bgPanel) : "transparent")
                            radius: Theme.radiusMd

                            Rectangle {
                                anchors.left: parent.left
                                width: Theme.settingsNavIndicatorWidth
                                height: parent.height
                                color: Theme.accent
                                visible: Theme.settingsStyle !== "cloud" && tabsColumn.activeIndex === 11
                            }
                        }

                        contentItem: Item {
                            RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: tabsColumn.activeIndex === 11 ? (Theme.settingsSidebarPadding + 14) : 10
                            spacing: 12

                            Image {
                                Layout.alignment: Qt.AlignVCenter
                                Layout.preferredWidth: Theme.settingsStyle === "cloud" ? 16 : 14
                                Layout.preferredHeight: Theme.settingsStyle === "cloud" ? 16 : 14
                                sourceSize: Qt.size(width * 2, height * 2)
                                smooth: true
                                mipmap: true
                                fillMode: Image.PreserveAspectFit
                                source: {
                                    var c = Theme.svg(Theme.settingsStyle === "cloud"
                                        ? ((tabsColumn.activeIndex === 11 || btnAbout.hovered) ? Theme.textPrimary : Theme.textMuted)
                                        : (tabsColumn.activeIndex === 11 ? Theme.iconAccent : (btnAbout.hovered ? Theme.iconHover : Theme.iconMuted)));
                                    return "data:image/svg+xml;utf8," +
                                           "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'>" +
                                           "<circle cx='12' cy='12' r='9'/><line x1='12' y1='11' x2='12' y2='16'/><circle cx='12' cy='8' r='0.5' fill='" + c + "'/></svg>";
                                }
                            }

                            Text {
                                text: qsTr("LNG_01079")
                                color: Theme.settingsStyle === "cloud"
                                    ? ((tabsColumn.activeIndex === 11 || btnAbout.hovered) ? Theme.textPrimary : Theme.textMuted)
                                    : (tabsColumn.activeIndex === 11 ? Theme.accent : (btnAbout.hovered ? Theme.textPrimary : Theme.textMuted))
                                font {
                                    pixelSize: Theme.settingsNavFontSize
                                    weight: tabsColumn.activeIndex === 11 ? Font.DemiBold : Font.Normal
                                }
                                Layout.fillWidth: true
                                elide: Text.ElideRight
                            }
                        }
                        }


                        onClicked: tabsColumn.selectTab(11)
                    }
                    }
                }

                // Cloud sidebar footer: quick Dark/Light toggle
                RowLayout {
                    visible: Theme.settingsStyle === "cloud"
                    Layout.fillWidth: true
                    Layout.rightMargin: Theme.settingsSidebarPadding + 10
                    spacing: 8

                    Text {
                        text: qsTr("LNG_01116")
                        color: Theme.textMuted
                        font.pixelSize: Theme.settingsNavFontSize
                        Layout.fillWidth: true
                    }

                    Button {
                        id: cloudThemeDarkBtn
                        text: qsTr("LNG_01131")
                        Layout.preferredHeight: 34
                        leftPadding: 12
                        rightPadding: 12
                        hoverEnabled: true
                        readonly property bool selected: Theme.currentThemeId === "cloud-dark"

                        contentItem: Text {
                            text: cloudThemeDarkBtn.text
                            color: Theme.textPrimary
                            font.pixelSize: Theme.fontSizeBase
                            font.weight: cloudThemeDarkBtn.selected ? Font.DemiBold : Font.Normal
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: Theme.radiusMd
                            color: cloudThemeDarkBtn.selected ? Theme.bgSelected : (cloudThemeDarkBtn.hovered ? Theme.bgHover : "transparent")
                            border.color: cloudThemeDarkBtn.selected ? Theme.accent : Theme.borderStrong
                            border.width: 1
                        }
                        onClicked: Theme.setTheme("cloud-dark")
                    }

                    Button {
                        id: cloudThemeLightBtn
                        text: qsTr("LNG_01132")
                        Layout.preferredHeight: 34
                        leftPadding: 12
                        rightPadding: 12
                        hoverEnabled: true
                        readonly property bool selected: Theme.currentThemeId === "cloud-light"

                        contentItem: Text {
                            text: cloudThemeLightBtn.text
                            color: Theme.textPrimary
                            font.pixelSize: Theme.fontSizeBase
                            font.weight: cloudThemeLightBtn.selected ? Font.DemiBold : Font.Normal
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: Theme.radiusMd
                            color: cloudThemeLightBtn.selected ? Theme.bgSelected : (cloudThemeLightBtn.hovered ? Theme.bgHover : "transparent")
                            border.color: cloudThemeLightBtn.selected ? Theme.accent : Theme.borderStrong
                            border.width: 1
                        }
                        onClicked: Theme.setTheme("cloud-light")
                    }
                }

                // Classic KVision pulsing update ring
                MouseArea {
                    id: updateArea
                    Layout.fillWidth: true
                    Layout.rightMargin: Theme.settingsSidebarPadding + 10
                    implicitHeight: updateLayout.implicitHeight
                    visible: Theme.settingsStyle !== "cloud" && rootOptionsPanel.hasNewVersion
                    cursorShape: Qt.PointingHandCursor
                    hoverEnabled: true
                    onClicked: {
                        Qt.openUrlExternally(rootOptionsPanel.newVersionUrl)
                    }

                    ColumnLayout {
                        id: updateLayout
                        anchors.fill: parent
                        spacing: 6
                        Layout.alignment: Qt.AlignHCenter

                        Item {
                            implicitWidth: 80
                            implicitHeight: 80
                            Layout.alignment: Qt.AlignHCenter

                            Rectangle {
                                id: glowRing
                                anchors.centerIn: parent
                                width: 32
                                height: 32
                                radius: 16
                                color: "transparent"
                                border.color: Theme.ok
                                border.width: 2.0

                                NumberAnimation on scale {
                                    from: 1.0
                                    to: 2.2
                                    duration: 1600
                                    loops: Animation.Infinite
                                    easing.type: Easing.OutQuad
                                }
                                OpacityAnimator on opacity {
                                    from: 0.8
                                    to: 0.0
                                    duration: 1600
                                    loops: Animation.Infinite
                                    easing.type: Easing.OutQuad
                                }
                            }

                            Rectangle {
                                id: pulsingDot
                                anchors.centerIn: parent
                                width: 32
                                height: 32
                                radius: 16
                                color: Theme.ok

                                SequentialAnimation on opacity {
                                    loops: Animation.Infinite
                                    PropertyAnimation { to: 0.4; duration: 800; easing.type: Easing.InOutQuad }
                                    PropertyAnimation { to: 1.0; duration: 800; easing.type: Easing.InOutQuad }
                                }
                            }
                        }

                        Text {
                            text: qsTr("LNG_00309").arg(rootOptionsPanel.newVersionString)
                            color: updateArea.containsMouse ? Theme.okHover : Theme.ok
                            font.pixelSize: 11
                            font.bold: true
                            horizontalAlignment: Text.AlignHCenter
                            Layout.fillWidth: true
                        }
                    }
                }
            }
        }

        // Right Stack Panel showing selected page
        StackLayout {
            id: pagesStack
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.topMargin: 20
            Layout.bottomMargin: 20
            currentIndex: 3

            onCurrentIndexChanged: {
                rootOptionsPanel.resetPathChangesCheckbox();
                rootOptionsPanel.refreshViewportFillOverridesCount();
                if (currentIndex === 2 && nvrSettingsPanel && typeof nvrSettingsPanel.refreshRecorders === "function") {
                    nvrSettingsPanel.refreshRecorders();
                }
            }

            // PAGE 0: Viewport settings
            ScrollView {
                id: page0ScrollView
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true

                ScrollBar.vertical: StyledScrollBar {
                    id: page0ScrollBar
                    scrollView: page0ScrollView
                }

                ColumnLayout {
                    id: page0Layout
                    x: 24
                    width: page0ScrollView.width - 48
                    spacing: 20

                    Text {
                        text: qsTr("LNG_00308")
                        color: Theme.settingsPageTitleColor
                        font {
                            pixelSize: Theme.settingsPageTitleSize
                            bold: true
                        }
                    }

                    // Placeholder when no viewport is active
                    Text {
                        text: qsTr("LNG_00307")
                        color: Theme.textMuted
                        font {
                            pixelSize: 13
                            italic: true
                        }
                        visible: rootOptionsPanel.currentViewportIndex < 0
                        Layout.fillWidth: true
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 16
                        visible: rootOptionsPanel.currentViewportIndex >= 0

                        Switch {
                            id: configUnlockSwitch
                            text: qsTr("LNG_00306")
                            checked: false
                            palette.highlight: Theme.accent
                            Layout.fillWidth: true
                        }

                        GroupBox {
                            title: qsTr("LNG_00305")
                            Layout.fillWidth: true

                            leftPadding: Theme.settingsCardPadding
                            rightPadding: Theme.settingsCardPadding
                            bottomPadding: Theme.settingsCardPadding
                            topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                            background: Rectangle {
                                color: Theme.bgPanel
                                border.color: Theme.border
                                border.width: 1
                                radius: Theme.settingsCardRadius
                            }
                            label: Text {
                                x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                                y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                                width: parent.availableWidth
                                text: parent.title
                                color: Theme.settingsSectionTitleColor
                                font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                                font.pixelSize: Theme.settingsSectionTitleSize
                                elide: Text.ElideRight
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 12

                                TextField {
                                    text: (rootOptionsPanel.currentViewportIndex >= 0 && Utils.currentModel()) ? Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).url : ""
                                    placeholderText: qsTr("LNG_00304")
                                    selectByMouse: true
                                    enabled: configUnlockSwitch.checked && (Utils.currentModel() ? (!Utils.currentModel().isNvr && !Utils.currentModel().isNvrPreset) : true)
                                    Layout.fillWidth: true
                                    onEditingFinished: {
                                        if (rootOptionsPanel.currentViewportIndex >= 0) {
                                            Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).url = text;
                                            Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).streamMode = 0;
                                        }
                                    }
                                }

                                TextField {
                                    text: (rootOptionsPanel.currentViewportIndex >= 0 && Utils.currentModel()) ? Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).secondaryUrl : ""
                                    placeholderText: qsTr("LNG_00303")
                                    selectByMouse: true
                                    enabled: configUnlockSwitch.checked && (Utils.currentModel() ? (!Utils.currentModel().isNvr && !Utils.currentModel().isNvrPreset) : true)
                                    Layout.fillWidth: true
                                    onEditingFinished: {
                                        if (rootOptionsPanel.currentViewportIndex >= 0) {
                                            Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).secondaryUrl = text;
                                        }
                                    }
                                }
                            }
                        }

                        GroupBox {
                            title: qsTr("LNG_00302")
                            Layout.fillWidth: true

                            leftPadding: Theme.settingsCardPadding
                            rightPadding: Theme.settingsCardPadding
                            bottomPadding: Theme.settingsCardPadding
                            topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                            background: Rectangle {
                                color: Theme.bgPanel
                                border.color: Theme.border
                                border.width: 1
                                radius: Theme.settingsCardRadius
                            }
                            label: Text {
                                x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                                y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                                width: parent.availableWidth
                                text: parent.title
                                color: Theme.settingsSectionTitleColor
                                font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                                font.pixelSize: Theme.settingsSectionTitleSize
                                elide: Text.ElideRight
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                spacing: 12

                                Button {
                                    id: muteViewportBtn
                                    text: qsTr("LNG_00301")
                                    enabled: configUnlockSwitch.checked && (rootOptionsPanel.currentViewportIndex >= 0 && Utils.currentLayout() ? Utils.currentLayout().get(rootOptionsPanel.currentViewportIndex).hasAudio : false)
                                    highlighted: !(rootOptionsPanel.currentViewportIndex >= 0 && Utils.currentModel() && Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).volume > 0 || !viewportSettings.noUnmuteWhenFullScreen && Utils.currentLayout() && Utils.currentLayout().fullScreenIndex >= 0)
                                    Layout.fillWidth: true
                                    contentItem: Text {
                                        text: muteViewportBtn.text
                                        color: !muteViewportBtn.enabled ? Theme.textDisabled : (muteViewportBtn.highlighted ? Theme.accent : Theme.textPrimary)
                                        font.bold: muteViewportBtn.highlighted
                                        font.pixelSize: 12
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        radius: 6
                                        implicitWidth: 100
                                        implicitHeight: 40
                                        color: muteViewportBtn.down ? Theme.bgPressed : (muteViewportBtn.checked || muteViewportBtn.highlighted ? Theme.bgSelected : (muteViewportBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                        border.color: muteViewportBtn.highlighted ? Theme.accent : (muteViewportBtn.hovered ? Theme.borderHover : Theme.border)
                                        border.width: muteViewportBtn.highlighted || muteViewportBtn.visualFocus ? 1.5 : 1
                                    }
                                    onClicked: {
                                        if (rootOptionsPanel.currentViewportIndex >= 0) {
                                            if (Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).volume > 0) {
                                                Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).volume = 0;
                                            } else {
                                                Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).volume = 1;
                                            }
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4

                                    Text {
                                        text: qsTr("LNG_00300")
                                        color: Theme.textPrimary
                                        font.pixelSize: 11
                                    }

                                    TextField {
                                        id: sideBarViewportAvOptionsField
                                        property bool isRemoteVp: {
                                            var _dep = typeof rootWindow !== "undefined" && rootWindow ? rootWindow.hikvisionRecordersJson : "";
                                            if (rootOptionsPanel.currentViewportIndex >= 0 && Utils.currentModel()) {
                                                var vpObj = Utils.currentModel().get(rootOptionsPanel.currentViewportIndex);
                                                if (vpObj) {
                                                    return rootOptionsPanel.isViewportUrlRemoteRecorder(vpObj.url);
                                                }
                                            }
                                            return false;
                                        }
                                        text: (rootOptionsPanel.currentViewportIndex >= 0 && Utils.currentModel() && Utils.currentModel().get(rootOptionsPanel.currentViewportIndex)) ? getOptionsString(Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).avFormatOptions, Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).url, typeof rootWindow !== "undefined" && rootWindow ? rootWindow.hikvisionRecordersJson : "") : ""
                                        selectByMouse: true
                                        enabled: configUnlockSwitch.checked && !isRemoteVp
                                        Layout.fillWidth: true
                                        onEditingFinished: {
                                            if (isRemoteVp) return;
                                            if (rootOptionsPanel.currentViewportIndex >= 0) {
                                                var options = Utils.parseOptions(text);
                                                var defaultAVFormatOptions = layoutsCollectionSettings.toJSValue("defaultAVFormatOptions");

                                                if (Object.keys(options).length == Object.keys(defaultAVFormatOptions).length) {
                                                    for (var key in options) {
                                                        if (defaultAVFormatOptions[key] === undefined || String(defaultAVFormatOptions[key]) !== String(options[key])) {
                                                            Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).avFormatOptions = options;
                                                            return;
                                                        }
                                                    }
                                                    Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).avFormatOptions = {};
                                                } else {
                                                    Utils.currentModel().get(rootOptionsPanel.currentViewportIndex).avFormatOptions = options;
                                                }
                                            }
                                        }

                                        function getOptionsString(options, url, _recordersDep) {
                                            var rec = rootOptionsPanel.findRecorderForViewportUrl(url);
                                            if (rec && rec.remoteRecorder) {
                                                var wanTransport = (rec.rtspTransport === "tcp" || rec.rtspTransport === "udp") ? rec.rtspTransport : "tcp";
                                                return Utils.stringifyOptions({
                                                    "analyzeduration": 3000000,
                                                    "probesize": 2000000,
                                                    "timeout": 15000000,
                                                    "rw_timeout": 15000000,
                                                    "demuxer_timeout": 20000000,
                                                    "flags": "low_delay",
                                                    "rtsp_transport": wanTransport
                                                });
                                            }
                                            var merged = Object.assign({}, options);
                                            Object.assignDefault(merged, layoutsCollectionSettings.toJSValue("defaultAVFormatOptions"));
                                            if (rec) {
                                                var transport = rec.rtspTransport || "";
                                                if (transport === "tcp" || transport === "udp") {
                                                    merged["rtsp_transport"] = transport;
                                                }
                                            }
                                            return Utils.stringifyOptions(merged);
                                        }
                                    }

                                    Text {
                                        visible: sideBarViewportAvOptionsField.isRemoteVp
                                        text: qsTr("LNG_00584")
                                        color: Theme.accent
                                        font.pixelSize: 10
                                        wrapMode: Text.Wrap
                                        Layout.fillWidth: true
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // PAGE 1: Tools & Layout Options
            ScrollView {
                id: page1ScrollView
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true

                ScrollBar.vertical: StyledScrollBar {
                    id: page1ScrollBar
                    scrollView: page1ScrollView
                }

                ColumnLayout {
                    id: page1Layout
                    x: 24
                    width: page1ScrollView.width - 48
                    spacing: 20

                    Text {
                        text: qsTr("LNG_00299")
                        color: Theme.settingsPageTitleColor
                        font {
                            pixelSize: Theme.settingsPageTitleSize
                            bold: true
                        }
                    }

                    Switch {
                        id: toolsUnlockSwitch
                        text: qsTr("LNG_00298")
                        checked: false
                        palette.highlight: Theme.accent
                        Layout.fillWidth: true
                    }

                    GroupBox {
                        title: qsTr("LNG_00297")
                        enabled: toolsUnlockSwitch.checked && !(Utils.currentLayout() && Utils.currentLayout().fullScreenIndex >= 0)
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        GridLayout {
                            columns: 3
                            anchors.fill: parent
                            rowSpacing: 8
                            columnSpacing: 8

                            ListModel {
                                id: divisionModel

                                ListElement { size: "1x1" }
                                ListElement { size: "2x2" }
                                ListElement { size: "3x3" }
                                ListElement { size: "4x4" }
                                ListElement { size: "5x5" }
                                ListElement { size: "6x6" }
                                ListElement { size: "7x7" }
                                ListElement { size: "8x8" }
                                ListElement { size: "9x9" }

                                Component.onCompleted: {
                                    fromJSValue(optionsPanelSettings.windowDivision);
                                    divisionModel.dataChanged.connect(() => {
                                        optionsPanelSettings.windowDivision = JSON.stringify(toJSValue());
                                    });
                                }

                                function fromJSValue(model) {
                                    var arr;
                                    try {
                                        if (!model.isEmpty()) {
                                            arr = JSON.parse(model);
                                        }
                                    } catch(err) {
                                        Utils.log_error(qsTr("LNG_00219"));
                                    }

                                    if (arr instanceof Array) {
                                        for (var i = 0; i < arr.length; ++i) {
                                            divisionModel.set(i, arr[i]);
                                        }
                                    }
                                }

                                function toJSValue() {
                                    var arr = [];
                                    for (var i = 0; i < divisionModel.count; ++i) {
                                        arr[i] = divisionModel.get(i);
                                    }
                                    return arr;
                                }
                            }

                            Repeater {
                                model: divisionModel
                                delegate: Item {
                                    id: divisionItem
                                    implicitWidth: 100
                                    implicitHeight: 36
                                    Layout.fillWidth: true

                                    Keys.onEscapePressed: {
                                        event.accepted = divisionTextField.visible;
                                        divisionTextField.cancel();
                                    }
                                    Keys.onPressed: {
                                        if (event.key === Qt.Key_F2) {
                                            divisionTextField.edit();
                                        }
                                    }

                                    Button {
                                        id: divisionGridBtn
                                        text: size
                                        highlighted: Utils.currentModel() && Utils.currentModel().size === str2size(size)
                                        enabled: !generalSettings.lockGridSize
                                        anchors.fill: parent
                                        contentItem: Text {
                                            text: divisionGridBtn.text
                                            color: !divisionGridBtn.enabled ? Theme.textDisabled : (divisionGridBtn.highlighted ? Theme.textOnPrimary : Theme.textPrimary)
                                            font.bold: divisionGridBtn.highlighted
                                            font.pixelSize: 12
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            radius: 6
                                            implicitWidth: 100
                                            implicitHeight: 40
                                            color: divisionGridBtn.down ? Theme.bgPressed : (divisionGridBtn.checked || divisionGridBtn.highlighted ? Theme.primary : (divisionGridBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                            border.color: divisionGridBtn.highlighted ? Theme.primaryHighlight : (divisionGridBtn.hovered ? Theme.borderHover : Theme.border)
                                            border.width: divisionGridBtn.highlighted || divisionGridBtn.visualFocus ? 1.5 : 1
                                        }
                                        onClicked: {
                                            if (Utils.currentModel()) {
                                                Utils.currentModel().size = str2size(size);
                                            }
                                        }
                                        onPressAndHold: divisionTextField.edit()

                                        ToolTip.delay: Compact.toolTipDelay
                                        ToolTip.timeout: Compact.toolTipTimeout
                                        ToolTip.visible: hovered
                                        ToolTip.text: qsTr("LNG_00296")
                                    }

                                    TextField {
                                        id: divisionTextField
                                        visible: false
                                        anchors.fill: parent
                                        horizontalAlignment: TextInput.AlignHCenter
                                        selectByMouse: true
                                        onEditingFinished: {
                                            visible = false;
                                            if(str2size(text)) {
                                                size = text;
                                            }
                                        }

                                        function edit() {
                                            text = size;
                                            visible = true;
                                            forceActiveFocus();
                                        }
                                        function cancel() {
                                            text = size;
                                            visible = false;
                                        }
                                    }

                                    function str2size(str) {
                                        var separatorTr = qsTr("LNG_00295");
                                        var regexp = new RegExp("^[1-9][x%1][1-9]$".arg(separatorTr));
                                        if (regexp.test(str)) {
                                            var size = str.split(new RegExp("[x%1]".arg(separatorTr)));
                                            return Qt.size(size[0], size[1]);
                                        }
                                        return null;
                                    }
                                }
                            }
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_00294")
                        enabled: toolsUnlockSwitch.checked
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 10

                            RowLayout {
                                spacing: 12
                                Layout.fillWidth: true

                                Button {
                                    id: aspectRatio169Btn
                                    text: "16:9 Aspect Ratio"
                                    highlighted: Utils.currentModel() && Utils.currentModel().aspectRatio === Qt.size(16, 9)
                                    Layout.fillWidth: true
                                    contentItem: Text {
                                        text: aspectRatio169Btn.text
                                        color: aspectRatio169Btn.highlighted ? Theme.textOnAccent : Theme.textPrimary
                                        font.bold: aspectRatio169Btn.highlighted
                                        font.pixelSize: 12
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        radius: 6
                                        implicitWidth: 100
                                        implicitHeight: 40
                                        color: aspectRatio169Btn.down ? Theme.bgPressed : (aspectRatio169Btn.checked || aspectRatio169Btn.highlighted ? Theme.accent : (aspectRatio169Btn.hovered ? Theme.bgHover : Theme.bgSurface))
                                        border.color: aspectRatio169Btn.highlighted ? Theme.accentHover : (aspectRatio169Btn.hovered ? Theme.borderHover : Theme.border)
                                        border.width: aspectRatio169Btn.highlighted || aspectRatio169Btn.visualFocus ? 1.5 : 1
                                    }
                                    onClicked: {
                                        if (Utils.currentModel()) {
                                            Utils.currentModel().aspectRatio = Qt.size(16, 9);
                                            setRootWindowRatio(Utils.currentModel().aspectRatio);
                                        }
                                    }
                                }
                                Button {
                                    id: aspectRatio43Btn
                                    text: "4:3 Aspect Ratio"
                                    highlighted: Utils.currentModel() && Utils.currentModel().aspectRatio === Qt.size(4, 3)
                                    Layout.fillWidth: true
                                    contentItem: Text {
                                        text: aspectRatio43Btn.text
                                        color: aspectRatio43Btn.highlighted ? Theme.textOnAccent : Theme.textPrimary
                                        font.bold: aspectRatio43Btn.highlighted
                                        font.pixelSize: 12
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        radius: 6
                                        implicitWidth: 100
                                        implicitHeight: 40
                                        color: aspectRatio43Btn.down ? Theme.bgPressed : (aspectRatio43Btn.checked || aspectRatio43Btn.highlighted ? Theme.accent : (aspectRatio43Btn.hovered ? Theme.bgHover : Theme.bgSurface))
                                        border.color: aspectRatio43Btn.highlighted ? Theme.accentHover : (aspectRatio43Btn.hovered ? Theme.borderHover : Theme.border)
                                        border.width: aspectRatio43Btn.highlighted || aspectRatio43Btn.visualFocus ? 1.5 : 1
                                    }
                                    onClicked: {
                                        if (Utils.currentModel()) {
                                            Utils.currentModel().aspectRatio = Qt.size(4, 3);
                                            setRootWindowRatio(Utils.currentModel().aspectRatio);
                                        }
                                    }
                                }
                            }

                            Button {
                                id: fullscreenModeBtn
                                text: qsTr("LNG_00011")
                                highlighted: Context.config.fullScreen
                                Layout.fillWidth: true
                                contentItem: Text {
                                    text: fullscreenModeBtn.text
                                    color: fullscreenModeBtn.highlighted ? Theme.textOnAccent : Theme.textPrimary
                                    font.bold: fullscreenModeBtn.highlighted
                                    font.pixelSize: 12
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    radius: 6
                                    implicitWidth: 100
                                    implicitHeight: 40
                                    color: fullscreenModeBtn.down ? Theme.bgPressed : (fullscreenModeBtn.checked || fullscreenModeBtn.highlighted ? Theme.accent : (fullscreenModeBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                    border.color: fullscreenModeBtn.highlighted ? Theme.accentHover : (fullscreenModeBtn.hovered ? Theme.borderHover : Theme.border)
                                    border.width: fullscreenModeBtn.highlighted || fullscreenModeBtn.visualFocus ? 1.5 : 1
                                }
                                onClicked: Context.config.fullScreen = !Context.config.fullScreen
                            }
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_00293")
                        enabled: toolsUnlockSwitch.checked
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        RowLayout {
                            anchors.fill: parent
                            spacing: 10

                            Button {
                                id: mergeCellsBtn
                                text: qsTr("LNG_00292")
                                enabled: Utils.currentLayout() ? Utils.currentLayout().mergeCells(true) : false
                                Layout.fillWidth: true
                                contentItem: Text {
                                    text: mergeCellsBtn.text
                                    color: mergeCellsBtn.enabled ? Theme.textOnOk : Theme.textDisabled
                                    font.bold: mergeCellsBtn.enabled
                                    font.pixelSize: 12
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    radius: 6
                                    implicitWidth: 100
                                    implicitHeight: 40
                                    color: !mergeCellsBtn.enabled ? Theme.bgSurfaceAlt : (mergeCellsBtn.down ? Theme.btnOkPressed : (mergeCellsBtn.hovered ? Theme.btnOkHover : Theme.btnOkBg))
                                    border.color: !mergeCellsBtn.enabled ? Theme.border : (mergeCellsBtn.hovered ? Theme.okBright : Theme.btnOkHover)
                                    border.width: 1
                                }
                                onClicked: if (Utils.currentLayout()) Utils.currentLayout().mergeCells()
                            }
                        }
                    }
                }
            }

            // PAGE 2: NVR Connection Recorders List
            ScrollView {
                id: page2ScrollView
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true

                onVisibleChanged: {
                    if (visible && nvrSettingsPanel && typeof nvrSettingsPanel.refreshRecorders === "function") {
                        nvrSettingsPanel.refreshRecorders();
                    }
                }

                Binding {
                    target: page2ScrollView.contentItem
                    property: "interactive"
                    value: !(nvrSettingsPanel && nvrSettingsPanel.isDraggingRecorder)
                }

                ScrollBar.vertical: StyledScrollBar {
                    id: page2ScrollBar
                    scrollView: page2ScrollView
                }

                ColumnLayout {
                    id: recordersLayout
                    x: 24
                    width: page2ScrollView.width - 48
                    spacing: 16

                    NvrSettingsPanel {
                        id: nvrSettingsPanel
                        Layout.fillWidth: true
                        onScrollToTopRequested: {
                            if (page2ScrollView.contentItem) {
                                page2ScrollView.contentItem.contentY = 0;
                            }
                        }
                    }
                }
            }

            // PAGE 3: Presets & Views list
            ScrollView {
                id: page3ScrollView
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true

                ScrollBar.vertical: StyledScrollBar {
                    id: page3ScrollBar
                    scrollView: page3ScrollView
                }

                Item {
                    id: presetsContentWrapper
                    x: 24
                    width: page3ScrollView.width - 48
                    height: presetsLayout.implicitHeight
                    implicitHeight: presetsLayout.implicitHeight

                    QtObject {
                        id: viewDragState
                        property int sourceGlobalIndex: -1
                        property int targetGlobalIndex: -1
                        property string category: ""
                        property string previewText: ""
                        function reset() {
                            sourceGlobalIndex = -1;
                            targetGlobalIndex = -1;
                            category = "";
                            previewText = "";
                        }
                    }

                    Rectangle {
                        id: dragHandleProxy
                        visible: viewDragState.sourceGlobalIndex !== -1
                        z: 9999
                        width: Math.min(260, presetsContentWrapper.width - 24)
                        height: 30
                        radius: 6
                        color: Theme.bgSelected
                        border.color: Theme.accent
                        border.width: 1
                        opacity: 0.94

                        Text {
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            text: viewDragState.previewText
                            color: Theme.accent
                            font.pixelSize: 11
                            font.bold: true
                            verticalAlignment: Text.AlignVCenter
                            elide: Text.ElideRight
                        }
                    }

                    ColumnLayout {
                        id: presetsLayout
                        width: parent.width
                        spacing: 20

                    Text {
                        text: qsTr("LNG_00290")
                        color: Theme.settingsPageTitleColor
                        font {
                            pixelSize: Theme.settingsPageTitleSize
                            bold: true
                        }
                    }

                    // Group 3: NVR Preset List
                    GroupBox {
                        title: qsTr("LNG_00280")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            id: presetRowsCol
                            anchors.fill: parent
                            anchors.margins: 4
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Rectangle {
                                    implicitWidth: recBadgeTxt.implicitWidth + 12
                                    implicitHeight: 18
                                    radius: 4
                                    color: Theme.warnTint
                                    border.color: Theme.primary
                                    border.width: 1

                                    Text {
                                        id: recBadgeTxt
                                        anchors.centerIn: parent
                                        text: qsTr("LNG_00672")
                                        color: Theme.primary
                                        font.pixelSize: 10
                                        font.bold: true
                                    }
                                }

                                Text {
                                    text: qsTr("LNG_00673")
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.settingsHintFontSize
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }

                            Repeater {
                                model: rootOptionsPanel.nvrPresetIndices
                                delegate: ReorderableViewRow {
                                    globalIndex: modelData
                                    category: "nvrPreset"
                                    layout: layoutsCollectionModel.get(modelData)
                                    isCurrent: stackLayout.currentIndex === modelData
                                    placeholderText: qsTr("LNG_00279").arg(index + 1)
                                    showDelete: true
                                    activateTooltip: qsTr("LNG_00277")
                                    deleteTooltip: qsTr("LNG_00276")
                                    dragState: viewDragState
                                    dragParent: presetsContentWrapper
                                    dragProxy: dragHandleProxy
                                    rowsContainer: presetRowsCol
                                    onActivateRequested: if (rootWindow.isLayoutIndexVisible(modelData)) stackLayout.currentIndex = modelData
                                    onDeleteRequested: layoutDeleteDialog.openFor(modelData, "nvr2")
                                }
                            }

                            Button {
                                id: addNvrPresetBtn
                                text: qsTr("LNG_00275")
                                Layout.fillWidth: true
                                implicitHeight: 32
                                onClicked: {
                                    var l = layoutsCollectionModel.append();
                                    l.size = Qt.size(2, 2);
                                    l.isNvrPreset = true;
                                    stackLayout.currentIndex = layoutsCollectionModel.count - 1;
                                }
                                background: Rectangle {
                                    color: addNvrPresetBtn.pressed ? Theme.btnOkPressed : (addNvrPresetBtn.hovered ? Theme.btnOkHover : Theme.btnOkBg)
                                    radius: 6
                                    border.color: addNvrPresetBtn.hovered ? Theme.okBright : Theme.btnOkHover
                                    border.width: 1
                                }
                                contentItem: Text {
                                    text: addNvrPresetBtn.text
                                    color: Theme.textOnOk
                                    font.bold: true
                                    font.pixelSize: 11
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }

                    // Group 1: General Camera Presets
                    GroupBox {
                        title: qsTr("LNG_00289")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            id: regularRowsCol
                            anchors.fill: parent
                            anchors.margins: 4
                            spacing: 8

                            Text {
                                text: qsTr("LNG_00670")
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            Repeater {
                                model: rootOptionsPanel.regularIndices
                                delegate: ReorderableViewRow {
                                    globalIndex: modelData
                                    category: "regular"
                                    layout: layoutsCollectionModel.get(modelData)
                                    isCurrent: stackLayout.currentIndex === modelData
                                    placeholderText: qsTr("LNG_00288").arg(index + 1)
                                    showDelete: rootOptionsPanel.regularIndices.length > 1
                                    activateTooltip: qsTr("LNG_00287")
                                    deleteTooltip: qsTr("LNG_00286")
                                    dragState: viewDragState
                                    dragParent: presetsContentWrapper
                                    dragProxy: dragHandleProxy
                                    rowsContainer: regularRowsCol
                                    onActivateRequested: if (rootWindow.isLayoutIndexVisible(modelData)) stackLayout.currentIndex = modelData
                                    onDeleteRequested: layoutDeleteDialog.openFor(modelData, "preset")
                                }
                            }

                            Button {
                                id: addPresetBtn
                                text: qsTr("LNG_00285")
                                Layout.fillWidth: true
                                implicitHeight: 32
                                onClicked: {
                                    var l = layoutsCollectionModel.append();
                                    l.size = Qt.size(3, 3);
                                }
                                background: Rectangle {
                                    color: addPresetBtn.pressed ? Theme.btnOkPressed : (addPresetBtn.hovered ? Theme.btnOkHover : Theme.btnOkBg)
                                    radius: 6
                                    border.color: addPresetBtn.hovered ? Theme.okBright : Theme.btnOkHover
                                    border.width: 1
                                }
                                contentItem: Text {
                                    text: addPresetBtn.text
                                    color: Theme.textOnOk
                                    font.bold: true
                                    font.pixelSize: 11
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                            }
                        }
                    }

                    // Group 2: NVR Views (Only when NVR layouts configured)
                    GroupBox {
                        title: qsTr("LNG_00284")
                        visible: rootOptionsPanel.nvrIndices.length > 0
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            id: nvrRowsCol
                            anchors.fill: parent
                            anchors.margins: 4
                            spacing: 8

                            Text {
                                text: qsTr("LNG_00671")
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            Repeater {
                                model: rootOptionsPanel.nvrIndices
                                delegate: ReorderableViewRow {
                                    globalIndex: modelData
                                    category: "nvr"
                                    layout: layoutsCollectionModel.get(modelData)
                                    isCurrent: stackLayout.currentIndex === modelData
                                    placeholderText: (layout && layout.nvrIp) ? getRecorderName(layout.nvrIp) : qsTr("LNG_00283")
                                    showDelete: true
                                    activateTooltip: qsTr("LNG_00282")
                                    deleteTooltip: qsTr("LNG_00281")
                                    dragState: viewDragState
                                    dragParent: presetsContentWrapper
                                    dragProxy: dragHandleProxy
                                    rowsContainer: nvrRowsCol
                                    onActivateRequested: if (rootWindow.isLayoutIndexVisible(modelData)) stackLayout.currentIndex = modelData
                                    onDeleteRequested: layoutDeleteDialog.openFor(modelData, "nvr")
                                }
                            }
                        }
                    }
                    }
                }
            }

            // PAGE 4: Layout Groups Manager
            ScrollView {
                id: pageGroupsScrollView
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true

                ScrollBar.vertical: StyledScrollBar {
                    id: pageGroupsScrollBar
                    scrollView: pageGroupsScrollView
                }

                ColumnLayout {
                    id: viewGroupsLayout
                    x: 24
                    width: pageGroupsScrollView.width - 48
                    spacing: 20

                    Text {
                        text: qsTr("LNG_00600")
                        color: Theme.settingsPageTitleColor
                        font {
                            pixelSize: Theme.settingsPageTitleSize
                            bold: true
                        }
                    }

                    ViewGroupsPanel {
                        Layout.fillWidth: true
                    }
                }
            }

            // PAGE 5: General application settings
            ScrollView {
                id: page4ScrollView
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true

                ScrollBar.vertical: StyledScrollBar {
                    id: page4ScrollBar
                    scrollView: page4ScrollView
                }

                ColumnLayout {
                    id: page4Layout
                    x: 24
                    width: page4ScrollView.width - 48
                    spacing: 20

                    Text {
                        text: qsTr("LNG_00274")
                        color: Theme.settingsPageTitleColor
                        font {
                            pixelSize: Theme.settingsPageTitleSize
                            bold: true
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_00273")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 8

                            CheckBox {
                                text: qsTr("LNG_00272")
                                checked: !generalSettings.singleApplication
                                enabled: false
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "singleApplication", !checked);
                                    checked = Qt.binding(function() { return !generalSettings.singleApplication; });
                                }
                                Layout.fillWidth: true
                            }

                            Text {
                                text: qsTr("LNG_00271")
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: Theme.border
                            }

                            CheckBox {
                                text: qsTr("LNG_00549")
                                checked: generalSettings.enableDiagnosticLogs
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "enableDiagnosticLogs", checked);
                                    Context.setDiagnosticLoggingEnabled(checked);
                                    checked = Qt.binding(function() { return generalSettings.enableDiagnosticLogs; });
                                }
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: Theme.border
                            }

                            CheckBox {
                                text: qsTr("LNG_00270")
                                checked: NvrStatusManager.monitoringEnabled
                                onCheckedChanged: NvrStatusManager.monitoringEnabled = checked
                                Layout.fillWidth: true
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Text {
                                    text: qsTr("LNG_00250")
                                    color: Theme.textPrimary
                                    font.pixelSize: 13
                                }

                                TextField {
                                    id: auxiliaryLimitField
                                    Layout.preferredWidth: 40
                                    Layout.preferredHeight: 30
                                    horizontalAlignment: TextInput.AlignHCenter
                                    selectByMouse: true
                                    text: generalSettings.auxiliaryLimit.toString()
                                    color: Theme.textPrimary
                                    font.pixelSize: 12
                                    maximumLength: 1
                                    validator: IntValidator { bottom: 0; top: 3 }
                                    background: Rectangle {
                                        color: Theme.bgWindow
                                        radius: 4
                                        border.color: auxiliaryLimitField.activeFocus ? Theme.primary : Theme.border
                                    }
                                    onTextEdited: {
                                        var val = parseInt(text.trim(), 10);
                                        if (!isNaN(val)) {
                                            if (val < 0) val = 0;
                                            if (val > 3) {
                                                val = 3;
                                                text = "3";
                                            }
                                            setPersistedSetting(generalSettings, "", "auxiliaryLimit", val);
                                        }
                                    }
                                    onEditingFinished: {
                                        var val = parseInt(text.trim(), 10);
                                        if (!isNaN(val) && val >= 0 && val <= 3) {
                                            setPersistedSetting(generalSettings, "", "auxiliaryLimit", val);
                                            text = val.toString();
                                        } else {
                                            text = generalSettings.auxiliaryLimit.toString();
                                        }
                                    }
                                }

                                Item {
                                    Layout.fillWidth: true
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: Theme.border
                            }

                            CheckBox {
                                text: qsTr("LNG_01006")
                                checked: generalSettings.rememberWindowPlacement
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "rememberWindowPlacement", checked);
                                    checked = Qt.binding(function() { return generalSettings.rememberWindowPlacement; });
                                }
                                Layout.fillWidth: true
                            }

                            Text {
                                text: qsTr("LNG_01007")
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_01013")
                                checked: generalSettings.rememberAuxiliaryLayouts
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "rememberAuxiliaryLayouts", checked);
                                    checked = Qt.binding(function() { return generalSettings.rememberAuxiliaryLayouts; });
                                }
                                Layout.fillWidth: true
                            }

                            Text {
                                text: qsTr("LNG_01014")
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                Button {
                                    id: resetWindowPositionsButton
                                    text: qsTr("LNG_01008")
                                    Layout.preferredHeight: 30
                                    leftPadding: 14
                                    rightPadding: 14

                                    contentItem: Text {
                                        text: resetWindowPositionsButton.text
                                        color: Theme.textPrimary
                                        font.pixelSize: 12
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }

                                    background: Rectangle {
                                        color: resetWindowPositionsButton.pressed ? Theme.bgPressed : (resetWindowPositionsButton.hovered ? Theme.bgHover : Theme.bgSurface)
                                        border.color: resetWindowPositionsButton.hovered ? Theme.accent : Theme.border
                                        radius: 4
                                    }

                                    onClicked: {
                                        rootWindow.resetAllWindowPlacements();
                                        resetPlacementFeedbackText.visible = true;
                                        resetPlacementFeedbackTimer.restart();
                                    }
                                }

                                Text {
                                    id: resetPlacementFeedbackText
                                    visible: false
                                    text: qsTr("LNG_01009")
                                    color: Theme.ok
                                    font.pixelSize: 11
                                }

                                Timer {
                                    id: resetPlacementFeedbackTimer
                                    interval: 2500
                                    repeat: false
                                    onTriggered: resetPlacementFeedbackText.visible = false
                                }

                                Item {
                                    Layout.fillWidth: true
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: Theme.border
                            }

                            CheckBox {
                                text: qsTr("LNG_00695")
                                checked: generalSettings.checkForUpdatesEnabled
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "checkForUpdatesEnabled", checked);
                                    checked = Qt.binding(function() { return generalSettings.checkForUpdatesEnabled; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00700")
                                checked: generalSettings.muteUpdateGlow
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "muteUpdateGlow", checked);
                                    checked = Qt.binding(function() { return generalSettings.muteUpdateGlow; });
                                }
                                Layout.fillWidth: true
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 12

                                Button {
                                    id: manualUpdateCheckButton
                                    text: qsTr("LNG_00696")
                                    enabled: !(typeof rootWindow !== "undefined" && rootWindow && rootWindow.isCheckingUpdates)
                                    Layout.preferredHeight: 30
                                    leftPadding: 14
                                    rightPadding: 14

                                    contentItem: Text {
                                        text: manualUpdateCheckButton.text
                                        color: manualUpdateCheckButton.enabled ? Theme.textPrimary : Theme.textMuted
                                        font.pixelSize: 12
                                        font.bold: true
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }

                                    background: Rectangle {
                                        color: !manualUpdateCheckButton.enabled ? Theme.bgPanel : (manualUpdateCheckButton.pressed ? Theme.bgPressed : (manualUpdateCheckButton.hovered ? Theme.bgHover : Theme.bgSurface))
                                        radius: 6
                                        border.color: manualUpdateCheckButton.hovered && manualUpdateCheckButton.enabled ? Theme.accent : Theme.border
                                        border.width: 1
                                    }

                                    onClicked: {
                                        if (typeof rootWindow !== "undefined" && rootWindow) {
                                            rootWindow.checkForUpdates(true);
                                        }
                                    }
                                }

                                Text {
                                    readonly property string status: (typeof rootWindow !== "undefined" && rootWindow) ? rootWindow.updateCheckStatus : ""
                                    visible: status !== ""
                                    text: {
                                        if (status === "checking") return qsTr("LNG_00697");
                                        if (status === "available") return qsTr("LNG_00309").arg(rootOptionsPanel.newVersionString);
                                        if (status === "up_to_date") return qsTr("LNG_00698");
                                        if (status === "error") return qsTr("LNG_00699");
                                        return "";
                                    }
                                    color: {
                                        if (status === "available") return Theme.ok;
                                        if (status === "up_to_date") return Theme.accent;
                                        if (status === "error") return Theme.warn;
                                        return Theme.textMuted;
                                    }
                                    font.pixelSize: 12
                                    font.bold: status === "available"
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: Theme.borderSubtle
                                Layout.topMargin: 2
                                Layout.bottomMargin: 2
                            }

                            // Protected Custom Update Channel (defaults to Arkanista/KVision)
                            ColumnLayout {
                                id: updateChannelSection
                                Layout.fillWidth: true
                                spacing: 6
                                property string feedbackText: ""
                                property bool feedbackOk: true

                                CheckBox {
                                    id: unlockUpdateChannelCheckbox
                                    text: qsTr("LNG_00893")
                                    checked: false
                                    palette.highlight: Theme.accent
                                    Layout.fillWidth: true
                                    onCheckedChanged: {
                                        if (!checked) {
                                            updateChannelField.text = generalSettings.updateChannel;
                                            updateChannelSection.feedbackText = "";
                                        }
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    TextField {
                                        id: updateChannelField
                                        Layout.fillWidth: true
                                        enabled: unlockUpdateChannelCheckbox.checked
                                        text: generalSettings.updateChannel
                                        placeholderText: qsTr("LNG_00923")
                                        selectByMouse: true
                                        color: enabled ? Theme.textPrimary : Theme.textSubtle
                                        font.pixelSize: 12
                                        background: Rectangle {
                                            color: updateChannelField.enabled ? Theme.bgWindow : Theme.bgPanel
                                            radius: 4
                                            border.color: updateChannelField.activeFocus ? Theme.primary : Theme.border
                                        }
                                    }

                                    Button {
                                        id: saveUpdateChannelBtn
                                        text: qsTr("LNG_00895")
                                        enabled: unlockUpdateChannelCheckbox.checked
                                        Layout.preferredHeight: 30
                                        leftPadding: 12
                                        rightPadding: 12
                                        contentItem: Text {
                                            text: saveUpdateChannelBtn.text
                                            color: saveUpdateChannelBtn.enabled ? Theme.accent : Theme.textDisabled
                                            font.pixelSize: 12
                                            font.bold: true
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            color: !saveUpdateChannelBtn.enabled ? Theme.bgPanel : (saveUpdateChannelBtn.hovered ? Theme.accentTint : Theme.bgSelected)
                                            radius: 6
                                            border.color: saveUpdateChannelBtn.enabled ? Theme.accent : Theme.bgSurface
                                            border.width: 1
                                        }
                                        onClicked: {
                                            if (rootWindow.setUpdateChannel(updateChannelField.text)) {
                                                updateChannelSection.feedbackOk = true;
                                                updateChannelSection.feedbackText = qsTr("LNG_00897");
                                                unlockUpdateChannelCheckbox.checked = false;
                                            } else {
                                                updateChannelSection.feedbackOk = false;
                                                updateChannelSection.feedbackText = qsTr("LNG_00898");
                                            }
                                        }
                                    }

                                    Button {
                                        id: resetUpdateChannelBtn
                                        text: qsTr("LNG_00896")
                                        enabled: unlockUpdateChannelCheckbox.checked
                                        Layout.preferredHeight: 30
                                        leftPadding: 12
                                        rightPadding: 12
                                        contentItem: Text {
                                            text: resetUpdateChannelBtn.text
                                            color: resetUpdateChannelBtn.enabled ? Theme.textBright : Theme.textDisabled
                                            font.pixelSize: 12
                                            font.bold: true
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            color: !resetUpdateChannelBtn.enabled ? Theme.bgPanel : (resetUpdateChannelBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                                            radius: 6
                                            border.color: resetUpdateChannelBtn.enabled ? Theme.border : Theme.bgSurface
                                            border.width: 1
                                        }
                                        onClicked: {
                                            rootWindow.setUpdateChannel("");
                                            updateChannelField.text = "";
                                            updateChannelSection.feedbackOk = true;
                                            updateChannelSection.feedbackText = qsTr("LNG_00897");
                                            unlockUpdateChannelCheckbox.checked = false;
                                        }
                                    }
                                }

                                Text {
                                    text: qsTr("LNG_00894")
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.settingsHintFontSize
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                Text {
                                    visible: updateChannelSection.feedbackText !== ""
                                    text: updateChannelSection.feedbackText
                                    color: updateChannelSection.feedbackOk ? Theme.ok : Theme.danger
                                    font.pixelSize: 11
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_00790")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 8

                            CheckBox {
                                text: qsTr("LNG_00791")
                                checked: generalSettings.preventSleep
                                palette.highlight: Theme.accent
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "preventSleep", checked);
                                    checked = Qt.binding(function() { return generalSettings.preventSleep; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00792")
                                checked: generalSettings.preventScreenBlanking
                                palette.highlight: Theme.accent
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "preventScreenBlanking", checked);
                                    checked = Qt.binding(function() { return generalSettings.preventScreenBlanking; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00793")
                                visible: SystemIntegration.startAtLoginSupported
                                checked: SystemIntegration.startAtLogin
                                palette.highlight: Theme.accent
                                onToggled: {
                                    SystemIntegration.startAtLogin = checked;
                                    checked = Qt.binding(function() { return SystemIntegration.startAtLogin; });
                                }
                                Layout.fillWidth: true
                            }

                            Text {
                                text: qsTr("LNG_00794")
                                visible: SystemIntegration.startAtLoginSupported
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_00269")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 8

                            CheckBox {
                                text: qsTr("LNG_00268")
                                checked: generalSettings.disableAudio
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "disableAudio", checked);
                                    checked = Qt.binding(function() { return generalSettings.disableAudio; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00267")
                                checked: viewportSettings.noUnmuteWhenFullScreen
                                onToggled: {
                                    setPersistedSetting(viewportSettings, "Viewport", "noUnmuteWhenFullScreen", checked);
                                    checked = Qt.binding(function() { return viewportSettings.noUnmuteWhenFullScreen; });
                                }
                                Layout.fillWidth: true
                            }
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_00249")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 8

                            CheckBox {
                                text: qsTr("LNG_00248")
                                checked: NvrStatusManager.checkOffline
                                onCheckedChanged: NvrStatusManager.checkOffline = checked
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00247")
                                checked: NvrStatusManager.checkCpu
                                onCheckedChanged: NvrStatusManager.checkCpu = checked
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00246")
                                checked: NvrStatusManager.checkHw
                                onCheckedChanged: NvrStatusManager.checkHw = checked
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00245")
                                checked: NvrStatusManager.checkHdd
                                onCheckedChanged: NvrStatusManager.checkHdd = checked
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00244")
                                checked: NvrStatusManager.checkUnformatted
                                onCheckedChanged: NvrStatusManager.checkUnformatted = checked
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00243")
                                checked: NvrStatusManager.checkFull
                                onCheckedChanged: NvrStatusManager.checkFull = checked
                                Layout.fillWidth: true
                            }
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_00242")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 8

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                Label {
                                    text: qsTr("LNG_00241")
                                    color: Theme.textPrimary
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    TextField {
                                        id: playbackOffsetSecondsField
                                        Layout.preferredWidth: 100
                                        Layout.preferredHeight: 30
                                        selectByMouse: true
                                        text: generalSettings.playbackOffsetSeconds.toString()
                                        color: Theme.textPrimary
                                        font.pixelSize: 12
                                        maximumLength: 7
                                        validator: IntValidator { bottom: 0; top: 9999999 }
                                        background: Rectangle {
                                            color: Theme.bgWindow
                                            radius: 4
                                            border.color: playbackOffsetSecondsField.activeFocus ? Theme.primary : Theme.border
                                        }
                                        onTextEdited: {
                                            var val = parseInt(text.trim(), 10);
                                            if (!isNaN(val) && val >= 0 && val <= 9999999) {
                                                setPersistedSetting(generalSettings, "", "playbackOffsetSeconds", val);
                                            }
                                        }
                                        onEditingFinished: {
                                            var val = parseInt(text.trim(), 10);
                                            if (!isNaN(val) && val >= 0) {
                                                setPersistedSetting(generalSettings, "", "playbackOffsetSeconds", val);
                                                text = val.toString();
                                            } else {
                                                text = generalSettings.playbackOffsetSeconds.toString();
                                            }
                                        }
                                    }

                                    Item {
                                        Layout.fillWidth: true
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                Label {
                                    text: qsTr("LNG_00240")
                                    color: Theme.textPrimary
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    TextField {
                                        id: playbackTimelineHoursField
                                        Layout.preferredWidth: 60
                                        Layout.preferredHeight: 30
                                        selectByMouse: true
                                        text: generalSettings.playbackTimelineHours.toString()
                                        color: Theme.textPrimary
                                        font.pixelSize: 12
                                        maximumLength: 2
                                        validator: IntValidator { bottom: 1; top: 24 }
                                        background: Rectangle {
                                            color: Theme.bgWindow
                                            radius: 4
                                            border.color: playbackTimelineHoursField.activeFocus ? Theme.primary : Theme.border
                                        }
                                        onTextEdited: {
                                            var val = parseInt(text.trim(), 10);
                                            if (!isNaN(val) && val >= 1 && val <= 24) {
                                                setPersistedSetting(generalSettings, "", "playbackTimelineHours", val);
                                            }
                                        }
                                        onEditingFinished: {
                                            var val = parseInt(text.trim(), 10);
                                            if (!isNaN(val) && val >= 1 && val <= 24) {
                                                setPersistedSetting(generalSettings, "", "playbackTimelineHours", val);
                                                text = val.toString();
                                            } else {
                                                text = generalSettings.playbackTimelineHours.toString();
                                            }
                                        }
                                    }

                                    Item {
                                        Layout.fillWidth: true
                                    }
                                }
                            }

                            CheckBox {
                                id: pauseLargeGridsOnArchiveCheckbox
                                text: qsTr("LNG_00752")
                                checked: generalSettings.pauseLargeGridsOnArchive
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "pauseLargeGridsOnArchive", checked);
                                    checked = Qt.binding(function() { return generalSettings.pauseLargeGridsOnArchive; });
                                }
                                Layout.fillWidth: true
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4
                                enabled: generalSettings.pauseLargeGridsOnArchive
                                opacity: enabled ? 1.0 : 0.5

                                Label {
                                    text: qsTr("LNG_00753")
                                    color: Theme.textPrimary
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    TextField {
                                        id: pauseLargeGridsThresholdField
                                        Layout.preferredWidth: 60
                                        Layout.preferredHeight: 30
                                        selectByMouse: true
                                        text: generalSettings.pauseLargeGridsThreshold.toString()
                                        color: Theme.textPrimary
                                        font.pixelSize: 12
                                        maximumLength: 2
                                        validator: IntValidator { bottom: 1; top: 64 }
                                        background: Rectangle {
                                            color: Theme.bgWindow
                                            radius: 4
                                            border.color: pauseLargeGridsThresholdField.activeFocus ? Theme.primary : Theme.border
                                        }
                                        Timer {
                                            id: pauseThresholdCommitTimer
                                            interval: 250
                                            repeat: false
                                            onTriggered: {
                                                var trimmed = pauseLargeGridsThresholdField.text.trim();
                                                if (/^\d+$/.test(trimmed)) {
                                                    var val = parseInt(trimmed, 10);
                                                    if (val >= 1 && val <= 64 && generalSettings.pauseLargeGridsThreshold !== val) {
                                                        setPersistedSetting(generalSettings, "", "pauseLargeGridsThreshold", val);
                                                    }
                                                }
                                            }
                                        }
                                        onTextChanged: {
                                            if (activeFocus) {
                                                pauseThresholdCommitTimer.restart();
                                            }
                                        }
                                        onEditingFinished: {
                                            pauseThresholdCommitTimer.stop();
                                            var val = parseInt(text.trim(), 10);
                                            if (!isNaN(val) && val >= 1 && val <= 64) {
                                                setPersistedSetting(generalSettings, "", "pauseLargeGridsThreshold", val);
                                            }
                                            text = Qt.binding(function() { return generalSettings.pauseLargeGridsThreshold.toString(); });
                                        }
                                    }

                                    Item {
                                        Layout.fillWidth: true
                                    }
                                }
                            }
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_00239")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 12

                            CheckBox {
                                id: activatePathChangesCheckbox
                                text: qsTr("LNG_00231")
                                checked: false
                                Layout.fillWidth: true
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 12
                                enabled: activatePathChangesCheckbox.checked
                                opacity: activatePathChangesCheckbox.checked ? 1.0 : 0.5

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4

                                    Label {
                                        text: qsTr("LNG_00238")
                                        color: Theme.textPrimary
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 8

                                        TextField {
                                            id: snapshotPathField
                                            Layout.fillWidth: true
                                            selectByMouse: true
                                            text: generalSettings.snapshotPath
                                            color: Theme.textPrimary
                                            font.pixelSize: 12
                                            background: Rectangle {
                                                color: Theme.bgWindow
                                                radius: 4
                                                border.color: snapshotPathField.activeFocus ? Theme.primary : Theme.border
                                            }
                                            onEditingFinished: {
                                                setPersistedSetting(generalSettings, "", "snapshotPath", text);
                                                Context.mkpath(text)
                                            }
                                        }

                                        Button {
                                            id: btnBrowseSnapshot
                                            text: "..."
                                            Layout.preferredWidth: 32
                                            Layout.preferredHeight: 30
                                            contentItem: Text {
                                                text: btnBrowseSnapshot.text
                                                font.bold: true
                                                color: Theme.textPrimary
                                                horizontalAlignment: Text.AlignHCenter
                                                verticalAlignment: Text.AlignVCenter
                                            }
                                            background: Rectangle {
                                                color: btnBrowseSnapshot.pressed ? Theme.bgPressed : (btnBrowseSnapshot.hovered ? Theme.bgHover : Theme.bgSurface)
                                                radius: 6
                                                border.color: Theme.border
                                            }
                                            onClicked: {
                                                 var initial = snapshotPathField.text;
                                                 if (!Context.dirExists(initial)) {
                                                     initial = Context.homePath();
                                                 }
                                                 var selected = Context.selectFolder(qsTr("LNG_00237"), initial);
                                                 if (selected && selected !== "") {
                                                     setPersistedSetting(generalSettings, "", "snapshotPath", selected);
                                                     Context.mkpath(selected);
                                                 }
                                             }
                                        }
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4

                                    Label {
                                        text: qsTr("LNG_00236")
                                        color: Theme.textPrimary
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 8

                                        TextField {
                                            id: videoPathField
                                            Layout.fillWidth: true
                                            selectByMouse: true
                                            text: generalSettings.videoPath
                                            color: Theme.textPrimary
                                            font.pixelSize: 12
                                            background: Rectangle {
                                                color: Theme.bgWindow
                                                radius: 4
                                                border.color: videoPathField.activeFocus ? Theme.primary : Theme.border
                                            }
                                            onEditingFinished: {
                                                setPersistedSetting(generalSettings, "", "videoPath", text);
                                                Context.mkpath(text)
                                            }
                                        }

                                        Button {
                                            id: btnBrowseVideo
                                            text: "..."
                                            Layout.preferredWidth: 32
                                            Layout.preferredHeight: 30
                                            contentItem: Text {
                                                text: btnBrowseVideo.text
                                                font.bold: true
                                                color: Theme.textPrimary
                                                horizontalAlignment: Text.AlignHCenter
                                                verticalAlignment: Text.AlignVCenter
                                            }
                                            background: Rectangle {
                                                color: btnBrowseVideo.pressed ? Theme.bgPressed : (btnBrowseVideo.hovered ? Theme.bgHover : Theme.bgSurface)
                                                radius: 6
                                                border.color: Theme.border
                                            }
                                            onClicked: {
                                                 var initial = videoPathField.text;
                                                 if (!Context.dirExists(initial)) {
                                                     initial = Context.homePath();
                                                 }
                                                 var selected = Context.selectFolder(qsTr("LNG_00235"), initial);
                                                 if (selected && selected !== "") {
                                                     setPersistedSetting(generalSettings, "", "videoPath", selected);
                                                     Context.mkpath(selected);
                                                 }
                                             }
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    height: 1
                                    color: Theme.borderSubtle
                                    Layout.topMargin: 4
                                    Layout.bottomMargin: 4
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    Label {
                                        text: qsTr("LNG_00808")
                                        color: Theme.textPrimary
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 8

                                        Repeater {
                                            model: [
                                                { mode: "default", label: QT_TR_NOOP("LNG_00809") },
                                                { mode: "custom", label: QT_TR_NOOP("LNG_00810") }
                                            ]
                                            delegate: Button {
                                                id: tempModeBtn
                                                text: qsTr(modelData.label)
                                                highlighted: generalSettings.downloadTempMode === modelData.mode
                                                Layout.fillWidth: true
                                                Layout.preferredWidth: 1
                                                Layout.minimumWidth: 0
                                                implicitHeight: 32
                                                contentItem: Text {
                                                    text: tempModeBtn.text
                                                    color: tempModeBtn.highlighted ? Theme.accent : Theme.textSecondary
                                                    font.bold: tempModeBtn.highlighted
                                                    font.pixelSize: 12
                                                    elide: Text.ElideRight
                                                    horizontalAlignment: Text.AlignHCenter
                                                    verticalAlignment: Text.AlignVCenter
                                                }
                                                background: Rectangle {
                                                    radius: 6
                                                    implicitHeight: 32
                                                    color: tempModeBtn.down ? Theme.bgPressed : (tempModeBtn.highlighted ? Theme.bgSelected : (tempModeBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                                    border.color: tempModeBtn.highlighted ? Theme.accent : (tempModeBtn.hovered ? Theme.borderStrong : Theme.border)
                                                    border.width: tempModeBtn.highlighted ? 1.5 : 1
                                                }
                                                onClicked: setPersistedSetting(generalSettings, "", "downloadTempMode", modelData.mode)
                                            }
                                        }
                                    }

                                    RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 8
                                        visible: generalSettings.downloadTempMode === "custom"

                                        TextField {
                                            id: downloadTempPathField
                                            Layout.fillWidth: true
                                            selectByMouse: true
                                            text: generalSettings.downloadTempPath
                                            placeholderText: qsTr("LNG_00811")
                                            color: Theme.textPrimary
                                            font.pixelSize: 12
                                            background: Rectangle {
                                                color: Theme.bgWindow
                                                radius: 4
                                                border.color: downloadTempPathField.activeFocus ? Theme.primary : Theme.border
                                            }
                                            onEditingFinished: {
                                                setPersistedSetting(generalSettings, "", "downloadTempPath", text.trim());
                                                if (text.trim() !== "") {
                                                    Context.mkpath(text.trim());
                                                }
                                            }
                                        }

                                        Button {
                                            id: btnBrowseDownloadTemp
                                            text: "..."
                                            Layout.preferredWidth: 32
                                            Layout.preferredHeight: 30
                                            contentItem: Text {
                                                text: btnBrowseDownloadTemp.text
                                                font.bold: true
                                                color: Theme.textPrimary
                                                horizontalAlignment: Text.AlignHCenter
                                                verticalAlignment: Text.AlignVCenter
                                            }
                                            background: Rectangle {
                                                color: btnBrowseDownloadTemp.pressed ? Theme.bgPressed : (btnBrowseDownloadTemp.hovered ? Theme.bgHover : Theme.bgSurface)
                                                radius: 6
                                                border.color: Theme.border
                                            }
                                            onClicked: {
                                                var initial = downloadTempPathField.text;
                                                if (!Context.dirExists(initial)) {
                                                    initial = Context.homePath();
                                                }
                                                var selected = Context.selectFolder(qsTr("LNG_00811"), initial);
                                                if (selected && selected !== "") {
                                                    setPersistedSetting(generalSettings, "", "downloadTempPath", selected);
                                                    Context.mkpath(selected);
                                                }
                                            }
                                        }
                                    }

                                    Text {
                                        text: qsTr("LNG_00812")
                                        color: Theme.textMuted
                                        font.pixelSize: Theme.settingsHintFontSize
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                CctvButton {
                                    text: qsTr("LNG_00234")
                                    isCeladon: true
                                    cornerRadius: 6
                                    Layout.fillWidth: true
                                    onClicked: {
                                        var path = Context.sanitizePlatformPath(generalSettings.snapshotPath, Context.defaultPicturesPath());
                                        Context.openLocalFolder(path);
                                    }
                                }

                                CctvButton {
                                    text: qsTr("LNG_00233")
                                    isCeladon: true
                                    cornerRadius: 6
                                    Layout.fillWidth: true
                                    onClicked: {
                                        var path = Context.sanitizePlatformPath(generalSettings.videoPath, Context.defaultMoviesPath());
                                        Context.openLocalFolder(path);
                                    }
                                }
                            }
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_00232")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 12

                            CheckBox {
                                id: activateMediaChangesCheckbox
                                text: qsTr("LNG_00231")
                                checked: false
                                Layout.fillWidth: true
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 12
                                enabled: activateMediaChangesCheckbox.checked
                                opacity: activateMediaChangesCheckbox.checked ? 1.0 : 0.5

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4

                                    Label {
                                        text: qsTr("LNG_00230")
                                        color: Theme.textPrimary
                                    }

                                    TextField {
                                        id: defaultAVFormatOptionsField
                                        selectByMouse: true
                                        Layout.fillWidth: true
                                        color: Theme.textPrimary
                                        font.pixelSize: 12
                                        background: Rectangle {
                                            color: Theme.bgWindow
                                            radius: 4
                                            border.color: defaultAVFormatOptionsField.activeFocus ? Theme.primary : Theme.border
                                        }
                                        text: {
                                            var opts = "";
                                            var options = layoutsCollectionSettings.toJSValue("defaultAVFormatOptions");
                                            for (var key in options) {
                                                if (typeof options[key] === "string" || typeof options[key] === "number") {
                                                    opts += "-%1 %2 ".arg(key).arg(options[key]);
                                                }
                                            }
                                            return opts.trim();
                                        }
                                        onEditingFinished: {
                                            layoutsCollectionSettings.defaultAVFormatOptions = JSON.stringify(Utils.parseOptions(text));
                                        }
                                    }

                                    CctvButton {
                                        Layout.fillWidth: true
                                        isCeladon: true
                                        cornerRadius: 6
                                        text: qsTr("LNG_00229")
                                        onClicked: {
                                            var opts = layoutsCollectionSettings.toJSValue("defaultAVFormatOptions");
                                            for (var i = 0; i < layoutsCollectionModel.count; ++i) {
                                                var layoutModel = layoutsCollectionModel.get(i);
                                                for (var j = 0; j < layoutModel.count; ++j) {
                                                    var item = layoutModel.get(j);
                                                    if (rootOptionsPanel.isViewportUrlRemoteRecorder(item.url)) {
                                                        item.avFormatOptions = {};
                                                    } else if (!item.ignoreGlobalAVFormatOptions) {
                                                        item.avFormatOptions = opts;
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

            // PAGE 6: User Interface Settings
            ScrollView {
                id: pageUiSettingsScrollView
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true

                ScrollBar.vertical: StyledScrollBar {
                    id: pageUiSettingsScrollBar
                    scrollView: pageUiSettingsScrollView
                }

                ColumnLayout {
                    id: pageUiSettingsLayout
                    x: 24
                    width: pageUiSettingsScrollView.width - 48
                    spacing: 20

                    Text {
                        text: qsTr("LNG_00653")
                        color: Theme.settingsPageTitleColor
                        font {
                            pixelSize: Theme.settingsPageTitleSize
                            bold: true
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_00735")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 8

                            ComboBox {
                                id: optionsLanguageCombo
                                Layout.fillWidth: true
                                model: [
                                    { text: "", value: "system" },
                                    { text: "English", value: "en" },
                                    { text: "Polski", value: "pl" },
                                    { text: "العربية (AI)", value: "ar" },
                                    { text: "Български (AI)", value: "bg" },
                                    { text: "简体中文 (AI)", value: "zh" },
                                    { text: "Čeština (AI)", value: "cs" },
                                    { text: "Dansk (AI)", value: "da" },
                                    { text: "Deutsch (AI)", value: "de" },
                                    { text: "Español (AI)", value: "es" },
                                    { text: "Suomi (AI)", value: "fi" },
                                    { text: "Français (AI)", value: "fr" },
                                    { text: "Ελληνικά (AI)", value: "el" },
                                    { text: "Magyar (AI)", value: "hu" },
                                    { text: "Italiano (AI)", value: "it" },
                                    { text: "Nederlands (AI)", value: "nl" },
                                    { text: "Norsk Bokmål (AI)", value: "no" },
                                    { text: "Português (AI)", value: "pt" },
                                    { text: "Română (AI)", value: "ro" },
                                    { text: "Русский (ИИ)", value: "ru" },
                                    { text: "Slovenčina (AI)", value: "sk" },
                                    { text: "Svenska (AI)", value: "sv" },
                                    { text: "Türkçe (AI)", value: "tr" },
                                    { text: "Українська (AI)", value: "uk" }
                                ]
                                textRole: "text"

                                background: Rectangle {
                                    implicitHeight: 32
                                    color: Theme.bgSurfaceAlt
                                    border.color: optionsLanguageCombo.activeFocus ? Theme.primary : Theme.bgHover
                                    border.width: 1
                                    radius: 6
                                }

                                contentItem: Text {
                                    text: (optionsLanguageCombo.currentIndex >= 0
                                           && optionsLanguageCombo.model[optionsLanguageCombo.currentIndex].value === "system")
                                        ? qsTr("LNG_00251")
                                        : optionsLanguageCombo.displayText
                                    color: Theme.textBright
                                    font {
                                        pixelSize: 11
                                        bold: true
                                    }
                                    verticalAlignment: Text.AlignVCenter
                                    leftPadding: 10
                                    rightPadding: 28
                                }

                                indicator: Image {
                                    x: optionsLanguageCombo.width - width - 10
                                    y: optionsLanguageCombo.topPadding + (optionsLanguageCombo.availableHeight - height) / 2
                                    width: 12
                                    height: 14
                                    sourceSize.width: 12
                                    sourceSize.height: 14
                                    source: {
                                        var c = (optionsLanguageCombo.hovered || optionsLanguageCombo.popup.visible) ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconDefault);
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='7 9 12 4 17 9'/><polyline points='7 15 12 20 17 15'/></svg>";
                                    }
                                }

                                delegate: ItemDelegate {
                                    width: optionsLanguageCombo.width
                                    height: 32
                                    leftPadding: 12
                                    rightPadding: 12
                                    topPadding: 4
                                    bottomPadding: 4
                                    contentItem: Text {
                                        text: modelData.value === "system" ? qsTr("LNG_00251") : modelData.text
                                        color: hovered ? Theme.accent : Theme.textBright
                                        font {
                                            pixelSize: Theme.settingsBodyFontSize
                                            bold: true
                                        }
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        color: hovered ? Theme.bgHover : "transparent"
                                        border.color: hovered ? Theme.accent : "transparent"
                                        border.width: 1
                                        radius: 4
                                    }
                                }

                                popup: Popup {
                                    y: optionsLanguageCombo.height + 2
                                    width: optionsLanguageCombo.width
                                    padding: 4
                                    implicitHeight: Math.min(340, optionsLanguageCombo.popup.visible ? (contentItem.implicitHeight + topPadding + bottomPadding + 2) : 0)

                                    contentItem: ListView {
                                        clip: true
                                        implicitHeight: contentHeight
                                        spacing: 2
                                        model: optionsLanguageCombo.popup.visible ? optionsLanguageCombo.delegateModel : null
                                        currentIndex: optionsLanguageCombo.highlightedIndex

                                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                                    }

                                    background: Rectangle {
                                        color: Theme.bgSurfaceAlt
                                        border.color: Theme.primary
                                        border.width: 1
                                        radius: Theme.radiusMd
                                    }
                                }
                                
                                Component.onCompleted: {
                                    var lang = Context.getLanguage();
                                    for (var i = 0; i < model.length; ++i) {
                                        if (model[i].value === lang) {
                                            currentIndex = i;
                                            break;
                                        }
                                    }
                                }
                                
                                onActivated: {
                                    var selectedLang = model[currentIndex].value;
                                    optionsLanguageCombo.popup.close();
                                    Qt.callLater(function() { Context.setLanguage(selectedLang); });
                                }

                                Connections {
                                    target: Context
                                    function onLanguageChanged() {
                                        var lang = Context.getLanguage();
                                        for (var i = 0; i < optionsLanguageCombo.model.length; ++i) {
                                            if (optionsLanguageCombo.model[i].value === lang) {
                                                optionsLanguageCombo.currentIndex = i;
                                                break;
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_00266")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 8

                            CheckBox {
                                text: qsTr("LNG_00265")
                                checked: generalSettings.enableContextMenu
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "enableContextMenu", checked);
                                    checked = Qt.binding(function() { return generalSettings.enableContextMenu; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00264")
                                checked: generalSettings.allowSwappingViewports
                                enabled: generalSettings.enableContextMenu
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "allowSwappingViewports", checked);
                                    checked = Qt.binding(function() { return generalSettings.allowSwappingViewports; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00263")
                                checked: generalSettings.enableRemoveCamera
                                enabled: generalSettings.enableContextMenu
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "enableRemoveCamera", checked);
                                    checked = Qt.binding(function() { return generalSettings.enableRemoveCamera; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00675")
                                checked: generalSettings.enableRenameCamera
                                enabled: generalSettings.enableContextMenu
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "enableRenameCamera", checked);
                                    checked = Qt.binding(function() { return generalSettings.enableRenameCamera; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00262")
                                checked: generalSettings.enableChangeViewportSettings
                                enabled: generalSettings.enableContextMenu
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "enableChangeViewportSettings", checked);
                                    checked = Qt.binding(function() { return generalSettings.enableChangeViewportSettings; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00261")
                                checked: generalSettings.enableStreamSelection
                                enabled: generalSettings.enableContextMenu
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "enableStreamSelection", checked);
                                    checked = Qt.binding(function() { return generalSettings.enableStreamSelection; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00814")
                                checked: generalSettings.enableVideoFillMenu
                                enabled: generalSettings.enableContextMenu
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "enableVideoFillMenu", checked);
                                    checked = Qt.binding(function() { return generalSettings.enableVideoFillMenu; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00591")
                                checked: generalSettings.enableMergeViewports
                                enabled: generalSettings.enableContextMenu
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "enableMergeViewports", checked);
                                    checked = Qt.binding(function() { return generalSettings.enableMergeViewports; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00643")
                                checked: generalSettings.enableAddCamera
                                enabled: generalSettings.enableContextMenu
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "enableAddCamera", checked);
                                    checked = Qt.binding(function() { return generalSettings.enableAddCamera; });
                                }
                                Layout.fillWidth: true
                            }
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_00260")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 8

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Label {
                                    text: qsTr("LNG_00785")
                                    color: Theme.textSecondary
                                    font.bold: true
                                    font.pixelSize: 12
                                }

                                RowLayout {
                                    spacing: 8
                                    Layout.fillWidth: true

                                    Repeater {
                                        model: [
                                            { mode: "fill", label: QT_TR_NOOP("LNG_00786") },
                                            { mode: "fit", label: QT_TR_NOOP("LNG_00787") },
                                            { mode: "stretch", label: QT_TR_NOOP("LNG_00788") }
                                        ]
                                        delegate: Button {
                                            id: fillModeBtn
                                            text: qsTr(modelData.label)
                                            highlighted: generalSettings.videoFillMode === modelData.mode
                                            Layout.fillWidth: true
                                            Layout.preferredWidth: 1
                                            Layout.minimumWidth: 0
                                            implicitHeight: 34
                                            contentItem: Text {
                                                text: fillModeBtn.text
                                                color: fillModeBtn.highlighted ? Theme.accent : Theme.textSecondary
                                                font.bold: fillModeBtn.highlighted
                                                font.pixelSize: 12
                                                elide: Text.ElideRight
                                                horizontalAlignment: Text.AlignHCenter
                                                verticalAlignment: Text.AlignVCenter
                                            }
                                            background: Rectangle {
                                                radius: 6
                                                implicitHeight: 34
                                                color: fillModeBtn.down ? Theme.bgPressed : (fillModeBtn.highlighted ? Theme.bgSelected : (fillModeBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                                border.color: fillModeBtn.highlighted ? Theme.accent : (fillModeBtn.hovered ? Theme.borderStrong : Theme.border)
                                                border.width: fillModeBtn.highlighted ? 1.5 : 1
                                            }
                                            onClicked: setPersistedSetting(generalSettings, "", "videoFillMode", modelData.mode)
                                        }
                                    }
                                }

                                Text {
                                    text: qsTr("LNG_00789")
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.settingsHintFontSize
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    Layout.topMargin: 2
                                    spacing: 8

                                    Item {
                                        implicitWidth: resetViewportFillBtn.implicitWidth
                                        implicitHeight: resetViewportFillBtn.implicitHeight
                                        Layout.preferredHeight: 30

                                        Button {
                                            id: resetViewportFillBtn
                                            anchors.verticalCenter: parent.verticalCenter
                                            leftPadding: 12
                                            rightPadding: 12
                                            implicitHeight: 30
                                            enabled: rootOptionsPanel.viewportFillOverridesCount > 0
                                            opacity: enabled ? 1.0 : 0.45
                                            text: rootOptionsPanel.viewportFillOverridesCount > 0
                                                  ? (qsTr("LNG_00827") + " (" + rootOptionsPanel.viewportFillOverridesCount + ")")
                                                  : qsTr("LNG_00827")

                                            contentItem: RowLayout {
                                                spacing: 6
                                                Image {
                                                    Layout.preferredWidth: 13
                                                    Layout.preferredHeight: 13
                                                    fillMode: Image.PreserveAspectFit
                                                    sourceSize: Qt.size(26, 26)
                                                    source: "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + Theme.svg(Theme.primaryHighlight) + "' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'><polyline points='1 4 1 10 7 10'/><path d='M3.51 15a9 9 0 1 0 2.13-9.36L1 10'/></svg>"
                                                }
                                                Text {
                                                    text: resetViewportFillBtn.text
                                                    color: resetViewportFillBtn.hovered && resetViewportFillBtn.enabled ? Theme.textPrimary : Theme.primaryHighlight
                                                    font.pixelSize: 11
                                                    font.bold: true
                                                    horizontalAlignment: Text.AlignHCenter
                                                    verticalAlignment: Text.AlignVCenter
                                                }
                                            }
                                            background: Rectangle {
                                                radius: 6
                                                implicitHeight: 30
                                                color: resetViewportFillBtn.pressed ? Theme.primaryTint : (resetViewportFillBtn.hovered && resetViewportFillBtn.enabled ? Theme.primaryTint : Theme.primaryTint)
                                                border.color: resetViewportFillBtn.hovered && resetViewportFillBtn.enabled ? Theme.primaryHighlight : Theme.warnBorder
                                                border.width: 1
                                            }
                                            onClicked: {
                                                rootOptionsPanel.refreshViewportFillOverridesCount();
                                                if (rootOptionsPanel.viewportFillOverridesCount > 0) {
                                                    resetViewportFillOverridesDialog.open();
                                                }
                                            }
                                        }

                                        MouseArea {
                                            id: resetViewportFillDisabledHover
                                            anchors.fill: parent
                                            hoverEnabled: true
                                            visible: !resetViewportFillBtn.enabled
                                        }

                                        ToolTip.delay: Compact.toolTipDelay
                                        ToolTip.timeout: Compact.toolTipTimeout
                                        ToolTip.visible: resetViewportFillDisabledHover.containsMouse && !resetViewportFillBtn.enabled
                                        ToolTip.text: qsTr("LNG_00829")
                                    }

                                    Item { Layout.fillWidth: true }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: Theme.borderSubtle
                            }

                            CheckBox {
                                text: qsTr("LNG_00259")
                                checked: viewSettings.showChannelStatus
                                onToggled: {
                                    setPersistedSetting(viewSettings, "View", "showChannelStatus", checked);
                                    checked = Qt.binding(function() { return viewSettings.showChannelStatus; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00258")
                                checked: viewSettings.showCameraInfo
                                onToggled: {
                                    setPersistedSetting(viewSettings, "View", "showCameraInfo", checked);
                                    checked = Qt.binding(function() { return viewSettings.showCameraInfo; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00860")
                                checked: viewSettings.showDecodingDetails
                                palette.highlight: Theme.accent
                                onToggled: {
                                    setPersistedSetting(viewSettings, "View", "showDecodingDetails", checked);
                                    checked = Qt.binding(function() { return viewSettings.showDecodingDetails; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00257")
                                checked: viewSettings.hoverControlIcons
                                onToggled: {
                                    setPersistedSetting(viewSettings, "View", "hoverControlIcons", checked);
                                    checked = Qt.binding(function() { return viewSettings.hoverControlIcons; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00256")
                                checked: viewSettings.showInfoOnHoverOnly
                                onToggled: {
                                    setPersistedSetting(viewSettings, "View", "showInfoOnHoverOnly", checked);
                                    checked = Qt.binding(function() { return viewSettings.showInfoOnHoverOnly; });
                                }
                                Layout.fillWidth: true
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                Label {
                                    text: qsTr("LNG_00654")
                                    color: Theme.textPrimary
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    SpinBox {
                                        id: viewportBadgeFontSizeSpin
                                        from: 1
                                        to: 72
                                        stepSize: 1
                                        editable: true
                                        value: viewSettings.viewportBadgeFontSize
                                        implicitWidth: 96
                                        implicitHeight: 30

                                        onValueModified: {
                                            setPersistedSetting(viewSettings, "View", "viewportBadgeFontSize", value);
                                        }

                                        Connections {
                                            target: viewSettings
                                            function onViewportBadgeFontSizeChanged() {
                                                if (viewportBadgeFontSizeSpin.value !== viewSettings.viewportBadgeFontSize) {
                                                    viewportBadgeFontSizeSpin.value = viewSettings.viewportBadgeFontSize;
                                                }
                                            }
                                        }

                                        background: Rectangle {
                                            color: Theme.bgWindow
                                            radius: 4
                                            border.color: viewportBadgeFontSizeSpin.activeFocus ? Theme.primary : Theme.border
                                            border.width: 1
                                        }

                                        contentItem: TextInput {
                                            text: viewportBadgeFontSizeSpin.textFromValue(viewportBadgeFontSizeSpin.value, viewportBadgeFontSizeSpin.locale)
                                            font.pixelSize: 12
                                            color: Theme.textPrimary
                                            selectionColor: Theme.primary
                                            selectedTextColor: Theme.textPrimary
                                            horizontalAlignment: Qt.AlignHCenter
                                            verticalAlignment: Qt.AlignVCenter
                                            readOnly: !viewportBadgeFontSizeSpin.editable
                                            validator: viewportBadgeFontSizeSpin.validator
                                            inputMethodHints: Qt.ImhFormattedNumbersOnly
                                        }

                                        up.indicator: Rectangle {
                                            x: parent.width - width
                                            y: 0
                                            width: 24
                                            height: parent.height / 2
                                            color: viewportBadgeFontSizeSpin.up.pressed ? Theme.bgPressed : (viewportBadgeFontSizeSpin.up.hovered ? Theme.bgHover : Theme.bgPanel)
                                            border.color: Theme.border
                                            border.width: 1
                                            radius: 2

                                            Canvas {
                                                anchors.centerIn: parent
                                                width: 8
                                                height: 5
                                                onPaint: {
                                                    var ctx = getContext("2d");
                                                    ctx.clearRect(0, 0, width, height);
                                                    ctx.fillStyle = viewportBadgeFontSizeSpin.up.pressed ? Theme.svgHex(Theme.accent) : Theme.svgHex(Theme.textSecondary);
                                                    ctx.beginPath();
                                                    ctx.moveTo(width / 2, 0);
                                                    ctx.lineTo(width, height);
                                                    ctx.lineTo(0, height);
                                                    ctx.closePath();
                                                    ctx.fill();
                                                }
                                            }
                                        }

                                        down.indicator: Rectangle {
                                            x: parent.width - width
                                            y: parent.height / 2
                                            width: 24
                                            height: parent.height / 2
                                            color: viewportBadgeFontSizeSpin.down.pressed ? Theme.bgPressed : (viewportBadgeFontSizeSpin.down.hovered ? Theme.bgHover : Theme.bgPanel)
                                            border.color: Theme.border
                                            border.width: 1
                                            radius: 2

                                            Canvas {
                                                anchors.centerIn: parent
                                                width: 8
                                                height: 5
                                                onPaint: {
                                                    var ctx = getContext("2d");
                                                    ctx.clearRect(0, 0, width, height);
                                                    ctx.fillStyle = viewportBadgeFontSizeSpin.down.pressed ? Theme.svgHex(Theme.accent) : Theme.svgHex(Theme.textSecondary);
                                                    ctx.beginPath();
                                                    ctx.moveTo(0, 0);
                                                    ctx.lineTo(width, 0);
                                                    ctx.lineTo(width / 2, height);
                                                    ctx.closePath();
                                                    ctx.fill();
                                                }
                                            }
                                        }
                                    }

                                    Text {
                                        text: "px"
                                        color: Theme.textMuted
                                        font.pixelSize: Theme.settingsHintFontSize
                                    }

                                    Item {
                                        Layout.fillWidth: true
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Label {
                                        text: qsTr("LNG_00955")
                                        color: Theme.textPrimary
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        text: Math.round(actionBarTransparencySlider.value) + "%"
                                        color: Theme.accent
                                        font.pixelSize: 11
                                        font.bold: true
                                    }
                                }

                                Slider {
                                    id: actionBarTransparencySlider
                                    Layout.fillWidth: true
                                    Layout.preferredHeight: 24
                                    from: 0
                                    to: 100
                                    stepSize: 1
                                    value: (typeof rootWindow !== "undefined" && rootWindow) ? rootWindow.liveActionBarBgTransparency : viewSettings.actionBarBgTransparency

                                    Timer {
                                        id: saveActionBarTransparencyTimer
                                        interval: 220
                                        repeat: false
                                        onTriggered: {
                                            var val = Math.round(actionBarTransparencySlider.value);
                                            if (viewSettings.actionBarBgTransparency !== val) {
                                                viewSettings.actionBarBgTransparency = val;
                                            }
                                            Context.writeSetting("View", "actionBarBgTransparency", val);
                                        }
                                    }

                                    background: Rectangle {
                                        x: actionBarTransparencySlider.leftPadding
                                        y: actionBarTransparencySlider.topPadding + actionBarTransparencySlider.availableHeight / 2 - height / 2
                                        width: actionBarTransparencySlider.availableWidth
                                        height: 6
                                        radius: 3
                                        color: Theme.bgWindow
                                        border.color: Theme.border
                                        border.width: 1

                                        Rectangle {
                                            width: actionBarTransparencySlider.visualPosition * parent.width
                                            height: parent.height
                                            radius: 3
                                            color: Theme.accent
                                        }
                                    }

                                    handle: Rectangle {
                                        x: actionBarTransparencySlider.leftPadding + actionBarTransparencySlider.visualPosition * (actionBarTransparencySlider.availableWidth - width)
                                        y: actionBarTransparencySlider.topPadding + actionBarTransparencySlider.availableHeight / 2 - height / 2
                                        width: 16
                                        height: 16
                                        radius: 8
                                        color: actionBarTransparencySlider.pressed ? Theme.sliderHandlePressed : (actionBarTransparencySlider.hovered ? Theme.sliderHandleHover : Theme.primary)
                                        border.color: Theme.textPrimary
                                        border.width: actionBarTransparencySlider.pressed ? 2 : 1
                                    }

                                    onMoved: {
                                        var val = Math.round(value);
                                        if (typeof rootWindow !== "undefined" && rootWindow) {
                                            rootWindow.liveActionBarBgTransparency = val;
                                        }
                                        if (pressed) {
                                            saveActionBarTransparencyTimer.stop();
                                        } else {
                                            saveActionBarTransparencyTimer.restart();
                                        }
                                    }

                                    onPressedChanged: {
                                        if (!pressed) {
                                            saveActionBarTransparencyTimer.stop();
                                            var val = Math.round(value);
                                            if (typeof rootWindow !== "undefined" && rootWindow) {
                                                rootWindow.liveActionBarBgTransparency = val;
                                            }
                                            if (viewSettings.actionBarBgTransparency !== val) {
                                                viewSettings.actionBarBgTransparency = val;
                                            }
                                            Context.writeSetting("View", "actionBarBgTransparency", val);
                                        }
                                    }

                                    Connections {
                                        target: viewSettings
                                        function onActionBarBgTransparencyChanged() {
                                            if (!actionBarTransparencySlider.pressed && Math.round(actionBarTransparencySlider.value) !== viewSettings.actionBarBgTransparency) {
                                                actionBarTransparencySlider.value = viewSettings.actionBarBgTransparency;
                                            }
                                        }
                                    }
                                }

                                Text {
                                    text: qsTr("LNG_00956")
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.settingsHintFontSize
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }

                            CheckBox {
                                text: qsTr("LNG_00255")
                                checked: viewSettings.showTopBarByDefault
                                onToggled: {
                                    setPersistedSetting(viewSettings, "View", "showTopBarByDefault", checked);
                                    checked = Qt.binding(function() { return viewSettings.showTopBarByDefault; });
                                }
                                Layout.fillWidth: true
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                Label {
                                    text: qsTr("LNG_00587")
                                    color: Theme.textPrimary
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    TextField {
                                        id: topBarTriggerHeightField
                                        Layout.preferredWidth: 70
                                        Layout.preferredHeight: 30
                                        selectByMouse: true
                                        text: viewSettings.topBarTriggerHeight.toString()
                                        color: Theme.textPrimary
                                        font.pixelSize: 12
                                        maximumLength: 3
                                        validator: IntValidator { bottom: 1; top: 200 }
                                        background: Rectangle {
                                            color: Theme.bgWindow
                                            radius: 4
                                            border.color: topBarTriggerHeightField.activeFocus ? Theme.primary : Theme.border
                                        }
                                        Connections {
                                            target: viewSettings
                                            function onTopBarTriggerHeightChanged() {
                                                if (!topBarTriggerHeightField.activeFocus) {
                                                    var targetStr = viewSettings.topBarTriggerHeight.toString();
                                                    if (topBarTriggerHeightField.text !== targetStr) {
                                                        topBarTriggerHeightField.text = targetStr;
                                                    }
                                                }
                                            }
                                        }
                                        onTextEdited: {
                                            var val = parseInt(text);
                                            if (!isNaN(val) && val >= 1 && val <= 200) {
                                                if (viewSettings.topBarTriggerHeight !== val) {
                                                    viewSettings.topBarTriggerHeight = val;
                                                }
                                                Context.writeSetting("View", "topBarTriggerHeight", val);
                                            }
                                        }
                                        onEditingFinished: {
                                            var val = parseInt(text);
                                            if (!isNaN(val)) {
                                                if (val < 1) val = 1;
                                                if (val > 200) val = 200;
                                                viewSettings.topBarTriggerHeight = val;
                                                Context.writeSetting("View", "topBarTriggerHeight", val);
                                                text = val.toString();
                                            } else {
                                                text = viewSettings.topBarTriggerHeight.toString();
                                            }
                                        }
                                    }

                                    Text {
                                        text: "px"
                                        color: Theme.textMuted
                                        font.pixelSize: Theme.settingsHintFontSize
                                    }

                                    Item {
                                        Layout.fillWidth: true
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                Label {
                                    text: qsTr("LNG_00590")
                                    color: Theme.textPrimary
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    TextField {
                                        id: topBarPersistenceMsField
                                        Layout.preferredWidth: 70
                                        Layout.preferredHeight: 30
                                        selectByMouse: true
                                        text: viewSettings.topBarPersistenceMs.toString()
                                        color: Theme.textPrimary
                                        font.pixelSize: 12
                                        maximumLength: 5
                                        validator: IntValidator { bottom: 0; top: 10000 }
                                        background: Rectangle {
                                            color: Theme.bgWindow
                                            radius: 4
                                            border.color: topBarPersistenceMsField.activeFocus ? Theme.primary : Theme.border
                                        }
                                        Connections {
                                            target: viewSettings
                                            function onTopBarPersistenceMsChanged() {
                                                if (!topBarPersistenceMsField.activeFocus) {
                                                    var targetStr = viewSettings.topBarPersistenceMs.toString();
                                                    if (topBarPersistenceMsField.text !== targetStr) {
                                                        topBarPersistenceMsField.text = targetStr;
                                                    }
                                                }
                                            }
                                        }
                                        onTextEdited: {
                                            var val = parseInt(text);
                                            if (!isNaN(val) && val >= 0 && val <= 10000) {
                                                if (viewSettings.topBarPersistenceMs !== val) {
                                                    viewSettings.topBarPersistenceMs = val;
                                                }
                                                Context.writeSetting("View", "topBarPersistenceMs", val);
                                            }
                                        }
                                        onEditingFinished: {
                                            var val = parseInt(text);
                                            if (!isNaN(val)) {
                                                if (val < 0) val = 0;
                                                if (val > 10000) val = 10000;
                                                viewSettings.topBarPersistenceMs = val;
                                                Context.writeSetting("View", "topBarPersistenceMs", val);
                                                text = val.toString();
                                            } else {
                                                text = viewSettings.topBarPersistenceMs.toString();
                                            }
                                        }
                                    }

                                    Text {
                                        text: "ms"
                                        color: Theme.textMuted
                                        font.pixelSize: Theme.settingsHintFontSize
                                    }

                                    Item {
                                        Layout.fillWidth: true
                                    }
                                }
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8
                                    opacity: Theme.topBarAllowTransparency ? 1.0 : 0.45

                                    Label {
                                        text: qsTr("LNG_00621")
                                        color: Theme.textPrimary
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        text: Math.round(topBarTransparencySlider.value) + "%"
                                        color: Theme.accent
                                        font.pixelSize: Theme.settingsHintFontSize
                                        font.bold: true
                                    }
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10
                                    enabled: Theme.topBarAllowTransparency
                                    opacity: Theme.topBarAllowTransparency ? 1.0 : 0.45

                                    Slider {
                                        id: topBarTransparencySlider
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 24
                                        from: 0
                                        to: 100
                                        stepSize: 1
                                        value: (typeof rootWindow !== "undefined" && rootWindow) ? rootWindow.liveTopBarBgTransparency : viewSettings.topBarBgTransparency

                                        Timer {
                                            id: saveTopBarTransparencyTimer
                                            interval: 220
                                            repeat: false
                                            onTriggered: {
                                                var val = Math.round(topBarTransparencySlider.value);
                                                if (viewSettings.topBarBgTransparency !== val) {
                                                    viewSettings.topBarBgTransparency = val;
                                                }
                                                Context.writeSetting("View", "topBarBgTransparency", val);
                                            }
                                        }

                                        background: Rectangle {
                                            x: topBarTransparencySlider.leftPadding
                                            y: topBarTransparencySlider.topPadding + topBarTransparencySlider.availableHeight / 2 - height / 2
                                            width: topBarTransparencySlider.availableWidth
                                            height: 6
                                            radius: 3
                                            color: Theme.bgWindow
                                            border.color: Theme.border
                                            border.width: 1

                                            Rectangle {
                                                width: topBarTransparencySlider.visualPosition * parent.width
                                                height: parent.height
                                                radius: 3
                                                color: Theme.accent
                                            }
                                        }

                                        handle: Rectangle {
                                            x: topBarTransparencySlider.leftPadding + topBarTransparencySlider.visualPosition * (topBarTransparencySlider.availableWidth - width)
                                            y: topBarTransparencySlider.topPadding + topBarTransparencySlider.availableHeight / 2 - height / 2
                                            width: 16
                                            height: 16
                                            radius: 8
                                            color: topBarTransparencySlider.pressed ? Theme.sliderHandlePressed : (topBarTransparencySlider.hovered ? Theme.sliderHandleHover : Theme.primary)
                                            border.color: Theme.textPrimary
                                            border.width: topBarTransparencySlider.pressed ? 2 : 1
                                        }

                                        onMoved: {
                                            var val = Math.round(value);
                                            if (typeof rootWindow !== "undefined" && rootWindow) {
                                                rootWindow.liveTopBarBgTransparency = val;
                                            }
                                            if (pressed) {
                                                saveTopBarTransparencyTimer.stop();
                                            } else {
                                                saveTopBarTransparencyTimer.restart();
                                            }
                                        }

                                        onPressedChanged: {
                                            if (!pressed) {
                                                saveTopBarTransparencyTimer.stop();
                                                var val = Math.round(value);
                                                if (typeof rootWindow !== "undefined" && rootWindow) {
                                                    rootWindow.liveTopBarBgTransparency = val;
                                                }
                                                if (viewSettings.topBarBgTransparency !== val) {
                                                    viewSettings.topBarBgTransparency = val;
                                                }
                                                Context.writeSetting("View", "topBarBgTransparency", val);
                                            }
                                        }

                                        Connections {
                                            target: viewSettings
                                            function onTopBarBgTransparencyChanged() {
                                                if (!topBarTransparencySlider.pressed && Math.round(topBarTransparencySlider.value) !== viewSettings.topBarBgTransparency) {
                                                    topBarTransparencySlider.value = viewSettings.topBarBgTransparency;
                                                }
                                            }
                                        }
                                    }
                                }

                                Text {
                                    text: qsTr("LNG_00622")
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.settingsHintFontSize
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                    opacity: Theme.topBarAllowTransparency ? 1.0 : 0.55
                                }

                                Text {
                                    visible: !Theme.topBarAllowTransparency
                                    text: qsTr("LNG_01129")
                                    color: Theme.warn
                                    font.pixelSize: Theme.settingsHintFontSize
                                    font.italic: true
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }

                            CheckBox {
                                text: qsTr("LNG_00254")
                                checked: viewSettings.hideCursorWhenFullScreen
                                onToggled: {
                                    setPersistedSetting(viewSettings, "View", "hideCursorWhenFullScreen", checked);
                                    checked = Qt.binding(function() { return viewSettings.hideCursorWhenFullScreen; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00253")
                                checked: viewSettings.disableViewportZoomAnimation
                                onToggled: {
                                    setPersistedSetting(viewSettings, "View", "disableViewportZoomAnimation", checked);
                                    checked = Qt.binding(function() { return viewSettings.disableViewportZoomAnimation; });
                                }
                                Layout.fillWidth: true
                            }

                        }
                    }

                }
            }

            // PAGE 5: Import / Export Settings
            ScrollView {
                id: pageImportExportScrollView
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true

                ScrollBar.vertical: StyledScrollBar {
                    id: pageImportExportScrollBar
                    scrollView: pageImportExportScrollView
                }

                property string statusMessage: ""
                property bool statusSuccess: true

                ColumnLayout {
                    id: pageImportExportLayout
                    x: 24
                    width: pageImportExportScrollView.width - 48
                    spacing: 16

                    Text {
                        text: qsTr("LNG_00551")
                        color: Theme.settingsPageTitleColor
                        font {
                            pixelSize: Theme.settingsPageTitleSize
                            bold: true
                        }
                    }

                    Text {
                        text: qsTr("LNG_00552")
                        color: Theme.textMuted
                        font.pixelSize: Theme.settingsHintFontSize
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    // Status feedback banner
                    Rectangle {
                        visible: pageImportExportScrollView.statusMessage !== ""
                        Layout.fillWidth: true
                        implicitHeight: statusBannerRow.implicitHeight + 20
                        radius: 8
                        color: pageImportExportScrollView.statusSuccess ? Theme.okTint : Theme.dangerTint
                        border.color: pageImportExportScrollView.statusSuccess ? Theme.accent : Theme.dangerHover
                        border.width: 1

                        RowLayout {
                            id: statusBannerRow
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 10

                            Text {
                                text: pageImportExportScrollView.statusSuccess ? "✓" : "✕"
                                color: pageImportExportScrollView.statusSuccess ? Theme.accent : Theme.dangerHover
                                font.pixelSize: 14
                                font.bold: true
                            }

                            Text {
                                text: pageImportExportScrollView.statusMessage
                                color: Theme.textPrimary
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                        }
                    }

                    // Export GroupBox
                    GroupBox {
                        title: qsTr("LNG_00553")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 12

                            Text {
                                text: qsTr("LNG_00554")
                                color: Theme.textSecondary
                                font.pixelSize: Theme.settingsBodyFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            CctvButton {
                                text: qsTr("LNG_00555")
                                isCeladon: true
                                cornerRadius: 6
                                Layout.fillWidth: true
                                onClicked: {
                                    if (typeof rootWindow !== "undefined" && rootWindow && rootWindow.flushSettingsToDisk) {
                                        rootWindow.flushSettingsToDisk();
                                    }
                                    var targetPath = Context.selectExportConfigFile(qsTr("LNG_00555"), Context.defaultPicturesPath());
                                    if (targetPath && targetPath !== "") {
                                        var ok = Context.exportSettings(targetPath);
                                        pageImportExportScrollView.statusSuccess = ok;
                                        pageImportExportScrollView.statusMessage = ok
                                            ? qsTr("LNG_00561").arg(targetPath)
                                            : qsTr("LNG_00563");
                                    }
                                }
                            }
                        }
                    }

                    // Import GroupBox
                    GroupBox {
                        title: qsTr("LNG_00556")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 12

                            Text {
                                text: qsTr("LNG_00557")
                                color: Theme.textSecondary
                                font.pixelSize: Theme.settingsBodyFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            CctvButton {
                                text: qsTr("LNG_00558")
                                isCeladon: true
                                cornerRadius: 6
                                Layout.fillWidth: true
                                onClicked: {
                                    var sourcePath = Context.selectImportConfigFile(qsTr("LNG_00558"), Context.configDirPath());
                                    if (sourcePath && sourcePath !== "") {
                                        var info = Context.peekImportConfigPaths(sourcePath);
                                        if (!info || !info.valid) {
                                            pageImportExportScrollView.statusSuccess = false;
                                            pageImportExportScrollView.statusMessage = qsTr("LNG_00563");
                                            return;
                                        }
                                        importPathsDialog.sourcePath = sourcePath;
                                        importPathsDialog.fileSnapshotPath = info.importedSnapshotPath || "";
                                        importPathsDialog.fileVideoPath = info.importedVideoPath || "";
                                        importPathsDialog.fileSnapshotUsable = !!info.importedSnapshotUsable;
                                        importPathsDialog.fileVideoUsable = !!info.importedVideoUsable;
                                        importPathsDialog.selectedSnapshotPath = info.suggestedSnapshotPath || Context.defaultPicturesPath();
                                        importPathsDialog.selectedVideoPath = info.suggestedVideoPath || Context.defaultMoviesPath();
                                        importPathsDialog.open();
                                    }
                                }
                            }
                        }
                    }

                    // Active config file info GroupBox
                    GroupBox {
                        title: qsTr("LNG_00559")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 10

                            TextField {
                                id: activeConfigPathField
                                readOnly: true
                                selectByMouse: true
                                Layout.fillWidth: true
                                text: Context.config.fileName
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                background: Rectangle {
                                    color: Theme.bgWindow
                                    radius: 4
                                    border.color: activeConfigPathField.activeFocus ? Theme.accent : Theme.border
                                }
                            }

                            CctvButton {
                                text: qsTr("LNG_00560")
                                isCeladon: true
                                cornerRadius: 6
                                Layout.fillWidth: true
                                onClicked: {
                                    var dirPath = Context.configDirPath();
                                    Context.openLocalFolder(dirPath);
                                }
                            }
                        }
                    }
                }
            }

            // PAGE 6: Changelog
            ScrollView {
                id: page5ScrollView
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true

                ScrollBar.vertical: StyledScrollBar {
                    id: page5ScrollBar
                    scrollView: page5ScrollView
                }

                ColumnLayout {
                    id: page5Layout
                    x: 24
                    width: page5ScrollView.width - 48
                    spacing: 20

                    Text {
                        text: qsTr("LNG_00228")
                        color: Theme.settingsPageTitleColor
                        font {
                            pixelSize: Theme.settingsPageTitleSize
                            bold: true
                        }
                    }

                    Text {
                        text: qsTr("LNG_00227")
                        color: Theme.textMuted
                        font.pixelSize: Theme.settingsHintFontSize
                        wrapMode: Text.WordWrap
                        Layout.fillWidth: true
                    }

                    // Repeater rendering each version entry beautifully
                    Repeater {
                        model: rootOptionsPanel.changelogData
                        delegate: ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 10
                            Layout.bottomMargin: 16

                            RowLayout {
                                Layout.fillWidth: true
                                Text {
                                    text: modelData.version
                                    color: Theme.accent
                                    font {
                                        pixelSize: 14
                                        bold: true
                                    }
                                }
                                Item { Layout.fillWidth: true }
                                Text {
                                    text: modelData.date
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.settingsHintFontSize
                                }
                            }

                            // Divider line
                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: Theme.border
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                Layout.leftMargin: 8

                                Repeater {
                                    model: modelData.changes
                                    delegate: RowLayout {
                                        Layout.fillWidth: true
                                        spacing: 8
                                        Text {
                                            text: "•"
                                            color: Theme.accent
                                            font.pixelSize: 14
                                            Layout.alignment: Qt.AlignTop
                                        }
                                        Text {
                                            text: qsTr(modelData)
                                            color: Theme.textBright
                                            font.pixelSize: 12
                                            wrapMode: Text.WordWrap
                                            Layout.fillWidth: true
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // PAGE 9: Decoding & Quality
            ScrollView {
                id: pageDecodingScrollView
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true

                ScrollBar.vertical: StyledScrollBar {
                    id: pageDecodingScrollBar
                    scrollView: pageDecodingScrollView
                }

                ColumnLayout {
                    id: decodingPageLayout
                    x: 24
                    width: pageDecodingScrollView.width - 48
                    spacing: 20

                    Text {
                        text: qsTr("LNG_00889")
                        color: Theme.settingsPageTitleColor
                        font.pixelSize: Theme.settingsPageTitleSize
                        font.bold: true
                    }

                    GroupBox {
                        id: gpuDecodingGroup
                        title: qsTr("LNG_00837")
                        Layout.fillWidth: true

                        property string liveActivity: ""
                        onVisibleChanged: {
                            if (visible && generalSettings.videoDecodingMode === "auto" && !VideoDecoding.checked && !VideoDecoding.checking) {
                                VideoDecoding.check();
                            }
                        }

                        Timer {
                            interval: 1000
                            repeat: true
                            triggeredOnStart: true
                            running: pagesStack.currentIndex === 9 && rootOptionsPanel.visible
                            onTriggered: {
                                gpuDecodingGroup.liveActivity = VideoDecoding.activity();
                                VideoDecoding.refreshStats();
                            }
                        }

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: RowLayout {
                            x: Theme.settingsSectionTitleInsideCard ? gpuDecodingGroup.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            spacing: 6
                            Text {
                                text: gpuDecodingGroup.title
                                color: Theme.settingsSectionTitleColor
                                font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                                font.pixelSize: Theme.settingsSectionTitleSize
                            }
                            Button {
                                id: gpuInfoBtn
                                implicitWidth: 18
                                implicitHeight: 18
                                contentItem: Text {
                                    text: "i"
                                    color: gpuInfoBtn.hovered ? Theme.bgWindow : Theme.accent
                                    font.pixelSize: 11
                                    font.bold: true
                                    horizontalAlignment: Text.AlignHCenter
                                    verticalAlignment: Text.AlignVCenter
                                }
                                background: Rectangle {
                                    radius: 9
                                    color: gpuInfoBtn.hovered ? Theme.accent : Theme.bgSurface
                                    border.color: Theme.accent
                                    border.width: 1
                                }
                                onClicked: gpuInfoPopup.open()
                                ToolTip.delay: Compact.toolTipDelay
                                ToolTip.timeout: Compact.toolTipTimeout
                                ToolTip.visible: gpuInfoBtn.hovered
                                ToolTip.text: qsTr("LNG_00854")
                            }
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 10

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Repeater {
                                    model: ["cpu", "auto"]
                                    delegate: Button {
                                        id: gpuModeBtn
                                        text: modelData === "cpu" ? qsTr("LNG_00838") : qsTr("LNG_00839")
                                        highlighted: generalSettings.videoDecodingMode === modelData
                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 1
                                        implicitHeight: 34
                                        contentItem: Text {
                                            text: gpuModeBtn.text
                                            color: gpuModeBtn.highlighted ? (modelData === "auto" ? Theme.ok : Theme.accent) : Theme.textSecondary
                                            font.bold: gpuModeBtn.highlighted
                                            font.pixelSize: 12
                                            elide: Text.ElideRight
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            radius: 6
                                            color: gpuModeBtn.down ? Theme.bgPressed : (gpuModeBtn.highlighted ? (modelData === "auto" ? Theme.okTint : Theme.bgSelected) : (gpuModeBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                            border.color: gpuModeBtn.highlighted ? (modelData === "auto" ? Theme.ok : Theme.accent) : Theme.border
                                            border.width: gpuModeBtn.highlighted ? 1.5 : 1
                                        }
                                        onClicked: {
                                            setPersistedSetting(generalSettings, "", "videoDecodingMode", modelData);
                                            if (modelData === "auto" && !VideoDecoding.checked && !VideoDecoding.checking) {
                                                VideoDecoding.check();
                                            }
                                        }
                                    }
                                }
                            }

                            // ALWAYS visible and enabled even when global mode is CPU (applies to per-layout Force GPU views too!)
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 4

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10

                                    Label {
                                        text: qsTr("LNG_00891")
                                        color: Theme.textBright
                                        Layout.fillWidth: true
                                        wrapMode: Text.WordWrap
                                    }

                                    RowLayout {
                                        spacing: 4

                                        Button {
                                            id: maxGpuSlotsMinus
                                            implicitWidth: 26
                                            implicitHeight: 28
                                            enabled: generalSettings.maxGpuSlots > 1
                                            contentItem: Text {
                                                text: "\u2212"
                                                color: maxGpuSlotsMinus.enabled ? (maxGpuSlotsMinus.hovered ? Theme.accent : Theme.textSecondary) : Theme.textSubtle
                                                font.pixelSize: 13
                                                font.bold: true
                                                horizontalAlignment: Text.AlignHCenter
                                                verticalAlignment: Text.AlignVCenter
                                            }
                                            background: Rectangle {
                                                radius: 4
                                                color: maxGpuSlotsMinus.down ? Theme.bgSelected : (maxGpuSlotsMinus.hovered && maxGpuSlotsMinus.enabled ? Theme.border : Theme.bgSurface)
                                                border.color: maxGpuSlotsMinus.hovered && maxGpuSlotsMinus.enabled ? Theme.accent : Theme.border
                                                border.width: 1
                                            }
                                            onClicked: {
                                                var next = Math.max(1, generalSettings.maxGpuSlots - 1);
                                                setPersistedSetting(generalSettings, "", "maxGpuSlots", next);
                                                VideoDecoding.maxHwDecoders = next;
                                                maxGpuSlotsField.text = String(next);
                                            }
                                        }

                                        TextField {
                                            id: maxGpuSlotsField
                                            implicitWidth: 56
                                            implicitHeight: 28
                                            horizontalAlignment: TextInput.AlignHCenter
                                            selectByMouse: true
                                            text: String(generalSettings.maxGpuSlots)
                                            color: Theme.textPrimary
                                            font.pixelSize: 12
                                            maximumLength: 2
                                            validator: IntValidator { bottom: 1; top: 64 }
                                            background: Rectangle {
                                                color: Theme.bgWindow
                                                radius: 4
                                                border.color: maxGpuSlotsField.activeFocus ? Theme.primary : Theme.border
                                            }
                                            onEditingFinished: {
                                                var val = parseInt(text, 10);
                                                if (isNaN(val)) val = generalSettings.maxGpuSlots;
                                                val = Math.max(1, Math.min(64, val));
                                                text = String(val);
                                                setPersistedSetting(generalSettings, "", "maxGpuSlots", val);
                                                VideoDecoding.maxHwDecoders = val;
                                            }
                                            Connections {
                                                target: generalSettings
                                                function onMaxGpuSlotsChanged() {
                                                    if (!maxGpuSlotsField.activeFocus) {
                                                        maxGpuSlotsField.text = String(generalSettings.maxGpuSlots);
                                                    }
                                                }
                                            }
                                        }

                                        Button {
                                            id: maxGpuSlotsPlus
                                            implicitWidth: 26
                                            implicitHeight: 28
                                            enabled: generalSettings.maxGpuSlots < 64
                                            contentItem: Text {
                                                text: "+"
                                                color: maxGpuSlotsPlus.enabled ? (maxGpuSlotsPlus.hovered ? Theme.accent : Theme.textSecondary) : Theme.textSubtle
                                                font.pixelSize: 13
                                                font.bold: true
                                                horizontalAlignment: Text.AlignHCenter
                                                verticalAlignment: Text.AlignVCenter
                                            }
                                            background: Rectangle {
                                                radius: 4
                                                color: maxGpuSlotsPlus.down ? Theme.bgSelected : (maxGpuSlotsPlus.hovered && maxGpuSlotsPlus.enabled ? Theme.border : Theme.bgSurface)
                                                border.color: maxGpuSlotsPlus.hovered && maxGpuSlotsPlus.enabled ? Theme.accent : Theme.border
                                                border.width: 1
                                            }
                                            onClicked: {
                                                var next = Math.min(64, generalSettings.maxGpuSlots + 1);
                                                setPersistedSetting(generalSettings, "", "maxGpuSlots", next);
                                                VideoDecoding.maxHwDecoders = next;
                                                maxGpuSlotsField.text = String(next);
                                            }
                                        }
                                    }
                                }

                                Text {
                                    text: qsTr("LNG_00892")
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.settingsHintFontSize
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: Theme.borderSubtle
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10
                                visible: generalSettings.videoDecodingMode === "auto"

                                Label {
                                    text: qsTr("LNG_00840")
                                    color: Theme.textBright
                                    Layout.fillWidth: true
                                    wrapMode: Text.WordWrap
                                }

                                RowLayout {
                                    spacing: 4

                                    Button {
                                        id: maxGpuStreamsMinus
                                        implicitWidth: 26
                                        implicitHeight: 28
                                        enabled: generalSettings.maxGpuStreams > 1
                                        contentItem: Text {
                                            text: "\u2212"
                                            color: maxGpuStreamsMinus.enabled ? (maxGpuStreamsMinus.hovered ? Theme.accent : Theme.textSecondary) : Theme.textSubtle
                                            font.pixelSize: 13
                                            font.bold: true
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            radius: 4
                                            color: maxGpuStreamsMinus.down ? Theme.bgSelected : (maxGpuStreamsMinus.hovered && maxGpuStreamsMinus.enabled ? Theme.border : Theme.bgSurface)
                                            border.color: maxGpuStreamsMinus.hovered && maxGpuStreamsMinus.enabled ? Theme.accent : Theme.border
                                            border.width: 1
                                        }
                                        onClicked: {
                                            var next = Math.max(1, generalSettings.maxGpuStreams - 1);
                                            setPersistedSetting(generalSettings, "", "maxGpuStreams", next);
                                            maxGpuStreamsField.text = String(next);
                                        }
                                    }

                                    TextField {
                                        id: maxGpuStreamsField
                                        implicitWidth: 56
                                        implicitHeight: 28
                                        horizontalAlignment: TextInput.AlignHCenter
                                        selectByMouse: true
                                        text: String(generalSettings.maxGpuStreams)
                                        color: Theme.textPrimary
                                        font.pixelSize: 12
                                        maximumLength: 2
                                        validator: IntValidator { bottom: 1; top: 64 }
                                        background: Rectangle {
                                            color: Theme.bgWindow
                                            radius: 4
                                            border.color: maxGpuStreamsField.activeFocus ? Theme.primary : Theme.border
                                        }
                                        onEditingFinished: {
                                            var val = parseInt(text, 10);
                                            if (isNaN(val)) val = generalSettings.maxGpuStreams;
                                            val = Math.max(1, Math.min(64, val));
                                            text = String(val);
                                            setPersistedSetting(generalSettings, "", "maxGpuStreams", val);
                                        }
                                        Connections {
                                            target: generalSettings
                                            function onMaxGpuStreamsChanged() {
                                                if (!maxGpuStreamsField.activeFocus) {
                                                    maxGpuStreamsField.text = String(generalSettings.maxGpuStreams);
                                                }
                                            }
                                        }
                                    }

                                    Button {
                                        id: maxGpuStreamsPlus
                                        implicitWidth: 26
                                        implicitHeight: 28
                                        enabled: generalSettings.maxGpuStreams < 64
                                        contentItem: Text {
                                            text: "+"
                                            color: maxGpuStreamsPlus.enabled ? (maxGpuStreamsPlus.hovered ? Theme.accent : Theme.textSecondary) : Theme.textSubtle
                                            font.pixelSize: 13
                                            font.bold: true
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            radius: 4
                                            color: maxGpuStreamsPlus.down ? Theme.bgSelected : (maxGpuStreamsPlus.hovered && maxGpuStreamsPlus.enabled ? Theme.border : Theme.bgSurface)
                                            border.color: maxGpuStreamsPlus.hovered && maxGpuStreamsPlus.enabled ? Theme.accent : Theme.border
                                            border.width: 1
                                        }
                                        onClicked: {
                                            var next = Math.min(64, generalSettings.maxGpuStreams + 1);
                                            setPersistedSetting(generalSettings, "", "maxGpuStreams", next);
                                            maxGpuStreamsField.text = String(next);
                                        }
                                    }
                                }
                            }

                            CheckBox {
                                text: qsTr("LNG_00841")
                                checked: generalSettings.allowGpuInAuxiliary
                                palette.highlight: Theme.accent
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "allowGpuInAuxiliary", checked);
                                    checked = Qt.binding(function() { return generalSettings.allowGpuInAuxiliary; });
                                }
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                text: qsTr("LNG_00860")
                                checked: viewSettings.showDecodingDetails
                                palette.highlight: Theme.accent
                                onToggled: {
                                    setPersistedSetting(viewSettings, "View", "showDecodingDetails", checked);
                                    checked = Qt.binding(function() { return viewSettings.showDecodingDetails; });
                                }
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: Theme.borderSubtle
                            }

                            Text {
                                Layout.fillWidth: true
                                color: Theme.textSecondary
                                font.pixelSize: Theme.settingsBodyFontSize
                                wrapMode: Text.WordWrap
                                text: qsTr("LNG_00842").arg(VideoDecoding.graphicsCards.length > 0 ? VideoDecoding.graphicsCards.join(", ") : qsTr("LNG_00843"))
                            }

                            Text {
                                Layout.fillWidth: true
                                color: VideoDecoding.probeCrashed ? Theme.danger : (!VideoDecoding.checked ? Theme.textMuted : (VideoDecoding.hardwareDecoder !== "" ? Theme.ok : Theme.warn))
                                font.pixelSize: 11
                                wrapMode: Text.WordWrap
                                text: {
                                    if (VideoDecoding.probeCrashed) return qsTr("LNG_00852");
                                    if (VideoDecoding.checking) return qsTr("LNG_00844");
                                    if (!VideoDecoding.checked) return qsTr("LNG_00845").arg("—");
                                    if (VideoDecoding.hardwareDecoder !== "") return qsTr("LNG_00845").arg(VideoDecoding.hardwareDecoder);
                                    return qsTr("LNG_00846");
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                color: VideoDecoding.vramGuardActive ? Theme.warn : Theme.textMuted
                                font.pixelSize: 11
                                text: qsTr("LNG_00847").arg(VideoDecoding.activeHwDecoders).arg(VideoDecoding.maxHwDecoders)
                                      + (VideoDecoding.vramGuardActive ? " (VRAM limit)" : "")
                                      + "  •  "
                                      + (gpuDecodingGroup.liveActivity === "gpu" ? qsTr("LNG_00848")
                                         : (gpuDecodingGroup.liveActivity === "cpu" ? qsTr("LNG_00849")
                                            : (gpuDecodingGroup.liveActivity === "mixed" ? qsTr("LNG_00850") : qsTr("LNG_00851"))))
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                color: Theme.primaryTint
                                border.color: Theme.warnBorder
                                border.width: 1
                                radius: 6
                                implicitHeight: gpuWarnText.implicitHeight + 12

                                Text {
                                    id: gpuWarnText
                                    anchors.fill: parent
                                    anchors.margins: 6
                                    text: qsTr("LNG_00853")
                                    color: Theme.warn
                                    font.pixelSize: 11
                                    wrapMode: Text.WordWrap
                                }
                            }
                        }
                    }

                    // Performance Profile for weaker machines (cleanly separated from CPU/GPU decoding!)
                    GroupBox {
                        title: qsTr("LNG_00957")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 10

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Repeater {
                                    model: ["normal", "eco", "ultra_eco"]
                                    delegate: Button {
                                        id: perfBtn
                                        text: modelData === "normal" ? qsTr("LNG_00958") : (modelData === "eco" ? (qsTr("LNG_00959") + " (" + generalSettings.ecoMaxFps + " FPS)") : qsTr("LNG_00960"))
                                        highlighted: generalSettings.performanceProfile === modelData
                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 1
                                        implicitHeight: 34
                                        contentItem: Text {
                                            text: perfBtn.text
                                            color: perfBtn.highlighted
                                                ? (modelData === "eco" ? Theme.ok : (modelData === "ultra_eco" ? Theme.primaryTextSoft : Theme.accent))
                                                : Theme.textSecondary
                                            font.bold: perfBtn.highlighted
                                            font.pixelSize: 12
                                            elide: Text.ElideRight
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            radius: 6
                                            color: perfBtn.down ? Theme.bgPressed
                                                : (perfBtn.highlighted
                                                    ? (modelData === "eco" ? Theme.okTint : (modelData === "ultra_eco" ? Theme.primaryTint : Theme.bgSelected))
                                                    : (perfBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                            border.color: perfBtn.highlighted
                                                ? (modelData === "eco" ? Theme.ok : (modelData === "ultra_eco" ? Theme.primary : Theme.accent))
                                                : Theme.border
                                            border.width: perfBtn.highlighted ? 1.5 : 1
                                        }
                                        onClicked: setPersistedSetting(generalSettings, "", "performanceProfile", modelData)
                                    }
                                }
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8
                                visible: generalSettings.performanceProfile === "eco"

                                Text {
                                    text: qsTr("LNG_00989")
                                    color: Theme.textSecondary
                                    font.pixelSize: Theme.settingsBodyFontSize
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    spacing: 4
                                    Repeater {
                                        model: [5, 8, 10, 12, 15]
                                        delegate: Button {
                                            id: ecoFpsBtn
                                            text: String(modelData)
                                            highlighted: generalSettings.ecoMaxFps === modelData
                                            implicitWidth: 38
                                            implicitHeight: 28
                                            contentItem: Text {
                                                text: ecoFpsBtn.text
                                                color: ecoFpsBtn.highlighted ? Theme.ok : Theme.textSecondary
                                                font.bold: ecoFpsBtn.highlighted
                                                font.pixelSize: 11
                                                horizontalAlignment: Text.AlignHCenter
                                                verticalAlignment: Text.AlignVCenter
                                            }
                                            background: Rectangle {
                                                radius: 5
                                                color: ecoFpsBtn.down ? Theme.bgPressed
                                                    : (ecoFpsBtn.highlighted ? Theme.okTint
                                                        : (ecoFpsBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                                border.color: ecoFpsBtn.highlighted ? Theme.ok : Theme.border
                                                border.width: ecoFpsBtn.highlighted ? 1.5 : 1
                                            }
                                            onClicked: setPersistedSetting(generalSettings, "", "ecoMaxFps", modelData)
                                        }
                                    }
                                }
                            }

                            Text {
                                text: qsTr("LNG_00961")
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 1
                                color: Theme.borderSubtle
                            }

                            CheckBox {
                                text: qsTr("LNG_00962")
                                checked: generalSettings.pauseRenderWhenMinimized
                                onToggled: {
                                    setPersistedSetting(generalSettings, "", "pauseRenderWhenMinimized", checked);
                                    checked = Qt.binding(function() { return generalSettings.pauseRenderWhenMinimized; });
                                }
                                Layout.fillWidth: true
                            }

                            Text {
                                text: qsTr("LNG_00963")
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                        }
                    }

                    // Global Camera Stream switcher (Auto / Main / Sub)
                    GroupBox {
                        title: qsTr("LNG_00861")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 8

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Repeater {
                                    model: ["auto", "main", "sub"]
                                    delegate: Button {
                                        id: gStreamBtn
                                        text: modelData === "auto" ? qsTr("LNG_00862") : (modelData === "main" ? qsTr("LNG_00863") : qsTr("LNG_00864"))
                                        highlighted: generalSettings.liveStreamMode === modelData
                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 1
                                        implicitHeight: 34
                                        contentItem: Text {
                                            text: gStreamBtn.text
                                            color: gStreamBtn.highlighted ? Theme.accent : Theme.textSecondary
                                            font.bold: gStreamBtn.highlighted
                                            font.pixelSize: 12
                                            elide: Text.ElideRight
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            radius: 6
                                            color: gStreamBtn.down ? Theme.bgPressed : (gStreamBtn.highlighted ? Theme.bgSelected : (gStreamBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                            border.color: gStreamBtn.highlighted ? Theme.accent : Theme.border
                                            border.width: gStreamBtn.highlighted ? 1.5 : 1
                                        }
                                        onClicked: rootWindow.setLiveStreamModeForAll(modelData)
                                    }
                                }
                            }

                            Text {
                                text: qsTr("LNG_00865")
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                        }
                    }
                }
            }

            // PAGE 10: Remote Control (LAN HTTPS/HTTP Web Panel)
            ScrollView {
                id: pageRemoteScrollView
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true

                ScrollBar.vertical: StyledScrollBar {
                    id: pageRemoteScrollBar
                    scrollView: pageRemoteScrollView
                }

                ColumnLayout {
                    id: remotePageCol
                    x: 24
                    width: pageRemoteScrollView.width - 48
                    spacing: 20

                    property bool isSyncingForm: false
                    property bool selectedUseHttps: true
                    property bool showPassword: false
                    property bool startFailed: false
                    property bool certRegenOk: false
                    property bool copiedFeedback: false
                    property bool aclSavedFeedback: false
                    property var allowValidation: ({ valid: true, count: 0, invalidLines: [], hasPublicOrWildcard: false })
                    property var blockValidation: ({ valid: true, count: 0, invalidLines: [], hasPublicOrWildcard: false })
                    property var testIpResult: ({ valid: false, allowed: false, reason: "", matchedRule: "" })
                    property string auditLogCategory: "all"
                    property var auditLogRows: []
                    readonly property int minimumPasswordLength: 8
                    readonly property bool hasStoredPassword: rootWindow.remoteSettings.passwordHash !== ""
                                                              && rcUserField.text.trim() === rootWindow.remoteSettings.username
                                                              && rcPassField.text === ""

                    function refreshAuditLogs() {
                        if (Context.isAuxiliary) {
                            auditLogRows = [];
                            return;
                        }
                        var q = (typeof rcAuditSearchField !== "undefined" && rcAuditSearchField) ? rcAuditSearchField.text : "";
                        auditLogRows = RemoteControl.queryAuditLogs(auditLogCategory, q, 300);
                    }

                    function auditBadgeLabel(entryType) {
                        switch (String(entryType || "")) {
                        case "login_ok": return "LOGIN OK";
                        case "login_fail": return "LOGIN FAIL";
                        case "login_locked": return "LOCKED";
                        case "ip_blocked": return "BLOCKED";
                        case "config_export": return "CONFIG EXP";
                        case "config_import": return "CONFIG IMP";
                        case "backup_create": return "BACKUP NEW";
                        case "backup_download": return "BACKUP DL";
                        case "backup_restore": return "RESTORE";
                        case "diagnostic_log": return "DIAG LOG";
                        case "grid_snapshots": return "SNAPSHOTS";
                        case "server_start": return "STARTED";
                        case "server_stop": return "STOPPED";
                        default: return "ACTION";
                        }
                    }

                    function auditBadgeColor(entryType) {
                        switch (String(entryType || "")) {
                        case "login_ok": return Theme.ok;
                        case "login_fail":
                        case "login_locked":
                        case "ip_blocked": return Theme.danger;
                        case "server_start":
                        case "server_stop": return Theme.warn;
                        default: return Theme.accent;
                        }
                    }

                    function auditBadgeBg(entryType) {
                        switch (String(entryType || "")) {
                        case "login_ok": return Theme.okTint;
                        case "login_fail":
                        case "login_locked":
                        case "ip_blocked": return Theme.dangerTint;
                        case "server_start":
                        case "server_stop": return Theme.warnTint;
                        default: return "#10262a";
                        }
                    }

                    Connections {
                        target: RemoteControl
                        function onAuditLogChanged() {
                            if (rootOptionsPanel.visible) {
                                remotePageCol.refreshAuditLogs();
                            }
                        }
                        function onRemoteConfigChangedByCli() {
                            remotePageCol.syncRemoteForm();
                        }
                    }

                    Connections {
                        target: Context
                        function onConfigFileChanged() {
                            if (remotePageCol.isSyncingForm) {
                                return;
                            }
                            if (rcStationNameField.activeFocus || rcUserField.activeFocus || rcPassField.activeFocus
                                || rcPortField.activeFocus || rcCertPathField.activeFocus || rcKeyPathField.activeFocus
                                || rcAllowIpsArea.activeFocus || rcBlockIpsArea.activeFocus) {
                                return;
                            }
                            Qt.callLater(remotePageCol.syncRemoteForm);
                        }
                    }

                    function refreshAclValidation() {
                        allowValidation = RemoteControl.validateIpRules(rcAllowIpsArea.text);
                        blockValidation = RemoteControl.validateIpRules(rcBlockIpsArea.text);
                        refreshIpTest();
                    }

                    function refreshIpTest() {
                        var q = rcTestIpField.text.trim();
                        if (q === "") {
                            testIpResult = ({ valid: false, allowed: false, reason: "", matchedRule: "" });
                        } else {
                            testIpResult = RemoteControl.testIpAddress(
                                q, rcAllowPrivateChk.checked, rcAllowLoopbackChk.checked,
                                rcAllowIpsArea.text, rcBlockIpsArea.text
                            );
                        }
                    }

                    function syncRemoteForm() {
                        if (typeof rootWindow === "undefined" || !rootWindow || !rootWindow.remoteSettings) {
                            return;
                        }
                        isSyncingForm = true;
                        try {
                            selectedUseHttps = (rootWindow.remoteSettings.useHttps !== undefined)
                                ? !!rootWindow.remoteSettings.useHttps
                                : true;
                            rcStationNameField.text = rootWindow.remoteSettings.stationName || "";
                            rcUserField.text = rootWindow.remoteSettings.username || "";
                            rcPassField.text = rootWindow.remoteSettings.password || "";
                            var savedPort = rootWindow.remoteSettings.port;
                            rcPortField.text = String((savedPort >= 1024 && savedPort <= 65535) ? savedPort : 8787);
                            rcCertPathField.text = rootWindow.remoteSettings.certPath || "";
                            rcKeyPathField.text = rootWindow.remoteSettings.keyPath || "";
                            rcAllowPrivateChk.checked = (rootWindow.remoteSettings.allowPrivateNetworks !== false);
                            rcAllowLoopbackChk.checked = (rootWindow.remoteSettings.allowLoopback !== false);
                            rcAllowIpsArea.text = rootWindow.remoteSettings.allowedIps || "";
                            rcBlockIpsArea.text = rootWindow.remoteSettings.blockedIps || "";
                            showPassword = false;
                            aclSavedFeedback = false;
                            refreshAclValidation();
                            refreshAuditLogs();
                        } finally {
                            isSyncingForm = false;
                        }
                    }

                    function commitAclIfValid(showFeedback) {
                        if (isSyncingForm || Context.isAuxiliary) {
                            return;
                        }
                        if (typeof rootWindow === "undefined" || !rootWindow || !rootWindow.remoteSettings) {
                            return;
                        }
                        refreshAclValidation();
                        if (!allowValidation.valid || !blockValidation.valid) {
                            return;
                        }
                        var curPriv = !!rcAllowPrivateChk.checked;
                        var curLoop = !!rcAllowLoopbackChk.checked;
                        var curAllow = String(rcAllowIpsArea.text || "");
                        var curBlock = String(rcBlockIpsArea.text || "");
                        var changed = (curPriv !== (rootWindow.remoteSettings.allowPrivateNetworks !== false))
                            || (curLoop !== (rootWindow.remoteSettings.allowLoopback !== false))
                            || (curAllow !== String(rootWindow.remoteSettings.allowedIps || ""))
                            || (curBlock !== String(rootWindow.remoteSettings.blockedIps || ""));
                        if (changed || showFeedback) {
                            rootWindow.saveRemoteAccessPolicy(curPriv, curLoop, curAllow, curBlock);
                        }
                        if (showFeedback) {
                            aclSavedFeedback = true;
                            aclSavedResetTimer.restart();
                        }
                    }

                    function persistDraft() {
                        if (isSyncingForm || RemoteControl.running) {
                            return;
                        }
                        rootWindow.saveRemoteFormDraft(
                            rcUserField.text,
                            rcPassField.text,
                            rcPortField.text,
                            selectedUseHttps,
                            rcCertPathField.text,
                            rcKeyPathField.text
                        );
                    }

                    Component.onCompleted: syncRemoteForm()

                    Timer {
                        id: aclSavedResetTimer
                        interval: 2500
                        repeat: false
                        onTriggered: remotePageCol.aclSavedFeedback = false
                    }

                    Timer {
                        id: copiedResetTimer
                        interval: 2000
                        repeat: false
                        onTriggered: remotePageCol.copiedFeedback = false
                    }

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Text {
                            text: qsTr("LNG_00890")
                            color: Theme.settingsPageTitleColor
                            font.pixelSize: Theme.settingsPageTitleSize
                            font.bold: true
                        }

                        Rectangle {
                            radius: 10
                            color: RemoteControl.running ? Theme.okTint : Theme.bgSurface
                            border.color: RemoteControl.running ? Theme.ok : Theme.border
                            border.width: 1
                            implicitWidth: rcStateLabel.implicitWidth + 16
                            implicitHeight: 22

                            Text {
                                id: rcStateLabel
                                anchors.centerIn: parent
                                text: RemoteControl.running
                                    ? (qsTr("LNG_00919") + " • " + (RemoteControl.useHttps ? "HTTPS" : "HTTP"))
                                    : qsTr("LNG_00920")
                                color: RemoteControl.running ? Theme.ok : Theme.textMuted
                                font.pixelSize: 10
                                font.bold: true
                            }
                        }

                        Item { Layout.fillWidth: true }
                    }

                    Rectangle {
                        visible: Context.isAuxiliary
                        Layout.fillWidth: true
                        color: Theme.bgPanel
                        border.color: Theme.border
                        border.width: 1
                        radius: 8
                        implicitHeight: auxNoticeText.implicitHeight + 24

                        Text {
                            id: auxNoticeText
                            anchors.fill: parent
                            anchors.margins: 12
                            text: qsTr("LNG_00911")
                            color: Theme.textMuted
                            font.pixelSize: Theme.settingsHintFontSize
                            wrapMode: Text.WordWrap
                        }
                    }

                    // Protocol & TLS Security card
                    GroupBox {
                        visible: !Context.isAuxiliary
                        title: qsTr("LNG_00899")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 10

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Repeater {
                                    model: [true, false]
                                    delegate: Button {
                                        id: protoBtn
                                        text: modelData ? qsTr("LNG_00900") : qsTr("LNG_00901")
                                        enabled: !RemoteControl.running
                                        highlighted: remotePageCol.selectedUseHttps === modelData
                                        Layout.fillWidth: true
                                        Layout.preferredWidth: 1
                                        implicitHeight: 34
                                        contentItem: Text {
                                            text: protoBtn.text
                                            color: !protoBtn.enabled && !protoBtn.highlighted ? Theme.textDisabled
                                                   : (protoBtn.highlighted ? (modelData ? Theme.ok : Theme.warn) : Theme.textSecondary)
                                            font.bold: protoBtn.highlighted
                                            font.pixelSize: 12
                                            elide: Text.ElideRight
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            radius: 6
                                            color: protoBtn.highlighted ? (modelData ? Theme.okTint : Theme.primaryTint)
                                                   : (protoBtn.hovered && protoBtn.enabled ? Theme.border : Theme.bgSurface)
                                            border.color: protoBtn.highlighted ? (modelData ? Theme.ok : Theme.warn) : Theme.border
                                            border.width: protoBtn.highlighted ? 1.5 : 1
                                        }
                                        onClicked: {
                                            remotePageCol.selectedUseHttps = modelData;
                                            remotePageCol.persistDraft();
                                        }
                                    }
                                }
                            }

                            Text {
                                visible: remotePageCol.selectedUseHttps && !RemoteControl.sslSupported
                                text: qsTr("LNG_00908")
                                color: Theme.danger
                                font.pixelSize: 11
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            ColumnLayout {
                                visible: remotePageCol.selectedUseHttps
                                Layout.fillWidth: true
                                spacing: 8

                                Text {
                                    visible: RemoteControl.certFingerprint !== ""
                                    text: qsTr("LNG_00903").arg(RemoteControl.certFingerprint)
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.settingsHintFontSize
                                    font.family: "monospace"
                                    wrapMode: Text.WrapAnywhere
                                    Layout.fillWidth: true
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 10

                                    Button {
                                        id: regenCertBtn
                                        text: qsTr("LNG_00904")
                                        enabled: !RemoteControl.running && RemoteControl.sslSupported
                                        implicitHeight: 30
                                        leftPadding: 14
                                        rightPadding: 14
                                        contentItem: Text {
                                            text: regenCertBtn.text
                                            color: regenCertBtn.enabled ? Theme.textBright : Theme.textDisabled
                                            font.pixelSize: 12
                                            font.bold: true
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            radius: 6
                                            color: !regenCertBtn.enabled ? Theme.bgPanel : (regenCertBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                                            border.color: regenCertBtn.hovered && regenCertBtn.enabled ? Theme.accent : Theme.border
                                            border.width: 1
                                        }
                                        onClicked: {
                                            remotePageCol.certRegenOk = RemoteControl.regenerateSelfSignedCert();
                                            remotePageCol.startFailed = !remotePageCol.certRegenOk;
                                        }
                                    }

                                    Text {
                                        visible: remotePageCol.certRegenOk
                                        text: qsTr("LNG_00921")
                                        color: Theme.ok
                                        font.pixelSize: 11
                                        Layout.fillWidth: true
                                    }
                                }

                                Text {
                                    text: qsTr("LNG_00924")
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.settingsHintFontSize
                                    font.bold: true
                                }

                                GridLayout {
                                    Layout.fillWidth: true
                                    columns: 2
                                    columnSpacing: 10
                                    rowSpacing: 6

                                    Label { text: qsTr("LNG_00905"); color: Theme.textBright }
                                    TextField {
                                        id: rcCertPathField
                                        Layout.fillWidth: true
                                        readOnly: RemoteControl.running
                                        selectByMouse: true
                                        color: RemoteControl.running ? Theme.textSecondary : Theme.textPrimary
                                        font.pixelSize: 12
                                        onTextEdited: remotePageCol.persistDraft()
                                        background: Rectangle {
                                            color: RemoteControl.running ? Theme.bgSidebar : Theme.bgWindow
                                            radius: 4
                                            border.color: rcCertPathField.activeFocus ? Theme.primary : Theme.border
                                        }
                                    }

                                    Label { text: qsTr("LNG_00906"); color: Theme.textBright }
                                    TextField {
                                        id: rcKeyPathField
                                        Layout.fillWidth: true
                                        readOnly: RemoteControl.running
                                        selectByMouse: true
                                        color: RemoteControl.running ? Theme.textSecondary : Theme.textPrimary
                                        font.pixelSize: 12
                                        onTextEdited: remotePageCol.persistDraft()
                                        background: Rectangle {
                                            color: RemoteControl.running ? Theme.bgSidebar : Theme.bgWindow
                                            radius: 4
                                            border.color: rcKeyPathField.activeFocus ? Theme.primary : Theme.border
                                        }
                                    }
                                }

                                Text {
                                    text: qsTr("LNG_00907")
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.settingsHintFontSize
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }

                    // Authentication & Network card
                    GroupBox {
                        visible: !Context.isAuxiliary
                        title: qsTr("LNG_00902")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 10

                            Text {
                                text: qsTr("LNG_00867")
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            GridLayout {
                                Layout.fillWidth: true
                                columns: 2
                                columnSpacing: 10
                                rowSpacing: 8

                                Label { text: qsTr("LNG_00964"); color: Theme.textBright }
                                TextField {
                                    id: rcStationNameField
                                    Layout.fillWidth: true
                                    maximumLength: 80
                                    selectByMouse: true
                                    color: Theme.textPrimary
                                    placeholderText: RemoteControl.defaultStationName
                                    onTextEdited: {
                                        if (!remotePageCol.isSyncingForm) {
                                            rootWindow.saveRemoteStationName(text);
                                        }
                                    }
                                    background: Rectangle {
                                        color: Theme.bgWindow
                                        radius: 4
                                        border.color: rcStationNameField.activeFocus ? Theme.primary : Theme.border
                                    }
                                }

                                Item { width: 1; height: 1 }
                                Text {
                                    text: qsTr("LNG_00965").arg(RemoteControl.defaultStationName)
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.settingsHintFontSize
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                Label { text: qsTr("LNG_00868"); color: Theme.textBright }
                                TextField {
                                    id: rcUserField
                                    Layout.fillWidth: true
                                    readOnly: RemoteControl.running
                                    maximumLength: 64
                                    selectByMouse: true
                                    color: RemoteControl.running ? Theme.textSecondary : Theme.textPrimary
                                    validator: RegExpValidator { regExp: /[A-Za-z0-9._-]+/ }
                                    onTextEdited: remotePageCol.persistDraft()
                                    background: Rectangle {
                                        color: RemoteControl.running ? Theme.bgSidebar : Theme.bgWindow
                                        radius: 4
                                        border.color: rcUserField.activeFocus ? Theme.primary : Theme.border
                                    }
                                }

                                Label { text: qsTr("LNG_00869"); color: Theme.textBright }
                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 6

                                    TextField {
                                        id: rcPassField
                                        Layout.fillWidth: true
                                        readOnly: RemoteControl.running
                                        echoMode: remotePageCol.showPassword ? TextInput.Normal : TextInput.Password
                                        maximumLength: 128
                                        selectByMouse: true
                                        color: RemoteControl.running ? Theme.textSecondary : Theme.textPrimary
                                        placeholderText: remotePageCol.hasStoredPassword
                                            ? qsTr("LNG_00870")
                                            : qsTr("LNG_00871").arg(remotePageCol.minimumPasswordLength)
                                        onTextEdited: remotePageCol.persistDraft()
                                        background: Rectangle {
                                            color: RemoteControl.running ? Theme.bgSidebar : Theme.bgWindow
                                            radius: 4
                                            border.color: rcPassField.activeFocus ? Theme.primary : Theme.border
                                        }
                                    }

                                    Button {
                                        id: rcEyeBtn
                                        implicitWidth: 32
                                        implicitHeight: 30
                                        enabled: rcPassField.text.length > 0
                                        contentItem: Item {
                                            Image {
                                                anchors.centerIn: parent
                                                width: 15
                                                height: 15
                                                sourceSize: Qt.size(width * 2, height * 2)
                                                fillMode: Image.PreserveAspectFit
                                                smooth: true
                                                mipmap: true
                                                opacity: rcEyeBtn.enabled ? 1.0 : 0.4
                                                source: {
                                                    var c = rcEyeBtn.hovered && rcEyeBtn.enabled ? Theme.svg(Theme.iconAccent) : Theme.svg(Theme.iconMuted);
                                                    if (remotePageCol.showPassword) {
                                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M1 12s4-7 11-7 11 7 11 7-4 7-11 7-11-7-11-7z'/><circle cx='12' cy='12' r='3'/></svg>";
                                                    }
                                                    return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'><path d='M17.94 17.94A10.07 10.07 0 0 1 12 20c-7 0-11-8-11-8a18.45 18.45 0 0 1 5.06-5.94'/><path d='M9.9 4.24A9.12 9.12 0 0 1 12 4c7 0 11 8 11 8a18.5 18.5 0 0 1-2.16 3.19'/><line x1='1' y1='1' x2='23' y2='23'/></svg>";
                                                }
                                            }
                                        }
                                        background: Rectangle {
                                            radius: 4
                                            color: rcEyeBtn.hovered && rcEyeBtn.enabled ? Theme.bgHover : Theme.bgSurface
                                            border.color: Theme.border
                                        }
                                        onClicked: remotePageCol.showPassword = !remotePageCol.showPassword
                                        ToolTip.delay: Compact.toolTipDelay
                                        ToolTip.timeout: Compact.toolTipTimeout
                                        ToolTip.visible: rcEyeBtn.hovered && rcEyeBtn.enabled
                                        ToolTip.text: qsTr("LNG_00922")
                                    }
                                }

                                Label { text: qsTr("LNG_00872"); color: Theme.textBright }
                                TextField {
                                    id: rcPortField
                                    Layout.fillWidth: true
                                    readOnly: RemoteControl.running
                                    text: "8787"
                                    placeholderText: "8787"
                                    selectByMouse: true
                                    color: RemoteControl.running ? Theme.textSecondary : Theme.textPrimary
                                    validator: IntValidator { bottom: 1024; top: 65535 }
                                    onTextEdited: remotePageCol.persistDraft()
                                    background: Rectangle {
                                        color: RemoteControl.running ? Theme.bgSidebar : Theme.bgWindow
                                        radius: 4
                                        border.color: rcPortField.activeFocus ? Theme.primary : Theme.border
                                    }
                                }
                            }

                            CctvButton {
                                id: rcToggleBtn
                                Layout.fillWidth: true
                                Layout.preferredHeight: 36
                                text: RemoteControl.running ? qsTr("LNG_00874") : qsTr("LNG_00873")
                                isCeladon: !RemoteControl.running
                                cornerRadius: 6
                                enabled: RemoteControl.running
                                         || ((!remotePageCol.selectedUseHttps || RemoteControl.sslSupported)
                                             && rcUserField.acceptableInput && rcPortField.acceptableInput
                                             && (remotePageCol.hasStoredPassword || rcPassField.text.length >= remotePageCol.minimumPasswordLength))
                                onClicked: {
                                    remotePageCol.certRegenOk = false;
                                    if (RemoteControl.running) {
                                        rootWindow.disableRemoteControl();
                                        remotePageCol.startFailed = false;
                                    } else {
                                        if (rcPortField.text.trim() === "") {
                                            rcPortField.text = "8787";
                                        }
                                        remotePageCol.startFailed = !rootWindow.enableRemoteControl(
                                            rcUserField.text, rcPassField.text, Number(rcPortField.text),
                                            remotePageCol.selectedUseHttps, rcCertPathField.text, rcKeyPathField.text
                                        );
                                        if (!remotePageCol.startFailed) {
                                            remotePageCol.showPassword = false;
                                        }
                                    }
                                }
                            }

                            Text {
                                Layout.fillWidth: true
                                visible: remotePageCol.startFailed && !RemoteControl.running
                                color: Theme.danger
                                font.pixelSize: 11
                                wrapMode: Text.WordWrap
                                text: qsTr("LNG_00875").arg(RemoteControl.lastError)
                            }

                            Rectangle {
                                visible: RemoteControl.running
                                Layout.fillWidth: true
                                radius: 6
                                color: Theme.okTint
                                border.color: Theme.ok
                                border.width: 1
                                implicitHeight: activeUrlRow.implicitHeight + 16

                                RowLayout {
                                    id: activeUrlRow
                                    anchors.fill: parent
                                    anchors.margins: 8
                                    spacing: 8

                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 4

                                        Text {
                                            text: qsTr("LNG_00876").arg("").trim()
                                            color: Theme.okHover
                                            font.pixelSize: 10
                                            opacity: 0.85
                                            visible: text !== ""
                                        }

                                        Repeater {
                                            model: RemoteControl.addresses
                                            delegate: Text {
                                                text: modelData
                                                color: linkMa.containsMouse ? Theme.textPrimary : Theme.okHover
                                                font.pixelSize: 12
                                                font.bold: true
                                                font.underline: true
                                                wrapMode: Text.WrapAnywhere
                                                Layout.fillWidth: true

                                                MouseArea {
                                                    id: linkMa
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    cursorShape: Qt.PointingHandCursor
                                                    onClicked: Qt.openUrlExternally(modelData)
                                                }
                                            }
                                        }
                                    }

                                    Button {
                                        id: copyUrlBtn
                                        text: remotePageCol.copiedFeedback ? qsTr("LNG_00910") : qsTr("LNG_00909")
                                        implicitHeight: 28
                                        leftPadding: 12
                                        rightPadding: 12
                                        contentItem: Text {
                                            text: copyUrlBtn.text
                                            color: Theme.ok
                                            font.pixelSize: 11
                                            font.bold: true
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            radius: 5
                                            color: copyUrlBtn.hovered ? Theme.okTint : Theme.okTint
                                            border.color: Theme.ok
                                            border.width: 1
                                        }
                                        onClicked: {
                                            if (RemoteControl.addresses.length > 0) {
                                                Clipboard.setText(RemoteControl.addresses[0]);
                                                remotePageCol.copiedFeedback = true;
                                                copiedResetTimer.restart();
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                text: qsTr("LNG_00877")
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                        }
                    }

                    // Desktop-only IP / CIDR Access Control card (Default-Deny, enforced before TLS handshake)
                    GroupBox {
                        visible: !Context.isAuxiliary
                        title: qsTr("LNG_00966")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 10

                            Text {
                                text: qsTr("LNG_00967")
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                id: rcAllowPrivateChk
                                text: qsTr("LNG_00968")
                                palette.highlight: Theme.accent
                                onToggled: remotePageCol.commitAclIfValid(false)
                                Layout.fillWidth: true
                            }

                            CheckBox {
                                id: rcAllowLoopbackChk
                                text: qsTr("LNG_00969")
                                palette.highlight: Theme.accent
                                onToggled: remotePageCol.commitAclIfValid(false)
                                Layout.fillWidth: true
                            }

                            Label { text: qsTr("LNG_00970"); color: Theme.textBright; font.pixelSize: 11 }
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 86
                                color: Theme.bgWindow
                                radius: 4
                                border.color: !remotePageCol.allowValidation.valid ? Theme.danger : (rcAllowIpsArea.activeFocus ? Theme.primary : Theme.border)
                                border.width: 1

                                ScrollView {
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    clip: true

                                    TextArea {
                                        id: rcAllowIpsArea
                                        color: Theme.textPrimary
                                        font.family: "monospace"
                                        font.pixelSize: 11
                                        selectByMouse: true
                                        placeholderText: "10.192.1.0/24\n192.168.1.50\n192.168.1.10-192.168.1.25"
                                        background: Item {}
                                        onTextChanged: {
                                            if (!remotePageCol.isSyncingForm) {
                                                remotePageCol.refreshAclValidation();
                                            }
                                        }
                                        onActiveFocusChanged: {
                                            if (!activeFocus && !remotePageCol.isSyncingForm) {
                                                remotePageCol.commitAclIfValid(false);
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                visible: !remotePageCol.allowValidation.valid
                                text: qsTr("LNG_00974").arg((remotePageCol.allowValidation.invalidLines || []).join(", "))
                                color: Theme.danger
                                font.pixelSize: 10
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                visible: remotePageCol.allowValidation.hasPublicOrWildcard
                                Layout.fillWidth: true
                                radius: 6
                                color: Theme.warnTint
                                border.color: Theme.warn
                                border.width: 1
                                implicitHeight: pubWarnTxt.implicitHeight + 12

                                Text {
                                    id: pubWarnTxt
                                    anchors.fill: parent
                                    anchors.margins: 6
                                    text: qsTr("LNG_00975")
                                    color: Theme.warn
                                    font.pixelSize: 10
                                    wrapMode: Text.WordWrap
                                }
                            }

                            Label { text: qsTr("LNG_00971"); color: Theme.textBright; font.pixelSize: 11 }
                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 74
                                color: Theme.bgWindow
                                radius: 4
                                border.color: !remotePageCol.blockValidation.valid ? Theme.danger : (rcBlockIpsArea.activeFocus ? Theme.primary : Theme.border)
                                border.width: 1

                                ScrollView {
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    clip: true

                                    TextArea {
                                        id: rcBlockIpsArea
                                        color: Theme.textPrimary
                                        font.family: "monospace"
                                        font.pixelSize: 11
                                        selectByMouse: true
                                        placeholderText: "192.168.1.99\n192.168.2.0/24"
                                        background: Item {}
                                        onTextChanged: {
                                            if (!remotePageCol.isSyncingForm) {
                                                remotePageCol.refreshAclValidation();
                                            }
                                        }
                                        onActiveFocusChanged: {
                                            if (!activeFocus && !remotePageCol.isSyncingForm) {
                                                remotePageCol.commitAclIfValid(false);
                                            }
                                        }
                                    }
                                }
                            }

                            Text {
                                visible: !remotePageCol.blockValidation.valid
                                text: qsTr("LNG_00974").arg((remotePageCol.blockValidation.invalidLines || []).join(", "))
                                color: Theme.danger
                                font.pixelSize: 10
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 10

                                CctvButton {
                                    id: applyAclBtn
                                    text: qsTr("LNG_00972")
                                    isCeladon: true
                                    cornerRadius: 6
                                    implicitHeight: 32
                                    implicitWidth: 160
                                    enabled: remotePageCol.allowValidation.valid && remotePageCol.blockValidation.valid
                                    onClicked: {
                                        remotePageCol.commitAclIfValid(true);
                                    }
                                }

                                Text {
                                    visible: remotePageCol.aclSavedFeedback
                                    text: qsTr("LNG_00973")
                                    color: Theme.ok
                                    font.pixelSize: 11
                                    font.bold: true
                                    Layout.fillWidth: true
                                }
                            }

                            Rectangle { Layout.fillWidth: true; height: 1; color: Theme.borderSubtle }

                            // Live IP rule tester
                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Label { text: qsTr("LNG_00976"); color: Theme.textSecondary; font.pixelSize: 11 }
                                TextField {
                                    id: rcTestIpField
                                    Layout.preferredWidth: 170
                                    placeholderText: "10.192.1.5"
                                    selectByMouse: true
                                    color: Theme.textPrimary
                                    font.family: "monospace"
                                    font.pixelSize: 11
                                    onTextChanged: remotePageCol.refreshIpTest()
                                    background: Rectangle {
                                        color: Theme.bgWindow
                                        radius: 4
                                        border.color: rcTestIpField.activeFocus ? Theme.accent : Theme.border
                                    }
                                }

                                Rectangle {
                                    visible: rcTestIpField.text.trim() !== ""
                                    implicitWidth: testIpTxt.implicitWidth + 14
                                    implicitHeight: 24
                                    radius: 5
                                    color: !remotePageCol.testIpResult.valid ? Theme.dangerTint : (remotePageCol.testIpResult.allowed ? Theme.okTint : Theme.dangerTint)
                                    border.color: !remotePageCol.testIpResult.valid ? Theme.danger : (remotePageCol.testIpResult.allowed ? Theme.ok : Theme.danger)
                                    Text {
                                        id: testIpTxt
                                        anchors.centerIn: parent
                                        font.pixelSize: 10
                                        font.bold: true
                                        color: !remotePageCol.testIpResult.valid ? Theme.dangerHover : (remotePageCol.testIpResult.allowed ? Theme.okHover : Theme.dangerHover)
                                        text: !remotePageCol.testIpResult.valid
                                            ? "Invalid IP"
                                            : (remotePageCol.testIpResult.allowed
                                                ? qsTr("LNG_00977").arg(remotePageCol.testIpResult.matchedRule || remotePageCol.testIpResult.reason)
                                                : qsTr("LNG_00978").arg(remotePageCol.testIpResult.matchedRule || remotePageCol.testIpResult.reason))
                                    }
                                }

                                Item { Layout.fillWidth: true }
                            }

                            // Recently blocked connections log with quick "+ Allow" action
                            ColumnLayout {
                                visible: RemoteControl.recentBlockedIps.length > 0
                                Layout.fillWidth: true
                                spacing: 6

                                RowLayout {
                                    Layout.fillWidth: true
                                    Text {
                                        text: qsTr("LNG_00979")
                                        color: Theme.primaryTextSoft
                                        font.pixelSize: 11
                                        font.bold: true
                                        Layout.fillWidth: true
                                    }
                                    Button {
                                        id: clearBlockedBtn
                                        text: qsTr("LNG_00981")
                                        implicitHeight: 22
                                        leftPadding: 8
                                        rightPadding: 8
                                        onClicked: RemoteControl.clearRecentBlockedIps()
                                        contentItem: Text {
                                            text: clearBlockedBtn.text
                                            color: clearBlockedBtn.hovered ? Theme.textPrimary : Theme.textMuted
                                            font.pixelSize: 10
                                        }
                                        background: Rectangle {
                                            radius: 4
                                            color: clearBlockedBtn.hovered ? Theme.bgHover : Theme.bgSurface
                                            border.color: Theme.border
                                        }
                                    }
                                }

                                Repeater {
                                    model: RemoteControl.recentBlockedIps
                                    delegate: Rectangle {
                                        Layout.fillWidth: true
                                        implicitHeight: 28
                                        radius: 5
                                        color: Theme.dangerTint
                                        border.color: Theme.dangerBorder

                                        RowLayout {
                                            anchors.fill: parent
                                            anchors.leftMargin: 8
                                            anchors.rightMargin: 6
                                            spacing: 8
                                            Text {
                                                text: modelData.ip
                                                color: Theme.dangerHover
                                                font.family: "monospace"
                                                font.pixelSize: 11
                                                font.bold: true
                                            }
                                            Text {
                                                text: modelData.time + " • " + modelData.reason
                                                color: Theme.textMuted
                                                font.pixelSize: Theme.settingsHintFontSize
                                                Layout.fillWidth: true
                                                elide: Text.ElideRight
                                            }
                                            Button {
                                                id: quickAllowBtn
                                                text: qsTr("LNG_00980")
                                                implicitHeight: 20
                                                leftPadding: 8
                                                rightPadding: 8
                                                contentItem: Text {
                                                    text: quickAllowBtn.text
                                                    color: quickAllowBtn.hovered ? Theme.textOnOk : Theme.ok
                                                    font.pixelSize: 10
                                                    font.bold: true
                                                }
                                                background: Rectangle {
                                                    radius: 4
                                                    color: quickAllowBtn.hovered ? Theme.btnOkBg : Theme.okTint
                                                    border.color: Theme.ok
                                                }
                                                onClicked: {
                                                    var cur = rcAllowIpsArea.text.trim();
                                                    rcAllowIpsArea.text = cur === "" ? modelData.ip : (cur + "\n" + modelData.ip);
                                                    rootWindow.saveRemoteAccessPolicy(
                                                        rcAllowPrivateChk.checked,
                                                        rcAllowLoopbackChk.checked,
                                                        rcAllowIpsArea.text,
                                                        rcBlockIpsArea.text
                                                    );
                                                    remotePageCol.aclSavedFeedback = true;
                                                    aclSavedResetTimer.restart();
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    // Read-only Remote Control Audit Log viewer (retention configured strictly in KVision.conf)
                    GroupBox {
                        visible: !Context.isAuxiliary
                        title: qsTr("LNG_00990")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.border
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: 10

                            Text {
                                text: qsTr("LNG_00991").arg(RemoteControl.auditLogRetentionDays)
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Repeater {
                                    model: ["all", "auth", "action", "blocked"]
                                    delegate: Button {
                                        id: auditCatBtn
                                        text: modelData === "all" ? qsTr("LNG_00992")
                                              : (modelData === "auth" ? qsTr("LNG_00993")
                                                 : (modelData === "action" ? qsTr("LNG_00994") : qsTr("LNG_00995")))
                                        highlighted: remotePageCol.auditLogCategory === modelData
                                        implicitHeight: 28
                                        leftPadding: 10
                                        rightPadding: 10
                                        contentItem: Text {
                                            text: auditCatBtn.text
                                            color: auditCatBtn.highlighted ? Theme.accent : Theme.textSecondary
                                            font.bold: auditCatBtn.highlighted
                                            font.pixelSize: 11
                                            horizontalAlignment: Text.AlignHCenter
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            radius: 5
                                            color: auditCatBtn.highlighted ? Theme.bgSelected : (auditCatBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                                            border.color: auditCatBtn.highlighted ? Theme.accent : Theme.border
                                            border.width: auditCatBtn.highlighted ? 1.5 : 1
                                        }
                                        onClicked: {
                                            remotePageCol.auditLogCategory = modelData;
                                            remotePageCol.refreshAuditLogs();
                                        }
                                    }
                                }

                                TextField {
                                    id: rcAuditSearchField
                                    Layout.fillWidth: true
                                    Layout.minimumWidth: 120
                                    placeholderText: qsTr("LNG_00996")
                                    selectByMouse: true
                                    color: Theme.textPrimary
                                    font.pixelSize: 11
                                    onTextChanged: remotePageCol.refreshAuditLogs()
                                    background: Rectangle {
                                        color: Theme.bgWindow
                                        radius: 4
                                        border.color: rcAuditSearchField.activeFocus ? Theme.accent : Theme.border
                                    }
                                }

                                Button {
                                    id: rcAuditRefreshBtn
                                    text: qsTr("LNG_00997")
                                    implicitHeight: 28
                                    leftPadding: 12
                                    rightPadding: 12
                                    contentItem: Text {
                                        text: rcAuditRefreshBtn.text
                                        color: rcAuditRefreshBtn.hovered ? Theme.accent : Theme.textSecondary
                                        font.pixelSize: 11
                                        font.bold: true
                                        horizontalAlignment: Text.AlignHCenter
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        radius: 5
                                        color: rcAuditRefreshBtn.hovered ? Theme.bgHover : Theme.bgSurface
                                        border.color: rcAuditRefreshBtn.hovered ? Theme.accent : Theme.border
                                        border.width: 1
                                    }
                                    onClicked: {
                                        RemoteControl.reloadAuditLogs();
                                        remotePageCol.refreshAuditLogs();
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.preferredHeight: 280
                                color: Theme.bgWindow
                                radius: 6
                                border.color: Theme.border
                                border.width: 1
                                clip: true

                                ListView {
                                    id: auditLogListView
                                    anchors.fill: parent
                                    anchors.margins: 4
                                    clip: true
                                    spacing: 2
                                    model: remotePageCol.auditLogRows
                                    boundsBehavior: Flickable.StopAtBounds
                                    ScrollBar.vertical: ScrollBar {
                                        policy: ScrollBar.AsNeeded
                                    }

                                    delegate: Rectangle {
                                        width: auditLogListView.width - 10
                                        implicitHeight: auditRowLayout.implicitHeight + 8
                                        radius: 4
                                        color: index % 2 === 0 ? Theme.bgSurfaceAlt : Theme.bgWindow

                                        RowLayout {
                                            id: auditRowLayout
                                            anchors.left: parent.left
                                            anchors.right: parent.right
                                            anchors.verticalCenter: parent.verticalCenter
                                            anchors.leftMargin: 8
                                            anchors.rightMargin: 8
                                            spacing: 8

                                            Text {
                                                text: modelData.iso || ""
                                                color: Theme.textMuted
                                                font.family: "monospace"
                                                font.pixelSize: 10
                                                Layout.preferredWidth: 126
                                            }

                                            Rectangle {
                                                radius: 4
                                                color: remotePageCol.auditBadgeBg(modelData.type)
                                                border.color: remotePageCol.auditBadgeColor(modelData.type)
                                                border.width: 1
                                                implicitWidth: 78
                                                implicitHeight: 18

                                                Text {
                                                    anchors.centerIn: parent
                                                    text: remotePageCol.auditBadgeLabel(modelData.type)
                                                    color: remotePageCol.auditBadgeColor(modelData.type)
                                                    font.pixelSize: 9
                                                    font.bold: true
                                                }
                                            }

                                            Text {
                                                text: modelData.ip || ""
                                                color: Theme.textSecondary
                                                font.family: "monospace"
                                                font.pixelSize: 11
                                                Layout.preferredWidth: 110
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                visible: (modelData.user || "") !== ""
                                                text: modelData.user || ""
                                                color: Theme.textSecondary
                                                font.pixelSize: Theme.settingsBodyFontSize
                                                font.bold: true
                                                Layout.maximumWidth: 120
                                                elide: Text.ElideRight
                                            }

                                            Text {
                                                text: (modelData.action || "") + ((modelData.detail || "") !== "" ? (" → " + modelData.detail) : "")
                                                color: Theme.textMuted
                                                font.pixelSize: Theme.settingsHintFontSize
                                                wrapMode: Text.WrapAnywhere
                                                Layout.fillWidth: true
                                            }
                                        }
                                    }
                                }

                                Text {
                                    anchors.centerIn: parent
                                    visible: remotePageCol.auditLogRows.length === 0
                                    text: qsTr("LNG_00998")
                                    color: Theme.textSubtle
                                    font.pixelSize: 12
                                }
                            }

                            Text {
                                text: qsTr("LNG_00999").arg(remotePageCol.auditLogRows.length).arg(RemoteControl.auditLogCount)
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                Layout.fillWidth: true
                            }
                        }
                    }
                }
            }

            // PAGE 11: About
            ScrollView {
                id: pageAboutScrollView
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true

                ScrollBar.vertical: StyledScrollBar {
                    id: pageAboutScrollBar
                    scrollView: pageAboutScrollView
                }

                ColumnLayout {
                    id: pageAboutLayout
                    x: 24
                    width: pageAboutScrollView.width - 48
                    spacing: 18

                    property bool copiedKvisionCtl: false

                    Timer {
                        id: copyKvisionCtlTimer
                        interval: 1500
                        repeat: false
                        onTriggered: pageAboutLayout.copiedKvisionCtl = false
                    }

                    Text {
                        text: qsTr("LNG_01079")
                        color: Theme.settingsPageTitleColor
                        font {
                            pixelSize: Theme.settingsPageTitleSize
                            bold: true
                        }
                    }

                    // Card 1: Identity & Version
                    Rectangle {
                        Layout.fillWidth: true
                        color: Theme.bgPanel
                        border.color: Theme.border
                        border.width: 1
                        radius: 8
                        implicitHeight: aboutIdentityCol.implicitHeight + 32

                        ColumnLayout {
                            id: aboutIdentityCol
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 16

                                Image {
                                    source: "qrc:/images/128.png"
                                    Layout.preferredWidth: 64
                                    Layout.preferredHeight: 64
                                    fillMode: Image.PreserveAspectFit
                                    smooth: true
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4

                                    Text {
                                        text: qsTr("LNG_00003")
                                        color: Theme.textPrimary
                                        font {
                                            pixelSize: 18
                                            bold: true
                                        }
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        text: qsTr("LNG_00319").arg(Qt.application.version)
                                        color: Theme.accent
                                        font {
                                            pixelSize: 13
                                            bold: true
                                        }
                                        wrapMode: Text.Wrap
                                        Layout.fillWidth: true
                                    }

                                    Text {
                                        text: qsTr("LNG_01080")
                                        color: Theme.textMuted
                                        font.pixelSize: Theme.settingsHintFontSize
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }
                                }
                            }

                            Rectangle {
                                visible: rootOptionsPanel.hasNewVersion
                                Layout.alignment: Qt.AlignLeft
                                radius: 12
                                color: aboutUpdateMouse.containsMouse ? Theme.btnOkBg : Theme.okTint
                                border.color: Theme.okBorder
                                border.width: 1
                                implicitWidth: aboutUpdateText.implicitWidth + 20
                                implicitHeight: 26

                                Text {
                                    id: aboutUpdateText
                                    anchors.centerIn: parent
                                    text: qsTr("LNG_00309").arg(rootOptionsPanel.newVersionString)
                                    color: aboutUpdateMouse.containsMouse ? Theme.textOnOk : Theme.badgeChipOkText
                                    font.pixelSize: 11
                                    font.bold: true
                                }

                                MouseArea {
                                    id: aboutUpdateMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Qt.openUrlExternally(rootOptionsPanel.newVersionUrl)
                                }
                            }
                        }
                    }

                    // Card 2: Author, AI Creation & Original Author
                    Rectangle {
                        Layout.fillWidth: true
                        color: Theme.bgPanel
                        border.color: Theme.border
                        border.width: 1
                        radius: 8
                        implicitHeight: aboutCreditsCol.implicitHeight + 32

                        ColumnLayout {
                            id: aboutCreditsCol
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 10

                            Text {
                                text: qsTr("LNG_01081")
                                color: Theme.accent
                                font {
                                    pixelSize: 13
                                    bold: true
                                }
                                Layout.fillWidth: true
                            }

                            Text {
                                text: qsTr("LNG_01082")
                                color: Theme.primary
                                font {
                                    pixelSize: 13
                                    bold: true
                                }
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            Text {
                                text: qsTr("LNG_01083")
                                color: Theme.textSecondary
                                font.pixelSize: Theme.settingsBodyFontSize
                                lineHeight: 1.35
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                Layout.topMargin: 2
                                Layout.bottomMargin: 2
                                height: 1
                                color: Theme.border
                            }

                            Text {
                                text: qsTr("LNG_01084")
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            Text {
                                text: "<a href=\"https://github.com/iEvgeny/cctv-viewer\" style=\"color: " + Theme.svgHex(Theme.accent) + "; text-decoration: none;\">https://github.com/iEvgeny/cctv-viewer</a>"
                                textFormat: Text.RichText
                                font.pixelSize: 11
                                Layout.fillWidth: true
                                onLinkActivated: Qt.openUrlExternally(link)

                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.NoButton
                                    cursorShape: parent.hoveredLink !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
                                }
                            }
                        }
                    }

                    // Card 3: Project & Buy Me a Coffee Support
                    Rectangle {
                        Layout.fillWidth: true
                        color: Theme.bgPanel
                        border.color: Theme.border
                        border.width: 1
                        radius: 8
                        implicitHeight: aboutSupportCol.implicitHeight + 32

                        ColumnLayout {
                            id: aboutSupportCol
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 12

                            Text {
                                text: qsTr("LNG_01085")
                                color: Theme.accent
                                font {
                                    pixelSize: 13
                                    bold: true
                                }
                                Layout.fillWidth: true
                            }

                            Text {
                                text: qsTr("LNG_01086")
                                color: Theme.textSecondary
                                font.pixelSize: Theme.settingsBodyFontSize
                                lineHeight: 1.35
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            Flow {
                                Layout.fillWidth: true
                                spacing: 12

                                Button {
                                    id: aboutGithubBtn
                                    height: 36
                                    leftPadding: 14
                                    rightPadding: 14
                                    hoverEnabled: true

                                    background: Rectangle {
                                        color: aboutGithubBtn.pressed ? Theme.bgPressed : (aboutGithubBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                                        radius: 6
                                        border.color: aboutGithubBtn.hovered ? Theme.accent : Theme.border
                                        border.width: 1
                                    }

                                    contentItem: RowLayout {
                                        spacing: 8

                                        Image {
                                            Layout.preferredWidth: 16
                                            Layout.preferredHeight: 16
                                            sourceSize: Qt.size(width * 2, height * 2)
                                            smooth: true
                                            mipmap: true
                                            fillMode: Image.PreserveAspectFit
                                            source: "data:image/svg+xml;utf8," +
                                                    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='" + Theme.svg(Theme.textPrimary) + "'>" +
                                                    "<path d='M12 .297c-6.63 0-12 5.373-12 12 0 5.303 3.438 9.8 8.205 11.385.6.113.82-.258.82-.577 0-.285-.01-1.04-.015-2.04-3.338.724-4.042-1.61-4.042-1.61C4.422 18.07 3.633 17.7 3.633 17.7c-1.087-.744.084-.729.084-.729 1.205.084 1.838 1.236 1.838 1.236 1.07 1.835 2.809 1.305 3.495.998.108-.776.417-1.305.76-1.605-2.665-.3-5.466-1.332-5.466-5.93 0-1.31.465-2.38 1.235-3.22-.135-.303-.54-1.523.105-3.176 0 0 1.005-.322 3.3 1.23.96-.267 1.98-.399 3-.405 1.02.006 2.04.138 3 .405 2.28-1.552 3.285-1.23 3.285-1.23.645 1.653.24 2.873.12 3.176.765.84 1.23 1.91 1.23 3.22 0 4.61-2.805 5.625-5.475 5.92.42.36.81 1.096.81 2.22 0 1.606-.015 2.896-.015 3.286 0 .315.21.69.825.57C20.565 22.092 24 17.592 24 12.297c0-6.627-5.373-12-12-12'/></svg>"
                                        }

                                        Text {
                                            text: qsTr("LNG_01087")
                                            color: Theme.textPrimary
                                            font.pixelSize: 12
                                            font.bold: true
                                        }
                                    }

                                    onClicked: Qt.openUrlExternally("https://github.com/Arkanista/KVision")
                                }

                                Button {
                                    id: aboutCoffeeBtn
                                    height: 36
                                    leftPadding: 14
                                    rightPadding: 14
                                    hoverEnabled: true

                                    background: Rectangle {
                                        color: aboutCoffeeBtn.pressed ? "#E6C700" : (aboutCoffeeBtn.hovered ? "#FFE84D" : "#FFDD00")
                                        radius: 6
                                    }

                                    contentItem: RowLayout {
                                        spacing: 8

                                        Image {
                                            Layout.preferredWidth: 16
                                            Layout.preferredHeight: 16
                                            sourceSize: Qt.size(width * 2, height * 2)
                                            smooth: true
                                            mipmap: true
                                            fillMode: Image.PreserveAspectFit
                                            source: "data:image/svg+xml;utf8," +
                                                    "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%23111111' stroke-width='2.2' stroke-linecap='round' stroke-linejoin='round'>" +
                                                    "<path d='M18 8h1a4 4 0 0 1 0 8h-1'/>" +
                                                    "<path d='M2 8h16v9a4 4 0 0 1-4 4H6a4 4 0 0 1-4-4V8z'/>" +
                                                    "<line x1='6' y1='1' x2='6' y2='4'/>" +
                                                    "<line x1='10' y1='1' x2='10' y2='4'/>" +
                                                    "<line x1='14' y1='1' x2='14' y2='4'/></svg>"
                                        }

                                        Text {
                                            text: qsTr("LNG_01088")
                                            color: "#111111"
                                            font.pixelSize: 12
                                            font.bold: true
                                        }
                                    }

                                    onClicked: Qt.openUrlExternally("https://buymeacoffee.com/arkanis")
                                }
                            }

                            Text {
                                text: "<a href=\"https://github.com/Arkanista/KVision\" style=\"color: " + Theme.svgHex(Theme.accent) + "; text-decoration: none;\">https://github.com/Arkanista/KVision</a> &nbsp;&bull;&nbsp; <a href=\"https://buymeacoffee.com/arkanis\" style=\"color: " + Theme.svgHex(Theme.accent) + "; text-decoration: none;\">https://buymeacoffee.com/arkanis</a>"
                                textFormat: Text.RichText
                                font.pixelSize: 11
                                wrapMode: Text.Wrap
                                Layout.fillWidth: true
                                onLinkActivated: Qt.openUrlExternally(link)

                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.NoButton
                                    cursorShape: parent.hoveredLink !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
                                }
                            }
                        }
                    }

                    // Card 4: Useful Repository Scripts (tools/)
                    Rectangle {
                        Layout.fillWidth: true
                        Layout.bottomMargin: 24
                        color: Theme.bgPanel
                        border.color: Theme.border
                        border.width: 1
                        radius: 8
                        implicitHeight: aboutScriptsCol.implicitHeight + 32

                        ColumnLayout {
                            id: aboutScriptsCol
                            anchors.fill: parent
                            anchors.margins: 16
                            spacing: 10

                            Text {
                                text: qsTr("LNG_01089")
                                color: Theme.accent
                                font {
                                    pixelSize: 13
                                    bold: true
                                }
                                Layout.fillWidth: true
                            }

                            Text {
                                text: qsTr("LNG_01090")
                                color: Theme.textMuted
                                font.pixelSize: Theme.settingsHintFontSize
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            // 1. tools/kvision-ctl.sh
                            Rectangle {
                                Layout.fillWidth: true
                                color: Theme.bgWindow
                                border.color: Theme.border
                                border.width: 1
                                radius: 6
                                implicitHeight: scriptCtlCol.implicitHeight + 20

                                ColumnLayout {
                                    id: scriptCtlCol
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 6

                                    Text {
                                        text: "<a href=\"https://github.com/Arkanista/KVision/blob/master/tools/kvision-ctl.sh\" style=\"color: " + Theme.svgHex(Theme.accent) + "; text-decoration: none; font-family: monospace; font-weight: bold;\">tools/kvision-ctl.sh</a>"
                                        textFormat: Text.RichText
                                        font.pixelSize: 12
                                        Layout.fillWidth: true
                                        onLinkActivated: Qt.openUrlExternally(link)

                                        MouseArea {
                                            anchors.fill: parent
                                            acceptedButtons: Qt.NoButton
                                            cursorShape: parent.hoveredLink !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        }
                                    }

                                    Text {
                                        text: qsTr("LNG_01091")
                                        color: Theme.textSecondary
                                        font.pixelSize: Theme.settingsBodyFontSize
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }

                                    Rectangle {
                                        Layout.fillWidth: true
                                        color: Theme.bgSidebar
                                        border.color: Theme.border
                                        border.width: 1
                                        radius: 4
                                        implicitHeight: Math.max(30, cmdRow.implicitHeight + 8)

                                        RowLayout {
                                            id: cmdRow
                                            anchors.fill: parent
                                            anchors.leftMargin: 8
                                            anchors.rightMargin: 4
                                            spacing: 8

                                            Text {
                                                id: kvisionCtlCmdText
                                                text: "curl -fsSL https://raw.githubusercontent.com/Arkanista/KVision/master/tools/kvision-ctl.sh | bash"
                                                color: Theme.textMuted
                                                font.family: "monospace"
                                                font.pixelSize: 10
                                                elide: Text.ElideRight
                                                Layout.fillWidth: true
                                            }

                                            Button {
                                                id: copyKvisionCtlBtn
                                                height: 22
                                                leftPadding: 10
                                                rightPadding: 10
                                                hoverEnabled: true

                                                background: Rectangle {
                                                    color: pageAboutLayout.copiedKvisionCtl ? Theme.okTint : (copyKvisionCtlBtn.pressed ? Theme.bgPressed : (copyKvisionCtlBtn.hovered ? Theme.bgHover : Theme.bgSurface))
                                                    border.color: pageAboutLayout.copiedKvisionCtl ? Theme.okBorder : (copyKvisionCtlBtn.hovered ? Theme.accent : Theme.border)
                                                    border.width: 1
                                                    radius: 4
                                                }

                                                contentItem: Text {
                                                    text: pageAboutLayout.copiedKvisionCtl ? qsTr("LNG_01096") : qsTr("LNG_01095")
                                                    color: pageAboutLayout.copiedKvisionCtl ? Theme.badgeChipOkText : (copyKvisionCtlBtn.hovered ? Theme.textPrimary : Theme.textSecondary)
                                                    font.pixelSize: 10
                                                    font.bold: true
                                                    horizontalAlignment: Text.AlignHCenter
                                                    verticalAlignment: Text.AlignVCenter
                                                }

                                                onClicked: {
                                                    Clipboard.setText(kvisionCtlCmdText.text);
                                                    pageAboutLayout.copiedKvisionCtl = true;
                                                    copyKvisionCtlTimer.restart();
                                                }
                                            }
                                        }
                                    }
                                }
                            }

                            // 2. tools/mock_hikvision_server.py
                            Rectangle {
                                Layout.fillWidth: true
                                color: Theme.bgWindow
                                border.color: Theme.border
                                border.width: 1
                                radius: 6
                                implicitHeight: scriptMockCol.implicitHeight + 20

                                ColumnLayout {
                                    id: scriptMockCol
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 4

                                    Text {
                                        text: "<a href=\"https://github.com/Arkanista/KVision/blob/master/tools/mock_hikvision_server.py\" style=\"color: " + Theme.svgHex(Theme.accent) + "; text-decoration: none; font-family: monospace; font-weight: bold;\">tools/mock_hikvision_server.py</a>"
                                        textFormat: Text.RichText
                                        font.pixelSize: 12
                                        Layout.fillWidth: true
                                        onLinkActivated: Qt.openUrlExternally(link)

                                        MouseArea {
                                            anchors.fill: parent
                                            acceptedButtons: Qt.NoButton
                                            cursorShape: parent.hoveredLink !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        }
                                    }

                                    Text {
                                        text: qsTr("LNG_01092")
                                        color: Theme.textSecondary
                                        font.pixelSize: Theme.settingsBodyFontSize
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }
                                }
                            }

                            // 3. tools/install_ubuntu.sh
                            Rectangle {
                                Layout.fillWidth: true
                                color: Theme.bgWindow
                                border.color: Theme.border
                                border.width: 1
                                radius: 6
                                implicitHeight: scriptUbuntuCol.implicitHeight + 20

                                ColumnLayout {
                                    id: scriptUbuntuCol
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 4

                                    Text {
                                        text: "<a href=\"https://github.com/Arkanista/KVision/blob/master/tools/install_ubuntu.sh\" style=\"color: " + Theme.svgHex(Theme.accent) + "; text-decoration: none; font-family: monospace; font-weight: bold;\">tools/install_ubuntu.sh</a>"
                                        textFormat: Text.RichText
                                        font.pixelSize: 12
                                        Layout.fillWidth: true
                                        onLinkActivated: Qt.openUrlExternally(link)

                                        MouseArea {
                                            anchors.fill: parent
                                            acceptedButtons: Qt.NoButton
                                            cursorShape: parent.hoveredLink !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        }
                                    }

                                    Text {
                                        text: qsTr("LNG_01093")
                                        color: Theme.textSecondary
                                        font.pixelSize: Theme.settingsBodyFontSize
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }
                                }
                            }

                            // 4. tools/build_*.sh
                            Rectangle {
                                Layout.fillWidth: true
                                color: Theme.bgWindow
                                border.color: Theme.border
                                border.width: 1
                                radius: 6
                                implicitHeight: scriptBuildCol.implicitHeight + 20

                                ColumnLayout {
                                    id: scriptBuildCol
                                    anchors.fill: parent
                                    anchors.margins: 10
                                    spacing: 4

                                    Text {
                                        text: "<a href=\"https://github.com/Arkanista/KVision/tree/master/tools\" style=\"color: " + Theme.svgHex(Theme.accent) + "; text-decoration: none; font-family: monospace; font-weight: bold;\">tools/build_*.sh</a>"
                                        textFormat: Text.RichText
                                        font.pixelSize: 12
                                        Layout.fillWidth: true
                                        onLinkActivated: Qt.openUrlExternally(link)

                                        MouseArea {
                                            anchors.fill: parent
                                            acceptedButtons: Qt.NoButton
                                            cursorShape: parent.hoveredLink !== "" ? Qt.PointingHandCursor : Qt.ArrowCursor
                                        }
                                    }

                                    Text {
                                        text: qsTr("LNG_01094")
                                        color: Theme.textSecondary
                                        font.pixelSize: Theme.settingsBodyFontSize
                                        wrapMode: Text.WordWrap
                                        Layout.fillWidth: true
                                    }
                                }
                            }
                        }
                    }
                }
            }

            // PAGE 12: Color Themes & Top Bar Behavior
            ScrollView {
                id: pageColorThemesScrollView
                clip: true
                Layout.fillWidth: true
                Layout.fillHeight: true

                ScrollBar.vertical: StyledScrollBar {
                    id: pageColorThemesScrollBar
                    scrollView: pageColorThemesScrollView
                }

                ColumnLayout {
                    id: pageColorThemesLayout
                    x: 24
                    width: pageColorThemesScrollView.width - 48
                    spacing: 20

                    Text {
                        text: qsTr("LNG_01109")
                        color: Theme.settingsPageTitleColor
                        font {
                            pixelSize: Theme.settingsPageTitleSize
                            bold: true
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_01101")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.borderCard
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: Theme.spacingLg

                            // Desktop UI Theme selector
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: Theme.spacingXs

                                Label {
                                    text: qsTr("LNG_01102")
                                    color: Theme.textPrimary
                                    font.bold: true
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                ComboBox {
                                    id: optionsThemeCombo
                                    Layout.fillWidth: true
                                    model: Theme.availableThemes
                                    textRole: "name"

                                    background: Rectangle {
                                        implicitHeight: Math.max(34, Theme.controlHeight)
                                        color: Theme.bgSurfaceAlt
                                        border.color: optionsThemeCombo.activeFocus ? Theme.borderFocus : Theme.borderStrong
                                        border.width: 1
                                        radius: Theme.radiusMd
                                    }

                                    contentItem: Text {
                                        text: optionsThemeCombo.displayText
                                        color: Theme.textBright
                                        font.pixelSize: Theme.fontSizeBase
                                        font.bold: true
                                        verticalAlignment: Text.AlignVCenter
                                        leftPadding: 12
                                        rightPadding: 30
                                        elide: Text.ElideRight
                                    }

                                    indicator: Image {
                                        x: optionsThemeCombo.width - width - 10
                                        y: optionsThemeCombo.topPadding + (optionsThemeCombo.availableHeight - height) / 2
                                        width: 12
                                        height: 14
                                        sourceSize.width: 24
                                        sourceSize.height: 28
                                        source: {
                                            var c = Theme.svg((optionsThemeCombo.hovered || optionsThemeCombo.popup.visible) ? Theme.accent : Theme.textSecondary);
                                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='7 9 12 4 17 9'/><polyline points='7 15 12 20 17 15'/></svg>";
                                        }
                                    }

                                    delegate: ItemDelegate {
                                        width: optionsThemeCombo.popup.width - optionsThemeCombo.popup.leftPadding - optionsThemeCombo.popup.rightPadding
                                        implicitHeight: Math.max(36, themeDelText.implicitHeight + 14)
                                        leftPadding: 12
                                        rightPadding: 12
                                        topPadding: 6
                                        bottomPadding: 6
                                        readonly property bool isCurrent: modelData.id === Theme.currentThemeId
                                        contentItem: Text {
                                            id: themeDelText
                                            text: modelData.name
                                            color: hovered || parent.isCurrent ? Theme.accent : Theme.textBright
                                            font.pixelSize: Theme.fontSizeBase
                                            font.bold: true
                                            wrapMode: Text.WordWrap
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            color: hovered ? Theme.bgHover : (parent.isCurrent ? Theme.bgSelected : "transparent")
                                            border.color: hovered ? Theme.accent : (parent.isCurrent ? Theme.borderAccent : "transparent")
                                            border.width: 1
                                            radius: Theme.radiusSm
                                        }
                                    }

                                    popup: Popup {
                                        y: optionsThemeCombo.height + 2
                                        width: optionsThemeCombo.width
                                        padding: 4
                                        implicitHeight: Math.min(340, optionsThemeCombo.popup.visible ? (contentItem.implicitHeight + topPadding + bottomPadding + 2) : 0)
                                        contentItem: ListView {
                                            clip: true
                                            implicitHeight: contentHeight
                                            spacing: 2
                                            model: optionsThemeCombo.popup.visible ? optionsThemeCombo.delegateModel : null
                                            currentIndex: optionsThemeCombo.highlightedIndex
                                            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                                        }
                                        background: Rectangle {
                                            color: Theme.bgPopup
                                            border.color: Theme.borderFocus
                                            border.width: 1
                                            radius: Theme.radiusMd
                                        }
                                    }

                                    function syncThemeSelection() {
                                        for (var i = 0; i < model.length; ++i) {
                                            if (model[i].id === Theme.currentThemeId) {
                                                currentIndex = i;
                                                return;
                                            }
                                        }
                                        currentIndex = 0;
                                    }

                                    Component.onCompleted: syncThemeSelection()
                                    onActivated: {
                                        var selectedThemeId = model[currentIndex].id;
                                        optionsThemeCombo.popup.close();
                                        Qt.callLater(function() { Theme.setTheme(selectedThemeId); });
                                    }

                                    Connections {
                                        target: Theme
                                        function onCurrentThemeIdChanged() {
                                            optionsThemeCombo.syncThemeSelection();
                                        }
                                    }
                                }

                                Text {
                                    text: qsTr("LNG_01103")
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.fontSizeSm
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }

                            // WebUI Theme selector
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: Theme.spacingXs

                                Label {
                                    text: qsTr("LNG_01110")
                                    color: Theme.textPrimary
                                    font.bold: true
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }

                                ComboBox {
                                    id: optionsWebUiThemeCombo
                                    Layout.fillWidth: true
                                    readonly property var webUiModel: {
                                        var items = [{ id: "follow", name: qsTr("LNG_01111") }];
                                        var list = Theme.availableThemes;
                                        for (var i = 0; i < list.length; ++i) {
                                            items.push({ id: list[i].id, name: list[i].name });
                                        }
                                        return items;
                                    }
                                    model: webUiModel
                                    textRole: "name"

                                    background: Rectangle {
                                        implicitHeight: Math.max(34, Theme.controlHeight)
                                        color: Theme.bgSurfaceAlt
                                        border.color: optionsWebUiThemeCombo.activeFocus ? Theme.borderFocus : Theme.borderStrong
                                        border.width: 1
                                        radius: Theme.radiusMd
                                    }

                                    contentItem: Text {
                                        text: optionsWebUiThemeCombo.displayText
                                        color: Theme.textBright
                                        font.pixelSize: Theme.fontSizeBase
                                        font.bold: true
                                        verticalAlignment: Text.AlignVCenter
                                        leftPadding: 12
                                        rightPadding: 30
                                        elide: Text.ElideRight
                                    }

                                    indicator: Image {
                                        x: optionsWebUiThemeCombo.width - width - 10
                                        y: optionsWebUiThemeCombo.topPadding + (optionsWebUiThemeCombo.availableHeight - height) / 2
                                        width: 12
                                        height: 14
                                        sourceSize.width: 24
                                        sourceSize.height: 28
                                        source: {
                                            var c = Theme.svg((optionsWebUiThemeCombo.hovered || optionsWebUiThemeCombo.popup.visible) ? Theme.accent : Theme.textSecondary);
                                            return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='7 9 12 4 17 9'/><polyline points='7 15 12 20 17 15'/></svg>";
                                        }
                                    }

                                    delegate: ItemDelegate {
                                        width: optionsWebUiThemeCombo.popup.width - optionsWebUiThemeCombo.popup.leftPadding - optionsWebUiThemeCombo.popup.rightPadding
                                        implicitHeight: Math.max(36, webUiDelText.implicitHeight + 14)
                                        leftPadding: 12
                                        rightPadding: 12
                                        topPadding: 6
                                        bottomPadding: 6
                                        readonly property bool isCurrent: modelData.id === Theme.webUiThemeId
                                        contentItem: Text {
                                            id: webUiDelText
                                            text: modelData.name
                                            color: hovered || parent.isCurrent ? Theme.accent : Theme.textBright
                                            font.pixelSize: Theme.fontSizeBase
                                            font.bold: true
                                            wrapMode: Text.WordWrap
                                            verticalAlignment: Text.AlignVCenter
                                        }
                                        background: Rectangle {
                                            color: hovered ? Theme.bgHover : (parent.isCurrent ? Theme.bgSelected : "transparent")
                                            border.color: hovered ? Theme.accent : (parent.isCurrent ? Theme.borderAccent : "transparent")
                                            border.width: 1
                                            radius: Theme.radiusSm
                                        }
                                    }

                                    popup: Popup {
                                        y: optionsWebUiThemeCombo.height + 2
                                        width: optionsWebUiThemeCombo.width
                                        padding: 4
                                        implicitHeight: Math.min(340, optionsWebUiThemeCombo.popup.visible ? (contentItem.implicitHeight + topPadding + bottomPadding + 2) : 0)
                                        contentItem: ListView {
                                            clip: true
                                            implicitHeight: contentHeight
                                            spacing: 2
                                            model: optionsWebUiThemeCombo.popup.visible ? optionsWebUiThemeCombo.delegateModel : null
                                            currentIndex: optionsWebUiThemeCombo.highlightedIndex
                                            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                                        }
                                        background: Rectangle {
                                            color: Theme.bgPopup
                                            border.color: Theme.borderFocus
                                            border.width: 1
                                            radius: Theme.radiusMd
                                        }
                                    }

                                    function syncWebUiThemeSelection() {
                                        for (var i = 0; i < model.length; ++i) {
                                            if (model[i].id === Theme.webUiThemeId) {
                                                currentIndex = i;
                                                return;
                                            }
                                        }
                                        currentIndex = 0;
                                    }

                                    Component.onCompleted: syncWebUiThemeSelection()
                                    onActivated: {
                                        var selectedId = model[currentIndex].id;
                                        optionsWebUiThemeCombo.popup.close();
                                        Qt.callLater(function() { Theme.setWebUiTheme(selectedId); });
                                    }

                                    Connections {
                                        target: Theme
                                        function onWebUiThemeIdChanged() {
                                            optionsWebUiThemeCombo.syncWebUiThemeSelection();
                                        }
                                    }
                                }

                                Text {
                                    text: qsTr("LNG_01112")
                                    color: Theme.textMuted
                                    font.pixelSize: Theme.fontSizeSm
                                    wrapMode: Text.WordWrap
                                    Layout.fillWidth: true
                                }
                            }

                            // Live palette preview strip
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: Theme.spacingXs

                                Label {
                                    text: qsTr("LNG_01113")
                                    color: Theme.textSecondary
                                    font.pixelSize: Theme.fontSizeSm
                                }

                                RowLayout {
                                    Layout.fillWidth: true
                                    spacing: 8

                                    Repeater {
                                        model: [
                                            { label: "BG", col: Theme.bgWindow },
                                            { label: "Panel", col: Theme.bgPanel },
                                            { label: "Surface", col: Theme.bgSurface },
                                            { label: "Accent", col: Theme.accent },
                                            { label: "Primary", col: Theme.primary },
                                            { label: "Badge", col: Theme.badgeViewBorder },
                                            { label: "Text", col: Theme.textPrimary }
                                        ]
                                        delegate: Rectangle {
                                            Layout.fillWidth: true
                                            Layout.preferredHeight: 34
                                            radius: Theme.radiusSm
                                            color: modelData.col
                                            border.color: Theme.borderStrong
                                            border.width: 1

                                            Text {
                                                anchors.centerIn: parent
                                                text: modelData.label
                                                font.pixelSize: Theme.fontSizeXs
                                                font.bold: true
                                                color: Theme.isLightColor(modelData.col) ? "#0f172a" : "#f8fafc"
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }

                    GroupBox {
                        title: qsTr("LNG_01114")
                        Layout.fillWidth: true

                        leftPadding: Theme.settingsCardPadding
                        rightPadding: Theme.settingsCardPadding
                        bottomPadding: Theme.settingsCardPadding
                        topPadding: Theme.settingsSectionTitleInsideCard ? (8 + (title !== "" ? implicitLabelHeight + 10 : 8)) : (Compact.contentPadding + (implicitLabelWidth > 0 ? implicitLabelHeight + Compact.spacing : 0))

                        background: Rectangle {
                            color: Theme.bgPanel
                            border.color: Theme.borderCard
                            border.width: 1
                            radius: Theme.settingsCardRadius
                        }
                        label: Text {
                            x: Theme.settingsSectionTitleInsideCard ? parent.leftPadding : 6
                            y: Theme.settingsSectionTitleInsideCard ? 12 : 0
                            width: parent.availableWidth
                            text: parent.title
                            color: Theme.settingsSectionTitleColor
                            font.weight: Theme.settingsSectionTitleInsideCard ? Font.DemiBold : Font.Bold
                            font.pixelSize: Theme.settingsSectionTitleSize
                            elide: Text.ElideRight
                        }

                        ColumnLayout {
                            anchors.fill: parent
                            spacing: Theme.spacingXs

                            Label {
                                text: qsTr("LNG_01104")
                                color: Theme.textPrimary
                                font.bold: true
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }

                            ComboBox {
                                id: topBarOverlapModeCombo
                                Layout.fillWidth: true
                                model: [
                                    { value: "theme" },
                                    { value: "overlay" },
                                    { value: "push" }
                                ]
                                textRole: "value"

                                function labelForItem(item) {
                                    if (!item) return "";
                                    if (item.value === "overlay") return qsTr("LNG_01106");
                                    if (item.value === "push") return qsTr("LNG_01107");
                                    return qsTr("LNG_01105");
                                }

                                background: Rectangle {
                                    implicitHeight: Math.max(34, Theme.controlHeight)
                                    color: Theme.bgSurfaceAlt
                                    border.color: topBarOverlapModeCombo.activeFocus ? Theme.borderFocus : Theme.borderStrong
                                    border.width: 1
                                    radius: Theme.radiusMd
                                }

                                contentItem: Text {
                                    text: topBarOverlapModeCombo.labelForItem(topBarOverlapModeCombo.model[topBarOverlapModeCombo.currentIndex])
                                    color: Theme.textBright
                                    font.pixelSize: Theme.fontSizeBase
                                    font.bold: true
                                    verticalAlignment: Text.AlignVCenter
                                    leftPadding: 12
                                    rightPadding: 30
                                    elide: Text.ElideRight
                                }

                                indicator: Image {
                                    x: topBarOverlapModeCombo.width - width - 10
                                    y: topBarOverlapModeCombo.topPadding + (topBarOverlapModeCombo.availableHeight - height) / 2
                                    width: 12
                                    height: 14
                                    sourceSize.width: 24
                                    sourceSize.height: 28
                                    source: {
                                        var c = Theme.svg((topBarOverlapModeCombo.hovered || topBarOverlapModeCombo.popup.visible) ? Theme.accent : Theme.textSecondary);
                                        return "data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='" + c + "' stroke-width='2.5' stroke-linecap='round' stroke-linejoin='round'><polyline points='7 9 12 4 17 9'/><polyline points='7 15 12 20 17 15'/></svg>";
                                    }
                                }

                                delegate: ItemDelegate {
                                    width: topBarOverlapModeCombo.popup.width - topBarOverlapModeCombo.popup.leftPadding - topBarOverlapModeCombo.popup.rightPadding
                                    implicitHeight: Math.max(36, overlapDelText.implicitHeight + 14)
                                    leftPadding: 12
                                    rightPadding: 12
                                    topPadding: 6
                                    bottomPadding: 6
                                    readonly property bool isCurrent: modelData.value === (viewSettings.topBarOverlapMode || "theme")
                                    contentItem: Text {
                                        id: overlapDelText
                                        text: topBarOverlapModeCombo.labelForItem(modelData)
                                        color: hovered || parent.isCurrent ? Theme.accent : Theme.textBright
                                        font.pixelSize: Theme.fontSizeBase
                                        font.bold: true
                                        wrapMode: Text.WordWrap
                                        verticalAlignment: Text.AlignVCenter
                                    }
                                    background: Rectangle {
                                        color: hovered ? Theme.bgHover : (parent.isCurrent ? Theme.bgSelected : "transparent")
                                        border.color: hovered ? Theme.accent : (parent.isCurrent ? Theme.borderAccent : "transparent")
                                        border.width: 1
                                        radius: Theme.radiusSm
                                    }
                                }

                                popup: Popup {
                                    y: topBarOverlapModeCombo.height + 2
                                    width: topBarOverlapModeCombo.width
                                    padding: 4
                                    implicitHeight: Math.min(340, topBarOverlapModeCombo.popup.visible ? (contentItem.implicitHeight + topPadding + bottomPadding + 2) : 0)
                                    contentItem: ListView {
                                        clip: true
                                        implicitHeight: contentHeight
                                        spacing: 2
                                        model: topBarOverlapModeCombo.popup.visible ? topBarOverlapModeCombo.delegateModel : null
                                        currentIndex: topBarOverlapModeCombo.highlightedIndex
                                        ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                                    }
                                    background: Rectangle {
                                        color: Theme.bgPopup
                                        border.color: Theme.borderFocus
                                        border.width: 1
                                        radius: Theme.radiusMd
                                    }
                                }

                                function syncOverlapSelection() {
                                    var mode = viewSettings.topBarOverlapMode || "theme";
                                    for (var i = 0; i < model.length; ++i) {
                                        if (model[i].value === mode) {
                                            currentIndex = i;
                                            return;
                                        }
                                    }
                                    currentIndex = 0;
                                }

                                Component.onCompleted: syncOverlapSelection()
                                onActivated: {
                                    var selectedMode = model[currentIndex].value;
                                    topBarOverlapModeCombo.popup.close();
                                    setPersistedSetting(viewSettings, "View", "topBarOverlapMode", selectedMode);
                                }

                                Connections {
                                    target: viewSettings
                                    function onTopBarOverlapModeChanged() {
                                        topBarOverlapModeCombo.syncOverlapSelection();
                                    }
                                }
                            }

                            Text {
                                text: qsTr("LNG_01108") + " " + qsTr("LNG_01115")
                                color: Theme.textMuted
                                font.pixelSize: Theme.fontSizeSm
                                wrapMode: Text.WordWrap
                                Layout.fillWidth: true
                            }
                        }
                    }

                    Item {
                        Layout.preferredHeight: 16
                    }
                }
            }
        }
    }

    // Modal dialogs declared safely at root scope
    Popup {
        id: gpuInfoPopup
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(540, parent ? parent.width - 40 : 500)
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside
        padding: 18

        background: Rectangle {
            color: Theme.bgPanel
            border.color: Theme.accent
            border.width: 1
            radius: 10
        }

        contentItem: ColumnLayout {
            spacing: 12

            Text {
                text: qsTr("LNG_00854")
                color: Theme.accent
                font.pixelSize: 14
                font.bold: true
                Layout.fillWidth: true
            }

            Text {
                text: qsTr("LNG_00855")
                color: Theme.textSecondary
                font.pixelSize: Theme.settingsBodyFontSize
                lineHeight: 1.35
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            Button {
                text: qsTr("LNG_00886")
                Layout.alignment: Qt.AlignRight
                implicitWidth: 96
                implicitHeight: 30
                contentItem: Text {
                    text: parent.text
                    color: Theme.textBright
                    font.pixelSize: 12
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: parent.hovered ? Theme.bgHover : Theme.bgSurface
                    border.color: Theme.accent
                    border.width: 1
                    radius: 6
                }
                onClicked: gpuInfoPopup.close()
            }
        }
    }

    ConfirmDialog {
        id: resetViewportFillOverridesDialog
        title: qsTr("LNG_00827")
        iconSource: "qrc:/images/icon-warning.svg"
        message: qsTr("LNG_00828").arg(rootOptionsPanel.viewportFillOverridesCount)
        onAccepted: rootOptionsPanel.resetAllViewportFillOverrides()
    }

    ConfirmDialog {
        id: layoutDeleteDialog
        title: qsTr("LNG_00222")
        iconSource: "qrc:/images/icon-trash.svg"
        property int index: -1
        property string kind: "preset" // "preset" | "nvr" | "nvr2"
        message: {
            var hasName = false;
            var layoutName = "";
            if (index >= 0 && index < layoutsCollectionModel.count) {
                var layout = layoutsCollectionModel.get(index);
                if (layout && layout.name && layout.name.trim() !== "") {
                    hasName = true;
                    layoutName = layout.name;
                }
            }
            if (kind === "nvr2") {
                return hasName ? qsTr("LNG_00221").arg(layoutName) : qsTr("LNG_00220");
            }
            if (kind === "nvr") {
                return hasName ? qsTr("LNG_00224").arg(layoutName) : qsTr("LNG_00223");
            }
            return hasName ? qsTr("LNG_00226").arg(layoutName) : qsTr("LNG_00225").arg(index + 1);
        }
        function openFor(idx, dialogKind) {
            index = idx;
            kind = dialogKind;
            open();
        }
        onAccepted: layoutsCollectionModel.remove(index)
    }

    Dialog {
        id: importPathsDialog
        modal: true
        parent: Overlay.overlay
        anchors.centerIn: parent
        width: Math.min(560, Overlay.overlay ? Overlay.overlay.width - 40 : 560)
        title: qsTr("LNG_00701")

        leftPadding: 16
        rightPadding: 16
        topPadding: 16
        bottomPadding: 16

        property string sourcePath: ""
        property string fileSnapshotPath: ""
        property string fileVideoPath: ""
        property bool fileSnapshotUsable: true
        property bool fileVideoUsable: true
        property string selectedSnapshotPath: ""
        property string selectedVideoPath: ""

        onOpened: {
            importSnapshotPathField.text = selectedSnapshotPath;
            importVideoPathField.text = selectedVideoPath;
        }

        function setStoragePaths(snapPath, vidPath) {
            selectedSnapshotPath = snapPath;
            selectedVideoPath = vidPath;
            importSnapshotPathField.text = snapPath;
            importVideoPathField.text = vidPath;
        }

        background: Rectangle {
            color: Theme.bgSurface
            border.color: Theme.border
            border.width: 1
            radius: 8
        }

        header: Rectangle {
            color: Theme.bgWindow
            height: 44
            implicitHeight: 44
            radius: 8

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 4
                color: Theme.bgWindow
            }

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: 1
                color: Theme.border
            }

            Text {
                anchors.fill: parent
                anchors.leftMargin: 16
                anchors.rightMargin: 16
                text: importPathsDialog.title
                color: Theme.accent
                font.bold: true
                font.pixelSize: 13
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
            }
        }

        contentItem: ColumnLayout {
            spacing: 12

            Text {
                text: qsTr("LNG_00702")
                color: Theme.textSecondary
                font.pixelSize: Theme.settingsBodyFontSize
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Label {
                    text: qsTr("LNG_00703")
                    color: Theme.textPrimary
                    font.pixelSize: 12
                    font.bold: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    TextField {
                        id: importSnapshotPathField
                        Layout.fillWidth: true
                        Layout.preferredHeight: 32
                        selectByMouse: true
                        color: Theme.textBright
                        font.pixelSize: 11
                        background: Rectangle {
                            color: Theme.bgWindow
                            radius: 4
                            border.color: importSnapshotPathField.activeFocus ? Theme.accent : Theme.border
                            border.width: 1
                        }
                        onTextChanged: importPathsDialog.selectedSnapshotPath = text
                    }

                    Button {
                        id: importBrowseSnapshotBtn
                        text: qsTr("LNG_00705")
                        Layout.preferredHeight: 32
                        leftPadding: 12
                        rightPadding: 12

                        contentItem: Text {
                            text: importBrowseSnapshotBtn.text
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.textPrimary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            color: importBrowseSnapshotBtn.pressed ? Theme.bgPressed : (importBrowseSnapshotBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                            radius: 6
                            border.color: importBrowseSnapshotBtn.hovered ? Theme.accent : Theme.border
                            border.width: 1
                        }
                        onClicked: {
                            var initial = importSnapshotPathField.text;
                            if (!Context.dirExists(initial)) {
                                initial = Context.homePath();
                            }
                            var selected = Context.selectFolder(qsTr("LNG_00237"), initial);
                            if (selected && selected !== "") {
                                importSnapshotPathField.text = selected;
                            }
                        }
                    }
                }

                Text {
                    visible: importPathsDialog.fileSnapshotPath !== "" &&
                             (!importPathsDialog.fileSnapshotUsable || importPathsDialog.fileSnapshotPath !== importSnapshotPathField.text)
                    text: importPathsDialog.fileSnapshotUsable
                        ? qsTr("LNG_00709").arg(importPathsDialog.fileSnapshotPath)
                        : qsTr("LNG_00708").arg(importPathsDialog.fileSnapshotPath)
                    color: importPathsDialog.fileSnapshotUsable ? Theme.textMuted : Theme.warn
                    font.pixelSize: 10
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Label {
                    text: qsTr("LNG_00704")
                    color: Theme.textPrimary
                    font.pixelSize: 12
                    font.bold: true
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    TextField {
                        id: importVideoPathField
                        Layout.fillWidth: true
                        Layout.preferredHeight: 32
                        selectByMouse: true
                        color: Theme.textBright
                        font.pixelSize: 11
                        background: Rectangle {
                            color: Theme.bgWindow
                            radius: 4
                            border.color: importVideoPathField.activeFocus ? Theme.accent : Theme.border
                            border.width: 1
                        }
                        onTextChanged: importPathsDialog.selectedVideoPath = text
                    }

                    Button {
                        id: importBrowseVideoBtn
                        text: qsTr("LNG_00705")
                        Layout.preferredHeight: 32
                        leftPadding: 12
                        rightPadding: 12

                        contentItem: Text {
                            text: importBrowseVideoBtn.text
                            font.pixelSize: 11
                            font.bold: true
                            color: Theme.textPrimary
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            color: importBrowseVideoBtn.pressed ? Theme.bgPressed : (importBrowseVideoBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                            radius: 6
                            border.color: importBrowseVideoBtn.hovered ? Theme.accent : Theme.border
                            border.width: 1
                        }
                        onClicked: {
                            var initial = importVideoPathField.text;
                            if (!Context.dirExists(initial)) {
                                initial = Context.homePath();
                            }
                            var selected = Context.selectFolder(qsTr("LNG_00235"), initial);
                            if (selected && selected !== "") {
                                importVideoPathField.text = selected;
                            }
                        }
                    }
                }

                Text {
                    visible: importPathsDialog.fileVideoPath !== "" &&
                             (!importPathsDialog.fileVideoUsable || importPathsDialog.fileVideoPath !== importVideoPathField.text)
                    text: importPathsDialog.fileVideoUsable
                        ? qsTr("LNG_00709").arg(importPathsDialog.fileVideoPath)
                        : qsTr("LNG_00708").arg(importPathsDialog.fileVideoPath)
                    color: importPathsDialog.fileVideoUsable ? Theme.textMuted : Theme.warn
                    font.pixelSize: 10
                    wrapMode: Text.WordWrap
                    Layout.fillWidth: true
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Button {
                    id: importKeepCurrentBtn
                    text: qsTr("LNG_00706")
                    Layout.preferredHeight: 28
                    leftPadding: 10
                    rightPadding: 10

                    contentItem: Text {
                        text: importKeepCurrentBtn.text
                        font.pixelSize: 11
                        color: Theme.textBright
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: importKeepCurrentBtn.pressed ? Theme.bgPressed : (importKeepCurrentBtn.hovered ? Theme.bgHover : Theme.bgPanel)
                        radius: 6
                        border.color: importKeepCurrentBtn.hovered ? Theme.accent : Theme.border
                        border.width: 1
                    }
                    onClicked: importPathsDialog.setStoragePaths(generalSettings.snapshotPath, generalSettings.videoPath)
                }

                Button {
                    id: importSystemDefaultsBtn
                    text: qsTr("LNG_00707")
                    Layout.preferredHeight: 28
                    leftPadding: 10
                    rightPadding: 10

                    contentItem: Text {
                        text: importSystemDefaultsBtn.text
                        font.pixelSize: 11
                        color: Theme.textBright
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: importSystemDefaultsBtn.pressed ? Theme.bgPressed : (importSystemDefaultsBtn.hovered ? Theme.bgHover : Theme.bgPanel)
                        radius: 6
                        border.color: importSystemDefaultsBtn.hovered ? Theme.accent : Theme.border
                        border.width: 1
                    }
                    onClicked: importPathsDialog.setStoragePaths(Context.defaultPicturesPath(), Context.defaultMoviesPath())
                }

                Item { Layout.fillWidth: true }
            }
        }

        footer: Rectangle {
            implicitHeight: 50
            color: Theme.bgWindow
            border.color: Theme.border
            border.width: 1
            radius: 8

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 1
                height: 4
                color: Theme.bgWindow
            }

            RowLayout {
                anchors.fill: parent
                anchors.margins: 10
                spacing: 8

                Item { Layout.fillWidth: true }

                Button {
                    id: importCancelBtn
                    text: qsTr("LNG_00711")
                    Layout.preferredHeight: 30
                    leftPadding: 14
                    rightPadding: 14

                    contentItem: Text {
                        text: importCancelBtn.text
                        font.bold: true
                        font.pixelSize: 12
                        color: importCancelBtn.pressed ? Theme.textMuted : Theme.textPrimary
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                    background: Rectangle {
                        color: importCancelBtn.pressed ? Theme.bgPressed : (importCancelBtn.hovered ? Theme.bgHover : Theme.bgSurface)
                        radius: 6
                        border.color: Theme.border
                        border.width: 1
                    }
                    onClicked: importPathsDialog.close()
                }

                CctvButton {
                    id: importConfirmBtn
                    text: qsTr("LNG_00710")
                    isCeladon: true
                    cornerRadius: 6
                    Layout.preferredHeight: 30
                    leftPadding: 16
                    rightPadding: 16
                    onClicked: {
                        var ok = Context.importSettings(
                            importPathsDialog.sourcePath,
                            importSnapshotPathField.text,
                            importVideoPathField.text
                        );
                        if (ok && typeof rootWindow !== "undefined" && rootWindow) {
                            rootWindow.lastRecordersSaveTime = 0;
                            rootWindow.lastSavedRecordersJson = "";
                            rootWindow.lastLoadedRecordersJson = "";
                        }
                        pageImportExportScrollView.statusSuccess = ok;
                        pageImportExportScrollView.statusMessage = ok
                            ? qsTr("LNG_00562").arg(importPathsDialog.sourcePath)
                            : qsTr("LNG_00563");
                        importPathsDialog.close();
                    }
                }
            }
        }
    }

    Connections {
        target: generalSettings
        function onSnapshotPathChanged() {
            if (!snapshotPathField.activeFocus && snapshotPathField.text !== generalSettings.snapshotPath) {
                snapshotPathField.text = generalSettings.snapshotPath;
            }
        }
        function onVideoPathChanged() {
            if (!videoPathField.activeFocus && videoPathField.text !== generalSettings.videoPath) {
                videoPathField.text = generalSettings.videoPath;
            }
        }
        function onDownloadTempPathChanged() {
            if (!downloadTempPathField.activeFocus && downloadTempPathField.text !== generalSettings.downloadTempPath) {
                downloadTempPathField.text = generalSettings.downloadTempPath;
            }
        }
        function onAuxiliaryLimitChanged() {
            var targetStr = generalSettings.auxiliaryLimit.toString();
            if (!auxiliaryLimitField.activeFocus && auxiliaryLimitField.text !== targetStr) {
                auxiliaryLimitField.text = targetStr;
            }
        }
        function onPlaybackOffsetSecondsChanged() {
            var targetStr = generalSettings.playbackOffsetSeconds.toString();
            if (!playbackOffsetSecondsField.activeFocus && playbackOffsetSecondsField.text !== targetStr) {
                playbackOffsetSecondsField.text = targetStr;
            }
        }
        function onPlaybackTimelineHoursChanged() {
            var targetStr = generalSettings.playbackTimelineHours.toString();
            if (!playbackTimelineHoursField.activeFocus && playbackTimelineHoursField.text !== targetStr) {
                playbackTimelineHoursField.text = targetStr;
            }
        }
    }


}
