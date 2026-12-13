# Reproduce the review experiment

The reviewer ran the same files and commands against base `b57d6576f84948e75253603cbe5ef34d41b68e0b` and head `b0be95e90264ec551bd5162375061bcb0167a2f8`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49135944804), run:

```sh
git worktree add --detach ../test-head b0be95e90264ec551bd5162375061bcb0167a2f8
python3 experiment.py experiment.json ../test-head b0be95e90264ec551bd5162375061bcb0167a2f8 0cf150abe0a794fffa9c827bfcb1a2becaf0e45203c61025ef47fb1dcf959870 head.json
git worktree add --detach ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b
python3 experiment.py experiment.json ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b 0cf150abe0a794fffa9c827bfcb1a2becaf0e45203c61025ef47fb1dcf959870 base.json
```
