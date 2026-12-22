#include <QCoreApplication>
#include <QCryptographicHash>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QJsonDocument>
#include <QJsonObject>
#include <QLockFile>
#include <QSaveFile>
#include <QStandardPaths>
#include <QVariantMap>

// After Qt headers: qmlavhwoutput.h pulls in X11 headers on Linux.
#include "qmlavhwoutput.h"

#include <algorithm>
#include <atomic>
#include <map>
#include <mutex>

#ifdef _WIN32
#ifndef NOMINMAX
#define NOMINMAX
#endif
#include <windows.h>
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

bool QmlAVHWDevice::tryAcquireSlot(bool priority)
{
    std::lock_guard<std::mutex> lock(s_sharedMutex);
    const int limit = s_maxActiveDecoders.load(std::memory_order_relaxed) + (priority ? 1 : 0);
    const int local = s_localActiveDecoders.load(std::memory_order_relaxed);
    const QString pidKey = selfPidString();

    if (!s_sharedStatePath.isEmpty() && !pidKey.isEmpty()) {
        QLockFile lockFile(s_sharedLockPath);
        lockFile.setStaleLockTime(5000);
        if (lockFile.tryLock(250)) {
            QJsonObject procs = loadAndPruneSharedState(s_sharedStatePath);
            const int total = sumActiveDecoders(procs, pidKey, local);
            if (total < limit) {
                const int nextLocal = local + 1;
                s_localActiveDecoders.store(nextLocal, std::memory_order_relaxed);
                procs.insert(pidKey, buildSelfEntry(nextLocal));
                saveSharedState(s_sharedStatePath, procs);
                s_totalActiveDecoders.store(total + 1, std::memory_order_relaxed);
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
            s_totalActiveDecoders.store(sumActiveDecoders(procs, pidKey, nextLocal), std::memory_order_relaxed);
            lockFile.unlock();
            return;
        }
    }

    const int curTotal = s_totalActiveDecoders.load(std::memory_order_relaxed);
    if (curTotal > 0) {
        s_totalActiveDecoders.store(curTotal - 1, std::memory_order_relaxed);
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
