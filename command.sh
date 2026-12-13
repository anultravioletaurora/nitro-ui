EV="${EVIDENCE_DIR:-$PWD/.review-evidence}"; mkdir -p "$EV"; REPO="$PWD"; status=0
(cd apps/example/android && ./gradlew :runtime:testDebugUnitTest --tests 'com.margelo.nitro.renderer.TextInputKeyboardTypeTest' --console=plain > "$EV/gradle.log" 2>&1) || status=$?
find "$REPO" -path '*test-results/testDebugUnitTest/*TextInputKeyboardTypeTest*.xml' -exec cp {} "$EV/" \; || true
for f in "$EV"/*.xml; do if [ -f "$f" ]; then grep -o '<testsuite [^>]*>' "$f" || true; grep -oE '<testcase name="[^"]*"|<failure message="[^"]{0,300}' "$f" || true; fi; done
echo '--- gradle'
grep -E '^e: |error:|FAILED|BUILD|What went wrong|tests completed' "$EV/gradle.log" | head -40 || true
if [ "$status" -ne 0 ]; then echo '--- gradle tail'; tail -30 "$EV/gradle.log" || true; fi
echo "exit=$status"; exit $status