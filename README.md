# Reproduce the review experiment

The reviewer ran the same files and commands against base `ba2b2d91aabde1fe418e4933c4ded8c5afb7c882` and head `92c25f15f2bc4d5a6ef96f4df142b89aec1d83ff`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49053154467), run:

```sh
git worktree add --detach ../test-head 92c25f15f2bc4d5a6ef96f4df142b89aec1d83ff
python3 experiment.py experiment.json ../test-head 92c25f15f2bc4d5a6ef96f4df142b89aec1d83ff 3128d0146b03b857d550f9b7f0d32bfa9bbb3e5a7a99ae11a4211e6241888172 head.json
git worktree add --detach ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882
python3 experiment.py experiment.json ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882 3128d0146b03b857d550f9b7f0d32bfa9bbb3e5a7a99ae11a4211e6241888172 base.json
```
