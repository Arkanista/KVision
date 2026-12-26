#include "windowplacement.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QGuiApplication>
#include <QHash>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QPointer>
#include <QScreen>
#include <QSet>
#include <QSettings>
#include <QStandardPaths>
#include <QTimer>
#include <QWindow>
#include <QXmlStreamReader>
#include <QtGlobal>

namespace {

const int kMinWindowWidth = 320;
const int kMinWindowHeight = 200;
const int kDefaultWindowWidth = 1280 + 48;
const int kDefaultWindowHeight = 720;
const qint64 kMaxDisplayConfigBytes = 1024 * 1024;

QByteArray readBoundedFile(const QString &path, qint64 maxBytes)
{
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly)) {
        return QByteArray();
    }
    if (file.size() > maxBytes) {
        return QByteArray();
    }
    return file.read(maxBytes);
}

QString normalizeWindowState(const QString &raw)
{
    const QString v = raw.trimmed().toLower();
    if (v == QLatin1String("fullscreen") || v == QLatin1String("maximized")) {
        return v;
    }
    return QStringLiteral("windowed");
}

QList<WindowPlacement::ScreenDescriptor> collectScreens(int &outPrimaryIndex)
{
    QList<WindowPlacement::ScreenDescriptor> result;
    outPrimaryIndex = 0;
    const QList<QScreen *> screens = QGuiApplication::screens();
    QScreen *primary = QGuiApplication::primaryScreen();
    for (int i = 0; i < screens.size(); ++i) {
        QScreen *s = screens.at(i);
        if (!s) {
            continue;
        }
        if (s == primary) {
            outPrimaryIndex = result.size();
        }
        WindowPlacement::ScreenDescriptor desc;
        desc.name = s->name().trimmed();
        desc.manufacturer = s->manufacturer().trimmed();
        desc.model = s->model().trimmed();
        desc.serialNumber = s->serialNumber().trimmed();
        desc.geometry = s->geometry();
        desc.availableGeometry = s->availableGeometry();
        result.append(desc);
    }
    return result;
}

void removeCategoryPlacementKeys(QSettings &settings, const QString &category)
{
    settings.beginGroup(category);
    settings.remove(QStringLiteral("hasSavedPlacement"));
    settings.remove(QStringLiteral("screenName"));
    settings.remove(QStringLiteral("screenManufacturer"));
    settings.remove(QStringLiteral("screenModel"));
    settings.remove(QStringLiteral("screenSerial"));
    settings.remove(QStringLiteral("screenIndex"));
    settings.remove(QStringLiteral("relX"));
    settings.remove(QStringLiteral("relY"));
    settings.remove(QStringLiteral("x"));
    settings.remove(QStringLiteral("y"));
    settings.remove(QStringLiteral("width"));
    settings.remove(QStringLiteral("height"));
    settings.remove(QStringLiteral("windowState"));
    settings.remove(QStringLiteral("fullScreen"));
    settings.endGroup();
}

} // namespace

WindowPlacement::WindowPlacement(QObject *parent)
    : QObject(parent)
{
}

void WindowPlacement::setConfigPath(const QString &configPath)
{
    m_configPath = configPath.trimmed();
}

QString WindowPlacement::configPath() const
{
    return effectiveConfigPath();
}

QString WindowPlacement::effectiveConfigPath() const
{
    if (!m_configPath.isEmpty()) {
        return m_configPath;
    }
    return QSettings().fileName();
}

bool WindowPlacement::isWayland() const
{
    return QGuiApplication::platformName().toLower().startsWith(QLatin1String("wayland"));
}

