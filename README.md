# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `2200856ad9470d3b0db287c922880b2b1ed63147`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49088165368), run:

```sh
git worktree add --detach ../test-head 2200856ad9470d3b0db287c922880b2b1ed63147
python3 experiment.py experiment.json ../test-head 2200856ad9470d3b0db287c922880b2b1ed63147 cbc456991feec310c9a9f277915e0c61c541d2741f98806320f18d70fee73797 head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a cbc456991feec310c9a9f277915e0c61c541d2741f98806320f18d70fee73797 base.json
```
