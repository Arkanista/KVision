#include <QApplication>
#include <QIcon>
#include <QQmlApplicationEngine>
#include <QQmlContext>
#include <QQuickWindow>
#include <QQuickItem>
#include <QMouseEvent>
#include <QTranslator>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QSettings>
#ifndef QT_NO_SSL
#include <QSslSocket>
#endif
#ifdef _WIN32
  #include <process.h>
  typedef unsigned long uid_t;
  #define getpid _getpid
  #define getuid() 0UL
#else
  #include <unistd.h>
  #include <csignal>
#endif
#include <sys/types.h>
#include <cstdarg>
#include <QStandardPaths>
#include <QDateTime>
#include <QTextStream>
#include <QMutex>
#include <QMutexLocker>
#include <QProcess>
#include <QLockFile>
#include <atomic>
#include <memory>
#include <cstdlib>
#include <cstring>
#include <cstdio>

extern "C" {
#include <libavutil/log.h>
}

#include "qmlavplayer.h"
#include "thumbnailprovider.h"
#include "context.h"
#include "demomode.h"
#include "eventfilter.h"
#include "windowvisibilitywatcher.h"
#include "windowplacement.h"
#include "clipboard.h"
#include "singleapplication.h"
#include "viewportslayoutscollectionmodel.h"
#include "hikvisionmanager.h"
#include "nvrstatusmanager.h"
#include "hikvisionplayer.h"
#include "hikvisionarchiveplayer.h"
#include "hikvisionisapi.h"
#include "hikvisiondownloader.h"
#include "systemstats.h"
#include "systemintegration.h"
#include "videodecoding.h"
#include "remotecontrol.h"
#include "cli_control.h"
// Include after Qt headers: pulls in GLX/X11 headers whose macros conflict with Qt enums
#include "qmlavhwoutput.h"

QFile *g_logFile = nullptr;
QMutex g_logMutex;
std::atomic<bool> g_logFileActive{false};

void setDiagnosticFileLogging(bool enabled) {
    if (!enabled) {
        QFile *oldFile = nullptr;
        {
            QMutexLocker locker(&g_logMutex);
            g_logFileActive.store(false, std::memory_order_release);
            oldFile = g_logFile;
            g_logFile = nullptr;
        }
        if (oldFile) {
            if (oldFile->isOpen()) {
                QTextStream out(oldFile);
                out << "=== KVision Log Stopped at " << QDateTime::currentDateTime().toString("yyyy-MM-dd HH:mm:ss") << " ===\n";
                out.flush();
                oldFile->close();
            }
            delete oldFile;
        }
        return;
    }
    if (g_logFileActive.load(std::memory_order_acquire)) {
        return;
    }
    const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
    const QString logDir = QFileInfo(cfgPath).absolutePath() + QStringLiteral("/log");
    QDir().mkpath(logDir);
    const QString logFilePath = logDir + QStringLiteral("/kvision_diagnostic.log");
    QFile *newFile = new QFile(logFilePath);
    if (!newFile->open(QIODevice::WriteOnly | QIODevice::Append | QIODevice::Text)) {
        delete newFile;
        return;
    }
    {
        QTextStream out(newFile);
        out << "\n=== KVision Log Started at " << QDateTime::currentDateTime().toString("yyyy-MM-dd HH:mm:ss") << " ===\n";
        out.flush();
    }
    bool installed = false;
    {
        QMutexLocker locker(&g_logMutex);
        if (!g_logFile) {
            g_logFile = newFile;
            g_logFileActive.store(true, std::memory_order_release);
            installed = true;
        }
    }
    if (!installed) {
        newFile->close();
        delete newFile;
    }
}

void initFileLogging() {
    Context::setDiagnosticLoggingCallback(setDiagnosticFileLogging);
    QSettings settings(Context::config() ? Context::config()->fileName() : QSettings().fileName(), QSettings::IniFormat);
    if (settings.value("enableDiagnosticLogs", false).toBool()) {
        setDiagnosticFileLogging(true);
    }
}

