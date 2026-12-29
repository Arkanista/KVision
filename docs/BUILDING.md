[← Back to README](../README.md)

# Building from Source & System Requirements

## System Requirements & Dependencies

### Hardware Environment (Tested On)
The application has been extensively developed and tested across multiple hardware configurations on CachyOS (Arch Linux derivative) running **KDE Plasma 6.6.5 on Wayland**:

**Machine 1 (High-end Desktop):**
- **Operating System:** CachyOS Linux x86_64
- **Kernel:** Linux 7.0.11-1-cachyos
- **Desktop Environment:** KDE Plasma 6.6.5 (KWin Wayland)
- **CPU:** AMD Ryzen 9 5950X (16 Cores / 32 Threads)
- **System Memory:** 64 GB RAM
- **Graphics Card:** NVIDIA GeForce RTX 5070 Ti (16 GB VRAM)

**Machine 2 (Production Environment):**
- **Operating System:** CachyOS Linux x86_64
- **Kernel:** Linux 7.0.11-1-cachyos
- **Desktop Environment:** KDE Plasma 6.6.5 (KWin Wayland)
- **CPU:** Intel Core i7-9700F (8 Cores @ 4.70 GHz)
- **System Memory:** 16 GB RAM
- **Graphics Card:** NVIDIA GeForce GTX 1070 Ti (8 GB VRAM)
- **Performance Details:** Running on a 4K monitor displaying a 30-camera grid view.
  - **CPU System Usage:** ~20%
  - **GPU Utilization:** 25-30%
  - **Total System RAM Usage:** ~5 GB (Application consumes ~2-2.5 GB)
  - **VRAM Usage:** 1-2 GB

**Machine 3:**
- **Operating System:** CachyOS Linux x86_64
- **Kernel:** Linux 7.0.11-1-cachyos
- **Desktop Environment:** KDE Plasma 6.6.5 (KWin Wayland)
- **CPU:** AMD Ryzen 5 5600X (6 Cores / 12 Threads @ 4.65 GHz)
- **System Memory:** 64 GB RAM
- **Graphics Card:** NVIDIA GeForce RTX 3060 Ti (8 GB VRAM)

### Software Dependencies
To build and run the application, the following packages are required:

