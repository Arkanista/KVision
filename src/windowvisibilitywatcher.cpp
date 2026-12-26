#include "windowvisibilitywatcher.h"

#include "context.h"

#include <QDebug>
#include <QEvent>
#include <QGuiApplication>

namespace {
constexpr int kDebounceMs = 250;
constexpr int kWaylandProbeIntervalMs = 1000;
constexpr qint64 kWaylandIdleThresholdMs = 900;
constexpr qint64 kWaylandThrottleTimeoutMs = 1200;
constexpr qint64 kResumeFrameGuardMs = 350;
}

WindowVisibilityWatcher::WindowVisibilityWatcher(QObject *parent)
    : QObject(parent)
{
    m_isWayland = QGuiApplication::platformName().contains(QStringLiteral("wayland"), Qt::CaseInsensitive);
    m_clock.start();

    m_debounceTimer.setSingleShot(true);
    m_debounceTimer.setInterval(kDebounceMs);
    connect(&m_debounceTimer, &QTimer::timeout, this, &WindowVisibilityWatcher::onDebounceTimeout);

    m_waylandProbeTimer.setSingleShot(false);
    m_waylandProbeTimer.setInterval(kWaylandProbeIntervalMs);
    connect(&m_waylandProbeTimer, &QTimer::timeout, this, &WindowVisibilityWatcher::onWaylandProbeTimeout);
}

WindowVisibilityWatcher::~WindowVisibilityWatcher()
{
    m_debounceTimer.stop();
    m_waylandProbeTimer.stop();
    detachWindow();
}

void WindowVisibilityWatcher::detachWindow()
{
    if (m_window) {
        m_window->removeEventFilter(this);
        disconnect(m_window, nullptr, this, nullptr);
        m_window.clear();
    }
    m_hasEverBeenExposed = false;
    m_minimizedSticky = false;
    m_lastFrameSwappedMs = 0;
    m_probeSentMs = 0;
}

void WindowVisibilityWatcher::setTarget(QObject *target)
{
    auto *newWindow = qobject_cast<QQuickWindow *>(target);
    if (m_window.data() == newWindow) {
        return;
    }

    m_debounceTimer.stop();
    m_waylandProbeTimer.stop();
    detachWindow();

    m_window = newWindow;
    if (m_window) {
        m_hasEverBeenExposed = m_window->isExposed();
        m_lastFrameSwappedMs = m_clock.elapsed();
        m_window->installEventFilter(this);
        connect(m_window, &QWindow::visibilityChanged,
                this, &WindowVisibilityWatcher::onVisibilityChanged);
        connect(m_window, &QWindow::activeChanged,
                this, &WindowVisibilityWatcher::onActiveChanged);
        connect(m_window, &QQuickWindow::frameSwapped,
                this, &WindowVisibilityWatcher::onFrameSwapped, Qt::QueuedConnection);
    }

    if (!m_window) {
        setPaused(false, QStringLiteral("no-window"));
    } else {
        evaluateState();
        updateWaylandProbeTimer();
    }

    emit targetChanged();
}

void WindowVisibilityWatcher::setEnabled(bool enabled)
{
    if (m_enabled == enabled) {
        return;
    }
    m_enabled = enabled;
    emit enabledChanged();

    if (!m_enabled) {
        m_debounceTimer.stop();
        m_waylandProbeTimer.stop();
        m_probeSentMs = 0;
        setPaused(false, QStringLiteral("disabled"));
    } else {
        evaluateState();
        updateWaylandProbeTimer();
    }
}

bool WindowVisibilityWatcher::eventFilter(QObject *watched, QEvent *event)
{
    if (!m_window || watched != m_window.data() || !event) {
        return QObject::eventFilter(watched, event);
    }

    switch (event->type()) {
    case QEvent::Expose:
        if (m_window->isExposed()) {
            m_hasEverBeenExposed = true;
            m_probeSentMs = 0;
            if (!m_minimizedSticky && m_paused) {
                m_debounceTimer.stop();
                setPaused(false, QStringLiteral("exposed"));
            }
        } else {
            evaluateState();
        }
        updateWaylandProbeTimer();
        break;

    case QEvent::Enter:
    case QEvent::MouseButtonPress:
    case QEvent::FocusIn:
        if (m_paused) {
            m_debounceTimer.stop();
            m_minimizedSticky = false;
            m_probeSentMs = 0;
            setPaused(false, QStringLiteral("user-interaction"));
            updateWaylandProbeTimer();
        }
        break;

    default:
        break;
    }

    return QObject::eventFilter(watched, event);
}

void WindowVisibilityWatcher::onVisibilityChanged(QWindow::Visibility visibility)
{
    if (!m_window) {
        return;
    }

    if (visibility == QWindow::Minimized || visibility == QWindow::Hidden) {
        m_minimizedSticky = true;
        evaluateState();
    } else if (visibility == QWindow::Windowed
               || visibility == QWindow::Maximized
               || visibility == QWindow::FullScreen) {
        m_minimizedSticky = false;
        m_probeSentMs = 0;
        m_debounceTimer.stop();
        if (m_paused) {
            setPaused(false, QStringLiteral("visibility-restored"));
        }
    }

    updateWaylandProbeTimer();
}

