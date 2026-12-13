set -euo pipefail
if command -v clang >/dev/null 2>&1; then export CC=clang CXX=clang++; fi
bun scripts/performance/js/run-color-bench.ts --base .bench-base --shermes "$PWD/.hermes-host/bin/shermes" --rounds 25 --threshold 1000
echo '--- environment ---'
echo 'samples: 25 alternating runs per side per case (plus 1 warm-up base run); calls per run: 6,000,000 (64-color case) / 600,000 (4096-color cases); metric: median user CPU per call incl. share of process startup'
echo 'base: head tree with packages/nitro-ui-renderer/src/normalizeColor.ts reverted by the PR diff'
uname -a
nproc
lscpu | grep -E 'Model name|Architecture' || true
bun --version
${CC:-cc} --version | head -1
echo "hermes submodule: $(git -C packages/nitro-hermes/hermes rev-parse HEAD 2>/dev/null || echo unknown)"
echo "head commit: $(git rev-parse HEAD 2>/dev/null || echo unknown)"