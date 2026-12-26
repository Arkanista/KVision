#include "remotecontrol.h"
#include "configbackup.h"
#include "context.h"
#include "nvrstatusmanager.h"

#include <QBuffer>
#include <QCoreApplication>
#include <QCryptographicHash>
#include <QDateTime>
#include <QDebug>
#include <QDir>
#include <QFile>
#include <QFileDevice>
#include <QFileInfo>
#include <QHostAddress>
#include <QHostInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocalServer>
#include <QLocalSocket>
#include <QNetworkInterface>
#include <QPainter>
#include <QProcess>
#include <QRandomGenerator>
#include <QSettings>
#include <QStandardPaths>
#include <QSysInfo>
#include <QTcpSocket>
#include <QTemporaryDir>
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
const int kMaxConfigUploadBytes = 8 * 1024 * 1024;
const int kMaxConnections = 32;
const int kRequestTimeoutMs = 30000;
const int kSnapshotCaptureTimeoutMs = 12000;
const int kAuxSnapshotForwardTimeoutMs = 15000;
const int kMaxAuxResponseBytes = 16 * 1024 * 1024;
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
        "{\"layoutName\":\"\",\"columns\":1,\"rows\":1,\"aspectWidth\":16,\"aspectHeight\":9,\"videoFillMode\":\"stretch\","
        "\"summary\":{\"total\":0,\"active\":0,\"flowing\":0,\"connecting\":0,\"error\":0,\"gpu\":0,\"cpu\":0,\"vramMB\":0},"
        "\"cells\":[]}");
}

