# Reproduce the review experiment

The reviewer ran the same files and commands against base `58e3cc82e06a1f616f80cc3f04f77d737d7728fe` and head `bc88f6c0edc677097e512210ddafa39df1822c9e`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49027539680), run:

```sh
git worktree add --detach ../test-head bc88f6c0edc677097e512210ddafa39df1822c9e
python3 experiment.py experiment.json ../test-head bc88f6c0edc677097e512210ddafa39df1822c9e 6a24f3d7faae7a625a58d71c94c6f97ad54b29e81dd21b5db8f98ace070f80b8 head.json
git worktree add --detach ../test-base 58e3cc82e06a1f616f80cc3f04f77d737d7728fe
python3 experiment.py experiment.json ../test-base 58e3cc82e06a1f616f80cc3f04f77d737d7728fe 6a24f3d7faae7a625a58d71c94c6f97ad54b29e81dd21b5db8f98ace070f80b8 base.json
```
