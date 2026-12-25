# KVision Development Guide & SDK Gotchas

Domain rules, SDK gotchas, troubleshooting runbook, and build/release commands as of **v3.3.0+** (`feat/cli-remote-control`).

---

## 1. Hikvision SDK Domain Rules & Shared Helpers

### A. Logical vs Physical Channel Mapping ([`hikvisionsdkutils.h`](../src/hikvisionsdkutils.h))
Never hand-roll channel math. Always call `hikvisionComputeSdkChannel(...)`, which handles pure NVRs (`byStartDChan`), hybrid DVRs, analog channels (`byStartChan`), and **>256-channel NVRs** via `byHighDChanNum`:
```cpp
const int ipChanNum = static_cast<int>(devInfo.struDeviceV30.byIPChanNum)
                    + (static_cast<int>(devInfo.struDeviceV30.byHighDChanNum) << 8);
```

### B. Private OpenSSL 1.1 Isolation on Linux ([`hikvisionsdkopenssl.h`](../src/hikvisionsdkopenssl.h))
* Hikvision's bundled `libcrypto.so.1.1` and `libssl.so.1.1` **must stay inside `hik-openssl/`** next to `libhcnetsdk.so`.
* Placing them next to `libhcnetsdk.so` breaks Qt TLS on OpenSSL 3 systems (`TLS initialization failed`).
* `main.cpp` invokes `QSslSocket::supportsSsl()` before SDK init, and `hikvisionEnsureSdkInitialized()` calls `hikvisionConfigureSdkOpenSsl()` (loading `libcrypto.so.1.1` with `RTLD_LOCAL`) before `NET_DVR_Init()`.

### C. Encrypted Streams (`streamKey`, AES-128)
* Always call `hikvisionApplyStreamKey(port, key, logTag)` **after** `PlayM4_OpenStream` and **before** `PlayM4_Play`. The key buffer is zero-padded to 16 bytes and wiped immediately afterward.

### D. Linux Lazy `libPlayCtrl.so` Loading ([`playctrl_loader.cpp`](../src/playctrl_loader.cpp))
* On Linux/Unix, `libPlayCtrl.so` pulls in `libSuperRender.so`, whose static constructor calls `XOpenDisplay(NULL)` before `main()` and writes `*******XOpenDisplay Fail *******` to stdout whenever `DISPLAY` is unset — breaking headless SSH CLI output and `--json` pipes.
* `CMakeLists.txt` compiles `src/playctrl_loader.cpp` on `UNIX AND NOT ANDROID` and links `hcnetsdk ${CMAKE_DL_LIBS}` instead of `PlayCtrl`. All 23 `PlayM4_*` calls are resolved lazily via thread-safe `std::call_once` + `dlopen("libPlayCtrl.so", RTLD_LAZY | RTLD_LOCAL)`.
* In GUI mode, `HikvisionManager`'s background init thread still calls `PlayM4_GetPort` / `PlayM4_FreePort` right after `NET_DVR_Init()`, pre-warming `libPlayCtrl.so` before encrypted live streams or archive playback start. Windows and Android keep direct `PlayCtrl` linking unchanged.

### E. Common SDK Error Codes

| Code | Constant | Meaning | Action |
| :--- | :--- | :--- | :--- |
| `1` | `NET_DVR_PASSWORD_ERROR` | Bad credentials | Re-authenticate in NVR settings. |
| `7` | `NET_DVR_NETWORK_RECV_TIMEOUT` | Timeout | Check IP/port/firewall. |
| `17` | `NET_DVR_PARAMETER_ERROR` | Invalid struct parameter | Ensure `dwSize` is initialized. |
| `23` | `NET_DVR_CHANNEL_ERROR` | Channel does not exist | Use `hikvisionComputeSdkChannel()`. |
| `29` | `NET_DVR_NOOPRAGH` | Permission denied | Verify NVR user permissions. |
| `34` | `NET_DVR_NOSUPPORT` | Not supported | Fall back to ISAPI or RTSP. |
| `41` | `NET_DVR_MAX_USERNUM_ERROR` | Too many sessions | Use `HikvisionManager::loginShared()`. |

---

## 2. Diagnostic & Troubleshooting Runbook

* **RTSP Black Screen / Infinite Spinner**: Verify `rtsp://user:pass@ip:port/Streaming/Channels/[ch]01` (Main) or `...02` (Sub), try TCP/UDP transport, and run with `--verbose` (or enable diagnostic log file in Settings -> `<config_dir>/log/kvision_diagnostic.log`).
* **Archive Error 23**: Confirm logical vs physical channel via `hikvisionComputeSdkChannel()`.
* **High Memory After 24h**: Verify `Context::trimMemory()` runs on layout changes and `PACKETS_LIMIT` (64) / `VIDEO_FRAMES_LIMIT` (8) remain intact.
* **Auxiliary Window Won't Open**: Check `auxiliaryLimit` (0–3) and stale `QLockFile` locks (`*-aux-slot-*.lock`) in OS temp dir.
* **Testing Without Real Config**: Use `--demo` (isolated temp INI + sample feeds + virtual PTZ).

