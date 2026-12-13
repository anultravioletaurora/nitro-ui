#!/bin/bash
# Builds the Debug iOS Simulator example app at head and at base (head with only the PR's two lines reverted).
set -euxo pipefail
ROOT="$PWD"
OUT=/tmp/nui-bench
rm -rf "$OUT"; mkdir -p "$OUT"
F=packages/nitro-ui-dev/Sources/NitroUIDev/DevSession.swift

git submodule update --init --recursive || true
bun install --frozen-lockfile

cp "$F" "$OUT/DevSession.head.swift"
grep -n 'private var runtime: JSRuntime?' "$F"

build_and_copy() {
  local variant="$1"
  cd "$ROOT/apps/example"
  bun run nitro-ui ios --build-only
  local app
  app=$(find .nitro/build/Build/Products/Debug-iphonesimulator -maxdepth 1 -name '*.app' -type d | head -1)
  test -n "$app"
  rm -rf "$OUT/$variant.app"
  cp -R "$app" "$OUT/$variant.app"
  echo "$variant app: $app"
  cd "$ROOT"
}

# Head (PR) build
build_and_copy head

# Base build: revert exactly the PR's change
sed -i '' -e 's/^  private var runtime: JSRuntime?$/  private var runtime = JSRuntime()/' -e 's/runtime?\.handleMemoryPressure()/runtime.handleMemoryPressure()/' "$F"
grep -n 'private var runtime = JSRuntime()' "$F"
grep -n '    runtime.handleMemoryPressure()' "$F"
build_and_copy base

# Restore head source
cp "$OUT/DevSession.head.swift" "$F"
grep -n 'private var runtime: JSRuntime?' "$F"
ls -la "$OUT"
