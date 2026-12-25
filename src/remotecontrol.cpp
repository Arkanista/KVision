#include "remotecontrol.h"
#include "context.h"

#include <QBuffer>
#include <QCryptographicHash>
#include <QDateTime>
#include <QDebug>
#include <QDir>
#include <QFile>
#include <QFileDevice>
#include <QFileInfo>
#include <QHostAddress>
#include <QHostInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocalServer>
#include <QLocalSocket>
#include <QNetworkInterface>
#include <QProcess>
#include <QRandomGenerator>
#include <QSettings>
#include <QStandardPaths>
#include <QSysInfo>
#include <QTcpSocket>
#include <QTemporaryFile>
#include <QTimer>
#include <QUrlQuery>
#include <algorithm>
#include <functional>
#include <memory>

#ifndef _WIN32
#include <unistd.h>
#endif

#ifndef QT_NO_SSL
#include <QSslConfiguration>
#include <QSslSocket>
#endif

namespace {
const char kRealm[] = "KVision";
const int kMaxRequestBytes = 16 * 1024;
const int kMaxConfigUploadBytes = 2 * 1024 * 1024;
const int kMaxConnections = 32;
const int kRequestTimeoutMs = 20000;
const int kMaxNonces = 1000;
const qint64 kNonceLifetimeMs = 10 * 60 * 1000;
const int kMaxFailures = 5;
const qint64 kBlockMs = 60 * 1000;

QByteArray md5Hex(const QByteArray &data)
{
    return QCryptographicHash::hash(data, QCryptographicHash::Md5).toHex();
}

bool sameBytes(const QByteArray &a, const QByteArray &b)
{
    if (a.size() != b.size()) {
        return false;
    }
    int diff = 0;
    for (int i = 0; i < a.size(); ++i) {
        diff |= a[i] ^ b[i];
    }
    return diff == 0;
}

QHostAddress normalized(const QHostAddress &address)
{
    bool isIPv4 = false;
    const quint32 ipv4 = address.toIPv4Address(&isIPv4);
    return isIPv4 ? QHostAddress(ipv4) : address;
}

bool isPrivateNetwork(const QHostAddress &address)
{
    static const QList<QPair<QHostAddress, int>> networks = {
        QHostAddress::parseSubnet(QStringLiteral("127.0.0.0/8")),
        QHostAddress::parseSubnet(QStringLiteral("10.0.0.0/8")),
        QHostAddress::parseSubnet(QStringLiteral("172.16.0.0/12")),
        QHostAddress::parseSubnet(QStringLiteral("192.168.0.0/16")),
        QHostAddress::parseSubnet(QStringLiteral("169.254.0.0/16")),
        QHostAddress::parseSubnet(QStringLiteral("::1/128")),
        QHostAddress::parseSubnet(QStringLiteral("fc00::/7")),
        QHostAddress::parseSubnet(QStringLiteral("fe80::/10")),
    };
    QHostAddress plain = address;
    plain.setScopeId(QString());
    return std::any_of(networks.begin(), networks.end(), [&plain](const QPair<QHostAddress, int> &net) {
        return plain.protocol() == net.first.protocol() && plain.isInSubnet(net);
    });
}

QStringList collectLanSanEntries()
{
    QStringList sans;
    sans << QStringLiteral("DNS:localhost") << QStringLiteral("IP:127.0.0.1");
    for (const QHostAddress &address : QNetworkInterface::allAddresses()) {
        if (address.protocol() == QAbstractSocket::IPv4Protocol && !address.isLoopback() && isPrivateNetwork(address)) {
            const QString entry = QStringLiteral("IP:%1").arg(address.toString());
            if (!sans.contains(entry)) {
                sans << entry;
            }
        }
    }
    return sans;
}

int parseWindowParam(const QByteArray &target)
{
    const int qPos = target.indexOf('?');
    if (qPos < 0) {
        return 0;
    }
    const QUrlQuery query(QString::fromUtf8(target.mid(qPos + 1)));
    bool ok = false;
    const int win = query.queryItemValue(QStringLiteral("window")).toInt(&ok);
    return (ok && win > 0) ? win : 0;
}

QByteArray emptyGridPayload()
{
    return QByteArrayLiteral(
        "{\"layoutName\":\"\",\"columns\":1,\"rows\":1,"
        "\"summary\":{\"total\":0,\"active\":0,\"flowing\":0,\"connecting\":0,\"error\":0,\"gpu\":0,\"cpu\":0,\"vramMB\":0},"
        "\"cells\":[]}");
}

QHash<QByteArray, QByteArray> parseDigest(const QByteArray &header)
{
    QHash<QByteArray, QByteArray> fields;
    int i = 0;
    while (i < header.size()) {
        const int eq = header.indexOf('=', i);
        if (eq < 0) {
            break;
        }
        const QByteArray key = header.mid(i, eq - i).trimmed().toLower();
        QByteArray value;
        i = eq + 1;
        if (i < header.size() && header[i] == '"') {
            for (++i; i < header.size() && header[i] != '"'; ++i) {
                if (header[i] == '\\' && i + 1 < header.size()) {
                    ++i;
                }
                value += header[i];
            }
        }
        const int comma = header.indexOf(',', i);
        if (value.isEmpty()) {
            value = header.mid(i, comma < 0 ? -1 : comma - i).trimmed();
            if (value == "\"") {
                value.clear();
            }
        }
        fields.insert(key, value);
        if (comma < 0) {
            break;
        }
        i = comma + 1;
    }
    return fields;
}

#ifndef QT_NO_SSL
class TlsTcpServer : public QTcpServer
{
public:
    explicit TlsTcpServer(QObject *parent = nullptr)
        : QTcpServer(parent)
    {}

    void configureTls(bool enabled, const QSslCertificate &cert, const QSslKey &key)
    {
        m_tlsEnabled = enabled;
        m_cert = cert;
        m_key = key;
    }

