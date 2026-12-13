set -e
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/usr/local/lib/android/sdk}}"
(yes | "$SDK/cmdline-tools/latest/bin/sdkmanager" "platforms;android-35" "build-tools;35.0.0" > /tmp/sdkmanager.log 2>&1) || true
echo "sdk.dir=$SDK" > functest/local.properties
D=functest/src/main/java/com/margelo/nitro/renderer
mkdir -p "$D"
cp packages/nitro-ui-renderer/android/src/main/java/com/margelo/nitro/renderer/NativeTextInputView.kt "$D/"
cp packages/nitro-ui-renderer/android/src/main/java/com/margelo/nitro/renderer/TextInputConnection.kt "$D/"
ok=0
for attempt in 1 2 3 4 5; do
  if timeout 900 bash apps/example/android/gradlew -p functest testDebugUnitTest --tests '*WarmupTest*' --console=plain > /tmp/warmup-$attempt.log 2>&1 < /dev/null; then ok=1; break; fi
  echo "warmup attempt $attempt failed"; grep -m3 -E "429|What went wrong|^e: " /tmp/warmup-$attempt.log | cut -c1-200 || true
  sleep $((attempt * 45))
done
if [ $ok -ne 1 ]; then tail -30 /tmp/warmup-$attempt.log | cut -c1-200; exit 1; fi
grep -m1 "WARMUP ok" /tmp/warmup-$attempt.log || true
echo warmed