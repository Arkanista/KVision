#ifndef HIKVISIONMANAGER_H
#define HIKVISIONMANAGER_H

#include <QObject>
#include <QVariantList>
#include <QVariantMap>
#include <QHash>
#include <QSet>
#include <QPair>
#include <QList>
#include <QThread>
#include <mutex>
#include <queue>
#include <condition_variable>
#include <thread>
#include "hcnetsdk_compat.h"
#include "sdkloginguard.h"

class HikvisionManager : public QObject
{
    Q_OBJECT

public:
    explicit HikvisionManager(QObject *parent = nullptr);
    ~HikvisionManager() override;

    // Singleton provider
    static HikvisionManager* instance();

    static QString sanitizeHost(const QString &rawIp);
    static int probeTcpPort(const QString &ip, int port, int timeoutMs = 2000);

    // Login and discover channels for a specific recorder
    Q_INVOKABLE QVariantList discoverCameras(const QString &ip, int port, int httpPort, const QString &username, const QString &password, bool remoteRecorder = false);
    Q_INVOKABLE void discoverCamerasAsync(const QString &ip, int port, int httpPort, const QString &username, const QString &password, bool remoteRecorder = false);

    // Asynchronous TCP port reachability and optional single-shot SDK login diagnostics
    Q_INVOKABLE void testPortsAsync(const QString &ip, int sdkPort, int httpPort, int rtspPort, const QString &username = QString(), const QString &password = QString());
    Q_INVOKABLE void checkRtspPortAsync(const QString &ip, int rtspPort);

    // Logout from a recorder session
    Q_INVOKABLE void logout(const QString &ip);

    // Check if logged in to a recorder
    Q_INVOKABLE bool isLogged(const QString &ip);

    // PTZ zoom control
    Q_INVOKABLE bool ptzZoom(const QString &ip, int port, const QString &username, const QString &password, int channelId, int command, bool stop);

    // PTZ continuous move (pan/tilt/zoom) with speed 1..7, routed through the recorder.
    // command: TILT_UP(21), TILT_DOWN(22), PAN_LEFT(23), PAN_RIGHT(24), UP_LEFT(25), UP_RIGHT(26),
    // DOWN_LEFT(27), DOWN_RIGHT(28), ZOOM_IN(11), ZOOM_OUT(12). Send again with stop=true to halt.
    Q_INVOKABLE bool ptzMove(const QString &ip, int port, const QString &username, const QString &password, int channelId, int command, bool stop, int speed);

    // Force I-Frame (main or sub stream) asynchronously for fast startup & seamless switching
    Q_INVOKABLE bool forceIFrame(const QString &ip, int port, const QString &username, const QString &password, int channelId, bool isSubStream = false);

    // Shared session management for playback players
    struct SharedSession {
        LONG lUserID = -1;
        int port = 8000;
        QString username;
        QString password;
        NET_DVR_DEVICEINFO_V40 deviceInfo;
        int refCount = 0;
    };

    LONG loginShared(const QString &ip, int port, const QString &username, const QString &password, NET_DVR_DEVICEINFO_V40 &deviceInfo);
    void logoutShared(const QString &ip, LONG userId = -1);
    void forceLogoutShared(const QString &ip, LONG userId = -1);

    struct SessionHandle {
        LONG userId = -1;
        bool isShared = false;
    };

    SessionHandle acquireSession(const QString &ip, int port, const QString &username, const QString &password);
    void releaseSession(const QString &ip, const SessionHandle &handle);
    bool invalidateSession(const QString &ip, LONG userId);

    LONG getSession(const QString &ip, int port, const QString &username, const QString &password);
    bool getDeviceInfo(const QString &ip, NET_DVR_DEVICEINFO_V40 &deviceInfo);
    void ensureInitialized() const;

signals:
    void sessionStatusChanged(const QString &ip, bool loggedIn);
    void discoveryFinished(const QString &ip, const QVariantList &cameras, bool success, const QString &errorMsg);
    void portsTestFinished(const QString &ip, bool sdkOpen, bool httpOpen, bool rtspOpen, int sdkMs, int httpMs, int rtspMs);
    void sdkLoginTestFinished(const QString &ip, const QString &status, int elapsedMs, int errorCode);
    void rtspPortChecked(const QString &ip, int rtspPort, bool open);

private:
    struct SessionInfo {
        LONG lUserID = -1;
        int port = 8000;
        QString username;
        QString password;
        NET_DVR_DEVICEINFO_V40 deviceInfo;
        int refCount = 0;
    };

    SessionHandle acquireSessionInternal(const QString &ip, int port, const QString &username, const QString &password, bool refCounted);
    bool isLoggedInternal(const QString &ip) const;

    static HikvisionManager* m_instance;
    QHash<QString, SessionInfo> m_sessions; // Maps clean IP to SessionInfo
    QHash<QString, SharedSession> m_sharedSessions;
    QHash<LONG, int> m_retiredSharedSessions;
    QSet<QString> m_loginInFlight;
    SdkLoginGuard m_loginGuard;
    std::mutex m_sharedSessionsMutex;
    std::condition_variable m_loginCond;
    bool m_initialized;

    struct PtzCommand {
        QString ip;
        int port = 8000;
        QString username;
        QString password;
        int channelId = 1;
        int command = 0;
        bool stop = false;
        int speed = 0; // 0 = SDK default speed (NET_DVR_PTZControl_Other), 1..7 = explicit speed
        bool isKeyFrame = false;
        bool isSubStream = false;
    };

    std::queue<PtzCommand> m_ptzQueue;
    std::mutex m_ptzMutex;
    std::condition_variable m_ptzCond;
    std::thread m_ptzWorker;
    bool m_ptzWorkerStop = false;

    void ptzWorkerLoop();

    mutable std::mutex m_initMutex;
    mutable std::condition_variable m_initCond;
    std::thread m_initThread;
    bool m_initCompleted = false;

    QList<QThread*> m_discoveryThreads;
    QSet<QString> m_rtspCheckInFlight;
    QHash<QString, QPair<qint64, bool>> m_rtspCheckCache;
    std::mutex m_discoveryMutex;
};

#endif // HIKVISIONMANAGER_H