    void setPeerFilter(std::function<bool(const QHostAddress &)> filter)
    {
        m_peerFilter = std::move(filter);
    }

protected:
    void incomingConnection(qintptr socketDescriptor) override
    {
        if (!m_tlsEnabled) {
            auto *tcpSocket = new QTcpSocket(this);
            if (!tcpSocket->setSocketDescriptor(socketDescriptor)) {
                delete tcpSocket;
                return;
            }
            if (m_peerFilter && !m_peerFilter(tcpSocket->peerAddress())) {
                tcpSocket->abort();
                delete tcpSocket;
                return;
            }
            addPendingConnection(tcpSocket);
            return;
        }
        auto *sslSocket = new QSslSocket(this);
        if (!sslSocket->setSocketDescriptor(socketDescriptor)) {
            delete sslSocket;
            return;
        }
        // Reject disallowed peers BEFORE spending CPU on TLS handshake!
        if (m_peerFilter && !m_peerFilter(sslSocket->peerAddress())) {
            sslSocket->abort();
            delete sslSocket;
            return;
        }
        sslSocket->setLocalCertificate(m_cert);
        sslSocket->setPrivateKey(m_key);
        sslSocket->setProtocol(QSsl::TlsV1_2OrLater);
        sslSocket->setPeerVerifyMode(QSslSocket::VerifyNone);
        connect(sslSocket, QOverload<const QList<QSslError> &>::of(&QSslSocket::sslErrors),
                sslSocket, [sslSocket](const QList<QSslError> &) {
                    sslSocket->ignoreSslErrors();
                });
        addPendingConnection(sslSocket);
        sslSocket->startServerEncryption();
    }

private:
    bool m_tlsEnabled = false;
    QSslCertificate m_cert;
    QSslKey m_key;
    std::function<bool(const QHostAddress &)> m_peerFilter;
};

QString formatCertFingerprint(const QSslCertificate &cert)
{
    if (cert.isNull()) {
        return QString();
    }
    const QByteArray hex = cert.digest(QCryptographicHash::Sha256).toHex().toUpper();
    QStringList pairs;
    for (int i = 0; i + 1 < hex.size(); i += 2) {
        pairs << QString::fromLatin1(hex.mid(i, 2));
    }
    return pairs.join(QLatin1Char(':'));
}

bool generateSelfSignedWithOpenSsl(const QString &certPath, const QString &keyPath, const QString &sanList)
{
    const QString opensslBin = QStandardPaths::findExecutable(QStringLiteral("openssl"));
    if (opensslBin.isEmpty()) {
        return false;
    }

    auto runReq = [&](bool withSan) -> bool {
        QStringList args;
        args << QStringLiteral("req")
             << QStringLiteral("-x509")
             << QStringLiteral("-newkey") << QStringLiteral("rsa:2048")
             << QStringLiteral("-nodes")
             << QStringLiteral("-sha256")
             << QStringLiteral("-days") << QStringLiteral("3650")
             << QStringLiteral("-keyout") << QDir::toNativeSeparators(keyPath)
             << QStringLiteral("-out") << QDir::toNativeSeparators(certPath)
             << QStringLiteral("-subj") << QStringLiteral("/CN=KVision Remote Control");
        if (withSan && !sanList.isEmpty()) {
            args << QStringLiteral("-addext") << QStringLiteral("subjectAltName=%1").arg(sanList);
        }
        QProcess proc;
        proc.start(opensslBin, args);
        if (!proc.waitForFinished(15000)) {
            proc.kill();
            return false;
        }
        return proc.exitStatus() == QProcess::NormalExit && proc.exitCode() == 0
               && QFileInfo::exists(certPath) && QFileInfo::exists(keyPath);
    };

    if (runReq(true)) {
        return true;
    }
    return runReq(false);
}

#ifdef Q_OS_WIN
bool generateSelfSignedWithPowerShell(const QString &certPath, const QString &keyPath)
{
    const QString psBin = QStandardPaths::findExecutable(QStringLiteral("powershell"));
    if (psBin.isEmpty()) {
        return false;
    }
    const QString nativeCert = QDir::toNativeSeparators(certPath).replace(QLatin1Char('\''), QStringLiteral("''"));
    const QString nativeKey = QDir::toNativeSeparators(keyPath).replace(QLatin1Char('\''), QStringLiteral("''"));
    const QString script = QStringLiteral(
        "$rsa = [System.Security.Cryptography.RSA]::Create(2048);"
        "$req = [System.Security.Cryptography.X509Certificates.CertificateRequest]::new('CN=KVision Remote Control', $rsa, [System.Security.Cryptography.HashAlgorithmName]::SHA256, [System.Security.Cryptography.RSASignaturePadding]::Pkcs1);"
        "$cert = $req.CreateSelfSigned([DateTimeOffset]::UtcNow.AddDays(-1), [DateTimeOffset]::UtcNow.AddYears(10));"
        "$certPem = \"-----BEGIN CERTIFICATE-----`n\" + [Convert]::ToBase64String($cert.RawData, 'InsertLineBreaks') + \"`n-----END CERTIFICATE-----`n\";"
        "$keyBytes = $rsa.ExportRSAPrivateKey();"
        "$keyPem = \"-----BEGIN RSA PRIVATE KEY-----`n\" + [Convert]::ToBase64String($keyBytes, 'InsertLineBreaks') + \"`n-----END RSA PRIVATE KEY-----`n\";"
        "[IO.File]::WriteAllText('%1', $certPem);"
        "[IO.File]::WriteAllText('%2', $keyPem);"
    ).arg(nativeCert, nativeKey);

    QProcess proc;
    proc.start(psBin, QStringList() << QStringLiteral("-NoProfile") << QStringLiteral("-NonInteractive") << QStringLiteral("-Command") << script);
    if (!proc.waitForFinished(15000)) {
        proc.kill();
        return false;
    }
    return proc.exitStatus() == QProcess::NormalExit && proc.exitCode() == 0
           && QFileInfo::exists(certPath) && QFileInfo::exists(keyPath);
}
#endif

bool readCertAndKey(const QString &certPath, const QString &keyPath, QSslCertificate &outCert, QSslKey &outKey, QString &outErr)
{
    QFile cf(certPath);
    if (!cf.open(QIODevice::ReadOnly)) {
        outErr = QStringLiteral("Cannot open certificate file: %1").arg(certPath);
        return false;
    }
    const QSslCertificate cert(cf.readAll(), QSsl::Pem);
    cf.close();
    if (cert.isNull()) {
        outErr = QStringLiteral("Invalid PEM certificate file: %1").arg(certPath);
        return false;
    }

    QFile kf(keyPath);
    if (!kf.open(QIODevice::ReadOnly)) {
        outErr = QStringLiteral("Cannot open private key file: %1").arg(keyPath);
        return false;
    }
    const QByteArray keyData = kf.readAll();
    kf.close();

    QSslKey key(keyData, QSsl::Rsa, QSsl::Pem, QSsl::PrivateKey);
    if (key.isNull()) {
        key = QSslKey(keyData, QSsl::Ec, QSsl::Pem, QSsl::PrivateKey);
    }
    if (key.isNull()) {
        outErr = QStringLiteral("Invalid PEM private key file: %1").arg(keyPath);
        return false;
    }

    outCert = cert;
    outKey = key;
    return true;
}
#endif
}

