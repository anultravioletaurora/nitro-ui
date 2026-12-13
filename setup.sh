set -euo pipefail
ROOT=$PWD
BENCH=$(cd .. && pwd)/nitro-bench
rm -rf "$BENCH"; mkdir -p "$BENCH"
git -C "$ROOT" worktree prune
git -C "$ROOT" log -1 --oneline
git -C "$ROOT" worktree add --detach "$BENCH/candidate" HEAD
git -C "$ROOT" worktree add --detach "$BENCH/baseline" HEAD
python3 -I "$ROOT/bench-tools/revert_fast_path.py" "$BENCH/baseline/packages/nitro-ui-renderer/Sources/NitroUIRenderer/Components/View.swift"
git -C "$BENCH/baseline" -c user.name=bench -c user.email=bench@example.invalid commit -qam "baseline: remove axis-aligned scale fast path"
git -C "$BENCH/baseline" diff HEAD~1 --stat
echo "ARCHS = $(uname -m | sed 's/x86_64/x86_64/')" > "$BENCH/simulator.xcconfig"
export XCODE_XCCONFIG_FILE="$BENCH/simulator.xcconfig"
for arm in baseline candidate; do
  root="$BENCH/$arm"
  git -C "$root" submodule update --init --recursive
  python3 "$ROOT/scripts/performance/ios/harness/stage.py" "$root" --arm "$arm"
  (cd "$root" && bun install && cd apps/example && bun run nitro-ui ios --release --build-only) > "$BENCH/build-$arm.log" 2>&1 || { tail -150 "$BENCH/build-$arm.log"; exit 1; }
  test -f "$root/apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app/main.hbc"
  echo "Built $arm"
done