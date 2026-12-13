# Reviewer-authored device check

The parent of this evidence commit is the tested head `b57d6576f84948e75253603cbe5ef34d41b68e0b` from PR #1414. The comparison used `e340244bdcdf11e253101be0777131073d911b2a`.

From this branch in an isolated test environment:

```sh
git worktree add --detach ../focus-example b57d6576f84948e75253603cbe5ef34d41b68e0b
cp App.tsx ../focus-example/apps/example/src/App.tsx
(cd ../focus-example && git submodule update --init --recursive && bun install --frozen-lockfile)
(cd ../focus-example/apps/example && bun run nitro-ui android --release --build-only)
```

For iOS, use `bun run nitro-ui ios --release --build-only`. Install the built app on a fresh device. Install Maestro 2.13.0. Export `UI_PLAN="$(cat scenario.json)"`, `PROFILE=authored` and `PLAN_ID=f839fc01a21f6f6119554350a51f379c5f3bd1d4cd4ac9ea3b071ce135b94df2`. Set `RUNNER_TEMP` and `EVIDENCE_DIR` to working directories and run `python3 device.py PLATFORM DEVICE authored b57d6576f84948e75253603cbe5ef34d41b68e0b` with `android` or `ios` and the target device ID. To compare the base, repeat against `e340244bdcdf11e253101be0777131073d911b2a`.

[Builds and device logs](https://github.com/margelo/nitro-ui/actions/runs/49129756015).
