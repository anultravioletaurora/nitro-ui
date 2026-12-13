#!/usr/bin/env bash
E=${EVIDENCE_DIR:-/tmp/evidence}
mkdir -p "$E"
T=com.margelo.nitro.renderer.ImageVisibilityProbeTest
REPO=$(pwd)
if [ -d "$HOME/robo-repo" ]; then echo "=== local Robolectric SDK repo present"; else echo "=== local Robolectric SDK repo MISSING (pre-fetch failed)"; fi
gradle_retry() {
  local log=$1; shift
  local s=1
  for attempt in 1 2 3; do
    (cd apps/example/android && ./gradlew "$@" --console=plain > "$log" 2>&1)
    s=$?
    if [ $s -ne 0 ] && grep -q -e '429' -e 'Could not resolve' -e 'Could not download' "$log"; then
      echo "(dependency resolution failed, attempt $attempt; retrying)"; grep -m3 -E 'Could not (download|resolve|GET)' "$log"; sleep $((attempt * 45)); continue
    fi
    break
  done
  return $s
}
summarize() {
  local x
  x=$(find "$REPO" -name "TEST-$T.xml" -not -path '*/node_modules/*' 2>/dev/null | head -1)
  if [ -n "$x" ]; then
    cp "$x" "$E/$1.xml"
    grep -oE '<testsuite [^>]*>' "$x" | grep -oE '(tests|failures|errors|skipped)="[0-9]+"' | tr '\n' ' '; echo
    grep -oE '<testcase name="[^"]*"|<failure message="[^"]{0,500}' "$x"
  else
    echo "no XML found; gradle tail:"; grep -E 'error:|e: |FAILURE|What went wrong' -A3 "$E/gradle-$1.log" | head -40
  fi
}
gradle_retry "$E/gradle-probe.log" :runtime:testDebugUnitTest --tests "$T"
s1=$?
echo "=== probe: gradle exit=$s1"
summarize probe
f=packages/nitro-ui-renderer/android/src/main/java/com/margelo/nitro/renderer/VisibleImageView.kt
if grep -q 'if (onVisibility == null) return' "$f"; then
  find "$REPO" -name "TEST-$T.xml" -not -path '*/node_modules/*' -delete 2>/dev/null
  sed -i '/if (onVisibility == null) return/d' "$f"
  gradle_retry "$E/gradle-mutant.log" :runtime:testDebugUnitTest --tests "$T.aLateGlobalLayoutCallbackDoesNotHideTheNextLoadersVisibility"
  s2=$?
  echo "=== mutant (late-callback guard removed): gradle exit=$s2"
  summarize mutant
  git checkout -- "$f"
else
  echo "=== guard absent in this revision; mutation skipped"
fi
exit $s1
