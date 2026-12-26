#ifndef QMLAVDECODER_H
#define QMLAVDECODER_H

extern "C" {
#include <libavutil/time.h>
}

#include <atomic>
#include <QMutex>
#include <QVideoSurfaceFormat>
#include <QAudioOutput>

#include "qmlavthread.h"
#include "qmlavresampler.h"

extern "C" {
#include <libavutil/hwcontext.h>
}

struct AVCodecContext;

class QmlAVMediaContextHolder;
class QmlAVOptions;
class QmlAVFrame;
class QmlAVHWOutput;

class QmlAVDecoder
{
public:
    struct Clock {
        QmlAVReleaseAcquireAtomic<int64_t> startTime = 0;
        QmlAVRelaxedAtomic<bool> realTime = true;
        QmlAVReleaseAcquireAtomic<int64_t> leftPts = 0; // PTS of the last destructed frame

        static int64_t now() { return av_gettime_relative(); }
    };

    struct Counters {
        QmlAVRelaxedAtomic<uint32_t> packetsDecoded = 0;
        QmlAVRelaxedAtomic<uint32_t> framesDecoded = 0;
        QmlAVRelaxedAtomic<uint32_t> framesDiscarded = 0;

    protected:
        QmlAVReleaseAcquireAtomic<int> frameQueueLength = 0;

        friend class QmlAVDecoder;
        friend class QmlAVFrame;
    };

    enum Type {
        TypeUnknown,
        TypeVideo,
        TypeAudio
    };

protected:
    QmlAVDecoder(QmlAVMediaContextHolder *context, Type type = TypeUnknown);

public:
    virtual ~QmlAVDecoder();

    Type type() const { return m_type; }
    QString typeName() const { return m_type == TypeVideo ? "Video" : "Audio"; }

    bool open(const AVStream *avStream, const QmlAVOptions &avOptions);
    bool isOpen() const;
    QString name() const;
    const AVStream *stream() const { return m_avStream; }
    int streamIndex() const { return m_avStream ? m_avStream->index : -1; }

    bool decodeAVPacket(const AVPacketPtr &avPacket);

    void requestInterrupt(bool wait = false) { m_thread.requestInterrupt(wait); }
    void waitForEmptyPacketQueue() { m_threadTask.argsQueue()->waitForEmpty(); }

    int packetQueueLength() const { return m_threadTask.argsQueue()->length(); }
    int frameQueueLength() const { return m_counters.frameQueueLength; }

    void setKeyFramesOnly(bool enabled) {
        const bool prev = m_keyFramesOnly.exchange(enabled, std::memory_order_relaxed);
        if (prev && !enabled) {
            requestResumeSync();
        }
    }
    void setFastDecode(bool enabled) { m_fastDecode.store(enabled, std::memory_order_relaxed); }
    void setSkipNonRef(bool enabled) { m_skipNonRef.store(enabled, std::memory_order_relaxed); }
    void requestResumeSync() { m_needResumeSync.store(true, std::memory_order_release); }

    auto &counters() { return m_counters; }
    const auto &counters() const { return m_counters; }

signals:
    void frameFinished(const std::shared_ptr<QmlAVFrame> frame);

protected:
    QmlAVLoopController worker(const AVPacketPtr &avPacket);

    virtual bool initVideoDecoder([[maybe_unused]] const QmlAVOptions &avOptions) { return true; }
    virtual bool onHwOpenFailed() { return false; }
    virtual bool tryFallbackToSoftware([[maybe_unused]] bool invalidateDevice) { return false; }
    virtual bool isHwDecoderConfigured() const { return false; }
    virtual void noteDecodeError() {}
    virtual const std::shared_ptr<QmlAVFrame> makeFrame([[maybe_unused]] const AVFramePtr &avFrame,
                                                        [[maybe_unused]] const std::shared_ptr<QmlAVMediaContextHolder> &context) const {
        // NOTE: Cannot be pure virtual!
        // A stub method called on an early (static) binding when the destructor is executed.
        return {};
    }

    bool reopenSoftwareCodec();

protected:
    AVCodecContext *m_avCodecCtx;
    QMLAVSoftLimit<double> m_frameQueueLimit;

private:
    Type m_type;
    // We do not use std::weak_ptr so that the class instance can be created in the constructor
    QmlAVMediaContextHolder *m_context;

    const AVStream *m_avStream;
    const AVCodec *m_avCodec = nullptr;

    QmlAVThreadTask<decltype(&QmlAVDecoder::worker)> m_threadTask;
    QmlAVThreadLiveController<QmlAVLoopController> m_thread;

    Counters m_counters;
    std::atomic<bool> m_keyFramesOnly{false};
    std::atomic<bool> m_fastDecode{false};
    std::atomic<bool> m_skipNonRef{false};
    std::atomic<bool> m_needResumeSync{false};
    int m_resumeDroppedPackets = 0;
};

class QmlAVVideoDecoder final : public QmlAVDecoder
{
public:
    QmlAVVideoDecoder(QmlAVMediaContextHolder *context);
    ~QmlAVVideoDecoder() override;

    std::shared_ptr<QmlAVHWOutput> hwOutput() const { return m_hwOutput; }
    bool isHwActive() const { return m_hwActive.load(std::memory_order_relaxed); }
    QString hwDecoderName() const;
    QString codecDisplayName() const;
    double estimatedVramMB() const { return m_estimatedVramKB.load(std::memory_order_relaxed) / 1024.0; }

    static bool decodedWithin(bool hardware, int64_t ms);

protected:
    bool initVideoDecoder(const QmlAVOptions &avOptions) override;
    bool onHwOpenFailed() override;
    bool tryFallbackToSoftware(bool invalidateDevice) override;
    bool isHwDecoderConfigured() const override { return m_holdsHwSlot || m_hwDeviceType != AV_HWDEVICE_TYPE_NONE; }
    void noteDecodeError() override;
    static AVPixelFormat negotiatePixelFormatCb(struct AVCodecContext *avCodecCtx, const AVPixelFormat *avCodecPixelFormats);
    const std::shared_ptr<QmlAVFrame> makeFrame(const AVFramePtr &avFrame, const std::shared_ptr<QmlAVMediaContextHolder> &context) const override;

private:
    void releaseHwResources(bool invalidateDevice);

    std::shared_ptr<QmlAVHWOutput> m_hwOutput;
    AVHWDeviceType m_hwDeviceType = AV_HWDEVICE_TYPE_NONE;
    bool m_holdsHwSlot = false;
    mutable std::atomic<bool> m_hwActive{false};
    mutable std::atomic<bool> m_deliveredHwFrame{false};
    mutable std::atomic<int> m_consecutiveHwErrors{0};
    mutable std::atomic<int> m_estimatedVramKB{0};
    mutable QString m_hwDecoderName;
    mutable QString m_codecDisplayName;
    mutable QMutex m_metaMutex;
};

class QmlAVAudioDecoder final : public QmlAVDecoder
{
public:
    QmlAVAudioDecoder(QmlAVMediaContextHolder *context);

    auto &resampler() { return m_resampler; }

protected:
    std::shared_ptr<QmlAVFrame> const makeFrame(const AVFramePtr &avFrame, const std::shared_ptr<QmlAVMediaContextHolder> &context) const override;

private:
    QmlAVResampler m_resampler;
};

#endif // QMLAVDECODER_H
