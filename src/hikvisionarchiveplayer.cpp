#include "hikvisionsdkopenssl.h"
#include "hikvisionsdkutils.h"
#include "hikvisionarchiveplayer.h"
#ifdef __linux__
#include <malloc.h>
#endif
#include "hikvisionmanager.h"
#include "context.h"
#include "demomode.h"
#include "qmlav/src/qmlavdemuxer.h"
#include <QPainter>
#include <QDebug>
#include <QCoreApplication>
#include <QThreadPool>
#include <QRunnable>
#include <cstdint>
#include <iostream>
#include <set>
#include <QAudioDeviceInfo>
extern "C" {
#include <libswscale/swscale.h>
#include <libavutil/pixfmt.h>
}

namespace {
constexpr int kMaxFrameDimension = 16384;

struct ThreadLocalSwsContext {
    SwsContext *ctx = nullptr;
    int lastWidth = 0;
    int lastHeight = 0;
    ~ThreadLocalSwsContext() {
        if (ctx) {
            sws_freeContext(ctx);
            ctx = nullptr;
        }
    }
};
}

// Hikvision PlayM4 decoder constants (usually YV12)
#define T_YV12 3
#define T_AUDIO16 101
#define T_AUDIO8 100

static QByteArray resampleAudio(const char* inputBuf, int inputSize, int inputRate, int outputRate, int outputChannels)
{
    // Sane limits to prevent crash or massive allocations on corrupted/unexpected audio data
    if (inputSize <= 0 || inputSize > 1024 * 1024 || inputRate < 4000 || inputRate > 192000 
        || outputRate < 4000 || outputRate > 192000 || outputChannels <= 0 || outputChannels > 8) {
        return QByteArray();
    }

    const int16_t* inputSamples = reinterpret_cast<const int16_t*>(inputBuf);
    int inputSamplesCount = inputSize / 2;
    if (inputSamplesCount <= 0) {
        return QByteArray();
    }

    // Jeśli formaty są identyczne i wyjście to Mono, po prostu kopiujemy dane
    if (inputRate == outputRate && outputChannels == 1) {
        return QByteArray(inputBuf, inputSize);
    }

    int outputSamplesCount = static_cast<int>(static_cast<double>(inputSamplesCount) * outputRate / inputRate);
    if (outputSamplesCount <= 0) {
        return QByteArray();
    }

    QByteArray outputBuf;
    outputBuf.resize(outputSamplesCount * outputChannels * 2);
    int16_t* outputSamples = reinterpret_cast<int16_t*>(outputBuf.data());

    double ratio = static_cast<double>(inputRate) / outputRate;

    for (int i = 0; i < outputSamplesCount; ++i) {
        double srcIndex = i * ratio;
        int srcIndexFloor = static_cast<int>(srcIndex);
        double fraction = srcIndex - srcIndexFloor;

        int16_t sample = 0;
        if (srcIndexFloor >= inputSamplesCount - 1) {
            sample = inputSamples[inputSamplesCount - 1];
        } else {
            int16_t s1 = inputSamples[srcIndexFloor];
            int16_t s2 = inputSamples[srcIndexFloor + 1];
            sample = static_cast<int16_t>((1.0 - fraction) * s1 + fraction * s2);
        }

        for (int ch = 0; ch < outputChannels; ++ch) {
            outputSamples[i * outputChannels + ch] = sample;
        }
    }

    return outputBuf;
}

class YV12ToRGBTask : public QRunnable
{
public:
    YV12ToRGBTask(QPointer<HikvisionArchivePlayer> player, std::shared_ptr<HikvisionArchivePlayer::FrameBuffer> frame, uint64_t sessionId, LONG port)
        : m_player(player), m_frame(frame), m_taskSessionId(sessionId), m_port(port)
    {
        setAutoDelete(true);
    }

    void run() override
    {
        if (!m_player) {
            return;
        }
        if (!m_frame) {
            m_player->m_pendingTasks--;
            return;
        }

        // Check if session has changed before starting expensive RGB conversion
        if (m_player->m_playbackSessionId.load() != m_taskSessionId) {
            m_frame->inUse = false;
            m_player->m_pendingTasks--;
            return;
        }

        int width = m_frame->width;
        int height = m_frame->height;

        if (width <= 0 || height <= 0 || width > kMaxFrameDimension || height > kMaxFrameDimension ||
            (width & 1) != 0 || (height & 1) != 0) {
            m_frame->inUse = false;
            m_player->m_pendingTasks--;
            return;
        }

        const uint64_t yPlaneBytes = static_cast<uint64_t>(width) * static_cast<uint64_t>(height);
        const uint64_t expectedYv12Size = yPlaneBytes * 3ULL / 2ULL;
        const uint64_t expectedRgbSize = yPlaneBytes * 4ULL;
        if (m_frame->yv12Data.size() < expectedYv12Size || m_frame->rgbData.size() < expectedRgbSize) {
            m_frame->inUse = false;
            m_player->m_pendingTasks--;
            return;
        }

        // Archive tiles: while the timeline is dragged only frames near the wanted time are shown.
        PlaybackScrubber::Verdict verdict;
        verdict.show = true;
        bool store = false;
        if (m_player->m_previewEnabled.load() && !m_player->m_isLive.load()) {
            const qint64 frameMs = m_player->decodedFrameTimeMs(m_port);
            if (m_player->m_playbackSessionId.load() != m_taskSessionId) {
                m_frame->inUse = false;
                m_player->m_pendingTasks--;
                return;
            }
            verdict = m_player->m_scrubber.frame(frameMs);
            store = verdict.timeMs != PlaybackScrubber::NoTime && m_player->m_previews.wants(verdict.timeMs);
            if (verdict.seekDone) {
                QPointer<HikvisionArchivePlayer> self = m_player;
                QMetaObject::invokeMethod(self.data(), [self]() { if (self) self->pumpScrub(); }, Qt::QueuedConnection);
            }
            if (!verdict.show && !store) {
                m_frame->inUse = false;
                m_player->m_pendingTasks--;
                return;
            }
        }

        const unsigned char* yPlane = m_frame->yv12Data.data();
        const unsigned char* vPlane = yPlane + static_cast<size_t>(yPlaneBytes);
        const unsigned char* uPlane = vPlane + static_cast<size_t>(yPlaneBytes / 4ULL);

        unsigned char* destData = m_frame->rgbData.data();
        int destStride = width * 4;
        int halfWidth = width / 2;

        // SIMD-accelerated YV12 -> BGRA (matches QImage::Format_RGB32 on little-endian)
        {
            static thread_local ThreadLocalSwsContext s_sws;
            SwsContext *prevCtx = s_sws.ctx;
            s_sws.ctx = sws_getCachedContext(s_sws.ctx, width, height, AV_PIX_FMT_YUV420P,
                                             width, height, AV_PIX_FMT_BGRA, SWS_FAST_BILINEAR,
                                             nullptr, nullptr, nullptr);
            if (!s_sws.ctx) {
                s_sws.lastWidth = 0;
                s_sws.lastHeight = 0;
                m_frame->inUse = false;
                if (m_player) {
                    m_player->m_pendingTasks--;
                }
                return;
            }
            if (s_sws.ctx != prevCtx || s_sws.lastWidth != width || s_sws.lastHeight != height) {
                const int *coef = sws_getCoefficients(SWS_CS_ITU601);
                sws_setColorspaceDetails(s_sws.ctx, coef, 1, coef, 1, 0, 1 << 16, 1 << 16);
                s_sws.lastWidth = width;
                s_sws.lastHeight = height;
            }
            const uint8_t *srcData[4] = { yPlane, uPlane, vPlane, nullptr };
            const int srcStride[4] = { width, halfWidth, halfWidth, 0 };
            uint8_t *dstData[4] = { destData, nullptr, nullptr, nullptr };
            const int dstStride[4] = { destStride, 0, 0, 0 };
            sws_scale(s_sws.ctx, srcData, srcStride, 0, height, dstData, dstStride);
        }

        if (!m_player || m_player->m_playbackSessionId.load() != m_taskSessionId) {
            m_frame->inUse = false;
            if (m_player) {
                m_player->m_pendingTasks--;
            }
            return;
        }

        // Wrap RGB buffer in a QImage
        auto* pShared = new std::shared_ptr<HikvisionArchivePlayer::FrameBuffer>(m_frame);
        QImage img(m_frame->rgbData.data(), width, height, destStride, QImage::Format_RGB32, [](void* info) {
            auto* pShared = static_cast<std::shared_ptr<HikvisionArchivePlayer::FrameBuffer>*>(info);
            if (pShared) {
                (*pShared)->inUse = false;
                delete pShared;
            }
        }, pShared);

        if (store) {
            m_player->m_previews.insert(verdict.timeMs, img);
        }

        QPointer<HikvisionArchivePlayer> pPlayer = m_player;
        if (pPlayer && !verdict.show) {
            pPlayer->m_pendingTasks--;
        } else if (pPlayer) {
            pPlayer->m_guiPendingTasks++;
            QMetaObject::invokeMethod(pPlayer.data(), [pPlayer, img, sessionId = m_taskSessionId]() {
                if (pPlayer) {
                    if (pPlayer->m_playbackSessionId.load() == sessionId) {
                        pPlayer->updateImage(img);
                    }
                    pPlayer->m_guiPendingTasks--;
                }
            }, Qt::QueuedConnection);
            pPlayer->m_pendingTasks--;
        }
    }

private:
    QPointer<HikvisionArchivePlayer> m_player;
    std::shared_ptr<HikvisionArchivePlayer::FrameBuffer> m_frame;
    uint64_t m_taskSessionId;
    LONG m_port;
};

static std::mutex s_activePlayersMutex;
static std::set<HikvisionArchivePlayer*> s_activePlayers;

