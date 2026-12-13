# Reproduce the review experiment

The reviewer ran the same files and commands against base `61a3a945615a8e61fc2ed27594a05835c42cb1ff` and head `6a49d2f8bb75a55909e847c6b5e7c90f73322754`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49129940968), run:

```sh
git worktree add --detach ../test-head 6a49d2f8bb75a55909e847c6b5e7c90f73322754
python3 experiment.py experiment.json ../test-head 6a49d2f8bb75a55909e847c6b5e7c90f73322754 99edfd30b9b549eac080e79bf60508c194fb77b559358fa7afc907dfaeb6d165 head.json
git worktree add --detach ../test-base 61a3a945615a8e61fc2ed27594a05835c42cb1ff
python3 experiment.py experiment.json ../test-base 61a3a945615a8e61fc2ed27594a05835c42cb1ff 99edfd30b9b549eac080e79bf60508c194fb77b559358fa7afc907dfaeb6d165 base.json
```
