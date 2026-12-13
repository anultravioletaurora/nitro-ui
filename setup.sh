set -euxo pipefail
export CC=clang CXX=clang++
ROOT=$(pwd)
git submodule update --init --depth 1 packages/nitro-hermes/hermes
bun install --frozen-lockfile --ignore-scripts
# Other revision's Headers.ts, taken from the PR's public merge ref, so base and head run as alternating pairs on one machine.
mkdir -p .review-other/tree/packages/nitro-networking/src
CUR=$(git rev-parse HEAD)
echo "current=$CUR" > .review-other/info
if git fetch -q --depth=2 origin refs/pull/1430/merge; then
  P1=$(git rev-parse FETCH_HEAD^1); P2=$(git rev-parse FETCH_HEAD^2)
  echo "merge_base_parent=$P1" >> .review-other/info
  echo "merge_head_parent=$P2" >> .review-other/info
  if [ "$CUR" = "$P2" ]; then OTHER=$P1; ROLE=head; elif [ "$CUR" = "$P1" ]; then OTHER=$P2; ROLE=base; else OTHER=; ROLE=unknown; fi
else
  OTHER=; ROLE=unknown
fi
if [ -n "$OTHER" ]; then
  git show "$OTHER:packages/nitro-networking/src/Headers.ts" > .review-other/tree/packages/nitro-networking/src/Headers.ts
  echo "other=$OTHER" >> .review-other/info
  echo "role=$ROLE" >> .review-other/info
else
  cp packages/nitro-networking/src/Headers.ts .review-other/tree/packages/nitro-networking/src/Headers.ts
  echo "other=self" >> .review-other/info
  echo "role=$ROLE" >> .review-other/info
fi
cat .review-other/info
# Host Hermes build, same configuration as the JS performance CI job.
if command -v ninja >/dev/null; then GEN="-G Ninja"; else GEN=""; fi
cmake -S packages/nitro-hermes/hermes -B "$ROOT/.hermes-host" $GEN -DCMAKE_BUILD_TYPE=Release -DHERMES_ENABLE_INTL=OFF -DHERMES_ENABLE_TEST_SUITE=OFF -DHERMES_ENABLE_DEBUGGER=OFF
cmake --build "$ROOT/.hermes-host" --target shermes shermes_console hermesvm --parallel "$(nproc)"
test -x "$ROOT/.hermes-host/bin/shermes"