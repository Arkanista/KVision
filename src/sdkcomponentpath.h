#pragma once

enum class SdkComponentDir {
    Parent,
    Components,
    Missing
};

// NET_DVR_LOCAL_SDK_PATH::sPath must point at the folder that contains the SDK
// component DLLs (HCGeneralCfgMgr.dll, HCCoreDevCfg.dll, ...), i.e. HCNetSDKCom
// next to HCNetSDK.dll. Some SDK builds keep the components loose next to
// HCNetSDK.dll, so fall back to that folder when HCNetSDKCom is absent.
inline SdkComponentDir chooseSdkComponentDir(bool hasComponents, bool hasParent)
{
    if (hasComponents) {
        return SdkComponentDir::Components;
    }
    if (hasParent) {
        return SdkComponentDir::Parent;
    }
    return SdkComponentDir::Missing;
}
