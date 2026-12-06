#!/usr/bin/env bash
set -euo pipefail
export PATH="$ELAN_HOME/bin:$PATH"
git init -q "$WS"
git -C "$WS" remote add origin https://github.com/lefttosolve2/open-math-agents
git -C "$WS" config remote.origin.promisor true
git -C "$WS" config remote.origin.partialclonefilter blob:none
git -C "$WS" fetch -q --no-tags --filter=blob:none --depth=1 origin "$PARENT"
git -C "$WS" sparse-checkout set tools data reductions statements
git -C "$WS" checkout -q --detach "$PARENT"
cd "$OMA_FC"
mapfile -t modules < "$WS/tools/lean_warm_modules.txt"
for module in "${modules[@]}"; do lake build "$module"; done
lake build --no-build "${modules[@]}"
