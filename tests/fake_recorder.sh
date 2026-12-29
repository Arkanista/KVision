#!/bin/bash
# Puts a copy of a built KVision next to the stand-in recorder library, for testing playback
# without hardware.   usage: tests/fake_recorder.sh <kvision binary> <new folder>
#   FAKE_SETTIME=refuse <folder>/bin/kvision -c test.conf
set -euo pipefail
src=$(cd "$(dirname "$0")/.." && pwd); bin=$1; out=$2
lib=$out/src/hikvision_sdk/lib
mkdir -p "$out/bin" "$lib"
cp "$bin" "$out/bin/kvision"
flags=(-std=c++17 -fPIC -shared -w -I"$src/src" -I"$out")
for m in Core Gui; do read -ra q <<<"$(pkg-config --cflags Qt5$m)"; flags+=("${q[@]}"); done
own=$(grep -oE '^(BOOL|LONG|DWORD) NET_DVR_[A-Za-z0-9_]+' "$src/tests/fake_recorder.cpp" | awk '{print $2}')
{ echo '#define STUB(n) extern "C" int stub_##n() __asm__(#n); int stub_##n() { return 0; }'
  nm -D --undefined-only "$bin" | grep -oE 'NET_DVR_[A-Za-z0-9_]+' | sort -u | grep -vxF "$own" | sed 's/.*/STUB(&)/'; } > "$out/stubs.inc"
g++ "${flags[@]}" -DFAKE_NETWORK "$src/tests/fake_recorder.cpp" -o "$lib/libhcnetsdk.so" -Wl,-soname,libhcnetsdk.so -lpthread
g++ "${flags[@]}" -DFAKE_DECODER "$src/tests/fake_recorder.cpp" -o "$lib/libPlayCtrl.so" -lpthread
echo "ready: $out/bin/kvision"
