#ifndef HIKVISIONARCHIVEPLAYER_H
#define HIKVISIONARCHIVEPLAYER_H

#include <QQuickPaintedItem>
#include <QImage>
#include <QDateTime>
#include <QPointer>
#include <QThread>
#include <QTimer>
#include <mutex>
#include <atomic>
#include <memory>
#include <vector>
#include "hcnetsdk_compat.h"
#include "playbackscrubber.h"
#include "previewframecache.h"

#include <QAudioOutput>
#include <QAudioFormat>

class YV12ToRGBTask;

class HikvisionArchivePlayer : public QQuickPaintedItem
{
    Q_OBJECT
    Q_PROPERTY(QString recorderIp READ recorderIp WRITE setRecorderIp NOTIFY recorderIpChanged)
    Q_PROPERTY(int channelId READ channelId WRITE setChannelId NOTIFY channelIdChanged)
    Q_PROPERTY(int port READ port WRITE setPort NOTIFY portChanged)
    Q_PROPERTY(QString username READ username WRITE setUsername NOTIFY usernameChanged)
    Q_PROPERTY(QString password READ password WRITE setPassword NOTIFY passwordChanged)
    // Hikvision "Stream Encryption" verification code. Empty = stream is not encrypted.
    Q_PROPERTY(QString streamKey READ streamKey WRITE setStreamKey NOTIFY streamKeyChanged)
    Q_PROPERTY(bool isLive READ isLive NOTIFY isLiveChanged)
    // How the picture fills the item: "fit" (letterbox, default), "fill" (crop) or "stretch".
    Q_PROPERTY(QString fillMode READ fillMode WRITE setFillMode NOTIFY fillModeChanged)
    Q_PROPERTY(qint64 currentPlayheadMs READ currentPlayheadMs NOTIFY playheadChanged)
    Q_PROPERTY(bool isPlaying READ isPlaying NOTIFY playingChanged)
    Q_PROPERTY(int videoWidth READ videoWidth NOTIFY videoSizeChanged)
    Q_PROPERTY(int videoHeight READ videoHeight NOTIFY videoSizeChanged)
    Q_PROPERTY(int fps READ fps NOTIFY fpsChanged)
    Q_PROPERTY(double volume READ volume WRITE setVolume NOTIFY volumeChanged)
    Q_PROPERTY(bool muted READ muted WRITE setMuted NOTIFY mutedChanged)
    Q_PROPERTY(QString playerStatusMessage READ playerStatusMessage WRITE setPlayerStatusMessage NOTIFY playerStatusMessageChanged)
    Q_PROPERTY(bool playerStatusIsError READ playerStatusIsError WRITE setPlayerStatusIsError NOTIFY playerStatusIsErrorChanged)
    // Keeps small pictures of what was played, for dragging the timeline. Off for live tiles.
    Q_PROPERTY(bool previewEnabled READ previewEnabled WRITE setPreviewEnabled NOTIFY previewEnabledChanged)
    Q_PROPERTY(int previewWidth READ previewWidth WRITE setPreviewWidth NOTIFY previewWidthChanged)
    Q_PROPERTY(int previewMemoryMb READ previewMemoryMb WRITE setPreviewMemoryMb NOTIFY previewMemoryMbChanged)
    Q_PROPERTY(bool sdkLoginFailed READ sdkLoginFailed NOTIFY sdkLoginFailedChanged)

public:
    explicit HikvisionArchivePlayer(QQuickItem *parent = nullptr);
    ~HikvisionArchivePlayer();

    void paint(QPainter *painter) override;

    QString recorderIp() const;
    void setRecorderIp(const QString &ip);

    int channelId() const;
    void setChannelId(int id);

    int port() const;
    void setPort(int port);

    QString username() const;
    void setUsername(const QString &username);

    QString password() const;
    void setPassword(const QString &password);

    QString streamKey() const;
    void setStreamKey(const QString &key);
    QString fillMode() const;
    void setFillMode(const QString &mode);

    bool isLive() const { return m_isLive.load(); }

    qint64 currentPlayheadMs() const;
    bool isPlaying() const;
    int videoWidth() const;
    int videoHeight() const;
    int fps() const { return m_fps.load(); }