### Key `v3.3.0-beta.1` Gotchas
1. **X11 header macro pollution (`Bool`, `Unsorted`)**: `qmlavhwoutput.h` includes `<GL/glx.h>` → `<X11/Xlib.h>`. Always include Qt headers **before** `#include "qmlavhwoutput.h"` (and `#undef Bool` if needed).
2. **Linux `procfs` `st_size == 0` with `QTextStream::atEnd()`**: Files like `/proc/<pid>/fdinfo/*` report size `0`, so `QTextStream(&f).atEnd()` immediately returns `true` before reading a line. Always use `QFile::readAll()` + `.split('\n')`.
3. **Qt 5 `QQmlEngine::retranslate()` safety**: Store translatable static lists and `Repeater` models with `QT_TR_NOOP(...)`, resolve `qsTr(...)` inside delegates, and delay `retranslate()` slightly (e.g. `60ms`) so open Settings/changelog views do not freeze or crash on language switch.
4. **Auxiliary QML LIFO `Component.onCompleted` order**: Explicitly call `loadGeneralSettings()` and `maybeStartGpuProbe()` rather than relying on sibling `Settings` initialization order.
5. **Window size persistence**: Debounce normal-window geometry saves gated to `Window.Windowed` instead of using deprecated QML `Binding` blocks without `restoreMode`.
6. **Layout naming consistency**: Always resolve display names with `rootWindow.formatLayoutViewLabel(index, model)` so default NVR layouts show the recorder name instead of generic fallback labels.

---

## 3. Build, Test, Translate & Package Commands

```bash
# 1. Configure & Build (runs 25 unit tests)
cmake -B build -S .
cmake --build build -j$(nproc)

# 2. Run Modes & CLI Flags
./build/kvision                                  # Main window
./build/kvision --verbose                        # Console debug/FFmpeg logs
./build/kvision --demo                           # Isolated demo mode
./build/kvision --first-run                      # Force first-run wizard
./build/kvision --full-screen                    # Force fullscreen
./build/kvision --config /path/to/custom.ini     # Custom config path
./build/kvision --auxiliary --auxiliary-id 1     # Auxiliary multi-monitor window
./build/kvision --mock-new-version               # Offline update UI test
./build/kvision --mock-current-version 3.0.0     # Test online update check
./build/kvision --probe-gpu                      # Isolated HW decoding probe (internal)

# 2b. Headless SSH / Console CLI (QtCore/QtNetwork only — no DISPLAY/Wayland required)
./build/kvision version [--running] [--json] [--config <path>] [--demo]
./build/kvision status [--json] [--config <path>] [--demo]
./build/kvision remote status [--json] [--require-running]
./build/kvision remote setup
./build/kvision remote enable --user admin --port 8787 --https --password-stdin
./build/kvision remote config --allow-ip "10.0.0.0/24" --block-ip "192.168.1.99"
./build/kvision remote disable

# 3. Diagnostic Tools
./build/diagnose_live
./build/diagnose_archive
./build/diagnose_compression

# 4. Localization (ALWAYS use tools/translate_ts.py, never hand-translate 23 files)
python3 tools/translate_ts.py --id LNG_XXXXX --en "English" --pl "Polish" --compile
python3 tools/translate_ts.py --json changes.json --compile

# 5. Version Bump (always before release commits)
./tools/bump_version.sh <X.Y.Z>

# 6. Local Packages (Arch output MUST go to dist/, never packaging/arch/)
mkdir -p dist && (cd packaging/arch && PKGDEST="$PWD/../../dist" makepkg -f --noconfirm --clean)
./tools/build_deb.sh
./tools/build_appimage.sh
./tools/build_flatpak.sh
```

---

## 4. Windows (MSVC x64) Cross-Platform Checklist

1. **Header & Syscall Guards**: Wrap Linux/POSIX headers (`<unistd.h>`, `<malloc.h>`, `<dlfcn.h>`, etc.) and `/proc` or `/sys` access inside `#ifndef _WIN32`.
2. **File URLs & Paths**: Never use `.substring(7)` on `file://` URLs or `"file://" + path`. Always use `Context.urlToLocalFile()`, `Context.pathToUrl()`, and `Context.sanitizePlatformPath()`.
3. **Settings Format**: Always use `QSettings::IniFormat` (`%APPDATA%\KVision\KVision.ini` on Windows, `~/.config/KVision/KVision.conf` on Linux).
4. **CI & Visual Parity**: Keep `.github/workflows/build-windows.yml`, `CMakeLists.txt`, `src/qmlav/CMakeLists.txt`, `kvision.qrc`, and `Style=Compact` in `qtquickcontrols2.conf` consistent.
