# Lean disproof of the protocol-deterrence conjecture

[Disproof.lean](Disproof.lean) proves `OMA.disproof : ¬ (type_of% @main)` against the [reference Lean statement](https://github.com/aviadr1/game-theory-lean/blob/7cc685173fc86103061b3937f1ac6fa5b303a048/docs/lefttosolve/statements/challenge-enforced-protocol-deterrence.lean). The four-card counterexample uses three seats, three marks, δ = 19/243 and bounty 2. At these parameters:

- `simEquilibrium` constructs a symmetric simultaneous Bayesian Nash equilibrium with false-claim rate **5639/21240**.
- `sequentialFloor` proves that every sequential PBE has false-claim rate at least **143/536**. It applies the proposal’s posterior and optimality conditions at positive-reach information sets and allows arbitrary behavior at zero reach.
- `seqEquilibrium` attains that lower bound and supplies the Bayes beliefs, so the set defining the sequential infimum is nonempty.
- `OMA.disproof` compares the actual real infima. Their separation is at least **463/355770**. The first figure is a witness upper bound for the simultaneous infimum.

The [bounty boundary note](../BountyBoundary.md) gives the analytic classification for one-unmarked-card decks. [BountyThreshold.lean](BountyThreshold.lean) checks its comparison algebra and the four-card threshold over the reals.

## Replay

Run the [replay script](verify.sh) with a built or cached checkout of Mathlib at commit `0df444a360eaa60ab8c11dca51a86af692955474`, using its pinned Lean 4.33.1 toolchain. A fresh checkout obtains the compiled dependencies with `lake exe cache get`.

```bash
./verify.sh /path/to/mathlib4
```

The script verifies the reference file's SHA-256, compiles it as `ProtocolStatement`, compiles the disproof, replays its declarations with Lean’s kernel checker, and checks its exact type and axiom report in a fresh Lean process. Pass the original reference file as a second argument to replay with a local copy. The reference declaration has the expected open-problem placeholder. The disproof's audit reports only `propext`, `Classical.choice`, and `Quot.sound`.

The proof concerns the original unrestricted-bounty conjecture. The [every-table-size extension](../ManySeats.md) is a separate mathematical proof. This artifact lives on the research fork. The [Left to Solve proposal](https://github.com/lefttosolve2/open-math-agents/pull/194758) is awaiting intake. Its eventual desk module and declaration name depend on the accepted statement. Research and Lean verification prepared with OpenAI Codex.
