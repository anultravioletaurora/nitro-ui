import json, sys, pathlib
out = pathlib.Path(sys.argv[1])
session = json.loads((out / "session.json").read_text())
results = json.loads((out / "results.json").read_text())
last = results["looks"][-1]
print("\n=== Summary ===")
print(f"mode: {session['mode']}, measured pairs: {session['completedPairs']} (+{session['warmupPairs']} warmup pairs), launches per arm: {session['completedPairs']}")
print("arms:", json.dumps(session["arms"]))
for name, m in last["metrics"].items():
    iv = m["intervalPct"]
    ivs = f"[{iv[0]:+.2f}%, {iv[1]:+.2f}%]" if iv else "n/a"
    print(f"{name}: baseline median {m['baselineMedianNs']/1e6:.2f} ms, candidate median {m['candidateMedianNs']/1e6:.2f} ms, paired change {m['changePct']:+.2f}%, simultaneous 95% interval {ivs}")
print("host load 1m (min, median, max):", results["hostLoad1m"])
print("simulator:", json.dumps(session["simulator"]))
print("host:", json.dumps(session["host"]))