void custom_ffmpeg_log_callback(void* ptr, int level, const char* fmt, va_list vl)
{
    Q_UNUSED(ptr);
    bool diagnosticLogsEnabled = Context::enableLogs() || g_logFileActive.load(std::memory_order_acquire);
    if (!diagnosticLogsEnabled || level > AV_LOG_WARNING) {
        return;
    }

    char message[1024];
    vsnprintf(message, sizeof(message), fmt, vl);
    QString msg = QString::fromUtf8(message).trimmed();
    if (msg.isEmpty()) return;

    if (msg.contains("PPS id out of range") ||
        msg.contains("non-existing PPS 0 referenced") ||
        msg.contains("no frame!") ||
        msg.contains("Skipping invalid undecodable NALU") ||
        msg.contains("reference picture missing during") ||
        msg.contains("missing picture in access unit") ||
        msg.contains("Could not find ref with POC") ||
        msg.contains("Error constructing the frame RPS") ||
        msg.contains("cabac_init_idc 32 overflow") ||
        msg.contains("Missing reference picture") ||
        msg.contains("Failed reading RTSP data: Immediate exit requested") ||
        msg.contains("top block unavailable for requested intra mode") ||
        msg.contains("error while decoding MB")) {
        return;
    }

    {
        QMutexLocker locker(&g_logMutex);
        if (g_logFile && g_logFile->isOpen()) {
            QTextStream out(g_logFile);
            out << QDateTime::currentDateTime().toString("yyyy-MM-dd HH:mm:ss.zzz ") << "[FFmpeg] " << msg << "\n";
            out.flush();
            return;
        }
    }
    fprintf(stderr, "[FFmpeg] %s\n", qPrintable(msg));
}

extern bool g_qmlav_enable_logs;

void customMessageHandler(QtMsgType type, const QMessageLogContext &context, const QString &msg)
{
    Q_UNUSED(context);
    bool diagnosticLogsEnabled = Context::enableLogs() || g_logFileActive.load(std::memory_order_acquire);
    if (!diagnosticLogsEnabled) {
        if (type == QtDebugMsg || type == QtInfoMsg) {
            return;
        }
        if (type == QtWarningMsg) {
            const bool qmlHardError = msg.contains("is not a type")
                || msg.contains("Cannot assign") || msg.contains("is not defined")
                || msg.contains("non-existent property") || msg.contains("Unable to assign");
            if (qmlHardError) {
                // Let hard QML errors fall through so engine failure reasons reach stderr
            } else if (msg.contains("qrc:/") || msg.contains(".qml") || msg.contains("TypeError") ||
                msg.contains("QmlAVDecoder") || msg.contains("Unable send packet to decoder") ||
                msg.contains("Unable to read decoded frame") || msg.contains("Unable to open input file")) {
                return;
            }
        }
    } else {
        if (type == QtDebugMsg) {
            if (msg.contains("setVideoSurface old:") || msg.contains("QmlAVPlayer_QML") || msg.contains("QmlAVPlayer::bytesRead")) {
                return;
            }
        }
        if (type == QtWarningMsg) {
            if (msg.contains("Qml Binding:") || msg.contains("QmlAVDecoder") || msg.contains("Unable send packet to decoder") || msg.contains("TypeError")) {
                return;
            }
        }
    }

    QByteArray localMsg = msg.toLocal8Bit();
    QString levelStr;
    switch (type) {
    case QtDebugMsg:
        levelStr = "Debug";
        fprintf(stderr, "%s\n", localMsg.constData());
        break;
    case QtInfoMsg:
        levelStr = "Info";
        fprintf(stderr, "%s\n", localMsg.constData());
        break;
    case QtWarningMsg:
        levelStr = "Warning";
        fprintf(stderr, "Warning: %s\n", localMsg.constData());
        break;
    case QtCriticalMsg:
        levelStr = "Critical";
        fprintf(stderr, "Critical: %s\n", localMsg.constData());
        break;
    case QtFatalMsg:
        levelStr = "Fatal";
        fprintf(stderr, "Fatal: %s\n", localMsg.constData());
        break;
    }

    {
        QMutexLocker locker(&g_logMutex);
        if (g_logFile && g_logFile->isOpen()) {
            QTextStream out(g_logFile);
            out << QDateTime::currentDateTime().toString("yyyy-MM-dd HH:mm:ss.zzz ") << levelStr << ": " << msg << "\n";
            out.flush();
        }
    }

    if (type == QtFatalMsg) {
        abort();
    }
}

