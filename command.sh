set +e +o pipefail
cd packages/nitro-ui-cli || { echo 'no package dir'; exit 2; }
status=0
bun test ./src/apkSelection.test.ts > "$EVIDENCE_DIR/test.log" 2>&1 || status=$?
echo "--- results ---"
{ grep -E '^\((pass|fail)\)|^ *[0-9]+ (pass|fail)' "$EVIDENCE_DIR/test.log" || true; } | head -20
echo "--- errors ---"
{ grep -E '^(error|Error):|The variant must' "$EVIDENCE_DIR/test.log" || true; } | sort | uniq -c | head -10
echo "bun_test_exit=$status"
exit 0