RemoteControl::RemoteControl(QObject *parent)
    : QObject(parent)
{
#ifndef QT_NO_SSL
    auto *tlsServer = new TlsTcpServer(this);
    tlsServer->setPeerFilter([this](const QHostAddress &peer) { return checkIncomingPeer(peer); });
    m_server = tlsServer;
#else
    m_server = new QTcpServer(this);
#endif
    m_ipAccess.configure(true, true, QString(), QString());
    m_auditLog.setFilePath(QDir(defaultCertDir()).filePath(QStringLiteral("remote_audit.jsonl")));
    m_auditLog.setRetentionDays(RemoteAuditLog::kDefaultRetentionDays);
    if (!Context::isAuxiliary()) {
        m_auditLog.loadAndPrune();
        auto *pruneTimer = new QTimer(this);
        pruneTimer->setInterval(6 * 60 * 60 * 1000);
        connect(pruneTimer, &QTimer::timeout, this, [this]() {
            const int before = m_auditLog.count();
            m_auditLog.loadAndPrune();
            if (m_auditLog.count() != before) {
                emit auditLogChanged();
            }
        });
        pruneTimer->start();
    }
    connect(m_server, &QTcpServer::newConnection, this, &RemoteControl::onConnection);

#ifndef QT_NO_SSL
    const QString defaultCert = QDir(defaultCertDir()).filePath(QStringLiteral("remote_cert.pem"));
    const QString defaultKey = QDir(defaultCertDir()).filePath(QStringLiteral("remote_key.pem"));
    if (QFileInfo::exists(defaultCert) && QFileInfo::exists(defaultKey)) {
        QSslCertificate c;
        QSslKey k;
        QString err;
        if (readCertAndKey(defaultCert, defaultKey, c, k, err)) {
            m_certPath = defaultCert;
            m_certFingerprint = formatCertFingerprint(c);
        }
    }
#endif
}

RemoteControl::~RemoteControl()
{
    stop();
}

bool RemoteControl::running() const
{
    return m_server && m_server->isListening();
}

bool RemoteControl::sslSupported() const
{
#ifndef QT_NO_SSL
    return QSslSocket::supportsSsl();
#else
    return false;
#endif
}

QString RemoteControl::defaultStationName() const
{
    QString name = QSysInfo::machineHostName().trimmed();
    if (name.isEmpty()) {
        name = QHostInfo::localHostName().trimmed();
    }
    return name.isEmpty() ? QStringLiteral("KVision") : name;
}

void RemoteControl::setAccessPolicy(bool allowPrivate, bool allowLoopback,
                                    const QString &allowRules, const QString &blockRules)
{
    m_ipAccess.configure(allowPrivate, allowLoopback, allowRules, blockRules);
    qInfo().noquote() << "[Remote] Updated IP access policy:"
                      << "private=" << allowPrivate
                      << "loopback=" << allowLoopback
                      << "allowCount=" << IpAccessControl::parseRules(allowRules).count
                      << "blockCount=" << IpAccessControl::parseRules(blockRules).count;
}

QVariantMap RemoteControl::validateIpRules(const QString &rulesText) const
{
    const auto res = IpAccessControl::parseRules(rulesText);
    return {
        { QStringLiteral("valid"), res.valid },
        { QStringLiteral("count"), res.count },
        { QStringLiteral("invalidLines"), res.invalidLines },
        { QStringLiteral("hasPublicOrWildcard"), res.hasPublicOrWildcard }
    };
}

QVariantMap RemoteControl::testIpAddress(const QString &ipStr,
                                         bool allowPrivate, bool allowLoopback,
                                         const QString &allowRules, const QString &blockRules) const
{
    const QHostAddress addr(ipStr.trimmed());
    if (ipStr.trimmed().isEmpty() || addr.isNull()) {
        return {
            { QStringLiteral("valid"), false },
            { QStringLiteral("allowed"), false },
            { QStringLiteral("reason"), QStringLiteral("invalid") },
            { QStringLiteral("matchedRule"), QString() }
        };
    }
    IpAccessControl temp;
    temp.configure(allowPrivate, allowLoopback, allowRules, blockRules);
    const auto eval = temp.evaluate(addr);
    return {
        { QStringLiteral("valid"), true },
        { QStringLiteral("allowed"), eval.allowed },
        { QStringLiteral("reason"), eval.reason },
        { QStringLiteral("matchedRule"), eval.matchedRule }
    };
}

void RemoteControl::clearRecentBlockedIps()
{
    if (!m_recentBlockedIps.isEmpty()) {
        m_recentBlockedIps.clear();
        emit recentBlockedIpsChanged();
    }
}

void RemoteControl::setAuditLogRetentionDays(int days)
{
    const int prevDays = m_auditLog.retentionDays();
    const int prevCount = m_auditLog.count();
    m_auditLog.setRetentionDays(days);
    if (m_auditLog.retentionDays() != prevDays || m_auditLog.count() != prevCount) {
        emit auditLogChanged();
    }
}

QVariantList RemoteControl::queryAuditLogs(const QString &category, const QString &searchText, int limit) const
{
    return m_auditLog.query(category, searchText, limit);
}

void RemoteControl::reloadAuditLogs()
{
    if (!Context::isAuxiliary()) {
        m_auditLog.loadAndPrune();
        emit auditLogChanged();
    }
}

void RemoteControl::logAudit(const QString &cat, const QString &type, const QString &ip,
                             const QString &user, const QString &action, const QString &detail)
{
    if (Context::isAuxiliary()) {
        return;
    }
    m_auditLog.append(cat, type, ip, user, action, detail);
    emit auditLogChanged();
}

bool RemoteControl::checkIncomingPeer(const QHostAddress &peer)
{
    const auto eval = m_ipAccess.evaluate(peer);
    if (eval.allowed) {
        return true;
    }
    const QString ip = IpAccessControl::normalizeAddress(peer).toString();
    recordBlockedIp(ip.isEmpty() ? peer.toString() : ip, eval.reason);
    return false;
}

void RemoteControl::recordBlockedIp(const QString &ip, const QString &reason)
{
    const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    const qint64 lastLog = m_blockedLogLastMs.value(ip, 0);
    if (nowMs - lastLog >= 60 * 1000) {
        m_blockedLogLastMs.insert(ip, nowMs);
        qWarning().noquote() << "[Remote] Blocked connection from" << ip << "(" << reason << ")";
        logAudit(QStringLiteral("blocked"), QStringLiteral("ip_blocked"), ip, QString(),
                 QStringLiteral("acl-deny"), reason);
    }

    QVariantList updated;
    updated.append(QVariantMap{
        { QStringLiteral("ip"), ip },
        { QStringLiteral("reason"), reason },
        { QStringLiteral("time"), QDateTime::currentDateTime().toString(QStringLiteral("HH:mm:ss")) }
    });
    for (const QVariant &entry : m_recentBlockedIps) {
        if (updated.size() >= 10) {
            break;
        }
        const QVariantMap map = entry.toMap();
        if (map.value(QStringLiteral("ip")).toString() != ip) {
            updated.append(map);
        }
    }
    m_recentBlockedIps = updated;
    emit recentBlockedIpsChanged();
}

void RemoteControl::setLastError(const QString &err)
{
    if (m_lastError != err) {
        m_lastError = err;
        emit lastErrorChanged();
    }
}

void RemoteControl::setCertInfo(const QString &path, const QString &fingerprint)
{
    if (m_certPath != path || m_certFingerprint != fingerprint) {
        m_certPath = path;
        m_certFingerprint = fingerprint;
        emit certInfoChanged();
    }
}

