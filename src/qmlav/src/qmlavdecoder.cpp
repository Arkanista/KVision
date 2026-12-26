#include "qmlavdecoder.h"
#include "qmlavdemuxer.h"
#include "qmlavoptions.h"
#include "qmlavframe.h"
#include "qmlavhwoutput.h"

extern "C" {
#include <libavformat/avformat.h>
#include <libavcodec/avcodec.h>
#include <libavutil/hwcontext.h>
}

#include <chrono>
#include <QMutexLocker>

#define PACKETS_LIMIT 64
#define VIDEO_FRAMES_LIMIT 8
#define AUDIO_FRAMES_LIMIT 32

namespace {
// Time of the last decoded video frame across all streams: [0] = CPU, [1] = GPU
std::atomic<int64_t> s_lastVideoFrameMs[2] = {{0}, {0}};

int64_t steadyNowMs()
{
    return std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::steady_clock::now().time_since_epoch()).count();
}
}

QmlAVDecoder::QmlAVDecoder(QmlAVMediaContextHolder *context, Type type)
    : m_avCodecCtx(nullptr)
    , m_type(type)
    , m_context(context)
    , m_avStream(nullptr)
    , m_threadTask(&QmlAVDecoder::worker)
{
    qRegisterMetaType<std::shared_ptr<QmlAVFrame>>();

    m_thread = m_threadTask.getLiveController();
    m_threadTask.argsQueue()->setProducerLimit(PACKETS_LIMIT);
}

QmlAVDecoder::~QmlAVDecoder()
{
    m_thread.requestInterrupt(true);
    avcodec_free_context(&m_avCodecCtx);
}

bool QmlAVDecoder::open(const AVStream *avStream, const QmlAVOptions &avOptions)
{
    int ret;

    if (m_avCodecCtx) {
        return false;
    }

    const AVCodec *codec = avOptions.avCodec(avStream->codecpar);
    if (codec) {
        m_avCodecCtx = avcodec_alloc_context3(codec);
        if (!m_avCodecCtx) {
            logWarning() << "Unable allocate codec context";
            return false;
        }

        ret = avcodec_parameters_to_context(m_avCodecCtx, avStream->codecpar);
        if (ret < 0) {
            logWarning() << QString("Unable fill codec context: \"%1\" (%2)").arg(av_err2str(ret)).arg(ret);
            return false;
        }

        m_avStream = avStream;
        m_avCodec = codec;
        m_avCodecCtx->thread_count = 1; // Prevent thread explosion on high-core-count machines
        if (m_type == TypeVideo && m_fastDecode.load(std::memory_order_relaxed) && avOptions.avHWDeviceType() == AV_HWDEVICE_TYPE_NONE) {
            m_avCodecCtx->flags2 |= AV_CODEC_FLAG2_FAST;
        }

        if (!initVideoDecoder(avOptions)) {
            return false;
        }

        AVDictionaryPtr opts = static_cast<AVDictionaryPtr>(avOptions);
        ret = avcodec_open2(m_avCodecCtx, codec, opts);
        if (ret < 0) {
            if (isHwDecoderConfigured() && onHwOpenFailed()) {
                return true;
            }
            logWarning() << QString("Unable initialize codec context: \"%1\" (%2)").arg(av_err2str(ret)).arg(ret);
            return false;
        }

        logDebug() << "avcodec_open2() options ignored: " << QmlAV::Quote << opts.toString();

        return true;
    }

    return false;
}

bool QmlAVDecoder::reopenSoftwareCodec()
{
    if (!m_avStream || !m_avCodec) {
        return false;
    }
    if (m_avCodecCtx) {
        avcodec_free_context(&m_avCodecCtx);
    }
    m_avCodecCtx = avcodec_alloc_context3(m_avCodec);
    if (!m_avCodecCtx) {
        return false;
    }
    if (avcodec_parameters_to_context(m_avCodecCtx, m_avStream->codecpar) < 0) {
        avcodec_free_context(&m_avCodecCtx);
        return false;
    }
    m_avCodecCtx->thread_count = 1;
    if (m_type == TypeVideo && m_fastDecode.load(std::memory_order_relaxed)) {
        m_avCodecCtx->flags2 |= AV_CODEC_FLAG2_FAST;
    }
    if (avcodec_open2(m_avCodecCtx, m_avCodec, nullptr) < 0) {
        avcodec_free_context(&m_avCodecCtx);
        return false;
    }
    return true;
}

bool QmlAVDecoder::isOpen() const
{
    return m_avCodecCtx && avcodec_is_open(m_avCodecCtx) && m_thread.isRunning();
}