int WindowPlacement::matchScreenIndex(const QList<ScreenDescriptor> &screens,
                                      const SavedWindowPlacement &saved,
                                      int primaryIndex)
{
    if (screens.isEmpty()) {
        return -1;
    }
    const int safePrimary = qBound(0, primaryIndex, screens.size() - 1);
    const QString name = saved.screenName.trimmed();
    const QString serial = saved.screenSerial.trimmed();
    const QString mfg = saved.screenManufacturer.trimmed();
    const QString model = saved.screenModel.trimmed();

    // 1. Exact connector name + non-empty serial number match.
    if (!name.isEmpty() && !serial.isEmpty()) {
        for (int i = 0; i < screens.size(); ++i) {
            if (screens.at(i).name.compare(name, Qt::CaseInsensitive) == 0
                && screens.at(i).serialNumber.compare(serial, Qt::CaseInsensitive) == 0) {
                return i;
            }
        }
    }

    // 2. Non-empty serial number match (handles moving cable to another port).
    if (!serial.isEmpty()) {
        for (int i = 0; i < screens.size(); ++i) {
            if (screens.at(i).serialNumber.compare(serial, Qt::CaseInsensitive) == 0) {
                return i;
            }
        }
    }

    // 3. Exact connector / OS display name match (DP-1, HDMI-A-1, \\.\DISPLAY1).
    if (!name.isEmpty()) {
        for (int i = 0; i < screens.size(); ++i) {
            if (screens.at(i).name.compare(name, Qt::CaseInsensitive) == 0) {
                return i;
            }
        }
    }

    // 4. Unique non-empty manufacturer + model match.
    if (!mfg.isEmpty() || !model.isEmpty()) {
        int matchIdx = -1;
        int matchCount = 0;
        for (int i = 0; i < screens.size(); ++i) {
            const bool mfgOk = mfg.isEmpty() || screens.at(i).manufacturer.compare(mfg, Qt::CaseInsensitive) == 0;
            const bool modelOk = model.isEmpty() || screens.at(i).model.compare(model, Qt::CaseInsensitive) == 0;
            if (mfgOk && modelOk) {
                matchIdx = i;
                ++matchCount;
            }
        }
        if (matchCount == 1) {
            return matchIdx;
        }
    }

    // 5. Fallback to saved screen index if still within current topology.
    if (saved.screenIndex >= 0 && saved.screenIndex < screens.size()) {
        return saved.screenIndex;
    }

    // 6. Disconnected monitor fallback: primary screen.
    return safePrimary;
}

