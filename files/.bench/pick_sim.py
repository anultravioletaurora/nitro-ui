import json, subprocess, sys
runtimes = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "runtimes", "-j"]))["runtimes"]
ios = [r for r in runtimes if r.get("isAvailable") and r["identifier"].startswith("com.apple.CoreSimulator.SimRuntime.iOS")]
if not ios:
    sys.exit("No available iOS simulator runtime")
ios.sort(key=lambda r: [int(p) for p in r["version"].split(".")])
runtime = ios[-1]
supported = [d for d in runtime.get("supportedDeviceTypes", []) if d["productFamily"] == "iPhone"]
names = [d["name"] for d in supported]
choice = None
for preferred in ("iPhone 17", "iPhone 16", "iPhone 15"):
    if preferred in names:
        choice = next(d for d in supported if d["name"] == preferred)
        break
if choice is None:
    choice = supported[-1]
print(runtime["identifier"], choice["identifier"])