QString QmlAVDecoder::name() const
{
    return isOpen() ? m_avCodecCtx->codec->name : "";
}

bool QmlAVDecoder::decodeAVPacket(const AVPacketPtr &avPacket)
{
    if (isOpen()) {
        m_threadTask(this, avPacket);
        return true;
    }

    return false;
}

QmlAVLoopController QmlAVDecoder::worker(const AVPacketPtr &avPacket)
{
    AVFramePtr avFrame;

    assert(m_avCodecCtx);

    if (m_type == TypeVideo && m_needResumeSync.load(std::memory_order_acquire)) {
        const bool isKey = avPacket && (avPacket->flags & AV_PKT_FLAG_KEY);
        if (!isKey && m_resumeDroppedPackets < 120) {
            m_resumeDroppedPackets++;
            return QmlAVLoopController::Continue;
        }
        avcodec_flush_buffers(m_avCodecCtx);
        m_resumeDroppedPackets = 0;
        m_needResumeSync.store(false, std::memory_order_release);
    }

    // Get available frame from the decoder
    int ret = avcodec_receive_frame(m_avCodecCtx, avFrame);
    if (ret < 0) {
        // Those two return values are special and mean there is no output
        // frame available, but there were no errors during decoding.
        if (ret != AVERROR_EOF && ret != AVERROR(EAGAIN)) {
            logWarning() << QString("Unable to read decoded frame: \"%1\" (%2)").arg(av_err2str(ret)).arg(ret);
            if (isHwDecoderConfigured() && ret != AVERROR_INVALIDDATA) {
                noteDecodeError();
            }
        }

        // Apply live performance tuning for video streams without reconnecting
        if (m_type == TypeVideo) {
            const bool keyOnly = m_keyFramesOnly.load(std::memory_order_relaxed);
            if (keyOnly && avPacket && !(avPacket->flags & AV_PKT_FLAG_KEY)) {
                return QmlAVLoopController::Continue;
            }
            const bool fast = !isHwDecoderConfigured() && m_fastDecode.load(std::memory_order_relaxed);
            m_avCodecCtx->skip_loop_filter = fast ? AVDISCARD_ALL : AVDISCARD_DEFAULT;
            m_avCodecCtx->skip_frame = keyOnly
                ? AVDISCARD_NONKEY
                : (m_skipNonRef.load(std::memory_order_relaxed) ? AVDISCARD_NONREF : AVDISCARD_DEFAULT);
        }

        // Submit the packet to the decoder
        ret = avcodec_send_packet(m_avCodecCtx, avPacket);
        if (ret < 0) {
            logWarning() << QString("Unable send packet to decoder: \"%1\" (%2)").arg(av_err2str(ret)).arg(ret);
            if (isHwDecoderConfigured() && ret != AVERROR(EAGAIN) && ret != AVERROR_INVALIDDATA) {
                noteDecodeError();
            }
        } else {
            m_counters.packetsDecoded++;
        }

        return QmlAVLoopController::Continue;
    } else {
        if (m_frameQueueLimit.addValue(frameQueueLength())) {

            auto f = makeFrame(avFrame, m_context->shared_from_this());
            if (f && f->isValid()) {
                m_counters.framesDecoded++;
                m_context->demuxer->frameHandler(f);

                if (!m_context->clock.realTime) {
                    // Primitive syncing for local playback
                    auto presentTime = m_context->demuxer->startTime() + f->pts() - f->startPts();
                    return QmlAVLoopController(QmlAVLoopController::Retry, presentTime - Clock::now());
                }
            }
        } else {
            m_counters.framesDiscarded++;
            logDebug() << QString("Exceeding %1 frame queue limit: ").arg(typeName()) << m_frameQueueLimit;
        }
    }

    return QmlAVLoopController::Retry;
}

QmlAVVideoDecoder::QmlAVVideoDecoder(QmlAVMediaContextHolder *context)
    : QmlAVDecoder(context, TypeVideo)
{   
    m_frameQueueLimit.setLimit(VIDEO_FRAMES_LIMIT);
}

QmlAVVideoDecoder::~QmlAVVideoDecoder()
{
    if (m_avCodecCtx) {
        av_buffer_unref(&m_avCodecCtx->hw_device_ctx);
    }
    releaseHwResources(false);
}

