# KVision 用户手册

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42" style="height: 42px !important; width: auto !important;"></a>

> [!TIP]
> **支持KVision：** 如果您觉得这个软件有用并且喜欢使用它，您可以通过[请我喝杯咖啡](https://buymeacoffee.com/arkanis)来支持它的开发！ ☕

> [!NOTE]
> 本使用说明书已在人工智能 (AI) 的帮助下自动翻译和格式化。

**KVision** 是一款先进的 VMS（视频管理系统）类桌面应用程序，设计用于同时查看实时视频流 (RTSP/ONVIF) 并与 Hikvision NVR/DVR 录像机集成（实时模式和回放存档模式）。

该程序已针对稳定性、流畅运行 (60 FPS) 和最小系统资源消耗进行了优化。

---

## 目录
1. [按钮操作说明](#1-description-of-button-actions)
2. [安装和启动](#2-installation-and-launching)
3. [管理 NVR/DVR 录像机](#3-managing-nvrdvr-recorders)
4. [实时视图和视口叠加](#4-live-view-and-viewport-overlays)
5. [屏幕布局、预设和工具栏](#5-screen-layouts-presets-and-toolbar)
6. [系统统计面板（系统统计）](#6-system-statistics-panel-system-stats)
7. [回放存档播放器](#7-playback-archive-player)
8. [下载录音（下载器）](#8-downloading-recordings-downloader)
9. [选项窗口中的高级设置和自定义](#9-advanced-settings-and-customization-in-options-window)
10. [键盘快捷键和鼠标控制](#10-keyboard-shortcuts-and-mouse-controls)
11. [拍摄快照和路径配置](#11-taking-snapshots-and-path-configuration)
12. [无头 CLI 远程控制和版本检查（SSH / 控制台）](#12-headless-cli-remote-control--version-inspection-ssh--console)

---

## 1. 按钮动作说明

本节介绍应用程序中使用的所有图标和按钮的含义。

### 顶部工具栏
* {ICON:quit} **关闭窗口**：提示确认并彻底退出应用程序。
* {ICON:pin} **固定栏**：锁定顶部栏展开或允许其在指针离开时自动隐藏。
* {ICON:fullscreen} **全屏**：切换活动窗口的全屏模式。
* {ICON:minimize} **最小化**：将窗口最小化到系统任务栏。
* {ICON:options} **选项**：打开或关闭带有录音机、布局、设置和工具的侧面板。
* {ICON:new_window} **新窗口**：打开独立的辅助窗口以进行多监视器摄像机查看。
* {ICON:search} **摄像机搜索 (`Ctrl+F` / `Ctrl+S`)**：在所有录像机和布局中按名称或 IP 打开快速摄像机搜索。
* {ICON:nvr_status} **NVR 健康状态**：绿色（正常）或闪烁红色（错误）监控指示灯 — 单击可打开 `NvrStatusDialog`。
* {ICON:archive} **存档**：打开播放存档窗口。
* {ICON:instructions} **手册**：打开此用户手册窗口。
* {ICON:stats} **统计**：切换左侧系统监控面板（CPU、RAM、GPU、VRAM、网络）。
* {ICON:lock} **锁定网格**：防止意外编辑或调整相机网格大小。
* {ICON:hamburger} **更多选项**：打开高级布局和网格工具（长宽比、解码、不对称单元格合并）。

### 视口叠加（相机）
* {ICON:snapshot} **快照**：直接从解码器捕获全分辨率 JPEG 帧。
* {ICON:play} **摄像机存档**：使用配置的倒带偏移量打开该摄像机的存档播放。
* {ICON:quick_play} **快速回放（迷你播放器）**：直接在相机图块内回放过去 30 分钟，无需离开实时视图或打开完整的存档窗口。
* {ICON:grid_1x1} **1:1 模式**：以原始像素分辨率显示视频，无需拉伸。
* {ICON:zoom_in} **放大**：启用交互式选取框缩放。拖动时按住 `Shift` 可锁定 16:9 比例。按住并拖动鼠标中键可平移缩放视图。
* {ICON:zoom_out} **重置变焦**：退出数码变焦并恢复整个相机画面。
* {ICON:ptz} **PTZ 控制**：打开支持 PTZ 功能的海康威视摄像机的屏幕上 8 向方向键、速度选择器 (`1–7`)、光学变焦 (`+` / `−`)、拖动手柄和关闭按钮 (`×`)。
* {ICON:speaker_unmute} **静音音频**：表示活动音频；单击以静音。
* {ICON:speaker_mute} **取消音频静音**：表示音频静音；单击以取消静音。

### 回放存档窗口

**顶栏：**
* {ICON:close} **关闭**：关闭播放存档窗口。
* {ICON:pin} **Pin Bar**：锁定顶部栏展开或允许自动隐藏。
* {ICON:fullscreen} **全屏**：切换全屏模式。
* {ICON:sidebar} **显示/隐藏侧边栏**：切换摄像机和录像机列表侧边栏。
* {ICON:timeline_show} / {ICON:timeline_hide} **显示/隐藏时间轴**：切换底部时间轴和导航控件。
* {ICON:video_folder} **视频文件夹**：打开包含下载的 MP4 剪辑的系统文件夹。
* {ICON:photo_folder} **快照文件夹**：打开包含已保存快照的系统文件夹。
* 网格按钮 `1x1`、`1x2`、`2x1`、`2x2`：在 1 个、2 个（水平/垂直）或 4 个摄像机之间切换同时播放。

**底栏和时间线：**
* {ICON:prev_day} **前一天**：跳至前一天的录音。
* {ICON:calendar_select} **日期选择器（日历）**：打开交互式日历以选择日期。
* {ICON:next_day} **第二天**：跳转到第二天的录音。
* {ICON:today} **今天**：直接跳回到今天的录音。
* {ICON:refresh_recordings} **刷新录制**：清除缓存并重新查询录制器以获取可用片段。
* {ICON:zoom_1h} / {ICON:zoom_8h} / {ICON:zoom_24h} **时间线缩放**：将可见时间线跨度设置为 1 小时、8 小时或 24 小时。
* {ICON:timeline_center} **居中时间轴**：将时间轴视图置于当前播放头的中心。
* {ICON:speed_1x} / {ICON:speed_2x} / {ICON:speed_4x} **播放速度**：在 1 倍、2 倍和 4 倍速度之间切换。
* {ICON:download} **下载**：打开录制导出工具以将剪辑保存到磁盘。
* {ICON:jump_back_60} / {ICON:jump_back_45} / {ICON:jump_back_15} **快退**：快退 60、45 或 15 秒。
* {ICON:play} / {ICON:pause} **播放/暂停**：开始或暂停档案播放。
* {ICON:jump_forward_15} / {ICON:jump_forward_45} / {ICON:jump_forward_60} **向前跳**：向前跳 15、45 或 60 秒。

**其他诊断和控制图标：**
* {ICON:calendar} **日历**：与日历相关的操作。
* {ICON:clock} **时间**：时间导航和范围选择。
* {ICON:zoom} **缩放**：缩放视图和时间线。
* {ICON:timeline_toggle} **时间线切换**：时间线可见性和刷新。
* {ICON:trash} **删除**：安全删除配置的记录器或布局。
* {ICON:warning} **警告**：重要的系统通知和确认对话框。

---

## 2. 安装与启动

所有受支持平台的预构建包均发布在 [GitHub Releases](https://github.com/Arkanista/KVision/releases) 上。

### Windows (x64)
* **安装程序：** 下载并运行`KVision-windows-x64-setup.exe`。
* **便携式：** 将 `KVision-windows-x64.zip` 解压到任意文件夹并运行 `kvision.exe`。

### Arch Linux / CachyOS / Manjaro (Pacman)
要从预构建的包安装：
```bash
sudo pacman -U kvision-<version>-1-x86_64.pkg.tar.zst
```
这将在 `/usr/lib/kvision` 下安装应用程序、`.desktop` 启动器和 Hikvision SDK 库。

### Debian / Ubuntu（预构建 `.deb`）
```bash
sudo apt install ./kvision_<version>_*_amd64.deb
```

### Fedora / RHEL (`.rpm`)
```bash
sudo dnf install ./kvision-<version>.*.rpm
```

### Linux 便携式 (AppImage)
制作可执行文件并运行（通过随附的 `.zsync` 文件支持增量更新）：
```bash
chmod +x KVision-<version>-x86_64.AppImage
./KVision-<version>-x86_64.AppImage
```

### Linux 扁平化包
```bash
flatpak install --user KVision-<version>-x86_64.flatpak
flatpak run io.github.arkanista.KVision
```

### NixOS / Nix 弗莱克斯 (`x86_64-linux`)
```bash
nix run github:Arkanista/KVision
```

### 从源代码构建 (Linux)
如果您更喜欢手动构建：

1. 安装构建和运行时依赖项。在 Arch Linux / CachyOS 上：
   ```bash
   sudo pacman -S base-devel cmake qt5-declarative qt5-multimedia qt5-quickcontrols qt5-quickcontrols2 qt5-svg qt5-graphicaleffects qt5-tools ffmpeg git qt5-wayland
   ```
2. 使用 CMake 配置：
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   ```
3. 编译：
   ```bash
   cmake --build build -j$(nproc)
   ```
4. 安装：
   ```bash
   sudo cmake --install build
   ```

### 基于 Ubuntu / Debian（及其衍生产品）构建

#### 选项 A：快速安装程序脚本（推荐）
```bash
git clone --recurse-submodules https://github.com/Arkanista/KVision.git
cd KVision
./tools/install_ubuntu.sh
```

#### 选项 B：逐步手动构建
1. 启用 `universe` 存储库（Ubuntu 22.04 / 24.04 上需要 Qt5 多媒体包）并安装依赖项：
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
     qtwayland5
   ```
2. 配置和构建：
   ```bash
   cmake -B build -S . -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr
   cmake --build build -j$(nproc)
   ```
3. 安装：
   ```bash
   sudo cmake --install build
   ```

### 启动和有用的 CLI 标志
从应用程序菜单或运行以下命令启动 KVision：
```bash
kvision
```

常见的启动标志：
* `--full-screen` — 以全屏模式立即启动（也用于登录自动启动）。
* `-c, --config <path>` — 使用自定义 `KVision.conf` / `KVision.ini` 配置文件。
* `--verbose` — 将详细的诊断日志打印到控制台（`[PTZ]`、GPU、WebUI 等）。
* `--demo` — 使用虚拟摄像机和 PTZ 模拟启动隔离演示模式（不会影响您的真实配置）。
* `--auxiliary` — 生成辅助多监视器窗口时使用的内部标志。

在没有显示服务器的情况下运行的无头 CLI 命令（`kvision version`、`kvision status`、`kvision remote ...`）记录在[第 12 节]（#12-headless-cli-remote-control--version-inspection-ssh--console）中。

### 故障排除：实时视图和视频流 (Ubuntu / Debian)

#### 检测到摄像头，但图块显示黑屏或感叹号
1. **Ubuntu 上缺少 QtMultimedia 插件：**
   ```bash
   sudo apt update
   sudo apt install -y libqt5multimedia5-plugins qml-module-qtmultimedia
   ```
   如果没有 `libqt5multimedia5-plugins`，Qt Quick `VideoOutput` 无法渲染解码帧。

2. **RTSP 传输协议（UDP 阻塞）：**
   大多数路由器（尤其是具有 NAT/端口转发功能的路由器）和许多海康威视录像机都会阻止 UDP 数据包。打开 **Recorders**，编辑录音机，然后将 **RTSP Transport** 从 `Auto` 或 `UDP` 切换到 **`TCP`**。

3. **需要完整安装（`sudo cmake --install build`）：**
   请勿在未安装的情况下直接从 `build/` 运行 KVision。 `sudo cmake --install build`将海康威视SDK库复制到`/usr/lib/x86_64-linux-gnu/kvision`中，这是存档播放所需的。

4. **在 KVision 之外测试 RTSP 流：**
   ```bash
   ffplay -rtsp_transport tcp "rtsp://USER:PASSWORD@IP:PORT/Streaming/Channels/101"
   ```
   如果 `ffplay` 与 `-rtsp_transport tcp` 一起正常播放，而 KVision 显示黑屏，请安装 `libqt5multimedia5-plugins`。

5. **使用内置 NVR 模拟器进行本地测试：**
   ```bash
   python3 tools/mock_hikvision_server.py --http-port 17080 --rtsp-port 17554
   ```
   使用 IP `127.0.0.1`、HTTP 端口 `17080`、RTSP 端口 `17554`、用户 `admin`、密码 `12345` 和传输 `TCP` 在 KVision 中添加录像机，然后单击 **检测摄像机** 并保存。如果出现带有实时时钟的测试图，则 KVision 工作正常，问题出在网络或物理 NVR 设置上。

### 显示缩放故障排除 (KDE Plasma)

自 v2.4.4 起，KVision 自动检测并应用 KDE Plasma 中配置的分数桌面缩放（125%、145%、150%）。

#### Native Wayland 支持
为了在 Wayland 下获得最佳扩展和性能，请安装 `qt5-wayland` (Arch / Manjaro / CachyOS) 或 `qtwayland5` (Debian / Ubuntu / Linux Mint)：
```bash
sudo pacman -S qt5-wayland
# or
sudo apt install qtwayland5
```

#### 手动缩放覆盖
要强制使用特定的比例因子（例如，**150%**）：
```bash
env QT_FONT_DPI=96 QT_SCALE_FACTOR=1.5 kvision
```

---

## 3. 管理NVR/DVR录像机

配置海康录像机：
1. 打开侧面选项面板并选择 **Recorders** 选项卡（服务器图标）。
2. 输入设备连接设置：
   * **IP 地址**：记录器网络地址。
   * **SDK端口**：海康威视SDK端口（默认`8000`）。
   * **HTTP / ISAPI 端口**：用于摄像机发现和 PTZ 功能检查的 HTTP/ISAPI 端口（默认 `80`）。
   * **RTSP 端口**：RTSP 视频流端口（默认 `554`）。
   * **RTSP 传输**：`TCP`、`UDP` 或 `Auto`（建议 `TCP`）。
   * **用户名**：记录器用户名（例如`admin`）。
   * **密码**：录音机密码。
   * **流密钥（BETA，可选）**：对于启用了 Hikvision *流加密*的录像机，输入区分大小写的验证码（包括显示/隐藏切换）。为实时视图（通过 SDK）、存档播放、缩略图和即时解密 MP4 下载启用 AES-128 解密。由于加密视频是在 CPU 而不是 GPU 上解码的，因此对于未加密的录像机，请将此字段留空。
   * **禁用 PTZ 切换**：隐藏此录像机上所有通道的 PTZ 控制（对于具有固定摄像机的模拟 DVR 很有用）。
3. 单击“**连接**”（或“**保存**”）。
4. KVision 自动检测活动摄像机（通道）并将其添加到录像机列表中。
5. **颜色编码操作和恢复 NVR 布局**：记录卡操作按钮采用颜色编码，以便快速扫描。如果录像机的预设网格布局被删除，请单击 **恢复 NVR 布局** 重新创建它（当布局已存在时自动禁用，包括隐藏的布局）。
6. **摄像机列表窗口（`NvrCamerasWindow`）**：单击录像机卡上的监视器图标可打开平铺的摄像机列表。从这里您可以：
   * **生成缩略图**：从子流中获取背景快照，以便您可以快速识别摄像机。
   * **禁用不活动的 NVR/DVR 通道**：使用每个通道或批量切换（*选择/取消选择全部*、*显示禁用的通道*）。存档侧栏中省略了禁用的通道（跳过不必要的保留和运动查询）、摄像机搜索、批量缩略图生成、*添加所有通道*和 NVR 预设网格大小，同时在重新发现时保留自定义名称。
   * **禁用每个摄像机的 PTZ**：快速切换以隐藏单个通道的 PTZ 控件。
   * **每摄像机视频适配 (`Fill` / `Fit` / `Stretch`)**：选定摄像机的单图块切换图标和批量操作。
   * **分配摄像机（拖放或单击并分配）**：将任何摄像机图块直接拖到视口上，或选择一个视口并单击绿色 **+** 按钮。
   * **本地重命名摄像机**：单击铅笔图标分配本地别名，而不更改 NVR 本身（单击 **重置** 恢复默认名称）。
7. **SDK登录状态点**：
   * **绿色（已登录）**：活动的 Hikvision SDK 会话（PTZ、存档播放和下载所需）。
   * **红色（未登录）**：没有活动的 SDK 会话。未加密的 RTSP 直播流仍然独立工作（加密的 `streamKey` 通道需要 SDK）。
8. **NVR 健康状态监控 (`NvrStatusDialog`)**：KVision 在后台轮询录像机是否存在脱机/登录错误、CPU 过载 (>85%)、硬件故障、HDD/S.M.A.R.T.错误、未格式化的驱动器以及无循环覆盖的完整驱动器。可从顶部栏和 WebUI 访问状态，并具有每个记录器警报静音和手动**立即检查**。
9. **删除录像机**：单击红色垃圾桶图标并完成两步确认（*确认 NVR 删除* -> *警告！*）。 KVision 注销，从配置中删除记录器，并清理其自动生成的预设网格。

---

## 4. 实时视图和视口叠加

主窗口呈现实时视频流：
* **摄像机网格**：同时显示 RTSP 流或直接海康威视 SDK 流。
* **码流质量选择**：右键单击图块可选择**主码流**（最高质量）或**子码流**（较低带宽和负载）。您还可以在*设置→解码和质量*中全局切换所有*自动*摄像机。
* **视频适合和宽高比（`Stretch` / `Fit` / `Fill`）**：控制摄像机源如何在三个级别上填充其图块：
  * **全局**在*设置→用户界面*和*布局和网格工具*中。
  * **录音机相机*中的**每个相机**。
  * **按视口**，通过右键单击**长宽比**子菜单、*视口设置*或*布局和网格工具*（使用**重置视口**按钮清除手动视口覆盖，而不影响记录器级别的摄像机设置）。
* **摄像机搜索 (`Ctrl+F` / `Ctrl+S`)**：按名称或 IP 搜索所有录像机和布局。单击结果会跳转到其视图并突出显示图块；您还可以将结果直接拖到任何视口上。
* **快速全屏切换（双击）**：双击任何相机图块将其最大化至全屏；再次双击可恢复网格。
* **顶栏自动隐藏**：固定或自动隐藏顶栏（可配置触发高度（以 px 为单位）、隐藏延迟（以 ms 为单位）以及*设置→用户界面*中的背景透明度）。
* **多显示器和辅助窗口**：通过`Ctrl+N`或**新窗口**（限制`0–3`）打开独立的辅助窗口。 KVision 会记住每个窗口的目标显示器（通过序列号、输出名称、型号或索引进行匹配 - 包括 Linux Wayland / KDE KWin / GNOME）、正常尺寸、位置、状态（`windowed`/`maximized`/`fullscreen`）、打开的辅助窗口列表以及每个辅助窗口在重新启动时最后加载的布局。单击 **将窗口位置重置为默认** 将主窗口和所有打开的辅助窗口同时移回主显示器，而不会中断实时流。

### 视口控制叠加
在每个相机图块的右下角（始终可见或悬停，取决于 UI 设置）有一个**统一的分段操作栏**（具有可调节的背景透明度），最多包含六个控件。左上角还可以显示连接状态和 **GPU/CPU 解码徽章**（带有可选驱动程序和估计的 VRAM 详细信息）。

1. **相机图标（快照）**：直接从解码器捕获原始分辨率 JPEG 帧（质量 98），并闪烁橙色 (`#ff7a00`) 1 秒。
2. **播放图标（存档）**：从配置的倒带偏移开始打开该摄像机的 `PlaybackWindow`（*设置 → 播放*）。
3. **弯曲箭头图标（快速播放/迷你播放器）**：直接在相机图块内播放过去 30 分钟，无需离开实时视图。
   * **控件**：播放/暂停、时间戳和相对偏移（例如 `-12:34`）、带有青色录制片段的交互式时间线滑块、速度切换（`1x`、`2x`、`4x`）和关闭按钮（`✕`）。
   * **缩放和平移**：在迷你播放器内进行完整的交互式选取框缩放和平移中键操作。
4. **1:1 图标（原始比例）**：以其原始分辨率逐像素显示视频，无需拉伸（活动时以明亮的青色突出显示）。
5. **放大镜图标（交互式缩放）**：拖动矩形以数字方式放大某个区域：
   * **比例缩放**：按住 **Shift** 的同时拖动可锁定 16:9 的宽高比。
   * **平移缩放**：按住**鼠标中键**并拖动以平移缩放图像（实时、存档和迷你播放器）。
   * **重置**：单击红框减号放大镜可返回全屏。
6. **四箭头图标（PTZ 控制）**：仅在支持 PTZ 的通道上显示（通过 ISAPI `PTZCtrlProxy` / `PTZCtrl` 自动探测；如果无法确定功能，则保持可见）。可以针对每个录像机或每个摄像机禁用。单击可切换屏幕上的 PTZ 板：
   * **8 向方向键**：按住可平移/倾斜/对角移动；松开即可停止。
   * **速度选择器（中心）**：`1–7`（默认`4`）。左键单击速度较快，右键单击速度较慢。
   * **+ / −**：按住时进行光学放大/缩小。
   * **拖动手柄和关闭按钮**：拖动角手柄以重新定位垫（双击以重置）。单击右上角的圆形关闭 (`×`) 按钮可停止移动、隐藏键盘并将键盘焦点返回到视口。
   * **键盘**：在全屏、1x1 布局或 PTZ 键盘打开时（`Esc` 在网格视图中关闭键盘），箭头键可平移/倾斜。当焦点丢失、信号源切换或退出全屏时，移动会自动停止。

---

## 5. 屏幕布局、预设和工具栏

在 **预设** 选项卡（星号图标）中管理保存的布局：
* **创建新预设**：添加具有任意列/行数（例如 2x2、3x3、4x4）的自定义布局。
* **自定义徽章颜色和解码模式**：分配自定义徽章颜色并覆盖每个布局的**视频解码（`Default` / `GPU` / `CPU`）**。
* **分配和交换摄像机**：将摄像机从*录像机摄像机*或*摄像机搜索*拖到任何视口上（或选择一个图块并单击**+**）。将一个视口拖动到另一个视口上以交换它们，或使用右键单击“**交换视口**”。

### 顶部工具栏控件
1. **关闭窗口（红色✕）**：提示退出确认。
2. **固定栏**：锁定顶部栏可见或启用自动隐藏。
3. **全屏**：切换全屏模式。
4. **最小化**：最小化窗口并恢复其之前的状态。
5. **选项**：打开左侧面板（记录器、布局、组、设置、导入/导出、更改日志、关于）。
6. **新窗口**：打开辅助多显示器窗口。
7. **搜索**：打开摄像机搜索 (`Ctrl+F` / `Ctrl+S`)。
8. **NVR 状态**：绿色或红色脉冲运行状况指示灯打开 `NvrStatusDialog`。
9. **存档**：打开播放存档窗口。
10. **手动**：打开此文档窗口。
11. **统计**：切换左侧系统统计面板。
12. **锁定网格（挂锁）**：锁定网格尺寸以防止意外更改。
13. **网格大小按钮（1x1 至 9x9）**：在 1 和 81 个同时图块之间切换。
14. **更多选项（汉堡菜单）**：打开 `Layout & Grid Tools`。
15. **预设/查看和分组按钮**：动态呈现的布局和分组按钮。

### 布局和网格工具 (`ToolsWindow`)
刷新后的`ToolsWindow`显示活动视图标题，支持辅助窗口全屏，并以`Esc`关闭：
1. **解锁工具窗格**：安全切换以防止意外编辑。
2. **自定义网格划分（`F2` / 按住）**：按住网格大小按钮或选择它并按 **`F2`** 以自定义不对称分割（例如 `2x3`、`1x4`）对其进行重新编程。
3. **几何比例**：力 **16:9** 或 **4:3** 网格几何形状。
4. **视频调整和重置视口**：集成的 `Stretch` / `Fit` / `Fill` 选择器和 **重置视口** 按钮。
5. **按布局解码模式**：在*默认*、*GPU* 和*CPU* 之间切换活动布局。
6. **网格锁定和单元格操作**：同步网格锁定切换、**合并突出显示的单元格**和**拆分选定的单元格**。

### 布局组、可折叠停靠框和拖放排序
重新设计的**布局组**编辑器具有两列布局，带有**实时顶栏预览**、拖放排序、分隔符和清晰的**隐藏/仅组/在栏上**切换。

#### 创建、重命名和删除组
1. 打开选项 (**{ICON:options}**) 并选择 **布局组**（位于 **预设** 下方）。
2. 在 **新组名称...** 中输入名称，然后单击 **创建组**（或按 **Enter**）。
3. 单击组名称字段将其重命名并按 **Enter** 进行确认。
4. 垃圾桶图标仅删除组（布局保持不变）。 **解散组**一次删除所有组。

#### 分配布局和“也显示为未分组”
* 任何布局（**自定义**、**NVR 视图**或 **NVR 网格**）都可以属于一个或多个组。
* 启用**也显示为未分组**除了其组成员资格之外，还会在顶部栏上保留该布局的独立按钮。

#### 折叠按钮与展开框
* **折叠**：匹配标准视图按钮的高度，以大写形式显示组名称（当成员视图处于活动状态时，加上下面的活动视图名称）。
* **展开**：平滑地动画化为带有图钉图标、折叠箭头 (`▾`) 和所有分配视图的按钮的带边框容器。

#### 固定和“默认折叠”({ICON:pin})
* **垂直固定（关闭）**：保持展开状态，直到手动折叠。
* **默认折叠（打开）**：单击外部、移出顶部栏、隐藏顶部栏或展开另一个自动折叠组时自动折叠。

#### 拖放排序和换行分隔符 (`↵`)
* 按**顶部栏顺序**水平拖动图块以排列未分组的视图、组和分隔符。
* 单击 **添加分隔符** 以插入 `↵ New line` 标记（展开相邻组时分割行）。
* 所有更改在主窗口和辅助窗口之间实时同步，而不会中断视频流。

---

## 6.系统统计面板（System Stats）

从实时视图左边缘滑出以监控计算机运行状况和应用程序负载：
* **双线图表（Total System 与 KVision）**：
  * **CPU**：总体系统 CPU 使用情况以及 KVision 自己的进程 CPU 使用情况。
  * **GPU / VRAM**：显卡核心负载和 VRAM 使用情况（整个系统与 KVision），以及活动 GPU 插槽。支持专用 GPU（NVIDIA NVML / `nvidia-smi`、AMD、Windows DXGI）和**集成 GPU**（Intel `i915`/`xe`、AMD APU、Windows 共享 GPU 内存）。
  * **RAM**：`kvision` 和子进程的内存使用情况。
  * **网络**：所有活动直播、存档和下载会话的实际入站比特率。
* **多线程 (`StatsWorker`)**：数据收集在专用线程上运行，以避免视频丢帧。
* **固定切换**：单击**保持打开**（固定图标）以锁定面板展开。

---

## 7. 回放存档播放器

通过任何摄像机或录像机上的播放/存档图标打开，以查看跨多个通道的同步海康威视录像。

### 时间线和控制：
* **可配置的倒带偏移**：从实时视图打开存档播放会按*设置 → 播放* (`playbackOffsetSeconds`) 中配置的偏移量向后跳转。
* **可配置的默认时间线跨度**：在*设置→播放*中设置默认可见时间线持续时间（`playbackTimelineHours`）。
* **在存档上暂停大型网格**：启用 `pauseLargeGridsOnArchive`（带有摄像机阈值）以在查看存档素材时暂停繁重的实时网格。
* **导航和缩放**：用鼠标左/右拖动时间线，并用滚轮平滑缩放。
* **快速缩放快捷键**：圆形 **1h**、**8h** 和 **24h** 按钮以及 **中心（十字准线）** 图标。
* **日期导航**：**<** (previous day), **>**（第二天）、**日历**、**刷新**（清除缓存并重新查询）和**今天**。
* **速度和 VCR 跳转**：**1x**、**2x**、**4x** 播放速度和 **15**、**45**、**60** 第二跳转按钮。
* **可用性条和自动跟踪**：彩色条显示磁盘上记录的片段。红色播放头会持续跟踪并在退出视图时自动居中（手动拖动时暂停）。

### 存档相机侧边栏
列出已配置的记录器中的所有活动（未禁用）通道：
* **添加和交换（拖放或单击）**：单击频道（或其 **+** 按钮）或将其拖到任何播放器插槽上，而不会中断正在运行的播放器。在插槽之间拖动玩家以交换他们。
* **右键菜单**：右键单击插槽可切换主/子码流或关闭播放器。

---

## 8. 下载录音（Downloader）

从“播放存档”窗口将选定的录音范围直接导出到 MP4：
1. 单击相机的下载图标（向下箭头）。
2. 选择开始和结束时间范围。
3. 选择目标路径。
4. 单击**下载**。

### 高级下载功能：
* **顺序分段下载（1 GB 部分）**：自动将长范围分割为 ~1 GB 分段，并通过临时 `.pspart` 文件将它们顺序下载/重新混合到 `.mp4`。
* **即时解密（流加密BETA）**：配置了`streamKey`的刻录机自动解密并输出可播放的`.mp4`文件。
* **自定义临时下载文件夹（`Default` / `Custom`）**：在*设置 → 保存*中为临时 `.pspart` 文件选择专用目录 - 非常适合 USB 驱动器、NAS 共享或云同步文件夹。
* **总体进度可视化**：显示当前零件进度和所有段的总体百分比。
* **文件名 IP 清理**：自动从视频和快照文件名中删除录像机 IP 地址（例如 `4_Main_Entrance_2026-06-15.mp4`）。

---

## 9. 选项窗口中的高级设置和自定义

选项侧边栏被组织成清晰的主选项卡和子选项卡（*视口详细信息*和*布局和网格工具*通过右键单击或汉堡菜单在上下文中打开）：

### 1. 录音机（服务器图标）
完整的 Hikvision NVR/DVR 连接管理器，包括 SDK/HTTP/RTSP 端口、流密钥、PTZ 切换、布局恢复和带非活动通道切换的摄像机管理（请参阅第 3 节）。

### 2.预设/视图（星形图标）
创建保存的网格布局，通过**拖放**重新排序，切换顶栏可见性，选择**徽章颜色**，并覆盖每个布局的**视频解码（`Default` / `GPU` / `CPU`）**。

#### 2a.布局组（在预设下）
Two-column editor with live top-bar preview: collapsible framed groups, **Collapsed by default** / pin defaults, **Line break** (`↵`) separators, *Hidden / Group only / On bar* toggles, and drag-and-drop ordering (see Section 5).

### 3. 设置（齿轮图标）
* **一般**：
  * **允许运行多个应用程序实例**（默认为单实例模式）。
  * **辅助窗口限制** (`0–3`)。
  * **重新启动后记住窗口位置、监视器和打开的窗口** (`rememberWindowPlacement`)。
  * **重启后记住辅助窗口中加载的视图** (`rememberAuxiliaryLayouts`)。
  * **Reset window positions to default** — moves the main window and all open auxiliary windows back to the primary monitor without interrupting live streams.
  * **生成完整的诊断日志** (`kvision_diagnostic.log`) — 也可实时切换，无需从 WebUI 重新启动。
  * **自动检查更新**（每 12 小时）、**静音脉冲更新发光**和 **自定义更新通道** (`updateChannel`)。
* **相机站**：
  * **在 KVision 打开时防止计算机进入睡眠状态**（默认启用）。
  * **Prevent screen blanking and screensaver while KVision is open** (enabled by default; on Linux, automatically re-acquires D-Bus inhibitors if desktop services start late or restart).
  * **登录时全屏启动 KVision**（Linux XDG 在 Flatpak 外部自动启动；Windows `HKCU\...\Run` 注册表项；默认禁用）。
* **音频**：
  * **完全禁用音频**。
  * **将相机最大化至全屏并不会取消静音**。
* **NVR 状态监控（`NvrMonitoring`）**：
  * Individual toggles for offline/login errors, CPU overload (>85%), recorder hardware faults, HDD errors, unformatted drives, and full drives without loop overwrite.
* **回放**：
  * Default rewind offset (`playbackOffsetSeconds`), default timeline span (`playbackTimelineHours`), and **Pause live view on large grids when Archive is open** (`pauseLargeGridsOnArchive` + threshold).
* **Saving**:
  * 默认快照路径、默认录制路径以及`.pspart`文件的**临时下载文件夹（`Default` / `Custom`）**。
* **系统媒体配置 (FFmpeg)**：
  * 新摄像机的全局默认 FFmpeg 选项（推荐：`-analyzeduration 100000 -probesize 500000 -fflags nobuffer -flags low_delay`）和 **更新所有摄像机** 按钮。
  * > [!提示]
  * > 在较旧的配置上，将 `-analyzeduration 0` 更改为 `-analyzeduration 100000` (0.1 秒)，这样没有音轨的摄像机就不会因 FFmpeg 的 5 秒超时而停顿。
  * `-fflags nobuffer` 降低延迟，但在不稳定的链接上可能会出现卡顿； `-flags low_delay` 加快渲染速度，但可能会在快速运动下涂抹 B 帧流。
  * 在单个视口设置对话框中选中**“忽略全局 FFmpeg 设置”**，以从批量更新中排除该图块。
* **语言**：系统默认值加上 **22 种其他语言**（总共 23 种语言环境）。

#### 3a.用户界面（在“设置”下）
* **Context Menu Settings (9 toggles)**: Enable right-click menu, Allow swapping viewports, Enable *Remove camera*, Enable *Rename*, Allow changing viewport settings, Enable *Stream selection*, Allow changing viewport aspect ratio (*Video fit*), Enable merging & splitting viewports, and Enable *Add camera*.
* **视频适合**：全局 `Stretch` / `Fit` / `Fill` 模式和 **重置视口** 按钮。
* **Viewport Overlays**: Channel status (top-left), camera info (bottom-left), **decoding details in badge**, control icons on hover only, info fields on hover only, **viewport badge font size (`viewportBadgeFontSize`)**, and **action & volume bar background transparency (`0%–100%`)**.
* **Top Bar & Window Behavior**: Show top bar by default, **hover trigger height (px)**, **hide delay (ms)**, **top bar background transparency (`0%–100%`)**, hide mouse cursor in full screen, and **disable viewport zoom animation**.

#### 3b.解码和质量（在“设置”下）
硬件加速是**严格选择加入** - KVision 默认使用 CPU 解码：
* **视频解码（GPU / CPU）**：
  * 全局模式：`CPU`（默认）或`Auto (GPU)`。
  * Auto layout camera threshold (`maxGpuStreams`) and shared concurrent **GPU slot limit (`1–64`, `maxGpuSlots`)** across all windows (live changes rebalance smoothly after 300 ms).
  * **Full-screen priority** and automatic **VRAM / RAM safety guard** (NVML, Linux DRM sysfs, Windows DXGI) with a 30-second driver circuit breaker and `VRAM limit` status indicator.
  * **允许在辅助窗口中进行 GPU 解码**和 **在视口徽章中显示解码详细信息**。
  * 每个布局覆盖（*默认/GPU/CPU*）。
* **性能概况（弱硬件）**（独立于 CPU/GPU 解码）：
  * **正常（完整）**：原始分辨率、平滑缩放、不限制 FPS（默认）。
  * **Eco (Smooth)**: Configurable grid FPS cap (`5 / 8 / 10 / 12 / 15`), B-frame skipping, smart downscaling of streams wider than `960 px` to `640 px` (leaving regular sub-streams untouched), and disabled grid smoothing.
  * **Ultra-Eco（关键帧）**：仅在具有 4 个以上摄像机的网格上使用关键帧。
  * 全原生画质和FPS在全屏、1:1模式下自动还原，快速播放。
* **Pause video decoding & rendering when window is minimized**: Per-window pause across Windows, X11, and Wayland/KWin while keeping RTSP connections alive.
* **Global Camera Stream**: Switch all *Auto* cameras globally between `Auto`, `Main stream`, and `Sub-stream` (manually pinned cameras keep their choice).

#### 3c.远程控制 — LAN WebUI（在“设置”下）
内置本地网络 Web 控制面板（**默认禁用**）：
* **Protocol & Security**: Defaults to **HTTPS (TLS 1.2+)** with an auto-generated self-signed certificate (or custom `.crt`/`.key`), HTTP Digest authentication, configurable workstation name, and port (default `8787`).
* **WebUI 功能**：
  * Per-window controls for Main and each Auxiliary window (layout switch, fullscreen, open/close auxiliary windows, 3-second **Identify monitors** overlay, placement/view persistence toggles, reset window positions).
  * **Live Grid Preview**: Supports up to `9×9` (81 cameras), on-demand snapshots preserving aspect ratio & `Video fit`, and a **Hide badges** toggle.
  * 远程 GPU/CPU、插槽限制、性能配置文件、徽章字体大小、覆盖和上下文菜单控件。
  * 实时双线统计图表（CPU/GPU/VRAM/RAM/网络）。
  * **NVR 状态模式**（错误详细信息、每个录像机静音、*立即检查*）。
  * **备份管理器（`ConfigBackup`）和导出/导入**：发现`backups/`和`KVision.conf.bak`，创建新备份（`0600`），支持本地主机端恢复和导入，并具有**强制安全备份**和**双重确认**。下载需要 **HTTPS** 并提供**无密码**（编辑 WebUI 密码/哈希、NVR 密码、`streamKey` 和 RTSP URL 凭据）或 **完整**（安全警告后）。
  * 实时**诊断日志记录切换**和日志下载、只读**审核日志查看器**、更新检查和远程重启。
* **IP 访问控制（仅限桌面/CLI，默认拒绝）**：默认允许专用 LAN 网络 (RFC 1918) 和本地主机。支持单个 IP、CIDR 子网和 IPv4 范围（阻止列表始终覆盖白名单）、实时 IP 测试器、公共/通配符警告以及最近阻止的 IP（一键式 *+ 允许*）。
* **30 天审核日志 (`remote_audit.jsonl`)**：仅限所有者的持久登录、锁定、阻止的 IP、服务器事件和 WebUI 操作日志，具有类别过滤（*全部/登录/操作/阻止*）和搜索。保留（默认 `30` 天，范围 `1–3650`）只能通过 `KVision.conf` 或 CLI 进行编辑。

### 4. Import / Export (Backup Icon)
在 Linux 和 Windows 之间传输完整的配置 (`KVision.conf` / `KVision.ini`)，具有自动路径清理、不兼容文件夹/TLS 证书路径清理、导入前的安全备份以及活动配置文件路径信息。

### 5. Changelog (Document/Clock Icon)
KVision 版本、新功能和错误修复的交互式发布历史记录。

### 6. 关于（信息图标）
版本信息、作者信用、原始 `cctv-viewer` 信用、GitHub/支持链接以及 `tools/` 下有用的存储库脚本的链接。

---

## 10. Keyboard Shortcuts and Mouse Controls

### 键盘快捷键：
| 键/快捷键 | 行动 |
|---|---|
| **F** / **F11** | 切换全屏模式。 |
| **中号** | 音频静音/取消静音（有音频的活动摄像头）。 |
| **空间** | 在播放存档窗口中播放/暂停。 |
| **Alt + 1** 到 **Alt + 9** | 切换到预设/布局索引 1 到 9。 |
| **Alt + 向左箭头** | 切换到上一个预设/布局。 |
| **Alt + 向右箭头** | 切换到下一个预设/布局。 |
| **箭头键（上/下/左/右）** | 在相机视口之间导航活动选择。 |
| **Shift + 箭头键** | 选择多个相邻视口（例如，用于单元格合并）。 |
| **Ctrl + F** / **Ctrl + S** | 打开/切换相机搜索。 |
| **Ctrl + N** | 打开一个新的辅助窗口。 |
| **Ctrl + Q** | 退出 KVision（出现确认提示）。 |
| **F2** | 在*布局和网格工具*中编辑自定义网格划分。 |
| **+** / **-** | 光学变焦（支持 PTZ 的海康威视摄像机）。 |
| **箭头键**（全屏/1x1/PTZ 键盘打开） | 手持具有平移/倾斜 PTZ 功能的海康威视摄像机；松开即可停止。 |
| **Shift**（拖动选取框） | 交互式缩放期间锁定 16:9 宽高比。 |
| **Esc键** | 退出全屏/关闭活动对话框，关闭 PTZ 板、*选项/设置*、*录像机摄像机*或*布局和网格工具*。 |

### 鼠标交互：
* **鼠标左键**：
  * **双击**相机图块可将其最大化至全屏；再次双击可恢复网格。
  * 拖动播放存档中的时间线以实现平滑导航。
* **Middle mouse button (wheel click & drag)**:
  * 平移数字缩放视频（实时、存档和迷你播放器）。
* **Right mouse button (Context Menu)**:
  * 打开单击图块的快速操作（删除、重命名、添加摄像机、主/子流选择、宽高比、合并/分割、视口设置）。
* **鼠标滚轮**：
  * Zoom the timeline in Playback Archive.

---

## 11. Taking Snapshots and Path Configuration

从实时视图或回放存档中的任何视口捕获高质量快照。

### 拍摄快照：
1. 单击任意视口右下角的相机图标叠加层。
2. 该帧保存为 JPEG（质量 98 — 几乎无损）。
3. 相机图标呈橙色闪烁 (`#ff7a00`) 1 秒以进行确认。
4. **全分辨率**：无论图块大小或显示缩放比例如何，都会以流的完整本机解码器分辨率捕获存档快照。

### Saving Path Configurations:
1. Go to **Settings** (gear icon).
2. Under **Saving**, configure:
   * **默认快照路径**：快照文件夹（默认为操作系统图片文件夹，例如 `Pictures/CCTV`）。
   * **默认录制路径**：下载的 MP4 剪辑的文件夹（默认为操作系统视频文件夹，例如 `Videos/CCTV`）。
   * **临时下载文件夹 (`Default` / `Custom`)**：用于 MP4 导出期间创建的临时 `.pspart` 文件的文件夹。
3. 单击 `...` 打开本机操作系统文件夹选择器。
4. **浏览器按钮行为**：在配置的路径中打开（如果存在）；否则回退到您的主目录。

### 用户界面设置 (UI)：
1. 转到**设置→用户界面**。
2. 自定义图块叠加和可读性：
   * **在左上角显示频道状态**（默认启用）。
   * **在左下角显示相机信息**（默认启用）。
   * **在视口徽章中显示解码详细信息**（默认禁用）- 显示 GPU/CPU 驱动程序和估计的 VRAM。
   * **仅在悬停时显示控件图标**（默认启用）。
   * **仅在悬停时显示信息字段**（默认禁用）。
   * **视口徽章字体大小**和**操作和音量栏背景透明度** (`0%–100%`)。

---

## 12. 无头 CLI 远程控制和版本检查（SSH / 控制台）

KVision includes a headless console mode that runs **without a desktop display server (`DISPLAY` / Wayland)**, making it ideal for managing a camera workstation over SSH. It communicates with the running desktop instance over a user-scoped local IPC socket (`kvision-ctl-<hash>`) — on Linux, `libPlayCtrl.so` is lazy-loaded so stdout and `--json` output contain no `XOpenDisplay` noise.

### 基本命令
```bash
# Check binary version and the running KVision instance version (PID, uptime)
kvision version
kvision version --running          # prints only the running version (exit 1 if stopped)
kvision version --running --json

# Show running instance status, station name, config file, and active WebUI URLs
kvision status
kvision status --json

# Inspect WebUI Remote Control status (live or saved KVision.conf if stopped)
kvision remote status
kvision remote status --json

# Interactive setup wizard in the terminal (hidden password prompt)
kvision remote setup

# Enable and configure WebUI in one command (recommended: --password-stdin)
printf 'StrongPass123\n' | kvision remote enable --user admin --port 8787 --https --station-name "Gate" --password-stdin

# Update IP access rules or regenerate the self-signed TLS certificate on the fly
kvision remote config --allow-private true --allow-ip "10.0.0.0/24" --block-ip "192.168.1.99"
kvision remote config --regen-cert

# Disable WebUI immediately (version/status/remote CLI remains available)
kvision remote disable
```

### 常用选项

* `-c, --config <path>` — target a custom `KVision.conf` / `KVision.ini` file.
* `--demo` — target an isolated `--demo` mode instance.
* `--json` — 输出机器可读的 JSON（与 `jq` 完美配合）。
* `--require-running` — exit with an error if no matching KVision instance is running.
* `-u, --user <name>` — HTTP 摘要用户名。
* `--password-prompt` / `--password-stdin` — enter password safely without leaving it in shell history or `ps` (min 8 characters).
* `-p, --port <1024-65535>` — WebUI 监听端口（默认 `8787`）。
* `--https` / `--http` — serve over TLS 1.2+ (default) or plain HTTP.
* `--cert <path>` / `--key <path>` / `--regen-cert` — use custom PEM certificate/key files or regenerate the auto self-signed certificate.
* `--station-name <name>` — custom workstation name shown in the WebUI header.
* `--allow-private <true|false>` / `--allow-loopback <true|false>` — 切换 RFC 1918 LAN 和本地主机访问。
* `--allow-ip <rules>` / `--block-ip <rules>` — IP/CIDR/IPv4 范围允许列表和阻止列表（阻止列表始终覆盖允许列表）。
* `--audit-retention <days>` — 审核日志保留期限（`1–3650` 天）。

### 离线后备和安全说明

* **当 KVision 未运行时**，`kvision remote enable|config|disable` 验证所有输入并将它们离线保存到 `KVision.conf`（包括摘要 `passwordHash`），以便它们在下次启动时自动应用。在自动化脚本中传递 `--require-running` 以需要实时实例。
* **当 KVision 运行时**，如果“设置”窗口打开，更新会立即应用并实时同步到“设置 → 远程控制”。
* **User ownership**: The local IPC socket is restricted to the same OS user running KVision on the desktop. If you connect via SSH as `root`, run `sudo -u <desktop-user> kvision remote ...`.
* 与打包的二进制文件和 `.AppImage` 文件的工作方式相同（如果 `.AppImage` 不在 `$PATH` 中，则使用 `.AppImage` 的完整路径）。
