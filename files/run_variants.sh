#!/usr/bin/env bash
set -u
BUN="$HOME/.bun/bin/bun"
[ -x "$BUN" ] || BUN=bun
EVIDENCE_DIR="${EVIDENCE_DIR:-/tmp/evidence}"
mkdir -p "$EVIDENCE_DIR"
cd packages/nitro-ui-renderer
echo "bun version: $($BUN --version)"
run() {
  local name="$1"; shift
  "$@" > "$EVIDENCE_DIR/$name.log" 2>&1
  local code=$?
  local summary
  summary=$(grep -E '^ *[0-9]+ (pass|fail)' "$EVIDENCE_DIR/$name.log" | tr -s ' ' | tr '\n' ' ')
  echo "$name: exit=$code $summary"
  grep -E '^\(fail\)' "$EVIDENCE_DIR/$name.log" | head -5
}
run ci_isolate "$BUN" run test
run full_plain "$BUN" test
run work_then_recycling "$BUN" test ./test/list-work.test.tsx ./test/list-recycling.test.tsx
run recycling_then_work "$BUN" test ./test/list-recycling.test.tsx ./test/list-work.test.tsx
run work_alone "$BUN" test ./test/list-work.test.tsx
run recycling_alone "$BUN" test ./test/list-recycling.test.tsx
run both_isolate "$BUN" test --isolate ./test/list-recycling.test.tsx ./test/list-work.test.tsx
