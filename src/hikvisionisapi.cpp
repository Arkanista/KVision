#include "hikvisionisapi.h"
#include "hikvisionmanager.h"
#include "hikvisionsdkutils.h"
#include "context.h"
#include "demomode.h"
#include <QNetworkProxy>
#include <QNetworkRequest>
#include <QPointer>
#include <QSet>
#include <QTimer>
#include <QUrl>
#include <QXmlStreamReader>
#include <QDebug>
#ifndef QT_NO_SSL
#include <QSslError>
#endif
#include <algorithm>
#include <cstring>
#include <iterator>
#include <memory>
#include <utility>
#include <vector>

static int resolveSdkChannel(const NET_DVR_DEVICEINFO_V40 &devInfo, int channelId)
{
    return hikvisionComputeSdkChannel(channelId, devInfo);
}

static QString buildMotionChanKey(const QVariantMap &recorderInfo, int channelId)
{
    const QString cleanIp = HikvisionManager::sanitizeHost(recorderInfo.value(QStringLiteral("ip")).toString());
    int sdkPort = recorderInfo.value(QStringLiteral("sdkPort"),
                  recorderInfo.value(QStringLiteral("port"), 8000)).toInt();
    if (sdkPort <= 0) {
        sdkPort = 8000;
    }
    return QStringLiteral("%1:%2:%3").arg(cleanIp).arg(sdkPort).arg(channelId);
}

static QVariantList coalesceSegments(const QVariantList &segments, qint64 maxGapMs = 2000)
{
    if (segments.size() <= 1) {
        return segments;
    }

    std::vector<std::pair<qint64, qint64>> intervals;
    intervals.reserve(static_cast<size_t>(segments.size()));
    for (const QVariant &v : segments) {
        const QVariantMap m = v.toMap();
        const qint64 s = m.value(QStringLiteral("startTime")).toLongLong();
        const qint64 e = m.value(QStringLiteral("endTime")).toLongLong();
        if (e > s) {
            intervals.emplace_back(s, e);
        }
    }

    if (intervals.empty()) {
        return QVariantList();
    }

    std::sort(intervals.begin(), intervals.end(), [](const auto &a, const auto &b) {
        if (a.first != b.first) return a.first < b.first;
        return a.second < b.second;
    });

    std::vector<std::pair<qint64, qint64>> merged;
    merged.reserve(intervals.size());
    merged.push_back(intervals.front());
    for (size_t i = 1; i < intervals.size(); ++i) {
        auto &cur = merged.back();
        const auto &nxt = intervals[i];
        if (nxt.first <= cur.second + maxGapMs) {
            if (nxt.second > cur.second) {
                cur.second = nxt.second;
            }
        } else {
            merged.push_back(nxt);
        }
    }

    QVariantList result;
    result.reserve(static_cast<int>(merged.size()));
    for (const auto &iv : merged) {
        QVariantMap seg;
        seg.insert(QStringLiteral("startTime"), iv.first);
        seg.insert(QStringLiteral("endTime"), iv.second);
        result.append(seg);
    }
    return result;
}

static qint64 normalizeClockOffsetMs(qint64 rawOffsetMs)
{
    if (qAbs(rawOffsetMs) < 3000) {
        return 0;
    }
    if (qAbs(rawOffsetMs) > 24LL * 3600LL * 1000LL) {
        return 0;
    }
    return rawOffsetMs;
}

HikvisionISAPI::HikvisionISAPI(QObject *parent)
    : QObject(parent)
{
    m_netManager = new QNetworkAccessManager(this);
    m_netManager->setProxy(QNetworkProxy::NoProxy);
    connect(m_netManager, &QNetworkAccessManager::authenticationRequired,
            this, &HikvisionISAPI::onAuthenticationRequired);
#ifndef QT_NO_SSL
    connect(m_netManager, &QNetworkAccessManager::sslErrors,
            this, [](QNetworkReply *reply, const QList<QSslError> &) {
        if (reply) {
            reply->ignoreSslErrors();
        }
    });
#endif
}

HikvisionISAPI::~HikvisionISAPI()
{
    ++m_cancelGen;
    cancelAllSearches();

    std::lock_guard<std::mutex> lock(m_sdkThreadsMutex);
    for (QThread *thread : m_sdkSearchThreads) {
        thread->disconnect(this);
        thread->wait();
    }
    m_sdkSearchThreads.clear();
}

void HikvisionISAPI::searchRecordings(const QVariantMap &recorderInfo, int channelId, const QDateTime &start, const QDateTime &end)
{
    if (Context::isDemoMode()) {
        const QString ip = HikvisionManager::sanitizeHost(recorderInfo.value(QStringLiteral("ip")).toString());
        const QDate today = QDate::currentDate();
        const QDateTime now = QDateTime::currentDateTime();
        const qint64 reqStartMs = start.toMSecsSinceEpoch();
        const qint64 reqEndMs = end.toMSecsSinceEpoch();

        QVariantList segments;
        const int gaps[][4] = {
            { 0, 0, 5, 45 },
            { 6, 15, 11, 50 },
            { 12, 10, 17, 35 },
            { 18, 0, 23, 59 }
        };
        for (QDate day = start.date(); day <= end.date() && day <= today; day = day.addDays(1)) {
            const qint64 limitMs = (day == today)
                                       ? now.toMSecsSinceEpoch()
                                       : QDateTime(day, QTime(23, 59, 59), Qt::LocalTime).toMSecsSinceEpoch();
            for (const auto &g : gaps) {
                QDateTime segStart(day, QTime(g[0], g[1], 0), Qt::LocalTime);
                QDateTime segEnd(day, QTime(g[2], g[3], 59), Qt::LocalTime);
                const qint64 tzOffsetMs = static_cast<qint64>(segStart.offsetFromUtc()) * 1000LL;
                qint64 sMs = qMax(segStart.toMSecsSinceEpoch(), reqStartMs);
                qint64 eMs = qMin(segEnd.toMSecsSinceEpoch(), qMin(reqEndMs, limitMs));
                if (eMs > sMs) {
                    QVariantMap seg;
                    // Cancel out JS getTimezoneOffset() * 60000 added by PlaybackWindow/Player
                    seg.insert(QStringLiteral("startTime"), sMs + tzOffsetMs);
                    seg.insert(QStringLiteral("endTime"), eMs + tzOffsetMs);
                    segments.append(seg);
                }
            }
        }
        QTimer::singleShot(60, this, [this, ip, channelId, start, segments]() {
            emit searchFinished(ip, channelId, start, segments);
        });
        return;
    }

    QString sessionId = QUuid::createUuid().toString();
    HikvisionSearchSession session;
    session.recorderInfo = recorderInfo;
    session.channelId = channelId;
    session.startTime = start;
    session.endTime = end;
    session.isMonthSearch = false;
    session.isDailyDistribution = false;
    session.year = 0;
    session.month = 0;
    session.currentPosition = 1;
    m_sessions[sessionId] = session;

    doSearchRequest(sessionId);
}

HikvisionISAPI::MotionChannelState HikvisionISAPI::getCachedMotionState(const QString &chanKey)
{
    std::lock_guard<std::mutex> lock(m_motionStateMutex);
    auto it = m_channelMotionState.constFind(chanKey);
    if (it == m_channelMotionState.constEnd()) {
        return MotionChannelState::Unknown;
    }
    const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    if (nowMs - it->timestampMs >= 600000) {
        m_channelMotionState.erase(m_channelMotionState.find(chanKey));
        return MotionChannelState::Unknown;
    }
    return it->state;
}

void HikvisionISAPI::setCachedMotionState(const QString &chanKey, MotionChannelState state)
{
    if (chanKey.isEmpty()) {
        return;
    }
    std::lock_guard<std::mutex> lock(m_motionStateMutex);
    MotionChannelCacheEntry entry;
    entry.state = state;
    entry.timestampMs = QDateTime::currentMSecsSinceEpoch();
    m_channelMotionState.insert(chanKey, entry);
}

void HikvisionISAPI::clearMotionStatusCache(const QString &recorderIp, int channelId)
{
    std::lock_guard<std::mutex> lock(m_motionStateMutex);
    if (recorderIp.isEmpty()) {
        m_channelMotionState.clear();
        return;
    }
    const QString cleanIp = HikvisionManager::sanitizeHost(recorderIp);
    const QString ipPrefix = cleanIp + QLatin1Char(':');
    const QString chanSuffix = QStringLiteral(":%1").arg(channelId);
    for (auto it = m_channelMotionState.begin(); it != m_channelMotionState.end(); ) {
        if (it.key().startsWith(ipPrefix) && (channelId <= 0 || it.key().endsWith(chanSuffix))) {
            it = m_channelMotionState.erase(it);
        } else {
            ++it;
        }
    }
}

