#include "remoteauditlog.h"

#include <QDateTime>
#include <QDebug>
#include <QDir>
#include <QFile>
#include <QFileDevice>
#include <QFileInfo>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonParseError>
#include <QVariantMap>

namespace {
constexpr qint64 kMsPerDay = 86400LL * 1000LL;
}

int RemoteAuditLog::clampRetention(int days)
{
    if (days < kMinRetentionDays) {
        return kMinRetentionDays;
    }
    if (days > kMaxRetentionDays) {
        return kMaxRetentionDays;
    }
    return days;
}

QString RemoteAuditLog::sanitizeField(const QString &value, int maxLen)
{
    QString out = value;
    out.replace(QLatin1Char('\r'), QLatin1Char(' '));
    out.replace(QLatin1Char('\n'), QLatin1Char(' '));
    out.replace(QLatin1Char('\t'), QLatin1Char(' '));
    out = out.trimmed();
    if (out.size() > maxLen) {
        out = out.left(maxLen);
    }
    return out;
}

void RemoteAuditLog::setFilePath(const QString &path)
{
    m_filePath = path;
}

void RemoteAuditLog::setRetentionDays(int days)
{
    const int clamped = clampRetention(days);
    if (m_retentionDays == clamped) {
        return;
    }
    m_retentionDays = clamped;
    if (m_loaded) {
        const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
        if (pruneInMemory(nowMs)) {
            rewriteFile();
        }
    }
}

bool RemoteAuditLog::pruneInMemory(qint64 nowMs)
{
    const qint64 effectiveNow = (nowMs > 0) ? nowMs : QDateTime::currentMSecsSinceEpoch();
    const qint64 cutoffMs = effectiveNow - static_cast<qint64>(m_retentionDays) * kMsPerDay;
    const int originalSize = m_entries.size();

    QVector<RemoteAuditEntry> kept;
    kept.reserve(originalSize);
    for (const RemoteAuditEntry &entry : m_entries) {
        if (entry.timestampMs >= cutoffMs) {
            kept.append(entry);
        }
    }

    if (kept.size() > kMaxEntries) {
        const int dropCount = kept.size() - kMaxEntries;
        kept.remove(0, dropCount);
    }

    const bool changed = (kept.size() != originalSize);
    m_entries = std::move(kept);
    return changed;
}

void RemoteAuditLog::loadAndPrune(qint64 nowMs)
{
    m_entries.clear();
    m_loaded = true;

    if (m_filePath.isEmpty()) {
        return;
    }

    QFile file(m_filePath);
    bool hadInvalidLines = false;
    if (file.exists() && file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        while (!file.atEnd()) {
            const QByteArray line = file.readLine().trimmed();
            if (line.isEmpty()) {
                continue;
            }
            QJsonParseError err;
            const QJsonDocument doc = QJsonDocument::fromJson(line, &err);
            if (err.error != QJsonParseError::NoError || !doc.isObject()) {
                hadInvalidLines = true;
                continue;
            }
            const QJsonObject obj = doc.object();
            RemoteAuditEntry entry;
            entry.timestampMs = static_cast<qint64>(obj.value(QStringLiteral("ts")).toDouble(0));
            if (entry.timestampMs <= 0) {
                hadInvalidLines = true;
                continue;
            }
            entry.isoTime = obj.value(QStringLiteral("iso")).toString();
            if (entry.isoTime.isEmpty()) {
                entry.isoTime = QDateTime::fromMSecsSinceEpoch(entry.timestampMs).toString(QStringLiteral("yyyy-MM-dd HH:mm:ss"));
            }
            entry.category = obj.value(QStringLiteral("cat")).toString();
            entry.type = obj.value(QStringLiteral("type")).toString();
            entry.ip = obj.value(QStringLiteral("ip")).toString();
            entry.user = obj.value(QStringLiteral("user")).toString();
            entry.action = obj.value(QStringLiteral("action")).toString();
            entry.detail = obj.value(QStringLiteral("detail")).toString();
            m_entries.append(entry);
        }
        file.close();
    }

    const bool pruned = pruneInMemory(nowMs);
    if (pruned || hadInvalidLines) {
        rewriteFile();
    }
}

