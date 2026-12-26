#include "systemstats.h"
#include "qmlav/src/qmlavdemuxer.h"
#include <QDir>
#include <QFile>
#include <QTextStream>
#include <QDebug>
#include <QProcess>
#include <QFileInfo>
#include <QRegularExpression>
#include <QLibrary>
#include <QSet>
#include <cstring>
#ifdef _WIN32
  #include <windows.h>
  #include <tlhelp32.h>
  #include <psapi.h>
  #include <process.h>
  typedef unsigned long uid_t;
  #define getpid _getpid
  #define getuid() 0UL
#else
  #include <unistd.h>
  #include <time.h>
#endif
#include <sys/types.h>

// NVML Types
typedef void* nvmlDevice_t;
typedef enum nvmlReturn_enum {
    NVML_SUCCESS = 0,
    NVML_ERROR_NOT_SUPPORTED = 3,
    NVML_ERROR_NOT_FOUND = 6,
} nvmlReturn_t;

typedef struct nvmlUtilization_st {
    unsigned int gpu;
    unsigned int memory;
} nvmlUtilization_t;

typedef struct nvmlProcessInfo_st {
    unsigned int pid;
    unsigned long long usedGpuMemory;
} nvmlProcessInfo_t;

typedef struct nvmlProcessUtilizationSample_st {
    unsigned int pid;
    unsigned long long timeStamp;
    unsigned int smUtil;
    unsigned int memUtil;
    unsigned int encUtil;
    unsigned int decUtil;
} nvmlProcessUtilizationSample_t;

typedef struct nvmlMemory_st {
    unsigned long long total;
    unsigned long long free;
    unsigned long long used;
} nvmlMemory_t;

typedef nvmlReturn_t (*fn_nvmlInit)(void);
typedef nvmlReturn_t (*fn_nvmlShutdown)(void);
typedef nvmlReturn_t (*fn_nvmlDeviceGetCount)(unsigned int *deviceCount);
typedef nvmlReturn_t (*fn_nvmlDeviceGetHandleByIndex)(unsigned int index, nvmlDevice_t *device);
typedef nvmlReturn_t (*fn_nvmlDeviceGetUtilizationRates)(nvmlDevice_t device, nvmlUtilization_t *rates);
typedef nvmlReturn_t (*fn_nvmlDeviceGetMemoryInfo)(nvmlDevice_t device, nvmlMemory_t *memory);
typedef nvmlReturn_t (*fn_nvmlDeviceGetGraphicsRunningProcesses)(nvmlDevice_t device, unsigned int *infoCount, nvmlProcessInfo_t *infos);
typedef nvmlReturn_t (*fn_nvmlDeviceGetComputeRunningProcesses)(nvmlDevice_t device, unsigned int *infoCount, nvmlProcessInfo_t *infos);
typedef nvmlReturn_t (*fn_nvmlDeviceGetProcessUtilization)(nvmlDevice_t device, nvmlProcessUtilizationSample_t *utilization, unsigned int *processSamplesCount, unsigned long long lastSeenTimeStamp);

struct StatsWorker::NvmlContext {
    QLibrary lib;
    bool initialized = false;
    bool loadFailed = false;

    fn_nvmlInit nvmlInit = nullptr;
    fn_nvmlShutdown nvmlShutdown = nullptr;
    fn_nvmlDeviceGetCount nvmlDeviceGetCount = nullptr;
    fn_nvmlDeviceGetHandleByIndex nvmlDeviceGetHandleByIndex = nullptr;
    fn_nvmlDeviceGetUtilizationRates nvmlDeviceGetUtilizationRates = nullptr;
    fn_nvmlDeviceGetMemoryInfo nvmlDeviceGetMemoryInfo = nullptr;
    fn_nvmlDeviceGetGraphicsRunningProcesses nvmlDeviceGetGraphicsRunningProcesses = nullptr;
    fn_nvmlDeviceGetComputeRunningProcesses nvmlDeviceGetComputeRunningProcesses = nullptr;
    fn_nvmlDeviceGetProcessUtilization nvmlDeviceGetProcessUtilization = nullptr;

    ~NvmlContext() {
        if (initialized && nvmlShutdown) {
            nvmlShutdown();
        }
        if (lib.isLoaded()) {
            lib.unload();
        }
    }

    bool ensureInitialized() {
        if (initialized) return true;
        if (loadFailed) return false;

#ifdef _WIN32
        const QStringList candidates = {
            "nvml",
            "C:/Windows/System32/nvml.dll",
            "C:/Program Files/NVIDIA Corporation/NVSMI/nvml.dll",
            "nvidia-ml"
        };
#else
        const QStringList candidates = {
            "nvidia-ml",
            "libnvidia-ml.so.1"
        };
#endif
        bool loaded = false;
        for (const QString &name : candidates) {
            lib.setFileName(name);
            if (lib.load()) {
                loaded = true;
                break;
            }
        }
        if (!loaded) {
            loadFailed = true;
            return false;
        }

        nvmlInit = (fn_nvmlInit)lib.resolve("nvmlInit_v2");
        if (!nvmlInit) nvmlInit = (fn_nvmlInit)lib.resolve("nvmlInit");

        nvmlShutdown = (fn_nvmlShutdown)lib.resolve("nvmlShutdown");

        nvmlDeviceGetCount = (fn_nvmlDeviceGetCount)lib.resolve("nvmlDeviceGetCount_v2");
        if (!nvmlDeviceGetCount) nvmlDeviceGetCount = (fn_nvmlDeviceGetCount)lib.resolve("nvmlDeviceGetCount");

        nvmlDeviceGetHandleByIndex = (fn_nvmlDeviceGetHandleByIndex)lib.resolve("nvmlDeviceGetHandleByIndex_v2");
        if (!nvmlDeviceGetHandleByIndex) nvmlDeviceGetHandleByIndex = (fn_nvmlDeviceGetHandleByIndex)lib.resolve("nvmlDeviceGetHandleByIndex");

        nvmlDeviceGetUtilizationRates = (fn_nvmlDeviceGetUtilizationRates)lib.resolve("nvmlDeviceGetUtilizationRates");
        nvmlDeviceGetMemoryInfo = (fn_nvmlDeviceGetMemoryInfo)lib.resolve("nvmlDeviceGetMemoryInfo");

        nvmlDeviceGetGraphicsRunningProcesses = (fn_nvmlDeviceGetGraphicsRunningProcesses)lib.resolve("nvmlDeviceGetGraphicsRunningProcesses");
        if (!nvmlDeviceGetGraphicsRunningProcesses) nvmlDeviceGetGraphicsRunningProcesses = (fn_nvmlDeviceGetGraphicsRunningProcesses)lib.resolve("nvmlDeviceGetGraphicsRunningProcesses_v2");

        nvmlDeviceGetComputeRunningProcesses = (fn_nvmlDeviceGetComputeRunningProcesses)lib.resolve("nvmlDeviceGetComputeRunningProcesses");
        if (!nvmlDeviceGetComputeRunningProcesses) nvmlDeviceGetComputeRunningProcesses = (fn_nvmlDeviceGetComputeRunningProcesses)lib.resolve("nvmlDeviceGetComputeRunningProcesses_v2");

        nvmlDeviceGetProcessUtilization = (fn_nvmlDeviceGetProcessUtilization)lib.resolve("nvmlDeviceGetProcessUtilization");

        if (!nvmlInit || !nvmlShutdown || !nvmlDeviceGetCount || !nvmlDeviceGetHandleByIndex ||
            !nvmlDeviceGetUtilizationRates || !nvmlDeviceGetGraphicsRunningProcesses || !nvmlDeviceGetComputeRunningProcesses) {
            lib.unload();
            loadFailed = true;
            return false;
        }

        if (nvmlInit() != NVML_SUCCESS) {
            lib.unload();
            loadFailed = true;
            return false;
        }

        initialized = true;
        return true;
    }
};

#ifdef _WIN32
typedef HANDLE PDH_HQUERY_T;
typedef HANDLE PDH_HCOUNTER_T;
typedef LONG PDH_STATUS_T;

#define KV_PDH_FMT_DOUBLE  ((DWORD)0x00000200)
#define KV_PDH_FMT_LARGE   ((DWORD)0x00000400)
#define KV_PDH_MORE_DATA   ((PDH_STATUS_T)0x800007D2L)