void HikvisionISAPI::searchMotionEvents(const QVariantMap &recorderInfo, int channelId, const QDateTime &start, const QDateTime &end)
{
    const QString rawIp = recorderInfo.value(QStringLiteral("ip")).toString();
    const QString cleanIp = HikvisionManager::sanitizeHost(rawIp);

    if (Context::isDemoMode()) {
        const QDate today = QDate::currentDate();
        const QDateTime now = QDateTime::currentDateTime();
        const qint64 reqStartMs = start.toMSecsSinceEpoch();
        const qint64 reqEndMs = end.toMSecsSinceEpoch();

        QVariantList motionSegments;
        const int gaps[][4] = {
            { 0, 0, 5, 45 },
            { 6, 15, 11, 50 },
            { 12, 10, 17, 35 },
            { 18, 0, 23, 59 }
        };
        for (QDate day = start.date(); day <= end.date() && day <= today; day = day.addDays(1)) {
            const qint64 limitMs = (day == today)
                                       ? now.toMSecsSinceEpoch()
                                       : QDateTime(day, QTime(23, 59, 59), Qt::LocalTime).toMSecsSinceEpoch();
            const qint64 recentWindowStartMs = now.addSecs(-1900).toMSecsSinceEpoch();
            const qint64 stepSecs = (12 + ((qMax(1, channelId) * 3) % 10)) * 60;
            const qint64 durSecs = 25 + ((qMax(1, channelId) * 13) % 50);

            for (const auto &g : gaps) {
                QDateTime ivStart(day, QTime(g[0], g[1], 0), Qt::LocalTime);
                QDateTime ivEnd(day, QTime(g[2], g[3], 59), Qt::LocalTime);
                const qint64 ivStartMs = qMax(ivStart.toMSecsSinceEpoch(), reqStartMs);
                const qint64 ivEndMs = qMin(ivEnd.toMSecsSinceEpoch(), qMin(reqEndMs, limitMs));
                if (ivEndMs <= ivStartMs) {
                    continue;
                }
                const qint64 tzOffsetMs = static_cast<qint64>(ivStart.offsetFromUtc()) * 1000LL;
                const qint64 phaseOffsetMs = static_cast<qint64>((qMax(1, channelId) * 197) % 600) * 1000LL;
                for (qint64 t = ivStart.toMSecsSinceEpoch() + phaseOffsetMs; t < ivEndMs; t += stepSecs * 1000LL) {
                    const qint64 sMs = qMax(t, ivStartMs);
                    const qint64 eMs = qMin(t + durSecs * 1000LL, ivEndMs);
                    if (eMs > sMs) {
                        QVariantMap seg;
                        seg.insert(QStringLiteral("startTime"), sMs + tzOffsetMs);
                        seg.insert(QStringLiteral("endTime"), eMs + tzOffsetMs);
                        motionSegments.append(seg);
                    }
                }
            }

            if (day == today && reqEndMs > recentWindowStartMs && limitMs > recentWindowStartMs) {
                const qint64 tzOffsetMs = static_cast<qint64>(now.offsetFromUtc()) * 1000LL;
                const qint64 qStart = qMax(reqStartMs, recentWindowStartMs);
                for (qint64 t = qStart + ((qMax(1, channelId) * 60) % 180) * 1000LL; t < limitMs; t += 240 * 1000LL) {
                    const qint64 sMs = qMax(t, reqStartMs);
                    const qint64 eMs = qMin(t + 38 * 1000LL, limitMs);
                    if (eMs > sMs) {
                        QVariantMap seg;
                        seg.insert(QStringLiteral("startTime"), sMs + tzOffsetMs);
                        seg.insert(QStringLiteral("endTime"), eMs + tzOffsetMs);
                        motionSegments.append(seg);
                    }
                }
            }
        }
        motionSegments = coalesceSegments(motionSegments, 2000);
        QTimer::singleShot(80, this, [this, cleanIp, channelId, start, motionSegments]() {
            emit motionSearchFinished(cleanIp, channelId, start, motionSegments, QStringLiteral("ok"));
        });
        return;
    }

    const QString chanKey = buildMotionChanKey(recorderInfo, channelId);
    const MotionChannelState cachedState = getCachedMotionState(chanKey);
    if (cachedState == MotionChannelState::Disabled) {
        QTimer::singleShot(0, this, [this, rawIp, channelId, start]() {
            emit motionSearchFinished(rawIp, channelId, start, QVariantList(), QStringLiteral("disabled"));
        });
        return;
    }
    if (cachedState == MotionChannelState::Unsupported) {
        QTimer::singleShot(0, this, [this, rawIp, channelId, start]() {
            emit motionSearchFinished(rawIp, channelId, start, QVariantList(), QStringLiteral("unsupported"));
        });
        return;
    }

    int sdkPort = recorderInfo.value(QStringLiteral("sdkPort"),
                  recorderInfo.value(QStringLiteral("port"), 8000)).toInt();
    if (sdkPort <= 0) {
        sdkPort = 8000;
    }
    const QString user = recorderInfo.value(QStringLiteral("username")).toString();
    const QString pass = recorderInfo.value(QStringLiteral("password")).toString();
    const uint64_t expectedGen = m_cancelGen.load();

    if (!HikvisionManager::instance() || cleanIp.isEmpty()) {
        doMotionSearchViaIsapiFallback(recorderInfo, channelId, start, end, cachedState == MotionChannelState::Enabled);
        return;
    }

    QPointer<HikvisionISAPI> self(this);
    QThread *thread = QThread::create([this, self, recorderInfo, rawIp, cleanIp, sdkPort, user, pass,
                                       channelId, start, end, chanKey, cachedState, expectedGen]() {
        HikvisionManager *mgr = HikvisionManager::instance();
        if (!mgr || m_cancelGen.load() != expectedGen) {
            return;
        }

        NET_DVR_DEVICEINFO_V40 devInfo;
        std::memset(&devInfo, 0, sizeof(devInfo));
        const LONG userId = mgr->loginShared(cleanIp, sdkPort, user, pass, devInfo);
        if (userId < 0) {
            if (self && m_cancelGen.load() == expectedGen) {
                QMetaObject::invokeMethod(self, [self, recorderInfo, channelId, start, end, cachedState]() {
                    if (self) {
                        self->doMotionSearchViaIsapiFallback(recorderInfo, channelId, start, end,
                                                             cachedState == MotionChannelState::Enabled);
                    }
                }, Qt::QueuedConnection);
            }
            return;
        }

        const int realSdkChannel = resolveSdkChannel(devInfo, channelId);
        MotionChannelState resolvedState = cachedState;

        if (resolvedState == MotionChannelState::Unknown) {
            auto picV40 = std::make_unique<NET_DVR_PICCFG_V40>();
            std::memset(picV40.get(), 0, sizeof(NET_DVR_PICCFG_V40));
            picV40->dwSize = sizeof(NET_DVR_PICCFG_V40);
            DWORD bytesRet = 0;

            if (NET_DVR_GetDVRConfig(userId, NET_DVR_GET_PICCFG_V40, static_cast<LONG>(realSdkChannel),
                                     picV40.get(), sizeof(NET_DVR_PICCFG_V40), &bytesRet)) {
                const auto &m = picV40->struMotion;
                if (m.byEnableHandleMotion == 0 && m.byEnableDisplay == 0 && m.dwHandleType == 0) {
                    setCachedMotionState(chanKey, MotionChannelState::Disabled);
                    mgr->logoutShared(cleanIp, userId);
                    if (self && m_cancelGen.load() == expectedGen) {
                        QMetaObject::invokeMethod(self, [self, rawIp, channelId, start]() {
                            if (self) {
                                emit self->motionSearchFinished(rawIp, channelId, start, QVariantList(), QStringLiteral("disabled"));
                            }
                        }, Qt::QueuedConnection);
                    }
                    return;
                }
                resolvedState = MotionChannelState::Enabled;
                setCachedMotionState(chanKey, resolvedState);
            } else {
                const DWORD picErr = NET_DVR_GetLastError();
                if (picErr == NET_DVR_NOSUPPORT) {
                    auto picV30 = std::make_unique<NET_DVR_PICCFG_V30>();
                    std::memset(picV30.get(), 0, sizeof(NET_DVR_PICCFG_V30));
                    picV30->dwSize = sizeof(NET_DVR_PICCFG_V30);
                    DWORD bytesRet30 = 0;
                    if (NET_DVR_GetDVRConfig(userId, NET_DVR_GET_PICCFG_V30, static_cast<LONG>(realSdkChannel),
                                             picV30.get(), sizeof(NET_DVR_PICCFG_V30), &bytesRet30)) {
                        const auto &m30 = picV30->struMotion;
                        if (m30.byEnableHandleMotion == 0 && m30.byEnableDisplay == 0 && m30.struMotionHandleType.dwHandleType == 0) {
                            setCachedMotionState(chanKey, MotionChannelState::Disabled);
                            mgr->logoutShared(cleanIp, userId);
                            if (self && m_cancelGen.load() == expectedGen) {
                                QMetaObject::invokeMethod(self, [self, rawIp, channelId, start]() {
                                    if (self) {
                                        emit self->motionSearchFinished(rawIp, channelId, start, QVariantList(), QStringLiteral("disabled"));
                                    }
                                }, Qt::QueuedConnection);
                            }
                            return;
                        }
                        resolvedState = MotionChannelState::Enabled;
                        setCachedMotionState(chanKey, resolvedState);
                    }
                }
            }
        }

        const QDateTime localStart = start.toLocalTime();
        const QDateTime localEnd = end.toLocalTime();

        auto eventParam = std::make_unique<NET_DVR_SEARCH_EVENT_PARAM_V40>();
        std::memset(eventParam.get(), 0, sizeof(NET_DVR_SEARCH_EVENT_PARAM_V40));
        eventParam->wMajorType = EVENT_MOT_DET;
        eventParam->wMinorType = 0xffff;
        eventParam->byLockType = 0xff;
        eventParam->byQuickSearch = 1;

        eventParam->struStartTime.dwYear = static_cast<DWORD>(localStart.date().year());
        eventParam->struStartTime.dwMonth = static_cast<DWORD>(localStart.date().month());
        eventParam->struStartTime.dwDay = static_cast<DWORD>(localStart.date().day());
        eventParam->struStartTime.dwHour = static_cast<DWORD>(localStart.time().hour());
        eventParam->struStartTime.dwMinute = static_cast<DWORD>(localStart.time().minute());
        eventParam->struStartTime.dwSecond = static_cast<DWORD>(localStart.time().second());

        eventParam->struEndTime.dwYear = static_cast<DWORD>(localEnd.date().year());
        eventParam->struEndTime.dwMonth = static_cast<DWORD>(localEnd.date().month());
        eventParam->struEndTime.dwDay = static_cast<DWORD>(localEnd.date().day());
        eventParam->struEndTime.dwHour = static_cast<DWORD>(localEnd.time().hour());
        eventParam->struEndTime.dwMinute = static_cast<DWORD>(localEnd.time().minute());
        eventParam->struEndTime.dwSecond = static_cast<DWORD>(localEnd.time().second());

        std::fill(std::begin(eventParam->uSeniorParam.struMotionParam.wMotDetChanNo),
                  std::end(eventParam->uSeniorParam.struMotionParam.wMotDetChanNo),
                  static_cast<WORD>(0xffff));
        eventParam->uSeniorParam.struMotionParam.wMotDetChanNo[0] = static_cast<WORD>(realSdkChannel);

        LONG findHandle = NET_DVR_FindFileByEvent_V40(userId, eventParam.get());
        if (findHandle < 0) {
            const DWORD err1 = NET_DVR_GetLastError();
            if (err1 != NET_DVR_NOSUPPORT && err1 != NET_DVR_NOENOUGHPRI) {
                eventParam->byQuickSearch = 0;
                findHandle = NET_DVR_FindFileByEvent_V40(userId, eventParam.get());
            }
        }

        if (findHandle >= 0) {
            QVariantList motionSegments;
            auto eventRet = std::make_unique<NET_DVR_SEARCH_EVENT_RET_V40>();
            int safetyCount = 0;
            while (m_cancelGen.load() == expectedGen && safetyCount < 25000) {
                std::memset(eventRet.get(), 0, sizeof(NET_DVR_SEARCH_EVENT_RET_V40));
                const LONG res = NET_DVR_FindNextEvent_V40(findHandle, eventRet.get());
                if (res == NET_DVR_ISFINDING) {
                    QThread::msleep(5);
                    continue;
                }
                if (res == NET_DVR_FILE_SUCCESS) {
                    ++safetyCount;
                    if (eventRet->wMajorType != EVENT_MOT_DET) {
                        continue;
                    }
                    const DWORD motCh = eventRet->uSeniorRet.struMotionRet.dwMotDetNo;
                    if (motCh != 0 && motCh != static_cast<DWORD>(realSdkChannel) && motCh != static_cast<DWORD>(channelId)) {
                        continue;
                    }
                    const auto &st = eventRet->struStartTime;
                    const auto &et = eventRet->struEndTime;
                    const QDateTime sDt(QDate(static_cast<int>(st.dwYear), static_cast<int>(st.dwMonth), static_cast<int>(st.dwDay)),
                                        QTime(static_cast<int>(st.dwHour), static_cast<int>(st.dwMinute), static_cast<int>(st.dwSecond)),
                                        Qt::UTC);
                    QDateTime eDt(QDate(static_cast<int>(et.dwYear), static_cast<int>(et.dwMonth), static_cast<int>(et.dwDay)),
                                  QTime(static_cast<int>(et.dwHour), static_cast<int>(et.dwMinute), static_cast<int>(et.dwSecond)),
                                  Qt::UTC);
                    if (sDt.isValid()) {
                        if (!eDt.isValid() || eDt <= sDt) {
                            eDt = sDt.addSecs(10);
                        }
                        QVariantMap seg;
                        seg.insert(QStringLiteral("startTime"), sDt.toMSecsSinceEpoch());
                        seg.insert(QStringLiteral("endTime"), eDt.toMSecsSinceEpoch());
                        motionSegments.append(seg);
                    }
                    continue;
                }
                if (res == NET_DVR_NOMOREFILE || res == NET_DVR_FILE_NOFIND) {
                    break;
                }
                qWarning() << "[SDK Motion] NET_DVR_FindNextEvent_V40 stopped with code:" << res;
                break;
            }
            NET_DVR_FindClose_V30(findHandle);
            motionSegments = coalesceSegments(motionSegments, 2000);
            setCachedMotionState(chanKey, MotionChannelState::Enabled);
            mgr->logoutShared(cleanIp, userId);

            if (self && m_cancelGen.load() == expectedGen) {
                QMetaObject::invokeMethod(self, [self, rawIp, channelId, start, motionSegments]() {
                    if (self) {
                        emit self->motionSearchFinished(rawIp, channelId, start, motionSegments, QStringLiteral("ok"));
                    }
                }, Qt::QueuedConnection);
            }
            return;
        }

        const DWORD err = NET_DVR_GetLastError();
        qDebug() << "[SDK Motion] NET_DVR_FindFileByEvent_V40 failed, err:" << err << "- falling back to ISAPI";
        mgr->logoutShared(cleanIp, userId);

        if (self && m_cancelGen.load() == expectedGen) {
            const bool sdkUnsupported = (err == NET_DVR_NOSUPPORT);
            QMetaObject::invokeMethod(self, [self, recorderInfo, channelId, start, end, resolvedState, sdkUnsupported]() {
                if (self) {
                    self->doMotionSearchViaIsapiFallback(recorderInfo, channelId, start, end,
                                                         resolvedState == MotionChannelState::Enabled,
                                                         sdkUnsupported);
                }
            }, Qt::QueuedConnection);
        }
    });

    {
        std::lock_guard<std::mutex> lock(m_sdkThreadsMutex);
        m_sdkSearchThreads.append(thread);
    }

    connect(thread, &QThread::finished, this, [this, thread]() {
        std::lock_guard<std::mutex> lock(m_sdkThreadsMutex);
        m_sdkSearchThreads.removeOne(thread);
    });
    connect(thread, &QThread::finished, thread, &QThread::deleteLater);
    thread->start();
}

void HikvisionISAPI::doMotionSearchViaIsapiFallback(const QVariantMap &recorderInfo, int channelId,
                                                  const QDateTime &start, const QDateTime &end,
                                                  bool skipPrecheck, bool sdkUnsupported)
{
    const QString rawIp = recorderInfo.value(QStringLiteral("ip")).toString();
    const QString ip = HikvisionManager::sanitizeHost(rawIp);
    int port = recorderInfo.contains(QStringLiteral("httpPort"))
             ? recorderInfo.value(QStringLiteral("httpPort")).toInt()
             : 80;
    if (port <= 0) port = 80;

    const QString endpointKey = QStringLiteral("%1:%2").arg(ip).arg(port);
    const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    if (m_unreachableHttpEndpoints.contains(endpointKey)) {
        if (nowMs - m_unreachableHttpEndpoints.value(endpointKey) < 60000) {
            if (sdkUnsupported) {
                setCachedMotionState(buildMotionChanKey(recorderInfo, channelId), MotionChannelState::Unsupported);
                emit motionSearchFinished(rawIp, channelId, start, QVariantList(), QStringLiteral("unsupported"));
            } else {
                emit motionSearchFinished(rawIp, channelId, start, QVariantList(), QStringLiteral("failed"));
            }
            return;
        }
        m_unreachableHttpEndpoints.remove(endpointKey);
    }

    const QString sessionId = QUuid::createUuid().toString();
    HikvisionSearchSession session;
    session.recorderInfo = recorderInfo;
    session.channelId = channelId;
    session.startTime = start;
    session.endTime = end;
    session.isMonthSearch = false;
    session.isDailyDistribution = false;
    session.isEarliestProbe = false;
    session.isMotionSearch = !skipPrecheck ? false : true;
    session.isMotionPrecheck = !skipPrecheck;
    session.motionPrecheckStep = 0;
    session.skipMotionPrecheck = skipPrecheck;
    session.year = 0;
    session.month = 0;
    session.currentPosition = 1;
    m_sessions[sessionId] = session;

    if (skipPrecheck) {
        doMotionIsapiSearchRequest(sessionId);
    } else {
        doMotionPrecheckRequest(sessionId);
    }
}

void HikvisionISAPI::doMotionPrecheckRequest(const QString &sessionId)
{
    if (!m_sessions.contains(sessionId)) return;
    const HikvisionSearchSession &session = m_sessions[sessionId];

    const QString ip = HikvisionManager::sanitizeHost(session.recorderInfo.value(QStringLiteral("ip")).toString());
    int port = session.recorderInfo.contains(QStringLiteral("httpPort"))
             ? session.recorderInfo.value(QStringLiteral("httpPort")).toInt()
             : 80;
    if (port <= 0) port = 80;

    m_currentUser = session.recorderInfo.value(QStringLiteral("username")).toString();
    m_currentPassword = session.recorderInfo.value(QStringLiteral("password")).toString();

    const QString scheme = (port == 443 || port == 8443) ? QStringLiteral("https") : QStringLiteral("http");
    const QString hostStr = ip.contains(QLatin1Char(':')) ? QStringLiteral("[%1]").arg(ip) : ip;
    const QString path = (session.motionPrecheckStep == 0)
        ? QStringLiteral("/ISAPI/ContentMgmt/InputProxy/channels/%1/video/motionDetection").arg(session.channelId)
        : QStringLiteral("/ISAPI/System/Video/inputs/channels/%1/motionDetection").arg(session.channelId);

    QUrl url(QStringLiteral("%1://%2:%3%4").arg(scheme, hostStr).arg(port).arg(path));
    QNetworkRequest request(url);
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);

    QNetworkReply *reply = m_netManager->get(request);
    reply->setProperty("sessionId", sessionId);
    reply->setProperty("username", m_currentUser);
    reply->setProperty("password", m_currentPassword);
    reply->setProperty("endpointKey", QStringLiteral("%1:%2").arg(ip).arg(port));

    const bool isRemote = session.recorderInfo.value(QStringLiteral("remoteRecorder"), false).toBool();
    QTimer *timeoutTimer = new QTimer(reply);
    timeoutTimer->setSingleShot(true);
    connect(timeoutTimer, &QTimer::timeout, reply, [reply]() {
        if (reply->isRunning()) {
            reply->abort();
        }
    });
    timeoutTimer->start(isRemote ? 6000 : 3500);

    m_activeReplies[sessionId] = reply;
    connect(reply, &QNetworkReply::finished, this, &HikvisionISAPI::onReplyFinished);
}

