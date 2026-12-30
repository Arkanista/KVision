#ifndef SDKLOGINGUARD_H
#define SDKLOGINGUARD_H

#include <QHash>
#include <QString>

class SdkLoginGuard
{
public:
    static constexpr qint64 kDefaultAuthFailureCooldownMs = 300000;   // 5 minutes
    static constexpr qint64 kDefaultAccountLockedCooldownMs = 300000; // 5 minutes

    static constexpr int kErrorPasswordError = 1;  // NET_DVR_PASSWORD_ERROR
    static constexpr int kErrorUserNotExist = 47;  // NET_DVR_USERNOTEXIST
    static constexpr int kErrorUserLocked = 153;   // NET_DVR_USER_LOCKED

    struct CheckResult {
        bool allowed = true;
        int errorCode = 0;
        qint64 remainingMs = 0;
    };

    explicit SdkLoginGuard(qint64 authFailureCooldownMs = kDefaultAuthFailureCooldownMs,
                           qint64 accountLockedCooldownMs = kDefaultAccountLockedCooldownMs);

    static bool isAuthOrLockoutError(int errorCode);

    CheckResult check(const QString &ip,
                      int port,
                      const QString &username,
                      const QString &password,
                      qint64 nowMs);

    void recordFailure(const QString &ip,
                       int port,
                       const QString &username,
                       const QString &password,
                       int errorCode,
                       qint64 nowMs);

    void clearForHost(const QString &ip);
    void clearAll();

private:
    struct Entry {
        QString host;
        int port = 8000;
        QString username;
        QString password;
        int errorCode = 0;
        qint64 blockedUntilMs = 0;
    };

    static QString normalizeHost(const QString &ip);
    static int effectivePort(int port);
    static QString makeKey(const QString &normalizedHost, int port);

    qint64 m_authFailureCooldownMs;
    qint64 m_accountLockedCooldownMs;
    QHash<QString, Entry> m_entries;
};

#endif // SDKLOGINGUARD_H
