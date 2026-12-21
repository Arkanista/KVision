#include "hikvisionsdkopenssl.h"
#include "hikvisionsdkutils.h"
#include "hikvisiondownloader.h"
#include "hikvisionmanager.h"
#include "context.h"
#include "qmlav/src/qmlavdemuxer.h"
#include <QDebug>
#include <QThread>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QCoreApplication>
#include <QPointer>
#include <QSettings>
#include <QStandardPaths>
#include <QUrl>
#include <QVector>
#include <atomic>
#include <chrono>
#include <condition_variable>
#include <cstring>
#include <deque>
#include <thread>
#include <unordered_map>
#include <vector>

extern "C" {
#include <libavformat/avformat.h>
#include <libavcodec/avcodec.h>
#include <libavutil/avutil.h>
#include <libavutil/channel_layout.h>
#include <libavutil/opt.h>
#include <libswresample/swresample.h>
}

static qint64 getActualFileSize(const QString &filePath);

namespace {

constexpr int DL_T_YV12 = 3;
constexpr int DL_T_AUDIO16 = 101;
constexpr int DL_MAX_FRAME_DIM = 16384;

std::atomic<uint64_t> s_tempFileSeq{1};

static QString resolveTempPathForSegment(const QString &finalSegmentPath, int segmentIdx)
{
    QString defaultTemp = finalSegmentPath;
    if (defaultTemp.endsWith(QStringLiteral(".mp4"), Qt::CaseInsensitive)) {
        defaultTemp.replace(defaultTemp.length() - 4, 4, QStringLiteral(".pspart"));
    } else {
        defaultTemp += QStringLiteral(".pspart");
    }

    QString mode = QStringLiteral("default");
    QString customDir;
    if (Context::config()) {
        QSettings cfg(Context::config()->fileName(), QSettings::IniFormat);
        mode = cfg.value(QStringLiteral("downloadTempMode"), QStringLiteral("default")).toString().trimmed().toLower();
        customDir = cfg.value(QStringLiteral("downloadTempPath"), QString()).toString().trimmed();
    } else {
        QSettings cfg;
        mode = cfg.value(QStringLiteral("downloadTempMode"), QStringLiteral("default")).toString().trimmed().toLower();
        customDir = cfg.value(QStringLiteral("downloadTempPath"), QString()).toString().trimmed();
    }

    if (mode != QLatin1String("custom") || customDir.isEmpty()) {
        return defaultTemp;
    }

    customDir = QDir::cleanPath(QDir::fromNativeSeparators(customDir));
    if (customDir.startsWith(QStringLiteral("file://"), Qt::CaseInsensitive)) {
        customDir = QUrl(customDir).toLocalFile();
    }
#ifdef _WIN32
    if (customDir.startsWith('/') && !(customDir.size() >= 3 && customDir[2] == ':')) {
        return defaultTemp;
    }
#else
    if (customDir.size() >= 2 && customDir[1] == ':' && customDir[0].isLetter()) {
        return defaultTemp;
    }
#endif
    if (customDir.isEmpty()) {
        return defaultTemp;
    }

    QDir dir;
    if (!dir.mkpath(customDir)) {
        qWarning() << "[HikDownloader] Custom temp dir could not be created, falling back to destination:" << customDir;
        return defaultTemp;
    }
    QFileInfo di(customDir);
    if (!di.exists() || !di.isDir() || !di.isWritable()) {
        qWarning() << "[HikDownloader] Custom temp dir is not writable, falling back to destination:" << customDir;
        return defaultTemp;
    }

    const QString baseName = QFileInfo(finalSegmentPath).completeBaseName();
    const uint64_t seq = s_tempFileSeq.fetch_add(1, std::memory_order_relaxed);
    const QString tempName = QStringLiteral("%1_%2_%3_%4.pspart")
                                 .arg(baseName.isEmpty() ? QStringLiteral("kvision_dl") : baseName)
                                 .arg(QCoreApplication::applicationPid())
                                 .arg(seq)
                                 .arg(segmentIdx);
    return QDir(customDir).absoluteFilePath(tempName);
}

static qint64 steadyNowMs()
{
    return std::chrono::duration_cast<std::chrono::milliseconds>(
               std::chrono::steady_clock::now().time_since_epoch()).count();
}

struct DecodedChunk {
    bool isAudio = false;
    int width = 0;
    int height = 0;
    int fps = 25;
    int sampleRate = 8000;
    qint64 stampMs = 0;
    std::vector<uint8_t> data;
};

} // namespace

struct EncryptedTranscodeSession : public std::enable_shared_from_this<EncryptedTranscodeSession>
{
    QString tempPath;
    QString finalPath;
    QByteArray keyBytes;
    QPointer<HikvisionDownloader> owner;

    std::atomic<bool> downloadFinished{false};
    std::atomic<bool> cancelRequested{false};
    std::atomic<bool> feederDone{false};
    std::atomic<bool> encoderDone{false};
    std::atomic<bool> completionNotified{false};
    std::atomic<qint64> lastCallbackMs{0};
    std::atomic<long> lastAudioStamp{0};
    std::atomic<int> pendingVideoFrames{0};
    std::atomic<int64_t> decodedVideoFrames{0};

    std::mutex queueMutex;
    std::condition_variable queueCv;
    std::deque<DecodedChunk> queue;

    std::thread feederThread;
    std::thread encoderThread;

    void start();
    void stop(bool cancel, bool wait);
    void feederLoop();
    void encoderLoop();
};

namespace {

std::mutex s_dlPortMutex;
std::unordered_map<LONG, EncryptedTranscodeSession*> s_dlPortMap;

static void downloaderDecCallback(long nPort, char *pBuf, long nSize, FRAME_INFO *pFrameInfo, long, long)
{
    if (!pBuf || !pFrameInfo || nSize <= 0) {
        return;
    }

    EncryptedTranscodeSession *session = nullptr;
    {
        std::lock_guard<std::mutex> lock(s_dlPortMutex);
        auto it = s_dlPortMap.find(static_cast<LONG>(nPort));
        if (it == s_dlPortMap.end()) {
            return;
        }
        session = it->second;
    }
    if (!session || session->cancelRequested.load()) {
        return;
    }

    session->lastCallbackMs.store(steadyNowMs(), std::memory_order_relaxed);

    if (pFrameInfo->nType == DL_T_YV12) {
        const int w = static_cast<int>(pFrameInfo->nWidth);
        const int h = static_cast<int>(pFrameInfo->nHeight);
        if (w <= 0 || h <= 0 || w > DL_MAX_FRAME_DIM || h > DL_MAX_FRAME_DIM ||
            (w & 1) != 0 || (h & 1) != 0) {
            return;
        }
        const qint64 yBytes = static_cast<qint64>(w) * static_cast<qint64>(h);
        const qint64 yv12Bytes = yBytes * 3LL / 2LL;
        if (static_cast<qint64>(nSize) < yv12Bytes) {
            return;
        }

        // Wait briefly if encoder is momentarily behind so we never drop frames
        while (!session->cancelRequested.load() && session->pendingVideoFrames.load() >= 24) {
            std::this_thread::sleep_for(std::chrono::milliseconds(5));
        }
        if (session->cancelRequested.load()) {
            return;
        }

        DecodedChunk chunk;
        chunk.isAudio = false;
        chunk.width = w;
        chunk.height = h;
        int fps = static_cast<int>(pFrameInfo->nFrameRate);
        chunk.fps = (fps >= 1 && fps <= 120) ? fps : 25;
        chunk.stampMs = static_cast<qint64>(pFrameInfo->nStamp);
        chunk.data.resize(static_cast<size_t>(yv12Bytes));
        std::memcpy(chunk.data.data(), pBuf, static_cast<size_t>(yv12Bytes));

        {
            std::lock_guard<std::mutex> lock(session->queueMutex);
            session->queue.push_back(std::move(chunk));
        }
        session->pendingVideoFrames.fetch_add(1, std::memory_order_relaxed);
        session->decodedVideoFrames.fetch_add(1, std::memory_order_relaxed);
        session->queueCv.notify_one();
    } else if (pFrameInfo->nType == DL_T_AUDIO16) {
        if (nSize > 1024 * 1024) {
            return;
        }
        const int sampleRate = hikvisionDetectPcmSampleRate(nSize, pFrameInfo->nStamp, pFrameInfo->nFrameRate, session->lastAudioStamp);
        if (sampleRate <= 0) {
            return;
        }

        DecodedChunk chunk;
        chunk.isAudio = true;
        chunk.sampleRate = sampleRate;
        chunk.stampMs = static_cast<qint64>(pFrameInfo->nStamp);
        chunk.data.resize(static_cast<size_t>(nSize));
        std::memcpy(chunk.data.data(), pBuf, static_cast<size_t>(nSize));

        {
            std::lock_guard<std::mutex> lock(session->queueMutex);
            session->queue.push_back(std::move(chunk));
        }
        session->queueCv.notify_one();
    }
}

} // namespace