HikvisionArchivePlayer::HikvisionArchivePlayer(QQuickItem *parent)
    : QQuickPaintedItem(parent)
{
    {
        std::lock_guard<std::mutex> lock(s_activePlayersMutex);
        s_activePlayers.insert(this);
    }
    m_currentSpeedMultiplier.store(1);

    m_workerThread = new QThread(this);
    m_worker = new QObject();
    m_worker->moveToThread(m_workerThread);
    m_workerThread->start();

    m_demoPlayTimer = new QTimer(this);
    m_demoPlayTimer->setInterval(250);
    connect(m_demoPlayTimer, &QTimer::timeout, this, [this]() {
        if (Context::isDemoMode() && m_demoActive && m_isPlaying.load()) {
            const int spd = m_currentSpeedMultiplier.load();
            m_currentPlayheadMs += static_cast<qint64>(250) * static_cast<qint64>(spd == 0 ? 1 : spd);
            emit playheadChanged();
        }
    });

    m_scrubTimer = new QTimer(this);
    m_scrubTimer->setInterval(40);
    connect(m_scrubTimer, &QTimer::timeout, this, &HikvisionArchivePlayer::pumpScrub);
    m_stalePictureTimer = new QTimer(this);
    m_stalePictureTimer->setSingleShot(true);
    m_stalePictureTimer->setInterval(2500);
    connect(m_stalePictureTimer, &QTimer::timeout, this, [this]() {
        clearPicture();
        emit playingChanged();
    });

    if (Context::isDemoMode()) {
        connect(DemoMode::instance(), &DemoMode::mediaUpdated, this, [this](const QString &cacheKey) {
            const QString expectedKey = QStringLiteral("%1_%2").arg(m_recorderIp).arg(m_channelId);
            if (m_demoActive && cacheKey == expectedKey) {
                QImage img(DemoMode::demoMediaFilePath(m_recorderIp, m_channelId));
                if (!img.isNull()) {
                    updateImage(img);
                }
            }
        });
    }

    // The Hikvision SDK (HCNetSDK) requires NET_DVR_Init(). 
    // HikvisionManager already calls it.
    qDebug() << "[HikArchive] Component created";
}

HikvisionArchivePlayer::~HikvisionArchivePlayer()
{
    qDebug() << "[HikArchive] ~HikvisionArchivePlayer() DESTRUCTOR CALLED!";
    
    if (m_workerThread) {
        m_workerThread->quit();
        m_workerThread->wait();
    }

    cleanupPlayback();

    // Wait for all background YV12ToRGBTask tasks to complete
    int waitCount = 0;
    while (m_pendingTasks.load() > 0 && waitCount < 1000) { // max 5000ms safeguard
        QThread::msleep(5);
        waitCount++;
    }
    if (m_pendingTasks.load() > 0) {
        qWarning() << "[HikArchive] Destructor timed out waiting for pending tasks:" << m_pendingTasks.load();
    }
    
    {
        std::lock_guard<std::mutex> lock(s_activePlayersMutex);
        s_activePlayers.erase(this);
    }

    LONG oldUserId = m_lUserID.exchange(-1);
    if (oldUserId >= 0) {
        if (HikvisionManager::instance()) {
            HikvisionManager::instance()->logoutShared(m_recorderIp, oldUserId);
        } else {
            NET_DVR_Logout(oldUserId);
        }
    }

    if (m_worker) {
        delete m_worker;
        m_worker = nullptr;
    }
    if (m_workerThread) {
        delete m_workerThread;
        m_workerThread = nullptr;
    }

#ifdef __linux__
    malloc_trim(0);
#endif
}

std::mutex s_portMapMutex;
static std::map<LONG, HikvisionArchivePlayer*> s_portMap;

void HikvisionArchivePlayer::cleanupPlayback(bool keepPicture)
{
    m_playbackSessionId++;
    m_scrubber.sessionClosed();
    m_appliedSpeed.store(1);
    LONG playHandle = -1;
    LONG port = -1;
    bool wasLive = false;
    bool hadSysHead = false;
    {
        std::lock_guard<std::mutex> lock(m_stateMutex);
        playHandle = m_lPlayHandle.exchange(-1);
        port = m_nPort.exchange(-1);
        m_isPlaying.store(false);
        wasLive = m_isLive.exchange(false);
        hadSysHead = m_sysHeadReceived.exchange(false);
    }
    if (wasLive) {
        QMetaObject::invokeMethod(this, [this]() { emit isLiveChanged(); }, Qt::QueuedConnection);
    }

    m_lastAudioStamp = 0;
    m_lastProposedSampleRate = 0;
    m_sampleRateConsecutiveCount = 0;

    qDebug() << "[HikArchive] cleanupPlayback: playHandle=" << playHandle << "port=" << port << "m_lUserID=" << m_lUserID;

    if (playHandle >= 0 && wasLive) {
        if (!NET_DVR_StopRealPlay(playHandle)) {
            qWarning() << "[HikArchive] NET_DVR_StopRealPlay FAILED. Error:" << NET_DVR_GetLastError();
        } else {
            qDebug() << "[HikArchive] NET_DVR_StopRealPlay OK";
        }
    } else if (playHandle >= 0) {
        if (!NET_DVR_StopPlayBack(playHandle)) {
            qWarning() << "[HikArchive] NET_DVR_StopPlayBack FAILED. Error:" << NET_DVR_GetLastError();
        } else {
            qDebug() << "[HikArchive] NET_DVR_StopPlayBack OK";
        }
    }

    // Clean up standard QAudioOutput safely and asynchronously on the GUI thread
    if (QThread::currentThread() != qApp->thread()) {
        QMetaObject::invokeMethod(this, [this]() {
            std::lock_guard<std::mutex> lock(m_audioMutex);
            if (m_audioOutput) {
                m_audioOutput->stop();
                m_audioOutput->deleteLater();
                m_audioOutput = nullptr;
            }
            m_audioOutputDevice = nullptr;
        }, Qt::QueuedConnection);
    } else {
        std::lock_guard<std::mutex> lock(m_audioMutex);
        if (m_audioOutput) {
            m_audioOutput->stop();
            m_audioOutput->deleteLater();
            m_audioOutput = nullptr;
        }
        m_audioOutputDevice = nullptr;
    }

    if (port >= 0) {
        PlayM4_StopSoundShare(port); // Port-specific stopping instead of global PlayM4_StopSound()
        m_soundPlaying = false;
        {
            std::lock_guard<std::mutex> lock(s_portMapMutex);
            s_portMap.erase(port);
        }
        if (hadSysHead) {
            if (!PlayM4_Stop(port)) {
                qWarning() << "[HikArchive] PlayM4_Stop FAILED. Error:" << PlayM4_GetLastError(port);
            } else {
                qDebug() << "[HikArchive] PlayM4_Stop OK";
            }
            if (!PlayM4_CloseStream(port)) {
                qWarning() << "[HikArchive] PlayM4_CloseStream FAILED. Error:" << PlayM4_GetLastError(port);
            } else {
                qDebug() << "[HikArchive] PlayM4_CloseStream OK";
            }
        }
        if (!PlayM4_FreePort(port)) {
            qWarning() << "[HikArchive] PlayM4_FreePort FAILED. Error:" << PlayM4_GetLastError(port);
        } else {
            qDebug() << "[HikArchive] PlayM4_FreePort OK";
        }
    }
    
    if (!keepPicture) {
        std::lock_guard<std::mutex> lock(m_imageMutex);
        m_currentImage = QImage();
        m_previewImage = QImage();
    }
    
    if (keepPicture) {
        // The next recording opens right away; m_stalePictureTimer reports if it does not.
    } else if (QThread::currentThread() != qApp->thread()) {
        QMetaObject::invokeMethod(this, [this]() {
            m_fpsCounter = 0;
            m_lastFpsTime = 0;
            if (m_fps.exchange(0) != 0) {
                emit fpsChanged();
            }
            update();
            emit playingChanged();
        }, Qt::QueuedConnection);
    } else {
        m_fpsCounter = 0;
        m_lastFpsTime = 0;
        if (m_fps.exchange(0) != 0) {
            emit fpsChanged();
        }
        update();
        emit playingChanged();
    }

    {
        std::lock_guard<std::mutex> lock(m_poolMutex);
        m_frameBufferPool.clear();
    }
}

QString HikvisionArchivePlayer::recorderIp() const { return m_recorderIp; }
void HikvisionArchivePlayer::setRecorderIp(const QString &ip) {
    if (m_recorderIp != ip) {
        ++m_loginGeneration;
        setSdkLoginFailed(false);
        QString oldIp = m_recorderIp;
        LONG oldUserId = m_lUserID.exchange(-1);
        m_recorderIp = ip;
        resetPreviews();
        emit recorderIpChanged();

        QMetaObject::invokeMethod(m_worker, [this, oldIp, oldUserId]() {
            m_hasDeviceInfo = false;
            cleanupPlayback();
            if (oldUserId >= 0) {
                if (HikvisionManager::instance()) {
                    HikvisionManager::instance()->logoutShared(oldIp, oldUserId);
                } else {
                    NET_DVR_Logout(oldUserId);
                }
            }
        }, Qt::QueuedConnection);
    }
}

int HikvisionArchivePlayer::channelId() const { return m_channelId; }
void HikvisionArchivePlayer::setChannelId(int id) {
    if (m_channelId != id) {
        ++m_loginGeneration;
        setSdkLoginFailed(false);
        m_channelId = id;
        resetPreviews();
        emit channelIdChanged();

        QMetaObject::invokeMethod(m_worker, [this]() {
            cleanupPlayback();
        }, Qt::QueuedConnection);
    }
}

int HikvisionArchivePlayer::port() const { return m_port; }
void HikvisionArchivePlayer::setPort(int p) {
    if (m_port != p) {
        ++m_loginGeneration;
        setSdkLoginFailed(false);
        QString oldIp = m_recorderIp;
        LONG oldUserId = m_lUserID.exchange(-1);
        m_port = p;
        resetPreviews();
        emit portChanged();

        QMetaObject::invokeMethod(m_worker, [this, oldIp, oldUserId]() {
            m_hasDeviceInfo = false;
            cleanupPlayback();
            if (oldUserId >= 0) {
                if (HikvisionManager::instance()) {
                    HikvisionManager::instance()->logoutShared(oldIp, oldUserId);
                } else {
                    NET_DVR_Logout(oldUserId);
                }
            }
        }, Qt::QueuedConnection);
    }
}

QString HikvisionArchivePlayer::username() const { return m_username; }
void HikvisionArchivePlayer::setUsername(const QString &un) {
    if (m_username != un) {
        ++m_loginGeneration;
        setSdkLoginFailed(false);
        QString oldIp = m_recorderIp;
        LONG oldUserId = m_lUserID.exchange(-1);
        m_username = un;
        emit usernameChanged();

        QMetaObject::invokeMethod(m_worker, [this, oldIp, oldUserId]() {
            m_hasDeviceInfo = false;
            cleanupPlayback();
            if (oldUserId >= 0) {
                if (HikvisionManager::instance()) {
                    HikvisionManager::instance()->logoutShared(oldIp, oldUserId);
                } else {
                    NET_DVR_Logout(oldUserId);
                }
            }
        }, Qt::QueuedConnection);
    }
}

