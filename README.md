# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `27949c420cdab78c0045ce21f6b6ef3bc54f8de1`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49014301888), run:

```sh
git worktree add --detach ../test-head 27949c420cdab78c0045ce21f6b6ef3bc54f8de1
python3 experiment.py experiment.json ../test-head 27949c420cdab78c0045ce21f6b6ef3bc54f8de1 08937812b98b4a44eb4bbe5b173a711eda4dbc718e61aa22939a8e63c359cf78 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 08937812b98b4a44eb4bbe5b173a711eda4dbc718e61aa22939a8e63c359cf78 base.json
```
