#!/usr/bin/env bash
E=${EVIDENCE_DIR:-/tmp/evidence}
mkdir -p "$E"
T=com.margelo.nitro.renderer.ImageVisibilityProbeTest
REPO=$(pwd)
summarize() {
  local x
  x=$(find "$REPO" -name "TEST-$T.xml" -not -path '*/node_modules/*' 2>/dev/null | head -1)
  if [ -n "$x" ]; then
    cp "$x" "$E/$1.xml"
    grep -oE '<testsuite [^>]*>' "$x" | grep -oE '(tests|failures|errors|skipped)="[0-9]+"' | tr '\n' ' '; echo
    grep -oE '<testcase name="[^"]*"|<failure message="[^"]{0,300}' "$x"
  else
    echo "no XML found; gradle tail:"; tail -40 "$E/gradle-$1.log"
  fi
}
(cd apps/example/android && ./gradlew :runtime:testDebugUnitTest --tests "$T" --console=plain > "$E/gradle-probe.log" 2>&1)
s1=$?
echo "=== probe: gradle exit=$s1"
summarize probe
f=packages/nitro-ui-renderer/android/src/main/java/com/margelo/nitro/renderer/VisibleImageView.kt
if grep -q 'if (onVisibility == null) return' "$f"; then
  find "$REPO" -name "TEST-$T.xml" -not -path '*/node_modules/*' -delete 2>/dev/null
  sed -i '/if (onVisibility == null) return/d' "$f"
  (cd apps/example/android && ./gradlew :runtime:testDebugUnitTest --tests "$T.aLateGlobalLayoutCallbackDoesNotHideTheNextLoadersVisibility" --console=plain > "$E/gradle-mutant.log" 2>&1)
  s2=$?
  echo "=== mutant (late-callback guard removed): gradle exit=$s2"
  summarize mutant
  git checkout -- "$f"
else
  echo "=== guard absent in this revision; mutation skipped"
fi
exit $s1
