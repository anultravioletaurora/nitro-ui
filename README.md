# Reproduce the review experiment

The reviewer ran the same files and commands against base `ba2b2d91aabde1fe418e4933c4ded8c5afb7c882` and head `90b9c2bc6a5402d1238ef555dd681192e92ff45f`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49053061600), run:

```sh
git worktree add --detach ../test-head 90b9c2bc6a5402d1238ef555dd681192e92ff45f
python3 experiment.py experiment.json ../test-head 90b9c2bc6a5402d1238ef555dd681192e92ff45f 8b098ab4aa5f0c7f0fb6390d4592b48c30007c2b23d15253a315ac83a1b96f00 head.json
git worktree add --detach ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882
python3 experiment.py experiment.json ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882 8b098ab4aa5f0c7f0fb6390d4592b48c30007c2b23d15253a315ac83a1b96f00 base.json
```
