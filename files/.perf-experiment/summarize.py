import json
import math
import statistics
import sys

rows = [json.loads(line) for line in open(sys.argv[1]) if line.strip()]
warm = [r for r in rows if r["phase"] == "warmup"]
meas = [r for r in rows if r["phase"] == "measurement"]
by = {}
for r in meas:
    by[(r["pair"], r["variant"])] = {w["name"]: w["threadCpuMs"] for w in r["report"]["windows"]}
pairs = sorted({p for p, _ in by if (p, "baseline") in by and (p, "candidate") in by})
print()
print("=== Paired Release iOS Simulator Harness: main-thread CPU per workload window ===")
print(f"Warmup launches discarded: {len(warm)}; measured pairs: {len(pairs)} (one fresh launch per arm per pair, AB/BA alternated)")
if not pairs:
    raise SystemExit("No complete pairs")
names = list(by[(pairs[0], "baseline")])
focus = [n for n in ("list-rebind", "list-first-bind") if n in names]
for name in focus + [n for n in names if n not in focus]:
    b = [by[(p, "baseline")][name] for p in pairs]
    c = [by[(p, "candidate")][name] for p in pairs]
    logs = [math.log(cc / bb) for bb, cc in zip(b, c)]
    change = 100 * (math.exp(statistics.median(logs)) - 1)
    faster = sum(1 for bb, cc in zip(b, c) if cc < bb)
    q = lambda xs: statistics.quantiles(xs, n=4) if len(xs) >= 2 else [xs[0]] * 3
    bq, cq = q(b), q(c)
    mark = "  <== claimed" if name in focus else ""
    print(f"{name:24s} base median {statistics.median(b):9.3f} ms (IQR {bq[0]:.1f}-{bq[2]:.1f})  "
          f"head median {statistics.median(c):9.3f} ms (IQR {cq[0]:.1f}-{cq[2]:.1f})  "
          f"median paired change {change:+7.2f}%  head faster in {faster}/{len(pairs)} pairs{mark}")
