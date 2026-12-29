#!/usr/bin/env python3
"""
Build signed static Linux package repositories (APT, RPM/DNF, Arch/Pacman staging)
and a multi-platform GitHub Pages landing page from KVision release assets.
"""

from __future__ import annotations

import argparse
import gzip
import html
import os
import re
import shutil
import subprocess
from pathlib import Path

DISTRO_TO_SUITE = {
    "debian12": "bookworm",
    "debian13": "trixie",
    "ubuntu22.04": "jammy",
    "ubuntu24.04": "noble",
    "ubuntu26.04": "resolute",
    "ubuntu26.10": "ubuntu26.10",
}

SUITE_LABELS = {
    "bookworm": "Debian 12 (bookworm) / LMDE 6",
    "trixie": "Debian 13 (trixie) / LMDE 7",
    "jammy": "Ubuntu 22.04 LTS (jammy) / Linux Mint 21.x",
    "noble": "Ubuntu 24.04 LTS (noble) / Linux Mint 22.x",
    "resolute": "Ubuntu 26.04 LTS (resolute) / Linux Mint 23.x",
    "ubuntu26.10": "Ubuntu 26.10",
}

RPM_TARGET_LABELS = {
    "fc44": "Fedora 44",
    "fc45": "Fedora 45",
    "el9": "RHEL 9 / Rocky Linux 9 / AlmaLinux 9",
}


def run_cmd(cmd: list[str], *, cwd: Path | None = None, stdout_path: Path | None = None) -> str:
    if stdout_path is not None:
        with stdout_path.open("wb") as out_f:
            res = subprocess.run(cmd, cwd=cwd, stdout=out_f, stderr=subprocess.PIPE, check=False)
        if res.returncode != 0:
            raise RuntimeError(f"Command failed ({' '.join(cmd)}): {res.stderr.decode('utf-8', 'replace')}")
        return ""
    res = subprocess.run(cmd, cwd=cwd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, check=False)
    if res.returncode != 0:
        raise RuntimeError(f"Command failed ({' '.join(cmd)}): {res.stderr.decode('utf-8', 'replace')}")
    return res.stdout.decode("utf-8", "replace")


def detect_gpg_fingerprint() -> str:
    out = run_cmd(["gpg", "--batch", "--list-secret-keys", "--with-colons"])
    for line in out.splitlines():
        parts = line.split(":")
        if parts[0] == "fpr" and len(parts) > 9 and parts[9]:
            return parts[9]
    raise RuntimeError("No secret GPG key found in GNUPGHOME.")


def extract_distro_label(filename: str) -> str | None:
    m = re.search(r"_([a-zA-Z]+[0-9.]+)_([a-z0-9]+)\.deb$", filename)
    if not m:
        return None
    return m.group(1).lower()


def extract_rpm_target(filename: str) -> str | None:
    m = re.search(r"\.(fc\d+|el\d+)\.x86_64\.rpm$", filename)
    if not m:
        return None
    return m.group(1).lower()


def rpm_target_label(target: str) -> str:
    if target in RPM_TARGET_LABELS:
        return RPM_TARGET_LABELS[target]
    if target.startswith("fc"):
        return f"Fedora {target[2:]}"
    if target.startswith("el"):
        return f"RHEL / Rocky / AlmaLinux {target[2:]}"
    return target


