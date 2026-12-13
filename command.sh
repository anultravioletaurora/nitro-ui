E="${EVIDENCE_DIR:-$PWD/evidence}"; mkdir -p "$E"
timeout 900 bash apps/example/android/gradlew -p functest testDebugUnitTest --tests '*TextSnapshotTest*' --console=plain > "$E/gradle.log" 2>&1 < /dev/null; r=$?
grep -aE "SUMMARY|MISMATCH|STEP '|TextSnapshotTest > .* (PASSED|FAILED)|AssertionError|BUILD (SUCCESSFUL|FAILED)|What went wrong" "$E/gradle.log" | cut -c1-220 | tr -cd '\11\12\40-\176' | head -45
if [ $r -ne 0 ]; then echo "-- log tail"; tail -15 "$E/gradle.log" | cut -c1-200 | tr -cd '\11\12\40-\176'; fi
mkdir -p "$E/test-results"; cp -r functest/build/test-results/testDebugUnitTest/. "$E/test-results/" 2>/dev/null || true
bash apps/example/android/gradlew --stop > /dev/null 2>&1 < /dev/null || true
echo "gradle_exit=$r"
exit 0