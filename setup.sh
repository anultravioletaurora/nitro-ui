set -e
git submodule update --init --depth 1 packages/nitro-hermes/hermes
bun install --frozen-lockfile --ignore-scripts > /tmp/bun-install.log 2>&1 || (tail -n 30 /tmp/bun-install.log; exit 1)
GEN='Unix Makefiles'
if command -v ninja >/dev/null 2>&1; then GEN=Ninja; elif python3 -m pip install --user ninja >/dev/null 2>&1 && [ -x "$HOME/.local/bin/ninja" ]; then export PATH="$HOME/.local/bin:$PATH"; GEN=Ninja; fi
if command -v clang >/dev/null 2>&1; then export CC=clang CXX=clang++; fi
echo "generator=$GEN cc=${CC:-default}"
cmake -S packages/nitro-hermes/hermes -B .hermes-host -G "$GEN" -DCMAKE_BUILD_TYPE=Release -DHERMES_ENABLE_INTL=OFF -DHERMES_ENABLE_TEST_SUITE=OFF -DHERMES_ENABLE_DEBUGGER=OFF > /tmp/cmake-config.log 2>&1 || (tail -n 40 /tmp/cmake-config.log; exit 1)
cmake --build .hermes-host --target shermes shermes_console hermesvm -j "$(nproc)" > /tmp/cmake-build.log 2>&1 || (tail -n 60 /tmp/cmake-build.log; exit 1)
ls -la .hermes-host/bin/shermes