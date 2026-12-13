set +e +o pipefail
E="${EVIDENCE_DIR:-/tmp/evidence}"; mkdir -p "$E"
echo '== Bun smoke check of all cases =='
bun scripts/performance/js/smoke-check.ts > "$E/bun-smoke.log" 2>&1; bs=$?
(grep -v '^ok ' "$E/bun-smoke.log" | head -n 40) || true
echo "bun smoke exit=$bs"
echo '== Static Hermes run, head vs head, 1 round =='
start=$(date +%s)
bun scripts/performance/js/run.ts --base . --shermes "$PWD/.hermes-host/bin/shermes" --rounds 1 > "$E/shermes-run.log" 2>&1; rs=$?
end=$(date +%s)
echo "run.ts exit=$rs wall=$((end-start))s"
rows=$(grep -c '^| ' "$E/shermes-run.log" || true)
cannot=$(grep -c 'cannot run' "$E/shermes-run.log" || true)
echo "report_rows=$rows cannot_run_rows=$cannot"
(grep -iE 'error|exited with|did not complete|Missing|Unexpected' "$E/shermes-run.log" | head -n 20) || true
echo '--- verdict ---'
(grep -E 'No compared case|Slower than|Not compared' "$E/shermes-run.log") || true
echo '--- report (first 20 rows) ---'
(grep '^| ' "$E/shermes-run.log" | head -n 22) || true
fail=0
[ "$bs" -ne 0 ] && fail=1
[ "$rs" -ne 0 ] && fail=1
[ "${cannot:-0}" -ne 0 ] && fail=1
exit $fail