QString HikvisionArchivePlayer::password() const { return m_password; }
void HikvisionArchivePlayer::setPassword(const QString &pw) {
    if (m_password != pw) {
        ++m_loginGeneration;
        setSdkLoginFailed(false);
        QString oldIp = m_recorderIp;
        LONG oldUserId = m_lUserID.exchange(-1);
        m_password = pw;
        emit passwordChanged();

        QMetaObject::invokeMethod(m_worker, [this, oldIp, oldUserId]() {
            m_hasDeviceInfo = false;
            cleanupPlayback();
            if (oldUserId >= 0) {
                if (HikvisionManager::instance()) {
                    HikvisionManager::instance()->logoutShared(oldIp, oldUserId);
                } else {
                    NET_DVR_Logout(oldUserId);
                }
            }
        }, Qt::QueuedConnection);
    }
}

QString HikvisionArchivePlayer::streamKey() const { return m_streamKey; }
void HikvisionArchivePlayer::setStreamKey(const QString &key) {
    if (m_streamKey != key) {
        // Takes effect on the next playAtTime()/playLive(); QML restarts live view on change.
        m_streamKey = key;
        emit streamKeyChanged();
    }
}

QString HikvisionArchivePlayer::fillMode() const {
    switch (m_fillMode.load()) {
    case FillCrop: return QStringLiteral("fill");
    case FillStretch: return QStringLiteral("stretch");
    default: return QStringLiteral("fit");
    }
}

void HikvisionArchivePlayer::setFillMode(const QString &mode) {
    const int value = mode == QLatin1String("fill") ? FillCrop
                    : mode == QLatin1String("stretch") ? FillStretch
                    : FillFit;
    if (m_fillMode.exchange(value) != value) {
        emit fillModeChanged();
        update();
    }
}

// Hikvision "Stream Encryption" (Hik-Connect verification code) is AES-128.
// PlayM4 must get the key after PlayM4_OpenStream and before PlayM4_Play.
// The key is passed as a zero-padded 16-byte buffer so the SDK never reads past it.
void HikvisionArchivePlayer::applyStreamKey(LONG port, const QByteArray &key)
{
    hikvisionApplyStreamKey(port, key, "[HikArchive]");
}

qint64 HikvisionArchivePlayer::currentPlayheadMs() const { return m_currentPlayheadMs; }
bool HikvisionArchivePlayer::isPlaying() const { return m_isPlaying.load(); }

DWORD HikvisionArchivePlayer::computeRealSdkChannel(int logicalChannelId) const
{
    if (!m_hasDeviceInfo) {
        return static_cast<DWORD>(logicalChannelId);
    }
    return static_cast<DWORD>(hikvisionComputeSdkChannel(logicalChannelId, m_deviceIPChanNum, m_deviceChanNum, m_deviceStartDChan, m_deviceStartChan));
}

void HikvisionArchivePlayer::setSdkLoginFailed(bool failed)
{
    if (QThread::currentThread() != qApp->thread()) {
        QPointer<HikvisionArchivePlayer> self(this);
        QMetaObject::invokeMethod(this, [self, failed]() {
            if (self) {
                self->setSdkLoginFailed(failed);
            }
        }, Qt::QueuedConnection);
        return;
    }
    if (m_sdkLoginFailed != failed) {
        m_sdkLoginFailed = failed;
        emit sdkLoginFailedChanged();
        update();
    }
}

bool HikvisionArchivePlayer::ensureLogin(const QString &ip, int port, const QString &user, const QString &pass)
{
    HikvisionManager* mgr = HikvisionManager::instance();
    hikvisionEnsureSdkInitialized();

    if (m_lUserID >= 0) return true;
    if (ip.isEmpty()) {
        qWarning() << "[HikArchive] ensureLogin: recorderIp is EMPTY, cannot login";
        return false;
    }

    NET_DVR_DEVICEINFO_V40 deviceInfo;
    std::memset(&deviceInfo, 0, sizeof(NET_DVR_DEVICEINFO_V40));

    if (mgr) {
        m_lUserID = mgr->loginShared(ip, port, user, pass, deviceInfo);
    } else {
        qWarning() << "[HikArchive] HikvisionManager instance is null, falling back to direct login!";
        NET_DVR_USER_LOGIN_INFO loginInfo;
        std::memset(&loginInfo, 0, sizeof(NET_DVR_USER_LOGIN_INFO));
        std::strncpy(loginInfo.sDeviceAddress, ip.toUtf8().constData(), sizeof(loginInfo.sDeviceAddress) - 1);
        loginInfo.wPort = static_cast<WORD>(port);
        std::strncpy(loginInfo.sUserName, user.toUtf8().constData(), sizeof(loginInfo.sUserName) - 1);
        std::strncpy(loginInfo.sPassword, pass.toUtf8().constData(), sizeof(loginInfo.sPassword) - 1);
        loginInfo.bUseAsynLogin = FALSE;
        loginInfo.byLoginMode = 0;

        m_lUserID = NET_DVR_Login_V40(&loginInfo, &deviceInfo);
    }

    if (m_lUserID < 0) {
        DWORD err = NET_DVR_GetLastError();
        qWarning() << "[HikArchive] Login FAILED for IP:" << ip << "Error:" << err;
        return false;
    }

    m_deviceStartChan = deviceInfo.struDeviceV30.byStartChan;
    m_deviceChanNum = deviceInfo.struDeviceV30.byChanNum;
    m_deviceIPChanNum = static_cast<int>(deviceInfo.struDeviceV30.byIPChanNum)
                      + (static_cast<int>(deviceInfo.struDeviceV30.byHighDChanNum) << 8);
    m_deviceStartDChan = deviceInfo.struDeviceV30.byStartDChan;
    m_hasDeviceInfo = true;
    m_realSdkChannel = computeRealSdkChannel(m_channelId);

    qDebug() << "[HikArchive] Login SUCCESS. UserID:" << m_lUserID.load()
             << "StartChan:" << m_deviceStartChan
             << "ChanNum:" << m_deviceChanNum
             << "IPChanNum:" << m_deviceIPChanNum
             << "StartDChan:" << m_deviceStartDChan
             << "Logical Chan:" << m_channelId << "-> Real SDK Chan:" << m_realSdkChannel;
    return true;
}

void HikvisionArchivePlayer::playAtTime(const QDateTime &dateTime)
{
    if (Context::isDemoMode()) {
        if (m_demoPlayTimer) {
            m_demoPlayTimer->stop();
        }
        m_demoActive = true;
        m_currentPlayheadMs = dateTime.toMSecsSinceEpoch();
        m_isPlaying.store(true);
        m_fps.store(25);

        QImage img(DemoMode::demoMediaFilePath(m_recorderIp, m_channelId));
        if (!img.isNull()) {
            updateImage(img);
        } else {
            update();
        }
        emit fpsChanged();
        emit playingChanged();
        emit playheadChanged();
        if (m_demoPlayTimer) {
            m_demoPlayTimer->start();
        }
        return;
    }

    qDebug() << "[HikArchive] playAtTime called with:" << dateTime
             << "recorderIp=" << m_recorderIp
             << "logical channelId=" << m_channelId
             << "username=" << m_username;

    const qint64 targetMs = dateTime.toMSecsSinceEpoch();
    const bool previews = m_previewEnabled.load();
    if (previews && m_scrubber.startPlayback(targetMs, QDateTime::currentMSecsSinceEpoch())) {
        requestMoveInPlace(targetMs);
        m_scrubTimer->start(); // watches the time limit
        return;
    }
    requestPlayback(dateTime, PlaybackScrubber::NoTime, previews);
    if (previews) {
        m_stalePictureTimer->start();
    }
}

static NET_DVR_TIME toSdkTime(const QDateTime &dateTime)
{
    NET_DVR_TIME time;
    time.dwYear = dateTime.date().year();
    time.dwMonth = dateTime.date().month();
    time.dwDay = dateTime.date().day();
    time.dwHour = dateTime.time().hour();
    time.dwMinute = dateTime.time().minute();
    time.dwSecond = dateTime.time().second();
    return time;
}

void HikvisionArchivePlayer::requestPlayback(const QDateTime &start, qint64 moveToMs, bool keepPicture)
{
    // Capture credentials by value on the GUI thread
    PlaybackRequest request;
    request.ip = m_recorderIp;
    request.port = m_port;
    request.user = m_username;
    request.pass = m_password;
    request.channelId = m_channelId;
    request.streamKey = m_streamKey.toUtf8();
    request.generation = ++m_loginGeneration;
    request.start = start;
    request.moveToMs = moveToMs;
    request.keepPicture = keepPicture;
    setSdkLoginFailed(false);
    QMetaObject::invokeMethod(m_worker, [this, request]() { openPlayback(request); }, Qt::QueuedConnection);
}

