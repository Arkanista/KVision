#include "qmlavplayer.h"
#include <QDateTime>
#include <QDebug>
#include <QImage>
#include <atomic>
#include <chrono>

static std::atomic<int> s_qmlAvPlayerCount{0};

static double steadyNowMsDouble()
{
    return std::chrono::duration<double, std::milli>(
        std::chrono::steady_clock::now().time_since_epoch()).count();
}

QmlAVPlayer::QmlAVPlayer(QObject *parent)
    : QObject(parent)
    , m_complete(false)
    , m_demuxer(nullptr)
    , m_videoSurface(nullptr)
    , m_audioOutput(nullptr)
{
    int current = ++s_qmlAvPlayerCount;
    if (qgetenv("CCTV_DEBUG_MEMORY") == "1")
        qDebug() << "[MEM-TRACK] Created QmlAVPlayer. Total active:" << current;

    qRegisterMetaType<QList<QVideoFrame::PixelFormat>>();

    m_playTimer.setSingleShot(true);
    connect(&m_playTimer, &QTimer::timeout, this, &QmlAVPlayer::play);
}

QmlAVPlayer::~QmlAVPlayer()
{
    int current = --s_qmlAvPlayerCount;
    if (qgetenv("CCTV_DEBUG_MEMORY") == "1")
        qDebug() << "[MEM-TRACK] Destroyed QmlAVPlayer. Total active:" << current;

    stop();
    if (m_audioOutput) {
        delete m_audioOutput;
        m_audioOutput = nullptr;
    }
}

void QmlAVPlayer::componentComplete()
{
    if (m_autoPlay) {
        play();
    } else if (m_autoLoad) {
        load();
    }

    m_complete = true;
}

double QmlAVPlayer::bytesRead() const
{
    double val = m_demuxer ? static_cast<double>(m_demuxer->bytesRead()) : 0.0;
    qDebug() << "QmlAVPlayer::bytesRead:" << val;
    return val;
}

void QmlAVPlayer::play()
{
    logDebug() << "play()";

    if (load()) {
        m_demuxer->start();
    }
}

void QmlAVPlayer::stop()
{
    stopInternal(true);
}

void QmlAVPlayer::stopInternal(bool resetStatusToNoMedia)
{
    m_playTimer.stop();

    if (resetStatusToNoMedia) {
        setStatus(QMediaPlayer::NoMedia);
    }

    bool wasStopped = (m_playbackState == QMediaPlayer::StoppedState);
    if (!wasStopped) {
        qDebug() << "[QmlAVPlayer]" << this << "stop() called from state:" << m_playbackState << "source:" << m_source.toDisplayString();
    }

    if (m_demuxer) {
        disconnect(m_demuxer, nullptr, this, nullptr);
        delete m_demuxer;
        m_demuxer = nullptr;
    }
    
    if (wasStopped) {
        return;
    }

    if (m_videoSurface) {
        if (m_videoSurface->isActive()) {
            m_videoSurface->stop();
        }
        QVideoSurfaceFormat format(QSize(1, 1), QVideoFrame::Format_RGB32);
        m_videoSurface->start(format);
        
        QImage blackImg(1, 1, QImage::Format_RGB32);
        blackImg.fill(Qt::black);
        QVideoFrame blackFrame(blackImg);
        m_videoSurface->present(blackFrame);
    }

    if (m_audioOutput) {
        m_audioOutput->stop();
        delete m_audioOutput;
        m_audioOutput = nullptr;
    }

    m_audioIODevice.clear();
    if (m_fps != 0) {
        m_fps = 0;
        m_fpsCounter = 0;
        m_lastFpsTime = 0;
        emit fpsChanged();
    }
    m_nextPresentMs = 0.0;
    if (m_hwDecoding || m_hwDecoderName != QLatin1String("Software") || !m_videoCodecName.isEmpty() || m_estimatedVramMB != 0.0) {
        m_hwDecoding = false;
        m_hwDecoderName = QStringLiteral("Software");
        m_videoCodecName.clear();
        m_estimatedVramMB = 0.0;
        emit decodingInfoChanged();
    }

    setPlaybackState(QMediaPlayer::StoppedState);
    setHasVideo(false);
    setHasAudio(false);
    setFramePresented(false);
}