struct KvPdhFmtCounterValue {
    DWORD CStatus;
    union {
        LONG longValue;
        double doubleValue;
        LONGLONG largeValue;
        LPCSTR AnsiStringValue;
        LPCWSTR WideStringValue;
    };
};

struct KvPdhFmtCounterValueItemW {
    LPWSTR szName;
    KvPdhFmtCounterValue FmtValue;
};

typedef PDH_STATUS_T (WINAPI *fn_PdhOpenQueryW)(LPCWSTR, DWORD_PTR, PDH_HQUERY_T *);
typedef PDH_STATUS_T (WINAPI *fn_PdhAddEnglishCounterW)(PDH_HQUERY_T, LPCWSTR, DWORD_PTR, PDH_HCOUNTER_T *);
typedef PDH_STATUS_T (WINAPI *fn_PdhCollectQueryData)(PDH_HQUERY_T);
typedef PDH_STATUS_T (WINAPI *fn_PdhGetFormattedCounterArrayW)(PDH_HCOUNTER_T, DWORD, LPDWORD, LPDWORD, KvPdhFmtCounterValueItemW *);
typedef PDH_STATUS_T (WINAPI *fn_PdhCloseQuery)(PDH_HQUERY_T);

struct StatsWorker::WinPdhContext {
    QLibrary lib;
    bool initialized = false;
    bool initFailed = false;
    PDH_HQUERY_T query = nullptr;
    PDH_HCOUNTER_T gpuEngineCounter = nullptr;
    PDH_HCOUNTER_T gpuDedMemCounter = nullptr;
    PDH_HCOUNTER_T gpuLocalMemCounter = nullptr;
    PDH_HCOUNTER_T gpuSharedMemCounter = nullptr;
    PDH_HCOUNTER_T gpuAdapterDedMemCounter = nullptr;
    PDH_HCOUNTER_T gpuAdapterSharedMemCounter = nullptr;

    fn_PdhOpenQueryW PdhOpenQueryW = nullptr;
    fn_PdhAddEnglishCounterW PdhAddEnglishCounterW = nullptr;
    fn_PdhCollectQueryData PdhCollectQueryData = nullptr;
    fn_PdhGetFormattedCounterArrayW PdhGetFormattedCounterArrayW = nullptr;
    fn_PdhCloseQuery PdhCloseQuery = nullptr;

    ~WinPdhContext() {
        if (query && PdhCloseQuery) {
            PdhCloseQuery(query);
        }
        if (lib.isLoaded()) {
            lib.unload();
        }
    }

    bool ensureInitialized() {
        if (initialized) return true;
        if (initFailed) return false;

        lib.setFileName("pdh");
        if (!lib.load()) {
            initFailed = true;
            return false;
        }

        PdhOpenQueryW = (fn_PdhOpenQueryW)lib.resolve("PdhOpenQueryW");
        PdhAddEnglishCounterW = (fn_PdhAddEnglishCounterW)lib.resolve("PdhAddEnglishCounterW");
        PdhCollectQueryData = (fn_PdhCollectQueryData)lib.resolve("PdhCollectQueryData");
        PdhGetFormattedCounterArrayW = (fn_PdhGetFormattedCounterArrayW)lib.resolve("PdhGetFormattedCounterArrayW");
        PdhCloseQuery = (fn_PdhCloseQuery)lib.resolve("PdhCloseQuery");

        if (!PdhOpenQueryW || !PdhAddEnglishCounterW || !PdhCollectQueryData ||
            !PdhGetFormattedCounterArrayW || !PdhCloseQuery) {
            lib.unload();
            initFailed = true;
            return false;
        }

        if (PdhOpenQueryW(nullptr, 0, &query) != 0 || !query) {
            lib.unload();
            initFailed = true;
            return false;
        }

        PdhAddEnglishCounterW(query, L"\\GPU Engine(*)\\Utilization Percentage", 0, &gpuEngineCounter);
        PdhAddEnglishCounterW(query, L"\\GPU Process Memory(*)\\Dedicated Usage", 0, &gpuDedMemCounter);
        PdhAddEnglishCounterW(query, L"\\GPU Process Memory(*)\\Local Usage", 0, &gpuLocalMemCounter);
        PdhAddEnglishCounterW(query, L"\\GPU Process Memory(*)\\Shared Usage", 0, &gpuSharedMemCounter);
        PdhAddEnglishCounterW(query, L"\\GPU Adapter Memory(*)\\Dedicated Usage", 0, &gpuAdapterDedMemCounter);
        PdhAddEnglishCounterW(query, L"\\GPU Adapter Memory(*)\\Shared Usage", 0, &gpuAdapterSharedMemCounter);

        if (!gpuEngineCounter && !gpuDedMemCounter && !gpuLocalMemCounter && !gpuSharedMemCounter &&
            !gpuAdapterDedMemCounter && !gpuAdapterSharedMemCounter) {
            PdhCloseQuery(query);
            query = nullptr;
            lib.unload();
            initFailed = true;
            return false;
        }

        PdhCollectQueryData(query);
        initialized = true;
        return true;
    }

    bool queryProcessGpuAndVram(qint64 targetPid, double &gpuOut, double &totalGpuOut, double &vramOut, double &totalVramOut) {
        if (!ensureInitialized()) return false;
        if (PdhCollectQueryData(query) != 0) return false;

        QString pidPrefix = QString("pid_%1_").arg(targetPid);
        bool gotAny = false;

        if (gpuEngineCounter) {
            DWORD bufSize = 0;
            DWORD itemCount = 0;
            PDH_STATUS_T st = PdhGetFormattedCounterArrayW(gpuEngineCounter, KV_PDH_FMT_DOUBLE, &bufSize, &itemCount, nullptr);
            if ((st == KV_PDH_MORE_DATA || st == 0) && bufSize > 0) {
                QByteArray buf(static_cast<int>(bufSize), 0);
                auto *items = reinterpret_cast<KvPdhFmtCounterValueItemW *>(buf.data());
                if (PdhGetFormattedCounterArrayW(gpuEngineCounter, KV_PDH_FMT_DOUBLE, &bufSize, &itemCount, items) == 0) {
                    static const QRegularExpression pidPrefixRe(QStringLiteral("^pid_\\d+_"), QRegularExpression::CaseInsensitiveOption);
                    double sumGpu = 0.0;
                    QHash<QString, double> engineBucketSums;
                    for (DWORD i = 0; i < itemCount; ++i) {
                        if (items[i].szName && items[i].FmtValue.CStatus == 0) {
                            QString name = QString::fromWCharArray(items[i].szName);
                            const double val = items[i].FmtValue.doubleValue;
                            if (val > 0.0) {
                                QString bucket = name.toLower();
                                bucket.remove(pidPrefixRe);
                                engineBucketSums[bucket] += val;
                                gotAny = true;
                            }
                            if (name.contains(pidPrefix, Qt::CaseInsensitive)) {
                                sumGpu += val;
                                gotAny = true;
                            }
                        }
                    }
                    if (sumGpu > 100.0) sumGpu = 100.0;
                    gpuOut = sumGpu;

                    double maxBucket = 0.0;
                    for (auto it = engineBucketSums.constBegin(); it != engineBucketSums.constEnd(); ++it) {
                        if (it.value() > maxBucket) {
                            maxBucket = it.value();
                        }
                    }
                    if (maxBucket > 100.0) maxBucket = 100.0;
                    totalGpuOut = maxBucket;
                }
            }
        }

        auto sumMemCounter = [&](PDH_HCOUNTER_T counter, bool filterByPid) -> double {
            if (!counter) return 0.0;
            DWORD bufSize = 0;
            DWORD itemCount = 0;
            PDH_STATUS_T st = PdhGetFormattedCounterArrayW(counter, KV_PDH_FMT_LARGE, &bufSize, &itemCount, nullptr);
            if ((st == KV_PDH_MORE_DATA || st == 0) && bufSize > 0) {
                QByteArray buf(static_cast<int>(bufSize), 0);
                auto *items = reinterpret_cast<KvPdhFmtCounterValueItemW *>(buf.data());
                if (PdhGetFormattedCounterArrayW(counter, KV_PDH_FMT_LARGE, &bufSize, &itemCount, items) == 0) {
                    double bytesSum = 0.0;
                    for (DWORD i = 0; i < itemCount; ++i) {
                        if (items[i].szName && items[i].FmtValue.CStatus == 0) {
                            if (!filterByPid || QString::fromWCharArray(items[i].szName).contains(pidPrefix, Qt::CaseInsensitive)) {
                                bytesSum += static_cast<double>(items[i].FmtValue.largeValue);
                                gotAny = true;
                            }
                        }
                    }
                    return bytesSum / (1024.0 * 1024.0);
                }
            }
            return 0.0;
        };

        double dedMb = sumMemCounter(gpuDedMemCounter, true);
        if (dedMb <= 0.0) {
            dedMb = sumMemCounter(gpuLocalMemCounter, true);
        }
        if (dedMb <= 0.0) {
            dedMb = sumMemCounter(gpuSharedMemCounter, true);
        }
        if (dedMb > 0.0) {
            vramOut = dedMb;
        }

        double sysTotalMb = sumMemCounter(gpuAdapterDedMemCounter, false);
        if (sysTotalMb <= 0.0) {
            sysTotalMb = sumMemCounter(gpuDedMemCounter, false);
        }
        if (sysTotalMb <= 0.0) {
            sysTotalMb = sumMemCounter(gpuLocalMemCounter, false);
        }
        if (sysTotalMb <= 0.0) {
            sysTotalMb = sumMemCounter(gpuAdapterSharedMemCounter, false);
        }
        if (sysTotalMb <= 0.0) {
            sysTotalMb = sumMemCounter(gpuSharedMemCounter, false);
        }
        if (sysTotalMb > 0.0) {
            totalVramOut = sysTotalMb;
        }

        return gotAny;
    }
};
#endif

