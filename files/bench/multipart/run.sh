#!/usr/bin/env bash
set -euo pipefail
ROOT=$(pwd)
B="$ROOT/bench/multipart"
KHOME=$(cat "$B/.khome")
STD="$KHOME/lib/kotlin-stdlib.jar"
SRC=packages/nitro-networking/android/src/main/java/com/margelo/nitro/networking/MultipartBody.kt
if diff <(sed -e '$a\' "$B/head/MultipartBody.kt") <(sed -e '$a\' "$SRC") >/dev/null; then echo "head copy matches checkout file"; else echo "NOTE: head copy differs from checkout file (checkout may be base)"; fi
if diff <(sed -e '$a\' "$B/base/MultipartBody.kt") <(sed -e '$a\' "$SRC") >/dev/null; then echo "base copy matches checkout file"; fi
RES="$B/results.txt"; : > "$RES"
FORKS=6
for f in $(seq 1 $FORKS); do
  if [ $((f % 2)) -eq 1 ]; then order="base head"; else order="head base"; fi
  for v in $order; do
    java -Xms1g -Xmx1g -cp "$B/out/$v:$STD" com.margelo.nitro.networking.HarnessKt "$v" "$f" | tee -a "$RES"
  done
done
echo "=== Summary (mean of per-fork medians; 1 MiB file + 1 text field, encode() only) ==="
grep '^RESULT' "$RES" | awk '{lab=$2; for(i=3;i<=NF;i++){split($i,kv,"="); v[kv[1]]=kv[2]} n[lab]++; a[lab]+=v["allocBytesPerEncode"]; c[lab]+=v["cpuUsPerEncode"]; w[lab]+=v["wallUsPerEncode"]; s=v["samples"]; bt=v["batch"]}
END{for(l in n) printf "%s: forks=%d samples/fork=%d batch=%d alloc=%.0f bytes/encode threadCpu=%.1f us/encode wall=%.1f us/encode\n", l, n[l], s, bt, a[l]/n[l], c[l]/n[l], w[l]/n[l];
ab=a["base"]/n["base"]; ah=a["head"]/n["head"]; cb=c["base"]/n["base"]; ch=c["head"]/n["head"]; wb=w["base"]/n["base"]; wh=w["head"]/n["head"];
printf "alloc: %.0f -> %.0f bytes (%.1f%%)\nthread CPU: %.1f -> %.1f us (%.1f%%)\nwall: %.1f -> %.1f us (%.1f%%)\n", ab, ah, 100*(ah-ab)/ab, cb, ch, 100*(ch-cb)/cb, wb, wh, 100*(wh-wb)/wb}'
echo "=== Environment ==="
uname -a
java -version 2>&1
"$KHOME/bin/kotlinc" -version 2>&1 | tail -n 1 || true
echo "nproc: $(nproc)"
grep -m1 'model name' /proc/cpuinfo || true
echo "Scope: isolated MultipartBody.encode on HotSpot JVM (not ART); no network or JS bridge."
