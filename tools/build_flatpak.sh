#!/usr/bin/env bash
# ==============================================================================
# KVision - Automated Flatpak Bundle Builder (x86_64)
# ==============================================================================
set -euo pipefail

if [ ! -f "CMakeLists.txt" ] || [ ! -f "packaging/flatpak/io.github.arkanista.KVision.yml" ]; then
    echo "[-] Error: Run this script from the root of the KVision repository."
    exit 1
fi

RAW_VER="$(sed -n 's/^kvision (\([^)]*\)).*/\1/p' debian/changelog | head -n1)"
PKG_VERSION="${RAW_VER%%-*}"
PKG_VERSION="${PKG_VERSION:-2.7.12}"
ARCH="$(uname -m)"

BUILD_DIR="${HOME}/.cache/kvision-flatpak-build"
REPO_DIR="${HOME}/.cache/kvision-flatpak-repo"
rm -rf "$BUILD_DIR" "$REPO_DIR"
mkdir -p "${HOME}/.cache"

BUILDER_EXTRA_ARGS=(--mirror-screenshots-url=https://dl.flathub.org/media)
if flatpak-builder --help 2>&1 | grep -q -- '--compose-url-policy'; then
    BUILDER_EXTRA_ARGS+=(--compose-url-policy=full)
fi

echo "[*] Building Flatpak for io.github.arkanista.KVision (${PKG_VERSION}, ${ARCH})..."
flatpak-builder --user --force-clean --repo="$REPO_DIR" \
    "${BUILDER_EXTRA_ARGS[@]}" \
    "$BUILD_DIR" \
    packaging/flatpak/io.github.arkanista.KVision.yml

if command -v ostree >/dev/null 2>&1 && ! ostree refs --repo="$REPO_DIR" | grep -qx "screenshots/${ARCH}"; then
    if [ -d "$BUILD_DIR/files/share/app-info/media" ]; then
        echo "[*] Committing mirrored screenshots to OSTree ref screenshots/${ARCH}..."
        ostree commit --repo="$REPO_DIR" --canonical-permissions --branch="screenshots/${ARCH}" "$BUILD_DIR/files/share/app-info/media"
    elif [ -d "$BUILD_DIR/screenshots" ]; then
        echo "[*] Committing mirrored screenshots to OSTree ref screenshots/${ARCH}..."
        ostree commit --repo="$REPO_DIR" --canonical-permissions --branch="screenshots/${ARCH}" "$BUILD_DIR/screenshots"
    fi
fi

echo "[*] Verifying Flatpak RPATH, Hikvision SDK, and bundled FFmpeg 9.1..."
readelf -d "$BUILD_DIR/files/bin/kvision" | grep -F '[$ORIGIN/../lib/kvision]'
test -f "$BUILD_DIR/files/lib/kvision/libhcnetsdk.so"
test -f "$BUILD_DIR/files/lib/kvision/libPlayCtrl.so"
LDD_OUT="$(flatpak-builder --run "$BUILD_DIR" packaging/flatpak/io.github.arkanista.KVision.yml ldd /app/bin/kvision)"
echo "$LDD_OUT" | grep -E "libhcnetsdk\.so|libPlayCtrl\.so|libavformat\.so|libavcodec\.so"
if echo "$LDD_OUT" | grep -q "not found"; then
    echo "[-] Error: Unresolved shared libraries in Flatpak binary:"
    echo "$LDD_OUT" | grep "not found"
    exit 1
fi
echo "$LDD_OUT" | grep -Eq "libhcnetsdk\.so => (/app/bin/\.\./|/app/)lib/kvision/libhcnetsdk\.so"
echo "$LDD_OUT" | grep -Eq "libPlayCtrl\.so => (/app/bin/\.\./|/app/)lib/kvision/libPlayCtrl\.so"
echo "$LDD_OUT" | grep -Eq "libavformat\.so\.63 => /app/lib/libavformat\.so\.63"
echo "$LDD_OUT" | grep -Eq "libavcodec\.so\.63 => /app/lib/libavcodec\.so\.63"
flatpak-builder --run "$BUILD_DIR" packaging/flatpak/io.github.arkanista.KVision.yml /app/bin/ffmpeg -hide_banner -decoders | grep -Eq '\bhevc\b'
strings "$BUILD_DIR/files/lib/libavformat.so.63" | grep -q "SHA-256-sess"

echo "[*] Verifying AppStream metainfo..."
test -f "$BUILD_DIR/files/share/metainfo/io.github.arkanista.KVision.metainfo.xml"
if command -v appstreamcli >/dev/null 2>&1; then
    appstreamcli validate --no-net "$BUILD_DIR/files/share/metainfo/io.github.arkanista.KVision.metainfo.xml"
fi

if flatpak info --user org.flatpak.Builder >/dev/null 2>&1 || flatpak info --system org.flatpak.Builder >/dev/null 2>&1; then
    echo "[*] Running Flathub flatpak-builder-lint on OSTree repo..."
    flatpak run --filesystem="$REPO_DIR":ro --command=flatpak-builder-lint org.flatpak.Builder repo "$REPO_DIR"
fi

mkdir -p dist
OUT_FLATPAK="dist/KVision-${PKG_VERSION}-${ARCH}.flatpak"
echo "[*] Exporting single-file Flatpak bundle: ${OUT_FLATPAK}..."
flatpak build-bundle "$REPO_DIR" "$OUT_FLATPAK" io.github.arkanista.KVision

echo "[+] Created package: $OUT_FLATPAK ($(du -h "$OUT_FLATPAK" | cut -f1))"
