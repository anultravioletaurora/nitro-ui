#!/bin/bash
set -u
OUT=${EVIDENCE_DIR:-/tmp/evidence}; mkdir -p "$OUT"
W=$(mktemp -d)
G=packages/nitro-ui-renderer/Sources/NitroUIRenderer/Gestures/HybridGestureRecognizer.swift
N=packages/nitro-ui-navigation/Sources/NitroUINavigation/HybridNavigationScreen.swift
if grep -q '^func gestureCount' "$G"; then
  awk '/^func gestureCount/{f=1} f{print} f&&/^}/{exit}' "$G" > "$W/helpers.swift"; SIDE=head
else
  echo 'func gestureCount(_ value: Double) -> Int { return Int(value) }' > "$W/helpers.swift"; SIDE=base
fi
if grep -q 'func detentIndex' "$N"; then
  awk '/private func detentIndex/{f=1} f{print} f&&/^  }/{exit}' "$N" | sed 's/private //' >> "$W/helpers.swift"
else
  echo 'func detentIndex(_ index: Double) -> Int? { return Int(index) }' >> "$W/helpers.swift"
fi
echo "SIDE=$SIDE; helpers under test:"; cat "$W/helpers.swift"
mkdir -p "$W/host" "$W/ui"
cp nitroui_probe/host/main.swift "$W/host/"; cp nitroui_probe/ui/main.swift "$W/ui/"
xcrun swiftc -Onone "$W/helpers.swift" "$W/host/main.swift" -o "$W/hostbin" > "$OUT/host_build.log" 2>&1 || { echo HOST BUILD FAILED; tail -20 "$OUT/host_build.log"; exit 2; }
FAILS=0; CRASHES=0
while read -r kind val exp; do
  [ -z "$kind" ] && continue
  "$W/hostbin" "$kind" "$val" "$exp" 2>>"$OUT/host_stderr.log"; rc=$?
  if [ $rc -gt 1 ]; then echo "CRASH $kind($val) exit=$rc"; CRASHES=$((CRASHES+1)); elif [ $rc -eq 1 ]; then FAILS=$((FAILS+1)); fi
done <<'EOF'
gesture nan max
gesture inf max
gesture -inf min
gesture 1e300 max
gesture -1e300 min
gesture 9223372036854775807 max
gesture -9223372036854775808 min
gesture 9.3e18 max
gesture -9.3e18 min
gesture 9.2e18 9200000000000000000
gesture 2.9 2
gesture -2.9 -2
gesture -0.5 0
gesture 0 0
gesture 1 1
detent nan throw
detent inf throw
detent -inf throw
detent 1e300 throw
detent -1e300 throw
detent 3 throw
detent -2 throw
detent -1.5 throw
detent -1 ok:2
detent -0.5 ok:0
detent 0 ok:0
detent 1.9 ok:1
detent 2 ok:2
EOF
echo "HOST SUMMARY side=$SIDE fails=$FAILS crashes=$CRASHES"
SDK=$(xcrun --sdk iphonesimulator --show-sdk-path)
xcrun -sdk iphonesimulator swiftc -Onone -target $(uname -m)-apple-ios16.0-simulator -sdk "$SDK" "$W/helpers.swift" "$W/ui/main.swift" -o "$W/uibin" > "$OUT/ui_build.log" 2>&1 || { echo UI BUILD FAILED; tail -20 "$OUT/ui_build.log"; exit 3; }
xcrun simctl spawn booted "$W/uibin" 2>"$OUT/ui_stderr.log"; urc=$?
echo "UIKIT exit=$urc"; [ $urc -ne 0 ] && tail -5 "$OUT/ui_stderr.log"
if [ $FAILS -ne 0 ] || [ $CRASHES -ne 0 ] || [ $urc -ne 0 ]; then exit 1; fi
exit 0
