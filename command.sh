set +e
mkdir -p "$EVIDENCE_DIR"
status=0
for attempt in 1 2 3; do
  status=0
  (cd apps/example/android && ./gradlew :runtime:testDebugUnitTest --tests 'com.margelo.nitro.renderer.TextInputFocusTest' --console=plain) > "$EVIDENCE_DIR/gradle-$attempt.log" 2>&1 || status=$?
  echo "attempt $attempt gradle exit: $status"
  if ls apps/example/android/../../../packages/nitro-ui-runtime/android/build/test-results/testDebugUnitTest/*TextInputFocusTest*.xml >/dev/null 2>&1 || [ -n "$(find . -path '*test-results/testDebugUnitTest/*TextInputFocusTest*.xml' 2>/dev/null)" ]; then break; fi
  if ! grep -q 'status code 429\|Could not GET\|Could not download' "$EVIDENCE_DIR/gradle-$attempt.log"; then break; fi
  sleep 30
done
find . -path '*test-results/testDebugUnitTest/*TextInputFocusTest*.xml' -exec cp {} "$EVIDENCE_DIR/" \; 2>/dev/null
found=0
for f in "$EVIDENCE_DIR"/*TextInputFocusTest*.xml; do
  [ -f "$f" ] || continue
  found=1
  grep -o '<testsuite [^>]*>' "$f" | head -1
  grep -oE '<testcase name="[^"]+"' "$f"
  grep -A1 '<failure' "$f" | cut -c1-300
done
if [ "$found" = 0 ]; then
  echo 'no test XML; gradle errors:'
  grep -hnE '^e: |error:|FAILED|What went wrong|status code' "$EVIDENCE_DIR"/gradle-*.log | head -n 30
fi
exit $status