void HikvisionISAPI::doMotionIsapiSearchRequest(const QString &sessionId)
{
    if (!m_sessions.contains(sessionId)) return;
    HikvisionSearchSession &session = m_sessions[sessionId];
    session.isMotionPrecheck = false;
    session.isMotionSearch = true;

    const QString ip = HikvisionManager::sanitizeHost(session.recorderInfo.value(QStringLiteral("ip")).toString());
    int port = session.recorderInfo.contains(QStringLiteral("httpPort"))
             ? session.recorderInfo.value(QStringLiteral("httpPort")).toInt()
             : 80;
    if (port <= 0) port = 80;

    m_currentUser = session.recorderInfo.value(QStringLiteral("username")).toString();
    m_currentPassword = session.recorderInfo.value(QStringLiteral("password")).toString();

    const QString scheme = (port == 443 || port == 8443) ? QStringLiteral("https") : QStringLiteral("http");
    const QString hostStr = ip.contains(QLatin1Char(':')) ? QStringLiteral("[%1]").arg(ip) : ip;
    QUrl url(QStringLiteral("%1://%2:%3/ISAPI/ContentMgmt/search").arg(scheme, hostStr).arg(port));
    QNetworkRequest request(url);
    request.setHeader(QNetworkRequest::ContentTypeHeader, QStringLiteral("application/xml"));
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);

    const QString startTimeStr = session.startTime.toLocalTime().toString(QStringLiteral("yyyy-MM-ddThh:mm:ss")) + QLatin1Char('Z');
    const QString endTimeStr = session.endTime.toLocalTime().toString(QStringLiteral("yyyy-MM-ddThh:mm:ss")) + QLatin1Char('Z');

    const QString xmlPayload = QStringLiteral(
        "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n"
        "<CMSearchDescription xmlns=\"http://www.hikvision.com/ver20/XMLSchema\">\n"
        "  <searchID>%1</searchID>\n"
        "  <trackList>\n"
        "    <trackID>%2</trackID>\n"
        "  </trackList>\n"
        "  <timeSpanList>\n"
        "    <timeSpan>\n"
        "      <startTime>%3</startTime>\n"
        "      <endTime>%4</endTime>\n"
        "    </timeSpan>\n"
        "  </timeSpanList>\n"
        "  <maxResults>1000</maxResults>\n"
        "  <searchResultPostion>%5</searchResultPostion>\n"
        "  <metadataList>\n"
        "    <metadataDescriptor>//recordType.meta.std-cgi.com/motion</metadataDescriptor>\n"
        "  </metadataList>\n"
        "</CMSearchDescription>\n"
    ).arg(sessionId).arg(session.channelId * 100 + 1).arg(startTimeStr, endTimeStr).arg(session.currentPosition);

    QNetworkReply *reply = m_netManager->post(request, xmlPayload.toUtf8());
    reply->setProperty("sessionId", sessionId);
    reply->setProperty("username", m_currentUser);
    reply->setProperty("password", m_currentPassword);
    reply->setProperty("endpointKey", QStringLiteral("%1:%2").arg(ip).arg(port));

    const bool isRemote = session.recorderInfo.value(QStringLiteral("remoteRecorder"), false).toBool();
    QTimer *timeoutTimer = new QTimer(reply);
    timeoutTimer->setSingleShot(true);
    connect(timeoutTimer, &QTimer::timeout, reply, [reply]() {
        if (reply->isRunning()) {
            reply->abort();
        }
    });
    timeoutTimer->start(isRemote ? 8000 : 4500);

    m_activeReplies[sessionId] = reply;
    connect(reply, &QNetworkReply::finished, this, &HikvisionISAPI::onReplyFinished);
}

void HikvisionISAPI::searchMonthAvailability(const QVariantMap &recorderInfo, int channelId, int year, int month)
{
    if (Context::isDemoMode()) {
        const QString ip = HikvisionManager::sanitizeHost(recorderInfo.value(QStringLiteral("ip")).toString());
        const QDate today = QDate::currentDate();
        const QDate firstDay(year, month, 1);
        QVariantList days;
        if (firstDay.isValid() && firstDay <= today) {
            const int maxDay = (year == today.year() && month == today.month())
                                   ? today.day()
                                   : firstDay.daysInMonth();
            for (int d = 1; d <= maxDay; ++d) {
                days.append(d);
            }
        }
        QTimer::singleShot(40, this, [this, ip, channelId, year, month, days]() {
            emit monthAvailabilityFinished(ip, channelId, year, month, days, true);
        });
        return;
    }

    QString sessionId = QUuid::createUuid().toString();
    HikvisionSearchSession session;
    session.recorderInfo = recorderInfo;
    session.channelId = channelId;

    QDate firstDay(year, month, 1);
    QDate lastDay(year, month, firstDay.daysInMonth());

    session.startTime = QDateTime(firstDay, QTime(0, 0, 0), Qt::LocalTime);
    session.endTime = QDateTime(lastDay, QTime(23, 59, 59), Qt::LocalTime);
    session.isMonthSearch = true;
    session.isDailyDistribution = true;
    session.year = year;
    session.month = month;
    session.currentPosition = 1;
    m_sessions[sessionId] = session;

    doDailyDistributionRequest(sessionId);
}

void HikvisionISAPI::doSearchRequest(const QString &sessionId)
{
    if (!m_sessions.contains(sessionId)) return;
    const HikvisionSearchSession &session = m_sessions[sessionId];

    const QString ip = HikvisionManager::sanitizeHost(session.recorderInfo.value(QStringLiteral("ip")).toString());
    int port = session.recorderInfo.contains(QStringLiteral("httpPort"))
             ? session.recorderInfo.value(QStringLiteral("httpPort")).toInt()
             : 80;
    if (port <= 0) port = 80;

    const QString endpointKey = QStringLiteral("%1:%2").arg(ip).arg(port);
    const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    if (session.currentPosition == 1 && m_unreachableHttpEndpoints.contains(endpointKey)) {
        if (nowMs - m_unreachableHttpEndpoints.value(endpointKey) < 60000) {
            const HikvisionSearchSession copiedSession = session;
            m_sessions.remove(sessionId);
            searchViaSdkFallback(copiedSession, QStringLiteral("HTTP port cached as unreachable"));
            return;
        }
        m_unreachableHttpEndpoints.remove(endpointKey);
    }

    m_currentUser = session.recorderInfo.value(QStringLiteral("username")).toString();
    m_currentPassword = session.recorderInfo.value(QStringLiteral("password")).toString();

    const QString scheme = (port == 443 || port == 8443) ? QStringLiteral("https") : QStringLiteral("http");
    const QString hostStr = ip.contains(QLatin1Char(':')) ? QStringLiteral("[%1]").arg(ip) : ip;
    QUrl url(QStringLiteral("%1://%2:%3/ISAPI/ContentMgmt/search").arg(scheme, hostStr).arg(port));
    QNetworkRequest request(url);
    request.setHeader(QNetworkRequest::ContentTypeHeader, QStringLiteral("application/xml"));
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);

    QString startTimeStr = session.startTime.toLocalTime().toString(QStringLiteral("yyyy-MM-ddThh:mm:ss")) + QLatin1Char('Z');
    QString endTimeStr = session.endTime.toLocalTime().toString(QStringLiteral("yyyy-MM-ddThh:mm:ss")) + QLatin1Char('Z');

    qDebug() << "[ISAPI] doSearchRequest session:" << sessionId
             << "channelId:" << session.channelId
             << "startTime (orig):" << session.startTime.toString(Qt::ISODate)
             << "startTime (local):" << session.startTime.toLocalTime().toString(Qt::ISODate)
             << "startTimeStr:" << startTimeStr
             << "endTimeStr:" << endTimeStr
             << "pos:" << session.currentPosition;

    QString xmlPayload = QStringLiteral(
        "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n"
        "<CMSearchDescription xmlns=\"http://www.hikvision.com/ver20/XMLSchema\">\n"
        "  <searchID>%1</searchID>\n"
        "  <trackList>\n"
        "    <trackID>%2</trackID>\n"
        "  </trackList>\n"
        "  <timeSpanList>\n"
        "    <timeSpan>\n"
        "      <startTime>%3</startTime>\n"
        "      <endTime>%4</endTime>\n"
        "    </timeSpan>\n"
        "  </timeSpanList>\n"
        "  <maxResults>1000</maxResults>\n"
        "  <searchResultPostion>%5</searchResultPostion>\n"
        "  <metadataList>\n"
        "    <metadataDescriptor>//recordType.meta.std-cgi.com</metadataDescriptor>\n"
        "  </metadataList>\n"
        "</CMSearchDescription>\n"
    ).arg(sessionId).arg(session.channelId * 100 + 1).arg(startTimeStr, endTimeStr).arg(session.currentPosition);

    QNetworkReply *reply = m_netManager->post(request, xmlPayload.toUtf8());
    reply->setProperty("sessionId", sessionId);
    reply->setProperty("username", m_currentUser);
    reply->setProperty("password", m_currentPassword);
    reply->setProperty("endpointKey", endpointKey);

    const bool isRemote = session.recorderInfo.value(QStringLiteral("remoteRecorder"), false).toBool();
    QTimer *timeoutTimer = new QTimer(reply);
    timeoutTimer->setSingleShot(true);
    connect(timeoutTimer, &QTimer::timeout, reply, [reply]() {
        if (reply->isRunning()) {
            reply->abort();
        }
    });
    timeoutTimer->start(isRemote ? 8000 : 4500);

    m_activeReplies[sessionId] = reply;
    connect(reply, &QNetworkReply::finished, this, &HikvisionISAPI::onReplyFinished);
}

void HikvisionISAPI::doDailyDistributionRequest(const QString &sessionId)
{
    if (!m_sessions.contains(sessionId)) return;
    const HikvisionSearchSession &session = m_sessions[sessionId];

    const QString ip = HikvisionManager::sanitizeHost(session.recorderInfo.value(QStringLiteral("ip")).toString());
    int port = session.recorderInfo.contains(QStringLiteral("httpPort"))
             ? session.recorderInfo.value(QStringLiteral("httpPort")).toInt()
             : 80;
    if (port <= 0) port = 80;

    const QString endpointKey = QStringLiteral("%1:%2").arg(ip).arg(port);
    const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    if (m_unreachableHttpEndpoints.contains(endpointKey)) {
        if (nowMs - m_unreachableHttpEndpoints.value(endpointKey) < 60000) {
            const HikvisionSearchSession copiedSession = session;
            m_sessions.remove(sessionId);
            searchViaSdkFallback(copiedSession, QStringLiteral("HTTP port cached as unreachable"));
            return;
        }
        m_unreachableHttpEndpoints.remove(endpointKey);
    }

    if (m_unsupportedDailyDistEndpoints.contains(endpointKey)) {
        if (nowMs - m_unsupportedDailyDistEndpoints.value(endpointKey) < 600000) {
            const HikvisionSearchSession copiedSession = session;
            m_sessions.remove(sessionId);
            searchViaSdkFallback(copiedSession, QStringLiteral("ISAPI dailyDistribution cached as unsupported"));
            return;
        }
        m_unsupportedDailyDistEndpoints.remove(endpointKey);
    }

    m_currentUser = session.recorderInfo.value(QStringLiteral("username")).toString();
    m_currentPassword = session.recorderInfo.value(QStringLiteral("password")).toString();

    const QString scheme = (port == 443 || port == 8443) ? QStringLiteral("https") : QStringLiteral("http");
    const QString hostStr = ip.contains(QLatin1Char(':')) ? QStringLiteral("[%1]").arg(ip) : ip;
    const int trackId = session.channelId * 100 + 1;
    QUrl url(QStringLiteral("%1://%2:%3/ISAPI/ContentMgmt/record/tracks/%4/dailyDistribution")
                 .arg(scheme, hostStr).arg(port).arg(trackId));
    QNetworkRequest request(url);
    request.setHeader(QNetworkRequest::ContentTypeHeader, QStringLiteral("application/xml"));
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);

    QString xmlPayload = QStringLiteral(
        "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n"
        "<trackDailyParam version=\"2.0\" xmlns=\"http://www.isapi.org/ver20/XMLSchema\">\n"
        "  <year>%1</year>\n"
        "  <monthOfYear>%2</monthOfYear>\n"
        "</trackDailyParam>\n"
    ).arg(session.year).arg(session.month);

    qDebug() << "[ISAPI] doDailyDistributionRequest session:" << sessionId
             << "channelId:" << session.channelId
             << "year:" << session.year
             << "month:" << session.month;

    QNetworkReply *reply = m_netManager->post(request, xmlPayload.toUtf8());
    reply->setProperty("sessionId", sessionId);
    reply->setProperty("username", m_currentUser);
    reply->setProperty("password", m_currentPassword);
    reply->setProperty("endpointKey", endpointKey);

    const bool isRemote = session.recorderInfo.value(QStringLiteral("remoteRecorder"), false).toBool();
    QTimer *timeoutTimer = new QTimer(reply);
    timeoutTimer->setSingleShot(true);
    connect(timeoutTimer, &QTimer::timeout, reply, [reply]() {
        if (reply->isRunning()) {
            reply->abort();
        }
    });
    timeoutTimer->start(isRemote ? 8000 : 4500);

    m_activeReplies[sessionId] = reply;
    connect(reply, &QNetworkReply::finished, this, &HikvisionISAPI::onReplyFinished);
}

void HikvisionISAPI::onAuthenticationRequired(QNetworkReply *reply, QAuthenticator *authenticator)
{
    if (reply) {
        const int tries = reply->property("authAttempts").toInt();
        if (tries >= 1) {
            return;
        }
        reply->setProperty("authAttempts", tries + 1);
        QString user = reply->property("username").toString();
        QString pass = reply->property("password").toString();
        if (!user.isEmpty()) {
            authenticator->setUser(user);
            authenticator->setPassword(pass);
            return;
        }
    }
    authenticator->setUser(m_currentUser);
    authenticator->setPassword(m_currentPassword);
}

