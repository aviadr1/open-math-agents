"""Instrument the pinned batch worker's commit entry point for a fork-only replay."""
from pathlib import Path
import sys
src, dst = map(Path, sys.argv[1:])
worker = src.read_text()
def replace(old, new):
    global worker
    assert worker.count(old) == 1, old
    worker = worker.replace(old, new)
replace('  mkdir -p "$W/root/reductions" "$W/root/statements" || return 1', '''  if [[ -n $paths ]]; then
    mapfile -t requested <<< "$paths"
    # This experiment pins HEAD for the whole batch. A failed tree read must fall back.
    present=$(git --literal-pathspecs -C "$WS" ls-tree --name-only HEAD -- "${requested[@]}") || return 1
    if [[ -n $present ]]; then
      mapfile -t selected <<< "$present"
      git --literal-pathspecs -C "$WS" restore --ignore-skip-worktree-bits --source=HEAD --worktree -- "${selected[@]}" || return 1
    fi
  fi
  mkdir -p "$WS/reductions" "$WS/statements" "$W/root/reductions" "$W/root/statements" || return 1''')
replace('local W="$1" F="$2" paths path', 'local W="$1" F="$2" paths path present; local -a requested selected')
replace('local W="$1" PR="$2" M="$3" ST F module', 'local W="$1" PR="$2" M="$3" ST F module closure_ready=0')
anchor='        if [[ $module == Mathlib || $module == FormalConjectures.* ]]; then return 1; fi'
replace(anchor,anchor+'''
        # Upstream's header parser restores merged sources from this trusted Git tree.
        # The private writable directories receive its output. Only its source fetches
        # are reused by the worker. Compilation and the audit still run in bubblewrap.
        mkdir -p "$W/header/OMAReductions" "$W/header/OMAStatements"
        if [[ ${PROBE_FORCE_FALLBACK:-0} == 0 ]] && (cd "$W/header" &&
          ELAN_TOOLCHAIN="$(cat "$OMA_FC/lean-toolchain")" timeout 90 "$ELAN_HOME/bin/lean" \
            --run "$WS/tools/oma_stage.lean" "$WS" "$module" --git) >&2; then closure_ready=1; fi''')
anchor='    if rm -rf "$W/root/reductions" "$W/root/statements" &&'
replace(anchor,'''    if [[ $closure_ready == 0 ]]; then
      echo 'probe: full checkout fallback' >&2
      git -C "$WS" sparse-checkout add reductions statements || {
        echo '{"verdict":"fault","reason":"could not materialize trusted checkout"}' > "$W/verdict.json"; return 0; }
    fi
'''+anchor)
dst.write_text(worker)
