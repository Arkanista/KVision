// Unit tests for resolveRecorderSdkPort(), parseAndValidateQuickPlaybackTime(),
// and concurrent ref-counted SdkSessionRegistry acquire/release/invalidate semantics.
// Build with -DKVISION_BUILD_TESTS=ON, run with ctest.
#include "quickplaybacktime.h"
#include "sdkportutils.h"
#include "sdksessionregistry.h"

#include <atomic>
#include <cstdio>
#include <mutex>
#include <thread>
#include <vector>

static int s_failed = 0;
#define CHECK(cond) \
    do { if (!(cond)) { ++s_failed; std::printf("FAILED %s:%d  %s\n", __func__, __LINE__, #cond); } } while (0)

static void testResolveRecorderSdkPort()
{
    // Defaults to 8000
    CHECK(resolveRecorderSdkPort(QJsonObject{}) == 8000);

    // Prefers sdkPort (number or numeric string) over legacy port
    {
        QJsonObject obj;
        obj.insert(QStringLiteral("sdkPort"), 8100);
        obj.insert(QStringLiteral("port"), 8200);
        CHECK(resolveRecorderSdkPort(obj) == 8100);
    }
    {
        QJsonObject obj;
        obj.insert(QStringLiteral("sdkPort"), QStringLiteral(" 8150 "));
        obj.insert(QStringLiteral("port"), 8200);
        CHECK(resolveRecorderSdkPort(obj) == 8150);
    }

    // Falls back to legacy port when sdkPort is invalid/out of range
    {
        QJsonObject obj;
        obj.insert(QStringLiteral("sdkPort"), 0);
        obj.insert(QStringLiteral("port"), QStringLiteral("8300"));
        CHECK(resolveRecorderSdkPort(obj) == 8300);
    }
    {
        QJsonObject obj;
        obj.insert(QStringLiteral("sdkPort"), 70000);
        obj.insert(QStringLiteral("port"), -5);
        CHECK(resolveRecorderSdkPort(obj) == 8000);
    }
    {
        QJsonObject obj;
        obj.insert(QStringLiteral("sdkPort"), QStringLiteral("abc"));
        obj.insert(QStringLiteral("port"), 65535);
        CHECK(resolveRecorderSdkPort(obj) == 65535);
    }
}

static void testParseQuickPlaybackTime()
{
    // Mid-day window: 14:00:00 .. 14:30:00
    const qint64 midEndMs = QDateTime(QDate(2026, 12, 30), QTime(14, 30, 0), Qt::LocalTime).toMSecsSinceEpoch();
    {
        const auto ok = parseAndValidateQuickPlaybackTime(QStringLiteral("14:15:30"), midEndMs);
        CHECK(ok.valid);
        CHECK(ok.offsetSec == 930);
        CHECK(ok.uiTimeMs == QDateTime(QDate(2026, 12, 30), QTime(14, 15, 30), Qt::LocalTime).toMSecsSinceEpoch());
    }
    {
        // Single-digit hour accepted if inside range
        const qint64 morningEndMs = QDateTime(QDate(2026, 12, 30), QTime(9, 15, 0), Qt::LocalTime).toMSecsSinceEpoch();
        const auto ok = parseAndValidateQuickPlaybackTime(QStringLiteral(" 9:00:00 "), morningEndMs);
        CHECK(ok.valid);
        CHECK(ok.offsetSec == 900);
    }
    {
        // Out of range returns LNG_01203 with formatted bounds
        const auto bad = parseAndValidateQuickPlaybackTime(QStringLiteral("13:59:59"), midEndMs);
        CHECK(!bad.valid);
        CHECK(bad.errorCode == QStringLiteral("LNG_01203"));
        CHECK(bad.windowStartText == QStringLiteral("14:00:00"));
        CHECK(bad.windowEndText == QStringLiteral("14:30:00"));
    }
    {
        // Invalid formats return LNG_01202
        CHECK(parseAndValidateQuickPlaybackTime(QStringLiteral("14:60:00"), midEndMs).errorCode == QStringLiteral("LNG_01202"));
        CHECK(parseAndValidateQuickPlaybackTime(QStringLiteral("24:00:00"), midEndMs).errorCode == QStringLiteral("LNG_01202"));
        CHECK(parseAndValidateQuickPlaybackTime(QStringLiteral("not-a-time"), midEndMs).errorCode == QStringLiteral("LNG_01202"));
        CHECK(parseAndValidateQuickPlaybackTime(QStringLiteral("14:15:00"), -1).errorCode == QStringLiteral("LNG_01202"));
    }

    // Midnight wrap window: 23:45:00 (Dec 30) .. 00:15:00 (Dec 31)
    const qint64 wrapEndMs = QDateTime(QDate(2026, 12, 31), QTime(0, 15, 0), Qt::LocalTime).toMSecsSinceEpoch();
    {
        const auto prevDay = parseAndValidateQuickPlaybackTime(QStringLiteral("23:50:00"), wrapEndMs);
        CHECK(prevDay.valid);
        CHECK(prevDay.offsetSec == 300);
        CHECK(prevDay.uiTimeMs == QDateTime(QDate(2026, 12, 30), QTime(23, 50, 0), Qt::LocalTime).toMSecsSinceEpoch());

        const auto nextDay = parseAndValidateQuickPlaybackTime(QStringLiteral("00:05:00"), wrapEndMs);
        CHECK(nextDay.valid);
        CHECK(nextDay.offsetSec == 1200);
        CHECK(nextDay.uiTimeMs == QDateTime(QDate(2026, 12, 31), QTime(0, 5, 0), Qt::LocalTime).toMSecsSinceEpoch());

        const auto outside = parseAndValidateQuickPlaybackTime(QStringLiteral("00:15:01"), wrapEndMs);
        CHECK(!outside.valid);
        CHECK(outside.errorCode == QStringLiteral("LNG_01203"));
    }
}

static void testSessionRegistryBasicAndRetirement()
{
    SdkSessionRegistry<long> reg;
    const QString key = QStringLiteral("192.168.1.50");

    CHECK(!reg.isLogged(key));
    CHECK(reg.insertPrimary(key, {10, 8000, QStringLiteral("admin"), QStringLiteral("pw"), 0, 1}) == -1);
    CHECK(reg.isLogged(key));

    // Second ref-counted acquire increments refCount
    const auto lease2 = reg.tryAcquireExisting(key, 8000, QStringLiteral("admin"), QStringLiteral("pw"), true);
    CHECK(lease2.userId == 10 && !lease2.isShared);

    // Invalidating while 2 refs are held defers logout (returns -1 immediate logout)
    long immediate = 999;
    CHECK(reg.invalidate(key, 10, &immediate));
    CHECK(immediate == -1);
    CHECK(!reg.isLogged(key));
    CHECK(reg.retiredCount() == 1);

    // Releasing first ref does not log out yet
    CHECK(reg.release(key, {10, false}) == -1);
    CHECK(reg.retiredCount() == 1);

    // Releasing final ref triggers logout exactly once
    CHECK(reg.release(key, lease2) == 10);
    CHECK(reg.retiredCount() == 0);

    // Shared session lifecycle: acquire twice, forceReleaseShared defers logout until last ref drops
    CHECK(reg.insertShared(key, {20, 8000, QStringLiteral("admin"), QStringLiteral("pw"), 42, 1}) == -1);
    int payload = 0;
    int refs = 0;
    CHECK(reg.tryAcquireShared(key, 8000, QStringLiteral("admin"), QStringLiteral("pw"), &payload, &refs) == 20);
    CHECK(payload == 42 && refs == 2);
    CHECK(reg.matchesAny(key, 8000, QStringLiteral("admin"), QStringLiteral("pw")));
    CHECK(reg.forceReleaseShared(key, 20) == -1);
    CHECK(reg.retiredCount() == 1);
    CHECK(reg.releaseShared(key, 20) == 20);
    CHECK(reg.retiredCount() == 0);
}

static void testSessionRegistryConcurrentAcquireInvalidate()
{
    SdkSessionRegistry<long> reg;
    std::mutex mu;
    std::atomic<long> nextId{1};
    std::atomic<int> activeLogoutCount{0};
    std::atomic<int> doubleLogoutCount{0};
    std::atomic<int> useAfterLogoutCount{0};
    std::vector<int> liveRefs(5000, 0);
    std::vector<bool> loggedOut(5000, false);

    const QString key = QStringLiteral("nvr.test");
    auto worker = [&](int tid) {
        for (int i = 0; i < 120; ++i) {
            SdkSessionRegistry<long>::Lease lease;
            {
                std::lock_guard<std::mutex> lock(mu);
                lease = reg.tryAcquireExisting(key, 8000, QStringLiteral("admin"), QStringLiteral("pw"), true);
                if (lease.userId < 0) {
                    const long newId = nextId++;
                    const long oldLogout = reg.insertPrimary(key, {newId, 8000, QStringLiteral("admin"), QStringLiteral("pw"), 0, 1});
                    if (oldLogout >= 0) {
                        if (liveRefs[oldLogout] > 0) useAfterLogoutCount++;
                        if (loggedOut[oldLogout]) doubleLogoutCount++;
                        loggedOut[oldLogout] = true;
                        activeLogoutCount++;
                    }
                    lease = {newId, false};
                }
                liveRefs[lease.userId]++;
            }

            // Simulate SDK work while holding the lease
            if ((i + tid) % 5 == 0) {
                std::lock_guard<std::mutex> lock(mu);
                long immediate = -1;
                reg.invalidate(key, lease.userId, &immediate);
                if (immediate >= 0) {
                    if (liveRefs[immediate] > 0) useAfterLogoutCount++;
                    if (loggedOut[immediate]) doubleLogoutCount++;
                    loggedOut[immediate] = true;
                    activeLogoutCount++;
                }
            }

            {
                std::lock_guard<std::mutex> lock(mu);
                liveRefs[lease.userId]--;
                const long logoutId = reg.release(key, lease);
                if (logoutId >= 0) {
                    if (liveRefs[logoutId] > 0) useAfterLogoutCount++;
                    if (loggedOut[logoutId]) doubleLogoutCount++;
                    loggedOut[logoutId] = true;
                    activeLogoutCount++;
                }
            }
        }
    };

    std::vector<std::thread> threads;
    for (int t = 0; t < 8; ++t) {
        threads.emplace_back(worker, t);
    }
    for (auto &th : threads) {
        th.join();
    }

    CHECK(useAfterLogoutCount == 0);
    CHECK(doubleLogoutCount == 0);
    CHECK(reg.retiredCount() == 0);
    const auto leftover = reg.drainAll();
    CHECK(activeLogoutCount + leftover.size() == (nextId - 1));
}

int main()
{
    testResolveRecorderSdkPort();
    testParseQuickPlaybackTime();
    testSessionRegistryBasicAndRetirement();
    testSessionRegistryConcurrentAcquireInvalidate();

    if (s_failed == 0) {
        std::printf("PASS: all session and utility tests passed\n");
        return 0;
    }
    std::printf("FAIL: %d assertion(s) failed\n", s_failed);
    return 1;
}
