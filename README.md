# Reproduce the review experiment

The reviewer ran the same files and commands against base `b4bccd12b2abb2757597f509ff79e34f2e2798a1` and head `6abbc65baa20027bc1793fdcc8848d634122cc1e`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49131650272), run:

```sh
git worktree add --detach ../test-head 6abbc65baa20027bc1793fdcc8848d634122cc1e
python3 experiment.py experiment.json ../test-head 6abbc65baa20027bc1793fdcc8848d634122cc1e f059a0e86cb9ee49cba05d1916f43345522059ac3c41ef5a0c28ab5b5668d4d5 head.json
git worktree add --detach ../test-base b4bccd12b2abb2757597f509ff79e34f2e2798a1
python3 experiment.py experiment.json ../test-base b4bccd12b2abb2757597f509ff79e34f2e2798a1 f059a0e86cb9ee49cba05d1916f43345522059ac3c41ef5a0c28ab5b5668d4d5 base.json
```
