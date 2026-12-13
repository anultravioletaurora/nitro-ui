import json
import subprocess

runtimes = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "runtimes", "--json"]))["runtimes"]
ios = [r for r in runtimes if r.get("isAvailable") and (r.get("platform") == "iOS" or r.get("name", "").startswith("iOS"))]
ios.sort(key=lambda r: tuple(int(x) for x in r["version"].split(".")))
runtime = ios[-1]
types = [d["identifier"] for d in runtime.get("supportedDeviceTypes", [])]
preferred = "com.apple.CoreSimulator.SimDeviceType.iPhone-17"
device_type = preferred if preferred in types else next(t for t in reversed(types) if "iPhone" in t)
print(runtime["identifier"], device_type)
