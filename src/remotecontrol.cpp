#include "remotecontrol.h"

#include <QCryptographicHash>
#include <QDateTime>
#include <QDebug>
#include <QFile>
#include <QHostAddress>
#include <QJsonDocument>
#include <QJsonObject>
#include <QNetworkInterface>
#include <QRandomGenerator>
#include <QTcpSocket>
#include <QTimer>
#include <algorithm>

namespace {
const char kRealm[] = "KVision";
const int kMaxRequestBytes = 16 * 1024;
const int kMaxConnections = 32;
const int kRequestTimeoutMs = 10000;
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
}

RemoteControl::RemoteControl(QObject *parent)
    : QObject(parent)
{
    connect(&m_server, &QTcpServer::newConnection, this, &RemoteControl::onConnection);
}

void RemoteControl::setLastError(const QString &err)
{
    if (m_lastError != err) {
        m_lastError = err;
        emit lastErrorChanged();
    }
}

QStringList RemoteControl::addresses() const
{
    QStringList result;
    if (running()) {
        const quint16 port = m_server.serverPort();
        for (const QHostAddress &address : QNetworkInterface::allAddresses()) {
            if (address.protocol() == QAbstractSocket::IPv4Protocol && !address.isLoopback() && isPrivateNetwork(address)) {
                result << QStringLiteral("http://%1:%2").arg(address.toString()).arg(port);
            }
        }
        if (result.isEmpty()) {
            result << QStringLiteral("http://127.0.0.1:%1").arg(port);
        }
    }
    return result;
}

QString RemoteControl::hashPassword(const QString &username, const QString &password) const
{
    return QString::fromLatin1(md5Hex(username.toUtf8() + ':' + kRealm + ':' + password.toUtf8()));
}

bool RemoteControl::start(int port, const QString &username, const QString &passwordHash)
{
    stop();
    if (username.isEmpty() || passwordHash.size() != 32 || port < 1024 || port > 65535) {
        setLastError(QStringLiteral("Invalid username, password, or port (1024-65535)."));
        return false;
    }
    m_username = username;
    m_passwordHash = passwordHash.toLatin1();
    if (!m_server.listen(QHostAddress::Any, static_cast<quint16>(port))) {
        const QString err = m_server.errorString();
        setLastError(err);
        qWarning() << "[Remote] Could not listen on port" << port << err;
        return false;
    }
    setLastError(QString());
    qInfo() << "[Remote] Listening on port" << port;
    emit runningChanged();
    return true;
}

void RemoteControl::stop()
{
    if (!running()) {
        return;
    }
    m_server.close();
    m_nonces.clear();
    m_failures.clear();
    qInfo() << "[Remote] Stopped";
    emit runningChanged();
}

void RemoteControl::onConnection()
{
    while (QTcpSocket *socket = m_server.nextPendingConnection()) {
        if (m_connections >= kMaxConnections || !isPrivateNetwork(normalized(socket->peerAddress()))) {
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
    if (!validLength || length < 0 || headerEnd + 4 + length > kMaxRequestBytes) {
        respond(socket, 413, "text/plain", "Request too large");
        return;
    }
    if (data.size() < headerEnd + 4 + length) {
        return;
    }
    request.body = data.mid(headerEnd + 4, length);
    socket->readAll();
    handle(socket, request);
}

void RemoteControl::handle(QTcpSocket *socket, const Request &request)
{
    const qint64 now = QDateTime::currentMSecsSinceEpoch();
    const QString peer = normalized(socket->peerAddress()).toString();
    if (m_failures.value(peer).blockedUntilMs > now) {
        respond(socket, 429, "text/plain", "Too many wrong passwords. Try again in a minute.");
        return;
    }

    switch (authenticate(request)) {
    case Auth::Ok:
        m_failures.remove(peer);
        break;
    case Auth::Wrong: {
        Failures &failures = m_failures[peer];
        if (++failures.count >= kMaxFailures) {
            failures.count = 0;
            failures.blockedUntilMs = now + kBlockMs;
            qWarning().noquote() << "[Remote]" << peer << "blocked for 60s after" << kMaxFailures << "wrong passwords";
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
    } else if (request.method == "POST" && request.target == "/api/command") {
        if (request.headers.value("x-kvision") != "1") {
            respond(socket, 403, "text/plain", "Forbidden");
            return;
        }
        const QJsonObject command = QJsonDocument::fromJson(request.body).object();
        const QString name = command.value(QStringLiteral("name")).toString();
        const QString value = command.value(QStringLiteral("value")).toVariant().toString();
        qInfo().noquote() << "[Remote] Command" << name << value << "from" << peer;
        respond(socket, 200, "application/json", "{\"ok\":true}");
        QTimer::singleShot(100, this, [this, name, value]() { emit commandReceived(name, value); });
    } else {
        respond(socket, 404, "text/plain", "Not found");
    }
}

RemoteControl::Auth RemoteControl::authenticate(const Request &request)
{
    const QByteArray header = request.headers.value("authorization");
    if (!header.toLower().startsWith("digest ")) {
        return Auth::Missing;
    }
    const QHash<QByteArray, QByteArray> fields = parseDigest(header.mid(7));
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
                  "Content-Security-Policy: default-src 'self' 'unsafe-inline'; frame-ancestors 'none'\r\n"
                  + extraHeaders + "\r\n" + body);
    socket->disconnectFromHost();
}
