# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `16b76a92403f86cdae071fc8ab43f8b168f3ad61`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49087187137), run:

```sh
git worktree add --detach ../test-head 16b76a92403f86cdae071fc8ab43f8b168f3ad61
python3 experiment.py experiment.json ../test-head 16b76a92403f86cdae071fc8ab43f8b168f3ad61 f45118cefd2407caff1630ae65f4e5aea2105db913fa2d6f629222b0c5a30432 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a f45118cefd2407caff1630ae65f4e5aea2105db913fa2d6f629222b0c5a30432 base.json
```
