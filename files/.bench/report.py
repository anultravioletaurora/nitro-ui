import json, statistics, sys

rows = [json.loads(line) for line in open(sys.argv[1])]
rows = [r for r in rows if r["phase"] == "measurement"]
for arm in ("baseline", "candidate"):
    rs = [r["report"] for r in rows if r["variant"] == arm]
    proc = [r["resizeCpuMs"] for r in rs]
    thread = [w["threadCpuMs"] for r in rs for w in r["windows"] if w["name"] == "image-resize"]
    elapsed = [w["elapsedMs"] for r in rs for w in r["windows"] if w["name"] == "image-resize"]
    print(f"{arm}: n={len(proc)} launches")
    print(f"  image-resize process CPU ms: median {statistics.median(proc):.3f}, min {min(proc):.3f}, max {max(proc):.3f}")
    print(f"  image-resize main-thread CPU ms: median {statistics.median(thread):.3f}, min {min(thread):.3f}, max {max(thread):.3f}")
    print(f"  image-resize elapsed ms: median {statistics.median(elapsed):.3f}")
pairs = {}
for r in rows:
    pairs.setdefault(r["pair"], {})[r["variant"]] = r["report"]["resizeCpuMs"]
ratios = [p["candidate"] / p["baseline"] for p in pairs.values() if len(p) == 2 and p["baseline"] > 0]
print(f"Paired process-CPU ratio candidate/baseline: n={len(ratios)} pairs, median {statistics.median(ratios):.4f} ({100 * (statistics.median(ratios) - 1):+.2f}%)")
