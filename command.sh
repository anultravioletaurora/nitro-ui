set -euo pipefail
B=/tmp/nui-bench
echo "== Supplemental isolated Swift microbenchmark (macOS host, -O; not the iOS workload) =="
"$B/firstline-bench"
read -r runtime dtype <<< "$(python3 .bench/pick_sim.py)"
device=$(xcrun simctl create "NitroUI firstLine bench" "$dtype" "$runtime")
trap 'xcrun simctl shutdown "$device" >/dev/null 2>&1 || true; xcrun simctl delete "$device" || true' EXIT
xcrun simctl bootstatus "$device" -b
app="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
echo "== Paired Release Harness on iOS Simulator: 2 warmup + 64 measured AB/BA pairs =="
python3 scripts/performance/ios/harness/paired.py --device "$device" --pairs 64 \
  --baseline "$B/baseline/$app" --candidate "$B/candidate/$app" --output "$B/harness-run"
echo
echo "== text-update rows (threadCpuNs, main thread) =="
grep -E 'Pairs|---|text-update' "$B/harness-run/summary.md" || true
echo
echo "Samples: $(grep -c '"phase": "measurement"' "$B/harness-run/raw.jsonl") measured launches (64 pairs x 2 arms), plus 2 warmup pairs"
echo "== Environment =="
echo "Simulator runtime: $runtime  device type: $dtype"
sw_vers
xcodebuild -version
sysctl -n machdep.cpu.brand_string
sysctl -n hw.logicalcpu hw.memsize
uname -m
bun --version
echo "candidate $(git -C "$B/candidate" rev-parse HEAD)  baseline (head minus PR diff) $(git -C "$B/baseline" rev-parse HEAD)"