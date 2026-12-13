#!/usr/bin/env bash
set -euo pipefail
ROOT=$(pwd)
WORK="$(cd "$ROOT/.." && pwd)/nitroui-bench"
APP="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
read -r RUNTIME DEVTYPE < <(python3 -I "$ROOT/.bench/pick_sim.py")
echo "Simulator runtime $RUNTIME device type $DEVTYPE"
device=$(xcrun simctl create "NitroUI PR bench" "$DEVTYPE" "$RUNTIME")
trap 'xcrun simctl shutdown "$device" >/dev/null 2>&1 || true; xcrun simctl delete "$device" >/dev/null 2>&1 || true' EXIT
xcrun simctl bootstatus "$device" -b
rm -rf "$WORK/results"
python3 "$WORK/candidate/scripts/performance/ios/harness/paired.py" --device "$device" --pairs 32 \
  --baseline "$WORK/baseline/$APP" --candidate "$WORK/candidate/$APP" --output "$WORK/results"
python3 -I "$ROOT/.bench/report.py" "$WORK/results"
echo
echo '=== Environment ==='
echo "baseline revision $(git -C "$WORK/baseline" rev-parse HEAD) (head minus PR diff)"
echo "candidate revision $(git -C "$WORK/candidate" rev-parse HEAD)"
sw_vers
xcodebuild -version
sysctl -n machdep.cpu.brand_string
sysctl -n hw.ncpu hw.memsize
uname -m
echo "Simulator $DEVTYPE on $RUNTIME, Release builds, 2 warmup + 32 measured AB/BA launch pairs"