QString WindowPlacement::parseKWinPrimaryConnector(const QByteArray &jsonData,
                                                   const QList<ScreenDescriptor> &activeScreens)
{
    if (jsonData.isEmpty() || activeScreens.isEmpty()) {
        return QString();
    }

    QJsonParseError parseError;
    const QJsonDocument doc = QJsonDocument::fromJson(jsonData, &parseError);
    if (parseError.error != QJsonParseError::NoError || !doc.isArray()) {
        return QString();
    }

    QJsonArray outputsArr;
    QJsonArray setupsArr;
    const QJsonArray rootArr = doc.array();
    for (const QJsonValue &entryVal : rootArr) {
        if (!entryVal.isObject()) {
            continue;
        }
        const QJsonObject entryObj = entryVal.toObject();
        const QString name = entryObj.value(QStringLiteral("name")).toString();
        if (name == QLatin1String("outputs")) {
            outputsArr = entryObj.value(QStringLiteral("data")).toArray();
        } else if (name == QLatin1String("setups")) {
            setupsArr = entryObj.value(QStringLiteral("data")).toArray();
        }
    }

    if (outputsArr.isEmpty() || setupsArr.isEmpty()) {
        return QString();
    }

    QVector<QString> connectorByIndex;
    connectorByIndex.reserve(outputsArr.size());
    QHash<QString, QString> connectorByUuid;
    for (const QJsonValue &outVal : outputsArr) {
        if (!outVal.isObject()) {
            connectorByIndex.append(QString());
            continue;
        }
        const QJsonObject outObj = outVal.toObject();
        const QString connector = outObj.value(QStringLiteral("connectorName")).toString().trimmed();
        connectorByIndex.append(connector);
        const QString uuid = outObj.value(QStringLiteral("uuid")).toString().trimmed();
        if (!uuid.isEmpty() && !connector.isEmpty()) {
            connectorByUuid.insert(uuid, connector);
        }
    }

    QHash<QString, QPoint> activePosByLower;
    for (const ScreenDescriptor &s : activeScreens) {
        const QString lower = s.name.trimmed().toLower();
        if (!lower.isEmpty()) {
            activePosByLower.insert(lower, s.geometry.topLeft());
        }
    }
    if (activePosByLower.isEmpty()) {
        return QString();
    }

    int bestScore = -1;
    QString bestPrimary;

    for (const QJsonValue &setupVal : setupsArr) {
        if (!setupVal.isObject()) {
            continue;
        }
        const QJsonObject setupObj = setupVal.toObject();
        const QJsonArray setupOutputs = setupObj.value(QStringLiteral("outputs")).toArray();
        const bool lidClosed = setupObj.value(QStringLiteral("lidClosed")).toBool(false);

        QSet<QString> enabledConnectorsLower;
        int posMatches = 0;
        bool validMatch = true;

        bool hasPositivePrio = false;
        int bestPosPrio = 0;
        QString bestPosPrimary;
        bool hasNonNegPrio = false;
        int bestNonNegPrio = 0;
        QString bestNonNegPrimary;

        for (const QJsonValue &soVal : setupOutputs) {
            if (!soVal.isObject()) {
                continue;
            }
            const QJsonObject soObj = soVal.toObject();
            if (soObj.contains(QStringLiteral("enabled")) && !soObj.value(QStringLiteral("enabled")).toBool(true)) {
                continue;
            }

            QString connector;
            const QJsonValue idxVal = soObj.value(QStringLiteral("outputIndex"));
            if (idxVal.isDouble()) {
                const int idx = idxVal.toInt(-1);
                if (idx >= 0 && idx < connectorByIndex.size()) {
                    connector = connectorByIndex.at(idx);
                }
            }
            if (connector.isEmpty()) {
                const QString outputId = soObj.value(QStringLiteral("outputId")).toString().trimmed();
                if (!outputId.isEmpty()) {
                    connector = connectorByUuid.value(outputId);
                }
            }
            if (connector.isEmpty()) {
                validMatch = false;
                break;
            }

            const QString lower = connector.toLower();
            if (!activePosByLower.contains(lower)) {
                validMatch = false;
                break;
            }
            enabledConnectorsLower.insert(lower);

            const QJsonValue posVal = soObj.value(QStringLiteral("position"));
            if (posVal.isObject()) {
                const QJsonObject posObj = posVal.toObject();
                if (posObj.value(QStringLiteral("x")).isDouble() && posObj.value(QStringLiteral("y")).isDouble()) {
                    const QPoint pos(posObj.value(QStringLiteral("x")).toInt(),
                                     posObj.value(QStringLiteral("y")).toInt());
                    if (activePosByLower.value(lower) == pos) {
                        ++posMatches;
                    }
                }
            }

            if (soObj.value(QStringLiteral("priority")).isDouble()) {
                const int prio = soObj.value(QStringLiteral("priority")).toInt(-1);
                if (prio > 0 && (!hasPositivePrio || prio < bestPosPrio)) {
                    hasPositivePrio = true;
                    bestPosPrio = prio;
                    bestPosPrimary = connector;
                }
                if (prio >= 0 && (!hasNonNegPrio || prio < bestNonNegPrio)) {
                    hasNonNegPrio = true;
                    bestNonNegPrio = prio;
                    bestNonNegPrimary = connector;
                }
            }
        }

        if (!validMatch || enabledConnectorsLower.size() != activePosByLower.size()) {
            continue;
        }

        const QString chosenPrimary = hasPositivePrio ? bestPosPrimary : (hasNonNegPrio ? bestNonNegPrimary : QString());
        if (chosenPrimary.isEmpty()) {
            continue;
        }

        const int score = 100 + posMatches * 10 + (lidClosed ? 0 : 1);
        if (score > bestScore) {
            bestScore = score;
            bestPrimary = chosenPrimary;
        }
    }

    return bestPrimary;
}

