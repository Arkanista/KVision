#include "systemintegration.h"

#include <QCoreApplication>
#include <QDebug>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QSettings>
#include <QStandardPaths>
#include <QTextStream>
#include <QTimer>

#ifdef KVISION_HAS_DBUS
#include <QDBusConnection>
#include <QDBusConnectionInterface>
#include <QDBusInterface>
#include <QDBusReply>
#include <QDBusServiceWatcher>
#include <QDBusUnixFileDescriptor>
#include <unistd.h>
#endif

#ifdef Q_OS_WIN
#include <windows.h>
#endif

namespace {
const char kAppName[] = "KVision";
const char kReason[] = "Live camera view";
// org.gnome.SessionManager.Inhibit flags: 4 = suspend, 8 = idle (screen blanking / screensaver).
const quint32 kGnomeInhibitSuspend = 4u;
const quint32 kGnomeInhibitIdle = 8u;
#ifdef KVISION_HAS_DBUS
const char kScreenSaverService[] = "org.freedesktop.ScreenSaver";
const char kGnomeSessionService[] = "org.gnome.SessionManager";
const char kPowerMgmtService[] = "org.freedesktop.PowerManagement.Inhibit";

// Unique bus name of the process that currently owns the given session-bus service.
QString dbusServiceOwner(const QString &service)
{
    const QDBusConnection session = QDBusConnection::sessionBus();
    return session.isConnected()
        ? session.interface()->serviceOwner(service).value()
        : QString();
}
#endif
#ifdef Q_OS_WIN
const char kWindowsRunKey[] = "HKEY_CURRENT_USER\\Software\\Microsoft\\Windows\\CurrentVersion\\Run";
const char kWindowsRunValue[] = "KVision";
#endif
}

SystemIntegration::SystemIntegration(QObject *parent)
    : QObject(parent)
{
#ifdef KVISION_HAS_DBUS
    // Started at login, KVision can come up before the desktop's screensaver or power-management
    // service, and a desktop shell restart (including in-place --replace) forgets held inhibitors:
    // re-acquire whenever a service gets a new non-empty owner.
    auto *watcher = new QDBusServiceWatcher(this);
    watcher->setConnection(QDBusConnection::sessionBus());
    watcher->setWatchMode(QDBusServiceWatcher::WatchForOwnerChange);
    watcher->addWatchedService(QString::fromLatin1(kScreenSaverService));
    watcher->addWatchedService(QString::fromLatin1(kGnomeSessionService));
    watcher->addWatchedService(QString::fromLatin1(kPowerMgmtService));
    connect(watcher, &QDBusServiceWatcher::serviceOwnerChanged, this,
            [this](const QString &service, const QString &, const QString &newOwner) {
        if (newOwner.isEmpty()) {
            return;
        }
        if (service == QLatin1String(kScreenSaverService)) {
            if (!m_preventScreenBlanking || (m_screenSaverCookie != 0 && newOwner == m_screenSaverOwner)) {
                return;
            }
            m_screenSaverCookie = 0;
            m_screenSaverService.clear();
            m_screenSaverOwner.clear();
            scheduleApplyInhibitors();
        } else if (service == QLatin1String(kGnomeSessionService)) {
            if ((!m_preventSleep && !m_preventScreenBlanking) || (m_gnomeCookie != 0 && newOwner == m_gnomeOwner)) {
                return;
            }
            m_gnomeCookie = 0;
            m_gnomeOwner.clear();
            scheduleApplyInhibitors();
        } else if (service == QLatin1String(kPowerMgmtService)) {
            if (!m_preventSleep || (m_powerMgmtCookie != 0 && newOwner == m_powerMgmtOwner)) {
                return;
            }
            m_powerMgmtCookie = 0;
            m_powerMgmtOwner.clear();
            scheduleApplyInhibitors();
        }
    });
#endif
}

SystemIntegration::~SystemIntegration()
{
    release();
}

void SystemIntegration::setPreventSleep(bool on)
{
    if (m_preventSleep == on) {
        return;
    }
    m_preventSleep = on;
    scheduleApplyInhibitors();
    emit preventSleepChanged();
}

