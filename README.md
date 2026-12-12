# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `72132ce8d89bc94148fbdeaf8d6f7f00520d09f0`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/48971820866), run:

```sh
git worktree add --detach ../test-head 72132ce8d89bc94148fbdeaf8d6f7f00520d09f0
python3 experiment.py experiment.json ../test-head 72132ce8d89bc94148fbdeaf8d6f7f00520d09f0 fcf5484fa14afbf30c12f190facfb87b82933f4690fa8f6899d05de33fec3c00 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a fcf5484fa14afbf30c12f190facfb87b82933f4690fa8f6899d05de33fec3c00 base.json
```
