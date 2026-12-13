set -euo pipefail
ROOT=$PWD
BENCH=$(cd .. && pwd)/nitro-bench
read devtype runtime < <(python3 -I "$ROOT/bench-tools/pick_simulator.py")
echo "Simulator: $devtype on $runtime"
device=$(xcrun simctl create "Nitro UI scale bench" "$devtype" "$runtime")
trap 'xcrun simctl shutdown "$device" >/dev/null 2>&1 || true; xcrun simctl delete "$device" || true' EXIT
xcrun simctl bootstatus "$device" -b
app="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
rm -rf "$BENCH/run"
python3 scripts/performance/ios/harness/paired.py --device "$device" --pairs 16 --baseline "$BENCH/baseline/$app" --candidate "$BENCH/candidate/$app" --output "$BENCH/run"
python3 -I "$ROOT/bench-tools/summarize_scale.py" "$BENCH/run"
echo; sw_vers; xcodebuild -version; uname -m; sysctl -n machdep.cpu.brand_string; sysctl -n hw.ncpu