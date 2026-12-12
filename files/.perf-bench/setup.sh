#!/bin/bash
# Build both Release iOS simulator apps with the head revision's shared Harness workloads staged into each, as in scripts/performance/ios/README.md.
set -euxo pipefail
ROOT=$(pwd)
WORK="$ROOT/../nui-perf"
mkdir -p "$WORK"
git remote get-url origin >/dev/null 2>&1 || git remote add origin https://github.com/margelo/nitro-ui.git
if [ "$(git rev-parse --is-shallow-repository)" = true ]; then git fetch --no-tags --unshallow origin || true; fi
git fetch --no-tags origin main
HEAD_SHA=$(git rev-parse HEAD)
BASE_SHA=${BASE_SHA:-$(git merge-base HEAD FETCH_HEAD)}
test "$BASE_SHA" != "$HEAD_SHA"
echo "$BASE_SHA" > "$WORK/base_sha"
echo "$HEAD_SHA" > "$WORK/head_sha"
echo "Base $BASE_SHA head $HEAD_SHA"
git diff --stat "$BASE_SHA" "$HEAD_SHA" -- packages/nitro-ui-renderer | tail -1
arch=$(uname -m)
[ "$arch" = arm64 ] || arch=x86_64
echo "ARCHS = $arch" > "$WORK/simulator.xcconfig"
export XCODE_XCCONFIG_FILE="$WORK/simulator.xcconfig"
for arm in baseline candidate; do
  if [ "$arm" = baseline ]; then sha=$BASE_SHA; else sha=$HEAD_SHA; fi
  rm -rf "$WORK/$arm"
  git worktree add --detach "$WORK/$arm" "$sha"
  git -C "$WORK/$arm" submodule update --init --recursive
  # Both arms embed the head revision's benchmark sources (same as the author's paired design).
  python3 "$ROOT/scripts/performance/ios/harness/stage.py" "$WORK/$arm" --arm "$arm"
  (cd "$WORK/$arm" && bun install && cd apps/example && bun run nitro-ui ios --release --build-only) > "$WORK/build-$arm.log" 2>&1 || { tail -150 "$WORK/build-$arm.log"; exit 1; }
  test -f "$WORK/$arm/apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app/main.hbc"
done
echo "Both Release simulator apps built"
