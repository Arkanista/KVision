#include "thumbnailprovider.h"

extern "C" {
#include <libavformat/avformat.h>
#include <libavcodec/avcodec.h>
#include <libavutil/imgutils.h>
#include <libavutil/time.h>
#include <libswscale/swscale.h>
}

#include <QDebug>
#include <QPainter>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QRegularExpression>
#include <QSettings>
#include <QUrl>
#include "hcnetsdk_compat.h"
#include "hikvisionmanager.h"
#include "hikvisionsdkopenssl.h"
#include "hikvisionsdkutils.h"
#include "context.h"
#include "config.h"
#include "demomode.h"
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <cstring>
#include <mutex>
#include <thread>
#include <unordered_map>
#include <vector>

static constexpr int THUMBNAIL_WIDTH = 160;
static constexpr int THUMBNAIL_HEIGHT = 90;
static constexpr int FETCH_TIMEOUT_US = 5000000; // 5 seconds
static constexpr int THUMB_MAX_FRAME_DIM = 16384;
static constexpr int THUMB_T_YV12 = 3;

namespace {

struct ThumbSdkCtx {
    QByteArray keyBytes;
    std::atomic<LONG> playPort{-1};
    std::atomic<bool> done{false};
    std::mutex mtx;
    std::condition_variable cv;
    QImage image;
};

std::mutex s_thumbPortMutex;
std::unordered_map<LONG, ThumbSdkCtx*> s_thumbPortMap;

static void thumbDecCb(long nPort, char *pBuf, long nSize, FRAME_INFO *pFrameInfo, long, long)
{
    if (!pBuf || !pFrameInfo || pFrameInfo->nType != THUMB_T_YV12) {
        return;
    }

    ThumbSdkCtx *ctx = nullptr;
    {
        std::lock_guard<std::mutex> lock(s_thumbPortMutex);
        auto it = s_thumbPortMap.find(static_cast<LONG>(nPort));
        if (it == s_thumbPortMap.end()) {
            return;
        }
        ctx = it->second;
    }

    if (!ctx || ctx->done.load()) {
        return;
    }

    const int width = static_cast<int>(pFrameInfo->nWidth);
    const int height = static_cast<int>(pFrameInfo->nHeight);
    if (width <= 0 || height <= 0 || width > THUMB_MAX_FRAME_DIM || height > THUMB_MAX_FRAME_DIM ||
        (width & 1) != 0 || (height & 1) != 0) {
        return;
    }

    const qint64 yPlaneBytes = static_cast<qint64>(width) * static_cast<qint64>(height);
    const qint64 expectedYv12Size = yPlaneBytes * 3LL / 2LL;
    if (static_cast<qint64>(nSize) < expectedYv12Size) {
        return;
    }

    if (ctx->done.exchange(true)) {
        return;
    }

    const uint8_t *yPlane = reinterpret_cast<const uint8_t*>(pBuf);
    const uint8_t *vPlane = yPlane + static_cast<size_t>(yPlaneBytes);
    const uint8_t *uPlane = vPlane + static_cast<size_t>(yPlaneBytes / 4LL);

    const uint8_t *srcData[4] = { yPlane, uPlane, vPlane, nullptr };
    int srcLinesize[4] = { width, width / 2, width / 2, 0 };

    uint8_t *rgbData[4] = { nullptr, nullptr, nullptr, nullptr };
    int rgbLinesize[4] = { 0, 0, 0, 0 };
    QImage result;

    if (av_image_alloc(rgbData, rgbLinesize, THUMBNAIL_WIDTH, THUMBNAIL_HEIGHT, AV_PIX_FMT_RGB32, 32) >= 0) {
        SwsContext *swsCtx = sws_getContext(
            width, height, AV_PIX_FMT_YUV420P,
            THUMBNAIL_WIDTH, THUMBNAIL_HEIGHT, AV_PIX_FMT_RGB32,
            SWS_BILINEAR, nullptr, nullptr, nullptr);
        if (swsCtx) {
            sws_scale(swsCtx, srcData, srcLinesize, 0, height, rgbData, rgbLinesize);
            QImage tmp(rgbData[0], THUMBNAIL_WIDTH, THUMBNAIL_HEIGHT, rgbLinesize[0], QImage::Format_RGB32);
            result = tmp.copy();
            sws_freeContext(swsCtx);
        }
        av_freep(&rgbData[0]);
    }

    {
        std::lock_guard<std::mutex> lock(ctx->mtx);
        ctx->image = result;
    }
    ctx->cv.notify_all();
}

static void CALLBACK thumbRealDataCb(LONG /*lPlayHandle*/, DWORD dwDataType, BYTE *pBuffer, DWORD dwBufSize, void *pUser)
{
    auto *ctx = static_cast<ThumbSdkCtx*>(pUser);
    if (!ctx || ctx->done.load() || !pBuffer || dwBufSize == 0) {
        return;
    }

    if (dwDataType == NET_DVR_SYSHEAD) {
        if (ctx->playPort.load() >= 0) {
            return;
        }
        LONG port = -1;
        if (!PlayM4_GetPort(&port)) {
            return;
        }
        if (!PlayM4_SetStreamOpenMode(port, STREAME_REALTIME)) {
            PlayM4_FreePort(port);
            return;
        }
        if (!PlayM4_OpenStream(port, pBuffer, dwBufSize, 1024 * 1024)) {
            PlayM4_FreePort(port);
            return;
        }
        hikvisionApplyStreamKey(port, ctx->keyBytes, "[ThumbnailFetchSdk]");
        {
            std::lock_guard<std::mutex> lock(s_thumbPortMutex);
            s_thumbPortMap[port] = ctx;
        }
        ctx->playPort.store(port);
        PlayM4_SetDecCallBack(port, thumbDecCb);
        if (!PlayM4_Play(port, 0)) {
            std::lock_guard<std::mutex> lock(s_thumbPortMutex);
            s_thumbPortMap.erase(port);
            ctx->playPort.store(-1);
            PlayM4_SetDecCallBack(port, nullptr);
            PlayM4_CloseStream(port);
            PlayM4_FreePort(port);
        }
    } else if (dwDataType == NET_DVR_STREAMDATA) {
        LONG port = ctx->playPort.load();
        if (port >= 0 && !ctx->done.load()) {
            PlayM4_InputData(port, pBuffer, dwBufSize);
        }
    }
}

} // namespace