QString readIniStringValue(const QSettings &settings, const QString &key)
{
    const QVariant val = settings.value(key, QString());
    if (val.type() == QVariant::StringList) {
        return val.toStringList().join(QStringLiteral(", "));
    }
    return val.toString();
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
    QString psBin = QStandardPaths::findExecutable(QStringLiteral("pwsh"));
    if (psBin.isEmpty()) {
        psBin = QStandardPaths::findExecutable(QStringLiteral("powershell"));
    }
    if (psBin.isEmpty()) {
        return false;
    }
    const QString nativeCert = QDir::toNativeSeparators(certPath).replace(QLatin1Char('\''), QStringLiteral("''"));
    const QString nativeKey = QDir::toNativeSeparators(keyPath).replace(QLatin1Char('\''), QStringLiteral("''"));
    const QString script = QStringLiteral(
        "$ErrorActionPreference = 'Stop';"
        "function DerLen([int]$n) {"
        "  if ($n -lt 128) { return [byte[]]@($n) }"
        "  if ($n -lt 256) { return [byte[]]@(0x81, $n) }"
        "  return [byte[]]@(0x82, [byte](($n -shr 8) -band 0xFF), [byte]($n -band 0xFF))"
        "}"
        "function DerInt([byte[]]$v) {"
        "  $i = 0; while ($i -lt ($v.Length - 1) -and $v[$i] -eq 0) { $i++ }"
        "  $s = [byte[]]$v[$i..($v.Length - 1)];"
        "  if (($s[0] -band 0x80) -ne 0) { $s = [byte[]]@(0) + $s }"
        "  return [byte[]]@(0x02) + (DerLen $s.Length) + $s"
        "}"
        "$rsa = [System.Security.Cryptography.RSA]::Create(2048);"
        "$req = [System.Security.Cryptography.X509Certificates.CertificateRequest]::new('CN=KVision Remote Control', $rsa, [System.Security.Cryptography.HashAlgorithmName]::SHA256, [System.Security.Cryptography.RSASignaturePadding]::Pkcs1);"
        "$cert = $req.CreateSelfSigned([DateTimeOffset]::UtcNow.AddDays(-1), [DateTimeOffset]::UtcNow.AddYears(10));"
        "$certPem = \"-----BEGIN CERTIFICATE-----`n\" + [Convert]::ToBase64String($cert.RawData, 'InsertLineBreaks') + \"`n-----END CERTIFICATE-----`n\";"
        "$p = $rsa.ExportParameters($true);"
        "$body = [byte[]]((DerInt ([byte[]]@(0))) + (DerInt $p.Modulus) + (DerInt $p.Exponent) + (DerInt $p.D) + (DerInt $p.P) + (DerInt $p.Q) + (DerInt $p.DP) + (DerInt $p.DQ) + (DerInt $p.InverseQ));"
        "$keyBytes = [byte[]](@([byte]0x30) + (DerLen $body.Length) + $body);"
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
    : QObject(parent),
      m_startedAtMs(QDateTime::currentMSecsSinceEpoch())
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
    shutdownControlBridge();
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

bool RemoteControl::generateSelfSignedCert(const QString &certDir,
                                           QString *outCertPath,
                                           QString *outFingerprint,
                                           QString *outError)
{
#ifdef QT_NO_SSL
    Q_UNUSED(certDir);
    Q_UNUSED(outCertPath);
    Q_UNUSED(outFingerprint);
    if (outError) {
        *outError = QStringLiteral("Qt was built without SSL/TLS support.");
    }
    return false;
#else
    if (!QSslSocket::supportsSsl()) {
        if (outError) {
            *outError = QStringLiteral("OpenSSL / TLS support is unavailable on this system.");
        }
        return false;
    }
    QDir().mkpath(certDir);
    const QString certPath = QDir(certDir).filePath(QStringLiteral("remote_cert.pem"));
    const QString keyPath = QDir(certDir).filePath(QStringLiteral("remote_key.pem"));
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
        if (outError) {
            *outError = QStringLiteral("Failed to generate self-signed TLS certificate (install OpenSSL or provide custom cert/key).");
        }
        return false;
    }
    QFile::setPermissions(keyPath, QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    QSslCertificate cert;
    QSslKey key;
    QString err;
    if (!readCertAndKey(certPath, keyPath, cert, key, err)) {
        if (outError) {
            *outError = err;
        }
        return false;
    }
    if (outCertPath) {
        *outCertPath = certPath;
    }
    if (outFingerprint) {
        *outFingerprint = formatCertFingerprint(cert);
    }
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

QString RemoteControl::computePasswordHash(const QString &username, const QString &password)
{
    return QString::fromLatin1(md5Hex(username.toUtf8() + ':' + kRealm + ':' + password.toUtf8()));
}

QString RemoteControl::hashPassword(const QString &username, const QString &password) const
{
    return computePasswordHash(username, password);
}

QString RemoteControl::controlPipeName(const QString &configPath)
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
    QString effectiveCfg = configPath;
    if (effectiveCfg.isEmpty()) {
        effectiveCfg = Context::config() ? Context::config()->fileName() : QSettings().fileName();
    }
    const QString absCfg = QFileInfo(effectiveCfg).absoluteFilePath();
    const QString canonical = userKey + QLatin1Char('|') + QDir::cleanPath(absCfg);
    const QByteArray hash = QCryptographicHash::hash(canonical.toUtf8(), QCryptographicHash::Sha256).toHex().left(16);
    return QStringLiteral("kvision-ctl-%1").arg(QString::fromLatin1(hash));
}

bool RemoteControl::start(int port, const QString &username, const QString &passwordHash,
                          bool useHttps, const QString &customCertPath, const QString &customKeyPath)
{
    if (username.isEmpty() || passwordHash.size() != 32 || port < 1024 || port > 65535) {
        setLastError(QStringLiteral("Invalid username, password, or port (1024-65535)."));
        return false;
    }

    const bool wasRunning = running();
    const int prevPort = m_activePort;
    const bool prevHttps = m_useHttps;
    const QString prevUser = m_username;
    const QByteArray prevHash = m_passwordHash;
    const QString prevCustomCert = m_activeCustomCertPath;
    const QString prevCustomKey = m_activeCustomKeyPath;
    const QString prevCertPath = m_certPath;
    const QString prevCertFingerprint = m_certFingerprint;
#ifndef QT_NO_SSL
    const QSslCertificate prevSslCert = m_sslCert;
    const QSslKey prevSslKey = m_sslKey;
#endif

    if (useHttps) {
        if (!loadTlsMaterials(customCertPath, customKeyPath, false)) {
#ifndef QT_NO_SSL
            m_sslCert = prevSslCert;
            m_sslKey = prevSslKey;
#endif
            setCertInfo(prevCertPath, prevCertFingerprint);
            return false;
        }
    }

    stop();

#ifndef QT_NO_SSL
    if (useHttps) {
        static_cast<TlsTcpServer *>(m_server)->configureTls(true, m_sslCert, m_sslKey);
    } else {
        static_cast<TlsTcpServer *>(m_server)->configureTls(false, QSslCertificate(), QSslKey());
    }
#endif

    m_useHttps = useHttps;
    m_username = username;
    m_passwordHash = passwordHash.toLatin1();
    m_activeCustomCertPath = customCertPath.trimmed();
    m_activeCustomKeyPath = customKeyPath.trimmed();

    if (!m_server->listen(QHostAddress::Any, static_cast<quint16>(port))) {
        const QString err = m_server->errorString();
        m_useHttps = prevHttps;
        m_username = prevUser;
        m_passwordHash = prevHash;
        m_activeCustomCertPath = prevCustomCert;
        m_activeCustomKeyPath = prevCustomKey;
#ifndef QT_NO_SSL
        m_sslCert = prevSslCert;
        m_sslKey = prevSslKey;
        static_cast<TlsTcpServer *>(m_server)->configureTls(prevHttps, prevSslCert, prevSslKey);
#endif
        setCertInfo(prevCertPath, prevCertFingerprint);
        if (wasRunning && prevPort >= 1024 && prevPort <= 65535
            && m_server->listen(QHostAddress::Any, static_cast<quint16>(prevPort))) {
            m_activePort = static_cast<int>(m_server->serverPort());
            qWarning().noquote() << "[Remote] Rolled back to previous listener on port" << m_activePort;
            emit runningChanged();
        }
        setLastError(err);
        qWarning() << "[Remote] Could not listen on port" << port << err;
        return false;
    }
    m_activePort = static_cast<int>(m_server->serverPort());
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
        m_activePort = 0;
        return;
    }
    m_pendingSnapshotSockets.clear();
    m_buildingSnapshots.clear();
    m_cachedSnapshotsJson.clear();
    m_lastSnapshotMs = 0;
    m_snapshotInFlight = false;
    m_server->close();
    m_activePort = 0;
    m_nonces.clear();
    m_failures.clear();
    m_sessionLastActivityMs.clear();
    m_sessionLastLoginLogMs.clear();
    qInfo() << "[Remote] Stopped";
    logAudit(QStringLiteral("system"), QStringLiteral("server_stop"), QStringLiteral("local"),
             m_username, QStringLiteral("stop"), QStringLiteral("stopped"));
    emit runningChanged();
}

void RemoteControl::startControlBridge()
{
    if (m_ctlServer && m_ctlServer->isListening()) {
        return;
    }
    if (m_ctlServer) {
        m_ctlServer->close();
        delete m_ctlServer;
        m_ctlServer = nullptr;
    }
    m_ctlPipeName = controlPipeName();

    // Only clean up a stale socket file if nothing is actively listening on it.
    QLocalSocket probe;
    probe.connectToServer(m_ctlPipeName);
    if (probe.waitForConnected(50)) {
        probe.disconnectFromServer();
        qInfo().noquote() << "[Remote] Control IPC bridge already active on" << m_ctlPipeName;
        m_ctlPipeName.clear();
        return;
    }
    QLocalServer::removeServer(m_ctlPipeName);

    m_ctlServer = new QLocalServer(this);
    m_ctlServer->setSocketOptions(QLocalServer::UserAccessOption);
    if (!m_ctlServer->listen(m_ctlPipeName)) {
        qWarning().noquote() << "[Remote] Failed to start control IPC bridge" << m_ctlPipeName << ":" << m_ctlServer->errorString();
        delete m_ctlServer;
        m_ctlServer = nullptr;
        m_ctlPipeName.clear();
        return;
    }
    connect(m_ctlServer, &QLocalServer::newConnection, this, &RemoteControl::onControlConnection);
    qInfo().noquote() << "[Remote] Control IPC bridge listening on" << m_ctlPipeName;
}

void RemoteControl::shutdownControlBridge()
{
    if (m_ctlServer) {
        m_ctlServer->close();
        delete m_ctlServer;
        m_ctlServer = nullptr;
    }
    if (!m_ctlPipeName.isEmpty()) {
        QLocalServer::removeServer(m_ctlPipeName);
        m_ctlPipeName.clear();
    }
}

void RemoteControl::syncWithConfig()
{
    const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
    QSettings settings(cfgPath, QSettings::IniFormat);
    settings.sync();
    if (!QFileInfo::exists(cfgPath) || settings.status() != QSettings::NoError || settings.allKeys().isEmpty()) {
        return;
    }
    settings.beginGroup(QStringLiteral("RemoteControl"));
    const bool enabled = settings.value(QStringLiteral("enabled"), false).toBool();
    const QString user = settings.value(QStringLiteral("username"), QString()).toString().trimmed();
    const QString passHash = settings.value(QStringLiteral("passwordHash"), QString()).toString();
    int port = settings.value(QStringLiteral("port"), 8787).toInt();
    if (port < 1024 || port > 65535) {
        port = 8787;
    }
    const bool useHttps = settings.value(QStringLiteral("useHttps"), true).toBool();
    const QString certPath = settings.value(QStringLiteral("certPath"), QString()).toString().trimmed();
    const QString keyPath = settings.value(QStringLiteral("keyPath"), QString()).toString().trimmed();
    const bool allowPriv = settings.value(QStringLiteral("allowPrivateNetworks"), true).toBool();
    const bool allowLoop = settings.value(QStringLiteral("allowLoopback"), true).toBool();
    const QString allowedIps = readIniStringValue(settings, QStringLiteral("allowedIps"));
    const QString blockedIps = readIniStringValue(settings, QStringLiteral("blockedIps"));
    const int retention = qBound(1, settings.value(QStringLiteral("auditLogRetentionDays"), 30).toInt(), 3650);
    settings.endGroup();

    setAccessPolicy(allowPriv, allowLoop, allowedIps, blockedIps);
    setAuditLogRetentionDays(retention);

    if (enabled && !user.isEmpty() && passHash.size() == 32) {
        const bool needsStart = !running()
            || m_activePort != port
            || m_username != user
            || m_passwordHash != passHash.toLatin1()
            || m_useHttps != useHttps
            || m_activeCustomCertPath != certPath
            || m_activeCustomKeyPath != keyPath;
        if (needsStart) {
            start(port, user, passHash, useHttps, certPath, keyPath);
        }
    } else if (running()) {
        stop();
    }
}

void RemoteControl::onControlConnection()
{
    if (!m_ctlServer) {
        return;
    }
    while (QLocalSocket *socket = m_ctlServer->nextPendingConnection()) {
        handleControlSocket(socket);
    }
}

QJsonObject RemoteControl::buildInstanceInfoJson() const
{
    const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
    QSettings settings(cfgPath, QSettings::IniFormat);
    settings.sync();
    const QString savedStation = settings.value(QStringLiteral("RemoteControl/stationName"), QString()).toString().trimmed();
    const QString effectiveStation = savedStation.isEmpty() ? defaultStationName() : savedStation;
    const qint64 uptimeMs = qMax<qint64>(0, QDateTime::currentMSecsSinceEpoch() - m_startedAtMs);

    QJsonObject obj;
    obj.insert(QStringLiteral("ok"), true);
    obj.insert(QStringLiteral("running"), true);
    obj.insert(QStringLiteral("appName"), QCoreApplication::applicationName());
    obj.insert(QStringLiteral("version"), QCoreApplication::applicationVersion());
    obj.insert(QStringLiteral("pid"), static_cast<qint64>(QCoreApplication::applicationPid()));
    obj.insert(QStringLiteral("uptimeSeconds"), static_cast<qint64>(uptimeMs / 1000));
    obj.insert(QStringLiteral("configPath"), QFileInfo(cfgPath).absoluteFilePath());
    obj.insert(QStringLiteral("demoMode"), Context::isDemoMode());
    obj.insert(QStringLiteral("stationName"), effectiveStation);
    obj.insert(QStringLiteral("remoteRunning"), running());
    obj.insert(QStringLiteral("remoteProtocol"), m_useHttps ? QStringLiteral("HTTPS") : QStringLiteral("HTTP"));
    obj.insert(QStringLiteral("remotePort"), m_activePort);
    obj.insert(QStringLiteral("remoteAddresses"), QJsonArray::fromStringList(addresses()));
    return obj;
}

QJsonObject RemoteControl::buildRemoteStatusJson() const
{
    const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
    QSettings settings(cfgPath, QSettings::IniFormat);
    settings.sync();
    settings.beginGroup(QStringLiteral("RemoteControl"));
    const bool enabled = settings.value(QStringLiteral("enabled"), false).toBool();
    const QString user = settings.value(QStringLiteral("username"), QString()).toString().trimmed();
    const QString passHash = settings.value(QStringLiteral("passwordHash"), QString()).toString();
    int port = settings.value(QStringLiteral("port"), 8787).toInt();
    if (port < 1024 || port > 65535) {
        port = 8787;
    }
    const bool useHttps = settings.value(QStringLiteral("useHttps"), true).toBool();
    const QString certPath = settings.value(QStringLiteral("certPath"), QString()).toString().trimmed();
    const QString keyPath = settings.value(QStringLiteral("keyPath"), QString()).toString().trimmed();
    const QString stationName = settings.value(QStringLiteral("stationName"), QString()).toString().trimmed();
    const bool allowPriv = settings.value(QStringLiteral("allowPrivateNetworks"), true).toBool();
    const bool allowLoop = settings.value(QStringLiteral("allowLoopback"), true).toBool();
    const QString allowedIps = readIniStringValue(settings, QStringLiteral("allowedIps"));
    const QString blockedIps = readIniStringValue(settings, QStringLiteral("blockedIps"));
    const int retention = qBound(1, settings.value(QStringLiteral("auditLogRetentionDays"), 30).toInt(), 3650);
    settings.endGroup();

    QJsonObject obj;
    obj.insert(QStringLiteral("ok"), true);
    obj.insert(QStringLiteral("instanceRunning"), true);
    obj.insert(QStringLiteral("appVersion"), QCoreApplication::applicationVersion());
    obj.insert(QStringLiteral("pid"), static_cast<qint64>(QCoreApplication::applicationPid()));
    obj.insert(QStringLiteral("configPath"), QFileInfo(cfgPath).absoluteFilePath());
    obj.insert(QStringLiteral("running"), running());
    obj.insert(QStringLiteral("enabled"), enabled);
    obj.insert(QStringLiteral("port"), running() && m_activePort > 0 ? m_activePort : port);
    obj.insert(QStringLiteral("useHttps"), running() ? m_useHttps : useHttps);
    obj.insert(QStringLiteral("sslSupported"), sslSupported());
    obj.insert(QStringLiteral("username"), user);
    obj.insert(QStringLiteral("hasPassword"), passHash.size() == 32);
    obj.insert(QStringLiteral("stationName"), stationName);
    obj.insert(QStringLiteral("effectiveStationName"), stationName.isEmpty() ? defaultStationName() : stationName);
    obj.insert(QStringLiteral("certPath"), certPath);
    obj.insert(QStringLiteral("keyPath"), keyPath);
    obj.insert(QStringLiteral("activeCertPath"), m_certPath);
    obj.insert(QStringLiteral("certFingerprint"), m_certFingerprint);
    obj.insert(QStringLiteral("allowPrivateNetworks"), allowPriv);
    obj.insert(QStringLiteral("allowLoopback"), allowLoop);
    obj.insert(QStringLiteral("allowedIps"), allowedIps);
    obj.insert(QStringLiteral("blockedIps"), blockedIps);
    obj.insert(QStringLiteral("auditLogRetentionDays"), retention);
    obj.insert(QStringLiteral("addresses"), QJsonArray::fromStringList(addresses()));
    obj.insert(QStringLiteral("lastError"), m_lastError);
    return obj;
}

QJsonObject RemoteControl::handleControlConfigure(const QJsonObject &req)
{
    auto errorResp = [](const QString &msg) -> QJsonObject {
        QJsonObject o;
        o.insert(QStringLiteral("ok"), false);
        o.insert(QStringLiteral("error"), msg);
        return o;
    };

    const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
    QSettings settings(cfgPath, QSettings::IniFormat);
    settings.sync();
    settings.beginGroup(QStringLiteral("RemoteControl"));
    const bool curEnabled = settings.value(QStringLiteral("enabled"), false).toBool();
    const QString curUser = settings.value(QStringLiteral("username"), QString()).toString().trimmed();
    const QString curPass = settings.value(QStringLiteral("password"), QString()).toString();
    const QString curHash = settings.value(QStringLiteral("passwordHash"), QString()).toString();
    int curPort = settings.value(QStringLiteral("port"), 8787).toInt();
    if (curPort < 1024 || curPort > 65535) {
        curPort = 8787;
    }
    const bool curHttps = settings.value(QStringLiteral("useHttps"), true).toBool();
    const QString curCert = settings.value(QStringLiteral("certPath"), QString()).toString().trimmed();
    const QString curKey = settings.value(QStringLiteral("keyPath"), QString()).toString().trimmed();
    const QString curStation = settings.value(QStringLiteral("stationName"), QString()).toString().trimmed();
    const bool curAllowPriv = settings.value(QStringLiteral("allowPrivateNetworks"), true).toBool();
    const bool curAllowLoop = settings.value(QStringLiteral("allowLoopback"), true).toBool();
    const QString curAllowedIps = readIniStringValue(settings, QStringLiteral("allowedIps"));
    const QString curBlockedIps = readIniStringValue(settings, QStringLiteral("blockedIps"));
    const int curRetention = qBound(1, settings.value(QStringLiteral("auditLogRetentionDays"), 30).toInt(), 3650);
    settings.endGroup();

    const bool hasPassword = req.contains(QStringLiteral("password"));
    const QString newUser = req.contains(QStringLiteral("username"))
        ? req.value(QStringLiteral("username")).toString().trimmed()
        : curUser;
    const QString newPass = hasPassword ? req.value(QStringLiteral("password")).toString() : curPass;
    const int newPort = req.contains(QStringLiteral("port")) ? req.value(QStringLiteral("port")).toInt(-1) : curPort;
    const bool newHttps = req.contains(QStringLiteral("useHttps")) ? req.value(QStringLiteral("useHttps")).toBool() : curHttps;
    const QString newCert = req.contains(QStringLiteral("certPath")) ? req.value(QStringLiteral("certPath")).toString().trimmed() : curCert;
    const QString newKey = req.contains(QStringLiteral("keyPath")) ? req.value(QStringLiteral("keyPath")).toString().trimmed() : curKey;
    const QString newStation = req.contains(QStringLiteral("stationName")) ? req.value(QStringLiteral("stationName")).toString().trimmed() : curStation;
    const bool newAllowPriv = req.contains(QStringLiteral("allowPrivateNetworks")) ? req.value(QStringLiteral("allowPrivateNetworks")).toBool() : curAllowPriv;
    const bool newAllowLoop = req.contains(QStringLiteral("allowLoopback")) ? req.value(QStringLiteral("allowLoopback")).toBool() : curAllowLoop;
    const QString newAllowedIps = req.contains(QStringLiteral("allowedIps")) ? req.value(QStringLiteral("allowedIps")).toString() : curAllowedIps;
    const QString newBlockedIps = req.contains(QStringLiteral("blockedIps")) ? req.value(QStringLiteral("blockedIps")).toString() : curBlockedIps;
    const int newRetention = req.contains(QStringLiteral("auditLogRetentionDays"))
        ? req.value(QStringLiteral("auditLogRetentionDays")).toInt(-1)
        : curRetention;
    const bool regenCert = req.value(QStringLiteral("regenCert")).toBool(false);
    const bool targetEnabled = req.contains(QStringLiteral("enabled")) ? req.value(QStringLiteral("enabled")).toBool() : curEnabled;

    if (newPort < 1024 || newPort > 65535) {
        return errorResp(QStringLiteral("Invalid port: must be between 1024 and 65535."));
    }
    if (newRetention < 1 || newRetention > 3650) {
        return errorResp(QStringLiteral("Invalid auditLogRetentionDays: must be between 1 and 3650."));
    }
    const IpAccessControl::ValidationResult allowVal = IpAccessControl::parseRules(newAllowedIps);
    if (!allowVal.valid) {
        return errorResp(QStringLiteral("Invalid allowlist IP rules: %1").arg(allowVal.invalidLines.join(QStringLiteral(", "))));
    }
    const IpAccessControl::ValidationResult blockVal = IpAccessControl::parseRules(newBlockedIps);
    if (!blockVal.valid) {
        return errorResp(QStringLiteral("Invalid blocklist IP rules: %1").arg(blockVal.invalidLines.join(QStringLiteral(", "))));
    }
    if (newCert.isEmpty() != newKey.isEmpty()) {
        return errorResp(QStringLiteral("Provide both certificate and private key paths, or leave both empty for auto self-signed."));
    }

    QString newHash = curHash;
    if (hasPassword) {
        if (newPass.size() < 8) {
            return errorResp(QStringLiteral("Password must be at least 8 characters long."));
        }
        newHash = computePasswordHash(newUser, newPass);
    } else if (newUser != curUser) {
        return errorResp(QStringLiteral("Changing username requires providing a new password (min 8 chars)."));
    }

    if (targetEnabled) {
        if (newUser.isEmpty()) {
            return errorResp(QStringLiteral("Username is required to enable WebUI."));
        }
        if (newHash.size() != 32) {
            return errorResp(QStringLiteral("Password is required (min 8 chars) to enable WebUI."));
        }
        if (newHttps && !sslSupported()) {
            return errorResp(QStringLiteral("HTTPS/TLS is not supported by this Qt/OpenSSL build."));
        }
    }

    // Regenerate cert and start/stop server BEFORE mutating in-memory policy state
    // so failed starts leave existing access/audit policies untouched.
    if (regenCert) {
        if (!regenerateSelfSignedCert()) {
            return errorResp(m_lastError.isEmpty() ? QStringLiteral("Failed to regenerate TLS certificate.") : m_lastError);
        }
    }

    if (targetEnabled) {
        const bool needsRestart = !running()
            || m_activePort != newPort
            || m_username != newUser
            || m_passwordHash != newHash.toLatin1()
            || m_useHttps != newHttps
            || m_activeCustomCertPath != newCert
            || m_activeCustomKeyPath != newKey
            || regenCert;
        if (needsRestart) {
            if (!start(newPort, newUser, newHash, newHttps, newCert, newKey)) {
                return errorResp(m_lastError.isEmpty() ? QStringLiteral("Failed to start remote control server.") : m_lastError);
            }
        }
    } else if (running()) {
        stop();
    }

    setAccessPolicy(newAllowPriv, newAllowLoop, newAllowedIps, newBlockedIps);
    setAuditLogRetentionDays(newRetention);

    settings.beginGroup(QStringLiteral("RemoteControl"));
    settings.setValue(QStringLiteral("enabled"), targetEnabled);
    settings.setValue(QStringLiteral("username"), newUser);
    settings.setValue(QStringLiteral("password"), newPass);
    settings.setValue(QStringLiteral("passwordHash"), newHash);
    settings.setValue(QStringLiteral("port"), newPort);
    settings.setValue(QStringLiteral("useHttps"), newHttps);
    settings.setValue(QStringLiteral("certPath"), newCert);
    settings.setValue(QStringLiteral("keyPath"), newKey);
    settings.setValue(QStringLiteral("stationName"), newStation);
    settings.setValue(QStringLiteral("allowPrivateNetworks"), newAllowPriv);
    settings.setValue(QStringLiteral("allowLoopback"), newAllowLoop);
    settings.setValue(QStringLiteral("allowedIps"), newAllowedIps);
    settings.setValue(QStringLiteral("blockedIps"), newBlockedIps);
    settings.setValue(QStringLiteral("auditLogRetentionDays"), newRetention);
    settings.endGroup();
    settings.sync();

    logAudit(QStringLiteral("system"), QStringLiteral("cli_config"), QStringLiteral("local-cli"),
             newUser,
             targetEnabled ? QStringLiteral("cli_enable_or_config") : QStringLiteral("cli_disable_or_config"),
             QStringLiteral("enabled=%1 port=%2 %3")
                 .arg(targetEnabled ? QStringLiteral("true") : QStringLiteral("false"))
                 .arg(newPort)
                 .arg(newHttps ? QStringLiteral("HTTPS") : QStringLiteral("HTTP")));

    emit remoteConfigChangedByCli();
    return buildRemoteStatusJson();
}

void RemoteControl::handleControlSocket(QLocalSocket *socket)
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
    timer->start(5000);

    connect(socket, &QLocalSocket::readyRead, this, [this, socket, buf, handled, timer]() {
        if (*handled) {
            return;
        }
        buf->append(socket->readAll());
        if (buf->size() > 65536) {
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

        QJsonParseError parseErr;
        const QJsonDocument doc = QJsonDocument::fromJson(buf->left(nl), &parseErr);
        QJsonObject resp;
        if (parseErr.error != QJsonParseError::NoError || !doc.isObject()) {
            resp.insert(QStringLiteral("ok"), false);
            resp.insert(QStringLiteral("error"), QStringLiteral("invalid_json"));
        } else {
            const QJsonObject req = doc.object();
            const QString cmd = req.value(QStringLiteral("cmd")).toString();
            if (cmd == QLatin1String("version") || cmd == QLatin1String("info")) {
                resp = buildInstanceInfoJson();
            } else if (cmd == QLatin1String("remote.status")) {
                resp = buildRemoteStatusJson();
            } else if (cmd == QLatin1String("remote.configure")) {
                resp = handleControlConfigure(req);
            } else {
                resp.insert(QStringLiteral("ok"), false);
                resp.insert(QStringLiteral("error"), QStringLiteral("unknown_cmd"));
            }
        }
        const QByteArray payload = QJsonDocument(resp).toJson(QJsonDocument::Compact) + '\n';
        socket->write(payload);
        socket->flush();
        socket->disconnectFromServer();
    });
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
                QTimer::singleShot(kSnapshotCaptureTimeoutMs, this, [this, reqId]() { finishGridSnapshots(reqId); });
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
        } else if (cmd == QLatin1String("save-placement")) {
            emit commandReceived(QStringLiteral("save-placement"), QString());
            socket->write("{\"ok\":true}\n");
            socket->flush();
            socket->disconnectFromServer();
        } else if (cmd == QLatin1String("reset-placement")) {
            emit commandReceived(QStringLiteral("reset-placement"), QString());
            socket->write("{\"ok\":true}\n");
            socket->flush();
            socket->disconnectFromServer();
        } else if (cmd == QLatin1String("identify")) {
            emit commandReceived(QStringLiteral("identify"), QString());
            socket->write("{\"ok\":true}\n");
            socket->flush();
            socket->disconnectFromServer();
        } else if (cmd == QLatin1String("close")) {
            emit commandReceived(QStringLiteral("close"), QString());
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

void RemoteControl::broadcastAuxiliaryCommand(const QString &cmdName, int timeoutMs)
{
    if (cmdName.isEmpty()) {
        return;
    }
    const QByteArray payload = QJsonDocument(QJsonObject{{QStringLiteral("cmd"), cmdName}}).toJson(QJsonDocument::Compact) + '\n';
    const int waitMs = qBound(50, timeoutMs, 3000);
    for (int auxId = 1; auxId <= 3; ++auxId) {
        QLocalSocket socket;
        socket.connectToServer(auxPipeName(auxId));
        if (!socket.waitForConnected(120)) {
            continue;
        }
        socket.write(payload);
        socket.flush();
        socket.waitForBytesWritten(waitMs);
        socket.waitForReadyRead(waitMs);
        socket.disconnectFromServer();
    }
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
        if (buf->size() > kMaxAuxResponseBytes) {
            finish(500, "{\"ok\":false,\"error\":\"response_too_large\"}");
            return;
        }
        const int nl = buf->indexOf('\n');
        if (nl >= 0) {
            finish(200, buf->left(nl));
        }
    });
    connect(ipc, &QLocalSocket::disconnected, ipc, [ipc, buf, finish, fail, done]() {
        if (*done) {
            return;
        }
        buf->append(ipc->readAll());
        const QByteArray trimmed = buf->trimmed();
        if (!trimmed.isEmpty()) {
            finish(200, trimmed);
        } else {
            fail();
        }
    });
#if QT_VERSION >= QT_VERSION_CHECK(5, 15, 0)
    connect(ipc, &QLocalSocket::errorOccurred, ipc,
            [fail](QLocalSocket::LocalSocketError err) {
                if (err == QLocalSocket::PeerClosedError) {
                    return;
                }
                fail();
            });
#else
    connect(ipc, QOverload<QLocalSocket::LocalSocketError>::of(&QLocalSocket::error), ipc,
            [fail](QLocalSocket::LocalSocketError err) {
                if (err == QLocalSocket::PeerClosedError) {
                    return;
                }
                fail();
            });
#endif

    timer->start(timeoutMs);
    ipc->connectToServer(auxPipeName(auxId));
}

