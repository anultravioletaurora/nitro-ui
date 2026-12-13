set -euxo pipefail
if ! command -v cmake >/dev/null || ! command -v ninja >/dev/null || ! command -v clang >/dev/null; then sudo -n apt-get update && sudo -n apt-get install -y cmake ninja-build clang python3 || true; fi
git submodule update --init --depth 1 packages/nitro-hermes/hermes
bun install --frozen-lockfile --ignore-scripts
export CC=clang CXX=clang++
command -v clang >/dev/null || export CC=gcc CXX=g++
cmake -S packages/nitro-hermes/hermes -B /tmp/hermes-host -G Ninja -DCMAKE_BUILD_TYPE=Release -DHERMES_ENABLE_INTL=OFF -DHERMES_ENABLE_TEST_SUITE=OFF -DHERMES_ENABLE_DEBUGGER=OFF
cmake --build /tmp/hermes-host --target shermes shermes_console hermesvm hermes hermesc --parallel "$(nproc)"
ls -la /tmp/hermes-host/bin