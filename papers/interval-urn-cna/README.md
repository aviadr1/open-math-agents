# Conditional Negative Association for Interval Reports and Log-Concave Tilts in Generalized Competing Urns

This directory preserves the zero-Mathlib proof, whose headline Lean theorem takes `BrandenHuhULCHyp R` as a hypothesis. The [maintained manuscript, PDF and Lean proof over the reals](https://github.com/aviadr1/game-theory-lean/tree/main/docs/research/IntervalUrns) discharge the interval-report result in the optional Mathlib project. The [general block-cap problem](https://github.com/lefttosolve2/open-math-agents/pull/194765) remains open beyond the competing-urn setting.

A proof and pure Lean 4.36.0 formalization resolving **Chan (2025/2026, `arXiv:2509.06273`, Question 7.1)** and **Kahn–Neiman (2012, `arXiv:1001.0610`, §5)**, while recovering Chan's Theorems 1.2 (threshold reports) and 1.3 (exact-count reports) and generalizing to arbitrary non-identical ball laws (including zero probabilities) and product log-concave tilts with interval support.

## Main Results

Throw $m$ independent labeled balls into $n$ urns with arbitrary nonnegative ball-specific weights $p_{r,j} \ge 0$, yielding occupancies $B = (B_1, \dots, B_n)$. Tilt the assignment law by $\prod_{j=1}^n w_j(B_j)$, where each $w_j : \mathbb{N} \to \mathbb{R}_{\ge 0}$ is log-concave with interval support (LCIS). Assuming positive total mass:

1. **Negative association under arbitrary LCIS tilts (`tilted_urn_cna`):** For disjoint subsets $I, J$ and coordinatewise nondecreasing $f, g$, $\operatorname{Cov}(f(B_I), g(B_J)) \le 0$.
2. **Conditional negative association of interval & threshold reports (`interval_urn_cna`, `threshold_urn_cna`):** Independently binning each urn's occupancy into consecutive intervals (possibly differently per urn) yields a conditionally negatively associated vector of bin indices.
3. **Monotone exact-count regression (`exact_count_regression_antitone`):** Conditioning on any feasible interval restrictions, the conditional expectation of any nondecreasing function of the remaining urns is nonincreasing in the exact count of a query urn.

## Contents

| Path | Description |
|---|---|
| `paper.tex` | Self-contained 5-page LaTeX manuscript |
| `lean/` | Zero-Mathlib, zero-`sorry`, zero-custom-axiom Lean 4.36.0 formalization (7,521 lines) |
| `scripts/adversarial_audit.py` | Zero-dependency exact-rational (`fractions.Fraction`) stress-tester for CNA, ULC, regression, and multivariate Lorentzian Hessians |

## Lean 4 Formalization Map

All Lean modules live in `lean/IntervalUrnCNA/` and are proved over any linearly ordered field `R` (`Lean.Grind.Field` + `Lean.Grind.OrderedRing`) with **zero Mathlib dependencies**:

| Module | Lines | Machine-Checked Results |
|---|---:|---|
| `IntervalUrnCNA/LogConcave.lean` | 805 | LCIS closure, falling-factorial conditioning weights, symmetric product decomposition into box indicators, $2 \times 2$ minor covariance identities |
| `IntervalUrnCNA/LorentzianTilt.lean` | 528 | Hessian diagonal congruence + nonpositive diagonal shift preserving $\le 1$ positive eigenvalue (`hessian_tilt_preserves_atMostOnePosEig`) + 1D ULC geometric-tail limit |
| `IntervalUrnCNA/FederMihail.lean` | 1,187 | Full proof of Borcea–Brändén–Liggett (2009) Theorem 4.8 (`homogeneous_cnc_implies_cna`) from first principles |
| `IntervalUrnCNA/OrientationLemma.lean` | 2,118 | Full proof of Kahn–Neiman (2012) Lemma 8 (`Orientation.kahn_neiman_lemma8`) for labeled multigraph orientations |
| `IntervalUrnCNA/Main.lean` | 2,878 | All headline theorems: `distinct_urns_2x2_minor`, `tilted_distinct_urns_2x2_minor`, `exact_count_regression_antitone`, `distinct_urns_cov_nonpos`, `tiltedUrnSlot_homogCNCClass`, `tilted_urn_slot_cna`, `tilted_urn_cna`, `interval_urn_cna`, `threshold_urn_cna` |

### Scope Honesty Note

- **Zero `sorry`, zero `admit`, zero `native_decide`, zero custom global `axiom`s.**
- Every headline theorem audits cleanly under `#print axioms` with strictly `[propext, Classical.choice, Quot.sound]`.
- **Single factored external theorem:** Brändén–Huh (2020) Theorems 2.10 & 2.25 (that coordinatewise LCIS tilts of a product of nonnegative linear forms have ultra-log-concave 1D marginals) is explicitly passed as a named hypothesis `BrandenHuhULCHyp R` to the slot-CNA theorems. The algebraic core of that step (`hessian_tilt_preserves_atMostOnePosEig`) and every other step of the proof are machine-checked from first principles.

## How to Build & Audit

### Lean 4 build and axiom check

Requires Lean `v4.36.0` (automatically selected by `lean/lean-toolchain` via `elan`):

```bash
cd lean
lake build
```

Verify axioms on all headline theorems:

```bash
lake env lean --stdin <<'EOF'
import IntervalUrnCNA

#print axioms IntervalUrnCNA.distinct_urns_2x2_minor
#print axioms IntervalUrnCNA.tilted_distinct_urns_2x2_minor
#print axioms IntervalUrnCNA.exact_count_regression_antitone
#print axioms IntervalUrnCNA.distinct_urns_cov_nonpos
#print axioms IntervalUrnCNA.tiltedUrnSlot_homogCNCClass
#print axioms IntervalUrnCNA.tilted_urn_slot_cna
#print axioms IntervalUrnCNA.tilted_urn_cna
#print axioms IntervalUrnCNA.interval_urn_cna
#print axioms IntervalUrnCNA.threshold_urn_cna
#print axioms IntervalUrnCNA.Orientation.kahn_neiman_lemma8
#print axioms IntervalUrnCNA.homogeneous_cnc_implies_cna
#print axioms IntervalUrnCNA.hessian_tilt_preserves_atMostOnePosEig
EOF
```

### Exact-rational stress test

```bash
python3 scripts/adversarial_audit.py
```

### Compile the paper

```bash
pdflatex paper.tex && pdflatex paper.tex
# or: tectonic paper.tex
```
