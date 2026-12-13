import json
import subprocess

runtimes = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "runtimes", "-j"]))["runtimes"]
ios = [r for r in runtimes if r.get("isAvailable") and (r.get("platform") == "iOS" or r.get("name", "").startswith("iOS"))]
if not ios:
    raise SystemExit("No available iOS simulator runtime")
ios.sort(key=lambda r: [int(x) for x in r["version"].split(".") if x.isdigit()])
runtime = ios[-1]
types = [d["identifier"] for d in runtime.get("supportedDeviceTypes", [])]
if not types:
    types = [d["identifier"] for d in json.loads(subprocess.check_output(["xcrun", "simctl", "list", "devicetypes", "-j"]))["devicetypes"]]
pick = next((t for t in types if t.endswith("iPhone-17")), None) or [t for t in types if "iPhone" in t][-1]
print(pick, runtime["identifier"])