def build_apt_install_script(pages_url: str, available_suites: list[str]) -> str:
    suites_str = " ".join(sorted(available_suites))
    return f"""#!/usr/bin/env bash
set -euo pipefail

REPO_URL="{pages_url}/apt"
KEYRING_PATH="/etc/apt/keyrings/kvision.gpg"
SOURCES_PATH="/etc/apt/sources.list.d/kvision.sources"
AVAILABLE_SUITES="{suites_str}"

if [ "$(id -u)" -ne 0 ]; then
    SUDO="sudo"
else
    SUDO=""
fi

ARCH="$(dpkg --print-architecture)"
if [ "$ARCH" != "amd64" ]; then
    echo "[-] Error: Unsupported architecture '$ARCH'. KVision APT packages are currently built for amd64." >&2
    exit 1
fi

if [ ! -r /etc/os-release ]; then
    echo "[-] Error: Cannot read /etc/os-release." >&2
    exit 1
fi
# shellcheck disable=SC1091
. /etc/os-release

CODENAME="${{UBUNTU_CODENAME:-${{DEBIAN_CODENAME:-${{VERSION_CODENAME:-}}}}}}"
if [ -z "$CODENAME" ] && [ -n "${{ID:-}}" ] && [ -n "${{VERSION_ID:-}}" ]; then
    CODENAME="${{ID}}${{VERSION_ID}}"
fi

if ! echo " $AVAILABLE_SUITES " | grep -q " $CODENAME "; then
    if [ "${{ID:-}}" = "ubuntu" ] && [ "${{VERSION_ID:-}}" = "26.10" ]; then
        CODENAME="ubuntu26.10"
    elif [ "${{ID:-}}" = "debian" ] && [ "${{VERSION_ID:-}}" = "12" ]; then
        CODENAME="bookworm"
    elif [ "${{ID:-}}" = "debian" ] && [ "${{VERSION_ID:-}}" = "13" ]; then
        CODENAME="trixie"
    fi
fi

if ! echo " $AVAILABLE_SUITES " | grep -q " $CODENAME "; then
    echo "[-] Error: Distribution codename '${{CODENAME:-unknown}}' is not yet available in this APT repository." >&2
    echo "    Available suites: $AVAILABLE_SUITES" >&2
    echo "    You can install the universal AppImage or Flatpak instead from: https://github.com/Arkanista/KVision/releases/latest" >&2
    exit 1
fi

echo "[*] Installing KVision VMS APT repository for suite '$CODENAME' ($ARCH)..."
if ! command -v curl >/dev/null 2>&1; then
    $SUDO apt-get update
    $SUDO apt-get install -y ca-certificates curl
fi

# Ensure Ubuntu 'universe' component is enabled for Qt5 QML runtime dependencies
if [ "${{ID:-}}" = "ubuntu" ] || [ -n "${{UBUNTU_CODENAME:-}}" ]; then
    if ! apt-cache show qml-module-qtquick-controls2 >/dev/null 2>&1; then
        echo "[*] Enabling Ubuntu 'universe' repository..."
        if [ -f /etc/apt/sources.list.d/ubuntu.sources ]; then
            $SUDO sed -i 's/^Components: main$/Components: main universe/' /etc/apt/sources.list.d/ubuntu.sources || true
            $SUDO sed -i 's/^Components: main restricted$/Components: main restricted universe/' /etc/apt/sources.list.d/ubuntu.sources || true
        fi
        if [ -f /etc/apt/sources.list ]; then
            $SUDO sed -i '/universe/!s/^\\(deb .* main.*\\)$/\\1 universe/' /etc/apt/sources.list || true
        fi
    fi
fi

$SUDO install -d -m 0755 /etc/apt/keyrings
$SUDO curl -fsSL "$REPO_URL/kvision-archive-keyring.gpg" -o "$KEYRING_PATH"
$SUDO chmod 0644 "$KEYRING_PATH"

$SUDO tee "$SOURCES_PATH" >/dev/null <<SOURCE
Types: deb
URIs: $REPO_URL
Suites: $CODENAME
Components: main
Architectures: amd64
Signed-By: $KEYRING_PATH
SOURCE

$SUDO apt-get update
$SUDO apt-get install -y kvision
echo "[+] KVision VMS installed and configured for automatic updates via 'apt upgrade'."
"""


