# Reviewer-authored device check

The parent of this evidence commit is the tested head `93747e81114e210ce50020a9e9f8c9bc78f33c1e` from PR #1444. The comparison used `069a53a5bb62a13b3ad681419e7ad5a87550131a`.

From this branch in an isolated test environment:

```sh
git worktree add --detach ../focus-example 93747e81114e210ce50020a9e9f8c9bc78f33c1e
cp App.tsx ../focus-example/apps/example/src/App.tsx
(cd ../focus-example && git submodule update --init --recursive && bun install --frozen-lockfile)
(cd ../focus-example/apps/example && bun run nitro-ui android --release --build-only)
```

For iOS, use `bun run nitro-ui ios --release --build-only`. Install the built app on a fresh device. Install Maestro 2.13.0. Export `UI_PLAN="$(cat scenario.json)"`, `PROFILE=authored` and `PLAN_ID=4a95cd41d46293497ff1f23d7d77e79ab0bb91c4eb5c96fba53424395dbb5a5d`. Set `RUNNER_TEMP` and `EVIDENCE_DIR` to working directories and run `python3 device.py PLATFORM DEVICE authored 93747e81114e210ce50020a9e9f8c9bc78f33c1e` with `android` or `ios` and the target device ID. To compare the base, repeat against `069a53a5bb62a13b3ad681419e7ad5a87550131a`.

[Builds and device logs](https://github.com/margelo/nitro-ui/actions/runs/49087901832).
