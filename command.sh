set -euo pipefail
echo '=== Default case (move last to first, 10000 rows), 20 alternating rounds ==='
bun scripts/performance/js/run.ts --base /tmp/nui-base --shermes /tmp/hermes-host/bin/shermes --rounds 20 --threshold 1000
echo
echo '=== Full matrix (all sizes and edit cases), 20 alternating rounds ==='
bun scripts/performance/js/run.ts --base /tmp/nui-base --shermes /tmp/hermes-host/bin/shermes --rounds 20 --threshold 1000 --full
echo
echo '=== Environment ==='
echo 'Samples: 20 runs per binary per side, median user CPU time divided by calls (µs/call)'
uname -a
nproc
lscpu | grep -E 'Model name|Architecture' || true
bun --version
clang --version | head -1
echo "Hermes submodule: $(git rev-parse HEAD:packages/nitro-hermes/hermes)"
echo "Head commit: $(git rev-parse HEAD)"
echo 'Base: head tree with ListDataSource.ts copy lines reverted to spread (4 lines)'