StatsWorker::StatsWorker(QObject *parent)
    : QObject(parent)
{
    m_netTimer.start();
    m_gpuTimer.start();
    m_sysGpuTimer.start();
    m_nvml = new NvmlContext();
#ifdef _WIN32
    m_winPdh = new WinPdhContext();
#endif
}

StatsWorker::~StatsWorker()
{
    delete m_nvml;
#ifdef _WIN32
    delete m_winPdh;
#endif

    qint64 selfPid = getpid();
    uid_t myUid = getuid();
    QString shmDir = "/dev/shm";
    if (!QDir(shmDir).exists() || !QFileInfo(shmDir).isWritable()) {
        shmDir = QDir::tempPath();
    }
    QString myNetFile = QString("%1/kvision-net-%2-%3").arg(shmDir).arg(myUid).arg(selfPid);
    QString myGpuFile = QString("%1/kvision-gpu-%2-%3").arg(shmDir).arg(myUid).arg(selfPid);
    QString myVramFile = QString("%1/kvision-vram-%2-%3").arg(shmDir).arg(myUid).arg(selfPid);
    QFile::remove(myNetFile);
    QFile::remove(myGpuFile);
    QFile::remove(myVramFile);
}

void StatsWorker::doWork()
{
    if (m_pidCacheTicks <= 0) {
        m_cachedPids = getProgramPids();
        m_pidCacheTicks = 5; // Refresh PID list every 5 seconds to reduce CPU/RAM overhead
    }
    m_pidCacheTicks--;

    QVector<qint64> pids = m_cachedPids;
    qint64 selfPid = getpid();

    bool active = m_uiActive.load(std::memory_order_relaxed);
    const QVector<qint64> targetPids = active ? pids : QVector<qint64>{selfPid};

    double cpu = 0.0;
    double totalCpu = 0.0;
    double ram = 0.0;
    double gpu = 0.0;
    double totalGpu = 0.0;
    double vram = 0.0;
    double totalVram = 0.0;
    double vramCapacity = 0.0;
    double net = 0.0;

    calculateCpuAndRam(pids, cpu, totalCpu, ram);
    calculateGpuAndVram(targetPids, gpu, totalGpu, vram, totalVram, vramCapacity);
    calculateNetUsage(targetPids, net);

    m_lastCpu = cpu;
    m_lastTotalCpu = totalCpu;
    m_lastGpu = gpu;
    m_lastTotalGpu = totalGpu;
    m_lastRam = ram;
    m_lastVram = vram;
    m_lastTotalVram = totalVram;
    m_lastVramCapacity = vramCapacity;
    m_lastNet = net;

    if (active) {
        emit workDone(cpu, totalCpu, gpu, totalGpu, ram, vram, totalVram, vramCapacity, net);
    }
}

void StatsWorker::emitLatest()
{
    emit workDone(m_lastCpu, m_lastTotalCpu, m_lastGpu, m_lastTotalGpu, m_lastRam, m_lastVram, m_lastTotalVram, m_lastVramCapacity, m_lastNet);
}

SystemStats::SystemStats(QObject *parent)
    : QObject(parent)
{
    m_worker = new StatsWorker();
    m_workerThread = new QThread(this);
    m_worker->moveToThread(m_workerThread);

    connect(m_workerThread, &QThread::finished, m_worker, &QObject::deleteLater);

    m_timer = new QTimer(this);
    connect(m_timer, &QTimer::timeout, m_worker, &StatsWorker::doWork);
    connect(m_worker, &StatsWorker::workDone, this, &SystemStats::onWorkDone);

    m_workerThread->start();
    m_timer->start(10000); // Idle 10s interval until stats UI becomes active
    QMetaObject::invokeMethod(m_worker, "doWork", Qt::QueuedConnection);
}

SystemStats::~SystemStats()
{
    m_timer->stop();
    m_workerThread->quit();
    m_workerThread->wait();
}

void SystemStats::onWorkDone(double cpu, double totalCpu, double gpu, double totalGpu, double ram, double vram, double totalVram, double vramCapacity, double net)
{
    m_cpuUsage = cpu;
    m_totalCpuUsage = totalCpu;
    m_gpuUsage = gpu;
    m_totalGpuUsage = totalGpu;
    m_ramUsage = ram;
    m_vramUsage = vram;
    m_totalVramUsage = totalVram;
    m_vramCapacity = vramCapacity;
    m_netUsage = net;
    emit statsChanged();
}

qint64 SystemStats::readSystemUptimeSeconds()
{
#ifdef _WIN32
    return static_cast<qint64>(GetTickCount64() / 1000ULL);
#else
#ifdef CLOCK_BOOTTIME
    struct timespec ts {};
    if (clock_gettime(CLOCK_BOOTTIME, &ts) == 0 && ts.tv_sec >= 0) {
        return static_cast<qint64>(ts.tv_sec);
    }
#endif
    QFile uptimeFile(QStringLiteral("/proc/uptime"));
    if (uptimeFile.open(QIODevice::ReadOnly)) {
        const QByteArray raw = uptimeFile.read(64);
        uptimeFile.close();
        const QList<QByteArray> parts = raw.trimmed().split(' ');
        if (!parts.isEmpty()) {
            bool ok = false;
            const double secs = parts.first().toDouble(&ok);
            if (ok && secs >= 0.0) {
                return static_cast<qint64>(secs);
            }
        }
    }
    return 0;
#endif
}

qint64 SystemStats::systemUptimeSeconds() const
{
    return readSystemUptimeSeconds();
}

bool SystemStats::active() const
{
    return m_active;
}

void SystemStats::setActive(bool active)
{
    if (m_active == active) return;
    m_active = active;
    m_worker->setUiActive(active);
    m_timer->setInterval(active ? 1000 : 10000);

    if (m_active) {
        QMetaObject::invokeMethod(m_worker, "emitLatest", Qt::QueuedConnection);
        QMetaObject::invokeMethod(m_worker, "doWork", Qt::QueuedConnection);
    } else {
        m_cpuUsage = 0.0;
        m_totalCpuUsage = 0.0;
        m_gpuUsage = 0.0;
        m_totalGpuUsage = 0.0;
        m_ramUsage = 0.0;
        m_vramUsage = 0.0;
        m_totalVramUsage = 0.0;
        m_vramCapacity = 0.0;
        m_netUsage = 0.0;
        emit statsChanged();
    }
    emit activeChanged();
}