void EncryptedTranscodeSession::start()
{
    auto self = shared_from_this();
    feederThread = std::thread([self]() { self->feederLoop(); });
    encoderThread = std::thread([self]() { self->encoderLoop(); });
}

void EncryptedTranscodeSession::stop(bool cancel, bool wait)
{
    if (cancel) {
        cancelRequested.store(true);
    }
    downloadFinished.store(true);
    queueCv.notify_all();

    if (wait) {
        if (feederThread.joinable() && feederThread.get_id() != std::this_thread::get_id()) {
            feederThread.join();
        }
        if (encoderThread.joinable() && encoderThread.get_id() != std::this_thread::get_id()) {
            encoderThread.join();
        }
    }
}

void EncryptedTranscodeSession::feederLoop()
{
    DWORD headLen = PlayM4_GetFileHeadLength();
    if (headLen == 0 || headLen > 4096) {
        headLen = 40;
    }

    // 1. Wait until the temp file exists and contains the PlayM4 header
    while (!cancelRequested.load()) {
        QFileInfo fi(tempPath);
        fi.refresh();
        if (fi.exists() && fi.size() >= static_cast<qint64>(headLen)) {
            break;
        }
        if (downloadFinished.load()) {
            fi.refresh();
            if (!fi.exists() || fi.size() < static_cast<qint64>(headLen)) {
                feederDone.store(true);
                queueCv.notify_all();
                return;
            }
            break;
        }
        std::this_thread::sleep_for(std::chrono::milliseconds(25));
    }
    if (cancelRequested.load()) {
        feederDone.store(true);
        queueCv.notify_all();
        return;
    }

    QFile file(tempPath);
    if (!file.open(QIODevice::ReadOnly)) {
        qWarning() << "[HikDownloader] Failed to open temp file for on-the-fly decryption:" << tempPath;
        feederDone.store(true);
        queueCv.notify_all();
        return;
    }

    QByteArray header = file.read(static_cast<qint64>(headLen));
    if (header.size() < static_cast<int>(headLen)) {
        file.close();
        feederDone.store(true);
        queueCv.notify_all();
        return;
    }
    qint64 readOffset = header.size();

    LONG port = -1;
    if (!PlayM4_GetPort(&port)) {
        qWarning() << "[HikDownloader] PlayM4_GetPort failed for encrypted download";
        file.close();
        feederDone.store(true);
        queueCv.notify_all();
        return;
    }

    PlayM4_SetStreamOpenMode(port, STREAME_REALTIME);
    PlayM4_SetDecCBStream(port, 3); // video + audio

    if (!PlayM4_OpenStream(port, reinterpret_cast<PBYTE>(header.data()), static_cast<DWORD>(header.size()), 2 * 1024 * 1024)) {
        qWarning() << "[HikDownloader] PlayM4_OpenStream failed:" << PlayM4_GetLastError(port);
        PlayM4_FreePort(port);
        file.close();
        feederDone.store(true);
        queueCv.notify_all();
        return;
    }

    hikvisionApplyStreamKey(port, keyBytes, "[HikDownloader]");

    {
        std::lock_guard<std::mutex> lock(s_dlPortMutex);
        s_dlPortMap[port] = this;
    }
    PlayM4_SetDecCallBack(port, downloaderDecCallback);

    if (!PlayM4_Play(port, 0)) {
        qWarning() << "[HikDownloader] PlayM4_Play failed:" << PlayM4_GetLastError(port);
        {
            std::lock_guard<std::mutex> lock(s_dlPortMutex);
            s_dlPortMap.erase(port);
        }
        PlayM4_SetDecCallBack(port, nullptr);
        PlayM4_CloseStream(port);
        PlayM4_FreePort(port);
        file.close();
        feederDone.store(true);
        queueCv.notify_all();
        return;
    }

    lastCallbackMs.store(steadyNowMs(), std::memory_order_relaxed);

    // 2. Tail the growing .pspart file and pump chunks into PlayM4 with backpressure
    constexpr qint64 kChunkSize = 32768;
    std::vector<uint8_t> buf(static_cast<size_t>(kChunkSize));
    bool finalReadPassDone = false;

    while (!cancelRequested.load()) {
        const qint64 curSize = file.size();
        if (curSize > readOffset) {
            finalReadPassDone = false;
            if (!file.seek(readOffset)) {
                break;
            }
            const qint64 toRead = qMin(kChunkSize, curSize - readOffset);
            const qint64 got = file.read(reinterpret_cast<char*>(buf.data()), toRead);
            if (got <= 0) {
                if (downloadFinished.load()) {
                    break;
                }
                std::this_thread::sleep_for(std::chrono::milliseconds(15));
                continue;
            }
            readOffset += got;

            // Backpressure so PlayM4 buffer and decoder queue never overflow
            while (!cancelRequested.load() &&
                   (PlayM4_GetSourceBufferRemain(port) > 512 * 1024 ||
                    pendingVideoFrames.load() > 16)) {
                std::this_thread::sleep_for(std::chrono::milliseconds(5));
            }

            while (!cancelRequested.load()) {
                if (PlayM4_InputData(port, buf.data(), static_cast<DWORD>(got))) {
                    break;
                }
                std::this_thread::sleep_for(std::chrono::milliseconds(5));
            }
        } else if (downloadFinished.load()) {
            if (finalReadPassDone) {
                break;
            }
            // One extra pass after 60 ms to catch final flush from HCNetSDK
            std::this_thread::sleep_for(std::chrono::milliseconds(60));
            file.close();
            if (!file.open(QIODevice::ReadOnly)) {
                break;
            }
            finalReadPassDone = true;
        } else {
            std::this_thread::sleep_for(std::chrono::milliseconds(25));
        }
    }

    file.close();

    // 3. Drain PlayM4 decoder buffer before tearing down
    const qint64 drainStart = steadyNowMs();
    while (!cancelRequested.load()) {
        const DWORD remain = PlayM4_GetSourceBufferRemain(port);
        const qint64 now = steadyNowMs();
        const qint64 idleMs = now - lastCallbackMs.load(std::memory_order_relaxed);
        if (remain == 0 && idleMs >= 500) {
            break;
        }
        if ((now - drainStart) >= 5000) {
            break;
        }
        std::this_thread::sleep_for(std::chrono::milliseconds(25));
    }

    // 4. Strict teardown
    {
        std::lock_guard<std::mutex> lock(s_dlPortMutex);
        s_dlPortMap.erase(port);
    }
    PlayM4_SetDecCallBack(port, nullptr);
    PlayM4_Stop(port);
    PlayM4_CloseStream(port);
    PlayM4_FreePort(port);

    feederDone.store(true);
    queueCv.notify_all();
}

