# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `89cd22f679364ca2f735cb7d4b9e2b7cdb9f987a`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49089470262), run:

```sh
git worktree add --detach ../test-head 89cd22f679364ca2f735cb7d4b9e2b7cdb9f987a
python3 experiment.py experiment.json ../test-head 89cd22f679364ca2f735cb7d4b9e2b7cdb9f987a 7a119cb9819aa20190e3e0e6fb666894570fb9d948dd8660536af508178cfd42 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 7a119cb9819aa20190e3e0e6fb666894570fb9d948dd8660536af508178cfd42 base.json
```
