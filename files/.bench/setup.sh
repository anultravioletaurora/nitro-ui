#!/usr/bin/env bash
# Build both Release simulator apps: candidate = reviewed head, baseline = head with this PR's diff reversed.
set -euo pipefail
root=$(pwd)
work="$(cd "$root/.." && pwd)/nui-bench"
rm -rf "$work"
git -C "$root" worktree prune
mkdir -p "$work"
git -C "$root" worktree add --detach "$work/candidate" HEAD
git -C "$root" worktree add --detach "$work/baseline" HEAD
git -C "$work/baseline" apply -R --recount --whitespace=nowarn "$root/.bench/pr.patch"
src=packages/nitro-ui-renderer/Sources/NitroUIRenderer/Components/Image
if grep -rq thumbnailSourceSize "$work/baseline/$src"; then echo 'baseline still contains the PR change' >&2; exit 1; fi
grep -rq thumbnailSourceSize "$work/candidate/$src" || { echo 'candidate lacks the PR change' >&2; exit 1; }
git -C "$work/baseline" -c user.name=bench -c user.email=bench@example.invalid commit -qam 'baseline: revert PR diff for benchmark'
echo "ARCHS = $(uname -m)" > "$work/simulator.xcconfig"
export XCODE_XCCONFIG_FILE="$work/simulator.xcconfig"
for arm in baseline candidate; do
  dir="$work/$arm"
  git -C "$dir" submodule update --init --recursive
  # Both arms embed the head revision's workloads, entry and driver.
  python3 "$root/scripts/performance/ios/harness/stage.py" "$dir" --arm "$arm"
  (cd "$dir" && bun install) > "$work/$arm-install.log" 2>&1 || { tail -80 "$work/$arm-install.log"; exit 1; }
  (cd "$dir/apps/example" && bun run nitro-ui ios --release --build-only) > "$work/$arm-build.log" 2>&1 || { tail -150 "$work/$arm-build.log"; exit 1; }
  app="$dir/apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
  test -f "$app/main.hbc"
  echo "Built $arm: $app"
done