void HikvisionArchivePlayer::openPlayback(const PlaybackRequest &request)
{
    const QString &ip = request.ip;
    const int port = request.port;
    const QString &user = request.user;
    const QString &pass = request.pass;
    const int channelId = request.channelId;
    const uint64_t reqGen = request.generation;
    const QDateTime &dateTime = request.start;
    if (m_loginGeneration.load() != reqGen) {
        return; // superseded by a newer request
    }

    cleanupPlayback(request.keepPicture);
    {
        std::lock_guard<std::mutex> lock(m_stateMutex);
        m_sessionStreamKey = request.streamKey;
    }

        if (!ensureLogin(ip, port, user, pass)) {
            qWarning() << "[HikArchive] Cannot play - login failed";
            if (m_loginGeneration.load() == reqGen) {
                setSdkLoginFailed(true);
            }
            return;
        }
        if (m_loginGeneration.load() == reqGen) {
            setSdkLoginFailed(false);
        }
        m_realSdkChannel = computeRealSdkChannel(channelId);

        qDebug() << "[HikArchive] Requesting playback at" << dateTime << "on channel" << channelId
                 << "(Real SDK Chan:" << m_realSdkChannel << ")";

        const NET_DVR_TIME startTime = toSdkTime(dateTime);

        // Default stop time = end of day
        NET_DVR_TIME stopTime = startTime;
        stopTime.dwHour = 23;
        stopTime.dwMinute = 59;
        stopTime.dwSecond = 59;

        qDebug() << "[HikArchive] Start:" << startTime.dwYear << "-" << startTime.dwMonth << "-" << startTime.dwDay
                 << startTime.dwHour << ":" << startTime.dwMinute << ":" << startTime.dwSecond;
        qDebug() << "[HikArchive] Stop:" << stopTime.dwYear << "-" << stopTime.dwMonth << "-" << stopTime.dwDay
                 << stopTime.dwHour << ":" << stopTime.dwMinute << ":" << stopTime.dwSecond;

        NET_DVR_VOD_PARA vodPara;
        std::memset(&vodPara, 0, sizeof(NET_DVR_VOD_PARA));
        vodPara.dwSize = sizeof(NET_DVR_VOD_PARA);
        vodPara.struIDInfo.dwChannel = m_realSdkChannel;
        vodPara.struBeginTime = startTime;
        vodPara.struEndTime = stopTime;
        vodPara.hWnd = 0;
        vodPara.byStreamType = 0; // 0-main stream
        vodPara.byDrawFrame = 0;

        LONG playHandle = NET_DVR_PlayBackByTime_V40(m_lUserID, &vodPara);
        if (playHandle < 0) {
            DWORD err = NET_DVR_GetLastError();
            qWarning() << "[HikArchive] PlayBackByTime FAILED. Error:" << err << "Channel used:" << m_realSdkChannel;

            if (!SdkLoginGuard::isStaleSessionError(static_cast<int>(err))) {
                // Non-session errors (e.g. 800 = NET_DVR_DEV_NET_OVERFLOW, permission, or parameter errors)
                // must NOT retire or recreate the shared session used by other active viewports.
                if (err == NET_DVR_DEV_NET_OVERFLOW) {
                    qWarning() << "[HikArchive] Recorder reached its network/concurrent playback limit (NET_DVR_DEV_NET_OVERFLOW, 800) - keeping shared session intact.";
                } else {
                    qDebug() << "[HikArchive] Non-session PlayBackByTime error" << err << "- keeping shared session intact.";
                }
                return;
            }

            // Auto-recovery: Only for stale/broken session errors, force a shared logout, recreate session and retry once
            qDebug() << "[HikArchive] Stale session error" << err << "- attempting to force shared relogin and retry playback...";
            m_hasDeviceInfo = false;
            LONG oldUserId = m_lUserID.exchange(-1);
            if (oldUserId >= 0) {
                if (HikvisionManager::instance()) {
                    HikvisionManager::instance()->forceLogoutShared(ip, oldUserId);
                } else {
                    NET_DVR_Logout(oldUserId);
                }
            }
            
            if (!ensureLogin(ip, port, user, pass)) {
                qWarning() << "[HikArchive] Retry login failed, aborting playback.";
                if (m_loginGeneration.load() == reqGen) {
                    setSdkLoginFailed(true);
                }
                return;
            }
            if (m_loginGeneration.load() == reqGen) {
                setSdkLoginFailed(false);
            }
            m_realSdkChannel = computeRealSdkChannel(channelId);
            vodPara.struIDInfo.dwChannel = m_realSdkChannel;
            
            qDebug() << "[HikArchive] Retry PlayBackByTime on new UserID:" << m_lUserID.load() << "and Channel:" << m_realSdkChannel;
            playHandle = NET_DVR_PlayBackByTime_V40(m_lUserID, &vodPara);
            if (playHandle < 0) {
                qWarning() << "[HikArchive] Retry PlayBackByTime FAILED. Error:" << NET_DVR_GetLastError();
                return;
            }
            qDebug() << "[HikArchive] Retry PlayBackByTime SUCCESS. Handle:" << playHandle;
        }
        qDebug() << "[HikArchive] PlayBackByTime SUCCESS. Handle:" << playHandle;

        // Allocate a free port for decoding
        LONG tempPort = -1;
        if (!PlayM4_GetPort(&tempPort)) {
            qWarning() << "[HikArchive] PlayM4_GetPort FAILED.";
            NET_DVR_StopPlayBack(playHandle);
            return;
        }
        qDebug() << "[HikArchive] PlayM4 port allocated:" << tempPort;

        {
            std::lock_guard<std::mutex> lock(m_stateMutex);
            m_sysHeadReceived.store(false);
            m_lPlayHandle = playHandle;
            m_nPort = tempPort;
            m_isPlaying.store(true);
        }

        if (!PlayM4_SetStreamOpenMode(tempPort, STREAME_FILE)) {
            qWarning() << "[HikArchive] PlayM4_SetStreamOpenMode FAILED.";
        }

        m_scrubber.sessionOpened(dateTime.toMSecsSinceEpoch(),
                                 QDateTime(dateTime.date(), QTime(23, 59, 59)).toMSecsSinceEpoch());

        // Set network stream callback to pump data into the PlayM4 decoder
        if (!NET_DVR_SetPlayDataCallBack_V40(playHandle, PlayDataCallBack, this)) {
            DWORD err = NET_DVR_GetLastError();
            qWarning() << "[HikArchive] SetPlayDataCallBack_V40 FAILED. Error:" << err;
            cleanupPlayback();
            return;
        }
        qDebug() << "[HikArchive] PlayDataCallBack registered.";
        
        // Start playback control
        if (!NET_DVR_PlayBackControl_V40(playHandle, NET_DVR_PLAYSTART, nullptr, 0, nullptr, nullptr)) {
            DWORD err = NET_DVR_GetLastError();
            qWarning() << "[HikArchive] NET_DVR_PLAYSTART FAILED. Error:" << err;
            cleanupPlayback();
            return;
        }
        qDebug() << "[HikArchive] Playback STARTED successfully!";

        // Send PLAYSTARTAUDIO to ensure NVR streams audio to us
        if (!NET_DVR_PlayBackControl_V40(playHandle, NET_DVR_PLAYSTARTAUDIO, nullptr, 0, nullptr, nullptr)) {
            qWarning() << "[HikArchive] NET_DVR_PLAYSTARTAUDIO FAILED. Error:" << NET_DVR_GetLastError();
        } else {
            qDebug() << "[HikArchive] NET_DVR_PLAYSTARTAUDIO sent successfully!";
        }

        if (request.moveToMs != PlaybackScrubber::NoTime && !moveInPlace(request.moveToMs)) {
            m_scrubber.seekRefused();
        }

        QMetaObject::invokeMethod(this, [this]() {
            emit playingChanged();
        }, Qt::QueuedConnection);
}

bool HikvisionArchivePlayer::moveInPlace(qint64 targetMs)
{
    const LONG handle = m_lPlayHandle;
    const LONG port = m_nPort;
    if (handle < 0) {
        return false;
    }
    if (!m_isPlaying.load()) { // paused
        if (port != -1) PlayM4_Pause(port, 0);
        NET_DVR_PlayBackControl_V40(handle, NET_DVR_PLAYRESTART, nullptr, 0, nullptr, nullptr);
        m_isPlaying.store(true);
        QMetaObject::invokeMethod(this, [this]() { emit playingChanged(); }, Qt::QueuedConnection);
    }
    NET_DVR_TIME time = toSdkTime(QDateTime::fromMSecsSinceEpoch(targetMs));
    if (!NET_DVR_PlayBackControl_V40(handle, NET_DVR_PLAYSETTIME, &time, sizeof(time), nullptr, nullptr)) {
        qWarning() << "[HikArchive] NET_DVR_PLAYSETTIME FAILED. Error:" << NET_DVR_GetLastError();
        return false;
    }
    if (port != -1) {
        PlayM4_ResetSourceBuffer(port); // drop what was already received from the old position
    }
    return true;
}

void HikvisionArchivePlayer::requestMoveInPlace(qint64 targetMs)
{
    QMetaObject::invokeMethod(m_worker, [this, targetMs]() {
        if (m_scrubber.pendingTarget() != targetMs) {
            return; // superseded
        }
        if (!moveInPlace(targetMs)) {
            m_scrubber.seekRefused();
        }
    }, Qt::QueuedConnection);
}

void HikvisionArchivePlayer::beginScrubIfNeeded()
{
    if (!m_scrubber.active()) {
        m_scrubber.begin();
        m_scrubTimer->start();
    }
    m_stalePictureTimer->stop();
}

void HikvisionArchivePlayer::scrubTo(const QDateTime &dateTime, int toleranceMs)
{
    const qint64 targetMs = dateTime.toMSecsSinceEpoch();
    if (Context::isDemoMode()) {
        if (m_demoActive) {
            m_currentPlayheadMs = targetMs;
            emit playheadChanged();
        }
        return;
    }
    if (!m_previewEnabled.load() || m_recorderIp.isEmpty()) {
        return;
    }
    beginScrubIfNeeded();
    m_scrubber.setTarget(targetMs);

    qint64 foundMs = PlaybackScrubber::NoTime;
    const QImage picture = m_previews.nearest(targetMs, toleranceMs, &foundMs);
    if (!picture.isNull()) {
        m_scrubber.previewShown(foundMs);
        {
            std::lock_guard<std::mutex> lock(m_imageMutex);
            m_previewImage = picture;
        }
        update();
    }
    pumpScrub();
}

void HikvisionArchivePlayer::scrubToGap()
{
    if (Context::isDemoMode() || !m_previewEnabled.load() || m_recorderIp.isEmpty()) {
        return;
    }
    beginScrubIfNeeded();
    m_scrubber.setTarget(PlaybackScrubber::NoTime);
    clearPicture();
}

void HikvisionArchivePlayer::pumpScrub()
{
    const qint64 now = QDateTime::currentMSecsSinceEpoch();
    const qint64 pendingMs = m_scrubber.pendingTarget();
    if (m_scrubber.checkTimeout(now) == PlaybackScrubber::Timeout::ReopenPlayback) {
        qWarning() << "[HikArchive] The recorder did not move to the new position; opening the recording again.";
        requestPlayback(QDateTime::fromMSecsSinceEpoch(pendingMs), PlaybackScrubber::NoTime, true);
        m_stalePictureTimer->start();
    }

    const PlaybackScrubber::Seek seek = m_scrubber.nextSeek(now);
    if (seek.valid) {
        const QDateTime target = QDateTime::fromMSecsSinceEpoch(seek.targetMs);
        if (!seek.inPlace) {
            requestPlayback(target, PlaybackScrubber::NoTime, true);
        } else if (seek.openDay) {
            requestPlayback(QDateTime(target.date(), QTime(0, 0, 0)), seek.targetMs, true);
        } else {
            requestMoveInPlace(seek.targetMs);
        }
    }
    if (!m_scrubber.busy()) {
        m_scrubTimer->stop();
    }
}

void HikvisionArchivePlayer::clearPicture()
{
    {
        std::lock_guard<std::mutex> lock(m_imageMutex);
        m_currentImage = QImage();
        m_previewImage = QImage();
    }
    update();
}

void HikvisionArchivePlayer::resetPreviews()
{
    m_scrubber.reset();
    m_previews.clear();
    if (m_stalePictureTimer) {
        m_stalePictureTimer->stop();
    }
}