void EncryptedTranscodeSession::encoderLoop()
{
    bool ok = false;
    QString errMsg;

    // 1. Collect initial chunks to discover video dimensions/FPS and presence of audio
    std::deque<DecodedChunk> initial;
    int initVideoCount = 0;
    int width = 0, height = 0, fps = 25;
    int audioSampleRate = 0;
    bool hasAudio = false;

    while (!cancelRequested.load()) {
        std::unique_lock<std::mutex> lock(queueMutex);
        queueCv.wait_for(lock, std::chrono::milliseconds(50), [this]() {
            return cancelRequested.load() || !queue.empty() || feederDone.load();
        });
        while (!queue.empty()) {
            DecodedChunk c = std::move(queue.front());
            queue.pop_front();
            if (!c.isAudio) {
                pendingVideoFrames.fetch_sub(1, std::memory_order_relaxed);
                if (width == 0) {
                    width = c.width;
                    height = c.height;
                    fps = c.fps;
                }
                initVideoCount++;
            } else {
                if (!hasAudio) {
                    hasAudio = true;
                    audioSampleRate = c.sampleRate;
                }
            }
            initial.push_back(std::move(c));
            if (initVideoCount >= 12 || (initVideoCount >= 1 && hasAudio)) {
                break;
            }
        }
        lock.unlock();
        if (initVideoCount >= 12 || (initVideoCount >= 1 && hasAudio) || feederDone.load()) {
            break;
        }
    }

    if (cancelRequested.load()) {
        QFile::remove(finalPath);
        encoderDone.store(true);
        return;
    }

    if (initVideoCount == 0 || width <= 0 || height <= 0) {
        errMsg = HikvisionDownloader::tr("LNG_00816");
        QFile::remove(finalPath);
        encoderDone.store(true);
        if (!cancelRequested.load() && !completionNotified.exchange(true) && owner) {
            auto self = shared_from_this();
            QPointer<HikvisionDownloader> pOwner = owner;
            QMetaObject::invokeMethod(pOwner.data(), [pOwner, self, errMsg]() {
                if (pOwner && pOwner->m_encSession.get() == self.get()) {
                    pOwner->onEncryptedTranscodeFinished(false, errMsg);
                }
            }, Qt::QueuedConnection);
        }
        return;
    }

    AVFormatContext *outFmtCtx = nullptr;
    AVCodecContext *vCodecCtx = nullptr;
    AVCodecContext *aCodecCtx = nullptr;
    AVStream *vStream = nullptr;
    AVStream *aStream = nullptr;
    SwrContext *swrCtx = nullptr;
    AVFrame *vFrame = nullptr;
    AVFrame *aFrame = nullptr;
    AVPacket *pkt = nullptr;

    auto cleanupFfmpeg = [&]() {
        if (pkt) av_packet_free(&pkt);
        if (vFrame) av_frame_free(&vFrame);
        if (aFrame) av_frame_free(&aFrame);
        if (swrCtx) swr_free(&swrCtx);
        if (vCodecCtx) avcodec_free_context(&vCodecCtx);
        if (aCodecCtx) avcodec_free_context(&aCodecCtx);
        if (outFmtCtx) {
            if (!(outFmtCtx->oformat->flags & AVFMT_NOFILE) && outFmtCtx->pb) {
                avio_closep(&outFmtCtx->pb);
            }
            avformat_free_context(outFmtCtx);
        }
    };

    const QByteArray outBytes = QDir::toNativeSeparators(finalPath).toUtf8();
    int64_t writtenVideoFrames = 0;

    do {
        if (avformat_alloc_output_context2(&outFmtCtx, nullptr, "mp4", outBytes.constData()) < 0 || !outFmtCtx) {
            errMsg = HikvisionDownloader::tr("LNG_00490");
            break;
        }

        // Video encoder: prefer libx264 (fast), fall back to built-in H264 or MPEG4
#if LIBAVCODEC_VERSION_MAJOR >= 59
        const AVCodec *vCodec = avcodec_find_encoder_by_name("libx264");
        if (!vCodec) vCodec = avcodec_find_encoder(AV_CODEC_ID_H264);
        if (!vCodec) vCodec = avcodec_find_encoder(AV_CODEC_ID_MPEG4);
#else
        AVCodec *vCodec = avcodec_find_encoder_by_name("libx264");
        if (!vCodec) vCodec = avcodec_find_encoder(AV_CODEC_ID_H264);
        if (!vCodec) vCodec = avcodec_find_encoder(AV_CODEC_ID_MPEG4);
#endif
        if (!vCodec) {
            errMsg = HikvisionDownloader::tr("LNG_00490");
            break;
        }

        vStream = avformat_new_stream(outFmtCtx, nullptr);
        if (!vStream) {
            errMsg = HikvisionDownloader::tr("LNG_00490");
            break;
        }
        vCodecCtx = avcodec_alloc_context3(vCodec);
        if (!vCodecCtx) {
            errMsg = HikvisionDownloader::tr("LNG_00490");
            break;
        }

        vCodecCtx->width = width;
        vCodecCtx->height = height;
        vCodecCtx->pix_fmt = AV_PIX_FMT_YUV420P;
        vCodecCtx->time_base = AVRational{1, 1000};
        vCodecCtx->framerate = AVRational{fps, 1};
        vCodecCtx->gop_size = fps * 2;
        vCodecCtx->max_b_frames = 0;
        if (outFmtCtx->oformat->flags & AVFMT_GLOBALHEADER) {
            vCodecCtx->flags |= AV_CODEC_FLAG_GLOBAL_HEADER;
        }
        if (vCodec->id == AV_CODEC_ID_H264) {
            av_opt_set(vCodecCtx->priv_data, "preset", "veryfast", 0);
            av_opt_set(vCodecCtx->priv_data, "crf", "23", 0);
        }

        if (avcodec_open2(vCodecCtx, vCodec, nullptr) < 0) {
            errMsg = HikvisionDownloader::tr("LNG_00490");
            break;
        }
        if (avcodec_parameters_from_context(vStream->codecpar, vCodecCtx) < 0) {
            errMsg = HikvisionDownloader::tr("LNG_00490");
            break;
        }
        vStream->time_base = vCodecCtx->time_base;

        // Audio encoder (optional, only if audio chunks were detected)
        if (hasAudio && audioSampleRate > 0) {
#if LIBAVCODEC_VERSION_MAJOR >= 59
            const AVCodec *aCodec = avcodec_find_encoder(AV_CODEC_ID_AAC);
#else
            AVCodec *aCodec = avcodec_find_encoder(AV_CODEC_ID_AAC);
#endif
            if (aCodec) {
                aStream = avformat_new_stream(outFmtCtx, nullptr);
                aCodecCtx = avcodec_alloc_context3(aCodec);
                if (aStream && aCodecCtx) {
                    aCodecCtx->sample_rate = audioSampleRate;
                    aCodecCtx->sample_fmt = AV_SAMPLE_FMT_FLTP;
                    aCodecCtx->bit_rate = 64000;
                    aCodecCtx->time_base = AVRational{1, audioSampleRate};
#if LIBAVUTIL_VERSION_INT >= AV_VERSION_INT(57, 24, 100)
                    av_channel_layout_default(&aCodecCtx->ch_layout, 1);
#else
                    aCodecCtx->channels = 1;
                    aCodecCtx->channel_layout = AV_CH_LAYOUT_MONO;
#endif
                    if (outFmtCtx->oformat->flags & AVFMT_GLOBALHEADER) {
                        aCodecCtx->flags |= AV_CODEC_FLAG_GLOBAL_HEADER;
                    }
                    if (avcodec_open2(aCodecCtx, aCodec, nullptr) >= 0 &&
                        avcodec_parameters_from_context(aStream->codecpar, aCodecCtx) >= 0) {
                        aStream->time_base = aCodecCtx->time_base;

#if LIBAVUTIL_VERSION_INT >= AV_VERSION_INT(57, 24, 100)
                        AVChannelLayout monoLayout;
                        av_channel_layout_default(&monoLayout, 1);
                        if (swr_alloc_set_opts2(&swrCtx,
                                                &monoLayout, AV_SAMPLE_FMT_FLTP, audioSampleRate,
                                                &monoLayout, AV_SAMPLE_FMT_S16, audioSampleRate,
                                                0, nullptr) < 0 || !swrCtx || swr_init(swrCtx) < 0) {
                            if (swrCtx) swr_free(&swrCtx);
                        }
                        av_channel_layout_uninit(&monoLayout);
#else
                        swrCtx = swr_alloc_set_opts(nullptr,
                                                    AV_CH_LAYOUT_MONO, AV_SAMPLE_FMT_FLTP, audioSampleRate,
                                                    AV_CH_LAYOUT_MONO, AV_SAMPLE_FMT_S16, audioSampleRate,
                                                    0, nullptr);
                        if (!swrCtx || swr_init(swrCtx) < 0) {
                            if (swrCtx) swr_free(&swrCtx);
                        }
#endif
                    }
                    if (!swrCtx) {
                        avcodec_free_context(&aCodecCtx);
                        aStream = nullptr;
                    }
                } else {
                    if (aCodecCtx) avcodec_free_context(&aCodecCtx);
                    aStream = nullptr;
                }
            }
        }

        if (!(outFmtCtx->oformat->flags & AVFMT_NOFILE)) {
            if (avio_open(&outFmtCtx->pb, outBytes.constData(), AVIO_FLAG_WRITE) < 0) {
                errMsg = HikvisionDownloader::tr("LNG_00490");
                break;
            }
        }

        AVDictionary *muxOpts = nullptr;
        av_dict_set(&muxOpts, "movflags", "+faststart", 0);
        const int hdrRet = avformat_write_header(outFmtCtx, &muxOpts);
        av_dict_free(&muxOpts);
        if (hdrRet < 0) {
            errMsg = HikvisionDownloader::tr("LNG_00490");
            break;
        }

        vFrame = av_frame_alloc();
        aFrame = av_frame_alloc();
        pkt = av_packet_alloc();
        if (!vFrame || !aFrame || !pkt) {
            errMsg = HikvisionDownloader::tr("LNG_00490");
            break;
        }

        vFrame->format = vCodecCtx->pix_fmt;
        vFrame->width = width;
        vFrame->height = height;
        if (av_frame_get_buffer(vFrame, 32) < 0) {
            errMsg = HikvisionDownloader::tr("LNG_00490");
            break;
        }

        int aFrameSamples = 1024;
        if (aCodecCtx) {
            aFrameSamples = aCodecCtx->frame_size > 0 ? aCodecCtx->frame_size : 1024;
            aFrame->format = aCodecCtx->sample_fmt;
            aFrame->nb_samples = aFrameSamples;
#if LIBAVUTIL_VERSION_INT >= AV_VERSION_INT(57, 24, 100)
            av_channel_layout_copy(&aFrame->ch_layout, &aCodecCtx->ch_layout);
#else
            aFrame->channel_layout = aCodecCtx->channel_layout;
            aFrame->channels = aCodecCtx->channels;
#endif
            if (av_frame_get_buffer(aFrame, 0) < 0) {
                avcodec_free_context(&aCodecCtx);
                if (swrCtx) swr_free(&swrCtx);
                aStream = nullptr;
            }
        }

        auto drainEncoder = [&](AVCodecContext *ctx, AVStream *st) {
            while (avcodec_receive_packet(ctx, pkt) == 0) {
                av_packet_rescale_ts(pkt, ctx->time_base, st->time_base);
                pkt->stream_index = st->index;
                av_interleaved_write_frame(outFmtCtx, pkt);
                av_packet_unref(pkt);
            }
        };

        bool firstVideo = true;
        qint64 lastRawStamp = 0;
        int64_t nextVideoPts = 0;
        const int64_t defaultFrameStepMs = qMax<int64_t>(1, 1000 / fps);

        std::vector<float> audioFifo;
        int64_t audioSamplesWritten = 0;

        auto encodeChunk = [&](const DecodedChunk &c) {
            if (!c.isAudio) {
                if (c.width != width || c.height != height) {
                    return;
                }
                if (av_frame_make_writable(vFrame) < 0) {
                    return;
                }
                const int w = width;
                const int h = height;
                const int halfW = w / 2;
                const int halfH = h / 2;
                const uint8_t *srcY = c.data.data();
                const uint8_t *srcV = srcY + static_cast<size_t>(w) * static_cast<size_t>(h);
                const uint8_t *srcU = srcV + static_cast<size_t>(halfW) * static_cast<size_t>(halfH);

                for (int y = 0; y < h; ++y) {
                    std::memcpy(vFrame->data[0] + y * vFrame->linesize[0], srcY + y * w, static_cast<size_t>(w));
                }
                for (int y = 0; y < halfH; ++y) {
                    std::memcpy(vFrame->data[1] + y * vFrame->linesize[1], srcU + y * halfW, static_cast<size_t>(halfW));
                    std::memcpy(vFrame->data[2] + y * vFrame->linesize[2], srcV + y * halfW, static_cast<size_t>(halfW));
                }

                if (firstVideo) {
                    firstVideo = false;
                    lastRawStamp = c.stampMs;
                    nextVideoPts = 0;
                } else {
                    const qint64 delta = c.stampMs - lastRawStamp;
                    lastRawStamp = c.stampMs;
                    if (delta > 0 && delta <= 5000) {
                        nextVideoPts += delta;
                    } else {
                        nextVideoPts += defaultFrameStepMs;
                    }
                }
                vFrame->pts = nextVideoPts;

                if (avcodec_send_frame(vCodecCtx, vFrame) >= 0) {
                    drainEncoder(vCodecCtx, vStream);
                    writtenVideoFrames++;
                }
            } else if (aCodecCtx && aStream && swrCtx && c.sampleRate == audioSampleRate) {
                const int inSamples = static_cast<int>(c.data.size() / 2);
                if (inSamples <= 0) {
                    return;
                }
                const int prevSize = static_cast<int>(audioFifo.size());
                audioFifo.resize(static_cast<size_t>(prevSize + inSamples));
                const uint8_t *inPtrs[1] = { c.data.data() };
                uint8_t *outPtrs[1] = { reinterpret_cast<uint8_t*>(audioFifo.data() + prevSize) };
                const int conv = swr_convert(swrCtx, outPtrs, inSamples, inPtrs, inSamples);
                if (conv > 0) {
                    audioFifo.resize(static_cast<size_t>(prevSize + conv));
                } else {
                    audioFifo.resize(static_cast<size_t>(prevSize));
                }

                while (static_cast<int>(audioFifo.size()) >= aFrameSamples) {
                    if (av_frame_make_writable(aFrame) < 0) {
                        break;
                    }
                    std::memcpy(aFrame->data[0], audioFifo.data(), static_cast<size_t>(aFrameSamples) * sizeof(float));
                    audioFifo.erase(audioFifo.begin(), audioFifo.begin() + aFrameSamples);
                    aFrame->nb_samples = aFrameSamples;
                    aFrame->pts = audioSamplesWritten;
                    audioSamplesWritten += aFrameSamples;
                    if (avcodec_send_frame(aCodecCtx, aFrame) >= 0) {
                        drainEncoder(aCodecCtx, aStream);
                    }
                }
            }
        };

        // Encode initial buffered chunks
        while (!initial.empty() && !cancelRequested.load()) {
            encodeChunk(initial.front());
            initial.pop_front();
        }

        // Encode live incoming chunks as they arrive from PlayM4
        while (!cancelRequested.load()) {
            DecodedChunk chunk;
            bool gotChunk = false;
            {
                std::unique_lock<std::mutex> lock(queueMutex);
                queueCv.wait_for(lock, std::chrono::milliseconds(50), [this]() {
                    return cancelRequested.load() || !queue.empty() || feederDone.load();
                });
                if (!queue.empty()) {
                    chunk = std::move(queue.front());
                    queue.pop_front();
                    gotChunk = true;
                    if (!chunk.isAudio) {
                        pendingVideoFrames.fetch_sub(1, std::memory_order_relaxed);
                    }
                } else if (feederDone.load()) {
                    break;
                }
            }
            if (gotChunk) {
                encodeChunk(chunk);
            }
        }

        if (!cancelRequested.load()) {
            // Flush remaining audio samples padded with silence
            if (aCodecCtx && aStream && !audioFifo.empty()) {
                if (av_frame_make_writable(aFrame) >= 0) {
                    std::memset(aFrame->data[0], 0, static_cast<size_t>(aFrameSamples) * sizeof(float));
                    std::memcpy(aFrame->data[0], audioFifo.data(), audioFifo.size() * sizeof(float));
                    aFrame->nb_samples = aFrameSamples;
                    aFrame->pts = audioSamplesWritten;
                    audioSamplesWritten += aFrameSamples;
                    if (avcodec_send_frame(aCodecCtx, aFrame) >= 0) {
                        drainEncoder(aCodecCtx, aStream);
                    }
                }
            }

            // Flush video & audio encoders
            avcodec_send_frame(vCodecCtx, nullptr);
            drainEncoder(vCodecCtx, vStream);
            if (aCodecCtx && aStream) {
                avcodec_send_frame(aCodecCtx, nullptr);
                drainEncoder(aCodecCtx, aStream);
            }

            av_write_trailer(outFmtCtx);
            ok = (writtenVideoFrames > 0);
            if (!ok) {
                errMsg = HikvisionDownloader::tr("LNG_00816");
            }
        }
    } while (false);

    cleanupFfmpeg();

    if (!ok || cancelRequested.load()) {
        QFile::remove(finalPath);
    } else {
        ok = (getActualFileSize(finalPath) > 0);
        if (!ok) {
            errMsg = HikvisionDownloader::tr("LNG_00490");
        }
    }

    encoderDone.store(true);

    if (!cancelRequested.load() && !completionNotified.exchange(true) && owner) {
        auto self = shared_from_this();
        QPointer<HikvisionDownloader> pOwner = owner;
        QMetaObject::invokeMethod(pOwner.data(), [pOwner, self, ok, errMsg]() {
            if (pOwner && pOwner->m_encSession.get() == self.get()) {
                pOwner->onEncryptedTranscodeFinished(ok, errMsg);
            }
        }, Qt::QueuedConnection);
    }
}

