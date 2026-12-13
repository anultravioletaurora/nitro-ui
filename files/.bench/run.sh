#!/bin/bash
set -euo pipefail
head="$PWD"
parent="$(dirname "$head")"
base="$parent/nitro-baseline"
app="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
read runtime dtype < <(xcrun simctl list runtimes -j | python3 -I "$head/.bench/pick_sim.py")
echo "Simulator runtime $runtime, device type $dtype"
device=$(xcrun simctl create "Nitro UI Harness" "$dtype" "$runtime")
trap 'xcrun simctl shutdown "$device" || true; xcrun simctl delete "$device" || true' EXIT
xcrun simctl bootstatus "$device" -b
out="$parent/harness-run-$(date +%s)"
python3 "$head/scripts/performance/ios/harness/paired.py" --device "$device" --pairs 64 \
  --baseline "$base/$app" --candidate "$head/$app" --output "$out"
python3 -I "$head/.bench/summarize.py" "$out"
echo "=== Environment ==="
sw_vers
sysctl -n machdep.cpu.brand_string
sysctl -n hw.ncpu
xcodebuild -version
bun --version
uptime
