# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `683ffeba004b8699bac52272dba82f7953eff8d1`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49030183673), run:

```sh
git worktree add --detach ../test-head 683ffeba004b8699bac52272dba82f7953eff8d1
python3 experiment.py experiment.json ../test-head 683ffeba004b8699bac52272dba82f7953eff8d1 f081bb0f854a4035c0fc11640fab3e3db48a8c4589640d8a564735566795fbab head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a f081bb0f854a4035c0fc11640fab3e3db48a8c4589640d8a564735566795fbab base.json
```
