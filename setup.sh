set -e
mkdir -p kd-fixture/src/main/java/com/margelo/nitro/renderer
SRC=packages/nitro-ui-renderer/android/src/main/java/com/margelo/nitro/renderer
cp $SRC/NitroScrollView.kt $SRC/GestureHost.kt kd-fixture/src/main/java/com/margelo/nitro/renderer/
echo "sdk.dir=${ANDROID_HOME:-$ANDROID_SDK_ROOT}" > kd-fixture/local.properties
cat kd-fixture/local.properties
bash apps/example/android/gradlew -p "$PWD/kd-fixture" --version | head -5