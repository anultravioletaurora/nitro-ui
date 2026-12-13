# Reproduce the review experiment

The reviewer ran the same files and commands against base `e2d6d1802729245707a2d7436a360a8c859ace21` and head `05b47b6491d95ef24ce40a23a0e5eeaba3c517c6`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49085436720), run:

```sh
git worktree add --detach ../test-head 05b47b6491d95ef24ce40a23a0e5eeaba3c517c6
python3 experiment.py experiment.json ../test-head 05b47b6491d95ef24ce40a23a0e5eeaba3c517c6 a842915386d1646eaa1c0374f0e6482ef5eb16b77770bd671a2faf1672397313 head.json
git worktree add --detach ../test-base e2d6d1802729245707a2d7436a360a8c859ace21
python3 experiment.py experiment.json ../test-base e2d6d1802729245707a2d7436a360a8c859ace21 a842915386d1646eaa1c0374f0e6482ef5eb16b77770bd671a2faf1672397313 base.json
```
