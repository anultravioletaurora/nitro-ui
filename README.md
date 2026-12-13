# Reproduce the review experiment

The reviewer ran the same files and commands against base `d7639c13919d23ce001461dfec1234d1d3abdbac` and head `5fb25087dc6c844f102dfa47db3e7e78464a2a76`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49135323705), run:

```sh
git worktree add --detach ../test-head 5fb25087dc6c844f102dfa47db3e7e78464a2a76
python3 experiment.py experiment.json ../test-head 5fb25087dc6c844f102dfa47db3e7e78464a2a76 fd5c9f4f96bf2083a5653347b4db56993b80cadb2279a172422dd610aaec70f0 head.json
git worktree add --detach ../test-base d7639c13919d23ce001461dfec1234d1d3abdbac
python3 experiment.py experiment.json ../test-base d7639c13919d23ce001461dfec1234d1d3abdbac fd5c9f4f96bf2083a5653347b4db56993b80cadb2279a172422dd610aaec70f0 base.json
```
