# Reproduce the review experiment

The reviewer ran the same files and commands against base `e340244bdcdf11e253101be0777131073d911b2a` and head `ca6a44ba29e74244fe7563f998613d38e93ede13`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49131307450), run:

```sh
git worktree add --detach ../test-head ca6a44ba29e74244fe7563f998613d38e93ede13
python3 experiment.py experiment.json ../test-head ca6a44ba29e74244fe7563f998613d38e93ede13 0f95d596c26d99732323c6dcb56f6a5b75e5d083f3311acb962a8ae26e215d6c head.json
git worktree add --detach ../test-base e340244bdcdf11e253101be0777131073d911b2a
python3 experiment.py experiment.json ../test-base e340244bdcdf11e253101be0777131073d911b2a 0f95d596c26d99732323c6dcb56f6a5b75e5d083f3311acb962a8ae26e215d6c base.json
```
