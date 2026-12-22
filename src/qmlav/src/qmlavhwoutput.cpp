#include <QCoreApplication>
#include <QCryptographicHash>
#include <QDateTime>
#include <QDebug>
#include <QDir>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLibrary>
#include <QLockFile>
#include <QSaveFile>
#include <QStandardPaths>
#include <QVariantMap>

// After Qt headers: qmlavhwoutput.h pulls in X11 headers on Linux.
#include "qmlavhwoutput.h"

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cstring>
#include <map>
#include <mutex>
#include <vector>

#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
#include <dxgi1_4.h>
#else
#include <cerrno>
#include <csignal>
#include <unistd.h>
#endif

namespace {
std::mutex s_hwDeviceMutex;
std::map<AVHWDeviceType, AVBufferRef *> s_hwDevices; // nullptr = failed to open
std::atomic<bool> s_hasProbedType{false};
std::atomic<int> s_probedType{static_cast<int>(AV_HWDEVICE_TYPE_NONE)};
std::atomic<int> s_maxActiveDecoders{8};
std::atomic<int> s_localActiveDecoders{0};
std::atomic<int> s_totalActiveDecoders{0};

std::mutex s_sharedMutex;
QString s_sharedStatePath;
QString s_sharedLockPath;
int s_auxId = 0;
int s_layoutIndex = -1;
QString s_layoutName;
bool s_fullScreen = false;

// VRAM/RAM safety guard & circuit breaker state (guarded by s_sharedMutex)
constexpr int64_t kHeadroomCacheMs = 200;
constexpr int64_t kInFlightWindowMs = 2000;
constexpr double kInFlightReservePerSlotMb = 64.0;
constexpr int64_t kCircuitBreakerCooldownMs = 30000;
constexpr int64_t kGuardLogIntervalMs = 5000;

std::vector<int64_t> s_recentAcquireMs;
int64_t s_headroomCachedAtMs = 0;
bool s_headroomCachedValid = false;
double s_headroomCachedFreeMb = 0.0;
double s_headroomCachedTotalMb = 0.0;
bool s_headroomCachedIsDiscrete = false;
int64_t s_circuitBreakerUntilMs = 0;
int s_softMaxDecoders = -1;
bool s_vramGuardLatched = false;
int64_t s_lastGuardLogMs = 0;

int64_t steadyNowMs()
{
    return std::chrono::duration_cast<std::chrono::milliseconds>(
        std::chrono::steady_clock::now().time_since_epoch()).count();
}

// Lightweight lazy NVML loader solely for querying total/free VRAM.
struct NvmlMemLoader {
    typedef void *nvmlDevice_t;
    typedef int nvmlReturn_t;
    struct nvmlMemory_t {
        unsigned long long total;
        unsigned long long free;
        unsigned long long used;
    };
    typedef nvmlReturn_t (*fn_nvmlInit)(void);
    typedef nvmlReturn_t (*fn_nvmlShutdown)(void);
    typedef nvmlReturn_t (*fn_nvmlDeviceGetCount)(unsigned int *);
    typedef nvmlReturn_t (*fn_nvmlDeviceGetHandleByIndex)(unsigned int, nvmlDevice_t *);
    typedef nvmlReturn_t (*fn_nvmlDeviceGetMemoryInfo)(nvmlDevice_t, nvmlMemory_t *);

    QLibrary lib;
    bool initialized = false;
    bool failed = false;
    fn_nvmlInit nvmlInit = nullptr;
    fn_nvmlShutdown nvmlShutdown = nullptr;
    fn_nvmlDeviceGetCount nvmlDeviceGetCount = nullptr;
    fn_nvmlDeviceGetHandleByIndex nvmlDeviceGetHandleByIndex = nullptr;
    fn_nvmlDeviceGetMemoryInfo nvmlDeviceGetMemoryInfo = nullptr;

    ~NvmlMemLoader() {
        if (initialized && nvmlShutdown) {
            nvmlShutdown();
        }
        if (lib.isLoaded()) {
            lib.unload();
        }
    }

    bool ensureInit() {
        if (initialized) return true;
        if (failed) return false;
#ifdef _WIN32
        const QStringList candidates = {
            QStringLiteral("nvml"),
            QStringLiteral("C:/Windows/System32/nvml.dll"),
            QStringLiteral("C:/Program Files/NVIDIA Corporation/NVSMI/nvml.dll")
        };
#else
        const QStringList candidates = {
            QStringLiteral("nvidia-ml"),
            QStringLiteral("libnvidia-ml.so.1")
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
            failed = true;
            return false;
        }
        nvmlInit = reinterpret_cast<fn_nvmlInit>(lib.resolve("nvmlInit_v2"));
        if (!nvmlInit) nvmlInit = reinterpret_cast<fn_nvmlInit>(lib.resolve("nvmlInit"));
        nvmlShutdown = reinterpret_cast<fn_nvmlShutdown>(lib.resolve("nvmlShutdown"));
        nvmlDeviceGetCount = reinterpret_cast<fn_nvmlDeviceGetCount>(lib.resolve("nvmlDeviceGetCount_v2"));
        if (!nvmlDeviceGetCount) nvmlDeviceGetCount = reinterpret_cast<fn_nvmlDeviceGetCount>(lib.resolve("nvmlDeviceGetCount"));
        nvmlDeviceGetHandleByIndex = reinterpret_cast<fn_nvmlDeviceGetHandleByIndex>(lib.resolve("nvmlDeviceGetHandleByIndex_v2"));
        if (!nvmlDeviceGetHandleByIndex) nvmlDeviceGetHandleByIndex = reinterpret_cast<fn_nvmlDeviceGetHandleByIndex>(lib.resolve("nvmlDeviceGetHandleByIndex"));
        nvmlDeviceGetMemoryInfo = reinterpret_cast<fn_nvmlDeviceGetMemoryInfo>(lib.resolve("nvmlDeviceGetMemoryInfo"));
        if (!nvmlInit || !nvmlDeviceGetCount || !nvmlDeviceGetHandleByIndex || !nvmlDeviceGetMemoryInfo) {
            lib.unload();
            failed = true;
            return false;
        }
        if (nvmlInit() != 0) {
            lib.unload();
            failed = true;
            return false;
        }
        initialized = true;
        return true;
    }

