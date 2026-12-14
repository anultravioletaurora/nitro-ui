set -e
EV=${EVIDENCE_DIR:-/tmp/evidence}; mkdir -p "$EV"
SRC=packages/nitro-ui-renderer/Sources/NitroUIRenderer/Components/CornerShape.swift
sed -e 's/^internal import UIKit/import QuartzCore/' -e 's/^internal import SwiftUI/import SwiftUI/' -e '/^\/\/\/ Draws the fill, border and clip/,$d' "$SRC" > probe/shape17.swift
sed -e 's/CornerShape/CornerShape16/g' -e 's/#available(iOS 17, \*)/#available(iOS 999, macOS 999, *)/' probe/shape17.swift > probe/shape16.swift
echo "fallback forced: $(grep -c 'macOS 999' probe/shape16.swift)"
ARCH=$(uname -m)
xcrun swiftc -O -target ${ARCH}-apple-macos14.0 probe/shape17.swift probe/shape16.swift probe/main.swift -o probe/run 2> "$EV/compile.log" || { tail -30 "$EV/compile.log"; exit 1; }
./probe/run | tee "$EV/probe.txt"
echo "exit=${PIPESTATUS[0]}"