QString WindowPlacement::parseGnomePrimaryConnector(const QByteArray &xmlData,
                                                    const QList<ScreenDescriptor> &activeScreens)
{
    if (xmlData.isEmpty() || activeScreens.isEmpty()) {
        return QString();
    }

    QHash<QString, QPoint> activePosByLower;
    for (const ScreenDescriptor &s : activeScreens) {
        const QString lower = s.name.trimmed().toLower();
        if (!lower.isEmpty()) {
            activePosByLower.insert(lower, s.geometry.topLeft());
        }
    }
    if (activePosByLower.isEmpty()) {
        return QString();
    }

    QXmlStreamReader xml(xmlData);
    int bestScore = -1;
    QString bestPrimary;

    bool inConfig = false;
    bool inLogical = false;
    bool inMonitor = false;
    bool inMonitorSpec = false;

    QSet<QString> cfgConnectorsLower;
    int cfgPosMatches = 0;
    QString cfgPrimary;

    bool logicalPrimary = false;
    bool hasX = false;
    bool hasY = false;
    int logicalX = 0;
    int logicalY = 0;
    QStringList logicalConnectors;

    while (!xml.atEnd()) {
        const auto token = xml.readNext();
        if (token == QXmlStreamReader::StartElement) {
            const QStringRef tag = xml.name();
            if (tag == QLatin1String("configuration")) {
                inConfig = true;
                cfgConnectorsLower.clear();
                cfgPosMatches = 0;
                cfgPrimary.clear();
            } else if (inConfig && tag == QLatin1String("logicalmonitor")) {
                inLogical = true;
                logicalPrimary = false;
                hasX = false;
                hasY = false;
                logicalX = 0;
                logicalY = 0;
                logicalConnectors.clear();
            } else if (inLogical && tag == QLatin1String("monitor")) {
                inMonitor = true;
            } else if (inMonitor && tag == QLatin1String("monitorspec")) {
                inMonitorSpec = true;
            } else if (inLogical && !inMonitor && tag == QLatin1String("x")) {
                bool ok = false;
                const int val = xml.readElementText().trimmed().toInt(&ok);
                if (ok) {
                    hasX = true;
                    logicalX = val;
                }
            } else if (inLogical && !inMonitor && tag == QLatin1String("y")) {
                bool ok = false;
                const int val = xml.readElementText().trimmed().toInt(&ok);
                if (ok) {
                    hasY = true;
                    logicalY = val;
                }
            } else if (inLogical && !inMonitor && tag == QLatin1String("primary")) {
                const QString text = xml.readElementText().trimmed().toLower();
                logicalPrimary = (text == QLatin1String("yes") || text == QLatin1String("true") || text == QLatin1String("1"));
            } else if (inMonitorSpec && tag == QLatin1String("connector")) {
                const QString conn = xml.readElementText().trimmed();
                if (!conn.isEmpty()) {
                    logicalConnectors.append(conn);
                }
            }
        } else if (token == QXmlStreamReader::EndElement) {
            const QStringRef tag = xml.name();
            if (tag == QLatin1String("monitorspec")) {
                inMonitorSpec = false;
            } else if (tag == QLatin1String("monitor")) {
                inMonitor = false;
            } else if (tag == QLatin1String("logicalmonitor")) {
                inLogical = false;
                for (const QString &conn : logicalConnectors) {
                    const QString lower = conn.toLower();
                    cfgConnectorsLower.insert(lower);
                    if (hasX && hasY && activePosByLower.contains(lower)
                        && activePosByLower.value(lower) == QPoint(logicalX, logicalY)) {
                        ++cfgPosMatches;
                    }
                    if (logicalPrimary && cfgPrimary.isEmpty()) {
                        cfgPrimary = conn;
                    }
                }
            } else if (tag == QLatin1String("configuration")) {
                inConfig = false;
                if (!cfgPrimary.isEmpty() && cfgConnectorsLower.size() == activePosByLower.size()) {
                    bool allMatch = true;
                    for (const QString &lower : cfgConnectorsLower) {
                        if (!activePosByLower.contains(lower)) {
                            allMatch = false;
                            break;
                        }
                    }
                    if (allMatch) {
                        const int score = 100 + cfgPosMatches * 10;
                        if (score > bestScore) {
                            bestScore = score;
                            bestPrimary = cfgPrimary;
                        }
                    }
                }
            }
        }
    }

    if (xml.hasError()) {
        return QString();
    }
    return bestPrimary;
}

int WindowPlacement::resolvePrimaryScreenIndex(const QList<ScreenDescriptor> &screens,
                                               int qtPrimaryIndex,
                                               bool wayland,
                                               const QString &configDir)
{
    if (screens.isEmpty()) {
        return -1;
    }
    const int safeQtPrimary = qBound(0, qtPrimaryIndex, screens.size() - 1);
    if (!wayland || screens.size() <= 1) {
        return safeQtPrimary;
    }

    const QString baseDir = configDir.isEmpty()
        ? QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation)
        : configDir;
    if (baseDir.isEmpty()) {
        return safeQtPrimary;
    }

    QString primaryConnector;
    const QString kwinPath = QDir(baseDir).filePath(QStringLiteral("kwinoutputconfig.json"));
    const QByteArray kwinData = readBoundedFile(kwinPath, kMaxDisplayConfigBytes);
    if (!kwinData.isEmpty()) {
        primaryConnector = parseKWinPrimaryConnector(kwinData, screens);
    }

    if (primaryConnector.isEmpty()) {
        const QString gnomePath = QDir(baseDir).filePath(QStringLiteral("monitors.xml"));
        const QByteArray gnomeData = readBoundedFile(gnomePath, kMaxDisplayConfigBytes);
        if (!gnomeData.isEmpty()) {
            primaryConnector = parseGnomePrimaryConnector(gnomeData, screens);
        }
    }

    if (!primaryConnector.isEmpty()) {
        for (int i = 0; i < screens.size(); ++i) {
            if (screens.at(i).name.compare(primaryConnector, Qt::CaseInsensitive) == 0) {
                return i;
            }
        }
    }

    return safeQtPrimary;
}