QString RemoteControl::defaultCertDir() const
{
    QString dir;
    if (Context::config()) {
        dir = QFileInfo(Context::config()->fileName()).absolutePath();
    }
    if (dir.isEmpty()) {
        dir = QStandardPaths::writableLocation(QStandardPaths::AppConfigLocation);
    }
    QDir().mkpath(dir);
    return dir;
}

bool RemoteControl::loadTlsMaterials(const QString &customCertPath, const QString &customKeyPath, bool forceRegenerate)
{
#ifdef QT_NO_SSL
    Q_UNUSED(customCertPath);
    Q_UNUSED(customKeyPath);
    Q_UNUSED(forceRegenerate);
    setLastError(QStringLiteral("Qt was built without SSL/TLS support."));
    return false;
#else
    if (!QSslSocket::supportsSsl()) {
        setLastError(QStringLiteral("OpenSSL / TLS support is unavailable on this system."));
        return false;
    }

    QString certPath = customCertPath.trimmed();
    QString keyPath = customKeyPath.trimmed();
    const bool usingCustom = !certPath.isEmpty() || !keyPath.isEmpty();

    if (usingCustom) {
        if (certPath.isEmpty() || keyPath.isEmpty()) {
            setLastError(QStringLiteral("Provide both custom certificate (.crt/.pem) and private key (.key/.pem) paths."));
            return false;
        }
    } else {
        const QString dir = defaultCertDir();
        certPath = QDir(dir).filePath(QStringLiteral("remote_cert.pem"));
        keyPath = QDir(dir).filePath(QStringLiteral("remote_key.pem"));

        if (forceRegenerate || !QFileInfo::exists(certPath) || !QFileInfo::exists(keyPath)) {
            QFile::remove(certPath);
            QFile::remove(keyPath);
            const QString sans = collectLanSanEntries().join(QLatin1Char(','));
            bool generated = generateSelfSignedWithOpenSsl(certPath, keyPath, sans);
#ifdef Q_OS_WIN
            if (!generated) {
                generated = generateSelfSignedWithPowerShell(certPath, keyPath);
            }
#endif
            if (!generated) {
                setLastError(QStringLiteral("Failed to generate self-signed TLS certificate (install OpenSSL or provide custom cert/key)."));
                return false;
            }
            QFile::setPermissions(keyPath, QFileDevice::ReadOwner | QFileDevice::WriteOwner);
        }
    }

    QSslCertificate cert;
    QSslKey key;
    QString err;
    if (!readCertAndKey(certPath, keyPath, cert, key, err)) {
        setLastError(err);
        return false;
    }

    m_sslCert = cert;
    m_sslKey = key;
    setCertInfo(certPath, formatCertFingerprint(cert));
    return true;
#endif
}

bool RemoteControl::regenerateSelfSignedCert()
{
#ifndef QT_NO_SSL
    if (loadTlsMaterials(QString(), QString(), true)) {
        setLastError(QString());
        qInfo().noquote() << "[Remote] Generated new self-signed TLS certificate:" << m_certPath;
        return true;
    }
    return false;
#else
    return false;
#endif
}

QStringList RemoteControl::addresses() const
{
    QStringList result;
    if (running()) {
        const QString scheme = m_useHttps ? QStringLiteral("https") : QStringLiteral("http");
        const quint16 port = m_server->serverPort();
        for (const QHostAddress &address : QNetworkInterface::allAddresses()) {
            if (address.protocol() == QAbstractSocket::IPv4Protocol && !address.isLoopback() && isPrivateNetwork(address)) {
                result << QStringLiteral("%1://%2:%3").arg(scheme, address.toString()).arg(port);
            }
        }
        if (result.isEmpty()) {
            result << QStringLiteral("%1://127.0.0.1:%2").arg(scheme).arg(port);
        }
    }
    return result;
}

QString RemoteControl::hashPassword(const QString &username, const QString &password) const
{
    return QString::fromLatin1(md5Hex(username.toUtf8() + ':' + kRealm + ':' + password.toUtf8()));
}

bool RemoteControl::start(int port, const QString &username, const QString &passwordHash,
                          bool useHttps, const QString &customCertPath, const QString &customKeyPath)
{
    stop();
    if (username.isEmpty() || passwordHash.size() != 32 || port < 1024 || port > 65535) {
        setLastError(QStringLiteral("Invalid username, password, or port (1024-65535)."));
        return false;
    }

    if (useHttps) {
        if (!loadTlsMaterials(customCertPath, customKeyPath, false)) {
            return false;
        }
#ifndef QT_NO_SSL
        static_cast<TlsTcpServer *>(m_server)->configureTls(true, m_sslCert, m_sslKey);
#endif
    } else {
#ifndef QT_NO_SSL
        static_cast<TlsTcpServer *>(m_server)->configureTls(false, QSslCertificate(), QSslKey());
#endif
    }

    m_useHttps = useHttps;
    m_username = username;
    m_passwordHash = passwordHash.toLatin1();

    if (!m_server->listen(QHostAddress::Any, static_cast<quint16>(port))) {
        const QString err = m_server->errorString();
        setLastError(err);
        qWarning() << "[Remote] Could not listen on port" << port << err;
        return false;
    }
    setLastError(QString());
    qInfo().noquote() << "[Remote] Listening on port" << port << (m_useHttps ? "(HTTPS)" : "(HTTP)");
    logAudit(QStringLiteral("system"), QStringLiteral("server_start"), QStringLiteral("local"),
             m_username, QStringLiteral("start"),
             QStringLiteral("port=%1 %2").arg(port).arg(m_useHttps ? QStringLiteral("HTTPS") : QStringLiteral("HTTP")));
    emit runningChanged();
    return true;
}

void RemoteControl::stop()
{
    m_pendingAuxSnapshotSockets.clear();
    if (m_auxServer) {
        m_auxServer->close();
        delete m_auxServer;
        m_auxServer = nullptr;
    }
    if (!m_auxPipeName.isEmpty()) {
        QLocalServer::removeServer(m_auxPipeName);
        m_auxPipeName.clear();
    }
    if (!running()) {
        return;
    }
    m_pendingSnapshotSockets.clear();
    m_buildingSnapshots.clear();
    m_cachedSnapshotsJson.clear();
    m_lastSnapshotMs = 0;
    m_snapshotInFlight = false;
    m_server->close();
    m_nonces.clear();
    m_failures.clear();
    m_sessionLastActivityMs.clear();
    m_sessionLastLoginLogMs.clear();
    qInfo() << "[Remote] Stopped";
    logAudit(QStringLiteral("system"), QStringLiteral("server_stop"), QStringLiteral("local"),
             m_username, QStringLiteral("stop"), QStringLiteral("stopped"));
    emit runningChanged();
}

