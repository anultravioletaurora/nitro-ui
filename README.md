# Reproduce the review experiment

The reviewer ran the same files and commands against base `b57d6576f84948e75253603cbe5ef34d41b68e0b` and head `ac0b79af49948bb071c035e5d2aa771001c92d7e`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49130051302), run:

```sh
git worktree add --detach ../test-head ac0b79af49948bb071c035e5d2aa771001c92d7e
python3 experiment.py experiment.json ../test-head ac0b79af49948bb071c035e5d2aa771001c92d7e b3abade99f56526605231111763356178df2769b95b895c2f5e58ebf99a7c4e1 head.json
git worktree add --detach ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b
python3 experiment.py experiment.json ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b b3abade99f56526605231111763356178df2769b95b895c2f5e58ebf99a7c4e1 base.json
```
