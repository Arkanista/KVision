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
#include <QSettings>
#include <QUrl>
#include "hcnetsdk_compat.h"
#include "context.h"
#include "config.h"
#include "demomode.h"
#include <thread>
#include <chrono>

static constexpr int THUMBNAIL_WIDTH = 160;
static constexpr int THUMBNAIL_HEIGHT = 90;
static constexpr int FETCH_TIMEOUT_US = 5000000; // 5 seconds

// --------------- ThumbnailFetchWorker ---------------

ThumbnailFetchWorker::ThumbnailFetchWorker(QObject *parent)
    : QObject(parent)
{
}

void ThumbnailFetchWorker::fetchFrame(const QString &rtspUrl, const QString &cacheKey, int timeoutMs)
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

    // Set up format context with RTSP options
    fmtCtx = avformat_alloc_context();
    if (!fmtCtx) {
        qWarning() << "[ThumbnailFetch] Failed to allocate format context for" << cacheKey;
        emit fetchFailed(cacheKey);
        return;
    }

    struct InterruptCb {
        int64_t start_time;
        int timeout_ms;
    } icb;
    icb.start_time = av_gettime();
    icb.timeout_ms = timeoutMs; // total fetch timeout

    fmtCtx->interrupt_callback.callback = [](void *ctx) -> int {
        if (QThread::currentThread()->isInterruptionRequested()) {
            return 1;
        }
        InterruptCb *icb = static_cast<InterruptCb*>(ctx);
        return (av_gettime() - icb->start_time) > (icb->timeout_ms * 1000LL) ? 1 : 0;
    };
    fmtCtx->interrupt_callback.opaque = &icb;

    AVDictionary *opts = nullptr;
    av_dict_set(&opts, "rtsp_transport", "tcp", 0);
    // Limit stimeout to roughly 80% of total timeout or 5s, whichever is larger
    int connTimeoutMs = qMax(5000, timeoutMs * 80 / 100);
    av_dict_set(&opts, "stimeout", QString::number(connTimeoutMs * 1000LL).toUtf8().constData(), 0);
    av_dict_set(&opts, "analyzeduration", "1000000", 0); // 1s analyze
    av_dict_set(&opts, "probesize", "500000", 0); // 500KB probe

    int ret = avformat_open_input(&fmtCtx, rtspUrl.toUtf8().constData(), nullptr, &opts);
    av_dict_free(&opts);

    if (ret < 0) {
        qWarning() << "[ThumbnailFetch] Failed to open" << cacheKey << "error:" << ret;
        cleanup();
        emit fetchFailed(cacheKey);
        return;
    }

    // Find stream info (analyzeduration was already provided in avformat_open_input opts)
    ret = avformat_find_stream_info(fmtCtx, nullptr);

    if (ret < 0) {
        qWarning() << "[ThumbnailFetch] Failed to find stream info for" << cacheKey;
        cleanup();
        emit fetchFailed(cacheKey);
        return;
    }

    // Find video stream
    int videoIdx = -1;
    for (unsigned i = 0; i < fmtCtx->nb_streams; ++i) {
        if (fmtCtx->streams[i]->codecpar->codec_type == AVMEDIA_TYPE_VIDEO) {
            videoIdx = static_cast<int>(i);
            break;
        }
    }

    if (videoIdx < 0) {
        qWarning() << "[ThumbnailFetch] No video stream found in" << cacheKey;
        cleanup();
        emit fetchFailed(cacheKey);
        return;
    }

    // Open codec
    const AVCodecParameters *codecPar = fmtCtx->streams[videoIdx]->codecpar;
#if LIBAVFORMAT_VERSION_MAJOR >= 59
    const AVCodec *codec = avcodec_find_decoder(codecPar->codec_id);
#else
    AVCodec *codec = avcodec_find_decoder(codecPar->codec_id);
