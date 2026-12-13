# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `0318ac55635ddf3779a5e2579ee6a001e61ffe13`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49086829239), run:

```sh
git worktree add --detach ../test-head 0318ac55635ddf3779a5e2579ee6a001e61ffe13
python3 experiment.py experiment.json ../test-head 0318ac55635ddf3779a5e2579ee6a001e61ffe13 ac9c720735341140a1ccb211dd0b0b290bf21efefe717819b7b805251d1e31c1 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a ac9c720735341140a1ccb211dd0b0b290bf21efefe717819b7b805251d1e31c1 base.json
```
