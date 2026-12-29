#if !defined(_WIN32) && !defined(ANDROID)

#include "hcnetsdk_compat.h"

#include <QCoreApplication>
#include <QDebug>
#include <QDir>
#include <QStringList>

#include <cstring>
#include <dlfcn.h>
#include <mutex>

// Lazy runtime loader for Hikvision libPlayCtrl.so on Linux/Unix.
// libPlayCtrl.so pulls in libSuperRender.so whose static constructor calls
// XOpenDisplay(NULL) before main() and prints "*******XOpenDisplay Fail *******"
// to stdout when DISPLAY is unset — breaking headless CLI (--json) over SSH.
// Loading libPlayCtrl.so on first PlayM4_* call keeps headless CLI completely
// clean while HikvisionManager's background PlayM4_GetPort/FreePort pre-warm
// still loads it immediately during GUI startup (before encrypted viewports).

namespace {

void *loadPlayCtrlHandle()
{
    static std::once_flag s_once;
    static void *s_handle = nullptr;

    std::call_once(s_once, []() {
        // First rely on the executable's DT_RPATH ($ORIGIN/../src/hikvision_sdk/lib or /usr/lib/kvision).
        s_handle = dlopen("libPlayCtrl.so", RTLD_LAZY | RTLD_LOCAL);
        if (s_handle) {
            return;
        }
        const char *rawErr = dlerror();
        const QString firstErr = QString::fromLocal8Bit(rawErr ? rawErr : "unknown error");

        const QString appDir = QCoreApplication::applicationDirPath();
        const QStringList candidates = {
            QDir(appDir).filePath(QStringLiteral("../lib/kvision/libPlayCtrl.so")),
            QDir(appDir).filePath(QStringLiteral("../lib64/kvision/libPlayCtrl.so")),
            QDir(appDir).filePath(QStringLiteral("../src/hikvision_sdk/lib/libPlayCtrl.so")),
            QDir(appDir).filePath(QStringLiteral("libPlayCtrl.so")),
        };
        for (const QString &path : candidates) {
            const QByteArray localPath = QDir::cleanPath(path).toLocal8Bit();
            s_handle = dlopen(localPath.constData(), RTLD_LAZY | RTLD_LOCAL);
            if (s_handle) {
                return;
            }
        }
        qWarning().noquote() << "[Hikvision] Failed to load libPlayCtrl.so:" << firstErr;
    });

    return s_handle;
}

template <typename Fn>
Fn resolvePlayM4(const char *symbolName)
{
    void *handle = loadPlayCtrlHandle();
    if (!handle) {
        return nullptr;
    }
    void *sym = dlsym(handle, symbolName);
    if (!sym) {
        qWarning().noquote() << "[Hikvision] Missing symbol in libPlayCtrl.so:" << symbolName;
        return nullptr;
    }
    Fn fn = nullptr;
    static_assert(sizeof(fn) == sizeof(sym), "Function pointer size mismatch");
    std::memcpy(&fn, &sym, sizeof(fn));
    return fn;
}

template <typename Fn>
Fn cachedPlayM4(std::once_flag &once, Fn &slot, const char *symbolName)
{
    std::call_once(once, [&slot, symbolName]() {
        slot = resolvePlayM4<Fn>(symbolName);
    });
    return slot;
}

} // namespace

