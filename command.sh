set +e
mkdir -p "$EVIDENCE_DIR"
echo "start"
status=0
(cd apps/example/android && ./gradlew :runtime:testDebugUnitTest --tests 'com.margelo.nitro.renderer.TextInputFocusTest' --console=plain) > "$EVIDENCE_DIR/gradle.log" 2>&1 || status=$?
echo "gradle exit: $status"
find . -path '*test-results/testDebugUnitTest/*TextInputFocusTest*.xml' -exec cp {} "$EVIDENCE_DIR/" \; 2>/dev/null
found=0
for f in "$EVIDENCE_DIR"/*TextInputFocusTest*.xml; do
  [ -f "$f" ] || continue
  found=1
  grep -o '<testsuite [^>]*>' "$f" | head -1
  grep -oE '<testcase name="[^"]+"|<failure message="[^"]{0,240}' "$f"
done
if [ "$found" = 0 ]; then
  echo 'no test XML; gradle errors:'
  grep -nE '^e: |error:|FAILED|What went wrong|Exception' "$EVIDENCE_DIR/gradle.log" | head -n 40
  tail -n 30 "$EVIDENCE_DIR/gradle.log"
fi
exit $status