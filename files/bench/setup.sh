#!/usr/bin/env bash
# Builds two Release iOS-simulator example apps. The baseline is the head revision with the
# PR's iOS HybridImageLoader.swift reverted to the base version. Everything else, including
# the staged workloads, is identical between the two arms.
set -euo pipefail
repo=$(pwd)
work="$repo/../nitroui-bench"
rm -rf "$work"; mkdir -p "$work"
swift_path=packages/nitro-ui-renderer/Sources/NitroUIRenderer/Components/Image/HybridImageLoader.swift
for arm in baseline candidate; do
  git -C "$repo" worktree add --detach "$work/$arm" HEAD
  git -C "$work/$arm" submodule update --init --recursive
done
cp "$repo/bench/base/HybridImageLoader.swift" "$work/baseline/$swift_path"
# Sanity check: the baseline must carry the old single-slot cache, the candidate the new two-slot one.
grep -q 'cacheToken' "$work/baseline/$swift_path"
! grep -q 'private var previous: Entry?' "$work/baseline/$swift_path"
grep -q 'private var previous: Entry?' "$work/candidate/$swift_path"
git -C "$work/baseline" -c user.name=bench -c user.email=bench@example.invalid commit -q -am 'bench: revert iOS HybridImageLoader to PR base'
git -C "$work/baseline" diff --stat HEAD~1 HEAD
echo 'ARCHS = '"$(uname -m)" > "$work/simulator.xcconfig"
export XCODE_XCCONFIG_FILE="$work/simulator.xcconfig"
for arm in baseline candidate; do
  # Both arms embed the head revision's workloads, entry and driver.
  python3 "$repo/scripts/performance/ios/harness/stage.py" "$work/$arm" --arm "$arm"
  (cd "$work/$arm" && bun install && cd apps/example && bun run nitro-ui ios --release --build-only > "$work/build-$arm.log" 2>&1) || { tail -150 "$work/build-$arm.log"; exit 1; }
  test -f "$work/$arm/apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app/main.hbc"
done
echo 'Both Release apps built.'
