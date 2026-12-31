#ifndef SDKSESSIONREGISTRY_H
#define SDKSESSIONREGISTRY_H

#include <QHash>
#include <QString>
#include <QVector>

// SDK-independent ref-counted session table used by unit tests and HikvisionManager-style
// session managers to verify acquire/release/invalidate semantics under concurrency.
template <typename HandleT = long>
class SdkSessionRegistry
{
public:
    struct Entry {
        HandleT userId = static_cast<HandleT>(-1);
        int port = 8000;
        QString username;
        QString password;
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
            if (existing.port == port && existing.username == username && existing.password == password) {
                if (refCounted) {
                    existing.refCount++;
                }
                return {existing.userId, false};
            }
        } else if (refCounted && m_sharedSessions.contains(key)) {
            Entry &existingShared = m_sharedSessions[key];
            if (existingShared.port == port && existingShared.username == username && existingShared.password == password) {
                existingShared.refCount++;
                return {existingShared.userId, true};
            }
        }
        return {};
    }

    // Replaces any existing primary session for key; returns handle to log out immediately if refCount == 0.
    HandleT insertPrimary(const QString &key, const Entry &entry)
    {
        HandleT immediateLogout = kInvalidHandle;
        if (m_sessions.contains(key)) {
            immediateLogout = retireOrReturnLogout(m_sessions.take(key));
        }
        m_sessions.insert(key, entry);
        return immediateLogout;
    }

    void insertShared(const QString &key, const Entry &entry)
    {
        if (m_sharedSessions.contains(key)) {
            Entry old = m_sharedSessions.take(key);
            if (old.refCount > 0) {
                m_retiredRefs[old.userId] += old.refCount;
            }
        }
        m_sharedSessions.insert(key, entry);
    }

    // Releases a lease; returns handle to log out immediately when the last ref on a retired/shared session drops.
    HandleT release(const QString &key, const Lease &lease)
    {
        if (lease.userId < 0) {
            return kInvalidHandle;
        }
        if (m_retiredRefs.contains(lease.userId)) {
            const int remaining = --m_retiredRefs[lease.userId];
            if (remaining <= 0) {
                m_retiredRefs.remove(lease.userId);
                return lease.userId;
            }
            return kInvalidHandle;
        }
        if (lease.isShared) {
            if (m_sharedSessions.contains(key)) {
                Entry &session = m_sharedSessions[key];
                if (session.userId == lease.userId) {
                    session.refCount--;
                    if (session.refCount <= 0) {
                        const HandleT sid = session.userId;
                        m_sharedSessions.remove(key);
                        return sid;
                    }
                }
            }
        } else if (m_sessions.contains(key)) {
            Entry &session = m_sessions[key];
            if (session.userId == lease.userId && session.refCount > 0) {
                session.refCount--;
            }
        }
        return kInvalidHandle;
    }

    // Removes a session from active lookups; if refCount > 0, defers logout into m_retiredRefs.
    bool invalidate(const QString &key, HandleT userId, HandleT *immediateLogoutOut = nullptr)
    {
        HandleT immediateLogout = kInvalidHandle;
        bool removed = false;
        if (m_sessions.contains(key)) {
            const Entry &existing = m_sessions.value(key);
            if (userId < 0 || existing.userId == userId) {
                immediateLogout = retireOrReturnLogout(m_sessions.take(key));
                removed = true;
            }
        } else if (m_sharedSessions.contains(key)) {
            const Entry &existingShared = m_sharedSessions.value(key);
            if (userId < 0 || existingShared.userId == userId) {
                immediateLogout = retireOrReturnLogout(m_sharedSessions.take(key));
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
    HandleT retireOrReturnLogout(const Entry &oldEntry)
    {
        if (oldEntry.refCount > 0) {
            m_retiredRefs[oldEntry.userId] += oldEntry.refCount;
            return kInvalidHandle;
        }
        return oldEntry.userId;
    }

    QHash<QString, Entry> m_sessions;
    QHash<QString, Entry> m_sharedSessions;
    QHash<HandleT, int> m_retiredRefs;
};

#endif // SDKSESSIONREGISTRY_H
