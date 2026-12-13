# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `ef8c3c8238b563a6f83b17f1a0c6a5e3950e366e`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49087414007), run:

```sh
git worktree add --detach ../test-head ef8c3c8238b563a6f83b17f1a0c6a5e3950e366e
python3 experiment.py experiment.json ../test-head ef8c3c8238b563a6f83b17f1a0c6a5e3950e366e fc95bee5661f18c1dae00bddc617e16f0f08e11419b547625d7a486b6ff0e0d4 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a fc95bee5661f18c1dae00bddc617e16f0f08e11419b547625d7a486b6ff0e0d4 base.json
```
