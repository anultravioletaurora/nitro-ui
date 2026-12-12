mkdir -p "$EVIDENCE_DIR"
bash apps/example/android/gradlew -p "$PWD/kd-fixture" testDebugUnitTest --console=plain > "$EVIDENCE_DIR/gradle.log" 2>&1
status=$?
cp -r kd-fixture/build/test-results "$EVIDENCE_DIR/" 2>/dev/null || true
grep -hoE '<testsuite [^>]*>' kd-fixture/build/test-results/testDebugUnitTest/*.xml 2>/dev/null
grep -hE -A2 '<testcase|<failure' kd-fixture/build/test-results/testDebugUnitTest/*.xml 2>/dev/null | grep -E 'testcase name|failure message' | head -40
tail -25 "$EVIDENCE_DIR/gradle.log"
exit $status