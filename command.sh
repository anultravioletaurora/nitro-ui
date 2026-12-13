mkdir -p "$EVIDENCE_DIR"
cd apps/example/android
./gradlew :runtime:testDebugUnitTest --tests 'com.margelo.nitro.renderer.TextInputFocusTest' --console=plain > "$EVIDENCE_DIR/gradle.log" 2>&1
status=$?
cd ../../..
find . -path '*test-results/testDebugUnitTest/*TextInputFocusTest*.xml' -exec cp {} "$EVIDENCE_DIR/" \;
echo "gradle exit: $status"
for f in "$EVIDENCE_DIR"/*TextInputFocusTest*.xml; do
  [ -f "$f" ] || { echo 'no test XML'; tail -n 40 "$EVIDENCE_DIR/gradle.log"; break; }
  grep -o '<testsuite [^>]*>' "$f" | head -1
  grep -oE '<testcase name="[^"]+"|<failure message="[^"]{0,240}' "$f"
done
exit $status