void SystemIntegration::setPreventScreenBlanking(bool on)
{
    if (m_preventScreenBlanking == on) {
        return;
    }
    m_preventScreenBlanking = on;
    scheduleApplyInhibitors();
    emit preventScreenBlankingChanged();
}

bool SystemIntegration::keepAwakeActive() const
{
    return m_screenSaverCookie != 0 || m_gnomeCookie != 0 || m_powerMgmtCookie != 0 || m_logindFd >= 0 || m_windowsActive;
}

void SystemIntegration::scheduleApplyInhibitors()
{
    if (m_applyPending) {
        return;
    }
    m_applyPending = true;
    QTimer::singleShot(0, this, &SystemIntegration::applyInhibitors);
}

void SystemIntegration::applyInhibitors()
{
    m_applyPending = false;
    release();
    if (m_preventSleep || m_preventScreenBlanking) {
        acquire();
    }
    emit keepAwakeActiveChanged();
}

void SystemIntegration::acquire()
{
#ifdef KVISION_HAS_DBUS
    QDBusConnection session = QDBusConnection::sessionBus();
    if (session.isConnected()) {
        // KDE, XFCE, LXQt, Cinnamon, MATE and GNOME (through its compatibility service).
        if (m_preventScreenBlanking) {
            const QStringList paths = {
                QStringLiteral("/org/freedesktop/ScreenSaver"),
                QStringLiteral("/ScreenSaver")
            };
            for (const QString &path : paths) {
                QDBusInterface iface(QStringLiteral("org.freedesktop.ScreenSaver"), path,
                                     QStringLiteral("org.freedesktop.ScreenSaver"), session);
                if (!iface.isValid()) {
                    continue;
                }
                QDBusReply<quint32> reply = iface.call(QStringLiteral("Inhibit"),
                                                       QString::fromLatin1(kAppName),
                                                       QString::fromLatin1(kReason));
                if (reply.isValid()) {
                    m_screenSaverCookie = reply.value();
                    m_screenSaverService = path;
                    m_screenSaverOwner = dbusServiceOwner(QString::fromLatin1(kScreenSaverService));
                    break;
                }
            }
        }

        const quint32 gnomeFlags = (m_preventSleep ? kGnomeInhibitSuspend : 0u)
                                 | (m_preventScreenBlanking ? kGnomeInhibitIdle : 0u);
        if (gnomeFlags != 0) {
            QDBusInterface gnome(QStringLiteral("org.gnome.SessionManager"),
                                 QStringLiteral("/org/gnome/SessionManager"),
                                 QStringLiteral("org.gnome.SessionManager"), session);
            if (gnome.isValid()) {
                QDBusReply<quint32> reply = gnome.call(QStringLiteral("Inhibit"),
                                                       QString::fromLatin1(kAppName),
                                                       0u,
                                                       QString::fromLatin1(kReason),
                                                       gnomeFlags);
                if (reply.isValid()) {
                    m_gnomeCookie = reply.value();
                    m_gnomeOwner = dbusServiceOwner(QString::fromLatin1(kGnomeSessionService));
                }
            }
        }

        // KDE / XFCE / LXQt fallback for sleep inhibition when systemd-logind is unavailable
        if (m_preventSleep) {
            QDBusInterface pm(QStringLiteral("org.freedesktop.PowerManagement.Inhibit"),
                              QStringLiteral("/org/freedesktop/PowerManagement/Inhibit"),
                              QStringLiteral("org.freedesktop.PowerManagement.Inhibit"), session);
            if (pm.isValid()) {
                QDBusReply<quint32> reply = pm.call(QStringLiteral("Inhibit"),
                                                    QString::fromLatin1(kAppName),
                                                    QString::fromLatin1(kReason));
                if (reply.isValid()) {
                    m_powerMgmtCookie = reply.value();
                    m_powerMgmtOwner = dbusServiceOwner(QString::fromLatin1(kPowerMgmtService));
                }
            }
        }
    }

    QDBusConnection system = QDBusConnection::systemBus();
    if (system.isConnected()) {
        QString what;
        if (m_preventSleep && m_preventScreenBlanking) {
            what = QStringLiteral("sleep:idle");
        } else if (m_preventSleep) {
            what = QStringLiteral("sleep");
        } else if (m_preventScreenBlanking) {
            what = QStringLiteral("idle");
        }
        if (!what.isEmpty()) {
            QDBusInterface logind(QStringLiteral("org.freedesktop.login1"),
                                  QStringLiteral("/org/freedesktop/login1"),
                                  QStringLiteral("org.freedesktop.login1.Manager"), system);
            if (logind.isValid()) {
                QDBusReply<QDBusUnixFileDescriptor> reply = logind.call(
                    QStringLiteral("Inhibit"), what,
                    QString::fromLatin1(kAppName),
                    QString::fromLatin1(kReason),
                    QStringLiteral("block"));
                if (reply.isValid() && reply.value().isValid()) {
                    m_logindFd = ::dup(reply.value().fileDescriptor());
                }
            }
        }
    }

    qInfo().noquote() << QStringLiteral("[KeepAwake] %1 (preventSleep: %2, preventScreenBlanking: %3, screensaver: %4, gnome-session: %5, power-mgmt: %6, logind: %7)")
                             .arg(keepAwakeActive() ? QStringLiteral("active") : QStringLiteral("NOT active - no inhibitor service answered"))
                             .arg(m_preventSleep ? QStringLiteral("on") : QStringLiteral("off"))
                             .arg(m_preventScreenBlanking ? QStringLiteral("on") : QStringLiteral("off"))
                             .arg(m_screenSaverCookie ? QStringLiteral("yes") : QStringLiteral("no"))
                             .arg(m_gnomeCookie ? QStringLiteral("yes") : QStringLiteral("no"))
                             .arg(m_powerMgmtCookie ? QStringLiteral("yes") : QStringLiteral("no"))
                             .arg(m_logindFd >= 0 ? QStringLiteral("yes") : QStringLiteral("no"));
#elif defined(Q_OS_WIN)
    EXECUTION_STATE flags = ES_CONTINUOUS;
    if (m_preventSleep) {
        flags |= ES_SYSTEM_REQUIRED;
    }
    if (m_preventScreenBlanking) {
        flags |= ES_DISPLAY_REQUIRED;
    }
    m_windowsActive = (SetThreadExecutionState(flags) != 0);
    qInfo() << "[KeepAwake]" << (m_windowsActive ? "active" : "NOT active")
            << "preventSleep:" << m_preventSleep
            << "preventScreenBlanking:" << m_preventScreenBlanking;
#endif
}