void WindowVisibilityWatcher::onActiveChanged()
{
    if (!m_window) {
        return;
    }

    if (m_window->isActive()) {
        m_minimizedSticky = false;
        m_probeSentMs = 0;
        m_debounceTimer.stop();
        if (m_paused) {
            setPaused(false, QStringLiteral("active"));
        }
    } else {
        evaluateState();
    }

    updateWaylandProbeTimer();
}

void WindowVisibilityWatcher::onFrameSwapped()
{
    if (!m_window) {
        return;
    }
    const qint64 now = m_clock.elapsed();
    m_hasEverBeenExposed = true;
    m_lastFrameSwappedMs = now;
    m_probeSentMs = 0;

    if (m_minimizedSticky
        || m_window->visibility() == QWindow::Minimized
        || m_window->visibility() == QWindow::Hidden) {
        return;
    }

    if (m_paused && (now - m_pausedAtMs) >= kResumeFrameGuardMs) {
        m_debounceTimer.stop();
        m_minimizedSticky = false;
        setPaused(false, QStringLiteral("frame-swapped"));
        updateWaylandProbeTimer();
    }
}

void WindowVisibilityWatcher::onDebounceTimeout()
{
    if (!m_enabled || !m_window || !m_hasEverBeenExposed || m_window->isActive()) {
        return;
    }

    if (m_minimizedSticky) {
        setPaused(true, QStringLiteral("minimized"));
    } else if (!m_window->isExposed()) {
        setPaused(true, QStringLiteral("unexposed"));
    }
}

void WindowVisibilityWatcher::onWaylandProbeTimeout()
{
    if (!m_isWayland || !m_enabled || !m_window || !m_hasEverBeenExposed || m_window->isActive()) {
        m_waylandProbeTimer.stop();
        return;
    }

    if (m_paused) {
        // Keep compositor's pending wl_surface.frame callback armed without waking up rendering.
        return;
    }

    const qint64 now = m_clock.elapsed();
    if (m_probeSentMs == 0) {
        if ((now - m_lastFrameSwappedMs) >= kWaylandIdleThresholdMs) {
            m_probeSentMs = now;
            m_window->update();
        }
    } else if ((now - m_probeSentMs) >= kWaylandThrottleTimeoutMs) {
        setPaused(true, QStringLiteral("wayland-throttled"));
    }
}

void WindowVisibilityWatcher::evaluateState()
{
    if (!m_enabled || !m_window || !m_hasEverBeenExposed) {
        m_debounceTimer.stop();
        return;
    }

    if (m_window->isActive()) {
        m_debounceTimer.stop();
        return;
    }

    if (m_minimizedSticky || !m_window->isExposed()) {
        if (!m_paused && !m_debounceTimer.isActive()) {
            m_debounceTimer.start();
        }
    } else {
        m_debounceTimer.stop();
    }
}

void WindowVisibilityWatcher::updateWaylandProbeTimer()
{
    const bool shouldRun = m_isWayland && m_enabled && m_window && m_hasEverBeenExposed && !m_window->isActive();
    if (shouldRun) {
        if (!m_waylandProbeTimer.isActive()) {
            m_waylandProbeTimer.start();
        }
    } else {
        m_waylandProbeTimer.stop();
        m_probeSentMs = 0;
    }
}

void WindowVisibilityWatcher::setPaused(bool paused, const QString &reason)
{
    if (m_paused == paused) {
        return;
    }

    m_paused = paused;
    m_pauseReason = reason;
    if (m_paused) {
        m_pausedAtMs = m_clock.elapsed();
    }

    const QString winTag = Context::isAuxiliary()
        ? QStringLiteral("aux#%1").arg(Context::auxiliaryId())
        : QStringLiteral("main");
    const QString visStr = m_window ? visibilityName(m_window->visibility()) : QStringLiteral("none");
    const bool exposed = m_window ? m_window->isExposed() : false;
    const bool active = m_window ? m_window->isActive() : false;

    qDebug().noquote() << QStringLiteral("[WindowPause] %1: paused=%2 reason=%3 (platform=%4, vis=%5, exposed=%6, active=%7)")
                              .arg(winTag,
                                   m_paused ? QStringLiteral("ON") : QStringLiteral("OFF"),
                                   m_pauseReason,
                                   QGuiApplication::platformName(),
                                   visStr,
                                   exposed ? QStringLiteral("1") : QStringLiteral("0"),
                                   active ? QStringLiteral("1") : QStringLiteral("0"));

    emit pausedChanged();
}

QString WindowVisibilityWatcher::visibilityName(QWindow::Visibility visibility)
{
    switch (visibility) {
    case QWindow::Hidden: return QStringLiteral("Hidden");
    case QWindow::AutomaticVisibility: return QStringLiteral("Auto");
    case QWindow::Windowed: return QStringLiteral("Windowed");
    case QWindow::Minimized: return QStringLiteral("Minimized");
    case QWindow::Maximized: return QStringLiteral("Maximized");
    case QWindow::FullScreen: return QStringLiteral("FullScreen");
    }
    return QStringLiteral("Unknown");
}
