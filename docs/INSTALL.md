[← Back to README](../README.md)

# Installation & Downloads

## Pre-compiled Packages (`v3.4.6` & Automated Rolling Builds)

Pre-built binary packages for **Windows x64**, **Arch Linux / CachyOS**, **Debian / Ubuntu / Linux Mint (`.deb`)**, **Fedora / RHEL / Rocky Linux (`.rpm`)**, **Flatpak**, **Ubuntu Snap Store**, and **Universal Linux (`AppImage`)** are attached directly to the [v3.4.6 Release](https://github.com/Arkanista/KVision/releases/tag/v3.4.6) (latest automated builds from `master` are also published under [`linux-latest`](https://github.com/Arkanista/KVision/releases/tag/linux-latest) and [`windows-latest`](https://github.com/Arkanista/KVision/releases/tag/windows-latest)).

---

### Debian, Ubuntu & Linux Mint (APT Repository & `.deb`)

**Official Signed APT Repository (Recommended — Automatic Updates):**
```bash
curl -fsSL https://arkanista.github.io/KVision/apt/install.sh | sudo bash
```
Once added, KVision stays up to date automatically via `sudo apt update && sudo apt upgrade` (supports `amd64` on Ubuntu 22.04/24.04/26.04/26.10, Debian 12/13, and Linux Mint 21.x/22.x/23.x). Public key and manual DEB822 setup are also available at **[arkanista.github.io/KVision](https://arkanista.github.io/KVision/)**.

Or download the `.deb` file matching your base distribution manually (native `.deb` packages link dynamically against your distribution's system FFmpeg ABI):

| Package File (`v3.4.6`) | Compatible Distributions |
| :--- | :--- |
| [`kvision_3.4.6-1_debian12_amd64.deb`](https://github.com/Arkanista/KVision/releases/download/v3.4.6/kvision_3.4.6-1_debian12_amd64.deb) | **Debian 12 (`bookworm`)**, **LMDE 6 (`Faye`)** |
| [`kvision_3.4.6-1_debian13_amd64.deb`](https://github.com/Arkanista/KVision/releases/download/v3.4.6/kvision_3.4.6-1_debian13_amd64.deb) | **Debian 13 (`trixie`)**, **LMDE 7 (`Gigi`)** |
| [`kvision_3.4.6-1_ubuntu22.04_amd64.deb`](https://github.com/Arkanista/KVision/releases/download/v3.4.6/kvision_3.4.6-1_ubuntu22.04_amd64.deb) | **Ubuntu 22.04 LTS (`jammy`)**, **Linux Mint 21.x** (`Vanessa` / `Vera` / `Victoria` / `Virginia`) |
| [`kvision_3.4.6-1_ubuntu24.04_amd64.deb`](https://github.com/Arkanista/KVision/releases/download/v3.4.6/kvision_3.4.6-1_ubuntu24.04_amd64.deb) | **Ubuntu 24.04 LTS (`noble`)**, **Linux Mint 22.x** (`Wilma` / `Xia` / `Zena`) |
| [`kvision_3.4.6-1_ubuntu26.04_amd64.deb`](https://github.com/Arkanista/KVision/releases/download/v3.4.6/kvision_3.4.6-1_ubuntu26.04_amd64.deb) | **Ubuntu 26.04 LTS (`resolute`)**, **Linux Mint 23.x** |
| [`kvision_3.4.6-1_ubuntu26.10_amd64.deb`](https://github.com/Arkanista/KVision/releases/download/v3.4.6/kvision_3.4.6-1_ubuntu26.10_amd64.deb) | **Ubuntu 26.10** |

To install the matching `.deb` package (use `apt install ./file.deb` rather than `dpkg -i` so all Qt5/QML and FFmpeg runtime dependencies are pulled automatically; on Ubuntu make sure the `universe` repository is enabled):
```bash
sudo apt update
sudo apt install ./kvision_3.4.6-1_<distro>_amd64.deb
```
*(You can also build `.deb` or `AppImage` packages locally with `./tools/build_deb.sh` and `./tools/build_appimage.sh`.)*

---

### Ubuntu Snap Store (Snap)

Install directly from the **[Ubuntu Snap Store (`snapcraft.io/kvision`)](https://snapcraft.io/kvision)** or via Ubuntu App Center:
```bash
sudo snap install kvision
```
Snap builds are published automatically on every tagged release (`vX.Y.Z`) and update automatically in the background via `snapd`.

> [!NOTE]
> The Snap package uses strict confinement (`core22`). If you prefer unrestricted host filesystem access or native system FFmpeg/GPU drivers on Ubuntu/Debian, use the signed [APT repository](#debian-ubuntu--linux-mint-apt-repository--deb) above instead.

---

### Fedora, RHEL & Rocky Linux (DNF Repository & `.rpm`)

**Official Signed DNF/RPM Repository (Recommended — Automatic Updates):**
```bash
curl -fsSL https://arkanista.github.io/KVision/rpm/install.sh | sudo bash
```
Once added, KVision stays up to date automatically via `sudo dnf upgrade`.

Or download and install the matching `.rpm` manually:

| Package File (`v3.4.6`) | Compatible Distributions |
| :--- | :--- |
| [`kvision-3.4.6-1.fc44.x86_64.rpm`](https://github.com/Arkanista/KVision/releases/download/v3.4.6/kvision-3.4.6-1.fc44.x86_64.rpm) | **Fedora 44** |
| [`kvision-3.4.6-1.fc45.x86_64.rpm`](https://github.com/Arkanista/KVision/releases/download/v3.4.6/kvision-3.4.6-1.fc45.x86_64.rpm) | **Fedora 45** |
| [`kvision-3.4.6-1.el9.x86_64.rpm`](https://github.com/Arkanista/KVision/releases/download/v3.4.6/kvision-3.4.6-1.el9.x86_64.rpm) | **RHEL 9 / Rocky Linux 9 / AlmaLinux 9** |

```bash
sudo dnf install ./kvision-3.4.6-1.<distro>.x86_64.rpm
```

---

### Arch Linux / CachyOS / Manjaro (Pacman Repository & Manual Install)

**Official Signed Pacman Repository (Recommended — Automatic Updates):**
```bash
curl -fsSL https://arkanista.github.io/KVision/arch/install.sh | sudo bash
```
Once added, KVision stays up to date automatically via `sudo pacman -Syu`.

Or download and install the package manually:
* **[Download kvision-3.4.6-1-x86_64.pkg.tar.zst](https://github.com/Arkanista/KVision/releases/download/v3.4.6/kvision-3.4.6-1-x86_64.pkg.tar.zst)**

To install the downloaded package:
```bash
sudo pacman -U kvision-3.4.6-1-x86_64.pkg.tar.zst
```

> [!NOTE]
> The Arch Linux package is built automatically in CI using `archlinux:latest` (and `./tools/build_arch.sh`) with modern system libraries including FFmpeg 9 (`libavutil.so.61` / `libavformat.so.63`) on Arch Linux / CachyOS.

---

### Universal Linux (`AppImage`)

Best if you want a zero-dependency single-file executable that works across Debian, Ubuntu, Linux Mint, Fedora, Arch, etc. (`glibc >= 2.35`, i.e., Ubuntu 22.04+, Debian 12+, Linux Mint 21+):
* **[Download KVision-3.4.6-x86_64.AppImage](https://github.com/Arkanista/KVision/releases/download/v3.4.6/KVision-3.4.6-x86_64.AppImage)**
```bash
chmod +x KVision-3.4.6-x86_64.AppImage
./KVision-3.4.6-x86_64.AppImage
```

> [!NOTE]
> **AppImage runtime notes:**
> * **Ubuntu 22.04 / 24.04+ (missing FUSE 2):** Fresh Ubuntu installations do not ship `libfuse2` by default. If launching the AppImage fails with a FUSE error, either install FUSE 2 (`sudo apt install libfuse2` on Ubuntu 22.04 or `sudo apt install libfuse2t64` on Ubuntu 24.04+) or run it directly without FUSE via `./KVision-3.4.6-x86_64.AppImage --appimage-extract-and-run`.
> * **Display server:** The AppImage bundles Qt platform plugins for both **X11 / XWayland (`xcb`)** and **native Wayland (`wayland`)**.

---

### Flatpak (`x86_64`)

* **[Download KVision-3.4.6-x86_64.flatpak](https://github.com/Arkanista/KVision/releases/download/v3.4.6/KVision-3.4.6-x86_64.flatpak)**
```bash
flatpak install --user KVision-3.4.6-x86_64.flatpak
flatpak run io.github.arkanista.KVision
```

---

### NixOS / Nix Flakes (`x86_64-linux`)

Run directly without installing:
```bash
nix run github:Arkanista/KVision
```
Or add to your NixOS configuration `flake.nix`:
```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    kvision.url = "github:Arkanista/KVision";
    kvision.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs = { nixpkgs, kvision, ... }: {
    nixosConfigurations.<hostname> = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      modules = [{
        environment.systemPackages = [
          kvision.packages.x86_64-linux.default
        ];
      }];
    };
  };
}
```

---

### Windows 10 / 11 (x64 Installer & Portable ZIP)

* **Installer (`.exe`):** **[Download KVision-windows-x64-setup.exe (v3.4.6)](https://github.com/Arkanista/KVision/releases/download/v3.4.6/KVision-windows-x64-setup.exe)** — Inno Setup wizard with Start Menu / Desktop shortcuts, per-user or system-wide install, and an uninstaller.
* **Portable (`.zip`):** **[Download KVision-windows-x64.zip (v3.4.6)](https://github.com/Arkanista/KVision/releases/download/v3.4.6/KVision-windows-x64.zip)** — compiled with MSVC 2022, Qt 5.15.2, FFmpeg 8.1.4 (trimmed), and Hikvision SDK. Extract anywhere and run `kvision.exe`.

> [!NOTE]
> The Windows builds are currently unsigned; on first launch Windows SmartScreen may show an *"Unknown publisher"* warning (*More info → Run anyway*).
