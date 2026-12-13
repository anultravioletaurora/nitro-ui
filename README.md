# Reproduce the review experiment

The reviewer ran the same files and commands against base `90b9c2bc6a5402d1238ef555dd681192e92ff45f` and head `70753f86f4fbf02e2f968f8813787efa7ccb3c52`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49085876010), run:

```sh
git worktree add --detach ../test-head 70753f86f4fbf02e2f968f8813787efa7ccb3c52
python3 experiment.py experiment.json ../test-head 70753f86f4fbf02e2f968f8813787efa7ccb3c52 0c2979d92a06f3fb08c3633bd00817ae0075b1d26ca07f87c1e08215a06e604b head.json
git worktree add --detach ../test-base 90b9c2bc6a5402d1238ef555dd681192e92ff45f
python3 experiment.py experiment.json ../test-base 90b9c2bc6a5402d1238ef555dd681192e92ff45f 0c2979d92a06f3fb08c3633bd00817ae0075b1d26ca07f87c1e08215a06e604b base.json
```
