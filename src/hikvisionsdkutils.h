#ifndef HIKVISIONSDKUTILS_H
#define HIKVISIONSDKUTILS_H

// Shared cross-platform Hikvision SDK helpers (MSVC C++17 & Linux safe).
// Centralizes SDK initialization, logical->physical channel mapping,
// AES-128 stream encryption key application, and PCM sample-rate detection.

#include "hcnetsdk_compat.h"
#include "hikvisionmanager.h"
#include "hikvisionsdkopenssl.h"

#include <QByteArray>
#include <QDebug>
#include <QtGlobal>
#include <atomic>
#include <cstring>
#include <mutex>

inline void hikvisionEnsureSdkInitialized()
{
    if (HikvisionManager *mgr = HikvisionManager::instance()) {
        mgr->ensureInitialized();
    } else {
        static std::once_flag s_fallbackInitOnce;
        std::call_once(s_fallbackInitOnce, []() {
            hikvisionConfigureSdkOpenSsl();
            NET_DVR_Init();
        });
    }
}

inline int hikvisionComputeSdkChannel(int logicalChannelId, int ipChanNum, int chanNum, int startDChan, int startChan)
{
    const int safeStartChan = startChan > 0 ? startChan : 1;
    if (chanNum == 0 && ipChanNum > 0 && startDChan > 0 && logicalChannelId < startDChan) {
        // Pure NVR (only IP cameras)
        return logicalChannelId + startDChan - 1;
    }
    if (chanNum > 0 && logicalChannelId > chanNum && startDChan > 0 && logicalChannelId < startDChan) {
        // Hybrid DVR: IP camera requested (channel ID > analog channels)
        return startDChan + (logicalChannelId - chanNum) - 1;
    }
    if (chanNum > 0 && logicalChannelId <= chanNum) {
        // DVR: analog camera requested
        return logicalChannelId + safeStartChan - 1;
    }
    return logicalChannelId;
}

inline int hikvisionComputeSdkChannel(int logicalChannelId, const NET_DVR_DEVICEINFO_V40 &devInfo)
{
    const int ipChanNum = static_cast<int>(devInfo.struDeviceV30.byIPChanNum)
                        + (static_cast<int>(devInfo.struDeviceV30.byHighDChanNum) << 8);
    const int chanNum = static_cast<int>(devInfo.struDeviceV30.byChanNum);
    const int startDChan = static_cast<int>(devInfo.struDeviceV30.byStartDChan);
    const int startChan = static_cast<int>(devInfo.struDeviceV30.byStartChan);
    return hikvisionComputeSdkChannel(logicalChannelId, ipChanNum, chanNum, startDChan, startChan);
}

// Hikvision "Stream Encryption" (Hik-Connect verification code) is AES-128.
// PlayM4 must receive the key after PlayM4_OpenStream and before PlayM4_Play.
// The key is copied into a zero-padded 16-byte buffer and wiped immediately after.
inline bool hikvisionApplyStreamKey(LONG port, const QByteArray &key, const char *logTag = "[HikSDK]")
{
    if (key.isEmpty() || port < 0) {
        return true;
    }
    constexpr int kKeyBytes = 16; // 128 bit
    if (key.size() > kKeyBytes) {
        qWarning() << logTag << "Stream key longer than 16 bytes; extra characters are ignored.";
    }
    char keyBuf[kKeyBytes + 1];
    std::memset(keyBuf, 0, sizeof(keyBuf));
    std::memcpy(keyBuf, key.constData(), static_cast<size_t>(qMin(key.size(), kKeyBytes)));
    const bool ok = PlayM4_SetSecretKey(port, 1, keyBuf, kKeyBytes * 8) != FALSE;
    std::memset(keyBuf, 0, sizeof(keyBuf));
    if (!ok) {
        qWarning() << logTag << "PlayM4_SetSecretKey FAILED. PlayM4 error:" << PlayM4_GetLastError(port);
    } else {
        qDebug() << logTag << "PlayM4_SetSecretKey OK - encrypted stream will be decrypted";
    }
    return ok;
}

inline int hikvisionDetectPcmSampleRate(long nSize, long nStamp, long frameRate, std::atomic<long> &lastAudioStamp)
{
    if (nSize == 640 || nSize == 320) {
        return 8000;
    }
    if (nSize == 2048 || nSize == 1024) {
        return 16000;
    }

    const long prevStamp = lastAudioStamp.exchange(nStamp);
    if (prevStamp > 0 && nStamp > prevStamp) {
        const long delta = nStamp - prevStamp;
        if (delta > 0 && delta < 200) {
            const double dynRate = static_cast<double>(nSize) * 500.0 / delta;
            if (dynRate > 7000 && dynRate < 9000) return 8000;
            if (dynRate > 10000 && dynRate < 12000) return 11025;
            if (dynRate > 14000 && dynRate < 18000) return 16000;
            if (dynRate > 20000 && dynRate < 24000) return 22050;
            if (dynRate > 28000 && dynRate < 36000) return 32000;
            if (dynRate > 40000 && dynRate < 46000) return 44100;
            if (dynRate > 46000 && dynRate < 50000) return 48000;
        }
    }

    if (frameRate >= 8000 && frameRate <= 48000) {
        return static_cast<int>(frameRate);
    }
    return 0;
}

#endif // HIKVISIONSDKUTILS_H
