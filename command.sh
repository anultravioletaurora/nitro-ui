cd packages/nitro-ui-cli || exit 2
bun test ./src/apkSelection.test.ts > "$EVIDENCE_DIR/test.log" 2>&1
status=$?
echo "--- log tail ---"
grep -E '^\((pass|fail)\)|^ *[0-9]+ (pass|fail)|error:' "$EVIDENCE_DIR/test.log" | head -30 || true
echo "--- raw tail ---"
tail -15 "$EVIDENCE_DIR/test.log"
echo "exit=$status"
exit $status