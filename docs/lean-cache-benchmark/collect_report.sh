#!/usr/bin/env bash
# Usage: bash collect_report.sh RUN_ID PAIR_COUNT OUTPUT_DIRECTORY
set -euo pipefail
run_id=$1
pair_count=$2
output_dir=$3
gates=()
for (( pair=0; pair<pair_count; pair++ )); do
    gates+=(--gate "pair $pair / tree" --gate "pair $pair / image")
done
ci-esta report --repository aviadr1/open-math-agents --run-id "$run_id" \
    --run-attempt 1 --critical-path "${gates[@]}" --output-dir "$output_dir"
