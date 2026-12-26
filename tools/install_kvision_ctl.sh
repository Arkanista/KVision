#!/usr/bin/env bash
# ==============================================================================
# KVision VMS - Installer for kvision-ctl (Remote SSH Control Script)
# Downloads, validates, and installs kvision-ctl globally or per-user.
# ==============================================================================
set -euo pipefail

INSTALL_LOCAL=0
CUSTOM_PREFIX=""
GIT_REF="master"
UNINSTALL=0
tmp_file=""

cleanup() {
    if [[ -n "${tmp_file:-}" ]]; then
        rm -f "$tmp_file"
    fi
}
trap cleanup EXIT

usage() {
    cat <<'EOF'
Usage:
  install_kvision_ctl.sh [options]
  curl -fsSL https://raw.githubusercontent.com/Arkanista/KVision/master/tools/install_kvision_ctl.sh | bash
  curl -fsSL https://raw.githubusercontent.com/Arkanista/KVision/master/tools/install_kvision_ctl.sh | bash -s -- [options]

Options:
  --local            Install/uninstall ~/.local/bin/kvision-ctl without sudo (useful on NixOS).
  --prefix <dir>     Custom install directory (default: /usr/local/bin, or ~/.local/bin with --local).
  --ref <branch|tag> Git branch or tag to download from (default: master).
  --uninstall        Remove installed kvision-ctl.
  -h, --help         Show this help.

Environment variables:
  KVISION_CTL_URL    Override download URL (useful for mirrors or offline testing).
EOF
}

die() {
    echo "[-] Error: $*" >&2
    exit 1
}

parse_args() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            --local)
                INSTALL_LOCAL=1
                shift
                ;;
            --prefix)
                [[ $# -ge 2 ]] || die "Option $1 requires a directory path."
                CUSTOM_PREFIX="$2"
                shift 2
                ;;
            --prefix=*)
                CUSTOM_PREFIX="${1#*=}"
                shift
                ;;
            --ref)
                [[ $# -ge 2 ]] || die "Option $1 requires a git branch or tag."
                GIT_REF="$2"
                shift 2
                ;;
            --ref=*)
                GIT_REF="${1#*=}"
                shift
                ;;
            --uninstall)
                UNINSTALL=1
                shift
                ;;
            -h|--help)
                usage
                exit 0
                ;;
            *)
                die "Unknown option: '$1'. Run with --help for usage."
                ;;
        esac
    done
}

resolve_install_dir() {
    if [[ -n "$CUSTOM_PREFIX" ]]; then
        printf '%s\n' "$CUSTOM_PREFIX"
    elif [[ "$INSTALL_LOCAL" -eq 1 ]]; then
        printf '%s\n' "${HOME}/.local/bin"
    else
        printf '%s\n' "/usr/local/bin"
    fi
}

needs_sudo_for_dir() {
    local dir="$1"
    if [[ "$(id -u)" -eq 0 ]]; then
        return 1
    fi
    if [[ "$INSTALL_LOCAL" -eq 1 && -z "$CUSTOM_PREFIX" ]]; then
        return 1
    fi
    if [[ -d "$dir" ]]; then
        [[ ! -w "$dir" ]]
        return
    fi
    local parent
    parent="$(dirname "$dir")"
    while [[ ! -d "$parent" && "$parent" != "/" ]]; do
        parent="$(dirname "$parent")"
    done
    [[ ! -w "$parent" ]]
}

download_file() {
    local url="$1"
    local out="$2"

    if command -v curl >/dev/null 2>&1; then
        curl -fsSL "$url" -o "$out"
    elif command -v wget >/dev/null 2>&1; then
        wget -qO "$out" "$url"
    else
        die "Neither 'curl' nor 'wget' is installed. Please install one of them and retry."
    fi
}

validate_script() {
    local file="$1"
    [[ -s "$file" ]] || die "Downloaded file is empty."

    local first_line=""
    IFS= read -r first_line < "$file" || true
    case "$first_line" in
        "#!/usr/bin/env bash"*|"#!/bin/bash"*) ;;
        *)
            die "Downloaded file does not look like a Bash script (unexpected header: '${first_line}')."
            ;;
    esac

    bash -n "$file" || die "Downloaded script failed Bash syntax validation."
}

main() {
    parse_args "$@"

    local install_dir dest
    install_dir="$(resolve_install_dir)"
    dest="${install_dir}/kvision-ctl"

    local use_sudo=0
    if needs_sudo_for_dir "$install_dir"; then
        command -v sudo >/dev/null 2>&1 || die "'sudo' is required to modify '${install_dir}'. Re-run as root or pass --local."
        use_sudo=1
    fi

    if [[ "$UNINSTALL" -eq 1 ]]; then
        if [[ ! -e "$dest" && ! -L "$dest" ]]; then
            echo "[*] kvision-ctl is not installed at '${dest}'."
            return 0
        fi
        if [[ "$use_sudo" -eq 1 ]]; then
            sudo rm -f "$dest"
        else
            rm -f "$dest"
        fi
        echo "[+] Removed '${dest}'."
        return 0
    fi

    local url="${KVISION_CTL_URL:-https://raw.githubusercontent.com/Arkanista/KVision/${GIT_REF}/tools/kvision-ctl.sh}"
    tmp_file="$(mktemp)"

    echo "[*] Downloading kvision-ctl from: ${url}"
    download_file "$url" "$tmp_file"
    validate_script "$tmp_file"

    if [[ "$use_sudo" -eq 1 ]]; then
        sudo mkdir -p "$install_dir"
        sudo install -m 0755 "$tmp_file" "$dest"
    else
        mkdir -p "$install_dir"
        install -m 0755 "$tmp_file" "$dest"
    fi

    echo "[+] Installed '${dest}'."
    if [[ ":${PATH}:" != *":${install_dir}:"* ]]; then
        echo "[*] Note: '${install_dir}' is not in your PATH. Add this to your shell profile:"
        echo "    export PATH=\"${install_dir}:\$PATH\""
    fi
    echo "[*] Quick start:"
    echo "    kvision-ctl --help"
    echo "    kvision-ctl -u <user> status"
}

main "$@"
