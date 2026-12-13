#!/usr/bin/env bash
set -uo pipefail
HB=/tmp/hermes-host
SHERMES=$HB/bin/shermes
HERMESC=$HB/bin/hermesc
HERMES=$HB/bin/hermes
ITER=${ITER:-20000000}
SAMPLES=${SAMPLES:-5}
ROUNDS=${ROUNDS:-4}
OUT=$(mktemp -d /tmp/export-reads-XXXXXX)
DIR=packages/bundler/bench-export-reads
export CC=${CC:-clang} CXX=${CXX:-clang++}
command -v clang >/dev/null || export CC=gcc CXX=g++

bun "$DIR/generate.ts" "$OUT" "$ITER" "$SAMPLES" || { echo 'bundle generation failed'; exit 1; }
FLAGS=(-O -g0 -Xes6-block-scoping -Xasync-generators)
NATIVE_OK=1
for side in base head; do
  for n in 10 60 120; do
    "$HERMESC" "${FLAGS[@]}" -w -emit-binary -out "$OUT/bytecode-$side-n$n.hbc" "$OUT/bytecode-$side-n$n.js" || { echo "hermesc failed $side $n"; exit 1; }
    if [ $NATIVE_OK = 1 ]; then
      if ! "$SHERMES" "${FLAGS[@]}" -w -o "$OUT/native-$side-n$n" "$OUT/native-$side-n$n.js" > "$OUT/shermes-$side-$n.log" 2>&1; then
        echo "shermes failed for $side n=$n; native mode disabled:"; tail -n 20 "$OUT/shermes-$side-$n.log"; NATIVE_OK=0
      fi
    fi
  done
done

RESULTS=$OUT/results.txt
: > "$RESULTS"
for r in $(seq 1 "$ROUNDS"); do
  if (( r % 2 )); then order='base head'; else order='head base'; fi
  for n in 10 60 120; do
    for side in $order; do
      if [ $NATIVE_OK = 1 ]; then
        if s=$("$OUT/native-$side-n$n" 2> "$OUT/native-err.log"); then echo "native $side $n $s" >> "$RESULTS"; else echo "native run failed ($side n=$n), native mode disabled:"; tail -n 10 "$OUT/native-err.log"; NATIVE_OK=0; fi
      fi
      if s=$("$HERMES" "$OUT/bytecode-$side-n$n.hbc" 2> "$OUT/bytecode-err.log"); then echo "bytecode $side $n $s" >> "$RESULTS"; else echo "bytecode run failed ($side n=$n)"; tail -n 10 "$OUT/bytecode-err.log"; fi
    done
  done
done

echo '--- raw results (ns per iteration, per sample) ---'
cat "$RESULTS"
python3 -I "$DIR/summarize.py" "$RESULTS"
echo
echo '--- environment ---'
echo "modes: native = framework compiled by shermes (Release flags), app evaluated at runtime as Hermes bytecode; bytecode = framework+app compiled by hermesc -O, run by hermes VM"
echo "iterations per sample=$ITER, samples per process=$SAMPLES (after 1 warm-up), processes per (mode,side,n)=$ROUNDS, order alternated per round"
uname -a
nproc
(lscpu 2>/dev/null | grep -E 'Model name|^CPU\(s\)') || true
echo "bun $(bun --version)"
echo "hermes submodule $(git -C packages/nitro-hermes/hermes rev-parse HEAD 2>/dev/null)"
$CC --version | head -n 1
echo "head commit $(git rev-parse HEAD 2>/dev/null)"
