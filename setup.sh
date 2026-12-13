set -euo pipefail
if ! command -v ninja >/dev/null || ! command -v cmake >/dev/null || ! command -v clang >/dev/null; then sudo apt-get update -y && sudo apt-get install -y ninja-build cmake clang; fi
git submodule update --init --depth 1 packages/nitro-hermes/hermes
bun install --frozen-lockfile --ignore-scripts
export CC=clang CXX=clang++
cmake -S packages/nitro-hermes/hermes -B /tmp/hermes-host -G Ninja -DCMAKE_BUILD_TYPE=Release -DHERMES_ENABLE_INTL=OFF -DHERMES_ENABLE_TEST_SUITE=OFF -DHERMES_ENABLE_DEBUGGER=OFF
cmake --build /tmp/hermes-host --target shermes shermes_console hermesvm
# Synthesize the base checkout: head tree with the four slice() copies reverted to spread.
rm -rf /tmp/nui-base && mkdir -p /tmp/nui-base
git archive HEAD | tar -x -C /tmp/nui-base
F=packages/nitro-ui-renderer/src/components/List/ListDataSource.ts
test "$(grep -c 'const entries = this.snapshot.entries.slice()' "$F")" = 4
sed -i 's/const entries = this\.snapshot\.entries\.slice()/const entries = [...this.snapshot.entries]/' /tmp/nui-base/$F
test "$(grep -c 'const entries = \[\.\.\.this\.snapshot\.entries\]' /tmp/nui-base/$F)" = 4
test "$(diff "$F" /tmp/nui-base/$F | grep -c '^[<>]')" = 8
diff "$F" /tmp/nui-base/$F || true
ls -la /tmp/hermes-host/bin/shermes