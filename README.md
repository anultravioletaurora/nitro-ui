# Reproduce the review experiment

The reviewer ran the same files and commands against base `b57d6576f84948e75253603cbe5ef34d41b68e0b` and head `ece65f043bff7d57b8f72dea424312518a678b49`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49119178117), run:

```sh
git worktree add --detach ../test-head ece65f043bff7d57b8f72dea424312518a678b49
python3 experiment.py experiment.json ../test-head ece65f043bff7d57b8f72dea424312518a678b49 c7379c61e1d15492d29a932ff5b7afe68b5c5c90d598f4fa08a6ed5ed704bb61 head.json
git worktree add --detach ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b
python3 experiment.py experiment.json ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b c7379c61e1d15492d29a932ff5b7afe68b5c5c90d598f4fa08a6ed5ed704bb61 base.json
```
