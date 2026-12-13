# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `034b01d007e9d80d81d135449b50fbf44a47e5dd`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49087227945), run:

```sh
git worktree add --detach ../test-head 034b01d007e9d80d81d135449b50fbf44a47e5dd
python3 experiment.py experiment.json ../test-head 034b01d007e9d80d81d135449b50fbf44a47e5dd 47748e74125eec4a36ebbc101e022db559ee4a17778b404e4d5498e3aa0dc82d head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 47748e74125eec4a36ebbc101e022db559ee4a17778b404e4d5498e3aa0dc82d base.json
```
