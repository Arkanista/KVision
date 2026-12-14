#ifndef HIKVISIONISAPI_H
#define HIKVISIONISAPI_H

#include <QObject>
#include <QNetworkAccessManager>
#include <QNetworkReply>
#include <QAuthenticator>
#include <QVariantMap>
#include <QDateTime>
#include <QHash>
#include <QList>
#include <QMap>
#include <QSet>
#include <QThread>
#include <QUuid>
#include <atomic>
#include <cstdint>
#include <mutex>

struct PlaybackSegment {
    QDateTime startTime;
    QDateTime endTime;
};

struct HikvisionSearchSession {
    QVariantMap recorderInfo;
    int channelId;
    QDateTime startTime;
    QDateTime endTime;
    bool isMonthSearch;
    bool isDailyDistribution = false;
    bool isEarliestProbe = false;
    bool isClockOffsetQuery = false;
    bool isMotionSearch = false;
    bool isMotionPrecheck = false;
    int motionPrecheckStep = 0;
    bool skipMotionPrecheck = false;
    qint64 clockQueryStartMs = 0;
    QString clockCleanIp;
    int year;
    int month;
    int currentPosition;
    QVariantList accumulatedSegments;
    QVariantList accumulatedMotionSegments;
    bool sawNonMotionSegment = false;
    QList<int> accumulatedDays;
};

class HikvisionISAPI : public QObject
{
    Q_OBJECT
public:
    enum class MotionChannelState {
        Unknown = 0,
        Enabled = 1,
        Disabled = 2,
        Unsupported = 3
    };

    struct MotionChannelCacheEntry {
        MotionChannelState state = MotionChannelState::Unknown;
        qint64 timestampMs = 0;
    };

    struct ClockOffsetCacheEntry {
        qint64 offsetMs = 0;
        qint64 timestampMs = 0;
        bool valid = false;
    };

    explicit HikvisionISAPI(QObject *parent = nullptr);
    ~HikvisionISAPI() override;

    // Queries the NVR for available recordings
    // start, end: the date range to query
    Q_INVOKABLE void searchRecordings(const QVariantMap &recorderInfo, int channelId, const QDateTime &start, const QDateTime &end);
    Q_INVOKABLE void searchMotionEvents(const QVariantMap &recorderInfo, int channelId, const QDateTime &start, const QDateTime &end);
    Q_INVOKABLE void queryRecorderMotionChannels(const QVariantMap &recorderInfo, const QVariantList &channelIds);
    Q_INVOKABLE void queryRecorderRetention(const QVariantMap &recorderInfo, const QVariantList &channelIds);
    Q_INVOKABLE void queryRecorderClockOffset(const QVariantMap &recorderInfo);
    Q_INVOKABLE qint64 getCachedClockOffsetMs(const QString &recorderIp) const;
    Q_INVOKABLE void searchMonthAvailability(const QVariantMap &recorderInfo, int channelId, int year, int month);
    Q_INVOKABLE void queryRecordTimeSpan(const QVariantMap &recorderInfo, int channelId);
    Q_INVOKABLE void cancelAllSearches();
    Q_INVOKABLE void clearMotionStatusCache(const QString &recorderIp = QString(), int channelId = -1);

    // PTZ capability probe (cached per recorder/port/channel; cleared on recorder config changes).
    // State: 1 = PTZ supported, 0 = recorder explicitly reports no PTZ, -1 = unknown (probe failed),
    // -2 = not probed yet. Callers should only hide PTZ controls for state 0.
    Q_INVOKABLE int ptzCapability(const QString &recorderIp, int channelId, int httpPort = 80) const;
    Q_INVOKABLE void queryPtzCapability(const QVariantMap &recorderInfo, int channelId);
    Q_INVOKABLE void clearPtzCapabilityCache(const QString &recorderIp = QString(), int channelId = -1);

signals:
    void searchFinished(const QString &recorderIp, int channelId, const QDateTime &startTime, const QVariantList &segments);
    void searchFailed(const QString &recorderIp, int channelId, const QDateTime &startTime, const QString &error);
    void motionSearchFinished(const QString &recorderIp, int channelId, const QDateTime &startTime, const QVariantList &motionSegments, const QString &status);
    void recorderMotionChannelsFinished(const QString &recorderIp, const QVariantMap &channelStates);
    void recorderRetentionFinished(const QString &recorderIp, qint64 earliestMs, qint64 latestMs, bool success);
    void recorderClockOffsetReady(const QString &recorderIp, qint64 offsetMs, bool success);
    void monthAvailabilityFinished(const QString &recorderIp, int channelId, int year, int month, const QVariantList &daysWithRecords, bool success);
    void recordTimeSpanFinished(const QString &recorderIp, int channelId, qint64 earliestMs, qint64 latestMs, bool success);
    void ptzCapabilityReady(const QString &recorderIp, int channelId, int state);

private slots:
    void onAuthenticationRequired(QNetworkReply *reply, QAuthenticator *authenticator);
    void onReplyFinished();

private:
    void doSearchRequest(const QString &sessionId);
    void doDailyDistributionRequest(const QString &sessionId);
    void doMotionSearchViaIsapiFallback(const QVariantMap &recorderInfo, int channelId, const QDateTime &start, const QDateTime &end, bool skipPrecheck = false, bool sdkUnsupported = false);
    void doMotionPrecheckRequest(const QString &sessionId);
    void doMotionIsapiSearchRequest(const QString &sessionId);
    void searchViaSdkFallback(const HikvisionSearchSession &session, const QString &fallbackReason);
    void queryRecordTimeSpanViaIsapiFallback(const QVariantMap &recorderInfo, int channelId);
    void queryRecorderClockOffsetViaIsapiFallback(const QVariantMap &recorderInfo, const QString &rawIp, const QString &cleanIp);
    enum class PtzProbeResult { Supported, NotSupported, Unknown };
    void sendPtzCapabilityProbe(const QVariantMap &recorderInfo, int channelId, bool proxyEndpoint, PtzProbeResult proxyResult, uint64_t gen);
    void finishPtzCapabilityProbe(const QString &rawIp, const QString &cacheKey, int channelId, int state);
    MotionChannelState getCachedMotionState(const QString &chanKey);
    void setCachedMotionState(const QString &chanKey, MotionChannelState state);

    QNetworkAccessManager *m_netManager;
    QString m_currentUser;
    QString m_currentPassword;
    QMap<QString, HikvisionSearchSession> m_sessions;
    QMap<QString, QNetworkReply*> m_activeReplies;
    QHash<QString, qint64> m_unreachableHttpEndpoints;
    QHash<QString, qint64> m_unsupportedDailyDistEndpoints;
    QHash<QString, MotionChannelCacheEntry> m_channelMotionState;
    std::mutex m_motionStateMutex;
    mutable std::mutex m_clockOffsetMutex;
    QHash<QString, ClockOffsetCacheEntry> m_clockOffsetCache;
    QSet<QString> m_clockOffsetInFlight;
    QHash<QString, int> m_ptzCapabilityCache;
    QSet<QString> m_ptzCapabilityInFlight;
    uint64_t m_ptzCapGen = 0;

    std::atomic<uint64_t> m_cancelGen{0};
    QList<QThread*> m_sdkSearchThreads;
    std::mutex m_sdkThreadsMutex;
};

#endif // HIKVISIONISAPI_H
