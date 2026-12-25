#ifndef QMLAVHWOUTPUT_H
#define QMLAVHWOUTPUT_H

#include <QAbstractVideoBuffer>
#include <QVariantList>

#include "qmlavutils.h"
#include "qmlavformat.h"

extern "C" {
#include <libavutil/hwcontext.h>
}

// Hardware decoding devices, opened once and shared by all streams, with slot cap and reset support.
class QmlAVHWDevice
{
public:
    static AVHWDeviceType autoType();
    static void setProbedType(AVHWDeviceType type);
    static bool hasProbedType();
    static AVBufferRef *acquire(AVHWDeviceType type);
    static void invalidate(AVHWDeviceType type);
    static void setMaxActiveDecoders(int maxDecoders);
    static int maxActiveDecoders();
    static int activeDecoders();
    static bool canAcquireSlot(bool priority = false);
    static bool tryAcquireSlot(bool priority = false);
    static void releaseSlot();
    static void reportAllocationFailure();
    static bool isVramGuardActive();
    static void setSharedScope(const QString &scopeKey, int auxiliaryId);
    static void cleanupSharedProcess();
    static void updateWindowLayout(int layoutIndex, const QString &layoutName, bool fullScreen = false);
    static QVariantList activeWindows();
    static int refreshSharedStats();
    static QString displayName(AVHWDeviceType type);
};

class QmlAVHWOutput
{
public:
    enum Type
    {
        TypeUnknown,
        TypeVAAPI_GLX
    };

    QmlAVHWOutput() { }
    virtual ~QmlAVHWOutput() { }

    QmlAVHWOutput(const QmlAVHWOutput &other) = delete;
    QmlAVHWOutput &operator=(const QmlAVHWOutput &other) = delete;

    virtual Type type() const = 0;
    virtual QmlAVPixelFormat pixelFormat() const = 0;
    virtual QAbstractVideoBuffer::HandleType handleType() const = 0;
    virtual QVariant handle(const AVFramePtr &avFrame) = 0;
};

#if defined(__linux__) && !defined(__ANDROID__)
#include <QEvent> // Must be included first due to conflict with X11/X.h
#include <GL/glx.h>

class QmlAVHWOutput_VAAPI_GLX final : public QmlAVHWOutput
{
public:
    QmlAVHWOutput_VAAPI_GLX();
    ~QmlAVHWOutput_VAAPI_GLX() override;

    Type type() const override { return TypeVAAPI_GLX; }
    QmlAVPixelFormat pixelFormat() const override { return AV_PIX_FMT_BGR32; }
    QAbstractVideoBuffer::HandleType handleType() const override { return QAbstractVideoBuffer::GLTextureHandle; }
    QVariant handle(const AVFramePtr &avFrame) override;

private:
    Display *m_glxDisplay;
    GLuint m_glTexture;    // Resulting GL texture
    Pixmap m_x11Pixmap;    // Target X11 pixmap for vaPutSurface()
    GLXPixmap m_glXPixmap; // Associated GLX pixmap for glXBindTexImageEXT()

    PFNGLXBINDTEXIMAGEEXTPROC m_glXBindTexImageEXT;
    PFNGLXRELEASETEXIMAGEEXTPROC m_glXReleaseTexImageEXT;
};
#endif

#endif // QMLAVHWOUTPUT_H
