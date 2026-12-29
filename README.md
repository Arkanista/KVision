<p align="center"><img src="images/256.png" width="112" alt="KVision VMS logo"></p>

<h1 align="center">KVision VMS</h1>

<p align="center">
  Cross-platform desktop CCTV &amp; Hikvision NVR/DVR Video Management System<br>
  for low-latency live viewing, synchronized archive playback, PTZ, and MP4 export.
</p>

<p align="center">
  <a href="https://github.com/Arkanista/KVision/releases/tag/v3.4.1"><img src="https://img.shields.io/badge/release-v3.4.1-00c8b4.svg" alt="Release v3.4.1"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/License-GPLv3-blue.svg" alt="License: GPL v3"></a>
  <img src="https://img.shields.io/badge/platform-Linux%20x86__64%20%7C%20Windows%20x64-555.svg" alt="Platforms">
  <a href="https://snapcraft.io/kvision"><img src="https://img.shields.io/badge/Snap%20Store-kvision-82bea0.svg?logo=snapcraft&logoColor=white" alt="Snap Store"></a>
  <a href="https://buymeacoffee.com/arkanis"><img src="https://img.shields.io/badge/Buy%20Me%20a%20Coffee-Donate-yellow.svg?style=flat&logo=buy-me-a-coffee&logoColor=black" alt="Buy Me A Coffee"></a>
</p>

<p align="center">
  <a href="#screenshots">Screenshots</a> ·
  <a href="#highlights">Highlights</a> ·
  <a href="#install">Install</a> ·
  <a href="#documentation">Documentation</a> ·
  <a href="#credits--support">Credits &amp; Support</a> ·
  <a href="#license">License</a>
</p>

<p align="center"><a href="images/screenshot_main_grid.png"><img src="images/screenshot_main_grid.png" width="820" alt="KVision VMS Live View Grid (3x3) &amp; Layout Groups"></a></p>

## Screenshots

| Cloud Light Theme: Live View Grid (3x3) | Cloud Light Theme: Recorders Manager |
| :---: | :---: |
| <a href="images/screenshot_main_grid_cloud_light.png"><img src="images/screenshot_main_grid_cloud_light.png" width="400" alt="Cloud Light Theme: Live View Grid (3x3)"/></a> | <a href="images/screenshot_recorders_cloud_light.png"><img src="images/screenshot_recorders_cloud_light.png" width="400" alt="Cloud Light Theme: Recorders Manager"/></a> |

<details>
<summary><b>More screenshots (click to expand)</b></summary>
<br>

| Cloud Light Theme: Color Themes | Cloud Light Theme: HTTPS Remote Control |
| :---: | :---: |
| <a href="images/screenshot_themes_cloud_light.png"><img src="images/screenshot_themes_cloud_light.png" width="380" alt="Cloud Light Theme: Color Themes"/></a> | <a href="images/screenshot_remote_control_cloud_light.png"><img src="images/screenshot_remote_control_cloud_light.png" width="380" alt="Cloud Light Theme: HTTPS Remote Control"/></a> |

| Web Remote Control Panel (HTTPS) | Web Remote Control: Live Grid Preview |
| :---: | :---: |
| <a href="images/screenshot_webui_panel.jpg"><img src="images/screenshot_webui_panel.jpg" height="320" alt="Web Remote Control Panel (HTTPS)"/></a> | <a href="images/screenshot_webui_grid_preview.jpg"><img src="images/screenshot_webui_grid_preview.jpg" width="380" alt="Web Remote Control: Live Grid Preview"/></a> |

| Synchronized Archive Playback & Timeline | NVR Camera List & Thumbnails |
| :---: | :---: |
| <a href="images/screenshot_archive_playback.png"><img src="images/screenshot_archive_playback.png" width="380" alt="Synchronized Archive Playback & Timeline"/></a> | <a href="images/screenshot_nvr_cameras.png"><img src="images/screenshot_nvr_cameras.png" width="380" alt="NVR Camera List & Thumbnails"/></a> |

