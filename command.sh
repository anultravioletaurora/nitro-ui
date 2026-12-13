set -euo pipefail
ROOT=$(pwd)
WORK=/tmp/nitro-pr-bench
APP='apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app'
IFS=$'\t' read -r RUNTIME DEVTYPE RTVER DEVNAME < <(python3 -I "$ROOT/.bench/pick_sim.py")
device=$(xcrun simctl create 'Nitro UI PR bench' "$DEVTYPE" "$RUNTIME")
trap 'xcrun simctl shutdown "$device" >/dev/null 2>&1 || true; xcrun simctl delete "$device" || true' EXIT
xcrun simctl bootstatus "$device" -b
rm -rf "$WORK/run"
# Author's workload: Release Harness 'list-edit' scenario, paired AB/BA launches, 2 warmup pairs + 16 measured pairs.
python3 "$WORK/candidate/scripts/performance/ios/harness/paired.py" --device "$device" --pairs 16 \
  --baseline "$WORK/baseline/$APP" --candidate "$WORK/candidate/$APP" --output "$WORK/run"
python3 -I "$ROOT/.bench/summarize.py" "$WORK/run/raw.jsonl"
echo
echo '=== Environment ==='
echo "baseline revision: $(git -C "$WORK/baseline" rev-parse HEAD) (head with PR source changes reversed)"
echo "candidate revision: $(git -C "$WORK/candidate" rev-parse HEAD)"
echo "simulator: $DEVNAME, runtime $RUNTIME ($RTVER)"
echo "host: $(sw_vers -productName) $(sw_vers -productVersion) ($(sw_vers -buildVersion)), arch $(uname -m), CPU $(sysctl -n machdep.cpu.brand_string), $(sysctl -n hw.ncpu) logical CPUs, mem $(sysctl -n hw.memsize) bytes"
xcodebuild -version | tr '\n' ' '; echo
echo "bun $(bun --version); build mode: Release (main.hbc, Static Hermes); scope: iOS simulator only, Android not measured"