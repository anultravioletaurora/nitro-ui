import json, subprocess
runtimes = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "runtimes", "--json"]))["runtimes"]
ios = [r for r in runtimes if r.get("platform") == "iOS" and r.get("isAvailable")]
ios.sort(key=lambda r: tuple(int(x) for x in r["version"].split(".")))
if not ios:
    raise SystemExit("No available iOS simulator runtime")
r = ios[-1]
types = [t["identifier"] for t in r.get("supportedDeviceTypes", []) if t.get("productFamily") == "iPhone"]
preferred = "com.apple.CoreSimulator.SimDeviceType.iPhone-17"
print(r["identifier"], preferred if preferred in types else types[-1])
