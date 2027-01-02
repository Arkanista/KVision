#ifndef HIKVISIONSDKOPENSSL_H
#define HIKVISIONSDKOPENSSL_H

// On Linux, the Hikvision SDK ships its own OpenSSL 1.1 (libcrypto.so.1.1 / libssl.so.1.1). They are
// kept in a private "hik-openssl" folder next to libhcnetsdk.so instead of beside it: Qt finds
// OpenSSL by scanning the folders of already-loaded libraries, and when it picked these 1.1 copies
// over the system OpenSSL 3 every HTTPS request failed ("TLS initialization failed").
//
// On Windows, HCCore.dll (SetSDKInitCfg / Core_GetComPath) stores NET_DVR_LOCAL_SDK_PATH::sPath
// with a trailing '/' and unconditionally appends "HCNetSDKCom/" when loading component DLLs
// (HCGeneralCfgMgr.dll, HCCoreDevCfg.dll, ...). Passing HCNetSDKCom itself doubles the subfolder
// path and breaks loading with SDK error 113 even on local drives. In addition, HCNetSDK.dll uses
// LoadLibraryExA with a 260-byte ANSI buffer, so on SMB/UNC shares without 8.3 short names or with
// different working directories, component loading can fail. We therefore pass the parent folder
// containing HCNetSDK.dll, add it to the DLL search path with SetDllDirectoryW, validate CP_ACP
// conversion and path length, and preload key modules via Unicode LoadLibraryExW before Init.
//
// Call hikvisionConfigureSdkOpenSsl() before NET_DVR_Init(); it tells the SDK where its modules
// and OpenSSL libraries live.

#include "hcnetsdk_compat.h"

#if defined(__linux__)
#include <cstdio>
#include <dlfcn.h>
#include <mutex>
#include <string>
#elif defined(_WIN32)
#include <cstring>
#include <initializer_list>
#include <mutex>
#include <string>
#include <QDebug>
#include <QString>
#include "sdkcomponentpath.h"
#endif

