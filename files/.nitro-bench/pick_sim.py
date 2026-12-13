import json
import subprocess
import sys

data = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "-j", "runtimes"]))
runtimes = [r for r in data["runtimes"] if r.get("isAvailable") and r["identifier"].startswith("com.apple.CoreSimulator.SimRuntime.iOS-")]
if not runtimes:
    sys.exit("No available iOS simulator runtime")


def version(r):
    return tuple(int(p) for p in r["version"].split(".") if p.isdigit())


runtime = max(runtimes, key=version)
types = [d["identifier"] for d in runtime.get("supportedDeviceTypes", [])]
choice = None
for wanted in ("iPhone-17", "iPhone-16", "iPhone-15"):
    match = [t for t in types if t.endswith("." + wanted)]
    if match:
        choice = match[0]
        break
if choice is None:
    phones = [t for t in types if "iPhone" in t]
    choice = phones[-1] if phones else "com.apple.CoreSimulator.SimDeviceType.iPhone-17"
print(f"Simulator: {runtime.get('name')} ({runtime['identifier']}), {choice}", file=sys.stderr)
print(runtime["identifier"], choice)