    bool queryBestVram(double &freeMbOut, double &totalMbOut) {
        if (!ensureInit()) return false;
        unsigned int count = 0;
        if (nvmlDeviceGetCount(&count) != 0 || count == 0) return false;
        double bestTotal = 0.0;
        double bestFree = 0.0;
        for (unsigned int i = 0; i < count; ++i) {
            nvmlDevice_t dev = nullptr;
            if (nvmlDeviceGetHandleByIndex(i, &dev) != 0 || !dev) continue;
            nvmlMemory_t mem;
            std::memset(&mem, 0, sizeof(mem));
            if (nvmlDeviceGetMemoryInfo(dev, &mem) == 0 && mem.total > 0) {
                const double tMb = static_cast<double>(mem.total) / (1024.0 * 1024.0);
                const double fMb = static_cast<double>(mem.free) / (1024.0 * 1024.0);
                if (tMb > bestTotal) {
                    bestTotal = tMb;
                    bestFree = fMb;
                }
            }
        }
        if (bestTotal > 0.0) {
            totalMbOut = bestTotal;
            freeMbOut = bestFree;
            return true;
        }
        return false;
    }
};

NvmlMemLoader &nvmlMemLoader()
{
    static NvmlMemLoader s_loader;
    return s_loader;
}

#ifdef _WIN32
bool queryDxgiVram(double &freeMbOut, double &totalMbOut)
{
    static QLibrary dxgiLib(QStringLiteral("dxgi"));
    typedef HRESULT(WINAPI * fn_CreateDXGIFactory1)(REFIID, void **);
    static fn_CreateDXGIFactory1 pCreateFactory = nullptr;
    static bool resolved = false;
    if (!resolved) {
        resolved = true;
        if (dxgiLib.load()) {
            pCreateFactory = reinterpret_cast<fn_CreateDXGIFactory1>(dxgiLib.resolve("CreateDXGIFactory1"));
        }
    }
    if (!pCreateFactory) {
        return false;
    }

    IDXGIFactory1 *factory = nullptr;
    if (FAILED(pCreateFactory(__uuidof(IDXGIFactory1), reinterpret_cast<void **>(&factory))) || !factory) {
        return false;
    }

    double bestTotal = 0.0;
    double bestFree = 0.0;
    IDXGIAdapter1 *adapter = nullptr;
    for (UINT i = 0; factory->EnumAdapters1(i, &adapter) != DXGI_ERROR_NOT_FOUND; ++i) {
        DXGI_ADAPTER_DESC1 desc;
        std::memset(&desc, 0, sizeof(desc));
        if (SUCCEEDED(adapter->GetDesc1(&desc)) && !(desc.Flags & DXGI_ADAPTER_FLAG_SOFTWARE)) {
            const double dedMb = static_cast<double>(desc.DedicatedVideoMemory) / (1024.0 * 1024.0);
            if (dedMb >= 256.0) {
                IDXGIAdapter3 *adapter3 = nullptr;
                if (SUCCEEDED(adapter->QueryInterface(__uuidof(IDXGIAdapter3), reinterpret_cast<void **>(&adapter3))) && adapter3) {
                    DXGI_QUERY_VIDEO_MEMORY_INFO info;
                    std::memset(&info, 0, sizeof(info));
                    if (SUCCEEDED(adapter3->QueryVideoMemoryInfo(0, DXGI_MEMORY_SEGMENT_GROUP_LOCAL, &info))) {
                        const double budgetMb = static_cast<double>(info.Budget) / (1024.0 * 1024.0);
                        const double totalMb = budgetMb > 0.0 ? budgetMb : dedMb;
                        const double freeMb = (info.Budget > info.CurrentUsage)
                            ? static_cast<double>(info.Budget - info.CurrentUsage) / (1024.0 * 1024.0)
                            : 0.0;
                        if (totalMb > bestTotal) {
                            bestTotal = totalMb;
                            bestFree = freeMb;
                        }
                    }
                    adapter3->Release();
                }
            }
        }
        adapter->Release();
    }
    factory->Release();

    if (bestTotal > 0.0) {
        totalMbOut = bestTotal;
        freeMbOut = bestFree;
        return true;
    }
    return false;
}
#endif

// Caller must hold s_sharedMutex. Cached for kHeadroomCacheMs (< 0.1 ms).
bool queryMemoryHeadroomLocked(double &freeMbOut, double &totalMbOut, bool &isDiscreteOut)
{
    const int64_t nowMs = steadyNowMs();
    if (s_headroomCachedAtMs > 0 && (nowMs - s_headroomCachedAtMs) < kHeadroomCacheMs) {
        freeMbOut = s_headroomCachedFreeMb;
        totalMbOut = s_headroomCachedTotalMb;
        isDiscreteOut = s_headroomCachedIsDiscrete;
        return s_headroomCachedValid;
    }

    double freeMb = 0.0;
    double totalMb = 0.0;
    bool isDiscrete = false;
    bool ok = false;

    // 1. NVIDIA NVML (Linux & Windows)
    if (nvmlMemLoader().queryBestVram(freeMb, totalMb)) {
        isDiscrete = true;
        ok = true;
    }

#ifndef _WIN32
    // 2. Linux DRM sysfs (AMD discrete & Intel discrete lmem)
    if (!ok) {
        auto readSysfsMb = [](const QString &path) -> double {
            QFile f(path);
            if (!f.exists() || !f.open(QIODevice::ReadOnly)) return 0.0;
            bool parsed = false;
            const double val = QString::fromLatin1(f.readAll()).trimmed().toDouble(&parsed);
            f.close();
            return (parsed && val > 0.0) ? (val / (1024.0 * 1024.0)) : 0.0;
        };
        QDir drmDir(QStringLiteral("/sys/class/drm"));
        const QStringList cards = drmDir.entryList(QStringList() << QStringLiteral("card*"), QDir::Dirs | QDir::NoDotAndDotDot);
        double bestTotal = 0.0;
        double bestFree = 0.0;
        for (const QString &card : cards) {
            if (card.contains(QLatin1Char('-'))) continue;
            const QString devPath = drmDir.absoluteFilePath(card + QStringLiteral("/device"));
            double cardTotal = readSysfsMb(devPath + QStringLiteral("/mem_info_vram_total"));
            double cardUsed = readSysfsMb(devPath + QStringLiteral("/mem_info_vram_used"));
            if (cardTotal <= 0.0) {
                cardTotal = readSysfsMb(devPath + QStringLiteral("/lmem_total"));
                cardUsed = readSysfsMb(devPath + QStringLiteral("/lmem_used"));
            }
            if (cardTotal > bestTotal) {
                bestTotal = cardTotal;
                bestFree = std::max(0.0, cardTotal - cardUsed);
            }
        }
        if (bestTotal > 0.0) {
            totalMb = bestTotal;
            freeMb = bestFree;
            isDiscrete = true;
            ok = true;
        }
    }

    // 3. Linux integrated GPU fallback: /proc/meminfo (readAll() because procfs st_size == 0)
    if (!ok) {
        QFile memFile(QStringLiteral("/proc/meminfo"));
        if (memFile.open(QIODevice::ReadOnly)) {
            const QByteArray content = memFile.readAll();
            memFile.close();
            double memTotalKb = 0.0;
            double memAvailKb = 0.0;
            for (const QByteArray &rawLine : content.split('\n')) {
                if (rawLine.startsWith("MemTotal:")) {
                    const QList<QByteArray> parts = rawLine.mid(9).trimmed().split(' ');
                    if (!parts.isEmpty()) memTotalKb = parts[0].toDouble();
                } else if (rawLine.startsWith("MemAvailable:")) {
                    const QList<QByteArray> parts = rawLine.mid(13).trimmed().split(' ');
                    if (!parts.isEmpty()) memAvailKb = parts[0].toDouble();
                }
            }
            if (memTotalKb > 0.0 && memAvailKb >= 0.0) {
                totalMb = memTotalKb / 1024.0;
                freeMb = memAvailKb / 1024.0;
                isDiscrete = false;
                ok = true;
            }
        }
    }
#else
    // 2. Windows DXGI adapter VRAM budget
    if (!ok && queryDxgiVram(freeMb, totalMb)) {
        isDiscrete = true;
        ok = true;
    }

    // 3. Windows integrated GPU fallback: system RAM
    if (!ok) {
        MEMORYSTATUSEX ms;
        std::memset(&ms, 0, sizeof(ms));
        ms.dwLength = sizeof(ms);
        if (GlobalMemoryStatusEx(&ms) && ms.ullTotalPhys > 0) {
            totalMb = static_cast<double>(ms.ullTotalPhys) / (1024.0 * 1024.0);
            freeMb = static_cast<double>(ms.ullAvailPhys) / (1024.0 * 1024.0);
            isDiscrete = false;
            ok = true;
        }
    }
#endif

    s_headroomCachedAtMs = nowMs;
    s_headroomCachedValid = ok;
    s_headroomCachedFreeMb = freeMb;
    s_headroomCachedTotalMb = totalMb;
    s_headroomCachedIsDiscrete = isDiscrete;

    freeMbOut = freeMb;
    totalMbOut = totalMb;
    isDiscreteOut = isDiscrete;
    return ok;
}

bool hasMemoryHeadroomLocked(bool priority, double *effectiveFreeMbOut = nullptr, double *reserveMbOut = nullptr, bool *isDiscreteOut = nullptr)
{
    const int64_t nowMs = steadyNowMs();
    s_recentAcquireMs.erase(
        std::remove_if(s_recentAcquireMs.begin(), s_recentAcquireMs.end(),
                       [nowMs](int64_t ts) { return (nowMs - ts) >= kInFlightWindowMs; }),
        s_recentAcquireMs.end());

    const double pendingMb = static_cast<double>(s_recentAcquireMs.size()) * kInFlightReservePerSlotMb;
    double freeMb = 0.0;
    double totalMb = 0.0;
    bool isDiscrete = false;
    if (!queryMemoryHeadroomLocked(freeMb, totalMb, isDiscrete)) {
        return true; // Fail-open only when OS reports no memory counters
    }

    double reserveMb = isDiscrete
        ? std::max(std::min(512.0, totalMb * 0.35), totalMb * 0.15)
        : 1536.0;
    if (priority) {
        reserveMb = isDiscrete ? (reserveMb * 0.75) : 1024.0;
    }

    const double effectiveFreeMb = freeMb - pendingMb;
    if (effectiveFreeMbOut) *effectiveFreeMbOut = effectiveFreeMb;
    if (reserveMbOut) *reserveMbOut = reserveMb;
    if (isDiscreteOut) *isDiscreteOut = isDiscrete;
    return effectiveFreeMb >= reserveMb;
}

bool isProcessAlive(qint64 pid)
{
    if (pid <= 0) {
        return false;
    }
    if (QCoreApplication::instance() && pid == QCoreApplication::applicationPid()) {
        return true;
    }
#ifdef _WIN32
    HANDLE handle = OpenProcess(PROCESS_QUERY_LIMITED_INFORMATION, FALSE, static_cast<DWORD>(pid));
    if (handle) {
        DWORD exitCode = 0;
        const bool alive = (GetExitCodeProcess(handle, &exitCode) && exitCode == STILL_ACTIVE);
        CloseHandle(handle);
        return alive;
    }
    return GetLastError() == ERROR_ACCESS_DENIED;
#else
    return (::kill(static_cast<pid_t>(pid), 0) == 0 || errno == EPERM);
#endif
}

QJsonObject loadAndPruneSharedState(const QString &statePath, bool *prunedOut = nullptr)
{
    QJsonObject procs;
    bool pruned = false;
    QFile file(statePath);
    if (file.open(QIODevice::ReadOnly)) {
        const QJsonDocument doc = QJsonDocument::fromJson(file.readAll());
        file.close();
        if (doc.isObject()) {
            const QJsonObject root = doc.object();
            const QJsonObject rawProcs = root.value(QStringLiteral("processes")).toObject();
            for (auto it = rawProcs.begin(); it != rawProcs.end(); ++it) {
                bool ok = false;
                const qint64 pid = it.key().toLongLong(&ok);
                if (ok && isProcessAlive(pid) && it.value().isObject()) {
                    procs.insert(it.key(), it.value());
                } else {
                    pruned = true;
                }
            }
        }
    }
    if (prunedOut) {
        *prunedOut = pruned;
    }
    return procs;
}

void saveSharedState(const QString &statePath, const QJsonObject &procs)
{
    if (procs.isEmpty()) {
        QFile::remove(statePath);
        return;
    }
    QJsonObject root;
    root.insert(QStringLiteral("processes"), procs);
    QSaveFile out(statePath);
    if (out.open(QIODevice::WriteOnly | QIODevice::Truncate)) {
        out.write(QJsonDocument(root).toJson(QJsonDocument::Compact));
        out.commit();
    }
}

int sumActiveDecoders(const QJsonObject &procs, const QString &selfPidKey, int selfLocalActive)
{
    int total = 0;
    bool foundSelf = false;
    for (auto it = procs.begin(); it != procs.end(); ++it) {
        if (!selfPidKey.isEmpty() && it.key() == selfPidKey) {
            total += std::max(0, selfLocalActive);
            foundSelf = true;
        } else {
            total += std::max(0, it.value().toObject().value(QStringLiteral("active")).toInt());
        }
    }
    if (!foundSelf && selfLocalActive > 0) {
        total += selfLocalActive;
    }
    return total;
}

QJsonObject buildSelfEntry(int active)
{
    QJsonObject entry;
    entry.insert(QStringLiteral("active"), std::max(0, active));
    entry.insert(QStringLiteral("auxId"), s_auxId);
    entry.insert(QStringLiteral("layoutIndex"), s_layoutIndex);
    entry.insert(QStringLiteral("layoutName"), s_layoutName);
    entry.insert(QStringLiteral("fullScreen"), s_fullScreen);
    entry.insert(QStringLiteral("updatedMs"), QDateTime::currentMSecsSinceEpoch());
    return entry;
}

QString selfPidString()
{
    return QCoreApplication::instance() ? QString::number(QCoreApplication::applicationPid()) : QString();
}
}

