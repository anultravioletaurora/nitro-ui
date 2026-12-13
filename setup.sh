set -euo pipefail
bun --version
bun install --frozen-lockfile --ignore-scripts
git submodule update --init --depth 1 packages/nitro-hermes/hermes
if ! command -v cmake >/dev/null 2>&1 || ! command -v ninja >/dev/null 2>&1; then
  python3 -m venv /tmp/bench-tools
  /tmp/bench-tools/bin/pip install --quiet cmake ninja
  export PATH=/tmp/bench-tools/bin:$PATH
fi
if command -v clang >/dev/null 2>&1; then export CC=clang CXX=clang++; fi
cmake -S packages/nitro-hermes/hermes -B .hermes-host -G Ninja -DCMAKE_BUILD_TYPE=Release -DHERMES_ENABLE_INTL=OFF -DHERMES_ENABLE_TEST_SUITE=OFF -DHERMES_ENABLE_DEBUGGER=OFF
cmake --build .hermes-host --target shermes shermes_console hermesvm
test -x .hermes-host/bin/shermes
# Base: same tree with only normalizeColor.ts reverted to the pre-PR version.
rm -rf .bench-base
mkdir -p .bench-base/packages
cp -r packages/nitro-ui-renderer .bench-base/packages/
rm -rf .bench-base/packages/nitro-ui-renderer/node_modules
patch -R -p1 -l -d .bench-base < bench/revert-numeric-colors.patch
grep -q 'hex3: /' .bench-base/packages/nitro-ui-renderer/src/normalizeColor.ts
! grep -q 'charCodeAt(0) === 35' .bench-base/packages/nitro-ui-renderer/src/normalizeColor.ts
grep -q 'charCodeAt(0) === 35' packages/nitro-ui-renderer/src/normalizeColor.ts
# Color-only copy of the repository runner, with finer output and raw samples.
sed -e "s/Object.entries(areas).flatMap/Object.entries(areas).filter(([areaName]) => areaName === 'color').flatMap/" \
    -e 's/toFixed(1)} µs/toFixed(3)} µs/g' \
    -e 's/^  const lines = \[$/  for (const b of cases) console.log(JSON.stringify({ name: b.name, calls: b.calls, baseCpuMs: b.baseSamples, headCpuMs: b.headSamples }))\n  const lines = [/' \
    scripts/performance/js/run.ts > scripts/performance/js/run-color-bench.ts
grep -q "areaName === 'color'" scripts/performance/js/run-color-bench.ts
grep -q 'baseCpuMs' scripts/performance/js/run-color-bench.ts