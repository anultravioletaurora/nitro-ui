# Reproduce the review experiment

The reviewer ran the same files and commands against base `9a655d46599db7a2c2ad3b699f7dac803cada39d` and head `acb63511ea93f146c6328ee37b10d332a193025e`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49182801838), run:

```sh
git worktree add --detach ../test-head acb63511ea93f146c6328ee37b10d332a193025e
python3 experiment.py experiment.json ../test-head acb63511ea93f146c6328ee37b10d332a193025e 6d92f98d7502d33e1699458d3923ba5f557dc5a9cb85c3ace22ddad23aaa4c03 head.json
git worktree add --detach ../test-base 9a655d46599db7a2c2ad3b699f7dac803cada39d
python3 experiment.py experiment.json ../test-base 9a655d46599db7a2c2ad3b699f7dac803cada39d 6d92f98d7502d33e1699458d3923ba5f557dc5a9cb85c3ace22ddad23aaa4c03 base.json
```