AVBufferRef *QmlAVHWDevice::acquire(AVHWDeviceType type)
{
    if (type == AV_HWDEVICE_TYPE_NONE) {
        return nullptr;
    }

    std::lock_guard<std::mutex> lock(s_hwDeviceMutex);
    auto it = s_hwDevices.find(type);
    if (it == s_hwDevices.end()) {
        AVBufferRef *device = nullptr;
        if (av_hwdevice_ctx_create(&device, type, nullptr, nullptr, 0) < 0) {
            device = nullptr;
        }
        it = s_hwDevices.emplace(type, device).first;
    }

    return it->second ? av_buffer_ref(it->second) : nullptr;
}

void QmlAVHWDevice::invalidate(AVHWDeviceType type)
{
    if (type == AV_HWDEVICE_TYPE_NONE) {
        return;
    }

    std::lock_guard<std::mutex> lock(s_hwDeviceMutex);
    auto it = s_hwDevices.find(type);
    if (it != s_hwDevices.end()) {
        if (it->second) {
            av_buffer_unref(&it->second);
        }
        s_hwDevices.erase(it);
    }
}

void QmlAVHWDevice::setProbedType(AVHWDeviceType type)
{
    s_probedType.store(static_cast<int>(type), std::memory_order_release);
    s_hasProbedType.store(true, std::memory_order_release);
}