#define KVISION_PLAYM4_CALL_BOOL(Name, Params, Args)                 \
    PLAYM4_API BOOL Name Params                                      \
    {                                                                \
        using Fn = BOOL(*) Params;                                   \
        static std::once_flag s_once;                                \
        static Fn s_fn = nullptr;                                    \
        Fn fn = cachedPlayM4(s_once, s_fn, #Name);                   \
        return fn ? fn Args : FALSE;                                 \
    }

#define KVISION_PLAYM4_CALL_DWORD(Name, Params, Args)                \
    PLAYM4_API DWORD Name Params                                     \
    {                                                                \
        using Fn = DWORD(*) Params;                                  \
        static std::once_flag s_once;                                \
        static Fn s_fn = nullptr;                                    \
        Fn fn = cachedPlayM4(s_once, s_fn, #Name);                   \
        return fn ? fn Args : 0;                                     \
    }

KVISION_PLAYM4_CALL_BOOL(PlayM4_Play, (LONG nPort, HWND hWnd), (nPort, hWnd))
KVISION_PLAYM4_CALL_BOOL(PlayM4_Stop, (LONG nPort), (nPort))
KVISION_PLAYM4_CALL_BOOL(PlayM4_Pause, (LONG nPort, DWORD nPause), (nPort, nPause))
KVISION_PLAYM4_CALL_BOOL(PlayM4_Fast, (LONG nPort), (nPort))
KVISION_PLAYM4_CALL_BOOL(PlayM4_SetVolume, (LONG nPort, WORD nVolume), (nPort, nVolume))
KVISION_PLAYM4_CALL_BOOL(PlayM4_StopSound, (), ())
KVISION_PLAYM4_CALL_BOOL(PlayM4_PlaySound, (LONG nPort), (nPort))
KVISION_PLAYM4_CALL_BOOL(PlayM4_OpenStream, (LONG nPort, PBYTE pFileHeadBuf, DWORD nSize, DWORD nBufPoolSize), (nPort, pFileHeadBuf, nSize, nBufPoolSize))
KVISION_PLAYM4_CALL_BOOL(PlayM4_InputData, (LONG nPort, PBYTE pBuf, DWORD nSize), (nPort, pBuf, nSize))
KVISION_PLAYM4_CALL_BOOL(PlayM4_CloseStream, (LONG nPort), (nPort))
KVISION_PLAYM4_CALL_BOOL(PlayM4_SetDecCallBack, (LONG nPort, void (*DecCBFun)(long nPort, char *pBuf, long nSize, FRAME_INFO *pFrameInfo, long nReserved1, long nReserved2)), (nPort, DecCBFun))
KVISION_PLAYM4_CALL_BOOL(PlayM4_SetStreamOpenMode, (LONG nPort, DWORD nMode), (nPort, nMode))
KVISION_PLAYM4_CALL_DWORD(PlayM4_GetFileHeadLength, (), ())
KVISION_PLAYM4_CALL_DWORD(PlayM4_GetLastError, (LONG nPort), (nPort))
KVISION_PLAYM4_CALL_BOOL(PlayM4_PlaySoundShare, (LONG nPort), (nPort))
KVISION_PLAYM4_CALL_BOOL(PlayM4_StopSoundShare, (LONG nPort), (nPort))
KVISION_PLAYM4_CALL_DWORD(PlayM4_GetSourceBufferRemain, (LONG nPort), (nPort))
KVISION_PLAYM4_CALL_BOOL(PlayM4_SetDisplayBuf, (LONG nPort, DWORD nNum), (nPort, nNum))
KVISION_PLAYM4_CALL_BOOL(PlayM4_SetDecCBStream, (LONG nPort, DWORD nStream), (nPort, nStream))
KVISION_PLAYM4_CALL_BOOL(PlayM4_SetAudioCallBack, (LONG nPort, void (*funAudio)(long nPort, char *pAudioBuf, long nSize, long nStamp, long nType, long nUser), long nUser), (nPort, funAudio, nUser))
KVISION_PLAYM4_CALL_BOOL(PlayM4_SetSecretKey, (LONG nPort, LONG lKeyType, char *pSecretKey, LONG lKeyLen), (nPort, lKeyType, pSecretKey, lKeyLen))
KVISION_PLAYM4_CALL_BOOL(PlayM4_GetPort, (LONG *nPort), (nPort))
KVISION_PLAYM4_CALL_BOOL(PlayM4_ResetSourceBuffer, (LONG nPort), (nPort))
KVISION_PLAYM4_CALL_BOOL(PlayM4_GetSystemTime, (LONG nPort, PLAYM4_SYSTEM_TIME *pstSystemTime), (nPort, pstSystemTime))
KVISION_PLAYM4_CALL_BOOL(PlayM4_FreePort, (LONG nPort), (nPort))

#undef KVISION_PLAYM4_CALL_BOOL
#undef KVISION_PLAYM4_CALL_DWORD

#endif // !defined(_WIN32) && !defined(ANDROID)