void QmlAVVideoDecoder::releaseHwResources(bool invalidateDevice)
{
    if (invalidateDevice && m_hwDeviceType != AV_HWDEVICE_TYPE_NONE) {
        QmlAVHWDevice::invalidate(m_hwDeviceType);
    }
    if (m_holdsHwSlot) {
        QmlAVHWDevice::releaseSlot();
        m_holdsHwSlot = false;
    }
    m_hwDeviceType = AV_HWDEVICE_TYPE_NONE;
    m_hwOutput.reset();
    m_hwActive.store(false, std::memory_order_relaxed);
    QMutexLocker locker(&m_metaMutex);
    m_hwDecoderName.clear();
}

bool QmlAVVideoDecoder::initVideoDecoder(const QmlAVOptions &avOptions)
{
    if (!m_avCodecCtx) {
        return false;
    }

    {
        QMutexLocker locker(&m_metaMutex);
        m_codecDisplayName = (m_avCodecCtx->codec && m_avCodecCtx->codec->name)
            ? QString::fromLatin1(m_avCodecCtx->codec->name).toUpper()
            : QString();
    }

    m_avCodecCtx->get_format = negotiatePixelFormatCb;

    AVHWDeviceType avHWDeviceType = avOptions.avHWDeviceType();
    if (avHWDeviceType != AV_HWDEVICE_TYPE_NONE) {
        if (!QmlAVHWDevice::tryAcquireSlot(avOptions.hwAccelPriority())) {
            logWarning() << "[GPU] Active HW decoder limit reached (" << QmlAVHWDevice::maxActiveDecoders() << ") - falling back to CPU decoding";
            return true;
        }
        m_holdsHwSlot = true;

        AVDictionaryPtr opts;
        AVBufferRef *avHWDeviceCtx = nullptr;

        m_hwOutput = avOptions.hwOutput();
        if (m_hwOutput && m_hwOutput->type() == QmlAVHWOutput::TypeVAAPI_GLX) {
            // NOTE: The X11 windowing subsystem can also be initialized in the "QmlAVHWOutput_VAAPI_GLX" module manually
            opts.set("connection_type", "x11");
        }

        // Share a single HW device across all cameras unless VAAPI-GLX output requires its own X11 device
        if (!m_hwOutput) {
            avHWDeviceCtx = QmlAVHWDevice::acquire(avHWDeviceType);
        } else if (av_hwdevice_ctx_create(&avHWDeviceCtx, avHWDeviceType, nullptr, opts, 0) < 0) {
            avHWDeviceCtx = nullptr;
        }

        if (!avHWDeviceCtx) {
            logWarning() << "Failed to create specified HW device - falling back to software decoding";
            releaseHwResources(false);
            return true;
        }

        // NOTE: This field should be set before avcodec_open2() is called and must not be written to thereafter
        m_avCodecCtx->hw_device_ctx = av_buffer_ref(avHWDeviceCtx);
        // Keep HW surface queue tight to lower VRAM footprint per live camera
        constexpr int kHwVideoFramesLimit = 3;
        m_frameQueueLimit.setLimit(kHwVideoFramesLimit);
        m_avCodecCtx->extra_hw_frames = kHwVideoFramesLimit + 2;
        m_hwDeviceType = avHWDeviceType;
        {
            QMutexLocker locker(&m_metaMutex);
            m_hwDecoderName = QmlAVHWDevice::displayName(avHWDeviceType);
        }

        av_buffer_unref(&avHWDeviceCtx);
    }

    return true;
}

bool QmlAVVideoDecoder::onHwOpenFailed()
{
    logWarning() << "[GPU] Failed to open hardware decoder - falling back to software decoding";
    QmlAVHWDevice::reportAllocationFailure();
    return tryFallbackToSoftware(false);
}

bool QmlAVVideoDecoder::tryFallbackToSoftware(bool invalidateDevice)
{
    releaseHwResources(invalidateDevice);
    m_frameQueueLimit.setLimit(VIDEO_FRAMES_LIMIT);
    if (!reopenSoftwareCodec()) {
        return false;
    }
    m_deliveredHwFrame.store(false, std::memory_order_relaxed);
    m_consecutiveHwErrors.store(0, std::memory_order_relaxed);
    return true;
}

void QmlAVVideoDecoder::noteDecodeError()
{
    const int errs = ++m_consecutiveHwErrors;
    if (errs >= 12) {
        const bool invalidateDev = !m_deliveredHwFrame.load(std::memory_order_relaxed);
        logWarning() << "[GPU] Repeated hardware decode errors (" << errs << ") - falling back to CPU decoding"
                     << (invalidateDev ? " and invalidating cached HW device" : "");
        QmlAVHWDevice::reportAllocationFailure();
        tryFallbackToSoftware(invalidateDev);
    }
}