* **Runtime Dependencies:**
  - `qt5-declarative` (Qt5 QML & `QtQuick.Shapes` modules; on Debian/Ubuntu `QtQuick.Shapes` is packaged separately as `qml-module-qtquick-shapes`)
  - `qt5-multimedia` (Qt5 Multimedia module)
  - `qt5-quickcontrols` (Qt5 Quick Controls 1)
  - `qt5-quickcontrols2` (Qt5 Quick Controls 2)
  - `qt5-graphicaleffects` (Qt5 Graphical Effects)
  - `qt5-svg` (Qt5 SVG icon rendering)
  - `ffmpeg` (>= 5.0 recommended for advanced RTSP network timeout features)
  - `qt5-wayland` *(optional, for native Wayland support)*
  - `plasma5-integration` *(optional but recommended on KDE Plasma 6; restores your system cursor theme and Qt 5 desktop integration — see [System Cursor Theme & Qt 5 Desktop Integration](TROUBLESHOOTING.md#system-cursor-theme--qt-5-desktop-integration))*
  - *Note: Hikvision SDK shared libraries are pre-bundled under `src/hikvision_sdk/lib/` and automatically set up via the build configuration or Pacman package.*

* **Build Dependencies:**
  - `cmake` (>= 3.10)
  - `qt5-tools` (for translation compilation `lrelease`)
  - `git`

---

## Cloning the Repository

Make sure you include the submodules:
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
```

---

## Building from Source (Arch Linux / CachyOS)

The easiest and recommended way to build and install the application from source on Arch-based distributions is by using `makepkg`, which automatically resolves and installs all required dependencies.

1. Navigate to the Arch packaging directory:
   ```bash
   cd kvision/packaging/arch
   ```
2. Build the package (the `-s` flag will automatically download and install all missing dependencies via `pacman`, and `-i` will install the built package):
   ```bash
   makepkg -si
   ```

---

## Building on Ubuntu / Debian (and other derivatives)

KVision is fully compatible with Ubuntu, Debian, and other derivatives. The build system dynamically configures the shared library search paths (RPATH) based on your system's library directory layout (e.g., `/usr/lib/x86_64-linux-gnu` under Ubuntu's multi-arch layout vs `/usr/lib` on Arch Linux).

> [!NOTE]
> Starting from version 2.2.7, you **do not** need to manually configure `/etc/ld.so.conf.d/` or run `ldconfig` to fix missing `libhcnetsdk.so` errors. The build system automatically sets the correct RPATH, resolving library paths seamlessly!

### Option A: Quick Automated Installer (Recommended)
You can build and install KVision with all dependencies in a single step using the provided setup script:
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

### Option B: Manual Step-by-Step Installation

1. **Enable the Universe repository and install required dependencies:**
   *(Note: On Ubuntu 22.04 / 24.04 LTS, Qt5 multimedia packages are hosted in the `universe` repository).*
   ```bash
   sudo add-apt-repository -y universe
   sudo apt update
   sudo apt install -y cmake build-essential git ffmpeg \
     qtdeclarative5-dev qtmultimedia5-dev qtquickcontrols2-5-dev \
     libqt5svg5-dev libqt5multimedia5-plugins qttools5-dev libgtest-dev libva-dev \
     libavcodec-dev libavformat-dev libavutil-dev libswscale-dev libavdevice-dev \
     qml-module-qtgraphicaleffects qml-module-qtquick-controls2 \
     qml-module-qtquick-layouts qml-module-qtmultimedia \
     qml-module-qt-labs-platform qml-module-qt-labs-settings \
     qml-module-qt-labs-folderlistmodel qml-module-qtquick-dialogs \
     qml-module-qtquick-shapes \
     qtwayland5 # optional for native Wayland support
   ```

2. **Clone the repository with submodules:**
   ```bash
   git clone --recurse-submodules https://github.com/Arkanista/KVision.git
   cd KVision
   ```

3. **Configure and build the application:**
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```

4. **Install the application:**
   ```bash
   sudo cmake --install build
   ```

5. **Run KVision:**
   ```bash
   kvision
   ```

---

## Manual Build using CMake (Any Linux distribution)

If you are not using Arch Linux or Ubuntu, you can build the application manually using CMake.

1. **Install Dependencies:** Ensure you have installed all required runtime and build dependencies listed above using your distribution's package manager.
   For Arch/CachyOS:
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
   *(Note: `qt5-wayland` or `qtwayland5` is highly recommended for native Wayland support).*
2. **Configure the build directory:**
   ```bash
   cd kvision
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. **Compile the project:**
   ```bash
   cmake --build build -j$(nproc)
   ```
4. **Install the application:**
   ```bash
   sudo cmake --install build
   ```

---

## Tests

```bash
cmake -B build -DKVISION_BUILD_TESTS=ON && cmake --build build && ctest --test-dir build --output-on-failure
```

To test archive playback and live timeline scrubbing on Linux without hardware, `tests/fake_recorder.sh build/kvision /tmp/kv-fake` places a copy of KVision alongside stand-in Hikvision SDK libraries whose video displays the recording timestamp. Add any recorder address and credentials inside the app. Environment variables `FAKE_SETTIME=refuse` or `FAKE_SETTIME=ignore`, `FAKE_OPEN_MS`, `FAKE_SEEK_MS`, and `FAKE_NO_TIME=1` simulate recorders that refuse/ignore in-place seeks or omit frame timestamps.

---

## Building on Windows (x64)

KVision supports native 64-bit Windows builds using **MSVC 2022**, **Qt 5.15.2**, **FFmpeg**, and the **Hikvision Windows SDK (`EN-HCNetSDK`)**:
- **Automated CI Build:** Use the included GitHub Actions workflow (`.github/workflows/build-windows.yml`) to automatically compile KVision and produce a portable `KVision-Windows-x64.zip` bundle with all required DLLs.
- **Local Build & Configuration Guide:** See [BUILD_WINDOWS.md](../BUILD_WINDOWS.md) for complete step-by-step instructions on building locally with CMake/Ninja/MSVC, deploying with `windeployqt`, locating `%APPDATA%\KVision\KVision.ini`, and migrating settings between Linux and Windows.