void RemoteAuditLog::rewriteFile() const
{
    if (m_filePath.isEmpty()) {
        return;
    }

    const QFileInfo fi(m_filePath);
    QDir().mkpath(fi.absolutePath());

    const QString tmpPath = m_filePath + QStringLiteral(".tmp");
    QFile::remove(tmpPath);
    QFile tmp(tmpPath);
    if (!tmp.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        return;
    }

    for (const RemoteAuditEntry &entry : m_entries) {
        QJsonObject obj;
        obj.insert(QStringLiteral("ts"), static_cast<double>(entry.timestampMs));
        obj.insert(QStringLiteral("iso"), entry.isoTime);
        obj.insert(QStringLiteral("cat"), entry.category);
        obj.insert(QStringLiteral("type"), entry.type);
        obj.insert(QStringLiteral("ip"), entry.ip);
        obj.insert(QStringLiteral("user"), entry.user);
        obj.insert(QStringLiteral("action"), entry.action);
        obj.insert(QStringLiteral("detail"), entry.detail);
        tmp.write(QJsonDocument(obj).toJson(QJsonDocument::Compact));
        tmp.write("\n");
    }
    tmp.flush();
    tmp.close();

    QFile::setPermissions(tmpPath, QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    QFile::remove(m_filePath);
    QFile::rename(tmpPath, m_filePath);
    QFile::setPermissions(m_filePath, QFileDevice::ReadOwner | QFileDevice::WriteOwner);
}

void RemoteAuditLog::appendLineToFile(const RemoteAuditEntry &entry) const
{
    if (m_filePath.isEmpty()) {
        return;
    }

    const QFileInfo fi(m_filePath);
    const bool existed = fi.exists();
    if (!existed) {
        QDir().mkpath(fi.absolutePath());
    }

    QFile file(m_filePath);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Append)) {
        return;
    }

    QJsonObject obj;
    obj.insert(QStringLiteral("ts"), static_cast<double>(entry.timestampMs));
    obj.insert(QStringLiteral("iso"), entry.isoTime);
    obj.insert(QStringLiteral("cat"), entry.category);
    obj.insert(QStringLiteral("type"), entry.type);
    obj.insert(QStringLiteral("ip"), entry.ip);
    obj.insert(QStringLiteral("user"), entry.user);
    obj.insert(QStringLiteral("action"), entry.action);
    obj.insert(QStringLiteral("detail"), entry.detail);

    file.write(QJsonDocument(obj).toJson(QJsonDocument::Compact));
    file.write("\n");
    file.flush();
    file.close();

    if (!existed) {
        QFile::setPermissions(m_filePath, QFileDevice::ReadOwner | QFileDevice::WriteOwner);
    }
}

void RemoteAuditLog::append(const QString &category,
                            const QString &type,
                            const QString &ip,
                            const QString &user,
                            const QString &action,
                            const QString &detail,
                            qint64 nowMs)
{
    const qint64 ts = (nowMs > 0) ? nowMs : QDateTime::currentMSecsSinceEpoch();

    RemoteAuditEntry entry;
    entry.timestampMs = ts;
    entry.isoTime = QDateTime::fromMSecsSinceEpoch(ts).toString(QStringLiteral("yyyy-MM-dd HH:mm:ss"));
    entry.category = sanitizeField(category, 32);
    entry.type = sanitizeField(type, 32);
    entry.ip = sanitizeField(ip, 64);
    entry.user = sanitizeField(user, 64);
    entry.action = sanitizeField(action, 64);
    entry.detail = sanitizeField(detail, 256);

    m_entries.append(entry);

    qDebug().noquote() << QStringLiteral("[RemoteAudit] %1 %2 ip=%3 user=%4 action=%5 detail=%6")
                              .arg(entry.isoTime,
                                   entry.type,
                                   entry.ip,
                                   entry.user.isEmpty() ? QStringLiteral("-") : entry.user,
                                   entry.action,
                                   entry.detail);

    if (m_entries.size() > kRewriteThresholdEntries) {
        pruneInMemory(ts);
        rewriteFile();
    } else {
        appendLineToFile(entry);
    }
}

QVariantList RemoteAuditLog::query(const QString &categoryFilter, const QString &searchText, int limit) const
{
    const QString cat = categoryFilter.trimmed().toLower();
    const bool filterCat = (!cat.isEmpty() && cat != QLatin1String("all"));
    const QString q = searchText.trimmed().toLower();
    const int effectiveLimit = (limit > 0) ? limit : 300;

    QVariantList result;
    for (int i = m_entries.size() - 1; i >= 0 && result.size() < effectiveLimit; --i) {
        const RemoteAuditEntry &e = m_entries.at(i);
        if (filterCat && e.category.toLower() != cat) {
            continue;
        }
        if (!q.isEmpty()) {
            const bool matched = e.ip.toLower().contains(q)
                || e.user.toLower().contains(q)
                || e.action.toLower().contains(q)
                || e.detail.toLower().contains(q)
                || e.type.toLower().contains(q)
                || e.isoTime.toLower().contains(q);
            if (!matched) {
                continue;
            }
        }

        result.append(QVariantMap{
            { QStringLiteral("ts"), e.timestampMs },
            { QStringLiteral("iso"), e.isoTime },
            { QStringLiteral("cat"), e.category },
            { QStringLiteral("type"), e.type },
            { QStringLiteral("ip"), e.ip },
            { QStringLiteral("user"), e.user },
            { QStringLiteral("action"), e.action },
            { QStringLiteral("detail"), e.detail }
        });
    }
    return result;
}