static qint64 getActualFileSize(const QString &filePath)
{
    if (filePath.isEmpty())
        return 0;
    QFile f(filePath);
    if (f.open(QIODevice::ReadOnly)) {
        qint64 sz = f.size();
        f.close();
        if (sz > 0)
            return sz;
    }
    QFileInfo fi(filePath);
    fi.refresh();
    return fi.exists() ? fi.size() : 0;
}

static QString resolveFfmpegExecutable()
{
    const QString appDir = QCoreApplication::applicationDirPath();
#ifdef _WIN32
    const QString bundledExe = QDir(appDir).filePath(QStringLiteral("ffmpeg.exe"));
    if (QFileInfo::exists(bundledExe)) {
        return bundledExe;
    }
#else
    const QString bundledBin = QDir(appDir).filePath(QStringLiteral("ffmpeg"));
    if (QFileInfo::exists(bundledBin)) {
        return bundledBin;
    }
#endif
    const QString fromPath = QStandardPaths::findExecutable(QStringLiteral("ffmpeg"));
    if (!fromPath.isEmpty()) {
        return fromPath;
    }
    return QStringLiteral("ffmpeg");
}

static bool remuxPsToMp4InProcess(const QString &inputPath, const QString &outputPath)
{
    AVFormatContext *inFmtCtx = nullptr;
    AVFormatContext *outFmtCtx = nullptr;
    AVPacket *pkt = av_packet_alloc();
    if (!pkt)
        return false;

    const QByteArray inBytes = QDir::toNativeSeparators(inputPath).toUtf8();
    const QByteArray outBytes = QDir::toNativeSeparators(outputPath).toUtf8();

    bool ok = false;
    do {
        if (avformat_open_input(&inFmtCtx, inBytes.constData(), nullptr, nullptr) < 0)
            break;
        inFmtCtx->flags |= AVFMT_FLAG_GENPTS;
        if (avformat_find_stream_info(inFmtCtx, nullptr) < 0)
            break;

        if (avformat_alloc_output_context2(&outFmtCtx, nullptr, "mp4", outBytes.constData()) < 0 || !outFmtCtx)
            break;

        QVector<int> streamMap(static_cast<int>(inFmtCtx->nb_streams), -1);
        int outStreamIdx = 0;

        for (unsigned int i = 0; i < inFmtCtx->nb_streams; ++i) {
            AVStream *inStream = inFmtCtx->streams[i];
            AVCodecParameters *inCodecPar = inStream->codecpar;
            bool copyStream = (inCodecPar->codec_type == AVMEDIA_TYPE_VIDEO) ||
                              (inCodecPar->codec_type == AVMEDIA_TYPE_AUDIO &&
                               (inCodecPar->codec_id == AV_CODEC_ID_AAC ||
                                inCodecPar->codec_id == AV_CODEC_ID_MP3 ||
                                inCodecPar->codec_id == AV_CODEC_ID_MP2));
            if (!copyStream)
                continue;

            AVStream *outStream = avformat_new_stream(outFmtCtx, nullptr);
            if (!outStream)
                break;
            if (avcodec_parameters_copy(outStream->codecpar, inCodecPar) < 0)
                break;
            outStream->codecpar->codec_tag = 0;
            outStream->time_base = inStream->time_base;
            streamMap[static_cast<int>(i)] = outStreamIdx++;
        }

        if (outStreamIdx == 0)
            break;

        if (!(outFmtCtx->oformat->flags & AVFMT_NOFILE)) {
            if (avio_open(&outFmtCtx->pb, outBytes.constData(), AVIO_FLAG_WRITE) < 0)
                break;
        }

        if (avformat_write_header(outFmtCtx, nullptr) < 0)
            break;

        QVector<int64_t> lastDts(outStreamIdx, AV_NOPTS_VALUE);
        int64_t packetCount = 0;

        while (av_read_frame(inFmtCtx, pkt) >= 0) {
            int inIdx = pkt->stream_index;
            if (inIdx < 0 || inIdx >= streamMap.size() || streamMap[inIdx] < 0) {
                av_packet_unref(pkt);
                continue;
            }
            int outIdx = streamMap[inIdx];
            AVStream *inStream = inFmtCtx->streams[inIdx];
            AVStream *outStream = outFmtCtx->streams[outIdx];

            pkt->stream_index = outIdx;
            av_packet_rescale_ts(pkt, inStream->time_base, outStream->time_base);

            if (pkt->dts == AV_NOPTS_VALUE) {
                pkt->dts = (lastDts[outIdx] != AV_NOPTS_VALUE) ? (lastDts[outIdx] + 1) : 0;
            }
            if (lastDts[outIdx] != AV_NOPTS_VALUE && pkt->dts <= lastDts[outIdx]) {
                pkt->dts = lastDts[outIdx] + 1;
            }
            if (pkt->pts == AV_NOPTS_VALUE || pkt->pts < pkt->dts) {
                pkt->pts = pkt->dts;
            }
            lastDts[outIdx] = pkt->dts;
            pkt->pos = -1;

            if (av_interleaved_write_frame(outFmtCtx, pkt) >= 0) {
                packetCount++;
            }
            av_packet_unref(pkt);
        }

        av_write_trailer(outFmtCtx);
        ok = (packetCount > 0);
    } while (false);

    av_packet_free(&pkt);
    if (inFmtCtx) {
        avformat_close_input(&inFmtCtx);
    }
    if (outFmtCtx) {
        if (!(outFmtCtx->oformat->flags & AVFMT_NOFILE) && outFmtCtx->pb) {
            avio_closep(&outFmtCtx->pb);
        }
        avformat_free_context(outFmtCtx);
    }
    if (!ok) {
        QFile::remove(outputPath);
    }
    return ok && (getActualFileSize(outputPath) > 0);
}

