# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `0318ac55635ddf3779a5e2579ee6a001e61ffe13`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49088694096), run:

```sh
git worktree add --detach ../test-head 0318ac55635ddf3779a5e2579ee6a001e61ffe13
python3 experiment.py experiment.json ../test-head 0318ac55635ddf3779a5e2579ee6a001e61ffe13 98f5fddf6a9ea2bab0e373f94388639785d17d871be73bbe65aa5fe9617c83d4 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 98f5fddf6a9ea2bab0e373f94388639785d17d871be73bbe65aa5fe9617c83d4 base.json
```
