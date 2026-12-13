# Reproduce the review experiment

The reviewer ran the same files and commands against base `e340244bdcdf11e253101be0777131073d911b2a` and head `449db83caa0e8062ad536babb640acf7f731de38`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49104255645), run:

```sh
git worktree add --detach ../test-head 449db83caa0e8062ad536babb640acf7f731de38
python3 experiment.py experiment.json ../test-head 449db83caa0e8062ad536babb640acf7f731de38 edd292fca7feb533e3d2a222e3d45802a0c4c79f595dd6dd18751e64bd5708d6 head.json
git worktree add --detach ../test-base e340244bdcdf11e253101be0777131073d911b2a
python3 experiment.py experiment.json ../test-base e340244bdcdf11e253101be0777131073d911b2a edd292fca7feb533e3d2a222e3d45802a0c4c79f595dd6dd18751e64bd5708d6 base.json
```
