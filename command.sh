ED="${EVIDENCE_DIR:-/tmp/evidence}"
mkdir -p "$ED"
bash apps/example/android/gradlew -p "$PWD/kd-fixture" testDebugUnitTest --console=plain --continue > "$ED/gradle.log" 2>&1
status=$?
cp -r kd-fixture/build/test-results "$ED/" 2>/dev/null || true
grep -E '^e: |BUILD' "$ED/gradle.log" | head -10
echo "--- per-test results ---"
for f in kd-fixture/build/test-results/testDebugUnitTest/*.xml; do
  [ -f "$f" ] || continue
  grep -oE '<testsuite [^>]*tests="[0-9]+"[^>]*failures="[0-9]+"' "$f" | grep -oE '(tests|failures|errors)="[0-9]+"' | tr '\n' ' '; echo
  grep -oE '<testcase name="[^"]*"|<failure message="[^"]*"' "$f" | sed -E 's/&lt;/</g; s/&gt;/>/g'
done
exit $status