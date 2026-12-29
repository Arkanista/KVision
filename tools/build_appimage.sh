#!/usr/bin/env bash
# ==============================================================================
# KVision - Portable x86_64 AppImage Builder (recommended base: Ubuntu 22.04)
# ==============================================================================
set -euo pipefail

if [ ! -f "CMakeLists.txt" ] || [ ! -d "src" ]; then
    echo "[-] Error: Run this script from the root of the KVision repository."
    exit 1
fi

export DEBIAN_FRONTEND=noninteractive
export QT_QPA_PLATFORM=offscreen
export APPIMAGE_EXTRACT_AND_RUN=1

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
    SUDO="sudo"
fi

if command -v git >/dev/null 2>&1; then
    git config --global --add safe.directory "$(pwd)" || true
    if [ -d ".git" ] && [ ! -f "src/qmlav/CMakeLists.txt" ]; then
        git submodule update --init --recursive
    fi
fi

if [ "${SKIP_APT_DEPS:-0}" != "1" ]; then
    echo "[*] Installing build, Qt5, QML, and FFmpeg dependencies for AppImage..."
    $SUDO apt-get update
    $SUDO apt-get install -y --no-install-recommends \
        cmake build-essential pkg-config git curl wget file patchelf desktop-file-utils \
        ca-certificates ffmpeg \
        qt5-qmake qtbase5-dev qtdeclarative5-dev qtmultimedia5-dev \
        qtquickcontrols2-5-dev libqt5svg5-dev libqt5multimedia5-plugins \
        qttools5-dev qttools5-dev-tools libgtest-dev \
        libva-dev libgl-dev libglx-dev libx11-dev \
        libavcodec-dev libavformat-dev libavutil-dev \
        libswscale-dev libswresample-dev \
        qml-module-qtgraphicaleffects \
        qml-module-qtquick2 \
        qml-module-qtquick-controls \
        qml-module-qtquick-controls2 \
        qml-module-qtquick-layouts \
        qml-module-qtquick-window2 \
        qml-module-qtquick-dialogs \
        qml-module-qtquick-shapes \
        qml-module-qtqml-models2 \
        qml-module-qtmultimedia \
        qml-module-qt-labs-platform \
        qml-module-qt-labs-settings \
        qml-module-qt-labs-folderlistmodel \
        qtwayland5
fi

TOOLS_DIR="$(pwd)/appimage-tools"
FFMPEG_PATCH_HASH="$(sha256sum tools/patches/ffmpeg-4.4.6-digest.diff | awk '{print $1}')"
CACHED_LIBAVFORMAT="$TOOLS_DIR/libavformat-58.76.100-${FFMPEG_PATCH_HASH}.so.58"

LIBAVFORMAT_VERSION="$(pkg-config --modversion libavformat)"
if [ "$LIBAVFORMAT_VERSION" = "58.76.100" ] && [ "${SKIP_APT_DEPS:-0}" != "1" ] && [ ! -f "$CACHED_LIBAVFORMAT" ]; then
    $SUDO apt-get install -y --no-install-recommends \
        nasm patch libbz2-dev zlib1g-dev libgnutls28-dev libxml2-dev \
        libgme-dev libopenmpt-dev libchromaprint-dev libbluray-dev \
        librabbitmq-dev libsrt-gnutls-dev libssh-gcrypt-dev libzmq3-dev
fi