// --------------- ThumbnailFetchWorker ---------------

ThumbnailFetchWorker::ThumbnailFetchWorker(QObject *parent)
    : QObject(parent)
{
}

ThumbnailFetchWorker::~ThumbnailFetchWorker()
{
    releaseCachedSdkSession();
}

void ThumbnailFetchWorker::releaseCachedSdkSession()
{
    if (m_cachedUserId >= 0) {
        const LONG uid = static_cast<LONG>(m_cachedUserId);
        const QString ip = m_cachedIp;
        m_cachedUserId = -1;
        m_cachedIp.clear();
        m_cachedUser.clear();
        m_cachedPass.clear();
        m_cachedPort = 8000;
        if (HikvisionManager::instance()) {
            HikvisionManager::instance()->logoutShared(ip, uid);
        } else {
            NET_DVR_Logout(uid);
        }
    }
}

void ThumbnailFetchWorker::fetchFrameSdk(const QString &ip, int port, const QString &username, const QString &password,
                                         const QString &streamKey, int channelId, const QString &cacheKey, int timeoutMs)
{
    if (QThread::currentThread()->isInterruptionRequested()) {
        emit fetchFailed(cacheKey);
        return;
    }

    hikvisionEnsureSdkInitialized();

    const bool sameSession = (m_cachedUserId >= 0 &&
                              m_cachedIp == ip &&
                              m_cachedPort == port &&
                              m_cachedUser == username &&
                              m_cachedPass == password);

    if (!sameSession) {
        releaseCachedSdkSession();

        NET_DVR_DEVICEINFO_V40 devInfo;
        std::memset(&devInfo, 0, sizeof(devInfo));
        LONG uid = -1;
        if (HikvisionManager *mgr = HikvisionManager::instance()) {
            uid = mgr->loginShared(ip, port, username, password, devInfo);
        } else {
            NET_DVR_USER_LOGIN_INFO loginInfo;
            std::memset(&loginInfo, 0, sizeof(loginInfo));
            std::strncpy(loginInfo.sDeviceAddress, ip.toUtf8().constData(), sizeof(loginInfo.sDeviceAddress) - 1);
            loginInfo.wPort = static_cast<WORD>(port);
            std::strncpy(loginInfo.sUserName, username.toUtf8().constData(), sizeof(loginInfo.sUserName) - 1);
            std::strncpy(loginInfo.sPassword, password.toUtf8().constData(), sizeof(loginInfo.sPassword) - 1);
            loginInfo.bUseAsynLogin = 0;
            uid = NET_DVR_Login_V40(&loginInfo, &devInfo);
        }

        if (uid < 0) {
            qWarning() << "[ThumbnailFetchSdk] Login failed for" << cacheKey << "err:" << NET_DVR_GetLastError();
            emit fetchFailed(cacheKey);
            return;
        }

        m_cachedUserId = static_cast<qint64>(uid);
        m_cachedIp = ip;
        m_cachedPort = port;
        m_cachedUser = username;
        m_cachedPass = password;
        m_cachedIpChanNum = devInfo.struDeviceV30.byIPChanNum + devInfo.struDeviceV30.byHighDChanNum * 256;
        m_cachedChanNum = devInfo.struDeviceV30.byChanNum;
        m_cachedStartDChan = devInfo.struDeviceV30.byStartDChan > 0 ? devInfo.struDeviceV30.byStartDChan : 33;
        m_cachedStartChan = devInfo.struDeviceV30.byStartChan > 0 ? devInfo.struDeviceV30.byStartChan : 1;
    }

    const LONG userId = static_cast<LONG>(m_cachedUserId);
    const DWORD realChannel = static_cast<DWORD>(hikvisionComputeSdkChannel(channelId, m_cachedIpChanNum, m_cachedChanNum, m_cachedStartDChan, m_cachedStartChan));

    // Fast path: JPEG snapshot via SDK (works immediately if NVR returns an unencrypted JPEG)
    {
        NET_DVR_JPEGPARA jpegPara;
        std::memset(&jpegPara, 0, sizeof(jpegPara));
        jpegPara.wPicSize = 0xff;   // Auto (use current stream resolution)
        jpegPara.wPicQuality = 2;   // Average (fast & plenty sharp for 160x90)

        std::vector<char> jpegBuf(2 * 1024 * 1024);
        DWORD returnedSize = 0;
        if (NET_DVR_CaptureJPEGPicture_NEW(userId, static_cast<LONG>(realChannel), &jpegPara,
                                           jpegBuf.data(), static_cast<DWORD>(jpegBuf.size()), &returnedSize)
            && returnedSize > 128) {
            QImage img;
            if (img.loadFromData(reinterpret_cast<const uchar*>(jpegBuf.data()), static_cast<int>(returnedSize), "JPEG")
                && !img.isNull() && img.width() > 0 && img.height() > 0) {
                QImage scaled = img.scaled(THUMBNAIL_WIDTH, THUMBNAIL_HEIGHT,
                                           Qt::IgnoreAspectRatio, Qt::SmoothTransformation)
                                   .convertToFormat(QImage::Format_RGB32);
                qInfo() << "[ThumbnailFetchSdk] Captured JPEG thumbnail for" << cacheKey;
                emit frameFetched(cacheKey, scaled);
                return;
            }
        }
    }

    if (QThread::currentThread()->isInterruptionRequested()) {
        emit fetchFailed(cacheKey);
        return;
    }

    // Fallback path: short RealPlay + PlayM4 decryption (sub-stream first, then main stream)
    ThumbSdkCtx ctx;
    ctx.keyBytes = streamKey.toUtf8();

    NET_DVR_PREVIEWINFO previewInfo;
    std::memset(&previewInfo, 0, sizeof(previewInfo));
    previewInfo.lChannel = static_cast<LONG>(realChannel);
    previewInfo.dwStreamType = 1; // Sub-stream
    previewInfo.dwLinkMode = 0;   // TCP
    previewInfo.bBlocked = 1;
    previewInfo.hPlayWnd = 0;

    LONG realHandle = NET_DVR_RealPlay_V40(userId, &previewInfo, nullptr, nullptr);
    if (realHandle < 0) {
        previewInfo.dwStreamType = 0; // Main stream fallback
        realHandle = NET_DVR_RealPlay_V40(userId, &previewInfo, nullptr, nullptr);
    }
    if (realHandle < 0) {
        qWarning() << "[ThumbnailFetchSdk] RealPlay failed for" << cacheKey << "err:" << NET_DVR_GetLastError();
        emit fetchFailed(cacheKey);
        return;
    }

    NET_DVR_SetRealDataCallBackEx(realHandle, thumbRealDataCb, &ctx);

    const auto deadline = std::chrono::steady_clock::now() + std::chrono::milliseconds(qMax(1000, timeoutMs));
    while (!ctx.done.load() && !QThread::currentThread()->isInterruptionRequested()) {
        if (std::chrono::steady_clock::now() >= deadline) {
            break;
        }
        std::unique_lock<std::mutex> lock(ctx.mtx);
        ctx.cv.wait_for(lock, std::chrono::milliseconds(100), [&ctx]() { return ctx.done.load(); });
    }

    // Strict teardown BEFORE ctx leaves scope
    NET_DVR_StopRealPlay(realHandle);
    const LONG activePlayPort = ctx.playPort.exchange(-1);
    if (activePlayPort >= 0) {
        {
            std::lock_guard<std::mutex> lock(s_thumbPortMutex);
            s_thumbPortMap.erase(activePlayPort);
        }
        PlayM4_SetDecCallBack(activePlayPort, nullptr);
        PlayM4_Stop(activePlayPort);
        PlayM4_CloseStream(activePlayPort);
        PlayM4_FreePort(activePlayPort);
    }

    QImage result;
    {
        std::lock_guard<std::mutex> lock(ctx.mtx);
        result = ctx.image;
    }
    if (!result.isNull()) {
        qInfo() << "[ThumbnailFetchSdk] Decrypted SDK thumbnail for" << cacheKey;
        emit frameFetched(cacheKey, result);
    } else {
        qWarning() << "[ThumbnailFetchSdk] Timed out or failed to decrypt thumbnail for" << cacheKey;
        emit fetchFailed(cacheKey);
    }
}