QVector<qint64> StatsWorker::getProgramPids()
{
    QVector<qint64> pids;
    qint64 selfPid = getpid();
    pids.append(selfPid);

#ifdef _WIN32
    wchar_t selfPathBuf[MAX_PATH] = {0};
    GetModuleFileNameW(nullptr, selfPathBuf, MAX_PATH);
    QString selfExeName = QFileInfo(QString::fromWCharArray(selfPathBuf)).fileName().toLower();

    struct WinProcInfo {
        qint64 pid;
        qint64 ppid;
        QString exeName;
    };
    QVector<WinProcInfo> allProcs;

    HANDLE snap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
    if (snap != INVALID_HANDLE_VALUE) {
        PROCESSENTRY32W pe;
        pe.dwSize = sizeof(pe);
        if (Process32FirstW(snap, &pe)) {
            do {
                qint64 pid = static_cast<qint64>(pe.th32ProcessID);
                if (pid <= 0 || pid == selfPid) continue;
                WinProcInfo info;
                info.pid = pid;
                info.ppid = static_cast<qint64>(pe.th32ParentProcessID);
                info.exeName = QString::fromWCharArray(pe.szExeFile).toLower();
                allProcs.append(info);
            } while (Process32NextW(snap, &pe));
        }
        CloseHandle(snap);
    }

    // Pass 1: Find all direct KVision instances
    for (const WinProcInfo &info : allProcs) {
        bool matches = false;
        if (!selfExeName.isEmpty() && info.exeName == selfExeName) {
            matches = true;
        } else if (info.exeName == "kvision.exe" || info.exeName == "cctv-viewer2.exe" || info.exeName == "cctv-viewer.exe") {
            matches = true;
        }
        if (matches && !pids.contains(info.pid)) {
            pids.append(info.pid);
        }
    }

    // Pass 2: Iteratively add all child processes of any PID in our list
    bool addedAny = true;
    while (addedAny) {
        addedAny = false;
        for (const WinProcInfo &info : allProcs) {
            if (!pids.contains(info.pid) && pids.contains(info.ppid)) {
                pids.append(info.pid);
                addedAny = true;
            }
        }
    }

    return pids;
#else
    uid_t myUid = getuid();
    QString selfExe = QFile::symLinkTarget(QString("/proc/%1/exe").arg(selfPid));

    struct ProcessInfo {
        qint64 pid;
        qint64 ppid;
        uid_t uid;
        QString name;
        QString exePath;
    };
    QVector<ProcessInfo> allProcs;

    QDir procDir("/proc");
    QStringList entries = procDir.entryList(QDir::Dirs | QDir::NoDotAndDotDot);
    for (const QString &entry : entries) {
        bool ok = false;
        qint64 pid = entry.toLongLong(&ok);
        if (!ok || pid == selfPid) continue;

        ProcessInfo info;
        info.pid = pid;
        info.ppid = -1;
        info.uid = -1;

        QFile statusFile(QString("/proc/%1/status").arg(pid));
        if (statusFile.open(QIODevice::ReadOnly)) {
            QString content = QString::fromUtf8(statusFile.readAll());
            statusFile.close();
            QStringList lines = content.split('\n');
            for (const QString &line : lines) {
                if (line.startsWith("Uid:")) {
                    int colonIdx = line.indexOf(':');
                    if (colonIdx != -1) {
                        QString valStr = line.mid(colonIdx + 1).trimmed();
                        int firstWsIdx = -1;
                        for (int i = 0; i < valStr.length(); ++i) {
                            if (valStr[i].isSpace()) {
                                firstWsIdx = i;
                                break;
                            }
                        }
                        if (firstWsIdx != -1) {
                            valStr = valStr.left(firstWsIdx);
                        }
                        info.uid = valStr.toUInt();
                    }
                } else if (line.startsWith("PPid:")) {
                    int colonIdx = line.indexOf(':');
                    if (colonIdx != -1) {
                        QString valStr = line.mid(colonIdx + 1).trimmed();
                        int firstWsIdx = -1;
                        for (int i = 0; i < valStr.length(); ++i) {
                            if (valStr[i].isSpace()) {
                                firstWsIdx = i;
                                break;
                            }
                        }
                        if (firstWsIdx != -1) {
                            valStr = valStr.left(firstWsIdx);
                        }
                        info.ppid = valStr.toLongLong();
                    }
                }
            }
        }

        if (info.uid != myUid) continue;

        // check executable name via symlink first
        QString exePath = QFile::symLinkTarget(QString("/proc/%1/exe").arg(pid));
        info.exePath = exePath;
        info.name = QFileInfo(exePath).fileName();

        // fallback to cmdline
        if (info.name.isEmpty()) {
            QFile cmdFile(QString("/proc/%1/cmdline").arg(pid));
            if (cmdFile.open(QIODevice::ReadOnly)) {
                QByteArray cmdline = cmdFile.readAll();
                cmdFile.close();
                if (cmdline.contains("kvision") || cmdline.contains("cctv-viewer2") || cmdline.contains("cctv-viewer")) {
                    info.name = "kvision";
                }
            }
        }

        allProcs.append(info);
    }

    // Pass 1: Find all direct cctv-viewer processes or same executable instances
    for (const ProcessInfo &info : allProcs) {
        bool matches = false;
        if (!selfExe.isEmpty() && !info.exePath.isEmpty() && info.exePath == selfExe) {
            matches = true;
        } else if (info.name == "kvision" || info.name == "cctv-viewer2" || info.name == "cctv-viewer") {
            matches = true;
        }

        if (matches) {
            if (!pids.contains(info.pid)) {
                pids.append(info.pid);
            }
        }
    }

    // Pass 2: Iteratively add all child processes of any PID currently in our pids list
    bool addedAny = true;
    while (addedAny) {
        addedAny = false;
        for (const ProcessInfo &info : allProcs) {
            if (!pids.contains(info.pid) && pids.contains(info.ppid)) {
                pids.append(info.pid);
                addedAny = true;
            }
        }
    }

    return pids;
#endif
}

void StatsWorker::calculateCpuAndRam(const QVector<qint64> &pids, double &cpu, double &totalCpu, double &ram)
{
    qint64 totalCpuTime = 0;
    qint64 totalIdleTime = 0;
    qint64 processCpuTimeSum = 0;
    double ramUsageSum = 0.0;
    QHash<qint64, qint64> currentProcessCpuTimes;

#ifdef _WIN32
    auto fileTimeToInt64 = [](const FILETIME &ft) -> qint64 {
        ULARGE_INTEGER uli;
        uli.LowPart = ft.dwLowDateTime;
        uli.HighPart = ft.dwHighDateTime;
        return static_cast<qint64>(uli.QuadPart);
    };

    FILETIME idleTime = {0, 0};
    FILETIME kernelTime = {0, 0};
    FILETIME userTime = {0, 0};
    if (GetSystemTimes(&idleTime, &kernelTime, &userTime)) {
        // On Windows, kernelTime already includes idleTime, so kernelTime + userTime = total CPU capacity across all cores
        totalCpuTime = fileTimeToInt64(kernelTime) + fileTimeToInt64(userTime);
        totalIdleTime = fileTimeToInt64(idleTime);
    }

    for (qint64 pid : pids) {
        HANDLE hProc = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION | PROCESS_VM_READ, FALSE, static_cast<DWORD>(pid));
        if (!hProc) {
            hProc = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, static_cast<DWORD>(pid));
        }
        if (hProc) {
            FILETIME creationTime = {0, 0};
            FILETIME exitTime = {0, 0};
            FILETIME procKernelTime = {0, 0};
            FILETIME procUserTime = {0, 0};
            if (GetProcessTimes(hProc, &creationTime, &exitTime, &procKernelTime, &procUserTime)) {
                qint64 procTime = fileTimeToInt64(procKernelTime) + fileTimeToInt64(procUserTime);
                currentProcessCpuTimes[pid] = procTime;
                if (m_prevProcessCpuTimes.contains(pid)) {
                    qint64 delta = procTime - m_prevProcessCpuTimes[pid];
                    if (delta > 0) {
                        processCpuTimeSum += delta;
                    }
                }
            }

            PROCESS_MEMORY_COUNTERS pmc;
            std::memset(&pmc, 0, sizeof(pmc));
            pmc.cb = sizeof(pmc);
            if (K32GetProcessMemoryInfo(hProc, &pmc, sizeof(pmc))) {
                ramUsageSum += static_cast<double>(pmc.WorkingSetSize) / (1024.0 * 1024.0);
            }

            CloseHandle(hProc);
        }
    }
