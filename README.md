# Reproduce the review experiment

The reviewer ran the same files and commands against base `ba2b2d91aabde1fe418e4933c4ded8c5afb7c882` and head `a5ffab720bc9a7228a1241dde65ff55ac867222f`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49050689413), run:

```sh
git worktree add --detach ../test-head a5ffab720bc9a7228a1241dde65ff55ac867222f
python3 experiment.py experiment.json ../test-head a5ffab720bc9a7228a1241dde65ff55ac867222f 1a4cdfaf93136c391b711296ab8254215a0e60550bfaa9655ed9494b1b2ae8ba head.json
git worktree add --detach ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882
python3 experiment.py experiment.json ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882 1a4cdfaf93136c391b711296ab8254215a0e60550bfaa9655ed9494b1b2ae8ba base.json
```