void HikvisionISAPI::onReplyFinished()
{
    QNetworkReply *reply = qobject_cast<QNetworkReply*>(sender());
    if (!reply) return;

    QString sessionId = reply->property("sessionId").toString();
    const QString endpointKey = reply->property("endpointKey").toString();
    m_activeReplies.remove(sessionId);
    reply->deleteLater();

    if (!m_sessions.contains(sessionId)) {
        return; // Session cancelled or already finished
    }

    HikvisionSearchSession session = m_sessions[sessionId];
    QString recorderIp = session.recorderInfo.value(QStringLiteral("ip")).toString();

    if (session.isClockOffsetQuery) {
        m_sessions.remove(sessionId);
        const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();

        auto finishClockFailure = [&]() {
            {
                std::lock_guard<std::mutex> lock(m_clockOffsetMutex);
                m_clockOffsetInFlight.remove(session.clockCleanIp);
            }
            emit recorderClockOffsetReady(recorderIp, 0, false);
        };

        if (reply->error() != QNetworkReply::NoError) {
            const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
            if (httpStatus == 0 && !endpointKey.isEmpty()) {
                m_unreachableHttpEndpoints.insert(endpointKey, nowMs);
            }
            qWarning() << "[Hikvision Clock] ISAPI /ISAPI/System/time failed for" << recorderIp
                       << ":" << reply->errorString() << "(HTTP status:" << httpStatus << ")";
            finishClockFailure();
            return;
        }

        if (!endpointKey.isEmpty()) {
            m_unreachableHttpEndpoints.remove(endpointKey);
        }

        const QByteArray response = reply->readAll();
        QXmlStreamReader xml(response);
        QDateTime nvrDt;
        while (!xml.atEnd() && !xml.hasError()) {
            if (xml.readNext() == QXmlStreamReader::StartElement &&
                xml.name().toString() == QLatin1String("localTime")) {
                const QString val = xml.readElementText().trimmed();
                const QString localPart = val.left(19);
                nvrDt = QDateTime::fromString(localPart, QStringLiteral("yyyy-MM-dd'T'HH:mm:ss"));
                nvrDt.setTimeSpec(Qt::LocalTime);
                if (nvrDt.isValid()) {
                    break;
                }
            }
        }

        if (xml.hasError() || !nvrDt.isValid() ||
            nvrDt.date().year() < 2000 || nvrDt.date().year() > 2100) {
            qWarning() << "[Hikvision Clock] Invalid /ISAPI/System/time XML for" << recorderIp;
            finishClockFailure();
            return;
        }

        const qint64 pcMidMs = (session.clockQueryStartMs + nowMs) / 2;
        const qint64 rawOffset = pcMidMs - (nvrDt.toMSecsSinceEpoch() + 500);
        const qint64 offsetMs = normalizeClockOffsetMs(rawOffset);

        {
            std::lock_guard<std::mutex> lock(m_clockOffsetMutex);
            m_clockOffsetCache.insert(session.clockCleanIp, ClockOffsetCacheEntry{offsetMs, nowMs, true});
            m_clockOffsetInFlight.remove(session.clockCleanIp);
        }

        qDebug() << "[Hikvision Clock] ISAPI IP:" << recorderIp
                 << "NVR time:" << nvrDt.toString(Qt::ISODate)
                 << "PC time:" << QDateTime::fromMSecsSinceEpoch(pcMidMs).toLocalTime().toString(Qt::ISODate)
                 << "offsetMs:" << offsetMs;
        emit recorderClockOffsetReady(recorderIp, offsetMs, true);
        return;
    }

    if (session.isEarliestProbe) {
        m_sessions.remove(sessionId);

        if (reply->error() != QNetworkReply::NoError) {
            const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
            if (httpStatus == 0 && !endpointKey.isEmpty()) {
                m_unreachableHttpEndpoints.insert(endpointKey, QDateTime::currentMSecsSinceEpoch());
            }
            qWarning() << "[ISAPI EarliestProbe] failed:" << reply->errorString() << "(HTTP status:" << httpStatus << ")";
            emit recordTimeSpanFinished(recorderIp, session.channelId, 0, 0, false);
            return;
        }

        if (!endpointKey.isEmpty()) {
            m_unreachableHttpEndpoints.remove(endpointKey);
        }

        const QByteArray response = reply->readAll();
        QXmlStreamReader xml(response);
        bool inMatchList = false;
        bool inMatchItem = false;
        QDateTime earliestDt;

        while (!xml.atEnd() && !xml.hasError()) {
            const QXmlStreamReader::TokenType token = xml.readNext();
            if (token == QXmlStreamReader::StartElement) {
                const QString name = xml.name().toString();
                if (name == QLatin1String("matchList")) {
                    inMatchList = true;
                } else if (inMatchList && name == QLatin1String("searchMatchItem")) {
                    inMatchItem = true;
                } else if (inMatchItem && name == QLatin1String("startTime")) {
                    QString val = xml.readElementText().trimmed();
                    if (val.endsWith(QLatin1Char('Z'))) {
                        val.chop(1);
                        earliestDt = QDateTime::fromString(val, Qt::ISODate);
                        earliestDt.setTimeSpec(Qt::LocalTime);
                    } else {
                        earliestDt = QDateTime::fromString(val, Qt::ISODate).toLocalTime();
                    }
                    if (earliestDt.isValid()) {
                        break;
                    }
                }
            } else if (token == QXmlStreamReader::EndElement) {
                const QString name = xml.name().toString();
                if (name == QLatin1String("matchList")) {
                    inMatchList = false;
                } else if (name == QLatin1String("searchMatchItem")) {
                    inMatchItem = false;
                }
            }
        }

        if (xml.hasError()) {
            emit recordTimeSpanFinished(recorderIp, session.channelId, 0, 0, false);
            return;
        }

        if (earliestDt.isValid()) {
            emit recordTimeSpanFinished(recorderIp, session.channelId,
                                        earliestDt.toMSecsSinceEpoch(),
                                        QDateTime::currentMSecsSinceEpoch(), true);
        } else {
            emit recordTimeSpanFinished(recorderIp, session.channelId, 0, 0, true);
        }
        return;
    }

    if (session.isDailyDistribution) {
        m_sessions.remove(sessionId);

        if (reply->error() != QNetworkReply::NoError) {
            const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
            const QByteArray errBody = reply->readAll();
            const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
            qWarning() << "[ISAPI] dailyDistribution failed:" << reply->errorString() << "(HTTP status:" << httpStatus << ")";

            if (httpStatus == 401) {
                emit monthAvailabilityFinished(recorderIp, session.channelId, session.year, session.month, QVariantList(), false);
                return;
            }
            if (httpStatus == 403) {
                const QString bodyLower = QString::fromUtf8(errBody).toLower();
                if (bodyLower.contains(QLatin1String("notsupport")) ||
                    bodyLower.contains(QLatin1String("invalidoperation")) ||
                    bodyLower.contains(QLatin1String("badurl"))) {
                    if (!endpointKey.isEmpty()) {
                        m_unsupportedDailyDistEndpoints.insert(endpointKey, nowMs);
                    }
                    session.isDailyDistribution = false;
                    m_sessions[sessionId] = session;
                    doSearchRequest(sessionId);
                } else {
                    emit monthAvailabilityFinished(recorderIp, session.channelId, session.year, session.month, QVariantList(), false);
                }
                return;
            }
            if (httpStatus == 0 && !endpointKey.isEmpty()) {
                m_unreachableHttpEndpoints.insert(endpointKey, nowMs);
                searchViaSdkFallback(session, reply->errorString());
                return;
            }
            if (!endpointKey.isEmpty()) {
                m_unsupportedDailyDistEndpoints.insert(endpointKey, nowMs);
            }
            searchViaSdkFallback(session, QStringLiteral("ISAPI dailyDistribution HTTP %1").arg(httpStatus));
            return;
        }

        if (!endpointKey.isEmpty()) {
            m_unreachableHttpEndpoints.remove(endpointKey);
        }

        const QByteArray response = reply->readAll();
        QXmlStreamReader xml(response);
        bool sawDailyDist = false;
        bool inDay = false;
        int currentDay = 0;
        bool currentHasRecord = false;
        QSet<int> daysSet;

        while (!xml.atEnd() && !xml.hasError()) {
            const QXmlStreamReader::TokenType token = xml.readNext();
            if (token == QXmlStreamReader::StartElement) {
                const QString name = xml.name().toString();
                if (name == QLatin1String("trackDailyDistribution")) {
                    sawDailyDist = true;
                } else if (name == QLatin1String("day")) {
                    inDay = true;
                    currentDay = 0;
                    currentHasRecord = false;
                } else if (inDay && name == QLatin1String("dayOfMonth")) {
                    currentDay = xml.readElementText().trimmed().toInt();
                } else if (inDay && name == QLatin1String("record")) {
                    const QString v = xml.readElementText().trimmed().toLower();
                    currentHasRecord = (v == QLatin1String("true") || v == QLatin1String("1"));
                }
            } else if (token == QXmlStreamReader::EndElement) {
                if (xml.name() == QLatin1String("day")) {
                    if (currentHasRecord && currentDay >= 1 && currentDay <= 31) {
                        daysSet.insert(currentDay);
                    }
                    inDay = false;
                }
            }
        }

        if (xml.hasError() || !sawDailyDist) {
            qWarning() << "[ISAPI] dailyDistribution XML error or unexpected root:" << xml.errorString();
            if (!endpointKey.isEmpty()) {
                m_unsupportedDailyDistEndpoints.insert(endpointKey, QDateTime::currentMSecsSinceEpoch());
            }
            searchViaSdkFallback(session, xml.hasError() ? xml.errorString() : QStringLiteral("Invalid dailyDistribution XML"));
            return;
        }

        QList<int> sortedDays = daysSet.values();
        std::sort(sortedDays.begin(), sortedDays.end());
        QVariantList daysList;
        daysList.reserve(sortedDays.size());
        for (int d : sortedDays) {
            daysList.append(d);
        }

        qDebug() << "[ISAPI] Fast dailyDistribution finished for channel:" << session.channelId << "days:" << daysList;
        emit monthAvailabilityFinished(recorderIp, session.channelId, session.year, session.month, daysList, true);
        return;
    }

    if (session.isMotionPrecheck) {
        m_sessions.remove(sessionId);
        const QString chanKey = buildMotionChanKey(session.recorderInfo, session.channelId);

        if (reply->error() == QNetworkReply::NoError) {
            if (!endpointKey.isEmpty()) {
                m_unreachableHttpEndpoints.remove(endpointKey);
            }
            const QByteArray response = reply->readAll();
            QXmlStreamReader xml(response);
            bool foundEnabled = false;
            bool isEnabled = false;
            while (!xml.atEnd() && !xml.hasError()) {
                if (xml.readNext() == QXmlStreamReader::StartElement && xml.name() == QLatin1String("enabled")) {
                    const QString val = xml.readElementText().trimmed().toLower();
                    foundEnabled = true;
                    isEnabled = (val == QLatin1String("true") || val == QLatin1String("1"));
                    break;
                }
            }
            if (foundEnabled) {
                if (!isEnabled) {
                    setCachedMotionState(chanKey, MotionChannelState::Disabled);
                    emit motionSearchFinished(recorderIp, session.channelId, session.startTime, QVariantList(), QStringLiteral("disabled"));
                    return;
                }
                setCachedMotionState(chanKey, MotionChannelState::Enabled);
            }
            m_sessions[sessionId] = session;
            doMotionIsapiSearchRequest(sessionId);
            return;
        }

        const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        if (httpStatus == 401) {
            emit motionSearchFinished(recorderIp, session.channelId, session.startTime, QVariantList(), QStringLiteral("failed"));
            return;
        }
        if (httpStatus == 0 && !endpointKey.isEmpty()) {
            m_unreachableHttpEndpoints.insert(endpointKey, QDateTime::currentMSecsSinceEpoch());
            emit motionSearchFinished(recorderIp, session.channelId, session.startTime, QVariantList(), QStringLiteral("failed"));
            return;
        }
        if (session.motionPrecheckStep == 0 && (httpStatus == 404 || httpStatus == 400 || httpStatus == 501)) {
            session.motionPrecheckStep = 1;
            m_sessions[sessionId] = session;
            doMotionPrecheckRequest(sessionId);
            return;
        }
        // Fallback: HTTP 403 or precheck URL unavailable -> let actual motion search determine capability
        m_sessions[sessionId] = session;
        doMotionIsapiSearchRequest(sessionId);
        return;
    }

    if (reply->error() != QNetworkReply::NoError) {
        const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        const QByteArray errBody = reply->readAll();
        qWarning() << "[ISAPI] HTTP Search failed:" << reply->errorString() << "(HTTP status:" << httpStatus << ")";
        m_sessions.remove(sessionId);

        if (session.isMotionSearch) {
            const QString chanKey = buildMotionChanKey(session.recorderInfo, session.channelId);
            const QString bodyLower = QString::fromUtf8(errBody).toLower();
            if (httpStatus == 404 || httpStatus == 501 ||
                bodyLower.contains(QLatin1String("notsupport")) ||
                bodyLower.contains(QLatin1String("invalidoperation")) ||
                bodyLower.contains(QLatin1String("badurl"))) {
                setCachedMotionState(chanKey, MotionChannelState::Unsupported);
                emit motionSearchFinished(recorderIp, session.channelId, session.startTime, QVariantList(), QStringLiteral("unsupported"));
                return;
            }
            if (httpStatus == 0 && !endpointKey.isEmpty()) {
                m_unreachableHttpEndpoints.insert(endpointKey, QDateTime::currentMSecsSinceEpoch());
            }
            if (!session.accumulatedMotionSegments.isEmpty()) {
                emit motionSearchFinished(recorderIp, session.channelId, session.startTime,
                                          coalesceSegments(session.accumulatedMotionSegments, 2000), QStringLiteral("ok"));
            } else {
                emit motionSearchFinished(recorderIp, session.channelId, session.startTime, QVariantList(), QStringLiteral("failed"));
            }
            return;
        }

        if (httpStatus == 401 || httpStatus == 403) {
            const QString rawIp = session.recorderInfo.value(QStringLiteral("ip")).toString();
            const QString cleanIp = HikvisionManager::sanitizeHost(rawIp);
            int sdkPort = session.recorderInfo.value(QStringLiteral("sdkPort"),
                          session.recorderInfo.value(QStringLiteral("port"), 8000)).toInt();
            if (sdkPort <= 0) sdkPort = 8000;
            const QString user = session.recorderInfo.value(QStringLiteral("username")).toString();
            const QString pass = session.recorderInfo.value(QStringLiteral("password")).toString();
            const QByteArray wwwAuth = reply->rawHeader("WWW-Authenticate");
            const bool isStaleNonce = wwwAuth.toLower().contains("stale=\"true\"") || wwwAuth.toLower().contains("stale=true");
            const bool hasSdkSession = HikvisionManager::instance() &&
                                       HikvisionManager::instance()->hasMatchingSession(cleanIp, sdkPort, user, pass);

            if (httpStatus == 401 && isStaleNonce && m_netManager) {
                m_netManager->clearAccessCache();
            }

            qWarning() << "[ISAPI] Auth failure details for" << cleanIp
                       << "http:" << httpStatus
                       << "authAttempts:" << reply->property("authAttempts").toInt()
                       << "staleNonce:" << isStaleNonce
                       << "hasMatchingSdkSession:" << hasSdkSession
                       << "wwwAuthScheme:" << QString::fromLatin1(wwwAuth.left(24)).simplified();

            // Reuse an already-authenticated SDK session safely (zero new NET_DVR_Login_V40 attempts,
            // so this cannot trigger or extend Hikvision Illegal Login Lock).
            if (hasSdkSession) {
                searchViaSdkFallback(session, QStringLiteral("HTTP %1 (reusing active SDK session)").arg(httpStatus));
                return;
            }

            // Do not trigger a fresh SDK login on explicit HTTP authentication failure (prevents Illegal Login Lock)
            if (session.isMonthSearch) {
                emit monthAvailabilityFinished(recorderIp, session.channelId, session.year, session.month, QVariantList(), false);
            } else {
                emit searchFailed(recorderIp, session.channelId, session.startTime, reply->errorString());
            }
            return;
        }

        if (httpStatus == 0 && !endpointKey.isEmpty()) {
            m_unreachableHttpEndpoints.insert(endpointKey, QDateTime::currentMSecsSinceEpoch());
        }

        if (session.accumulatedSegments.isEmpty() && session.accumulatedDays.isEmpty()) {
            searchViaSdkFallback(session, reply->errorString());
            return;
        }

        if (session.isMonthSearch) {
            QVariantList daysList;
            for (int d : session.accumulatedDays) daysList.append(d);
            emit monthAvailabilityFinished(recorderIp, session.channelId, session.year, session.month, daysList, !daysList.isEmpty());
        } else {
            emit searchFinished(recorderIp, session.channelId, session.startTime, coalesceSegments(session.accumulatedSegments));
        }
        return;
    }

    if (!endpointKey.isEmpty()) {
        m_unreachableHttpEndpoints.remove(endpointKey);
    }

    HikvisionSearchSession &activeSession = m_sessions[sessionId];
    QByteArray response = reply->readAll();
    QXmlStreamReader xml(response);

    bool inMatchList = false;
    bool inMatchItem = false;
    bool currentItemIsMotion = false;
    QString responseStatusStrg;

    QDateTime currentStart;
    QDateTime currentEnd;

    int matchItemsCount = 0;

    while (!xml.atEnd() && !xml.hasError()) {
        QXmlStreamReader::TokenType token = xml.readNext();

        if (token == QXmlStreamReader::StartElement) {
            QString name = xml.name().toString();
            if (name == QLatin1String("responseStatusStrg")) {
                responseStatusStrg = xml.readElementText().trimmed();
            } else if (name == QLatin1String("matchList")) {
                inMatchList = true;
            } else if (inMatchList && name == QLatin1String("searchMatchItem")) {
                inMatchItem = true;
                currentItemIsMotion = false;
                matchItemsCount++;
            } else if (inMatchItem && name == QLatin1String("startTime")) {
                QString val = xml.readElementText();
                currentStart = QDateTime::fromString(val, Qt::ISODate).toLocalTime();
            } else if (inMatchItem && name == QLatin1String("endTime")) {
                QString val = xml.readElementText();
                currentEnd = QDateTime::fromString(val, Qt::ISODate).toLocalTime();
            } else if (inMatchItem && name == QLatin1String("metadataDescriptor")) {
                const QString meta = xml.readElementText().trimmed().toLower();
                if (meta.contains(QLatin1String("motion"))) {
                    currentItemIsMotion = true;
                }
            }
        } else if (token == QXmlStreamReader::EndElement) {
            QString name = xml.name().toString();
            if (name == QLatin1String("matchList")) {
                inMatchList = false;
            } else if (name == QLatin1String("searchMatchItem")) {
                inMatchItem = false;
                if (currentStart.isValid() && currentEnd.isValid()) {
                    if (activeSession.isMonthSearch) {
                        int day = currentStart.date().day();
                        if (!activeSession.accumulatedDays.contains(day)) {
                            activeSession.accumulatedDays.append(day);
                        }
                    } else if (activeSession.isMotionSearch) {
                        QVariantMap segment;
                        segment[QStringLiteral("startTime")] = currentStart.toMSecsSinceEpoch();
                        segment[QStringLiteral("endTime")] = currentEnd.toMSecsSinceEpoch();
                        activeSession.accumulatedMotionSegments.append(segment);
                    } else {
                        QVariantMap segment;
                        segment[QStringLiteral("startTime")] = currentStart.toMSecsSinceEpoch();
                        segment[QStringLiteral("endTime")] = currentEnd.toMSecsSinceEpoch();
                        activeSession.accumulatedSegments.append(segment);
                        if (currentItemIsMotion) {
                            activeSession.accumulatedMotionSegments.append(segment);
                        } else {
                            activeSession.sawNonMotionSegment = true;
                        }
                    }
                }
                currentStart = QDateTime();
                currentEnd = QDateTime();
                currentItemIsMotion = false;
            }
        }
    }

    if (xml.hasError()) {
        qWarning() << "[ISAPI] XML parsing error:" << xml.errorString();
        const HikvisionSearchSession copied = activeSession;
        m_sessions.remove(sessionId);
        if (copied.isMotionSearch) {
            if (!copied.accumulatedMotionSegments.isEmpty()) {
                emit motionSearchFinished(recorderIp, copied.channelId, copied.startTime,
                                          coalesceSegments(copied.accumulatedMotionSegments, 2000), QStringLiteral("ok"));
            } else {
                emit motionSearchFinished(recorderIp, copied.channelId, copied.startTime, QVariantList(), QStringLiteral("failed"));
            }
            return;
        }
        if (copied.accumulatedSegments.isEmpty() && copied.accumulatedDays.isEmpty()) {
            searchViaSdkFallback(copied, xml.errorString());
            return;
        }
        if (copied.isMonthSearch) {
            QVariantList daysList;
            for (int d : copied.accumulatedDays) daysList.append(d);
            emit monthAvailabilityFinished(recorderIp, copied.channelId, copied.year, copied.month, daysList, false);
        } else {
            emit searchFailed(recorderIp, copied.channelId, copied.startTime, xml.errorString());
        }
        return;
    }

    auto emitRegularOrMotionResult = [&]() {
        if (activeSession.isMonthSearch) {
            QVariantList daysList;
            for (int d : activeSession.accumulatedDays) {
                daysList.append(d);
            }
            qDebug() << "[ISAPI] Month availability finished for channel:" << activeSession.channelId << "days:" << daysList;
            emit monthAvailabilityFinished(recorderIp, activeSession.channelId, activeSession.year, activeSession.month, daysList, true);
            return;
        }
        const QString chanKey = buildMotionChanKey(activeSession.recorderInfo, activeSession.channelId);
        if (activeSession.isMotionSearch) {
            const QVariantList mergedMotion = coalesceSegments(activeSession.accumulatedMotionSegments, 2000);
            setCachedMotionState(chanKey, MotionChannelState::Enabled);
            qDebug() << "[ISAPI Motion] Motion search finished for channel:" << activeSession.channelId
                     << "events:" << activeSession.accumulatedMotionSegments.count() << "-> coalesced:" << mergedMotion.count();
            emit motionSearchFinished(recorderIp, activeSession.channelId, activeSession.startTime, mergedMotion, QStringLiteral("ok"));
            return;
        }

        if (!activeSession.accumulatedMotionSegments.isEmpty()) {
            setCachedMotionState(chanKey, MotionChannelState::Enabled);
            if (!activeSession.sawNonMotionSegment) {
                const QVariantList mergedMotion = coalesceSegments(activeSession.accumulatedMotionSegments, 2000);
                emit motionSearchFinished(recorderIp, activeSession.channelId, activeSession.startTime, mergedMotion, QStringLiteral("ok"));
            }
        }
        const QVariantList mergedSegments = coalesceSegments(activeSession.accumulatedSegments);
        qDebug() << "[ISAPI] Day search finished for channel:" << activeSession.channelId
                 << "segments:" << activeSession.accumulatedSegments.count() << "-> coalesced:" << mergedSegments.count();
        emit searchFinished(recorderIp, activeSession.channelId, activeSession.startTime, mergedSegments);
    };

    if (matchItemsCount == 0) {
        if (!activeSession.isMotionSearch && activeSession.accumulatedSegments.isEmpty() && activeSession.accumulatedDays.isEmpty()) {
            const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
            const QString snippet = QString::fromUtf8(response.left(400)).simplified();
            qDebug() << "[ISAPI] Empty search result for ip:" << recorderIp
                     << "channel:" << activeSession.channelId
                     << "http:" << httpStatus
                     << "status:" << responseStatusStrg
                     << "range:" << activeSession.startTime.toLocalTime().toString(Qt::ISODate)
                     << ".." << activeSession.endTime.toLocalTime().toString(Qt::ISODate)
                     << "body:" << snippet;
        }
        emitRegularOrMotionResult();
        m_sessions.remove(sessionId);
        return;
    }

    const int maxItems = activeSession.isMotionSearch ? 25000 : 100000;
    if (responseStatusStrg == QLatin1String("MORE") && activeSession.currentPosition < maxItems) {
        qDebug() << "[ISAPI] Session" << sessionId << "status MORE; paginating next page from:" << (activeSession.currentPosition + matchItemsCount);
        activeSession.currentPosition += matchItemsCount;
        if (activeSession.isMotionSearch) {
            doMotionIsapiSearchRequest(sessionId);
        } else {
            doSearchRequest(sessionId);
        }
    } else {
        emitRegularOrMotionResult();
        m_sessions.remove(sessionId);
    }
}

