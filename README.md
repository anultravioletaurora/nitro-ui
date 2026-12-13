# Reproduce the review experiment

The reviewer ran the same files and commands against base `b57d6576f84948e75253603cbe5ef34d41b68e0b` and head `b0be95e90264ec551bd5162375061bcb0167a2f8`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49134268222), run:

```sh
git worktree add --detach ../test-head b0be95e90264ec551bd5162375061bcb0167a2f8
python3 experiment.py experiment.json ../test-head b0be95e90264ec551bd5162375061bcb0167a2f8 a8a76cd7f8c4e027e053c9ed45a1ad13f34133ce5ad09aa8c3acb4f27874c0d3 head.json
git worktree add --detach ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b
python3 experiment.py experiment.json ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b a8a76cd7f8c4e027e053c9ed45a1ad13f34133ce5ad09aa8c3acb4f27874c0d3 base.json
```