void registerQmlTypes()
{
    qmlRegisterSingletonType<Context>("CCTV_Viewer.Core", 1, 0, "Context",
                                      []([[maybe_unused]] QQmlEngine *engine,
                                         [[maybe_unused]] QJSEngine *scriptEngine) -> QObject * {
        return new Context();
    });
    qmlRegisterSingletonType<Clipboard>("CCTV_Viewer.Utils", 1, 0, "Clipboard",
                                                []([[maybe_unused]] QQmlEngine *engine,
                                                   [[maybe_unused]] QJSEngine *scriptEngine) -> QObject * {
                                                      return new Clipboard();
                                                  });

    qmlRegisterType<HikvisionPlayer>("CCTV_Viewer.Hikvision", 1, 0, "HikvisionPlayer");
    qmlRegisterType<HikvisionArchivePlayer>("CCTV_Viewer.Hikvision", 1, 0, "HikvisionArchivePlayer");
    qmlRegisterType<HikvisionDownloader>("CCTV_Viewer.Hikvision", 1, 0, "HikvisionDownloader");

    qmlRegisterSingletonType<HikvisionISAPI>("CCTV_Viewer.Hikvision", 1, 0, "HikvisionISAPI",
                                             []([[maybe_unused]] QQmlEngine *engine,
                                                [[maybe_unused]] QJSEngine *scriptEngine) -> QObject * {
        return new HikvisionISAPI();
    });

    qmlRegisterType<QmlAVPlayer>("CCTV_Viewer.Multimedia", 1, 0, "QmlAVPlayer");
    qmlRegisterType<ViewportsLayoutItem>("CCTV_Viewer.Models", 1, 0, "ViewportsLayoutItem");
    qmlRegisterType<ViewportsLayoutModel>("CCTV_Viewer.Models", 1, 0, "ViewportsLayoutModel");
    qmlRegisterType<ViewportsLayoutsCollectionModel>("CCTV_Viewer.Models", 1, 0, "ViewportsLayoutsCollectionModel");

    qmlRegisterType<EventFilter>("CCTV_Viewer.Utils", 1, 0, "EventFilter");
    qmlRegisterType<WindowVisibilityWatcher>("CCTV_Viewer.Utils", 1, 0, "WindowVisibilityWatcher");

    qmlRegisterSingletonType<SystemStats>("CCTV_Viewer.Core", 1, 0, "SystemStats",
                                          []([[maybe_unused]] QQmlEngine *engine,
                                             [[maybe_unused]] QJSEngine *scriptEngine) -> QObject * {
        return new SystemStats();
    });
}

QString resolveConfigPathFromArgs(const QStringList &args)
{
    if (args.contains(QLatin1String("--demo"))) {
        return DemoMode::demoConfigPath();
    }
    for (int i = 1; i < args.size(); ++i) {
        const QString &arg = args.at(i);
        if ((arg == QLatin1String("-c") || arg == QLatin1String("--config")) && i + 1 < args.size()) {
            return args.at(i + 1);
        }
        if (arg.startsWith(QLatin1String("--config="))) {
            return arg.mid(9);
        }
    }
    return QSettings().fileName();
}

