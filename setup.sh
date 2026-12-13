set -euo pipefail
ROOT=$(pwd)
WORK=/tmp/nitro-pr-bench
rm -rf "$WORK" && mkdir -p "$WORK"
test -d .git || test -f .git || { echo 'checkout is not a git repository; stage.py needs git' >&2; exit 1; }
git submodule update --init --recursive
for arm in baseline candidate; do
  rsync -a --exclude .bench --exclude node_modules --exclude 'apps/example/.nitro' "$ROOT/" "$WORK/$arm/"
done
# Baseline = head with this PR's production source changes reversed (tests and benchmark scripts untouched).
cd "$WORK/baseline"
git apply -R --check "$ROOT/.bench/pr.patch"
git apply -R "$ROOT/.bench/pr.patch"
! grep -q editedIndex packages/nitro-ui-renderer/src/components/List/ListDataSource.ts
git -c user.name=bench -c user.email=bench@localhost commit -qam 'bench baseline: reverse PR source changes'
grep -q editedIndex "$WORK/candidate/packages/nitro-ui-renderer/src/components/List/ListDataSource.ts"
echo "ARCHS = $(uname -m)" > "$WORK/simulator.xcconfig"
export XCODE_XCCONFIG_FILE="$WORK/simulator.xcconfig"
for arm in baseline candidate; do
  # Both arms embed the same (head) benchmark workloads, as the repository's paired iOS harness expects.
  python3 "$WORK/candidate/scripts/performance/ios/harness/stage.py" "$WORK/$arm" --arm "$arm"
  (cd "$WORK/$arm" && bun install && cd apps/example && bun run nitro-ui ios --release --build-only > "$WORK/build-$arm.log" 2>&1) || { tail -150 "$WORK/build-$arm.log"; exit 1; }
  app="$WORK/$arm/apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
  test -f "$app/main.hbc"
  echo "$arm built: $app"
done