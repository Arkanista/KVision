#ifndef PLAYBACKSCRUBBER_H
#define PLAYBACKSCRUBBER_H

#include <QMutex>
#include <QtGlobal>

/**
 * @brief Decides when to ask the recorder for another position and which decoded frames to show
 *        while the timeline is dragged. Holds no SDK calls, so it can be tested on its own.
 *
 * Only one request is out at a time; the newest target always wins. Moving within the open
 * recording ("in place") is tried first and is trusted only after a frame from the new position
 * has arrived. A recorder that refuses or ignores it gets a newly opened recording per position.
 *
 * All times are recorder times in ms since epoch; now is any steadily rising clock. Thread-safe.
 */
class PlaybackScrubber
{
public:
    static constexpr qint64 NoTime = -1;

    struct Seek {
        bool valid = false;
        qint64 targetMs = NoTime;
        bool inPlace = false;   // move within the open recording
        bool openDay = false;   // in place, but the whole day has to be opened first
    };
    struct Verdict {
        bool show = false;      // put this frame on screen
        bool seekDone = false;  // the pending request was answered; ask for nextSeek()
        qint64 timeMs = NoTime; // recording time of the frame, NoTime when not known
    };
    enum class Timeout { None, RetryDrag, ReopenPlayback };

    void reset();                               // other camera or recorder
    void begin();
    void setTarget(qint64 targetMs);            // NoTime: nothing recorded there
    void end();
    bool active() const;
    bool busy() const;                          // dragging, or a request is still out
    qint64 pendingTarget() const;

    // A recording was opened that can be moved around in between start and end.
    void sessionOpened(qint64 startMs, qint64 endMs);
    void sessionClosed();

    Seek nextSeek(qint64 now);
    // Normal playback from targetMs: true when the open recording can simply move there.
    bool startPlayback(qint64 targetMs, qint64 now);
    void seekRefused();                         // the recorder said no to moving in place
    Timeout checkTimeout(qint64 now);

    void previewShown(qint64 timeMs);           // a stored picture is on screen
    Verdict frame(qint64 frameMs);              // NoTime when the frame carries no time

private:
    bool covers(qint64 ms) const;
    static bool nearTarget(qint64 frameMs, qint64 targetMs);
    bool closerThanShown(qint64 ms) const;

    mutable QMutex m_mutex;
    bool m_active = false;
    qint64 m_target = NoTime;
    qint64 m_shown = NoTime;

    bool m_inFlight = false;
    Seek m_issued;
    qint64 m_issuedAt = 0;
    bool m_awaitingOpen = false;     // frames still arriving belong to the previous recording

    qint64 m_sessionStart = NoTime;
    qint64 m_sessionEnd = NoTime;
    qint64 m_openedAt = NoTime;      // position a new recording starts from, until its first dated frame
    qint64 m_streamPos = NoTime;     // time of the last decoded frame
    bool m_timesTrusted = false;     // frame times match the times we asked for
    bool m_inPlaceProven = false;
    bool m_inPlaceRefused = false;
};

#endif // PLAYBACKSCRUBBER_H