def build_rpm_install_script(pages_url: str, available_targets: list[str]) -> str:
    targets_str = " ".join(sorted(available_targets))
    return f"""#!/usr/bin/env bash
set -euo pipefail

REPO_URL="{pages_url}/rpm"
KEY_URL="$REPO_URL/RPM-GPG-KEY-kvision"
REPO_PATH="/etc/yum.repos.d/kvision.repo"
AVAILABLE_TARGETS="{targets_str}"

if [ "$(id -u)" -ne 0 ]; then
    SUDO="sudo"
else
    SUDO=""
fi

ARCH="$(uname -m)"
if [ "$ARCH" != "x86_64" ]; then
    echo "[-] Error: Unsupported architecture '$ARCH'. KVision RPM packages are currently built for x86_64." >&2
    exit 1
fi

if [ ! -r /etc/os-release ]; then
    echo "[-] Error: Cannot read /etc/os-release." >&2
    exit 1
fi
# shellcheck disable=SC1091
. /etc/os-release

TARGET=""
MAJOR_VER="${{VERSION_ID%%.*}}"
case "${{ID:-}}" in
    fedora)
        TARGET="fc${{MAJOR_VER}}"
        ;;
    rhel|rocky|almalinux|centos|ol)
        TARGET="el${{MAJOR_VER}}"
        ;;
    *)
        for like in ${{ID_LIKE:-}}; do
            if [ "$like" = "fedora" ]; then
                TARGET="fc${{MAJOR_VER}}"
                break
            elif [ "$like" = "rhel" ] || [ "$like" = "centos" ]; then
                TARGET="el${{MAJOR_VER}}"
                break
            fi
        done
        ;;
esac

if [ -z "$TARGET" ] || ! echo " $AVAILABLE_TARGETS " | grep -q " $TARGET "; then
    echo "[-] Error: Distribution '${{ID:-unknown}} ${{VERSION_ID:-}}' (target '${{TARGET:-none}}') is not yet available in this RPM repository." >&2
    echo "    Available targets: $AVAILABLE_TARGETS" >&2
    echo "    You can install the universal AppImage or Flatpak instead from: https://github.com/Arkanista/KVision/releases/latest" >&2
    exit 1
fi

echo "[*] Installing KVision VMS RPM repository for target '$TARGET' ($ARCH)..."
if command -v rpm >/dev/null 2>&1; then
    $SUDO rpm --import "$KEY_URL"
fi

$SUDO tee "$REPO_PATH" >/dev/null <<REPO
[kvision]
name=KVision VMS Official Repository ($TARGET)
baseurl=$REPO_URL/$TARGET/x86_64
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=$KEY_URL
metadata_expire=6h
REPO

if command -v dnf >/dev/null 2>&1; then
    $SUDO dnf install -y kvision
else
    $SUDO yum install -y kvision
fi
echo "[+] KVision VMS installed and configured for automatic updates via 'dnf upgrade'."
"""


def build_arch_install_script(pages_url: str, fpr: str) -> str:
    return f"""#!/usr/bin/env bash
set -euo pipefail

REPO_URL="{pages_url}/arch"
KEY_URL="$REPO_URL/kvision-archive-keyring.asc"
KEY_FPR="{fpr}"

if [ "$(id -u)" -ne 0 ]; then
    SUDO="sudo"
else
    SUDO=""
fi

ARCH="$(uname -m)"
if [ "$ARCH" != "x86_64" ]; then
    echo "[-] Error: Unsupported architecture '$ARCH'. KVision Arch packages are currently built for x86_64." >&2
    exit 1
fi

echo "[*] Installing KVision VMS Pacman repository ($ARCH)..."
TMP_KEY="$(mktemp)"
trap 'rm -f "$TMP_KEY"' EXIT

curl -fsSL "$KEY_URL" -o "$TMP_KEY"
$SUDO pacman-key --add "$TMP_KEY"
$SUDO pacman-key --lsign-key "$KEY_FPR"

if ! grep -q '^\\[kvision\\]' /etc/pacman.conf; then
    $SUDO tee -a /etc/pacman.conf >/dev/null <<'CONF'

[kvision]
SigLevel = Required DatabaseOptional
Server = {pages_url}/arch/$arch
CONF
fi

$SUDO pacman -Sy --noconfirm kvision
echo "[+] KVision VMS installed and configured for automatic updates via 'pacman -Syu'."
"""


