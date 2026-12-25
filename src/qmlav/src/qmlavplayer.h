#ifndef QMLAVPLAYER_H
#define QMLAVPLAYER_H

#include <QQmlParserStatus>
#include <QMediaPlayer>
#include <QAbstractVideoSurface>
#include <QVideoSurfaceFormat>
#include <QAudioOutput>
#include <QTimer>

#include "qmlavframe.h"
#include "qmlavdemuxer.h"
#include "qmlavaudioiodevice.h"
#include "qmlavpropertyhelpers.h"

class QmlAVPlayer : public QObject, public QQmlParserStatus
{
    Q_OBJECT
    Q_INTERFACES(QQmlParserStatus)

    Q_PROPERTY(QAbstractVideoSurface *videoSurface READ videoSurface WRITE setVideoSurface)
    Q_PROPERTY(int fps READ fps NOTIFY fpsChanged)
    Q_PROPERTY(bool hwDecoding READ hwDecoding NOTIFY decodingInfoChanged)
    Q_PROPERTY(QString hwDecoderName READ hwDecoderName NOTIFY decodingInfoChanged)
    Q_PROPERTY(QString videoCodecName READ videoCodecName NOTIFY decodingInfoChanged)
    Q_PROPERTY(double estimatedVramMB READ estimatedVramMB NOTIFY decodingInfoChanged)
    Q_PROPERTY(bool hwAccelPriority READ hwAccelPriority WRITE setHwAccelPriority NOTIFY hwAccelPriorityChanged)
    Q_PROPERTY(int maxPresentationFps READ maxPresentationFps WRITE setMaxPresentationFps NOTIFY maxPresentationFpsChanged)
    Q_PROPERTY(int maxPresentationWidth READ maxPresentationWidth WRITE setMaxPresentationWidth NOTIFY maxPresentationWidthChanged)
    Q_PROPERTY(bool pauseVideoPresentation READ pauseVideoPresentation WRITE setPauseVideoPresentation NOTIFY pauseVideoPresentationChanged)
    Q_PROPERTY(bool keyFramesOnly READ keyFramesOnly WRITE setKeyFramesOnly NOTIFY keyFramesOnlyChanged)
    Q_PROPERTY(bool fastDecode READ fastDecode WRITE setFastDecode NOTIFY fastDecodeChanged)
    Q_PROPERTY(bool skipNonRef READ skipNonRef WRITE setSkipNonRef NOTIFY skipNonRefChanged)

    QMLAV_PROPERTY_DECL(QVariantMap, avOptions, setAVOptions, avOptionsChanged);
    QMLAV_PROPERTY_DECL(bool, autoLoad, setAutoLoad, autoLoadChanged) = true;
    QMLAV_PROPERTY_DECL(bool, autoPlay, setAutoPlay, autoPlayChanged) = false;
    QMLAV_PROPERTY(int, loops, setLoops, loopsChanged) = 1; // NOTE: Implemented partially (Once playing and infinite loop behavior)
    QMLAV_PROPERTY_DECL(QUrl, source, setSource, sourceChanged);
    QMLAV_PROPERTY_READONLY(QMediaPlayer::State, playbackState, playbackStateChanged) = QMediaPlayer::StoppedState;
    QMLAV_PROPERTY_READONLY(QMediaPlayer::MediaStatus, status, statusChanged) = QMediaPlayer::NoMedia;
    QMLAV_PROPERTY_READONLY(QVariant, bufferProgress, bufferProgressChanged) = 1.0; // TODO:
    QMLAV_PROPERTY_DECL(bool, muted, setMuted, mutedChanged) = false;
    QMLAV_PROPERTY_DECL(double, volume, setVolume, volumeChanged) = 0.0;
    QMLAV_PROPERTY_READONLY(bool, hasVideo, hasVideoChanged) = false;
    QMLAV_PROPERTY_READONLY(bool, hasAudio, hasAudioChanged) = false;
    QMLAV_PROPERTY_READONLY(bool, framePresented, framePresentedChanged) = false;

public:
    Q_INVOKABLE double bytesRead() const;

    QmlAVPlayer(QObject *parent = nullptr);
    ~QmlAVPlayer() override;

    QAbstractVideoSurface *videoSurface() const { return m_videoSurface; }
    int fps() const { return m_fps; }
    bool hwDecoding() const { return m_hwDecoding; }
    QString hwDecoderName() const { return m_hwDecoderName; }
    QString videoCodecName() const { return m_videoCodecName; }
    double estimatedVramMB() const { return m_estimatedVramMB; }
    bool hwAccelPriority() const { return m_hwAccelPriority; }
    void setHwAccelPriority(bool priority);
    int maxPresentationFps() const { return m_maxPresentationFps; }
    void setMaxPresentationFps(int fps);
    int maxPresentationWidth() const { return m_maxPresentationWidth; }
    void setMaxPresentationWidth(int width);
    bool pauseVideoPresentation() const { return m_pauseVideoPresentation; }
    void setPauseVideoPresentation(bool pause);
    bool keyFramesOnly() const { return m_keyFramesOnly; }
    void setKeyFramesOnly(bool enabled);
    bool fastDecode() const { return m_fastDecode; }
    void setFastDecode(bool enabled);
    bool skipNonRef() const { return m_skipNonRef; }
    void setSkipNonRef(bool enabled);
    virtual void classBegin() override {}
    virtual void componentComplete() override;

signals:
    void fpsChanged();
    void decodingInfoChanged();
    void hwAccelPriorityChanged();
    void maxPresentationFpsChanged();
    void maxPresentationWidthChanged();
    void pauseVideoPresentationChanged();
    void keyFramesOnlyChanged();
    void fastDecodeChanged();
    void skipNonRefChanged();

public slots:
    void play();
    void stop();
    void setVideoSurface(QAbstractVideoSurface *surface);
    void frameHandler(const std::shared_ptr<QmlAVFrame> frame);

protected:
    bool load();
    void stopInternal(bool resetStatusToNoMedia);
    void stateMachine();
    void reset();

    void setPlaybackState(const QMediaPlayer::State state);
    void setStatus(const QMediaPlayer::MediaStatus status);
    void setHasVideo(bool hasVideo);
    void setHasAudio(bool hasAudio);
    void setFramePresented(bool framePresented);

private:
    bool m_complete;
    QmlAVDemuxer *m_demuxer;
    QAbstractVideoSurface *m_videoSurface;
    QTimer m_playTimer;

    QmlAVAudioIODevice m_audioIODevice;
    QAudioOutput *m_audioOutput;
    int m_fps = 0;
    int m_fpsCounter = 0;
    qint64 m_lastFpsTime = 0;
    bool m_hwDecoding = false;
    QString m_hwDecoderName = QStringLiteral("Software");
    QString m_videoCodecName;
    double m_estimatedVramMB = 0.0;
    bool m_hwAccelPriority = false;
    int m_maxPresentationFps = 0;
    int m_maxPresentationWidth = 0;
    bool m_pauseVideoPresentation = false;
    bool m_keyFramesOnly = false;
    bool m_fastDecode = false;
    bool m_skipNonRef = false;
    double m_nextPresentMs = 0.0;
};

#endif // QMLAVPLAYER_H
