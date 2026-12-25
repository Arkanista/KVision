#ifndef REMOTEAUDITLOG_H
#define REMOTEAUDITLOG_H

#include <QString>
#include <QVariantList>
#include <QVector>

struct RemoteAuditEntry {
    qint64 timestampMs = 0;
    QString isoTime;
    QString category; // "auth" | "action" | "blocked" | "system"
    QString type;     // "login_ok" | "login_fail" | "login_locked" | "ip_blocked" | "command" | "grid_snapshots" | "config_export" | "config_import" | "server_start" | "server_stop"
    QString ip;
    QString user;
    QString action;
    QString detail;
};

class RemoteAuditLog
{
public:
    static constexpr int kDefaultRetentionDays = 30;
    static constexpr int kMinRetentionDays = 1;
    static constexpr int kMaxRetentionDays = 3650;
    static constexpr int kMaxEntries = 10000;
    static constexpr int kRewriteThresholdEntries = 10500;

    RemoteAuditLog() = default;

    void setFilePath(const QString &path);
    QString filePath() const { return m_filePath; }

    void setRetentionDays(int days);
    int retentionDays() const { return m_retentionDays; }

    void loadAndPrune(qint64 nowMs = 0);
    void append(const QString &category,
                const QString &type,
                const QString &ip,
                const QString &user,
                const QString &action,
                const QString &detail,
                qint64 nowMs = 0);

    int count() const { return m_entries.size(); }
    QVariantList query(const QString &categoryFilter, const QString &searchText, int limit = 300) const;

private:
    static QString sanitizeField(const QString &value, int maxLen = 256);
    static int clampRetention(int days);
    bool pruneInMemory(qint64 nowMs);
    void rewriteFile() const;
    void appendLineToFile(const RemoteAuditEntry &entry) const;

    QString m_filePath;
    int m_retentionDays = kDefaultRetentionDays;
    bool m_loaded = false;
    QVector<RemoteAuditEntry> m_entries;
};

#endif // REMOTEAUDITLOG_H
