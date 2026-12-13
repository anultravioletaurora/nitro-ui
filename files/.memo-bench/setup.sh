#!/bin/bash
set -euo pipefail
ROOT=$(pwd)
WORK="$ROOT/../memo-bench"
rm -rf "$WORK"
mkdir -p "$WORK"
git submodule update --init --recursive --depth 1 || git submodule update --init --recursive
for arm in baseline candidate; do
  rsync -a --exclude node_modules --exclude .memo-bench "$ROOT/" "$WORK/$arm/"
done
# Baseline arm: the head revision with the shareMemoCache plugin removed from the Release build options.
python3 -I - "$WORK/baseline/packages/bundler/src/buildOptions.ts" <<'EOF'
import sys
p = sys.argv[1]
s = open(p).read()
old = '...compiler, shareMemoCache(), removeRuntimeImports()'
if old not in s:
    raise SystemExit('baseline edit target not found')
open(p, 'w').write(s.replace(old, '...compiler, removeRuntimeImports()'))
EOF
(cd "$WORK/baseline" && git -c user.name=bench -c user.email=bench@example.invalid commit -qam 'bench baseline: Release build without shareMemoCache')
# Both arms embed the head's benchmark sources.
for arm in baseline candidate; do
  python3 "$ROOT/scripts/performance/ios/harness/stage.py" "$WORK/$arm" --arm "$arm"
done
echo "ARCHS = $(uname -m)" > "$WORK/simulator.xcconfig"
export XCODE_XCCONFIG_FILE="$WORK/simulator.xcconfig"
for arm in baseline candidate; do
  (cd "$WORK/$arm" && bun install)
  (cd "$WORK/$arm/apps/example" && bun run nitro-ui ios --release --build-only > "$WORK/build-$arm.log" 2>&1) || { tail -150 "$WORK/build-$arm.log"; exit 1; }
  test -f "$WORK/$arm/apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app/main.hbc"
done
echo "Setup done"
