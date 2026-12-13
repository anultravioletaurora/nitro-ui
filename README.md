# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `64b197f9b8c4e7fc0966d8236ef2942c28bbd450`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49084613305), run:

```sh
git worktree add --detach ../test-head 64b197f9b8c4e7fc0966d8236ef2942c28bbd450
python3 experiment.py experiment.json ../test-head 64b197f9b8c4e7fc0966d8236ef2942c28bbd450 9d9bb22978222b4e9bf768ab50f5e1ffe1d3982db27c75f9148972f87f986954 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 9d9bb22978222b4e9bf768ab50f5e1ffe1d3982db27c75f9148972f87f986954 base.json
```
