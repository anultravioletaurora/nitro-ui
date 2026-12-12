set -e
F=kdm-fixture
R=packages/nitro-ui-renderer
SRC=$F/src/main/java/com/margelo/nitro/renderer
GEN=$R/nitrogen/generated/android/kotlin/com/margelo/nitro/renderer/KeyboardDismissMode.kt
if [ ! -f "$GEN" ]; then echo 'feature-absent' > $F/NOT_APPLICABLE; echo 'setup-ok (base: KeyboardDismissMode not present)'; exit 0; fi
mkdir -p $SRC
cp $R/android/src/main/java/com/margelo/nitro/renderer/NitroScrollView.kt $SRC/
cp $R/android/src/main/java/com/margelo/nitro/renderer/GestureHost.kt $SRC/
cp "$GEN" $SRC/
{ printf 'package com.margelo.nitro.renderer\n\n'; awk '/^\/\*\* Hides the keyboard when the user starts dragging/{p=1} p' $R/android/src/main/java/com/margelo/nitro/renderer/KeyboardDismissal.kt; } > $SRC/DismissForDrag.kt
grep -q 'fun dismissKeyboardForDrag' $SRC/DismissForDrag.kt
SDK="${ANDROID_HOME:-$ANDROID_SDK_ROOT}"
echo "sdk.dir=$SDK" > $F/local.properties
bash scripts/android/setup-maven-mirror.sh
SM="$SDK/cmdline-tools/latest/bin/sdkmanager"; [ -x "$SM" ] || SM=$(ls "$SDK"/cmdline-tools/*/bin/sdkmanager 2>/dev/null | head -1)
(yes | "$SM" 'platforms;android-35' > /dev/null 2>&1) || true
ls "$SDK/platforms" | tr '\n' ' '; echo
echo setup-ok