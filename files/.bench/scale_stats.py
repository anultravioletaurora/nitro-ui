import json
import statistics
import sys

# Summarize the 'scale' workload window (64 views x 64 setScale calls) from paired.py raw.jsonl.
rows = [json.loads(line) for line in open(sys.argv[1])]
rows = [r for r in rows if r["phase"] == "measurement"]
by = {"baseline": {}, "candidate": {}}
for r in rows:
    for w in r["report"]["windows"]:
        by[r["variant"]].setdefault(w["name"], []).append((r["pair"], w["threadCpuMs"], w["elapsedMs"]))
print("Measured launches per arm:", {k: len(v.get("scale", [])) for k, v in by.items()})
for name in sorted(by["baseline"]):
    b = by["baseline"][name]
    c = by["candidate"].get(name, [])
    if not c:
        continue
    bc = statistics.median(x[1] for x in b)
    cc = statistics.median(x[1] for x in c)
    be = statistics.median(x[2] for x in b)
    ce = statistics.median(x[2] for x in c)
    cmap = {p: cpu for p, cpu, _ in c}
    ratios = [cmap[p] / cpu for p, cpu, _ in b if p in cmap and cpu > 0]
    pr = statistics.median(ratios) if ratios else float("nan")
    print(f"{name:24s} n={len(b)}/{len(c)} cpu median base={bc:.3f} ms head={cc:.3f} ms change={100*(cc/bc-1):+.1f}% "
          f"(median paired ratio {pr:.3f}) | elapsed median base={be:.3f} ms head={ce:.3f} ms")
b = sorted(x[1] for x in by["baseline"]["scale"])
c = sorted(x[1] for x in by["candidate"]["scale"])
print("scale threadCpuMs baseline samples:", [round(x, 3) for x in b])
print("scale threadCpuMs candidate samples:", [round(x, 3) for x in c])
