import json, sys
d = json.load(sys.stdin)
rs = [r for r in d["runtimes"] if r.get("isAvailable") and "SimRuntime.iOS" in r["identifier"]]
rs.sort(key=lambda r: tuple(int(x) for x in r["version"].split(".")))
r = rs[-1]
types = [t["identifier"] for t in r.get("supportedDeviceTypes", []) if t.get("productFamily") == "iPhone"]
pref = [t for t in types if t.endswith("iPhone-17")]
print(r["identifier"], (pref or types)[-1])
