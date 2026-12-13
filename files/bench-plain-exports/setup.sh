#!/usr/bin/env bash
set -euxo pipefail
REPO="$(pwd)"
export CC=clang CXX=clang++
if ! command -v cmake >/dev/null || ! command -v ninja >/dev/null || ! command -v clang >/dev/null; then
  sudo apt-get update
  sudo apt-get install -y cmake ninja-build clang
fi
git submodule update --init --depth 1 packages/nitro-hermes/hermes
bun install --frozen-lockfile --ignore-scripts

# Base variant of the split: identical to the head file except the framework chunks are not passed through plainExports.
# The PR's only bundler change is that call (plus the new plainExports module), so this reproduces the base behaviour.
sed -e '/import { plainExports } from/d' \
    -e 's|plainExports(chunk.fileName, chunk.code, chunk.exports)|chunk.code|' \
    packages/bundler/src/staticFramework.ts > packages/bundler/src/benchBaseStaticFramework.ts
if grep -q plainExports packages/bundler/src/benchBaseStaticFramework.ts; then echo 'base copy still uses plainExports' >&2; exit 1; fi
grep -q 'code: chunk.code, map: null' packages/bundler/src/benchBaseStaticFramework.ts

# Host Hermes from the pinned sources, configured like the repo's JS performance job.
cmake -S packages/nitro-hermes/hermes -B /tmp/hermes-host -G Ninja -DCMAKE_BUILD_TYPE=Release \
  -DHERMES_ENABLE_INTL=OFF -DHERMES_ENABLE_TEST_SUITE=OFF -DHERMES_ENABLE_DEBUGGER=OFF
cmake --build /tmp/hermes-host --target hermes hermesc shermes shermes_console hermesvm
ls -la /tmp/hermes-host/bin