void QmlAVPlayer::setVideoSurface(QAbstractVideoSurface *surface)
{
    qDebug() << "[QmlAVPlayer]" << this << "setVideoSurface old:" << m_videoSurface << "new:" << surface << "playbackState:" << m_playbackState;
    if (m_videoSurface != surface) {
        if (m_videoSurface && m_videoSurface->isActive()) {
            m_videoSurface->stop();
        }
        m_videoSurface = surface;
    }
}

void QmlAVPlayer::frameHandler(const std::shared_ptr<QmlAVFrame> frame)
{
    if (!m_demuxer) {
        return;
    }
    if (m_playbackState == QMediaPlayer::PlayingState) {
        if (frame->type() == QmlAVFrame::TypeVideo) {
            auto vf = std::static_pointer_cast<QmlAVVideoFrame>(frame);
            if (auto vdec = vf->decoder<QmlAVVideoDecoder>()) {
                const bool hw = vdec->isHwActive();
                const QString drv = hw ? vdec->hwDecoderName() : QStringLiteral("Software");
                const QString codec = vdec->codecDisplayName();
                const double vramRounded = qRound(vdec->estimatedVramMB() * 10.0) / 10.0;
                if (m_hwDecoding != hw || m_hwDecoderName != drv || m_videoCodecName != codec || qAbs(m_estimatedVramMB - vramRounded) >= 0.05) {
                    m_hwDecoding = hw;
                    m_hwDecoderName = drv;
                    m_videoCodecName = codec;
                    m_estimatedVramMB = vramRounded;
                    emit decodingInfoChanged();
                }
            }
            if (m_pauseVideoPresentation) {
                return;
            }
            if (m_maxPresentationFps > 0) {
                const double nowMs = steadyNowMsDouble();
                const double intervalMs = 1000.0 / static_cast<double>(m_maxPresentationFps);
                if (m_nextPresentMs > 0.0 && nowMs < m_nextPresentMs) {
                    return;
                }
                if (m_nextPresentMs <= 0.0 || (nowMs - m_nextPresentMs) > intervalMs * 2.0) {
                    m_nextPresentMs = nowMs + intervalMs;
                } else {
                    m_nextPresentMs += intervalMs;
                }
            }
            QVideoFrame qvf = vf->toVideoFrame(m_maxPresentationWidth);

            if (m_videoSurface) {
                if (m_videoSurface->isActive() && m_videoSurface->surfaceFormat().frameSize() != qvf.size()) {
                    m_videoSurface->stop();
                }

                if (!m_videoSurface->isActive()) {
                    QVideoSurfaceFormat f(qvf.size(), qvf.pixelFormat(), qvf.handleType());

                    AVRational sar = {1, 1};
                    auto dar = QmlAVOptions(m_avOptions).aspectRatio();
                    if (!dar.has_value()) {
                        sar = vf->sampleAspectRatio();
                    } else {
                        // Just divide the DAR by the Frame size and reduce the fraction
                        av_reduce(&sar.num, &sar.den,
                                  dar->num * vf->size().height(),
                                  dar->den * vf->size().width(),
                                  1024 * 1024);
                        logDebug() << "Force Aspect Ratio "
                                  << vf->size().width() << "x" << vf->size().height()
                                  << " [SAR " << sar.num << ":" << sar.den << " DAR " << dar->num << ":" << dar->den << "]";
                    }
                    f.setPixelAspectRatio(sar.num, sar.den);

                    f.setYCbCrColorSpace(vf->colorSpace());
                    logDebug() << "Starting with: "
                               << "QVideoSurfaceFormat(" << f.pixelFormat() << ", " << f.frameSize()
                               << ", viewport=" << f.viewport() << ", pixelAspectRatio=" << f.pixelAspectRatio()
                               << ", handleType=" << f.handleType() <<  ", yCbCrColorSpace=" << f.yCbCrColorSpace()
                               << ')';
                    if (!m_videoSurface->start(f)) {
                        logDebug() << "Error starting the video surface presenting frames. Waiting for surface to release.";
                        return;
                    }

                    setHasVideo(true);
                }

                if (m_videoSurface->isActive()) {
                    if (m_videoSurface->present(qvf)) {
                        m_fpsCounter++;
                        if (!m_framePresented) {
                            setFramePresented(true);
                        }
                        if (!m_hasVideo) {
                            setHasVideo(true);
                        }
                    } else {
                        m_videoSurface->stop();
                    }
                }

                qint64 nowMs = QDateTime::currentMSecsSinceEpoch();
                if (m_lastFpsTime == 0) {
                    m_lastFpsTime = nowMs;
                }
                qint64 elapsedMs = nowMs - m_lastFpsTime;
                if (elapsedMs >= 1000) {
                    int calculatedFps = qRound(m_fpsCounter * 1000.0 / elapsedMs);
                    if (m_fpsCounter > 0 && calculatedFps == 0) {
                        calculatedFps = 1;
                    }
                    if (m_fps != calculatedFps) {
                        m_fps = calculatedFps;
                        emit fpsChanged();
                    }
                    m_fpsCounter = 0;
                    m_lastFpsTime = nowMs;
                }
            }
        } else if (frame->type() == QmlAVFrame::TypeAudio) {
            if (m_muted) {
                return;
            }
            auto af = std::static_pointer_cast<QmlAVAudioFrame>(frame);

            m_audioIODevice.enqueue(af);

            if (af->audioFormat().isValid()) {
                auto f = af->audioFormat();
                if (!m_audioOutput) {
                    logDebug() << "Starting with: " << f;
                    auto outputDevice = QAudioDeviceInfo::defaultOutputDevice();
                    m_audioOutput = new QAudioOutput(outputDevice, f);
                    m_audioOutput->setVolume(QAudio::convertVolume(m_volume,
                                                                   QAudio::LogarithmicVolumeScale,
                                                                   QAudio::LinearVolumeScale));
                    // NOTE: When use start() with a internal pointer to QIODevice we have a bug https://bugreports.qt.io/browse/QTBUG-60575 "infinite loop"
                    // at a volume other than 1.0f. In addition, the use of a buffer (as queue) improves sound quality.
                    m_audioOutput->start(&m_audioIODevice);
                    setHasAudio(true);
                } else {
                    if (m_audioOutput->format() != f) {
                        logDebug() << "Audio format changed, recreating QAudioOutput. Old:" << m_audioOutput->format() << "New:" << f;
                        m_audioOutput->stop();
                        m_audioOutput->deleteLater();
                        auto outputDevice = QAudioDeviceInfo::defaultOutputDevice();
                        m_audioOutput = new QAudioOutput(outputDevice, f);
                        m_audioOutput->setVolume(QAudio::convertVolume(m_volume,
                                                                       QAudio::LogarithmicVolumeScale,
                                                                       QAudio::LinearVolumeScale));
                        m_audioOutput->start(&m_audioIODevice);
                    } else if (m_audioOutput->state() == QAudio::StoppedState) {
                        logDebug() << "Reusing existing QAudioOutput with same format";
                        m_audioOutput->start(&m_audioIODevice);
                    }
                }
            }
        }
    }
}