std::unique_ptr<QLockFile> acquireAuxiliarySlot(int limit)
{
    if (limit <= 0) {
        return nullptr;
    }

    QString userKey;
#ifdef _WIN32
    userKey = qEnvironmentVariable("USERNAME");
    if (userKey.isEmpty()) {
        userKey = QStringLiteral("winuser");
    }
#else
    userKey = QString::number(static_cast<unsigned long>(getuid()));
#endif
    const QString appTag = QFileInfo(QCoreApplication::applicationFilePath()).fileName();
    const QString tempDir = QStandardPaths::writableLocation(QStandardPaths::TempLocation);

    for (int slot = 0; slot < limit; ++slot) {
        const QString lockPath = QDir(tempDir).filePath(QStringLiteral("%1-aux-slot-%2-%3.lock").arg(appTag, userKey).arg(slot));
        auto lockFile = std::make_unique<QLockFile>(lockPath);
        lockFile->setStaleLockTime(0);
        if (lockFile->tryLock(0)) {
            return lockFile;
        }
        if (lockFile->error() == QLockFile::LockFailedError && lockFile->removeStaleLockFile()) {
            if (lockFile->tryLock(0)) {
                return lockFile;
            }
        }
    }
    return nullptr;
}

// Prevent enclosing Flickable/ScrollView containers from stealing mouse drag-selection
// on slight vertical drift inside QML TextInput/TextEdit controls (Qt 5.15 resets keepMouseGrab
// in QQuickTextInput::mousePressEvent until horizontal drag passes startDragDistance).
class KVisionApplication : public QApplication
{
public:
    using QApplication::QApplication;

    bool notify(QObject *receiver, QEvent *event) override
    {
        if (event && event->type() == QEvent::MouseButtonRelease) {
            if (auto *win = qobject_cast<QQuickWindow *>(receiver)) {
                auto *me = static_cast<QMouseEvent *>(event);
                if (me->button() == Qt::LeftButton) {
                    if (QQuickItem *grabber = win->mouseGrabberItem()) {
                        if (grabber->inherits("QQuickTextInput") || grabber->inherits("QQuickTextEdit")) {
                            grabber->setKeepMouseGrab(false);
                        }
                    }
                }
            }
        }
        const bool handled = QApplication::notify(receiver, event);
        if (event && event->type() == QEvent::MouseButtonPress) {
            if (auto *win = qobject_cast<QQuickWindow *>(receiver)) {
                auto *me = static_cast<QMouseEvent *>(event);
                if (me->button() == Qt::LeftButton) {
                    if (QQuickItem *grabber = win->mouseGrabberItem()) {
                        if ((grabber->inherits("QQuickTextInput") || grabber->inherits("QQuickTextEdit"))
                            && grabber->property("selectByMouse").toBool()) {
                            grabber->setKeepMouseGrab(true);
                        }
                    }
                }
            }
        }
        return handled;
    }
};