| Hikvision NVR Recorders Manager | Presets & Custom Badge Colors |
| :---: | :---: |
| <a href="images/screenshot_nvr_settings.png"><img src="images/screenshot_nvr_settings.png" width="380" alt="Hikvision NVR Recorders Manager"/></a> | <a href="images/screenshot_presets.png"><img src="images/screenshot_presets.png" width="380" alt="Presets & Custom Badge Colors"/></a> |

| Layout Groups & Top-Bar Ordering | System & Monitoring Settings |
| :---: | :---: |
| <a href="images/screenshot_layout_groups.png"><img src="images/screenshot_layout_groups.png" width="380" alt="Layout Groups & Top-Bar Ordering"/></a> | <a href="images/screenshot_app_settings.png"><img src="images/screenshot_app_settings.png" width="380" alt="System & Monitoring Settings"/></a> |

| User Interface & Context Menu Settings | Archive Recording Downloader (MP4 Export) |
| :---: | :---: |
| <a href="images/screenshot_ui_settings.png"><img src="images/screenshot_ui_settings.png" width="380" alt="User Interface & Context Menu Settings"/></a> | <a href="images/screenshot_download_recordings.png"><img src="images/screenshot_download_recordings.png" width="380" alt="Archive Recording Downloader (MP4 Export)"/></a> |

</details>

---

