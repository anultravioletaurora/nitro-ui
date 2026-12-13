E="${EVIDENCE_DIR:-$PWD/evidence}"; mkdir -p "$E"; rm -f /tmp/snapshot-progress.txt
rc=0
for t in reportedScenario mutationPathsWithDecisionReadingText mutationPathsWithSecondWatcherReadingBeforeChange; do
  r=1
  for attempt in 1 2 3; do
    timeout 420 bash apps/example/android/gradlew -p functest testDebugUnitTest --tests "*TextSnapshotTest.$t" --console=plain > "$E/gradle-$t.log" 2>&1; r=$?
    if [ $r -ne 0 ] && grep -q "429" "$E/gradle-$t.log"; then echo "retry $t after 429"; sleep $((attempt*45)); continue; fi
    break
  done
  echo "== $t rc=$r"
  grep -E "SCENARIO|MUTATIONS|MISMATCH|STEP '|PASSED|FAILED|AssertionError|Exception|BUILD (SUCCESSFUL|FAILED)|^e: |What went wrong" "$E/gradle-$t.log" | head -25
  if [ $r -ne 0 ]; then rc=1; echo "-- log tail"; tail -15 "$E/gradle-$t.log"; echo "-- progress tail"; tail -5 /tmp/snapshot-progress.txt 2>/dev/null; fi
done
cp /tmp/snapshot-progress.txt "$E/" 2>/dev/null || true
mkdir -p "$E/test-results"; cp -r functest/build/test-results/testDebugUnitTest/. "$E/test-results/" 2>/dev/null || true
echo "exit=$rc"
exit $rc