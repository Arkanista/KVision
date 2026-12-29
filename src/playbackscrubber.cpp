#include "playbackscrubber.h"

#include <QDateTime>
#include <QMutexLocker>

namespace {
// Recorders start at a key frame, which can be several seconds before the wanted time.
constexpr qint64 kKeyFrameBeforeMs = 12000;
constexpr qint64 kKeyFrameAfterMs = 5000;
constexpr qint64 kCloseEnoughMs = 400;
constexpr qint64 kMinSeekGapMs = 80;        // do not flood the recorder
constexpr qint64 kMinReopenGapMs = 250;
constexpr qint64 kInPlaceTimeoutMs = 1500;
constexpr qint64 kOpenTimeoutMs = 4000;
}

bool PlaybackScrubber::nearTarget(qint64 frameMs, qint64 targetMs)
{
    return frameMs != NoTime && frameMs >= targetMs - kKeyFrameBeforeMs && frameMs <= targetMs + kKeyFrameAfterMs;
}

bool PlaybackScrubber::covers(qint64 ms) const
{
    return m_sessionStart != NoTime && ms >= m_sessionStart && ms <= m_sessionEnd;
}

bool PlaybackScrubber::closerThanShown(qint64 ms) const
{
    return m_target != NoTime && (m_shown == NoTime || qAbs(ms - m_target) < qAbs(m_shown - m_target));
}

void PlaybackScrubber::reset()
{
    QMutexLocker lock(&m_mutex);
    m_active = false;
    m_target = m_shown = NoTime;
    m_inFlight = m_awaitingOpen = false;
    m_issued = Seek();
    m_issuedAt = 0;
    m_sessionStart = m_sessionEnd = m_openedAt = m_streamPos = NoTime;
    m_timesTrusted = m_inPlaceProven = m_inPlaceRefused = false;
}

void PlaybackScrubber::begin()
{
    QMutexLocker lock(&m_mutex);
    m_active = true;
    m_target = NoTime;
    m_shown = m_timesTrusted ? m_streamPos : NoTime;
    m_inFlight = false;
    m_issued = Seek();
}

void PlaybackScrubber::setTarget(qint64 targetMs)
{
    QMutexLocker lock(&m_mutex);
    m_target = targetMs;
    if (targetMs == NoTime) {
        m_shown = NoTime;
    }
}

void PlaybackScrubber::end()
{
    QMutexLocker lock(&m_mutex);
    m_active = false;
    m_target = NoTime;
    m_inFlight = false;
    m_issued = Seek();
}

bool PlaybackScrubber::active() const
{
    QMutexLocker lock(&m_mutex);
    return m_active;
}

bool PlaybackScrubber::busy() const
{
    QMutexLocker lock(&m_mutex);
    return m_active || m_inFlight;
}

qint64 PlaybackScrubber::pendingTarget() const
{
    QMutexLocker lock(&m_mutex);
    return m_issued.targetMs;
}

void PlaybackScrubber::sessionOpened(qint64 startMs, qint64 endMs)
{
    QMutexLocker lock(&m_mutex);
    m_sessionStart = startMs;
    m_sessionEnd = endMs;
    m_awaitingOpen = false;
    m_streamPos = NoTime;
    // A day opened only to move inside it says nothing about where its first frame belongs.
    m_openedAt = (m_inFlight && m_issued.inPlace) ? NoTime : startMs;
}

void PlaybackScrubber::sessionClosed()
{
    QMutexLocker lock(&m_mutex);
    m_sessionStart = m_sessionEnd = m_openedAt = m_streamPos = NoTime;
}

