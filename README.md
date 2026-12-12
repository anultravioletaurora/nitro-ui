# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `347e2b7f1113bb72c349b3025ff7e57da37f966e`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49013767439), run:

```sh
git worktree add --detach ../test-head 347e2b7f1113bb72c349b3025ff7e57da37f966e
python3 experiment.py experiment.json ../test-head 347e2b7f1113bb72c349b3025ff7e57da37f966e 6b0c7665719f281f7ace85108c87a82383d1dffb0100e82e7aa3d42bbb1b2bcd head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 6b0c7665719f281f7ace85108c87a82383d1dffb0100e82e7aa3d42bbb1b2bcd base.json
```
