# Reproduce the review experiment

The reviewer ran the same files and commands against base `ba2b2d91aabde1fe418e4933c4ded8c5afb7c882` and head `07289e65a9a5b73eec7da30bd77046658391a1ab`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49052867207), run:

```sh
git worktree add --detach ../test-head 07289e65a9a5b73eec7da30bd77046658391a1ab
python3 experiment.py experiment.json ../test-head 07289e65a9a5b73eec7da30bd77046658391a1ab 43e5a4b511b435f4d94de73b03d638f72bc2fa640bc4b6c6baa2b7c0ed1c3a16 head.json
git worktree add --detach ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882
python3 experiment.py experiment.json ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882 43e5a4b511b435f4d94de73b03d638f72bc2fa640bc4b6c6baa2b7c0ed1c3a16 base.json
```
