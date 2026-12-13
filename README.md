# Reproduce the review experiment

The reviewer ran the same files and commands against base `ba2b2d91aabde1fe418e4933c4ded8c5afb7c882` and head `92df87cd13411bf25da9bb073c538de72a6335bc`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49051313782), run:

```sh
git worktree add --detach ../test-head 92df87cd13411bf25da9bb073c538de72a6335bc
python3 experiment.py experiment.json ../test-head 92df87cd13411bf25da9bb073c538de72a6335bc 1e40c437e6a1464c43bfab6c9f9033a85364244a6bc572727539f564e7be2a04 head.json
git worktree add --detach ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882
python3 experiment.py experiment.json ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882 1e40c437e6a1464c43bfab6c9f9033a85364244a6bc572727539f564e7be2a04 base.json
```
