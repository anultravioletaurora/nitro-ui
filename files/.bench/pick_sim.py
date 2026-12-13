import json
import subprocess

runtimes = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "-j", "runtimes", "available"]))["runtimes"]
ios = [r for r in runtimes if r["identifier"].startswith("com.apple.CoreSimulator.SimRuntime.iOS") and r.get("isAvailable", True)]
if not ios:
    raise SystemExit("No available iOS simulator runtime")
ios.sort(key=lambda r: [int(x) for x in r["version"].split(".") if x.isdigit()])
runtime = ios[-1]
phones = [d for d in runtime.get("supportedDeviceTypes", []) if d.get("productFamily") == "iPhone"]
if not phones:
    raise SystemExit("No iPhone device type for " + runtime["identifier"])
preferred = [d for d in phones if d["name"] == "iPhone 17"] or [d for d in phones if "Pro" not in d["name"] and "Plus" not in d["name"] and "SE" not in d["name"]] or phones
device = preferred[-1]
print(runtime["identifier"], device["identifier"], runtime["version"], device["name"], sep="\t")
