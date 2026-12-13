import json
import statistics
import sys
from collections import defaultdict

path = sys.argv[1]
data = defaultdict(list)
with open(path) as f:
    for line in f:
        parts = line.strip().split(' ', 3)
        if len(parts) != 4:
            continue
        mode, side, n, samples = parts
        try:
            data[(mode, side, int(n))].extend(json.loads(samples))
        except ValueError:
            print('unparsable line:', line.strip())

print()
print('ns per loop iteration (one export read + loop overhead), lower is better')
print(f"{'mode':<10}{'n':>5}{'side':>6}{'samples':>9}{'median':>10}{'min':>9}{'max':>9}")
for mode in ('native', 'bytecode'):
    for n in (10, 60, 120):
        for side in ('base', 'head'):
            s = data.get((mode, side, n))
            if not s:
                continue
            print(f"{mode:<10}{n:>5}{side:>6}{len(s):>9}{statistics.median(s):>10.3f}{min(s):>9.3f}{max(s):>9.3f}")
        b = data.get((mode, 'base', n))
        h = data.get((mode, 'head', n))
        if b and h:
            print(f"{'':<10}{n:>5}  base/head median ratio = {statistics.median(b) / statistics.median(h):.2f}x")
