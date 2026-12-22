#include "qmlavhwoutput.h"

#include <atomic>
#include <map>
#include <mutex>

namespace {
std::mutex s_hwDeviceMutex;
std::map<AVHWDeviceType, AVBufferRef *> s_hwDevices; // nullptr = failed to open
std::atomic<bool> s_hasProbedType{false};
std::atomic<int> s_probedType{static_cast<int>(AV_HWDEVICE_TYPE_NONE)};
std::atomic<int> s_maxActiveDecoders{8};
std::atomic<int> s_activeDecoders{0};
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
    return s_activeDecoders.load(std::memory_order_relaxed);
}

bool QmlAVHWDevice::tryAcquireSlot(bool priority)
{
    int cur = s_activeDecoders.load(std::memory_order_relaxed);
    const int limit = s_maxActiveDecoders.load(std::memory_order_relaxed) + (priority ? 1 : 0);
    while (cur < limit) {
        if (s_activeDecoders.compare_exchange_weak(cur, cur + 1, std::memory_order_acq_rel)) {
            return true;
        }
    }
    return false;
}

void QmlAVHWDevice::releaseSlot()
{
    int cur = s_activeDecoders.load(std::memory_order_relaxed);
    while (cur > 0) {
        if (s_activeDecoders.compare_exchange_weak(cur, cur - 1, std::memory_order_acq_rel)) {
            return;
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
