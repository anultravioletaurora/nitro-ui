# Reproduce the review experiment

The reviewer ran the same files and commands against base `b57d6576f84948e75253603cbe5ef34d41b68e0b` and head `b4bccd12b2abb2757597f509ff79e34f2e2798a1`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49128765867), run:

```sh
git worktree add --detach ../test-head b4bccd12b2abb2757597f509ff79e34f2e2798a1
python3 experiment.py experiment.json ../test-head b4bccd12b2abb2757597f509ff79e34f2e2798a1 2d1f836a0a398bc3e1408c3f3600bc27cd5ba1f7f155599d38701b1eb907fc15 head.json
git worktree add --detach ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b
python3 experiment.py experiment.json ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b 2d1f836a0a398bc3e1408c3f3600bc27cd5ba1f7f155599d38701b1eb907fc15 base.json
```