void SystemIntegration::release()
{
#ifdef KVISION_HAS_DBUS
    if (m_screenSaverCookie != 0) {
        QDBusInterface iface(QStringLiteral("org.freedesktop.ScreenSaver"), m_screenSaverService,
                             QStringLiteral("org.freedesktop.ScreenSaver"), QDBusConnection::sessionBus());
        iface.call(QStringLiteral("UnInhibit"), m_screenSaverCookie);
        m_screenSaverCookie = 0;
        m_screenSaverService.clear();
        m_screenSaverOwner.clear();
    }
    if (m_gnomeCookie != 0) {
        QDBusInterface gnome(QStringLiteral("org.gnome.SessionManager"),
                             QStringLiteral("/org/gnome/SessionManager"),
                             QStringLiteral("org.gnome.SessionManager"), QDBusConnection::sessionBus());
        gnome.call(QStringLiteral("Uninhibit"), m_gnomeCookie);
        m_gnomeCookie = 0;
        m_gnomeOwner.clear();
    }
    if (m_powerMgmtCookie != 0) {
        QDBusInterface pm(QStringLiteral("org.freedesktop.PowerManagement.Inhibit"),
                          QStringLiteral("/org/freedesktop/PowerManagement/Inhibit"),
                          QStringLiteral("org.freedesktop.PowerManagement.Inhibit"), QDBusConnection::sessionBus());
        pm.call(QStringLiteral("UnInhibit"), m_powerMgmtCookie);
        m_powerMgmtCookie = 0;
        m_powerMgmtOwner.clear();
    }
    if (m_logindFd >= 0) {
        ::close(m_logindFd);
        m_logindFd = -1;
    }
#elif defined(Q_OS_WIN)
    if (m_windowsActive) {
        SetThreadExecutionState(ES_CONTINUOUS);
        m_windowsActive = false;
    }
#endif
}