bool QmlAVHWDevice::hasProbedType()
{
    return s_hasProbedType.load(std::memory_order_acquire);
}

AVHWDeviceType QmlAVHWDevice::autoType()
{
    if (s_hasProbedType.load(std::memory_order_acquire)) {
        return static_cast<AVHWDeviceType>(s_probedType.load(std::memory_order_acquire));
    }

#if defined(_WIN32)
    const AVHWDeviceType candidates[] = {AV_HWDEVICE_TYPE_D3D11VA, AV_HWDEVICE_TYPE_DXVA2};
#else
    const AVHWDeviceType candidates[] = {AV_HWDEVICE_TYPE_VAAPI, AV_HWDEVICE_TYPE_CUDA};
#endif

    for (AVHWDeviceType type : candidates) {
        if (AVBufferRef *device = acquire(type)) {
            av_buffer_unref(&device);
            return type;
        }
    }

    return AV_HWDEVICE_TYPE_NONE;
}

void QmlAVHWDevice::setMaxActiveDecoders(int maxDecoders)
{
    if (maxDecoders < 1) {
        maxDecoders = 1;
    } else if (maxDecoders > 64) {
        maxDecoders = 64;
    }
    s_maxActiveDecoders.store(maxDecoders, std::memory_order_relaxed);
    std::lock_guard<std::mutex> lock(s_sharedMutex);
    s_circuitBreakerUntilMs = 0;
    s_softMaxDecoders = -1;
    s_vramGuardLatched = false;
}