void QmlAVPlayer::setAVOptions(QVariantMap avOptions)
{
    if (m_avOptions == avOptions) {
        return;
    }

    m_avOptions = avOptions;

    reset();

    emit avOptionsChanged(avOptions);
}

void QmlAVPlayer::setAutoLoad(QmlAVPropertyType<bool> autoLoad)
{
    if (m_autoLoad == autoLoad) {
        return;
    }

    m_autoLoad = autoLoad;

    if (m_complete && autoLoad) {
        load();
    }

    emit autoLoadChanged(autoLoad);
}

void QmlAVPlayer::setAutoPlay(QmlAVPropertyType<bool> autoPlay)
{
    if (m_autoPlay == autoPlay) {
        return;
    }

    m_autoPlay = autoPlay;

    if (m_complete && autoPlay) {
        play();
    }

    emit autoPlayChanged(autoPlay);
}

void QmlAVPlayer::setSource(QmlAVPropertyType<QUrl> source)
{
    if (m_source == source) {
        return;
    }

    logDebug() << QString("setSource(source=%1)").arg(source.toDisplayString());

    m_source = source;

    reset();

    emit sourceChanged(source);
}

void QmlAVPlayer::setMuted(QmlAVPropertyType<bool> muted)
{
    if (m_muted == muted) {
        return;
    }

    m_muted = muted;

    if (m_muted) {
        if (m_audioOutput) {
            m_audioOutput->stop();
            delete m_audioOutput;
            m_audioOutput = nullptr;
        }
        m_audioIODevice.clear();
    }

    emit mutedChanged(muted);
}

