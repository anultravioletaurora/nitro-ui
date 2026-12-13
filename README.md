# Reproduce the review experiment

The reviewer ran the same files and commands against base `ba2b2d91aabde1fe418e4933c4ded8c5afb7c882` and head `798e970a9fe7593c3f1632a5136e8004c578cbb5`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49050359222), run:

```sh
git worktree add --detach ../test-head 798e970a9fe7593c3f1632a5136e8004c578cbb5
python3 experiment.py experiment.json ../test-head 798e970a9fe7593c3f1632a5136e8004c578cbb5 e36b518495e50f1536a4241815152f56c54e6ceccff2b6b778d3fd922bc37dbe head.json
git worktree add --detach ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882
python3 experiment.py experiment.json ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882 e36b518495e50f1536a4241815152f56c54e6ceccff2b6b778d3fd922bc37dbe base.json
```