inline void hikvisionConfigureSdkOpenSsl()
{
#if defined(__linux__)
    static std::once_flag once;
    std::call_once(once, []() {
        // The SDK keeps these pointers, so the buffers must outlive the call.
        static char cryptoPath[4096];
        static char sslPath[4096];

        Dl_info info{};
        if (!dladdr(reinterpret_cast<void *>(&NET_DVR_Init), &info) || !info.dli_fname) {
            return;
        }
        std::string dir(info.dli_fname);
        const std::string::size_type slash = dir.rfind('/');
        if (slash == std::string::npos) {
            return;
        }
        dir.resize(slash);
        dir += "/hik-openssl";
        std::snprintf(cryptoPath, sizeof cryptoPath, "%s/libcrypto.so.1.1", dir.c_str());
        std::snprintf(sslPath, sizeof sslPath, "%s/libssl.so.1.1", dir.c_str());

        // Load libcrypto 1.1 privately first, so libssl.so.1.1's dependency on it is satisfied by
        // soname wherever the SDK loads libssl from. RTLD_LOCAL keeps its symbols out of Qt's way.
        if (!dlopen(cryptoPath, RTLD_NOW | RTLD_LOCAL)) {
            return; // Not bundled here (e.g. a distro SDK package): leave the SDK defaults.
        }
        NET_DVR_SetSDKInitCfg(NET_SDK_INIT_CFG_LIBEAY_PATH, cryptoPath);
        NET_DVR_SetSDKInitCfg(NET_SDK_INIT_CFG_SSLEAY_PATH, sslPath);
    });
#elif defined(_WIN32)
    static std::once_flag once;
    std::call_once(once, []() {
        // The SDK keeps these pointers, so the buffers must outlive the call.
        static char cryptoPath[4096];
        static char sslPath[4096];

        auto toQString = [](const std::wstring &value) { return QString::fromStdWString(value); };

        auto formatWinError = [](DWORD err) -> QString {
            LPWSTR msgBuf = nullptr;
            const DWORD flags = FORMAT_MESSAGE_ALLOCATE_BUFFER | FORMAT_MESSAGE_FROM_SYSTEM | FORMAT_MESSAGE_IGNORE_INSERTS;
            const DWORD msgLen = FormatMessageW(flags, nullptr, err, 0, reinterpret_cast<LPWSTR>(&msgBuf), 0, nullptr);
            QString text;
            if (msgLen > 0 && msgBuf) {
                text = QString::fromWCharArray(msgBuf, static_cast<int>(msgLen)).trimmed();
            }
            if (msgBuf) {
                LocalFree(msgBuf);
            }
            return text;
        };

        auto fileExists = [](const std::wstring &path) -> bool {
            const DWORD attrs = GetFileAttributesW(path.c_str());
            return attrs != INVALID_FILE_ATTRIBUTES && (attrs & FILE_ATTRIBUTE_DIRECTORY) == 0;
        };

        HMODULE hMod = GetModuleHandleW(L"HCNetSDK.dll");
        if (!hMod) {
            return;
        }
        wchar_t modPathW[4096] = {};
        const DWORD len = GetModuleFileNameW(hMod, modPathW, static_cast<DWORD>(sizeof(modPathW) / sizeof(modPathW[0])));
        if (len == 0 || len >= static_cast<DWORD>(sizeof(modPathW) / sizeof(modPathW[0]))) {
            return;
        }

        std::wstring dirW(modPathW, len);
        const std::wstring::size_type slash = dirW.find_last_of(L"\\/");
        if (slash == std::wstring::npos) {
            return;
        }
        dirW.resize(slash);
        if (dirW.size() == 2 && dirW[1] == L':') {
            dirW.push_back(L'\\');
        }

        qInfo().noquote() << "[Hikvision] HCNetSDK.dll dir:" << toQString(dirW);

        // Make the SDK root folder searchable for dependent DLLs (HCCore.dll, OpenSSL DLLs)
        // without mutating the process working directory.
        if (!SetDllDirectoryW(dirW.c_str())) {
            const DWORD err = GetLastError();
            qWarning().noquote() << "[Hikvision] SetDllDirectoryW(" << toQString(dirW) << ") failed, Win32 error:"
                                 << err << formatWinError(err);
        }

        const std::wstring componentsDirW = (dirW.back() == L'\\' || dirW.back() == L'/')
            ? (dirW + L"HCNetSDKCom")
            : (dirW + L"\\HCNetSDKCom");
        const std::wstring dirPrefixW = (dirW.back() == L'\\' || dirW.back() == L'/') ? dirW : (dirW + L"\\");
        const std::wstring generalCfgInComponents = componentsDirW + L"\\HCGeneralCfgMgr.dll";
        const std::wstring generalCfgInRoot = dirPrefixW + L"HCGeneralCfgMgr.dll";

        const SdkComponentLayout layout =
            resolveSdkBasePathLayout(fileExists(generalCfgInComponents), fileExists(generalCfgInRoot));
        if (layout == SdkComponentLayout::Missing) {
            qWarning().noquote() << "[Hikvision] HCGeneralCfgMgr.dll not found next to HCNetSDK.dll or in HCNetSDKCom;"
                                    " check that the full SDK runtime (including HCNetSDKCom) is deployed.";
        } else {
            qInfo().noquote() << "[Hikvision] SDK component layout:"
                              << (layout == SdkComponentLayout::SubfolderCom ? "HCNetSDKCom subfolder" : "flat root");
        }

        auto toAnsi = [&](const std::wstring &src, char *dst, size_t dstSize, const char *label) -> bool {
            if (dstSize == 0) {
                return false;
            }
            // Prefer the 8.3 DOS short path when available so paths containing characters outside
            // the active ANSI code page still work with HCNetSDK's char* initialization APIs.
            std::wstring effective = src;
            wchar_t shortBuf[4096] = {};
            const DWORD shortLen = GetShortPathNameW(src.c_str(), shortBuf, static_cast<DWORD>(sizeof(shortBuf) / sizeof(shortBuf[0])));
            if (shortLen > 0 && shortLen < static_cast<DWORD>(sizeof(shortBuf) / sizeof(shortBuf[0]))) {
                effective.assign(shortBuf, shortLen);
            }
            BOOL usedDefaultChar = FALSE;
            const int written = WideCharToMultiByte(CP_ACP, 0, effective.c_str(), static_cast<int>(effective.size()),
                                                    dst, static_cast<int>(dstSize - 1), nullptr, &usedDefaultChar);
            if (written <= 0) {
                const DWORD err = GetLastError();
                qWarning().noquote() << "[Hikvision] Failed to convert" << label << "to ANSI path:"
                                     << toQString(effective) << "Win32 error:" << err << formatWinError(err);
                return false;
            }
            if (usedDefaultChar) {
                qWarning().noquote() << "[Hikvision]" << label
                                     << "contains characters outside the active Windows ANSI code page and the share did not return an 8.3 short path:"
                                     << toQString(effective)
                                     << "- please run KVision from an ASCII path or a local drive.";
                dst[0] = '\0';
                return false;
            }
            dst[written] = '\0';
            return true;
        };

        // Preload key SDK DLLs using Unicode LoadLibraryExW before NET_DVR_Init().
        // Handles are intentionally leaked so the modules remain loaded for the process lifetime,
        // avoiding repeated SMB/ANSI resolution inside HCNetSDK.dll and surfacing exact Win32 errors.
        auto preloadModule = [&](const std::wstring &fullPath) -> bool {
            HMODULE loaded = LoadLibraryExW(fullPath.c_str(), nullptr, LOAD_WITH_ALTERED_SEARCH_PATH);
            if (!loaded) {
                const DWORD err = GetLastError();
                qWarning().noquote() << "[Hikvision] Failed to preload SDK module:" << toQString(fullPath)
                                     << "Win32 error:" << err << formatWinError(err);
                return false;
            }
            qInfo().noquote() << "[Hikvision] Preloaded SDK module:" << toQString(fullPath);
            return true;
        };

        auto preloadFirstExisting = [&](std::initializer_list<std::wstring> candidates, const wchar_t *label) {
            for (const std::wstring &candidate : candidates) {
                if (fileExists(candidate)) {
                    preloadModule(candidate);
                    return;
                }
            }
            qWarning().noquote() << "[Hikvision] SDK module not found for preload:" << toQString(label);
        };

        preloadFirstExisting({ dirPrefixW + L"libcrypto-1_1-x64.dll", dirPrefixW + L"libeay32.dll" },
                             L"libcrypto-1_1-x64.dll/libeay32.dll");
        preloadFirstExisting({ dirPrefixW + L"libssl-1_1-x64.dll", dirPrefixW + L"ssleay32.dll" },
                             L"libssl-1_1-x64.dll/ssleay32.dll");
        preloadFirstExisting({ componentsDirW + L"\\libiconv2.dll", dirPrefixW + L"libiconv2.dll" },
                             L"libiconv2.dll");
        preloadFirstExisting({ componentsDirW + L"\\HCCoreDevCfg.dll", dirPrefixW + L"HCCoreDevCfg.dll" },
                             L"HCCoreDevCfg.dll");
        preloadFirstExisting({ componentsDirW + L"\\HCGeneralCfgMgr.dll", dirPrefixW + L"HCGeneralCfgMgr.dll" },
                             L"HCGeneralCfgMgr.dll");

        // NET_DVR_LOCAL_SDK_PATH::sPath MUST point to the parent folder containing HCNetSDK.dll
        // and HCNetSDKCom\, because HCCore.dll appends "HCNetSDKCom/" internally.
        NET_DVR_LOCAL_SDK_PATH sdkPath;
        std::memset(&sdkPath, 0, sizeof(sdkPath));
        if (toAnsi(dirW, sdkPath.sPath, sizeof(sdkPath.sPath), "SDK_PATH")) {
            const std::size_t ansiLen = std::strlen(sdkPath.sPath);
            const bool endsWithSep = (ansiLen > 0 && (sdkPath.sPath[ansiLen - 1] == '\\' || sdkPath.sPath[ansiLen - 1] == '/'));
            if (!sdkBasePathFits(ansiLen, endsWithSep, layout)) {
                qWarning().noquote() << "[Hikvision] SDK_PATH length (" << ansiLen
                                     << ") may exceed HCNetSDK.dll ANSI MAX_PATH (" << kWinMaxPath
                                     << ") once component DLL path is appended:" << QString::fromLocal8Bit(sdkPath.sPath);
            }
            if (!NET_DVR_SetSDKInitCfg(NET_SDK_INIT_CFG_SDK_PATH, &sdkPath)) {
                qWarning().noquote() << "[Hikvision] NET_DVR_SetSDKInitCfg(SDK_PATH," << QString::fromLocal8Bit(sdkPath.sPath)
                                     << ") failed, error:" << NET_DVR_GetLastError();
            } else {
                qInfo().noquote() << "[Hikvision] HCNetSDK base path:" << QString::fromLocal8Bit(sdkPath.sPath);
            }
        }

        const wchar_t *requiredComponents[] = {
            L"HCNetSDK.dll", L"HCCore.dll", L"HCGeneralCfgMgr.dll", L"HCCoreDevCfg.dll",
            L"StreamTransClient.dll", L"SystemTransform.dll", L"libiconv2.dll",
            L"libcrypto-1_1-x64.dll", L"libssl-1_1-x64.dll",
        };
        for (const wchar_t *name : requiredComponents) {
            const std::wstring rootCandidate = dirPrefixW + name;
            const std::wstring comCandidate = componentsDirW + L"\\" + name;
            if (fileExists(rootCandidate)) {
                qInfo().noquote() << "[Hikvision] SDK component:" << toQString(rootCandidate);
            } else if (fileExists(comCandidate)) {
                qInfo().noquote() << "[Hikvision] SDK component:" << toQString(comCandidate);
            } else {
                qWarning().noquote() << "[Hikvision] SDK component missing:" << toQString(name);
            }
        }

        const wchar_t *cryptoCandidates[] = { L"libcrypto-1_1-x64.dll", L"libeay32.dll" };
        for (const wchar_t *name : cryptoCandidates) {
            const std::wstring candidate = dirPrefixW + name;
            if (fileExists(candidate) && toAnsi(candidate, cryptoPath, sizeof(cryptoPath), "LIBEAY_PATH")) {
                if (!NET_DVR_SetSDKInitCfg(NET_SDK_INIT_CFG_LIBEAY_PATH, cryptoPath)) {
                    qWarning().noquote() << "[Hikvision] NET_DVR_SetSDKInitCfg(LIBEAY_PATH,"
                                         << QString::fromLocal8Bit(cryptoPath) << ") failed, error:"
                                         << NET_DVR_GetLastError();
                } else {
                    qInfo().noquote() << "[Hikvision] HCNetSDK LIBEAY_PATH:" << QString::fromLocal8Bit(cryptoPath);
                }
                break;
            }
        }

        const wchar_t *sslCandidates[] = { L"libssl-1_1-x64.dll", L"ssleay32.dll" };
        for (const wchar_t *name : sslCandidates) {
            const std::wstring candidate = dirPrefixW + name;
            if (fileExists(candidate) && toAnsi(candidate, sslPath, sizeof(sslPath), "SSLEAY_PATH")) {
                if (!NET_DVR_SetSDKInitCfg(NET_SDK_INIT_CFG_SSLEAY_PATH, sslPath)) {
                    qWarning().noquote() << "[Hikvision] NET_DVR_SetSDKInitCfg(SSLEAY_PATH,"
                                         << QString::fromLocal8Bit(sslPath) << ") failed, error:"
                                         << NET_DVR_GetLastError();
                } else {
                    qInfo().noquote() << "[Hikvision] HCNetSDK SSLEAY_PATH:" << QString::fromLocal8Bit(sslPath);
                }
                break;
            }
        }
    });
#endif
}

#endif // HIKVISIONSDKOPENSSL_H
