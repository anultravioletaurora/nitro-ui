#!/usr/bin/env bash
set -u
REPO="$PWD"
EV="${EVIDENCE_DIR:-$REPO/.pr-evidence}"
mkdir -p "$EV"
export PATH="$REPO/.pr-test/bin:$PATH"
export FAKE_DIR="$(mktemp -d)"
echo "adb resolves to: $(command -v adb); FAKE_DIR=$FAKE_DIR"

echo '=== unit: selectDevice with fake adb/xcrun and mocked prompts ==='
(cd packages/nitro-ui-cli && bun test ./test/selectDevice.pr.test.ts --reporter=junit --reporter-outfile="$EV/junit.xml" > "$EV/unit.log" 2>&1)
UNIT=$?
grep -E '(\(pass\)|\(fail\)|choices|error:|Received|Expected|^\s+[-+] | pass$| fail$)' "$EV/unit.log" | head -60
echo "unit exit: $UNIT"
exit $UNIT
