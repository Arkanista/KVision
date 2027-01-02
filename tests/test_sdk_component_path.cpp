// Regression test for SDK component layout classification and NET_DVR_LOCAL_SDK_PATH
// length budgeting. HCCore.dll (Core_GetComPath) unconditionally appends "HCNetSDKCom/"
// to NET_DVR_LOCAL_SDK_PATH::sPath, so sPath must point at the parent folder holding
// HCNetSDK.dll. See issue #20 (SDK error 113 when launched from a network share).
#include "sdkcomponentpath.h"

#include <cstdio>

static int s_failed = 0;
#define CHECK(cond) \
    do { if (!(cond)) { ++s_failed; std::printf("FAILED %s:%d  %s\n", __func__, __LINE__, #cond); } } while (0)

int main()
{
    CHECK(resolveSdkBasePathLayout(true, true) == SdkComponentLayout::SubfolderCom);
    CHECK(resolveSdkBasePathLayout(true, false) == SdkComponentLayout::SubfolderCom);
    CHECK(resolveSdkBasePathLayout(false, true) == SdkComponentLayout::FlatRoot);
    CHECK(resolveSdkBasePathLayout(false, false) == SdkComponentLayout::Missing);

    // SubfolderCom appends "\HCNetSDKCom\HCGeneralCfgMgr.dll" (32 bytes) inside MAX_PATH (260).
    CHECK(kSdkComGeneralCfgSuffixLen == 32);
    CHECK(kSdkRootGeneralCfgSuffixLen == 20);
    CHECK(!sdkBasePathFits(0, false, SdkComponentLayout::SubfolderCom));
    CHECK(sdkBasePathFits(227, false, SdkComponentLayout::SubfolderCom));  // 227 + 32 = 259 < 260
    CHECK(!sdkBasePathFits(228, false, SdkComponentLayout::SubfolderCom)); // 228 + 32 = 260 (overflow)
    CHECK(sdkBasePathFits(228, true, SdkComponentLayout::SubfolderCom));   // 227 + 32 = 259 < 260
    CHECK(!sdkBasePathFits(229, true, SdkComponentLayout::SubfolderCom));  // 228 + 32 = 260 (overflow)

    // FlatRoot appends "\HCGeneralCfgMgr.dll" (20 bytes) inside MAX_PATH (260).
    CHECK(sdkBasePathFits(239, false, SdkComponentLayout::FlatRoot));  // 239 + 20 = 259 < 260
    CHECK(!sdkBasePathFits(240, false, SdkComponentLayout::FlatRoot)); // 240 + 20 = 260 (overflow)
    CHECK(sdkBasePathFits(240, true, SdkComponentLayout::FlatRoot));   // 239 + 20 = 259 < 260
    CHECK(!sdkBasePathFits(255, false, SdkComponentLayout::FlatRoot));
    CHECK(!sdkBasePathFits(256, true, SdkComponentLayout::FlatRoot));

    return s_failed == 0 ? 0 : 1;
}
