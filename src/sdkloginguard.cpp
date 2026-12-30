#include "sdkloginguard.h"

SdkLoginGuard::SdkLoginGuard(qint64 authFailureCooldownMs, qint64 accountLockedCooldownMs)
    : m_authFailureCooldownMs(authFailureCooldownMs)
    , m_accountLockedCooldownMs(accountLockedCooldownMs)
{
}

bool SdkLoginGuard::isAuthOrLockoutError(int errorCode)
{
    return errorCode == kErrorPasswordError
        || errorCode == kErrorUserNotExist
        || errorCode == kErrorUserLocked;
}

bool SdkLoginGuard::isStaleSessionError(int errorCode)
{
    return errorCode == kErrorNetworkFailConnect
        || errorCode == kErrorNetworkSendError
        || errorCode == kErrorNetworkRecvError
        || errorCode == kErrorNetworkRecvTimeout
        || errorCode == kErrorOrderError
        || errorCode == kErrorSocketCloseError
        || errorCode == kErrorUserNotSuccLogin
        || errorCode == kErrorInvalidUserId;
}

QString SdkLoginGuard::normalizeHost(const QString &ip)
{
    return ip.trimmed().toLower();
}

int SdkLoginGuard::effectivePort(int port)
{
    return port > 0 ? port : 8000;
}

QString SdkLoginGuard::makeKey(const QString &normalizedHost, int port)
{
    return QStringLiteral("%1:%2").arg(normalizedHost).arg(port);
}

SdkLoginGuard::CheckResult SdkLoginGuard::check(const QString &ip,
                                                int port,
                                                const QString &username,
                                                const QString &password,
                                                qint64 nowMs)
{
    const QString host = normalizeHost(ip);
    if (host.isEmpty()) {
        return {};
    }

    const int portNum = effectivePort(port);
    const QString key = makeKey(host, portNum);
    auto it = m_entries.find(key);
    if (it == m_entries.end()) {
        return {};
    }

    if (nowMs >= it->blockedUntilMs) {
        m_entries.erase(it);
        return {};
    }

    const QString cleanUser = username.trimmed();
    if (it->errorCode == kErrorUserLocked) {
        // Hikvision Illegal Login Lock blocks the (username, client source IP) pair regardless of password.
        if (it->username == cleanUser) {
            return {false, it->errorCode, it->blockedUntilMs - nowMs};
        }
        return {};
    }

    // Wrong password / unknown user: block only the exact failing credentials.
    if (it->username == cleanUser && it->password == password) {
        return {false, it->errorCode, it->blockedUntilMs - nowMs};
    }
    return {};
}

void SdkLoginGuard::recordFailure(const QString &ip,
                                  int port,
                                  const QString &username,
                                  const QString &password,
                                  int errorCode,
                                  qint64 nowMs)
{
    const QString host = normalizeHost(ip);
    if (host.isEmpty() || !isAuthOrLockoutError(errorCode)) {
        return;
    }

    const qint64 cooldownMs = (errorCode == kErrorUserLocked)
                            ? m_accountLockedCooldownMs
                            : m_authFailureCooldownMs;
    if (cooldownMs <= 0) {
        return;
    }

    const int portNum = effectivePort(port);
    Entry entry;
    entry.host = host;
    entry.port = portNum;
    entry.username = username.trimmed();
    entry.password = password;
    entry.errorCode = errorCode;
    entry.blockedUntilMs = nowMs + cooldownMs;

    m_entries.insert(makeKey(host, portNum), entry);
}

void SdkLoginGuard::clearForHost(const QString &ip)
{
    const QString host = normalizeHost(ip);
    if (host.isEmpty()) {
        return;
    }

    for (auto it = m_entries.begin(); it != m_entries.end(); ) {
        if (it->host == host) {
            it = m_entries.erase(it);
        } else {
            ++it;
        }
    }
}

void SdkLoginGuard::clearAll()
{
    m_entries.clear();
}
