#include "windowplacement.h"

#include <QDir>
#include <QFileInfo>
#include <QGuiApplication>
#include <QPointer>
#include <QScreen>
#include <QSettings>
#include <QTimer>
#include <QWindow>
#include <QtGlobal>

namespace {

const int kMinWindowWidth = 320;
const int kMinWindowHeight = 200;
const int kDefaultWindowWidth = 1280 + 48;
const int kDefaultWindowHeight = 720;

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

    int primaryIdx = 0;
    const QList<ScreenDescriptor> descriptors = collectScreens(primaryIdx);
    const QList<QScreen *> screens = QGuiApplication::screens();
    QScreen *target = QGuiApplication::primaryScreen();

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
        scr = QGuiApplication::primaryScreen();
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
    QScreen *primary = QGuiApplication::primaryScreen();
    const QRect avail = primary ? primary->availableGeometry() : QRect(0, 0, 1920, 1080);
    const QRect rect = computeClampedRect(avail, SavedWindowPlacement(), true);
    QPointer<QWindow> winPtr(window);
    if (isWayland()) {
        if (primary && QGuiApplication::screens().size() > 1) {
            window->setScreen(primary);
            window->showFullScreen();
            QTimer::singleShot(180, this, [this, winPtr, rect]() {
                if (!winPtr || !winPtr->isVisible()) {
                    return;
                }
                winPtr->showNormal();
                winPtr->resize(rect.size());
                QTimer::singleShot(150, this, [this, winPtr]() {
                    if (winPtr) {
                        emit placementSettled(winPtr.data(), QStringLiteral("windowed"));
                    }
                });
            });
        } else {
            if (primary) {
                window->setScreen(primary);
            }
            window->showNormal();
            window->resize(rect.size());
            QTimer::singleShot(150, this, [this, winPtr]() {
                if (winPtr) {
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
        QTimer::singleShot(150, this, [this, winPtr]() {
            if (winPtr) {
                emit placementSettled(winPtr.data(), QStringLiteral("windowed"));
            }
        });
    }
}

void WindowPlacement::clearAllSavedPlacements()
{
    clearAllPlacementsInConfig(effectiveConfigPath());
}
