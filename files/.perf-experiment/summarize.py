import json
import math
import statistics
import sys

rows = [json.loads(line) for line in open(sys.argv[1]) if line.strip()]
times = [r for r in rows if r["mode"] == "time"]
mems = [r for r in rows if r["mode"] == "mem"]

print("== 1,024-row one-edit loop (snapshot build + apply bookkeeping + bind lookups + completion), us per iteration ==")
pairs = []
for i in range(0, len(times), 2):
    a, b = times[i], times[i + 1]
    d = {a["arm"]: a, b["arm"]: b}
    pairs.append((d["base"]["medianUs"], d["head"]["medianUs"]))
    print(f"pair {i // 2 + 1:2d} order {a['arm']}->{b['arm']}: base {d['base']['medianUs']:.3f} us  head {d['head']['medianUs']:.3f} us")
base = [p[0] for p in pairs]
head = [p[1] for p in pairs]
ratios = [h / b for b, h in pairs]
print(f"pairs: {len(pairs)} (each process: 1000 warmup iterations, 21 samples x 500 iterations)")
print(f"base median {statistics.median(base):.3f} us, head median {statistics.median(head):.3f} us")
print(f"paired head/base ratio: median {statistics.median(ratios):.3f} ({(statistics.median(ratios) - 1) * 100:+.1f}%), min {min(ratios):.3f}, max {max(ratios):.3f}, head faster in {sum(r < 1 for r in ratios)}/{len(ratios)} pairs")
checks = {(r['arm'], r['checksum']) for r in times}
print(f"checksums (arm, value): {sorted(checks)}")

print()
print("== 32 overlapping same-ID applies of 10,000 rows, malloc size_in_use relative to start ==")
for arm in ("base", "head"):
    rs = [r for r in mems if r["arm"] == arm]
    peaks = [r["peakMiB"] for r in rs]
    settled = [r["settledAfterMiB"] for r in rs]
    rss = [r["maxRssMiB"] for r in rs]
    print(f"{arm}: runs {len(rs)}, peak MiB median {statistics.median(peaks):.3f} (min {min(peaks):.3f}, max {max(peaks):.3f}); settled after completion {statistics.median(settled):.3f} MiB; process maxrss median {statistics.median(rss):.2f} MiB; reconfigured {sorted({r['reconfigured'] for r in rs})}")
bp = statistics.median([r["peakMiB"] for r in mems if r["arm"] == "base"])
hp = statistics.median([r["peakMiB"] for r in mems if r["arm"] == "head"])
print(f"peak change head vs base: {(hp / bp - 1) * 100:+.1f}%")
