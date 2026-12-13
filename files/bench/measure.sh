#!/usr/bin/env bash
set -euo pipefail
repo=$(pwd)
work="$repo/../nitroui-bench"
app="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
read -r runtime devtype < <(xcrun simctl list -j runtimes devicetypes | python3 -I -c '
import json,sys
d=json.load(sys.stdin)
rts=[r for r in d["runtimes"] if r.get("platform","")=="iOS" and r.get("isAvailable")]
rts.sort(key=lambda r:[int(x) for x in r["version"].split(".")])
ids=[t["identifier"] for t in d["devicetypes"]]
pref=["com.apple.CoreSimulator.SimDeviceType.iPhone-17","com.apple.CoreSimulator.SimDeviceType.iPhone-16"]
dt=next((p for p in pref if p in ids), next(i for i in ids if "iPhone" in i))
print(rts[-1]["identifier"], dt)')
device=$(xcrun simctl create "Nitro UI Bench" "$devtype" "$runtime")
trap 'xcrun simctl shutdown "$device" >/dev/null 2>&1 || true; xcrun simctl delete "$device" || true' EXIT
xcrun simctl bootstatus "$device" -b
out="$work/harness-run"
rm -rf "$out"
python3 "$repo/scripts/performance/ios/harness/paired.py" --device "$device" --pairs 16 \
  --baseline "$work/baseline/$app" --candidate "$work/candidate/$app" --output "$out"
echo
echo '=== image-sizes main-thread CPU per launch (measurement phase) ==='
python3 -I - "$out/raw.jsonl" <<'EOF'
import json, sys, statistics
rows = [json.loads(l) for l in open(sys.argv[1])]
for arm in ('baseline', 'candidate'):
    vals = [w['threadCpuMs'] for r in rows if r['phase'] == 'measurement' and r['variant'] == arm
            for w in r['report']['windows'] if w['name'] == 'image-sizes']
    wall = [w['elapsedMs'] for r in rows if r['phase'] == 'measurement' and r['variant'] == arm
            for w in r['report']['windows'] if w['name'] == 'image-sizes']
    print(f"{arm}: n={len(vals)} launches, median CPU {statistics.median(vals):.3f} ms, min {min(vals):.3f} ms, max {max(vals):.3f} ms, median wall {statistics.median(wall):.3f} ms")
    print(f"  samples (ms): {[round(v, 3) for v in vals]}")
b = statistics.median([w['threadCpuMs'] for r in rows if r['phase']=='measurement' and r['variant']=='baseline' for w in r['report']['windows'] if w['name']=='image-sizes'])
c = statistics.median([w['threadCpuMs'] for r in rows if r['phase']=='measurement' and r['variant']=='candidate' for w in r['report']['windows'] if w['name']=='image-sizes'])
print(f"candidate vs baseline median CPU change: {(c/b-1)*100:+.1f}%")
EOF
echo
echo '=== Environment ==='
echo "simulator runtime: $runtime  device type: $devtype"
sw_vers; xcodebuild -version; sysctl -n machdep.cpu.brand_string; uname -m; sysctl -n hw.ncpu
echo "head: $(git -C "$repo" rev-parse HEAD)  baseline worktree: $(git -C "$work/baseline" rev-parse HEAD)"
echo 'Build mode: Release (main.hbc, Static Hermes), iOS simulator; scope: iOS only, PR iOS Swift change isolated'