int QmlAVHWDevice::maxActiveDecoders()
{
    return s_maxActiveDecoders.load(std::memory_order_relaxed);
}

int QmlAVHWDevice::activeDecoders()
{
    return s_totalActiveDecoders.load(std::memory_order_relaxed);
}

void QmlAVHWDevice::setSharedScope(const QString &scopeKey, int auxiliaryId)
{
    QString userKey;
#ifdef _WIN32
    userKey = qEnvironmentVariable("USERNAME");
    if (userKey.isEmpty()) {
        userKey = QStringLiteral("winuser");
    }
#else
    userKey = QString::number(static_cast<unsigned long>(::getuid()));
#endif
    const QString canonical = userKey + QLatin1Char('|') + QDir::cleanPath(scopeKey);
    const QByteArray hash = QCryptographicHash::hash(canonical.toUtf8(), QCryptographicHash::Sha256).toHex().left(16);
    const QString tempDir = QStandardPaths::writableLocation(QStandardPaths::TempLocation);
    const QString statePath = QDir(tempDir).filePath(QStringLiteral("kvision-hwstate-%1.json").arg(QString::fromLatin1(hash)));

    std::lock_guard<std::mutex> lock(s_sharedMutex);
    s_sharedStatePath = statePath;
    s_sharedLockPath = statePath + QStringLiteral(".lock");
    s_auxId = auxiliaryId;

    const QString pidKey = selfPidString();
    if (pidKey.isEmpty()) {
        return;
    }
    QLockFile lockFile(s_sharedLockPath);
    lockFile.setStaleLockTime(5000);
    if (lockFile.tryLock(250)) {
        QJsonObject procs = loadAndPruneSharedState(s_sharedStatePath);
        const int local = s_localActiveDecoders.load(std::memory_order_relaxed);
        procs.insert(pidKey, buildSelfEntry(local));
        saveSharedState(s_sharedStatePath, procs);
        s_totalActiveDecoders.store(sumActiveDecoders(procs, pidKey, local), std::memory_order_relaxed);
        lockFile.unlock();
    }
}

void QmlAVHWDevice::cleanupSharedProcess()
{
    std::lock_guard<std::mutex> lock(s_sharedMutex);
    if (s_sharedStatePath.isEmpty()) {
        return;
    }
    const QString pidKey = selfPidString();
    if (pidKey.isEmpty()) {
        return;
    }
    QLockFile lockFile(s_sharedLockPath);
    lockFile.setStaleLockTime(5000);
    if (lockFile.tryLock(250)) {
        QJsonObject procs = loadAndPruneSharedState(s_sharedStatePath);
        procs.remove(pidKey);
        saveSharedState(s_sharedStatePath, procs);
        s_totalActiveDecoders.store(sumActiveDecoders(procs, QString(), 0), std::memory_order_relaxed);
        lockFile.unlock();
    }
}

void QmlAVHWDevice::updateWindowLayout(int layoutIndex, const QString &layoutName, bool fullScreen)
{
    std::lock_guard<std::mutex> lock(s_sharedMutex);
    s_layoutIndex = layoutIndex;
    s_layoutName = layoutName;
    s_fullScreen = fullScreen;
    if (s_sharedStatePath.isEmpty()) {
        return;
    }
    const QString pidKey = selfPidString();
    if (pidKey.isEmpty()) {
        return;
    }
    QLockFile lockFile(s_sharedLockPath);
    lockFile.setStaleLockTime(5000);
    if (lockFile.tryLock(250)) {
        QJsonObject procs = loadAndPruneSharedState(s_sharedStatePath);
        const int local = s_localActiveDecoders.load(std::memory_order_relaxed);
        procs.insert(pidKey, buildSelfEntry(local));
        saveSharedState(s_sharedStatePath, procs);
        s_totalActiveDecoders.store(sumActiveDecoders(procs, pidKey, local), std::memory_order_relaxed);
        lockFile.unlock();
    }
}