void RemoteControl::addGridSnapshot(int requestId, int cellIndex, const QImage &image,
                                    int maxWidth, int jpegQuality)
{
    if (!m_snapshotInFlight || requestId != m_snapshotRequestId || image.isNull()) {
        return;
    }
    const int effectiveMaxW = qBound(64, maxWidth, 640);
    const int effectiveQuality = qBound(30, jpegQuality, 90);
    QImage scaled = (image.width() > effectiveMaxW)
                        ? image.scaledToWidth(effectiveMaxW, Qt::SmoothTransformation)
                        : image;
    if (scaled.hasAlphaChannel()) {
        QImage flattened(scaled.size(), QImage::Format_RGB32);
        flattened.fill(Qt::black);
        QPainter painter(&flattened);
        painter.drawImage(0, 0, scaled);
        scaled = flattened;
    }
    QByteArray jpegBytes;
    QBuffer buf(&jpegBytes);
    if (!buf.open(QIODevice::WriteOnly)) {
        return;
    }
    if (!scaled.save(&buf, "JPEG", effectiveQuality)) {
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
        QJsonObject statusObj = QJsonObject::fromVariantMap(m_status);
        const qint64 uptimeMs = qMax<qint64>(0, QDateTime::currentMSecsSinceEpoch() - m_startedAtMs);
        statusObj.insert(QStringLiteral("uptimeSeconds"), static_cast<qint64>(uptimeMs / 1000));
        respond(socket, 200, "application/json",
                QJsonDocument(statusObj).toJson(QJsonDocument::Compact));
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
    } else if (request.method == "GET" && request.target == "/api/nvr-status") {
        QJsonObject obj;
        if (NvrStatusManager *mgr = NvrStatusManager::instance()) {
            obj.insert(QStringLiteral("ok"), true);
            obj.insert(QStringLiteral("monitoringEnabled"), mgr->monitoringEnabled());
            obj.insert(QStringLiteral("hasConfiguredRecorders"), mgr->hasConfiguredRecorders());
            obj.insert(QStringLiteral("isChecking"), mgr->isChecking());
            obj.insert(QStringLiteral("hasErrors"), mgr->hasErrors());
            obj.insert(QStringLiteral("checkedRecorders"), QJsonArray::fromVariantList(mgr->checkedRecorders()));
            obj.insert(QStringLiteral("errors"), QJsonArray::fromVariantList(mgr->errors()));
        } else {
            obj.insert(QStringLiteral("ok"), false);
            obj.insert(QStringLiteral("error"), QStringLiteral("nvr_manager_unavailable"));
        }
        respond(socket, 200, "application/json", QJsonDocument(obj).toJson(QJsonDocument::Compact));
    } else if (request.method == "GET" && request.target == "/api/diagnostic-log") {
        const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
        const QString logPath = QDir(QFileInfo(cfgPath).absolutePath()).filePath(QStringLiteral("log/kvision_diagnostic.log"));
        QFile logFile(logPath);
        if (!logFile.exists() || !logFile.open(QIODevice::ReadOnly)) {
            respond(socket, 404, "application/json", "{\"ok\":false,\"error\":\"log_not_found\"}");
            return;
        }
        const qint64 kMaxLogBytes = 4 * 1024 * 1024;
        QByteArray content;
        if (logFile.size() > kMaxLogBytes) {
            logFile.seek(logFile.size() - kMaxLogBytes);
            content = "[... truncated to last 4 MB ...]\n" + logFile.readAll();
        } else {
            content = logFile.readAll();
        }
        logFile.close();
        logAudit(QStringLiteral("action"), QStringLiteral("diagnostic_log"), peer, authUser,
                 QStringLiteral("diagnostic-log"), QStringLiteral("kvision_diagnostic.log"));
        respond(socket, 200, "text/plain; charset=utf-8", content,
                "Content-Disposition: attachment; filename=\"kvision_diagnostic.log\"\r\n");
    } else if (request.method == "GET" && cleanPath == "/api/audit-log") {
        const QUrlQuery query(qPos >= 0 ? QString::fromUtf8(request.target.mid(qPos + 1)) : QString());
        const QString category = query.queryItemValue(QStringLiteral("category"), QUrl::FullyDecoded);
        const QString searchText = query.queryItemValue(QStringLiteral("q"), QUrl::FullyDecoded);
        bool okLimit = false;
        int limit = query.queryItemValue(QStringLiteral("limit")).toInt(&okLimit);
        if (!okLimit) {
            limit = 200;
        }
        limit = qBound(1, limit, 500);
        QJsonObject obj;
        obj.insert(QStringLiteral("ok"), true);
        obj.insert(QStringLiteral("retentionDays"), m_auditLog.retentionDays());
        obj.insert(QStringLiteral("totalCount"), m_auditLog.count());
        obj.insert(QStringLiteral("entries"), QJsonArray::fromVariantList(m_auditLog.query(category, searchText, limit)));
        respond(socket, 200, "application/json", QJsonDocument(obj).toJson(QJsonDocument::Compact));
    } else if (request.method == "GET" && request.target == "/api/backups") {
        const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
        QJsonObject obj;
        obj.insert(QStringLiteral("ok"), true);
        obj.insert(QStringLiteral("backupDir"), ConfigBackup::backupDirForConfig(cfgPath));
        obj.insert(QStringLiteral("useHttps"), m_useHttps);
        obj.insert(QStringLiteral("files"), ConfigBackup::listBackups(cfgPath));
        respond(socket, 200, "application/json", QJsonDocument(obj).toJson(QJsonDocument::Compact));
    } else if (request.method == "GET" && cleanPath == "/api/backups/download") {
        if (!m_useHttps) {
            respond(socket, 403, "application/json", "{\"ok\":false,\"error\":\"https_required\"}");
            return;
        }
        const QUrlQuery query(qPos >= 0 ? QString::fromUtf8(request.target.mid(qPos + 1)) : QString());
        const QString name = query.queryItemValue(QStringLiteral("name"), QUrl::FullyDecoded);
        QString mode = query.queryItemValue(QStringLiteral("mode")).toLower();
        if (mode.isEmpty()) {
            mode = QStringLiteral("sanitized");
        }
        if (mode != QLatin1String("sanitized") && mode != QLatin1String("full")) {
            respond(socket, 400, "application/json", "{\"ok\":false,\"error\":\"invalid_mode\"}");
            return;
        }
        const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
        QString resolvedPath;
        if (!ConfigBackup::resolveBackupPath(cfgPath, name, &resolvedPath)) {
            respond(socket, 404, "application/json", "{\"ok\":false,\"error\":\"backup_not_found\"}");
            return;
        }
        QByteArray payload;
        QString downloadName = name;
        if (mode == QLatin1String("full")) {
            QFile f(resolvedPath);
            if (!f.open(QIODevice::ReadOnly)) {
                respond(socket, 500, "application/json", "{\"ok\":false,\"error\":\"io\"}");
                return;
            }
            payload = f.readAll();
            f.close();
        } else {
            QString err;
            payload = ConfigBackup::sanitizeConfigFile(resolvedPath, &err);
            if (payload.isEmpty()) {
                respond(socket, 500, "application/json",
                        QJsonDocument(QJsonObject{{QStringLiteral("ok"), false}, {QStringLiteral("error"), err}}).toJson(QJsonDocument::Compact));
                return;
            }
            const QString base = QFileInfo(name).completeBaseName();
            downloadName = QStringLiteral("%1_sanitized.conf").arg(base.isEmpty() ? QStringLiteral("backup") : base);
        }
        downloadName.replace(QLatin1Char('"'), QLatin1Char('_'));
        downloadName.replace(QLatin1Char('\r'), QLatin1Char('_'));
        downloadName.replace(QLatin1Char('\n'), QLatin1Char('_'));
        logAudit(QStringLiteral("action"), QStringLiteral("backup_download"), peer, authUser,
                 QStringLiteral("backup-download"), QStringLiteral("%1 (%2)").arg(name, mode));
        respond(socket, 200, "text/plain; charset=utf-8", payload,
                QByteArray("Content-Disposition: attachment; filename=\"") + downloadName.toUtf8() + "\"\r\n");
    } else if (request.method == "POST" && request.target == "/api/backups/create") {
        if (request.headers.value("x-kvision") != "1") {
            respond(socket, 403, "text/plain", "Forbidden");
            return;
        }
        emit configExportRequested();
        const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
        QString createdName, err;
        if (!ConfigBackup::createBackup(cfgPath, QStringLiteral("KVision"), &createdName, &err)) {
            respond(socket, 500, "application/json",
                    QJsonDocument(QJsonObject{{QStringLiteral("ok"), false}, {QStringLiteral("error"), err}}).toJson(QJsonDocument::Compact));
            return;
        }
        logAudit(QStringLiteral("action"), QStringLiteral("backup_create"), peer, authUser,
                 QStringLiteral("backup-create"), createdName);
        QJsonObject obj;
        obj.insert(QStringLiteral("ok"), true);
        obj.insert(QStringLiteral("file"), createdName);
        obj.insert(QStringLiteral("files"), ConfigBackup::listBackups(cfgPath));
        respond(socket, 200, "application/json", QJsonDocument(obj).toJson(QJsonDocument::Compact));
    } else if (request.method == "POST" && request.target == "/api/backups/restore") {
        if (request.headers.value("x-kvision") != "1") {
            respond(socket, 403, "text/plain", "Forbidden");
            return;
        }
        const QJsonObject body = QJsonDocument::fromJson(request.body).object();
        const QString name = body.value(QStringLiteral("name")).toString();
        const bool restartAfter = body.value(QStringLiteral("restart")).toBool(true);
        const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
        QString backupPath;
        if (!ConfigBackup::resolveBackupPath(cfgPath, name, &backupPath)) {
            respond(socket, 404, "application/json", "{\"ok\":false,\"error\":\"backup_not_found\"}");
            return;
        }
        {
            QSettings check(backupPath, QSettings::IniFormat);
            check.sync();
            if (check.status() != QSettings::NoError || check.allKeys().isEmpty()) {
                respond(socket, 400, "application/json", "{\"ok\":false,\"error\":\"invalid_backup\"}");
                return;
            }
        }
        emit configExportRequested();
        QString preBackupName, preErr;
        if (!ConfigBackup::createBackup(cfgPath, QStringLiteral("KVision_pre_restore"), &preBackupName, &preErr)) {
            respond(socket, 500, "application/json",
                    QJsonDocument(QJsonObject{{QStringLiteral("ok"), false},
                                              {QStringLiteral("error"), preErr.isEmpty() ? QStringLiteral("pre_backup_failed") : preErr}})
                        .toJson(QJsonDocument::Compact));
            return;
        }
        QTemporaryDir restoreTmpDir;
        if (!restoreTmpDir.isValid()) {
            respond(socket, 500, "application/json", "{\"ok\":false,\"error\":\"io\"}");
            return;
        }
        const QString restoreSourcePath = restoreTmpDir.filePath(QStringLiteral("restore.conf"));
        if (!QFile::copy(backupPath, restoreSourcePath)) {
            respond(socket, 500, "application/json", "{\"ok\":false,\"error\":\"io\"}");
            return;
        }
        m_configImportOk = false;
        emit configImportRequested(restoreSourcePath, restartAfter);
        logAudit(QStringLiteral("action"), QStringLiteral("backup_restore"), peer, authUser,
                 QStringLiteral("backup-restore"),
                 QStringLiteral("restored=%1 pre_backup=%2 ok=%3 restart=%4")
                     .arg(name, preBackupName,
                          m_configImportOk ? QStringLiteral("true") : QStringLiteral("false"),
                          restartAfter ? QStringLiteral("true") : QStringLiteral("false")));
        if (!m_configImportOk) {
            respond(socket, 500, "application/json", "{\"ok\":false,\"error\":\"restore_failed\"}");
            return;
        }
        QJsonObject obj;
        obj.insert(QStringLiteral("ok"), true);
        obj.insert(QStringLiteral("restored"), name);
        obj.insert(QStringLiteral("preRestoreBackup"), preBackupName);
        obj.insert(QStringLiteral("restarting"), restartAfter);
        respond(socket, 200, "application/json", QJsonDocument(obj).toJson(QJsonDocument::Compact));
    } else if (request.method == "GET" && cleanPath == "/api/config/export") {
        if (!m_useHttps) {
            respond(socket, 403, "application/json", "{\"ok\":false,\"error\":\"https_required\"}");
            return;
        }
        const QUrlQuery query(qPos >= 0 ? QString::fromUtf8(request.target.mid(qPos + 1)) : QString());
        QString mode = query.queryItemValue(QStringLiteral("mode")).toLower();
        if (mode.isEmpty()) {
            mode = QStringLiteral("sanitized");
        }
        if (mode != QLatin1String("sanitized") && mode != QLatin1String("full")) {
            respond(socket, 400, "application/json", "{\"ok\":false,\"error\":\"invalid_mode\"}");
            return;
        }
        emit configExportRequested();
        const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
        QByteArray payload;
        QByteArray downloadName;
        if (mode == QLatin1String("full")) {
            QFile cfgFile(cfgPath);
            if (!cfgFile.open(QIODevice::ReadOnly)) {
                respond(socket, 500, "application/json", "{\"ok\":false,\"error\":\"io\"}");
                return;
            }
            payload = cfgFile.readAll();
            cfgFile.close();
            downloadName = "KVision.conf";
        } else {
            QString err;
            payload = ConfigBackup::sanitizeConfigFile(cfgPath, &err);
            if (payload.isEmpty()) {
                respond(socket, 500, "application/json",
                        QJsonDocument(QJsonObject{{QStringLiteral("ok"), false}, {QStringLiteral("error"), err}}).toJson(QJsonDocument::Compact));
                return;
            }
            downloadName = "KVision_sanitized.conf";
        }
        logAudit(QStringLiteral("action"), QStringLiteral("config_export"), peer, authUser,
                 QStringLiteral("config-export"), QStringLiteral("KVision.conf (%1)").arg(mode));
        respond(socket, 200, "text/plain; charset=utf-8", payload,
                "Content-Disposition: attachment; filename=\"" + downloadName + "\"\r\n");
    } else if (request.method == "POST" && request.target == "/api/config/import") {
        if (request.headers.value("x-kvision") != "1") {
            respond(socket, 403, "text/plain", "Forbidden");
            return;
        }
        if (!m_useHttps) {
            respond(socket, 403, "application/json", "{\"ok\":false,\"error\":\"https_required\"}");
            return;
        }
        if (request.body.trimmed().isEmpty()) {
            respond(socket, 400, "application/json", "{\"ok\":false,\"error\":\"empty\"}");
            return;
        }
        QByteArray body = request.body;
        if (body.startsWith("\xEF\xBB\xBF")) {
            body.remove(0, 3);
        }
        QTemporaryDir importTmpDir;
        if (!importTmpDir.isValid()) {
            qWarning() << "[RemoteControl] Failed to create temporary directory for config import:" << importTmpDir.errorString();
            respond(socket, 500, "application/json", "{\"ok\":false,\"error\":\"io\"}");
            return;
        }
        const QString tmpPath = importTmpDir.filePath(QStringLiteral("import.conf"));
        {
            QFile tmpFile(tmpPath);
            if (!tmpFile.open(QIODevice::WriteOnly | QIODevice::Truncate)
                || tmpFile.write(body) != body.size()) {
                qWarning() << "[RemoteControl] Failed to write staged config import file:" << tmpPath;
                respond(socket, 500, "application/json", "{\"ok\":false,\"error\":\"io\"}");
                return;
            }
            tmpFile.flush();
            tmpFile.close();
        }
        {
            QSettings check(tmpPath, QSettings::IniFormat);
            check.sync();
            if (check.status() != QSettings::NoError || check.allKeys().isEmpty()) {
                qWarning() << "[RemoteControl] Rejected imported config:"
                           << "status=" << check.status()
                           << "keys=" << check.allKeys().size();
                respond(socket, 400, "application/json", "{\"ok\":false,\"error\":\"invalid_config\"}");
                return;
            }
        }
        emit configExportRequested();
        const QString cfgPath = Context::config() ? Context::config()->fileName() : QSettings().fileName();
        QString preBackupName, preErr;
        if (!ConfigBackup::createBackup(cfgPath, QStringLiteral("KVision_pre_import"), &preBackupName, &preErr)) {
            respond(socket, 500, "application/json",
                    QJsonDocument(QJsonObject{{QStringLiteral("ok"), false},
                                              {QStringLiteral("error"), preErr.isEmpty() ? QStringLiteral("pre_backup_failed") : preErr}})
                        .toJson(QJsonDocument::Compact));
            return;
        }
        const bool restartAfter = (request.headers.value("x-kvision-restart") == "1");
        m_configImportOk = false;
        emit configImportRequested(tmpPath, restartAfter);
        logAudit(QStringLiteral("action"), QStringLiteral("config_import"), peer, authUser,
                 QStringLiteral("config-import"),
                 QStringLiteral("pre_backup=%1 ok=%2 restart=%3")
                     .arg(preBackupName,
                          m_configImportOk ? QStringLiteral("true") : QStringLiteral("false"),
                          restartAfter ? QStringLiteral("true") : QStringLiteral("false")));
        if (!m_configImportOk) {
            respond(socket, 500, "application/json", "{\"ok\":false,\"error\":\"import_failed\"}");
            return;
        }
        QJsonObject obj;
        obj.insert(QStringLiteral("ok"), true);
        obj.insert(QStringLiteral("preImportBackup"), preBackupName);
        obj.insert(QStringLiteral("restarting"), restartAfter);
        respond(socket, 200, "application/json", QJsonDocument(obj).toJson(QJsonDocument::Compact));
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
            forwardToAuxiliary(winId, "{\"cmd\":\"snapshots\"}\n", kAuxSnapshotForwardTimeoutMs, QPointer<QTcpSocket>(socket), false);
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
            QTimer::singleShot(kSnapshotCaptureTimeoutMs, this, [this, reqId]() { finishGridSnapshots(reqId); });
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
        } else if (name == QLatin1String("aux-close")) {
            bool okAux = false;
            const int auxId = value.toInt(&okAux);
            if (okAux && auxId > 0) {
                qInfo().noquote() << "[Remote] Command" << name << value << "from" << peer;
                logAudit(QStringLiteral("action"), QStringLiteral("command"), peer, authUser, name, value);
                forwardToAuxiliary(auxId, "{\"cmd\":\"close\"}\n", 2500, QPointer<QTcpSocket>(socket), false);
                return;
            }
            respond(socket, 400, "application/json", "{\"ok\":false,\"error\":\"invalid_aux_close\"}");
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
        {404, "Not Found"}, {413, "Payload Too Large"}, {429, "Too Many Requests"}, {500, "Internal Server Error"}, {503, "Service Unavailable"}};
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
