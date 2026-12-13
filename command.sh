E="${EVIDENCE_DIR:-$PWD/evidence}"; mkdir -p "$E"; rm -f /tmp/snapshot-progress.txt
t=mutationPathsWithSecondWatcherReadingBeforeChange
( sleep 80; for p in $(jps -l 2>/dev/null | awk '/GradleWorkerMain|worker/ {print $1}'); do jstack "$p" > "$E/jstack-$p.txt" 2>&1; done ) &
JS=$!
r=1
for attempt in 1 2 3; do
  timeout 130 bash apps/example/android/gradlew -p functest testDebugUnitTest --tests "*TextSnapshotTest.$t" --console=plain > "$E/gradle-$t.log" 2>&1; r=$?
  if [ $r -ne 0 ] && grep -q " 429" "$E/gradle-$t.log"; then echo "retry after 429"; sleep $((attempt*30)); continue; fi
  break
done
kill $JS 2>/dev/null
echo "== $t rc=$r"
grep -E "SECONDWATCHER|MISMATCH|STEP '|WATCHDOG round|PASSED|FAILED|AssertionError|Exception|BUILD (SUCCESSFUL|FAILED)|^e: |What went wrong" "$E/gradle-$t.log" | head -30
if [ $r -ne 0 ]; then
  echo "-- log tail"; tail -12 "$E/gradle-$t.log" | cut -c1-200
  echo "-- progress tail"; tail -8 /tmp/snapshot-progress.txt 2>/dev/null | cut -c1-200
  echo "-- watchdog/jstack frames"; grep -h -m12 -E "WATCHDOG   at (com.margelo|android.widget|android.text)" /tmp/snapshot-progress.txt 2>/dev/null | cut -c1-160
  for f in "$E"/jstack-*.txt; do [ -f "$f" ] && grep -m10 -E "margelo|android.widget.TextView|SpannableStringBuilder" "$f" | cut -c1-160; done
fi
cp /tmp/snapshot-progress.txt "$E/" 2>/dev/null || true
mkdir -p "$E/test-results"; cp -r functest/build/test-results/testDebugUnitTest/. "$E/test-results/" 2>/dev/null || true
bash apps/example/android/gradlew --stop > /dev/null 2>&1 || true
echo "exit=$r"
exit $r