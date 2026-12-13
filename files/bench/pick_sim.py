import json
import subprocess

runtimes = json.loads(subprocess.check_output(['xcrun', 'simctl', 'list', 'runtimes', '-j']))['runtimes']
ios = [r for r in runtimes if r.get('platform') == 'iOS' and r.get('isAvailable')]
if not ios:
    raise SystemExit('No available iOS simulator runtime')

def key(r):
    return tuple(int(p) for p in r['version'].split('.') if p.isdigit())

runtime = max(ios, key=key)
types = [t for t in runtime.get('supportedDeviceTypes', []) if t.get('productFamily') == 'iPhone']
choice = None
for wanted in ('iPhone 17', 'iPhone 16', 'iPhone 15'):
    for t in types:
        if t['name'] == wanted:
            choice = t
            break
    if choice:
        break
if choice is None:
    choice = types[-1]
print(runtime['identifier'], choice['identifier'])