static QImage decodeSingleRtspFrame(const QString &rtspUrl, const QString &cacheKey, int timeoutMs, QString &diagOut)
{
    AVFormatContext *fmtCtx = nullptr;
    AVCodecContext *codecCtx = nullptr;
    AVFrame *frame = nullptr;
    AVPacket *pkt = nullptr;
    SwsContext *swsCtx = nullptr;
    uint8_t *rgbData[4] = { nullptr, nullptr, nullptr, nullptr };
    int rgbLinesize[4] = { 0, 0, 0, 0 };

    auto cleanup = [&]() {
        if (rgbData[0]) av_freep(&rgbData[0]);
        if (pkt) av_packet_free(&pkt);
        if (frame) av_frame_free(&frame);
        if (swsCtx) sws_freeContext(swsCtx);
        if (codecCtx) avcodec_free_context(&codecCtx);
        if (fmtCtx) avformat_close_input(&fmtCtx);
    };

    fmtCtx = avformat_alloc_context();
    if (!fmtCtx) {
        diagOut = QStringLiteral("alloc_fmt_ctx_failed");
        return QImage();
    }

    struct InterruptCb {
        int64_t start_time;
        int timeout_ms;
    } icb;
    icb.start_time = av_gettime();
    icb.timeout_ms = timeoutMs;

    fmtCtx->interrupt_callback.callback = [](void *ctx) -> int {
        if (QThread::currentThread()->isInterruptionRequested()) {
            return 1;
        }
        InterruptCb *cb = static_cast<InterruptCb*>(ctx);
        return (av_gettime() - cb->start_time) > (cb->timeout_ms * 1000LL) ? 1 : 0;
    };
    fmtCtx->interrupt_callback.opaque = &icb;

    AVDictionary *opts = nullptr;
    av_dict_set(&opts, "rtsp_transport", "tcp", 0);
    const int connTimeoutMs = qMax(5000, timeoutMs * 80 / 100);
    av_dict_set(&opts, "stimeout", QString::number(connTimeoutMs * 1000LL).toUtf8().constData(), 0);
    av_dict_set(&opts, "analyzeduration", "2000000", 0); // 2s analyze for H.265/4K streams
    av_dict_set(&opts, "probesize", "2000000", 0);       // 2MB probe

    int ret = avformat_open_input(&fmtCtx, rtspUrl.toUtf8().constData(), nullptr, &opts);
    av_dict_free(&opts);

    if (ret < 0) {
        diagOut = QStringLiteral("open_failed=%1").arg(ret);
        cleanup();
        return QImage();
    }

    ret = avformat_find_stream_info(fmtCtx, nullptr);
    if (ret < 0) {
        diagOut = QStringLiteral("find_stream_info_failed=%1").arg(ret);
        cleanup();
        return QImage();
    }

    int videoIdx = -1;
    for (unsigned i = 0; i < fmtCtx->nb_streams; ++i) {
        if (fmtCtx->streams[i]->codecpar->codec_type == AVMEDIA_TYPE_VIDEO) {
            videoIdx = static_cast<int>(i);
            break;
        }
    }

    if (videoIdx < 0) {
        diagOut = QStringLiteral("no_video_stream");
        cleanup();
        return QImage();
    }

    const AVCodecParameters *codecPar = fmtCtx->streams[videoIdx]->codecpar;
#if LIBAVFORMAT_VERSION_MAJOR >= 59
    const AVCodec *codec = avcodec_find_decoder(codecPar->codec_id);
#else
    AVCodec *codec = avcodec_find_decoder(codecPar->codec_id);
#endif
    if (!codec) {
        diagOut = QStringLiteral("no_decoder_id=%1").arg(static_cast<int>(codecPar->codec_id));
        cleanup();
        return QImage();
    }

    codecCtx = avcodec_alloc_context3(codec);
    if (!codecCtx) {
        diagOut = QStringLiteral("alloc_codec_ctx_failed");
        cleanup();
        return QImage();
    }

    if (avcodec_parameters_to_context(codecCtx, codecPar) < 0) {
        diagOut = QStringLiteral("copy_codec_params_failed");
        cleanup();
        return QImage();
    }
    codecCtx->thread_count = 1; // Minimal threading for thumbnail

    ret = avcodec_open2(codecCtx, codec, nullptr);
    if (ret < 0) {
        diagOut = QStringLiteral("open_codec_failed=%1").arg(ret);
        cleanup();
        return QImage();
    }

    frame = av_frame_alloc();
    pkt = av_packet_alloc();
    if (!frame || !pkt) {
        diagOut = QStringLiteral("alloc_frame_pkt_failed");
        cleanup();
        return QImage();
    }

    bool gotFrame = false;
    int videoPackets = 0;
    int totalPackets = 0;
    int lastSendRet = 0;
    int lastRecvRet = 0;
    int lastReadRet = 0;
    constexpr int kMaxVideoPackets = 300;
    constexpr int kMaxTotalPackets = 1500;

    while (!gotFrame && videoPackets < kMaxVideoPackets && totalPackets < kMaxTotalPackets) {
        if (QThread::currentThread()->isInterruptionRequested()) {
            break;
        }
        lastReadRet = av_read_frame(fmtCtx, pkt);
        if (lastReadRet < 0) {
            break;
        }
        totalPackets++;

        if (pkt->stream_index == videoIdx) {
            videoPackets++;
            lastSendRet = avcodec_send_packet(codecCtx, pkt);
            if (lastSendRet >= 0 || lastSendRet == AVERROR(EAGAIN)) {
                lastRecvRet = avcodec_receive_frame(codecCtx, frame);
                if (lastRecvRet == 0) {
                    gotFrame = true;
                }
            }
        }
        av_packet_unref(pkt);
    }

    // Flush decoder in case a frame is buffered on EOF / packet limit
    if (!gotFrame && !QThread::currentThread()->isInterruptionRequested()) {
        avcodec_send_packet(codecCtx, nullptr);
        lastRecvRet = avcodec_receive_frame(codecCtx, frame);
        if (lastRecvRet == 0) {
            gotFrame = true;
        }
    }

    if (!gotFrame || frame->width <= 0 || frame->height <= 0 || frame->format == AV_PIX_FMT_NONE) {
        diagOut = QStringLiteral("codec=%1 videoPkts=%2 totalPkts=%3 readRet=%4 sendRet=%5 recvRet=%6")
                      .arg(QString::fromLatin1(codec->name ? codec->name : "?"))
                      .arg(videoPackets)
                      .arg(totalPackets)
                      .arg(lastReadRet)
                      .arg(lastSendRet)
                      .arg(lastRecvRet);
        cleanup();
        return QImage();
    }

    if (av_image_alloc(rgbData, rgbLinesize, THUMBNAIL_WIDTH, THUMBNAIL_HEIGHT, AV_PIX_FMT_RGB32, 32) < 0) {
        diagOut = QStringLiteral("alloc_rgb_failed");
        cleanup();
        return QImage();
    }

    const AVPixelFormat srcFmt = static_cast<AVPixelFormat>(frame->format);
    swsCtx = sws_getContext(
        frame->width, frame->height, srcFmt,
        THUMBNAIL_WIDTH, THUMBNAIL_HEIGHT, AV_PIX_FMT_RGB32,
        SWS_BILINEAR, nullptr, nullptr, nullptr);

    if (!swsCtx) {
        diagOut = QStringLiteral("sws_create_failed");
        cleanup();
        return QImage();
    }

    sws_scale(swsCtx, frame->data, frame->linesize, 0, frame->height,
              rgbData, rgbLinesize);

    QImage thumbnail(rgbData[0], THUMBNAIL_WIDTH, THUMBNAIL_HEIGHT,
                     rgbLinesize[0], QImage::Format_RGB32);
    QImage result = thumbnail.copy(); // Deep copy before freeing buffer

    cleanup();
    Q_UNUSED(cacheKey);
    return result;
}

