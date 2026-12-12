set -o pipefail
ED="${EVIDENCE_DIR:-/tmp/evidence}"
mkdir -p "$ED"
echo "evidence dir: $ED"
bash apps/example/android/gradlew -p "$PWD/kd-fixture" testDebugUnitTest --console=plain --continue 2>&1 | tee "$ED/gradle.log" | grep -E 'FAILED|PASSED|BUILD|error:|^e: |What went wrong|> |Exception|expected' | head -60
status=$?
cp -r kd-fixture/build/test-results "$ED/" 2>/dev/null || true
echo "--- test xml ---"
grep -hoE '<testsuite [^>]*>' kd-fixture/build/test-results/testDebugUnitTest/*.xml 2>/dev/null
grep -hE '<testcase|<failure' kd-fixture/build/test-results/testDebugUnitTest/*.xml 2>/dev/null | sed -E 's/classname="[^"]*"//' | head -30
echo "--- gradle tail ---"
tail -30 "$ED/gradle.log"
exit $status