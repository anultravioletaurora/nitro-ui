#!/usr/bin/env bash
set -uo pipefail
ROOT="$(pwd)"
WORK="$(cd "$ROOT/.." && pwd)/nitro-perf-work"
APP="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
PAIRS="${PAIRS:-16}"
read -r RUNTIME DEVTYPE < <(python3 "$ROOT/.perf-experiment/pick_sim.py")
if [ -z "${RUNTIME:-}" ] || [ -z "${DEVTYPE:-}" ]; then echo "No simulator runtime/device type" >&2; exit 1; fi
device=$(xcrun simctl create "Nitro UI bench" "$DEVTYPE" "$RUNTIME") || exit 1
trap 'xcrun simctl shutdown "$device" >/dev/null 2>&1; xcrun simctl delete "$device" >/dev/null 2>&1' EXIT
xcrun simctl bootstatus "$device" -b >/dev/null
rm -rf "$WORK/harness-run"
status=0
python3 scripts/performance/ios/harness/paired.py --device "$device" --pairs "$PAIRS" \
  --baseline "$WORK/baseline/$APP" --candidate "$WORK/candidate/$APP" --output "$WORK/harness-run" || status=$?
echo "paired.py exit status: $status"
if [ -f "$WORK/harness-run/raw.jsonl" ]; then
  python3 "$ROOT/.perf-experiment/summarize.py" "$WORK/harness-run/raw.jsonl"
fi
echo
echo "=== Environment ==="
echo "Baseline arm: head $(git -C "$WORK/candidate" rev-parse HEAD 2>/dev/null) with PR renderer sources reverted ($(git -C "$WORK/baseline" rev-parse HEAD 2>/dev/null))"
echo "Candidate arm: head $(git -C "$WORK/candidate" rev-parse HEAD 2>/dev/null)"
echo "Build: Release, iOS Simulator, ARCHS=$(uname -m), Static Hermes (main.hbc), staged Harness workloads from head"
echo "Simulator: $DEVTYPE on $RUNTIME"
echo "Host: $(sw_vers -productName) $(sw_vers -productVersion) ($(sw_vers -buildVersion)), $(uname -m), $(sysctl -n machdep.cpu.brand_string), $(sysctl -n hw.ncpu) logical CPUs, $(( $(sysctl -n hw.memsize) / 1073741824 )) GiB"
xcodebuild -version | tr '\n' ' '; echo
echo "Scope: iOS Simulator only; Android ARM64 ADC device not available on this runner."
exit $status
