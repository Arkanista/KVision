#include <algorithm>
#include <memory>
#include <QDateTime>
#include <QSet>
#include <QRandomGenerator>
#include <QFile>
#include <QDir>
#include <QSettings>
#include <QFileInfo>
#include <QCoreApplication>
#include <QLocale>
#include <QFileDialog>
#include <QStandardPaths>
#include <QTemporaryDir>
#include <QThread>
#include <QDesktopServices>
#include <QApplication>
#include <QGuiApplication>
#include <QWidget>
#include <QTimer>
#include <QCursor>
#include <QDrag>
#include <QMimeData>
#include <QPixmap>
#include <QPainter>
#include "quickplaybacktime.h"
#include <QColor>
#include <QPen>
#include <QFontMetrics>
#include <QPolygonF>
#include <QPointer>
#include <QQuickItem>
#include <QQuickWindow>
#include "context.h"
#include "demomode.h"
// After Qt headers: qmlavhwoutput.h pulls in X11 headers on Linux.
#include "qmlavhwoutput.h"
#ifdef Bool
#undef Bool
#endif

Context::Context(QObject *parent) : QObject(parent)
{
    m_instances.append(this);
}

Context::~Context()
{
    m_instances.removeOne(this);
    if (m_instances.isEmpty()) {
        m_isShuttingDown = true;
        const QList<QProcess *> children = m_childProcesses;
        m_childProcesses.clear();
        m_childIds.clear();
        for (QProcess *process : children) {
            if (!process) {
                continue;
            }
            process->disconnect();
            if (process->state() != QProcess::NotRunning) {
                if (!process->waitForFinished(400)) {
#ifndef _WIN32
                    process->terminate();
                    process->waitForFinished(800);
#endif
                    if (process->state() != QProcess::NotRunning) {
                        process->kill();
                        process->waitForFinished(1000);
                    }
                }
            }
            delete process;
        }
        delete m_config;
        m_config = nullptr;

        if (m_watcher) {
            delete m_watcher;
            m_watcher = nullptr;
        }
    }
}