HikvisionDownloader::HikvisionDownloader(QObject *parent)
    : QObject(parent)
    , m_isDownloading(false)
    , m_isConverting(false)
    , m_progress(0)
    , m_statusText("")
    , m_lUserID(-1)
    , m_lFileHandle(-1)
{
    m_timer = new QTimer(this);
    m_timer->setInterval(1000);
    connect(m_timer, &QTimer::timeout, this, &HikvisionDownloader::checkProgress);

    m_ffmpegProcess = new QProcess(this);
    m_ffmpegProcess->setWorkingDirectory(QCoreApplication::applicationDirPath());
#ifdef _WIN32
    m_ffmpegProcess->setCreateProcessArgumentsModifier([](QProcess::CreateProcessArguments *args) {
        args->flags |= CREATE_NO_WINDOW;
    });
#endif
    connect(m_ffmpegProcess, QOverload<int, QProcess::ExitStatus>::of(&QProcess::finished), this, &HikvisionDownloader::onFfmpegFinished);
    connect(m_ffmpegProcess, &QProcess::errorOccurred, this, &HikvisionDownloader::onFfmpegError);
}

HikvisionDownloader::~HikvisionDownloader()
{
    // Ensure the search thread is interrupted and safely joined/deleted to prevent use-after-free crashes
    QThread* threadToWait = nullptr;
    {
        std::lock_guard<std::mutex> lock(m_searchMutex);
        if (m_searchThread) {
            threadToWait = m_searchThread;
            m_searchThread = nullptr;
        }
    }
    if (threadToWait) {
        threadToWait->requestInterruption();
        threadToWait->disconnect();
    }

    stopEncryptedTranscode(true);
    stopDownload();

    if (threadToWait) {
        threadToWait->wait();
        delete threadToWait;
    }
}

bool HikvisionDownloader::isDownloading() const
{
    return m_isDownloading;
}

bool HikvisionDownloader::isConverting() const
{
    return m_isConverting;
}

QString HikvisionDownloader::statusText() const
{
    return m_statusText;
}

int HikvisionDownloader::progress() const
{
    return m_progress;
}

