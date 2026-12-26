#ifndef SYSTEMSTATS_H
#define SYSTEMSTATS_H

#include <QObject>
#include <QTimer>
#include <QVector>
#include <QHash>
#include <atomic>
#include <QElapsedTimer>
#include <QThread>

class StatsWorker : public QObject
{
    Q_OBJECT
public:
    explicit StatsWorker(QObject *parent = nullptr);
    ~StatsWorker() override;

    struct DrmCycleSample {
        qint64 cycles = 0;
        qint64 totalCycles = 0;
    };

    void setUiActive(bool active) { m_uiActive.store(active, std::memory_order_relaxed); }

public slots:
    void doWork();
    void emitLatest();

signals:
    void workDone(double cpu, double totalCpu, double gpu, double totalGpu, double ram, double vram, double totalVram, double vramCapacity, double net);

private:
    QVector<qint64> getProgramPids();
    void calculateCpuAndRam(const QVector<qint64> &pids, double &cpu, double &totalCpu, double &ram);
    void calculateGpuAndVram(const QVector<qint64> &pids, double &gpu, double &totalGpu, double &vram, double &totalVram, double &vramCapacity);
    void calculateNetUsage(const QVector<qint64> &pids, double &net);

    struct NvmlContext;
    NvmlContext *m_nvml = nullptr;
#ifdef _WIN32
    struct WinPdhContext;
    WinPdhContext *m_winPdh = nullptr;
#endif

    QHash<QString, qint64> m_prevDrmEngineTimes;
    QHash<QString, DrmCycleSample> m_prevDrmCycleStats;
    QHash<QString, qint64> m_prevSysDrmEngineTimes;
    QHash<QString, DrmCycleSample> m_prevSysDrmCycleStats;
    QVector<qint64> m_cachedDrmPids;
    int m_drmPidCacheTicks = 0;
    QElapsedTimer m_gpuTimer;
    QElapsedTimer m_sysGpuTimer;

    qint64 m_prevTotalCpuTime = 0;
    qint64 m_prevIdleCpuTime = 0;
    QHash<qint64, qint64> m_prevProcessCpuTimes;
    QElapsedTimer m_netTimer;

    QVector<qint64> m_cachedPids;
    int m_pidCacheTicks = 0;

    double m_lastCpu = 0.0;
    double m_lastTotalCpu = 0.0;
    double m_lastGpu = 0.0;
    double m_lastTotalGpu = 0.0;
    double m_lastRam = 0.0;
    double m_lastVram = 0.0;
    double m_lastTotalVram = 0.0;
    double m_lastVramCapacity = 0.0;
    double m_lastNet = 0.0;

    std::atomic<bool> m_uiActive{false};
};

class SystemStats : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool active READ active WRITE setActive NOTIFY activeChanged)
    Q_PROPERTY(double cpuUsage READ cpuUsage NOTIFY statsChanged)
    Q_PROPERTY(double totalCpuUsage READ totalCpuUsage NOTIFY statsChanged)
    Q_PROPERTY(double gpuUsage READ gpuUsage NOTIFY statsChanged)
    Q_PROPERTY(double totalGpuUsage READ totalGpuUsage NOTIFY statsChanged)
    Q_PROPERTY(double ramUsage READ ramUsage NOTIFY statsChanged)
    Q_PROPERTY(double vramUsage READ vramUsage NOTIFY statsChanged)
    Q_PROPERTY(double totalVramUsage READ totalVramUsage NOTIFY statsChanged)
    Q_PROPERTY(double vramCapacity READ vramCapacity NOTIFY statsChanged)
    Q_PROPERTY(double netUsage READ netUsage NOTIFY statsChanged)
    Q_PROPERTY(qint64 systemUptimeSeconds READ systemUptimeSeconds NOTIFY statsChanged)

public:
    explicit SystemStats(QObject *parent = nullptr);
    ~SystemStats() override;

    double cpuUsage() const { return m_cpuUsage; }
    double totalCpuUsage() const { return m_totalCpuUsage; }
    double gpuUsage() const { return m_gpuUsage; }
    double totalGpuUsage() const { return m_totalGpuUsage; }
    double ramUsage() const { return m_ramUsage; }
    double vramUsage() const { return m_vramUsage; }
    double totalVramUsage() const { return m_totalVramUsage; }
    double vramCapacity() const { return m_vramCapacity; }
    double netUsage() const { return m_netUsage; }
    qint64 systemUptimeSeconds() const;
    static qint64 readSystemUptimeSeconds();

    bool active() const;
    void setActive(bool active);

signals:
    void activeChanged();
    void statsChanged();

private slots:
    void onWorkDone(double cpu, double totalCpu, double gpu, double totalGpu, double ram, double vram, double totalVram, double vramCapacity, double net);

private:
    double m_cpuUsage = 0.0;
    double m_totalCpuUsage = 0.0;
    double m_gpuUsage = 0.0;
    double m_totalGpuUsage = 0.0;
    double m_ramUsage = 0.0;
    double m_vramUsage = 0.0;
    double m_totalVramUsage = 0.0;
    double m_vramCapacity = 0.0;
    double m_netUsage = 0.0;
    bool m_active = false;

    QTimer *m_timer;
    QThread *m_workerThread;
    StatsWorker *m_worker;
};

#endif // SYSTEMSTATS_H
