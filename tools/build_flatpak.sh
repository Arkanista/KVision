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
LINT_DIR="${HOME}/.cache/kvision-flatpak-lint"
STATE_DIR="${FLATPAK_STATE_DIR:-${HOME}/.cache/kvision-flatpak-state}"
rm -rf "$BUILD_DIR" "$REPO_DIR" "$LINT_DIR"
mkdir -p "${HOME}/.cache" "$STATE_DIR"

echo "[*] Building Flatpak for io.github.arkanista.KVision (${PKG_VERSION}, ${ARCH})..."
flatpak-builder --user --force-clean --state-dir="$STATE_DIR" --repo="$REPO_DIR" "$BUILD_DIR" \
    packaging/flatpak/io.github.arkanista.KVision.yml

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
# libPlayCtrl.so is lazy-loaded via dlopen (src/playctrl_loader.cpp) on Linux, so check it directly instead of kvision's DT_NEEDED.
PLAYCTRL_LDD="$(flatpak-builder --run "$BUILD_DIR" packaging/flatpak/io.github.arkanista.KVision.yml env LD_LIBRARY_PATH=/app/lib/kvision ldd /app/lib/kvision/libPlayCtrl.so)"
echo "$PLAYCTRL_LDD" | grep -E "libAudioRender\.so|libSuperRender\.so"
if echo "$PLAYCTRL_LDD" | grep -q "not found"; then
    echo "[-] Error: Unresolved shared libraries in libPlayCtrl.so:"
    echo "$PLAYCTRL_LDD" | grep "not found"
    exit 1
fi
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
    mkdir -p "$LINT_DIR"
    cat > "$LINT_DIR/exceptions.json" <<'EOF'
{
  "io.github.arkanista.KVision": [
    "appstream-external-screenshot-url",
    "appstream-screenshots-not-mirrored-in-ostree",
    "appstream-remote-icon-not-mirrored"
  ]
}
EOF
    flatpak run \
        --filesystem="$REPO_DIR":ro \
        --filesystem="$LINT_DIR":ro \
        --command=flatpak-builder-lint \
        org.flatpak.Builder \
        --exceptions \
        --user-exceptions "$LINT_DIR/exceptions.json" \
        repo "$REPO_DIR"
    rm -rf "$LINT_DIR"
fi

mkdir -p dist
OUT_FLATPAK="dist/KVision-${PKG_VERSION}-${ARCH}.flatpak"
echo "[*] Exporting single-file Flatpak bundle: ${OUT_FLATPAK}..."
flatpak build-bundle "$REPO_DIR" "$OUT_FLATPAK" io.github.arkanista.KVision

echo "[+] Created package: $OUT_FLATPAK ($(du -h "$OUT_FLATPAK" | cut -f1))"