qint64 HikvisionArchivePlayer::decodedFrameTimeMs(LONG port) const
{
    PLAYM4_SYSTEM_TIME time;
    std::memset(&time, 0, sizeof(time));
    if (!PlayM4_GetSystemTime(port, &time) || time.dwYear < 2000) {
        return PlaybackScrubber::NoTime;
    }
    const QDateTime dateTime(QDate(static_cast<int>(time.dwYear), static_cast<int>(time.dwMon), static_cast<int>(time.dwDay)),
                             QTime(static_cast<int>(time.dwHour), static_cast<int>(time.dwMin),
                                   static_cast<int>(time.dwSec), static_cast<int>(qMin<DWORD>(time.dwMs, 999))));
    return dateTime.isValid() ? dateTime.toMSecsSinceEpoch() : PlaybackScrubber::NoTime;
}

void HikvisionArchivePlayer::setPreviewEnabled(bool enabled)
{
    if (m_previewEnabled.exchange(enabled) != enabled) {
        if (!enabled) {
            resetPreviews();
        }
        emit previewEnabledChanged();
    }
}

void HikvisionArchivePlayer::setPreviewWidth(int pixels)
{
    if (m_previewWidth != pixels) {
        m_previewWidth = pixels;
        m_previews.setMaxWidth(pixels);
        m_previews.clear();
        emit previewWidthChanged();
    }
}

void HikvisionArchivePlayer::setPreviewMemoryMb(int megabytes)
{
    if (m_previewMemoryMb != megabytes) {
        m_previewMemoryMb = megabytes;
        m_previews.setMaxBytes(static_cast<qint64>(megabytes) * 1024 * 1024);
        emit previewMemoryMbChanged();
    }
}

void HikvisionArchivePlayer::playLive(int streamType)
{
    if (Context::isDemoMode()) {
        return;
    }

    QString ip = m_recorderIp;
    int port = m_port;
    QString user = m_username;
    QString pass = m_password;
    int channelId = m_channelId;
    QByteArray streamKey = m_streamKey.toUtf8();
    const DWORD sdkStreamType = (streamType == 1) ? 1 : 0;
    const uint64_t reqGen = ++m_loginGeneration;
    m_currentSpeedMultiplier.store(1);
    setSdkLoginFailed(false);

    qDebug() << "[HikArchive] playLive called: ip=" << ip << "channel=" << channelId
             << "stream=" << (sdkStreamType == 0 ? "MAIN" : "SUB")
             << "encrypted=" << !streamKey.isEmpty();

    QMetaObject::invokeMethod(m_worker, [this, ip, port, user, pass, channelId, reqGen, streamKey, sdkStreamType]() {
        cleanupPlayback();
        {
            std::lock_guard<std::mutex> lock(m_stateMutex);
            m_sessionStreamKey = streamKey;
        }

        if (!ensureLogin(ip, port, user, pass)) {
            qWarning() << "[HikArchive] Cannot start live view - login failed";
            if (m_loginGeneration.load() == reqGen) {
                setSdkLoginFailed(true);
            }
            return;
        }
        if (m_loginGeneration.load() != reqGen) {
            return; // superseded by a newer request
        }
        setSdkLoginFailed(false);
        m_realSdkChannel = computeRealSdkChannel(channelId);

        // Allocate the decoder port first so the callback has somewhere to send the header.
        LONG tempPort = -1;
        if (!PlayM4_GetPort(&tempPort)) {
            qWarning() << "[HikArchive] PlayM4_GetPort FAILED (live).";
            return;
        }
        if (!PlayM4_SetStreamOpenMode(tempPort, STREAME_REALTIME)) {
            qWarning() << "[HikArchive] PlayM4_SetStreamOpenMode(REALTIME) FAILED.";
        }

        {
            std::lock_guard<std::mutex> lock(m_stateMutex);
            m_sysHeadReceived.store(false);
            m_nPort = tempPort;
            m_isLive.store(true);
            m_isPlaying.store(true);
        }

        NET_DVR_PREVIEWINFO previewInfo;
        std::memset(&previewInfo, 0, sizeof(NET_DVR_PREVIEWINFO));
        previewInfo.lChannel = static_cast<LONG>(m_realSdkChannel);
        previewInfo.dwStreamType = sdkStreamType;
        previewInfo.dwLinkMode = 0;   // TCP
        previewInfo.hPlayWnd = 0;     // we decode ourselves through PlayM4
        previewInfo.bBlocked = 1;

        LONG playHandle = NET_DVR_RealPlay_V40(m_lUserID, &previewInfo, nullptr, nullptr);
        if (playHandle < 0) {
            qWarning() << "[HikArchive] NET_DVR_RealPlay_V40 FAILED. Error:" << NET_DVR_GetLastError()
                       << "Channel used:" << m_realSdkChannel;
            cleanupPlayback();
            return;
        }
        {
            std::lock_guard<std::mutex> lock(m_stateMutex);
            m_lPlayHandle = playHandle;
        }
        if (!NET_DVR_SetRealDataCallBackEx(playHandle, PlayDataCallBack, this)) {
            qWarning() << "[HikArchive] NET_DVR_SetRealDataCallBackEx FAILED. Error:" << NET_DVR_GetLastError();
            cleanupPlayback();
            return;
        }
        qDebug() << "[HikArchive] Live view STARTED. Handle:" << playHandle << "Port:" << tempPort;

        QMetaObject::invokeMethod(this, [this]() {
            emit isLiveChanged();
            emit playingChanged();
        }, Qt::QueuedConnection);
    }, Qt::QueuedConnection);
}

void HikvisionArchivePlayer::setPlaybackSpeed(int speedMultiplier)
{
    m_currentSpeedMultiplier.store(speedMultiplier);
    if (Context::isDemoMode()) {
        return;
    }
    if (m_lPlayHandle < 0) return;

    if (std::abs(speedMultiplier) == 8) {
        qWarning() << "[HikArchive] setPlaybackSpeed: 8x playback speed is disabled because it is never smooth";
        return;
    }

    QMetaObject::invokeMethod(m_worker, [this, speedMultiplier]() {
        LONG handle = m_lPlayHandle;
        LONG port = m_nPort;
        if (handle < 0) return;
        if (speedMultiplier == 1 && m_previewEnabled.load() && m_appliedSpeed.load() == 1) return; // already normal
        m_appliedSpeed.store(speedMultiplier);

        qDebug() << "[HikArchive] setPlaybackSpeed:" << speedMultiplier;

        // 1. Reset NVR speed to normal (always 1x first to clear any FAST/SLOW states)
        if (!NET_DVR_PlayBackControl_V40(handle, NET_DVR_PLAYNORMAL, nullptr, 0, nullptr, nullptr)) {
            qWarning() << "[HikArchive] setPlaybackSpeed NORMAL failed:" << NET_DVR_GetLastError();
        }

        // 2. Reset PlayM4 speed to normal
        if (port != -1) {
            PlayM4_Play(port, 0);
        }

        // 3. Set the direction on the NVR stream and PlayM4 decoder
        if (speedMultiplier < 0) {
            if (!NET_DVR_PlayBackControl_V40(handle, NET_DVR_PLAY_REVERSE, nullptr, 0, nullptr, nullptr)) {
                qWarning() << "[HikArchive] NET_DVR_PLAY_REVERSE failed:" << NET_DVR_GetLastError();
            }
            // Keep decoding forward! The NVR will reverse and stream the frames sequentially.
            if (port != -1) {
                if (!PlayM4_Play(port, 0)) {
                    qWarning() << "[HikArchive] PlayM4_Play forward (for reverse) failed:" << PlayM4_GetLastError(port);
                }
            }
        } else {
            if (!NET_DVR_PlayBackControl_V40(handle, NET_DVR_PLAY_FORWARD, nullptr, 0, nullptr, nullptr)) {
                DWORD err = NET_DVR_GetLastError();
                if (err != 17) {
                    qWarning() << "[HikArchive] NET_DVR_PLAY_FORWARD failed:" << err;
                }
            }
            if (port != -1) {
                if (!PlayM4_Play(port, 0)) {
                    DWORD err = PlayM4_GetLastError(port);
                    if (err != 2) {
                        qWarning() << "[HikArchive] PlayM4_Play forward failed:" << err;
                    }
                }
            }
        }

        // 4. Apply step-by-step fast commands if speed multiplier is > 1
        int absSpeed = std::abs(speedMultiplier);
        if (absSpeed > 1) {
            int steps = (absSpeed == 2) ? 1 : ((absSpeed == 4) ? 2 : 3);
            for (int i = 0; i < steps; ++i) {
                if (!NET_DVR_PlayBackControl_V40(handle, NET_DVR_PLAYFAST, nullptr, 0, nullptr, nullptr)) {
                    qWarning() << "[HikArchive] setPlaybackSpeed FAST step" << i << "failed:" << NET_DVR_GetLastError();
                }
                if (port != -1) {
                    PlayM4_Fast(port);
                }
            }
        }
    }, Qt::QueuedConnection);
}

void HikvisionArchivePlayer::pause()
{
    if (Context::isDemoMode()) {
        if (m_demoActive) {
            if (m_demoPlayTimer) m_demoPlayTimer->stop();
            m_isPlaying.store(false);
            if (m_fps.exchange(0) != 0) {
                emit fpsChanged();
            }
            emit playingChanged();
        }
        return;
    }
    if (m_lPlayHandle >= 0) {
        QMetaObject::invokeMethod(m_worker, [this]() {
            LONG handle = m_lPlayHandle;
            LONG port = m_nPort;
            if (handle >= 0) {
                if (port != -1) PlayM4_Pause(port, 1);
                NET_DVR_PlayBackControl_V40(handle, NET_DVR_PLAYPAUSE, nullptr, 0, nullptr, nullptr);
                m_isPlaying.store(false);
                QMetaObject::invokeMethod(this, [this]() {
                    m_fpsCounter = 0;
                    m_lastFpsTime = 0;
                    if (m_fps.exchange(0) != 0) {
                        emit fpsChanged();
                    }
                    emit playingChanged();
                }, Qt::QueuedConnection);
            }
        }, Qt::QueuedConnection);
    }
}

