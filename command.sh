E="${EVIDENCE_DIR:-$PWD/evidence}"; mkdir -p "$E"
bash apps/example/android/gradlew -p functest testDebugUnitTest --console=plain --no-daemon > "$E/gradle.log" 2>&1; rc=$?
mkdir -p "$E/test-results"; cp -r functest/build/test-results/testDebugUnitTest/. "$E/test-results/" 2>/dev/null || true
grep -E "SCENARIO|MUTATIONS|MISMATCH|STEP '|PASSED|FAILED|tests completed|BUILD (SUCCESSFUL|FAILED)|^e: |What went wrong" "$E/gradle.log" | head -80
echo "exit=$rc"
exit $rc