// Regression test for NET_DVR_LOCAL_SDK_PATH selection: HCNetSDKCom contains
// the component DLLs (HCGeneralCfgMgr.dll, ...), so it must win over the parent
// folder that contains HCNetSDK.dll. See issue #20 (status checks failing with
// SDK error 113 when launched from a network share).
#include "sdkcomponentpath.h"

#include <cstdio>

static int s_failed = 0;
#define CHECK(cond) \
    do { if (!(cond)) { ++s_failed; std::printf("FAILED %s:%d  %s\n", __func__, __LINE__, #cond); } } while (0)

int main()
{
    CHECK(chooseSdkComponentDir(true, true) == SdkComponentDir::Components);
    CHECK(chooseSdkComponentDir(false, true) == SdkComponentDir::Parent);
    CHECK(chooseSdkComponentDir(true, false) == SdkComponentDir::Components);
    CHECK(chooseSdkComponentDir(false, false) == SdkComponentDir::Missing);
    return s_failed == 0 ? 0 : 1;
}
