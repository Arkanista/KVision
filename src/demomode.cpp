#include "demomode.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QImage>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QNetworkRequest>
#include <QSettings>
#include <QStandardPaths>
#include <QTimer>
#include <cstdio>
#include <initializer_list>

namespace {

constexpr int kMaxConcurrentDemoDownloads = 2;

struct DemoNvrDef {
    const char *name;
    const char *ip;
    int firstSpecIndex;
    int cameraCount;
};

const DemoNvrDef kDemoNvrs[] = {
    { "Main Building NVR", "10.20.30.10", 0, 12 },
    { "Branch Office NVR", "10.20.30.20", 12, 11 }
};

QJsonObject buildLayoutItem(const QString &url,
                            int rowSpan = 1,
                            int columnSpan = 1,
                            int visible = 0,
                            int streamMode = 0)
{
    QJsonObject item;
    item.insert(QStringLiteral("url"), url);
    item.insert(QStringLiteral("secondaryUrl"), QString());
    item.insert(QStringLiteral("rowSpan"), rowSpan);
    item.insert(QStringLiteral("columnSpan"), columnSpan);
    item.insert(QStringLiteral("savedRowSpan"), rowSpan);
    item.insert(QStringLiteral("savedColumnSpan"), columnSpan);
    item.insert(QStringLiteral("visible"), visible);
    item.insert(QStringLiteral("volume"), 0.0);
    item.insert(QStringLiteral("streamMode"), streamMode);
    item.insert(QStringLiteral("noUnmute"), false);
    item.insert(QStringLiteral("ignoreGlobalAVFormatOptions"), false);
    return item;
}

QJsonObject buildDemoLayout(const QString &uid,
                            const QString &name,
                            int cols,
                            int rows,
                            const QString &badgeColor,
                            const QStringList &groups,
                            const QJsonArray &items)
{
    QJsonObject model;
    model.insert(QStringLiteral("uid"), uid);
    model.insert(QStringLiteral("name"), name);
    model.insert(QStringLiteral("isNvr"), false);
    model.insert(QStringLiteral("nvrIp"), QString());
    model.insert(QStringLiteral("isNvrPreset"), false);

    QJsonObject sizeObj;
    sizeObj.insert(QStringLiteral("width"), cols);
    sizeObj.insert(QStringLiteral("height"), rows);
    model.insert(QStringLiteral("size"), sizeObj);

    QJsonObject arObj;
    arObj.insert(QStringLiteral("width"), 16);
    arObj.insert(QStringLiteral("height"), 9);
    model.insert(QStringLiteral("aspectRatio"), arObj);

    QJsonArray groupsArr;
    for (const QString &g : groups) {
        groupsArr.append(g);
    }
    model.insert(QStringLiteral("groups"), groupsArr);
    model.insert(QStringLiteral("showUngrouped"), true);
    model.insert(QStringLiteral("visible"), true);
    model.insert(QStringLiteral("badgeColor"), badgeColor);
    model.insert(QStringLiteral("items"), items);
    return model;
}

QString hikUrl(const QString &ip, int ch)
{
    return QStringLiteral("hikvision://%1/%2").arg(ip).arg(ch);
}

} // namespace

DemoMode *DemoMode::instance()
{
    static DemoMode *s_instance = new DemoMode(qApp);
    return s_instance;
}

DemoMode::DemoMode(QObject *parent)
    : QObject(parent)
{
}

QString DemoMode::demoDirPath()
{
    return QDir(QStandardPaths::writableLocation(QStandardPaths::TempLocation))
        .filePath(QStringLiteral("kvision-demo"));
}

QString DemoMode::demoConfigPath()
{
    return QDir(demoDirPath()).filePath(QStringLiteral("KVision-demo.conf"));
}

QString DemoMode::demoMediaDirPath()
{
    return QDir(demoDirPath()).filePath(QStringLiteral("media"));
}

QString DemoMode::demoThumbnailsDirPath()
{
    return QDir(demoDirPath()).filePath(QStringLiteral("thumbnails"));
}

QString DemoMode::demoMediaFilePath(const QString &recorderIp, int channelId)
{
    return QDir(demoMediaDirPath())
        .filePath(QStringLiteral("%1_%2.jpg").arg(recorderIp).arg(channelId));
}

