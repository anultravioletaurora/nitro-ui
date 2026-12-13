set -euo pipefail
W=/tmp/nui-bench
CP=$(cat "$W/cp.txt")
echo "Head source check (fast path present in checkout):"
grep -n "needsDiff" packages/nitro-ui-renderer/android/src/main/java/com/margelo/nitro/renderer/HybridListView.kt || echo "needsDiff not found in checkout"
for seed in 1 2; do
  java -Xms512m -Xmx512m -cp "$W/out:$CP" ListDiffBench 40 "$seed"
done
echo "=== Environment ==="
echo "Workload: Java port of HybridListView.applySnapshotUpdate base vs head, real AndroidX DiffUtil (recyclerview 1.4.0), recording ListUpdateCallback, no rendering/RecyclerView; interleaved in-process pairs after 2 s warmup per workload; two separate JVM launches."
java -version 2>&1
uname -a
nproc
lscpu | grep -E 'Model name|^CPU\(s\)' || true
(git rev-parse HEAD 2>/dev/null || echo 'no git metadata')