void Context::init()
{
    QCommandLineOption configOption({{"c", "config"}, "Path to the configuration file.", "config"});
    QCommandLineOption presetOption({{"p", "preset"}, "Index of the current layout.", "preset"});
    QCommandLineOption fullScreenOption({{"f", "full-screen"}, "Force full-screen mode."});
    QCommandLineOption kioskModeOption({{"k", "kiosk"}, "Enable kiosk mode functionality."});
    QCommandLineOption logOption({{"l", "log"}, QString("Logging level [%1...%2].").arg(Config::LogBeginRange).arg(Config::LogEndRange), "level"});
    QCommandLineOption auxiliaryOption(QStringList("auxiliary"), "Run as an auxiliary window.");
    QCommandLineOption auxiliaryIdOption("auxiliary-id", "Auxiliary window ID.", "id");
    QCommandLineOption verboseOption("verbose", "Show detailed logs in the console (verbose logging).");
    QCommandLineOption debugMemoryOption("debug-memory", "Enable object tracking in logs for memory leak debugging.");
    QCommandLineOption firstRunOption("first-run", "Force first-run assistant to launch.");
    QCommandLineOption simulateErrorOption("simulate-error", "Simulate an error for testing purposes.");
    QCommandLineOption mockNewVersionOption(QStringList{"mock-new-version", "test-update"}, "Simulate an available new version notification (offline UI test).");
    QCommandLineOption mockCurrentVersionOption("mock-current-version", "Override current app version to test real online update checking (e.g. 2.8.0).", "version");
    QCommandLineOption demoOption("demo", "Launch in isolated demo mode with sample internet camera feeds (never touches local config).");

    parseCommandLineOptions({configOption,
                             presetOption,
                             fullScreenOption,
                             kioskModeOption,
                             logOption,
                             auxiliaryOption,
                             auxiliaryIdOption,
                             verboseOption,
                             debugMemoryOption,
                             firstRunOption,
                             simulateErrorOption,
                             mockNewVersionOption,
                             mockCurrentVersionOption,
                             demoOption});

    m_isAuxiliary = m_commandLineParser.isSet(auxiliaryOption);
    m_isDemoMode = m_commandLineParser.isSet(demoOption);
    m_enableLogs = m_commandLineParser.isSet(verboseOption);
    m_mockNewVersion = m_commandLineParser.isSet(mockNewVersionOption);
    m_mockCurrentVersion = m_commandLineParser.isSet(mockCurrentVersionOption)
                               ? m_commandLineParser.value(mockCurrentVersionOption).trimmed()
                               : QString();

    if (m_isAuxiliary && m_commandLineParser.isSet(auxiliaryIdOption)) {
        m_auxiliaryId = m_commandLineParser.value(auxiliaryIdOption).toInt();
    } else {
        m_auxiliaryId = 0;
    }

    bool firstRunDetected = false;
    if (m_isDemoMode) {
        firstRunDetected = false;
    } else if (m_commandLineParser.isSet(firstRunOption)) {
        firstRunDetected = true;
    } else {
        QString configPathToCheck;
        if (m_commandLineParser.isSet(configOption)) {
            configPathToCheck = m_commandLineParser.value(configOption);
        } else {
            configPathToCheck = QSettings().fileName();
        }

        if (!QFile::exists(configPathToCheck)) {
            if (!m_commandLineParser.isSet(configOption)) {
                QSettings oldSettings(QStringLiteral("CCTV Viewer"), QStringLiteral("CCTV Viewer"));
                if (!QFile::exists(oldSettings.fileName())) {
                    firstRunDetected = true;
                }
            } else {
                firstRunDetected = true;
            }
        }
    }
    m_isFirstRun = firstRunDetected;

    if (m_isDemoMode) {
        DemoMode::prepareDemoConfig(!m_isAuxiliary);
        m_config = new Config(DemoMode::demoConfigPath());

        static bool s_demoConnected = false;
        if (!s_demoConnected) {
            s_demoConnected = true;
            QObject::connect(DemoMode::instance(), &DemoMode::mediaUpdated, qApp, [](const QString &) {
                ++m_demoMediaRevision;
                const QList<Context *> instances = m_instances;
                for (Context *instance : instances) {
                    if (m_instances.contains(instance)) {
                        emit instance->demoMediaRevisionChanged();
                    }
                }
            });
        }
        DemoMode::instance()->startMediaDownloads();
    } else if (m_commandLineParser.isSet(configOption)) {
        m_config = new Config(m_commandLineParser.value(configOption));
    } else {
        // Auto-migration logic from old "CCTV Viewer" settings to "KVision" settings
        QString newConfigPath = QSettings().fileName();
        QSettings oldSettings(QStringLiteral("CCTV Viewer"), QStringLiteral("CCTV Viewer"));
        QString oldConfigPath = oldSettings.fileName();

        if (!QFile::exists(newConfigPath) && QFile::exists(oldConfigPath)) {
            QFileInfo newFileInfo(newConfigPath);
            QDir().mkpath(newFileInfo.absolutePath());
            if (QFile::copy(oldConfigPath, newConfigPath)) {
                qInfo() << "Migrated configuration file from" << oldConfigPath << "to" << newConfigPath;
                // Copy thumbnails subdirectory if it exists
                QFileInfo oldFileInfo(oldConfigPath);
                QDir oldDir(oldFileInfo.absolutePath());
                if (oldDir.exists("thumbnails")) {
                    QDir oldThumbnailsDir(oldDir.filePath("thumbnails"));
                    QDir newDir(newFileInfo.absolutePath());
                    newDir.mkdir("thumbnails");
                    QDir newThumbnailsDir(newDir.filePath("thumbnails"));
                    QStringList thumbnails = oldThumbnailsDir.entryList(QDir::Files);
                    for (const QString &thumb : thumbnails) {
                        QFile::copy(oldThumbnailsDir.filePath(thumb), newThumbnailsDir.filePath(thumb));
                    }
                    qInfo() << "Migrated" << thumbnails.size() << "camera thumbnails to new location.";
                }
            } else {
                qWarning() << "Failed to migrate configuration file from" << oldConfigPath << "to" << newConfigPath;
            }
        }
#ifdef _WIN32
        if (!QFile::exists(newConfigPath)) {
            QFileInfo newFileInfo(newConfigPath);
            QString siblingConf = newFileInfo.absolutePath() + QStringLiteral("/KVision.conf");
            QString legacyWinFile = QStringLiteral("\\HKEY_CURRENT_USER\\Software\\KVision\\KVision");
            if (QFile::exists(siblingConf)) {
                QDir().mkpath(newFileInfo.absolutePath());
                if (QFile::copy(siblingConf, newConfigPath)) {
                    qInfo() << "Migrated sibling KVision.conf to" << newConfigPath;
                    m_isFirstRun = false;
                }
            } else if (QFile::exists(legacyWinFile)) {
                QDir().mkpath(newFileInfo.absolutePath());
                if (QFile::copy(legacyWinFile, newConfigPath)) {
                    qInfo() << "Migrated legacy Windows configuration file to" << newConfigPath;
                    m_isFirstRun = false;
                }
            }
        }
#endif
        m_config = new Config();
    }

    // Ensure the config file exists so we can watch it
    QString configPath = m_config->fileName();
    QmlAVHWDevice::setSharedScope(configPath, m_isAuxiliary ? m_auxiliaryId : 0);
    QFile file(configPath);
    if (!file.exists()) {
        QFileInfo fileInfo(configPath);
        QDir().mkpath(fileInfo.absolutePath());
        if (file.open(QIODevice::WriteOnly)) {
            file.close();
        }
    }

    // Configure the File Watcher
    if (!m_watcher) {
        m_watcher = new QFileSystemWatcher();
        m_watcher->addPath(configPath);
        QString configDir = QFileInfo(configPath).absolutePath();
        if (QDir(configDir).exists()) {
            m_watcher->addPath(configDir);
        }

        struct WatchedConfigState {
            qint64 mtimeMs = -1;
            qint64 size = -1;
        };
        const QFileInfo initialFi(configPath);
        auto state = std::make_shared<WatchedConfigState>();
        if (initialFi.exists()) {
            state->mtimeMs = initialFi.lastModified().toMSecsSinceEpoch();
            state->size = initialFi.size();
        }

        auto notifyConfigChanged = [configPath, state](const QFileInfo &fi) {
            if (fi.exists()) {
                state->mtimeMs = fi.lastModified().toMSecsSinceEpoch();
                state->size = fi.size();
            } else {
                state->mtimeMs = -1;
                state->size = -1;
            }
            // Force reload settings file cache
            QSettings settings(configPath, QSettings::IniFormat);
            settings.sync();

            scheduleConfigFileChanged(configPath);
        };

        QObject::connect(m_watcher, &QFileSystemWatcher::fileChanged, [configPath, notifyConfigChanged](const QString &path) {
            Q_UNUSED(path);
            notifyConfigChanged(QFileInfo(configPath));
        });
        QObject::connect(m_watcher, &QFileSystemWatcher::directoryChanged, [configPath, state, notifyConfigChanged](const QString &path) {
            Q_UNUSED(path);
            const bool watchDropped = !m_watcher || !m_watcher->files().contains(configPath);
            const QFileInfo fi(configPath);
            const bool exists = fi.exists();
            const qint64 mtimeMs = exists ? fi.lastModified().toMSecsSinceEpoch() : -1;
            const qint64 sz = exists ? fi.size() : -1;
            if (!watchDropped && mtimeMs == state->mtimeMs && sz == state->size) {
                return;
            }
            notifyConfigChanged(fi);
        });
    }

    if (m_commandLineParser.isSet(presetOption)) {
        m_config->setCurrentIndex(m_commandLineParser.value(presetOption).toInt());
    }
    m_config->setFullScreen(m_commandLineParser.isSet(fullScreenOption));
    m_config->setKioskMode(m_commandLineParser.isSet(kioskModeOption));
    if (m_commandLineParser.isSet(logOption)) {
        auto level = std::clamp(m_commandLineParser.value(logOption).toInt(),
                                static_cast<int>(Config::LogBeginRange),
                                static_cast<int>(Config::LogEndRange));
        m_config->setLogLevel(static_cast<Config::LogLevel>(level));
    }
}

void Context::parseCommandLineOptions(const QList<QCommandLineOption> &options)
{
    m_commandLineParser.setApplicationDescription(tr("LNG_00476"));
    m_commandLineParser.addHelpOption();
    m_commandLineParser.addVersionOption();

    m_commandLineParser.addOptions(options);

    QCoreApplication *app = QCoreApplication::instance();
    if (app) {
        m_commandLineParser.process(*app);
    }
}

void Context::persistOpenAuxiliaryIds()
{
    if (m_isAuxiliary) {
        return;
    }
    const QString cfgPath = m_config ? m_config->fileName() : QSettings().fileName();
    QList<int> ids = m_childIds.values();
    std::sort(ids.begin(), ids.end());
    ids.erase(std::unique(ids.begin(), ids.end()), ids.end());
    QStringList parts;
    for (int id : ids) {
        if (id >= 1 && id <= 3) {
            parts.append(QString::number(id));
        }
    }
    QSettings settings(cfgPath, QSettings::IniFormat);
    settings.setValue(QStringLiteral("openAuxiliaryIds"), parts.join(QLatin1Char(',')));
    settings.sync();
}

