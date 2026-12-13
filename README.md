# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `b4ce2f59e437f960345188645778f479f8c113ac`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49086446001), run:

```sh
git worktree add --detach ../test-head b4ce2f59e437f960345188645778f479f8c113ac
python3 experiment.py experiment.json ../test-head b4ce2f59e437f960345188645778f479f8c113ac 0fbdfd7776c17b4f767c9a0f96b22d5f61a45346543f3e321d851cb43f8fc029 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 0fbdfd7776c17b4f767c9a0f96b22d5f61a45346543f3e321d851cb43f8fc029 base.json
```
