#include "videodecoding.h"

#include <QCoreApplication>
#include <QDebug>
#include <QDir>
#include <QFile>
#include <QTimer>

#ifdef Q_OS_WIN
#include <windows.h>
#endif

// After Qt headers: QmlAV HW output pulls in X11 headers on Linux.
#include "qmlavdecoder.h"
#include "qmlavhwoutput.h"

namespace {
const int kActivityWindowMs = 3000;
const int kProbeTimeoutMs = 5000;

#ifdef Q_OS_LINUX
QByteArray readSysfs(const QString &path)
{
    QFile file(path);
    return file.open(QIODevice::ReadOnly) ? file.readAll().trimmed() : QByteArray();
}
#endif

QStringList findGraphicsCards()
{
    QStringList cards;
#ifdef Q_OS_LINUX
    const QDir pci(QStringLiteral("/sys/bus/pci/devices"));
    for (const QString &device : pci.entryList(QDir::Dirs | QDir::NoDotAndDotDot)) {
        const QString path = pci.filePath(device);
        if (!readSysfs(path + QStringLiteral("/class")).startsWith("0x03")) {
            continue;
        }
        const QByteArray vendor = readSysfs(path + QStringLiteral("/vendor"));
        const QString name = vendor == "0x8086" ? QStringLiteral("Intel")
                           : vendor == "0x1002" ? QStringLiteral("AMD")
                           : vendor == "0x10de" ? QStringLiteral("NVIDIA")
                                                : QString::fromLatin1(vendor);
        if (!name.isEmpty() && !cards.contains(name)) {
            cards << name;
        }
    }
#elif defined(Q_OS_WIN)
    DISPLAY_DEVICEW dd;
    ZeroMemory(&dd, sizeof(dd));
    dd.cb = sizeof(dd);
    for (DWORD i = 0; EnumDisplayDevicesW(nullptr, i, &dd, 0); ++i) {
        if (dd.StateFlags & DISPLAY_DEVICE_MIRRORING_DRIVER) {
            continue;
        }
        const QString name = QString::fromWCharArray(dd.DeviceString).trimmed();
        if (!name.isEmpty() && !cards.contains(name)) {
            cards << name;
        }
    }
#endif
    return cards;
}
}

VideoDecoding::VideoDecoding(QObject *parent)
    : QObject(parent)
    , m_graphicsCards(findGraphicsCards())
    , m_isSandboxed(qEnvironmentVariableIsSet("APPIMAGE") || qEnvironmentVariableIsSet("FLATPAK_ID"))
{
}

VideoDecoding::~VideoDecoding()
{
    if (m_probeProcess) {
        m_probeProcess->disconnect(this);
        if (m_probeProcess->state() != QProcess::NotRunning) {
            m_probeProcess->kill();
            m_probeProcess->waitForFinished(1000);
        }
        delete m_probeProcess;
        m_probeProcess = nullptr;
    }
}

int VideoDecoding::activeHwDecoders() const
{
    return QmlAVHWDevice::activeDecoders();
}

int VideoDecoding::maxHwDecoders() const
{
    return QmlAVHWDevice::maxActiveDecoders();
}

void VideoDecoding::setMaxHwDecoders(int maxDecoders)
{
    const int prev = QmlAVHWDevice::maxActiveDecoders();
    QmlAVHWDevice::setMaxActiveDecoders(maxDecoders);
    if (QmlAVHWDevice::maxActiveDecoders() != prev) {
        emit statsChanged();
    }
}

bool VideoDecoding::vramGuardActive() const
{
    return QmlAVHWDevice::isVramGuardActive();
}

bool VideoDecoding::canAllocateGpuSlot(bool priority) const
{
    return QmlAVHWDevice::canAcquireSlot(priority);
}

void VideoDecoding::refreshStats()
{
    QmlAVHWDevice::refreshSharedStats();
    emit statsChanged();
}

