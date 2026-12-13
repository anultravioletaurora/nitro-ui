#!/usr/bin/env bash
set -euo pipefail
ROOT=$(pwd)
B="$ROOT/bench/multipart"
KV=2.1.20
KDIR=/tmp/kotlinc-dist-$KV
if [ ! -x "$KDIR/kotlinc/bin/kotlinc" ]; then
  rm -rf "$KDIR"; mkdir -p "$KDIR"
  curl -fsSL -o "$KDIR/kc.zip" "https://github.com/JetBrains/kotlin/releases/download/v$KV/kotlin-compiler-$KV.zip"
  (cd "$KDIR" && (unzip -q kc.zip || jar xf kc.zip))
  chmod +x "$KDIR/kotlinc/bin/"*
fi
echo "$KDIR/kotlinc" > "$B/.khome"
for v in base head; do
  rm -rf "$B/out/$v"; mkdir -p "$B/out/$v"
  "$KDIR/kotlinc/bin/kotlinc" -nowarn "$B/stubs/ContentResolver.kt" "$B/stubs/Uri.kt" "$B/stubs/FormDataPart.kt" "$B/Harness.kt" "$B/$v/MultipartBody.kt" -d "$B/out/$v"
done
echo "compiled base and head"
