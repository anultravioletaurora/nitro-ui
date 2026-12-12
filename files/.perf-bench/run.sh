#!/bin/bash
set -euo pipefail
ROOT=$(pwd)
WORK="$ROOT/../nui-perf"
APP="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
read -r RUNTIME DEVTYPE < <(python3 -I "$ROOT/.perf-bench/pick_sim.py")
device=$(xcrun simctl create "Nitro UI Harness bench" "$DEVTYPE" "$RUNTIME")
trap 'xcrun simctl shutdown "$device" >/dev/null 2>&1 || true; xcrun simctl delete "$device" || true' EXIT
xcrun simctl bootstatus "$device" -b
rm -rf "$WORK/harness-run"
python3 "$ROOT/scripts/performance/ios/harness/paired.py" --device "$device" --pairs 32 \
  --baseline "$WORK/baseline/$APP" --candidate "$WORK/candidate/$APP" --output "$WORK/harness-run"
echo
echo "=== Per-workload main-thread CPU time (ThreadBenchmark threadCpuMs) ==="
python3 -I "$ROOT/.perf-bench/extract.py" "$WORK/harness-run/raw.jsonl"
echo
echo "=== Environment ==="
echo "Baseline $(cat "$WORK/base_sha")  Candidate $(cat "$WORK/head_sha")"
echo "Simulator: $DEVTYPE on $RUNTIME"
sw_vers; xcodebuild -version; uname -m; sysctl -n machdep.cpu.brand_string; sysctl -n hw.ncpu; uptime