void VideoDecoding::finishProbe(const QString &decoderName, bool crashed)
{
    if (!m_checking) {
        return;
    }
    m_checking = false;
    m_checked = true;
    m_probeCrashed = crashed;

    AVHWDeviceType resolvedType = AV_HWDEVICE_TYPE_NONE;
    if (!crashed && !decoderName.isEmpty() && decoderName != QLatin1String("NONE")) {
        resolvedType = av_hwdevice_find_type_by_name(decoderName.toLatin1().constData());
    }

    QmlAVHWDevice::setProbedType(resolvedType);
    m_hardwareDecoder = QmlAVHWDevice::displayName(resolvedType);

    qInfo().noquote() << "[GPU] Cards:" << m_graphicsCards.join(QStringLiteral(", "))
                      << "| sandboxed:" << (m_isSandboxed ? "yes" : "no")
                      << "| probeCrashed:" << (crashed ? "yes" : "no")
                      << "| decoder:" << (m_hardwareDecoder.isEmpty() ? QStringLiteral("none (CPU)") : m_hardwareDecoder);

    emit checkingChanged();
    emit checkedChanged();
    emit statsChanged();
}

void VideoDecoding::check()
{
    if (m_checking || m_checked) {
        return;
    }
    m_checking = true;
    emit checkingChanged();

    if (m_probeProcess) {
        m_probeProcess->deleteLater();
        m_probeProcess = nullptr;
    }

    m_probeProcess = new QProcess(this);
    m_probeProcess->setProcessChannelMode(QProcess::SeparateChannels);

    auto *timeoutTimer = new QTimer(m_probeProcess);
    timeoutTimer->setSingleShot(true);
    connect(timeoutTimer, &QTimer::timeout, this, [this]() {
        if (m_probeProcess && m_probeProcess->state() != QProcess::NotRunning) {
            qWarning() << "[GPU] Subprocess probe timed out; disabling hardware decoding for this session.";
            m_probeProcess->kill();
        }
        finishProbe(QString(), true);
    });

    connect(m_probeProcess, &QProcess::errorOccurred, this, [this, timeoutTimer](QProcess::ProcessError error) {
        if (error == QProcess::FailedToStart) {
            timeoutTimer->stop();
            qWarning() << "[GPU] Failed to spawn probe subprocess; falling back to CPU.";
            finishProbe(QString(), true);
        }
    });

    connect(m_probeProcess, qOverload<int, QProcess::ExitStatus>(&QProcess::finished), this,
            [this, timeoutTimer](int exitCode, QProcess::ExitStatus exitStatus) {
        timeoutTimer->stop();
        if (!m_probeProcess) {
            return;
        }
        if (exitStatus != QProcess::NormalExit || exitCode != 0) {
            qWarning() << "[GPU] Probe subprocess crashed or exited abnormally (exitCode=" << exitCode << "); disabling GPU decoding safely.";
            finishProbe(QString(), true);
            return;
        }
        const QString stdoutText = QString::fromUtf8(m_probeProcess->readAllStandardOutput());
        QString parsed;
        for (const QString &line : stdoutText.split(QLatin1Char('\n'))) {
            if (line.startsWith(QLatin1String("GPU_PROBE_RESULT="))) {
                parsed = line.mid(17).trimmed();
                break;
            }
        }
        finishProbe(parsed, false);
    });

    timeoutTimer->start(kProbeTimeoutMs);
    m_probeProcess->start(QCoreApplication::applicationFilePath(), QStringList() << QStringLiteral("--probe-gpu"));
}

QString VideoDecoding::activity() const
{
    const bool gpu = QmlAVVideoDecoder::decodedWithin(true, kActivityWindowMs);
    const bool cpu = QmlAVVideoDecoder::decodedWithin(false, kActivityWindowMs);
    return (gpu && cpu) ? QStringLiteral("mixed") : (gpu ? QStringLiteral("gpu") : (cpu ? QStringLiteral("cpu") : QString()));
}
