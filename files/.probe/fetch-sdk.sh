#!/usr/bin/env bash
set -uo pipefail
V=14-robolectric-10818077-i7
P=org/robolectric/android-all-instrumented/$V
D=$HOME/robo-repo/$P
mkdir -p "$D"
for f in android-all-instrumented-$V.pom android-all-instrumented-$V.jar; do
  ok=0
  for host in https://repo1.maven.org/maven2 https://maven-central.storage-download.googleapis.com/maven2 https://repo.maven.apache.org/maven2; do
    for attempt in 1 2 3; do
      curl -fsSL --retry 3 --retry-delay 10 --connect-timeout 30 --max-time 900 -o "$D/$f.sha1" "$host/$P/$f.sha1" || { sleep 15; continue; }
      curl -fsSL --retry 3 --retry-delay 10 --connect-timeout 30 --max-time 1800 -o "$D/$f" "$host/$P/$f" || { sleep 15; continue; }
      want=$(head -c 40 "$D/$f.sha1")
      got=$(sha1sum "$D/$f" | cut -c1-40)
      if [ "$want" = "$got" ]; then ok=1; break; fi
      echo "sha1 mismatch for $f from $host (attempt $attempt)"; sleep 15
    done
    [ $ok = 1 ] && break
  done
  if [ $ok != 1 ]; then echo "FAILED to fetch $f"; rm -rf "$HOME/robo-repo"; exit 0; fi
  echo "fetched $f ($(stat -c %s "$D/$f") bytes)"
done
