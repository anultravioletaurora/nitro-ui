# Reproduce the review experiment

The reviewer ran the same files and commands against base `ba2b2d91aabde1fe418e4933c4ded8c5afb7c882` and head `cf138584aab20098f14eb65df707162ad41d058d`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49052363185), run:

```sh
git worktree add --detach ../test-head cf138584aab20098f14eb65df707162ad41d058d
python3 experiment.py experiment.json ../test-head cf138584aab20098f14eb65df707162ad41d058d 38d5a4ea9d9624f572005b47533ca8620f0c9c3f59706e8e5191709f22e4f670 head.json
git worktree add --detach ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882
python3 experiment.py experiment.json ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882 38d5a4ea9d9624f572005b47533ca8620f0c9c3f59706e8e5191709f22e4f670 base.json
```
