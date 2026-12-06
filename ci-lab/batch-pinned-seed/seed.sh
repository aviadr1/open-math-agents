#!/usr/bin/env bash
# Populate only the common, trusted upstream reduction prefix. No submission is read or run.
set -euo pipefail
export PATH="$ELAN_HOME/bin:$PATH"
module=OMAReductions.R_Erdos1052_erdos_1052_R1_H2_R1_H1_R2
cd "$OMA_FC"
original="$RUNNER_TEMP/lakefile.before"
cp lakefile.toml "$original"
trap 'cp "$original" lakefile.toml' EXIT
# Reuse the pinned checker's exact library options, including historical autoImplicit settings.
sed -n '/^configure_library() {/,/^}/p' "$WS/tools/check.sh" > "$RUNNER_TEMP/library.sh"
source "$RUNNER_TEMP/library.sh"
ROOT="$WS"
mkdir -p "$WS/reductions" "$WS/statements"
configure_library reductions OMAReductions
configure_library statements OMAStatements
lean --run "$WS/tools/oma_stage.lean" "$WS" "$module" --git
lake build "$module"
lake build --no-build "$module"