QString QmlAVVideoDecoder::hwDecoderName() const
{
    QMutexLocker locker(&m_metaMutex);
    return m_hwDecoderName;
}

QString QmlAVVideoDecoder::codecDisplayName() const
{
    QMutexLocker locker(&m_metaMutex);
    return m_codecDisplayName;
}

bool QmlAVVideoDecoder::decodedWithin(bool hardware, int64_t ms)
{
    const int64_t last = s_lastVideoFrameMs[hardware ? 1 : 0].load(std::memory_order_relaxed);
    return last != 0 && (steadyNowMs() - last) <= ms;
}

// NOTE: The default FFmpeg implementation for this callback can be seen as equal or even superior.
// See libavcodec/decode.c: avcodec_default_get_format()
AVPixelFormat QmlAVVideoDecoder::negotiatePixelFormatCb(AVCodecContext *avCodecCtx, const AVPixelFormat *avCodecPixelFormats)
{
    if (avCodecCtx->hw_device_ctx) {
        AVHWDeviceContext *hwDeviceCtx = reinterpret_cast<AVHWDeviceContext *>(avCodecCtx->hw_device_ctx->data);

        for (int i = 0; const AVCodecHWConfig *config = avcodec_get_hw_config(avCodecCtx->codec, i); ++i) {
            if (config->methods & AV_CODEC_HW_CONFIG_METHOD_HW_DEVICE_CTX &&
                config->device_type == hwDeviceCtx->type) {

                for (int i = 0; avCodecPixelFormats[i] != AV_PIX_FMT_NONE; ++i) {
                    if (avCodecPixelFormats[i] == config->pix_fmt) {
                        return avCodecPixelFormats[i];
                    }
                }
            }
        }
    }

    // Choose the first suitable entry if the HW format matching failed or the HW device context was not provided
    for (int i = 0; avCodecPixelFormats[i] != AV_PIX_FMT_NONE; ++i) {
        if (QmlAVPixelFormat(avCodecPixelFormats[i]).isQtNative()) {
            return avCodecPixelFormats[i];
        }
    }

    // NOTE: If we do reach this point, the codec will modify "avCodecPixelFormats[]" until it is satisfied
    return *avCodecPixelFormats;
}

const std::shared_ptr<QmlAVFrame> QmlAVVideoDecoder::makeFrame(const AVFramePtr &avFrame, const std::shared_ptr<QmlAVMediaContextHolder> &context) const
{
    const bool isHw = (avFrame->hw_frames_ctx != nullptr);
    s_lastVideoFrameMs[isHw ? 1 : 0].store(steadyNowMs(), std::memory_order_relaxed);
    m_hwActive.store(isHw, std::memory_order_relaxed);
    if (isHw) {
        m_deliveredHwFrame.store(true, std::memory_order_relaxed);
        m_consecutiveHwErrors.store(0, std::memory_order_relaxed);
    }
    if (avFrame->width > 0 && avFrame->height > 0) {
        double vramKB = (static_cast<double>(avFrame->width) * static_cast<double>(avFrame->height) * 4.0) / 1024.0;
        if (isHw && avFrame->hw_frames_ctx->data) {
            const auto *hwfc = reinterpret_cast<const AVHWFramesContext *>(avFrame->hw_frames_ctx->data);
            const int pool = hwfc->initial_pool_size > 0 ? hwfc->initial_pool_size : (VIDEO_FRAMES_LIMIT + 8);
            const double bpp = (hwfc->sw_format == AV_PIX_FMT_P010LE || hwfc->sw_format == AV_PIX_FMT_P010BE) ? 3.0 : 1.5;
            vramKB += (static_cast<double>(avFrame->width) * static_cast<double>(avFrame->height) * bpp * pool) / 1024.0;
        }
        m_estimatedVramKB.store(static_cast<int>(vramKB + 0.5), std::memory_order_relaxed);
    }
    return std::make_shared<QmlAVVideoFrame>(avFrame, context);
}

QmlAVAudioDecoder::QmlAVAudioDecoder(QmlAVMediaContextHolder *context)
    : QmlAVDecoder(context, TypeAudio)
{
    m_frameQueueLimit.setLimit(AUDIO_FRAMES_LIMIT);
}

const std::shared_ptr<QmlAVFrame> QmlAVAudioDecoder::makeFrame(const AVFramePtr &avFrame, const std::shared_ptr<QmlAVMediaContextHolder> &context) const
{
    return std::make_shared<QmlAVAudioFrame>(avFrame, context);
}