QVariantList QmlAVHWDevice::activeWindows()
{
    std::lock_guard<std::mutex> lock(s_sharedMutex);
    QVariantList result;
    const QString pidKey = selfPidString();
    const int local = s_localActiveDecoders.load(std::memory_order_relaxed);

    if (s_sharedStatePath.isEmpty()) {
        if (!pidKey.isEmpty()) {
            QVariantMap entry;
            entry.insert(QStringLiteral("pid"), pidKey.toLongLong());
            entry.insert(QStringLiteral("auxId"), s_auxId);
            entry.insert(QStringLiteral("isAuxiliary"), s_auxId > 0);
            entry.insert(QStringLiteral("activeHwDecoders"), local);
            entry.insert(QStringLiteral("layoutIndex"), s_layoutIndex);
            entry.insert(QStringLiteral("layoutName"), s_layoutName);
            entry.insert(QStringLiteral("fullScreen"), s_fullScreen);
            result.append(entry);
        }
        return result;
    }

    QLockFile lockFile(s_sharedLockPath);
    lockFile.setStaleLockTime(5000);
    if (!lockFile.tryLock(250)) {
        return result;
    }
    bool pruned = false;
    QJsonObject procs = loadAndPruneSharedState(s_sharedStatePath, &pruned);
    if (pruned) {
        saveSharedState(s_sharedStatePath, procs);
    }
    s_totalActiveDecoders.store(sumActiveDecoders(procs, pidKey, local), std::memory_order_relaxed);
    lockFile.unlock();

    for (auto it = procs.begin(); it != procs.end(); ++it) {
        const QJsonObject obj = it.value().toObject();
        const int auxId = obj.value(QStringLiteral("auxId")).toInt();
        const int active = (!pidKey.isEmpty() && it.key() == pidKey)
            ? local
            : std::max(0, obj.value(QStringLiteral("active")).toInt());
        QVariantMap entry;
        entry.insert(QStringLiteral("pid"), it.key().toLongLong());
        entry.insert(QStringLiteral("auxId"), auxId);
        entry.insert(QStringLiteral("isAuxiliary"), auxId > 0);
        entry.insert(QStringLiteral("activeHwDecoders"), active);
        entry.insert(QStringLiteral("layoutIndex"), obj.value(QStringLiteral("layoutIndex")).toInt(-1));
        entry.insert(QStringLiteral("layoutName"), obj.value(QStringLiteral("layoutName")).toString());
        entry.insert(QStringLiteral("fullScreen"), obj.value(QStringLiteral("fullScreen")).toBool(false));
        result.append(entry);
    }
    std::sort(result.begin(), result.end(), [](const QVariant &a, const QVariant &b) {
        const QVariantMap ma = a.toMap();
        const QVariantMap mb = b.toMap();
        const int auxA = ma.value(QStringLiteral("auxId")).toInt();
        const int auxB = mb.value(QStringLiteral("auxId")).toInt();
        if (auxA != auxB) {
            return auxA < auxB;
        }
        return ma.value(QStringLiteral("pid")).toLongLong() < mb.value(QStringLiteral("pid")).toLongLong();
    });
    return result;
}

int QmlAVHWDevice::refreshSharedStats()
{
    std::lock_guard<std::mutex> lock(s_sharedMutex);
    const int local = s_localActiveDecoders.load(std::memory_order_relaxed);
    if (s_sharedStatePath.isEmpty()) {
        s_totalActiveDecoders.store(local, std::memory_order_relaxed);
        return local;
    }
    const QString pidKey = selfPidString();
    QLockFile lockFile(s_sharedLockPath);
    lockFile.setStaleLockTime(5000);
    if (lockFile.tryLock(250)) {
        bool pruned = false;
        QJsonObject procs = loadAndPruneSharedState(s_sharedStatePath, &pruned);
        if (pruned) {
            saveSharedState(s_sharedStatePath, procs);
        }
        const int total = sumActiveDecoders(procs, pidKey, local);
        s_totalActiveDecoders.store(total, std::memory_order_relaxed);
        lockFile.unlock();
        return total;
    }
    return s_totalActiveDecoders.load(std::memory_order_relaxed);
}

void QmlAVHWDevice::reportAllocationFailure()
{
    const int64_t nowMs = steadyNowMs();
    std::lock_guard<std::mutex> lock(s_sharedMutex);
    s_circuitBreakerUntilMs = nowMs + kCircuitBreakerCooldownMs;
    s_softMaxDecoders = std::max(0, s_totalActiveDecoders.load(std::memory_order_relaxed));
    s_vramGuardLatched = true;
    if ((nowMs - s_lastGuardLogMs) >= kGuardLogIntervalMs) {
        s_lastGuardLogMs = nowMs;
        qWarning() << "[GPU] Allocation failure circuit breaker tripped (soft cap ="
                   << s_softMaxDecoders << ", cooldown = 30s) - keeping remaining streams on CPU";
    }
}

bool QmlAVHWDevice::isVramGuardActive()
{
    const int64_t nowMs = steadyNowMs();
    std::lock_guard<std::mutex> lock(s_sharedMutex);
    if (nowMs < s_circuitBreakerUntilMs) {
        return true;
    }
    const int total = s_totalActiveDecoders.load(std::memory_order_relaxed);
    const int max = s_maxActiveDecoders.load(std::memory_order_relaxed);
    if (total <= 0 || total >= max) {
        s_vramGuardLatched = false;
        return false;
    }
    return s_vramGuardLatched || !hasMemoryHeadroomLocked(false);
}

bool QmlAVHWDevice::canAcquireSlot(bool priority)
{
    if (hasProbedType() && autoType() == AV_HWDEVICE_TYPE_NONE) {
        return false;
    }
    const int64_t nowMs = steadyNowMs();
    std::lock_guard<std::mutex> lock(s_sharedMutex);
    const int total = s_totalActiveDecoders.load(std::memory_order_relaxed);
    const int limit = s_maxActiveDecoders.load(std::memory_order_relaxed) + (priority ? 1 : 0);
    if (total >= limit) {
        return false;
    }
    if (nowMs < s_circuitBreakerUntilMs && s_softMaxDecoders >= 0 && total >= s_softMaxDecoders && !priority) {
        return false;
    }
    if (!hasMemoryHeadroomLocked(priority)) {
        s_vramGuardLatched = true;
        return false;
    }
    return true;
}

