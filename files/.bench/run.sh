#!/usr/bin/env bash
set -euo pipefail
root=$(pwd)
work="$(cd "$root/.." && pwd)/nui-bench"
read -r runtime devtype < <(python3 - <<'EOF'
import json, subprocess
rts = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "runtimes", "-j"]))["runtimes"]
ios = [r for r in rts if r.get("isAvailable") and (r.get("platform") == "iOS" or r["name"].startswith("iOS"))]
ios.sort(key=lambda r: [int(x) for x in r["version"].split(".") if x.isdigit()])
r = ios[-1]
types = [d["identifier"] for d in r.get("supportedDeviceTypes", [])]
pick = next((t for t in types if t.endswith("iPhone-17")), None) or [t for t in types if "iPhone" in t][-1]
print(r["identifier"], pick)
EOF
)
device=$(xcrun simctl create "Nitro UI resize bench" "$devtype" "$runtime")
trap 'xcrun simctl shutdown "$device" >/dev/null 2>&1 || true; xcrun simctl delete "$device" || true' EXIT
xcrun simctl bootstatus "$device" -b
out="$work/paired-$(date +%s)"
rel="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
python3 "$root/scripts/performance/ios/harness/paired.py" --device "$device" --pairs 32 \
  --baseline "$work/baseline/$rel" --candidate "$work/candidate/$rel" --output "$out"
echo
echo '=== image-resize focus (measured launches only) ==='
python3 -I "$root/.bench/report.py" "$out/raw.jsonl"
echo
echo '=== Environment ==='
echo "Simulator: $devtype on $runtime (udid $device)"
sw_vers
xcodebuild -version
sysctl -n machdep.cpu.brand_string; sysctl -n hw.ncpu; uname -m
bun --version
echo "Baseline revision: $(git -C "$work/baseline" rev-parse HEAD) (head with PR diff reversed)"
echo "Candidate revision: $(git -C "$work/candidate" rev-parse HEAD)"
echo 'Build: Release iOS Simulator (bun run nitro-ui ios --release --build-only), compiled Hermes bytecode; 2 warmup pairs + 32 measured AB/BA pairs'
