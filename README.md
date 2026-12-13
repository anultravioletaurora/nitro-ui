# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `b57963c60e26574372b54629d6db7b499f8daeaa`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49086520926), run:

```sh
git worktree add --detach ../test-head b57963c60e26574372b54629d6db7b499f8daeaa
python3 experiment.py experiment.json ../test-head b57963c60e26574372b54629d6db7b499f8daeaa 88186201d1e5fd23b458eabf8c9f9c33f6c67030b7e5c4508012d9938f22c64d head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 88186201d1e5fd23b458eabf8c9f9c33f6c67030b7e5c4508012d9938f22c64d base.json
```
