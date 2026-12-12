set -e
F=kdm-fixture
R=packages/nitro-ui-renderer
SRC=$F/src/main/java/com/margelo/nitro/renderer
mkdir -p $SRC
cp $R/android/src/main/java/com/margelo/nitro/renderer/NitroScrollView.kt $SRC/
cp $R/android/src/main/java/com/margelo/nitro/renderer/GestureHost.kt $SRC/
cp $R/nitrogen/generated/android/kotlin/com/margelo/nitro/renderer/KeyboardDismissMode.kt $SRC/
{ printf 'package com.margelo.nitro.renderer\n\n'; awk '/^\/\*\* Hides the keyboard when the user starts dragging/{p=1} p' $R/android/src/main/java/com/margelo/nitro/renderer/KeyboardDismissal.kt; } > $SRC/DismissForDrag.kt
grep -q 'fun dismissKeyboardForDrag' $SRC/DismissForDrag.kt
SDK="${ANDROID_HOME:-$ANDROID_SDK_ROOT}"
echo "sdk.dir=$SDK" > $F/local.properties
bash scripts/android/setup-maven-mirror.sh
(yes | "$SDK/cmdline-tools/latest/bin/sdkmanager" 'platforms;android-35' > /dev/null 2>&1) || true
echo setup-ok