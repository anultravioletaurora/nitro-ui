# Reproduce the review experiment

The reviewer ran the same files and commands against base `b57d6576f84948e75253603cbe5ef34d41b68e0b` and head `61a3a945615a8e61fc2ed27594a05835c42cb1ff`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49129833179), run:

```sh
git worktree add --detach ../test-head 61a3a945615a8e61fc2ed27594a05835c42cb1ff
python3 experiment.py experiment.json ../test-head 61a3a945615a8e61fc2ed27594a05835c42cb1ff f3771fc3169a1cbcc0fbc00cba6170034ec3942337b206f9929acf72b36e7856 head.json
git worktree add --detach ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b
python3 experiment.py experiment.json ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b f3771fc3169a1cbcc0fbc00cba6170034ec3942337b206f9929acf72b36e7856 base.json
```
