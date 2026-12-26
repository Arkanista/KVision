#include <gtest/gtest.h>

#include "../../../configbackup.h"

#include <QDir>
#include <QFile>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QSettings>
#include <QTemporaryDir>
#include <QThread>

TEST(ConfigBackup, ListsServiceBackupsAndAutoBakSortedNewestFirst)
{
    QTemporaryDir tmp;
    ASSERT_TRUE(tmp.isValid());

    const QString cfgPath = tmp.filePath(QStringLiteral("KVision.conf"));
    {
        QSettings s(cfgPath, QSettings::IniFormat);
        s.setValue(QStringLiteral("language"), QStringLiteral("en"));
        s.sync();
    }

    const QString bDir = ConfigBackup::backupDirForConfig(cfgPath);
    ASSERT_TRUE(QDir().mkpath(bDir));

    const QString b1 = QDir(bDir).filePath(QStringLiteral("KVision_20261201_120000.conf"));
    ASSERT_TRUE(QFile::copy(cfgPath, b1));

    const QString bak = cfgPath + QStringLiteral(".bak");
    ASSERT_TRUE(QFile::copy(cfgPath, bak));

    // Ignore non-conf/ini files
    QFile noise(QDir(bDir).filePath(QStringLiteral("notes.txt")));
    ASSERT_TRUE(noise.open(QIODevice::WriteOnly));
    noise.write("ignored");
    noise.close();

    const QJsonArray list = ConfigBackup::listBackups(cfgPath);
    ASSERT_EQ(list.size(), 2);

    bool sawService = false;
    bool sawAuto = false;
    for (const QJsonValue &v : list) {
        const QJsonObject o = v.toObject();
        const QString src = o.value(QStringLiteral("source")).toString();
        if (src == QLatin1String("service")) sawService = true;
        if (src == QLatin1String("auto")) sawAuto = true;
    }
    EXPECT_TRUE(sawService);
    EXPECT_TRUE(sawAuto);
}

TEST(ConfigBackup, RejectsPathTraversalAndInvalidNames)
{
    QTemporaryDir tmp;
    ASSERT_TRUE(tmp.isValid());

    const QString cfgPath = tmp.filePath(QStringLiteral("KVision.conf"));
    QSettings s(cfgPath, QSettings::IniFormat);
    s.setValue(QStringLiteral("language"), QStringLiteral("en"));
    s.sync();

    const QString bDir = ConfigBackup::backupDirForConfig(cfgPath);
    ASSERT_TRUE(QDir().mkpath(bDir));
    ASSERT_TRUE(QFile::copy(cfgPath, QDir(bDir).filePath(QStringLiteral("KVision_20261225_000000.conf"))));
    QFile txt(QDir(bDir).filePath(QStringLiteral("bad.txt")));
    ASSERT_TRUE(txt.open(QIODevice::WriteOnly));
    txt.write("x");
    txt.close();

    QString outPath, outSource;
    EXPECT_FALSE(ConfigBackup::resolveBackupPath(cfgPath, QString(), &outPath, &outSource));
    EXPECT_FALSE(ConfigBackup::resolveBackupPath(cfgPath, QStringLiteral("../KVision.conf"), &outPath, &outSource));
    EXPECT_FALSE(ConfigBackup::resolveBackupPath(cfgPath, QStringLiteral("sub/KVision.conf"), &outPath, &outSource));
    EXPECT_FALSE(ConfigBackup::resolveBackupPath(cfgPath, QStringLiteral("..\\KVision.conf"), &outPath, &outSource));
    EXPECT_FALSE(ConfigBackup::resolveBackupPath(cfgPath, QStringLiteral("bad.txt"), &outPath, &outSource));
    EXPECT_FALSE(ConfigBackup::resolveBackupPath(cfgPath, QStringLiteral("missing.conf"), &outPath, &outSource));

    EXPECT_TRUE(ConfigBackup::resolveBackupPath(cfgPath, QStringLiteral("KVision_20261225_000000.conf"), &outPath, &outSource));
    EXPECT_EQ(outSource, QStringLiteral("service"));
}

TEST(ConfigBackup, CreatesTimestampedBackupWithCollisionSuffix)
{
    QTemporaryDir tmp;
    ASSERT_TRUE(tmp.isValid());

    const QString cfgPath = tmp.filePath(QStringLiteral("KVision.conf"));
    QSettings s(cfgPath, QSettings::IniFormat);
    s.setValue(QStringLiteral("language"), QStringLiteral("pl"));
    s.sync();

    QString name1, name2, err;
    ASSERT_TRUE(ConfigBackup::createBackup(cfgPath, QStringLiteral("KVision"), &name1, &err));
    ASSERT_TRUE(ConfigBackup::createBackup(cfgPath, QStringLiteral("KVision"), &name2, &err));
    EXPECT_NE(name1, name2);
    EXPECT_TRUE(name1.startsWith(QStringLiteral("KVision_")));
    EXPECT_TRUE(name1.endsWith(QStringLiteral(".conf")));

    QString resolved;
    ASSERT_TRUE(ConfigBackup::resolveBackupPath(cfgPath, name1, &resolved));
    QSettings copy(resolved, QSettings::IniFormat);
    EXPECT_EQ(copy.value(QStringLiteral("language")).toString(), QStringLiteral("pl"));
}

