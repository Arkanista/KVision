#ifndef PREVIEWFRAMECACHE_H
#define PREVIEWFRAMECACHE_H

#include <QByteArray>
#include <QImage>
#include <QMap>
#include <QMutex>

/**
 * @brief Small pictures of a recording, kept by recording time so that the timeline can be
 *        dragged back over the same part without asking the recorder again.
 *
 * Pictures are stored as JPEG; the least recently used ones go first when the memory limit
 * is reached. Thread-safe.
 */
class PreviewFrameCache
{
public:
    void setMaxWidth(int pixels);
    void setMaxBytes(qint64 bytes);

    // True when no picture is stored close to this time yet.
    bool wants(qint64 timeMs) const;
    void insert(qint64 timeMs, const QImage &picture);
    // Closest picture within toleranceMs, or a null image. foundMs gets its recording time.
    QImage nearest(qint64 timeMs, qint64 toleranceMs, qint64 *foundMs = nullptr);

    void clear();
    int count() const;
    qint64 bytes() const;

private:
    struct Entry {
        QByteArray jpeg;
        quint64 lastUse = 0;
    };
    void trim();

    mutable QMutex m_mutex;
    QMap<qint64, Entry> m_entries;
    qint64 m_bytes = 0;
    qint64 m_maxBytes = 64LL * 1024 * 1024;
    int m_maxWidth = 640;
    quint64 m_useCounter = 0;
};

#endif // PREVIEWFRAMECACHE_H
