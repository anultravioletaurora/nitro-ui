#!/bin/bash
set -euo pipefail
ROOT=$(pwd)
WORK="$ROOT/../memo-bench"
for arm in baseline candidate; do bun "$ROOT/.memo-bench/check.ts" "$WORK/$arm"; done
read -r runtime devtype < <(python3 -I "$ROOT/.memo-bench/pick_sim.py")
device=$(xcrun simctl create "NitroUI Memo Bench" "$devtype" "$runtime")
trap 'xcrun simctl shutdown "$device" >/dev/null 2>&1 || true; xcrun simctl delete "$device" || true' EXIT
xcrun simctl bootstatus "$device" -b
app="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
rm -rf "$WORK/harness-run"
python3 "$ROOT/scripts/performance/ios/harness/paired.py" --device "$device" --pairs 32 \
  --baseline "$WORK/baseline/$app" --candidate "$WORK/candidate/$app" --output "$WORK/harness-run"
echo "===== per-workload summary (32 measured AB/BA pairs after 2 warmup pairs) ====="
python3 -I "$ROOT/.memo-bench/summarize.py" "$WORK/harness-run/raw.jsonl"
echo "===== environment ====="
echo "simulator runtime=$runtime device type=$devtype"
sw_vers; uname -m; sysctl -n machdep.cpu.brand_string; sysctl -n hw.ncpu; xcodebuild -version; bun --version
echo "baseline=head with shareMemoCache removed from Release buildOptions; candidate=head"
