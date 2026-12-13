# Reproduce the review experiment

The reviewer ran the same files and commands against base `ba2b2d91aabde1fe418e4933c4ded8c5afb7c882` and head `620983b25942c47d59669c8900bb190e522b2375`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49051300371), run:

```sh
git worktree add --detach ../test-head 620983b25942c47d59669c8900bb190e522b2375
python3 experiment.py experiment.json ../test-head 620983b25942c47d59669c8900bb190e522b2375 22d4d13b21a8f7cd49edbaa1c77b0fc1f1ed37034845ff93b2f587cac97055b5 head.json
git worktree add --detach ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882
python3 experiment.py experiment.json ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882 22d4d13b21a8f7cd49edbaa1c77b0fc1f1ed37034845ff93b2f587cac97055b5 base.json
```
