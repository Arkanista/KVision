#ifndef SDKSESSIONREGISTRY_H
#define SDKSESSIONREGISTRY_H

#include <QHash>
#include <QString>
#include <QVector>

// SDK-independent ref-counted session table used by both HikvisionManager (production)
// and tests/test_session_and_utils.cpp (unit tests). All callers must hold their own mutex.
template <typename HandleT = long, typename PayloadT = int>
class SdkSessionRegistry
{
public:
    struct Entry {
        HandleT userId = static_cast<HandleT>(-1);
        int port = 8000;
        QString username;
        QString password;
        PayloadT payload{};
        int refCount = 0;
    };

    struct Lease {
        HandleT userId = static_cast<HandleT>(-1);
        bool isShared = false;
    };

    static constexpr HandleT kInvalidHandle = static_cast<HandleT>(-1);

    Lease tryAcquireExisting(const QString &key, int port, const QString &username, const QString &password, bool refCounted)
    {
        if (m_sessions.contains(key)) {
            Entry &existing = m_sessions[key];
            if (matches(existing, port, username, password)) {
                if (refCounted) {
                    existing.refCount++;
                }
                return {existing.userId, false};
            }
        } else if (refCounted && m_sharedSessions.contains(key)) {
            Entry &existingShared = m_sharedSessions[key];
            if (matches(existingShared, port, username, password)) {
                existingShared.refCount++;
                return {existingShared.userId, true};
            }
        }
        return {};
    }

    HandleT tryAcquireShared(const QString &key, int port, const QString &username, const QString &password,
                             PayloadT *payloadOut = nullptr, int *newRefCountOut = nullptr)
    {
        if (!m_sharedSessions.contains(key)) {
            return kInvalidHandle;
        }
        Entry &session = m_sharedSessions[key];
        if (!matches(session, port, username, password)) {
            return kInvalidHandle;
        }
        session.refCount++;
        if (payloadOut) {
            *payloadOut = session.payload;
        }
        if (newRefCountOut) {
            *newRefCountOut = session.refCount;
        }
        return session.userId;
    }

    bool matchesAny(const QString &key, int port, const QString &username, const QString &password) const
    {
        if (m_sessions.contains(key) && matches(m_sessions.value(key), port, username, password)) {
            return true;
        }
        if (m_sharedSessions.contains(key) && matches(m_sharedSessions.value(key), port, username, password)) {
            return true;
        }
        return false;
    }

    bool getPayload(const QString &key, PayloadT *payloadOut) const
    {
        if (m_sessions.contains(key)) {
            if (payloadOut) {
                *payloadOut = m_sessions.value(key).payload;
            }
            return true;
        }
        if (m_sharedSessions.contains(key)) {
            if (payloadOut) {
                *payloadOut = m_sharedSessions.value(key).payload;
            }
            return true;
        }
        return false;
    }

    // Replaces any existing primary session for key; returns handle to log out immediately if refCount == 0.
    HandleT insertPrimary(const QString &key, const Entry &entry, int *retiredRefsOut = nullptr)
    {
        const HandleT immediateLogout = retireOrRemovePrimary(key, retiredRefsOut);
        m_sessions.insert(key, entry);
        return immediateLogout;
    }

    HandleT insertShared(const QString &key, const Entry &entry, int *retiredRefsOut = nullptr)
    {
        const HandleT immediateLogout = retireOrRemoveShared(key, retiredRefsOut);
        m_sharedSessions.insert(key, entry);
        return immediateLogout;
    }

    HandleT retireOrRemovePrimary(const QString &key, int *retiredRefsOut = nullptr, HandleT *retiredIdOut = nullptr)
    {
        if (!m_sessions.contains(key)) {
            return kInvalidHandle;
        }
        const Entry oldEntry = m_sessions.take(key);
        return retireOrReturnLogout(oldEntry, retiredRefsOut, retiredIdOut);
    }

    HandleT retireOrRemoveShared(const QString &key, int *retiredRefsOut = nullptr, HandleT *retiredIdOut = nullptr)
    {
        if (!m_sharedSessions.contains(key)) {
            return kInvalidHandle;
        }
        const Entry oldEntry = m_sharedSessions.take(key);
        return retireOrReturnLogout(oldEntry, retiredRefsOut, retiredIdOut);
    }

    // Releases a lease; returns handle to log out immediately when the last ref on a retired/shared session drops.
    HandleT release(const QString &key, const Lease &lease)
    {
        if (lease.userId < 0) {
            return kInvalidHandle;
        }
        if (m_retiredRefs.contains(lease.userId)) {
            return decrementRetired(lease.userId);
        }
        if (lease.isShared) {
            return releaseShared(key, lease.userId);
        }
        if (m_sessions.contains(key)) {
            Entry &session = m_sessions[key];
            if (session.userId == lease.userId && session.refCount > 0) {
                session.refCount--;
            }
        }
        return kInvalidHandle;
    }

