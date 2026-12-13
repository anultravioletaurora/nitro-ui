#!/usr/bin/env bash
set -euo pipefail
SRC=$(pwd)
WORK=/tmp/nitroui-image-sizes
APP="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
read -r runtime devtype < <(python3 "$SRC/.nitro-bench/pick_sim.py")
device=$(xcrun simctl create "NitroUI image-sizes" "$devtype" "$runtime")
trap 'xcrun simctl shutdown "$device" >/dev/null 2>&1 || true; xcrun simctl delete "$device" >/dev/null 2>&1 || true' EXIT
xcrun simctl bootstatus "$device" -b >/dev/null
rm -rf "$WORK/run"
# Repository paired driver: 2 warmup pairs, randomized first arm, alternating AB/BA, 32 measured pairs.
python3 "$SRC/scripts/performance/ios/harness/paired.py" --device "$device" --pairs 32 \
  --baseline "$WORK/baseline/$APP" --candidate "$WORK/candidate/$APP" --output "$WORK/run"
python3 "$SRC/.nitro-bench/summarize.py" "$WORK/run"
echo
echo '=== Environment ==='
echo "Head revision: $(git -C "$SRC" rev-parse HEAD)"
echo "Baseline = head with PR HybridImageLoader.swift diff reversed: $(git -C "$WORK/baseline" rev-parse HEAD)"
sw_vers
uname -m
sysctl -n machdep.cpu.brand_string || true
sysctl -n hw.ncpu hw.memsize
xcodebuild -version
echo "Simulator runtime: $runtime, device type: $devtype"
echo "bun $(bun --version)"
echo 'Scope: iOS Simulator Release Harness only; Android ADC measurement not reproduced.'
