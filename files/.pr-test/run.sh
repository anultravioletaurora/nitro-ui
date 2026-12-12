#!/usr/bin/env bash
set -u
REPO="$PWD"
EV="${EVIDENCE_DIR:-$REPO/.pr-evidence}"
mkdir -p "$EV"
export PATH="$REPO/.pr-test/bin:$PATH"
echo "adb resolves to: $(command -v adb)"

echo '=== unit: selectDevice with fake adb/xcrun and mocked prompts ==='
(cd packages/nitro-ui-cli && bun test ./test/selectDevice.pr.test.ts --reporter=junit --reporter-outfile="$EV/junit.xml" > "$EV/unit.log" 2>&1)
UNIT=$?
grep -E '(pass|fail|choices|error|Error|expect|Received|Expected|^\s+[-+] )' "$EV/unit.log" | head -60
echo "unit exit: $UNIT"

echo '=== e2e: cli android --list-devices, piped Down+Enter ==='
E2E=$(mktemp -d)
printf 'List of devices attached\nemulator-5554\tdevice\nPIXEL7A\tdevice\n\n' > "$E2E/devices.txt"
: > "$EV/e2e-adb.log"
( sleep 5; printf '\033[B'; sleep 1; printf '\r'; sleep 4 ) | FAKE_ADB_DEVICES="$E2E/devices.txt" FAKE_LOG="$EV/e2e-adb.log" timeout 90 bun packages/nitro-ui-cli/src/cli.ts android --list-devices --root "$E2E" > "$EV/e2e.out" 2>&1
echo "e2e cli exit: $?"
echo '--- adb calls:'; cat "$EV/e2e-adb.log"
echo '--- cli output (tail, ANSI stripped):'; sed 's/\x1b\[[0-9;?]*[A-Za-z]//g' "$EV/e2e.out" | tail -8
if grep -q -- '-s PIXEL7A shell getprop ro.product.cpu.abi' "$EV/e2e-adb.log"; then echo 'E2E RESULT: selected PIXEL7A reached buildAndroid'; else echo 'E2E RESULT: PIXEL7A did NOT reach buildAndroid'; fi

echo '=== conflict: --device with --list-devices ==='
FAKE_ADB_DEVICES="$E2E/devices.txt" timeout 60 bun packages/nitro-ui-cli/src/cli.ts android --device X --list-devices --root "$E2E" < /dev/null > "$EV/conflict.out" 2>&1
echo "conflict exit: $?"; tail -3 "$EV/conflict.out"
exit $UNIT
