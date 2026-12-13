#!/bin/bash
set -uo pipefail
EV="${EVIDENCE_DIR:-$PWD/.review-evidence}"
mkdir -p "$EV"
W=$(mktemp -d)
# Compile the unmodified checkout source; only the module import lines are removed for the stubbed build.
sed '/^internal import/d' packages/nitro-ui-glass/ios/HybridNativeLiquidGlassView.swift > "$W/Glass.swift"
cp .review/glass/Stubs.swift .review/glass/main.swift "$W/"
if ! xcrun swiftc -swift-version 5 "$W/Stubs.swift" "$W/Glass.swift" "$W/main.swift" -o "$W/glasstest" > "$EV/compile.log" 2>&1; then
  echo "HARNESS COMPILE FAILED"
  tail -40 "$EV/compile.log"
  exit 2
fi
"$W/glasstest" > "$EV/glass-order.txt" 2>&1
status=$?
cat "$EV/glass-order.txt"
echo "exit=$status"
exit $status
