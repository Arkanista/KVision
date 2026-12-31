#ifndef SDKPORTUTILS_H
#define SDKPORTUTILS_H

#include <QJsonObject>
#include <QJsonValue>
#include <QString>

inline int resolveRecorderSdkPort(const QJsonObject &recorder)
{
    auto parsePortValue = [](const QJsonValue &val) -> int {
        int port = 0;
        if (val.isDouble()) {
            port = val.toInt(0);
        } else if (val.isString()) {
            bool ok = false;
            const int parsed = val.toString().trimmed().toInt(&ok);
            if (ok) {
                port = parsed;
            }
        }
        return (port > 0 && port <= 65535) ? port : 0;
    };

    if (const int sdkPort = parsePortValue(recorder.value(QStringLiteral("sdkPort"))); sdkPort > 0) {
        return sdkPort;
    }
    if (const int legacyPort = parsePortValue(recorder.value(QStringLiteral("port"))); legacyPort > 0) {
        return legacyPort;
    }
    return 8000;
}

#endif // SDKPORTUTILS_H
