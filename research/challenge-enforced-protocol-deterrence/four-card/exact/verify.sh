#!/usr/bin/env bash
# Replay with a cached checkout of the pinned Mathlib. Optionally supply the
# reference Lean file as argument two to replay without fetching its source.
set -euo pipefail

src=$(cd "$(dirname "$0")" && pwd)
mathlib=$(cd "${1:?Usage: verify.sh MATHLIB_CHECKOUT [REFERENCE_STATEMENT]}" && pwd)
rev=0df444a360eaa60ab8c11dca51a86af692955474
if [[ $(git -C "$mathlib" rev-parse HEAD) != "$rev" ]]; then
  echo "Expected Mathlib commit $rev" >&2
  exit 1
fi

work=$(mktemp -d)
trap 'rm -rf -- "$work"' EXIT
if [[ -n ${2:-} ]]; then
  cp "$2" "$work/ProtocolStatement.lean"
else
  curl -fsSL --retry 2 'https://raw.githubusercontent.com/aviadr1/game-theory-lean/7cc685173fc86103061b3937f1ac6fa5b303a048/docs/lefttosolve/statements/challenge-enforced-protocol-deterrence.lean' -o "$work/ProtocolStatement.lean"
fi
(cd "$work" && echo '171d704691b87303b9bcbad9deae44523486e57ed0695c81c7368c41af307635  ProtocolStatement.lean' | sha256sum -c -)
cp "$src/Disproof.lean" "$src/BountyThreshold.lean" "$src/ZeroBountySignals.lean" "$work/"
cat > "$work/Audit.lean" <<'LEAN'
import Disproof

example : ¬ (type_of% @_root_.main) := OMA.disproof
#print axioms OMA.disproof
LEAN

cd "$mathlib"
lake env bash -eu -o pipefail -c '
  cd "$1"
  export LEAN_PATH="$PWD:$LEAN_PATH"
  lean --version
  lean -o ProtocolStatement.olean ProtocolStatement.lean
  lean -o Disproof.olean Disproof.lean
  lean -o BountyThreshold.olean BountyThreshold.lean
  lean -o ZeroBountySignals.olean ZeroBountySignals.lean
  for module in Disproof BountyThreshold ZeroBountySignals; do
    leanchecker --verbose "$module"
  done
  lean Audit.lean | tee audit.log
  grep -Fxq "'\''OMA.disproof'\'' depends on axioms: [propext, Classical.choice, Quot.sound]" audit.log
' bash "$work"
