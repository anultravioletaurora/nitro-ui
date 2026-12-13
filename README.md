# Reproduce the review experiment

The reviewer ran the same files and commands against base `85ccd4d095f5de6849224f34379ebee91fa5bd6a` and head `6cd53784284eb1b2a3b5aea1d97096db5466066d`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49131586653), run:

```sh
git worktree add --detach ../test-head 6cd53784284eb1b2a3b5aea1d97096db5466066d
python3 experiment.py experiment.json ../test-head 6cd53784284eb1b2a3b5aea1d97096db5466066d ee456c8d4816d88cffe84604ca73ec4fd55294afc7af571239f1badca3e47765 head.json
git worktree add --detach ../test-base 85ccd4d095f5de6849224f34379ebee91fa5bd6a
python3 experiment.py experiment.json ../test-base 85ccd4d095f5de6849224f34379ebee91fa5bd6a ee456c8d4816d88cffe84604ca73ec4fd55294afc7af571239f1badca3e47765 base.json
```
