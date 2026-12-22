#ifndef REMOTECONTROL_H
#define REMOTECONTROL_H

#include <QHash>
#include <QObject>
#include <QSet>
#include <QStringList>
#include <QTcpServer>
#include <QVariantMap>

class QTcpSocket;

// Disabled-by-default LAN-only HTTP web server for controlling KVision from a browser.
//  - Off until explicitly started with a username and pre-hashed password (RFC 7616 MD5 A1).
//  - HTTP Digest auth: plaintext password is never stored or transmitted over the network.
//  - Private/loopback networks only; 5 failed attempts block that IP for 60 seconds.
class RemoteControl : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool running READ running NOTIFY runningChanged)
    Q_PROPERTY(QStringList addresses READ addresses NOTIFY runningChanged)
    Q_PROPERTY(QString lastError READ lastError NOTIFY lastErrorChanged)

public:
    explicit RemoteControl(QObject *parent = nullptr);

    bool running() const { return m_server.isListening(); }
    QStringList addresses() const;
    QString lastError() const { return m_lastError; }

    Q_INVOKABLE QString hashPassword(const QString &username, const QString &password) const;
    Q_INVOKABLE bool start(int port, const QString &username, const QString &passwordHash);
    Q_INVOKABLE void stop();
    Q_INVOKABLE void setStatus(const QVariantMap &status) { m_status = status; }

signals:
    void runningChanged();
    void lastErrorChanged();
    void statusRequested();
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
    void onConnection();
    void onReadyRead(QTcpSocket *socket);
    void handle(QTcpSocket *socket, const Request &request);
    Auth authenticate(const Request &request);
    QByteArray challenge(bool stale);
    static void respond(QTcpSocket *socket, int code, const QByteArray &type, const QByteArray &body,
                        const QByteArray &extraHeaders = QByteArray());

    QTcpServer m_server;
    QString m_username;
    QByteArray m_passwordHash;
    QString m_lastError;
    QVariantMap m_status;
    QHash<QByteArray, Nonce> m_nonces;
    QHash<QString, Failures> m_failures;
    int m_connections = 0;
};

#endif // REMOTECONTROL_H