#endif
    if (!codec) {
        qWarning() << "[ThumbnailFetch] Decoder not found for" << cacheKey;
        cleanup();
        emit fetchFailed(cacheKey);
        return;
    }

    codecCtx = avcodec_alloc_context3(codec);
    if (!codecCtx) {
        qWarning() << "[ThumbnailFetch] Failed to allocate codec context for" << cacheKey;
        cleanup();
        emit fetchFailed(cacheKey);
        return;
    }

    if (avcodec_parameters_to_context(codecCtx, codecPar) < 0) {
        qWarning() << "[ThumbnailFetch] Failed to copy codec parameters for" << cacheKey;
        cleanup();
        emit fetchFailed(cacheKey);
        return;
    }
    codecCtx->thread_count = 1; // Minimal threading for thumbnail

    ret = avcodec_open2(codecCtx, codec, nullptr);
    if (ret < 0) {
        qWarning() << "[ThumbnailFetch] Failed to open codec for" << cacheKey;
        cleanup();
        emit fetchFailed(cacheKey);
        return;
    }

    // Allocate source frame and packet
    frame = av_frame_alloc();
    pkt = av_packet_alloc();
    if (!frame || !pkt) {
        qWarning() << "[ThumbnailFetch] Failed to allocate frame/packet for" << cacheKey;
        cleanup();
        emit fetchFailed(cacheKey);
        return;
    }

    // Read packets and decode until we get a valid frame
    bool gotFrame = false;
    int maxPackets = 150; // Safety limit

    while (!gotFrame && maxPackets-- > 0) {
        if (QThread::currentThread()->isInterruptionRequested()) {
            break;
        }
        ret = av_read_frame(fmtCtx, pkt);
        if (ret < 0) break;

        if (pkt->stream_index == videoIdx) {
            int sendRet = avcodec_send_packet(codecCtx, pkt);
            if (sendRet >= 0 || sendRet == AVERROR(EAGAIN)) {
                int recvRet = avcodec_receive_frame(codecCtx, frame);
                if (recvRet == 0) {
                    gotFrame = true;
                }
            }
        }
        av_packet_unref(pkt);
    }

    if (!gotFrame || frame->width <= 0 || frame->height <= 0 || frame->format == AV_PIX_FMT_NONE) {
        qWarning() << "[ThumbnailFetch] Failed to decode a valid frame from" << cacheKey;
        cleanup();
        emit fetchFailed(cacheKey);
        return;
    }

    // Allocate 32-byte aligned destination RGB buffer for SIMD-safe sws_scale
    if (av_image_alloc(rgbData, rgbLinesize, THUMBNAIL_WIDTH, THUMBNAIL_HEIGHT, AV_PIX_FMT_RGB32, 32) < 0) {
        qWarning() << "[ThumbnailFetch] Failed to allocate RGB buffer for" << cacheKey;
        cleanup();
        emit fetchFailed(cacheKey);
        return;
    }

    // Scale using the decoded frame's actual dimensions and pixel format
    const AVPixelFormat srcFmt = static_cast<AVPixelFormat>(frame->format);
    swsCtx = sws_getContext(
        frame->width, frame->height, srcFmt,
        THUMBNAIL_WIDTH, THUMBNAIL_HEIGHT, AV_PIX_FMT_RGB32,
        SWS_BILINEAR, nullptr, nullptr, nullptr);

    if (!swsCtx) {
        qWarning() << "[ThumbnailFetch] Failed to create scaler for" << cacheKey;
        cleanup();
        emit fetchFailed(cacheKey);
        return;
    }

    sws_scale(swsCtx, frame->data, frame->linesize, 0, frame->height,
              rgbData, rgbLinesize);

    // Create QImage from the RGB data
    QImage thumbnail(rgbData[0], THUMBNAIL_WIDTH, THUMBNAIL_HEIGHT,
                     rgbLinesize[0], QImage::Format_RGB32);
    QImage result = thumbnail.copy(); // Deep copy before freeing buffer

    cleanup();

    qInfo() << "[ThumbnailFetch] Successfully fetched thumbnail for" << cacheKey;
    emit frameFetched(cacheKey, result);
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

    if (prepend) {
        m_queue.prepend({rtspUrl, cacheKey, timeoutMs});
    } else {
        m_queue.enqueue({rtspUrl, cacheKey, timeoutMs});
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
    if (m_queue.isEmpty()) return;

    FetchRequest req = m_queue.dequeue();
    lock.unlock();

    m_fetching = true;
    emit startFetch(req.rtspUrl, req.cacheKey, req.timeoutMs);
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
    int rtspPort = recorderInfo.contains("rtspPort") ? recorderInfo["rtspPort"].toInt() : 554;
    if (rtspPort <= 0) rtspPort = 554;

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
