#ifndef HIKVISIONSDKOPENSSL_H
#define HIKVISIONSDKOPENSSL_H

// The Hikvision SDK ships its own OpenSSL 1.1 (libcrypto.so.1.1 / libssl.so.1.1). They are kept in a
// private "hik-openssl" folder next to libhcnetsdk.so instead of beside it: Qt finds OpenSSL by
// scanning the folders of already-loaded libraries, and when it picked these 1.1 copies over the
// system OpenSSL 3 every HTTPS request failed ("TLS initialization failed").
//
// Call hikvisionConfigureSdkOpenSsl() before NET_DVR_Init(); it tells the SDK where its OpenSSL is.

#include "hcnetsdk_compat.h"

#if defined(__linux__)
#include <cstdio>
#include <dlfcn.h>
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
#endif
}

#endif // HIKVISIONSDKOPENSSL_H
