#include "previewframecache.h"

#include <QBuffer>
#include <QMutexLocker>

namespace {
constexpr qint64 kSpacingMs = 900; // about one picture per second of recording
constexpr int kJpegQuality = 80;
}

void PreviewFrameCache::setMaxWidth(int pixels)
{
    QMutexLocker lock(&m_mutex);
    m_maxWidth = qMax(16, pixels);
}

void PreviewFrameCache::setMaxBytes(qint64 bytes)
{
    QMutexLocker lock(&m_mutex);
    m_maxBytes = qMax<qint64>(0, bytes);
    trim();
}

bool PreviewFrameCache::wants(qint64 timeMs) const
{
    QMutexLocker lock(&m_mutex);
    if (m_maxBytes <= 0) {
        return false;
    }
    const auto it = m_entries.lowerBound(timeMs - kSpacingMs + 1);
    return it == m_entries.constEnd() || it.key() >= timeMs + kSpacingMs;
}

void PreviewFrameCache::insert(qint64 timeMs, const QImage &picture)
{
    if (picture.isNull() || !wants(timeMs)) {
        return;
    }
    int maxWidth;
    {
        QMutexLocker lock(&m_mutex);
        maxWidth = m_maxWidth;
    }
    // Scale and compress outside the lock: the GUI thread reads from here while dragging.
    const QImage small = picture.width() > maxWidth
        ? picture.scaledToWidth(maxWidth, Qt::FastTransformation) : picture;
    Entry entry;
    QBuffer buffer(&entry.jpeg);
    buffer.open(QIODevice::WriteOnly);
    if (!small.save(&buffer, "JPG", kJpegQuality)) {
        return;
    }

    QMutexLocker lock(&m_mutex);
    entry.lastUse = ++m_useCounter;
    const auto old = m_entries.constFind(timeMs);
    if (old != m_entries.constEnd()) {
        m_bytes -= old->jpeg.size();
    }
    m_bytes += entry.jpeg.size();
    m_entries.insert(timeMs, entry);
    trim();
}

QImage PreviewFrameCache::nearest(qint64 timeMs, qint64 toleranceMs, qint64 *foundMs)
{
    QByteArray jpeg;
    {
        QMutexLocker lock(&m_mutex);
        if (m_entries.isEmpty()) {
            return QImage();
        }
        auto best = m_entries.lowerBound(timeMs);
        if (best == m_entries.end()) {
            --best;
        } else if (best != m_entries.begin()) {
            auto before = best;
            --before;
            if (timeMs - before.key() < best.key() - timeMs) {
                best = before;
            }
        }
        if (qAbs(best.key() - timeMs) > toleranceMs) {
            return QImage();
        }
        best->lastUse = ++m_useCounter;
        jpeg = best->jpeg;
        if (foundMs) {
            *foundMs = best.key();
        }
    }
    return QImage::fromData(jpeg, "JPG");
}

void PreviewFrameCache::clear()
{
    QMutexLocker lock(&m_mutex);
    m_entries.clear();
    m_bytes = 0;
}

int PreviewFrameCache::count() const
{
    QMutexLocker lock(&m_mutex);
    return m_entries.size();
}

qint64 PreviewFrameCache::bytes() const
{
    QMutexLocker lock(&m_mutex);
    return m_bytes;
}

void PreviewFrameCache::trim()
{
    while (m_bytes > m_maxBytes && !m_entries.isEmpty()) {
        auto oldest = m_entries.begin();
        for (auto it = m_entries.begin(); it != m_entries.end(); ++it) {
            if (it->lastUse < oldest->lastUse) {
                oldest = it;
            }
        }
        m_bytes -= oldest->jpeg.size();
        m_entries.erase(oldest);
    }
}
