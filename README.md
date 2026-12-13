# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `6a4a1844a5b5143d8819db6d2d42b48642d146c4`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49027525426), run:

```sh
git worktree add --detach ../test-head 6a4a1844a5b5143d8819db6d2d42b48642d146c4
python3 experiment.py experiment.json ../test-head 6a4a1844a5b5143d8819db6d2d42b48642d146c4 18484c4769c3fbb356271de3de1acc3bf54f56027c8cf80a70036b8237a35afc head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 18484c4769c3fbb356271de3de1acc3bf54f56027c8cf80a70036b8237a35afc base.json
```
