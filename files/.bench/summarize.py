import json, statistics, sys
from pathlib import Path
run = Path(sys.argv[1])
session = json.loads((run / "session.json").read_text())
results = json.loads((run / "results.json").read_text())
ids = {arm: session["arms"][arm].get("frameworkId") for arm in ("baseline", "candidate")}
print("Framework IDs:", ids)
if ids["baseline"] == ids["candidate"]:
    sys.exit("ERROR: both arms report the same compiled framework; the baseline rebuild did not pick up the reverted sources")
rows = [json.loads(line) for line in (run / "raw.jsonl").read_text().splitlines() if line.strip()]
for workload in ("list-edit", "list-equivalent-update", "list-rebind"):
    print(f"\n== {workload} (measured launches only) ==")
    for arm in ("baseline", "candidate"):
        cpu, elapsed = [], []
        for row in rows:
            if row["phase"] != "measurement" or row["variant"] != arm:
                continue
            for w in row["report"]["windows"]:
                if w["name"] == workload:
                    cpu.append(w["threadCpuMs"]); elapsed.append(w["elapsedMs"])
        print(f"{arm:9s} n={len(cpu)} threadCpu median={statistics.median(cpu):.3f} ms min={min(cpu):.3f} max={max(cpu):.3f} | elapsed median={statistics.median(elapsed):.3f} ms")
    m = results["looks"][-1]["metrics"].get(f"{workload}.threadCpuNs")
    if m:
        print(f"paired change (candidate vs baseline) {m['changePct']:+.2f}% interval {m['intervalPct']} at {results['looks'][-1]['pairs']} pairs")
print("\nSession:", json.dumps({k: session[k] for k in ("mode", "pairs", "completedPairs", "warmupPairs", "simulator", "host", "status")}, indent=1))
