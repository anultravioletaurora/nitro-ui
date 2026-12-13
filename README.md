# Reproduce the review experiment

The reviewer ran the same files and commands against base `8b59809a2c8c3e03183aebce07d9e77bfef9fa1d` and head `573a6c6e8d471c6cecc669ebe44ae9e867d5410f`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49089265200), run:

```sh
git worktree add --detach ../test-head 573a6c6e8d471c6cecc669ebe44ae9e867d5410f
python3 experiment.py experiment.json ../test-head 573a6c6e8d471c6cecc669ebe44ae9e867d5410f 8559cf931e7aed5a7fabe56d9f33af126d81799c0502990bd724e46043d397cd head.json
git worktree add --detach ../test-base 8b59809a2c8c3e03183aebce07d9e77bfef9fa1d
python3 experiment.py experiment.json ../test-base 8b59809a2c8c3e03183aebce07d9e77bfef9fa1d 8559cf931e7aed5a7fabe56d9f33af126d81799c0502990bd724e46043d397cd base.json
```
