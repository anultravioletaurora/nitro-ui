cd apps/example/android
set +e
./gradlew :runtime:testDebugUnitTest --tests 'com.margelo.nitro.renderer.ScrollViewTest' --console=plain --stacktrace > "$EVIDENCE_DIR/gradle.log" 2>&1
code=$?
set -e
cd ../../..
find . -name 'TEST-com.margelo.nitro.renderer.ScrollViewTest.xml' -not -path './.review-evidence/*' -exec cp {} "$EVIDENCE_DIR/" \; || true
for f in "$EVIDENCE_DIR"/TEST-*.xml; do
  [ -f "$f" ] || { echo 'no test XML found'; continue; }
  grep -o '<testsuite [^>]*>' "$f" | head -c 400; echo
  grep -oE '<testcase name="[^"]*"|<failure message="[^"]{0,160}' "$f" || true
done
echo '--- gradle tail ---'
grep -E 'FAILED|PASSED|BUILD|tests completed|error:|e: ' "$EVIDENCE_DIR/gradle.log" | tail -n 30 || true
echo "gradle exit $code"
exit $code