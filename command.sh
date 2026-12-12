set +e
ED="${EVIDENCE_DIR:-/tmp/evidence}"
mkdir -p "$ED"
bash apps/example/android/gradlew -p "$PWD/kd-fixture" testDebugUnitTest --console=plain --continue > "$ED/gradle.log" 2>&1
status=$?
echo "gradle exit=$status"
cp -r kd-fixture/build/test-results "$ED/" 2>/dev/null
grep -E '^e: |BUILD|What went wrong|> ' "$ED/gradle.log" | head -15
echo "--- per-test results ---"
found=0
for f in kd-fixture/build/test-results/testDebugUnitTest/*.xml; do
  [ -f "$f" ] || continue
  found=1
  grep -oE '<testsuite [^>]*' "$f" | grep -oE '(tests|failures|errors)="[0-9]+"' | tr '\n' ' '; echo
  grep -oE '<testcase name="[^"]*"|<failure message="[^"]*"' "$f" | sed -E 's/&lt;/</g; s/&gt;/>/g'
done
if [ $found = 0 ]; then echo "no test XML; gradle log tail:"; tail -40 "$ED/gradle.log"; fi
exit $status