def build_index_html(
    version: str,
    repo: str,
    pages_url: str,
    apt_suites: list[str],
    rpm_targets: list[str],
    has_arch: bool,
    fpr: str,
) -> str:
    esc_ver = html.escape(version)
    esc_repo = html.escape(repo)
    esc_pages = html.escape(pages_url.rstrip("/"))
    esc_fpr = html.escape(fpr)
    tag = f"v{version}"
    dl_base = f"https://github.com/{esc_repo}/releases/download/{html.escape(tag)}"

    apt_section = ""
    if apt_suites:
        suite_rows = "\n".join(
            f"<tr><td><code>{html.escape(s)}</code></td><td>{html.escape(SUITE_LABELS.get(s, s))}</td></tr>"
            for s in sorted(apt_suites)
        )
        apt_section = f"""
  <section id="apt">
    <h2>Ubuntu, Debian &amp; Linux Mint (APT)</h2>
    <pre><code>curl -fsSL {esc_pages}/apt/install.sh | sudo bash</code></pre>
    <p>Future updates arrive automatically with <code>sudo apt update &amp;&amp; sudo apt upgrade</code>. (<a href="./apt/kvision-archive-keyring.asc">Public GPG Key</a>)</p>
    <details>
      <summary>Manual DEB822 setup</summary>
      <pre><code>sudo install -d -m 0755 /etc/apt/keyrings
sudo curl -fsSL {esc_pages}/apt/kvision-archive-keyring.gpg -o /etc/apt/keyrings/kvision.gpg
sudo tee /etc/apt/sources.list.d/kvision.sources &gt;/dev/null &lt;&lt;EOF
Types: deb
URIs: {esc_pages}/apt
Suites: $(. /etc/os-release &amp;&amp; echo "${{UBUNTU_CODENAME:-${{VERSION_CODENAME}}}}")
Components: main
Architectures: amd64
Signed-By: /etc/apt/keyrings/kvision.gpg
EOF
sudo apt update &amp;&amp; sudo apt install kvision</code></pre>
    </details>
    <table>
      <thead><tr><th>Suite</th><th>Compatible Distributions</th></tr></thead>
      <tbody>
        {suite_rows}
      </tbody>
    </table>
  </section>"""

    rpm_section = ""
    if rpm_targets:
        target_rows = "\n".join(
            f"<tr><td><code>{html.escape(t)}</code></td><td>{html.escape(rpm_target_label(t))}</td><td><a href=\"./rpm/kvision-{html.escape(t)}.repo\">kvision-{html.escape(t)}.repo</a></td></tr>"
            for t in sorted(rpm_targets)
        )
        rpm_section = f"""
  <section id="rpm">
    <h2>Fedora, RHEL, Rocky &amp; AlmaLinux (DNF / RPM)</h2>
    <pre><code>curl -fsSL {esc_pages}/rpm/install.sh | sudo bash</code></pre>
    <p>Future updates arrive automatically with <code>sudo dnf upgrade</code>. (<a href="./rpm/RPM-GPG-KEY-kvision">Public GPG Key</a>)</p>
    <table>
      <thead><tr><th>Target</th><th>Compatible Distributions</th><th>Repo File</th></tr></thead>
      <tbody>
        {target_rows}
      </tbody>
    </table>
  </section>"""

    arch_section = ""
    if has_arch:
        arch_section = f"""
  <section id="arch">
    <h2>Arch Linux, CachyOS &amp; Manjaro (Pacman)</h2>
    <pre><code>curl -fsSL {esc_pages}/arch/install.sh | sudo bash</code></pre>
    <p>Future updates arrive automatically with <code>sudo pacman -Syu</code>. (<a href="./arch/kvision-archive-keyring.asc">Public GPG Key</a>)</p>
    <details>
      <summary>Manual pacman.conf setup</summary>
      <pre><code>curl -fsSL {esc_pages}/arch/kvision-archive-keyring.asc | sudo pacman-key --add -
sudo pacman-key --lsign-key {esc_fpr}
sudo tee -a /etc/pacman.conf &gt;/dev/null &lt;&lt;'EOF'

[kvision]
SigLevel = Required DatabaseOptional
Server = {esc_pages}/arch/$arch
EOF
sudo pacman -Sy kvision</code></pre>
    </details>
  </section>"""

    return f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>KVision VMS — Official Downloads &amp; Package Repositories</title>
  <style>
    :root {{ color-scheme: dark light; }}
    body {{ font-family: system-ui, -apple-system, Segoe UI, Roboto, sans-serif; max-width: 880px; margin: 2.5rem auto; padding: 0 1.25rem; line-height: 1.55; }}
    h1 {{ margin-bottom: 0.25rem; }}
    h2 {{ margin-top: 2.2rem; border-bottom: 1px solid rgba(127, 127, 127, 0.25); padding-bottom: 0.3rem; }}
    pre, code {{ font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; }}
    pre {{ background: rgba(127, 127, 127, 0.14); border: 1px solid rgba(127, 127, 127, 0.3); border-radius: 8px; padding: 0.9rem 1rem; overflow-x: auto; }}
    table {{ border-collapse: collapse; width: 100%; margin-top: 0.6rem; }}
    th, td {{ text-align: left; padding: 0.45rem 0.6rem; border-bottom: 1px solid rgba(127, 127, 127, 0.22); }}
    a {{ color: #14b8a6; }}
    details {{ margin: 0.6rem 0; }}
    summary {{ cursor: pointer; font-weight: 600; }}
    .btns {{ display: flex; flex-wrap: wrap; gap: 0.6rem; margin: 0.8rem 0; }}
    .btn {{ display: inline-block; padding: 0.5rem 0.9rem; border-radius: 6px; border: 1px solid #14b8a6; text-decoration: none; font-weight: 600; }}
  </style>
</head>
<body>
  <h1>KVision VMS — Package Repositories &amp; Downloads</h1>
  <p>Official signed Linux repositories (APT, DNF/RPM, Pacman) and direct downloads for Windows, AppImage, Flatpak, and NixOS. Latest version: <strong>v{esc_ver}</strong>.</p>
  <p>
    <a href="https://github.com/{esc_repo}">GitHub Repository</a> &middot;
    <a href="https://github.com/{esc_repo}/releases/tag/{html.escape(tag)}">Release v{esc_ver} Notes</a> &middot;
    <a href="https://github.com/{esc_repo}/releases/latest">Latest Release</a>
  </p>
  {apt_section}
  {rpm_section}
  {arch_section}

  <section id="windows">
    <h2>Windows 10 / 11 (x64)</h2>
    <div class="btns">
      <a class="btn" href="{dl_base}/KVision-windows-x64-setup.exe">Download Installer (.exe)</a>
      <a class="btn" href="{dl_base}/KVision-windows-x64.zip">Download Portable (.zip)</a>
    </div>
    <p><small>Hosted directly on GitHub Releases. Builds are currently unsigned; if SmartScreen prompts, choose <em>More info &rarr; Run anyway</em>.</small></p>
  </section>

  <section id="universal">
    <h2>Universal Linux (AppImage, Flatpak &amp; NixOS)</h2>
    <div class="btns">
      <a class="btn" href="{dl_base}/KVision-{esc_ver}-x86_64.AppImage">Download AppImage (x86_64)</a>
      <a class="btn" href="{dl_base}/KVision-{esc_ver}-x86_64.flatpak">Download Flatpak (x86_64)</a>
    </div>
    <pre><code># Run directly via Nix Flakes
nix run github:{esc_repo}/{html.escape(tag)}</code></pre>
  </section>

  <hr style="margin-top:2.5rem;opacity:0.25;">
  <p><small>Repository signing GPG key fingerprint: <code>{esc_fpr}</code></small></p>
</body>
</html>
"""


def build_apt_repo(debs: list[Path], apt_root: Path, pages_url: str, fpr: str) -> list[str]:
    suite_debs: dict[str, list[Path]] = {}
    for deb in debs:
        label = extract_distro_label(deb.name)
        if not label or label not in DISTRO_TO_SUITE:
            print(f"[!] Skipping unrecognized .deb naming format: {deb.name}")
            continue
        suite_debs.setdefault(DISTRO_TO_SUITE[label], []).append(deb)

    if not suite_debs:
        return []

    apt_root.mkdir(parents=True, exist_ok=True)
    available_suites: list[str] = []
    for suite, items in sorted(suite_debs.items()):
        pool_dir = apt_root / "pool" / suite / "main" / "k" / "kvision"
        bin_dir = apt_root / "dists" / suite / "main" / "binary-amd64"
        suite_dir = apt_root / "dists" / suite
        pool_dir.mkdir(parents=True, exist_ok=True)
        bin_dir.mkdir(parents=True, exist_ok=True)

        for deb in items:
            shutil.copy2(deb, pool_dir / deb.name)

        packages_path = bin_dir / "Packages"
        packages_gz_path = bin_dir / "Packages.gz"
        run_cmd(
            ["dpkg-scanpackages", "--multiversion", f"pool/{suite}/main"],
            cwd=apt_root,
            stdout_path=packages_path,
        )
        with packages_path.open("rb") as src_f, gzip.open(packages_gz_path, "wb", compresslevel=9) as gz_f:
            shutil.copyfileobj(src_f, gz_f)

        release_path = suite_dir / "Release"
        run_cmd(
            [
                "apt-ftparchive",
                "-o", "APT::FTPArchive::Release::Origin=KVision VMS",
                "-o", "APT::FTPArchive::Release::Label=KVision VMS",
                "-o", f"APT::FTPArchive::Release::Suite={suite}",
                "-o", f"APT::FTPArchive::Release::Codename={suite}",
                "-o", "APT::FTPArchive::Release::Architectures=amd64",
                "-o", "APT::FTPArchive::Release::Components=main",
                "-o", "APT::FTPArchive::Release::Description=KVision VMS Official APT Repository",
                "release",
                str(suite_dir),
            ],
            stdout_path=release_path,
        )

        run_cmd([
            "gpg", "--batch", "--yes", "--digest-algo", "SHA256",
            "--default-key", fpr,
            "--output", str(suite_dir / "Release.gpg"),
            "--armor", "--detach-sign",
            str(release_path),
        ])
        run_cmd([
            "gpg", "--batch", "--yes", "--digest-algo", "SHA256",
            "--default-key", fpr,
            "--output", str(suite_dir / "InRelease"),
            "--clearsign",
            str(release_path),
        ])

        available_suites.append(suite)
        print(f"[+] Built signed APT suite '{suite}' ({len(items)} package(s))")

    run_cmd(["gpg", "--batch", "--yes", "--export", fpr], stdout_path=apt_root / "kvision-archive-keyring.gpg")
    run_cmd(["gpg", "--batch", "--yes", "--armor", "--export", fpr], stdout_path=apt_root / "kvision-archive-keyring.asc")

    install_sh = apt_root / "install.sh"
    install_sh.write_text(build_apt_install_script(pages_url, available_suites), encoding="utf-8")
    os.chmod(install_sh, 0o755)
    return available_suites


def build_rpm_repo(rpms: list[Path], rpm_root: Path, pages_url: str, fpr: str) -> list[str]:
    target_rpms: dict[str, list[Path]] = {}
    for rpm in rpms:
        target = extract_rpm_target(rpm.name)
        if not target:
            print(f"[!] Skipping unrecognized .rpm naming format: {rpm.name}")
            continue
        target_rpms.setdefault(target, []).append(rpm)

    if not target_rpms:
        return []

    rpm_root.mkdir(parents=True, exist_ok=True)
    available_targets: list[str] = []
    sign_cmd = (
        "%{__gpg} --batch --yes --no-armor --no-secmem-warning "
        "-u %{_gpg_name} -sbo %{__signature_filename} "
        "--digest-algo sha256 %{__plaintext_filename}"
    )

    for target, items in sorted(target_rpms.items()):
        repo_dir = rpm_root / target / "x86_64"
        repo_dir.mkdir(parents=True, exist_ok=True)

        for rpm in items:
            dest = repo_dir / rpm.name
            shutil.copy2(rpm, dest)
            run_cmd([
                "rpmsign",
                "--define", f"_gpg_name {fpr}",
                "--define", "_gpg_digest_algo sha256",
                "--define", "__gpg /usr/bin/gpg",
                "--define", f"__gpg_sign_cmd {sign_cmd}",
                "--addsign",
                str(dest),
            ])

        run_cmd(["createrepo_c", str(repo_dir)])
        repomd = repo_dir / "repodata" / "repomd.xml"
        run_cmd([
            "gpg", "--batch", "--yes", "--digest-algo", "SHA256",
            "--default-key", fpr,
            "--armor", "--detach-sign",
            "--output", str(repo_dir / "repodata" / "repomd.xml.asc"),
            str(repomd),
        ])

        repo_file = rpm_root / f"kvision-{target}.repo"
        repo_file.write_text(
            f"[kvision]\n"
            f"name=KVision VMS Official Repository ({target})\n"
            f"baseurl={pages_url}/rpm/{target}/x86_64\n"
            f"enabled=1\n"
            f"gpgcheck=1\n"
            f"repo_gpgcheck=1\n"
            f"gpgkey={pages_url}/rpm/RPM-GPG-KEY-kvision\n"
            f"metadata_expire=6h\n",
            encoding="utf-8",
        )
        available_targets.append(target)
        print(f"[+] Built signed RPM repo '{target}' ({len(items)} package(s))")

    run_cmd(["gpg", "--batch", "--yes", "--armor", "--export", fpr], stdout_path=rpm_root / "RPM-GPG-KEY-kvision")
    install_sh = rpm_root / "install.sh"
    install_sh.write_text(build_rpm_install_script(pages_url, available_targets), encoding="utf-8")
    os.chmod(install_sh, 0o755)
    return available_targets


def stage_arch_repo(arch_pkgs: list[Path], arch_root: Path, pages_url: str, fpr: str) -> bool:
    if not arch_pkgs:
        return False

    repo_dir = arch_root / "x86_64"
    repo_dir.mkdir(parents=True, exist_ok=True)
    for pkg in arch_pkgs:
        dest = repo_dir / pkg.name
        shutil.copy2(pkg, dest)
        run_cmd([
            "gpg", "--batch", "--yes", "--digest-algo", "SHA256",
            "--default-key", fpr,
            "--output", str(repo_dir / f"{pkg.name}.sig"),
            "--detach-sign",
            str(dest),
        ])
        print(f"[+] Staged & signed Arch package: {pkg.name}")

    run_cmd(["gpg", "--batch", "--yes", "--armor", "--export", fpr], stdout_path=arch_root / "kvision-archive-keyring.asc")
    install_sh = arch_root / "install.sh"
    install_sh.write_text(build_arch_install_script(pages_url, fpr), encoding="utf-8")
    os.chmod(install_sh, 0o755)
    return True


def main() -> None:
    parser = argparse.ArgumentParser(description="Build signed APT, RPM, and Arch staging repositories.")
    parser.add_argument("--assets-dir", default="", help="Directory containing .deb, .rpm, and/or .pkg.tar.zst assets")
    parser.add_argument("--debs-dir", default="", help="Backwards-compatible directory containing .deb files")
    parser.add_argument("--rpms-dir", default="", help="Optional directory containing .rpm files")
    parser.add_argument("--arch-dir", default="", help="Optional directory containing .pkg.tar.zst files")
    parser.add_argument("--output-dir", required=True, help="Output directory for GitHub Pages site")
    parser.add_argument("--version", required=True, help="Release version string (e.g. 3.4.1)")
    parser.add_argument("--repo", default="Arkanista/KVision", help="GitHub owner/repo")
    parser.add_argument("--pages-url", default="https://arkanista.github.io/KVision", help="Base GitHub Pages URL")
    parser.add_argument("--gpg-key-id", default="", help="Optional GPG key fingerprint (auto-detected if omitted)")
    args = parser.parse_args()

    output_dir = Path(args.output_dir).resolve()
    pages_url = args.pages_url.rstrip("/")

    if output_dir.exists():
        shutil.rmtree(output_dir)
    output_dir.mkdir(parents=True, exist_ok=True)

    fpr = args.gpg_key_id.strip() or detect_gpg_fingerprint()
    print(f"[*] Using GPG key fingerprint: {fpr}")

    debs_src = Path(args.debs_dir or args.assets_dir).resolve() if (args.debs_dir or args.assets_dir) else None
    rpms_src = Path(args.rpms_dir or args.assets_dir).resolve() if (args.rpms_dir or args.assets_dir) else None
    arch_src = Path(args.arch_dir or args.assets_dir).resolve() if (args.arch_dir or args.assets_dir) else None

    debs = sorted(debs_src.glob("*.deb")) if debs_src and debs_src.is_dir() else []
    rpms = sorted(rpms_src.glob("*.rpm")) if rpms_src and rpms_src.is_dir() else []
    arch_pkgs = sorted(
        p for p in (arch_src.glob("*.pkg.tar.zst") if arch_src and arch_src.is_dir() else [])
        if "-debug-" not in p.name
    )

    if not debs and not rpms and not arch_pkgs:
        raise RuntimeError("No .deb, .rpm, or .pkg.tar.zst packages found to publish.")

    apt_suites = build_apt_repo(debs, output_dir / "apt", pages_url, fpr) if debs else []
    rpm_targets = build_rpm_repo(rpms, output_dir / "rpm", pages_url, fpr) if rpms else []
    has_arch = stage_arch_repo(arch_pkgs, output_dir / "arch", pages_url, fpr)

    (output_dir / "index.html").write_text(
        build_index_html(args.version, args.repo, pages_url, apt_suites, rpm_targets, has_arch, fpr),
        encoding="utf-8",
    )
    (output_dir / ".nojekyll").write_text("", encoding="utf-8")
    print(
        f"[+] Repositories staged at {output_dir} "
        f"(APT: {apt_suites or 'none'}, RPM: {rpm_targets or 'none'}, Arch: {has_arch})"
    )


if __name__ == "__main__":
    main()
