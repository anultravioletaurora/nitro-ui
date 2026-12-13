set -euo pipefail
export CC=clang CXX=clang++
ROOT=$(pwd)
cat .review-other/info
ROLE=$(grep '^role=' .review-other/info | cut -d= -f2)
echo "In the report below, the 'Head' column is THIS checkout ($(git rev-parse HEAD), role=$ROLE) and the 'Base' column is the other revision's Headers.ts (see other= above)."
echo "If role=base, read Head as the PR base and Base as the PR head, and invert the sign of Change."
# A high threshold keeps the run from failing when this checkout is the base side.
bun scripts/performance/js/run.ts --base "$ROOT/.review-other/tree" --shermes "$ROOT/.hermes-host/bin/shermes" --rounds 32 --threshold 100000 | tee "$EVIDENCE_DIR/headers-report.md"
echo
echo '=== Environment ==='
echo "samples: 32 alternating runs per binary per case, median user CPU per process / calls (us per call, includes a share of startup)"
uname -a
nproc
lscpu | grep -E 'Model name|^CPU\(s\)' || true
bun --version
clang --version | head -1
echo "hermes submodule: $(git -C packages/nitro-hermes/hermes rev-parse HEAD)"
echo "checkout: $(git rev-parse HEAD)"
sha256sum packages/nitro-networking/src/Headers.ts .review-other/tree/packages/nitro-networking/src/Headers.ts