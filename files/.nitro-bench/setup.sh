#!/usr/bin/env bash
# Build two Release iOS Simulator Harness apps: baseline = head with the PR's Swift change reversed, candidate = head.
set -euxo pipefail
SRC=$(pwd)
WORK=/tmp/nitroui-image-sizes
SWIFT=packages/nitro-ui-renderer/Sources/NitroUIRenderer/Components/Image/HybridImageLoader.swift
APP="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
rm -rf "$WORK"
mkdir -p "$WORK"

git -C "$SRC" rev-parse HEAD
git -C "$SRC" submodule update --init --recursive
grep -q 'private var previous: Entry?' "$SRC/$SWIFT"

for arm in baseline candidate; do
  cp -R "$SRC" "$WORK/$arm"
done

# Baseline: reverse only this PR's iOS change (the HybridImageLoader.swift diff) on top of the same head tree.
cd "$WORK/baseline"
git apply -R --recount --check "$SRC/.nitro-bench/revert-swift.patch"
git apply -R --recount "$SRC/.nitro-bench/revert-swift.patch"
if grep -q 'private var previous: Entry?' "$SWIFT"; then echo 'revert failed' >&2; exit 1; fi
grep -q 'private var cached: (' "$SWIFT"
git -c user.name=bench -c user.email=bench@example.invalid commit -q -m 'baseline: revert PR HybridImageLoader.swift' -- "$SWIFT"
git -C "$WORK/baseline" rev-parse HEAD
git -C "$WORK/candidate" rev-parse HEAD
cd "$SRC"

if [ "$(uname -m)" = arm64 ]; then ARCH=arm64; else ARCH=x86_64; fi
echo "ARCHS = $ARCH" > "$WORK/simulator.xcconfig"
export XCODE_XCCONFIG_FILE="$WORK/simulator.xcconfig"

for arm in baseline candidate; do
  # Both arms embed the head revision's workloads, entry and driver, as the repository's paired design specifies.
  python3 "$SRC/scripts/performance/ios/harness/stage.py" "$WORK/$arm" --arm "$arm"
  (cd "$WORK/$arm" && bun install && cd apps/example && bun run nitro-ui ios --release --build-only) > "$WORK/build-$arm.log" 2>&1 || { tail -200 "$WORK/build-$arm.log"; exit 1; }
  tail -20 "$WORK/build-$arm.log"
  test -f "$WORK/$arm/$APP/main.hbc"
  /usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$WORK/$arm/$APP/Info.plist"
done