int main(int argc, char *argv[])
{
#ifndef _WIN32
    std::signal(SIGPIPE, SIG_IGN);
#endif
    // Isolated subprocess probe for hardware video decoding: prevents bad GPU/sandbox drivers from crashing the main app.
    if (argc >= 2 && std::strcmp(argv[1], "--probe-gpu") == 0) {
        const AVHWDeviceType probed = QmlAVHWDevice::autoType();
        const char *name = (probed == AV_HWDEVICE_TYPE_NONE) ? "NONE" : av_hwdevice_get_type_name(probed);
        std::printf("GPU_PROBE_RESULT=%s\n", name ? name : "NONE");
        std::fflush(stdout);
        std::_Exit(0);
    }

    // Headless CLI mode (SSH / console): runs with QCoreApplication only, no DISPLAY/Wayland required.
    if (isHeadlessCliInvocation(argc, argv)) {
        return runHeadlessCli(argc, argv);
    }

    qInstallMessageHandler(customMessageHandler);
    av_log_set_callback(custom_ffmpeg_log_callback);
#if QT_VERSION >= QT_VERSION_CHECK(5, 14, 0)
    QGuiApplication::setHighDpiScaleFactorRoundingPolicy(Qt::HighDpiScaleFactorRoundingPolicy::PassThrough);
#endif
    QCoreApplication::setAttribute(Qt::AA_EnableHighDpiScaling);
    QCoreApplication::setAttribute(Qt::AA_UseHighDpiPixmaps);

#if defined(APP_NAME)
    QCoreApplication::setApplicationName(QLatin1String(APP_NAME));
#endif
#if defined(APP_VERSION)
    QCoreApplication::setApplicationVersion(QLatin1String(APP_VERSION));
#endif
#if defined(ORG_NAME)
    QCoreApplication::setOrganizationName(QLatin1String(ORG_NAME));
#endif
#if defined(ORG_DOMAIN)
    QCoreApplication::setOrganizationDomain(QLatin1String(ORG_DOMAIN));
#endif
#ifdef _WIN32
    QSettings::setDefaultFormat(QSettings::IniFormat);
#endif
    const QString flatpakId = qEnvironmentVariable("FLATPAK_ID");
    const QString resolvedDesktopName = flatpakId.isEmpty() ? QStringLiteral("kvision") : flatpakId;
    QApplication::setDesktopFileName(resolvedDesktopName);

    registerQmlTypes();

    KVisionApplication app(argc, argv);
    app.setFont(QFont("DejaVu Sans Condensed"));

#ifndef QT_NO_SSL
    // Make Qt pick its OpenSSL now, before the Hikvision SDK loads its private OpenSSL 1.1
    // (see hikvisionsdkopenssl.h); Qt keeps this choice for the rest of the run.
    if (!QSslSocket::supportsSsl()) {
        qWarning() << "[TLS] No usable OpenSSL found; HTTPS features (update check, demo media) are unavailable.";
    }
#endif
    app.setDesktopFileName(resolvedDesktopName);

    QIcon appIcon;
    appIcon.addFile(QStringLiteral(":/images/kvision.ico"));
    appIcon.addFile(QStringLiteral(":/images/128.png"), QSize(128, 128));
    appIcon.addFile(QStringLiteral(":/images/256.png"), QSize(256, 256));
    appIcon.addFile(QStringLiteral(":/images/512.png"), QSize(512, 512));
    app.setWindowIcon(appIcon);

    int exitCode = 0;
    {
        SingleApplication singleApp(resolveConfigPathFromArgs(app.arguments()));
        if (singleApp.isRunning()) {
            Context::init();
            initFileLogging();
            g_qmlav_enable_logs = Context::enableLogs();
            qInfo() << "KVision version:" << APP_VERSION;
            Context::initLanguage();
            QQmlApplicationEngine engine;
            Context::setEngine(&engine);
            auto *hikvisionManager = new HikvisionManager(&app);
            qmlRegisterSingletonInstance("CCTV_Viewer.Hikvision", 1, 0, "HikvisionManager", hikvisionManager);
            engine.addImportPath(":/src/imports");
            const QUrl url(QStringLiteral("qrc:/src/SingleInstanceWarning.qml"));
            QObject::connect(&engine, &QQmlApplicationEngine::objectCreated, &app, [url](QObject *obj, const QUrl &objUrl) {
                if (!obj && url == objUrl)
                    QCoreApplication::exit(-1);
            }, Qt::QueuedConnection);
            engine.load(url);
            return app.exec();
        }

        Context::init();
        initFileLogging();
        g_qmlav_enable_logs = Context::enableLogs();
        qInfo() << "KVision version:" << APP_VERSION;
        Context::initLanguage();

        std::unique_ptr<QLockFile> auxSlotLock;
        if (Context::isAuxiliary()) {
            QString configPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
            QSettings settings(configPath, QSettings::IniFormat);
            int limit = settings.value("auxiliaryLimit", 1).toInt();
            if (limit < 0) limit = 0;
            if (limit > 3) limit = 3;

            auxSlotLock = acquireAuxiliarySlot(limit);
            fprintf(stderr, "[Limit Check] Auxiliary process starting (PID: %lld). Slot acquired: %s, Limit: %d\n",
                    (long long)getpid(), auxSlotLock ? "yes" : "no", limit);
            fflush(stderr);

            if (!auxSlotLock) {
                fprintf(stderr, "[Limit Check] Limit reached! Loading warning popup...\n");
                fflush(stderr);
                QQmlApplicationEngine engine;
                Context::setEngine(&engine);
                engine.addImportPath(":/src/imports");
                const QUrl url(QStringLiteral("qrc:/src/AuxiliaryLimitWarning.qml"));
                QObject::connect(&engine, &QQmlApplicationEngine::objectCreated, &app, [url](QObject *obj, const QUrl &objUrl) {
                    if (!obj && url == objUrl) {
                        fprintf(stderr, "[Limit Check] Failed to load AuxiliaryLimitWarning.qml from resources!\n");
                        fflush(stderr);
                        QCoreApplication::exit(-1);
                    }
                }, Qt::QueuedConnection);
                engine.load(url);
                return app.exec();
            }
        }

        QQmlApplicationEngine engine;
        Context::setEngine(&engine);
        engine.rootContext()->setContextProperty("SingleApplication", &singleApp);

        auto *hikvisionManager = new HikvisionManager(&app);
        qmlRegisterSingletonInstance("CCTV_Viewer.Hikvision", 1, 0, "HikvisionManager", hikvisionManager);

        auto *nvrStatusManager = new NvrStatusManager();
        qmlRegisterSingletonInstance("CCTV_Viewer.Hikvision", 1, 0, "NvrStatusManager", nvrStatusManager);

        // Keep-awake and start-at-login for camera stations; owned by app so inhibitors are released on exit.
        auto *systemIntegration = new SystemIntegration(&app);
        qmlRegisterSingletonInstance("CCTV_Viewer.Core", 1, 0, "SystemIntegration", systemIntegration);

        auto *videoDecoding = new VideoDecoding(&app);
        qmlRegisterSingletonInstance("CCTV_Viewer.Core", 1, 0, "VideoDecoding", videoDecoding);

        auto *remoteControl = new RemoteControl(&app);
        qmlRegisterSingletonInstance("CCTV_Viewer.Core", 1, 0, "RemoteControl", remoteControl);

        auto *windowPlacement = new WindowPlacement(&app);
        windowPlacement->setConfigPath(Context::config() ? Context::config()->fileName() : QSettings().fileName());
        qmlRegisterSingletonInstance("CCTV_Viewer.Core", 1, 0, "WindowPlacement", windowPlacement);

        // Thumbnail provider for camera previews
        auto *thumbnailProvider = new ThumbnailProvider();
        qmlRegisterSingletonInstance("CCTV_Viewer.Utils", 1, 0, "ThumbnailProvider", thumbnailProvider);
        engine.addImageProvider(QStringLiteral("thumbnail"), new ThumbnailImageProvider(thumbnailProvider));

        engine.addImportPath(":/src/imports");
        const QUrl url(QStringLiteral("qrc:/src/RootWindow.qml"));
        QObject::connect(&engine, &QQmlApplicationEngine::objectCreated, &app, [url](QObject *obj, const QUrl &objUrl) {
            if (!obj && url == objUrl)
                QCoreApplication::exit(-1);
        }, Qt::QueuedConnection);
        engine.load(url);

        exitCode = app.exec();
        remoteControl->stop();
        remoteControl->shutdownControlBridge();
        QmlAVHWDevice::cleanupSharedProcess();
    }

    if (Context::restartRequested()) {
        QStringList args = QCoreApplication::arguments();
        if (!args.isEmpty()) {
            args.removeFirst();
        }
        args.removeAll(QStringLiteral("--probe-gpu"));
        QString exePath = QCoreApplication::applicationFilePath();
#ifndef _WIN32
        const QString appImagePath = qEnvironmentVariable("APPIMAGE");
        if (!appImagePath.isEmpty() && QFileInfo::exists(appImagePath)) {
            exePath = appImagePath;
        }
#endif
        QProcess::startDetached(exePath, args);
    }

    return exitCode;
}
