E="${EVIDENCE_DIR:-$PWD/.review-evidence}"; mkdir -p "$E"; E=$(cd "$E" && pwd)
cd apps/example/android
./gradlew :runtime:testDebugUnitTest --tests 'com.margelo.nitro.renderer.TextInputSnapshotTest' --console=plain > "$E/gradle.log" 2>&1; status=$?
cd ../../..
find . -name 'TEST-com.margelo.nitro.renderer.TextInputSnapshotTest.xml' -not -path './node_modules/*' -exec cp {} "$E/" \; 2>/dev/null
x="$E/TEST-com.margelo.nitro.renderer.TextInputSnapshotTest.xml"
if [ -f "$x" ]; then grep -o '<testsuite [^>]*>' "$x" | head -c 400; echo; grep -o '<testcase name="[^"]*"' "$x"; grep -A3 '<failure' "$x" | head -n 60; else grep -E 'error:|e: |FAILED|BUILD' "$E/gradle.log" | head -n 40; fi
tail -n 5 "$E/gradle.log"
exit $status