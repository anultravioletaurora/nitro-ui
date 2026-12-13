# Reproduce the review experiment

The reviewer ran the same files and commands against base `ba2b2d91aabde1fe418e4933c4ded8c5afb7c882` and head `92c25f15f2bc4d5a6ef96f4df142b89aec1d83ff`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49052170307), run:

```sh
git worktree add --detach ../test-head 92c25f15f2bc4d5a6ef96f4df142b89aec1d83ff
python3 experiment.py experiment.json ../test-head 92c25f15f2bc4d5a6ef96f4df142b89aec1d83ff d303287496bfd6e4cc321937f4cf2b99a228d3f301fc09fb8371801ae6d7f82f head.json
git worktree add --detach ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882
python3 experiment.py experiment.json ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882 d303287496bfd6e4cc321937f4cf2b99a228d3f301fc09fb8371801ae6d7f82f base.json
```