    double volume() const { return m_volume; }
    void setVolume(double volume);

    bool muted() const { return m_muted; }
    void setMuted(bool muted);

    QString playerStatusMessage() const { return m_playerStatusMessage; }
    void setPlayerStatusMessage(const QString &msg) {
        if (m_playerStatusMessage != msg) {
            m_playerStatusMessage = msg;
            emit playerStatusMessageChanged();
            update();
        }
    }

    bool playerStatusIsError() const { return m_playerStatusIsError; }
    void setPlayerStatusIsError(bool isError) {
        if (m_playerStatusIsError != isError) {
            m_playerStatusIsError = isError;
            emit playerStatusIsErrorChanged();
            update();
        }
    }

    bool sdkLoginFailed() const { return m_sdkLoginFailed; }

    bool previewEnabled() const { return m_previewEnabled.load(); }
    void setPreviewEnabled(bool enabled);
    int previewWidth() const { return m_previewWidth; }
    void setPreviewWidth(int pixels);
    int previewMemoryMb() const { return m_previewMemoryMb; }
    void setPreviewMemoryMb(int megabytes);

    Q_INVOKABLE void playAtTime(const QDateTime &dateTime);
    // Dragging the timeline: show the picture at this time, now from memory if a stored one is
    // within toleranceMs, then from the recorder. Ends with playAtTime() or stop().
    Q_INVOKABLE void scrubTo(const QDateTime &dateTime, int toleranceMs);
    // Dragging over a part without recordings: no picture.
    Q_INVOKABLE void scrubToGap();
    // Live view through the SDK (NET_DVR_RealPlay_V40), decrypted with streamKey when set.
    // streamType: 0 = main, 1 = sub.
    Q_INVOKABLE void playLive(int streamType);
    Q_INVOKABLE void setPlaybackSpeed(int speedMultiplier); // 1, 2, 4, 8, -1, -2, -4, -8
    Q_INVOKABLE void pause();
    Q_INVOKABLE void resume();
    Q_INVOKABLE void stop();
    Q_INVOKABLE bool hasActiveStream() const;
    Q_INVOKABLE bool hasReceivedFrames() const;
    Q_INVOKABLE bool saveCurrentFrame(const QString &path) const;


signals:
    void recorderIpChanged();
    void channelIdChanged();
    void portChanged();
    void usernameChanged();
    void passwordChanged();
    void streamKeyChanged();
    void fillModeChanged();
    void isLiveChanged();
    void playheadChanged();
    void playingChanged();
    void videoSizeChanged();
    void fpsChanged();
    void volumeChanged();
    void mutedChanged();
    void playerStatusMessageChanged();
    void playerStatusIsErrorChanged();
    void sdkLoginFailedChanged();
    void previewEnabledChanged();
    void previewWidthChanged();
    void previewMemoryMbChanged();

private:
    void updateImage(const QImage &img);
    static void PlayDataCallBack(LONG lPlayHandle, DWORD dwDataType, BYTE *pBuffer, DWORD dwBufSize, void *pUser);
    static void DecCallBack(long nPort, char *pBuf, long nSize, FRAME_INFO *pFrameInfo, long nReserved1, long nReserved2);

    // keepPicture: leave the last frame on screen while the next recording opens.
    void cleanupPlayback(bool keepPicture = false);

    struct PlaybackRequest {
        QString ip;
        int port = 0;
        QString user;
        QString pass;
        int channelId = 1;
        QByteArray streamKey;
        uint64_t generation = 0;
        QDateTime start;
        qint64 moveToMs = PlaybackScrubber::NoTime; // go here right after opening
        bool keepPicture = false;
    };
    // GUI thread: opens the recording from start until the end of that day.
    void requestPlayback(const QDateTime &start, qint64 moveToMs, bool keepPicture);
    void openPlayback(const PlaybackRequest &request);  // worker thread
    bool moveInPlace(qint64 targetMs);                  // worker thread
    void requestMoveInPlace(qint64 targetMs);           // GUI thread
    void beginScrubIfNeeded();
    void pumpScrub();
    void resetPreviews();
    void clearPicture();
    qint64 decodedFrameTimeMs(LONG port) const;
    static void applyStreamKey(LONG port, const QByteArray &key);
    bool ensureLogin(const QString &ip, int port, const QString &user, const QString &pass);
    DWORD computeRealSdkChannel(int logicalChannelId) const;
    void setSdkLoginFailed(bool failed);

