#ifndef REMOTECONTROL_H
#define REMOTECONTROL_H

#include "ipaccesscontrol.h"
#include "remoteauditlog.h"

#include <QHash>
#include <QImage>
#include <QJsonObject>
#include <QObject>
#include <QPointer>
#include <QSet>
#include <QStringList>
#include <QTcpServer>
#include <QVariantList>
#include <QVariantMap>

#ifndef QT_NO_SSL
#include <QSslCertificate>
#include <QSslKey>
#endif

class QLocalServer;
class QLocalSocket;
class QTcpSocket;

// Disabled-by-default LAN-only HTTP/HTTPS web server for controlling KVision from a browser.
//  - Defaults to HTTPS (TLS 1.2+) with an auto-generated self-signed certificate (or custom .crt/.key).
//  - HTTP Digest auth: plaintext password is never stored or transmitted over the network.
//  - Private/loopback networks only; 5 failed attempts block that IP for 60 seconds.
class RemoteControl : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool running READ running NOTIFY runningChanged)
    Q_PROPERTY(bool useHttps READ useHttps NOTIFY runningChanged)
    Q_PROPERTY(bool sslSupported READ sslSupported CONSTANT)
    Q_PROPERTY(QStringList addresses READ addresses NOTIFY runningChanged)
    Q_PROPERTY(QString lastError READ lastError NOTIFY lastErrorChanged)
    Q_PROPERTY(QString certPath READ certPath NOTIFY certInfoChanged)
    Q_PROPERTY(QString certFingerprint READ certFingerprint NOTIFY certInfoChanged)
    Q_PROPERTY(QString defaultStationName READ defaultStationName CONSTANT)
    Q_PROPERTY(QVariantList recentBlockedIps READ recentBlockedIps NOTIFY recentBlockedIpsChanged)
    Q_PROPERTY(int auditLogRetentionDays READ auditLogRetentionDays NOTIFY auditLogChanged)
    Q_PROPERTY(int auditLogCount READ auditLogCount NOTIFY auditLogChanged)
    Q_PROPERTY(QString auditLogPath READ auditLogPath CONSTANT)

public:
    explicit RemoteControl(QObject *parent = nullptr);
    ~RemoteControl() override;

    bool running() const;
    bool useHttps() const { return m_useHttps; }
    bool sslSupported() const;
    QStringList addresses() const;
    QString lastError() const { return m_lastError; }
    QString certPath() const { return m_certPath; }
    QString certFingerprint() const { return m_certFingerprint; }
    QString defaultStationName() const;
    QVariantList recentBlockedIps() const { return m_recentBlockedIps; }

    Q_INVOKABLE QString hashPassword(const QString &username, const QString &password) const;
    static QString computePasswordHash(const QString &username, const QString &password);
    static QString controlPipeName(const QString &configPath = QString());
    static bool generateSelfSignedCert(const QString &certDir,
                                       QString *outCertPath = nullptr,
                                       QString *outFingerprint = nullptr,
                                       QString *outError = nullptr);
    Q_INVOKABLE bool start(int port, const QString &username, const QString &passwordHash,
                           bool useHttps = true,
                           const QString &customCertPath = QString(),
                           const QString &customKeyPath = QString());
    Q_INVOKABLE void stop();
    Q_INVOKABLE void startControlBridge();
    Q_INVOKABLE void shutdownControlBridge();
    Q_INVOKABLE void syncWithConfig();
    Q_INVOKABLE void startAuxiliaryBridge(int auxiliaryId);
    Q_INVOKABLE void broadcastAuxiliaryCommand(const QString &cmdName, int timeoutMs = 400);
    Q_INVOKABLE bool regenerateSelfSignedCert();
    Q_INVOKABLE void setAccessPolicy(bool allowPrivate, bool allowLoopback,
                                     const QString &allowRules, const QString &blockRules);
    Q_INVOKABLE QVariantMap validateIpRules(const QString &rulesText) const;
    Q_INVOKABLE QVariantMap testIpAddress(const QString &ipStr,
                                          bool allowPrivate, bool allowLoopback,
                                          const QString &allowRules, const QString &blockRules) const;
    Q_INVOKABLE void clearRecentBlockedIps();
    Q_INVOKABLE void setAuditLogRetentionDays(int days);
    Q_INVOKABLE QVariantList queryAuditLogs(const QString &category, const QString &searchText, int limit = 300) const;
    Q_INVOKABLE void reloadAuditLogs();
    int auditLogRetentionDays() const { return m_auditLog.retentionDays(); }
    int auditLogCount() const { return m_auditLog.count(); }
    QString auditLogPath() const { return m_auditLog.filePath(); }
    Q_INVOKABLE void setStatus(const QVariantMap &status) { m_status = status; }
    Q_INVOKABLE void setGridStatus(const QVariantMap &grid) { m_gridStatus = grid; }
    Q_INVOKABLE void setStatsStatus(const QVariantMap &stats) { m_statsStatus = stats; }
    Q_INVOKABLE void setConfigImportResult(bool ok) { m_configImportOk = ok; }
    Q_INVOKABLE void addGridSnapshot(int requestId, int cellIndex, const QImage &image,
                                     int maxWidth = 320, int jpegQuality = 62);
    Q_INVOKABLE void finishGridSnapshots(int requestId);

