set -e
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/usr/local/lib/android/sdk}}"
(yes | "$SDK/cmdline-tools/latest/bin/sdkmanager" "platforms;android-35" "build-tools;35.0.0" > /tmp/sdkmanager.log 2>&1) || true
echo "sdk.dir=$SDK" > functest/local.properties
D=functest/src/main/java/com/margelo/nitro/renderer
mkdir -p "$D"
cp packages/nitro-ui-renderer/android/src/main/java/com/margelo/nitro/renderer/NativeTextInputView.kt "$D/"
cp packages/nitro-ui-renderer/android/src/main/java/com/margelo/nitro/renderer/TextInputConnection.kt "$D/"
ls "$D"
# warm up compile so test runs are shorter
timeout 900 bash apps/example/android/gradlew -p functest compileDebugUnitTestKotlin --console=plain > /tmp/compile.log 2>&1 || { tail -30 /tmp/compile.log; exit 1; }
echo compiled