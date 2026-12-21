#ifndef HIKVISIONDOWNLOADER_H
#define HIKVISIONDOWNLOADER_H

#include <QObject>
#include <QVariantMap>
#include <QDateTime>
#include <QTimer>
#include <QProcess>
#include <QList>
#include <QPair>
#include <QThread>
#include <memory>
#include <mutex>
#include "hcnetsdk_compat.h"

struct EncryptedTranscodeSession;

class HikvisionDownloader : public QObject
{
    Q_OBJECT
    friend struct EncryptedTranscodeSession;
    Q_PROPERTY(bool isDownloading READ isDownloading NOTIFY isDownloadingChanged)
    Q_PROPERTY(bool isConverting READ isConverting NOTIFY isConvertingChanged)
    Q_PROPERTY(int progress READ progress NOTIFY progressChanged)
    Q_PROPERTY(QString statusText READ statusText NOTIFY statusTextChanged)
    Q_PROPERTY(int overallProgress READ overallProgress NOTIFY overallProgressChanged)

public:
    explicit HikvisionDownloader(QObject *parent = nullptr);
    ~HikvisionDownloader() override;

    bool isDownloading() const;
    bool isConverting() const;
    int progress() const;
    QString statusText() const;
    int overallProgress() const;

    Q_INVOKABLE void startDownload(const QVariantMap &recorderInfo, int channelId, const QDateTime &start, const QDateTime &end, const QString &saveFilePath);
    Q_INVOKABLE void stopDownload();

signals:
    void isDownloadingChanged();
    void isConvertingChanged();
    void progressChanged();
    void statusTextChanged();
    void overallProgressChanged();
    void downloadFinished(bool success, const QString &message);

private slots:
    void checkProgress();
    void onFfmpegFinished(int exitCode, QProcess::ExitStatus exitStatus);
    void onFfmpegError(QProcess::ProcessError error);

private:
    void startNextSegment();
    void startConversion();
    void startEncryptedTranscode();
    void stopEncryptedTranscode(bool wait);
    void onEncryptedTranscodeFinished(bool ok, const QString &errorMsg);
    void finishSegmentConversionSuccess(bool removeTempFile);
    void handleConversionFailure(const QString &reason);

    bool m_isDownloading;
    bool m_isConverting;
    int m_progress;
    QString m_statusText;
    LONG m_lUserID;
    LONG m_lFileHandle;
    QTimer *m_timer;
    QString m_tempFilePath;
    QString m_finalFilePath;
    QProcess *m_ffmpegProcess;
    qint64 m_lastFileSize = 0;
    int m_stalledTicks = 0;
    bool m_ffmpegFallbackAttempted = false;
    bool m_stopping = false;

    struct DownloadSegment {
        QDateTime startTime;
        QDateTime endTime;
        QString tempPath;
        QString finalPath;
    };

    QList<DownloadSegment> m_segments;
    int m_currentSegmentIndex;
    int m_totalSegmentsCount;
    int m_convertedSegmentsCount;

    QVariantMap m_recorderInfo;
    QString m_streamKey;
    int m_channelId;
    int m_realSdkChannel;

    std::shared_ptr<EncryptedTranscodeSession> m_encSession;
    QThread *m_searchThread = nullptr;
    std::mutex m_searchMutex;
};

#endif // HIKVISIONDOWNLOADER_H