bool QmlAVHWDevice::tryAcquireSlot(bool priority)
{
    const int64_t nowMs = steadyNowMs();
    std::lock_guard<std::mutex> lock(s_sharedMutex);
    const int limit = s_maxActiveDecoders.load(std::memory_order_relaxed) + (priority ? 1 : 0);
    const int local = s_localActiveDecoders.load(std::memory_order_relaxed);
    const QString pidKey = selfPidString();

    const int currentTotal = s_totalActiveDecoders.load(std::memory_order_relaxed);
    if (nowMs < s_circuitBreakerUntilMs && s_softMaxDecoders >= 0 && currentTotal >= s_softMaxDecoders && !priority) {
        s_vramGuardLatched = true;
        return false;
    }

    double effFreeMb = 0.0;
    double reserveMb = 0.0;
    bool isDiscrete = false;
    if (!hasMemoryHeadroomLocked(priority, &effFreeMb, &reserveMb, &isDiscrete)) {
        s_vramGuardLatched = true;
        if ((nowMs - s_lastGuardLogMs) >= kGuardLogIntervalMs) {
            s_lastGuardLogMs = nowMs;
            qWarning().noquote() << QString("[GPU] %1 safety guard active (effective free %2 MB < reserve %3 MB) - keeping new streams on CPU")
                            .arg(isDiscrete ? QStringLiteral("VRAM") : QStringLiteral("RAM"))
                            .arg(effFreeMb, 0, 'f', 0)
                            .arg(reserveMb, 0, 'f', 0);
        }
        return false;
    }

    if (!s_sharedStatePath.isEmpty() && !pidKey.isEmpty()) {
        QLockFile lockFile(s_sharedLockPath);
        lockFile.setStaleLockTime(5000);
        if (lockFile.tryLock(250)) {
            QJsonObject procs = loadAndPruneSharedState(s_sharedStatePath);
            const int total = sumActiveDecoders(procs, pidKey, local);
            if (total < limit) {
                if (nowMs < s_circuitBreakerUntilMs && s_softMaxDecoders >= 0 && total >= s_softMaxDecoders && !priority) {
                    s_totalActiveDecoders.store(total, std::memory_order_relaxed);
                    s_vramGuardLatched = true;
                    lockFile.unlock();
                    return false;
                }
                const int nextLocal = local + 1;
                s_localActiveDecoders.store(nextLocal, std::memory_order_relaxed);
                procs.insert(pidKey, buildSelfEntry(nextLocal));
                saveSharedState(s_sharedStatePath, procs);
                s_totalActiveDecoders.store(total + 1, std::memory_order_relaxed);
                s_recentAcquireMs.push_back(nowMs);
                s_vramGuardLatched = false;
                lockFile.unlock();
                return true;
            }
            s_totalActiveDecoders.store(total, std::memory_order_relaxed);
            lockFile.unlock();
            return false;
        }
    }

    if (local < limit) {
        const int nextLocal = local + 1;
        s_localActiveDecoders.store(nextLocal, std::memory_order_relaxed);
        s_totalActiveDecoders.store(std::max(nextLocal, s_totalActiveDecoders.load(std::memory_order_relaxed)), std::memory_order_relaxed);
        s_recentAcquireMs.push_back(nowMs);
        s_vramGuardLatched = false;
        return true;
    }
    return false;
}

void QmlAVHWDevice::releaseSlot()
{
    std::lock_guard<std::mutex> lock(s_sharedMutex);
    const int cur = s_localActiveDecoders.load(std::memory_order_relaxed);
    const int nextLocal = cur > 0 ? cur - 1 : 0;
    s_localActiveDecoders.store(nextLocal, std::memory_order_relaxed);
    const QString pidKey = selfPidString();

    if (!s_sharedStatePath.isEmpty() && !pidKey.isEmpty()) {
        QLockFile lockFile(s_sharedLockPath);
        lockFile.setStaleLockTime(5000);
        if (lockFile.tryLock(250)) {
            QJsonObject procs = loadAndPruneSharedState(s_sharedStatePath);
            procs.insert(pidKey, buildSelfEntry(nextLocal));
            saveSharedState(s_sharedStatePath, procs);
            const int newTotal = sumActiveDecoders(procs, pidKey, nextLocal);
            s_totalActiveDecoders.store(newTotal, std::memory_order_relaxed);
            if (newTotal <= 0) {
                s_vramGuardLatched = false;
            }
            lockFile.unlock();
            return;
        }
    }

    const int curTotal = s_totalActiveDecoders.load(std::memory_order_relaxed);
    if (curTotal > 0) {
        const int newTotal = curTotal - 1;
        s_totalActiveDecoders.store(newTotal, std::memory_order_relaxed);
        if (newTotal <= 0) {
            s_vramGuardLatched = false;
        }
    }
}

QString QmlAVHWDevice::displayName(AVHWDeviceType type)
{
    switch (type) {
    case AV_HWDEVICE_TYPE_NONE: return QString();
    case AV_HWDEVICE_TYPE_VAAPI: return QStringLiteral("VA-API");
    default: {
        const char *name = av_hwdevice_get_type_name(type);
        return name ? QString::fromLatin1(name).toUpper() : QString();
    }
    }
}

