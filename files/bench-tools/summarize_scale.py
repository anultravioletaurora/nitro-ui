import json
import math
import statistics
import sys
from pathlib import Path

run = Path(sys.argv[1])
rows = [json.loads(line) for line in (run / "raw.jsonl").read_text().splitlines() if line.strip()]
measured = [r for r in rows if r["phase"] == "measurement"]

def cpu(row, name):
    for window in row["report"]["windows"]:
        if window["name"] == name:
            return window["threadCpuMs"], window["elapsedMs"]
    raise KeyError(name)

print("\n=== Scale workload (64 views x 64 setScale calls), main-thread CPU ===")
by_pair = {}
for arm in ("baseline", "candidate"):
    values = [cpu(r, "scale")[0] for r in measured if r["variant"] == arm]
    walls = [cpu(r, "scale")[1] for r in measured if r["variant"] == arm]
    print(f"{arm:9s}: n={len(values)} launches  CPU median={statistics.median(values):.3f} ms  min={min(values):.3f}  max={max(values):.3f}  wall median={statistics.median(walls):.3f} ms")
    print(f"           all CPU ms: {[round(v, 3) for v in values]}")
for r in measured:
    by_pair.setdefault(r["pair"], {})[r["variant"]] = cpu(r, "scale")[0]
ratios = [p["candidate"] / p["baseline"] for p in by_pair.values() if "candidate" in p and "baseline" in p]
print(f"Pairs: {len(ratios)}; per-pair change in CPU (candidate vs baseline): median {(statistics.median(ratios) - 1) * 100:+.1f}%, "
      f"geometric mean {(math.exp(statistics.mean(math.log(x) for x in ratios)) - 1) * 100:+.1f}%, range {(min(ratios) - 1) * 100:+.1f}% to {(max(ratios) - 1) * 100:+.1f}%")

print("\n=== Other workloads, median main-thread CPU ms (baseline -> candidate) ===")
for window in measured[0]["report"]["windows"]:
    name = window["name"]
    b = statistics.median(cpu(r, name)[0] for r in measured if r["variant"] == "baseline")
    c = statistics.median(cpu(r, name)[0] for r in measured if r["variant"] == "candidate")
    print(f"  {name:24s} {b:9.3f} -> {c:9.3f}")

session = json.loads((run / "session.json").read_text())
print("\n=== Environment ===")
print(json.dumps({"mode": session.get("mode"), "status": session.get("status"), "pairs": session.get("pairs"),
                  "warmupPairs": session.get("warmupPairs"), "arms": session.get("arms"),
                  "host": session.get("host"), "simulator": session.get("simulator")}, indent=2))
