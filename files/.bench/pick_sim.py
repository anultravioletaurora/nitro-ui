import json
import subprocess

# Print '<runtime id> <device type id>' for the newest available iOS runtime, preferring iPhone 17.
runtimes = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "runtimes", "-j"]))["runtimes"]
ios = [r for r in runtimes if r.get("platform", r.get("name", "")).startswith("iOS") and r.get("isAvailable", True)]
if not ios:
    raise SystemExit("No available iOS simulator runtime")
ios.sort(key=lambda r: [int(p) for p in r["version"].split(".")])
runtime = ios[-1]
types = [t["identifier"] for t in runtime.get("supportedDeviceTypes", []) if "iPhone" in t.get("name", t["identifier"])]
preferred = "com.apple.CoreSimulator.SimDeviceType.iPhone-17"
device_type = preferred if preferred in types else (types[-1] if types else preferred)
print(runtime["identifier"], device_type)
