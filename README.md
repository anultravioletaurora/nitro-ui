# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `ba2b2d91aabde1fe418e4933c4ded8c5afb7c882`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49031238173), run:

```sh
git worktree add --detach ../test-head ba2b2d91aabde1fe418e4933c4ded8c5afb7c882
python3 experiment.py experiment.json ../test-head ba2b2d91aabde1fe418e4933c4ded8c5afb7c882 9136fb69c9f9a6d0746be825bda9b0aa174a35450d5d75e2a78eb5ac20ce8271 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 9136fb69c9f9a6d0746be825bda9b0aa174a35450d5d75e2a78eb5ac20ce8271 base.json
```
