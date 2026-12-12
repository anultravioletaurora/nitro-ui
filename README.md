# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `a5dac4ec87a32579394e87ee29445d97466fdb78`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49014165552), run:

```sh
git worktree add --detach ../test-head a5dac4ec87a32579394e87ee29445d97466fdb78
python3 experiment.py experiment.json ../test-head a5dac4ec87a32579394e87ee29445d97466fdb78 2f52109a32d44929db44616d246dc4e5e3ae491210ca50c4449cca3b301dc2ba head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 2f52109a32d44929db44616d246dc4e5e3ae491210ca50c4449cca3b301dc2ba base.json
```
