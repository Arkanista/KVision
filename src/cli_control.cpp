#include "cli_control.h"
#include "demomode.h"
#include "ipaccesscontrol.h"
#include "remotecontrol.h"

#include <QCoreApplication>
#include <QCryptographicHash>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QHostInfo>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLocalSocket>
#include <QSettings>
#include <QSysInfo>

#ifndef QT_NO_SSL
#include <QSslCertificate>
#include <QSslSocket>
#endif

#include <cstdio>
#include <cstring>
#include <iostream>
#include <string>

#ifdef _WIN32
#include <io.h>
#include <windows.h>
#else
#include <termios.h>
#include <unistd.h>
#endif

namespace {

enum class IpcStatus {
    Ok,
    NotRunning,
    Error
};

QString readIniStringValue(const QSettings &settings, const QString &key)
{
    const QVariant val = settings.value(key, QString());
    if (val.type() == QVariant::StringList) {
        return val.toStringList().join(QStringLiteral(", "));
    }
    return val.toString();
}

#ifdef _WIN32
void attachParentConsoleIfNeeded()
{
    if (!AttachConsole(ATTACH_PARENT_PROCESS)) {
        return;
    }
    FILE *fp = nullptr;
    if (GetFileType(GetStdHandle(STD_OUTPUT_HANDLE)) == FILE_TYPE_UNKNOWN) {
        freopen_s(&fp, "CONOUT$", "w", stdout);
    }
    if (GetFileType(GetStdHandle(STD_ERROR_HANDLE)) == FILE_TYPE_UNKNOWN) {
        freopen_s(&fp, "CONOUT$", "w", stderr);
    }
    if (GetFileType(GetStdHandle(STD_INPUT_HANDLE)) == FILE_TYPE_UNKNOWN) {
        freopen_s(&fp, "CONIN$", "r", stdin);
    }
}
#endif

bool stdinIsTty()
{
#ifdef _WIN32
    return _isatty(_fileno(stdin)) != 0;
#else
    return ::isatty(STDIN_FILENO) != 0;
#endif
}

bool readRawLine(std::string &out)
{
    if (!std::getline(std::cin, out)) {
        return false;
    }
    if (!out.empty() && out.back() == '\r') {
        out.pop_back();
    }
    return true;
}

bool readLinePrompt(const QString &prompt, QString &out, const QString &defaultValue = QString())
{
    if (defaultValue.isEmpty()) {
        std::fprintf(stderr, "%s: ", qPrintable(prompt));
    } else {
        std::fprintf(stderr, "%s [%s]: ", qPrintable(prompt), qPrintable(defaultValue));
    }
    std::fflush(stderr);
    std::string line;
    if (!readRawLine(line)) {
        return false;
    }
    const QString trimmed = QString::fromUtf8(line.c_str()).trimmed();
    out = trimmed.isEmpty() ? defaultValue : trimmed;
    return true;
}

bool readYesNoPrompt(const QString &prompt, bool defaultYes, bool &out)
{
    const char *hint = defaultYes ? "Y/n" : "y/N";
    std::fprintf(stderr, "%s [%s]: ", qPrintable(prompt), hint);
    std::fflush(stderr);
    std::string line;
    if (!readRawLine(line)) {
        return false;
    }
    const QString val = QString::fromUtf8(line.c_str()).trimmed().toLower();
    if (val.isEmpty()) {
        out = defaultYes;
        return true;
    }
    if (val == QLatin1String("y") || val == QLatin1String("yes") || val == QLatin1String("1") || val == QLatin1String("true") || val == QLatin1String("tak") || val == QLatin1String("t")) {
        out = true;
        return true;
    }
    if (val == QLatin1String("n") || val == QLatin1String("no") || val == QLatin1String("0") || val == QLatin1String("false") || val == QLatin1String("nie")) {
        out = false;
        return true;
    }
    out = defaultYes;
    return true;
}

bool readPasswordHidden(const QString &prompt, QString &out)
{
    std::fprintf(stderr, "%s: ", qPrintable(prompt));
    std::fflush(stderr);

    std::string line;
#ifdef _WIN32
    HANDLE hStdin = GetStdHandle(STD_INPUT_HANDLE);
    DWORD mode = 0;
    const bool hasMode = (hStdin != INVALID_HANDLE_VALUE && GetConsoleMode(hStdin, &mode) != 0);
    if (hasMode) {
        SetConsoleMode(hStdin, mode & ~ENABLE_ECHO_INPUT);
    }
    const bool ok = readRawLine(line);
    if (hasMode) {
        SetConsoleMode(hStdin, mode);
    }
#else
    struct termios oldt {};
    const bool hasTerm = (::tcgetattr(STDIN_FILENO, &oldt) == 0);
    if (hasTerm) {
        struct termios newt = oldt;
        newt.c_lflag &= ~static_cast<tcflag_t>(ECHO);
        ::tcsetattr(STDIN_FILENO, TCSANOW, &newt);
    }
    const bool ok = readRawLine(line);
    if (hasTerm) {
        ::tcsetattr(STDIN_FILENO, TCSANOW, &oldt);
    }
#endif
    std::fprintf(stderr, "\n");
    std::fflush(stderr);
    if (!ok) {
        return false;
    }
    out = QString::fromUtf8(line.c_str());
    return true;
}

QString readPasswordFromStdin()
{
    std::string line;
    if (!readRawLine(line)) {
        return QString();
    }
    return QString::fromUtf8(line.c_str());
}

bool parseBoolToken(const QString &token, bool &outValue)
{
    const QString v = token.trimmed().toLower();
    if (v == QLatin1String("true") || v == QLatin1String("1") || v == QLatin1String("yes") || v == QLatin1String("on")) {
        outValue = true;
        return true;
    }
    if (v == QLatin1String("false") || v == QLatin1String("0") || v == QLatin1String("no") || v == QLatin1String("off")) {
        outValue = false;
        return true;
    }
    return false;
}

QString formatUptime(qint64 seconds)
{
    if (seconds < 0) {
        seconds = 0;
    }
    const qint64 days = seconds / 86400;
    const qint64 hours = (seconds % 86400) / 3600;
    const qint64 mins = (seconds % 3600) / 60;
    const qint64 secs = seconds % 60;
    if (days > 0) {
        return QStringLiteral("%1d %2h %3m %4s").arg(days).arg(hours).arg(mins).arg(secs);
    }
    if (hours > 0) {
        return QStringLiteral("%1h %2m %3s").arg(hours).arg(mins).arg(secs);
    }
    if (mins > 0) {
        return QStringLiteral("%1m %2s").arg(mins).arg(secs);
    }
    return QStringLiteral("%1s").arg(secs);
}

QString resolveConfigPath(const QStringList &args)
{
    if (args.contains(QStringLiteral("--demo"))) {
        return QFileInfo(DemoMode::demoConfigPath()).absoluteFilePath();
    }
    for (int i = 1; i < args.size(); ++i) {
        const QString &arg = args.at(i);
        if ((arg == QLatin1String("-c") || arg == QLatin1String("--config")) && i + 1 < args.size()) {
            return QFileInfo(args.at(i + 1)).absoluteFilePath();
        }
        if (arg.startsWith(QLatin1String("--config="))) {
            return QFileInfo(arg.mid(9)).absoluteFilePath();
        }
    }
    return QFileInfo(QSettings().fileName()).absoluteFilePath();
}

QString defaultStationName()
{
    QString name = QSysInfo::machineHostName().trimmed();
    if (name.isEmpty()) {
        name = QHostInfo::localHostName().trimmed();
    }
    return name.isEmpty() ? QStringLiteral("KVision") : name;
}

bool localSslSupported()
{
#ifndef QT_NO_SSL
    return QSslSocket::supportsSsl();
#else
    return false;
#endif
}

QString readCertFingerprintFromFile(const QString &certPath)
{
#ifndef QT_NO_SSL
    QFile f(certPath);
    if (!f.open(QIODevice::ReadOnly)) {
        return QString();
    }
    const QSslCertificate cert(f.readAll(), QSsl::Pem);
    if (cert.isNull()) {
        return QString();
    }
    const QByteArray hex = cert.digest(QCryptographicHash::Sha256).toHex().toUpper();
    QStringList pairs;
    for (int i = 0; i + 1 < hex.size(); i += 2) {
        pairs << QString::fromLatin1(hex.mid(i, 2));
    }
    return pairs.join(QLatin1Char(':'));
#else
    Q_UNUSED(certPath);
    return QString();
#endif
}

IpcStatus sendControlRequest(const QString &configPath,
                             const QJsonObject &req,
                             QJsonObject &outResp,
                             QString &outErr,
                             int timeoutMs = 5000)
{
    const QString pipeName = RemoteControl::controlPipeName(configPath);
    QLocalSocket socket;
    socket.connectToServer(pipeName);
    if (!socket.waitForConnected(1000)) {
        const QLocalSocket::LocalSocketError err = socket.error();
        if (err == QLocalSocket::ServerNotFoundError || err == QLocalSocket::ConnectionRefusedError) {
            outErr = QStringLiteral("No running KVision instance found for config: %1").arg(configPath);
            return IpcStatus::NotRunning;
        }
        outErr = QStringLiteral("Could not connect to KVision control socket (%1): %2").arg(pipeName, socket.errorString());
        return IpcStatus::Error;
    }

    const QByteArray payload = QJsonDocument(req).toJson(QJsonDocument::Compact) + '\n';
    if (socket.write(payload) != payload.size() || !socket.waitForBytesWritten(timeoutMs)) {
        outErr = QStringLiteral("Failed to send command to running KVision instance: %1").arg(socket.errorString());
        return IpcStatus::Error;
    }

    QByteArray response;
    const int stepMs = 500;
    int elapsed = 0;
    while (response.indexOf('\n') < 0 && elapsed < timeoutMs) {
        if (socket.waitForReadyRead(stepMs)) {
            response.append(socket.readAll());
        } else {
            if (socket.state() != QLocalSocket::ConnectedState) {
                response.append(socket.readAll());
                break;
            }
            elapsed += stepMs;
        }
    }
    socket.disconnectFromServer();

    const int nl = response.indexOf('\n');
    const QByteArray line = (nl >= 0 ? response.left(nl) : response).trimmed();
    if (line.isEmpty()) {
        outErr = QStringLiteral("Timed out waiting for response from running KVision instance.");
        return IpcStatus::Error;
    }

    QJsonParseError parseErr;
    const QJsonDocument doc = QJsonDocument::fromJson(line, &parseErr);
    if (parseErr.error != QJsonParseError::NoError || !doc.isObject()) {
        outErr = QStringLiteral("Invalid JSON response from running KVision instance.");
        return IpcStatus::Error;
    }
    outResp = doc.object();
    return IpcStatus::Ok;
}

QJsonObject readOfflineRemoteStatus(const QString &configPath)
{
    QSettings settings(configPath, QSettings::IniFormat);
    settings.sync();
    settings.beginGroup(QStringLiteral("RemoteControl"));
    const bool enabled = settings.value(QStringLiteral("enabled"), false).toBool();
    const QString user = settings.value(QStringLiteral("username"), QString()).toString().trimmed();
    const QString passHash = settings.value(QStringLiteral("passwordHash"), QString()).toString();
    int port = settings.value(QStringLiteral("port"), 8787).toInt();
    if (port < 1024 || port > 65535) {
        port = 8787;
    }
    const bool useHttps = settings.value(QStringLiteral("useHttps"), true).toBool();
    const QString certPath = settings.value(QStringLiteral("certPath"), QString()).toString().trimmed();
    const QString keyPath = settings.value(QStringLiteral("keyPath"), QString()).toString().trimmed();
    const QString stationName = settings.value(QStringLiteral("stationName"), QString()).toString().trimmed();
    const bool allowPriv = settings.value(QStringLiteral("allowPrivateNetworks"), true).toBool();
    const bool allowLoop = settings.value(QStringLiteral("allowLoopback"), true).toBool();
    const QString allowedIps = readIniStringValue(settings, QStringLiteral("allowedIps"));
    const QString blockedIps = readIniStringValue(settings, QStringLiteral("blockedIps"));
    const int retention = qBound(1, settings.value(QStringLiteral("auditLogRetentionDays"), 30).toInt(), 3650);
    settings.endGroup();

    const QString certDir = QFileInfo(configPath).absolutePath();
    const QString activeCertPath = !certPath.isEmpty()
        ? certPath
        : QDir(certDir).filePath(QStringLiteral("remote_cert.pem"));
    const QString fingerprint = QFileInfo::exists(activeCertPath)
        ? readCertFingerprintFromFile(activeCertPath)
        : QString();

    QJsonObject obj;
    obj.insert(QStringLiteral("ok"), true);
    obj.insert(QStringLiteral("instanceRunning"), false);
    obj.insert(QStringLiteral("appVersion"), QCoreApplication::applicationVersion());
    obj.insert(QStringLiteral("configPath"), QFileInfo(configPath).absoluteFilePath());
    obj.insert(QStringLiteral("running"), false);
    obj.insert(QStringLiteral("enabled"), enabled);
    obj.insert(QStringLiteral("port"), port);
    obj.insert(QStringLiteral("useHttps"), useHttps);
    obj.insert(QStringLiteral("sslSupported"), localSslSupported());
    obj.insert(QStringLiteral("username"), user);
    obj.insert(QStringLiteral("hasPassword"), passHash.size() == 32);
    obj.insert(QStringLiteral("stationName"), stationName);
    obj.insert(QStringLiteral("effectiveStationName"), stationName.isEmpty() ? defaultStationName() : stationName);
    obj.insert(QStringLiteral("certPath"), certPath);
    obj.insert(QStringLiteral("keyPath"), keyPath);
    obj.insert(QStringLiteral("activeCertPath"), QFileInfo::exists(activeCertPath) ? activeCertPath : QString());
    obj.insert(QStringLiteral("certFingerprint"), fingerprint);
    obj.insert(QStringLiteral("allowPrivateNetworks"), allowPriv);
    obj.insert(QStringLiteral("allowLoopback"), allowLoop);
    obj.insert(QStringLiteral("allowedIps"), allowedIps);
    obj.insert(QStringLiteral("blockedIps"), blockedIps);
    obj.insert(QStringLiteral("auditLogRetentionDays"), retention);
    obj.insert(QStringLiteral("addresses"), QJsonArray());
    obj.insert(QStringLiteral("lastError"), QString());
    return obj;
}

QJsonObject applyOfflineRemoteConfig(const QString &configPath, const QJsonObject &req)
{
    auto errorResp = [](const QString &msg) -> QJsonObject {
        QJsonObject o;
        o.insert(QStringLiteral("ok"), false);
        o.insert(QStringLiteral("error"), msg);
        return o;
    };

    const QString cfgDir = QFileInfo(configPath).absolutePath();
    QDir().mkpath(cfgDir);

    QSettings settings(configPath, QSettings::IniFormat);
    settings.sync();
    settings.beginGroup(QStringLiteral("RemoteControl"));
    const bool curEnabled = settings.value(QStringLiteral("enabled"), false).toBool();
    const QString curUser = settings.value(QStringLiteral("username"), QString()).toString().trimmed();
    const QString curPass = settings.value(QStringLiteral("password"), QString()).toString();
    const QString curHash = settings.value(QStringLiteral("passwordHash"), QString()).toString();
    int curPort = settings.value(QStringLiteral("port"), 8787).toInt();
    if (curPort < 1024 || curPort > 65535) {
        curPort = 8787;
    }
    const bool curHttps = settings.value(QStringLiteral("useHttps"), true).toBool();
    const QString curCert = settings.value(QStringLiteral("certPath"), QString()).toString().trimmed();
    const QString curKey = settings.value(QStringLiteral("keyPath"), QString()).toString().trimmed();
    const QString curStation = settings.value(QStringLiteral("stationName"), QString()).toString().trimmed();
    const bool curAllowPriv = settings.value(QStringLiteral("allowPrivateNetworks"), true).toBool();
    const bool curAllowLoop = settings.value(QStringLiteral("allowLoopback"), true).toBool();
    const QString curAllowedIps = readIniStringValue(settings, QStringLiteral("allowedIps"));
    const QString curBlockedIps = readIniStringValue(settings, QStringLiteral("blockedIps"));
    const int curRetention = qBound(1, settings.value(QStringLiteral("auditLogRetentionDays"), 30).toInt(), 3650);
    settings.endGroup();

    const bool hasPassword = req.contains(QStringLiteral("password"));
    const QString newUser = req.contains(QStringLiteral("username"))
        ? req.value(QStringLiteral("username")).toString().trimmed()
        : curUser;
    const QString newPass = hasPassword ? req.value(QStringLiteral("password")).toString() : curPass;
    const int newPort = req.contains(QStringLiteral("port")) ? req.value(QStringLiteral("port")).toInt(-1) : curPort;
    const bool newHttps = req.contains(QStringLiteral("useHttps")) ? req.value(QStringLiteral("useHttps")).toBool() : curHttps;
    const QString newCert = req.contains(QStringLiteral("certPath")) ? req.value(QStringLiteral("certPath")).toString().trimmed() : curCert;
    const QString newKey = req.contains(QStringLiteral("keyPath")) ? req.value(QStringLiteral("keyPath")).toString().trimmed() : curKey;
    const QString newStation = req.contains(QStringLiteral("stationName")) ? req.value(QStringLiteral("stationName")).toString().trimmed() : curStation;
    const bool newAllowPriv = req.contains(QStringLiteral("allowPrivateNetworks")) ? req.value(QStringLiteral("allowPrivateNetworks")).toBool() : curAllowPriv;
    const bool newAllowLoop = req.contains(QStringLiteral("allowLoopback")) ? req.value(QStringLiteral("allowLoopback")).toBool() : curAllowLoop;
    const QString newAllowedIps = req.contains(QStringLiteral("allowedIps")) ? req.value(QStringLiteral("allowedIps")).toString() : curAllowedIps;
    const QString newBlockedIps = req.contains(QStringLiteral("blockedIps")) ? req.value(QStringLiteral("blockedIps")).toString() : curBlockedIps;
    const int newRetention = req.contains(QStringLiteral("auditLogRetentionDays"))
        ? req.value(QStringLiteral("auditLogRetentionDays")).toInt(-1)
        : curRetention;
    const bool regenCert = req.value(QStringLiteral("regenCert")).toBool(false);
    const bool targetEnabled = req.contains(QStringLiteral("enabled")) ? req.value(QStringLiteral("enabled")).toBool() : curEnabled;

    if (newPort < 1024 || newPort > 65535) {
        return errorResp(QStringLiteral("Invalid port: must be between 1024 and 65535."));
    }
    if (newRetention < 1 || newRetention > 3650) {
        return errorResp(QStringLiteral("Invalid auditLogRetentionDays: must be between 1 and 3650."));
    }
    const IpAccessControl::ValidationResult allowVal = IpAccessControl::parseRules(newAllowedIps);
    if (!allowVal.valid) {
        return errorResp(QStringLiteral("Invalid allowlist IP rules: %1").arg(allowVal.invalidLines.join(QStringLiteral(", "))));
    }
    const IpAccessControl::ValidationResult blockVal = IpAccessControl::parseRules(newBlockedIps);
    if (!blockVal.valid) {
        return errorResp(QStringLiteral("Invalid blocklist IP rules: %1").arg(blockVal.invalidLines.join(QStringLiteral(", "))));
    }
    if (newCert.isEmpty() != newKey.isEmpty()) {
        return errorResp(QStringLiteral("Provide both certificate and private key paths, or leave both empty for auto self-signed."));
    }
    if (newHttps && !newCert.isEmpty()) {
        if (!QFileInfo::exists(newCert)) {
            return errorResp(QStringLiteral("Certificate file not found: %1").arg(newCert));
        }
        if (!QFileInfo::exists(newKey)) {
            return errorResp(QStringLiteral("Private key file not found: %1").arg(newKey));
        }
    }

    QString newHash = curHash;
    if (hasPassword) {
        if (newPass.size() < 8) {
            return errorResp(QStringLiteral("Password must be at least 8 characters long."));
        }
        newHash = RemoteControl::computePasswordHash(newUser, newPass);
    } else if (newUser != curUser) {
        return errorResp(QStringLiteral("Changing username requires providing a new password (min 8 chars)."));
    }

    if (targetEnabled) {
        if (newUser.isEmpty()) {
            return errorResp(QStringLiteral("Username is required to enable WebUI."));
        }
        if (newHash.size() != 32) {
            return errorResp(QStringLiteral("Password is required (min 8 chars) to enable WebUI."));
        }
        if (newHttps && !localSslSupported()) {
            return errorResp(QStringLiteral("HTTPS/TLS is not supported by this Qt/OpenSSL build."));
        }
    }

    if (regenCert) {
        QString certErr;
        if (!RemoteControl::generateSelfSignedCert(cfgDir, nullptr, nullptr, &certErr)) {
            return errorResp(certErr.isEmpty() ? QStringLiteral("Failed to generate self-signed TLS certificate.") : certErr);
        }
    }

    settings.beginGroup(QStringLiteral("RemoteControl"));
    settings.setValue(QStringLiteral("enabled"), targetEnabled);
    settings.setValue(QStringLiteral("username"), newUser);
    settings.setValue(QStringLiteral("password"), newPass);
    settings.setValue(QStringLiteral("passwordHash"), newHash);
    settings.setValue(QStringLiteral("port"), newPort);
    settings.setValue(QStringLiteral("useHttps"), newHttps);
    settings.setValue(QStringLiteral("certPath"), newCert);
    settings.setValue(QStringLiteral("keyPath"), newKey);
    settings.setValue(QStringLiteral("stationName"), newStation);
    settings.setValue(QStringLiteral("allowPrivateNetworks"), newAllowPriv);
    settings.setValue(QStringLiteral("allowLoopback"), newAllowLoop);
    settings.setValue(QStringLiteral("allowedIps"), newAllowedIps);
    settings.setValue(QStringLiteral("blockedIps"), newBlockedIps);
    settings.setValue(QStringLiteral("auditLogRetentionDays"), newRetention);
    settings.endGroup();
    settings.sync();

    return readOfflineRemoteStatus(configPath);
}

void printJson(const QJsonObject &obj)
{
    const QByteArray bytes = QJsonDocument(obj).toJson(QJsonDocument::Indented);
    std::fwrite(bytes.constData(), 1, static_cast<size_t>(bytes.size()), stdout);
    std::fflush(stdout);
}

void printMainHelp()
{
    std::fprintf(stdout,
        "KVision VMS %s\n\n"
        "Headless CLI commands (work over SSH without DISPLAY / Wayland):\n"
        "  kvision version [--running] [--json] [--config <path>] [--demo]\n"
        "      Show binary version and the running KVision instance version.\n"
        "  kvision status [--json] [--config <path>] [--demo]\n"
        "      Show running instance status (version, PID, uptime, WebUI URLs).\n"
        "  kvision remote <status|setup|enable|disable|config|help> [options]\n"
        "      Configure and toggle LAN WebUI Remote Control on a running instance\n"
        "      (or save offline to KVision.conf when KVision is not running).\n\n"
        "GUI options:\n"
        "  -c, --config <path>          Path to configuration file.\n"
        "  -p, --preset <index>         Index of the current layout.\n"
        "  -f, --full-screen            Force full-screen mode.\n"
        "  -k, --kiosk                  Enable kiosk mode functionality.\n"
        "  --auxiliary [--auxiliary-id] Run as an auxiliary window.\n"
        "  --demo                       Launch in isolated demo mode.\n"
        "  --verbose                    Show detailed console logs.\n"
        "  -v, --version                Display version information.\n"
        "  -h, --help                   Display this help.\n",
        qPrintable(QCoreApplication::applicationVersion()));
    std::fflush(stdout);
}

void printRemoteHelp()
{
    std::fprintf(stdout,
        "Usage: kvision remote <command> [options]\n\n"
        "Commands:\n"
        "  status                       Show live WebUI status (or saved config if offline).\n"
        "  setup                        Interactive setup wizard in the terminal (ideal for SSH).\n"
        "  enable [options]             Configure (optional) and enable WebUI immediately.\n"
        "  disable [options]            Disable WebUI immediately.\n"
        "  config [options]             Update WebUI settings (restarts server if enabled).\n"
        "  help                         Show this help.\n\n"
        "Global options:\n"
        "  -c, --config <path>          Target a specific KVision.conf / KVision.ini.\n"
        "  --demo                       Target the isolated demo mode instance.\n"
        "  --json                       Output machine-readable JSON.\n"
        "  --require-running            Fail if no KVision instance is currently running.\n\n"
        "Remote configuration options (for enable / config):\n"
        "  -u, --user <name>            HTTP Digest username.\n"
        "  --password <password>        Password (min 8 chars; visible in ps/history).\n"
        "  --password-prompt            Prompt for password interactively without echo.\n"
        "  --password-stdin             Read password from first line of stdin.\n"
        "  -p, --port <1024-65535>      Listening port (default: 8787).\n"
        "  --https                      Serve over HTTPS / TLS 1.2+ (default).\n"
        "  --http                       Serve over plain HTTP.\n"
        "  --cert <path>                Custom TLS certificate PEM path (pair with --key).\n"
        "  --key <path>                 Custom TLS private key PEM path (pair with --cert).\n"
        "  --regen-cert                 Regenerate auto self-signed TLS certificate.\n"
        "  --station-name <name>        Custom workstation name shown in WebUI header.\n"
        "  --allow-private <true|false> Allow RFC 1918 / link-local / ULA networks.\n"
        "  --allow-loopback <true|false> Allow localhost (127.0.0.1 / ::1).\n"
        "  --allow-ip <rules>           Allowlist IP/CIDR/IPv4-range rules.\n"
        "  --block-ip <rules>           Blocklist IP/CIDR/IPv4-range rules.\n"
        "  --audit-retention <days>     Audit log retention in days (1-3650).\n");
    std::fflush(stdout);
}

void printRemoteStatusHuman(const QJsonObject &st, bool savedOfflineNotice)
{
    const bool instRunning = st.value(QStringLiteral("instanceRunning")).toBool();
    const bool webRunning = st.value(QStringLiteral("running")).toBool();
    const bool enabled = st.value(QStringLiteral("enabled")).toBool();
    const bool useHttps = st.value(QStringLiteral("useHttps")).toBool(true);
    const int port = st.value(QStringLiteral("port")).toInt(8787);
    const QString user = st.value(QStringLiteral("username")).toString();
    const bool hasPass = st.value(QStringLiteral("hasPassword")).toBool();
    const QString effStation = st.value(QStringLiteral("effectiveStationName")).toString();
    const QString certFp = st.value(QStringLiteral("certFingerprint")).toString();
    const QString activeCert = st.value(QStringLiteral("activeCertPath")).toString();
    const QString cfgPath = st.value(QStringLiteral("configPath")).toString();
    const QString lastErr = st.value(QStringLiteral("lastError")).toString();

    if (instRunning) {
        std::fprintf(stdout, "Instance:          running (KVision %s, PID %lld)\n",
                     qPrintable(st.value(QStringLiteral("appVersion")).toString()),
                     static_cast<long long>(st.value(QStringLiteral("pid")).toVariant().toLongLong()));
    } else {
        std::fprintf(stdout, "Instance:          not running%s\n",
                     savedOfflineNotice ? " (settings saved offline for next start)" : " (showing saved configuration)");
    }
    std::fprintf(stdout, "Config file:       %s\n", qPrintable(cfgPath));
    std::fprintf(stdout, "WebUI enabled:     %s\n", enabled ? "yes" : "no");
    std::fprintf(stdout, "WebUI server:      %s\n", webRunning ? "listening" : "stopped");
    std::fprintf(stdout, "Protocol:          %s\n", useHttps ? "HTTPS" : "HTTP");
    std::fprintf(stdout, "Port:              %d\n", port);
    std::fprintf(stdout, "Station name:      %s\n", qPrintable(effStation));
    std::fprintf(stdout, "Username:          %s\n", user.isEmpty() ? "(not set)" : qPrintable(user));
    std::fprintf(stdout, "Password set:      %s\n", hasPass ? "yes" : "no");

    const QJsonArray addrs = st.value(QStringLiteral("addresses")).toArray();
    if (!addrs.isEmpty()) {
        std::fprintf(stdout, "URLs:\n");
        for (const QJsonValue &v : addrs) {
            std::fprintf(stdout, "  %s\n", qPrintable(v.toString()));
        }
    }
    if (useHttps) {
        if (!activeCert.isEmpty()) {
            std::fprintf(stdout, "Certificate:       %s\n", qPrintable(activeCert));
        }
        if (!certFp.isEmpty()) {
            std::fprintf(stdout, "Cert fingerprint:  %s\n", qPrintable(certFp));
        }
    }
    std::fprintf(stdout, "Allow private LAN: %s\n", st.value(QStringLiteral("allowPrivateNetworks")).toBool(true) ? "yes" : "no");
    std::fprintf(stdout, "Allow loopback:    %s\n", st.value(QStringLiteral("allowLoopback")).toBool(true) ? "yes" : "no");
    QString allowIps = st.value(QStringLiteral("allowedIps")).toString().trimmed();
    QString blockIps = st.value(QStringLiteral("blockedIps")).toString().trimmed();
    std::fprintf(stdout, "Allowlist IPs:     %s\n", allowIps.isEmpty() ? "(none)" : qPrintable(allowIps.replace(QLatin1Char('\n'), QStringLiteral(", "))));
    std::fprintf(stdout, "Blocklist IPs:     %s\n", blockIps.isEmpty() ? "(none)" : qPrintable(blockIps.replace(QLatin1Char('\n'), QStringLiteral(", "))));
    std::fprintf(stdout, "Audit retention:   %d days\n", st.value(QStringLiteral("auditLogRetentionDays")).toInt(30));
    if (!lastErr.isEmpty()) {
        std::fprintf(stdout, "Last error:        %s\n", qPrintable(lastErr));
    }
    std::fflush(stdout);
}

int cmdVersion(const QString &configPath, bool jsonOut, bool runningOnly)
{
    const QString binaryVersion = QCoreApplication::applicationVersion();
    QJsonObject ipcResp;
    QString ipcErr;
    const IpcStatus st = sendControlRequest(configPath, QJsonObject{{QStringLiteral("cmd"), QStringLiteral("version")}}, ipcResp, ipcErr);
    const bool instRunning = (st == IpcStatus::Ok && ipcResp.value(QStringLiteral("ok")).toBool());
    const QString runningVersion = instRunning ? ipcResp.value(QStringLiteral("version")).toString() : QString();
    const bool mismatch = instRunning && (runningVersion != binaryVersion);

    if (jsonOut) {
        QJsonObject out;
        out.insert(QStringLiteral("binaryVersion"), binaryVersion);
        out.insert(QStringLiteral("instanceRunning"), instRunning);
        out.insert(QStringLiteral("runningVersion"), instRunning ? QJsonValue(runningVersion) : QJsonValue(QJsonValue::Null));
        out.insert(QStringLiteral("versionMismatch"), mismatch);
        out.insert(QStringLiteral("configPath"), configPath);
        if (instRunning) {
            out.insert(QStringLiteral("pid"), ipcResp.value(QStringLiteral("pid")));
            out.insert(QStringLiteral("uptimeSeconds"), ipcResp.value(QStringLiteral("uptimeSeconds")));
            out.insert(QStringLiteral("stationName"), ipcResp.value(QStringLiteral("stationName")));
            out.insert(QStringLiteral("remoteRunning"), ipcResp.value(QStringLiteral("remoteRunning")));
            out.insert(QStringLiteral("remoteAddresses"), ipcResp.value(QStringLiteral("remoteAddresses")));
        } else if (st == IpcStatus::Error) {
            out.insert(QStringLiteral("error"), ipcErr);
        }
        printJson(out);
        return (runningOnly && !instRunning) ? 1 : 0;
    }

    if (runningOnly) {
        if (!instRunning) {
            std::fprintf(stderr, "Error: %s\n", qPrintable(ipcErr.isEmpty() ? QStringLiteral("No running KVision instance found.") : ipcErr));
            return 1;
        }
        std::fprintf(stdout, "%s\n", qPrintable(runningVersion));
        std::fflush(stdout);
        return 0;
    }

    std::fprintf(stdout, "KVision %s\n", qPrintable(binaryVersion));
    if (instRunning) {
        const qint64 pid = ipcResp.value(QStringLiteral("pid")).toVariant().toLongLong();
        const qint64 uptime = ipcResp.value(QStringLiteral("uptimeSeconds")).toVariant().toLongLong();
        std::fprintf(stdout, "Running instance: KVision %s (PID %lld, uptime %s)\n",
                     qPrintable(runningVersion),
                     static_cast<long long>(pid),
                     qPrintable(formatUptime(uptime)));
        if (mismatch) {
            std::fprintf(stdout, "Note: Running instance version differs from this binary (%s vs %s).\n",
                         qPrintable(runningVersion), qPrintable(binaryVersion));
        }
    } else if (st == IpcStatus::Error) {
        std::fprintf(stdout, "Running instance: unreachable (%s)\n", qPrintable(ipcErr));
    } else {
        std::fprintf(stdout, "Running instance: not running\n");
    }
    std::fflush(stdout);
    return 0;
}

int cmdStatus(const QString &configPath, bool jsonOut)
{
    QJsonObject ipcResp;
    QString ipcErr;
    const IpcStatus st = sendControlRequest(configPath, QJsonObject{{QStringLiteral("cmd"), QStringLiteral("version")}}, ipcResp, ipcErr);
    if (st != IpcStatus::Ok || !ipcResp.value(QStringLiteral("ok")).toBool()) {
        if (jsonOut) {
            QJsonObject out;
            out.insert(QStringLiteral("ok"), false);
            out.insert(QStringLiteral("running"), false);
            out.insert(QStringLiteral("configPath"), configPath);
            out.insert(QStringLiteral("error"), ipcErr);
            printJson(out);
        } else {
            std::fprintf(stdout, "KVision is not running (config: %s)\n", qPrintable(configPath));
            if (st == IpcStatus::Error && !ipcErr.isEmpty()) {
                std::fprintf(stderr, "Error: %s\n", qPrintable(ipcErr));
            }
            std::fflush(stdout);
        }
        return 1;
    }

    if (jsonOut) {
        printJson(ipcResp);
        return 0;
    }

    std::fprintf(stdout, "KVision status: running\n");
    std::fprintf(stdout, "Version:        %s\n", qPrintable(ipcResp.value(QStringLiteral("version")).toString()));
    std::fprintf(stdout, "PID:            %lld\n", static_cast<long long>(ipcResp.value(QStringLiteral("pid")).toVariant().toLongLong()));
    std::fprintf(stdout, "Uptime:         %s\n", qPrintable(formatUptime(ipcResp.value(QStringLiteral("uptimeSeconds")).toVariant().toLongLong())));
    std::fprintf(stdout, "Station name:   %s\n", qPrintable(ipcResp.value(QStringLiteral("stationName")).toString()));
    std::fprintf(stdout, "Config file:    %s\n", qPrintable(ipcResp.value(QStringLiteral("configPath")).toString()));
    if (ipcResp.value(QStringLiteral("demoMode")).toBool()) {
        std::fprintf(stdout, "Mode:           demo\n");
    }
    const bool remoteRunning = ipcResp.value(QStringLiteral("remoteRunning")).toBool();
    if (remoteRunning) {
        std::fprintf(stdout, "WebUI:          listening (%s, port %d)\n",
                     qPrintable(ipcResp.value(QStringLiteral("remoteProtocol")).toString()),
                     ipcResp.value(QStringLiteral("remotePort")).toInt());
        for (const QJsonValue &v : ipcResp.value(QStringLiteral("remoteAddresses")).toArray()) {
            std::fprintf(stdout, "  %s\n", qPrintable(v.toString()));
        }
    } else {
        std::fprintf(stdout, "WebUI:          stopped\n");
    }
    std::fflush(stdout);
    return 0;
}

int applyRemoteChange(const QString &configPath,
                      const QJsonObject &patch,
                      bool jsonOut,
                      bool requireRunning)
{
    QJsonObject req = patch;
    req.insert(QStringLiteral("cmd"), QStringLiteral("remote.configure"));

    QJsonObject ipcResp;
    QString ipcErr;
    const IpcStatus st = sendControlRequest(configPath, req, ipcResp, ipcErr, 15000);
    if (st == IpcStatus::Ok) {
        if (!ipcResp.value(QStringLiteral("ok")).toBool()) {
            if (jsonOut) {
                printJson(ipcResp);
            } else {
                std::fprintf(stderr, "Error: %s\n", qPrintable(ipcResp.value(QStringLiteral("error")).toString(QStringLiteral("Failed to configure WebUI."))));
            }
            return 1;
        }
        if (jsonOut) {
            printJson(ipcResp);
        } else {
            printRemoteStatusHuman(ipcResp, false);
        }
        return 0;
    }

    if (st == IpcStatus::Error || requireRunning) {
        if (jsonOut) {
            QJsonObject out;
            out.insert(QStringLiteral("ok"), false);
            out.insert(QStringLiteral("instanceRunning"), false);
            out.insert(QStringLiteral("error"), ipcErr);
            printJson(out);
        } else {
            std::fprintf(stderr, "Error: %s\n", qPrintable(ipcErr));
        }
        return 1;
    }

    // Offline fallback: validate and write directly to KVision.conf for next start.
    const QJsonObject offlineResp = applyOfflineRemoteConfig(configPath, req);
    if (!offlineResp.value(QStringLiteral("ok")).toBool()) {
        if (jsonOut) {
            printJson(offlineResp);
        } else {
            std::fprintf(stderr, "Error: %s\n", qPrintable(offlineResp.value(QStringLiteral("error")).toString(QStringLiteral("Failed to save offline configuration."))));
        }
        return 1;
    }
    if (jsonOut) {
        printJson(offlineResp);
    } else {
        printRemoteStatusHuman(offlineResp, true);
    }
    return 0;
}

QJsonObject fetchCurrentRemoteStatus(const QString &configPath, bool requireRunning, bool &outOk, QString &outErr)
{
    QJsonObject ipcResp;
    QString ipcErr;
    const IpcStatus st = sendControlRequest(configPath, QJsonObject{{QStringLiteral("cmd"), QStringLiteral("remote.status")}}, ipcResp, ipcErr);
    if (st == IpcStatus::Ok && ipcResp.value(QStringLiteral("ok")).toBool()) {
        outOk = true;
        return ipcResp;
    }
    if (st == IpcStatus::Error || requireRunning) {
        outOk = false;
        outErr = ipcErr;
        return QJsonObject();
    }
    outOk = true;
    return readOfflineRemoteStatus(configPath);
}

int cmdRemote(const QString &configPath, const QStringList &subArgs, bool jsonOut, bool requireRunning)
{
    if (subArgs.isEmpty() || subArgs.first() == QLatin1String("help")
        || subArgs.first() == QLatin1String("--help") || subArgs.first() == QLatin1String("-h")) {
        printRemoteHelp();
        return 0;
    }

    const QString action = subArgs.first().toLower();
    if (action == QLatin1String("status")) {
        bool ok = false;
        QString err;
        const QJsonObject st = fetchCurrentRemoteStatus(configPath, requireRunning, ok, err);
        if (!ok) {
            if (jsonOut) {
                printJson(QJsonObject{{QStringLiteral("ok"), false}, {QStringLiteral("instanceRunning"), false}, {QStringLiteral("error"), err}});
            } else {
                std::fprintf(stderr, "Error: %s\n", qPrintable(err));
            }
            return 1;
        }
        if (jsonOut) {
            printJson(st);
        } else {
            printRemoteStatusHuman(st, false);
        }
        return 0;
    }

    if (action == QLatin1String("disable")) {
        QJsonObject patch;
        patch.insert(QStringLiteral("enabled"), false);
        return applyRemoteChange(configPath, patch, jsonOut, requireRunning);
    }

    if (action == QLatin1String("setup")) {
        if (!stdinIsTty()) {
            const QString msg = QStringLiteral("Interactive setup requires a terminal (TTY). Use 'kvision remote enable' with flags instead.");
            if (jsonOut) {
                printJson(QJsonObject{{QStringLiteral("ok"), false}, {QStringLiteral("error"), msg}});
            } else {
                std::fprintf(stderr, "Error: %s\n", qPrintable(msg));
            }
            return 1;
        }

        bool ok = false;
        QString err;
        const QJsonObject cur = fetchCurrentRemoteStatus(configPath, requireRunning, ok, err);
        if (!ok) {
            if (jsonOut) {
                printJson(QJsonObject{{QStringLiteral("ok"), false}, {QStringLiteral("error"), err}});
            } else {
                std::fprintf(stderr, "Error: %s\n", qPrintable(err));
            }
            return 1;
        }

        const bool instRunning = cur.value(QStringLiteral("instanceRunning")).toBool();
        std::fprintf(stderr, "KVision WebUI Remote Control Setup\n");
        std::fprintf(stderr, "Target config: %s (%s)\n\n",
                     qPrintable(configPath),
                     instRunning ? "live instance running" : "offline - will apply on next start");

        const QString curStation = cur.value(QStringLiteral("stationName")).toString();
        const QString curUser = cur.value(QStringLiteral("username")).toString();
        const bool curHasPass = cur.value(QStringLiteral("hasPassword")).toBool();
        const int curPort = cur.value(QStringLiteral("port")).toInt(8787);
        const bool curHttps = cur.value(QStringLiteral("useHttps")).toBool(true);
        const QString curCert = cur.value(QStringLiteral("certPath")).toString();
        const QString curKey = cur.value(QStringLiteral("keyPath")).toString();
        const bool curAllowPriv = cur.value(QStringLiteral("allowPrivateNetworks")).toBool(true);
        const QString curAllowIps = cur.value(QStringLiteral("allowedIps")).toString();
        const QString curBlockIps = cur.value(QStringLiteral("blockedIps")).toString();

        const QString stationDefault = curStation.isEmpty() ? defaultStationName() : curStation;
        QString newStation;
        if (!readLinePrompt(QStringLiteral("Station name"), newStation, stationDefault)) {
            std::fprintf(stderr, "\nSetup cancelled.\n");
            return 1;
        }

        QString newUser;
        while (newUser.isEmpty()) {
            QString entered;
            if (!readLinePrompt(QStringLiteral("Username"), entered, curUser)) {
                std::fprintf(stderr, "\nSetup cancelled.\n");
                return 1;
            }
            newUser = entered.trimmed();
            if (newUser.isEmpty()) {
                std::fprintf(stderr, "Username cannot be empty.\n");
            }
        }

        const bool needPassword = !curHasPass || (newUser != curUser);
        QString newPass;
        bool settingPassword = false;
        while (true) {
            const QString pwPrompt = needPassword
                ? QStringLiteral("Password (min 8 chars)")
                : QStringLiteral("Password (leave empty to keep existing)");
            QString p1;
            if (!readPasswordHidden(pwPrompt, p1)) {
                std::fprintf(stderr, "\nSetup cancelled.\n");
                return 1;
            }
            if (p1.isEmpty() && !needPassword) {
                break;
            }
            if (p1.size() < 8) {
                std::fprintf(stderr, "Password must be at least 8 characters long.\n");
                continue;
            }
            QString p2;
            if (!readPasswordHidden(QStringLiteral("Confirm password"), p2)) {
                std::fprintf(stderr, "\nSetup cancelled.\n");
                return 1;
            }
            if (p1 != p2) {
                std::fprintf(stderr, "Passwords do not match. Try again.\n");
                continue;
            }
            newPass = p1;
            settingPassword = true;
            break;
        }

        int newPort = curPort;
        while (true) {
            QString portStr;
            if (!readLinePrompt(QStringLiteral("Port (1024-65535)"), portStr, QString::number(curPort))) {
                std::fprintf(stderr, "\nSetup cancelled.\n");
                return 1;
            }
            bool portOk = false;
            const int parsed = portStr.toInt(&portOk);
            if (portOk && parsed >= 1024 && parsed <= 65535) {
                newPort = parsed;
                break;
            }
            std::fprintf(stderr, "Invalid port. Enter a number between 1024 and 65535.\n");
        }

        bool newHttps = curHttps;
        if (!readYesNoPrompt(QStringLiteral("Enable HTTPS (TLS 1.2+)"), curHttps, newHttps)) {
            std::fprintf(stderr, "\nSetup cancelled.\n");
            return 1;
        }
        QString newCert = curCert;
        QString newKey = curKey;
        if (newHttps) {
            bool useCustomCert = false;
            if (!readYesNoPrompt(QStringLiteral("Use custom TLS certificate/key files"),
                                 !curCert.isEmpty() && !curKey.isEmpty(), useCustomCert)) {
                std::fprintf(stderr, "\nSetup cancelled.\n");
                return 1;
            }
            if (useCustomCert) {
                QString certIn;
                QString keyIn;
                if (!readLinePrompt(QStringLiteral("Certificate PEM path"), certIn, curCert)
                    || !readLinePrompt(QStringLiteral("Private key PEM path"), keyIn, curKey)) {
                    std::fprintf(stderr, "\nSetup cancelled.\n");
                    return 1;
                }
                newCert = certIn.trimmed();
                newKey = keyIn.trimmed();
            } else {
                newCert.clear();
                newKey.clear();
            }
        }

        bool newAllowPriv = curAllowPriv;
        if (!readYesNoPrompt(QStringLiteral("Allow private LAN networks (RFC 1918)"), curAllowPriv, newAllowPriv)) {
            std::fprintf(stderr, "\nSetup cancelled.\n");
            return 1;
        }
        QString allowIn;
        QString blockIn;
        if (!readLinePrompt(QStringLiteral("Additional allowed IPs/CIDR (comma-separated, optional)"), allowIn, curAllowIps)
            || !readLinePrompt(QStringLiteral("Blocked IPs/CIDR (comma-separated, optional)"), blockIn, curBlockIps)) {
            std::fprintf(stderr, "\nSetup cancelled.\n");
            return 1;
        }
        const QString newAllowIps = allowIn.trimmed();
        const QString newBlockIps = blockIn.trimmed();
        bool enableNow = true;
        if (!readYesNoPrompt(QStringLiteral("Enable WebUI now"), true, enableNow)) {
            std::fprintf(stderr, "\nSetup cancelled.\n");
            return 1;
        }

        QJsonObject patch;
        patch.insert(QStringLiteral("stationName"), newStation);
        patch.insert(QStringLiteral("username"), newUser);
        if (settingPassword) {
            patch.insert(QStringLiteral("password"), newPass);
        }
        patch.insert(QStringLiteral("port"), newPort);
        patch.insert(QStringLiteral("useHttps"), newHttps);
        patch.insert(QStringLiteral("certPath"), newCert);
        patch.insert(QStringLiteral("keyPath"), newKey);
        patch.insert(QStringLiteral("allowPrivateNetworks"), newAllowPriv);
        patch.insert(QStringLiteral("allowedIps"), newAllowIps);
        patch.insert(QStringLiteral("blockedIps"), newBlockIps);
        patch.insert(QStringLiteral("enabled"), enableNow);

        std::fprintf(stderr, "\n");
        return applyRemoteChange(configPath, patch, jsonOut, requireRunning);
    }

    if (action == QLatin1String("enable") || action == QLatin1String("config")) {
        QJsonObject patch;
        if (action == QLatin1String("enable")) {
            patch.insert(QStringLiteral("enabled"), true);
        }

        bool passwordPrompt = false;
        bool passwordStdin = false;

        auto needArgValue = [&](int i, const QString &opt) -> bool {
            if (i + 1 >= subArgs.size()) {
                std::fprintf(stderr, "Error: Option %s requires a value.\n", qPrintable(opt));
                return false;
            }
            return true;
        };

        for (int i = 1; i < subArgs.size(); ++i) {
            const QString &arg = subArgs.at(i);
            if (arg == QLatin1String("-u") || arg == QLatin1String("--user")) {
                if (!needArgValue(i, arg)) return 1;
                patch.insert(QStringLiteral("username"), subArgs.at(++i));
            } else if (arg.startsWith(QLatin1String("--user="))) {
                patch.insert(QStringLiteral("username"), arg.mid(7));
            } else if (arg == QLatin1String("--password")) {
                if (!needArgValue(i, arg)) return 1;
                patch.insert(QStringLiteral("password"), subArgs.at(++i));
            } else if (arg.startsWith(QLatin1String("--password="))) {
                patch.insert(QStringLiteral("password"), arg.mid(11));
            } else if (arg == QLatin1String("--password-prompt")) {
                passwordPrompt = true;
            } else if (arg == QLatin1String("--password-stdin")) {
                passwordStdin = true;
            } else if (arg == QLatin1String("-p") || arg == QLatin1String("--port")) {
                if (!needArgValue(i, arg)) return 1;
                bool portOk = false;
                const int port = subArgs.at(++i).toInt(&portOk);
                if (!portOk || port < 1024 || port > 65535) {
                    std::fprintf(stderr, "Error: Invalid port (must be 1024-65535).\n");
                    return 1;
                }
                patch.insert(QStringLiteral("port"), port);
            } else if (arg.startsWith(QLatin1String("--port="))) {
                bool portOk = false;
                const int port = arg.mid(7).toInt(&portOk);
                if (!portOk || port < 1024 || port > 65535) {
                    std::fprintf(stderr, "Error: Invalid port (must be 1024-65535).\n");
                    return 1;
                }
                patch.insert(QStringLiteral("port"), port);
            } else if (arg == QLatin1String("--https")) {
                patch.insert(QStringLiteral("useHttps"), true);
            } else if (arg == QLatin1String("--http")) {
                patch.insert(QStringLiteral("useHttps"), false);
            } else if (arg == QLatin1String("--cert")) {
                if (!needArgValue(i, arg)) return 1;
                patch.insert(QStringLiteral("certPath"), subArgs.at(++i));
            } else if (arg.startsWith(QLatin1String("--cert="))) {
                patch.insert(QStringLiteral("certPath"), arg.mid(7));
            } else if (arg == QLatin1String("--key")) {
                if (!needArgValue(i, arg)) return 1;
                patch.insert(QStringLiteral("keyPath"), subArgs.at(++i));
            } else if (arg.startsWith(QLatin1String("--key="))) {
                patch.insert(QStringLiteral("keyPath"), arg.mid(6));
            } else if (arg == QLatin1String("--regen-cert")) {
                patch.insert(QStringLiteral("regenCert"), true);
            } else if (arg == QLatin1String("--station-name")) {
                if (!needArgValue(i, arg)) return 1;
                patch.insert(QStringLiteral("stationName"), subArgs.at(++i));
            } else if (arg.startsWith(QLatin1String("--station-name="))) {
                patch.insert(QStringLiteral("stationName"), arg.mid(15));
            } else if (arg == QLatin1String("--allow-private")) {
                if (!needArgValue(i, arg)) return 1;
                bool val = false;
                if (!parseBoolToken(subArgs.at(++i), val)) {
                    std::fprintf(stderr, "Error: Invalid boolean for --allow-private (use true/false).\n");
                    return 1;
                }
                patch.insert(QStringLiteral("allowPrivateNetworks"), val);
            } else if (arg.startsWith(QLatin1String("--allow-private="))) {
                bool val = false;
                if (!parseBoolToken(arg.mid(16), val)) {
                    std::fprintf(stderr, "Error: Invalid boolean for --allow-private (use true/false).\n");
                    return 1;
                }
                patch.insert(QStringLiteral("allowPrivateNetworks"), val);
            } else if (arg == QLatin1String("--allow-loopback")) {
                if (!needArgValue(i, arg)) return 1;
                bool val = false;
                if (!parseBoolToken(subArgs.at(++i), val)) {
                    std::fprintf(stderr, "Error: Invalid boolean for --allow-loopback (use true/false).\n");
                    return 1;
                }
                patch.insert(QStringLiteral("allowLoopback"), val);
            } else if (arg.startsWith(QLatin1String("--allow-loopback="))) {
                bool val = false;
                if (!parseBoolToken(arg.mid(17), val)) {
                    std::fprintf(stderr, "Error: Invalid boolean for --allow-loopback (use true/false).\n");
                    return 1;
                }
                patch.insert(QStringLiteral("allowLoopback"), val);
            } else if (arg == QLatin1String("--allow-ip")) {
                if (!needArgValue(i, arg)) return 1;
                patch.insert(QStringLiteral("allowedIps"), subArgs.at(++i));
            } else if (arg.startsWith(QLatin1String("--allow-ip="))) {
                patch.insert(QStringLiteral("allowedIps"), arg.mid(11));
            } else if (arg == QLatin1String("--block-ip")) {
                if (!needArgValue(i, arg)) return 1;
                patch.insert(QStringLiteral("blockedIps"), subArgs.at(++i));
            } else if (arg.startsWith(QLatin1String("--block-ip="))) {
                patch.insert(QStringLiteral("blockedIps"), arg.mid(11));
            } else if (arg == QLatin1String("--audit-retention")) {
                if (!needArgValue(i, arg)) return 1;
                bool ok = false;
                const int days = subArgs.at(++i).toInt(&ok);
                if (!ok || days < 1 || days > 3650) {
                    std::fprintf(stderr, "Error: Invalid --audit-retention (must be 1-3650).\n");
                    return 1;
                }
                patch.insert(QStringLiteral("auditLogRetentionDays"), days);
            } else if (arg.startsWith(QLatin1String("--audit-retention="))) {
                bool ok = false;
                const int days = arg.mid(18).toInt(&ok);
                if (!ok || days < 1 || days > 3650) {
                    std::fprintf(stderr, "Error: Invalid --audit-retention (must be 1-3650).\n");
                    return 1;
                }
                patch.insert(QStringLiteral("auditLogRetentionDays"), days);
            } else {
                std::fprintf(stderr, "Error: Unknown option '%s'. Run 'kvision remote help' for usage.\n", qPrintable(arg));
                return 1;
            }
        }

        if (passwordStdin && passwordPrompt) {
            std::fprintf(stderr, "Error: Cannot combine --password-stdin and --password-prompt.\n");
            return 1;
        }
        if (passwordStdin) {
            patch.insert(QStringLiteral("password"), readPasswordFromStdin());
        } else if (passwordPrompt) {
            if (!stdinIsTty()) {
                std::fprintf(stderr, "Error: --password-prompt requires a terminal (TTY). Use --password-stdin instead.\n");
                return 1;
            }
            QString p1;
            QString p2;
            if (!readPasswordHidden(QStringLiteral("Password (min 8 chars)"), p1)
                || !readPasswordHidden(QStringLiteral("Confirm password"), p2)) {
                std::fprintf(stderr, "\nSetup cancelled.\n");
                return 1;
            }
            if (p1 != p2) {
                std::fprintf(stderr, "Error: Passwords do not match.\n");
                return 1;
            }
            patch.insert(QStringLiteral("password"), p1);
        } else if (action == QLatin1String("enable") && !patch.contains(QStringLiteral("password")) && stdinIsTty()) {
            bool ok = false;
            QString err;
            const QJsonObject cur = fetchCurrentRemoteStatus(configPath, requireRunning, ok, err);
            if (!ok) {
                if (jsonOut) {
                    printJson(QJsonObject{{QStringLiteral("ok"), false}, {QStringLiteral("error"), err}});
                } else {
                    std::fprintf(stderr, "Error: %s\n", qPrintable(err));
                }
                return 1;
            }
            const QString curUser = cur.value(QStringLiteral("username")).toString();
            const bool curHasPass = cur.value(QStringLiteral("hasPassword")).toBool();
            QString effUser = patch.contains(QStringLiteral("username"))
                ? patch.value(QStringLiteral("username")).toString().trimmed()
                : curUser;
            if (effUser.isEmpty()) {
                QString entered;
                if (!readLinePrompt(QStringLiteral("Username"), entered)) {
                    std::fprintf(stderr, "\nSetup cancelled.\n");
                    return 1;
                }
                effUser = entered.trimmed();
                if (!effUser.isEmpty()) {
                    patch.insert(QStringLiteral("username"), effUser);
                }
            }
            const bool userChanged = (effUser != curUser);
            if (!curHasPass || userChanged) {
                QString p1;
                QString p2;
                if (!readPasswordHidden(QStringLiteral("Password (min 8 chars)"), p1)
                    || !readPasswordHidden(QStringLiteral("Confirm password"), p2)) {
                    std::fprintf(stderr, "\nSetup cancelled.\n");
                    return 1;
                }
                if (p1 != p2) {
                    std::fprintf(stderr, "Error: Passwords do not match.\n");
                    return 1;
                }
                patch.insert(QStringLiteral("password"), p1);
            }
        }

        return applyRemoteChange(configPath, patch, jsonOut, requireRunning);
    }

    std::fprintf(stderr, "Error: Unknown remote subcommand '%s'. Run 'kvision remote help' for usage.\n", qPrintable(action));
    return 1;
}

bool takesGuiOptionValue(const char *arg)
{
    return std::strcmp(arg, "-c") == 0
        || std::strcmp(arg, "--config") == 0
        || std::strcmp(arg, "-p") == 0
        || std::strcmp(arg, "--preset") == 0
        || std::strcmp(arg, "-l") == 0
        || std::strcmp(arg, "--log") == 0
        || std::strcmp(arg, "--auxiliary-id") == 0
        || std::strcmp(arg, "--mock-current-version") == 0;
}

} // namespace