#if defined(__linux__) && !defined(__ANDROID__)
#include <va/va_x11.h>

extern "C" {
    #include <libavutil/hwcontext_vaapi.h>
}

QmlAVHWOutput_VAAPI_GLX::QmlAVHWOutput_VAAPI_GLX()
    : m_glxDisplay(nullptr)
    , m_glTexture(0)
    , m_x11Pixmap(0)
    , m_glXPixmap(0)
{
    m_glXBindTexImageEXT = reinterpret_cast<PFNGLXBINDTEXIMAGEEXTPROC>(glXGetProcAddressARB(reinterpret_cast<const GLubyte*>("glXBindTexImageEXT")));
    m_glXReleaseTexImageEXT = reinterpret_cast<PFNGLXRELEASETEXIMAGEEXTPROC>(glXGetProcAddressARB(reinterpret_cast<const GLubyte*>("glXReleaseTexImageEXT")));
}

QmlAVHWOutput_VAAPI_GLX::~QmlAVHWOutput_VAAPI_GLX()
{
    m_glXReleaseTexImageEXT(m_glxDisplay, m_glXPixmap, GLX_FRONT_EXT);
    glXDestroyPixmap(m_glxDisplay, m_glXPixmap);
    if (m_x11Pixmap) {
        XFreePixmap(m_glxDisplay, m_x11Pixmap);
    }
    glDeleteTextures(1, &m_glTexture);
}

QVariant QmlAVHWOutput_VAAPI_GLX::handle(const AVFramePtr &avFrame)
{
    if (!m_glXBindTexImageEXT || !m_glXReleaseTexImageEXT) {
        logWarning() << "Failed to get GLX proc addresses.";
        return {};
    }
    if (avFrame->format != AV_PIX_FMT_VAAPI) {
        logWarning() << QString("Wrong pixel format: ") << QmlAVPixelFormat(avFrame->format);
        return {};

    }

    auto avHWFramesCtx = reinterpret_cast<AVHWFramesContext *>(avFrame->hw_frames_ctx->data);
    auto vaDeviceCtx = static_cast<AVVAAPIDeviceContext *>(avHWFramesCtx->device_ctx->hwctx);
    VADisplay vaDisplay = vaDeviceCtx->display;
    VASurfaceID vaSurface = reinterpret_cast<uintptr_t>(avFrame->data[3]);

    if (!m_glxDisplay) {
        Display *glxDisplay = glXGetCurrentDisplay();
        int x11Screen = DefaultScreen(glxDisplay);

        if (!QString(glXQueryExtensionsString(glxDisplay, x11Screen)).contains("GLX_EXT_texture_from_pixmap")) {
            logWarning() << "GLX extension \"GLX_EXT_texture_from_pixmap\" is not supported!";
            return {};
        }

        glGenTextures(1, &m_glTexture);

        const int fbConfigAttribs[] = {
            GLX_RENDER_TYPE, GLX_RGBA_BIT,
            GLX_DRAWABLE_TYPE, GLX_WINDOW_BIT | GLX_PIXMAP_BIT,
            GLX_BIND_TO_TEXTURE_RGBA_EXT, True,
            GLX_BIND_TO_TEXTURE_TARGETS_EXT, GLX_TEXTURE_2D_BIT_EXT,
            GLX_DOUBLEBUFFER, False,
            None
        };

        int nItems;
        GLXFBConfig *fbConfigs = glXChooseFBConfig(glxDisplay, x11Screen, fbConfigAttribs, &nItems);
        if (!fbConfigs) {
            logWarning() << "Failed to retrieve a GLX framebuffer config!";
            return {};
        }

        int depth = DefaultDepth(glxDisplay, x11Screen);

        m_x11Pixmap = XCreatePixmap(glxDisplay, DefaultRootWindow(glxDisplay), avFrame->width, avFrame->height, depth);

        const int pixmapAttribs[] = {
            GLX_TEXTURE_TARGET_EXT, GLX_TEXTURE_2D_EXT,
            GLX_TEXTURE_FORMAT_EXT, depth == 32 ? GLX_TEXTURE_FORMAT_RGBA_EXT : GLX_TEXTURE_FORMAT_RGB_EXT,
            GLX_MIPMAP_TEXTURE_EXT, False,
            None,
        };

        m_glXPixmap = glXCreatePixmap(glxDisplay, fbConfigs[0], m_x11Pixmap, pixmapAttribs);

        m_glxDisplay = glxDisplay;

        XFree(fbConfigs);
    } else {
        glBindTexture(GL_TEXTURE_2D, m_glTexture);
        m_glXReleaseTexImageEXT(m_glxDisplay, m_glXPixmap, GLX_FRONT_EXT);
    }

    vaSyncSurface(vaDisplay, vaSurface);

    uint status = vaPutSurface(vaDisplay, vaSurface, m_x11Pixmap,
                               0, 0, avFrame->width, avFrame->height,
                               0, 0, avFrame->width, avFrame->height,
                               nullptr, 0, VA_FRAME_PICTURE | VA_SRC_BT601);
    if (status != VA_STATUS_SUCCESS) {
        logWarning() << "vaPutSurface() failed: 0x" << QmlAV::Hex << status;
        return {};
    }

    XSync(m_glxDisplay, False);

    glBindTexture(GL_TEXTURE_2D, m_glTexture);

    m_glXBindTexImageEXT(m_glxDisplay, m_glXPixmap, GLX_FRONT_EXT, nullptr);

    glBindTexture(GL_TEXTURE_2D, 0);

    return m_glTexture;
}
#endif
