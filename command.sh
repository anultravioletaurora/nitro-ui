set +e +o pipefail
E="${EVIDENCE_DIR:-$PWD/.review-evidence}"; mkdir -p "$E"; E=$(cd "$E" && pwd)
cd apps/example/android
status=0
./gradlew :runtime:testDebugUnitTest --tests 'com.margelo.nitro.renderer.TextInputSnapshotTest' --console=plain > "$E/gradle.log" 2>&1 || status=$?
cd ../../..
echo "gradle exit: $status"
find . -name 'TEST-com.margelo.nitro.renderer.TextInputSnapshotTest.xml' -not -path './node_modules/*' -exec cp {} "$E/" \; 2>/dev/null || true
x="$E/TEST-com.margelo.nitro.renderer.TextInputSnapshotTest.xml"
if [ -f "$x" ]; then
  grep -o '<testsuite [^>]*>' "$x" | head -c 400 || true; echo
  grep -o '<testcase name="[^"]*"' "$x" || true
  grep -A4 '<failure' "$x" | head -n 60 || true
else
  echo 'no JUnit XML'
  grep -nE '^e: |error:|FAILED|What went wrong|BUILD|Exception' "$E/gradle.log" | head -n 40 || true
fi
tail -n 8 "$E/gradle.log" || true
exit $status