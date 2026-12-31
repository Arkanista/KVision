#ifndef HIKVISIONSDKOPENSSL_H
#define HIKVISIONSDKOPENSSL_H

// On Linux, the Hikvision SDK ships its own OpenSSL 1.1 (libcrypto.so.1.1 / libssl.so.1.1). They are
// kept in a private "hik-openssl" folder next to libhcnetsdk.so instead of beside it: Qt finds
// OpenSSL by scanning the folders of already-loaded libraries, and when it picked these 1.1 copies
// over the system OpenSSL 3 every HTTPS request failed ("TLS initialization failed").
//
// On Windows, launching a portable build from an SMB/UNC share or a shortcut with a different
// working directory can prevent HCNetSDK.dll from locating HCNetSDKCom\ and its OpenSSL DLLs.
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
#include <mutex>
#include <string>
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

        auto toAnsi = [](const std::wstring &src, char *dst, size_t dstSize) -> bool {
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
            const int written = WideCharToMultiByte(CP_ACP, 0, effective.c_str(), static_cast<int>(effective.size()),
                                                    dst, static_cast<int>(dstSize - 1), nullptr, nullptr);
            if (written <= 0) {
                return false;
            }
            dst[written] = '\0';
            return true;
        };

        auto fileExists = [](const std::wstring &path) -> bool {
            const DWORD attrs = GetFileAttributesW(path.c_str());
            return attrs != INVALID_FILE_ATTRIBUTES && (attrs & FILE_ATTRIBUTE_DIRECTORY) == 0;
        };

        NET_DVR_LOCAL_SDK_PATH sdkPath;
        std::memset(&sdkPath, 0, sizeof(sdkPath));
        if (toAnsi(dirW, sdkPath.sPath, sizeof(sdkPath.sPath))) {
            NET_DVR_SetSDKInitCfg(NET_SDK_INIT_CFG_SDK_PATH, &sdkPath);
        }

        const wchar_t *cryptoCandidates[] = { L"\\libcrypto-1_1-x64.dll", L"\\libeay32.dll" };
        for (const wchar_t *name : cryptoCandidates) {
            const std::wstring candidate = dirW + name;
            if (fileExists(candidate) && toAnsi(candidate, cryptoPath, sizeof(cryptoPath))) {
                NET_DVR_SetSDKInitCfg(NET_SDK_INIT_CFG_LIBEAY_PATH, cryptoPath);
                break;
            }
        }

        const wchar_t *sslCandidates[] = { L"\\libssl-1_1-x64.dll", L"\\ssleay32.dll" };
        for (const wchar_t *name : sslCandidates) {
            const std::wstring candidate = dirW + name;
            if (fileExists(candidate) && toAnsi(candidate, sslPath, sizeof(sslPath))) {
                NET_DVR_SetSDKInitCfg(NET_SDK_INIT_CFG_SSLEAY_PATH, sslPath);
                break;
            }
        }
    });
#endif
}

#endif // HIKVISIONSDKOPENSSL_H
