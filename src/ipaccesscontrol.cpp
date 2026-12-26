#include "ipaccesscontrol.h"

#include <QPair>
#include <QRegularExpression>
#include <algorithm>

namespace {
bool isIPv4PrivateOrLocal(const QHostAddress &addr)
{
    static const QList<QPair<QHostAddress, int>> v4Nets = {
        QHostAddress::parseSubnet(QStringLiteral("127.0.0.0/8")),
        QHostAddress::parseSubnet(QStringLiteral("10.0.0.0/8")),
        QHostAddress::parseSubnet(QStringLiteral("172.16.0.0/12")),
        QHostAddress::parseSubnet(QStringLiteral("192.168.0.0/16")),
        QHostAddress::parseSubnet(QStringLiteral("169.254.0.0/16")),
    };
    return std::any_of(v4Nets.begin(), v4Nets.end(), [&addr](const QPair<QHostAddress, int> &net) {
        return addr.isInSubnet(net);
    });
}

bool isIPv6PrivateOrLocal(const QHostAddress &addr)
{
    static const QList<QPair<QHostAddress, int>> v6Nets = {
        QHostAddress::parseSubnet(QStringLiteral("::1/128")),
        QHostAddress::parseSubnet(QStringLiteral("fc00::/7")),
        QHostAddress::parseSubnet(QStringLiteral("fe80::/10")),
    };
    return std::any_of(v6Nets.begin(), v6Nets.end(), [&addr](const QPair<QHostAddress, int> &net) {
        return addr.isInSubnet(net);
    });
}

QString stripInlineComment(const QString &line)
{
    int cut = line.indexOf(QLatin1Char('#'));
    const int slash = line.indexOf(QStringLiteral("//"));
    if (slash >= 0 && (cut < 0 || slash < cut)) {
        cut = slash;
    }
    return (cut >= 0 ? line.left(cut) : line).trimmed();
}

bool isBroadOrPublicRule(const IpAccessControl::Rule &rule)
{
    if (rule.isRange) {
        static const QList<QPair<QHostAddress, int>> kPrivateV4Blocks = {
            QHostAddress::parseSubnet(QStringLiteral("10.0.0.0/8")),
            QHostAddress::parseSubnet(QStringLiteral("172.16.0.0/12")),
            QHostAddress::parseSubnet(QStringLiteral("192.168.0.0/16")),
            QHostAddress::parseSubnet(QStringLiteral("127.0.0.0/8")),
            QHostAddress::parseSubnet(QStringLiteral("169.254.0.0/16")),
            QHostAddress::parseSubnet(QStringLiteral("100.64.0.0/10"))
        };
        const QHostAddress startAddr(rule.rangeStart);
        const QHostAddress endAddr(rule.rangeEnd);
        for (const auto &block : kPrivateV4Blocks) {
            if (startAddr.isInSubnet(block) && endAddr.isInSubnet(block)) {
                return false;
            }
        }
        return true;
    }
    if (rule.subnet.protocol() == QAbstractSocket::IPv4Protocol) {
        if (rule.prefix < 8) {
            return true;
        }
        if (!IpAccessControl::isPrivateOrLocal(rule.subnet)) {
            return true;
        }
        // Check broadcast end of IPv4 CIDR to catch nets that spill out of RFC 1918
        bool ok = false;
        const quint32 base = rule.subnet.toIPv4Address(&ok);
        if (ok && rule.prefix > 0 && rule.prefix < 32) {
            const quint32 mask = (~quint32(0)) << (32 - rule.prefix);
            const quint32 netStart = base & mask;
            const quint32 netEnd = netStart | (~mask);
            if (!IpAccessControl::isPrivateOrLocal(QHostAddress(netStart))
                || !IpAccessControl::isPrivateOrLocal(QHostAddress(netEnd))) {
                return true;
            }
        }
        return false;
    }
    if (rule.subnet.protocol() == QAbstractSocket::IPv6Protocol) {
        if (rule.prefix < 7) {
            return true;
        }
        return !IpAccessControl::isPrivateOrLocal(rule.subnet);
    }
    return true;
}
} // namespace

bool IpAccessControl::Rule::matches(const QHostAddress &normalizedAddr) const
{
    if (normalizedAddr.isNull()) {
        return false;
    }
    if (isRange) {
        bool ok = false;
        const quint32 ip = normalizedAddr.toIPv4Address(&ok);
        return ok && ip >= rangeStart && ip <= rangeEnd;
    }
    if (normalizedAddr.protocol() != subnet.protocol()) {
        return false;
    }
    return normalizedAddr.isInSubnet(subnet, prefix);
}

QHostAddress IpAccessControl::normalizeAddress(const QHostAddress &address)
{
    if (address.isNull()) {
        return QHostAddress();
    }
    QHostAddress plain = address;
    plain.setScopeId(QString());
    bool isIPv4 = false;
    const quint32 ipv4 = plain.toIPv4Address(&isIPv4);
    if (isIPv4) {
        return QHostAddress(ipv4);
    }
    return plain;
}

bool IpAccessControl::isLoopback(const QHostAddress &normalizedAddr)
{
    if (normalizedAddr.isNull()) {
        return false;
    }
    if (normalizedAddr.protocol() == QAbstractSocket::IPv4Protocol) {
        return normalizedAddr.isInSubnet(QHostAddress::parseSubnet(QStringLiteral("127.0.0.0/8")));
    }
    if (normalizedAddr.protocol() == QAbstractSocket::IPv6Protocol) {
        return normalizedAddr.isInSubnet(QHostAddress::parseSubnet(QStringLiteral("::1/128")));
    }
    return false;
}

