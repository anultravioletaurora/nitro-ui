set -euo pipefail
ROOT=$(pwd)
W=/tmp/nitroui-scale-bench
rm -rf "$W"; mkdir -p "$W"
git -C "$ROOT" submodule update --init --recursive
for arm in baseline candidate; do
  rsync -a --exclude node_modules --exclude .nitro "$ROOT/" "$W/$arm/"
done
# Baseline = head with only this PR's View.swift fast path removed (isolates the change). Both arms embed head's scenarios via stage.py.
python3 "$ROOT/.bench/revert.py" "$W/baseline/packages/nitro-ui-renderer/Sources/NitroUIRenderer/Components/View.swift"
! grep -q 'needs no Core Animation decomposition' "$W/baseline/packages/nitro-ui-renderer/Sources/NitroUIRenderer/Components/View.swift"
grep -q 'needs no Core Animation decomposition' "$W/candidate/packages/nitro-ui-renderer/Sources/NitroUIRenderer/Components/View.swift"
echo "ARCHS = $(uname -m)" > "$W/simulator.xcconfig"
export XCODE_XCCONFIG_FILE="$W/simulator.xcconfig"
for arm in baseline candidate; do
  python3 "$ROOT/scripts/performance/ios/harness/stage.py" "$W/$arm" --arm "$arm"
  ( cd "$W/$arm" && bun install && cd apps/example && bun run nitro-ui ios --release --build-only > "$W/build-$arm.log" 2>&1 ) || { tail -150 "$W/build-$arm.log"; exit 1; }
  test -f "$W/$arm/apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app/main.hbc"
done
echo "Both Release simulator apps built"