QString RemoteControl::auxPipeName(int auxId)
{
    QString userKey;
#ifdef _WIN32
    userKey = qEnvironmentVariable("USERNAME");
    if (userKey.isEmpty()) {
        userKey = QStringLiteral("winuser");
    }
#else
    userKey = QString::number(static_cast<unsigned long>(::getuid()));
#endif
    const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
    const QString canonical = userKey + QLatin1Char('|') + QDir::cleanPath(cfgPath);
    const QByteArray hash = QCryptographicHash::hash(canonical.toUtf8(), QCryptographicHash::Sha256).toHex().left(16);
    return QStringLiteral("kvision-aux-%1-%2").arg(QString::fromLatin1(hash)).arg(auxId);
}

void RemoteControl::startAuxiliaryBridge(int auxiliaryId)
{
    if (auxiliaryId <= 0) {
        return;
    }
    if (m_auxServer) {
        m_auxServer->close();
        delete m_auxServer;
        m_auxServer = nullptr;
    }
    if (!m_auxPipeName.isEmpty()) {
        QLocalServer::removeServer(m_auxPipeName);
    }
    m_auxPipeName = auxPipeName(auxiliaryId);
    m_auxServer = new QLocalServer(this);
    m_auxServer->setSocketOptions(QLocalServer::UserAccessOption);
    QLocalServer::removeServer(m_auxPipeName);
    if (!m_auxServer->listen(m_auxPipeName)) {
        qWarning().noquote() << "[Remote] Failed to start aux IPC bridge" << m_auxPipeName << ":" << m_auxServer->errorString();
        delete m_auxServer;
        m_auxServer = nullptr;
        m_auxPipeName.clear();
        return;
    }
    connect(m_auxServer, &QLocalServer::newConnection, this, &RemoteControl::onAuxConnection);
    qInfo().noquote() << "[Remote] Aux IPC bridge listening on" << m_auxPipeName;
}

void RemoteControl::onAuxConnection()
{
    if (!m_auxServer) {
        return;
    }
    while (QLocalSocket *socket = m_auxServer->nextPendingConnection()) {
        handleAuxSocket(socket);
    }
}

void RemoteControl::handleAuxSocket(QLocalSocket *socket)
{
    connect(socket, &QLocalSocket::disconnected, socket, &QObject::deleteLater);
    auto buf = std::make_shared<QByteArray>();
    auto handled = std::make_shared<bool>(false);
    auto *timer = new QTimer(socket);
    timer->setSingleShot(true);
    connect(timer, &QTimer::timeout, socket, [socket, handled]() {
        if (!*handled) {
            *handled = true;
            socket->abort();
        }
    });
    timer->start(10000);

    connect(socket, &QLocalSocket::readyRead, this, [this, socket, buf, handled, timer]() {
        if (*handled) {
            return;
        }
        buf->append(socket->readAll());
        if (buf->size() > 4096) {
            *handled = true;
            timer->stop();
            socket->abort();
            return;
        }
        const int nl = buf->indexOf('\n');
        if (nl < 0) {
            return;
        }
        *handled = true;
        timer->stop();
        const QJsonObject req = QJsonDocument::fromJson(buf->left(nl)).object();
        const QString cmd = req.value(QStringLiteral("cmd")).toString();
        if (cmd == QLatin1String("grid")) {
            emit gridRequested();
            const QByteArray body = QJsonDocument(QJsonObject::fromVariantMap(m_gridStatus)).toJson(QJsonDocument::Compact);
            socket->write(body + '\n');
            socket->flush();
            socket->disconnectFromServer();
        } else if (cmd == QLatin1String("snapshots")) {
            const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
            if (!m_cachedSnapshotsJson.isEmpty() && (nowMs - m_lastSnapshotMs) < 1500) {
                socket->write(m_cachedSnapshotsJson + '\n');
                socket->flush();
                socket->disconnectFromServer();
                return;
            }
            m_pendingAuxSnapshotSockets.append(QPointer<QLocalSocket>(socket));
            if (!m_snapshotInFlight) {
                m_snapshotInFlight = true;
                m_buildingSnapshots.clear();
                const int reqId = ++m_snapshotRequestId;
                QTimer::singleShot(4000, this, [this, reqId]() { finishGridSnapshots(reqId); });
                emit gridSnapshotsRequested(reqId);
            }
        } else if (cmd == QLatin1String("layout")) {
            const int idx = req.value(QStringLiteral("index")).toInt(-1);
            emit commandReceived(QStringLiteral("layout"), QString::number(idx));
            socket->write("{\"ok\":true}\n");
            socket->flush();
            socket->disconnectFromServer();
        } else if (cmd == QLatin1String("fullscreen")) {
            const bool on = req.value(QStringLiteral("on")).toBool();
            emit commandReceived(QStringLiteral("fullscreen"), on ? QStringLiteral("on") : QStringLiteral("off"));
            socket->write("{\"ok\":true}\n");
            socket->flush();
            socket->disconnectFromServer();
        } else {
            socket->write("{\"ok\":false,\"error\":\"unknown_cmd\"}\n");
            socket->flush();
            socket->disconnectFromServer();
        }
    });
}

void RemoteControl::forwardToAuxiliary(int auxId, const QByteArray &jsonLine, int timeoutMs,
                                       const QPointer<QTcpSocket> &httpSocket, bool expectGridFallback)
{
    auto *ipc = new QLocalSocket(this);
    auto *timer = new QTimer(ipc);
    timer->setSingleShot(true);
    auto buf = std::make_shared<QByteArray>();
    auto done = std::make_shared<bool>(false);

    auto finish = [ipc, timer, httpSocket, done](int code, const QByteArray &body) {
        if (*done) {
            return;
        }
        *done = true;
        timer->stop();
        if (httpSocket && httpSocket->state() == QAbstractSocket::ConnectedState
            && !httpSocket->property("answered").toBool()) {
            respond(httpSocket.data(), code, "application/json", body);
        }
        ipc->abort();
        ipc->deleteLater();
    };

    auto fail = [finish, expectGridFallback]() {
        if (expectGridFallback) {
            finish(200, emptyGridPayload());
        } else {
            finish(503, "{\"ok\":false,\"error\":\"aux_unreachable\"}");
        }
    };

    connect(timer, &QTimer::timeout, ipc, fail);
    connect(ipc, &QLocalSocket::connected, ipc, [ipc, jsonLine]() {
        ipc->write(jsonLine);
        ipc->flush();
    });
    connect(ipc, &QLocalSocket::readyRead, ipc, [ipc, buf, finish, done]() {
        if (*done) {
            return;
        }
        buf->append(ipc->readAll());
        if (buf->size() > 8 * 1024 * 1024) {
            finish(500, "{\"ok\":false,\"error\":\"response_too_large\"}");
            return;
        }
        const int nl = buf->indexOf('\n');
        if (nl >= 0) {
            finish(200, buf->left(nl));
        }
    });
    connect(ipc, &QLocalSocket::disconnected, ipc, [buf, finish, fail, done]() {
        if (*done) {
            return;
        }
        const QByteArray trimmed = buf->trimmed();
        if (!trimmed.isEmpty()) {
            finish(200, trimmed);
        } else {
            fail();
        }
    });
#if QT_VERSION >= QT_VERSION_CHECK(5, 15, 0)
    connect(ipc, &QLocalSocket::errorOccurred, ipc,
            [fail](QLocalSocket::LocalSocketError) { fail(); });
#else
    connect(ipc, QOverload<QLocalSocket::LocalSocketError>::of(&QLocalSocket::error), ipc,
            [fail](QLocalSocket::LocalSocketError) { fail(); });
#endif

    timer->start(timeoutMs);
    ipc->connectToServer(auxPipeName(auxId));
}

