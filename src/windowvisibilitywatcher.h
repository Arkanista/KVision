#ifndef WINDOWVISIBILITYWATCHER_H
#define WINDOWVISIBILITYWATCHER_H

#include <QElapsedTimer>
#include <QObject>
#include <QPointer>
#include <QQuickWindow>
#include <QString>
#include <QTimer>

class WindowVisibilityWatcher : public QObject
{
    Q_OBJECT

    Q_PROPERTY(QObject *target READ target WRITE setTarget NOTIFY targetChanged)
    Q_PROPERTY(bool enabled READ enabled WRITE setEnabled NOTIFY enabledChanged)
    Q_PROPERTY(bool paused READ paused NOTIFY pausedChanged)
    Q_PROPERTY(QString pauseReason READ pauseReason NOTIFY pausedChanged)

public:
    explicit WindowVisibilityWatcher(QObject *parent = nullptr);
    ~WindowVisibilityWatcher() override;

    QObject *target() const { return m_window.data(); }
    void setTarget(QObject *target);

    bool enabled() const { return m_enabled; }
    void setEnabled(bool enabled);

    bool paused() const { return m_paused; }
    QString pauseReason() const { return m_pauseReason; }

signals:
    void targetChanged();
    void enabledChanged();
    void pausedChanged();

protected:
    bool eventFilter(QObject *watched, QEvent *event) override;

private slots:
    void onVisibilityChanged(QWindow::Visibility visibility);
    void onActiveChanged();
    void onFrameSwapped();
    void onDebounceTimeout();
    void onWaylandProbeTimeout();

private:
    void detachWindow();
    void evaluateState();
    void updateWaylandProbeTimer();
    void setPaused(bool paused, const QString &reason);
    static QString visibilityName(QWindow::Visibility visibility);

private:
    QPointer<QQuickWindow> m_window;
    bool m_enabled = false;
    bool m_paused = false;
    QString m_pauseReason;

    bool m_isWayland = false;
    bool m_hasEverBeenExposed = false;
    bool m_minimizedSticky = false;

    QTimer m_debounceTimer;
    QTimer m_waylandProbeTimer;
    QElapsedTimer m_clock;
    qint64 m_lastFrameSwappedMs = 0;
    qint64 m_probeSentMs = 0;
    qint64 m_pausedAtMs = 0;
};

#endif // WINDOWVISIBILITYWATCHER_H
