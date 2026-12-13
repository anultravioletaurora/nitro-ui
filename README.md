# Reproduce the review experiment

The reviewer ran the same files and commands against base `ba2b2d91aabde1fe418e4933c4ded8c5afb7c882` and head `5ee8867832524f255b66cbef830b6e81e1e2201b`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49050114301), run:

```sh
git worktree add --detach ../test-head 5ee8867832524f255b66cbef830b6e81e1e2201b
python3 experiment.py experiment.json ../test-head 5ee8867832524f255b66cbef830b6e81e1e2201b 2174c249ee1445d4d44f3fc14187c0daa1a63f6ab5e25757234a59eb520160b5 head.json
git worktree add --detach ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882
python3 experiment.py experiment.json ../test-base ba2b2d91aabde1fe418e4933c4ded8c5afb7c882 2174c249ee1445d4d44f3fc14187c0daa1a63f6ab5e25757234a59eb520160b5 base.json
```
