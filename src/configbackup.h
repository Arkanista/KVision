#ifndef CONFIGBACKUP_H
#define CONFIGBACKUP_H

#include <QByteArray>
#include <QJsonArray>
#include <QString>

namespace ConfigBackup {

QString backupDirForConfig(const QString &configPath);

QJsonArray listBackups(const QString &configPath);

bool resolveBackupPath(const QString &configPath,
                       const QString &name,
                       QString *outCanonical = nullptr,
                       QString *outSource = nullptr);

bool createBackup(const QString &configPath,
                  const QString &prefix = QStringLiteral("KVision"),
                  QString *outFileName = nullptr,
                  QString *outError = nullptr);

QByteArray sanitizeConfigFile(const QString &filePath, QString *outError = nullptr);

} // namespace ConfigBackup

#endif // CONFIGBACKUP_H
