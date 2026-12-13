# Reproduce the review experiment

The reviewer ran the same files and commands against base `ba2b2d91aabde1fe418e4933c4ded8c5afb7c882` and head `cf138584aab20098f14eb65df707162ad41d058d`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49053218825), run:

```sh
git worktree add --detach ../test-head cf138584aab20098f14eb65df707162ad41d058d
python3 experiment.py experiment.json ../test-head cf138584aab20098f14eb65df707162ad41d058d 0572ffa18e020e85c1022ef29a656c53b7cd44b738e5187be94418986f32aff0 head.json
git worktree add --detach ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882
python3 experiment.py experiment.json ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882 0572ffa18e020e85c1022ef29a656c53b7cd44b738e5187be94418986f32aff0 base.json
```
