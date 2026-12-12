import json, statistics, sys
rows = [json.loads(l) for l in open(sys.argv[1])]
rows = [r for r in rows if r["phase"] == "measurement"]
per = {}
for r in rows:
    for w in r["report"]["windows"]:
        per.setdefault((r["variant"], r["pair"]), {})[w["name"]] = w["threadCpuMs"]
pairs = sorted({p for (_, p) in per})
names = list(per[("baseline", pairs[0])])
print(f"Measured pairs: {len(pairs)}")
print("| Workload | baseline median CPU ms | candidate median CPU ms | median paired change |")
print("|---|---:|---:|---:|")
for n in names:
    b = [per[("baseline", p)][n] for p in pairs]
    c = [per[("candidate", p)][n] for p in pairs]
    ratios = [cc / bb - 1 for bb, cc in zip(b, c) if bb > 0]
    print(f"| {n} | {statistics.median(b):.2f} | {statistics.median(c):.2f} | {100 * statistics.median(ratios):+.1f}% |")
b = [per[("baseline", p)]["image-sizes"] for p in pairs]
c = [per[("candidate", p)]["image-sizes"] for p in pairs]
print("image-sizes baseline CPU ms samples:", ", ".join(f"{x:.1f}" for x in b))
print("image-sizes candidate CPU ms samples:", ", ".join(f"{x:.1f}" for x in c))