QScreen *WindowPlacement::resolvePrimaryScreen() const
{
    int qtPrimaryIdx = 0;
    const QList<ScreenDescriptor> descriptors = collectScreens(qtPrimaryIdx);
    const QList<QScreen *> screens = QGuiApplication::screens();
    if (descriptors.isEmpty() || screens.isEmpty()) {
        return QGuiApplication::primaryScreen();
    }
    const int idx = resolvePrimaryScreenIndex(descriptors, qtPrimaryIdx, isWayland());
    if (idx >= 0 && idx < screens.size() && screens.at(idx)) {
        return screens.at(idx);
    }
    return QGuiApplication::primaryScreen();
}

QRect WindowPlacement::computeClampedRect(const QRect &availableGeom,
                                          const SavedWindowPlacement &saved,
                                          bool useDefaultCentered)
{
    const QRect avail = availableGeom.isValid() && availableGeom.width() > 0 && availableGeom.height() > 0
        ? availableGeom
        : QRect(0, 0, 1920, 1080);

    const int maxW = qMax(kMinWindowWidth, avail.width());
    const int maxH = qMax(kMinWindowHeight, avail.height());

    if (useDefaultCentered) {
        const int targetW = qMin(kDefaultWindowWidth, qMax(kMinWindowWidth, avail.width() * 9 / 10));
        const int targetH = qMin(kDefaultWindowHeight, qMax(kMinWindowHeight, avail.height() * 9 / 10));
        const int w = qBound(qMin(kMinWindowWidth, avail.width()), targetW, avail.width());
        const int h = qBound(qMin(kMinWindowHeight, avail.height()), targetH, avail.height());
        const int x = avail.left() + qMax(0, (avail.width() - w) / 2);
        const int y = avail.top() + qMax(0, (avail.height() - h) / 2);
        return QRect(x, y, w, h);
    }

    const int w = qBound(qMin(kMinWindowWidth, avail.width()), saved.width, maxW);
    const int h = qBound(qMin(kMinWindowHeight, avail.height()), saved.height, maxH);

    int nx = avail.left() + qMax(0, (avail.width() - w) / 2);
    int ny = avail.top() + qMax(0, (avail.height() - h) / 2);

    if (saved.hasRelPos) {
        nx = avail.left() + saved.relX;
        ny = avail.top() + saved.relY;
    } else if (saved.hasAbsPos) {
        const QRect candidate(saved.x, saved.y, w, h);
        if (candidate.intersects(avail)) {
            nx = saved.x;
            ny = saved.y;
        }
    }

    const int maxLeft = qMax(avail.left(), avail.right() - w + 1);
    const int maxTop = qMax(avail.top(), avail.bottom() - h + 1);
    nx = qBound(avail.left(), nx, maxLeft);
    ny = qBound(avail.top(), ny, maxTop);
    return QRect(nx, ny, w, h);
}

