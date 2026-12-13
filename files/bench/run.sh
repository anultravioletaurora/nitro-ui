#!/usr/bin/env bash
set -eu
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$(mktemp -d)"
CXX=""
if command -v clang++ >/dev/null 2>&1; then CXX=clang++; fi
if [ -z "$CXX" ]; then
  for c in ${ANDROID_NDK_HOME:-/nonexistent}/toolchains/llvm/prebuilt/linux-x86_64/bin/clang++ ${ANDROID_HOME:-/nonexistent}/ndk/*/toolchains/llvm/prebuilt/linux-x86_64/bin/clang++ ${ANDROID_SDK_ROOT:-/nonexistent}/ndk/*/toolchains/llvm/prebuilt/linux-x86_64/bin/clang++; do
    if [ -x "$c" ] && echo 'int main(){}' | "$c" --target=x86_64-unknown-linux-gnu -x c++ - -o "$OUT/t" >/dev/null 2>&1; then CXX="$c --target=x86_64-unknown-linux-gnu"; break; fi
  done
fi
if [ -z "$CXX" ]; then CXX=g++; echo "WARNING: clang not available, falling back to g++"; fi
echo "Compiler: $CXX"
$CXX --version | head -1
# Android x86_64 ABI baseline includes SSE4.2/POPCNT; NDK release builds typically use -O2/-O3.
for flags in "-O2 -msse4.2 -mpopcnt" "-O3 -msse4.2 -mpopcnt" "-O2"; do
  echo
  echo "=== build flags: -std=c++17 $flags ==="
  $CXX -std=c++17 $flags -o "$OUT/pix" "$HERE/pixels.cpp"
  taskset -c 0 "$OUT/pix" 40 10 2>/dev/null || "$OUT/pix" 40 10
done
echo
echo "=== environment ==="
uname -a
grep -m1 'model name' /proc/cpuinfo || true
nproc
$CXX --version | head -1
