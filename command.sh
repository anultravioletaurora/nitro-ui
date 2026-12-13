set +e +o pipefail
mkdir -p "$EVIDENCE_DIR"
ROOT=$(pwd)
cd apps/example/android
./gradlew :runtime:testDebugUnitTest --tests 'com.margelo.nitro.renderer.ImageVisibilityTest' --console=plain > "$EVIDENCE_DIR/gradle.log" 2>&1
status=$?
echo "gradle exit: $status"
cd "$ROOT"
find . -name 'TEST-*ImageVisibilityTest.xml' -not -path './node_modules/*' -exec cp {} "$EVIDENCE_DIR/" \; 2>/dev/null
if ls "$EVIDENCE_DIR"/TEST-*.xml >/dev/null 2>&1; then
  grep -ho '<testsuite [^>]*' "$EVIDENCE_DIR"/TEST-*.xml | head -1
  grep -ho '<testcase name="[^"]*"\|<failure message="[^"]*"' "$EVIDENCE_DIR"/TEST-*.xml
  grep -h -A3 '<failure' "$EVIDENCE_DIR"/TEST-*.xml | grep -E 'Exception|Error|at com.margelo' | head -20
else
  echo 'No test XML produced'
  grep -E 'error:|^e: |FAILED|What went wrong|BUILD|Exception' "$EVIDENCE_DIR/gradle.log" | head -40
fi
tail -n 8 "$EVIDENCE_DIR/gradle.log"
exit $status