void HikvisionArchivePlayer::resume()
{
    if (Context::isDemoMode()) {
        if (m_demoActive) {
            m_isPlaying.store(true);
            if (m_fps.exchange(25) != 25) {
                emit fpsChanged();
            }
            if (m_demoPlayTimer) m_demoPlayTimer->start();
            emit playingChanged();
        }
        return;
    }
    if (m_lPlayHandle >= 0) {
        QMetaObject::invokeMethod(m_worker, [this]() {
            LONG handle = m_lPlayHandle;
            LONG port = m_nPort;
            if (handle >= 0) {
                if (port != -1) PlayM4_Pause(port, 0);
                NET_DVR_PlayBackControl_V40(handle, NET_DVR_PLAYRESTART, nullptr, 0, nullptr, nullptr);
                NET_DVR_PlayBackControl_V40(handle, NET_DVR_PLAYNORMAL, nullptr, 0, nullptr, nullptr);
                m_isPlaying.store(true);
                QMetaObject::invokeMethod(this, [this]() {
                    emit playingChanged();
                }, Qt::QueuedConnection);
            }
        }, Qt::QueuedConnection);
    }
}

void HikvisionArchivePlayer::stop()
{
    if (Context::isDemoMode()) {
        m_currentSpeedMultiplier.store(1);
        m_demoActive = false;
        if (m_demoPlayTimer) m_demoPlayTimer->stop();
        m_isPlaying.store(false);
        if (m_fps.exchange(0) != 0) {
            emit fpsChanged();
        }
        emit playingChanged();
        return;
    }
    qDebug() << "[HikArchive] stop() called from QML!";
    m_scrubber.end();
    if (m_stalePictureTimer) {
        m_stalePictureTimer->stop();
    }
    ++m_loginGeneration;
    setSdkLoginFailed(false);
    m_currentSpeedMultiplier.store(1);
    QMetaObject::invokeMethod(m_worker, [this]() {
        cleanupPlayback();
    }, Qt::QueuedConnection);
}

void HikvisionArchivePlayer::setVolume(double volume)
{
    if (volume < 0.0) volume = 0.0;
    if (volume > 1.0) volume = 1.0;

    if (qFuzzyCompare(m_volume, volume)) return;

    m_volume = volume;
    emit volumeChanged();

    std::lock_guard<std::mutex> lock(m_audioMutex);
    if (m_audioOutput) {
        m_audioOutput->setVolume(m_muted ? 0.0 : m_volume);
    }
}

void HikvisionArchivePlayer::setMuted(bool muted)
{
    if (m_muted == muted) return;

    m_muted = muted;
    emit mutedChanged();

    std::lock_guard<std::mutex> lock(m_audioMutex);
    if (m_audioOutput) {
        m_audioOutput->setVolume(m_muted ? 0.0 : m_volume);
    }
}

bool HikvisionArchivePlayer::hasActiveStream() const
{
    return m_demoActive || (m_lPlayHandle >= 0);
}

bool HikvisionArchivePlayer::hasReceivedFrames() const
{
    std::lock_guard<std::mutex> lock(m_imageMutex);
    return !m_currentImage.isNull();
}


static std::atomic<int> s_dataCallbackCount{0};
static std::atomic<int> s_decCallbackCount{0};

void HikvisionArchivePlayer::PlayDataCallBack(LONG lPlayHandle, DWORD dwDataType, BYTE *pBuffer, DWORD dwBufSize, void *pUser)
{
    g_networkBytesAccumulator.fetch_add(dwBufSize, std::memory_order_relaxed);

    HikvisionArchivePlayer* player = nullptr;
    {
        std::lock_guard<std::mutex> lock(s_activePlayersMutex);
        if (s_activePlayers.find(static_cast<HikvisionArchivePlayer*>(pUser)) != s_activePlayers.end()) {
            player = static_cast<HikvisionArchivePlayer*>(pUser);
        }
    }

    if (!player) {
        return;
    }

    LONG activeHandle = -1;
    LONG activePort = -1;
    bool sysHeadReceived = false;
    bool isPlaying = false;
    uint64_t activeSessionId = 0;

    {
        std::lock_guard<std::mutex> lock(player->m_stateMutex);
        activeHandle = player->m_lPlayHandle.load();
        activePort = player->m_nPort.load();
        sysHeadReceived = player->m_sysHeadReceived.load();
        isPlaying = player->m_isPlaying.load();
        activeSessionId = player->m_playbackSessionId.load();
    }

    if (lPlayHandle != activeHandle || activeHandle < 0) {
        // Discard late data from a previously stopped session to prevent stream/decoder corruption
        return;
    }

    int count = ++s_dataCallbackCount;
    if (count <= 5 || count % 100 == 0) {
        qDebug() << "[HikArchive] PlayDataCallBack #" << count
                 << "type=" << dwDataType << "size=" << dwBufSize
                 << "port=" << activePort;
    }

    if (dwDataType == NET_DVR_SYSHEAD) {
        if (player->m_playbackSessionId.load() != activeSessionId) {
            return;
        }
        if (sysHeadReceived) {
            return; // repeated after moving in place; the decoder is already open
        }
        {
            std::lock_guard<std::mutex> lock(player->m_stateMutex);
            player->m_sysHeadReceived = true;
        }
        qDebug() << "[HikArchive] Got SYSHEAD (stream header), size=" << dwBufSize;

        if (activePort < 0) {
            qWarning() << "[HikArchive] SYSHEAD received but activePort is invalid!";
            return;
        }

        if (!PlayM4_OpenStream(activePort, pBuffer, dwBufSize, 4 * 1024 * 1024)) {
            DWORD playErr = PlayM4_GetLastError(activePort);
            qWarning() << "[HikArchive] PlayM4_OpenStream FAILED. PlayM4 error:" << playErr;
            return;
        }
        qDebug() << "[HikArchive] PlayM4_OpenStream OK";

        {
            QByteArray key;
            {
                std::lock_guard<std::mutex> lock(player->m_stateMutex);
                key = player->m_sessionStreamKey;
            }
            applyStreamKey(activePort, key);
        }

        if (!PlayM4_SetDisplayBuf(activePort, 15)) {
            qWarning() << "[HikArchive] PlayM4_SetDisplayBuf FAILED. PlayM4 error:" << PlayM4_GetLastError(activePort);
        } else {
            qDebug() << "[HikArchive] PlayM4_SetDisplayBuf (15 frames) OK";
        }
        
        // Register this instance in port map
        {
            std::lock_guard<std::mutex> lock(s_portMapMutex);
            s_portMap[activePort] = player;
        }

        if (!PlayM4_SetDecCallBack(activePort, DecCallBack)) {
            DWORD playErr = PlayM4_GetLastError(activePort);
            qWarning() << "[HikArchive] PlayM4_SetDecCallBack FAILED. PlayM4 error:" << playErr;
        } else {
            qDebug() << "[HikArchive] PlayM4_SetDecCallBack OK";
        }
        
        if (!PlayM4_Play(activePort, 0)) {
            DWORD playErr = PlayM4_GetLastError(activePort);
            qWarning() << "[HikArchive] PlayM4_Play FAILED. PlayM4 error:" << playErr;
        } else {
            qDebug() << "[HikArchive] PlayM4_Play OK - decoder started!";

            // Restore playback speed if it's not 1x
            const int targetSpeed = player->m_currentSpeedMultiplier.load();
            if (targetSpeed != 1 && !player->m_isLive.load()) {
                qDebug() << "[HikArchive] Restoring playback speed to:" << targetSpeed;
                player->setPlaybackSpeed(targetSpeed);
            }
            
            // Try to set separate audio callback first (may fail on Linux with Error 16)
            bool audioCallbackRegistered = PlayM4_SetAudioCallBack(activePort, AudioCallBack, reinterpret_cast<long>(player));
            
            // Always start sound to enable audio decoding within PlayM4
            bool soundStarted = PlayM4_PlaySound(activePort);
            if (!soundStarted) {
                qDebug() << "[HikArchive] PlayM4_PlaySound failed, trying PlayM4_PlaySoundShare...";
                soundStarted = PlayM4_PlaySoundShare(activePort);
            }

            if (soundStarted) {
                qDebug() << "[HikArchive] Sound playback successfully started on port" << activePort;
                player->m_soundPlaying = true;
                // UNCONDITIONALLY mute direct SDK ALSA sound rendering to prevent ALSA/PulseAudio lockups
                PlayM4_SetVolume(activePort, 0);
            } else {
                qWarning() << "[HikArchive] Failed to start sound playback! Error:" << PlayM4_GetLastError(activePort);
                player->m_soundPlaying = false;
            }

            if (audioCallbackRegistered) {
                qDebug() << "[HikArchive] PlayM4_SetAudioCallBack registered OK on port" << activePort;
            } else {
                qDebug() << "[HikArchive] PlayM4_SetAudioCallBack failed with error" << PlayM4_GetLastError(activePort)
                         << "- audio will be intercepted and decoded via DecCallBack instead.";
            }
        }
    } else if (dwDataType == NET_DVR_STREAMDATA) {
        if (!sysHeadReceived) {
            return; // Ignore late data from a previous stopped playback session
        }
        if (activePort < 0) {
            return;
        }
        int retryCount = 0;
        while (!PlayM4_InputData(activePort, pBuffer, dwBufSize)) {
            LONG currentHandle = -1;
            LONG currentPort = -1;
            bool currentIsPlaying = false;
            uint64_t currentSessionId = 0;
            {
                std::lock_guard<std::mutex> lock(player->m_stateMutex);
                currentHandle = player->m_lPlayHandle.load();
                currentPort = player->m_nPort.load();
                currentIsPlaying = player->m_isPlaying.load();
                currentSessionId = player->m_playbackSessionId.load();
            }
            if (currentHandle != activeHandle || currentPort != activePort || !currentIsPlaying || currentSessionId != activeSessionId) {
                break;
            }
            DWORD playErr = PlayM4_GetLastError(activePort);
            if (playErr == 11) { // PLAYM4_BUF_OVER
                std::this_thread::sleep_for(std::chrono::milliseconds(5));
                retryCount++;
                if (retryCount % 200 == 0) {
                    qDebug() << "[HikArchive] PlayM4_InputData buffer full, retrying..." << retryCount;
                }
                continue;
            }
            if (count <= 5 || count % 500 == 0) {
                qDebug() << "[HikArchive] PlayM4_InputData failed at #" << count << "PlayM4 error:" << playErr << "Retries:" << retryCount;
            }
            break;
        }
    } else {
        qDebug() << "[HikArchive] PlayDataCallBack unknown type:" << dwDataType;
    }
}

// In Linux 64-bit GCC, 'long' is 64-bit, but Hikvision SDK was compiled with 32-bit fields!
// We must read it as an array of 32-bit ints.
struct FRAME_INFO_32 {
    int32_t nWidth;
    int32_t nHeight;
    int32_t nStamp;
    int32_t nType;
    int32_t nFrameRate;
    uint32_t dwFrameNum;
};

