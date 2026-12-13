# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `a63e5b0b3c77d14f0e0dd86cb16bea1aef3af176`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49087118772), run:

```sh
git worktree add --detach ../test-head a63e5b0b3c77d14f0e0dd86cb16bea1aef3af176
python3 experiment.py experiment.json ../test-head a63e5b0b3c77d14f0e0dd86cb16bea1aef3af176 0136617c9a9f0754e28f9699debe557d80849334e91d3c8bc54bb4ab1923da75 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 0136617c9a9f0754e28f9699debe557d80849334e91d3c8bc54bb4ab1923da75 base.json
```
