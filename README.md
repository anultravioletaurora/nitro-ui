# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `5e4b68f463d7c8c3e62dadc276c13075d8f1ba40`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49086048852), run:

```sh
git worktree add --detach ../test-head 5e4b68f463d7c8c3e62dadc276c13075d8f1ba40
python3 experiment.py experiment.json ../test-head 5e4b68f463d7c8c3e62dadc276c13075d8f1ba40 31a4d3abfabb87dd3902f0e66aaf826fdc2720498d85799213dc634c1fbcbe01 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 31a4d3abfabb87dd3902f0e66aaf826fdc2720498d85799213dc634c1fbcbe01 base.json
```