> [!IMPORTANT]
> **Important Disclaimer & User Information:**
> * **Original Author:** This project is a fork and modification of the original [cctv-viewer](https://github.com/iEvgeny/cctv-viewer) created by **Evgeny S. Maksimov** ([@iEvgeny](https://github.com/iEvgeny)).
> * **Built with AI Assistance:** This version has been heavily modified and built using **Gemini** and **Claude** AI assistants.
> * **Not a Professional Programmer:** I am not a professional software developer. This is a personal project created for my own needs.
> * **Use At Your Own Risk:** The program is provided "as is", without warranty of any kind. You use this software entirely at your own responsibility and risk.
> * **Do Not Contact Me for Support:** Please do not contact me with support questions, bug reports, or help requests. I cannot and will not provide technical support.
> * **NEVER Run As Root:** For security and safety reasons, **NEVER run this program as root or with administrator privileges**.
>
> **Project Goal:** This project was created for the sole purpose of allowing me to completely abandon Windows on my system by replacing the essential camera viewing and playback functionality of the Hikvision iVMS-4200 software on Linux.

---

## Highlights

| Capability | Overview |
| :--- | :--- |
| **Multi-camera Live View** | Customizable grids, drag-and-drop swapping, cell merging, layout groups, zoom/pan, and instant JPEG snapshots. |
| **Hikvision NVR/DVR & PTZ** | ISAPI + SDK auto-discovery, WAN/NAT mode, port checker, encrypted streams support, 8-way PTZ D-pad, animated recorder reordering, and collapsible thumbnails. |
| **Synchronized Archive Playback** | Multi-camera timeline sync, classic motion markers (`#ffe600`), retention pills, color-coded viewports/calendar dots, playhead dragging, and 30-min Quick Playback. |
| **Direct MP4 Export** | Export multiple cameras simultaneously with quick duration presets (`+15m` / `+30m` / `+1h` / `+2h`) and real-time progress tracking. |
| **Hardware GPU Decoding & Eco** | Opt-in VA-API / NVDEC GPU decoding with VRAM/RAM safety guards, Normal / Eco / Ultra-Eco profiles, and pause-on-minimize support. |
| **5 Color Themes (KVision & Cloud)** | Live-switchable **KVision Dark / Grey / Light** and **Cloud Dark / Light** themes (matching WebUI themes) with docked or full-width top bars. |
| **HTTPS Web Remote & Headless CLI** | Disabled-by-default LAN HTTPS control panel with IP ACL, audit log, and backups — plus SSH/headless `kvision` & `kvision-ctl` commands. |
| **Multi-Monitor & Real-Time Sync** | Independent auxiliary windows with real-time `QFileSystemWatcher` config sync and per-monitor window/view restoration (X11, Wayland, Windows). |
| **Cross-Platform & 23 Languages** | Native Linux and Windows x64 builds, cross-platform `.conf`/`.ini` import/export, and 23 live-switchable UI languages. |

See the complete **[Feature Reference](docs/FEATURES.md)** for details and layout grouping guides.

---

## Install

Latest stable release: **[`v3.4.1`](https://github.com/Arkanista/KVision/releases/tag/v3.4.1)** (automated rolling builds: [`linux-latest`](https://github.com/Arkanista/KVision/releases/tag/linux-latest), [`windows-latest`](https://github.com/Arkanista/KVision/releases/tag/windows-latest)).

| Platform / Channel | Install Command (Recommended) |
| :--- | :--- |
| **Ubuntu / Debian / Linux Mint (APT)** | `curl -fsSL https://arkanista.github.io/KVision/apt/install.sh \| sudo bash` |
| **Ubuntu Snap Store** | `sudo snap install kvision` ([snapcraft.io/kvision](https://snapcraft.io/kvision)) |
| **Fedora / RHEL / Rocky Linux (DNF)** | `curl -fsSL https://arkanista.github.io/KVision/rpm/install.sh \| sudo bash` |
| **Arch Linux / CachyOS / Manjaro (Pacman)** | `curl -fsSL https://arkanista.github.io/KVision/arch/install.sh \| sudo bash` |
| **NixOS / Nix Flakes (`x86_64-linux`)** | `nix run github:Arkanista/KVision` |
| **AppImage / Flatpak / Windows x64** | Download from [v3.4.1 Release](https://github.com/Arkanista/KVision/releases/tag/v3.4.1) |

For manual `.deb` / `.rpm` / `.pkg.tar.zst` tables, AppImage FUSE notes, Flatpak commands, `flake.nix` configuration, and Windows installer/portable details, see the **[Full Installation & Download Guide](docs/INSTALL.md)**.

---

## Documentation

| Guide | Contents |
| :--- | :--- |
| **[Installation & Downloads](docs/INSTALL.md)** | Signed APT/DNF/Pacman repos, Snap, AppImage, Flatpak, NixOS Flakes, Windows `.exe`/`.zip`, manual package tables |
| **[Feature Reference](docs/FEATURES.md)** | Every feature in detail, color themes, and the Layout Groups guide |
| **[CLI & Remote Control](docs/CLI_AND_REMOTE.md)** | Headless `kvision` CLI commands (SSH/JSON/WebUI setup) and `kvision-ctl` session launcher |
| **[Network & Troubleshooting](docs/TROUBLESHOOTING.md)** | WAN/NAT & VPN guidance, port forwarding table, black-screen fixes, KDE/Wayland scaling, cursor themes, FFmpeg flags |
| **[Building from Source](docs/BUILDING.md)** | Hardware benchmarks, dependencies, Arch `makepkg`, Ubuntu/Debian build, generic CMake |
| **[Building on Windows](BUILD_WINDOWS.md)** | MSVC 2022, Qt 5.15.2, FFmpeg, Hikvision SDK, and `windeployqt` guide |
| **[User Manual](INSTRUCTIONS.md)** | Daily usage guide — also in [Polish](INSTRUKCJA.md) and 21 other languages (`INSTRUCTIONS_*.md`) |
| **[Changelog](CHANGELOG.md)** | Full release history |

---

## Credits & Support

* **Original project:** [cctv-viewer](https://github.com/iEvgeny/cctv-viewer) by **Evgeny S. Maksimov** ([@iEvgeny](https://github.com/iEvgeny)).
* **Inspiration:** Thanks to **[@cloudit24](https://github.com/cloudit24)** for parallel fork development and UI/layout inspiration.

If you find KVision useful, you can support its development by buying me a coffee:

<a href="https://buymeacoffee.com/arkanis" target="_blank"><img src="https://cdn.buymeacoffee.com/buttons/v2/default-yellow.png" alt="Buy Me A Coffee" height="42"></a>

---

## License

This project is licensed under the [GPL v3 License](LICENSE).