signals:
    void runningChanged();
    void lastErrorChanged();
    void certInfoChanged();
    void recentBlockedIpsChanged();
    void auditLogChanged();
    void remoteConfigChangedByCli();
    void statusRequested();
    void gridRequested();
    void statsRequested();
    void configExportRequested();
    void configImportRequested(const QString &tempFilePath, bool restartAfter);
    void gridSnapshotsRequested(int requestId);
    void commandReceived(const QString &name, const QString &value);

private:
    struct Request {
        QByteArray method;
        QByteArray target;
        QHash<QByteArray, QByteArray> headers;
        QByteArray body;
    };
    struct Nonce {
        qint64 createdMs = 0;
        QSet<QByteArray> usedCounts;
    };
    struct Failures {
        int count = 0;
        qint64 blockedUntilMs = 0;
    };
    enum class Auth { Ok, Missing, Stale, Wrong };

    void setLastError(const QString &err);
    void setCertInfo(const QString &path, const QString &fingerprint);
    QString defaultCertDir() const;
    bool loadTlsMaterials(const QString &customCertPath, const QString &customKeyPath, bool forceRegenerate);
    void onConnection();
    void onReadyRead(QTcpSocket *socket);
    void handle(QTcpSocket *socket, const Request &request);
    void onAuxConnection();
    void handleAuxSocket(QLocalSocket *socket);
    void onControlConnection();
    void handleControlSocket(QLocalSocket *socket);
    QJsonObject buildInstanceInfoJson() const;
    QJsonObject buildRemoteStatusJson() const;
    QJsonObject handleControlConfigure(const QJsonObject &req);
    void forwardToAuxiliary(int auxId, const QByteArray &jsonLine, int timeoutMs,
                            const QPointer<QTcpSocket> &httpSocket, bool expectGridFallback);
    static QString auxPipeName(int auxId);
    bool checkIncomingPeer(const QHostAddress &peer);
    void recordBlockedIp(const QString &ip, const QString &reason);
    void logAudit(const QString &cat, const QString &type, const QString &ip,
                  const QString &user, const QString &action, const QString &detail);
    Auth authenticate(const Request &request, QString *outUser = nullptr);
    QByteArray challenge(bool stale);
    static void respond(QTcpSocket *socket, int code, const QByteArray &type, const QByteArray &body,
                        const QByteArray &extraHeaders = QByteArray());

    QTcpServer *m_server = nullptr;
    QLocalServer *m_auxServer = nullptr;
    QString m_auxPipeName;
    QLocalServer *m_ctlServer = nullptr;
    QString m_ctlPipeName;
    qint64 m_startedAtMs = 0;
    int m_activePort = 0;
    QString m_activeCustomCertPath;
    QString m_activeCustomKeyPath;
    bool m_useHttps = true;
    QString m_username;
    QByteArray m_passwordHash;
    QString m_lastError;
    QString m_certPath;
    QString m_certFingerprint;
    QVariantMap m_status;
    QVariantMap m_gridStatus;
    QVariantMap m_statsStatus;
    QHash<QByteArray, Nonce> m_nonces;
    QHash<QString, Failures> m_failures;
    int m_connections = 0;
    bool m_configImportOk = false;
    IpAccessControl m_ipAccess;
    RemoteAuditLog m_auditLog;
    QVariantList m_recentBlockedIps;
    QHash<QString, qint64> m_blockedLogLastMs;
    QHash<QString, qint64> m_rateLimitAuditLastMs;
    QHash<QString, qint64> m_sessionLastActivityMs;
    QHash<QString, qint64> m_sessionLastLoginLogMs;

    int m_snapshotRequestId = 0;
    bool m_snapshotInFlight = false;
    QVariantMap m_buildingSnapshots;
    QByteArray m_cachedSnapshotsJson;
    qint64 m_lastSnapshotMs = 0;
    QList<QPointer<QTcpSocket>> m_pendingSnapshotSockets;
    QList<QPointer<QLocalSocket>> m_pendingAuxSnapshotSockets;

#ifndef QT_NO_SSL
    QSslCertificate m_sslCert;
    QSslKey m_sslKey;
#endif
};

#endif // REMOTECONTROL_H