QVariantList Context::savedOpenAuxiliaryIds() const
{
    QVariantList result;
    const QString cfgPath = m_config ? m_config->fileName() : QSettings().fileName();
    QSettings settings(cfgPath, QSettings::IniFormat);
    settings.sync();
    const QString raw = settings.value(QStringLiteral("openAuxiliaryIds"), QString()).toString();
    QList<int> ids;
    const QStringList parts = raw.split(QLatin1Char(','), Qt::SkipEmptyParts);
    for (const QString &p : parts) {
        bool ok = false;
        const int id = p.trimmed().toInt(&ok);
        if (ok && id >= 1 && id <= 3 && !ids.contains(id)) {
            ids.append(id);
        }
    }
    std::sort(ids.begin(), ids.end());
    for (int id : ids) {
        result.append(id);
    }
    return result;
}

void Context::clearSavedOpenAuxiliaryIds()
{
    const QString cfgPath = m_config ? m_config->fileName() : QSettings().fileName();
    QSettings settings(cfgPath, QSettings::IniFormat);
    settings.remove(QStringLiteral("openAuxiliaryIds"));
    settings.sync();
}

void Context::prepareForExitOrRestart()
{
    m_isShuttingDown = true;
    persistOpenAuxiliaryIds();
}

void Context::startAuxiliaryProcess(int requestedId)
{
    QString exePath = QCoreApplication::applicationFilePath();
#ifndef _WIN32
    const QString appImagePath = qEnvironmentVariable("APPIMAGE");
    if (!appImagePath.isEmpty() && QFileInfo::exists(appImagePath)) {
        exePath = appImagePath;
    }
#endif
    QString mainConfigPath = m_config ? m_config->fileName() : QSettings().fileName();

    QSet<int> usedIds;
    for (int id : m_childIds.values()) {
        if (id > 0) {
            usedIds.insert(id);
        }
    }
    const QVariantList runningWins = QmlAVHWDevice::activeWindows();
    for (const QVariant &v : runningWins) {
        const QVariantMap entry = v.toMap();
        if (entry.value(QStringLiteral("isAuxiliary")).toBool()) {
            const int id = entry.value(QStringLiteral("auxId")).toInt();
            if (id > 0) {
                usedIds.insert(id);
            }
        }
    }

    int nextId = 1;
    if (requestedId >= 1 && requestedId <= 3) {
        if (usedIds.contains(requestedId)) {
            return;
        }
        nextId = requestedId;
    } else {
        while (usedIds.contains(nextId)) {
            nextId++;
        }
    }

    QProcess *process = new QProcess();
    QStringList arguments;
    if (m_isDemoMode) {
        arguments << "--demo";
    }
    arguments << "-c" << mainConfigPath << "--auxiliary" << "--auxiliary-id" << QString::number(nextId);

    auto cleaned = std::make_shared<bool>(false);
    auto cleanupProcess = [process, cleaned]() {
        if (*cleaned) {
            return;
        }
        *cleaned = true;
        m_childIds.remove(process);
        m_childProcesses.removeOne(process);
        if (!m_isShuttingDown) {
            persistOpenAuxiliaryIds();
        }
        process->deleteLater();
    };

    connect(process, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished),
            [cleanupProcess](int exitCode, QProcess::ExitStatus exitStatus) {
        Q_UNUSED(exitCode);
        Q_UNUSED(exitStatus);
        cleanupProcess();
    });
    connect(process, &QProcess::errorOccurred,
            [cleanupProcess](QProcess::ProcessError err) {
        if (err == QProcess::FailedToStart) {
            cleanupProcess();
        }
    });

    m_childIds[process] = nextId;
    m_childProcesses.append(process);
    if (!m_isShuttingDown) {
        persistOpenAuxiliaryIds();
    }
    process->setProcessChannelMode(QProcess::ForwardedChannels);
    process->start(exePath, arguments);
}

void Context::reportActiveLayout(int layoutIndex, const QString &layoutName, bool fullScreen) const
{
    QmlAVHWDevice::updateWindowLayout(layoutIndex, layoutName, fullScreen);
}

QVariantList Context::activeWindows() const
{
    return QmlAVHWDevice::activeWindows();
}

static bool s_restartRequested = false;

void Context::restartApplication() const
{
    s_restartRequested = true;
    QCoreApplication::quit();
}

bool Context::restartRequested()
{
    return s_restartRequested;
}

void Context::scheduleConfigFileChanged(const QString &configPath)
{
    if (m_watcher && !configPath.isEmpty()) {
        if (!m_watcher->files().contains(configPath) && QFile::exists(configPath)) {
            m_watcher->addPath(configPath);
        }
        const QString configDir = QFileInfo(configPath).absolutePath();
        if (!m_watcher->directories().contains(configDir) && QDir(configDir).exists()) {
            m_watcher->addPath(configDir);
        }
    }

    if (m_configNotifyPending) {
        return;
    }

    QCoreApplication *app = QCoreApplication::instance();
    if (!app) {
        return;
    }

    // Defer and coalesce config change notifications onto the event loop so
    // callers and QML handlers cannot trigger synchronous recursion.
    m_configNotifyPending = true;
    QTimer::singleShot(0, app, []() {
        m_configNotifyPending = false;
        const QList<Context *> instances = m_instances;
        for (Context *instance : instances) {
            if (m_instances.contains(instance)) {
                emit instance->configFileChanged();
            }
        }
    });
}

void Context::writeSetting(const QString &category, const QString &key, const QVariant &value)
{
    QString path = m_config ? m_config->fileName() : QSettings().fileName();
    QSettings settings(path, QSettings::IniFormat);
    if (!category.isEmpty()) {
        settings.beginGroup(category);
    }
    settings.setValue(key, value);
    if (!category.isEmpty()) {
        settings.endGroup();
    }
    settings.sync();

    scheduleConfigFileChanged(path);
}

QVariantMap Context::parseQuickPlaybackTime(const QString &rawText, qint64 windowEndMs) const
{
    const QuickPlaybackTimeParseResult parsed = parseAndValidateQuickPlaybackTime(rawText, windowEndMs);
    QVariantMap out;
    out.insert(QStringLiteral("valid"), parsed.valid);
    out.insert(QStringLiteral("uiTimeMs"), static_cast<double>(parsed.uiTimeMs));
    out.insert(QStringLiteral("offsetSec"), parsed.offsetSec);
    out.insert(QStringLiteral("errorCode"), parsed.errorCode);
    out.insert(QStringLiteral("windowStartText"), parsed.windowStartText);
    out.insert(QStringLiteral("windowEndText"), parsed.windowEndText);
    return out;
}