void RemoteControl::addGridSnapshot(int requestId, int cellIndex, const QImage &image)
{
    if (!m_snapshotInFlight || requestId != m_snapshotRequestId || image.isNull()) {
        return;
    }
    QImage scaled = (image.width() > 320) ? image.scaledToWidth(320, Qt::SmoothTransformation) : image;
    QByteArray jpegBytes;
    QBuffer buf(&jpegBytes);
    if (!buf.open(QIODevice::WriteOnly)) {
        return;
    }
    if (!scaled.save(&buf, "JPEG", 62)) {
        return;
    }
    m_buildingSnapshots.insert(QString::number(cellIndex),
                               QStringLiteral("data:image/jpeg;base64,") + QString::fromLatin1(jpegBytes.toBase64()));
}

void RemoteControl::finishGridSnapshots(int requestId)
{
    if (!m_snapshotInFlight || requestId != m_snapshotRequestId) {
        return;
    }
    const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    QJsonObject payload;
    payload.insert(QStringLiteral("ok"), true);
    payload.insert(QStringLiteral("capturedAt"), nowMs);
    payload.insert(QStringLiteral("frames"), QJsonObject::fromVariantMap(m_buildingSnapshots));
    m_cachedSnapshotsJson = QJsonDocument(payload).toJson(QJsonDocument::Compact);
    m_lastSnapshotMs = nowMs;
    m_snapshotInFlight = false;
    m_buildingSnapshots.clear();

    const QList<QPointer<QTcpSocket>> sockets = m_pendingSnapshotSockets;
    m_pendingSnapshotSockets.clear();
    for (const QPointer<QTcpSocket> &sock : sockets) {
        if (sock && sock->state() == QAbstractSocket::ConnectedState && !sock->property("answered").toBool()) {
            respond(sock.data(), 200, "application/json", m_cachedSnapshotsJson);
        }
    }

    const QList<QPointer<QLocalSocket>> auxSockets = m_pendingAuxSnapshotSockets;
    m_pendingAuxSnapshotSockets.clear();
    for (const QPointer<QLocalSocket> &auxSock : auxSockets) {
        if (auxSock && auxSock->state() == QLocalSocket::ConnectedState) {
            auxSock->write(m_cachedSnapshotsJson + '\n');
            auxSock->flush();
            auxSock->disconnectFromServer();
        }
    }
}

void RemoteControl::onConnection()
{
    while (QTcpSocket *socket = m_server->nextPendingConnection()) {
        if (m_connections >= kMaxConnections || !checkIncomingPeer(socket->peerAddress())) {
            socket->abort();
            socket->deleteLater();
            continue;
        }
        ++m_connections;
        connect(socket, &QObject::destroyed, this, [this]() { --m_connections; });
        connect(socket, &QTcpSocket::disconnected, socket, &QObject::deleteLater);
        connect(socket, &QTcpSocket::readyRead, this, [this, socket]() { onReadyRead(socket); });
        QTimer::singleShot(kRequestTimeoutMs, socket, [socket]() {
            socket->abort();
            socket->deleteLater();
        });
    }
}

void RemoteControl::onReadyRead(QTcpSocket *socket)
{
    if (socket->property("answered").toBool()) {
        socket->readAll();
        return;
    }
    const QByteArray data = socket->peek(kMaxRequestBytes + 1);
    const int headerEnd = data.indexOf("\r\n\r\n");
    if (headerEnd < 0) {
        if (data.size() > kMaxRequestBytes) {
            respond(socket, 413, "text/plain", "Request too large");
        }
        return;
    }

    Request request;
    const QList<QByteArray> lines = data.left(headerEnd).split('\n');
    const QList<QByteArray> first = lines.first().trimmed().split(' ');
    if (first.size() != 3) {
        respond(socket, 400, "text/plain", "Bad request");
        return;
    }
    request.method = first[0];
    request.target = first[1];
    for (int i = 1; i < lines.size(); ++i) {
        const int colon = lines[i].indexOf(':');
        if (colon > 0) {
            request.headers.insert(lines[i].left(colon).trimmed().toLower(), lines[i].mid(colon + 1).trimmed());
        }
    }
    bool validLength = true;
    const QByteArray lengthHeader = request.headers.value("content-length", "0");
    const int length = lengthHeader.toInt(&validLength);
    const int maxBody = (request.method == "POST" && request.target == "/api/config/import")
                        ? kMaxConfigUploadBytes
                        : kMaxRequestBytes;
    if (!validLength || length < 0 || length > maxBody) {
        respond(socket, 413, "text/plain", "Request too large");
        return;
    }
    if (socket->bytesAvailable() < headerEnd + 4 + length) {
        return;
    }
    const QByteArray full = socket->read(headerEnd + 4 + length);
    request.body = full.mid(headerEnd + 4, length);
    handle(socket, request);
}

