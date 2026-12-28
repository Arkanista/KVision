#!/usr/bin/env bash
# ==============================================================================
# KVision - trimmed FFmpeg for the Windows package (cross-compiled, x86_64)
#
#   tools/build_ffmpeg_windows.sh [output-dir]     (run as root on Debian 13 / Ubuntu 24.04 or newer)
#
# Keeps every decoder, demuxer, parser and protocol built into FFmpeg, so all camera formats still
# play, plus dav1d for AV1, GPU decoding and TLS. Leaves out what KVision never uses: the other
# external libraries, most encoders, muxers and filters, and avdevice.
# Output: bin/ (DLLs, ffmpeg.exe), lib/ (.lib import libraries for MSVC), include/, licenses/.
# ==============================================================================
set -euo pipefail

FFMPEG_VERSION=8.1.4
FFMPEG_SHA256=8155bdaf6640bfcec206d543a152832d1737a225eb64edf7d9e4f912f0f04bac
DAV1D_REF=1.6.0
DAV1D_COMMIT=1bc7375aeeee927dfff77d799098f558603bbb03
X264_COMMIT=b35605ace3ddf7c1a5d67a2eb553f034aef41d55
NVCODEC_REF=n13.1.15.0
NVCODEC_COMMIT=0a6fba9a2820628b8103464f4c8753ee05838baa

OUT="$(realpath -m "${1:-dist/ffmpeg-windows}")"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
HOST=x86_64-w64-mingw32
PREFIX="$WORK/deps"
JOBS="$(nproc)"

export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq --no-install-recommends ca-certificates curl git xz-utils make nasm pkg-config gcc libc6-dev \
    meson ninja-build gcc-mingw-w64-x86-64-win32 g++-mingw-w64-x86-64-win32 libz-mingw-w64-dev >/dev/null

fetch() { # url commit dir
    git init -q "$3"
    git -C "$3" fetch -q --depth 1 "$1" "$2"
    git -C "$3" checkout -q FETCH_HEAD
}

cd "$WORK"
echo "[*] x264 (clip downloads of encrypted recorders)"
fetch https://code.videolan.org/videolan/x264.git "$X264_COMMIT" x264
(cd x264 && ./configure --host=$HOST --cross-prefix=$HOST- --prefix="$PREFIX" --enable-static --disable-cli \
    --disable-opencl --bit-depth=8 >/dev/null && make -j"$JOBS" >/dev/null && make install >/dev/null)

echo "[*] dav1d $DAV1D_REF (AV1)"
fetch https://code.videolan.org/videolan/dav1d.git "$DAV1D_COMMIT" dav1d
(cd dav1d && meson setup build --cross-file package/crossfiles/$HOST.meson --prefix="$PREFIX" --libdir=lib \
    --buildtype=release --default-library=static -Denable_tools=false -Denable_tests=false >/dev/null \
    && ninja -C build install >/dev/null)

echo "[*] NVIDIA codec headers $NVCODEC_REF"
fetch https://github.com/FFmpeg/nv-codec-headers.git "$NVCODEC_COMMIT" nvcodec
make -C nvcodec PREFIX="$PREFIX" install >/dev/null

echo "[*] FFmpeg $FFMPEG_VERSION"
curl -fsSL --retry 3 -o ffmpeg.tar.xz "https://ffmpeg.org/releases/ffmpeg-$FFMPEG_VERSION.tar.xz"
echo "$FFMPEG_SHA256  ffmpeg.tar.xz" | sha256sum -c -
tar xf ffmpeg.tar.xz
cd "ffmpeg-$FFMPEG_VERSION"
PKG_CONFIG_LIBDIR="$PREFIX/lib/pkgconfig:/usr/lib/pkgconfig:/usr/share/pkgconfig" ./configure \
    --prefix="$OUT" --arch=x86_64 --target-os=mingw32 --cross-prefix=$HOST- \
    --pkg-config=pkg-config --pkg-config-flags=--static \
    --enable-shared --disable-static --enable-gpl --enable-version3 \
    --disable-autodetect --enable-w32threads --enable-zlib --enable-schannel \
    --enable-libx264 --enable-libdav1d \
    --enable-d3d11va --enable-dxva2 --enable-ffnvcodec --enable-nvdec --enable-cuvid \
    --disable-debug --disable-doc --disable-ffplay --disable-ffprobe --disable-avdevice \
    --disable-encoders --enable-encoder=libx264,aac,mpeg4,mjpeg,pcm_s16le,rawvideo,wrapped_avframe \
    --disable-muxers --enable-muxer=mp4,mov,matroska,mpegts,avi,wav,null,framecrc,image2 \
    --disable-filters --enable-filter=aresample,aformat,anull,atrim,format,null,scale,trim \
    --extra-ldflags="-static" >configure.log || { tail -30 ffbuild/config.log; exit 1; }
make -j"$JOBS" >/dev/null
make install >/dev/null

# MSVC links against <name>.lib; FFmpeg installs those next to the DLLs.
find "$OUT/bin" -name '*.lib' -exec mv {} "$OUT/lib/" \;
mkdir -p "$OUT/licenses"
cp COPYING.GPLv3 LICENSE.md "$OUT/licenses/"
cp "$WORK/x264/COPYING" "$OUT/licenses/x264-COPYING"
cp "$WORK/dav1d/COPYING" "$OUT/licenses/dav1d-COPYING"

echo "[*] Checking that only Windows system DLLs are needed"
BAD="$(for f in "$OUT"/bin/*.dll "$OUT"/bin/*.exe; do $HOST-objdump -p "$f" | awk '/DLL Name/ {print $3}'; done | sort -u \
    | grep -iE 'libgcc|libstdc|winpthread|zlib|dav1d|x264' || true)"
[ -z "$BAD" ] || { echo "[-] Unexpected DLLs: $BAD"; exit 1; }
du -ch "$OUT"/bin/* | tail -12
echo "[+] FFmpeg for Windows is in $OUT"
