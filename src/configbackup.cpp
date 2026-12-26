#include "configbackup.h"

#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QFileDevice>
#include <QFileInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QRegularExpression>
#include <QSettings>
#include <QTemporaryDir>
#include <algorithm>

namespace ConfigBackup {

namespace {

const char kRedacted[] = "***REDACTED***";

struct BackupEntry {
    QString name;
    qint64 sizeBytes = 0;
    qint64 modifiedMs = 0;
    QString source;
};

QString redactUrlCredentials(const QString &input)
{
    if (!input.contains(QLatin1String("://"))) {
        return input;
    }
    static const QRegularExpression kUrlCredRe(
        QStringLiteral(R"(([a-zA-Z][a-zA-Z0-9+.\-]*://[^/\s:@"'\\]+:)([^/\s"'\\]+)(@))"));
    QString out = input;
    out.replace(kUrlCredRe, QStringLiteral("\\1%1\\3").arg(QLatin1String(kRedacted)));
    return out;
}

QString redactRecordersJson(const QString &jsonStr)
{
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(jsonStr.toUtf8(), &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray()) {
        return redactUrlCredentials(jsonStr);
    }
    QJsonArray arr = doc.array();
    for (int i = 0; i < arr.size(); ++i) {
        if (!arr.at(i).isObject()) {
            continue;
        }
        QJsonObject obj = arr.at(i).toObject();
        if (obj.contains(QStringLiteral("password")) && !obj.value(QStringLiteral("password")).toString().isEmpty()) {
            obj.insert(QStringLiteral("password"), QLatin1String(kRedacted));
        }
        if (obj.contains(QStringLiteral("streamKey")) && !obj.value(QStringLiteral("streamKey")).toString().isEmpty()) {
            obj.insert(QStringLiteral("streamKey"), QLatin1String(kRedacted));
        }
        arr[i] = obj;
    }
    return QString::fromUtf8(QJsonDocument(arr).toJson(QJsonDocument::Compact));
}

QString redactLayoutsModelsJson(const QString &jsonStr)
{
    QJsonParseError err;
    const QJsonDocument doc = QJsonDocument::fromJson(jsonStr.toUtf8(), &err);
    if (err.error != QJsonParseError::NoError || !doc.isArray()) {
        return redactUrlCredentials(jsonStr);
    }
    QJsonArray layouts = doc.array();
    for (int i = 0; i < layouts.size(); ++i) {
        if (!layouts.at(i).isObject()) {
            continue;
        }
        QJsonObject layout = layouts.at(i).toObject();
        if (layout.contains(QStringLiteral("items")) && layout.value(QStringLiteral("items")).isArray()) {
            QJsonArray items = layout.value(QStringLiteral("items")).toArray();
            for (int j = 0; j < items.size(); ++j) {
                if (!items.at(j).isObject()) {
                    continue;
                }
                QJsonObject item = items.at(j).toObject();
                if (item.contains(QStringLiteral("url"))) {
                    item.insert(QStringLiteral("url"), redactUrlCredentials(item.value(QStringLiteral("url")).toString()));
                }
                if (item.contains(QStringLiteral("secondaryUrl"))) {
                    item.insert(QStringLiteral("secondaryUrl"), redactUrlCredentials(item.value(QStringLiteral("secondaryUrl")).toString()));
                }
                items[j] = item;
            }
            layout.insert(QStringLiteral("items"), items);
        }
        layouts[i] = layout;
    }
    return QString::fromUtf8(QJsonDocument(layouts).toJson(QJsonDocument::Compact));
}

} // namespace

QString backupDirForConfig(const QString &configPath)
{
    return QDir(QFileInfo(configPath).absolutePath()).filePath(QStringLiteral("backups"));
}

