# Reproduce the review experiment

The reviewer ran the same files and commands against base `2e5884789031c27ce6c819a8d800209e13696459` and head `92d15abf1ce0eef6e969fcde0c91b3a12314ffbc`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49047165321), run:

```sh
git worktree add --detach ../test-head 92d15abf1ce0eef6e969fcde0c91b3a12314ffbc
python3 experiment.py experiment.json ../test-head 92d15abf1ce0eef6e969fcde0c91b3a12314ffbc 24cb2bc67c142fd535ce2e5bdb0428db849d77caab6ab735897225d343f7c987 head.json
git worktree add --detach ../test-base 2e5884789031c27ce6c819a8d800209e13696459
python3 experiment.py experiment.json ../test-base 2e5884789031c27ce6c819a8d800209e13696459 24cb2bc67c142fd535ce2e5bdb0428db849d77caab6ab735897225d343f7c987 base.json
```