void ThumbnailFetchWorker::fetchFrame(const QString &rtspUrl, const QString &cacheKey, int timeoutMs)
{
    QString mainDiag;
    QImage result = decodeSingleRtspFrame(rtspUrl, cacheKey, timeoutMs, mainDiag);

    if (result.isNull() && !QThread::currentThread()->isInterruptionRequested()) {
        static const QRegularExpression mainStreamRe(QStringLiteral("/Streaming/Channels/(\\d+)01$"));
        if (mainStreamRe.match(rtspUrl).hasMatch()) {
            QString subUrl = rtspUrl;
            subUrl.replace(subUrl.length() - 2, 2, QStringLiteral("02"));
            QString subDiag;
            result = decodeSingleRtspFrame(subUrl, cacheKey, qMin(timeoutMs, 8000), subDiag);
            if (!result.isNull()) {
                qInfo() << "[ThumbnailFetch] Successfully fetched thumbnail via sub-stream fallback for" << cacheKey
                        << "(main:" << mainDiag << ")";
                emit frameFetched(cacheKey, result);
                return;
            }
            qWarning() << "[ThumbnailFetch] Failed to decode a valid frame from" << cacheKey
                       << "main=[" << mainDiag << "] sub=[" << subDiag << "]";
            emit fetchFailed(cacheKey);
            return;
        }
    }

    if (!result.isNull()) {
        qInfo() << "[ThumbnailFetch] Successfully fetched thumbnail for" << cacheKey;
        emit frameFetched(cacheKey, result);
    } else {
        qWarning() << "[ThumbnailFetch] Failed to decode a valid frame from" << cacheKey
                   << "[" << mainDiag << "]";
        emit fetchFailed(cacheKey);
    }
}

