# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `254db98c5d121b239e7bb2dd46e0547cecb7d4f4`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49014440982), run:

```sh
git worktree add --detach ../test-head 254db98c5d121b239e7bb2dd46e0547cecb7d4f4
python3 experiment.py experiment.json ../test-head 254db98c5d121b239e7bb2dd46e0547cecb7d4f4 76bb4753c709e79f7c148c37bfe7028cff5c3af2f16fdc0fbb8f6d889e3451fb head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 76bb4753c709e79f7c148c37bfe7028cff5c3af2f16fdc0fbb8f6d889e3451fb base.json
```