void HikvisionISAPI::searchViaSdkFallback(const HikvisionSearchSession &session, const QString &fallbackReason)
{
    const QString rawIp = session.recorderInfo.value(QStringLiteral("ip")).toString();
    const QString cleanIp = HikvisionManager::sanitizeHost(rawIp);
    int sdkPort = session.recorderInfo.value(QStringLiteral("sdkPort"),
                  session.recorderInfo.value(QStringLiteral("port"), 8000)).toInt();
    if (sdkPort <= 0) {
        sdkPort = 8000;
    }
    const QString user = session.recorderInfo.value(QStringLiteral("username")).toString();
    const QString pass = session.recorderInfo.value(QStringLiteral("password")).toString();
    const int channelId = session.channelId;
    const QDateTime startTime = session.startTime;
    const QDateTime endTime = session.endTime;
    const bool isMonthSearch = session.isMonthSearch;
    const int year = session.year;
    const int month = session.month;
    const QString chanKey = buildMotionChanKey(session.recorderInfo, channelId);
    const uint64_t expectedGen = m_cancelGen.load();

    if (!HikvisionManager::instance() || cleanIp.isEmpty()) {
        if (isMonthSearch) {
            emit monthAvailabilityFinished(rawIp, channelId, year, month, QVariantList(), false);
        } else {
            emit searchFailed(rawIp, channelId, startTime, fallbackReason);
        }
        return;
    }

    qDebug() << "[ISAPI -> SDK Fallback] Querying recordings via NET_DVR_FindFile_V40 on" << cleanIp << ":" << sdkPort
             << "channel:" << channelId << "reason:" << fallbackReason;

    QPointer<HikvisionISAPI> self(this);
    QThread *thread = QThread::create([this, self, rawIp, cleanIp, sdkPort, user, pass, channelId,
                                       chanKey, startTime, endTime, isMonthSearch, year, month, expectedGen, fallbackReason]() {
        HikvisionManager *mgr = HikvisionManager::instance();
        if (!mgr || m_cancelGen.load() != expectedGen) {
            return;
        }

        NET_DVR_DEVICEINFO_V40 devInfo;
        std::memset(&devInfo, 0, sizeof(devInfo));
        HikvisionManager::SessionHandle sdkSession = mgr->acquireSession(cleanIp, sdkPort, user, pass);
        const LONG userId = sdkSession.userId;
        if (userId < 0) {
            if (self && m_cancelGen.load() == expectedGen) {
                QMetaObject::invokeMethod(self, [self, rawIp, channelId, startTime, isMonthSearch, year, month, fallbackReason]() {
                    if (!self) return;
                    if (isMonthSearch) {
                        emit self->monthAvailabilityFinished(rawIp, channelId, year, month, QVariantList(), false);
                    } else {
                        emit self->searchFailed(rawIp, channelId, startTime, fallbackReason);
                    }
                }, Qt::QueuedConnection);
            }
            return;
        }
        mgr->getDeviceInfo(cleanIp, devInfo);

        const int realSdkChannel = resolveSdkChannel(devInfo, channelId);

        const QDateTime localStart = startTime.toLocalTime();
        const QDateTime localEnd = endTime.toLocalTime();

        NET_DVR_FILECOND_V40 cond;
        std::memset(&cond, 0, sizeof(cond));
        cond.lChannel = static_cast<LONG>(realSdkChannel);
        cond.dwFileType = 0xff;
        cond.dwIsLocked = 0xff;
        cond.struStartTime.dwYear = static_cast<DWORD>(localStart.date().year());
        cond.struStartTime.dwMonth = static_cast<DWORD>(localStart.date().month());
        cond.struStartTime.dwDay = static_cast<DWORD>(localStart.date().day());
        cond.struStartTime.dwHour = static_cast<DWORD>(localStart.time().hour());
        cond.struStartTime.dwMinute = static_cast<DWORD>(localStart.time().minute());
        cond.struStartTime.dwSecond = static_cast<DWORD>(localStart.time().second());

        cond.struStopTime.dwYear = static_cast<DWORD>(localEnd.date().year());
        cond.struStopTime.dwMonth = static_cast<DWORD>(localEnd.date().month());
        cond.struStopTime.dwDay = static_cast<DWORD>(localEnd.date().day());
        cond.struStopTime.dwHour = static_cast<DWORD>(localEnd.time().hour());
        cond.struStopTime.dwMinute = static_cast<DWORD>(localEnd.time().minute());
        cond.struStopTime.dwSecond = static_cast<DWORD>(localEnd.time().second());

        QVariantList segments;
        QVariantList motionSegments;
        bool sawNonMotion = false;
        QSet<int> daysSet;
        bool queryOk = false;

        if (isMonthSearch) {
            NET_DVR_MRD_SEARCH_PARAM mrdParam;
            std::memset(&mrdParam, 0, sizeof(mrdParam));
            mrdParam.dwSize = sizeof(mrdParam);
            mrdParam.struStreamInfo.dwSize = sizeof(mrdParam.struStreamInfo);
            mrdParam.struStreamInfo.dwChannel = static_cast<DWORD>(realSdkChannel);
            mrdParam.wYear = static_cast<WORD>(year);
            mrdParam.byMonth = static_cast<BYTE>(month);
            mrdParam.byDrawFrame = 0;
            mrdParam.byStreamType = 0;
            mrdParam.byLocalOrUTC = 0;

            NET_DVR_MRD_SEARCH_RESULT mrdResult;
            std::memset(&mrdResult, 0, sizeof(mrdResult));
            mrdResult.dwSize = sizeof(mrdResult);
            DWORD dwStatus = 0;

            if (NET_DVR_GetDeviceConfig(userId, NET_DVR_GET_MONTHLY_RECORD_DISTRIBUTION, 1,
                                        &mrdParam, sizeof(mrdParam), &dwStatus,
                                        &mrdResult, sizeof(mrdResult)) && dwStatus == 0) {
                const int maxDays = QDate(year, month, 1).daysInMonth();
                for (int d = 1; d <= maxDays && d <= 31; ++d) {
                    if (mrdResult.byRecordDistribution[d - 1] != 0 || mrdResult.byHasEventRecode[d - 1] != 0) {
                        daysSet.insert(d);
                    }
                }
                queryOk = true;
                qDebug() << "[SDK MRD] Fast monthly distribution succeeded for channel:" << channelId << "days:" << daysSet.size();
            } else {
                qDebug() << "[SDK MRD] fallback to FindFile_V40, err:" << NET_DVR_GetLastError() << "status:" << dwStatus;
            }
        }

        if (!isMonthSearch || !queryOk) {
            cond.byQuickSearch = 1;
            LONG findHandle = NET_DVR_FindFile_V40(userId, &cond);
            if (findHandle < 0) {
                qDebug() << "[ISAPI -> SDK Fallback] FindFile_V40 with byQuickSearch=1 failed (err:" << NET_DVR_GetLastError() << "), retrying with byQuickSearch=0";
                cond.byQuickSearch = 0;
                findHandle = NET_DVR_FindFile_V40(userId, &cond);
            }
            if (findHandle >= 0) {
                queryOk = true;
                NET_DVR_FINDDATA_V40 findData;
                int safetyCount = 0;
                while (m_cancelGen.load() == expectedGen && safetyCount < 100000) {
                    std::memset(&findData, 0, sizeof(findData));
                    const LONG res = NET_DVR_FindNextFile_V40(findHandle, &findData);
                    if (res == NET_DVR_ISFINDING) {
                        QThread::msleep(5);
                        continue;
                    }
                    if (res == NET_DVR_FILE_SUCCESS) {
                        ++safetyCount;
                        const auto &st = findData.struStartTime;
                        const auto &et = findData.struStopTime;
                        if (isMonthSearch) {
                            const QDate sDate(static_cast<int>(st.dwYear), static_cast<int>(st.dwMonth), static_cast<int>(st.dwDay));
                            const QDate eDate(static_cast<int>(et.dwYear), static_cast<int>(et.dwMonth), static_cast<int>(et.dwDay));
                            if (sDate.isValid()) {
                                QDate cur = sDate;
                                const QDate endCap = (eDate.isValid() && eDate >= sDate) ? eDate : sDate;
                                while (cur <= endCap) {
                                    if (cur.year() == year && cur.month() == month) {
                                        daysSet.insert(cur.day());
                                    }
                                    cur = cur.addDays(1);
                                }
                            }
                        } else {
                            // Match ISAPI XML timestamp convention (wall-clock encoded in UTC epoch, shifted to local time in QML)
                            const QDateTime sDt(QDate(static_cast<int>(st.dwYear), static_cast<int>(st.dwMonth), static_cast<int>(st.dwDay)),
                                                QTime(static_cast<int>(st.dwHour), static_cast<int>(st.dwMinute), static_cast<int>(st.dwSecond)),
                                                Qt::UTC);
                            const QDateTime eDt(QDate(static_cast<int>(et.dwYear), static_cast<int>(et.dwMonth), static_cast<int>(et.dwDay)),
                                                QTime(static_cast<int>(et.dwHour), static_cast<int>(et.dwMinute), static_cast<int>(et.dwSecond)),
                                                Qt::UTC);
                            if (sDt.isValid() && eDt.isValid()) {
                                QVariantMap seg;
                                seg.insert(QStringLiteral("startTime"), sDt.toMSecsSinceEpoch());
                                seg.insert(QStringLiteral("endTime"), eDt.toMSecsSinceEpoch());
                                segments.append(seg);
                                if (findData.byFileType == 1 || findData.byFileType == 3 || findData.byFileType == 4) {
                                    motionSegments.append(seg);
                                } else {
                                    sawNonMotion = true;
                                }
                            }
                        }
                        continue;
                    }
                    if (res == NET_DVR_NOMOREFILE || res == NET_DVR_FILE_NOFIND) {
                        break;
                    }
                    qWarning() << "[ISAPI -> SDK Fallback] NET_DVR_FindNextFile_V40 stopped with code:" << res;
                    break;
                }
                NET_DVR_FindClose_V30(findHandle);
            } else {
                qWarning() << "[ISAPI -> SDK Fallback] NET_DVR_FindFile_V40 failed with error:" << NET_DVR_GetLastError();
            }
        }

        if (!isMonthSearch && queryOk) {
            segments = coalesceSegments(segments, 2000);
            if (!motionSegments.isEmpty()) {
                motionSegments = coalesceSegments(motionSegments, 2000);
                setCachedMotionState(chanKey, MotionChannelState::Enabled);
            }
        }

        mgr->releaseSession(cleanIp, sdkSession);

        if (self && m_cancelGen.load() == expectedGen) {
            QList<int> sortedDays = daysSet.values();
            std::sort(sortedDays.begin(), sortedDays.end());
            QVariantList daysList;
            for (int d : sortedDays) {
                daysList.append(d);
            }

            QMetaObject::invokeMethod(self, [self, rawIp, channelId, startTime, isMonthSearch, year, month,
                                             queryOk, segments, motionSegments, sawNonMotion, daysList, fallbackReason]() {
                if (!self) return;
                if (isMonthSearch) {
                    qDebug() << "[ISAPI -> SDK Fallback] Month availability finished for channel:" << channelId << "days:" << daysList;
                    emit self->monthAvailabilityFinished(rawIp, channelId, year, month, daysList, queryOk);
                } else if (queryOk) {
                    if (!motionSegments.isEmpty() && !sawNonMotion) {
                        emit self->motionSearchFinished(rawIp, channelId, startTime, motionSegments, QStringLiteral("ok"));
                    }
                    qDebug() << "[ISAPI -> SDK Fallback] Day search finished for channel:" << channelId << "segments:" << segments.count();
                    emit self->searchFinished(rawIp, channelId, startTime, segments);
                } else {
                    emit self->searchFailed(rawIp, channelId, startTime, fallbackReason);
                }
            }, Qt::QueuedConnection);
        }
    });

    {
        std::lock_guard<std::mutex> lock(m_sdkThreadsMutex);
        m_sdkSearchThreads.append(thread);
    }

    connect(thread, &QThread::finished, this, [this, thread]() {
        std::lock_guard<std::mutex> lock(m_sdkThreadsMutex);
        m_sdkSearchThreads.removeOne(thread);
    });
    connect(thread, &QThread::finished, thread, &QThread::deleteLater);
    thread->start();
}