// --------------- ThumbnailProvider ---------------

ThumbnailProvider::ThumbnailProvider(QObject *parent)
    : QObject(parent)
    , m_fetching(false)
    , m_worker(new ThumbnailFetchWorker)
{
    m_worker->moveToThread(&m_workerThread);

    connect(&m_workerThread, &QThread::finished, m_worker, &QObject::deleteLater);
    connect(this, &ThumbnailProvider::startFetch, m_worker, &ThumbnailFetchWorker::fetchFrame);
    connect(this, &ThumbnailProvider::startFetchSdk, m_worker, &ThumbnailFetchWorker::fetchFrameSdk);
    connect(this, &ThumbnailProvider::releaseSdkSession, m_worker, &ThumbnailFetchWorker::releaseCachedSdkSession);
    connect(m_worker, &ThumbnailFetchWorker::frameFetched, this, &ThumbnailProvider::onFrameFetched);
    connect(m_worker, &ThumbnailFetchWorker::fetchFailed, this, &ThumbnailProvider::onFetchFailed);

    m_workerThread.setObjectName(QStringLiteral("ThumbnailFetcher"));
    m_workerThread.start(QThread::LowPriority);

    // Cache thumbnails directory on the GUI thread so QQuickPixmapReader never touches Context::config()
    thumbnailsDir();

    if (Context::isDemoMode()) {
        connect(DemoMode::instance(), &DemoMode::mediaUpdated, this, [this](const QString &cacheKey) {
            emit thumbnailReady(cacheKey);
        });
    }
}

ThumbnailProvider::~ThumbnailProvider()
{
    cancelAll();
    m_workerThread.requestInterruption();
    m_workerThread.quit();
    m_workerThread.wait();
}