int HikvisionDownloader::overallProgress() const
{
    if (m_totalSegmentsCount <= 0) return 0;
    return ((m_currentSegmentIndex * 100) + m_progress) / m_totalSegmentsCount;
}

void HikvisionDownloader::startDownload(const QVariantMap &recorderInfo, int channelId, const QDateTime &start, const QDateTime &end, const QString &saveFilePath)
{
    if (m_isDownloading) {
        emit downloadFinished(false, tr("LNG_00504"));
        return;
    }

    m_recorderInfo = recorderInfo;
    m_streamKey = recorderInfo.value(QStringLiteral("streamKey")).toString().trimmed();
    m_channelId = channelId;

    m_isDownloading = true;
    m_progress = 0;
    m_statusText = tr("LNG_00503");
    emit isDownloadingChanged();
    emit progressChanged();
    emit overallProgressChanged();
    emit statusTextChanged();

    QThread *thread = QThread::create([this, recorderInfo, channelId, start, end, saveFilePath]() {
        hikvisionEnsureSdkInitialized();

        QString ip = recorderInfo["ip"].toString();
        int port = recorderInfo.contains("sdkPort") ? recorderInfo["sdkPort"].toInt() : recorderInfo["port"].toInt();
        if (port <= 0) port = 8000;
        QString username = recorderInfo["username"].toString();
        QString password = recorderInfo["password"].toString();

        NET_DVR_USER_LOGIN_INFO loginInfo;
        std::memset(&loginInfo, 0, sizeof(NET_DVR_USER_LOGIN_INFO));
        std::strncpy(loginInfo.sDeviceAddress, ip.toUtf8().constData(), sizeof(loginInfo.sDeviceAddress) - 1);
        loginInfo.wPort = static_cast<WORD>(port);
        std::strncpy(loginInfo.sUserName, username.toUtf8().constData(), sizeof(loginInfo.sUserName) - 1);
        std::strncpy(loginInfo.sPassword, password.toUtf8().constData(), sizeof(loginInfo.sPassword) - 1);

        NET_DVR_DEVICEINFO_V40 deviceInfo;
        std::memset(&deviceInfo, 0, sizeof(NET_DVR_DEVICEINFO_V40));

        LONG lUserID = NET_DVR_Login_V40(&loginInfo, &deviceInfo);
        if (lUserID < 0) {
            int err = NET_DVR_GetLastError();
            QMetaObject::invokeMethod(this, [this, err]() {
                m_isDownloading = false;
                emit isDownloadingChanged();
                emit downloadFinished(false, tr("LNG_00502").arg(err));
            });
            return;
        }

        const int realSdkChannel = hikvisionComputeSdkChannel(channelId, deviceInfo);

        // Find all physical recording files in this time range
        NET_DVR_FILECOND_V40 findCond;
        std::memset(&findCond, 0, sizeof(NET_DVR_FILECOND_V40));
        findCond.lChannel = static_cast<LONG>(realSdkChannel);
        findCond.dwFileType = 0xFF; // All types
        findCond.dwIsLocked = 0xFF; // All locks
        findCond.dwUseCardNo = 0;
        
        findCond.struStartTime.dwYear = start.date().year();
        findCond.struStartTime.dwMonth = start.date().month();
        findCond.struStartTime.dwDay = start.date().day();
        findCond.struStartTime.dwHour = start.time().hour();
        findCond.struStartTime.dwMinute = start.time().minute();
        findCond.struStartTime.dwSecond = start.time().second();

        findCond.struStopTime.dwYear = end.date().year();
        findCond.struStopTime.dwMonth = end.date().month();
        findCond.struStopTime.dwDay = end.date().day();
        findCond.struStopTime.dwHour = end.time().hour();
        findCond.struStopTime.dwMinute = end.time().minute();
        findCond.struStopTime.dwSecond = end.time().second();

        QList<DownloadSegment> foundSegments;
        LONG lFindHandle = NET_DVR_FindFile_V40(lUserID, &findCond);
        if (lFindHandle >= 0) {
            NET_DVR_FINDDATA_V50 findData;
            while (true) {
                if (QThread::currentThread()->isInterruptionRequested()) {
                    break;
                }
                std::memset(&findData, 0, sizeof(NET_DVR_FINDDATA_V50));
                int state = NET_DVR_FindNextFile_V50(lFindHandle, &findData);
                if (state == 1000) { // NET_DVR_FILE_SUCCESS
                    QDateTime fileStart(QDate(findData.struStartTime.wYear, findData.struStartTime.byMonth, findData.struStartTime.byDay),
                                        QTime(findData.struStartTime.byHour, findData.struStartTime.byMinute, findData.struStartTime.bySecond));
                    QDateTime fileEnd(QDate(findData.struStopTime.wYear, findData.struStopTime.byMonth, findData.struStopTime.byDay),
                                      QTime(findData.struStopTime.byHour, findData.struStopTime.byMinute, findData.struStopTime.bySecond));
                    if (!fileStart.isValid() || !fileEnd.isValid()) {
                        continue;
                    }
                    
                    QDateTime intersectStart = fileStart > start ? fileStart : start;
                    QDateTime intersectEnd = fileEnd < end ? fileEnd : end;
                    
                    if (intersectStart < intersectEnd) {
                        DownloadSegment seg;
                        seg.startTime = intersectStart;
                        seg.endTime = intersectEnd;
                        foundSegments.append(seg);
                    }
                } else if (state == 1002) { // NET_DVR_ISFINDING
                    QThread::msleep(10);
                } else {
                    break;
                }
            }
            NET_DVR_FindClose_V30(lFindHandle);
        }

        // Post result back to main thread
        QMetaObject::invokeMethod(this, [this, lUserID, realSdkChannel, foundSegments, saveFilePath]() {
            if (!m_isDownloading) {
                // Download was stopped while searching! Logout and abort.
                NET_DVR_Logout(lUserID);
                return;
            }
            m_lUserID = lUserID;
            m_realSdkChannel = realSdkChannel;
            m_segments = foundSegments;

            if (m_segments.isEmpty()) {
                NET_DVR_Logout(m_lUserID);
                m_lUserID = -1;
                m_isDownloading = false;
                emit isDownloadingChanged();
                emit downloadFinished(false, tr("LNG_00501"));
                return;
            }

            // Sort segments chronologically
            std::sort(m_segments.begin(), m_segments.end(), [](const DownloadSegment &a, const DownloadSegment &b) {
                return a.startTime < b.startTime;
            });

            // Generate filenames for segments
            QString baseFinal = saveFilePath;
            QString baseTemp = saveFilePath;
            if (baseTemp.endsWith(".mp4", Qt::CaseInsensitive)) {
                baseTemp.replace(baseTemp.length() - 4, 4, ".pspart");
            }

            int totalParts = m_segments.size();
            int padWidth = 1;
            if (totalParts > 99) {
                padWidth = 3;
            } else if (totalParts > 9) {
                padWidth = 2;
            }

            for (int i = 0; i < totalParts; ++i) {
                QString segFinal = baseFinal;
                QString segTemp = baseTemp;
                if (totalParts > 1) {
                    int partNum = i + 1;
                    QString suffix = QString("_%1").arg(partNum, padWidth, 10, QChar('0'));
                    if (segFinal.endsWith(".mp4", Qt::CaseInsensitive)) {
                        segFinal.insert(segFinal.length() - 4, suffix);
                    } else {
                        segFinal += suffix;
                    }
                    if (segTemp.endsWith(".pspart", Qt::CaseInsensitive)) {
                        segTemp.insert(segTemp.length() - 7, suffix);
                    } else {
                        segTemp += suffix;
                    }
                }
                m_segments[i].finalPath = segFinal;
                m_segments[i].tempPath = resolveTempPathForSegment(segFinal, i);
            }

            m_currentSegmentIndex = 0;
            m_totalSegmentsCount = m_segments.size();
            m_convertedSegmentsCount = 0;

            startNextSegment();
        });
    });

    {
        std::lock_guard<std::mutex> lock(m_searchMutex);
        m_searchThread = thread;
    }

    connect(thread, &QThread::finished, this, [this, thread]() {
        std::lock_guard<std::mutex> lock(m_searchMutex);
        if (m_searchThread == thread) {
            m_searchThread = nullptr;
        }
    });
    connect(thread, &QThread::finished, thread, &QThread::deleteLater);
    thread->start();
}