VER_MAJ="$(sed -n 's/^set(VER_MAJ \([0-9]*\))/\1/p' CMakeLists.txt | head -n1)"
VER_MIN="$(sed -n 's/^set(VER_MIN \([0-9]*\))/\1/p' CMakeLists.txt | head -n1)"
VER_PAT="$(sed -n 's/^set(VER_PAT \([0-9]*\))/\1/p' CMakeLists.txt | head -n1)"
APP_VERSION="${VER_MAJ}.${VER_MIN}.${VER_PAT}"
REL_STATUS="$(sed -n 's/^set(REL_STATUS "\([^"]*\)")/\1/p' CMakeLists.txt | head -n1)"
if [ -n "$REL_STATUS" ]; then
    APP_VERSION="${APP_VERSION}-${REL_STATUS}"
fi
ARCH="$(uname -m)"

BUILD_DIR="${BUILD_DIR:-build-appimage}"
APPDIR="$(pwd)/AppDir"
BUILD_JOBS="${BUILD_JOBS:-$(nproc)}"

rm -rf "$BUILD_DIR" "$APPDIR"
mkdir -p "$TOOLS_DIR" dist

echo "[*] Configuring and building KVision ${APP_VERSION}..."
cmake -B "$BUILD_DIR" -S . -DCMAKE_BUILD_TYPE=Release -DPACKAGER=APPIMAGE
cmake --build "$BUILD_DIR" -j"$BUILD_JOBS"
DESTDIR="$APPDIR" cmake --install "$BUILD_DIR"

# Ubuntu 22.04 ships FFmpeg 4.4. Keep its ABI for the rest of the bundle
# and build only libavformat with the upstream Digest authentication backport.
if [ "$LIBAVFORMAT_VERSION" = "58.76.100" ]; then
    if [ -f "$CACHED_LIBAVFORMAT" ]; then
        echo "[*] Using cached patched libavformat.so.58 (${FFMPEG_PATCH_HASH:0:12})..."
        install -Dm755 "$CACHED_LIBAVFORMAT" "$APPDIR/usr/lib/libavformat.so.58"
    else
        echo "[*] Building AppImage libavformat with SHA-256 Digest support..."
        FFMPEG_ARCHIVE="$TOOLS_DIR/ffmpeg-4.4.6.tar.xz"
        if [ ! -f "$FFMPEG_ARCHIVE" ]; then
            curl -fsSL --retry 3 -o "$FFMPEG_ARCHIVE.part" https://ffmpeg.org/releases/ffmpeg-4.4.6.tar.xz
            mv "$FFMPEG_ARCHIVE.part" "$FFMPEG_ARCHIVE"
        fi
        printf '%s  %s\n' 2290461f467c08ab801731ed412d8e724a5511d6c33173654bd9c1d2e25d0617 "$FFMPEG_ARCHIVE" | sha256sum --check

        FFMPEG_SOURCE="$BUILD_DIR/ffmpeg-4.4.6"
        tar -xJf "$FFMPEG_ARCHIVE" -C "$BUILD_DIR"
        patch --batch -d "$FFMPEG_SOURCE" -p1 < tools/patches/ffmpeg-4.4.6-digest.diff
        (
            cd "$FFMPEG_SOURCE"
            ./configure --enable-shared --disable-static --disable-programs --disable-doc \
                --disable-avdevice --disable-avfilter --disable-postproc --disable-swscale \
                --disable-swresample --disable-autodetect --enable-gpl --enable-zlib \
                --enable-bzlib --enable-gnutls --enable-libxml2 --enable-libgme \
                --enable-libopenmpt --enable-chromaprint --enable-libbluray \
                --enable-librabbitmq --enable-libsrt --enable-libssh --enable-libzmq
            ln -s "$(pkg-config --variable=libdir libavcodec)/libavcodec.so" libavcodec/libavcodec.so
            ln -s "$(pkg-config --variable=libdir libavutil)/libavutil.so" libavutil/libavutil.so
            make -j"$BUILD_JOBS" -o libavcodec/libavcodec.so -o libavutil/libavutil.so libavformat/libavformat.so
        )
        install -Dm755 "$FFMPEG_SOURCE/libavformat/libavformat.so.58" "$APPDIR/usr/lib/libavformat.so.58"
        strip --strip-unneeded "$APPDIR/usr/lib/libavformat.so.58"
        patchelf --set-rpath "\$ORIGIN" "$APPDIR/usr/lib/libavformat.so.58"
        rm -f "$TOOLS_DIR"/libavformat-58.76.100-*.so.58
        install -Dm755 "$APPDIR/usr/lib/libavformat.so.58" "$CACHED_LIBAVFORMAT"
    fi
fi

# Bundle ffmpeg CLI alongside kvision binary so HikvisionDownloader resolves it locally
FFMPEG_BIN="$(command -v ffmpeg || true)"
if [ -n "$FFMPEG_BIN" ] && [ -f "$FFMPEG_BIN" ]; then
    cp -f "$FFMPEG_BIN" "$APPDIR/usr/bin/ffmpeg"
    chmod +x "$APPDIR/usr/bin/ffmpeg"
fi

# Download linuxdeploy & Qt plugin if not cached
LINUXDEPLOY="$TOOLS_DIR/linuxdeploy-${ARCH}.AppImage"
LINUXDEPLOY_QT="$TOOLS_DIR/linuxdeploy-plugin-qt-${ARCH}.AppImage"

if [ ! -x "$LINUXDEPLOY" ]; then
    echo "[*] Downloading linuxdeploy..."
    curl -fsSL -L -o "$LINUXDEPLOY" \
        "https://github.com/linuxdeploy/linuxdeploy/releases/download/continuous/linuxdeploy-${ARCH}.AppImage"
    chmod +x "$LINUXDEPLOY"
fi

if [ ! -x "$LINUXDEPLOY_QT" ]; then
    echo "[*] Downloading linuxdeploy-plugin-qt..."
    curl -fsSL -L -o "$LINUXDEPLOY_QT" \
        "https://github.com/linuxdeploy/linuxdeploy-plugin-qt/releases/download/continuous/linuxdeploy-plugin-qt-${ARCH}.AppImage"
    chmod +x "$LINUXDEPLOY_QT"
fi

# Ensure linuxdeploy finds linuxdeploy-plugin-qt in PATH
export PATH="$TOOLS_DIR:$PATH"

# Resolve Qt5 qmake explicitly for multi-arch Debian/Ubuntu paths
if [ -z "${QMAKE:-}" ]; then
    if [ -x "/usr/lib/${ARCH}-linux-gnu/qt5/bin/qmake" ]; then
        export QMAKE="/usr/lib/${ARCH}-linux-gnu/qt5/bin/qmake"
    elif [ -x "/usr/lib/qt5/bin/qmake" ]; then
        export QMAKE="/usr/lib/qt5/bin/qmake"
    else
        export QMAKE="$(command -v qmake)"
    fi
fi

# Find Hikvision SDK directory inside AppDir (e.g. usr/lib/x86_64-linux-gnu/kvision)
# Restrict to usr/lib so any future usr/share/kvision assets are never mistaken for the SDK.
HIK_SDK_APPDIR="$(find "$APPDIR/usr/lib" -type d -name kvision -print -quit || true)"
if [ -n "$HIK_SDK_APPDIR" ]; then
    if [ -f "$HIK_SDK_APPDIR/hik-openssl/libssl.so.1.1" ]; then
        patchelf --set-rpath "\$ORIGIN" "$HIK_SDK_APPDIR/hik-openssl/libssl.so.1.1"
    fi
    # Mirror SDK libs & HCNetSDKCom into usr/lib so bundled RPATH '$ORIGIN/../lib' works directly
    cp -a "$HIK_SDK_APPDIR/"* "$APPDIR/usr/lib/" 2>/dev/null || true
fi
export LD_LIBRARY_PATH="$APPDIR/usr/lib${HIK_SDK_APPDIR:+:$HIK_SDK_APPDIR}${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"

# Deploy extra Qt modules (Wayland client plugins) and additional platform plugins
QT_PLUGIN_ROOT="$("$QMAKE" -query QT_INSTALL_PLUGINS)"
EXTRA_PLAT_LIST=()
for p in libqwayland-egl.so libqwayland-generic.so libqoffscreen.so; do
    if [ -e "${QT_PLUGIN_ROOT}/platforms/${p}" ]; then
        EXTRA_PLAT_LIST+=("$p")
    fi
done
if [ "${#EXTRA_PLAT_LIST[@]}" -gt 0 ]; then
    export EXTRA_PLATFORM_PLUGINS
    EXTRA_PLATFORM_PLUGINS="$(IFS=';'; echo "${EXTRA_PLAT_LIST[*]}")"
fi

if [ -d "${QT_PLUGIN_ROOT}/wayland-shell-integration" ]; then
    export EXTRA_QT_MODULES="waylandclient"
fi

# linuxdeploy-plugin-qt copies wayland-shell-integration and wayland-decoration-client
# automatically, but omits wayland-graphics-integration-client (wayland-egl buffer integration).
if [ -f "${QT_PLUGIN_ROOT}/wayland-graphics-integration-client/libqt-plugin-wayland-egl.so" ]; then
    mkdir -p "$APPDIR/usr/plugins/wayland-graphics-integration-client"
    cp -a "${QT_PLUGIN_ROOT}/wayland-graphics-integration-client/libqt-plugin-wayland-egl.so" \
        "$APPDIR/usr/plugins/wayland-graphics-integration-client/"
fi

export QML_SOURCES_PATHS="$(pwd)/src"
export VERSION="$APP_VERSION"
export OUTPUT="KVision-${APP_VERSION}-${ARCH}.AppImage"
export UPDATE_INFORMATION="${UPDATE_INFORMATION:-gh-releases-zsync|Arkanista|KVision|latest|KVision-*-${ARCH}.AppImage.zsync}"

DESKTOP_FILE="$APPDIR/usr/share/applications/kvision.desktop"
ICON_FILE="$APPDIR/usr/share/icons/hicolor/256x256/apps/kvision.png"

EXTRA_EXEC_ARGS=()
if [ -x "$APPDIR/usr/bin/ffmpeg" ]; then
    EXTRA_EXEC_ARGS+=("-e" "$APPDIR/usr/bin/ffmpeg")
fi

echo "[*] Bundling Qt5, QML modules, FFmpeg, and Hikvision SDK into AppImage..."
BUILT_APPIMAGE="$OUTPUT"
"$LINUXDEPLOY" \
    --appdir "$APPDIR" \
    -e "$APPDIR/usr/bin/kvision" \
    "${EXTRA_EXEC_ARGS[@]}" \
    -d "$DESKTOP_FILE" \
    -i "$ICON_FILE" \
    --exclude-library="libcrypto.so.1.1" \
    --exclude-library="libssl.so.1.1" \
    --plugin qt \
    --output appimage

if [ ! -f "$BUILT_APPIMAGE" ]; then
    BUILT_APPIMAGE="$(find . -maxdepth 1 -name '*.AppImage' ! -path './appimage-tools/*' | head -n 1)"
fi
if [ -z "$BUILT_APPIMAGE" ] || [ ! -f "$BUILT_APPIMAGE" ]; then
    echo "[-] Error: Built AppImage file not found."
    exit 1
fi

mv -f "$BUILT_APPIMAGE" "dist/${OUTPUT}"
if [ -f "${BUILT_APPIMAGE}.zsync" ]; then
    mv -f "${BUILT_APPIMAGE}.zsync" "dist/${OUTPUT}.zsync"
    echo "[+] Created zsync update file: dist/${OUTPUT}.zsync"
fi
chmod -R a+rX "$TOOLS_DIR"
echo "[+] Created AppImage: dist/${OUTPUT} ($(du -h "dist/${OUTPUT}" | cut -f1))"
