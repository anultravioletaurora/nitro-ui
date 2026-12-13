# Reproduce the review experiment

The reviewer ran the same files and commands against base `b57d6576f84948e75253603cbe5ef34d41b68e0b` and head `7c93bac5401fea4c5fed2ff5b9a9794d50f3f080`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49114499689), run:

```sh
git worktree add --detach ../test-head 7c93bac5401fea4c5fed2ff5b9a9794d50f3f080
python3 experiment.py experiment.json ../test-head 7c93bac5401fea4c5fed2ff5b9a9794d50f3f080 0c4bda9635f23137dbaf078653118815fa4c073566ee0b51ae3329e2e7d4e049 head.json
git worktree add --detach ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b
python3 experiment.py experiment.json ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b 0c4bda9635f23137dbaf078653118815fa4c073566ee0b51ae3329e2e7d4e049 base.json
```
