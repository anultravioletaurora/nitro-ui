# Reproduce the review experiment

The reviewer ran the same files and commands against base `ca6a44ba29e74244fe7563f998613d38e93ede13` and head `85ccd4d095f5de6849224f34379ebee91fa5bd6a`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49128545977), run:

```sh
git worktree add --detach ../test-head 85ccd4d095f5de6849224f34379ebee91fa5bd6a
python3 experiment.py experiment.json ../test-head 85ccd4d095f5de6849224f34379ebee91fa5bd6a 7cd0ea133846fb17897e34b158a3caa8352370c5ef3aec2e4320489d7794d3a6 head.json
git worktree add --detach ../test-base ca6a44ba29e74244fe7563f998613d38e93ede13
python3 experiment.py experiment.json ../test-base ca6a44ba29e74244fe7563f998613d38e93ede13 7cd0ea133846fb17897e34b158a3caa8352370c5ef3aec2e4320489d7794d3a6 base.json
```
