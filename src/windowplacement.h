#ifndef WINDOWPLACEMENT_H
#define WINDOWPLACEMENT_H

#include <QList>
#include <QObject>
#include <QRect>
#include <QString>

class QScreen;
class QWindow;

class WindowPlacement : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool isWayland READ isWayland CONSTANT)

public:
    struct ScreenDescriptor {
        QString name;
        QString manufacturer;
        QString model;
        QString serialNumber;
        QRect geometry;
        QRect availableGeometry;
    };

    struct SavedWindowPlacement {
        bool hasSavedPlacement = false;
        QString screenName;
        QString screenManufacturer;
        QString screenModel;
        QString screenSerial;
        int screenIndex = -1;
        bool hasRelPos = false;
        int relX = 0;
        int relY = 0;
        bool hasAbsPos = false;
        int x = 0;
        int y = 0;
        int width = 1328;
        int height = 720;
        QString windowState = QStringLiteral("windowed"); // "windowed" | "maximized" | "fullscreen"
        bool legacyFullScreen = false;
    };

    explicit WindowPlacement(QObject *parent = nullptr);

    void setConfigPath(const QString &configPath);
    QString configPath() const;
    bool isWayland() const;

    // Pure testable helpers (no display server required).
    static int matchScreenIndex(const QList<ScreenDescriptor> &screens,
                                const SavedWindowPlacement &saved,
                                int primaryIndex = 0);
    static QString parseKWinPrimaryConnector(const QByteArray &jsonData,
                                             const QList<ScreenDescriptor> &activeScreens);
    static QString parseGnomePrimaryConnector(const QByteArray &xmlData,
                                              const QList<ScreenDescriptor> &activeScreens);
    static int resolvePrimaryScreenIndex(const QList<ScreenDescriptor> &screens,
                                         int qtPrimaryIndex,
                                         bool wayland,
                                         const QString &configDir = QString());
    static QRect computeClampedRect(const QRect &availableGeom,
                                    const SavedWindowPlacement &saved,
                                    bool useDefaultCentered);
    static SavedWindowPlacement readPlacementFromConfig(const QString &configPath,
                                                        const QString &category);
    static void clearAllPlacementsInConfig(const QString &configPath);

    // Live QML-facing window management.
    Q_INVOKABLE QString restoreAndShow(QWindow *window,
                                       const QString &category,
                                       bool rememberEnabled,
                                       bool forceFullScreenFlag);
    Q_INVOKABLE void savePlacement(QWindow *window,
                                   const QString &category,
                                   bool isFullScreenFlag);
    Q_INVOKABLE void resetWindowToDefault(QWindow *window);
    Q_INVOKABLE void clearAllSavedPlacements();

signals:
    void placementSettled(QWindow *window, const QString &finalState);

private:
    QString effectiveConfigPath() const;
    QScreen *resolvePrimaryScreen() const;
    QString m_configPath;
    quint64 m_resetSeq = 0;
    int m_hideGuardDepth = 0;
    bool m_savedQuitOnLast = true;
};

#endif // WINDOWPLACEMENT_H
