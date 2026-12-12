# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `748fbd500de598d51f8bf475567181aab6d00f51`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49000918014), run:

```sh
git worktree add --detach ../test-head 748fbd500de598d51f8bf475567181aab6d00f51
python3 experiment.py experiment.json ../test-head 748fbd500de598d51f8bf475567181aab6d00f51 e39a618895b5c276bb8ca2a9fc4ba4608b5ccce87d6be5303a9a4ca7c7585438 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a e39a618895b5c276bb8ca2a9fc4ba4608b5ccce87d6be5303a9a4ca7c7585438 base.json
```