void HikvisionDownloader::startNextSegment()
{
    if (m_currentSegmentIndex >= m_segments.size()) {
        m_isDownloading = false;
        emit isDownloadingChanged();
        
        NET_DVR_Logout(m_lUserID);
        m_lUserID = -1;
        
        QString summaryMsg = tr("LNG_00500").arg(m_convertedSegmentsCount).arg(m_totalSegmentsCount);
        m_statusText = summaryMsg;
        emit statusTextChanged();
        emit downloadFinished(true, summaryMsg);
        return;
    }

    const DownloadSegment &seg = m_segments.at(m_currentSegmentIndex);
    m_tempFilePath = seg.tempPath;
    m_finalFilePath = seg.finalPath;

    NET_DVR_PLAYCOND downloadCond;
    std::memset(&downloadCond, 0, sizeof(NET_DVR_PLAYCOND));
    downloadCond.dwChannel = static_cast<DWORD>(m_realSdkChannel);
    downloadCond.struStartTime.dwYear = seg.startTime.date().year();
    downloadCond.struStartTime.dwMonth = seg.startTime.date().month();
    downloadCond.struStartTime.dwDay = seg.startTime.date().day();
    downloadCond.struStartTime.dwHour = seg.startTime.time().hour();
    downloadCond.struStartTime.dwMinute = seg.startTime.time().minute();
    downloadCond.struStartTime.dwSecond = seg.startTime.time().second();

    downloadCond.struStopTime.dwYear = seg.endTime.date().year();
    downloadCond.struStopTime.dwMonth = seg.endTime.date().month();
    downloadCond.struStopTime.dwDay = seg.endTime.date().day();
    downloadCond.struStopTime.dwHour = seg.endTime.time().hour();
    downloadCond.struStopTime.dwMinute = seg.endTime.time().minute();
    downloadCond.struStopTime.dwSecond = seg.endTime.time().second();

    downloadCond.byStreamType = 0; // Main stream
    downloadCond.byCourseFile = 0;
    downloadCond.byDownload = 1;

    QFileInfo fileInfo(m_tempFilePath);
    QDir dir;
    if (!dir.mkpath(fileInfo.absolutePath())) {
        NET_DVR_Logout(m_lUserID);
        m_lUserID = -1;
        m_isDownloading = false;
        emit isDownloadingChanged();
        emit downloadFinished(false, tr("LNG_00499").arg(fileInfo.absolutePath()));
        return;
    }
    
    QFileInfo dirInfo(fileInfo.absolutePath());
    if (!dirInfo.isWritable()) {
        NET_DVR_Logout(m_lUserID);
        m_lUserID = -1;
        m_isDownloading = false;
        emit isDownloadingChanged();
        emit downloadFinished(false, tr("LNG_00498").arg(fileInfo.absolutePath()));
        return;
    }

    if (fileInfo.exists()) {
        QFile::remove(m_tempFilePath);
    }
    QByteArray pathBytes = QDir::toNativeSeparators(m_tempFilePath).toLocal8Bit();

    m_lFileHandle = NET_DVR_GetFileByTime_V40(m_lUserID, pathBytes.data(), &downloadCond);
    if (m_lFileHandle < 0) {
        NET_DVR_TIME startTimeOld;
        std::memset(&startTimeOld, 0, sizeof(NET_DVR_TIME));
        startTimeOld.dwYear = seg.startTime.date().year();
        startTimeOld.dwMonth = seg.startTime.date().month();
        startTimeOld.dwDay = seg.startTime.date().day();
        startTimeOld.dwHour = seg.startTime.time().hour();
        startTimeOld.dwMinute = seg.startTime.time().minute();
        startTimeOld.dwSecond = seg.startTime.time().second();
        
        NET_DVR_TIME stopTimeOld;
        std::memset(&stopTimeOld, 0, sizeof(NET_DVR_TIME));
        stopTimeOld.dwYear = seg.endTime.date().year();
        stopTimeOld.dwMonth = seg.endTime.date().month();
        stopTimeOld.dwDay = seg.endTime.date().day();
        stopTimeOld.dwHour = seg.endTime.time().hour();
        stopTimeOld.dwMinute = seg.endTime.time().minute();
        stopTimeOld.dwSecond = seg.endTime.time().second();
        
        m_lFileHandle = NET_DVR_GetFileByTime(m_lUserID, m_realSdkChannel, &startTimeOld, &stopTimeOld, pathBytes.data());
    }

    if (m_lFileHandle < 0) {
        int err = NET_DVR_GetLastError();
        NET_DVR_Logout(m_lUserID);
        m_lUserID = -1;
        m_isDownloading = false;
        emit isDownloadingChanged();
        emit downloadFinished(false, tr("LNG_00497").arg(m_currentSegmentIndex + 1).arg(err));
        return;
    }

    if (!NET_DVR_PlayBackControl_V40(m_lFileHandle, NET_DVR_PLAYSTART, nullptr, 0, nullptr, nullptr)) {
        NET_DVR_StopGetFile(m_lFileHandle);
        NET_DVR_Logout(m_lUserID);
        m_lFileHandle = -1;
        m_lUserID = -1;
        m_isDownloading = false;
        emit isDownloadingChanged();
        emit downloadFinished(false, tr("LNG_00496").arg(m_currentSegmentIndex + 1).arg(NET_DVR_GetLastError()));
        return;
    }

    m_progress = 0;
    m_lastFileSize = 0;
    m_stalledTicks = 0;
    m_ffmpegFallbackAttempted = false;
    emit progressChanged();
    emit overallProgressChanged();

    const bool useEncryptedTranscode = !m_streamKey.isEmpty() &&
                                       m_finalFilePath.endsWith(QStringLiteral(".mp4"), Qt::CaseInsensitive);
    if (useEncryptedTranscode) {
        m_statusText = tr("LNG_00815").arg(m_currentSegmentIndex + 1).arg(m_totalSegmentsCount);
        startEncryptedTranscode();
    } else {
        m_statusText = tr("LNG_00495").arg(m_currentSegmentIndex + 1).arg(m_totalSegmentsCount);
    }
    emit statusTextChanged();

    m_timer->start();
}

void HikvisionDownloader::startEncryptedTranscode()
{
    stopEncryptedTranscode(true);
    auto session = std::make_shared<EncryptedTranscodeSession>();
    session->tempPath = m_tempFilePath;
    session->finalPath = m_finalFilePath;
    session->keyBytes = m_streamKey.toUtf8();
    session->owner = this;
    m_encSession = session;
    session->start();
}

void HikvisionDownloader::stopEncryptedTranscode(bool wait)
{
    std::shared_ptr<EncryptedTranscodeSession> session = std::move(m_encSession);
    if (session) {
        session->owner = nullptr;
        session->stop(true, wait);
    }
}

void HikvisionDownloader::onEncryptedTranscodeFinished(bool ok, const QString &errorMsg)
{
    if (m_stopping || !m_isDownloading) {
        return;
    }
    stopEncryptedTranscode(true);
    if (ok) {
        finishSegmentConversionSuccess(true);
    } else {
        m_timer->stop();
        if (m_lFileHandle >= 0) {
            NET_DVR_StopGetFile(m_lFileHandle);
            m_lFileHandle = -1;
        }
        if (!m_tempFilePath.isEmpty()) {
            QFile::remove(m_tempFilePath);
        }
        handleConversionFailure(errorMsg.isEmpty() ? tr("LNG_00490") : errorMsg);
    }
}

void HikvisionDownloader::stopDownload()
{
    if (!m_isDownloading) return;

    m_stopping = true;
    m_timer->stop();
    m_segments.clear();

    // Stop any running on-the-fly decryption/encoding threads before removing temp file
    stopEncryptedTranscode(true);

    // Interrupt search thread if running
    {
        std::lock_guard<std::mutex> lock(m_searchMutex);
        if (m_searchThread) {
            m_searchThread->requestInterruption();
        }
    }

    if (m_ffmpegProcess->state() != QProcess::NotRunning) {
        m_ffmpegProcess->kill();
        m_ffmpegProcess->waitForFinished(1000);
        QFile::remove(m_tempFilePath);
        QFile::remove(m_finalFilePath);
    }

    if (m_lFileHandle >= 0) {
        NET_DVR_StopGetFile(m_lFileHandle);
        m_lFileHandle = -1;
    }

    // Clean up temporary download file if exists
    if (!m_tempFilePath.isEmpty()) {
        QFile::remove(m_tempFilePath);
    }

    if (m_lUserID >= 0) {
        NET_DVR_Logout(m_lUserID);
        m_lUserID = -1;
    }

    m_stopping = false;
    m_isDownloading = false;
    m_isConverting = false;
    emit isConvertingChanged();
    m_progress = 0;
    m_statusText = tr("LNG_00025");
    emit isDownloadingChanged();
    emit progressChanged();
    emit overallProgressChanged();
    emit statusTextChanged();
    emit downloadFinished(false, tr("LNG_00494"));
}

