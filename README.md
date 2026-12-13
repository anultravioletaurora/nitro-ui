# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `683ffeba004b8699bac52272dba82f7953eff8d1`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49047356128), run:

```sh
git worktree add --detach ../test-head 683ffeba004b8699bac52272dba82f7953eff8d1
python3 experiment.py experiment.json ../test-head 683ffeba004b8699bac52272dba82f7953eff8d1 9dae2451b26cf0a790c906f57ab2eb3d850a08598ce8c6928928cecfd3d815dd head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 9dae2451b26cf0a790c906f57ab2eb3d850a08598ce8c6928928cecfd3d815dd base.json
```