void ThumbnailProvider::requestThumbnail(const QString &rtspUrl, const QString &cacheKey, int timeoutMs, bool prepend)
{
    QMutexLocker lock(&m_queueMutex);

    // Avoid duplicates in the queue by removing the existing one if we are prepending,
    // or ignoring if we are appending.
    for (int i = 0; i < m_queue.size(); ++i) {
        if (m_queue[i].cacheKey == cacheKey) {
            if (prepend) {
                m_queue.removeAt(i);
                break;
            } else {
                return;
            }
        }
    }

    FetchRequest req;
    req.rtspUrl = rtspUrl;
    req.cacheKey = cacheKey;
    req.timeoutMs = timeoutMs;
    if (prepend) {
        m_queue.prepend(req);
    } else {
        m_queue.enqueue(req);
    }
    lock.unlock();

    // Trigger processing on the next event loop iteration
    QMetaObject::invokeMethod(this, "processQueue", Qt::QueuedConnection);
}

void ThumbnailProvider::cancelAll()
{
    QMutexLocker lock(&m_queueMutex);
    m_queue.clear();
}

QImage ThumbnailProvider::thumbnail(const QString &cacheKey) const
{
    QMutexLocker lock(&m_cacheMutex);
    return m_cache.value(cacheKey);
}

bool ThumbnailProvider::hasThumbnail(const QString &cacheKey) const
{
    QMutexLocker lock(&m_cacheMutex);
    return m_cache.contains(cacheKey);
}

void ThumbnailProvider::onFrameFetched(const QString &cacheKey, const QImage &image)
{
    m_fetching = false;

    int lastIdx = cacheKey.lastIndexOf('_');
    QString ip = (lastIdx > 0) ? cacheKey.left(lastIdx) : cacheKey;

    if (m_deletedIps.contains(ip)) {
        processQueue();
        return;
    }

    {
        QMutexLocker lock(&m_cacheMutex);
        m_cache[cacheKey] = image;
    }

    // Also save it atomically to the filesystem for the QML UI to load
    QString outDir = thumbnailsDir();
    if (!outDir.isEmpty()) {
        QDir().mkpath(outDir);
        QString outPath = QDir(outDir).absoluteFilePath(cacheKey + ".jpg");
        QString tmpPath = outPath + ".tmp";
        if (image.save(tmpPath, "JPEG")) {
            QFile::remove(outPath);
            if (!QFile::rename(tmpPath, outPath)) {
                QFile::remove(tmpPath);
                image.save(outPath, "JPEG");
            }
        }
    }

    emit thumbnailReady(cacheKey);

    if (m_activeJobs.contains(ip)) {
        m_activeJobs[ip].completed++;
        int completed = m_activeJobs[ip].completed;
        int total = m_activeJobs[ip].total;
        emit thumbnailProgress(ip, completed, total);
        if (completed >= total) {
            m_activeJobs.remove(ip);
            emit thumbnailFinished(ip);
        }
    }

    processQueue();
}

void ThumbnailProvider::onFetchFailed(const QString &cacheKey)
{
    m_fetching = false;

    int lastIdx = cacheKey.lastIndexOf('_');
    QString ip = (lastIdx > 0) ? cacheKey.left(lastIdx) : cacheKey;

    if (m_deletedIps.contains(ip)) {
        processQueue();
        return;
    }

    emit thumbnailFailed(cacheKey);

    if (m_activeJobs.contains(ip)) {
        m_activeJobs[ip].completed++;
        int completed = m_activeJobs[ip].completed;
        int total = m_activeJobs[ip].total;
        emit thumbnailProgress(ip, completed, total);
        if (completed >= total) {
            m_activeJobs.remove(ip);
            emit thumbnailFinished(ip);
        }
    }

    processQueue();
}

void ThumbnailProvider::processQueue()
{
    if (m_fetching) return;

    QMutexLocker lock(&m_queueMutex);
    if (m_queue.isEmpty()) {
        lock.unlock();
        emit releaseSdkSession();
        return;
    }

    FetchRequest req = m_queue.dequeue();
    lock.unlock();

    m_fetching = true;
    if (req.useSdk) {
        emit startFetchSdk(req.sdkIp, req.sdkPort, req.sdkUsername, req.sdkPassword,
                           req.sdkStreamKey, req.channelId, req.cacheKey, req.timeoutMs);
    } else {
        emit startFetch(req.rtspUrl, req.cacheKey, req.timeoutMs);
    }
}