#else
    // 1. Read total system CPU time
    QFile statFile("/proc/stat");
    if (statFile.open(QIODevice::ReadOnly)) {
        QTextStream stream(&statFile);
        QString line = stream.readLine();
        statFile.close();
        if (line.startsWith("cpu ")) {
            QString valStr = line.mid(4).trimmed();
            QStringList parts = valStr.split(QChar(' '), Qt::SkipEmptyParts);
            for (int i = 0; i < parts.size() && i < 8; ++i) { // sum user to dirty/steal
                totalCpuTime += parts[i].toLongLong();
            }
            if (parts.size() > 3) {
                totalIdleTime += parts[3].toLongLong(); // idle
            }
            if (parts.size() > 4) {
                totalIdleTime += parts[4].toLongLong(); // iowait
            }
        }
    }

    // 2. Read process CPU times and RSS
    for (qint64 pid : pids) {
        // Read /proc/<pid>/stat
        QFile pStatFile(QString("/proc/%1/stat").arg(pid));
        if (pStatFile.open(QIODevice::ReadOnly)) {
            QTextStream stream(&pStatFile);
            QString content = stream.readAll();
            pStatFile.close();

            QStringList parts = content.split(' ');
            if (parts.size() > 17) {
                // utime=14, stime=15, cutime=16, cstime=17 (0-based: 13, 14, 15, 16)
                qint64 utime = parts[13].toLongLong();
                qint64 stime = parts[14].toLongLong();
                qint64 cutime = parts[15].toLongLong();
                qint64 cstime = parts[16].toLongLong();
                qint64 procTime = utime + stime + cutime + cstime;
                currentProcessCpuTimes[pid] = procTime;

                if (m_prevProcessCpuTimes.contains(pid)) {
                    processCpuTimeSum += (procTime - m_prevProcessCpuTimes[pid]);
                }
            }
        }

        // Read /proc/<pid>/status for RAM (VmRSS)
        QFile pStatusFile(QString("/proc/%1/status").arg(pid));
        if (pStatusFile.open(QIODevice::ReadOnly)) {
            QString content = QString::fromUtf8(pStatusFile.readAll());
            pStatusFile.close();
            QStringList lines = content.split('\n');
            for (const QString &line : lines) {
                if (line.startsWith("VmRSS:")) {
                    int colonIdx = line.indexOf(':');
                    if (colonIdx != -1) {
                        QString valStr = line.mid(colonIdx + 1).trimmed();
                        int spaceIdx = valStr.indexOf(' ');
                        if (spaceIdx != -1) {
                            valStr = valStr.left(spaceIdx);
                        }
                        ramUsageSum += valStr.toDouble() / 1024.0; // convert kB to MB
                    }
                }
            }
        }
    }
#endif

    // Calculate CPU % (KVision and global system)
    if (m_prevTotalCpuTime > 0 && totalCpuTime > m_prevTotalCpuTime) {
        qint64 sysDelta = totalCpuTime - m_prevTotalCpuTime;
        cpu = (static_cast<double>(processCpuTimeSum) / sysDelta) * 100.0;
        if (cpu < 0.0) cpu = 0.0;
        if (cpu > 100.0) cpu = 100.0;

        qint64 idleDelta = totalIdleTime - m_prevIdleCpuTime;
        if (idleDelta < 0) idleDelta = 0;
        totalCpu = (static_cast<double>(sysDelta - idleDelta) / sysDelta) * 100.0;
        if (totalCpu < 0.0) totalCpu = 0.0;
        if (totalCpu > 100.0) totalCpu = 100.0;
        if (totalCpu < cpu) totalCpu = cpu;
    } else {
        cpu = 0.0;
        totalCpu = 0.0;
    }

    m_prevTotalCpuTime = totalCpuTime;
    m_prevIdleCpuTime = totalIdleTime;
    m_prevProcessCpuTimes = currentProcessCpuTimes;
    ram = ramUsageSum;
}

#ifndef _WIN32
static double parseDrmMemMb(const QString &valueWithUnit)
{
    QString valStr = valueWithUnit.trimmed();
    QString unit;
    int spaceIdx = -1;
    for (int i = 0; i < valStr.length(); ++i) {
        if (valStr[i].isSpace()) {
            spaceIdx = i;
            break;
        }
    }
    if (spaceIdx != -1) {
        unit = valStr.mid(spaceIdx + 1).trimmed().toLower();
        valStr = valStr.left(spaceIdx);
    }
    bool ok = false;
    double val = valStr.toDouble(&ok);
    if (!ok) return 0.0;
    if (unit == "b") {
        val /= (1024.0 * 1024.0);
    } else if (unit == "kib" || unit == "kb" || unit == "k" || unit.isEmpty()) {
        val /= 1024.0;
    } else if (unit == "mib" || unit == "mb" || unit == "m") {
        // already in MiB/MB
    } else if (unit == "gib" || unit == "gb" || unit == "g") {
        val *= 1024.0;
    }
    return val;
}

static qint64 parseDrmDurationNs(const QString &valueWithUnit)
{
    QString valStr = valueWithUnit.trimmed();
    QString unit;
    int spaceIdx = -1;
    for (int i = 0; i < valStr.length(); ++i) {
        if (valStr[i].isSpace()) {
            spaceIdx = i;
            break;
        }
    }
    if (spaceIdx != -1) {
        unit = valStr.mid(spaceIdx + 1).trimmed().toLower();
        valStr = valStr.left(spaceIdx);
    }
    bool ok = false;
    qint64 val = valStr.toLongLong(&ok);
    if (!ok) return 0;
    if (unit == "s") {
        return val * 1000000000LL;
    } else if (unit == "ms") {
        return val * 1000000LL;
    } else if (unit == "us") {
        return val * 1000LL;
    }
    return val; // ns or unitless
}

static bool isIndexedRegion(const QString &region, const char *base)
{
    const QLatin1String baseStr(base);
    if (!region.startsWith(baseStr)) return false;
    for (int i = baseStr.size(); i < region.size(); ++i) {
        const QChar ch = region[i];
        if (ch < QLatin1Char('0') || ch > QLatin1Char('9')) {
            return false;
        }
    }
    return true;
}

