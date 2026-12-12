EV="${EVIDENCE_DIR:-/tmp/evidence}"; mkdir -p "$EV"
if [ -f kdm-fixture/NOT_APPLICABLE ]; then echo 'NOT APPLICABLE: base has no keyboardDismissMode'; exit 0; fi
cd kdm-fixture || { echo 'no fixture dir'; exit 2; }
bash ../apps/example/android/gradlew -p . testDebugUnitTest --console=plain --no-daemon > "$EV/gradle.log" 2>&1
rc=$?
cp -r build/test-results "$EV/" 2>/dev/null
grep -E 'PASSED|FAILED|SKIPPED|OBSERVE|AssertionError|expected:|tests completed|BUILD (SUCCESSFUL|FAILED)|^e: |What went wrong' "$EV/gradle.log" 2>&1 | head -60
if [ $rc -ne 0 ]; then echo '--- gradle.log tail ---'; tail -40 "$EV/gradle.log" 2>&1; fi
echo "exit=$rc"
exit $rc