void HikvisionArchivePlayer::DecCallBack(long nPort, char *pBuf, long nSize, FRAME_INFO *pFrameInfo, long nReserved1, long nReserved2)
{
    Q_UNUSED(nReserved1);
    Q_UNUSED(nReserved2);

    HikvisionArchivePlayer* player = nullptr;
    {
        std::lock_guard<std::mutex> lock(s_portMapMutex);
        auto it = s_portMap.find(nPort);
        if (it != s_portMap.end()) {
            player = it->second;
        }
    }

    if (player) {
        std::lock_guard<std::mutex> lock(s_activePlayersMutex);
        if (s_activePlayers.find(player) == s_activePlayers.end()) {
            player = nullptr;
        }
    }

    if (!player || !pFrameInfo) return;

    FRAME_INFO_32* info = reinterpret_cast<FRAME_INFO_32*>(pFrameInfo);

    int count = ++s_decCallbackCount;
    if (count <= 3 || count % 100 == 0) {
        qDebug() << "[HikArchive] DecCallBack #" << count
                 << "type=" << info->nType
                 << "size=" << nSize
                 << "w=" << info->nWidth
                 << "h=" << info->nHeight;
    }

    uint64_t activeSessionId = player->m_playbackSessionId.load();

    if (info->nType == T_YV12) {

        int width = info->nWidth;
        int height = info->nHeight;

        if (!pBuf || width <= 0 || height <= 0 || width > kMaxFrameDimension || height > kMaxFrameDimension ||
            (width & 1) != 0 || (height & 1) != 0) {
            qWarning() << "[HikArchive] DecCallBack: invalid frame dimensions w=" << width << "h=" << height << "size=" << nSize;
            return;
        }

        const uint64_t expectedYv12Size = static_cast<uint64_t>(width) * static_cast<uint64_t>(height) * 3ULL / 2ULL;
        if (nSize <= 0 || static_cast<uint64_t>(nSize) < expectedYv12Size) {
            qWarning() << "[HikArchive] DecCallBack: invalid frame buffer size w=" << width << "h=" << height
                       << "size=" << nSize << "expected>=" << expectedYv12Size;
            return;
        }

        if (player->m_pendingTasks.load() + player->m_guiPendingTasks.load() >= 5) {
            // Drop frame to prevent thread pools/queues from filling up
            return;
        }
        
        std::shared_ptr<FrameBuffer> fb = player->getOrCreateFrameBuffer(width, height);
        if (!fb || fb->yv12Data.size() < expectedYv12Size) return;

        // Copy strictly the packed YV12 plane bytes (never copy extra SDK trailing padding nSize > expectedYv12Size)
        std::memcpy(fb->yv12Data.data(), pBuf, static_cast<size_t>(expectedYv12Size));

        player->m_pendingTasks++;

        auto* task = new YV12ToRGBTask(player, fb, activeSessionId, static_cast<LONG>(nPort));
        QThreadPool::globalInstance()->start(task);
    }
    else if (player->m_scrubber.busy()) {
        return; // no sound while the timeline is dragged
    }
    else if (info->nType == T_AUDIO16) {
        if (nSize <= 0 || nSize > 1024 * 1024) {
            return; // Safety guard against invalid/corrupt audio frames
        }
        if (player->m_guiPendingTasks.load() >= 15) {
            return; // Drop audio frames if GUI is frozen to prevent memory expansion
        }

        const int sampleRate = hikvisionDetectPcmSampleRate(nSize, info->nStamp, 0, player->m_lastAudioStamp);
        if (sampleRate <= 0) {
            return; // Ignore unrecognized or highly jittery/unstable rates
        }

        QByteArray rawData(pBuf, nSize);
        QPointer<HikvisionArchivePlayer> pPlayer = player;
        QMetaObject::invokeMethod(player, [pPlayer, rawData, sampleRate, activeSessionId]() {
            if (!pPlayer) return;
            if (pPlayer->m_playbackSessionId.load() != activeSessionId) return;

            pPlayer->initAudioOutput(sampleRate, 1, activeSessionId);

            std::lock_guard<std::mutex> lock(pPlayer->m_audioMutex);
            if (pPlayer->m_audioOutputDevice && !pPlayer->m_muted) {
                int outRate = pPlayer->m_audioFormat.sampleRate();
                int outChannels = pPlayer->m_audioFormat.channelCount();

                QByteArray resampled = resampleAudio(rawData.constData(), rawData.size(), sampleRate, outRate, outChannels);
                if (!resampled.isEmpty()) {
                    pPlayer->m_audioOutputDevice->write(resampled);
                }
            }
        }, Qt::QueuedConnection);
    }
    else if (info->nType == T_AUDIO8) {
        if (nSize <= 0 || nSize > 1024 * 1024) {
            return; // Safety guard against invalid/corrupt audio frames
        }
        if (player->m_guiPendingTasks.load() >= 15) {
            return; // Drop audio frames if GUI is frozen to prevent memory expansion
        }

        int sampleRate = 0;
        // 1. Instantly determine rate based on frame size (extremely robust, immune to network jitter)
        if (nSize == 320 || nSize == 160) {
            sampleRate = 8000;
        } else if (nSize == 1024 || nSize == 512) {
            sampleRate = 16000;
        } else {
            // 2. Fallback to dynamic stamp calculation
            long nStamp = info->nStamp;
            long lastStamp = player->m_lastAudioStamp.exchange(nStamp);
            if (lastStamp > 0 && nStamp > lastStamp) {
                long deltaStamp = nStamp - lastStamp;
                if (deltaStamp > 0 && deltaStamp < 200) {
                    double dynamicRate = static_cast<double>(nSize) * 1000.0 / deltaStamp;
                    if (dynamicRate > 7000 && dynamicRate < 9000) {
                        sampleRate = 8000;
                    } else if (dynamicRate > 10000 && dynamicRate < 12000) {
                        sampleRate = 11025;
                    } else if (dynamicRate > 14000 && dynamicRate < 18000) {
                        sampleRate = 16000;
                    } else if (dynamicRate > 20000 && dynamicRate < 24000) {
                        sampleRate = 22050;
                    } else if (dynamicRate > 28000 && dynamicRate < 36000) {
                        sampleRate = 32000;
                    } else if (dynamicRate > 40000 && dynamicRate < 46000) {
                        sampleRate = 44100;
                    } else if (dynamicRate > 46000 && dynamicRate < 50000) {
                        sampleRate = 48000;
                    }
                }
            }
        }

        if (sampleRate <= 0) {
            return; // Ignore unrecognized or highly jittery/unstable rates
        }

        QByteArray rawData;
        rawData.resize(nSize * 2);
        int16_t* dst = reinterpret_cast<int16_t*>(rawData.data());
        const uint8_t* src = reinterpret_cast<const uint8_t*>(pBuf);
        for (int i = 0; i < nSize; ++i) {
            dst[i] = static_cast<int16_t>((static_cast<int>(src[i]) - 128) * 256);
        }

        QPointer<HikvisionArchivePlayer> pPlayer = player;
        QMetaObject::invokeMethod(player, [pPlayer, rawData, sampleRate, activeSessionId]() {
            if (!pPlayer) return;
            if (pPlayer->m_playbackSessionId.load() != activeSessionId) return;

            pPlayer->initAudioOutput(sampleRate, 1, activeSessionId);

            std::lock_guard<std::mutex> lock(pPlayer->m_audioMutex);
            if (pPlayer->m_audioOutputDevice && !pPlayer->m_muted) {
                int outRate = pPlayer->m_audioFormat.sampleRate();
                int outChannels = pPlayer->m_audioFormat.channelCount();

                QByteArray resampled = resampleAudio(rawData.constData(), rawData.size(), sampleRate, outRate, outChannels);
                if (!resampled.isEmpty()) {
                    pPlayer->m_audioOutputDevice->write(resampled);
                }
            }
        }, Qt::QueuedConnection);
    }
}

std::shared_ptr<HikvisionArchivePlayer::FrameBuffer> HikvisionArchivePlayer::getOrCreateFrameBuffer(int width, int height)
{
    if (width <= 0 || height <= 0 || width > kMaxFrameDimension || height > kMaxFrameDimension ||
        (width & 1) != 0 || (height & 1) != 0) {
        return nullptr;
    }

    const uint64_t yPlaneBytes = static_cast<uint64_t>(width) * static_cast<uint64_t>(height);
    const size_t yv12Size = static_cast<size_t>(yPlaneBytes * 3ULL / 2ULL);
    const size_t rgbSize = static_cast<size_t>(yPlaneBytes * 4ULL);

    try {
        std::lock_guard<std::mutex> lock(m_poolMutex);
        for (auto& fb : m_frameBufferPool) {
            if (!fb->inUse.load()) {
                if (fb->yv12Data.size() < yv12Size) {
                    fb->yv12Data.resize(yv12Size);
                }
                if (fb->rgbData.size() < rgbSize) {
                    fb->rgbData.resize(rgbSize);
                }
                fb->width = width;
                fb->height = height;
                fb->inUse = true;
                return fb;
            }
        }
        auto fb = std::make_shared<FrameBuffer>();
        fb->yv12Data.resize(yv12Size);
        fb->rgbData.resize(rgbSize);
        fb->width = width;
        fb->height = height;
        fb->inUse = true;
        m_frameBufferPool.push_back(fb);
        return fb;
    } catch (const std::bad_alloc &) {
        qWarning() << "[HikArchive] Failed to allocate frame buffer for" << width << "x" << height;
        return nullptr;
    }
}

void HikvisionArchivePlayer::updateImage(const QImage &img)
{
    bool sizeChanged = false;
    {
        std::lock_guard<std::mutex> lock(m_imageMutex);
        if (m_currentImage.size() != img.size()) {
            sizeChanged = true;
        }
        m_currentImage = img;
        m_previewImage = QImage();
    }
    if (m_stalePictureTimer) {
        m_stalePictureTimer->stop();
    }
    if (sizeChanged) {
        emit videoSizeChanged();
    }

    // Compute display FPS on the GUI thread
    m_fpsCounter++;
    qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
    if (m_lastFpsTime == 0) {
        m_lastFpsTime = nowMs;
    }
    qint64 elapsedMs = nowMs - m_lastFpsTime;
    if (elapsedMs >= 1000) {
        int calculatedFps = qRound(m_fpsCounter * 1000.0 / elapsedMs);
        if (m_fps.load() != calculatedFps) {
            m_fps.store(calculatedFps);
            emit fpsChanged();
        }
        m_fpsCounter = 0;
        m_lastFpsTime = nowMs;
    }

    update();
}

