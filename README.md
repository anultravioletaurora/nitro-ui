# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `6f5c190456a4f58f656dcea3295e3653434ad6d6`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49180830034), run:

```sh
git worktree add --detach ../test-head 6f5c190456a4f58f656dcea3295e3653434ad6d6
python3 experiment.py experiment.json ../test-head 6f5c190456a4f58f656dcea3295e3653434ad6d6 679c5c23898c5ef2c0b9a4a5e90dccad44c589b197ec80f03be004343d89a58f head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 679c5c23898c5ef2c0b9a4a5e90dccad44c589b197ec80f03be004343d89a58f base.json
```
