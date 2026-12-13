#!/usr/bin/env bash
set -euo pipefail
ROOT=$(pwd)
MOD=packages/nitro-ui-renderer/src/components/List/ListDataSource.ts

# Toolchain for building a host Static Hermes (same as the CI js-performance job).
if ! command -v cmake >/dev/null || ! command -v ninja >/dev/null || ! command -v clang >/dev/null; then
  (sudo apt-get update -y && sudo DEBIAN_FRONTEND=noninteractive apt-get install -y cmake ninja-build clang) || python3 -m pip install --user cmake ninja
  export PATH="$HOME/.local/bin:$PATH"
fi
if command -v clang >/dev/null; then export CC=clang CXX=clang++; fi

bun install --frozen-lockfile --ignore-scripts

git submodule update --init --depth 1 packages/nitro-hermes/hermes
cmake -S packages/nitro-hermes/hermes -B /tmp/hermes-host -G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DHERMES_ENABLE_INTL=OFF -DHERMES_ENABLE_TEST_SUITE=OFF -DHERMES_ENABLE_DEBUGGER=OFF
cmake --build /tmp/hermes-host --target shermes shermes_console hermesvm

# Base checkout: the module under test has no imports, so only this file is needed.
rm -rf /tmp/nui-base
mkdir -p "/tmp/nui-base/$(dirname "$MOD")"
cp "$MOD" "/tmp/nui-base/$MOD"
patch -R -p1 -d /tmp/nui-base < "$ROOT/.perf-verify/base.patch"

if ! grep -q replaceSameOrder "$MOD"; then echo 'head lacks the PR change' >&2; exit 1; fi
if grep -q replaceSameOrder "/tmp/nui-base/$MOD"; then echo 'base still has the PR change' >&2; exit 1; fi
echo 'setup ok: head has fast path, base reconstructed without it'