WindowPlacement::SavedWindowPlacement WindowPlacement::readPlacementFromConfig(const QString &configPath,
                                                                               const QString &category)
{
    SavedWindowPlacement out;
    if (configPath.isEmpty() || category.isEmpty()) {
        return out;
    }

    QSettings settings(configPath, QSettings::IniFormat);
    settings.sync();
    settings.beginGroup(category);
    out.hasSavedPlacement = settings.value(QStringLiteral("hasSavedPlacement"), false).toBool();
    out.screenName = settings.value(QStringLiteral("screenName"), QString()).toString().trimmed();
    out.screenManufacturer = settings.value(QStringLiteral("screenManufacturer"), QString()).toString().trimmed();
    out.screenModel = settings.value(QStringLiteral("screenModel"), QString()).toString().trimmed();
    out.screenSerial = settings.value(QStringLiteral("screenSerial"), QString()).toString().trimmed();
    bool okIdx = false;
    const int idx = settings.value(QStringLiteral("screenIndex"), -1).toInt(&okIdx);
    out.screenIndex = okIdx ? idx : -1;

    if (settings.contains(QStringLiteral("relX")) && settings.contains(QStringLiteral("relY"))) {
        bool okX = false;
        bool okY = false;
        const int rx = settings.value(QStringLiteral("relX")).toInt(&okX);
        const int ry = settings.value(QStringLiteral("relY")).toInt(&okY);
        if (okX && okY) {
            out.hasRelPos = true;
            out.relX = rx;
            out.relY = ry;
        }
    }
    if (settings.contains(QStringLiteral("x")) && settings.contains(QStringLiteral("y"))) {
        bool okX = false;
        bool okY = false;
        const int ax = settings.value(QStringLiteral("x")).toInt(&okX);
        const int ay = settings.value(QStringLiteral("y")).toInt(&okY);
        if (okX && okY) {
            out.hasAbsPos = true;
            out.x = ax;
            out.y = ay;
        }
    }

    bool okW = false;
    bool okH = false;
    const int w = settings.value(QStringLiteral("width"), kDefaultWindowWidth).toInt(&okW);
    const int h = settings.value(QStringLiteral("height"), kDefaultWindowHeight).toInt(&okH);
    out.width = (okW && w >= kMinWindowWidth) ? w : kDefaultWindowWidth;
    out.height = (okH && h >= kMinWindowHeight) ? h : kDefaultWindowHeight;

    out.legacyFullScreen = settings.value(QStringLiteral("fullScreen"), false).toBool();
    if (settings.contains(QStringLiteral("windowState"))) {
        out.windowState = normalizeWindowState(settings.value(QStringLiteral("windowState")).toString());
    } else {
        out.windowState = out.legacyFullScreen ? QStringLiteral("fullscreen") : QStringLiteral("windowed");
    }
    settings.endGroup();
    return out;
}

void WindowPlacement::clearAllPlacementsInConfig(const QString &configPath)
{
    if (configPath.isEmpty()) {
        return;
    }
    QSettings settings(configPath, QSettings::IniFormat);
    settings.sync();
    removeCategoryPlacementKeys(settings, QStringLiteral("RootWindow"));
    for (int id = 1; id <= 3; ++id) {
        removeCategoryPlacementKeys(settings, QStringLiteral("AuxiliaryWindow_%1").arg(id));
    }
    settings.remove(QStringLiteral("openAuxiliaryIds"));
    settings.sync();
}

