# Reproduce the review experiment

The reviewer ran the same files and commands against base `e340244bdcdf11e253101be0777131073d911b2a` and head `562743f1dd21621e5e1670d056d01b2da0fc83f0`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49101761201), run:

```sh
git worktree add --detach ../test-head 562743f1dd21621e5e1670d056d01b2da0fc83f0
python3 experiment.py experiment.json ../test-head 562743f1dd21621e5e1670d056d01b2da0fc83f0 64cf5a5d6a23888ee73260408a2e398026ccf0d1f4435faed3ee34536f3ebba9 head.json
git worktree add --detach ../test-base e340244bdcdf11e253101be0777131073d911b2a
python3 experiment.py experiment.json ../test-base e340244bdcdf11e253101be0777131073d911b2a 64cf5a5d6a23888ee73260408a2e398026ccf0d1f4435faed3ee34536f3ebba9 base.json
```
