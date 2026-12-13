#!/usr/bin/env bash
set -euo pipefail
out="$HOME/nitro-list-edit-bench"
read -r runtime devtype < <(python3 .bench/pick_sim.py)
echo "Simulator runtime $runtime, device type $devtype"
device=$(xcrun simctl create "Nitro UI Harness Bench" "$devtype" "$runtime")
trap 'xcrun simctl shutdown "$device" >/dev/null 2>&1 || true; xcrun simctl delete "$device" || true' EXIT
xcrun simctl bootstatus "$device" -b
run="$out/run-$(date +%s)"
python3 scripts/performance/ios/harness/paired.py --device "$device" --pairs 32 \
  --baseline "$out/baseline/NitroUI Example.app" --candidate "$out/candidate/NitroUI Example.app" --output "$run"
python3 .bench/summarize.py "$run"
echo "\n== Environment =="
sw_vers; xcodebuild -version; sysctl -n machdep.cpu.brand_string; uname -m; bun --version
echo "Build: Release iOS Simulator, Static Hermes framework; baseline = head with PR src reverted; 32 measured pairs + 2 warmup pairs, AB/BA"