void RemoteControl::handle(QTcpSocket *socket, const Request &request)
{
    const qint64 now = QDateTime::currentMSecsSinceEpoch();
    const QString peer = normalized(socket->peerAddress()).toString();
    if (m_failures.value(peer).blockedUntilMs > now) {
        if (now - m_rateLimitAuditLastMs.value(peer, 0) >= 60 * 1000) {
            m_rateLimitAuditLastMs.insert(peer, now);
            logAudit(QStringLiteral("auth"), QStringLiteral("login_locked"), peer, QString(),
                     QStringLiteral("rate-limit"), QStringLiteral("429 Too Many Requests"));
        }
        respond(socket, 429, "text/plain", "Too many wrong passwords. Try again in a minute.");
        return;
    }

    const int qPos = request.target.indexOf('?');
    const QByteArray cleanPath = qPos >= 0 ? request.target.left(qPos) : request.target;
    if (request.method == "GET" && (cleanPath == "/favicon.ico" || cleanPath == "/icon.png")) {
        const bool isIco = (cleanPath == "/favicon.ico");
        QFile iconFile(isIco ? QStringLiteral(":/images/kvision.ico") : QStringLiteral(":/images/128.png"));
        if (!iconFile.open(QIODevice::ReadOnly)) {
            respond(socket, 404, "text/plain", "Icon not found");
            return;
        }
        respond(socket, 200, isIco ? "image/x-icon" : "image/png", iconFile.readAll());
        return;
    }

    QString authUser;
    switch (authenticate(request, &authUser)) {
    case Auth::Ok: {
        m_failures.remove(peer);
        const QString sessionKey = peer + QLatin1Char('|') + authUser;
        const qint64 lastAct = m_sessionLastActivityMs.value(sessionKey, 0);
        const qint64 lastLoginLog = m_sessionLastLoginLogMs.value(sessionKey, 0);
        const bool isNewOrIdle = (lastAct == 0) || ((now - lastAct) > 15 * 60 * 1000);
        const bool isPageLoad = (request.method == "GET" && request.target == "/" && (now - lastLoginLog) > 60 * 1000);
        if (isNewOrIdle || isPageLoad) {
            m_sessionLastLoginLogMs.insert(sessionKey, now);
            logAudit(QStringLiteral("auth"), QStringLiteral("login_ok"), peer, authUser,
                     QStringLiteral("login"),
                     m_useHttps ? QStringLiteral("HTTPS session") : QStringLiteral("HTTP session"));
        }
        m_sessionLastActivityMs.insert(sessionKey, now);
        break;
    }
    case Auth::Wrong: {
        Failures &failures = m_failures[peer];
        if (++failures.count >= kMaxFailures) {
            failures.count = 0;
            failures.blockedUntilMs = now + kBlockMs;
            qWarning().noquote() << "[Remote]" << peer << "blocked for 60s after" << kMaxFailures << "wrong passwords";
            logAudit(QStringLiteral("auth"), QStringLiteral("login_locked"), peer, authUser,
                     QStringLiteral("login"),
                     QStringLiteral("Locked 60s after %1 failed attempts").arg(kMaxFailures));
        } else {
            logAudit(QStringLiteral("auth"), QStringLiteral("login_fail"), peer, authUser,
                     QStringLiteral("login"), QStringLiteral("Invalid credentials"));
        }
        respond(socket, 401, "text/plain", "Sign-in required", challenge(false));
        return;
    }
    case Auth::Stale:
        respond(socket, 401, "text/plain", "Sign-in required", challenge(true));
        return;
    case Auth::Missing:
        respond(socket, 401, "text/plain", "Sign-in required", challenge(false));
        return;
    }

    if (request.method == "GET" && request.target == "/") {
        QFile page(QStringLiteral(":/src/remote.html"));
        if (!page.open(QIODevice::ReadOnly)) {
            respond(socket, 500, "text/plain", "Missing remote UI asset");
            return;
        }
        respond(socket, 200, "text/html; charset=utf-8", page.readAll());
    } else if (request.method == "GET" && request.target == "/api/status") {
        emit statusRequested();
        respond(socket, 200, "application/json",
                QJsonDocument(QJsonObject::fromVariantMap(m_status)).toJson(QJsonDocument::Compact));
    } else if (request.method == "GET" && cleanPath == "/api/grid") {
        const int winId = parseWindowParam(request.target);
        if (winId > 0) {
            forwardToAuxiliary(winId, "{\"cmd\":\"grid\"}\n", 3000, QPointer<QTcpSocket>(socket), true);
            return;
        }
        emit gridRequested();
        respond(socket, 200, "application/json",
                QJsonDocument(QJsonObject::fromVariantMap(m_gridStatus)).toJson(QJsonDocument::Compact));
    } else if (request.method == "GET" && request.target == "/api/stats") {
        emit statsRequested();
        respond(socket, 200, "application/json",
                QJsonDocument(QJsonObject::fromVariantMap(m_statsStatus)).toJson(QJsonDocument::Compact));
    } else if (request.method == "GET" && request.target == "/api/config/export") {
        emit configExportRequested();
        logAudit(QStringLiteral("action"), QStringLiteral("config_export"), peer, authUser,
                 QStringLiteral("config-export"), QStringLiteral("KVision.conf"));
        const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
        QFile cfgFile(cfgPath);
        if (!cfgFile.open(QIODevice::ReadOnly)) {
            respond(socket, 500, "text/plain", "Could not read configuration file");
            return;
        }
        respond(socket, 200, "text/plain; charset=utf-8", cfgFile.readAll(),
                "Content-Disposition: attachment; filename=\"KVision.conf\"\r\n");
    } else if (request.method == "POST" && request.target == "/api/config/import") {
        if (request.headers.value("x-kvision") != "1") {
            respond(socket, 403, "text/plain", "Forbidden");
            return;
        }
        if (request.body.trimmed().isEmpty()) {
            respond(socket, 400, "application/json", "{\"ok\":false,\"error\":\"empty\"}");
            return;
        }
        QTemporaryFile tmp(QDir::tempPath() + QStringLiteral("/kvision-remote-import-XXXXXX.conf"));
        if (!tmp.open() || tmp.write(request.body) != request.body.size()) {
            respond(socket, 500, "application/json", "{\"ok\":false,\"error\":\"io\"}");
            return;
        }
        tmp.flush();
        {
            QSettings check(tmp.fileName(), QSettings::IniFormat);
            check.sync();
            if (check.status() != QSettings::NoError || check.allKeys().isEmpty()) {
                respond(socket, 400, "application/json", "{\"ok\":false,\"error\":\"invalid_config\"}");
                return;
            }
        }
        const bool restartAfter = (request.headers.value("x-kvision-restart") == "1");
        m_configImportOk = false;
        emit configImportRequested(tmp.fileName(), restartAfter);
        logAudit(QStringLiteral("action"), QStringLiteral("config_import"), peer, authUser,
                 QStringLiteral("config-import"),
                 QStringLiteral("ok=%1 restart=%2").arg(m_configImportOk ? QStringLiteral("true") : QStringLiteral("false"),
                                                        restartAfter ? QStringLiteral("true") : QStringLiteral("false")));
        if (!m_configImportOk) {
            respond(socket, 500, "application/json", "{\"ok\":false}");
            return;
        }
        respond(socket, 200, "application/json",
                restartAfter ? "{\"ok\":true,\"restarting\":true}" : "{\"ok\":true,\"restarting\":false}");
    } else if (request.method == "POST" && cleanPath == "/api/grid-snapshots") {
        if (request.headers.value("x-kvision") != "1") {
            respond(socket, 403, "text/plain", "Forbidden");
            return;
        }
        const int winId = parseWindowParam(request.target);
        logAudit(QStringLiteral("action"), QStringLiteral("grid_snapshots"), peer, authUser,
                 QStringLiteral("grid-snapshots"),
                 winId > 0 ? QStringLiteral("aux#%1").arg(winId) : QStringLiteral("main"));
        if (winId > 0) {
            forwardToAuxiliary(winId, "{\"cmd\":\"snapshots\"}\n", 8000, QPointer<QTcpSocket>(socket), false);
            return;
        }
        const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
        if (!m_cachedSnapshotsJson.isEmpty() && (nowMs - m_lastSnapshotMs) < 1500) {
            respond(socket, 200, "application/json", m_cachedSnapshotsJson);
            return;
        }
        m_pendingSnapshotSockets.append(QPointer<QTcpSocket>(socket));
        if (!m_snapshotInFlight) {
            m_snapshotInFlight = true;
            m_buildingSnapshots.clear();
            const int reqId = ++m_snapshotRequestId;
            QTimer::singleShot(4000, this, [this, reqId]() { finishGridSnapshots(reqId); });
            emit gridSnapshotsRequested(reqId);
        }
    } else if (request.method == "POST" && request.target == "/api/command") {
        if (request.headers.value("x-kvision") != "1") {
            respond(socket, 403, "text/plain", "Forbidden");
            return;
        }
        const QJsonObject command = QJsonDocument::fromJson(request.body).object();
        const QString name = command.value(QStringLiteral("name")).toString();
        const QString value = command.value(QStringLiteral("value")).toVariant().toString();
        if (name == QLatin1String("aux-layout")) {
            const QStringList parts = value.split(QLatin1Char(':'));
            if (parts.size() == 2) {
                bool okAux = false, okIdx = false;
                const int auxId = parts[0].toInt(&okAux);
                const int layoutIdx = parts[1].toInt(&okIdx);
                if (okAux && okIdx && auxId > 0 && layoutIdx >= -1) {
                    qInfo().noquote() << "[Remote] Command" << name << value << "from" << peer;
                    logAudit(QStringLiteral("action"), QStringLiteral("command"), peer, authUser, name, value);
                    forwardToAuxiliary(auxId,
                                       QByteArray("{\"cmd\":\"layout\",\"index\":") + QByteArray::number(layoutIdx) + "}\n",
                                       2500, QPointer<QTcpSocket>(socket), false);
                    return;
                }
            }
            respond(socket, 400, "application/json", "{\"ok\":false,\"error\":\"invalid_aux_layout\"}");
            return;
        } else if (name == QLatin1String("aux-fullscreen")) {
            const QStringList parts = value.split(QLatin1Char(':'));
            if (parts.size() == 2 && (parts[1] == QLatin1String("on") || parts[1] == QLatin1String("off"))) {
                bool okAux = false;
                const int auxId = parts[0].toInt(&okAux);
                if (okAux && auxId > 0) {
                    qInfo().noquote() << "[Remote] Command" << name << value << "from" << peer;
                    logAudit(QStringLiteral("action"), QStringLiteral("command"), peer, authUser, name, value);
                    forwardToAuxiliary(auxId,
                                       QByteArray("{\"cmd\":\"fullscreen\",\"on\":") + (parts[1] == QLatin1String("on") ? "true" : "false") + "}\n",
                                       2500, QPointer<QTcpSocket>(socket), false);
                    return;
                }
            }
            respond(socket, 400, "application/json", "{\"ok\":false,\"error\":\"invalid_aux_fullscreen\"}");
            return;
        }
        qInfo().noquote() << "[Remote] Command" << name << value << "from" << peer;
        logAudit(QStringLiteral("action"), QStringLiteral("command"), peer, authUser, name, value);
        respond(socket, 200, "application/json", "{\"ok\":true}");
        QTimer::singleShot(100, this, [this, name, value]() { emit commandReceived(name, value); });
    } else {
        respond(socket, 404, "text/plain", "Not found");
    }
}

