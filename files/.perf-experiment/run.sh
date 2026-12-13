#!/usr/bin/env bash
set -euo pipefail
dir=.perf-experiment
out="$dir/results.jsonl"
: > "$out"
for pair in $(seq 1 16); do
  if (( pair % 2 )); then order="base head"; else order="head base"; fi
  for arm in $order; do "$dir/$arm" time "$arm" >> "$out"; done
done
for rep in 1 2 3 4 5; do
  if (( rep % 2 )); then order="base head"; else order="head base"; fi
  for arm in $order; do "$dir/$arm" mem "$arm" >> "$out"; done
done
python3 -I "$dir/summarize.py" "$out"
echo
echo "== Scope =="
echo "Exact NativeListSnapshot of each revision plus a hand-written copy of NativeListCollectionView bookkeeping; UIKit diffable data source work excluded; not Hermes, not a device."
echo "== Environment =="
sw_vers || true
uname -m
sysctl -n machdep.cpu.brand_string || true
sysctl -n hw.ncpu hw.memsize || true
xcrun swiftc --version 2>&1 | head -n 2
xcodebuild -version 2>/dev/null | head -n 2 || true