QVariant Context::readSetting(const QString &category, const QString &key, const QVariant &defaultValue) const
{
    QString path = m_config ? m_config->fileName() : QSettings().fileName();
    QSettings settings(path, QSettings::IniFormat);
    settings.sync();
    if (!category.isEmpty()) {
        settings.beginGroup(category);
    }
    QVariant val = settings.value(key, defaultValue);
    if (!category.isEmpty()) {
        settings.endGroup();
    }
    
    // Coerce the returned QVariant to the same type as defaultValue
    // to prevent QML from receiving strings (e.g. "false") which are truthy in JavaScript.
    if (defaultValue.type() == QVariant::Bool) {
        return val.toBool();
    } else if (defaultValue.type() == QVariant::Int) {
        return val.toInt();
    } else if (defaultValue.type() == QVariant::Double) {
        return val.toDouble();
    } else if (defaultValue.type() == QVariant::String) {
        if (val.type() == QVariant::StringList) {
            return val.toStringList().join(QStringLiteral(", "));
        }
        return val.toString();
    }
    return val;
}

static QString normalizeLangSubtag(const QString &tag)
{
    QString normalized = tag.trimmed().toLower();
    normalized.replace('-', '_');
    const int sepIdx = normalized.indexOf('_');
    if (sepIdx >= 0) {
        normalized = normalized.left(sepIdx);
    }
    if (normalized == QLatin1String("nb") || normalized == QLatin1String("nn")) {
        return QStringLiteral("no");
    }
    return normalized;
}

static QString getTransFileForLang(const QString &lang)
{
    static const QHash<QString, QString> langMap = {
        {"pl", "kvision_pl_PL"},
        {"en", "kvision_en_US"},
        {"es", "kvision_es_ES"},
        {"ar", "kvision_ar_AR"},
        {"ru", "kvision_ru_RU"},
        {"bg", "kvision_bg_BG"},
        {"cs", "kvision_cs_CZ"},
        {"da", "kvision_da_DK"},
        {"de", "kvision_de_DE"},
        {"el", "kvision_el_GR"},
        {"fi", "kvision_fi_FI"},
        {"fr", "kvision_fr_FR"},
        {"hu", "kvision_hu_HU"},
        {"it", "kvision_it_IT"},
        {"nl", "kvision_nl_NL"},
        {"no", "kvision_nb_NO"},
        {"pt", "kvision_pt_PT"},
        {"ro", "kvision_ro_RO"},
        {"sk", "kvision_sk_SK"},
        {"sv", "kvision_sv_SE"},
        {"tr", "kvision_tr_TR"},
        {"uk", "kvision_uk_UA"},
        {"zh", "kvision_zh_CN"}
    };

    if (lang.isEmpty() || lang == QLatin1String("system")) {
        QStringList candidates = QLocale::system().uiLanguages();
        const QString sysName = QLocale::system().name();
        if (!sysName.isEmpty() && !candidates.contains(sysName)) {
            candidates.append(sysName);
        }
        for (const QString &candidate : candidates) {
            const QString subtag = normalizeLangSubtag(candidate);
            if (!subtag.isEmpty() && langMap.contains(subtag)) {
                return langMap.value(subtag);
            }
        }
        return QStringLiteral("kvision_en_US");
    }

    return langMap.value(normalizeLangSubtag(lang), QStringLiteral("kvision_en_US"));
}

void Context::installLanguageTranslators(const QString &transFile)
{
    if (!m_fallbackTranslator) {
        m_fallbackTranslator = new QTranslator(QCoreApplication::instance());
        if (m_fallbackTranslator->load(QStringLiteral("kvision_en_US"), QStringLiteral(":/translations/"))) {
            QCoreApplication::installTranslator(m_fallbackTranslator);
        }
    }

    if (m_translator) {
        QCoreApplication::removeTranslator(m_translator);
    }

    if (!transFile.isEmpty() && transFile != QLatin1String("kvision_en_US")) {
        if (!m_translator) {
            m_translator = new QTranslator(QCoreApplication::instance());
        }
        if (m_translator->load(transFile, QStringLiteral(":/translations/"))) {
            QCoreApplication::installTranslator(m_translator);
        }
    }
}

void Context::initLanguage()
{
    QSettings settings(m_config ? m_config->fileName() : QSettings().fileName(), QSettings::IniFormat);
    QString lang = settings.value("language", "system").toString().trimmed();
    if (lang.isEmpty()) {
        lang = QStringLiteral("system");
    }
    m_language = lang;

    installLanguageTranslators(getTransFileForLang(lang));
}

void Context::setLanguage(const QString &lang)
{
    QString normalizedLang = lang.trimmed();
    if (normalizedLang.isEmpty()) {
        normalizedLang = QStringLiteral("system");
    }
    if (m_language == normalizedLang && (m_translator || m_fallbackTranslator)) {
        return;
    }
    m_language = normalizedLang;

    installLanguageTranslators(getTransFileForLang(normalizedLang));

    QSettings settings(m_config ? m_config->fileName() : QSettings().fileName(), QSettings::IniFormat);
    settings.setValue("language", normalizedLang);

    QPointer<QQmlEngine> enginePtr(m_engine);
    QPointer<Context> selfPtr(this);
    QTimer::singleShot(60, QCoreApplication::instance(), [enginePtr, selfPtr]() {
        if (enginePtr) {
            enginePtr->retranslate();
        }
        if (selfPtr) {
            emit selfPtr->languageChanged();
        }
    });
}

QString Context::getLanguage() const
{
    return m_language.isEmpty() ? "system" : m_language;
}

QUrl Context::demoMediaUrl(const QString &recorderIp, int channelId) const
{
    return DemoMode::demoMediaUrl(recorderIp, channelId);
}

QString Context::demoMediaPath(const QString &recorderIp, int channelId) const
{
    return DemoMode::demoMediaFilePath(recorderIp, channelId);
}

bool Context::mkpath(const QString &dirPath) const
{
    return QDir().mkpath(dirPath);
}

bool Context::dirExists(const QString &dirPath) const
{
    if (dirPath.isEmpty())
        return false;
    QFileInfo info(dirPath);
    return info.exists() && info.isDir() && info.isReadable();
}

QString Context::homePath() const
{
    return QDir::homePath();
}

QUrl Context::pathToUrl(const QString &path) const
{
    QFileInfo info(path);
    if (info.exists() && info.isDir()) {
        QString p = path;
        if (!p.endsWith('/') && !p.endsWith('\\')) {
            p += '/';
        }
        return QUrl::fromLocalFile(p);
    }
    return QUrl::fromLocalFile(path);
}

