import json, statistics, sys
rows = [json.loads(line) for line in open(sys.argv[1])]
measured = [r for r in rows if r["phase"] == "measurement"]
for workload in ["memoized-rerender", "mount", "update", "text-update-label", "text-update-core-text", "list-equivalent-update"]:
    per = {}
    for r in measured:
        for w in r["report"]["windows"]:
            if w["name"] == workload:
                per.setdefault(r["variant"], {})[r["pair"]] = w["threadCpuMs"]
    b, c = per.get("baseline", {}), per.get("candidate", {})
    pairs = sorted(set(b) & set(c))
    if not pairs:
        continue
    ratios = [c[p] / b[p] - 1 for p in pairs]
    print(f"{workload}: n={len(pairs)} pairs, main-thread CPU median baseline {statistics.median(b.values()):.2f} ms (min {min(b.values()):.2f}, max {max(b.values()):.2f}), candidate {statistics.median(c.values()):.2f} ms (min {min(c.values()):.2f}, max {max(c.values()):.2f}), median paired change {100*statistics.median(ratios):+.2f}%")
loads = [r["hostLoad1m"] for r in measured]
print(f"host load 1m: min {min(loads):.1f} median {statistics.median(loads):.1f} max {max(loads):.1f}")
