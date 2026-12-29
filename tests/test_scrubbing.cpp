// Tests for dragging the playback timeline: PlaybackScrubber and PreviewFrameCache.
// Build with -DKVISION_BUILD_TESTS=ON, run with ctest.
#include "playbackscrubber.h"
#include "previewframecache.h"

#include <QCoreApplication>
#include <cstdio>

static int s_failed = 0;
#define CHECK(cond) \
    do { if (!(cond)) { ++s_failed; std::printf("FAILED %s:%d  %s\n", __func__, __LINE__, #cond); } } while (0)

namespace {
constexpr qint64 kNone = PlaybackScrubber::NoTime;
constexpr qint64 kDay = 1700000000000LL;
constexpr qint64 kHour = 3600000LL;
constexpr qint64 at(qint64 hours, qint64 seconds = 0) { return kDay + hours * kHour + seconds * 1000; }

// A recording playing from 14:00 whose frame times are right.
void playing(PlaybackScrubber &s)
{
    s.startPlayback(at(14), 0);
    s.sessionOpened(at(14), at(24) - 1000);
    s.frame(at(14) - 2000);
}
}

static void normalPlaybackShowsEverything()
{
    PlaybackScrubber s;
    CHECK(!s.startPlayback(at(14), 0)); // nothing open yet
    s.sessionOpened(at(14), at(24));
    CHECK(s.frame(kNone).show);
    CHECK(s.frame(at(14)).show);
    CHECK(!s.busy());
}

static void movesInPlaceAndProvesIt()
{
    PlaybackScrubber s;
    playing(s);
    s.begin();
    s.setTarget(at(16));
    const auto seek = s.nextSeek(1000);
    CHECK(seek.valid && seek.inPlace && !seek.openDay && seek.targetMs == at(16));
    CHECK(!s.nextSeek(1100).valid);           // one request at a time
    CHECK(!s.frame(at(14, 1)).seekDone);      // left over from the old position
    const auto v = s.frame(at(16) - 3000);
    CHECK(v.seekDone && v.show);
    CHECK(s.startPlayback(at(17), 2000));     // proven: no reopening on release
    CHECK(!s.frame(at(16)).show);             // old position stays hidden
    CHECK(s.frame(at(17)).show);
    CHECK(!s.busy());
}

static void newestTargetWins()
{
    PlaybackScrubber s;
    playing(s);
    s.begin();
    s.setTarget(at(15));
    CHECK(s.nextSeek(1000).targetMs == at(15));
    s.setTarget(at(16));
    s.setTarget(at(18));
    s.frame(at(15));
    CHECK(s.nextSeek(1200).targetMs == at(18));
}

static void freezesAtTheTarget()
{
    PlaybackScrubber s;
    playing(s);
    s.begin();
    s.setTarget(at(16));
    s.nextSeek(1000);
    CHECK(s.frame(at(16, -3)).show);
    CHECK(s.frame(at(16, -1)).show);
    CHECK(s.frame(at(16)).show);
    CHECK(!s.frame(at(16, 1)).show);          // the recording runs on, the picture does not
    CHECK(!s.nextSeek(5000).valid);
}

static void earlierThanTheOpenPartOpensTheDay()
{
    PlaybackScrubber s;
    playing(s);
    s.begin();
    s.setTarget(at(9));
    const auto seek = s.nextSeek(1000);
    CHECK(seek.valid && seek.inPlace && seek.openDay);
    CHECK(!s.frame(at(9)).seekDone);          // frames of the recording being closed do not count
    s.sessionOpened(at(0), at(24));
    CHECK(!s.frame(at(0)).show);              // the day starts at midnight before it moves
    CHECK(s.frame(at(9)).show);
    s.setTarget(at(8));
    CHECK(!s.nextSeek(2000).openDay);
}

static void recorderThatIgnoresMovingGetsReopened()
{
    PlaybackScrubber s;
    playing(s);
    s.begin();
    s.setTarget(at(16));
    s.nextSeek(1000);
    s.frame(at(14, 5));
    CHECK(s.checkTimeout(2000) == PlaybackScrubber::Timeout::None);
    CHECK(s.checkTimeout(2600) == PlaybackScrubber::Timeout::RetryDrag);
    const auto again = s.nextSeek(2600);
    CHECK(again.valid && !again.inPlace && again.targetMs == at(16));
    s.sessionOpened(at(16), at(24));
    CHECK(s.frame(at(16)).show);
    CHECK(!s.startPlayback(at(17), 4000));    // and never trusted again for this camera
    CHECK(!s.frame(at(16, 1)).show);
    s.sessionOpened(at(17), at(24));
    CHECK(s.frame(at(17)).show);
}

static void refusalActsAtOnce()
{
    PlaybackScrubber s;
    playing(s);
    s.begin();
    s.setTarget(at(16));
    s.nextSeek(100000);
    s.seekRefused();
    CHECK(s.checkTimeout(100010) == PlaybackScrubber::Timeout::RetryDrag);
    CHECK(!s.nextSeek(100020).inPlace);
}

static void releaseThatFailsReopensPlayback()
{
    PlaybackScrubber s;
    playing(s);
    s.begin();
    s.setTarget(at(16));
    s.nextSeek(1000);
    s.frame(at(16));
    CHECK(s.startPlayback(at(20), 2000));
    CHECK(s.pendingTarget() == at(20));
    CHECK(s.checkTimeout(4000) == PlaybackScrubber::Timeout::ReopenPlayback);
    CHECK(!s.frame(at(16, 9)).show);          // the old position does not flash up meanwhile
    s.sessionOpened(at(20), at(24));
    CHECK(s.frame(at(20)).show);
    CHECK(s.frame(at(20, 60)).show);
}

static void framesWithoutUsableTimes()
{
    for (const qint64 wrong : {kNone, at(100)}) {
        PlaybackScrubber s;
        s.startPlayback(at(14), 0);
        s.sessionOpened(at(14), at(24));
        CHECK(s.frame(wrong).show);
        s.begin();
        s.setTarget(at(16));
        const auto seek = s.nextSeek(1000);
        CHECK(seek.valid && !seek.inPlace);
        CHECK(!s.frame(wrong).show);          // still the previous recording
        s.sessionOpened(at(16), at(24));
        const auto v = s.frame(wrong);
        CHECK(v.show && v.seekDone && v.timeMs == at(16));
        CHECK(!s.frame(wrong).show);          // frozen
    }
}

static void gapShowsNothing()
{
    PlaybackScrubber s;
    playing(s);
    s.begin();
    s.setTarget(kNone);
    CHECK(!s.nextSeek(1000).valid);
    CHECK(!s.frame(at(14, 1)).show);
}

static void storedPictureIsNotReplacedByAWorseFrame()
{
    PlaybackScrubber s;
    playing(s);
    s.begin();
    s.setTarget(at(16));
    s.previewShown(at(16) - 1000);
    CHECK(s.nextSeek(1000).valid);
    CHECK(!s.frame(at(16) - 5000).show);
    CHECK(s.frame(at(16)).show);
    s.setTarget(at(15));
    s.previewShown(at(15) + 200);
    CHECK(!s.nextSeek(2000).valid);           // close enough, the recorder is left alone
}

static QImage picture(int width, QRgb colour)
{
    QImage img(width, width * 9 / 16, QImage::Format_RGB32);
    img.fill(colour);
    return img;
}

static void cacheFindsTheNearest()
{
    PreviewFrameCache c;
    c.setMaxWidth(320);
    c.insert(10000, picture(1280, qRgb(255, 0, 0)));
    c.insert(20000, picture(1280, qRgb(0, 0, 255)));
    qint64 found = 0;
    const QImage img = c.nearest(16000, 5000, &found);
    CHECK(found == 20000 && img.width() == 320 && qBlue(img.pixel(5, 5)) > 200);
    c.nearest(14000, 5000, &found);
    CHECK(found == 10000);
    c.nearest(99000, 100000, &found);
    CHECK(found == 20000);
    CHECK(c.nearest(15000, 1000).isNull());
    CHECK(!c.wants(10500) && !c.wants(9500) && c.wants(11000));
}

static void cacheKeepsToItsLimit()
{
    PreviewFrameCache c;
    for (int i = 0; i < 20; ++i) {
        c.insert(i * 1000, picture(320, qRgb(i * 10, 0, 0)));
    }
    CHECK(c.count() == 20);
    CHECK(!c.nearest(0, 100).isNull());       // used just now, so it stays
    c.setMaxBytes(c.bytes() / 2);
    CHECK(c.count() < 20 && c.count() > 5);
    CHECK(!c.nearest(0, 100).isNull());
    CHECK(c.nearest(1000, 100).isNull());
    c.setMaxBytes(0);
    CHECK(c.count() == 0 && c.bytes() == 0 && !c.wants(5));
}

int main(int argc, char **argv)
{
    QCoreApplication app(argc, argv);
    normalPlaybackShowsEverything();
    movesInPlaceAndProvesIt();
    newestTargetWins();
    freezesAtTheTarget();
    earlierThanTheOpenPartOpensTheDay();
    recorderThatIgnoresMovingGetsReopened();
    refusalActsAtOnce();
    releaseThatFailsReopensPlayback();
    framesWithoutUsableTimes();
    gapShowsNothing();
    storedPictureIsNotReplacedByAWorseFrame();
    cacheFindsTheNearest();
    cacheKeepsToItsLimit();
    std::printf(s_failed ? "%d check(s) FAILED\n" : "all passed\n", s_failed);
    return s_failed ? 1 : 0;
}