void HikvisionISAPI::queryRecordTimeSpan(const QVariantMap &recorderInfo, int channelId)
{
    const QString rawIp = recorderInfo.value(QStringLiteral("ip")).toString();
    const QString cleanIp = HikvisionManager::sanitizeHost(rawIp);

    if (Context::isDemoMode()) {
        const QDateTime now = QDateTime::currentDateTime();
        const int daysBack = 14 + ((qMax(1, channelId) - 1) % 4) * 5;
        const int hoursExtra = 3 + ((qMax(1, channelId) * 5) % 19);
        const qint64 earliestMs = now.addDays(-daysBack).addSecs(-static_cast<qint64>(hoursExtra) * 3600).toMSecsSinceEpoch();
        const qint64 latestMs = now.toMSecsSinceEpoch();
        QTimer::singleShot(40, this, [this, rawIp, channelId, earliestMs, latestMs]() {
            emit recordTimeSpanFinished(rawIp, channelId, earliestMs, latestMs, true);
        });
        return;
    }

    int sdkPort = recorderInfo.value(QStringLiteral("sdkPort"),
                  recorderInfo.value(QStringLiteral("port"), 8000)).toInt();
    if (sdkPort <= 0) {
        sdkPort = 8000;
    }
    const QString user = recorderInfo.value(QStringLiteral("username")).toString();
    const QString pass = recorderInfo.value(QStringLiteral("password")).toString();
    const uint64_t expectedGen = m_cancelGen.load();

    if (!HikvisionManager::instance() || cleanIp.isEmpty()) {
        queryRecordTimeSpanViaIsapiFallback(recorderInfo, channelId);
        return;
    }

    QPointer<HikvisionISAPI> self(this);
    QThread *thread = QThread::create([this, self, recorderInfo, rawIp, cleanIp, sdkPort, user, pass, channelId, expectedGen]() {
        HikvisionManager *mgr = HikvisionManager::instance();
        if (!mgr || m_cancelGen.load() != expectedGen) {
            return;
        }

        NET_DVR_DEVICEINFO_V40 devInfo;
        std::memset(&devInfo, 0, sizeof(devInfo));
        const LONG userId = mgr->loginShared(cleanIp, sdkPort, user, pass, devInfo);
        if (userId < 0) {
            if (self && m_cancelGen.load() == expectedGen) {
                QMetaObject::invokeMethod(self, [self, recorderInfo, channelId]() {
                    if (self) {
                        self->queryRecordTimeSpanViaIsapiFallback(recorderInfo, channelId);
                    }
                }, Qt::QueuedConnection);
            }
            return;
        }

        const int realSdkChannel = resolveSdkChannel(devInfo, channelId);

        NET_DVR_RECORD_TIME_SPAN_INQUIRY inquiry;
        std::memset(&inquiry, 0, sizeof(inquiry));
        inquiry.dwSize = sizeof(inquiry);
        inquiry.byType = 0;

        NET_DVR_RECORD_TIME_SPAN result;
        std::memset(&result, 0, sizeof(result));
        result.dwSize = sizeof(result);

        bool sdkOk = false;
        bool hasNoRecords = false;
        qint64 earliestMs = 0;
        qint64 latestMs = 0;

        if (NET_DVR_InquiryRecordTimeSpan(userId, static_cast<DWORD>(realSdkChannel), &inquiry, &result)) {
            const auto &bt = result.strBeginTime;
            const auto &et = result.strEndTime;
            if (bt.dwYear == 0 && bt.dwMonth == 0 && bt.dwDay == 0) {
                sdkOk = true;
                hasNoRecords = true;
            } else if (bt.dwYear >= 2000 && bt.dwMonth >= 1 && bt.dwMonth <= 12 && bt.dwDay >= 1 && bt.dwDay <= 31) {
                const QDateTime beginDt(QDate(static_cast<int>(bt.dwYear), static_cast<int>(bt.dwMonth), static_cast<int>(bt.dwDay)),
                                        QTime(static_cast<int>(bt.dwHour), static_cast<int>(bt.dwMinute), static_cast<int>(bt.dwSecond)),
                                        Qt::LocalTime);
                QDateTime endDt;
                if (et.dwYear >= 2000 && et.dwMonth >= 1 && et.dwMonth <= 12 && et.dwDay >= 1 && et.dwDay <= 31) {
                    endDt = QDateTime(QDate(static_cast<int>(et.dwYear), static_cast<int>(et.dwMonth), static_cast<int>(et.dwDay)),
                                      QTime(static_cast<int>(et.dwHour), static_cast<int>(et.dwMinute), static_cast<int>(et.dwSecond)),
                                      Qt::LocalTime);
                }
                if (!endDt.isValid()) {
                    endDt = QDateTime::currentDateTime();
                }
                if (beginDt.isValid()) {
                    earliestMs = beginDt.toMSecsSinceEpoch();
                    latestMs = endDt.toMSecsSinceEpoch();
                    sdkOk = true;
                }
            }
        } else {
            qDebug() << "[SDK TimeSpan] NET_DVR_InquiryRecordTimeSpan failed, err:" << NET_DVR_GetLastError()
                     << "for channel:" << channelId << "- falling back to ISAPI";
        }

        mgr->logoutShared(cleanIp, userId);

        if (self && m_cancelGen.load() == expectedGen) {
            QMetaObject::invokeMethod(self, [self, recorderInfo, rawIp, channelId, sdkOk, hasNoRecords, earliestMs, latestMs]() {
                if (!self) return;
                if (sdkOk) {
                    emit self->recordTimeSpanFinished(rawIp, channelId, hasNoRecords ? 0 : earliestMs, hasNoRecords ? 0 : latestMs, true);
                } else {
                    self->queryRecordTimeSpanViaIsapiFallback(recorderInfo, channelId);
                }
            }, Qt::QueuedConnection);
        }
    });

    {
        std::lock_guard<std::mutex> lock(m_sdkThreadsMutex);
        m_sdkSearchThreads.append(thread);
    }

    connect(thread, &QThread::finished, this, [this, thread]() {
        std::lock_guard<std::mutex> lock(m_sdkThreadsMutex);
        m_sdkSearchThreads.removeOne(thread);
    });
    connect(thread, &QThread::finished, thread, &QThread::deleteLater);
    thread->start();
}

void HikvisionISAPI::queryRecordTimeSpanViaIsapiFallback(const QVariantMap &recorderInfo, int channelId)
{
    const QString rawIp = recorderInfo.value(QStringLiteral("ip")).toString();
    const QString ip = HikvisionManager::sanitizeHost(rawIp);
    int port = recorderInfo.contains(QStringLiteral("httpPort"))
             ? recorderInfo.value(QStringLiteral("httpPort")).toInt()
             : 80;
    if (port <= 0) port = 80;

    const QString endpointKey = QStringLiteral("%1:%2").arg(ip).arg(port);
    const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    if (m_unreachableHttpEndpoints.contains(endpointKey)) {
        if (nowMs - m_unreachableHttpEndpoints.value(endpointKey) < 60000) {
            emit recordTimeSpanFinished(rawIp, channelId, 0, 0, false);
            return;
        }
        m_unreachableHttpEndpoints.remove(endpointKey);
    }

    const QString sessionId = QUuid::createUuid().toString();
    HikvisionSearchSession session;
    session.recorderInfo = recorderInfo;
    session.channelId = channelId;
    session.isMonthSearch = false;
    session.isDailyDistribution = false;
    session.isEarliestProbe = true;
    session.year = 0;
    session.month = 0;
    session.currentPosition = 0;
    m_sessions[sessionId] = session;

    m_currentUser = recorderInfo.value(QStringLiteral("username")).toString();
    m_currentPassword = recorderInfo.value(QStringLiteral("password")).toString();

    const QString scheme = (port == 443 || port == 8443) ? QStringLiteral("https") : QStringLiteral("http");
    const QString hostStr = ip.contains(QLatin1Char(':')) ? QStringLiteral("[%1]").arg(ip) : ip;
    QUrl url(QStringLiteral("%1://%2:%3/ISAPI/ContentMgmt/search").arg(scheme, hostStr).arg(port));
    QNetworkRequest request(url);
    request.setHeader(QNetworkRequest::ContentTypeHeader, QStringLiteral("application/xml"));
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);

    const QString startTimeStr = QStringLiteral("2000-01-01T00:00:00Z");
    const QString endTimeStr = QDateTime::currentDateTime().addSecs(7200).toString(QStringLiteral("yyyy-MM-ddThh:mm:ss")) + QLatin1Char('Z');

    const QString xmlPayload = QStringLiteral(
        "<?xml version=\"1.0\" encoding=\"utf-8\"?>\n"
        "<CMSearchDescription xmlns=\"http://www.hikvision.com/ver20/XMLSchema\">\n"
        "  <searchID>%1</searchID>\n"
        "  <trackList>\n"
        "    <trackID>%2</trackID>\n"
        "  </trackList>\n"
        "  <timeSpanList>\n"
        "    <timeSpan>\n"
        "      <startTime>%3</startTime>\n"
        "      <endTime>%4</endTime>\n"
        "    </timeSpan>\n"
        "  </timeSpanList>\n"
        "  <maxResults>1</maxResults>\n"
        "  <searchResultPostion>0</searchResultPostion>\n"
        "  <metadataList>\n"
        "    <metadataDescriptor>//recordType.meta.std-cgi.com</metadataDescriptor>\n"
        "  </metadataList>\n"
        "</CMSearchDescription>\n"
    ).arg(sessionId).arg(channelId * 100 + 1).arg(startTimeStr, endTimeStr);

    QNetworkReply *reply = m_netManager->post(request, xmlPayload.toUtf8());
    reply->setProperty("sessionId", sessionId);
    reply->setProperty("username", m_currentUser);
    reply->setProperty("password", m_currentPassword);
    reply->setProperty("endpointKey", endpointKey);

    const bool isRemote = recorderInfo.value(QStringLiteral("remoteRecorder"), false).toBool();
    QTimer *timeoutTimer = new QTimer(reply);
    timeoutTimer->setSingleShot(true);
    connect(timeoutTimer, &QTimer::timeout, reply, [reply]() {
        if (reply->isRunning()) {
            reply->abort();
        }
    });
    timeoutTimer->start(isRemote ? 8000 : 4500);

    m_activeReplies[sessionId] = reply;
    connect(reply, &QNetworkReply::finished, this, &HikvisionISAPI::onReplyFinished);
}

// ---------------------------------------------------------------------------
// PTZ capability probe
// 1) /ISAPI/ContentMgmt/PTZCtrlProxy/channels/<ch>/capabilities  (NVR proxy to an IP channel)
// 2) /ISAPI/PTZCtrl/channels/<ch>/capabilities                   (camera / DVR native PTZ)
// Supported if either returns a PTZChannelCap document. Not supported only if both
// explicitly refuse (HTTP 400/403/404 or "notSupport"); anything else stays unknown.
// ---------------------------------------------------------------------------
static QString ptzCapabilityKey(const QString &ip, int httpPort, int channelId)
{
    return QStringLiteral("%1:%2#%3")
        .arg(HikvisionManager::sanitizeHost(ip))
        .arg(httpPort > 0 ? httpPort : 80)
        .arg(channelId);
}

int HikvisionISAPI::ptzCapability(const QString &recorderIp, int channelId, int httpPort) const
{
    if (Context::isDemoMode()) {
        const QString cleanIp = HikvisionManager::sanitizeHost(recorderIp);
        if (cleanIp.isEmpty() || channelId <= 0) {
            return -2;
        }
        return DemoMode::isPtzCamera(cleanIp, channelId) ? 1 : 0;
    }
    return m_ptzCapabilityCache.value(ptzCapabilityKey(recorderIp, httpPort, channelId), -2);
}

