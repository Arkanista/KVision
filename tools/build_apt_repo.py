#!/usr/bin/env python3
"""
Build a signed static APT repository (for GitHub Pages) from KVision .deb release assets.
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


def build_install_script(pages_url: str, available_suites: list[str]) -> str:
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

# Fallback mapping for Ubuntu 26.10 if codename differs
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


def build_index_html(version: str, repo: str, pages_url: str, suites: list[str], fpr: str) -> str:
    suite_rows = "\n".join(
        f"<tr><td><code>{html.escape(s)}</code></td><td>{html.escape(SUITE_LABELS.get(s, s))}</td></tr>"
        for s in sorted(suites)
    )
    esc_ver = html.escape(version)
    esc_repo = html.escape(repo)
    esc_pages = html.escape(pages_url.rstrip("/"))
    esc_fpr = html.escape(fpr)
    return f"""<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>KVision VMS — APT Repository</title>
  <style>
    :root {{ color-scheme: dark light; }}
    body {{ font-family: system-ui, -apple-system, Segoe UI, Roboto, sans-serif; max-width: 820px; margin: 2.5rem auto; padding: 0 1.25rem; line-height: 1.55; }}
    pre, code {{ font-family: ui-monospace, SFMono-Regular, Menlo, Consolas, monospace; }}
    pre {{ background: rgba(127, 127, 127, 0.14); border: 1px solid rgba(127, 127, 127, 0.3); border-radius: 8px; padding: 0.9rem 1rem; overflow-x: auto; }}
    table {{ border-collapse: collapse; width: 100%; margin-top: 0.5rem; }}
    th, td {{ text-align: left; padding: 0.45rem 0.6rem; border-bottom: 1px solid rgba(127, 127, 127, 0.25); }}
    a {{ color: #14b8a6; }}
  </style>
</head>
<body>
  <h1>KVision VMS — APT Repository</h1>
  <p>Official signed APT repository for Ubuntu, Debian, and Linux Mint (<code>amd64</code>). Latest version: <strong>{esc_ver}</strong>.</p>
  <p>
    <a href="https://github.com/{esc_repo}">GitHub Repository</a> &middot;
    <a href="https://github.com/{esc_repo}/releases/latest">Latest Release</a> &middot;
    <a href="./apt/kvision-archive-keyring.asc">Public GPG Key (.asc)</a>
  </p>

  <h2>Quick Install (Recommended)</h2>
  <pre><code>curl -fsSL {esc_pages}/apt/install.sh | sudo bash</code></pre>
  <p>Future updates arrive automatically with <code>sudo apt update &amp;&amp; sudo apt upgrade</code>.</p>

  <h2>Manual Setup (DEB822)</h2>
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

  <h2>Supported Suites</h2>
  <table>
    <thead><tr><th>Suite</th><th>Compatible Distributions</th></tr></thead>
    <tbody>
      {suite_rows}
    </tbody>
  </table>

  <p><small>Signing key fingerprint: <code>{esc_fpr}</code></small></p>
</body>
</html>
"""


def main() -> None:
    parser = argparse.ArgumentParser(description="Build a signed static APT repository from .deb files.")
    parser.add_argument("--debs-dir", required=True, help="Directory containing .deb files")
    parser.add_argument("--output-dir", required=True, help="Output directory for GitHub Pages site")
    parser.add_argument("--version", required=True, help="Release version string (e.g. 3.4.1)")
    parser.add_argument("--repo", default="Arkanista/KVision", help="GitHub owner/repo")
    parser.add_argument("--pages-url", default="https://arkanista.github.io/KVision", help="Base GitHub Pages URL")
    parser.add_argument("--gpg-key-id", default="", help="Optional GPG key fingerprint (auto-detected if omitted)")
    args = parser.parse_args()

    debs_dir = Path(args.debs_dir).resolve()
    output_dir = Path(args.output_dir).resolve()
    apt_root = output_dir / "apt"
    pages_url = args.pages_url.rstrip("/")

    if output_dir.exists():
        shutil.rmtree(output_dir)
    apt_root.mkdir(parents=True, exist_ok=True)

    fpr = args.gpg_key_id.strip() or detect_gpg_fingerprint()
    print(f"[*] Using GPG key fingerprint: {fpr}")

    suite_debs: dict[str, list[Path]] = {}
    for deb in sorted(debs_dir.glob("*.deb")):
        label = extract_distro_label(deb.name)
        if not label or label not in DISTRO_TO_SUITE:
            print(f"[!] Skipping unrecognized .deb naming format: {deb.name}")
            continue
        suite = DISTRO_TO_SUITE[label]
        suite_debs.setdefault(suite, []).append(deb)

    if not suite_debs:
        raise RuntimeError(f"No valid .deb files found in {debs_dir}")

    available_suites: list[str] = []
    for suite, debs in sorted(suite_debs.items()):
        pool_dir = apt_root / "pool" / suite / "main" / "k" / "kvision"
        bin_dir = apt_root / "dists" / suite / "main" / "binary-amd64"
        suite_dir = apt_root / "dists" / suite
        pool_dir.mkdir(parents=True, exist_ok=True)
        bin_dir.mkdir(parents=True, exist_ok=True)

        for deb in debs:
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

        # Detached signature (Release.gpg) and clearsigned signature (InRelease)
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
        print(f"[+] Built signed suite '{suite}' ({len(debs)} package(s))")

    # Export public keys
    run_cmd(["gpg", "--batch", "--yes", "--export", fpr], stdout_path=apt_root / "kvision-archive-keyring.gpg")
    run_cmd(["gpg", "--batch", "--yes", "--armor", "--export", fpr], stdout_path=apt_root / "kvision-archive-keyring.asc")

    # Write install.sh, landing page, and .nojekyll
    install_sh = apt_root / "install.sh"
    install_sh.write_text(build_install_script(pages_url, available_suites), encoding="utf-8")
    os.chmod(install_sh, 0o755)

    (output_dir / "index.html").write_text(
        build_index_html(args.version, args.repo, pages_url, available_suites, fpr),
        encoding="utf-8",
    )
    (output_dir / ".nojekyll").write_text("", encoding="utf-8")
    print(f"[+] APT repository ready at {output_dir} (suites: {', '.join(available_suites)})")


if __name__ == "__main__":
    main()
