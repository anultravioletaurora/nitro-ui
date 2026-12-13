# Reproduce the review experiment

The reviewer ran the same files and commands against base `90b9c2bc6a5402d1238ef555dd681192e92ff45f` and head `1da56e03d9f1c4a88d1408ce03a862336d026dda`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49052634032), run:

```sh
git worktree add --detach ../test-head 1da56e03d9f1c4a88d1408ce03a862336d026dda
python3 experiment.py experiment.json ../test-head 1da56e03d9f1c4a88d1408ce03a862336d026dda 244d0f6f00985f99c68e8c2c593f4b5491b83c63648a4593e6b2f8f97b0b8bc8 head.json
git worktree add --detach ../test-base 90b9c2bc6a5402d1238ef555dd681192e92ff45f
python3 experiment.py experiment.json ../test-base 90b9c2bc6a5402d1238ef555dd681192e92ff45f 244d0f6f00985f99c68e8c2c593f4b5491b83c63648a4593e6b2f8f97b0b8bc8 base.json
```
