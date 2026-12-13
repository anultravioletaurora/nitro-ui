set -euo pipefail
WORK="$(cd .. && pwd)/nui-perf"
read RUNTIME DEVTYPE < <(python3 -I bench/pick_sim.py)
device=$(xcrun simctl create "Nitro UI Harness" "$DEVTYPE" "$RUNTIME")
trap 'xcrun simctl shutdown "$device" >/dev/null 2>&1 || true; xcrun simctl delete "$device" || true' EXIT
xcrun simctl bootstatus "$device" -b
APP="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
OUT="$WORK/run-$(date +%s)"
python3 scripts/performance/ios/harness/paired.py --device "$device" --pairs 16 \
  --baseline "$WORK/baseline/$APP" --candidate "$WORK/candidate/$APP" --output "$OUT"
python3 -I bench/summarize.py "$OUT"
echo
echo '=== Environment ==='
echo "Simulator runtime: $RUNTIME  device type: $DEVTYPE"
sw_vers; xcodebuild -version; uname -m; sysctl -n machdep.cpu.brand_string; sysctl -n hw.ncpu
echo "baseline rev: $(git -C "$WORK/baseline" rev-parse HEAD)  candidate rev: $(git -C "$WORK/candidate" rev-parse HEAD)"
echo 'Scope: iOS simulator Release Harness only; Android device measurement not reproduced.'