QString WindowPlacement::restoreAndShow(QWindow *window,
                                        const QString &category,
                                        bool rememberEnabled,
                                        bool forceFullScreenFlag)
{
    if (!window) {
        return forceFullScreenFlag ? QStringLiteral("fullscreen") : QStringLiteral("windowed");
    }

    const SavedWindowPlacement saved = readPlacementFromConfig(effectiveConfigPath(), category);
    const bool useSaved = rememberEnabled && saved.hasSavedPlacement;

    QString targetState = QStringLiteral("windowed");
    if (forceFullScreenFlag) {
        targetState = QStringLiteral("fullscreen");
    } else if (useSaved) {
        targetState = normalizeWindowState(saved.windowState);
    } else if (rememberEnabled && saved.legacyFullScreen) {
        targetState = QStringLiteral("fullscreen");
    }

    int qtPrimaryIdx = 0;
    const QList<ScreenDescriptor> descriptors = collectScreens(qtPrimaryIdx);
    const int primaryIdx = resolvePrimaryScreenIndex(descriptors, qtPrimaryIdx, isWayland());
    const QList<QScreen *> screens = QGuiApplication::screens();
    QScreen *target = (primaryIdx >= 0 && primaryIdx < screens.size() && screens.at(primaryIdx))
        ? screens.at(primaryIdx)
        : QGuiApplication::primaryScreen();

    if (useSaved && !descriptors.isEmpty()) {
        const int matched = matchScreenIndex(descriptors, saved, primaryIdx);
        if (matched >= 0 && matched < screens.size() && screens.at(matched)) {
            target = screens.at(matched);
        }
    }

    const QRect avail = target ? target->availableGeometry() : QRect(0, 0, 1920, 1080);
    const QRect normalRect = computeClampedRect(avail, saved, !useSaved);

    if (target) {
        window->setScreen(target);
    }

    QPointer<QWindow> winPtr(window);
    QPointer<QScreen> scrPtr(target);

    if (isWayland()) {
        window->resize(normalRect.size());
        if (targetState == QLatin1String("fullscreen")) {
            window->create();
            if (target) {
                window->setScreen(target);
            }
            window->showFullScreen();
            QTimer::singleShot(200, this, [this, winPtr, scrPtr]() {
                if (!winPtr) {
                    return;
                }
                if (scrPtr && winPtr->isVisible()
                    && winPtr->visibility() == QWindow::FullScreen
                    && winPtr->screen() != scrPtr.data()) {
                    winPtr->setScreen(scrPtr.data());
                    winPtr->showFullScreen();
                }
                emit placementSettled(winPtr.data(), QStringLiteral("fullscreen"));
            });
        } else if (useSaved && target && screens.size() > 1) {
            // Wayland multi-monitor anchor transition: xdg_toplevel::set_fullscreen(wl_output)
            // is the only standard xdg-shell request that reliably binds a window to a specific
            // monitor regardless of pointer position (e.g. KWin "Active Screen Follows Mouse").
            window->create();
            window->setScreen(target);
            window->showFullScreen();
            QTimer::singleShot(180, this, [this, winPtr, targetState, normalRect]() {
                if (!winPtr || !winPtr->isVisible()) {
                    return;
                }
                if (targetState == QLatin1String("maximized")) {
                    winPtr->showMaximized();
                } else {
                    winPtr->showNormal();
                    winPtr->resize(normalRect.size());
                }
                QTimer::singleShot(150, this, [this, winPtr, targetState]() {
                    if (winPtr) {
                        emit placementSettled(winPtr.data(), targetState);
                    }
                });
            });
        } else {
            if (targetState == QLatin1String("maximized")) {
                window->showMaximized();
            } else {
                window->showNormal();
            }
            QTimer::singleShot(150, this, [this, winPtr, targetState]() {
                if (winPtr) {
                    emit placementSettled(winPtr.data(), targetState);
                }
            });
        }
    } else {
        window->setGeometry(normalRect);
        if (targetState == QLatin1String("fullscreen")) {
            window->showFullScreen();
            QTimer::singleShot(150, this, [this, winPtr, scrPtr, normalRect]() {
                if (!winPtr) {
                    return;
                }
                if (scrPtr && winPtr->isVisible()
                    && (winPtr->screen() != scrPtr.data() || winPtr->visibility() != QWindow::FullScreen)) {
                    winPtr->setScreen(scrPtr.data());
                    winPtr->setGeometry(normalRect);
                    winPtr->showFullScreen();
                }
                emit placementSettled(winPtr.data(), QStringLiteral("fullscreen"));
            });
        } else {
            if (targetState == QLatin1String("maximized")) {
                window->showMaximized();
            } else {
                window->showNormal();
            }
            QTimer::singleShot(150, this, [this, winPtr, targetState]() {
                if (winPtr) {
                    emit placementSettled(winPtr.data(), targetState);
                }
            });
        }
    }

    return targetState;
}

void WindowPlacement::savePlacement(QWindow *window,
                                    const QString &category,
                                    bool isFullScreenFlag)
{
    if (!window || category.isEmpty() || !window->isVisible() || window->visibility() == QWindow::Minimized) {
        return;
    }

    QScreen *scr = window->screen();
    if (!scr) {
        scr = QGuiApplication::screenAt(window->geometry().center());
    }
    if (!scr) {
        scr = resolvePrimaryScreen();
    }

    const QList<QScreen *> screens = QGuiApplication::screens();
    const int scrIdx = scr ? screens.indexOf(scr) : -1;

    QString state = QStringLiteral("windowed");
    if (isFullScreenFlag || window->visibility() == QWindow::FullScreen) {
        state = QStringLiteral("fullscreen");
    } else if (window->visibility() == QWindow::Maximized) {
        state = QStringLiteral("maximized");
    }

    QSettings settings(effectiveConfigPath(), QSettings::IniFormat);
    settings.sync();
    settings.beginGroup(category);
    settings.setValue(QStringLiteral("hasSavedPlacement"), true);
    if (scr) {
        settings.setValue(QStringLiteral("screenName"), scr->name().trimmed());
        settings.setValue(QStringLiteral("screenManufacturer"), scr->manufacturer().trimmed());
        settings.setValue(QStringLiteral("screenModel"), scr->model().trimmed());
        settings.setValue(QStringLiteral("screenSerial"), scr->serialNumber().trimmed());
    }
    settings.setValue(QStringLiteral("screenIndex"), scrIdx);
    settings.setValue(QStringLiteral("windowState"), state);
    settings.setValue(QStringLiteral("fullScreen"), state == QLatin1String("fullscreen"));

    if (window->visibility() == QWindow::Windowed
        && !isFullScreenFlag
        && window->width() >= kMinWindowWidth
        && window->height() >= kMinWindowHeight) {
        const QRect avail = scr ? scr->availableGeometry() : QRect(0, 0, 1920, 1080);
        settings.setValue(QStringLiteral("width"), window->width());
        settings.setValue(QStringLiteral("height"), window->height());
        if (!isWayland() || !window->position().isNull()) {
            settings.setValue(QStringLiteral("x"), window->x());
            settings.setValue(QStringLiteral("y"), window->y());
            settings.setValue(QStringLiteral("relX"), window->x() - avail.left());
            settings.setValue(QStringLiteral("relY"), window->y() - avail.top());
        }
    }
    settings.endGroup();
    settings.sync();
}

