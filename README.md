# Reproduce the review experiment

The reviewer ran the same files and commands against base `1178b44ee52ae51bc605e4f4e401e6ed6ce0290f` and head `94092291a441b2e039478302e1b3f7223345aaa4`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49047178526), run:

```sh
git worktree add --detach ../test-head 94092291a441b2e039478302e1b3f7223345aaa4
python3 experiment.py experiment.json ../test-head 94092291a441b2e039478302e1b3f7223345aaa4 83f161d72a4946326572a582ea33a32a6aa6c59380c449b24a13db606e0e10d3 head.json
git worktree add --detach ../test-base 1178b44ee52ae51bc605e4f4e401e6ed6ce0290f
python3 experiment.py experiment.json ../test-base 1178b44ee52ae51bc605e4f4e401e6ed6ce0290f 83f161d72a4946326572a582ea33a32a6aa6c59380c449b24a13db606e0e10d3 base.json
```