QJsonArray listBackups(const QString &configPath)
{
    QList<BackupEntry> entries;

    const QString bDirPath = backupDirForConfig(configPath);
    QDir bDir(bDirPath);
    if (bDir.exists()) {
        const QFileInfoList files = bDir.entryInfoList(
            QStringList() << QStringLiteral("*.conf") << QStringLiteral("*.ini"),
            QDir::Files | QDir::Readable,
            QDir::Time);
        for (const QFileInfo &fi : files) {
            if (!fi.isFile()) {
                continue;
            }
            entries.append(BackupEntry{
                fi.fileName(),
                fi.size(),
                fi.lastModified().toMSecsSinceEpoch(),
                QStringLiteral("service")
            });
        }
    }

    const QFileInfo bakInfo(configPath + QStringLiteral(".bak"));
    if (bakInfo.exists() && bakInfo.isFile()) {
        entries.append(BackupEntry{
            bakInfo.fileName(),
            bakInfo.size(),
            bakInfo.lastModified().toMSecsSinceEpoch(),
            QStringLiteral("auto")
        });
    }

    std::sort(entries.begin(), entries.end(), [](const BackupEntry &a, const BackupEntry &b) {
        if (a.modifiedMs != b.modifiedMs) {
            return a.modifiedMs > b.modifiedMs;
        }
        return a.name > b.name;
    });

    QJsonArray out;
    for (const BackupEntry &e : entries) {
        QJsonObject o;
        o.insert(QStringLiteral("name"), e.name);
        o.insert(QStringLiteral("sizeBytes"), static_cast<double>(e.sizeBytes));
        o.insert(QStringLiteral("modifiedMs"), static_cast<double>(e.modifiedMs));
        o.insert(QStringLiteral("source"), e.source);
        out.append(o);
    }
    return out;
}

bool resolveBackupPath(const QString &configPath,
                       const QString &name,
                       QString *outCanonical,
                       QString *outSource)
{
    if (name.isEmpty() || name.contains(QLatin1Char('/')) || name.contains(QLatin1Char('\\'))
        || name.contains(QStringLiteral("..")) || name.contains(QLatin1Char('\0'))) {
        return false;
    }
    if (QFileInfo(name).fileName() != name) {
        return false;
    }

    const QFileInfo bakInfo(configPath + QStringLiteral(".bak"));
    if (name == bakInfo.fileName()) {
        if (!bakInfo.exists() || !bakInfo.isFile()) {
            return false;
        }
        const QString canonCfgDir = QFileInfo(QFileInfo(configPath).absolutePath()).canonicalFilePath();
        const QString canonBak = bakInfo.canonicalFilePath();
        if (canonCfgDir.isEmpty() || canonBak.isEmpty()
            || QFileInfo(canonBak).absolutePath() != canonCfgDir) {
            return false;
        }
        if (outCanonical) {
            *outCanonical = canonBak;
        }
        if (outSource) {
            *outSource = QStringLiteral("auto");
        }
        return true;
    }

    const QString suffix = QFileInfo(name).suffix().toLower();
    if (suffix != QLatin1String("conf") && suffix != QLatin1String("ini")) {
        return false;
    }

    const QString bDirPath = backupDirForConfig(configPath);
    const QString canonBackupDir = QFileInfo(bDirPath).canonicalFilePath();
    if (canonBackupDir.isEmpty()) {
        return false;
    }
    const QFileInfo candidate(QDir(bDirPath).filePath(name));
    if (!candidate.exists() || !candidate.isFile()) {
        return false;
    }
    const QString canonFile = candidate.canonicalFilePath();
    if (canonFile.isEmpty() || !canonFile.startsWith(canonBackupDir + QLatin1Char('/'))) {
        return false;
    }
    if (outCanonical) {
        *outCanonical = canonFile;
    }
    if (outSource) {
        *outSource = QStringLiteral("service");
    }
    return true;
}

bool createBackup(const QString &configPath,
                  const QString &prefix,
                  QString *outFileName,
                  QString *outError)
{
    if (!QFileInfo::exists(configPath)) {
        if (outError) {
            *outError = QStringLiteral("Configuration file does not exist.");
        }
        return false;
    }

    const QString bDirPath = backupDirForConfig(configPath);
    if (!QDir().mkpath(bDirPath)) {
        if (outError) {
            *outError = QStringLiteral("Could not create backups directory.");
        }
        return false;
    }

    const QString cleanPrefix = prefix.trimmed().isEmpty() ? QStringLiteral("KVision") : prefix.trimmed();
    const QString stamp = QDateTime::currentDateTime().toString(QStringLiteral("yyyyMMdd_HHmmss"));
    QString fileName = QStringLiteral("%1_%2.conf").arg(cleanPrefix, stamp);
    QString dstPath = QDir(bDirPath).filePath(fileName);
    int seq = 1;
    while (QFileInfo::exists(dstPath)) {
        fileName = QStringLiteral("%1_%2_%3.conf").arg(cleanPrefix, stamp).arg(seq++);
        dstPath = QDir(bDirPath).filePath(fileName);
    }

    if (!QFile::copy(configPath, dstPath)) {
        if (outError) {
            *outError = QStringLiteral("Failed to copy configuration file to backups directory.");
        }
        return false;
    }
    QFile::setPermissions(dstPath, QFileDevice::ReadOwner | QFileDevice::WriteOwner);

    if (outFileName) {
        *outFileName = fileName;
    }
    return true;
}