void QmlAVPlayer::setVolume(QmlAVPropertyType<double> volume)
{
    if (qFuzzyCompare(m_volume, volume)) {
        return;
    }

    m_volume = volume;

    if (m_audioOutput) {
        m_audioOutput->setVolume(QAudio::convertVolume(volume,
                                                       QAudio::LogarithmicVolumeScale,
                                                       QAudio::LinearVolumeScale));
    }

    emit volumeChanged(volume);
}

void QmlAVPlayer::setHwAccelPriority(bool priority)
{
    if (m_hwAccelPriority == priority) {
        return;
    }

    m_hwAccelPriority = priority;
    emit hwAccelPriorityChanged();
}

void QmlAVPlayer::setMaxPresentationFps(int fps)
{
    const int clamped = qMax(0, fps);
    if (m_maxPresentationFps == clamped) {
        return;
    }
    m_maxPresentationFps = clamped;
    m_nextPresentMs = 0.0;
    m_fpsCounter = 0;
    m_lastFpsTime = 0;
    emit maxPresentationFpsChanged();
}

void QmlAVPlayer::setMaxPresentationWidth(int width)
{
    const int clamped = qMax(0, width);
    if (m_maxPresentationWidth == clamped) {
        return;
    }
    m_maxPresentationWidth = clamped;
    emit maxPresentationWidthChanged();
}

void QmlAVPlayer::setPauseVideoPresentation(bool pause)
{
    if (m_pauseVideoPresentation == pause) {
        return;
    }
    m_pauseVideoPresentation = pause;
    m_nextPresentMs = 0.0;
    m_fpsCounter = 0;
    m_lastFpsTime = 0;
    if (m_demuxer) {
        m_demuxer->setVideoPaused(m_pauseVideoPresentation);
    }
    emit pauseVideoPresentationChanged();
}

void QmlAVPlayer::setKeyFramesOnly(bool enabled)
{
    if (m_keyFramesOnly == enabled) {
        return;
    }
    m_keyFramesOnly = enabled;
    m_nextPresentMs = 0.0;
    m_fpsCounter = 0;
    m_lastFpsTime = 0;
    if (m_demuxer) {
        m_demuxer->setVideoDecodeTuning(m_keyFramesOnly, m_fastDecode, m_skipNonRef);
    }
    emit keyFramesOnlyChanged();
}

void QmlAVPlayer::setFastDecode(bool enabled)
{
    if (m_fastDecode == enabled) {
        return;
    }
    m_fastDecode = enabled;
    if (m_demuxer) {
        m_demuxer->setVideoDecodeTuning(m_keyFramesOnly, m_fastDecode, m_skipNonRef);
    }
    emit fastDecodeChanged();
}

void QmlAVPlayer::setSkipNonRef(bool enabled)
{
    if (m_skipNonRef == enabled) {
        return;
    }
    m_skipNonRef = enabled;
    if (m_demuxer) {
        m_demuxer->setVideoDecodeTuning(m_keyFramesOnly, m_fastDecode, m_skipNonRef);
    }
    emit skipNonRefChanged();
}