PlaybackScrubber::Seek PlaybackScrubber::nextSeek(qint64 now)
{
    QMutexLocker lock(&m_mutex);
    if (!m_active || m_inFlight || m_target == NoTime || m_target == m_issued.targetMs) {
        return Seek();
    }
    if (m_shown != NoTime && qAbs(m_shown - m_target) <= kCloseEnoughMs) {
        return Seek();
    }
    Seek seek;
    seek.inPlace = m_timesTrusted && !m_inPlaceRefused;
    if (now - m_issuedAt < (seek.inPlace ? kMinSeekGapMs : kMinReopenGapMs)) {
        return Seek();
    }
    seek.valid = true;
    seek.targetMs = m_target;
    seek.openDay = seek.inPlace && !covers(m_target);
    m_issued = seek;
    m_issuedAt = now;
    m_inFlight = true;
    m_awaitingOpen = m_awaitingOpen || !seek.inPlace || seek.openDay;
    return seek;
}

bool PlaybackScrubber::startPlayback(qint64 targetMs, qint64 now)
{
    QMutexLocker lock(&m_mutex);
    m_active = false;
    m_target = NoTime;
    m_issued = Seek();
    m_issued.targetMs = targetMs;
    m_issued.inPlace = m_inPlaceProven && !m_inPlaceRefused && m_timesTrusted && covers(targetMs);
    m_issued.valid = m_issued.inPlace;
    m_issuedAt = now;
    m_inFlight = m_issued.inPlace;
    m_awaitingOpen = m_awaitingOpen || !m_issued.inPlace;
    return m_issued.inPlace;
}

void PlaybackScrubber::seekRefused()
{
    QMutexLocker lock(&m_mutex);
    m_inPlaceRefused = true;
    m_inPlaceProven = false;
    m_issuedAt = 0; // makes checkTimeout() act at once
}

PlaybackScrubber::Timeout PlaybackScrubber::checkTimeout(qint64 now)
{
    QMutexLocker lock(&m_mutex);
    if (!m_inFlight) {
        return Timeout::None;
    }
    const qint64 limit = (m_issued.inPlace && !m_issued.openDay) ? kInPlaceTimeoutMs : kOpenTimeoutMs;
    if (now - m_issuedAt < limit) {
        return Timeout::None;
    }
    m_inFlight = false;
    if (m_issued.inPlace) {
        m_inPlaceRefused = true;
        m_inPlaceProven = false;
        if (!m_active) {
            m_awaitingOpen = true;
            return Timeout::ReopenPlayback;
        }
        m_issued = Seek(); // ask again, this time with a newly opened recording
    }
    // An unanswered reopen is not repeated for the same position.
    return Timeout::RetryDrag;
}

void PlaybackScrubber::previewShown(qint64 timeMs)
{
    QMutexLocker lock(&m_mutex);
    m_shown = timeMs;
}

PlaybackScrubber::Verdict PlaybackScrubber::frame(qint64 frameMs)
{
    QMutexLocker lock(&m_mutex);
    Verdict verdict;
    if (m_awaitingOpen) {
        return verdict;
    }

    // The first dated frame of a new recording tells whether frame times can be used at all.
    if (m_openedAt != NoTime && frameMs != NoTime) {
        m_timesTrusted = nearTarget(frameMs, m_openedAt);
        m_openedAt = NoTime;
    }
    const qint64 previousPos = m_streamPos;
    if (m_timesTrusted) {
        verdict.timeMs = frameMs;
        m_streamPos = frameMs;
    }

    if (m_inFlight) {
        if (m_issued.inPlace) {
            if (!nearTarget(verdict.timeMs, m_issued.targetMs)) {
                return verdict; // still from the old position
            }
            if (m_issued.openDay || (previousPos != NoTime && !nearTarget(previousPos, m_issued.targetMs))) {
                m_inPlaceProven = true;
            }
        } else if (verdict.timeMs == NoTime) {
            verdict.timeMs = m_issued.targetMs; // undated: it is what we asked for
        }
        m_inFlight = false;
        verdict.seekDone = true;
    } else if (!m_active) {
        verdict.show = true;
        return verdict;
    }

    if (!m_active) {
        verdict.show = true;
    } else if (verdict.timeMs != NoTime && closerThanShown(verdict.timeMs)) {
        verdict.show = true;
        m_shown = verdict.timeMs;
    }
    return verdict;
}
