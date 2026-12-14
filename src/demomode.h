#ifndef DEMOMODE_H
#define DEMOMODE_H

#include <QObject>
#include <QString>
#include <QUrl>
#include <QList>

class QNetworkAccessManager;
class QNetworkReply;

/**
 * @brief Isolated demo mode controller for showcasing KVision VMS without touching user config.
 *
 * Writes an isolated INI configuration under the OS temporary directory and asynchronously
 * fetches public-domain/CC0 sample camera images so live view, search, thumbnails,
 * status monitoring, and archive playback timelines render realistically.
 */
class DemoMode : public QObject
{
    Q_OBJECT

public:
    struct DemoCameraSpec {
        QString recorderIp;
        int channelId;
        QString cameraName;
        QString primaryUrl;
        QString fallbackUrl;
    };

    static DemoMode *instance();

    static QString demoDirPath();
    static QString demoConfigPath();
    static QString demoMediaDirPath();
    static QString demoThumbnailsDirPath();
    static QString demoMediaFilePath(const QString &recorderIp, int channelId);
    static QUrl demoMediaUrl(const QString &recorderIp, int channelId);

    static bool prepareDemoConfig(bool resetConfig);
    static const QList<DemoCameraSpec> &cameraSpecs();
    static bool isPtzCamera(const QString &recorderIp, int channelId);

    void startMediaDownloads();

signals:
    void mediaUpdated(const QString &cacheKey);

private:
    explicit DemoMode(QObject *parent = nullptr);
    void enqueueNextDownload();
    void startDownload(int specIndex, bool useFallback);
    void handleDownloadFinished(QNetworkReply *reply, int specIndex, bool useFallback);
    static bool saveDemoImageAndThumbnail(const QByteArray &data, const QString &recorderIp, int channelId);
    static void ensureThumbnailFromMedia(const QString &mediaPath, const QString &recorderIp, int channelId);

    QNetworkAccessManager *m_netManager = nullptr;
    bool m_downloadsStarted = false;
    int m_nextSpecIndex = 0;
    int m_activeDownloads = 0;
};

#endif // DEMOMODE_H
