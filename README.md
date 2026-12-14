# Reproduce the review experiment

The reviewer ran the same files and commands against base `b57d6576f84948e75253603cbe5ef34d41b68e0b` and head `9056cf9b069617e598057b5cd95d74522a3d0c70`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49182127752), run:

```sh
git worktree add --detach ../test-head 9056cf9b069617e598057b5cd95d74522a3d0c70
python3 experiment.py experiment.json ../test-head 9056cf9b069617e598057b5cd95d74522a3d0c70 2c274bb577aa4c77b96954da34706d43323711e07a8dbe999ba950e4e47c9570 head.json
git worktree add --detach ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b
python3 experiment.py experiment.json ../test-base b57d6576f84948e75253603cbe5ef34d41b68e0b 2c274bb577aa4c77b96954da34706d43323711e07a8dbe999ba950e4e47c9570 base.json
```