bool SystemIntegration::startAtLoginSupported()
{
#if defined(Q_OS_LINUX)
    return qEnvironmentVariableIsEmpty("FLATPAK_ID");
#elif defined(Q_OS_WIN)
    return true;
#else
    return false;
#endif
}

QString SystemIntegration::autostartFilePath()
{
#if defined(Q_OS_LINUX)
    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation)
           + QStringLiteral("/autostart/kvision.desktop");
#else
    return QString();
#endif
}

bool SystemIntegration::startAtLogin() const
{
    if (!startAtLoginSupported()) {
        return false;
    }
#if defined(Q_OS_LINUX)
    return QFileInfo::exists(autostartFilePath());
#elif defined(Q_OS_WIN)
    QSettings reg(QString::fromLatin1(kWindowsRunKey), QSettings::NativeFormat);
    return reg.contains(QString::fromLatin1(kWindowsRunValue));
#else
    return false;
#endif
}

void SystemIntegration::setStartAtLogin(bool on)
{
    if (!startAtLoginSupported() || startAtLogin() == on) {
        return;
    }
#if defined(Q_OS_LINUX)
    const QString path = autostartFilePath();
    if (!on) {
        if (!QFile::remove(path)) {
            qWarning() << "[Autostart] Could not remove" << path;
        }
        emit startAtLoginChanged();
        return;
    }

    // Quoted & escaped per the XDG Desktop Entry Exec spec when needed.
    const QString appImage = qEnvironmentVariable("APPIMAGE");
    QString binary = appImage.isEmpty() ? QCoreApplication::applicationFilePath() : appImage;
    const QString reserved = QStringLiteral(" \t\n\"'\\><~|&;$*?#()`");
    bool needsQuote = false;
    for (QChar ch : binary) {
        if (reserved.contains(ch)) {
            needsQuote = true;
            break;
        }
    }
    if (needsQuote) {
        QString escaped;
        escaped.reserve(binary.size() + 8);
        for (QChar ch : binary) {
            if (ch == QLatin1Char('\\') || ch == QLatin1Char('"') || ch == QLatin1Char('`') || ch == QLatin1Char('$')) {
                escaped += QLatin1Char('\\');
            }
            escaped += ch;
        }
        binary = QLatin1Char('"') + escaped + QLatin1Char('"');
    }
    const QString exec = binary + QStringLiteral(" --full-screen");

    QDir().mkpath(QFileInfo(path).absolutePath());
    QFile file(path);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Truncate | QIODevice::Text)) {
        qWarning() << "[Autostart] Could not write" << path << file.errorString();
        return;
    }
    QTextStream out(&file);
    out << "[Desktop Entry]\n"
        << "Type=Application\n"
        << "Name=KVision\n"
        << "Comment=Open KVision full screen at login\n"
        << "Exec=" << exec << "\n"
        << "Icon=kvision\n"
        << "Terminal=false\n"
        << "X-GNOME-Autostart-enabled=true\n"
        << "X-GNOME-Autostart-Delay=5\n";
    file.close();
    qInfo() << "[Autostart] Wrote" << path;
    emit startAtLoginChanged();
#elif defined(Q_OS_WIN)
    QSettings reg(QString::fromLatin1(kWindowsRunKey), QSettings::NativeFormat);
    if (!on) {
        reg.remove(QString::fromLatin1(kWindowsRunValue));
    } else {
        const QString cmd = QLatin1Char('"')
                            + QDir::toNativeSeparators(QCoreApplication::applicationFilePath())
                            + QStringLiteral("\" --full-screen");
        reg.setValue(QString::fromLatin1(kWindowsRunValue), cmd);
    }
    reg.sync();
    emit startAtLoginChanged();
#endif
}
