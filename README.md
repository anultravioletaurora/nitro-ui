# Reproduce the review experiment

The reviewer ran the same files and commands against base `ba2b2d91aabde1fe418e4933c4ded8c5afb7c882` and head `1178b44ee52ae51bc605e4f4e401e6ed6ce0290f`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49045594780), run:

```sh
git worktree add --detach ../test-head 1178b44ee52ae51bc605e4f4e401e6ed6ce0290f
python3 experiment.py experiment.json ../test-head 1178b44ee52ae51bc605e4f4e401e6ed6ce0290f 8a19a3fc94c0afff18d2eba4f38def4087f0d3cbd8d0f72b921df7c4eeb72a1e head.json
git worktree add --detach ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882
python3 experiment.py experiment.json ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882 8a19a3fc94c0afff18d2eba4f38def4087f0d3cbd8d0f72b921df7c4eeb72a1e base.json
```
