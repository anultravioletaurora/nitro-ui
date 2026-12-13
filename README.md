# Reproduce the review experiment

The reviewer ran the same files and commands against base `e340244bdcdf11e253101be0777131073d911b2a` and head `9b72f1cfc9b112a2dbd235365addfb7b0612b511`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49109201416), run:

```sh
git worktree add --detach ../test-head 9b72f1cfc9b112a2dbd235365addfb7b0612b511
python3 experiment.py experiment.json ../test-head 9b72f1cfc9b112a2dbd235365addfb7b0612b511 bf41c75004299a0aa9d6ae0f43b2f18a2baecf752a509336c0724cd2667e1110 head.json
git worktree add --detach ../test-base e340244bdcdf11e253101be0777131073d911b2a
python3 experiment.py experiment.json ../test-base e340244bdcdf11e253101be0777131073d911b2a bf41c75004299a0aa9d6ae0f43b2f18a2baecf752a509336c0724cd2667e1110 base.json
```
