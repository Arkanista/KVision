#ifndef QUICKPLAYBACKTIME_H
#define QUICKPLAYBACKTIME_H

#include <QDate>
#include <QDateTime>
#include <QRegularExpression>
#include <QString>
#include <QTime>
#include <QtGlobal>

struct QuickPlaybackTimeParseResult {
    bool valid = false;
    qint64 uiTimeMs = -1;
    int offsetSec = 0;
    QString errorCode; // "LNG_01202" (format) or "LNG_01203" (out of range)
    QString windowStartText;
    QString windowEndText;
};

inline QuickPlaybackTimeParseResult parseAndValidateQuickPlaybackTime(const QString &rawText,
                                                                      qint64 windowEndMs,
                                                                      qint64 windowDurationMs = 1800000)
{
    QuickPlaybackTimeParseResult res;
    if (windowEndMs <= 0 || windowDurationMs <= 0) {
        res.errorCode = QStringLiteral("LNG_01202");
        return res;
    }

    const QString trimmed = rawText.trimmed();
    static const QRegularExpression re(QStringLiteral("^(\\d{1,2}):([0-5]\\d):([0-5]\\d)$"));
    const QRegularExpressionMatch match = re.match(trimmed);
    if (!match.hasMatch()) {
        res.errorCode = QStringLiteral("LNG_01202");
        return res;
    }

    const int hh = match.captured(1).toInt();
    const int mm = match.captured(2).toInt();
    const int ss = match.captured(3).toInt();
    if (hh < 0 || hh > 23) {
        res.errorCode = QStringLiteral("LNG_01202");
        return res;
    }

    const qint64 windowStartMs = windowEndMs - windowDurationMs;
    const QDateTime dStart = QDateTime::fromMSecsSinceEpoch(windowStartMs, Qt::LocalTime);
    const QDateTime dEnd = QDateTime::fromMSecsSinceEpoch(windowEndMs, Qt::LocalTime);
    const QTime targetTime(hh, mm, ss, 0);

    qint64 candidate = QDateTime(dStart.date(), targetTime, Qt::LocalTime).toMSecsSinceEpoch();
    if (candidate < windowStartMs || candidate > windowEndMs) {
        const qint64 alt = QDateTime(dEnd.date(), targetTime, Qt::LocalTime).toMSecsSinceEpoch();
        if (alt >= windowStartMs && alt <= windowEndMs) {
            candidate = alt;
        } else {
            res.errorCode = QStringLiteral("LNG_01203");
            res.windowStartText = dStart.time().toString(QStringLiteral("HH:mm:ss"));
            res.windowEndText = dEnd.time().toString(QStringLiteral("HH:mm:ss"));
            return res;
        }
    }

    const qint64 maxOffsetSec = windowDurationMs / 1000;
    const int offsetSec = static_cast<int>(qBound<qint64>(0, maxOffsetSec, qRound((candidate - windowStartMs) / 1000.0)));
    res.valid = true;
    res.uiTimeMs = candidate;
    res.offsetSec = offsetSec;
    return res;
}

#endif // QUICKPLAYBACKTIME_H