QString Context::urlToLocalFile(const QString &urlOrPath) const
{
    if (urlOrPath.isEmpty())
        return QString();

    QString p = urlOrPath.trimmed();
    if (p.startsWith(QStringLiteral("file://"), Qt::CaseInsensitive)) {
        QUrl url(p);
        if (url.isLocalFile()) {
            p = url.toLocalFile();
        } else {
            p = p.mid(7);
        }
    }
#ifdef _WIN32
    // Strip leading slash before Windows drive letter (e.g. "/C:/Users/..." -> "C:/Users/...")
    if (p.length() >= 3 && (p[0] == '/' || p[0] == '\\') && p[1].isLetter() && p[2] == ':') {
        p = p.mid(1);
    }
#endif
    return QDir::fromNativeSeparators(p);
}

bool Context::openLocalFolder(const QString &fileOrDirPath) const
{
    QString clean = urlToLocalFile(fileOrDirPath);
    if (clean.isEmpty())
        return false;

    QFileInfo info(clean);
    QString dirPath;
    if (info.exists() && info.isDir()) {
        dirPath = info.absoluteFilePath();
    } else if (info.exists() && info.isFile()) {
        dirPath = info.absolutePath();
    } else {
        if (!info.suffix().isEmpty()) {
            dirPath = info.absolutePath();
        } else {
            dirPath = info.absoluteFilePath();
        }
    }

    if (dirPath.isEmpty())
        return false;

    QDir dir(dirPath);
    if (!dir.exists()) {
        dir.mkpath(dirPath);
    }

    if (QDesktopServices::openUrl(QUrl::fromLocalFile(dirPath))) {
        return true;
    }
#ifdef _WIN32
    return QProcess::startDetached(QStringLiteral("explorer.exe"), { QDir::toNativeSeparators(dirPath) });
#else
    return false;
#endif
}

bool Context::isValidPlatformPath(const QString &path) const
{
    if (path.trimmed().isEmpty())
        return false;
#ifdef _WIN32
    // Reject Unix-style paths or broken "/C:/..." paths on Windows
    if (path.startsWith('/') || path.startsWith('\\'))
        return false;
    if (path.length() < 2 || !path[0].isLetter() || path[1] != ':')
        return false;
#else
    // Reject Windows drive-letter paths (e.g. "C:/Users/...") on Linux/Unix
    if (path.length() >= 2 && path[0].isLetter() && path[1] == ':')
        return false;
    if (!path.startsWith('/'))
        return false;
#endif
    return true;
}

bool Context::isUsableDirectoryPath(const QString &path) const
{
    QString cleaned = urlToLocalFile(path);
    if (!isValidPlatformPath(cleaned))
        return false;

    cleaned = QDir::cleanPath(cleaned);
    const QString currentHome = QDir::cleanPath(QDir::fromNativeSeparators(QDir::homePath()));

#ifdef _WIN32
    if (cleaned.length() < 3 || cleaned[1] != QLatin1Char(':'))
        return false;
    const QString driveRoot = cleaned.left(2) + QLatin1Char('/');
    if (!QFileInfo::exists(driveRoot))
        return false;
    if (cleaned.mid(2).startsWith(QStringLiteral("/Users/"), Qt::CaseInsensitive)) {
        if (cleaned.compare(currentHome, Qt::CaseInsensitive) != 0 &&
            !cleaned.startsWith(currentHome + QLatin1Char('/'), Qt::CaseInsensitive)) {
            return false;
        }
    }
#else
    if (cleaned == QStringLiteral("/home") ||
        cleaned.startsWith(QStringLiteral("/home/")) ||
        cleaned.startsWith(QStringLiteral("/Users/"))) {
        if (cleaned != currentHome && !cleaned.startsWith(currentHome + QLatin1Char('/'))) {
            return false;
        }
    }
#endif

    QString probe = cleaned;
    while (!probe.isEmpty()) {
        QFileInfo fi(probe);
        if (fi.exists()) {
            return fi.isDir() && fi.isWritable();
        }
        QDir parentDir(probe);
        if (!parentDir.cdUp()) {
            break;
        }
        QString nextProbe = QDir::cleanPath(parentDir.absolutePath());
        if (nextProbe == probe) {
            break;
        }
        probe = nextProbe;
    }
    return false;
}

QString Context::sanitizePlatformPath(const QString &path, const QString &fallbackPath) const
{
    QString cleaned = urlToLocalFile(path);
    if (isValidPlatformPath(cleaned)) {
        return cleaned;
    }
    return fallbackPath;
}

QString Context::defaultPicturesPath() const
{
    QString base = QStandardPaths::writableLocation(QStandardPaths::PicturesLocation);
    if (base.isEmpty()) {
        base = QDir::homePath() + QStringLiteral("/Pictures");
    }
    return QDir::fromNativeSeparators(base) + QStringLiteral("/CCTV");
}

QString Context::defaultMoviesPath() const
{
    QString base = QStandardPaths::writableLocation(QStandardPaths::MoviesLocation);
    if (base.isEmpty()) {
        base = QDir::homePath() + QStringLiteral("/Videos");
    }
    return QDir::fromNativeSeparators(base) + QStringLiteral("/CCTV");
}

QString Context::configDirPath() const
{
    QString path = m_config ? m_config->fileName() : QSettings().fileName();
    return QDir::fromNativeSeparators(QFileInfo(path).absolutePath());
}

QString Context::selectFolder(const QString &title, const QString &initialPath) const
{
    QWidget *parent = QApplication::activeWindow();
    QString dir = QFileDialog::getExistingDirectory(
        parent,
        title,
        initialPath,
        QFileDialog::ShowDirsOnly | QFileDialog::DontResolveSymlinks
    );
    return QDir::fromNativeSeparators(dir);
}

QString Context::selectExportConfigFile(const QString &title, const QString &initialDir) const
{
    QWidget *parent = QApplication::activeWindow();
    QString startDir = initialDir.isEmpty() ? QDir::homePath() : initialDir;
    QString defaultFile = QDir(startDir).filePath(QStringLiteral("KVision.conf"));
    QString selected = QFileDialog::getSaveFileName(
        parent,
        title,
        defaultFile,
        QStringLiteral("KVision Configuration (*.conf *.ini);;All Files (*)")
    );
    if (!selected.isEmpty()) {
        QFileInfo fi(selected);
        if (fi.suffix().isEmpty()) {
            selected += QStringLiteral(".conf");
        }
    }
    return QDir::fromNativeSeparators(selected);
}

QString Context::selectImportConfigFile(const QString &title, const QString &initialDir) const
{
    QWidget *parent = QApplication::activeWindow();
    QString startDir = initialDir.isEmpty() ? QDir::homePath() : initialDir;
    QString selected = QFileDialog::getOpenFileName(
        parent,
        title,
        startDir,
        QStringLiteral("KVision Configuration (*.conf *.ini);;All Files (*)")
    );
    return QDir::fromNativeSeparators(selected);
}

