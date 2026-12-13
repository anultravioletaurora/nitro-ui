#!/usr/bin/env bash
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="$HERE/out"
BIN="$OUT/bench"
PAIRS=${PAIRS:-48}
WARMUP=${WARMUP:-300}
ITERS=${ITERS:-1500}
[ -x "$BIN" ] || { echo "binary missing; setup failed"; exit 1; }
: > "$OUT/base.txt"; : > "$OUT/head.txt"
for i in $(seq 1 "$PAIRS"); do
  if (( i % 2 )); then order="base head"; else order="head base"; fi
  for v in $order; do "$BIN" "$v" "$WARMUP" "$ITERS" >> "$OUT/$v.txt"; done
done

median() { sort -g | awk '{a[NR]=$1} END { if (NR % 2) printf "%.2f\n", a[(NR+1)/2]; else printf "%.2f\n", (a[NR/2]+a[NR/2+1])/2 }'; }

echo "=== Per-pair process medians (us per replacement) ==="
paste -d' ' "$OUT/base.txt" "$OUT/head.txt" | awk '{printf "pair %2d  base %8.2f  head %8.2f  head/base %.3f  reconf/rep base=%s head=%s\n", NR, $2, $10, $10/$2, $7, $15}'

echo
echo "=== Summary: 1024 rows, 1 changed row per replacement, swiftc -O -wmo ==="
echo "pairs (processes per variant): $PAIRS; timed replacements per process: $ITERS; warmup per process: $WARMUP"
echo "base median-of-medians us: $(awk '{print $2}' "$OUT/base.txt" | median)"
echo "head median-of-medians us: $(awk '{print $2}' "$OUT/head.txt" | median)"
echo "base median p10 us: $(awk '{print $3}' "$OUT/base.txt" | median)  p90 us: $(awk '{print $4}' "$OUT/base.txt" | median)"
echo "head median p10 us: $(awk '{print $3}' "$OUT/head.txt" | median)  p90 us: $(awk '{print $4}' "$OUT/head.txt" | median)"
echo "median paired head/base ratio: $(paste -d' ' "$OUT/base.txt" "$OUT/head.txt" | awk '{print $10/$2}' | median)"
echo "pairs where head faster: $(paste -d' ' "$OUT/base.txt" "$OUT/head.txt" | awk '$10<$2{c++} END{print c+0}') / $PAIRS"

echo
echo "=== Environment ==="
sw_vers || true
uname -a
sysctl -n machdep.cpu.brand_string 2>/dev/null || true
sysctl -n hw.ncpu 2>/dev/null || true
xcrun swiftc --version 2>&1 | head -n 2
echo "checkout: $(git rev-parse HEAD 2>/dev/null || echo unknown)"
echo "scope: extracted NativeListSnapshot.init + apply loop + snapshotApplied (UIKit diffable data source, cell lookup/bind and memory NOT measured)"
