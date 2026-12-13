# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `0318ac55635ddf3779a5e2579ee6a001e61ffe13`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49086111923), run:

```sh
git worktree add --detach ../test-head 0318ac55635ddf3779a5e2579ee6a001e61ffe13
python3 experiment.py experiment.json ../test-head 0318ac55635ddf3779a5e2579ee6a001e61ffe13 39528514ab9c8ed652da7138ef3d2399aad534c8d912b16f56e8747be26dc264 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 39528514ab9c8ed652da7138ef3d2399aad534c8d912b16f56e8747be26dc264 base.json
```
