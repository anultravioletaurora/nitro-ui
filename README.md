# Reproduce the review experiment

The reviewer ran the same files and commands against base `92df87cd13411bf25da9bb073c538de72a6335bc` and head `0bf63f25e990691ad8d737521997e7ff9d4497b7`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49051353700), run:

```sh
git worktree add --detach ../test-head 0bf63f25e990691ad8d737521997e7ff9d4497b7
python3 experiment.py experiment.json ../test-head 0bf63f25e990691ad8d737521997e7ff9d4497b7 d8142af00aa51a0768088173947f769d43abaf46420c89bc89a3c352f915e56b head.json
git worktree add --detach ../test-base 92df87cd13411bf25da9bb073c538de72a6335bc
python3 experiment.py experiment.json ../test-base 92df87cd13411bf25da9bb073c538de72a6335bc d8142af00aa51a0768088173947f769d43abaf46420c89bc89a3c352f915e56b base.json
```
