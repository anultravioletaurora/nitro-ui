# Reproduce the review experiment

The reviewer ran the same files and commands against base `2fc5daf15e8db144722a1c9220e4094cfdd868d1` and head `48fc427cc1309dab303542c83d5e33c6a7a31484`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49028577511), run:

```sh
git worktree add --detach ../test-head 48fc427cc1309dab303542c83d5e33c6a7a31484
python3 experiment.py experiment.json ../test-head 48fc427cc1309dab303542c83d5e33c6a7a31484 4ba49b3ab4ce03cd570b1fd55e2fd8abfa1932270adc984efd1f3834b099c0dc head.json
git worktree add --detach ../test-base 2fc5daf15e8db144722a1c9220e4094cfdd868d1
python3 experiment.py experiment.json ../test-base 2fc5daf15e8db144722a1c9220e4094cfdd868d1 4ba49b3ab4ce03cd570b1fd55e2fd8abfa1932270adc984efd1f3834b099c0dc base.json
```
