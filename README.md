# Reproduce the review experiment

The reviewer ran the same files and commands against base `2fc5daf15e8db144722a1c9220e4094cfdd868d1` and head `48fc427cc1309dab303542c83d5e33c6a7a31484`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49028356799), run:

```sh
git worktree add --detach ../test-head 48fc427cc1309dab303542c83d5e33c6a7a31484
python3 experiment.py experiment.json ../test-head 48fc427cc1309dab303542c83d5e33c6a7a31484 c6930fd2552592e3fa667a852d9fc936c6263fcd59bb8d27c4af6d97fb9223d5 head.json
git worktree add --detach ../test-base 2fc5daf15e8db144722a1c9220e4094cfdd868d1
python3 experiment.py experiment.json ../test-base 2fc5daf15e8db144722a1c9220e4094cfdd868d1 c6930fd2552592e3fa667a852d9fc936c6263fcd59bb8d27c4af6d97fb9223d5 base.json
```
