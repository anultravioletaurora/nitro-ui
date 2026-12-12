# Reviewer-authored device check

The parent of this evidence commit is the tested head `f41977f426d0fd23fc973c9a5eb306ee54fe6001` from PR #1309. The comparison used `069a53a5bb62a13b3ad681419e7ad5a87550131a`.

From this branch in an isolated test environment:

```sh
git worktree add --detach ../focus-example f41977f426d0fd23fc973c9a5eb306ee54fe6001
cp App.tsx ../focus-example/apps/example/src/App.tsx
(cd ../focus-example && git submodule update --init --recursive && bun install --frozen-lockfile)
(cd ../focus-example/apps/example && bun run nitro-ui android --release --build-only)
```

For iOS, use `bun run nitro-ui ios --release --build-only`. Install the built app on a fresh device. Install Maestro 2.13.0. Export `UI_PLAN="$(cat scenario.json)"`, `PROFILE=authored` and `PLAN_ID=184dba199a2a95e0e042ab661d67c78ecffddfae284d10ff8292969d2bf80d93`. Set `RUNNER_TEMP` and `EVIDENCE_DIR` to working directories and run `python3 device.py PLATFORM DEVICE authored f41977f426d0fd23fc973c9a5eb306ee54fe6001` with `android` or `ios` and the target device ID. To compare the base, repeat against `069a53a5bb62a13b3ad681419e7ad5a87550131a`.

[Builds and device logs](https://github.com/margelo/nitro-ui/actions/runs/48990578429).
