// Tests for SDK login lockout/auth-failure backoff policy: SdkLoginGuard.
// Build with -DKVISION_BUILD_TESTS=ON, run with ctest.
#include "sdkloginguard.h"

#include <cstdio>

static int s_failed = 0;
#define CHECK(cond) \
    do { if (!(cond)) { ++s_failed; std::printf("FAILED %s:%d  %s\n", __func__, __LINE__, #cond); } } while (0)

static void initiallyAllowsLogin()
{
    SdkLoginGuard guard;
    const auto res = guard.check(QStringLiteral("192.168.1.10"), 8000, QStringLiteral("admin"), QStringLiteral("secret"), 1000);
    CHECK(res.allowed);
    CHECK(res.errorCode == 0);
    CHECK(res.remainingMs == 0);
}

static void transientErrorsAreNotBlocked()
{
    SdkLoginGuard guard(60000, 60000);
    CHECK(!SdkLoginGuard::isAuthOrLockoutError(7));
    CHECK(!SdkLoginGuard::isAuthOrLockoutError(10));
    CHECK(!SdkLoginGuard::isAuthOrLockoutError(52));

    guard.recordFailure(QStringLiteral("192.168.1.10"), 8000, QStringLiteral("admin"), QStringLiteral("secret"), 7, 1000);
    guard.recordFailure(QStringLiteral("192.168.1.10"), 8000, QStringLiteral("admin"), QStringLiteral("secret"), 10, 1000);
    guard.recordFailure(QStringLiteral("192.168.1.10"), 8000, QStringLiteral("admin"), QStringLiteral("secret"), 52, 1000);

    CHECK(guard.check(QStringLiteral("192.168.1.10"), 8000, QStringLiteral("admin"), QStringLiteral("secret"), 2000).allowed);
}

static void authErrorsBlockExactCredentialsAndExpire()
{
    for (int err : {SdkLoginGuard::kErrorPasswordError, SdkLoginGuard::kErrorUserNotExist}) {
        SdkLoginGuard guard(60000, 120000);
        CHECK(SdkLoginGuard::isAuthOrLockoutError(err));

        guard.recordFailure(QStringLiteral(" NVR.Local "), 7000, QStringLiteral(" admin "), QStringLiteral("wrong"), err, 10000);

        // Normalized host/username still blocked during cooldown
        const auto blocked = guard.check(QStringLiteral("nvr.local"), 7000, QStringLiteral("admin"), QStringLiteral("wrong"), 25000);
        CHECK(!blocked.allowed);
        CHECK(blocked.errorCode == err);
        CHECK(blocked.remainingMs == 45000);

        // Changing password, username, or port is allowed immediately
        CHECK(guard.check(QStringLiteral("nvr.local"), 7000, QStringLiteral("admin"), QStringLiteral("fixed"), 25000).allowed);
        CHECK(guard.check(QStringLiteral("nvr.local"), 7000, QStringLiteral("viewer"), QStringLiteral("wrong"), 25000).allowed);
        CHECK(guard.check(QStringLiteral("nvr.local"), 8000, QStringLiteral("admin"), QStringLiteral("wrong"), 25000).allowed);

        // Expires once cooldown elapses
        const auto expired = guard.check(QStringLiteral("nvr.local"), 7000, QStringLiteral("admin"), QStringLiteral("wrong"), 70000);
        CHECK(expired.allowed);
        CHECK(expired.errorCode == 0);
        CHECK(expired.remainingMs == 0);
    }
}

static void lockedAccountBlocksSameUserRegardlessOfPassword()
{
    SdkLoginGuard guard(30000, 120000);
    CHECK(SdkLoginGuard::isAuthOrLockoutError(SdkLoginGuard::kErrorUserLocked));

    guard.recordFailure(QStringLiteral("10.0.0.5"), 7000, QStringLiteral("admin"), QStringLiteral("pass1"), SdkLoginGuard::kErrorUserLocked, 5000);

    // Same user blocked even with a different password
    const auto blockedSame = guard.check(QStringLiteral("10.0.0.5"), 7000, QStringLiteral("admin"), QStringLiteral("pass2"), 15000);
    CHECK(!blockedSame.allowed);
    CHECK(blockedSame.errorCode == SdkLoginGuard::kErrorUserLocked);
    CHECK(blockedSame.remainingMs == 110000);

    // Different username on the same recorder is still allowed
    CHECK(guard.check(QStringLiteral("10.0.0.5"), 7000, QStringLiteral("operator"), QStringLiteral("pass2"), 15000).allowed);

    // Expires after account-locked cooldown
    CHECK(guard.check(QStringLiteral("10.0.0.5"), 7000, QStringLiteral("admin"), QStringLiteral("pass2"), 125000).allowed);
}

static void clearForHostRemovesAllPortsCaseInsensitively()
{
    SdkLoginGuard guard(60000, 60000);
    guard.recordFailure(QStringLiteral("NVR-1.lan"), 7000, QStringLiteral("admin"), QStringLiteral("p"), SdkLoginGuard::kErrorPasswordError, 1000);
    guard.recordFailure(QStringLiteral("nvr-1.lan"), 8000, QStringLiteral("admin"), QStringLiteral("p"), SdkLoginGuard::kErrorUserLocked, 1000);
    guard.recordFailure(QStringLiteral("nvr-2.lan"), 8000, QStringLiteral("admin"), QStringLiteral("p"), SdkLoginGuard::kErrorPasswordError, 1000);

    guard.clearForHost(QStringLiteral(" nvr-1.LAN "));

    CHECK(guard.check(QStringLiteral("nvr-1.lan"), 7000, QStringLiteral("admin"), QStringLiteral("p"), 2000).allowed);
    CHECK(guard.check(QStringLiteral("nvr-1.lan"), 8000, QStringLiteral("admin"), QStringLiteral("p"), 2000).allowed);
    CHECK(!guard.check(QStringLiteral("nvr-2.lan"), 8000, QStringLiteral("admin"), QStringLiteral("p"), 2000).allowed);

    guard.clearAll();
    CHECK(guard.check(QStringLiteral("nvr-2.lan"), 8000, QStringLiteral("admin"), QStringLiteral("p"), 2000).allowed);
}

static void passwordWhitespaceIsPreserved()
{
    SdkLoginGuard guard(60000, 60000);
    guard.recordFailure(QStringLiteral("192.168.1.20"), 8000, QStringLiteral("admin"), QStringLiteral(" pass "), SdkLoginGuard::kErrorPasswordError, 1000);

    CHECK(!guard.check(QStringLiteral("192.168.1.20"), 8000, QStringLiteral("admin"), QStringLiteral(" pass "), 2000).allowed);
    CHECK(guard.check(QStringLiteral("192.168.1.20"), 8000, QStringLiteral("admin"), QStringLiteral("pass"), 2000).allowed);
}

static void staleSessionErrorsClassified()
{
    for (int err : {7, 8, 9, 10, 12, 73, 102, 154}) {
        CHECK(SdkLoginGuard::isStaleSessionError(err));
    }
    for (int err : {0, 1, 2, 17, 23, 47, 52, 153}) {
        CHECK(!SdkLoginGuard::isStaleSessionError(err));
    }
}

int main()
{
    initiallyAllowsLogin();
    transientErrorsAreNotBlocked();
    authErrorsBlockExactCredentialsAndExpire();
    lockedAccountBlocksSameUserRegardlessOfPassword();
    clearForHostRemovesAllPortsCaseInsensitively();
    passwordWhitespaceIsPreserved();
    staleSessionErrorsClassified();

    if (s_failed > 0) {
        std::printf("%d check(s) FAILED\n", s_failed);
        return 1;
    }
    std::printf("All SdkLoginGuard checks passed\n");
    return 0;
}
