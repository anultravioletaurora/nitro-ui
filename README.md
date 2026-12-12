# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `f745c767caa0a006afe400444dc826f61d0e4528`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49015644853), run:

```sh
git worktree add --detach ../test-head f745c767caa0a006afe400444dc826f61d0e4528
python3 experiment.py experiment.json ../test-head f745c767caa0a006afe400444dc826f61d0e4528 dc89c2f573b416fc1b95c0f17872e1bfdabbf8188c0116f51fcbc4e887759a85 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a dc89c2f573b416fc1b95c0f17872e1bfdabbf8188c0116f51fcbc4e887759a85 base.json
```
