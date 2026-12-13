import json
import math
import statistics
import sys

rows = [json.loads(line) for line in open(sys.argv[1]) if line.strip()]
rows = [r for r in rows if r["phase"] == "measurement"]

def windows(report):
    return report["windows"] + [i["window"] for i in report["interactions"]]

names = [w["name"] for w in windows(rows[0]["report"])]
focus = ["list-edit", "list-equivalent-update", "list-rebind", "mount", "update"]
print("\n=== Per-workload main-thread CPU (measurement launches only) ===")
for name in focus + [n for n in names if n not in focus]:
    if name not in names:
        continue
    per = {}
    for arm in ("baseline", "candidate"):
        cpu = [w["threadCpuMs"] for r in rows if r["variant"] == arm for w in windows(r["report"]) if w["name"] == name]
        wall = [w["elapsedMs"] for r in rows if r["variant"] == arm for w in windows(r["report"]) if w["name"] == name]
        per[arm] = (cpu, wall)
    pairs = {}
    for r in rows:
        for w in windows(r["report"]):
            if w["name"] == name:
                pairs.setdefault(r["pair"], {})[r["variant"]] = w["threadCpuMs"]
    ratios = [p["candidate"] / p["baseline"] for p in pairs.values() if "candidate" in p and "baseline" in p and p["baseline"] > 0]
    b, c = per["baseline"][0], per["candidate"][0]
    change = (statistics.median(ratios) - 1) * 100 if ratios else float("nan")
    marker = "  <== PR claim workload" if name == "list-edit" else ""
    print(f"{name}: n={len(b)}/{len(c)} launches | baseline CPU median {statistics.median(b):.3f} ms (min {min(b):.3f}, max {max(b):.3f}) | "
          f"candidate CPU median {statistics.median(c):.3f} ms (min {min(c):.3f}, max {max(c):.3f}) | "
          f"median paired ratio change {change:+.1f}% | wall median {statistics.median(per['baseline'][1]):.1f} ms vs {statistics.median(per['candidate'][1]):.1f} ms{marker}")