bool Context::exportSettings(const QString &targetFilePath)
{
    QString dstPath = urlToLocalFile(targetFilePath);
    if (dstPath.isEmpty())
        return false;

    QString srcPath = m_config ? m_config->fileName() : QSettings().fileName();
    QFileInfo srcInfo(srcPath);
    QFileInfo dstInfo(dstPath);

    if (srcInfo.exists() && dstInfo.exists() && srcInfo.canonicalFilePath() == dstInfo.canonicalFilePath()) {
        // Exporting to the active config file itself: just sync it
        QSettings src(srcPath, QSettings::IniFormat);
        src.sync();
        return src.status() == QSettings::NoError;
    }

    QDir().mkpath(dstInfo.absolutePath());
    if (QFile::exists(dstPath)) {
        QFile::remove(dstPath);
    }

    QSettings src(srcPath, QSettings::IniFormat);
    src.sync();

    QSettings dst(dstPath, QSettings::IniFormat);
    dst.clear();

    const QStringList keys = src.allKeys();
    for (const QString &key : keys) {
        dst.setValue(key, src.value(key));
    }
    dst.sync();

    return (dst.status() == QSettings::NoError) && QFileInfo::exists(dstPath);
}

namespace {

bool stageReadableIniCopy(const QString &sourcePath,
                          QTemporaryDir &tmpDir,
                          QString *outStagedPath,
                          QString *outError = nullptr)
{
    if (!tmpDir.isValid()) {
        if (outError) {
            *outError = QStringLiteral("Could not create temporary staging directory.");
        }
        return false;
    }
    QFile inFile(sourcePath);
    if (!inFile.open(QIODevice::ReadOnly)) {
        if (outError) {
            *outError = QStringLiteral("Could not open source file for reading: %1").arg(inFile.errorString());
        }
        return false;
    }
    QByteArray raw = inFile.readAll();
    inFile.close();
    if (raw.startsWith("\xEF\xBB\xBF")) {
        raw.remove(0, 3);
    }
    if (raw.trimmed().isEmpty()) {
        if (outError) {
            *outError = QStringLiteral("Source configuration file is empty.");
        }
        return false;
    }
    const QString stagedPath = tmpDir.filePath(QStringLiteral("source.conf"));
    QFile outFile(stagedPath);
    if (!outFile.open(QIODevice::WriteOnly | QIODevice::Truncate)
        || outFile.write(raw) != raw.size()) {
        if (outError) {
            *outError = QStringLiteral("Could not write staged configuration copy: %1").arg(outFile.errorString());
        }
        return false;
    }
    outFile.flush();
    outFile.close();
    if (outStagedPath) {
        *outStagedPath = stagedPath;
    }
    return true;
}

} // namespace

QVariantMap Context::peekImportConfigPaths(const QString &sourceFilePath) const
{
    QVariantMap result;
    result.insert(QStringLiteral("valid"), false);

    const QString srcPath = urlToLocalFile(sourceFilePath);
    if (srcPath.isEmpty() || !QFileInfo::exists(srcPath))
        return result;

    QTemporaryDir tmpDir;
    QString stagedPath, stageErr;
    if (!stageReadableIniCopy(srcPath, tmpDir, &stagedPath, &stageErr)) {
        qWarning() << "[Context] peekImportConfigPaths staging failed:" << srcPath << stageErr;
        return result;
    }

    QSettings src(stagedPath, QSettings::IniFormat);
    src.sync();
    if (src.status() != QSettings::NoError || src.allKeys().isEmpty()) {
        qWarning() << "[Context] peekImportConfigPaths parse failed:"
                   << srcPath << "status=" << src.status() << "keys=" << src.allKeys().size();
        return result;
    }

    const QString rawSnapshot = src.value(QStringLiteral("snapshotPath")).toString().trimmed();
    const QString rawVideo = src.value(QStringLiteral("videoPath")).toString().trimmed();
    const bool snapshotUsable = isUsableDirectoryPath(rawSnapshot);
    const bool videoUsable = isUsableDirectoryPath(rawVideo);

    result.insert(QStringLiteral("valid"), true);
    result.insert(QStringLiteral("importedSnapshotPath"), rawSnapshot);
    result.insert(QStringLiteral("importedVideoPath"), rawVideo);
    result.insert(QStringLiteral("importedSnapshotUsable"), snapshotUsable);
    result.insert(QStringLiteral("importedVideoUsable"), videoUsable);
    result.insert(QStringLiteral("suggestedSnapshotPath"),
                  snapshotUsable ? QDir::cleanPath(urlToLocalFile(rawSnapshot)) : defaultPicturesPath());
    result.insert(QStringLiteral("suggestedVideoPath"),
                  videoUsable ? QDir::cleanPath(urlToLocalFile(rawVideo)) : defaultMoviesPath());
    return result;
}