void ThumbnailProvider::generateSingleThumbnail(const QVariantMap &recorderInfo, int channelId)
{
    QString ip = recorderInfo["ip"].toString();
    if (Context::isDemoMode()) {
        emit thumbnailReady(QString("%1_%2").arg(ip).arg(channelId));
        return;
    }
    m_deletedIps.remove(ip);
    QString username = recorderInfo["username"].toString();
    QString password = recorderInfo["password"].toString();
    QString streamKey = recorderInfo.value("streamKey").toString().trimmed();
    int sdkPort = recorderInfo.contains("sdkPort") ? recorderInfo["sdkPort"].toInt() : recorderInfo["port"].toInt();
    if (sdkPort <= 0) sdkPort = 8000;
    int rtspPort = recorderInfo.contains("rtspPort") ? recorderInfo["rtspPort"].toInt() : 554;
    if (rtspPort <= 0) rtspPort = 554;

    QString cacheKey = QString("%1_%2").arg(ip).arg(channelId);

    // Check if the file exists on disk, if so delete it so it's a true refresh
    QString outDir = thumbnailsDir();
    if (!outDir.isEmpty()) {
        QString outPath = QDir(outDir).absoluteFilePath(cacheKey + ".jpg");
        if (QFile::exists(outPath)) {
            QFile::remove(outPath);
        }
    }

    {
        QMutexLocker lock(&m_cacheMutex);
        m_cache.remove(cacheKey);
    }

    // Emit ready so the UI updates to show the placeholder immediately
    emit thumbnailReady(cacheKey);

    if (!streamKey.isEmpty()) {
        QMutexLocker lock(&m_queueMutex);
        for (int i = 0; i < m_queue.size(); ++i) {
            if (m_queue[i].cacheKey == cacheKey) {
                m_queue.removeAt(i);
                break;
            }
        }
        FetchRequest req;
        req.cacheKey = cacheKey;
        req.timeoutMs = 15000;
        req.useSdk = true;
        req.sdkIp = ip;
        req.sdkPort = sdkPort;
        req.sdkUsername = username;
        req.sdkPassword = password;
        req.sdkStreamKey = streamKey;
        req.channelId = channelId;
        m_queue.prepend(req);
        lock.unlock();
        QMetaObject::invokeMethod(this, "processQueue", Qt::QueuedConnection);
        return;
    }

    QString creds;
    if (!username.isEmpty()) {
        creds = QString("%1:%2@")
                    .arg(QString::fromUtf8(QUrl::toPercentEncoding(username)),
                         QString::fromUtf8(QUrl::toPercentEncoding(password)));
    }

    // Use main stream (01) instead of substream (02) for better quality before downscaling
    QString rtspUrl = QString("rtsp://%1%2:%3/Streaming/Channels/%4%5")
                        .arg(creds)
                        .arg(ip)
                        .arg(rtspPort)
                        .arg(channelId)
                        .arg("01");

    // 25 second timeout, prepend to queue
    requestThumbnail(rtspUrl, cacheKey, 25000, true);
}

QString ThumbnailProvider::thumbnailsDir() const
{
    QMutexLocker lock(&m_dirMutex);
    if (!m_thumbnailsDir.isEmpty()) {
        return m_thumbnailsDir;
    }

    QString configPath;
    if (Context::config()) {
        configPath = Context::config()->fileName();
    } else {
        configPath = QSettings().fileName();
    }

    if (!configPath.isEmpty()) {
        QDir dir(QFileInfo(configPath).absolutePath());
        const_cast<ThumbnailProvider *>(this)->m_thumbnailsDir = dir.absoluteFilePath("thumbnails");
        return m_thumbnailsDir;
    }
    return QString();
}

void ThumbnailProvider::generateThumbnails(const QVariantMap &recorderInfo)
{
    QString ip = recorderInfo["ip"].toString();
    if (Context::isDemoMode()) {
        emit thumbnailFinished(ip);
        return;
    }
    m_deletedIps.remove(ip);
    QString username = recorderInfo["username"].toString();
    QString password = recorderInfo["password"].toString();
    QString streamKey = recorderInfo.value("streamKey").toString().trimmed();
    int sdkPort = recorderInfo.contains("sdkPort") ? recorderInfo["sdkPort"].toInt() : recorderInfo["port"].toInt();
    if (sdkPort <= 0) sdkPort = 8000;
    int rtspPort = recorderInfo.contains("rtspPort") ? recorderInfo["rtspPort"].toInt() : 554;
    if (rtspPort <= 0) rtspPort = 554;
    QVariantList cameras = recorderInfo["cameras"].toList();

    QString outDir = thumbnailsDir();
    if (outDir.isEmpty()) {
        qWarning() << "[ThumbnailProvider] Thumbnails directory not available";
        return;
    }

    // Clear old thumbnails for this specific recorder before generating new ones
    QDir dir(outDir);
    QStringList filters;
    filters << QString("%1_*.jpg").arg(ip);
    QFileInfoList oldFiles = dir.entryInfoList(filters, QDir::Files);
    for (const QFileInfo &fi : oldFiles) {
        QFile::remove(fi.absoluteFilePath());
    }

    if (cameras.isEmpty()) {
        m_activeJobs.remove(ip);
        emit thumbnailFinished(ip);
        return;
    }

    m_activeJobs[ip] = { static_cast<int>(cameras.size()), 0 };
    emit thumbnailProgress(ip, 0, cameras.size());

    if (!streamKey.isEmpty()) {
        QMutexLocker lock(&m_queueMutex);
        for (const QVariant &camVar : cameras) {
            QVariantMap cam = camVar.toMap();
            int channelId = cam["channelId"].toInt();
            QString cacheKey = QString("%1_%2").arg(ip).arg(channelId);
            bool exists = false;
            for (const auto &qReq : m_queue) {
                if (qReq.cacheKey == cacheKey) {
                    exists = true;
                    break;
                }
            }
            if (exists) continue;
            FetchRequest req;
            req.cacheKey = cacheKey;
            req.timeoutMs = 10000;
            req.useSdk = true;
            req.sdkIp = ip;
            req.sdkPort = sdkPort;
            req.sdkUsername = username;
            req.sdkPassword = password;
            req.sdkStreamKey = streamKey;
            req.channelId = channelId;
            m_queue.enqueue(req);
        }
        lock.unlock();
        QMetaObject::invokeMethod(this, "processQueue", Qt::QueuedConnection);
        return;
    }

    QString creds;
    if (!username.isEmpty()) {
        creds = QString("%1:%2@")
                    .arg(QString::fromUtf8(QUrl::toPercentEncoding(username)),
                         QString::fromUtf8(QUrl::toPercentEncoding(password)));
    }

    // Queue new fetches using RTSP
    for (const QVariant &camVar : cameras) {
        QVariantMap cam = camVar.toMap();
        int channelId = cam["channelId"].toInt();
        
        QString rtspUrl = QString("rtsp://%1%2:%3/Streaming/Channels/%4%5")
                            .arg(creds)
                            .arg(ip)
                            .arg(rtspPort)
                            .arg(channelId)
                            .arg("01");
        
        QString cacheKey = QString("%1_%2").arg(ip).arg(channelId);
        requestThumbnail(rtspUrl, cacheKey);
    }
}

