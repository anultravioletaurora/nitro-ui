# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `025512ba595f529045058706065f7f2f4b44b17b`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/48985060320), run:

```sh
git worktree add --detach ../test-head 025512ba595f529045058706065f7f2f4b44b17b
python3 experiment.py experiment.json ../test-head 025512ba595f529045058706065f7f2f4b44b17b 6a8769f919fa548129dc810458245904e227ed52c74537bdd684e22e8a81478e head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 6a8769f919fa548129dc810458245904e227ed52c74537bdd684e22e8a81478e base.json
```
