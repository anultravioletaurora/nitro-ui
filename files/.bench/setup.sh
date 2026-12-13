#!/usr/bin/env bash
# Builds two Release iOS Simulator Harness apps from one checkout:
# candidate = PR head, baseline = head with the PR's source changes reverse-applied.
set -euo pipefail
root=$(pwd)
out="$HOME/nitro-list-edit-bench"
rm -rf "$out"
mkdir -p "$out/candidate" "$out/baseline"

git submodule update --init --recursive
# Fail early if the reverse patch does not match this checkout.
git apply -R --check .bench/revert-src.patch

python3 scripts/performance/ios/harness/stage.py "$root" --arm candidate
bun install

arch=$(uname -m)
echo "ARCHS = $arch" > "$out/simulator.xcconfig"
export XCODE_XCCONFIG_FILE="$out/simulator.xcconfig"
app="apps/example/.nitro/build/Build/Products/Release-iphonesimulator/NitroUI Example.app"

echo "Building candidate (PR head) Release simulator app"
(cd apps/example && bun run nitro-ui ios --release --build-only) > "$out/build-candidate.log" 2>&1 || { tail -150 "$out/build-candidate.log"; exit 1; }
test -f "$app/main.hbc"
cp -R "$app" "$out/candidate/"

# Baseline: revert the PR's source changes, give the build its own bundle id and revision label.
git apply -R --whitespace=nowarn .bench/revert-src.patch
project="apps/example/NitroUI Example.xcodeproj/project.pbxproj"
perl -pi -e 's/com\.margelo\.NitroUI-Example\.candidate";/com.margelo.NitroUI-Example.baseline";/' "$project"
grep -q 'NitroUI-Example.baseline";' "$project"
plutil -replace NitroPerfRevision -string "$(git rev-parse HEAD)-pr-reverted" "apps/example/NitroUI Example/Info.plist"

echo "Building baseline (PR reverted) Release simulator app"
(cd apps/example && bun run nitro-ui ios --release --build-only) > "$out/build-baseline.log" 2>&1 || { tail -150 "$out/build-baseline.log"; exit 1; }
test -f "$app/main.hbc"
cp -R "$app" "$out/baseline/"

# Restore head sources (production behavior unchanged in the checkout).
git apply --whitespace=nowarn .bench/revert-src.patch
for arm in baseline candidate; do
  echo "$arm: $(/usr/libexec/PlistBuddy -c 'Print CFBundleIdentifier' "$out/$arm/NitroUI Example.app/Info.plist") $(shasum -a 256 "$out/$arm/NitroUI Example.app/main.hbc" | cut -c1-16)"
done
