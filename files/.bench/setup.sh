#!/usr/bin/env bash
# Build Release iOS simulator Harness apps for base (head minus this PR) and head.
set -euo pipefail
ROOT=$(pwd)
WORK="$(cd "$ROOT/.." && pwd)/nitroui-bench"
rm -rf "$WORK"
mkdir -p "$WORK"
if git -C "$ROOT" rev-parse HEAD >/dev/null 2>&1 && [ -f "$ROOT/.gitmodules" ]; then
  git -C "$ROOT" submodule update --init --recursive
fi
for arm in baseline candidate; do
  cp -a "$ROOT" "$WORK/$arm"
  rm -rf "$WORK/$arm/node_modules" "$WORK/$arm/apps/example/.nitro"
  cd "$WORK/$arm"
  if ! git rev-parse HEAD >/dev/null 2>&1; then
    git init -q && git add -A && git -c user.name=bench -c user.email=bench@example.invalid commit -q -m snapshot
  fi
done
# Baseline = head with this PR's diff reversed, committed so it reports its own revision.
cd "$WORK/baseline"
patch -p1 -R --dry-run < "$ROOT/.bench/pr.patch"
patch -p1 -R --no-backup-if-mismatch < "$ROOT/.bench/pr.patch"
if grep -q thumbnailSourceSize packages/nitro-ui-renderer/Sources/NitroUIRenderer/Components/Image/ImageDecodeTarget.swift; then
  echo 'baseline still contains the PR change' >&2; exit 1
fi
git -c user.name=bench -c user.email=bench@example.invalid commit -q -am 'bench: revert image decode target reuse'
echo "ARCHS = $(uname -m)" > "$WORK/simulator.xcconfig"
export XCODE_XCCONFIG_FILE="$WORK/simulator.xcconfig"
for arm in baseline candidate; do
  python3 "$ROOT/scripts/performance/ios/harness/stage.py" "$WORK/$arm" --arm "$arm"
  ( cd "$WORK/$arm" && bun install && cd apps/example && bun run nitro-ui ios --release --build-only ) > "$WORK/build-$arm.log" 2>&1 || { tail -150 "$WORK/build-$arm.log"; exit 1; }
  test -f "$WORK/$arm/apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app/main.hbc"
  echo "Built $arm at $(git -C "$WORK/$arm" rev-parse HEAD)"
done
