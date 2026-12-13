#!/usr/bin/env bash
# Build two Release iOS Simulator Harness apps: the PR head and the head with the PR's renderer changes reverted.
set -euo pipefail
ROOT="$(pwd)"
EXP="$ROOT/.perf-experiment"
WORK="$(cd "$ROOT/.." && pwd)/nitro-perf-work"
rm -rf "$WORK"
mkdir -p "$WORK"
xcodebuild -version
echo "Head revision: $(git -C "$ROOT" rev-parse HEAD)"

# Pinned Hermes and other submodules (public).
git -C "$ROOT" submodule update --init --recursive --depth 1 || git -C "$ROOT" submodule update --init --recursive

for arm in baseline candidate; do
  rsync -a --exclude node_modules --exclude .perf-experiment --exclude 'apps/example/.nitro' "$ROOT/" "$WORK/$arm/"
done

# Baseline = head minus this PR's renderer changes (the generated NLIsDirty FFI binding is left in place but unused).
cd "$WORK/baseline"
if ! git apply -R --whitespace=nowarn "$EXP/revert.patch"; then
  echo "git apply -R failed, trying patch -R"
  patch -R -p1 -l --fuzz=2 < "$EXP/revert.patch"
fi
if grep -q 'layoutDirtyPortals\|NLIsDirty' packages/nitro-ui-renderer/src/NitroRendererHostConfig.ts \
   || grep -q 'slot.cached' packages/nitro-ui-renderer/src/components/List/List.tsx; then
  echo "Revert of the PR renderer changes did not apply" >&2
  exit 1
fi
if [ -d .git ]; then
  git -c user.name=bench -c user.email=bench@localhost commit -qam "bench: baseline arm (PR renderer changes reverted)"
fi
echo "Baseline diff vs head (renderer sources):"
git -C "$WORK/baseline" diff --stat HEAD~1 HEAD 2>/dev/null || true

cd "$ROOT"
echo "ARCHS = $(uname -m)" > "$WORK/simulator.xcconfig"
export XCODE_XCCONFIG_FILE="$WORK/simulator.xcconfig"
APP="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"
for arm in baseline candidate; do
  # Both arms embed the same benchmark sources from the head checkout's stage.py.
  python3 scripts/performance/ios/harness/stage.py "$WORK/$arm" --arm "$arm"
  echo "Building $arm (Release, iOS Simulator)..."
  if ! (cd "$WORK/$arm" && bun install && cd apps/example && bun run nitro-ui ios --release --build-only) > "$WORK/build-$arm.log" 2>&1; then
    tail -150 "$WORK/build-$arm.log"
    exit 1
  fi
  test -f "$WORK/$arm/$APP/main.hbc"
  echo "Built $WORK/$arm/$APP"
done
