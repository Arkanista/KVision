#pragma once

#include <cstddef>

enum class SdkComponentLayout {
    SubfolderCom,
    FlatRoot,
    Missing
};

inline constexpr std::size_t kSdkMaxFilePath = 256; // NET_SDK_MAX_FILE_PATH in HCNetSDK.h
inline constexpr std::size_t kWinMaxPath = 260;     // Windows MAX_PATH ANSI buffer in HCNetSDK.dll
inline constexpr std::size_t kSdkComGeneralCfgSuffixLen = sizeof("\\HCNetSDKCom\\HCGeneralCfgMgr.dll") - 1;
inline constexpr std::size_t kSdkRootGeneralCfgSuffixLen = sizeof("\\HCGeneralCfgMgr.dll") - 1;

// HCCore.dll (SetSDKInitCfg / Core_GetComPath) stores NET_DVR_LOCAL_SDK_PATH::sPath
// with a trailing '/' and unconditionally appends "HCNetSDKCom/" when loading
// component DLLs (HCGeneralCfgMgr.dll, HCCoreDevCfg.dll, ...).
// Therefore sPath must ALWAYS point to the parent folder that contains HCNetSDK.dll
// and the HCNetSDKCom subfolder — never to HCNetSDKCom itself.
// This helper only classifies how component DLLs are laid out on disk.
inline SdkComponentLayout resolveSdkBasePathLayout(bool hasComSubdirGeneralCfg, bool hasRootGeneralCfg)
{
    if (hasComSubdirGeneralCfg) {
        return SdkComponentLayout::SubfolderCom;
    }
    if (hasRootGeneralCfg) {
        return SdkComponentLayout::FlatRoot;
    }
    return SdkComponentLayout::Missing;
}

inline bool sdkBasePathFits(std::size_t basePathLen,
                            bool hasTrailingSeparator = false,
                            SdkComponentLayout layout = SdkComponentLayout::SubfolderCom)
{
    if (basePathLen == 0 || basePathLen >= kSdkMaxFilePath) {
        return false;
    }
    const std::size_t effectiveLen = hasTrailingSeparator ? (basePathLen - 1) : basePathLen;
    // If the base path has no trailing separator, HCCore.dll appends '/' inside its 256-byte buffer.
    if (!hasTrailingSeparator && (basePathLen + 1) >= kSdkMaxFilePath) {
        return false;
    }
    const std::size_t suffixLen = (layout == SdkComponentLayout::FlatRoot)
        ? kSdkRootGeneralCfgSuffixLen
        : kSdkComGeneralCfgSuffixLen;
    return (effectiveLen + suffixLen) < kWinMaxPath;
}