    QString m_recorderIp;
    int m_channelId = 1;
    int m_port = 8000;
    QString m_username;
    QString m_password;
    QString m_streamKey;            // GUI-thread copy, as set from QML
    enum FillMode { FillFit = 0, FillCrop = 1, FillStretch = 2 };
    std::atomic<int> m_fillMode{FillFit}; // read by paint() on the render thread
    QByteArray m_sessionStreamKey;  // copy captured for the running session, guarded by m_stateMutex
    std::atomic<bool> m_isLive{false};

    std::atomic<LONG> m_lUserID{-1};
    std::atomic<LONG> m_lPlayHandle{-1};
    std::atomic<LONG> m_nPort{-1};
    DWORD m_realSdkChannel = 1;
    bool m_hasDeviceInfo = false;
    BYTE m_deviceStartChan = 1;
    BYTE m_deviceChanNum = 0;
    BYTE m_deviceIPChanNum = 0;
    BYTE m_deviceStartDChan = 33;

    std::atomic<bool> m_isPlaying{false};
    qint64 m_currentPlayheadMs = 0;
    double m_volume = 1.0;
    bool m_muted = true;
    QString m_playerStatusMessage;
    bool m_playerStatusIsError = false;
    bool m_sdkLoginFailed = false;
    std::atomic<uint64_t> m_loginGeneration{0};
    std::atomic<int> m_currentSpeedMultiplier{1};

    PlaybackScrubber m_scrubber;
    PreviewFrameCache m_previews;
    std::atomic<bool> m_previewEnabled{false};
    int m_previewWidth = 640;
    int m_previewMemoryMb = 64;
    std::atomic<int> m_appliedSpeed{1};
    QTimer *m_scrubTimer = nullptr;        // drives the next request and its time limit
    QTimer *m_stalePictureTimer = nullptr; // drops a kept picture when no new one follows

    QImage m_currentImage;
    QImage m_previewImage;                 // stored picture shown over m_currentImage
    mutable std::mutex m_imageMutex;
    mutable std::mutex m_stateMutex;

    friend class YV12ToRGBTask;

public:
    struct FrameBuffer {
        std::vector<unsigned char> yv12Data;
        std::vector<unsigned char> rgbData;
        int width = 0;
        int height = 0;
        std::atomic<bool> inUse{false};
    };

private:
    std::shared_ptr<FrameBuffer> getOrCreateFrameBuffer(int width, int height);

    std::vector<std::shared_ptr<FrameBuffer>> m_frameBufferPool;
    std::mutex m_poolMutex;
    std::atomic<int> m_pendingTasks{0};
    std::atomic<int> m_guiPendingTasks{0};
    int m_lastProposedSampleRate = 0;
    int m_sampleRateConsecutiveCount = 0;
    std::atomic<bool> m_sysHeadReceived{false};
    std::atomic<bool> m_soundPlaying{false};

    // FPS counter members (accessed on GUI thread in updateImage)
    std::atomic<int> m_fps{0};
    int m_fpsCounter = 0;
    qint64 m_lastFpsTime = 0;

    QAudioOutput* m_audioOutput = nullptr;
    QIODevice* m_audioOutputDevice = nullptr;
    QAudioFormat m_audioFormat;
    mutable std::mutex m_audioMutex;
    std::atomic<long> m_lastAudioStamp{0};
    std::atomic<uint64_t> m_playbackSessionId{0};
    qint64 m_lastAudioInitTime = 0;

    QThread* m_workerThread = nullptr;
    QObject* m_worker = nullptr;
    QTimer* m_demoPlayTimer = nullptr;
    bool m_demoActive = false;

    Q_INVOKABLE void initAudioOutput(int sampleRate, int channels, uint64_t sessionId);
    static void AudioCallBack(long nPort, char * pAudioBuf, long nSize, long nStamp, long nType, long nUser);
};

#endif // HIKVISIONARCHIVEPLAYER_H
