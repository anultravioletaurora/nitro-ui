set -euo pipefail
export CC=clang CXX=clang++
sha256sum .js-performance-base/packages/nitro-ui-renderer/src/components/List/ListDataSource.ts packages/nitro-ui-renderer/src/components/List/ListDataSource.ts
bun scripts/performance/js/run.ts --base .js-performance-base --shermes "$PWD/.hermes-host/bin/shermes" --full --rounds 20 --threshold 1000
echo '--- environment ---'
echo 'samples: 20 alternating runs per binary per revision (medians of CPU user time, per-call us); suite: --full (list, prefix, edits areas)'
uname -a
nproc
lscpu | grep -E 'Model name|^CPU\(s\)' || true
bun --version
clang --version | head -n 1
git -C packages/nitro-hermes/hermes rev-parse HEAD || true
echo 'compiler flags: shermes -O -g0 -Xes6-block-scoping -Xasync-generators (Release)'