bool Context::importSettings(const QString &sourceFilePath,
                             const QString &overrideSnapshotPath,
                             const QString &overrideVideoPath)
{
    QString srcPath = urlToLocalFile(sourceFilePath);
    if (srcPath.isEmpty() || !QFileInfo::exists(srcPath)) {
        qWarning() << "[Context] importSettings source missing:" << srcPath;
        return false;
    }

    QTemporaryDir tmpDir;
    QString stagedPath, stageErr;
    if (!stageReadableIniCopy(srcPath, tmpDir, &stagedPath, &stageErr)) {
        qWarning() << "[Context] importSettings staging failed:" << srcPath << stageErr;
        return false;
    }

    QList<QPair<QString, QVariant>> entries;
    QString rawSnapshotPath;
    QString rawVideoPath;
    QString rawDownloadTempPath;
    QString rawCertPath;
    QString rawKeyPath;
    {
        QSettings src(stagedPath, QSettings::IniFormat);
        src.sync();
        if (src.status() != QSettings::NoError) {
            qWarning() << "[Context] importSettings parse failed:" << srcPath << "status=" << src.status();
            return false;
        }
        const QStringList keys = src.allKeys();
        if (keys.isEmpty()) {
            qWarning() << "[Context] importSettings source has no keys:" << srcPath;
            return false;
        }
        rawSnapshotPath = src.value(QStringLiteral("snapshotPath")).toString();
        rawVideoPath = src.value(QStringLiteral("videoPath")).toString();
        rawDownloadTempPath = src.value(QStringLiteral("downloadTempPath")).toString().trimmed();
        rawCertPath = src.value(QStringLiteral("RemoteControl/certPath")).toString().trimmed();
        rawKeyPath = src.value(QStringLiteral("RemoteControl/keyPath")).toString().trimmed();
        entries.reserve(keys.size());
        for (const QString &key : keys) {
            entries.append(qMakePair(key, src.value(key)));
        }
    }

    QString dstPath = m_config ? m_config->fileName() : QSettings().fileName();
    QFileInfo dstInfo(dstPath);
    QDir().mkpath(dstInfo.absolutePath());

    // Create a safety backup of the current settings file before importing
    if (QFile::exists(dstPath)) {
        QString backupPath = dstPath + QStringLiteral(".bak");
        QFile::remove(backupPath);
        QFile::copy(dstPath, backupPath);
    }

    auto resolveFinalPath = [this](const QString &overridePath, const QString &filePathVal, const QString &fallbackPath) -> QString {
        QString candidate;
        const QString cleanOverride = urlToLocalFile(overridePath.trimmed());
        if (!cleanOverride.isEmpty() && isValidPlatformPath(cleanOverride)) {
            candidate = QDir::cleanPath(cleanOverride);
        } else if (isUsableDirectoryPath(filePathVal)) {
            candidate = QDir::cleanPath(urlToLocalFile(filePathVal));
        } else {
            candidate = fallbackPath;
        }
        if (!QDir().mkpath(candidate)) {
            candidate = fallbackPath;
            QDir().mkpath(candidate);
        }
        return candidate;
    };

    const QString finalSnapshotPath = resolveFinalPath(
        overrideSnapshotPath, rawSnapshotPath, defaultPicturesPath());
    const QString finalVideoPath = resolveFinalPath(
        overrideVideoPath, rawVideoPath, defaultMoviesPath());

    const bool clearDownloadTempPath = !rawDownloadTempPath.isEmpty()
        && !isUsableDirectoryPath(rawDownloadTempPath);
    const bool certInvalid = !rawCertPath.isEmpty()
        && (!isValidPlatformPath(urlToLocalFile(rawCertPath))
            || !QFileInfo::exists(urlToLocalFile(rawCertPath)));
    const bool keyInvalid = !rawKeyPath.isEmpty()
        && (!isValidPlatformPath(urlToLocalFile(rawKeyPath))
            || !QFileInfo::exists(urlToLocalFile(rawKeyPath)));
    const bool clearRemoteCertPair = certInvalid || keyInvalid;

    auto lastStatus = QSettings::NoError;
    const int maxAttempts = 5;
    for (int attempt = 1; attempt <= maxAttempts; ++attempt) {
        QSettings dst(dstPath, QSettings::IniFormat);
        for (const auto &entry : entries) {
            const QString &key = entry.first;
            // Preserve the currently open optionsWindow (legacy SidebarWindow QSettings category) geometry/visibility
            if (key.startsWith(QStringLiteral("SidebarWindow/"))) {
                continue;
            }
            if (key == QLatin1String("snapshotPath") || key == QLatin1String("videoPath")) {
                continue;
            }
            if (clearDownloadTempPath
                && (key == QLatin1String("downloadTempPath") || key == QLatin1String("downloadTempMode"))) {
                continue;
            }
            if (clearRemoteCertPair
                && (key == QLatin1String("RemoteControl/certPath") || key == QLatin1String("RemoteControl/keyPath"))) {
                continue;
            }
            dst.setValue(key, entry.second);
        }
        dst.setValue(QStringLiteral("snapshotPath"), finalSnapshotPath);
        dst.setValue(QStringLiteral("videoPath"), finalVideoPath);
        if (clearDownloadTempPath) {
            dst.setValue(QStringLiteral("downloadTempPath"), QString());
            dst.setValue(QStringLiteral("downloadTempMode"), QStringLiteral("default"));
        }
        if (clearRemoteCertPair) {
            dst.setValue(QStringLiteral("RemoteControl/certPath"), QString());
            dst.setValue(QStringLiteral("RemoteControl/keyPath"), QString());
        }
        dst.sync();
        lastStatus = dst.status();
        if (lastStatus == QSettings::NoError || lastStatus != QSettings::AccessError) {
            break;
        }
        qWarning() << "[Context] importSettings dst.sync() AccessError on attempt" << attempt
                   << "of" << maxAttempts << "for" << dstPath << "- retrying...";
        QThread::msleep(static_cast<unsigned long>(50 * attempt));
    }

    if (lastStatus != QSettings::NoError) {
        qWarning() << "[Context] importSettings failed to write" << dstPath << "status=" << lastStatus;
        return false;
    }

    scheduleConfigFileChanged(dstPath);

    return true;
}

QString Context::readLocalFile(const QString &filePath) const
{
    QString path = filePath;
    if (path.startsWith("qrc:/")) {
        path = path.mid(3); // convert "qrc:/..." to ":/..."
    }
    QFile file(path);
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        return QString();
    }
    return QString::fromUtf8(file.readAll());
}

void Context::setDiagnosticLoggingCallback(std::function<void(bool)> cb)
{
    m_diagLogCallback = std::move(cb);
}

void Context::setDiagnosticLoggingEnabled(bool enabled)
{
    if (m_diagLogCallback) {
        m_diagLogCallback(enabled);
    }
}

QVariantMap Context::diagnosticLogInfo() const
{
    const QString cfgPath = m_config ? m_config->fileName() : QSettings().fileName();
    const QString logPath = QDir(QFileInfo(cfgPath).absolutePath()).filePath(QStringLiteral("log/kvision_diagnostic.log"));
    const QFileInfo fi(logPath);
    return QVariantMap{
        { QStringLiteral("exists"), fi.exists() && fi.isFile() },
        { QStringLiteral("path"), logPath },
        { QStringLiteral("sizeBytes"), static_cast<qint64>(fi.exists() && fi.isFile() ? fi.size() : 0) }
    };
}

#ifdef __linux__
#include <malloc.h>

static qint64 getCurrentRSS()
{
    QFile file(QStringLiteral("/proc/self/status"));
    if (file.open(QIODevice::ReadOnly)) {
        QByteArray content = file.readAll();
        file.close();
        int idx = content.indexOf("VmRSS:");
        if (idx != -1) {
            int endIdx = content.indexOf('\n', idx);
            if (endIdx != -1) {
                QByteArray line = content.mid(idx, endIdx - idx);
                int colonIdx = line.indexOf(':');
                if (colonIdx != -1) {
                    QByteArray valStr = line.mid(colonIdx + 1).trimmed();
                    int spaceIdx = valStr.indexOf(' ');
                    if (spaceIdx != -1) {
                        valStr = valStr.left(spaceIdx);
                    }
                    return valStr.toLongLong() * 1024; // convert kB to bytes
                }
            }
        }
    }
    return 0;
}
#endif