QUrl DemoMode::demoMediaUrl(const QString &recorderIp, int channelId)
{
    const QString path = demoMediaFilePath(recorderIp, channelId);
    QFileInfo fi(path);
    if (fi.exists() && fi.size() > 0) {
        return QUrl::fromLocalFile(path);
    }
    return QUrl();
}

const QList<DemoMode::DemoCameraSpec> &DemoMode::cameraSpecs()
{
    static const QList<DemoCameraSpec> s_specs = {
        {
            QStringLiteral("10.20.30.10"), 1, QStringLiteral("Main Parking (PTZ)"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Industrial_Parking_Lot_(Unsplash).jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_01/1280/720")
        },
        {
            QStringLiteral("10.20.30.10"), 2, QStringLiteral("Street Corner (PTZ)"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Oakes_Avenue_and_1st_Street_intersection_in_Cle_Elum,_WA_(2024)_-_1.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_02/1280/720")
        },
        {
            QStringLiteral("10.20.30.10"), 3, QStringLiteral("Main Entrance"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/VU_Main_Building_Entrance.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_03/1280/720")
        },
        {
            QStringLiteral("10.20.30.10"), 4, QStringLiteral("Warehouse Floor"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Warehouse_goods.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_04/1280/720")
        },
        {
            QStringLiteral("10.20.30.10"), 5, QStringLiteral("Loading Dock"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Modern_loading_dock.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_05/1280/720")
        },
        {
            QStringLiteral("10.20.30.10"), 6, QStringLiteral("Town Plaza (PTZ)"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Drexel_Town_Square_May_2026_11_(Richard_Bolender_Plaza).jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_06/1280/720")
        },
        {
            QStringLiteral("10.20.30.10"), 7, QStringLiteral("Office Hallway"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Boxwood_PS_Hallway_1.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_07/1280/720")
        },
        {
            QStringLiteral("10.20.30.10"), 8, QStringLiteral("Intersection"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Little_Collins_Street_and_Elizabeth_Street_Intersection.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_08/1280/720")
        },
        {
            QStringLiteral("10.20.30.10"), 9, QStringLiteral("North Avenue"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Central_and_Lake_Street_intersection_-_Gardner,_MA_-_DSC00854.JPG?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_09/1280/720")
        },
        {
            QStringLiteral("10.20.30.10"), 10, QStringLiteral("Garage Deck"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/View_from_a_parking_garage_(Unsplash).jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_10/1280/720")
        },
        {
            QStringLiteral("10.20.30.10"), 11, QStringLiteral("South Courtyard (PTZ)"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Courtyard_Zappeion_Athens,_Greece.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_11/1280/720")
        },
        {
            QStringLiteral("10.20.30.10"), 12, QStringLiteral("Harbour Lobby"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Harbour_Building_lobby_2018.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_12/1280/720")
        },
        {
            QStringLiteral("10.20.30.20"), 1, QStringLiteral("Front Gate (PTZ)"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Building_Entrance.JPG?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_13/1280/720")
        },
        {
            QStringLiteral("10.20.30.20"), 2, QStringLiteral("Logistics Bay"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Ryder_managed_warehouse.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_14/1280/720")
        },
        {
            QStringLiteral("10.20.30.20"), 3, QStringLiteral("Server Room"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Server_Room_(22397102849).jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_15/1280/720")
        },
        {
            QStringLiteral("10.20.30.20"), 4, QStringLiteral("Access Road"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Misty_Suburban_Neighborhood_(Unsplash).jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_16/1280/720")
        },
        {
            QStringLiteral("10.20.30.20"), 5, QStringLiteral("Fuel Station"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/COSTCO_gas_station.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_17/1280/720")
        },
        {
            QStringLiteral("10.20.30.20"), 6, QStringLiteral("Storage Depot"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Warehouse.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_18/1280/720")
        },
        {
            QStringLiteral("10.20.30.20"), 7, QStringLiteral("Freight Ramp"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Container_Yard_at_Tokushima_Komatsushima_Port_Container_Terminal.JPG?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_19/1280/720")
        },
        {
            QStringLiteral("10.20.30.20"), 8, QStringLiteral("Market Square (PTZ)"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Herald_Square_td_(2022-11-13)_006_-_Pedestrian_Plaza.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_20/1280/720")
        },
        {
            QStringLiteral("10.20.30.20"), 9, QStringLiteral("Winter Hill Rd"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Foggy_suburban_street_on_a_winter_hill_in_Ontario.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_21/1280/720")
        },
        {
            QStringLiteral("10.20.30.20"), 10, QStringLiteral("Expressway East"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Highway_Traffic_India_Roads.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_22/1280/720")
        },
        {
            QStringLiteral("10.20.30.20"), 11, QStringLiteral("Federal Highway"),
            QStringLiteral("https://commons.wikimedia.org/wiki/Special:FilePath/Malaysia_Federal_Highway_Traffic_Jam.jpg?width=1280"),
            QStringLiteral("https://picsum.photos/seed/kvision_demo_cam_23/1280/720")
        }
    };
    return s_specs;
}

bool DemoMode::isPtzCamera(const QString &recorderIp, int channelId)
{
    QString cleanIp = recorderIp.trimmed();
    const int colonIdx = cleanIp.indexOf(QLatin1Char(':'));
    if (colonIdx > 0 && cleanIp.count(QLatin1Char(':')) == 1) {
        cleanIp = cleanIp.left(colonIdx);
    }

    if (cleanIp == QLatin1String("10.20.30.10")) {
        return channelId == 1 || channelId == 2 || channelId == 6 || channelId == 11;
    }
    if (cleanIp == QLatin1String("10.20.30.20")) {
        return channelId == 1 || channelId == 8;
    }
    return false;
}

bool DemoMode::prepareDemoConfig(bool resetConfig)
{
    QDir().mkpath(demoDirPath());
    QDir().mkpath(demoMediaDirPath());
    QDir().mkpath(demoThumbnailsDirPath());

    const QString cfgPath = demoConfigPath();
    if (!resetConfig && QFile::exists(cfgPath)) {
        return true;
    }

    QFile::remove(cfgPath);
    QSettings settings(cfgPath, QSettings::IniFormat);

    // General UI & behavior defaults for clean English showcase
    settings.setValue(QStringLiteral("language"), QStringLiteral("en"));
    settings.setValue(QStringLiteral("singleApplication"), true);
    settings.setValue(QStringLiteral("auxiliaryLimit"), 2);
    settings.setValue(QStringLiteral("allowSwappingViewports"), true);
    settings.setValue(QStringLiteral("enableContextMenu"), true);
    settings.setValue(QStringLiteral("enableRemoveCamera"), true);
    settings.setValue(QStringLiteral("enableChangeViewportSettings"), true);
    settings.setValue(QStringLiteral("enableStreamSelection"), true);
    settings.setValue(QStringLiteral("enableVideoFillMenu"), true);
    settings.setValue(QStringLiteral("enableMergeViewports"), true);
    settings.setValue(QStringLiteral("enableAddCamera"), true);
    settings.setValue(QStringLiteral("enableRenameCamera"), true);
    settings.setValue(QStringLiteral("lockGridSize"), true);
    settings.setValue(QStringLiteral("disableAudio"), true);
    settings.setValue(QStringLiteral("checkForUpdatesEnabled"), false);

    settings.beginGroup(QStringLiteral("RootWindow"));
    settings.setValue(QStringLiteral("width"), 1920);
    settings.setValue(QStringLiteral("height"), 1080);
    settings.setValue(QStringLiteral("fullScreen"), false);
    settings.endGroup();

    settings.beginGroup(QStringLiteral("MainLayout"));
    settings.setValue(QStringLiteral("currentIndex"), 0);
    settings.endGroup();

    settings.beginGroup(QStringLiteral("View"));
    settings.setValue(QStringLiteral("showTopBarByDefault"), true);
    settings.setValue(QStringLiteral("showCameraInfo"), true);
    settings.setValue(QStringLiteral("showChannelStatus"), true);
    settings.setValue(QStringLiteral("hoverControlIcons"), true);
    settings.setValue(QStringLiteral("showInfoOnHoverOnly"), false);
    settings.setValue(QStringLiteral("topBarBgTransparency"), 40);
    settings.setValue(QStringLiteral("viewportBadgeFontSize"), 9);
    settings.endGroup();

    settings.beginGroup(QStringLiteral("NvrMonitoring"));
    settings.setValue(QStringLiteral("enabled"), true);
    settings.endGroup();

    const QList<DemoCameraSpec> &specs = cameraSpecs();
    QJsonArray recordersArr;
    for (const DemoNvrDef &nvr : kDemoNvrs) {
        QJsonObject recObj;
        recObj.insert(QStringLiteral("name"), QString::fromLatin1(nvr.name));
        recObj.insert(QStringLiteral("ip"), QString::fromLatin1(nvr.ip));
        recObj.insert(QStringLiteral("port"), 8000);
        recObj.insert(QStringLiteral("sdkPort"), 8000);
        recObj.insert(QStringLiteral("httpPort"), 80);
        recObj.insert(QStringLiteral("rtspPort"), 554);
        recObj.insert(QStringLiteral("username"), QStringLiteral("demo"));
        recObj.insert(QStringLiteral("password"), QStringLiteral("demo"));
        recObj.insert(QStringLiteral("remoteRecorder"), false);

        QJsonArray camsArr;
        for (int i = 0; i < nvr.cameraCount; ++i) {
            const DemoCameraSpec &spec = specs.at(nvr.firstSpecIndex + i);
            QJsonObject camObj;
            camObj.insert(QStringLiteral("channelId"), spec.channelId);
            camObj.insert(QStringLiteral("name"), spec.cameraName);
            camObj.insert(QStringLiteral("online"), true);
            camObj.insert(QStringLiteral("streamType"), 0);
            camsArr.append(camObj);
        }
        recObj.insert(QStringLiteral("cameras"), camsArr);
        recordersArr.append(recObj);
    }

    settings.beginGroup(QStringLiteral("Hikvision"));
    settings.setValue(QStringLiteral("useRealStreams"), true);
    settings.setValue(QStringLiteral("recordersJson"),
                      QString::fromUtf8(QJsonDocument(recordersArr).toJson(QJsonDocument::Compact)));
    settings.endGroup();

    struct CamSlot { const char *ip; int ch; };
    const auto appendSlots = [](QJsonArray &arr, const std::initializer_list<CamSlot> &slotsList, int streamMode) {
        for (const CamSlot &s : slotsList) {
            arr.append(buildLayoutItem(hikUrl(QString::fromLatin1(s.ip), s.ch), 1, 1, 0, streamMode));
        }
    };

    // 1. Main 3x3 (9 unique cameras mixed across both NVRs)
    QJsonArray main3x3Items;
    appendSlots(main3x3Items, {
        { "10.20.30.10", 3 }, // Main Entrance
        { "10.20.30.20", 2 }, // Logistics Bay
        { "10.20.30.10", 1 }, // Main Parking
        { "10.20.30.20", 8 }, // Market Square
        { "10.20.30.10", 11 }, // South Courtyard
        { "10.20.30.20", 4 }, // Access Road
        { "10.20.30.10", 5 }, // Loading Dock
        { "10.20.30.20", 5 }, // Fuel Station
        { "10.20.30.10", 8 }  // Intersection
    }, 0);

    // 2. Featured 1+5 (2x2 hero cell + 5 unique sub cells)
    QJsonArray featuredItems;
    featuredItems.append(buildLayoutItem(hikUrl(QStringLiteral("10.20.30.10"), 6), 2, 2, 0, 1)); // Town Plaza
    featuredItems.append(buildLayoutItem(QString(), 1, 1, 1));
    featuredItems.append(buildLayoutItem(hikUrl(QStringLiteral("10.20.30.20"), 1)));          // Front Gate
    featuredItems.append(buildLayoutItem(QString(), 1, 1, 1));
    featuredItems.append(buildLayoutItem(QString(), 1, 1, 1));
    featuredItems.append(buildLayoutItem(hikUrl(QStringLiteral("10.20.30.10"), 4)));          // Warehouse Floor
    featuredItems.append(buildLayoutItem(hikUrl(QStringLiteral("10.20.30.20"), 3)));          // Server Room
    featuredItems.append(buildLayoutItem(hikUrl(QStringLiteral("10.20.30.10"), 9)));          // North Avenue
    featuredItems.append(buildLayoutItem(hikUrl(QStringLiteral("10.20.30.20"), 11)));         // Federal Highway

    // 3. Entrance 2x2 (4 unique cameras)
    QJsonArray entrance2x2Items;
    appendSlots(entrance2x2Items, {
        { "10.20.30.10", 12 }, // Harbour Lobby
        { "10.20.30.20", 9 },  // Winter Hill Rd
        { "10.20.30.10", 2 },  // Street Corner
        { "10.20.30.20", 10 }  // Expressway East
    }, 1);

    // 4. Branch 2x2 (4 unique cameras)
    QJsonArray branch2x2Items;
    appendSlots(branch2x2Items, {
        { "10.20.30.10", 10 }, // Garage Deck
        { "10.20.30.20", 6 },  // Storage Depot
        { "10.20.30.10", 7 },  // Office Hallway
        { "10.20.30.20", 7 }   // Freight Ramp
    }, 1);

    QJsonArray modelsArr;
    modelsArr.append(buildDemoLayout(QStringLiteral("demo-main-3x3"), QStringLiteral("Main 3x3"), 3, 3,
                                     QStringLiteral("#2196f3"), { QStringLiteral("Headquarters") }, main3x3Items));
    modelsArr.append(buildDemoLayout(QStringLiteral("demo-featured-1x5"), QStringLiteral("Featured 1+5"), 3, 3,
                                     QStringLiteral("#f59e0b"), { QStringLiteral("Headquarters") }, featuredItems));
    modelsArr.append(buildDemoLayout(QStringLiteral("demo-entrance-2x2"), QStringLiteral("Entrance 2x2"), 2, 2,
                                     QStringLiteral("#10b981"), { QStringLiteral("Headquarters") }, entrance2x2Items));
    modelsArr.append(buildDemoLayout(QStringLiteral("demo-branch-2x2"), QStringLiteral("Branch 2x2"), 2, 2,
                                     QStringLiteral("#8b5cf6"), { QStringLiteral("Branch Site") }, branch2x2Items));

    settings.beginGroup(QStringLiteral("ViewportsLayoutsCollection"));
    settings.setValue(QStringLiteral("groupOrder"),
                      QStringLiteral("[\"__UNGROUPED__\",\"Headquarters\",\"Branch Site\"]"));
    settings.setValue(QStringLiteral("groupMeta"), QStringLiteral("{}"));
    settings.setValue(QStringLiteral("models"),
                      QString::fromUtf8(QJsonDocument(modelsArr).toJson(QJsonDocument::Compact)));
    settings.endGroup();

    settings.sync();

    std::fprintf(stderr, "[DemoMode] Isolated config: %s\n", qPrintable(cfgPath));
    std::fprintf(stderr, "[DemoMode] Media cache dir: %s\n", qPrintable(demoMediaDirPath()));
    std::fflush(stderr);

    return settings.status() == QSettings::NoError;
}

void DemoMode::startMediaDownloads()
{
    if (m_downloadsStarted) {
        return;
    }
    m_downloadsStarted = true;

    if (!m_netManager) {
        m_netManager = new QNetworkAccessManager(this);
    }

    m_nextSpecIndex = 0;
    QTimer::singleShot(120, this, &DemoMode::enqueueNextDownload);
}

void DemoMode::enqueueNextDownload()
{
    const QList<DemoCameraSpec> &specs = cameraSpecs();
    while (m_activeDownloads < kMaxConcurrentDemoDownloads && m_nextSpecIndex < specs.size()) {
        const int idx = m_nextSpecIndex++;
        const DemoCameraSpec &spec = specs.at(idx);
        const QString mediaPath = demoMediaFilePath(spec.recorderIp, spec.channelId);
        QFileInfo fi(mediaPath);
        if (fi.exists() && fi.size() > 0) {
            ensureThumbnailFromMedia(mediaPath, spec.recorderIp, spec.channelId);
            const QString cacheKey = QStringLiteral("%1_%2").arg(spec.recorderIp).arg(spec.channelId);
            QTimer::singleShot(0, this, [this, cacheKey]() {
                emit mediaUpdated(cacheKey);
            });
            continue;
        }
        startDownload(idx, false);
    }
}

void DemoMode::startDownload(int specIndex, bool useFallback)
{
    const QList<DemoCameraSpec> &specs = cameraSpecs();
    if (specIndex < 0 || specIndex >= specs.size()) {
        return;
    }

    const DemoCameraSpec &spec = specs.at(specIndex);
    const QUrl url(useFallback ? spec.fallbackUrl : spec.primaryUrl);
    QNetworkRequest req(url);
    req.setRawHeader("User-Agent", "KVision-VMS-Demo/2.8 (https://github.com/Arkanista/KVision)");
    req.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);

    m_activeDownloads++;
    QNetworkReply *reply = m_netManager->get(req);
    connect(reply, &QNetworkReply::finished, this, [this, reply, specIndex, useFallback]() {
        handleDownloadFinished(reply, specIndex, useFallback);
    });
}

void DemoMode::handleDownloadFinished(QNetworkReply *reply, int specIndex, bool useFallback)
{
    m_activeDownloads = qMax(0, m_activeDownloads - 1);

    const QList<DemoCameraSpec> &specs = cameraSpecs();
    const DemoCameraSpec &spec = specs.at(specIndex);
    const QByteArray payload = reply->readAll();
    const QNetworkReply::NetworkError netErr = reply->error();
    const QString errStr = reply->errorString();
    reply->deleteLater();

    bool saved = false;
    if (netErr == QNetworkReply::NoError && !payload.isEmpty()) {
        saved = saveDemoImageAndThumbnail(payload, spec.recorderIp, spec.channelId);
    }

    if (saved) {
        const QString cacheKey = QStringLiteral("%1_%2").arg(spec.recorderIp).arg(spec.channelId);
        emit mediaUpdated(cacheKey);
    } else if (!useFallback) {
        std::fprintf(stderr, "[DemoMode] Primary fetch failed for %s ch %d (%s), trying fallback...\n",
                     qPrintable(spec.recorderIp), spec.channelId, qPrintable(errStr));
        std::fflush(stderr);
        startDownload(specIndex, true);
        return;
    } else {
        std::fprintf(stderr, "[DemoMode] Fallback fetch failed for %s ch %d (%s)\n",
                     qPrintable(spec.recorderIp), spec.channelId, qPrintable(errStr));
        std::fflush(stderr);
    }

    QTimer::singleShot(120, this, &DemoMode::enqueueNextDownload);
}

bool DemoMode::saveDemoImageAndThumbnail(const QByteArray &data, const QString &recorderIp, int channelId)
{
    QImage img;
    if (!img.loadFromData(data) || img.isNull()) {
        return false;
    }

    QImage scaledMain = (img.width() > 1280)
                            ? img.scaledToWidth(1280, Qt::SmoothTransformation)
                            : img;

    const QString mediaPath = demoMediaFilePath(recorderIp, channelId);
    QDir().mkpath(QFileInfo(mediaPath).absolutePath());
    if (!scaledMain.save(mediaPath, "JPEG", 92)) {
        return false;
    }

    ensureThumbnailFromMedia(mediaPath, recorderIp, channelId);
    return true;
}

void DemoMode::ensureThumbnailFromMedia(const QString &mediaPath, const QString &recorderIp, int channelId)
{
    const QString thumbPath = QDir(demoThumbnailsDirPath())
                                  .filePath(QStringLiteral("%1_%2.jpg").arg(recorderIp).arg(channelId));
    QFileInfo thumbInfo(thumbPath);
    if (thumbInfo.exists() && thumbInfo.size() > 0) {
        return;
    }

    QImage img(mediaPath);
    if (img.isNull()) {
        return;
    }
    QImage thumb = img.scaled(320, 180, Qt::KeepAspectRatioByExpanding, Qt::SmoothTransformation);
    if (thumb.width() > 320 || thumb.height() > 180) {
        thumb = thumb.copy((thumb.width() - 320) / 2, (thumb.height() - 180) / 2, 320, 180);
    }
    QDir().mkpath(QFileInfo(thumbPath).absolutePath());
    thumb.save(thumbPath, "JPEG", 88);
}
