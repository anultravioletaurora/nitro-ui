#!/usr/bin/env bash
set -u
E="${EVIDENCE_DIR:-/tmp/evidence}"; mkdir -p "$E"
chmod +x .probe/shermes
export SHIM="$PWD/.probe/print-shim.ts"
runit() {
  label=$1; shift
  export SHERMES_LOG="$E/$label.shermes.log"; : > "$SHERMES_LOG"
  bun scripts/performance/js/run.ts --base "$PWD" --shermes "$PWD/.probe/shermes" --rounds 1 --threshold 100000 "$@" > "$E/$label.out" 2> "$E/$label.err"
  status=$?
  echo "== $label exit=$status"
  echo "reported cases:"; grep '^| ' "$E/$label.out" | grep -v -- '| ---' | grep -v '^| Case' | cut -d'|' -f2,5
  echo "compiles: $(grep -c '^start' "$SHERMES_LOG")"
  echo "max concurrent compiles: $(sort -k3 -n "$SHERMES_LOG" | awk '{ if ($1=="start") c++; else c--; if (c>m) m=c } END { print m+0 }')"
  if [ $status -ne 0 ]; then echo 'stderr tail:'; tail -n 8 "$E/$label.err"; fi
}
runit default
runit full --full
