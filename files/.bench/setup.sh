#!/bin/bash
set -euo pipefail
head="$PWD"
parent="$(dirname "$head")"
base="$parent/nitro-baseline"
git submodule update --init --recursive
rm -rf "$base"
cp -R "$head" "$base"
# Baseline = head with the shareMemoCache plugin removed from the Release build plugin list.
python3 -I - "$base/packages/bundler/src/buildOptions.ts" <<'EOF'
import sys, pathlib
p = pathlib.Path(sys.argv[1])
s = p.read_text()
old = "...compiler, shareMemoCache(), removeRuntimeImports()"
assert s.count(old) == 1, "plugin list not found"
p.write_text(s.replace(old, "...compiler, removeRuntimeImports()"))
EOF
grep -n "removeRuntimeImports()\]" "$base/packages/bundler/src/buildOptions.ts"
git -C "$base" -c user.name=bench -c user.email=bench@example.invalid commit -qam "baseline: disable shareMemoCache" || echo "baseline commit skipped"
echo 'ARCHS = arm64' > "$parent/simulator.xcconfig"
export XCODE_XCCONFIG_FILE="$parent/simulator.xcconfig"
python3 -I "$head/scripts/performance/ios/harness/stage.py" "$base" --arm baseline
python3 -I "$head/scripts/performance/ios/harness/stage.py" "$head" --arm candidate
for root in "$base" "$head"; do
  log="$parent/build-$(basename "$root").log"
  (cd "$root" && bun install && cd apps/example && bun run nitro-ui ios --release --build-only) > "$log" 2>&1 || { tail -150 "$log"; exit 1; }
  test -f "$root/apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app/main.hbc"
  echo "Built Release app in $root"
done
