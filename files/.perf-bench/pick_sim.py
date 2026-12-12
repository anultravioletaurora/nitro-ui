import json, subprocess
rt = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "-j", "runtimes"]))["runtimes"]
ios = [r for r in rt if r.get("platform", "iOS") == "iOS" and r.get("isAvailable") and r["identifier"].startswith("com.apple.CoreSimulator.SimRuntime.iOS")]
ios.sort(key=lambda r: [int(x) for x in r["version"].split(".")])
runtime = ios[-1]
types = [d["identifier"] for d in runtime.get("supportedDeviceTypes", [])]
preferred = "com.apple.CoreSimulator.SimDeviceType.iPhone-17"
device = preferred if preferred in types else next(t for t in reversed(types) if "iPhone" in t)
print(runtime["identifier"], device)
