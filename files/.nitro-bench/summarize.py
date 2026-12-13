import json
import math
import random
import statistics
import sys
from pathlib import Path

out = Path(sys.argv[1])
rows = [json.loads(line) for line in (out / "raw.jsonl").read_text().splitlines() if line.strip()]
rows = [r for r in rows if r["phase"] == "measurement"]
pairs = {}
for r in rows:
    pairs.setdefault(r["pair"], {})[r["variant"]] = {w["name"]: w for w in r["report"]["windows"]}
pairs = [p for _, p in sorted(pairs.items()) if "baseline" in p and "candidate" in p]

random.seed(1)
print("\n=== Independent summary of raw.jsonl (thread CPU per workload window) ===")
print(f"Measured pairs: {len(pairs)} (each launch = fresh process, Release build, compiled Hermes bytecode)")
for name in ("image-sizes", "image-resize", "mount", "update"):
    base = [p["baseline"][name]["threadCpuMs"] for p in pairs]
    cand = [p["candidate"][name]["threadCpuMs"] for p in pairs]
    logs = [math.log(c / b) for b, c in zip(base, cand)]
    med = statistics.median(logs)
    boots = sorted(statistics.median(random.choices(logs, k=len(logs))) for _ in range(4000))
    lo, hi = boots[int(0.025 * len(boots))], boots[int(0.975 * len(boots)) - 1]
    pct = lambda x: (math.exp(x) - 1) * 100
    eb = [p["baseline"][name]["elapsedMs"] for p in pairs]
    ec = [p["candidate"][name]["elapsedMs"] for p in pairs]
    print(f"{name:14s} threadCpu median base {statistics.median(base):8.3f} ms  head {statistics.median(cand):8.3f} ms  "
          f"paired change {pct(med):+7.2f}% [bootstrap 95% {pct(lo):+.2f}%, {pct(hi):+.2f}%]  "
          f"(base min/max {min(base):.3f}/{max(base):.3f}, head min/max {min(cand):.3f}/{max(cand):.3f}); "
          f"elapsed median base {statistics.median(eb):.3f} ms head {statistics.median(ec):.3f} ms")

session = json.loads((out / "session.json").read_text())
print("\nSession:", json.dumps({k: session.get(k) for k in ("mode", "pairs", "completedPairs", "warmupPairs", "status", "simulator", "host")}, indent=1))
print("Arms:", json.dumps(session.get("arms"), indent=1))
