set +e
set +o pipefail 2>/dev/null
EV="${EVIDENCE_DIR:-/tmp/evidence}"; mkdir -p "$EV"
echo "start command"
if [ -f kdm-fixture/NOT_APPLICABLE ]; then echo 'NOT APPLICABLE: base has no keyboardDismissMode'; exit 0; fi
cd kdm-fixture || { echo 'no fixture dir'; exit 2; }
rc=0
bash ../apps/example/android/gradlew -p . testDebugUnitTest --console=plain --no-daemon > "$EV/gradle.log" 2>&1 || rc=$?
echo "gradle rc=$rc"
cp -r build/test-results "$EV/" 2>/dev/null || true
grep -E 'TRACE|PASSED|FAILED|AssertionError|HARNESS|tests completed|BUILD (SUCCESSFUL|FAILED)|^e: |What went wrong' "$EV/gradle.log" | head -60 || true
if [ "$rc" -ne 0 ] && ! grep -q 'tests completed' "$EV/gradle.log"; then echo '--- gradle.log tail ---'; tail -40 "$EV/gradle.log" || true; fi
echo "exit=$rc"
exit $rc