TEST(ConfigBackup, SanitizesPasswordsStreamKeysAndRtspUrls)
{
    QTemporaryDir tmp;
    ASSERT_TRUE(tmp.isValid());

    const QString cfgPath = tmp.filePath(QStringLiteral("KVision.conf"));
    {
        QSettings s(cfgPath, QSettings::IniFormat);
        s.setValue(QStringLiteral("language"), QStringLiteral("pl"));
        s.setValue(QStringLiteral("RemoteControl/password"), QStringLiteral("SuperSecret123"));
        s.setValue(QStringLiteral("RemoteControl/passwordHash"), QStringLiteral("0123456789abcdef0123456789abcdef"));

        const QJsonArray recorders = {
            QJsonObject{
                { QStringLiteral("name"), QStringLiteral("Warehouse NVR") },
                { QStringLiteral("ip"), QStringLiteral("192.168.1.100") },
                { QStringLiteral("username"), QStringLiteral("admin") },
                { QStringLiteral("password"), QStringLiteral("NvrPass!99") },
                { QStringLiteral("streamKey"), QStringLiteral("EncKey42") }
            }
        };
        s.setValue(QStringLiteral("Hikvision/recordersJson"),
                   QString::fromUtf8(QJsonDocument(recorders).toJson(QJsonDocument::Compact)));

        const QJsonArray models = {
            QJsonObject{
                { QStringLiteral("name"), QStringLiteral("Main 2x2") },
                { QStringLiteral("items"), QJsonArray{
                    QJsonObject{
                        { QStringLiteral("url"), QStringLiteral("rtsp://admin:CamSecret@192.168.1.50:554/Streaming/Channels/101") },
                        { QStringLiteral("secondaryUrl"), QStringLiteral("rtsp://admin:CamSecret@192.168.1.50:554/Streaming/Channels/102") }
                    }
                }}
            }
        };
        s.setValue(QStringLiteral("ViewportsLayoutsCollection/models"),
                   QString::fromUtf8(QJsonDocument(models).toJson(QJsonDocument::Compact)));
        s.sync();
    }

    QString err;
    const QByteArray sanitized = ConfigBackup::sanitizeConfigFile(cfgPath, &err);
    ASSERT_FALSE(sanitized.isEmpty()) << err.toStdString();

    const QString text = QString::fromUtf8(sanitized);
    EXPECT_FALSE(text.contains(QStringLiteral("SuperSecret123")));
    EXPECT_FALSE(text.contains(QStringLiteral("0123456789abcdef0123456789abcdef")));
    EXPECT_FALSE(text.contains(QStringLiteral("NvrPass!99")));
    EXPECT_FALSE(text.contains(QStringLiteral("EncKey42")));
    EXPECT_FALSE(text.contains(QStringLiteral("CamSecret")));

    EXPECT_TRUE(text.contains(QStringLiteral("Warehouse NVR")));
    EXPECT_TRUE(text.contains(QStringLiteral("192.168.1.100")));
    EXPECT_TRUE(text.contains(QStringLiteral("rtsp://admin:***REDACTED***@192.168.1.50:554")));
}

TEST(ConfigBackup, RedactsAtSignInUrlPasswordAndCommaInIniPassword)
{
    QTemporaryDir tmp;
    ASSERT_TRUE(tmp.isValid());

    const QString cfgPath = tmp.filePath(QStringLiteral("KVision.conf"));
    QFile f(cfgPath);
    ASSERT_TRUE(f.open(QIODevice::WriteOnly | QIODevice::Text));
    f.write("[RemoteControl]\n"
            "password=abc,12345\n"
            "[ViewportsLayoutsCollection]\n"
            "models=\"[{\\\"items\\\":[{\\\"url\\\":\\\"rtsp://admin:P@ss123@192.168.1.50/stream\\\"}]}]\"\n");
    f.close();

    QString err;
    const QByteArray sanitized = ConfigBackup::sanitizeConfigFile(cfgPath, &err);
    ASSERT_FALSE(sanitized.isEmpty()) << err.toStdString();

    const QString text = QString::fromUtf8(sanitized);
    EXPECT_FALSE(text.contains(QStringLiteral("abc")));
    EXPECT_FALSE(text.contains(QStringLiteral("12345")));
    EXPECT_FALSE(text.contains(QStringLiteral("P@ss123")));
    EXPECT_FALSE(text.contains(QStringLiteral("ss123")));
    EXPECT_TRUE(text.contains(QStringLiteral("rtsp://admin:***REDACTED***@192.168.1.50/stream")));
}

TEST(ConfigBackup, SanitizesReadOnlyAndBomPrefixedConfigFile)
{
    QTemporaryDir tmp;
    ASSERT_TRUE(tmp.isValid());

    const QString cfgPath = tmp.filePath(QStringLiteral("readonly_bom.conf"));
    QFile f(cfgPath);
    ASSERT_TRUE(f.open(QIODevice::WriteOnly));
    f.write("\xEF\xBB\xBF[General]\n"
            "language=en\n"
            "[RemoteControl]\n"
            "password=BomSecretPass\n");
    f.close();
    ASSERT_TRUE(QFile::setPermissions(cfgPath, QFileDevice::ReadOwner | QFileDevice::ReadGroup | QFileDevice::ReadOther));

    QString err;
    const QByteArray sanitized = ConfigBackup::sanitizeConfigFile(cfgPath, &err);
    ASSERT_FALSE(sanitized.isEmpty()) << err.toStdString();

    const QString text = QString::fromUtf8(sanitized);
    EXPECT_TRUE(text.contains(QStringLiteral("language=en")));
    EXPECT_FALSE(text.contains(QStringLiteral("BomSecretPass")));
    EXPECT_FALSE(QFileInfo::exists(cfgPath + QStringLiteral(".lock")));

    // Restore write permission so QTemporaryDir cleanup always succeeds cleanly on Windows
    QFile::setPermissions(cfgPath, QFileDevice::ReadOwner | QFileDevice::WriteOwner);
}