void HikvisionISAPI::clearPtzCapabilityCache(const QString &recorderIp, int channelId)
{
    ++m_ptzCapGen;
    if (recorderIp.isEmpty()) {
        m_ptzCapabilityCache.clear();
        m_ptzCapabilityInFlight.clear();
        return;
    }
    const QString cleanIp = HikvisionManager::sanitizeHost(recorderIp);
    const QString ipPrefix = cleanIp + QLatin1Char(':');
    const QString chanSuffix = QStringLiteral("#%1").arg(channelId);
    for (auto it = m_ptzCapabilityCache.begin(); it != m_ptzCapabilityCache.end(); ) {
        if (it.key().startsWith(ipPrefix) && (channelId <= 0 || it.key().endsWith(chanSuffix))) {
            it = m_ptzCapabilityCache.erase(it);
        } else {
            ++it;
        }
    }
    for (auto it = m_ptzCapabilityInFlight.begin(); it != m_ptzCapabilityInFlight.end(); ) {
        if (it->startsWith(ipPrefix) && (channelId <= 0 || it->endsWith(chanSuffix))) {
            it = m_ptzCapabilityInFlight.erase(it);
        } else {
            ++it;
        }
    }
}

void HikvisionISAPI::queryPtzCapability(const QVariantMap &recorderInfo, int channelId)
{
    const QString rawIp = recorderInfo.value(QStringLiteral("ip")).toString();
    const QString cleanIp = HikvisionManager::sanitizeHost(rawIp);
    if (cleanIp.isEmpty() || channelId <= 0) {
        return;
    }
    int httpPort = recorderInfo.value(QStringLiteral("httpPort"), 80).toInt();
    if (httpPort <= 0) httpPort = 80;

    const QString key = ptzCapabilityKey(rawIp, httpPort, channelId);
    if (Context::isDemoMode()) {
        const int state = DemoMode::isPtzCamera(cleanIp, channelId) ? 1 : 0;
        m_ptzCapabilityCache.insert(key, state);
        QTimer::singleShot(40, this, [this, rawIp, channelId, state]() {
            emit ptzCapabilityReady(rawIp, channelId, state);
        });
        return;
    }
    if (m_ptzCapabilityCache.contains(key)) {
        emit ptzCapabilityReady(rawIp, channelId, m_ptzCapabilityCache.value(key));
        return;
    }
    if (m_ptzCapabilityInFlight.contains(key)) {
        return;
    }
    m_ptzCapabilityInFlight.insert(key);
    sendPtzCapabilityProbe(recorderInfo, channelId, true, PtzProbeResult::Unknown, m_ptzCapGen);
}

void HikvisionISAPI::sendPtzCapabilityProbe(const QVariantMap &recorderInfo, int channelId, bool proxyEndpoint, PtzProbeResult proxyResult, uint64_t gen)
{
    const QString rawIp = recorderInfo.value(QStringLiteral("ip")).toString();
    const QString ip = HikvisionManager::sanitizeHost(rawIp);
    int port = recorderInfo.value(QStringLiteral("httpPort"), 80).toInt();
    if (port <= 0) port = 80;
    const QString key = ptzCapabilityKey(rawIp, port, channelId);

    const QString scheme = (port == 443 || port == 8443) ? QStringLiteral("https") : QStringLiteral("http");
    const QString hostStr = ip.contains(QLatin1Char(':')) ? QStringLiteral("[%1]").arg(ip) : ip;
    const QString path = proxyEndpoint
        ? QStringLiteral("/ISAPI/ContentMgmt/PTZCtrlProxy/channels/%1/capabilities").arg(channelId)
        : QStringLiteral("/ISAPI/PTZCtrl/channels/%1/capabilities").arg(channelId);
    QNetworkRequest request(QUrl(QStringLiteral("%1://%2:%3%4").arg(scheme, hostStr).arg(port).arg(path)));
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);

    QNetworkReply *reply = m_netManager->get(request);
    reply->setProperty("username", recorderInfo.value(QStringLiteral("username")).toString());
    reply->setProperty("password", recorderInfo.value(QStringLiteral("password")).toString());

    QTimer *timeoutTimer = new QTimer(reply);
    timeoutTimer->setSingleShot(true);
    connect(timeoutTimer, &QTimer::timeout, reply, [reply]() {
        if (reply->isRunning()) {
            reply->abort();
        }
    });
    timeoutTimer->start(recorderInfo.value(QStringLiteral("remoteRecorder"), false).toBool() ? 8000 : 4500);

    connect(reply, &QNetworkReply::finished, this, [this, reply, recorderInfo, rawIp, key, channelId, proxyEndpoint, proxyResult, gen]() {
        reply->deleteLater();
        if (gen != m_ptzCapGen) {
            return;
        }
        const int httpStatus = reply->attribute(QNetworkRequest::HttpStatusCodeAttribute).toInt();
        const QByteArray body = reply->readAll();

        PtzProbeResult result = PtzProbeResult::Unknown;
        if (httpStatus == 200 && body.contains("PTZChannelCap")) {
            result = PtzProbeResult::Supported;
        } else if (httpStatus == 400 || httpStatus == 403 || httpStatus == 404 || body.contains("notSupport")) {
            result = PtzProbeResult::NotSupported;
        }

        if (result == PtzProbeResult::Supported) {
            finishPtzCapabilityProbe(rawIp, key, channelId, 1);
        } else if (proxyEndpoint) {
            sendPtzCapabilityProbe(recorderInfo, channelId, false, result, gen);
        } else {
            const bool bothRefused = (proxyResult == PtzProbeResult::NotSupported && result == PtzProbeResult::NotSupported);
            finishPtzCapabilityProbe(rawIp, key, channelId, bothRefused ? 0 : -1);
        }
    });
}

void HikvisionISAPI::finishPtzCapabilityProbe(const QString &rawIp, const QString &cacheKey, int channelId, int state)
{
    m_ptzCapabilityInFlight.remove(cacheKey);
    m_ptzCapabilityCache.insert(cacheKey, state);
    qDebug() << "[ISAPI] PTZ capability for" << cacheKey << "=" << state;
    emit ptzCapabilityReady(rawIp, channelId, state);
}

void HikvisionISAPI::cancelAllSearches()
{
    qDebug() << "[ISAPI] cancelAllSearches called. Cancelling" << m_sessions.size() << "active search sessions.";
    ++m_cancelGen;
    m_sessions.clear();
    {
        std::lock_guard<std::mutex> lock(m_clockOffsetMutex);
        m_clockOffsetInFlight.clear();
    }

    QList<QNetworkReply*> repliesToAbort = m_activeReplies.values();
    m_activeReplies.clear();

    for (auto* reply : repliesToAbort) {
        if (reply) {
            reply->disconnect(this);
            reply->abort();
            reply->deleteLater();
        }
    }
}

void HikvisionISAPI::queryRecorderMotionChannels(const QVariantMap &recorderInfo, const QVariantList &channelIds)
{
    const QString rawIp = recorderInfo.value(QStringLiteral("ip")).toString();
    const QString cleanIp = HikvisionManager::sanitizeHost(rawIp);

    if (Context::isDemoMode()) {
        QVariantMap states;
        for (const QVariant &cv : channelIds) {
            const int chId = cv.toInt();
            if (chId > 0) {
                states.insert(QString::number(chId), (chId % 2 == 1) ? QStringLiteral("enabled") : QStringLiteral("disabled"));
            }
        }
        QTimer::singleShot(40, this, [this, rawIp, states]() {
            emit recorderMotionChannelsFinished(rawIp, states);
        });
        return;
    }

    if (!HikvisionManager::instance() || cleanIp.isEmpty() || channelIds.isEmpty()) {
        return;
    }

    int sdkPort = recorderInfo.value(QStringLiteral("sdkPort"),
                  recorderInfo.value(QStringLiteral("port"), 8000)).toInt();
    if (sdkPort <= 0) {
        sdkPort = 8000;
    }

    QList<int> normalizedIds;
    QVariantMap cachedMap;
    bool allCached = true;
    for (const QVariant &cv : channelIds) {
        const int chId = cv.toInt();
        if (chId <= 0 || normalizedIds.contains(chId)) {
            continue;
        }
        normalizedIds.append(chId);
        const MotionChannelState st = getCachedMotionState(buildMotionChanKey(recorderInfo, chId));
        if (st == MotionChannelState::Enabled) {
            cachedMap.insert(QString::number(chId), QStringLiteral("enabled"));
        } else if (st == MotionChannelState::Disabled) {
            cachedMap.insert(QString::number(chId), QStringLiteral("disabled"));
        } else {
            allCached = false;
        }
    }

    if (normalizedIds.isEmpty()) {
        return;
    }
    if (allCached) {
        QTimer::singleShot(0, this, [this, rawIp, cachedMap]() {
            emit recorderMotionChannelsFinished(rawIp, cachedMap);
        });
        return;
    }

    const QString user = recorderInfo.value(QStringLiteral("username")).toString();
    const QString pass = recorderInfo.value(QStringLiteral("password")).toString();
    const uint64_t expectedGen = m_cancelGen.load();

    QPointer<HikvisionISAPI> self(this);
    QThread *thread = QThread::create([this, self, recorderInfo, rawIp, cleanIp, sdkPort, user, pass, normalizedIds, expectedGen]() {
        HikvisionManager *mgr = HikvisionManager::instance();
        if (!mgr || m_cancelGen.load() != expectedGen) {
            return;
        }

        NET_DVR_DEVICEINFO_V40 devInfo;
        std::memset(&devInfo, 0, sizeof(devInfo));
        const LONG userId = mgr->loginShared(cleanIp, sdkPort, user, pass, devInfo);
        if (userId < 0) {
            return;
        }

        QVariantMap channelStates;
        bool picV40Supported = true;
        bool picV30Supported = true;
        auto picV40 = std::make_unique<NET_DVR_PICCFG_V40>();
        auto picV30 = std::make_unique<NET_DVR_PICCFG_V30>();

        for (int chId : normalizedIds) {
            if (m_cancelGen.load() != expectedGen) {
                break;
            }
            const QString chanKey = buildMotionChanKey(recorderInfo, chId);
            const MotionChannelState cached = getCachedMotionState(chanKey);
            if (cached == MotionChannelState::Enabled) {
                channelStates.insert(QString::number(chId), QStringLiteral("enabled"));
                continue;
            }
            if (cached == MotionChannelState::Disabled) {
                channelStates.insert(QString::number(chId), QStringLiteral("disabled"));
                continue;
            }

            const int sdkCh = resolveSdkChannel(devInfo, chId);
            if (picV40Supported) {
                std::memset(picV40.get(), 0, sizeof(NET_DVR_PICCFG_V40));
                picV40->dwSize = sizeof(NET_DVR_PICCFG_V40);
                DWORD bytesRet = 0;
                if (NET_DVR_GetDVRConfig(userId, NET_DVR_GET_PICCFG_V40, static_cast<LONG>(sdkCh),
                                         picV40.get(), sizeof(NET_DVR_PICCFG_V40), &bytesRet)) {
                    const auto &m = picV40->struMotion;
                    const bool enabled = !(m.byEnableHandleMotion == 0 && m.byEnableDisplay == 0 && m.dwHandleType == 0);
                    setCachedMotionState(chanKey, enabled ? MotionChannelState::Enabled : MotionChannelState::Disabled);
                    channelStates.insert(QString::number(chId), enabled ? QStringLiteral("enabled") : QStringLiteral("disabled"));
                    continue;
                }
                const DWORD err = NET_DVR_GetLastError();
                if (err == NET_DVR_NOSUPPORT) {
                    picV40Supported = false;
                } else if (err == NET_DVR_NOENOUGHPRI || err == NET_DVR_COMMANDTIMEOUT) {
                    break;
                }
            }

            if (!picV40Supported && picV30Supported) {
                std::memset(picV30.get(), 0, sizeof(NET_DVR_PICCFG_V30));
                picV30->dwSize = sizeof(NET_DVR_PICCFG_V30);
                DWORD bytesRet30 = 0;
                if (NET_DVR_GetDVRConfig(userId, NET_DVR_GET_PICCFG_V30, static_cast<LONG>(sdkCh),
                                         picV30.get(), sizeof(NET_DVR_PICCFG_V30), &bytesRet30)) {
                    const auto &m30 = picV30->struMotion;
                    const bool enabled = !(m30.byEnableHandleMotion == 0 && m30.byEnableDisplay == 0 && m30.struMotionHandleType.dwHandleType == 0);
                    setCachedMotionState(chanKey, enabled ? MotionChannelState::Enabled : MotionChannelState::Disabled);
                    channelStates.insert(QString::number(chId), enabled ? QStringLiteral("enabled") : QStringLiteral("disabled"));
                    continue;
                }
                const DWORD err = NET_DVR_GetLastError();
                if (err == NET_DVR_NOSUPPORT) {
                    picV30Supported = false;
                } else if (err == NET_DVR_NOENOUGHPRI || err == NET_DVR_COMMANDTIMEOUT) {
                    break;
                }
            }
        }

        mgr->logoutShared(cleanIp, userId);

        if (self && m_cancelGen.load() == expectedGen && !channelStates.isEmpty()) {
            QMetaObject::invokeMethod(self, [self, rawIp, channelStates]() {
                if (self) {
                    emit self->recorderMotionChannelsFinished(rawIp, channelStates);
                }
            }, Qt::QueuedConnection);
        }
    });

    {
        std::lock_guard<std::mutex> lock(m_sdkThreadsMutex);
        m_sdkSearchThreads.append(thread);
    }

    connect(thread, &QThread::finished, this, [this, thread]() {
        std::lock_guard<std::mutex> lock(m_sdkThreadsMutex);
        m_sdkSearchThreads.removeOne(thread);
    });
    connect(thread, &QThread::finished, thread, &QThread::deleteLater);
    thread->start();
}