void WindowPlacement::resetWindowToDefault(QWindow *window)
{
    if (!window) {
        return;
    }
    const quint64 seq = ++m_resetSeq;
    QScreen *primary = resolvePrimaryScreen();
    const QRect avail = primary ? primary->availableGeometry() : QRect(0, 0, 1920, 1080);
    const QRect rect = computeClampedRect(avail, SavedWindowPlacement(), true);
    QPointer<QWindow> winPtr(window);
    QPointer<QScreen> primaryPtr(primary);

    if (isWayland()) {
        if (primary && QGuiApplication::screens().size() > 1) {
            if (m_hideGuardDepth == 0) {
                m_savedQuitOnLast = QGuiApplication::quitOnLastWindowClosed();
                QGuiApplication::setQuitOnLastWindowClosed(false);
            }
            ++m_hideGuardDepth;
            window->hide();
            QTimer::singleShot(60, this, [this, seq, winPtr, primaryPtr, rect]() {
                const bool execute = (seq == m_resetSeq && winPtr);
                QRect targetRect = rect;
                if (execute) {
                    QScreen *scr = primaryPtr ? primaryPtr.data() : resolvePrimaryScreen();
                    if (scr) {
                        targetRect = computeClampedRect(scr->availableGeometry(), SavedWindowPlacement(), true);
                        winPtr->setScreen(scr);
                    }
                    winPtr->resize(targetRect.size());
                    winPtr->create();
                    if (scr) {
                        winPtr->setScreen(scr);
                    }
                    winPtr->showFullScreen();
                }

                if (m_hideGuardDepth > 0) {
                    --m_hideGuardDepth;
                    if (m_hideGuardDepth == 0) {
                        QGuiApplication::setQuitOnLastWindowClosed(m_savedQuitOnLast);
                    }
                }

                if (!execute) {
                    return;
                }

                QTimer::singleShot(180, this, [this, seq, winPtr, targetRect]() {
                    if (seq != m_resetSeq || !winPtr || !winPtr->isVisible()) {
                        return;
                    }
                    winPtr->showNormal();
                    winPtr->resize(targetRect.size());
                    QTimer::singleShot(150, this, [this, seq, winPtr]() {
                        if (seq == m_resetSeq && winPtr) {
                            emit placementSettled(winPtr.data(), QStringLiteral("windowed"));
                        }
                    });
                });
            });
        } else {
            if (primary) {
                window->setScreen(primary);
            }
            window->showNormal();
            window->resize(rect.size());
            QTimer::singleShot(150, this, [this, seq, winPtr]() {
                if (seq == m_resetSeq && winPtr) {
                    emit placementSettled(winPtr.data(), QStringLiteral("windowed"));
                }
            });
        }
    } else {
        if (primary) {
            window->setScreen(primary);
        }
        window->showNormal();
        window->setGeometry(rect);
        QTimer::singleShot(60, this, [this, seq, winPtr, primaryPtr, avail]() {
            if (seq != m_resetSeq || !winPtr || !winPtr->isVisible()) {
                return;
            }
            QScreen *scr = primaryPtr ? primaryPtr.data() : resolvePrimaryScreen();
            const QRect targetAvail = scr ? scr->availableGeometry() : avail;
            const QRect targetRect = computeClampedRect(targetAvail, SavedWindowPlacement(), true);
            if ((scr && winPtr->screen() != scr)
                || winPtr->geometry() != targetRect
                || winPtr->visibility() != QWindow::Windowed) {
                if (scr) {
                    winPtr->setScreen(scr);
                }
                winPtr->showNormal();
                winPtr->setGeometry(targetRect);
            }
        });
        QTimer::singleShot(150, this, [this, seq, winPtr]() {
            if (seq == m_resetSeq && winPtr) {
                emit placementSettled(winPtr.data(), QStringLiteral("windowed"));
            }
        });
    }
}

void WindowPlacement::clearAllSavedPlacements()
{
    clearAllPlacementsInConfig(effectiveConfigPath());
}
