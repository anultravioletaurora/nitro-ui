set -euxo pipefail
if ! command -v cmake >/dev/null || ! command -v ninja >/dev/null || ! command -v clang >/dev/null; then sudo apt-get update && sudo apt-get install -y cmake ninja-build clang; fi
git submodule update --init --depth 1 packages/nitro-hermes/hermes
bun install --frozen-lockfile --ignore-scripts
export CC=clang CXX=clang++
cmake -S packages/nitro-hermes/hermes -B "$PWD/.hermes-host" -G Ninja -DCMAKE_BUILD_TYPE=Release -DHERMES_ENABLE_INTL=OFF -DHERMES_ENABLE_TEST_SUITE=OFF -DHERMES_ENABLE_DEBUGGER=OFF
cmake --build "$PWD/.hermes-host" --target shermes shermes_console hermesvm
# Base checkout: copy of the head tree with only the module under test reverted to the base revision.
rm -rf .js-performance-base && mkdir -p .js-performance-base
tar --exclude=node_modules --exclude=./.git --exclude=./.hermes-host --exclude=./.js-performance-base --exclude=./packages/nitro-hermes/hermes -cf - . | tar -xf - -C .js-performance-base
cp .perf-experiment/ListDataSource.base.ts .js-performance-base/packages/nitro-ui-renderer/src/components/List/ListDataSource.ts
git diff --no-index --stat .js-performance-base/packages/nitro-ui-renderer/src/components/List/ListDataSource.ts packages/nitro-ui-renderer/src/components/List/ListDataSource.ts || true