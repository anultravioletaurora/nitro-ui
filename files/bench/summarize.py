import json
import statistics
import sys
from pathlib import Path

out = Path(sys.argv[1])
rows = [json.loads(line) for line in (out / 'raw.jsonl').read_text().splitlines() if line.strip()]
meas = [r for r in rows if r['phase'] == 'measurement']
by = {}
for r in meas:
    by[(r['pair'], r['variant'])] = {w['name']: w for w in r['report']['windows']}
pairs = sorted({p for p, v in by if (p, 'baseline') in by and (p, 'candidate') in by})
print()
print('=== Paired Release Harness results (iOS simulator, main/Hermes thread) ===')
print(f'Measured pairs: {len(pairs)} (one launch per arm per pair, 2 warmup pairs discarded)')
for name in ['url-append', 'url-read', 'url-record', 'mount', 'update']:
    b = [by[(p, 'baseline')][name]['threadCpuMs'] for p in pairs]
    c = [by[(p, 'candidate')][name]['threadCpuMs'] for p in pairs]
    be = [by[(p, 'baseline')][name]['elapsedMs'] for p in pairs]
    ce = [by[(p, 'candidate')][name]['elapsedMs'] for p in pairs]
    ratios = [ci / bi for bi, ci in zip(b, c)]
    print(f'{name:12s} n={len(b)}  threadCPU baseline median {statistics.median(b):9.3f} ms [min {min(b):.3f}, max {max(b):.3f}]'
          f'  candidate median {statistics.median(c):9.3f} ms [min {min(c):.3f}, max {max(c):.3f}]'
          f'  median paired change {(statistics.median(ratios) - 1) * 100:+.1f}%'
          f'  | elapsed median {statistics.median(be):.3f} ms -> {statistics.median(ce):.3f} ms')
session = json.loads((out / 'session.json').read_text())
print()
print('Arms:', json.dumps(session.get('arms'), indent=1))
print('Simulator:', json.dumps(session.get('simulator')))
print('Host:', json.dumps(session.get('host')))