bool IpAccessControl::isPrivateOrLocal(const QHostAddress &normalizedAddr)
{
    if (normalizedAddr.isNull()) {
        return false;
    }
    if (normalizedAddr.protocol() == QAbstractSocket::IPv4Protocol) {
        return isIPv4PrivateOrLocal(normalizedAddr);
    }
    if (normalizedAddr.protocol() == QAbstractSocket::IPv6Protocol) {
        return isIPv6PrivateOrLocal(normalizedAddr);
    }
    return false;
}

IpAccessControl::ValidationResult IpAccessControl::parseRules(const QString &text, QVector<Rule> *outRules)
{
    ValidationResult res;
    if (outRules) {
        outRules->clear();
    }

    const QStringList rawLines = text.split(QRegularExpression(QStringLiteral("[\\r\\n]+")));
    QStringList entries;
    for (const QString &rawLine : rawLines) {
        const QString noComment = stripInlineComment(rawLine);
        if (noComment.isEmpty()) {
            continue;
        }
        const QStringList tokens = noComment.split(QRegularExpression(QStringLiteral("[,;]+")), Qt::SkipEmptyParts);
        for (const QString &tok : tokens) {
            const QString trimmed = tok.trimmed();
            if (!trimmed.isEmpty()) {
                entries.append(trimmed);
            }
        }
    }
    for (const QString &entry : entries) {

        Rule rule;
        rule.raw = entry;

        if (entry.contains(QLatin1Char('-')) && !entry.contains(QLatin1Char('/'))) {
            const QStringList parts = entry.split(QLatin1Char('-'));
            if (parts.size() != 2) {
                res.valid = false;
                res.invalidLines.append(entry);
                continue;
            }
            const QHostAddress a(parts[0].trimmed());
            const QHostAddress b(parts[1].trimmed());
            bool okA = false, okB = false;
            const quint32 ipA = normalizeAddress(a).toIPv4Address(&okA);
            const quint32 ipB = normalizeAddress(b).toIPv4Address(&okB);
            if (a.isNull() || b.isNull() || !okA || !okB || ipA > ipB) {
                res.valid = false;
                res.invalidLines.append(entry);
                continue;
            }
            rule.isRange = true;
            rule.rangeStart = ipA;
            rule.rangeEnd = ipB;
        } else if (entry.contains(QLatin1Char('/'))) {
            const QStringList parts = entry.split(QLatin1Char('/'));
            if (parts.size() != 2) {
                res.valid = false;
                res.invalidLines.append(entry);
                continue;
            }
            const QString ipPart = parts[0].trimmed();
            const QString prefixPart = parts[1].trimmed();
            bool prefixOk = false;
            const int prefix = prefixPart.toInt(&prefixOk);
            const QHostAddress parsedAddr(ipPart);
            if (!prefixOk || parsedAddr.isNull()) {
                res.valid = false;
                res.invalidLines.append(entry);
                continue;
            }
            const QHostAddress norm = normalizeAddress(parsedAddr);
            const int maxPrefix = (norm.protocol() == QAbstractSocket::IPv4Protocol) ? 32 : 128;
            if (prefix < 0 || prefix > maxPrefix) {
                res.valid = false;
                res.invalidLines.append(entry);
                continue;
            }
            // Note: parseSubnet normalizes 192.168.1.5/24 -> 192.168.1.0/24 cleanly.
            const auto subnetPair = QHostAddress::parseSubnet(QStringLiteral("%1/%2").arg(norm.toString()).arg(prefix));
            if (subnetPair.first.isNull() || subnetPair.second < 0) {
                res.valid = false;
                res.invalidLines.append(entry);
                continue;
            }
            rule.subnet = subnetPair.first;
            rule.prefix = subnetPair.second;
        } else {
            const QHostAddress parsedAddr(entry);
            if (parsedAddr.isNull()) {
                res.valid = false;
                res.invalidLines.append(entry);
                continue;
            }
            const QHostAddress norm = normalizeAddress(parsedAddr);
            rule.subnet = norm;
            rule.prefix = (norm.protocol() == QAbstractSocket::IPv4Protocol) ? 32 : 128;
        }

        if (isBroadOrPublicRule(rule)) {
            res.hasPublicOrWildcard = true;
        }
        res.count++;
        if (outRules) {
            outRules->append(rule);
        }
    }

    return res;
}

void IpAccessControl::configure(bool allowPrivateNetworks,
                                bool allowLoopback,
                                const QString &allowRulesText,
                                const QString &blockRulesText)
{
    m_allowPrivateNetworks = allowPrivateNetworks;
    m_allowLoopback = allowLoopback;
    parseRules(allowRulesText, &m_allowRules);
    parseRules(blockRulesText, &m_blockRules);
}

IpAccessControl::EvaluationResult IpAccessControl::evaluate(const QHostAddress &address) const
{
    const QHostAddress norm = normalizeAddress(address);
    if (norm.isNull()) {
        return { false, QStringLiteral("invalid"), QString() };
    }
    if (m_allowLoopback && isLoopback(norm)) {
        return { true, QStringLiteral("loopback"), QStringLiteral("localhost") };
    }
    for (const Rule &rule : m_blockRules) {
        if (rule.matches(norm)) {
            return { false, QStringLiteral("blocklist"), rule.raw };
        }
    }
    if (m_allowPrivateNetworks && isPrivateOrLocal(norm)) {
        return { true, QStringLiteral("private"), QStringLiteral("LAN / RFC 1918") };
    }
    for (const Rule &rule : m_allowRules) {
        if (rule.matches(norm)) {
            return { true, QStringLiteral("allowlist"), rule.raw };
        }
    }
    return { false, QStringLiteral("default-deny"), QString() };
}