bool isHeadlessCliInvocation(int argc, char *argv[])
{
    bool sawHelpOrVersion = false;
    bool sawOtherGuiFlag = false;

    for (int i = 1; i < argc; ++i) {
        const char *arg = argv[i];
        if (!arg) {
            continue;
        }
        if (std::strcmp(arg, "--probe-gpu") == 0) {
            return false;
        }
        if (std::strcmp(arg, "-h") == 0 || std::strcmp(arg, "--help") == 0
            || std::strcmp(arg, "-v") == 0 || std::strcmp(arg, "--version") == 0) {
            sawHelpOrVersion = true;
            continue;
        }
        if (std::strcmp(arg, "--json") == 0 || std::strcmp(arg, "--require-running") == 0
            || std::strcmp(arg, "--running") == 0 || std::strcmp(arg, "--demo") == 0) {
            continue;
        }
        if (takesGuiOptionValue(arg)) {
            ++i; // skip option value
            continue;
        }
        if (std::strncmp(arg, "--config=", 9) == 0) {
            continue;
        }
        if (arg[0] == '-') {
            sawOtherGuiFlag = true;
            continue;
        }
        // First positional argument determines headless subcommand.
        return std::strcmp(arg, "remote") == 0
            || std::strcmp(arg, "status") == 0
            || std::strcmp(arg, "version") == 0;
    }

    return sawHelpOrVersion && !sawOtherGuiFlag;
}

