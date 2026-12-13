set +e +o pipefail
mkdir -p "$EVIDENCE_DIR"
ROOT=$(pwd)
cd apps/example/android
status=1
for attempt in 1 2 3 4; do
  ./gradlew :runtime:testDebugUnitTest --tests 'com.margelo.nitro.renderer.ImageVisibilityTest' --console=plain > "$EVIDENCE_DIR/gradle-$attempt.log" 2>&1
  status=$?
  cp "$EVIDENCE_DIR/gradle-$attempt.log" "$EVIDENCE_DIR/gradle.log"
  if [ $status -ne 0 ] && grep -q 'status code 429' "$EVIDENCE_DIR/gradle.log"; then
    echo "attempt $attempt hit HTTP 429, retrying"
    sleep $((attempt * 45))
    continue
  fi
  break
done
echo "gradle exit: $status"
cd "$ROOT"
find . -name 'TEST-*ImageVisibilityTest.xml' -not -path './node_modules/*' -exec cp {} "$EVIDENCE_DIR/" \; 2>/dev/null
if ls "$EVIDENCE_DIR"/TEST-*.xml >/dev/null 2>&1; then
  grep -ho '<testsuite [^>]*' "$EVIDENCE_DIR"/TEST-*.xml | head -1
  grep -ho '<testcase name="[^"]*"\|<failure message="[^"]*"' "$EVIDENCE_DIR"/TEST-*.xml
  grep -h 'diag ' "$EVIDENCE_DIR"/TEST-*.xml | head -2
else
  echo 'No test XML produced'
  grep -E '^e: |error:' "$EVIDENCE_DIR/gradle.log" | head -20
  grep -A20 'What went wrong' "$EVIDENCE_DIR/gradle.log" | head -45
fi
exit $status