E="${EVIDENCE_DIR:-/tmp/evidence}"; mkdir -p "$E"
echo '== Bun smoke check of all cases =='
bun scripts/performance/js/smoke-check.ts > "$E/bun-smoke.log" 2>&1; bs=$?
grep -v '^ok ' "$E/bun-smoke.log" | head -n 40
echo "bun smoke exit=$bs"
echo '== Static Hermes run, head vs head, 1 round =='
start=$(date +%s)
bun scripts/performance/js/run.ts --base . --shermes "$PWD/.hermes-host/bin/shermes" --rounds 1 > "$E/shermes-run.log" 2>&1; rs=$?
end=$(date +%s)
echo "run.ts exit=$rs wall=$((end-start))s"
grep -iE 'error|cannot|fail|throw|Missing|Unexpected|Unknown' "$E/shermes-run.log" | head -n 30
echo '--- tail of report ---'
tail -n 75 "$E/shermes-run.log"
exit $(( bs != 0 || rs != 0 ))