void Context::trimMemory()
{
    qint64 rssBefore = 0;
#ifdef __linux__
    rssBefore = getCurrentRSS();
#endif

    if (m_engine) {
        qDebug() << "[Context] Aggressively trimming QML component cache, singletons, and collecting JS garbage...";
        m_engine->collectGarbage();
        m_engine->trimComponentCache();
    }
#ifdef __linux__
    malloc_trim(0);
    qint64 rssAfter = getCurrentRSS();
    qint64 freedBytes = rssBefore - rssAfter;
    if (freedBytes > 0) {
        fprintf(stderr, "[Memory] GC & Manual memory trim released %.2f MB to the operating system kernel.\n",
                static_cast<double>(freedBytes) / (1024.0 * 1024.0));
        fflush(stderr);
    } else {
        fprintf(stderr, "[Memory] GC & Manual memory trim executed. Memory usage did not change significantly.\n");
        fflush(stderr);
    }
#endif
}

bool Context::startCameraDrag(QObject *source, const QString &cameraUrl, const QString &cameraName) const
{
    if (cameraUrl.isEmpty()) {
        return false;
    }

    QQuickWindow *dragWindow = nullptr;
    QObject *dragParent = nullptr;
    if (auto *item = qobject_cast<QQuickItem *>(source)) {
        dragWindow = item->window();
        dragParent = dragWindow ? static_cast<QObject *>(dragWindow) : static_cast<QObject *>(item);
    } else if (source) {
        dragParent = source;
    }
    if (!dragParent) {
        if (QWindow *focusWin = QGuiApplication::focusWindow()) {
            dragParent = focusWin;
        } else {
            dragParent = const_cast<Context *>(this);
        }
    }

    auto *mime = new QMimeData();
    mime->setText(cameraUrl);
    mime->setData(QStringLiteral("application/x-cctv-camera-url"), cameraUrl.toUtf8());
    if (!cameraName.isEmpty()) {
        mime->setData(QStringLiteral("application/x-cctv-camera-name"), cameraName.toUtf8());
    }

    const QString labelText = cameraName.isEmpty() ? cameraUrl : cameraName;
    QFont font;
    font.setPixelSize(11);
    font.setBold(true);
    const QFontMetrics fm(font);
    const QString elidedLabel = fm.elidedText(labelText, Qt::ElideRight, 200);

    const int iconSize = 14;
    const int padX = 10;
    const int padY = 6;
    const int gap = 6;
    const int textW = fm.horizontalAdvance(elidedLabel);
    const int pillW = padX + iconSize + gap + textW + padX;
    const int pillH = qMax(iconSize, fm.height()) + padY * 2;
    const qreal dpr = (dragWindow && dragWindow->devicePixelRatio() > 0.0) ? dragWindow->devicePixelRatio() : 1.0;

    QPixmap pixmap(qRound(pillW * dpr), qRound(pillH * dpr));
    pixmap.setDevicePixelRatio(dpr);
    pixmap.fill(Qt::transparent);

    QPainter painter(&pixmap);
    painter.setRenderHint(QPainter::Antialiasing, true);

    const QRectF bgRect(0.75, 0.75, pillW - 1.5, pillH - 1.5);
    painter.setBrush(QColor(21, 29, 36, 235));
    painter.setPen(QPen(QColor(0, 245, 212), 1.5));
    painter.drawRoundedRect(bgRect, 6.0, 6.0);

    // Draw small camera icon on the left
    const qreal iconY = (pillH - iconSize) * 0.5;
    painter.setBrush(Qt::NoBrush);
    painter.setPen(QPen(QColor(0, 245, 212), 1.5, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin));
    painter.drawRoundedRect(QRectF(padX, iconY + 3.0, 9.0, 8.0), 1.5, 1.5);
    QPolygonF lens;
    lens << QPointF(padX + 9.5, iconY + 6.0)
         << QPointF(padX + iconSize, iconY + 3.5)
         << QPointF(padX + iconSize, iconY + 10.5)
         << QPointF(padX + 9.5, iconY + 8.0);
    painter.drawPolygon(lens);

    painter.setFont(font);
    painter.setPen(QColor(238, 238, 238));
    const QRect textRect(padX + iconSize + gap, 0, textW + 2, pillH);
    painter.drawText(textRect, Qt::AlignVCenter | Qt::AlignLeft, elidedLabel);
    painter.end();

    auto *drag = new QDrag(dragParent);
    drag->setMimeData(mime);
    drag->setPixmap(pixmap);
    drag->setHotSpot(QPoint(14, pillH / 2));

    // Grabbing closed-hand cursor for native drop feedback (Windows / X11)
    QPixmap handCursor(qRound(24 * dpr), qRound(24 * dpr));
    handCursor.setDevicePixelRatio(dpr);
    handCursor.fill(Qt::transparent);
    {
        QPainter cursorPainter(&handCursor);
        cursorPainter.setRenderHint(QPainter::Antialiasing, true);
        cursorPainter.setPen(QPen(QColor(16, 22, 29), 1.6, Qt::SolidLine, Qt::RoundCap, Qt::RoundJoin));
        cursorPainter.setBrush(QColor(255, 255, 255));
        // Curled thumb & palm
        cursorPainter.drawRoundedRect(QRectF(4.0, 10.5, 4.5, 5.5), 2.0, 2.0);
        cursorPainter.drawRoundedRect(QRectF(6.5, 8.5, 12.0, 11.0), 4.0, 4.0);
        // Curled fingers across top
        cursorPainter.drawRoundedRect(QRectF(6.5, 5.5, 3.2, 5.5), 1.5, 1.5);
        cursorPainter.drawRoundedRect(QRectF(9.5, 4.5, 3.2, 6.2), 1.5, 1.5);
        cursorPainter.drawRoundedRect(QRectF(12.5, 5.0, 3.2, 5.8), 1.5, 1.5);
        cursorPainter.drawRoundedRect(QRectF(15.5, 6.5, 3.0, 5.2), 1.5, 1.5);
        // Fill interior palm seamlessly over inner outlines
        cursorPainter.setPen(Qt::NoPen);
        cursorPainter.drawRoundedRect(QRectF(7.5, 9.5, 10.0, 9.0), 3.0, 3.0);
    }
    drag->setDragCursor(handCursor, Qt::CopyAction);

    setDragCursorActive(false);
    const Qt::DropAction action = drag->exec(Qt::CopyAction, Qt::CopyAction);
    return action == Qt::CopyAction;
}

void Context::setDragCursorActive(bool active) const
{
    if (active) {
        if (!m_dragCursorActive) {
            QGuiApplication::setOverrideCursor(QCursor(Qt::ClosedHandCursor));
            m_dragCursorActive = true;
        }
    } else if (m_dragCursorActive) {
        QGuiApplication::restoreOverrideCursor();
        m_dragCursorActive = false;
    }
}


