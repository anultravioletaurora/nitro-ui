import json
import statistics
import sys
from pathlib import Path

out = Path(sys.argv[1])
rows = [json.loads(line) for line in (out / "raw.jsonl").read_text().splitlines() if line.strip()]
measured = [r for r in rows if r["phase"] == "measurement"]
print("\n=== image-resize window (24 height changes at width 128, 1024x1024 PNG, cover) ===")
for arm in ("baseline", "candidate"):
    reports = [r["report"] for r in measured if r["variant"] == arm]
    proc = [rep["resizeCpuMs"] for rep in reports]
    win = [w for rep in reports for w in rep["windows"] if w["name"] == "image-resize"]
    thr = [w["threadCpuMs"] for w in win]
    ela = [w["elapsedMs"] for w in win]
    print(f"{arm}: n={len(proc)} launches")
    print(f"  process CPU ms: median {statistics.median(proc):.2f} min {min(proc):.2f} max {max(proc):.2f}")
    print(f"  main-thread CPU ms: median {statistics.median(thr):.2f} min {min(thr):.2f} max {max(thr):.2f}")
    print(f"  elapsed ms: median {statistics.median(ela):.2f} min {min(ela):.2f} max {max(ela):.2f}")
results = json.loads((out / "results.json").read_text())
last = results["looks"][-1]
print(f"\nPaired estimate at {last['pairs']} pairs (candidate vs baseline, negative = less):")
for name in ("image-resize.processCpuNs", "image-resize.threadCpuNs"):
    m = last["metrics"][name]
    print(f"  {name}: baseline median {m['baselineMedianNs']/1e6:.2f} ms, candidate median {m['candidateMedianNs']/1e6:.2f} ms, change {m['changePct']:+.1f}% interval {m['intervalPct']}")
session = json.loads((out / "session.json").read_text())
print("\nSession:", json.dumps({k: session.get(k) for k in ("mode", "pairs", "warmupPairs", "simulator", "host", "arms", "status")}, indent=2))