    HandleT releaseShared(const QString &key, HandleT userId, int *newRefCountOut = nullptr)
    {
        if (userId >= 0 && m_retiredRefs.contains(userId)) {
            return decrementRetired(userId);
        }
        if (!m_sharedSessions.contains(key)) {
            return kInvalidHandle;
        }
        Entry &session = m_sharedSessions[key];
        if (userId < 0 || session.userId == userId) {
            session.refCount--;
            if (newRefCountOut) {
                *newRefCountOut = session.refCount;
            }
            if (session.refCount <= 0) {
                const HandleT sid = session.userId;
                m_sharedSessions.remove(key);
                return sid;
            }
        }
        return kInvalidHandle;
    }

    HandleT forceReleaseShared(const QString &key, HandleT userId, int *retiredRefsOut = nullptr, HandleT *retiredIdOut = nullptr)
    {
        if (userId >= 0 && m_retiredRefs.contains(userId)) {
            return decrementRetired(userId);
        }
        if (!m_sharedSessions.contains(key)) {
            return kInvalidHandle;
        }
        const Entry &session = m_sharedSessions.value(key);
        if (userId >= 0 && session.userId != userId) {
            return kInvalidHandle;
        }
        const HandleT sid = session.userId;
        const int remaining = (userId >= 0) ? (session.refCount - 1) : 0;
        m_sharedSessions.remove(key);
        if (remaining > 0) {
            m_retiredRefs[sid] += remaining;
            if (retiredRefsOut) *retiredRefsOut = remaining;
            if (retiredIdOut) *retiredIdOut = sid;
            return kInvalidHandle;
        }
        return sid;
    }

    // Removes a session from active lookups; if refCount > 0, defers logout into m_retiredRefs.
    bool invalidate(const QString &key, HandleT userId, HandleT *immediateLogoutOut = nullptr,
                    int *retiredRefsOut = nullptr, HandleT *retiredIdOut = nullptr)
    {
        HandleT immediateLogout = kInvalidHandle;
        bool removed = false;
        if (m_sessions.contains(key)) {
            const Entry &existing = m_sessions.value(key);
            if (userId < 0 || existing.userId == userId) {
                immediateLogout = retireOrReturnLogout(m_sessions.take(key), retiredRefsOut, retiredIdOut);
                removed = true;
            }
        } else if (m_sharedSessions.contains(key)) {
            const Entry &existingShared = m_sharedSessions.value(key);
            if (userId < 0 || existingShared.userId == userId) {
                immediateLogout = retireOrReturnLogout(m_sharedSessions.take(key), retiredRefsOut, retiredIdOut);
                removed = true;
            }
        }
        if (immediateLogoutOut) {
            *immediateLogoutOut = immediateLogout;
        }
        return removed;
    }

    bool isLogged(const QString &key) const
    {
        return m_sessions.contains(key) || m_sharedSessions.contains(key);
    }

    int retiredCount() const
    {
        return m_retiredRefs.size();
    }

    QVector<HandleT> drainAll()
    {
        QVector<HandleT> ids;
        for (auto it = m_sessions.cbegin(); it != m_sessions.cend(); ++it) {
            if (it->userId >= 0) ids.append(it->userId);
        }
        for (auto it = m_sharedSessions.cbegin(); it != m_sharedSessions.cend(); ++it) {
            if (it->userId >= 0) ids.append(it->userId);
        }
        for (auto it = m_retiredRefs.cbegin(); it != m_retiredRefs.cend(); ++it) {
            if (it.key() >= 0) ids.append(it.key());
        }
        m_sessions.clear();
        m_sharedSessions.clear();
        m_retiredRefs.clear();
        return ids;
    }

private:
    static bool matches(const Entry &e, int port, const QString &username, const QString &password)
    {
        return e.port == port && e.username == username && e.password == password;
    }

    HandleT decrementRetired(HandleT userId)
    {
        const int remaining = --m_retiredRefs[userId];
        if (remaining <= 0) {
            m_retiredRefs.remove(userId);
            return userId;
        }
        return kInvalidHandle;
    }

    HandleT retireOrReturnLogout(const Entry &oldEntry, int *retiredRefsOut = nullptr, HandleT *retiredIdOut = nullptr)
    {
        if (oldEntry.refCount > 0) {
            m_retiredRefs[oldEntry.userId] += oldEntry.refCount;
            if (retiredRefsOut) *retiredRefsOut = oldEntry.refCount;
            if (retiredIdOut) *retiredIdOut = oldEntry.userId;
            return kInvalidHandle;
        }
        return oldEntry.userId;
    }

    QHash<QString, Entry> m_sessions;
    QHash<QString, Entry> m_sharedSessions;
    QHash<HandleT, int> m_retiredRefs;
};

#endif // SDKSESSIONREGISTRY_H
