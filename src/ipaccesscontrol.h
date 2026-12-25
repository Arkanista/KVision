#ifndef IPACCESSCONTROL_H
#define IPACCESSCONTROL_H

#include <QHostAddress>
#include <QString>
#include <QStringList>
#include <QVector>

// Pure QtCore/QtNetwork IP/CIDR/range access control policy for RemoteControl.
// Evaluation order:
//   1. Normalize IPv4-mapped IPv6 addresses (::ffff:a.b.c.d -> a.b.c.d) and clear scope ID.
//   2. Optional loopback safeguard (127.0.0.0/8, ::1/128).
//   3. Blocklist (deny always overrides allowlist & private networks).
//   4. Optional private/local networks (RFC 1918, link-local, ULA).
//   5. Allowlist (single IP, CIDR, or IPv4 range A-B).
//   6. Default-deny.
class IpAccessControl
{
public:
    struct Rule {
        QHostAddress subnet;
        int prefix = -1;
        quint32 rangeStart = 0;
        quint32 rangeEnd = 0;
        bool isRange = false;
        QString raw;

        bool matches(const QHostAddress &normalizedAddr) const;
    };

    struct ValidationResult {
        bool valid = true;
        int count = 0;
        QStringList invalidLines;
        bool hasPublicOrWildcard = false;
    };

    struct EvaluationResult {
        bool allowed = false;
        QString reason;      // "invalid" | "loopback" | "blocklist" | "private" | "allowlist" | "default-deny"
        QString matchedRule;
    };

    IpAccessControl() = default;

    void configure(bool allowPrivateNetworks,
                   bool allowLoopback,
                   const QString &allowRulesText,
                   const QString &blockRulesText);

    EvaluationResult evaluate(const QHostAddress &address) const;

    static QHostAddress normalizeAddress(const QHostAddress &address);
    static bool isLoopback(const QHostAddress &normalizedAddr);
    static bool isPrivateOrLocal(const QHostAddress &normalizedAddr);
    static ValidationResult parseRules(const QString &text, QVector<Rule> *outRules = nullptr);

private:
    bool m_allowPrivateNetworks = true;
    bool m_allowLoopback = true;
    QVector<Rule> m_allowRules;
    QVector<Rule> m_blockRules;
};

#endif // IPACCESSCONTROL_H