void HikvisionArchivePlayer::paint(QPainter *painter)
{
    std::lock_guard<std::mutex> lock(m_imageMutex);
    painter->fillRect(boundingRect(), Qt::black);
    const QImage &picture = m_previewImage.isNull() ? m_currentImage : m_previewImage;
    if (!picture.isNull()) {
        QRectF rect = boundingRect();
        QSizeF imgSize = picture.size();
        const int fill = m_fillMode.load();
        const Qt::AspectRatioMode aspectMode = fill == FillCrop ? Qt::KeepAspectRatioByExpanding
                                             : fill == FillStretch ? Qt::IgnoreAspectRatio
                                             : Qt::KeepAspectRatio;
        QSizeF scaledSize = imgSize.scaled(rect.size(), aspectMode);
        QRectF targetRect(
            rect.center().x() - scaledSize.width() / 2.0,
            rect.center().y() - scaledSize.height() / 2.0,
            scaledSize.width(),
            scaledSize.height()
        );
        painter->save();
        painter->setClipRect(rect); // "fill" overflows the item; crop it to the tile
        painter->drawImage(targetRect, picture);
        painter->restore();
    } else {
        QString msg = m_playerStatusMessage;
        if (msg.isEmpty()) {
            msg = m_isLive.load() ? tr("LNG_01211") : tr("LNG_01212");
        }

        bool isError = m_playerStatusIsError || m_sdkLoginFailed || msg.contains("Brak", Qt::CaseInsensitive);
        QColor themeColor = isError ? QColor("#e74c3c") : QColor("#00f5d4");
        QString themeIcon = isError ? "\u26A0" : "\u21BB";

        painter->setRenderHint(QPainter::Antialiasing);

        QFont font = painter->font();
        font.setBold(true);
        font.setPixelSize(14);
        
        QFont iconFont = font;
        iconFont.setBold(false);
        iconFont.setPixelSize(18);

        QFontMetrics fm(font);
        QFontMetrics fmIcon(iconFont);
        
        int iconWidth = fmIcon.horizontalAdvance(themeIcon);
        int spacing = 8;
        int paddingX = 15;
        int paddingY = 10;

        QRectF rect = boundingRect();
        int maxBoxWidth = qMax(140, static_cast<int>(rect.width()) - 24);
        int maxTextWidth = qMax(60, maxBoxWidth - paddingX * 2 - iconWidth - spacing);

        QRect textBound = fm.boundingRect(QRect(0, 0, maxTextWidth, 1000), Qt::AlignLeft | Qt::AlignVCenter | Qt::TextWordWrap, msg);
        int textWidth = qMin(maxTextWidth, textBound.width() + 2);
        int textHeight = qMax(fm.height(), textBound.height());

        int boxWidth = qMin(maxBoxWidth, paddingX * 2 + iconWidth + spacing + textWidth);
        int boxHeight = qMax(textHeight, fmIcon.height()) + paddingY * 2;
        
        QRectF boxRect(rect.center().x() - boxWidth / 2.0, rect.center().y() - boxHeight / 2.0, boxWidth, boxHeight);
        
        painter->setBrush(QColor(0, 0, 0, 204)); // #cc000000
        painter->setPen(QPen(themeColor, 1));
        painter->drawRoundedRect(boxRect, 8, 8);
        
        painter->setPen(themeColor);
        
        QRectF iconRect(boxRect.x() + paddingX, boxRect.y(), iconWidth, boxHeight);
        painter->setFont(iconFont);
        painter->drawText(iconRect, Qt::AlignVCenter | Qt::AlignLeft, themeIcon);
        
        QRectF textRect(iconRect.right() + spacing, boxRect.y() + paddingY, textWidth, boxHeight - paddingY * 2);
        painter->setFont(font);
        painter->drawText(textRect, Qt::AlignVCenter | Qt::AlignLeft | Qt::TextWordWrap, msg);
    }
}

int HikvisionArchivePlayer::videoWidth() const
{
    std::lock_guard<std::mutex> lock(m_imageMutex);
    return m_currentImage.width();
}

int HikvisionArchivePlayer::videoHeight() const
{
    std::lock_guard<std::mutex> lock(m_imageMutex);
    return m_currentImage.height();
}

bool HikvisionArchivePlayer::saveCurrentFrame(const QString &path) const
{
    std::lock_guard<std::mutex> lock(m_imageMutex);
    if (m_currentImage.isNull()) {
        return false;
    }
    return m_currentImage.save(path, "JPG", 98);
}

void HikvisionArchivePlayer::initAudioOutput(int sampleRate, int channels, uint64_t sessionId)
{
    if (QThread::currentThread() != qApp->thread()) {
        QMetaObject::invokeMethod(this, [this, sampleRate, channels, sessionId]() {
            this->initAudioOutput(sampleRate, channels, sessionId);
        }, Qt::QueuedConnection);
        return;
    }

    if (m_playbackSessionId.load() != sessionId) {
        return;
    }

    // Sanity checks: reject invalid audio parameters from corrupted cameras to prevent crashes
    if (sampleRate < 4000 || sampleRate > 192000 || channels <= 0 || channels > 8) {
        qWarning() << "[HikArchive] initAudioOutput: Rejected unsupported audio parameters, sampleRate=" 
                   << sampleRate << "channels=" << channels;
        return;
    }

    if (sampleRate == m_lastProposedSampleRate) {
        m_sampleRateConsecutiveCount++;
    } else {
        m_lastProposedSampleRate = sampleRate;
        m_sampleRateConsecutiveCount = 1;
    }

    if (m_sampleRateConsecutiveCount < 5) {
        return; // Wait for stable rate estimate
    }

    std::lock_guard<std::mutex> lock(m_audioMutex);
    if (m_audioOutput) {
        if (m_audioFormat.sampleRate() == sampleRate && m_audioFormat.channelCount() == channels) {
            return;
        }

        // Rate/Channels changed!
        qint64 now = QDateTime::currentMSecsSinceEpoch();
        if (now - m_lastAudioInitTime < 2000) {
            // Avoid rapid recreation thrashing to prevent PulseAudio/ALSA crashes
            return;
        }

        m_audioOutput->stop();
        m_audioOutput->deleteLater();
        m_audioOutput = nullptr;
        m_audioOutputDevice = nullptr;
    }

    m_lastAudioInitTime = QDateTime::currentMSecsSinceEpoch();

    m_audioFormat.setSampleRate(sampleRate);
    m_audioFormat.setChannelCount(channels);
    m_audioFormat.setSampleSize(16);
    m_audioFormat.setCodec("audio/pcm");
    m_audioFormat.setByteOrder(QAudioFormat::LittleEndian);
    m_audioFormat.setSampleType(QAudioFormat::SignedInt);

    QAudioDeviceInfo defaultDeviceInfo = QAudioDeviceInfo::defaultOutputDevice();
    if (defaultDeviceInfo.isNull()) {
        qWarning() << "[HikArchive] No default audio output device found! Audio will be muted.";
        return;
    }

    qDebug() << "[HikArchive] Default audio device:" << defaultDeviceInfo.deviceName();
    if (!defaultDeviceInfo.isFormatSupported(m_audioFormat)) {
        qWarning() << "[HikArchive] Requested audio format not supported, using nearest format.";
        m_audioFormat = defaultDeviceInfo.nearestFormat(m_audioFormat);
        qDebug() << "[HikArchive] Nearest format chosen: sampleRate=" << m_audioFormat.sampleRate()
                 << "channels=" << m_audioFormat.channelCount()
                 << "sampleSize=" << m_audioFormat.sampleSize()
                 << "codec=" << m_audioFormat.codec();
    }

    m_audioOutput = new QAudioOutput(defaultDeviceInfo, m_audioFormat, nullptr);
    m_audioOutput->setBufferSize(64000); // 64KB buffer to handle network jitter
    m_audioOutput->setVolume(m_muted ? 0.0 : m_volume);

    connect(m_audioOutput, &QAudioOutput::stateChanged, this, [this](QAudio::State state) {
        if (m_audioOutput) {
            qDebug() << "[HikArchive] QAudioOutput state changed to:" << state << "Error:" << m_audioOutput->error();
        }
    });

    m_audioOutputDevice = m_audioOutput->start();
    if (!m_audioOutputDevice) {
        if (m_audioOutput) {
            qWarning() << "[HikArchive] Failed to start QAudioOutput! Error:" << m_audioOutput->error();
        }
    } else {
        qDebug() << "[HikArchive] QAudioOutput started successfully with state:" << m_audioOutput->state()
                 << "bufferSize=" << m_audioOutput->bufferSize();
    }
}

void HikvisionArchivePlayer::AudioCallBack(long nPort, char * pAudioBuf, long nSize, long nStamp, long nType, long nUser)
{
    Q_UNUSED(nPort); Q_UNUSED(nStamp);
    HikvisionArchivePlayer* player = reinterpret_cast<HikvisionArchivePlayer*>(nUser);
    if (!player) return;

    {
        std::lock_guard<std::mutex> lock(s_activePlayersMutex);
        if (s_activePlayers.find(player) == s_activePlayers.end()) return;
    }

    if (player->m_nPort.load() != nPort || player->m_scrubber.busy()) return;

    // G.722.1 (0x7001) uses 16000Hz, other codecs typically use 8000Hz (G.711, G.726, etc)
    int sampleRate = (nType == 0x7001) ? 16000 : 8000;
    uint64_t activeSessionId = player->m_playbackSessionId.load();

    QByteArray rawData(pAudioBuf, nSize);
    QPointer<HikvisionArchivePlayer> pPlayer = player;

    QMetaObject::invokeMethod(player, [pPlayer, rawData, sampleRate, activeSessionId]() {
        if (!pPlayer) return;
        if (pPlayer->m_playbackSessionId.load() != activeSessionId) return;

        pPlayer->initAudioOutput(sampleRate, 1, activeSessionId);

        std::lock_guard<std::mutex> lock(pPlayer->m_audioMutex);
        if (pPlayer->m_audioOutputDevice && !pPlayer->m_muted) {
            int outRate = pPlayer->m_audioFormat.sampleRate();
            int outChannels = pPlayer->m_audioFormat.channelCount();

            QByteArray resampled = resampleAudio(rawData.constData(), rawData.size(), sampleRate, outRate, outChannels);
            if (!resampled.isEmpty()) {
                pPlayer->m_audioOutputDevice->write(resampled);
            }
        }
    }, Qt::QueuedConnection);
}