bool QmlAVPlayer::load()
{
    if (!m_demuxer && m_source.isValid()) {
        m_demuxer = new QmlAVDemuxer();
        m_demuxer->setVideoDecodeTuning(m_keyFramesOnly, m_fastDecode, m_skipNonRef);
        m_demuxer->setVideoPaused(m_pauseVideoPresentation);

        connect(m_demuxer, &QmlAVDemuxer::frameFinished, this, &QmlAVPlayer::frameHandler, Qt::QueuedConnection);
        connect(m_demuxer, &QmlAVDemuxer::playbackStateChanged, this, &QmlAVPlayer::setPlaybackState, Qt::QueuedConnection);
        connect(m_demuxer, &QmlAVDemuxer::mediaStatusChanged, this, &QmlAVPlayer::setStatus, Qt::QueuedConnection);

        QVariantMap effectiveOpts = m_avOptions;
        if (m_hwAccelPriority) {
            effectiveOpts.insert(QStringLiteral("hwaccel_priority"), true);
        }
        m_demuxer->load(m_source, effectiveOpts);

        return true;
    }

    return false;
}

void QmlAVPlayer::stateMachine()
{
    logDebug() << QString("stateMachine[m_status=%1; m_playbackState=%2]()").arg(m_status).arg(m_playbackState);

    if (m_playbackState == QMediaPlayer::PausedState) {
        // TODO: Implement it
        logInfo() << QString("%1:%2 Not implemented!").arg(__FILE__).arg(__LINE__);
    } else if (m_playbackState == QMediaPlayer::StoppedState) {
        switch (m_status) {
        case QMediaPlayer::NoMedia:
        case QMediaPlayer::EndOfMedia:
        case QMediaPlayer::InvalidMedia: {
            // Internal demuxer interrupt: preserve InvalidMedia/EndOfMedia status so QML OSD and error handlers see the real failure state
            if (m_demuxer) {
                const QMediaPlayer::MediaStatus terminalStatus = m_status;
                stopInternal(terminalStatus == QMediaPlayer::NoMedia);

                if (m_loops == -1 /*MediaPlayer.Infinite*/
                        && terminalStatus == QMediaPlayer::EndOfMedia
                        && (m_source.isLocalFile() || m_source.scheme().isEmpty())) {
                    m_playTimer.start(200);
                }
            }

            break;
        }
        default:
            break;
        }
    }
}

void QmlAVPlayer::reset()
{
    if (m_complete) {
        stop();

        if (m_autoPlay) {
            play();
        } else if (m_autoLoad) {
            load();
        }
    }
}

void QmlAVPlayer::setPlaybackState(const QMediaPlayer::State state)
{
    if (!m_demuxer && state != QMediaPlayer::StoppedState) {
        return;
    }
    if (m_playbackState == state) {
        return;
    }

    logDebug() << QString("setPlaybackState(state=%1)").arg(state);

    m_playbackState = state;

    if (sender()) {
        stateMachine();
    }

    emit playbackStateChanged(state);
}

void QmlAVPlayer::setStatus(const QMediaPlayer::MediaStatus status)
{
    if (!m_demuxer && status != QMediaPlayer::NoMedia) {
        return;
    }
    if (m_status == status) {
        return;
    }

    logDebug() << QString("setStatus(status=%1)").arg(status);

    m_status = status;

    if (m_status == QMediaPlayer::LoadedMedia || m_status == QMediaPlayer::BufferedMedia) {
        if (m_demuxer) {
            setHasVideo(m_demuxer->hasVideo());
            setHasAudio(m_demuxer->hasAudio());
        }
    }

    stateMachine();

    emit statusChanged(status);
}

void QmlAVPlayer::setHasVideo(bool hasVideo)
{
    if (m_hasVideo == hasVideo) {
        return;
    }

    logDebug() << QString("setHasVideo(hasVideo=%1)").arg(hasVideo);

    m_hasVideo = hasVideo;

    emit hasVideoChanged(hasVideo);
}

void QmlAVPlayer::setHasAudio(bool hasAudio)
{
    if (m_hasAudio == hasAudio) {
        return;
    }

    logDebug() << QString("setHasAudio(hasAudio=%1)").arg(hasAudio);

    m_hasAudio = hasAudio;

    emit hasAudioChanged(hasAudio);
}

void QmlAVPlayer::setFramePresented(bool framePresented)
{
    if (m_framePresented == framePresented) {
        return;
    }

    logDebug() << QString("setFramePresented(framePresented=%1)").arg(framePresented);

    m_framePresented = framePresented;

    emit framePresentedChanged(framePresented);
}
