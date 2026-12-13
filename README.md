# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `0b02b6e90281a8091f8533ffd8fbca5d5b61495d`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49086276791), run:

```sh
git worktree add --detach ../test-head 0b02b6e90281a8091f8533ffd8fbca5d5b61495d
python3 experiment.py experiment.json ../test-head 0b02b6e90281a8091f8533ffd8fbca5d5b61495d a2f0e06ec61e22bf5bcc67ac094f8d779d5a443fefc40c51ef51c12c9af22103 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a a2f0e06ec61e22bf5bcc67ac094f8d779d5a443fefc40c51ef51c12c9af22103 base.json
```
