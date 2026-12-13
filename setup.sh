set -euo pipefail
W=/tmp/nui-bench
rm -rf "$W"; mkdir -p "$W/deps" "$W/out"
curl -fsSL --retry 3 -o "$W/deps/recyclerview-1.4.0.aar" https://dl.google.com/android/maven2/androidx/recyclerview/recyclerview/1.4.0/recyclerview-1.4.0.aar
(cd "$W/deps" && unzip -o -q recyclerview-1.4.0.aar classes.jar && mv classes.jar recyclerview-1.4.0.jar)
curl -fsSL --retry 3 -o "$W/deps/kotlin-stdlib.jar" https://repo1.maven.org/maven2/org/jetbrains/kotlin/kotlin-stdlib/1.9.24/kotlin-stdlib-1.9.24.jar
SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/nonexistent}}"
AJ=$(ls -1 "$SDK"/platforms/android-*/android.jar 2>/dev/null | sort -V | tail -n1 || true)
CP="$W/deps/recyclerview-1.4.0.jar:$W/deps/kotlin-stdlib.jar${AJ:+:$AJ}"
echo "$CP" > "$W/cp.txt"
echo "classpath: $CP"
javac -nowarn -d "$W/out" -cp "$CP" perf-experiment/ListDiffBench.java
ls "$W/out"