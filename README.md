# Reproduce the review experiment

The reviewer ran the same files and commands against base `90b9c2bc6a5402d1238ef555dd681192e92ff45f` and head `2e5884789031c27ce6c819a8d800209e13696459`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49044810600), run:

```sh
git worktree add --detach ../test-head 2e5884789031c27ce6c819a8d800209e13696459
python3 experiment.py experiment.json ../test-head 2e5884789031c27ce6c819a8d800209e13696459 1d4d640801467e1013594725ead1881ffed02d5687a45a649d8998d70f5fd0ed head.json
git worktree add --detach ../test-base 90b9c2bc6a5402d1238ef555dd681192e92ff45f
python3 experiment.py experiment.json ../test-base 90b9c2bc6a5402d1238ef555dd681192e92ff45f 1d4d640801467e1013594725ead1881ffed02d5687a45a649d8998d70f5fd0ed base.json
```
