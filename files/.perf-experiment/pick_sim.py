import json
import subprocess

runtimes = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "runtimes", "-j"]))["runtimes"]
ios = [r for r in runtimes if r["identifier"].startswith("com.apple.CoreSimulator.SimRuntime.iOS") and r.get("isAvailable", True)]
if not ios:
    raise SystemExit("No available iOS simulator runtime")
runtime = max(ios, key=lambda r: [int(x) for x in r["version"].split(".") if x.isdigit()])
types = [d["identifier"] for d in runtime.get("supportedDeviceTypes", []) if d.get("productFamily") == "iPhone"]
if not types:
    all_types = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "devicetypes", "-j"]))["devicetypes"]
    types = [d["identifier"] for d in all_types if d.get("productFamily") == "iPhone"]
preferred = [t for t in types if t.endswith(".iPhone-17")] or [t for t in types if "Pro" not in t and "Plus" not in t] or types
print(runtime["identifier"], preferred[-1])
