#ifndef SYSTEMINTEGRATION_H
#define SYSTEMINTEGRATION_H

#include <QObject>
#include <QString>

// Desktop integration for an unattended camera station:
//  - preventSleep: blocks idle/automatic system suspend while KVision runs.
//  - preventScreenBlanking: blocks screen blanking and screensaver while KVision runs.
//  - startAtLogin: autostart entry that launches KVision full screen on user login
//    (Linux XDG autostart outside Flatpak; Windows HKCU Run registry key).
class SystemIntegration : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool preventSleep READ preventSleep WRITE setPreventSleep NOTIFY preventSleepChanged)
    Q_PROPERTY(bool preventScreenBlanking READ preventScreenBlanking WRITE setPreventScreenBlanking NOTIFY preventScreenBlankingChanged)
    Q_PROPERTY(bool keepAwakeActive READ keepAwakeActive NOTIFY keepAwakeActiveChanged)
    Q_PROPERTY(bool startAtLogin READ startAtLogin WRITE setStartAtLogin NOTIFY startAtLoginChanged)
    Q_PROPERTY(bool startAtLoginSupported READ startAtLoginSupported CONSTANT)

public:
    explicit SystemIntegration(QObject *parent = nullptr);
    ~SystemIntegration() override;

    bool preventSleep() const { return m_preventSleep; }
    void setPreventSleep(bool on);

    bool preventScreenBlanking() const { return m_preventScreenBlanking; }
    void setPreventScreenBlanking(bool on);

    // True when at least one inhibitor was granted by the desktop / system.
    bool keepAwakeActive() const;

    bool startAtLogin() const;
    void setStartAtLogin(bool on);
    static bool startAtLoginSupported();
    static QString autostartFilePath();

signals:
    void preventSleepChanged();
    void preventScreenBlankingChanged();
    void keepAwakeActiveChanged();
    void startAtLoginChanged();

private:
    void scheduleApplyInhibitors();
    void applyInhibitors();
    void acquire();
    void release();

    bool m_preventSleep = false;
    bool m_preventScreenBlanking = false;
    bool m_applyPending = false;
    // Linux: cookies from org.freedesktop.ScreenSaver / org.gnome.SessionManager /
    // org.freedesktop.PowerManagement.Inhibit and the logind inhibitor file descriptor
    // (the lock is held while the fd stays open).
    quint32 m_screenSaverCookie = 0;
    QString m_screenSaverService;
    QString m_screenSaverOwner; // unique D-Bus name that granted the cookie
    quint32 m_gnomeCookie = 0;
    QString m_gnomeOwner;
    quint32 m_powerMgmtCookie = 0;
    QString m_powerMgmtOwner;
    int m_logindFd = -1;
    bool m_windowsActive = false;
};

#endif // SYSTEMINTEGRATION_H