static void scanPidDrmFdInfo(qint64 pid,
                             QSet<QString> &seenClients,
                             double &memMbOut,
                             bool trackEngines,
                             QHash<QString, qint64> *nextEngineTimes,
                             QHash<QString, StatsWorker::DrmCycleSample> *nextCycleStats,
                             const QHash<QString, qint64> *prevEngineTimes,
                             const QHash<QString, StatsWorker::DrmCycleSample> *prevCycleStats,
                             qint64 &engineDeltaNsOut,
                             double &cycleUtilPctOut)
{
    const QString fdDirPath = QString("/proc/%1/fd").arg(pid);
    QDir fdDir(fdDirPath);
    if (!fdDir.exists()) return;

    const QString fdInfoDirPath = QString("/proc/%1/fdinfo").arg(pid);
    const QStringList fdNames = fdDir.entryList(QDir::Files | QDir::System | QDir::NoDotAndDotDot);
    for (const QString &fdName : fdNames) {
        const QString target = QFile::symLinkTarget(fdDirPath + "/" + fdName);
        if (!target.startsWith(QLatin1String("/dev/dri/"))) continue;

        QFile f(fdInfoDirPath + "/" + fdName);
        if (!f.open(QIODevice::ReadOnly)) continue;

        QString driver;
        QString clientId;
        double vramMem = 0.0;
        double vramRes = 0.0;
        double vramTot = 0.0;
        double sharedRes = 0.0;
        double sharedMem = 0.0;
        double sharedTot = 0.0;

        qint64 fdEngineTimeNs = 0;
        QHash<QString, int> engineCapacities;
        QHash<QString, qint64> fdCycles;
        QHash<QString, qint64> fdTotalCycles;

        const QByteArray content = f.readAll();
        f.close();
        const QList<QByteArray> rawLines = content.split('\n');
        for (const QByteArray &rawLine : rawLines) {
            const QString line = QString::fromUtf8(rawLine).trimmed();
            const int colonIdx = line.indexOf(':');
            if (colonIdx == -1) continue;

            const QString key = line.left(colonIdx).trimmed().toLower();
            const QString val = line.mid(colonIdx + 1).trimmed();

            if (key == QLatin1String("drm-driver")) {
                driver = val;
            } else if (key == QLatin1String("drm-client-id")) {
                clientId = val;
            } else if (key.startsWith(QLatin1String("drm-memory-"))) {
                const QString region = key.mid(11);
                if (isIndexedRegion(region, "vram") || isIndexedRegion(region, "local")) {
                    vramMem += parseDrmMemMb(val);
                } else if (isIndexedRegion(region, "system") || isIndexedRegion(region, "gtt")) {
                    sharedMem += parseDrmMemMb(val);
                }
            } else if (key.startsWith(QLatin1String("drm-resident-"))) {
                const QString region = key.mid(13);
                if (isIndexedRegion(region, "vram") || isIndexedRegion(region, "local")) {
                    vramRes += parseDrmMemMb(val);
                } else if (isIndexedRegion(region, "system") || isIndexedRegion(region, "gtt")) {
                    sharedRes += parseDrmMemMb(val);
                }
            } else if (key.startsWith(QLatin1String("drm-total-")) && !key.startsWith(QLatin1String("drm-total-cycles-"))) {
                const QString region = key.mid(10);
                if (isIndexedRegion(region, "vram") || isIndexedRegion(region, "local")) {
                    vramTot += parseDrmMemMb(val);
                } else if (isIndexedRegion(region, "system") || isIndexedRegion(region, "gtt")) {
                    sharedTot += parseDrmMemMb(val);
                }
            } else if (trackEngines) {
                if (key.startsWith(QLatin1String("drm-engine-capacity-"))) {
                    const QString cls = key.mid(20);
                    bool ok = false;
                    const int cap = val.toInt(&ok);
                    if (ok && cap > 0) {
                        engineCapacities[cls] = cap;
                    }
                } else if (key.startsWith(QLatin1String("drm-engine-"))) {
                    fdEngineTimeNs += parseDrmDurationNs(val);
                } else if (key.startsWith(QLatin1String("drm-total-cycles-"))) {
                    const QString cls = key.mid(17);
                    bool ok = false;
                    const qint64 cyc = val.toLongLong(&ok);
                    if (ok) {
                        fdTotalCycles[cls] = cyc;
                    }
                } else if (key.startsWith(QLatin1String("drm-cycles-"))) {
                    const QString cls = key.mid(11);
                    bool ok = false;
                    const qint64 cyc = val.toLongLong(&ok);
                    if (ok) {
                        fdCycles[cls] = cyc;
                    }
                }
            }
        }

        if (driver.isEmpty()) continue;

        const QString clientKey = clientId.isEmpty()
                                      ? QString("%1:%2:%3").arg(driver).arg(pid).arg(fdName)
                                      : QString("%1:%2").arg(driver, clientId);
        if (seenClients.contains(clientKey)) continue;
        seenClients.insert(clientKey);

        const double discreteMb = (vramMem > 0.0) ? vramMem : (vramRes > 0.0 ? vramRes : vramTot);
        const double sharedMb = (sharedRes > 0.0) ? sharedRes : (sharedMem > 0.0 ? sharedMem : sharedTot);
        memMbOut += (discreteMb > 0.0) ? discreteMb : sharedMb;

        if (trackEngines) {
            if (nextEngineTimes) {
                (*nextEngineTimes)[clientKey] = fdEngineTimeNs;
            }
            if (prevEngineTimes && prevEngineTimes->contains(clientKey)) {
                const qint64 delta = fdEngineTimeNs - prevEngineTimes->value(clientKey);
                if (delta > 0) {
                    engineDeltaNsOut += delta;
                }
            }

            for (auto it = fdCycles.constBegin(); it != fdCycles.constEnd(); ++it) {
                const QString &cls = it.key();
                if (!fdTotalCycles.contains(cls)) continue;
                const QString cycKey = clientKey + ":" + cls;
                const StatsWorker::DrmCycleSample cur{it.value(), fdTotalCycles.value(cls)};
                if (nextCycleStats) {
                    (*nextCycleStats)[cycKey] = cur;
                }
                if (prevCycleStats && prevCycleStats->contains(cycKey)) {
                    const StatsWorker::DrmCycleSample prev = prevCycleStats->value(cycKey);
                    const qint64 dCyc = cur.cycles - prev.cycles;
                    const qint64 dTot = cur.totalCycles - prev.totalCycles;
                    if (dCyc > 0 && dTot > 0) {
                        const double cap = static_cast<double>(qMax(1, engineCapacities.value(cls, 1)));
                        cycleUtilPctOut += (static_cast<double>(dCyc) / (static_cast<double>(dTot) * cap)) * 100.0;
                    }
                }
            }
        }
    }
}
#endif

