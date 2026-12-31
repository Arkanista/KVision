#ifndef CONTEXT_H
#define CONTEXT_H

#include <QCommandLineParser>
#include <QProcess>
#include <QMap>
#include <QList>
#include <QTranslator>
#include <QQmlEngine>
#include <QUrl>
#include <QFileSystemWatcher>
#include <QVariant>
#include <functional>

#include "config.h"

class Context : public QObject
{
    Q_OBJECT

    Q_PROPERTY(Config *config READ config CONSTANT)
    Q_PROPERTY(bool isAuxiliary READ isAuxiliary CONSTANT)
    Q_PROPERTY(int auxiliaryId READ auxiliaryId CONSTANT)
    Q_PROPERTY(bool isFirstRun READ isFirstRun CONSTANT)
    Q_PROPERTY(bool isFlatpak READ isFlatpak CONSTANT)
    Q_PROPERTY(bool isDemoMode READ isDemoMode CONSTANT)
    Q_PROPERTY(int demoMediaRevision READ demoMediaRevision NOTIFY demoMediaRevisionChanged)
    Q_PROPERTY(bool mockNewVersion READ mockNewVersion CONSTANT)
    Q_PROPERTY(QString mockCurrentVersion READ mockCurrentVersion CONSTANT)

public:
    explicit Context(QObject *parent = nullptr);
    virtual ~Context();

    static void init();
    static void setEngine(QQmlEngine *engine) { m_engine = engine; }
    static void initLanguage();

    static Config *config() { return m_config; }
    static bool isAuxiliary() { return m_isAuxiliary; }
    static int auxiliaryId() { return m_auxiliaryId; }
    static bool enableLogs() { return m_enableLogs; }
    static bool isFirstRun() { return m_isFirstRun; }
    static bool isFlatpak() { return qEnvironmentVariableIsSet("FLATPAK_ID"); }
    static bool isDemoMode() { return m_isDemoMode; }
    static int demoMediaRevision() { return m_demoMediaRevision; }
    static bool mockNewVersion() { return m_mockNewVersion; }
    static QString mockCurrentVersion() { return m_mockCurrentVersion; }

    Q_INVOKABLE QUrl demoMediaUrl(const QString &recorderIp, int channelId) const;
    Q_INVOKABLE QString demoMediaPath(const QString &recorderIp, int channelId) const;

    Q_INVOKABLE void setLanguage(const QString &lang);
    Q_INVOKABLE QString getLanguage() const;

    Q_INVOKABLE void startAuxiliaryProcess(int requestedId = 0);
    Q_INVOKABLE QVariantList savedOpenAuxiliaryIds() const;
    Q_INVOKABLE void clearSavedOpenAuxiliaryIds();
    Q_INVOKABLE void prepareForExitOrRestart();
    Q_INVOKABLE void reportActiveLayout(int layoutIndex, const QString &layoutName, bool fullScreen = false) const;
    Q_INVOKABLE QVariantList activeWindows() const;

    Q_INVOKABLE void trimMemory();

    Q_INVOKABLE bool mkpath(const QString &dirPath) const;
    Q_INVOKABLE bool dirExists(const QString &dirPath) const;
    Q_INVOKABLE QString homePath() const;
    Q_INVOKABLE QUrl pathToUrl(const QString &path) const;
    Q_INVOKABLE QString urlToLocalFile(const QString &urlOrPath) const;
    Q_INVOKABLE bool openLocalFolder(const QString &fileOrDirPath) const;
    Q_INVOKABLE bool isValidPlatformPath(const QString &path) const;
    Q_INVOKABLE bool isUsableDirectoryPath(const QString &path) const;
    Q_INVOKABLE QString sanitizePlatformPath(const QString &path, const QString &fallbackPath) const;
    Q_INVOKABLE QString defaultPicturesPath() const;
    Q_INVOKABLE QString defaultMoviesPath() const;
    Q_INVOKABLE QString configDirPath() const;
    Q_INVOKABLE QString selectFolder(const QString &title, const QString &initialPath) const;
    Q_INVOKABLE QString selectExportConfigFile(const QString &title, const QString &initialDir) const;
    Q_INVOKABLE QString selectImportConfigFile(const QString &title, const QString &initialDir) const;
    Q_INVOKABLE QVariantMap peekImportConfigPaths(const QString &sourceFilePath) const;
    Q_INVOKABLE bool exportSettings(const QString &targetFilePath);
    Q_INVOKABLE bool importSettings(const QString &sourceFilePath,
                                    const QString &overrideSnapshotPath = QString(),
                                    const QString &overrideVideoPath = QString());
    Q_INVOKABLE QString readLocalFile(const QString &filePath) const;
    Q_INVOKABLE QVariant readSetting(const QString &category, const QString &key, const QVariant &defaultValue = QVariant()) const;
    Q_INVOKABLE void writeSetting(const QString &category, const QString &key, const QVariant &value);
    Q_INVOKABLE QVariantMap parseQuickPlaybackTime(const QString &rawText, qint64 windowEndMs) const;
    Q_INVOKABLE bool startCameraDrag(QObject *source, const QString &cameraUrl, const QString &cameraName = QString()) const;
    Q_INVOKABLE void setDragCursorActive(bool active) const;
    Q_INVOKABLE void setDiagnosticLoggingEnabled(bool enabled);
    Q_INVOKABLE QVariantMap diagnosticLogInfo() const;
    static void setDiagnosticLoggingCallback(std::function<void(bool)> cb);
    Q_INVOKABLE void restartApplication() const;
    static bool restartRequested();

signals:
    void languageChanged();
    void configFileChanged();
    void demoMediaRevisionChanged();

private:
    static void parseCommandLineOptions(const QList<QCommandLineOption> &options);
    static void scheduleConfigFileChanged(const QString &configPath = QString());
    static void installLanguageTranslators(const QString &transFile);
    static void persistOpenAuxiliaryIds();

private:
    inline static Config *m_config = nullptr;
    inline static QCommandLineParser m_commandLineParser;
    inline static bool m_isAuxiliary = false;
    inline static int m_auxiliaryId = 0;
    inline static bool m_enableLogs = false;
    inline static bool m_isFirstRun = false;
    inline static bool m_isDemoMode = false;
    inline static int m_demoMediaRevision = 0;
    inline static bool m_mockNewVersion = false;
    inline static QString m_mockCurrentVersion;
    inline static bool m_configNotifyPending = false;
    inline static bool m_isShuttingDown = false;
    inline static QList<QProcess*> m_childProcesses;
    inline static QMap<QProcess*, int> m_childIds; // Track active child process IDs
    inline static QQmlEngine *m_engine = nullptr;
    inline static QTranslator *m_fallbackTranslator = nullptr;
    inline static QTranslator *m_translator = nullptr;
    inline static QFileSystemWatcher *m_watcher = nullptr;
    inline static QList<Context*> m_instances;
    inline static QString m_language;
    inline static bool m_dragCursorActive = false;
    inline static std::function<void(bool)> m_diagLogCallback;
};

#endif // CONTEXT_H
