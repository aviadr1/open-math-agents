#!/usr/bin/env bash
# Replay only the trusted worker's check phases. Publish and credit are outside this harness.
set -euo pipefail
export PATH="$ELAN_HOME/bin:$PATH"
mkdir -p "$BC"
arm=$1
src=$(cd "$(dirname "$0")" && pwd)
PR=215671
LANES=3
START=1a788948d4d4d28c200f6e8a6218740e9998ffd1
if [[ $arm == candidate ]]; then
  START=adb528764a9de7d47289dece481070bc024642a2
  export OMA_BATCH_SPARSE_SOURCES=1
fi
git init -q "$WS"
G=(git -C "$WS")
"${G[@]}" remote add origin https://github.com/aviadr1/open-math-agents
"${G[@]}" config remote.origin.promisor true
"${G[@]}" config remote.origin.partialclonefilter blob:none
"${G[@]}" fetch -q --no-tags --filter=blob:none --depth=1 origin "$START"
head=$(cat "$src/batch-head")
"${G[@]}" fetch -q --no-tags --filter=blob:none --depth=1 https://github.com/lefttosolve2/open-math-agents "$head"
CHECK="$WS/tools/batch_check.sh"
TOO_MANY=0 CREDIT_ONLY=0 SAVED=0 N=0
declare -a KIND PATHS BLOB VERDICT REASON
while read -r path blob; do
  [[ $("${G[@]}" rev-parse "$head:$path") == "$blob" ]]
  PATHS+=("$path"); KIND+=("${path%%/*}"); BLOB+=("$blob"); VERDICT+=(""); REASON+=("")
  N=$((N+1))
done < <(jq -r '.[]|[.path,.sha]|@tsv' "$src/input.json")
[[ $N == 7 ]]
cd "$OMA_FC"
mapfile -t modules < <("${G[@]}" show "$START:tools/lean_warm_modules.txt")
[[ ${#modules[@]} == 4 ]]
for mod in "${modules[@]}"; do lake build "$mod"; done
lake build --no-build "${modules[@]}"
cd "$WS"
log() { echo "$*"; }
die() { echo "$*" >&2; exit 1; }
start=$(date +%s%N)
areas=(tools data)
if [[ $arm == eager ]]; then areas+=(reductions statements); fi
"${G[@]}" sparse-checkout set "${areas[@]}"
"${G[@]}" checkout -q --detach "$START"
checkout=$(date +%s%N)
sed -n '/^with_files() {/,/^# --- land the accepted files/{ /^# --- land the accepted files/!p; }' "$WS/tools/batch_pr.sh" > "$BC/check-phase.sh"
grep -q '^TIP=\$START$' "$BC/check-phase.sh"
# batch_pr.sh uses set -uo pipefail: a lint-only verdict has no timing line.
set +e
source "$BC/check-phase.sh"
set -e
finish=$(date +%s%N)
python3 - "$BC" "$src/input.json" "$arm" "$start" "$checkout" "$finish" <<'PY'
import json,sys,os
from pathlib import Path
w=Path(sys.argv[1])
files=json.loads(Path(sys.argv[2]).read_text())
verdicts={}
for i,x in enumerate(files):
    d=json.loads((w/f'v.{i}.json').read_text())
    assert d['verdict'] in {'accepted','rejected'},d
    verdicts[x['path']]=[d['verdict'],d['reason']]
a,b,c=map(int,sys.argv[4:])
print('IMPACT_RESULT '+json.dumps(dict(arm=sys.argv[3],pair=os.environ['PAIR'],checkout_s=round((b-a)/1e9,3),total_s=round((c-a)/1e9,3),files=verdicts)))
PY