void HikvisionISAPI::queryRecorderRetention(const QVariantMap &recorderInfo, const QVariantList &channelIds)
{
    const QString rawIp = recorderInfo.value(QStringLiteral("ip")).toString();
    const QString cleanIp = HikvisionManager::sanitizeHost(rawIp);

    if (Context::isDemoMode()) {
        const QDateTime now = QDateTime::currentDateTime();
        const int daysBack = 14 + static_cast<int>(qHash(cleanIp) % 19);
        const qint64 earliestMs = now.addDays(-daysBack).addSecs(-5 * 3600).toMSecsSinceEpoch();
        const qint64 latestMs = now.toMSecsSinceEpoch();
        QTimer::singleShot(40, this, [this, rawIp, earliestMs, latestMs]() {
            emit recorderRetentionFinished(rawIp, earliestMs, latestMs, true);
        });
        return;
    }

    if (!HikvisionManager::instance() || cleanIp.isEmpty()) {
        QTimer::singleShot(0, this, [this, rawIp]() {
            emit recorderRetentionFinished(rawIp, 0, 0, false);
        });
        return;
    }

    QList<int> allIds;
    for (const QVariant &cv : channelIds) {
        const int chId = cv.toInt();
        if (chId > 0 && !allIds.contains(chId)) {
            allIds.append(chId);
        }
    }
    if (allIds.isEmpty()) {
        allIds.append(1);
    }

    QList<int> sampleIds;
    sampleIds.append(allIds.first());
    if (allIds.size() >= 3) {
        const int mid = allIds[allIds.size() / 2];
        if (!sampleIds.contains(mid)) {
            sampleIds.append(mid);
        }
    }
    if (allIds.size() >= 2) {
        const int last = allIds.last();
        if (!sampleIds.contains(last)) {
            sampleIds.append(last);
        }
    }

    int sdkPort = recorderInfo.value(QStringLiteral("sdkPort"),
                  recorderInfo.value(QStringLiteral("port"), 8000)).toInt();
    if (sdkPort <= 0) {
        sdkPort = 8000;
    }
    const QString user = recorderInfo.value(QStringLiteral("username")).toString();
    const QString pass = recorderInfo.value(QStringLiteral("password")).toString();
    const uint64_t expectedGen = m_cancelGen.load();

    QPointer<HikvisionISAPI> self(this);
    QThread *thread = QThread::create([this, self, rawIp, cleanIp, sdkPort, user, pass, sampleIds, expectedGen]() {
        HikvisionManager *mgr = HikvisionManager::instance();
        if (!mgr || m_cancelGen.load() != expectedGen) {
            return;
        }

        NET_DVR_DEVICEINFO_V40 devInfo;
        std::memset(&devInfo, 0, sizeof(devInfo));
        const LONG userId = mgr->loginShared(cleanIp, sdkPort, user, pass, devInfo);
        if (userId < 0) {
            if (self && m_cancelGen.load() == expectedGen) {
                QMetaObject::invokeMethod(self, [self, rawIp]() {
                    if (self) {
                        emit self->recorderRetentionFinished(rawIp, 0, 0, false);
                    }
                }, Qt::QueuedConnection);
            }
            return;
        }

        QList<qint64> earliestList;
        qint64 maxLatestMs = 0;

        for (int chId : sampleIds) {
            if (m_cancelGen.load() != expectedGen) {
                break;
            }
            const int sdkCh = resolveSdkChannel(devInfo, chId);
            NET_DVR_RECORD_TIME_SPAN_INQUIRY inquiry;
            std::memset(&inquiry, 0, sizeof(inquiry));
            inquiry.dwSize = sizeof(inquiry);
            inquiry.byType = 0;

            NET_DVR_RECORD_TIME_SPAN result;
            std::memset(&result, 0, sizeof(result));
            result.dwSize = sizeof(result);

            if (NET_DVR_InquiryRecordTimeSpan(userId, static_cast<DWORD>(sdkCh), &inquiry, &result)) {
                const auto &bt = result.strBeginTime;
                const auto &et = result.strEndTime;
                if (bt.dwYear >= 2000 && bt.dwMonth >= 1 && bt.dwMonth <= 12 && bt.dwDay >= 1 && bt.dwDay <= 31) {
                    const QDateTime beginDt(QDate(static_cast<int>(bt.dwYear), static_cast<int>(bt.dwMonth), static_cast<int>(bt.dwDay)),
                                            QTime(static_cast<int>(bt.dwHour), static_cast<int>(bt.dwMinute), static_cast<int>(bt.dwSecond)),
                                            Qt::LocalTime);
                    if (beginDt.isValid()) {
                        earliestList.append(beginDt.toMSecsSinceEpoch());
                    }
                    if (et.dwYear >= 2000 && et.dwMonth >= 1 && et.dwMonth <= 12 && et.dwDay >= 1 && et.dwDay <= 31) {
                        const QDateTime endDt(QDate(static_cast<int>(et.dwYear), static_cast<int>(et.dwMonth), static_cast<int>(et.dwDay)),
                                              QTime(static_cast<int>(et.dwHour), static_cast<int>(et.dwMinute), static_cast<int>(et.dwSecond)),
                                              Qt::LocalTime);
                        if (endDt.isValid()) {
                            maxLatestMs = qMax(maxLatestMs, endDt.toMSecsSinceEpoch());
                        }
                    }
                }
            }
        }

        mgr->logoutShared(cleanIp, userId);

        if (self && m_cancelGen.load() == expectedGen) {
            if (!earliestList.isEmpty()) {
                std::sort(earliestList.begin(), earliestList.end());
                const qint64 medianEarliest = earliestList[earliestList.size() / 2];
                const qint64 resolvedLatest = maxLatestMs > 0 ? maxLatestMs : QDateTime::currentMSecsSinceEpoch();
                QMetaObject::invokeMethod(self, [self, rawIp, medianEarliest, resolvedLatest]() {
                    if (self) {
                        emit self->recorderRetentionFinished(rawIp, medianEarliest, resolvedLatest, true);
                    }
                }, Qt::QueuedConnection);
            } else {
                QMetaObject::invokeMethod(self, [self, rawIp]() {
                    if (self) {
                        emit self->recorderRetentionFinished(rawIp, 0, 0, false);
                    }
                }, Qt::QueuedConnection);
            }
        }
    });

    {
        std::lock_guard<std::mutex> lock(m_sdkThreadsMutex);
        m_sdkSearchThreads.append(thread);
    }

    connect(thread, &QThread::finished, this, [this, thread]() {
        std::lock_guard<std::mutex> lock(m_sdkThreadsMutex);
        m_sdkSearchThreads.removeOne(thread);
    });
    connect(thread, &QThread::finished, thread, &QThread::deleteLater);
    thread->start();
}

qint64 HikvisionISAPI::getCachedClockOffsetMs(const QString &recorderIp) const
{
    const QString cleanIp = HikvisionManager::sanitizeHost(recorderIp);
    if (cleanIp.isEmpty()) {
        return 0;
    }
    std::lock_guard<std::mutex> lock(m_clockOffsetMutex);
    auto it = m_clockOffsetCache.constFind(cleanIp);
    if (it != m_clockOffsetCache.constEnd() && it->valid) {
        return it->offsetMs;
    }
    return 0;
}

void HikvisionISAPI::queryRecorderClockOffset(const QVariantMap &recorderInfo)
{
    const QString rawIp = recorderInfo.value(QStringLiteral("ip")).toString();
    const QString cleanIp = HikvisionManager::sanitizeHost(rawIp);

    if (Context::isDemoMode() || cleanIp.isEmpty()) {
        emit recorderClockOffsetReady(rawIp, 0, true);
        return;
    }

    const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    {
        std::lock_guard<std::mutex> lock(m_clockOffsetMutex);
        auto it = m_clockOffsetCache.constFind(cleanIp);
        if (it != m_clockOffsetCache.constEnd() && it->valid && (nowMs - it->timestampMs) < 300000) {
            const qint64 cachedOffset = it->offsetMs;
            QTimer::singleShot(0, this, [this, rawIp, cachedOffset]() {
                emit recorderClockOffsetReady(rawIp, cachedOffset, true);
            });
            return;
        }
        if (m_clockOffsetInFlight.contains(cleanIp)) {
            return;
        }
        m_clockOffsetInFlight.insert(cleanIp);
    }

    int sdkPort = recorderInfo.value(QStringLiteral("sdkPort"),
                  recorderInfo.value(QStringLiteral("port"), 8000)).toInt();
    if (sdkPort <= 0) {
        sdkPort = 8000;
    }
    const QString user = recorderInfo.value(QStringLiteral("username")).toString();
    const QString pass = recorderInfo.value(QStringLiteral("password")).toString();
    const uint64_t expectedGen = m_cancelGen.load();

    if (!HikvisionManager::instance()) {
        queryRecorderClockOffsetViaIsapiFallback(recorderInfo, rawIp, cleanIp);
        return;
    }

    QPointer<HikvisionISAPI> self(this);
    QThread *thread = QThread::create([this, self, recorderInfo, rawIp, cleanIp, sdkPort, user, pass, expectedGen]() {
        HikvisionManager *mgr = HikvisionManager::instance();
        if (!mgr || m_cancelGen.load() != expectedGen) {
            std::lock_guard<std::mutex> lock(m_clockOffsetMutex);
            m_clockOffsetInFlight.remove(cleanIp);
            return;
        }

        NET_DVR_DEVICEINFO_V40 devInfo;
        std::memset(&devInfo, 0, sizeof(devInfo));
        const LONG userId = mgr->loginShared(cleanIp, sdkPort, user, pass, devInfo);
        if (userId >= 0) {
            NET_DVR_TIME dvrTime;
            std::memset(&dvrTime, 0, sizeof(dvrTime));
            DWORD bytesRet = 0;

            const qint64 tBefore = QDateTime::currentMSecsSinceEpoch();
            BOOL ok = NET_DVR_GetDVRConfig(userId, NET_DVR_GET_TIMECFG, static_cast<LONG>(-1),
                                           &dvrTime, sizeof(NET_DVR_TIME), &bytesRet);
            if (!ok) {
                std::memset(&dvrTime, 0, sizeof(dvrTime));
                bytesRet = 0;
                ok = NET_DVR_GetDVRConfig(userId, NET_DVR_GET_TIMECFG, 0,
                                          &dvrTime, sizeof(NET_DVR_TIME), &bytesRet);
            }
            const qint64 tAfter = QDateTime::currentMSecsSinceEpoch();
            mgr->logoutShared(cleanIp, userId);

            if (ok && dvrTime.dwYear >= 2000 && dvrTime.dwYear <= 2100 &&
                dvrTime.dwMonth >= 1 && dvrTime.dwMonth <= 12 &&
                dvrTime.dwDay >= 1 && dvrTime.dwDay <= 31) {
                const QDateTime nvrDt(
                    QDate(static_cast<int>(dvrTime.dwYear), static_cast<int>(dvrTime.dwMonth), static_cast<int>(dvrTime.dwDay)),
                    QTime(static_cast<int>(dvrTime.dwHour), static_cast<int>(dvrTime.dwMinute), static_cast<int>(dvrTime.dwSecond)),
                    Qt::LocalTime);
                if (nvrDt.isValid()) {
                    const qint64 pcMidMs = (tBefore + tAfter) / 2;
                    const qint64 rawOffset = pcMidMs - (nvrDt.toMSecsSinceEpoch() + 500);
                    const qint64 offsetMs = normalizeClockOffsetMs(rawOffset);

                    {
                        std::lock_guard<std::mutex> lock(m_clockOffsetMutex);
                        m_clockOffsetCache.insert(cleanIp, ClockOffsetCacheEntry{offsetMs, tAfter, true});
                        m_clockOffsetInFlight.remove(cleanIp);
                    }

                    qDebug() << "[Hikvision Clock] SDK IP:" << rawIp
                             << "NVR time:" << nvrDt.toString(Qt::ISODate)
                             << "PC time:" << QDateTime::fromMSecsSinceEpoch(pcMidMs).toLocalTime().toString(Qt::ISODate)
                             << "offsetMs:" << offsetMs;

                    if (self && m_cancelGen.load() == expectedGen) {
                        QMetaObject::invokeMethod(self, [self, rawIp, offsetMs]() {
                            if (self) {
                                emit self->recorderClockOffsetReady(rawIp, offsetMs, true);
                            }
                        }, Qt::QueuedConnection);
                    }
                    return;
                }
            }
        }

        if (self && m_cancelGen.load() == expectedGen) {
            QMetaObject::invokeMethod(self, [self, recorderInfo, rawIp, cleanIp, expectedGen]() {
                if (!self) {
                    return;
                }
                if (self->m_cancelGen.load() != expectedGen) {
                    std::lock_guard<std::mutex> lock(self->m_clockOffsetMutex);
                    self->m_clockOffsetInFlight.remove(cleanIp);
                    return;
                }
                self->queryRecorderClockOffsetViaIsapiFallback(recorderInfo, rawIp, cleanIp);
            }, Qt::QueuedConnection);
        } else {
            std::lock_guard<std::mutex> lock(m_clockOffsetMutex);
            m_clockOffsetInFlight.remove(cleanIp);
        }
    });

    {
        std::lock_guard<std::mutex> lock(m_sdkThreadsMutex);
        m_sdkSearchThreads.append(thread);
    }

    connect(thread, &QThread::finished, this, [this, thread]() {
        std::lock_guard<std::mutex> lock(m_sdkThreadsMutex);
        m_sdkSearchThreads.removeOne(thread);
    });
    connect(thread, &QThread::finished, thread, &QThread::deleteLater);
    thread->start();
}

void HikvisionISAPI::queryRecorderClockOffsetViaIsapiFallback(const QVariantMap &recorderInfo,
                                                             const QString &rawIp,
                                                             const QString &cleanIp)
{
    int port = recorderInfo.contains(QStringLiteral("httpPort"))
             ? recorderInfo.value(QStringLiteral("httpPort")).toInt()
             : 80;
    if (port <= 0) {
        port = 80;
    }

    const QString endpointKey = QStringLiteral("%1:%2").arg(cleanIp).arg(port);
    const qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    if (m_unreachableHttpEndpoints.contains(endpointKey)) {
        if (nowMs - m_unreachableHttpEndpoints.value(endpointKey) < 60000) {
            {
                std::lock_guard<std::mutex> lock(m_clockOffsetMutex);
                m_clockOffsetInFlight.remove(cleanIp);
            }
            emit recorderClockOffsetReady(rawIp, 0, false);
            return;
        }
        m_unreachableHttpEndpoints.remove(endpointKey);
    }

    const QString sessionId = QUuid::createUuid().toString();
    HikvisionSearchSession session;
    session.recorderInfo = recorderInfo;
    session.channelId = 0;
    session.isMonthSearch = false;
    session.isDailyDistribution = false;
    session.isEarliestProbe = false;
    session.isClockOffsetQuery = true;
    session.clockQueryStartMs = nowMs;
    session.clockCleanIp = cleanIp;
    session.year = 0;
    session.month = 0;
    session.currentPosition = 0;
    m_sessions[sessionId] = session;

    m_currentUser = recorderInfo.value(QStringLiteral("username")).toString();
    m_currentPassword = recorderInfo.value(QStringLiteral("password")).toString();

    const QString scheme = (port == 443 || port == 8443) ? QStringLiteral("https") : QStringLiteral("http");
    const QString hostStr = cleanIp.contains(QLatin1Char(':')) ? QStringLiteral("[%1]").arg(cleanIp) : cleanIp;
    QUrl url(QStringLiteral("%1://%2:%3/ISAPI/System/time").arg(scheme, hostStr).arg(port));
    QNetworkRequest request(url);
    request.setAttribute(QNetworkRequest::RedirectPolicyAttribute, QNetworkRequest::NoLessSafeRedirectPolicy);

    QNetworkReply *reply = m_netManager->get(request);
    reply->setProperty("sessionId", sessionId);
    reply->setProperty("username", m_currentUser);
    reply->setProperty("password", m_currentPassword);
    reply->setProperty("endpointKey", endpointKey);

    const bool isRemote = recorderInfo.value(QStringLiteral("remoteRecorder"), false).toBool();
    QTimer *timeoutTimer = new QTimer(reply);
    timeoutTimer->setSingleShot(true);
    connect(timeoutTimer, &QTimer::timeout, reply, [reply]() {
        if (reply->isRunning()) {
            reply->abort();
        }
    });
    timeoutTimer->start(isRemote ? 10000 : 5000);

    m_activeReplies[sessionId] = reply;
    connect(reply, &QNetworkReply::finished, this, &HikvisionISAPI::onReplyFinished);
}
