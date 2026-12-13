set -euo pipefail
ROOT="$PWD"
WORK="$(cd .. && pwd)/nui-perf"
grep -q deferWrites packages/nitro-ui-runtime/src/webURL.ts || { echo 'checkout is not the PR head'; exit 1; }
rm -rf "$WORK"; mkdir -p "$WORK"
git submodule update --init --recursive --depth 1 || git submodule update --init --recursive
for arm in baseline candidate; do
  cp -cR "$ROOT" "$WORK/$arm" 2>/dev/null || { rm -rf "$WORK/$arm"; cp -R "$ROOT" "$WORK/$arm"; }
  rm -rf "$WORK/$arm/apps/example/src/performance" "$WORK/$arm/apps/example/Modules/BenchmarkDriver" "$WORK/$arm/apps/example/.nitro"
done
# Baseline = head with only webURL.ts reverted to the PR base version (the PR diff touches only this file)
cp bench/base-webURL.ts "$WORK/baseline/packages/nitro-ui-runtime/src/webURL.ts"
git -C "$WORK/baseline" -c user.name=bench -c user.email=bench@example.invalid commit -q -m 'bench: revert webURL.ts to PR base' -- packages/nitro-ui-runtime/src/webURL.ts
git -C "$WORK/baseline" diff --stat HEAD~1 HEAD
echo "ARCHS = $(uname -m)" > "$WORK/simulator.xcconfig"
export XCODE_XCCONFIG_FILE="$WORK/simulator.xcconfig"
for arm in baseline candidate; do
  python3 "$ROOT/scripts/performance/ios/harness/stage.py" "$WORK/$arm" --arm "$arm"
  (cd "$WORK/$arm" && bun install)
  (cd "$WORK/$arm/apps/example" && bun run nitro-ui ios --release --build-only > "$WORK/build-$arm.log" 2>&1) || { tail -150 "$WORK/build-$arm.log"; exit 1; }
  test -f "$WORK/$arm/apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app/main.hbc"
done
echo 'Both Release simulator apps built.'