void HikvisionDownloader::checkProgress()
{
    if (m_lFileHandle < 0) return;

    qint64 currentSize = getActualFileSize(m_tempFilePath);
    qint64 diff = currentSize - m_lastFileSize;
    if (diff > 0) {
        g_networkBytesAccumulator.fetch_add(diff, std::memory_order_relaxed);
        m_lastFileSize = currentSize;
        m_stalledTicks = 0;
    } else if (currentSize > 0) {
        m_stalledTicks++;
    }

    int pos = NET_DVR_GetDownloadPos(m_lFileHandle);
    const bool sdkError = (pos < 0 || pos == 200);
    const bool stalledNearComplete = !sdkError && (currentSize > 4096) && (pos >= 90 && pos < 100 && m_stalledTicks >= 3);
    const bool stalledTimeout = !sdkError && (m_stalledTicks >= 30);

    if (pos == 100 || sdkError || stalledNearComplete || stalledTimeout) {
        m_timer->stop();
        NET_DVR_StopGetFile(m_lFileHandle);
        m_lFileHandle = -1;

        // Allow HCNetSDK worker thread to flush and close the file handle on Windows
        QThread::msleep(50);

        qint64 finalSize = getActualFileSize(m_tempFilePath);
        qint64 finalDiff = finalSize - m_lastFileSize;
        if (finalDiff > 0) {
            g_networkBytesAccumulator.fetch_add(finalDiff, std::memory_order_relaxed);
            m_lastFileSize = finalSize;
        }

        if (sdkError || stalledTimeout) {
            qWarning() << "[HikDownloader] Segment download failed or timed out. pos=" << pos
                       << "sdkErr=" << NET_DVR_GetLastError()
                       << "stalledTicks=" << m_stalledTicks
                       << "finalSize=" << finalSize;
        }

        const bool isSuccess = !sdkError && (finalSize > 0) && (pos == 100 || stalledNearComplete);

        if (isSuccess) {
            m_progress = 100;
            emit progressChanged();
            emit overallProgressChanged();

            if (m_encSession) {
                m_isConverting = true;
                emit isConvertingChanged();
                m_statusText = tr("LNG_00493").arg(m_currentSegmentIndex + 1).arg(m_totalSegmentsCount);
                emit statusTextChanged();
                m_encSession->downloadFinished.store(true);
                m_encSession->queueCv.notify_all();
                if (m_encSession->encoderDone.load() && !m_encSession->completionNotified.exchange(true)) {
                    const bool encOk = getActualFileSize(m_finalFilePath) > 0;
                    onEncryptedTranscodeFinished(encOk, encOk ? QString() : tr("LNG_00816"));
                }
            } else {
                startConversion();
            }
        } else {
            stopEncryptedTranscode(true);
            if (m_lUserID >= 0) {
                NET_DVR_Logout(m_lUserID);
                m_lUserID = -1;
            }
            if (!m_tempFilePath.isEmpty()) {
                QFile::remove(m_tempFilePath);
            }
            m_isDownloading = false;
            m_isConverting = false;
            emit isConvertingChanged();
            m_progress = 0;
            emit isDownloadingChanged();
            emit progressChanged();
            emit overallProgressChanged();
            emit downloadFinished(false, tr("LNG_00492").arg(m_currentSegmentIndex + 1));
        }
    } else if (pos >= 0 && pos < 100) {
        if (m_progress != pos) {
            m_progress = pos;
            emit progressChanged();
            emit overallProgressChanged();
        }
    }
}

void HikvisionDownloader::startConversion()
{
    if (!m_finalFilePath.endsWith(QStringLiteral(".mp4"), Qt::CaseInsensitive)) {
        finishSegmentConversionSuccess(false);
        return;
    }

    m_isConverting = true;
    m_ffmpegFallbackAttempted = false;
    emit isConvertingChanged();
    m_statusText = tr("LNG_00493").arg(m_currentSegmentIndex + 1).arg(m_totalSegmentsCount);
    emit statusTextChanged();

    const QString ffmpegBin = resolveFfmpegExecutable();
    QStringList args;
    args << QStringLiteral("-y")
         << QStringLiteral("-fflags") << QStringLiteral("+genpts")
         << QStringLiteral("-i") << QDir::toNativeSeparators(m_tempFilePath)
         << QStringLiteral("-c:v") << QStringLiteral("copy")
         << QStringLiteral("-c:a") << QStringLiteral("aac")
         << QDir::toNativeSeparators(m_finalFilePath);
    m_ffmpegProcess->start(ffmpegBin, args);
}

void HikvisionDownloader::finishSegmentConversionSuccess(bool removeTempFile)
{
    m_isConverting = false;
    emit isConvertingChanged();

    if (removeTempFile && !m_tempFilePath.isEmpty()) {
        QFile::remove(m_tempFilePath);
    }
    m_convertedSegmentsCount++;
    m_currentSegmentIndex++;
    m_statusText = tr("LNG_00491").arg(m_convertedSegmentsCount).arg(m_totalSegmentsCount);
    emit statusTextChanged();

    startNextSegment();
}

void HikvisionDownloader::handleConversionFailure(const QString &reason)
{
    m_isConverting = false;
    emit isConvertingChanged();
    m_isDownloading = false;
    emit isDownloadingChanged();
    if (m_lUserID >= 0) {
        NET_DVR_Logout(m_lUserID);
        m_lUserID = -1;
    }
    emit downloadFinished(false, tr("LNG_00489").arg(m_currentSegmentIndex + 1).arg(reason.left(100)));
}

void HikvisionDownloader::onFfmpegError(QProcess::ProcessError error)
{
    if (m_stopping || !m_isConverting) {
        return;
    }
    if (error == QProcess::FailedToStart) {
        if (remuxPsToMp4InProcess(m_tempFilePath, m_finalFilePath)) {
            finishSegmentConversionSuccess(true);
        } else {
            handleConversionFailure(tr("LNG_00490"));
        }
    }
}

void HikvisionDownloader::onFfmpegFinished(int exitCode, QProcess::ExitStatus exitStatus)
{
    if (m_stopping || !m_isConverting) {
        return;
    }

    if (exitStatus == QProcess::NormalExit && exitCode == 0 && getActualFileSize(m_finalFilePath) > 0) {
        finishSegmentConversionSuccess(true);
        return;
    }

    // Retry once without audio (-c:v copy -an) if the audio track in the PS container failed to decode
    if (!m_ffmpegFallbackAttempted) {
        m_ffmpegFallbackAttempted = true;
        const QString ffmpegBin = resolveFfmpegExecutable();
        QStringList args;
        args << QStringLiteral("-y")
             << QStringLiteral("-fflags") << QStringLiteral("+genpts")
             << QStringLiteral("-i") << QDir::toNativeSeparators(m_tempFilePath)
             << QStringLiteral("-c:v") << QStringLiteral("copy")
             << QStringLiteral("-an")
             << QDir::toNativeSeparators(m_finalFilePath);
        m_ffmpegProcess->start(ffmpegBin, args);
        return;
    }

    // Fall back to in-process libavformat remuxing
    if (remuxPsToMp4InProcess(m_tempFilePath, m_finalFilePath)) {
        finishSegmentConversionSuccess(true);
        return;
    }

    QByteArray stderrOutput = m_ffmpegProcess->readAllStandardError();
    QString shortError = QString::fromUtf8(stderrOutput.trimmed());
    if (shortError.isEmpty()) {
        shortError = tr("LNG_00490");
    } else {
        QStringList lines = shortError.split('\n');
        if (!lines.isEmpty()) {
            shortError = lines.last().trimmed();
            if (shortError.isEmpty() && lines.size() > 1) {
                shortError = lines[lines.size() - 2].trimmed();
            }
        }
    }
    handleConversionFailure(shortError);
}
