#ifndef THUMBNAILPROVIDER_H
#define THUMBNAILPROVIDER_H

#include <QObject>
#include <QImage>
#include <QHash>
#include <QSet>
#include <QQueue>
#include <QMutex>
#include <QPointer>
#include <QThread>
#include <QTimer>
#include <QVariantMap>
#include <QQuickImageProvider>

// Forward declarations
struct AVFormatContext;
struct AVCodecContext;
struct AVFrame;
struct SwsContext;

// Worker that runs on a background thread to fetch a single RTSP or Hikvision SDK frame
class ThumbnailFetchWorker : public QObject
{
    Q_OBJECT

public:
    explicit ThumbnailFetchWorker(QObject *parent = nullptr);
    ~ThumbnailFetchWorker() override;

public slots:
    void fetchFrame(const QString &rtspUrl, const QString &cacheKey, int timeoutMs);
    void fetchFrameSdk(const QString &ip, int port, const QString &username, const QString &password,
                       const QString &streamKey, int channelId, const QString &cacheKey, int timeoutMs);
    void releaseCachedSdkSession();

signals:
    void frameFetched(const QString &cacheKey, const QImage &image);
    void fetchFailed(const QString &cacheKey);

private:
    QString m_cachedIp;
    int m_cachedPort = 8000;
    QString m_cachedUser;
    QString m_cachedPass;
    qint64 m_cachedUserId = -1;
    int m_cachedIpChanNum = 0;
    int m_cachedChanNum = 0;
    int m_cachedStartDChan = 33;
    int m_cachedStartChan = 1;
};

// Main provider that orchestrates sequential thumbnail fetching
class ThumbnailProvider : public QObject
{
    Q_OBJECT

public:
    explicit ThumbnailProvider(QObject *parent = nullptr);
    ~ThumbnailProvider() override;

    Q_INVOKABLE void requestThumbnail(const QString &rtspUrl, const QString &cacheKey, int timeoutMs = 8000, bool prepend = false);
    Q_INVOKABLE void cancelAll();
    
    Q_INVOKABLE void generateThumbnails(const QVariantMap &recorderInfo);
    Q_INVOKABLE void generateSingleThumbnail(const QVariantMap &recorderInfo, int channelId);
    Q_INVOKABLE void deleteRecorderThumbnails(const QString &ip);
    Q_INVOKABLE bool isGenerating(const QString &ip) const;
    Q_INVOKABLE QString thumbnailsDir() const;

    QImage thumbnail(const QString &cacheKey) const;
    bool hasThumbnail(const QString &cacheKey) const;

signals:
    void thumbnailReady(const QString &cacheKey);
    void thumbnailFailed(const QString &cacheKey);
    void thumbnailProgress(const QString &ip, int completed, int total);
    void thumbnailFinished(const QString &ip);

    // Internal signals to dispatch work to the worker thread
    void startFetch(const QString &rtspUrl, const QString &cacheKey, int timeoutMs);
    void startFetchSdk(const QString &ip, int port, const QString &username, const QString &password,
                       const QString &streamKey, int channelId, const QString &cacheKey, int timeoutMs);
    void releaseSdkSession();

private slots:
    void onFrameFetched(const QString &cacheKey, const QImage &image);
    void onFetchFailed(const QString &cacheKey);
    void processQueue();

private:
    struct FetchRequest {
        QString rtspUrl;
        QString cacheKey;
        int timeoutMs = 8000;
        bool useSdk = false;
        QString sdkIp;
        int sdkPort = 8000;
        QString sdkUsername;
        QString sdkPassword;
        QString sdkStreamKey;
        int channelId = 0;
    };

    struct JobProgress {
        int total = 0;
        int completed = 0;
    };

    QHash<QString, JobProgress> m_activeJobs;
    QSet<QString> m_deletedIps;

    mutable QMutex m_dirMutex;
    QString m_thumbnailsDir;

    mutable QMutex m_cacheMutex;
    QHash<QString, QImage> m_cache;

    QMutex m_queueMutex;
    QQueue<FetchRequest> m_queue;
    bool m_fetching;

    QThread m_workerThread;
    ThumbnailFetchWorker *m_worker;
};

// QQuickImageProvider to serve cached thumbnails to QML
class ThumbnailImageProvider : public QQuickImageProvider
{
public:
    explicit ThumbnailImageProvider(ThumbnailProvider *provider);

    QImage requestImage(const QString &id, QSize *size, const QSize &requestedSize) override;

private:
    QPointer<ThumbnailProvider> m_provider;
};

#endif // THUMBNAILPROVIDER_H