void StatsWorker::calculateGpuAndVram(const QVector<qint64> &pids, double &gpu, double &totalGpu, double &vram, double &totalVram, double &vramCapacity)
{
    gpu = 0.0;
    totalGpu = 0.0;
    vram = 0.0;
    totalVram = 0.0;
    vramCapacity = 0.0;

    qint64 selfPid = getpid();
    uid_t myUid = getuid();
    QString shmDir = "/dev/shm";
    if (!QDir(shmDir).exists() || !QFileInfo(shmDir).isWritable()) {
        shmDir = QDir::tempPath();
    }

    // Step A: Calculate OWN GPU and VRAM plus system-wide GPU and VRAM
    double ownGpu = 0.0;
    double sysTotalGpu = 0.0;
    double ownVram = 0.0;
    double sysTotalVram = 0.0;
    double vramCap = 0.0;
    bool processUtilApiSupported = false;
    bool hasSelfDrmClients = false;

    // 1. Try Nvidia NVML first for selfPid and total memory/utilization info
    if (m_nvml && m_nvml->ensureInitialized()) {
        unsigned int devCount = 0;
        if (m_nvml->nvmlDeviceGetCount(&devCount) == NVML_SUCCESS && devCount > 0) {
            double vramSum = 0.0;
            double gpuSum = 0.0;
            bool processGpuSuccess = false;

            for (unsigned int i = 0; i < devCount; ++i) {
                nvmlDevice_t device = nullptr;
                if (m_nvml->nvmlDeviceGetHandleByIndex(i, &device) != NVML_SUCCESS) continue;

                // Total device GPU utilization
                if (m_nvml->nvmlDeviceGetUtilizationRates) {
                    nvmlUtilization_t utilization;
                    std::memset(&utilization, 0, sizeof(utilization));
                    if (m_nvml->nvmlDeviceGetUtilizationRates(device, &utilization) == NVML_SUCCESS) {
                        if (static_cast<double>(utilization.gpu) > sysTotalGpu) {
                            sysTotalGpu = static_cast<double>(utilization.gpu);
                        }
                    }
                }

                // Total device VRAM (used / capacity)
                if (m_nvml->nvmlDeviceGetMemoryInfo) {
                    nvmlMemory_t memInfo;
                    std::memset(&memInfo, 0, sizeof(memInfo));
                    if (m_nvml->nvmlDeviceGetMemoryInfo(device, &memInfo) == NVML_SUCCESS) {
                        sysTotalVram += static_cast<double>(memInfo.used) / (1024.0 * 1024.0);
                        vramCap += static_cast<double>(memInfo.total) / (1024.0 * 1024.0);
                    }
                }

                // Sum process memory (VRAM)
                unsigned int procCount = 128;
                nvmlProcessInfo_t procInfos[128];
                
                // Graphics processes
                if (m_nvml->nvmlDeviceGetGraphicsRunningProcesses(device, &procCount, procInfos) == NVML_SUCCESS) {
                    for (unsigned int p = 0; p < procCount; ++p) {
                        if (procInfos[p].pid == static_cast<unsigned int>(selfPid) &&
                            procInfos[p].usedGpuMemory != ~0ULL &&
                            procInfos[p].usedGpuMemory < (1ULL << 44)) {
                            vramSum += procInfos[p].usedGpuMemory / (1024.0 * 1024.0); // B to MiB
                        }
                    }
                }
                
                // Compute processes
                procCount = 128;
                if (m_nvml->nvmlDeviceGetComputeRunningProcesses(device, &procCount, procInfos) == NVML_SUCCESS) {
                    for (unsigned int p = 0; p < procCount; ++p) {
                        if (procInfos[p].pid == static_cast<unsigned int>(selfPid) &&
                            procInfos[p].usedGpuMemory != ~0ULL &&
                            procInfos[p].usedGpuMemory < (1ULL << 44)) {
                            vramSum += procInfos[p].usedGpuMemory / (1024.0 * 1024.0); // B to MiB
                        }
                    }
                }

                // Process specific GPU utilization
                if (m_nvml->nvmlDeviceGetProcessUtilization) {
                    unsigned int sampleCount = 128;
                    nvmlProcessUtilizationSample_t samples[128];
                    nvmlReturn_t ret = m_nvml->nvmlDeviceGetProcessUtilization(device, samples, &sampleCount, 0);
                    if (ret == NVML_SUCCESS || ret == NVML_ERROR_NOT_FOUND) {
                        processUtilApiSupported = true;
                    }
                    if (ret == NVML_SUCCESS) {
                        double devGpuSum = 0.0;
                        int selfSamplesCount = 0;
                        for (unsigned int s = 0; s < sampleCount; ++s) {
                            if (samples[s].pid == static_cast<unsigned int>(selfPid)) {
                                devGpuSum += samples[s].smUtil + samples[s].decUtil + samples[s].encUtil; // Combined GPU % (SM + Decoder + Encoder)
                                selfSamplesCount++;
                                processGpuSuccess = true;
                            }
                        }
                        if (selfSamplesCount > 0) {
                            gpuSum += (devGpuSum / selfSamplesCount);
                        }
                    }
                }
            }

            ownVram = vramSum;

            if (processGpuSuccess) {
                ownGpu = gpuSum;
                if (ownGpu > 100.0) ownGpu = 100.0;
            }
        }
    }

#ifdef _WIN32
    // 2. Try Windows PDH (GPU Engine & GPU Process/Adapter Memory) for NVIDIA, AMD, and Intel on Windows
    if ((ownGpu <= 0.0 || sysTotalGpu <= 0.0 || ownVram <= 0.0 || sysTotalVram <= 0.0) && m_winPdh) {
        double pdhGpu = 0.0;
        double pdhTotalGpu = 0.0;
        double pdhVram = 0.0;
        double pdhTotalVram = 0.0;
        if (m_winPdh->queryProcessGpuAndVram(selfPid, pdhGpu, pdhTotalGpu, pdhVram, pdhTotalVram)) {
            if (ownGpu <= 0.0 && pdhGpu > 0.0) {
                ownGpu = pdhGpu;
            }
            if (sysTotalGpu <= 0.0 && pdhTotalGpu > 0.0) {
                sysTotalGpu = pdhTotalGpu;
            }
            if (ownVram <= 0.0 && pdhVram > 0.0) {
                ownVram = pdhVram;
            }
            if (sysTotalVram <= 0.0 && pdhTotalVram > 0.0) {
                sysTotalVram = pdhTotalVram;
            }
        }
    }
#else
    // 2. Try DRM Client Stats (for AMD, Intel i915/xe, and fallback Nvidia) for selfPid
    if (ownGpu <= 0.0 || ownVram <= 0.0) {
        double drmVramSum = 0.0;
        qint64 totalEngineDeltaNs = 0;
        double cycleUtilPct = 0.0;
        QSet<QString> selfSeenClients;
        QHash<QString, qint64> nextDrmEngineTimes;
        QHash<QString, DrmCycleSample> nextDrmCycleStats;

        scanPidDrmFdInfo(selfPid,
                         selfSeenClients,
                         drmVramSum,
                         true,
                         &nextDrmEngineTimes,
                         &nextDrmCycleStats,
                         &m_prevDrmEngineTimes,
                         &m_prevDrmCycleStats,
                         totalEngineDeltaNs,
                         cycleUtilPct);

        qint64 elapsedMs = m_gpuTimer.restart();
        if (elapsedMs <= 0) elapsedMs = 1000;

        m_prevDrmEngineTimes = nextDrmEngineTimes;
        m_prevDrmCycleStats = nextDrmCycleStats;

        if (!selfSeenClients.isEmpty()) {
            hasSelfDrmClients = true;
            if (ownVram <= 0.0) {
                ownVram = drmVramSum;
            }

            if (ownGpu <= 0.0) {
                double drmGpu = 0.0;
                if (totalEngineDeltaNs > 0) {
                    drmGpu = (static_cast<double>(totalEngineDeltaNs) / (elapsedMs * 1000000.0)) * 100.0;
                } else if (cycleUtilPct > 0.0) {
                    drmGpu = cycleUtilPct;
                }
                if (drmGpu > 100.0) drmGpu = 100.0;
                ownGpu = drmGpu;
            }
        }
    }
#endif

    // 3. Fallback to system-wide NVML only when per-process utilization API is unavailable
    if (ownGpu <= 0.0 && !processUtilApiSupported && sysTotalGpu > 0.0) {
        ownGpu = sysTotalGpu;
    }

#ifndef _WIN32
    // 4. Try AMD/Intel System-wide sysfs fallback (GPU busy + total VRAM used/capacity)
    if (sysTotalGpu <= 0.0 || sysTotalVram <= 0.0) {
        QDir drmDir("/sys/class/drm");
        const QStringList cards = drmDir.entryList(QStringList() << "card*", QDir::Dirs | QDir::NoDotAndDotDot);
        auto readSysfsBytesMb = [](const QString &path) -> double {
            QFile f(path);
            if (!f.exists() || !f.open(QIODevice::ReadOnly)) return 0.0;
            bool ok = false;
            const double val = QString::fromLatin1(f.readAll()).trimmed().toDouble(&ok);
            f.close();
            return (ok && val > 0.0) ? (val / (1024.0 * 1024.0)) : 0.0;
        };
        double sysfsUsedSum = 0.0;
        double sysfsCapSum = 0.0;
        double sysfsMaxGpu = 0.0;
        for (const QString &card : cards) {
            if (card.contains('-')) continue;
            const QString devPath = drmDir.absoluteFilePath(card + "/device");
            if (sysTotalGpu <= 0.0) {
                QFile amdGpuBusy(devPath + "/gpu_busy_percent");
                if (amdGpuBusy.exists() && amdGpuBusy.open(QIODevice::ReadOnly)) {
                    QTextStream stream(&amdGpuBusy);
                    const double busy = stream.readAll().trimmed().toDouble();
                    amdGpuBusy.close();
                    if (busy > sysfsMaxGpu) {
                        sysfsMaxGpu = busy;
                    }
                }
            }
            if (sysTotalVram <= 0.0) {
                double usedMb = readSysfsBytesMb(devPath + "/mem_info_vram_used");
                double capMb = readSysfsBytesMb(devPath + "/mem_info_vram_total");
                if (usedMb <= 0.0 && capMb <= 0.0) {
                    usedMb = readSysfsBytesMb(devPath + "/lmem_used");
                    capMb = readSysfsBytesMb(devPath + "/lmem_total");
                }
                if (usedMb <= 0.0 && capMb <= 0.0) {
                    usedMb = readSysfsBytesMb(devPath + "/mem_info_gtt_used");
                    capMb = readSysfsBytesMb(devPath + "/mem_info_gtt_total");
                }
                sysfsUsedSum += usedMb;
                sysfsCapSum += capMb;
            }
        }
        if (sysTotalGpu <= 0.0 && sysfsMaxGpu > 0.0) {
            sysTotalGpu = sysfsMaxGpu;
            if (ownGpu <= 0.0 && !hasSelfDrmClients) {
                ownGpu = sysTotalGpu;
            }
        }
        if (sysTotalVram <= 0.0 && sysfsUsedSum > 0.0) {
            sysTotalVram = sysfsUsedSum;
        }
        if (vramCap <= 0.0 && sysfsCapSum > 0.0) {
            vramCap = sysfsCapSum;
        }
    }

    // 4b. System-wide iGPU DRM memory & utilization fallback across current user's DRM clients
    if ((sysTotalVram <= 0.0 || sysTotalGpu <= 0.0) && m_uiActive.load(std::memory_order_relaxed)) {
        if (m_drmPidCacheTicks <= 0) {
            QVector<qint64> drmPids;
            QDir procDir("/proc");
            const QStringList entries = procDir.entryList(QDir::Dirs | QDir::NoDotAndDotDot);
            for (const QString &entry : entries) {
                bool ok = false;
                const qint64 pid = entry.toLongLong(&ok);
                if (!ok || pid <= 0) continue;
                const QString procPath = QString("/proc/%1").arg(pid);
                if (QFileInfo(procPath).ownerId() != myUid) continue;
                QDir fdDir(procPath + "/fd");
                if (!fdDir.exists()) continue;
                const QStringList fdNames = fdDir.entryList(QDir::Files | QDir::System | QDir::NoDotAndDotDot);
                bool hasDri = false;
                for (const QString &fdName : fdNames) {
                    if (QFile::symLinkTarget(procPath + "/fd/" + fdName).startsWith(QLatin1String("/dev/dri/"))) {
                        hasDri = true;
                        break;
                    }
                }
                if (hasDri) {
                    drmPids.append(pid);
                }
            }
            m_cachedDrmPids = drmPids;
            m_drmPidCacheTicks = 5;
        }
        m_drmPidCacheTicks--;

        QSet<qint64> combinedPids;
        for (qint64 pid : m_cachedDrmPids) combinedPids.insert(pid);
        for (qint64 pid : pids) combinedPids.insert(pid);

        const bool needSysGpu = (sysTotalGpu <= 0.0);
        QSet<QString> sysSeenClients;
        double sysDrmMemSum = 0.0;
        qint64 sysEngineDeltaNs = 0;
        double sysCycleUtilPct = 0.0;
        QHash<QString, qint64> nextSysDrmEngineTimes;
        QHash<QString, DrmCycleSample> nextSysDrmCycleStats;
        for (qint64 pid : combinedPids) {
            scanPidDrmFdInfo(pid,
                             sysSeenClients,
                             sysDrmMemSum,
                             needSysGpu,
                             needSysGpu ? &nextSysDrmEngineTimes : nullptr,
                             needSysGpu ? &nextSysDrmCycleStats : nullptr,
                             needSysGpu ? &m_prevSysDrmEngineTimes : nullptr,
                             needSysGpu ? &m_prevSysDrmCycleStats : nullptr,
                             sysEngineDeltaNs,
                             sysCycleUtilPct);
        }
        if (needSysGpu) {
            qint64 sysElapsedMs = m_sysGpuTimer.restart();
            if (sysElapsedMs <= 0) sysElapsedMs = 1000;
            m_prevSysDrmEngineTimes = nextSysDrmEngineTimes;
            m_prevSysDrmCycleStats = nextSysDrmCycleStats;
            double sysDrmGpu = 0.0;
            if (sysEngineDeltaNs > 0) {
                sysDrmGpu = (static_cast<double>(sysEngineDeltaNs) / (sysElapsedMs * 1000000.0)) * 100.0;
            } else if (sysCycleUtilPct > 0.0) {
                sysDrmGpu = sysCycleUtilPct;
            }
            if (sysDrmGpu > 100.0) sysDrmGpu = 100.0;
            if (sysDrmGpu > 0.0) {
                sysTotalGpu = sysDrmGpu;
            }
        }
        if (sysTotalVram <= 0.0 && !sysSeenClients.isEmpty() && sysDrmMemSum > 0.0) {
            sysTotalVram = sysDrmMemSum;
        }
    }
#endif

    // Step B: Write OWN GPU and VRAM to shared memory files
    QString myGpuFile = QString("%1/kvision-gpu-%2-%3").arg(shmDir).arg(myUid).arg(selfPid);
    QFile fGpu(myGpuFile);
    if (fGpu.open(QIODevice::WriteOnly)) {
        QTextStream stream(&fGpu);
        stream << QString::number(ownGpu, 'f', 2);
        fGpu.close();
    }

    QString myVramFile = QString("%1/kvision-vram-%2-%3").arg(shmDir).arg(myUid).arg(selfPid);
    QFile fVram(myVramFile);
    if (fVram.open(QIODevice::WriteOnly)) {
        QTextStream stream(&fVram);
        stream << QString::number(ownVram, 'f', 2);
        fVram.close();
    }

    // Step C: Sum GPU and VRAM of all active PIDs
    double appGpuSum = 0.0;
    double appVramSum = 0.0;

    for (qint64 pid : pids) {
        if (pid == selfPid) {
            appGpuSum += ownGpu;
            appVramSum += ownVram;
        } else {
            QString otherGpuFile = QString("%1/kvision-gpu-%2-%3").arg(shmDir).arg(myUid).arg(pid);
            QFile fOtherGpu(otherGpuFile);
            if (fOtherGpu.open(QIODevice::ReadOnly)) {
                double otherGpu = 0.0;
                QTextStream streamOther(&fOtherGpu);
                streamOther >> otherGpu;
                appGpuSum += otherGpu;
                fOtherGpu.close();
            }

            QString otherVramFile = QString("%1/kvision-vram-%2-%3").arg(shmDir).arg(myUid).arg(pid);
            QFile fOtherVram(otherVramFile);
            if (fOtherVram.open(QIODevice::ReadOnly)) {
                double otherVram = 0.0;
                QTextStream streamOther(&fOtherVram);
                streamOther >> otherVram;
                appVramSum += otherVram;
                fOtherVram.close();
            }
        }
    }

    if (appGpuSum < 0.0) appGpuSum = 0.0;
    if (appGpuSum > 100.0) appGpuSum = 100.0;
    gpu = appGpuSum;
    if (sysTotalGpu < 0.0) sysTotalGpu = 0.0;
    if (sysTotalGpu > 100.0) sysTotalGpu = 100.0;
    if (sysTotalGpu < gpu) sysTotalGpu = gpu;
    totalGpu = sysTotalGpu;
    vram = appVramSum;
    if (sysTotalVram < vram) {
        sysTotalVram = vram;
    }
    totalVram = sysTotalVram;
    vramCapacity = vramCap;
}