RemoteControl::Auth RemoteControl::authenticate(const Request &request, QString *outUser)
{
    const QByteArray header = request.headers.value("authorization");
    if (!header.toLower().startsWith("digest ")) {
        return Auth::Missing;
    }
    const QHash<QByteArray, QByteArray> fields = parseDigest(header.mid(7));
    if (outUser) {
        *outUser = QString::fromUtf8(fields.value("username"));
    }
    const QByteArray nonce = fields.value("nonce");
    const auto it = m_nonces.find(nonce);
    if (it == m_nonces.end() || QDateTime::currentMSecsSinceEpoch() - it->createdMs > kNonceLifetimeMs) {
        return Auth::Stale;
    }
    const QByteArray count = fields.value("nc");
    if (fields.value("uri") != request.target || fields.value("qop") != "auth" || count.isEmpty()) {
        return Auth::Wrong;
    }
    const QByteArray expected = md5Hex(m_passwordHash + ':' + nonce + ':' + count + ':' + fields.value("cnonce")
                                       + ":auth:" + md5Hex(request.method + ':' + request.target));
    if (fields.value("username") != m_username.toUtf8() || !sameBytes(fields.value("response").toLower(), expected)) {
        return Auth::Wrong;
    }
    if (it->usedCounts.contains(count)) {
        return Auth::Stale;
    }
    it->usedCounts.insert(count);
    return Auth::Ok;
}

QByteArray RemoteControl::challenge(bool stale)
{
    if (m_nonces.size() >= kMaxNonces) {
        auto oldest = std::min_element(m_nonces.begin(), m_nonces.end(), [](const Nonce &a, const Nonce &b) {
            return a.createdMs < b.createdMs;
        });
        m_nonces.erase(oldest);
    }
    quint32 random[4];
    QRandomGenerator::system()->fillRange(random);
    const QByteArray nonce = QByteArray(reinterpret_cast<const char *>(random), sizeof(random)).toHex();
    m_nonces.insert(nonce, Nonce{QDateTime::currentMSecsSinceEpoch(), {}});
    return QByteArray("WWW-Authenticate: Digest realm=\"") + kRealm + "\", qop=\"auth\", algorithm=MD5, nonce=\"" + nonce + "\""
           + (stale ? ", stale=true" : "") + "\r\n";
}

void RemoteControl::respond(QTcpSocket *socket, int code, const QByteArray &type, const QByteArray &body, const QByteArray &extraHeaders)
{
    static const QHash<int, QByteArray> reasons = {
        {200, "OK"}, {400, "Bad Request"}, {401, "Unauthorized"}, {403, "Forbidden"},
        {404, "Not Found"}, {413, "Payload Too Large"}, {429, "Too Many Requests"}, {500, "Internal Server Error"}};
    socket->setProperty("answered", true);
    socket->write("HTTP/1.1 " + QByteArray::number(code) + ' ' + reasons.value(code) + "\r\n"
                  "Content-Type: " + type + "\r\n"
                  "Content-Length: " + QByteArray::number(body.size()) + "\r\n"
                  "Connection: close\r\n"
                  "Cache-Control: no-store\r\n"
                  "X-Content-Type-Options: nosniff\r\n"
                  "X-Frame-Options: DENY\r\n"
                  "Content-Security-Policy: default-src 'self' 'unsafe-inline'; img-src 'self' data:; frame-ancestors 'none'\r\n"
                  + extraHeaders + "\r\n" + body);
    socket->disconnectFromHost();
}
