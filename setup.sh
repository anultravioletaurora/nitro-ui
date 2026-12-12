set -e
mkdir -p kd-fixture/src/main/java/com/margelo/nitro/renderer
SRC=packages/nitro-ui-renderer/android/src/main/java/com/margelo/nitro/renderer
cp $SRC/NitroScrollView.kt $SRC/GestureHost.kt kd-fixture/src/main/java/com/margelo/nitro/renderer/
SDK="${ANDROID_HOME:-$ANDROID_SDK_ROOT}"
echo "sdk.dir=$SDK" > kd-fixture/local.properties
ls "$SDK/platforms" 2>&1 | head -5
bash apps/example/android/gradlew -p "$PWD/kd-fixture" --version | head -3