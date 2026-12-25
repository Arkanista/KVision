#include <gtest/gtest.h>

#include "../../../remoteauditlog.h"

#include <QDir>
#include <QTemporaryDir>

namespace {
constexpr qint64 kDayMs = 86400LL * 1000LL;
}

TEST(RemoteAuditLog, AppendAndReloadPersistsToDisk)
{
    QTemporaryDir tmpDir;
    ASSERT_TRUE(tmpDir.isValid());
    const QString path = QDir(tmpDir.path()).filePath(QStringLiteral("remote_audit.jsonl"));

    const qint64 nowMs = 1800000000000LL;
    RemoteAuditLog log;
    log.setFilePath(path);
    log.loadAndPrune(nowMs);
    log.append(QStringLiteral("auth"), QStringLiteral("login_ok"),
               QStringLiteral("10.0.0.5"), QStringLiteral("admin"),
               QStringLiteral("login"), QStringLiteral("HTTPS session"), nowMs - 1000);
    log.append(QStringLiteral("action"), QStringLiteral("command"),
               QStringLiteral("10.0.0.5"), QStringLiteral("admin"),
               QStringLiteral("layout"), QStringLiteral("2"), nowMs);

    EXPECT_EQ(log.count(), 2);

    RemoteAuditLog reloaded;
    reloaded.setFilePath(path);
    reloaded.loadAndPrune(nowMs);
    EXPECT_EQ(reloaded.count(), 2);

    const QVariantList rows = reloaded.query(QStringLiteral("all"), QString(), 10);
    ASSERT_EQ(rows.size(), 2);
    EXPECT_EQ(rows.at(0).toMap().value(QStringLiteral("type")).toString(), QStringLiteral("command"));
    EXPECT_EQ(rows.at(1).toMap().value(QStringLiteral("type")).toString(), QStringLiteral("login_ok"));
}

TEST(RemoteAuditLog, ThirtyDayRetentionPrunesExpiredEntriesAndRewritesDisk)
{
    QTemporaryDir tmpDir;
    ASSERT_TRUE(tmpDir.isValid());
    const QString path = QDir(tmpDir.path()).filePath(QStringLiteral("remote_audit.jsonl"));

    const qint64 nowMs = 1800000000000LL;
    RemoteAuditLog log;
    log.setFilePath(path);
    log.setRetentionDays(30);
    log.loadAndPrune(nowMs);

    log.append(QStringLiteral("auth"), QStringLiteral("login_fail"),
               QStringLiteral("192.168.1.9"), QStringLiteral("guest"),
               QStringLiteral("login"), QStringLiteral("expired"), nowMs - 31 * kDayMs);
    log.append(QStringLiteral("action"), QStringLiteral("command"),
               QStringLiteral("192.168.1.10"), QStringLiteral("admin"),
               QStringLiteral("fullscreen"), QStringLiteral("on"), nowMs - 29 * kDayMs);

    RemoteAuditLog reloaded;
    reloaded.setFilePath(path);
    reloaded.setRetentionDays(30);
    reloaded.loadAndPrune(nowMs);
    ASSERT_EQ(reloaded.count(), 1);
    EXPECT_EQ(reloaded.query(QStringLiteral("all"), QString()).at(0).toMap().value(QStringLiteral("action")).toString(),
              QStringLiteral("fullscreen"));
}

TEST(RemoteAuditLog, CategorySearchAndLimitWorkNewestFirst)
{
    RemoteAuditLog log;
    const qint64 nowMs = 1800000000000LL;
    log.loadAndPrune(nowMs);

    log.append(QStringLiteral("auth"), QStringLiteral("login_ok"), QStringLiteral("10.0.0.1"), QStringLiteral("Alice"), QStringLiteral("login"), QStringLiteral("HTTPS"), nowMs - 3000);
    log.append(QStringLiteral("blocked"), QStringLiteral("ip_blocked"), QStringLiteral("8.8.8.8"), QString(), QStringLiteral("acl-deny"), QStringLiteral("default-deny"), nowMs - 2000);
    log.append(QStringLiteral("action"), QStringLiteral("command"), QStringLiteral("10.0.0.1"), QStringLiteral("Alice"), QStringLiteral("layout"), QStringLiteral("3"), nowMs - 1000);
    log.append(QStringLiteral("action"), QStringLiteral("command"), QStringLiteral("10.0.0.2"), QStringLiteral("Bob"), QStringLiteral("stream-mode"), QStringLiteral("sub"), nowMs);

    EXPECT_EQ(log.query(QStringLiteral("auth"), QString()).size(), 1);
    EXPECT_EQ(log.query(QStringLiteral("blocked"), QString()).size(), 1);
    EXPECT_EQ(log.query(QStringLiteral("action"), QString()).size(), 2);

    const QVariantList alice = log.query(QStringLiteral("all"), QStringLiteral("alice"));
    ASSERT_EQ(alice.size(), 2);
    EXPECT_EQ(alice.at(0).toMap().value(QStringLiteral("action")).toString(), QStringLiteral("layout"));

    const QVariantList limited = log.query(QStringLiteral("all"), QString(), 2);
    ASSERT_EQ(limited.size(), 2);
    EXPECT_EQ(limited.at(0).toMap().value(QStringLiteral("user")).toString(), QStringLiteral("Bob"));
    EXPECT_EQ(limited.at(1).toMap().value(QStringLiteral("user")).toString(), QStringLiteral("Alice"));
}

TEST(RemoteAuditLog, RetentionDaysAreClampedToValidBounds)
{
    RemoteAuditLog log;
    EXPECT_EQ(log.retentionDays(), 30);

    log.setRetentionDays(0);
    EXPECT_EQ(log.retentionDays(), 1);

    log.setRetentionDays(-10);
    EXPECT_EQ(log.retentionDays(), 1);

    log.setRetentionDays(99999);
    EXPECT_EQ(log.retentionDays(), 3650);
}
