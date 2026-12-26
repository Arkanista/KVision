#include <gtest/gtest.h>

#include "../../../ipaccesscontrol.h"

TEST(IpAccessControl, DefaultAllowsPrivateAndDeniesPublic)
{
    IpAccessControl acl;
    acl.configure(true, true, QString(), QString());

    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("127.0.0.1"))).allowed);
    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("::1"))).allowed);
    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("192.168.1.42"))).allowed);
    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("10.0.5.10"))).allowed);
    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("172.16.1.253"))).allowed);
    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("::ffff:192.168.1.5"))).allowed);
    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("fe80::1%eth0"))).allowed);

    EXPECT_FALSE(acl.evaluate(QHostAddress(QStringLiteral("8.8.8.8"))).allowed);
    EXPECT_FALSE(acl.evaluate(QHostAddress(QStringLiteral("::ffff:8.8.8.8"))).allowed);
    EXPECT_EQ(acl.evaluate(QHostAddress(QStringLiteral("8.8.8.8"))).reason, QStringLiteral("default-deny"));
    EXPECT_FALSE(acl.evaluate(QHostAddress()).allowed);
}

TEST(IpAccessControl, BlocklistOverridesAllowlistAndPrivateNetworks)
{
    IpAccessControl acl;
    acl.configure(true, true,
                  QStringLiteral("192.168.1.50\n10.192.1.0/24"),
                  QStringLiteral("192.168.1.50\n192.168.2.0/24"));

    const auto blocked = acl.evaluate(QHostAddress(QStringLiteral("192.168.1.50")));
    EXPECT_FALSE(blocked.allowed);
    EXPECT_EQ(blocked.reason, QStringLiteral("blocklist"));

    const auto blockedSub = acl.evaluate(QHostAddress(QStringLiteral("192.168.2.15")));
    EXPECT_FALSE(blockedSub.allowed);
    EXPECT_EQ(blockedSub.reason, QStringLiteral("blocklist"));

    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("192.168.1.51"))).allowed);
    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("10.192.1.9"))).allowed);
}

TEST(IpAccessControl, StrictAllowlistWhenPrivateDisabled)
{
    IpAccessControl acl;
    acl.configure(false, true,
                  QStringLiteral("# WireGuard subnet\n10.192.1.0/24, 192.168.1.10-192.168.1.20 // range"),
                  QString());

    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("127.0.0.1"))).allowed);
    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("::1"))).allowed);
    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("10.192.1.4"))).allowed);
    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("192.168.1.10"))).allowed);
    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("192.168.1.15"))).allowed);
    EXPECT_TRUE(acl.evaluate(QHostAddress(QStringLiteral("192.168.1.20"))).allowed);

    EXPECT_FALSE(acl.evaluate(QHostAddress(QStringLiteral("192.168.1.9"))).allowed);
    EXPECT_FALSE(acl.evaluate(QHostAddress(QStringLiteral("192.168.1.21"))).allowed);
    EXPECT_FALSE(acl.evaluate(QHostAddress(QStringLiteral("172.16.1.10"))).allowed);
}

TEST(IpAccessControl, LoopbackCanBeBlockedWhenSafeguardDisabled)
{
    IpAccessControl acl;
    acl.configure(false, false, QString(), QStringLiteral("127.0.0.1"));

    EXPECT_FALSE(acl.evaluate(QHostAddress(QStringLiteral("127.0.0.1"))).allowed);
    EXPECT_FALSE(acl.evaluate(QHostAddress(QStringLiteral("::1"))).allowed);
}

TEST(IpAccessControl, ValidationAndPublicWildcardDetection)
{
    const auto invalid = IpAccessControl::parseRules(QStringLiteral("999.1.1.1\n192.168.1.0/33\n192.168.1.20-192.168.1.10\nnot-an-ip"));
    EXPECT_FALSE(invalid.valid);
    EXPECT_EQ(invalid.invalidLines.size(), 4);

    const auto priv = IpAccessControl::parseRules(QStringLiteral("10.0.0.0/8\n192.168.1.5\n172.16.0.1-172.16.0.10\nfd00::/8"));
    EXPECT_TRUE(priv.valid);
    EXPECT_EQ(priv.count, 4);
    EXPECT_FALSE(priv.hasPublicOrWildcard);

    const auto wildcard = IpAccessControl::parseRules(QStringLiteral("0.0.0.0/0"));
    EXPECT_TRUE(wildcard.valid);
    EXPECT_TRUE(wildcard.hasPublicOrWildcard);

    const auto pub = IpAccessControl::parseRules(QStringLiteral("8.8.8.8"));
    EXPECT_TRUE(pub.valid);
    EXPECT_TRUE(pub.hasPublicOrWildcard);
}

TEST(IpAccessControl, HandlesCommasInCommentsAndCrossBlockPublicRanges)
{
    const auto withComments = IpAccessControl::parseRules(
        QStringLiteral("# Office, VPN; branch\n10.0.0.0/24 // floor 1, desk 2\n192.168.1.10; 192.168.1.20"));
    EXPECT_TRUE(withComments.valid);
    EXPECT_EQ(withComments.count, 3);
    EXPECT_FALSE(withComments.hasPublicOrWildcard);

    const auto spanning = IpAccessControl::parseRules(QStringLiteral("10.0.0.1-192.168.1.1"));
    EXPECT_TRUE(spanning.valid);
    EXPECT_TRUE(spanning.hasPublicOrWildcard);
}