int runHeadlessCli(int argc, char *argv[])
{
#ifdef _WIN32
    attachParentConsoleIfNeeded();
#endif

#if defined(APP_NAME)
    QCoreApplication::setApplicationName(QLatin1String(APP_NAME));
#endif
#if defined(APP_VERSION)
    QCoreApplication::setApplicationVersion(QLatin1String(APP_VERSION));
#endif
#if defined(ORG_NAME)
    QCoreApplication::setOrganizationName(QLatin1String(ORG_NAME));
#endif
#if defined(ORG_DOMAIN)
    QCoreApplication::setOrganizationDomain(QLatin1String(ORG_DOMAIN));
#endif
#ifdef _WIN32
    QSettings::setDefaultFormat(QSettings::IniFormat);
#endif

    QCoreApplication app(argc, argv);
    const QStringList rawArgs = app.arguments();
    const QString configPath = resolveConfigPath(rawArgs);

    bool jsonOut = false;
    bool requireRunning = false;
    bool runningOnly = false;
    bool wantHelp = false;
    bool wantVersionFlag = false;
    QStringList positionals;

    for (int i = 1; i < rawArgs.size(); ++i) {
        const QString &arg = rawArgs.at(i);
        if (arg == QLatin1String("-c") || arg == QLatin1String("--config")) {
            if (i + 1 >= rawArgs.size()) {
                std::fprintf(stderr, "Error: Option %s requires a file path.\n", qPrintable(arg));
                return 1;
            }
            ++i;
            continue;
        }
        if (arg.startsWith(QLatin1String("--config=")) || arg == QLatin1String("--demo")) {
            continue;
        }
        if (arg == QLatin1String("--json")) {
            jsonOut = true;
            continue;
        }
        if (arg == QLatin1String("--require-running")) {
            requireRunning = true;
            continue;
        }
        if (arg == QLatin1String("--running")) {
            runningOnly = true;
            continue;
        }
        if (positionals.isEmpty() && (arg == QLatin1String("-h") || arg == QLatin1String("--help"))) {
            wantHelp = true;
            continue;
        }
        if (positionals.isEmpty() && (arg == QLatin1String("-v") || arg == QLatin1String("--version"))) {
            wantVersionFlag = true;
            continue;
        }
        positionals.append(arg);
    }

    if (wantHelp) {
        printMainHelp();
        return 0;
    }
    if (wantVersionFlag && positionals.isEmpty()) {
        return cmdVersion(configPath, jsonOut, runningOnly);
    }
    if (positionals.isEmpty()) {
        printMainHelp();
        return 0;
    }

    const QString cmd = positionals.first().toLower();
    if (cmd == QLatin1String("version")) {
        if (positionals.contains(QStringLiteral("-h")) || positionals.contains(QStringLiteral("--help"))) {
            printMainHelp();
            return 0;
        }
        return cmdVersion(configPath, jsonOut, runningOnly);
    }
    if (cmd == QLatin1String("status")) {
        if (positionals.contains(QStringLiteral("-h")) || positionals.contains(QStringLiteral("--help"))) {
            printMainHelp();
            return 0;
        }
        return cmdStatus(configPath, jsonOut);
    }
    if (cmd == QLatin1String("remote")) {
        return cmdRemote(configPath, positionals.mid(1), jsonOut, requireRunning);
    }

    std::fprintf(stderr, "Error: Unknown command '%s'. Run 'kvision --help' for usage.\n", qPrintable(cmd));
    return 1;
}