void ThumbnailProvider::deleteRecorderThumbnails(const QString &ip)
{
    if (ip.isEmpty()) return;

    m_deletedIps.insert(ip);

    // 1. Remove queued requests for this IP
    {
        QMutexLocker lock(&m_queueMutex);
        QString prefix = ip + "_";
        QQueue<FetchRequest> newQueue;
        while (!m_queue.isEmpty()) {
            FetchRequest req = m_queue.dequeue();
            if (!req.cacheKey.startsWith(prefix)) {
                newQueue.enqueue(req);
            }
        }
        m_queue = newQueue;
    }

    // 2. Remove files on disk
    QString outDir = thumbnailsDir();
    if (!outDir.isEmpty()) {
        QDir dir(outDir);
        QStringList filters;
        filters << QString("%1_*.jpg").arg(ip);
        QFileInfoList oldFiles = dir.entryInfoList(filters, QDir::Files);
        for (const QFileInfo &fi : oldFiles) {
            QFile::remove(fi.absoluteFilePath());
        }
    }

    // 3. Remove from in-memory cache
    {
        QMutexLocker lock(&m_cacheMutex);
        QString prefix = ip + "_";
        auto it = m_cache.begin();
        while (it != m_cache.end()) {
            if (it.key().startsWith(prefix)) {
                it = m_cache.erase(it);
            } else {
                ++it;
            }
        }
    }

    // 4. Cancel progress tracking
    if (m_activeJobs.contains(ip)) {
        m_activeJobs.remove(ip);
        emit thumbnailFinished(ip);
    }
}

bool ThumbnailProvider::isGenerating(const QString &ip) const
{
    return m_activeJobs.contains(ip);
}

// --------------- ThumbnailImageProvider ---------------

ThumbnailImageProvider::ThumbnailImageProvider(ThumbnailProvider *provider)
    : QQuickImageProvider(QQuickImageProvider::Image)
    , m_provider(provider)
{
}

QImage ThumbnailImageProvider::requestImage(const QString &id, QSize *size, const QSize &requestedSize)
{
    Q_UNUSED(requestedSize)

    if (!m_provider) {
        return QImage();
    }

    QString cleanId = id;
    int queryIdx = cleanId.indexOf('?');
    if (queryIdx >= 0) {
        cleanId = cleanId.left(queryIdx);
    }

    if (m_provider->hasThumbnail(cleanId)) {
        QImage img = m_provider->thumbnail(cleanId);
        if (size) *size = img.size();
        return img;
    }

    // Try loading from disk cache
    QString outDir = m_provider->thumbnailsDir();
    if (!outDir.isEmpty()) {
        QString outPath = QDir(outDir).absoluteFilePath(cleanId + ".jpg");
        if (QFileInfo::exists(outPath)) {
            QImage img(outPath);
            if (!img.isNull()) {
                if (size) *size = img.size();
                return img;
            }
        }
    }

    // Return a dark placeholder
    int w = requestedSize.width() > 0 ? requestedSize.width() : THUMBNAIL_WIDTH;
    int h = requestedSize.height() > 0 ? requestedSize.height() : THUMBNAIL_HEIGHT;

    QImage placeholder(w, h, QImage::Format_RGB32);
    placeholder.fill(QColor(0x15, 0x1c, 0x24));

    // Draw a subtle camera icon in the center
    QPainter painter(&placeholder);
    painter.setRenderHint(QPainter::Antialiasing);
    painter.setPen(Qt::NoPen);

    // Camera body
    QColor iconColor(0x2a, 0x35, 0x40);
    painter.setBrush(iconColor);
    int camW = 20, camH = 14;
    int cx = (w - camW) / 2, cy = (h - camH) / 2;
    painter.drawRoundedRect(cx, cy, camW, camH, 2, 2);

    // Lens circle
    painter.setBrush(QColor(0x0f, 0x15, 0x1b));
    painter.drawEllipse(QPoint(w / 2, h / 2), 4, 4);

    painter.end();

    if (size) *size = placeholder.size();
    return placeholder;
}
