# Reproduce the review experiment

The reviewer ran the same files and commands against base `069a53a5bb62a13b3ad681419e7ad5a87550131a` and head `2d7396a18c50b743c38a9e42b4b2f31be754465f`.
In a disposable checkout with the same toolchain as the [test jobs](https://github.com/margelo/nitro-ui/actions/runs/49013748643), run:

```sh
git worktree add --detach ../test-head 2d7396a18c50b743c38a9e42b4b2f31be754465f
python3 experiment.py experiment.json ../test-head 2d7396a18c50b743c38a9e42b4b2f31be754465f 6b37365d46d353d7f28a8eafec19f85fc21d6f3660c1d82c51b762d915a4acad head.json
git worktree add --detach ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a
python3 experiment.py experiment.json ../test-base 069a53a5bb62a13b3ad681419e7ad5a87550131a 6b37365d46d353d7f28a8eafec19f85fc21d6f3660c1d82c51b762d915a4acad base.json
```
