set -euo pipefail
ROOT=$(pwd)
W=/tmp/nitroui-scale-bench
read RUNTIME DEVTYPE < <(python3 "$ROOT/.bench/pick_sim.py")
device=$(xcrun simctl create "NitroUI scale bench" "$DEVTYPE" "$RUNTIME")
trap 'xcrun simctl shutdown "$device" || true; xcrun simctl delete "$device" || true' EXIT
xcrun simctl bootstatus "$device" -b
app="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
OUT="$W/run-$(date +%s)"
python3 "$ROOT/scripts/performance/ios/harness/paired.py" --device "$device" --pairs 16 \
  --baseline "$W/baseline/$app" --candidate "$W/candidate/$app" --output "$OUT"
echo "===== Per-workload main-thread CPU (Release, 16 measured AB/BA pairs after 2 warmup pairs) ====="
python3 "$ROOT/.bench/scale_stats.py" "$OUT/raw.jsonl"
echo "===== Environment ====="
echo "Simulator runtime: $RUNTIME  device type: $DEVTYPE"
sw_vers; xcodebuild -version; uname -m; sysctl -n machdep.cpu.brand_string; sysctl -n hw.ncpu
echo "Note: baseline = head minus the PR's View.swift fast path; both arms run head's staged scenarios. Simulator on host CPU, not a physical iPhone."