void StatsWorker::calculateNetUsage(const QVector<qint64> &pids, double &net)
{
    qint64 diffBytes = g_networkBytesAccumulator.exchange(0, std::memory_order_relaxed);
    qint64 elapsedMs = m_netTimer.restart();
    if (elapsedMs <= 0) elapsedMs = 1000;

    // Convert to bits per second (bps)
    double bps = (static_cast<double>(diffBytes) * 8.0) / (elapsedMs / 1000.0);

    qint64 selfPid = getpid();
    uid_t myUid = getuid();

    // Determine secure shared memory directory
    QString shmDir = "/dev/shm";
    if (!QDir(shmDir).exists() || !QFileInfo(shmDir).isWritable()) {
        shmDir = QDir::tempPath();
    }

    // Write own network bps to shared file
    QString myNetFile = QString("%1/kvision-net-%2-%3").arg(shmDir).arg(myUid).arg(selfPid);
    QFile f(myNetFile);
    if (f.open(QIODevice::WriteOnly)) {
        QTextStream stream(&f);
        stream << QString::number(bps, 'f', 1);
        f.close();
    }

    // Sum network bps of all active pids
    double totalBps = 0.0;
    for (qint64 pid : pids) {
        if (pid == selfPid) {
            totalBps += bps;
        } else {
            QString otherNetFile = QString("%1/kvision-net-%2-%3").arg(shmDir).arg(myUid).arg(pid);
            QFile fOther(otherNetFile);
            if (fOther.open(QIODevice::ReadOnly)) {
                double otherBps = 0.0;
                QTextStream streamOther(&fOther);
                streamOther >> otherBps;
                totalBps += otherBps;
                fOther.close();
            }
        }
    }

    // Convert to Megabits per second (Mbps)
    net = totalBps / 1000000.0;

    // Clean up stale shared files of processes that are no longer running
    static int cleanTicks = 0;
    if (++cleanTicks >= 10) {
        cleanTicks = 0;
        QDir dir(shmDir);
        QString prefixNet = QString("kvision-net-%1-").arg(myUid);
        QString prefixGpu = QString("kvision-gpu-%1-").arg(myUid);
        QString prefixVram = QString("kvision-vram-%1-").arg(myUid);
        
        QStringList netFiles = dir.entryList(QStringList() << prefixNet + "*", QDir::Files);
        for (const QString &fileName : netFiles) {
            QString pidPart = fileName.mid(prefixNet.length());
            bool ok = false;
            qint64 pid = pidPart.toLongLong(&ok);
            if (ok && !pids.contains(pid) && pid != selfPid) {
                dir.remove(fileName);
            }
        }
        
        QStringList gpuFiles = dir.entryList(QStringList() << prefixGpu + "*", QDir::Files);
        for (const QString &fileName : gpuFiles) {
            QString pidPart = fileName.mid(prefixGpu.length());
            bool ok = false;
            qint64 pid = pidPart.toLongLong(&ok);
            if (ok && !pids.contains(pid) && pid != selfPid) {
                dir.remove(fileName);
            }
        }

        QStringList vramFiles = dir.entryList(QStringList() << prefixVram + "*", QDir::Files);
        for (const QString &fileName : vramFiles) {
            QString pidPart = fileName.mid(prefixVram.length());
            bool ok = false;
            qint64 pid = pidPart.toLongLong(&ok);
            if (ok && !pids.contains(pid) && pid != selfPid) {
                dir.remove(fileName);
            }
        }
    }
}
