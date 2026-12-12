# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `f41977f426d0fd23fc973c9a5eb306ee54fe6001`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/48988896005), run:

```sh
git worktree add --detach ../test-head f41977f426d0fd23fc973c9a5eb306ee54fe6001
python3 experiment.py experiment.json ../test-head f41977f426d0fd23fc973c9a5eb306ee54fe6001 592300dde39020d18f4a05c564461a8b3aa9c0cc6f433883caf5cfbf65a6ac57 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 592300dde39020d18f4a05c564461a8b3aa9c0cc6f433883caf5cfbf65a6ac57 base.json
```