QByteArray sanitizeConfigFile(const QString &filePath, QString *outError)
{
    QTemporaryDir tmpDir;
    if (!tmpDir.isValid()) {
        if (outError) {
            *outError = QStringLiteral("Could not create temporary sanitized directory.");
        }
        return QByteArray();
    }

    QFile inFile(filePath);
    if (!inFile.open(QIODevice::ReadOnly)) {
        if (outError) {
            *outError = QStringLiteral("Failed to open configuration file for reading.");
        }
        return QByteArray();
    }
    QByteArray raw = inFile.readAll();
    inFile.close();
    if (raw.startsWith("\xEF\xBB\xBF")) {
        raw.remove(0, 3);
    }
    if (raw.trimmed().isEmpty()) {
        if (outError) {
            *outError = QStringLiteral("Configuration file is empty.");
        }
        return QByteArray();
    }

    const QString stagedSrcPath = tmpDir.filePath(QStringLiteral("source.conf"));
    {
        QFile stagedFile(stagedSrcPath);
        if (!stagedFile.open(QIODevice::WriteOnly | QIODevice::Truncate)
            || stagedFile.write(raw) != raw.size()) {
            if (outError) {
                *outError = QStringLiteral("Failed to stage configuration file for sanitization.");
            }
            return QByteArray();
        }
        stagedFile.flush();
        stagedFile.close();
    }

    QSettings src(stagedSrcPath, QSettings::IniFormat);
    src.sync();
    if (src.status() != QSettings::NoError) {
        if (outError) {
            *outError = QStringLiteral("Failed to parse configuration file.");
        }
        return QByteArray();
    }
    const QStringList keys = src.allKeys();
    if (keys.isEmpty()) {
        if (outError) {
            *outError = QStringLiteral("Configuration file is empty.");
        }
        return QByteArray();
    }

    const QString tmpPath = tmpDir.filePath(QStringLiteral("sanitized.conf"));

    {
        QSettings dst(tmpPath, QSettings::IniFormat);
        for (const QString &key : keys) {
            QVariant val = src.value(key);
            if (key == QLatin1String("RemoteControl/password")
                || key == QLatin1String("RemoteControl/passwordHash")) {
                const bool hasVal = (val.type() == QVariant::StringList)
                    ? !val.toStringList().isEmpty()
                    : !val.toString().isEmpty();
                if (hasVal) {
                    val = QString::fromLatin1(kRedacted);
                }
            } else if (key == QLatin1String("Hikvision/recordersJson")) {
                val = redactRecordersJson(val.toString());
            } else if (key == QLatin1String("ViewportsLayoutsCollection/models")
                       || key == QLatin1String("ViewportsLayoutsCollection/modelsJson")) {
                val = redactLayoutsModelsJson(val.toString());
            } else if (val.type() == QVariant::String) {
                val = redactUrlCredentials(val.toString());
            } else if (val.type() == QVariant::StringList) {
                QStringList list = val.toStringList();
                for (QString &entry : list) {
                    entry = redactUrlCredentials(entry);
                }
                val = list;
            }
            dst.setValue(key, val);
        }
        dst.sync();
        if (dst.status() != QSettings::NoError) {
            if (outError) {
                *outError = QStringLiteral("Failed to write sanitized configuration file.");
            }
            return QByteArray();
        }
    }

    QFile outFile(tmpPath);
    if (!outFile.open(QIODevice::ReadOnly)) {
        if (outError) {
            *outError = QStringLiteral("Failed to read sanitized configuration file.");
        }
        return QByteArray();
    }
    return outFile.readAll();
}

} // namespace ConfigBackup
