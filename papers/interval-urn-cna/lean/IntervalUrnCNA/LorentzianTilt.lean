/-
# Algebraic Core of Coordinatewise Log-Concave Lorentzian Tilting

All results are proved over an arbitrary linearly ordered field `R` with zero Mathlib and zero `sorry`:
1. `AtMostOnePosEig`: hyperplane negative-semidefiniteness characterization of symmetric matrices
   with at most one positive eigenvalue (no spectral theorem required!).
2. `hessian_tilt_preserves_atMostOnePosEig`: multiplying `(u, v)` entries of a symmetric Hessian `A`
   with `A j j ≥ 0` by `w0, w1, w2` (according to how many of `u, v` equal `j`) preserves
   `AtMostOnePosEig` whenever `w0 > 0` and `w0 * w2 ≤ w1 * w1`.
3. `atMostOnePosEig_two_by_two`: for any symmetric 2×2 matrix with nonnegative diagonal and
   `AtMostOnePosEig`, `A 0 0 * A 1 1 ≤ A 0 1 * A 0 1` (bivariate ULC step).
4. `geomTail_pos_logConcave`: extending a `LogConcaveInterval` sequence supported on `[a, b]` by
   geometric tails with ratio `1 / M` yields a strictly positive log-concave sequence for all
   sufficiently large `M` (including singleton supports `a = b`).
5. `limit_logConcaveInterval`: any finite sequence `q` on `0..m` approximable arbitrarily closely
   by `LogConcaveInterval` sequences is itself `LogConcaveInterval` (including no internal zeros,
   proved via `(q' b)^(c - a) ≥ (q' a)^(c - b) * (q' c)^(b - a)`).
-/

import IntervalUrnCNA.LogConcave

namespace IntervalUrnCNA

set_option linter.unusedSectionVars false

section LorentzianCore

variable {R : Type} [Lean.Grind.Field R] [LE R] [LT R]
  [Std.IsLinearOrder R] [Std.LawfulOrderLT R] [Lean.Grind.OrderedRing R]

/-- Inner product of two vectors on `ℕ` truncated to `0..n-1`. -/
def dot (n : Nat) (u v : Nat → R) : R :=
  sumRange n (fun i => u i * v i)

/-- Quadratic form `xᵀ A x` on `0..n-1`. -/
def quadForm (n : Nat) (A : Nat → Nat → R) (x : Nat → R) : R :=
  sumRange n (fun u => sumRange n (fun v => x u * A u v * x v))

/-- Hyperplane-NSD characterization of a symmetric matrix having at most one positive eigenvalue:
there exists a linear functional `ℓ` such that `xᵀ A x ≤ 0` for all `x ∈ ker(ℓ)`. -/
def AtMostOnePosEig (n : Nat) (A : Nat → Nat → R) : Prop :=
  ∃ ℓ : Nat → R, ∀ x : Nat → R, dot n ℓ x = 0 → quadForm n A x ≤ 0

/-- Tilted Hessian obtained by multiplying entries with 0, 1, or 2 indices equal to `j`
by `w0`, `w1`, `w2` respectively. -/
def tiltHessian (j : Nat) (w0 w1 w2 : R) (A : Nat → Nat → R) (u v : Nat) : R :=
  (if u = j then (if v = j then w2 else w1) else (if v = j then w1 else w0)) * A u v

/-- Core 6-line diagonal-congruence + rank-1 subtraction identity:
`xᵀ Ã x = w0 * (D x)ᵀ A (D x) - ((w1^2 / w0) - w2) * A j j * (x j)^2` when `j < n`. -/
theorem quadForm_tiltHessian_identity (n j : Nat) (hj : j < n)
    (w0 w1 w2 : R) (hw0 : w0 ≠ 0) (A : Nat → Nat → R) (x : Nat → R) :
    let D : Nat → R := fun u => if u = j then (w1 / w0) * x u else x u
    quadForm n (tiltHessian j w0 w1 w2 A) x =
      w0 * quadForm n A D - ((w1 * w1) / w0 - w2) * A j j * (x j * x j) := by
  intro D
  let diff (u v : Nat) : R :=
    x u * tiltHessian j w0 w1 w2 A u v * x v - w0 * (D u * A u v * D v)
  have hpoint : ∀ u v, diff u v =
      if u = j ∧ v = j then -(((w1 * w1) / w0 - w2) * A j j * (x j * x j)) else 0 := by
    intro u v
    dsimp [diff, tiltHessian, D]
    by_cases hu : u = j <;> by_cases hv : v = j <;> simp [hu, hv] <;> grind
  have hdelta : ∀ (N k : Nat) (val : R), k < N →
      sumRange N (fun i => if i = k then val else (0 : R)) = val := by
    intro N k val hk
    induction N with
    | zero => omega
    | succ m ih =>
      rw [sumRange_succ]
      by_cases hkm : k = m
      · subst hkm
        have hzero : sumRange k (fun i => if i = k then val else (0 : R)) = 0 := by
          rw [sumRange_congr (fun i hi => by rw [ite_eq_right (by omega)]), sumRange_const_zero]
        rw [hzero, ite_eq_left rfl]; grind
      · rw [ite_eq_right (by omega), ih (by omega)]; grind
  have hsum_diff : sumRange n (fun u => sumRange n (fun v => diff u v)) =
      -(((w1 * w1) / w0 - w2) * A j j * (x j * x j)) := by
    let c := -(((w1 * w1) / w0 - w2) * A j j * (x j * x j))
    have hinner : ∀ u, u < n → sumRange n (fun v => diff u v) = if u = j then c else 0 := by
      intro u hu
      by_cases huj : u = j
      · subst huj
        rw [ite_eq_left rfl]
        have h1 : sumRange n (fun v => diff u v) =
            sumRange n (fun v => if v = u then c else (0 : R)) := by
          apply sumRange_congr; intro v _
          rw [hpoint u v]
          simp [c]
        rw [h1]
        exact hdelta n u c hu
      · rw [ite_eq_right huj]
        have h0 : sumRange n (fun v => diff u v) = sumRange n (fun _ => (0 : R)) := by
          apply sumRange_congr; intro v _
          rw [hpoint u v]
          exact ite_eq_right (fun h => huj h.1)
        rw [h0, sumRange_const_zero]
    rw [sumRange_congr hinner]
    exact hdelta n j c hj
  have hdiff_expand : sumRange n (fun u => sumRange n (fun v => diff u v)) =
      quadForm n (tiltHessian j w0 w1 w2 A) x - w0 * quadForm n A D := by
    dsimp [diff, quadForm]
    simp only [sumRange_sub, sumRange_mul_left]
  grind

/-- **Main Lorentzian Tilting Step (Algebraic Core):**
Multiplying coordinate `j` of a Hessian with `A j j ≥ 0` by positive log-concave values
`(w0, w1, w2)` (`w0 > 0`, `w0 * w2 ≤ w1^2`) preserves `AtMostOnePosEig`. -/
theorem hessian_tilt_preserves_atMostOnePosEig (n j : Nat) (hj : j < n)
    (w0 w1 w2 : R) (hw0 : (0 : R) < w0) (hlc : w0 * w2 ≤ w1 * w1)
    (A : Nat → Nat → R) (hAjj : (0 : R) ≤ A j j)
    (hA : AtMostOnePosEig n A) :
    AtMostOnePosEig n (tiltHessian j w0 w1 w2 A) := by
  obtain ⟨ℓ, hℓ⟩ := hA
  refine ⟨fun u => if u = j then (w1 / w0) * ℓ u else ℓ u, ?_⟩
  intro x hx
  let D : Nat → R := fun u => if u = j then (w1 / w0) * x u else x u
  have hdot : dot n ℓ D = 0 := by
    have hcongr : dot n ℓ D = dot n (fun u => if u = j then (w1 / w0) * ℓ u else ℓ u) x := by
      dsimp [dot, D]
      apply sumRange_congr; intro u _
      by_cases hu : u = j <;> simp [hu] <;> grind
    rw [hcongr, hx]
  have hqA : quadForm n A D ≤ 0 := hℓ D hdot
  have hid := quadForm_tiltHessian_identity n j hj w0 w1 w2 (by grind) A x
  have hgap : (0 : R) ≤ (w1 * w1) / w0 - w2 := by
    apply le_of_mul_le_mul_pos_left hw0
    have hmul : w0 * ((w1 * w1) / w0 - w2) = w1 * w1 - w0 * w2 := by grind
    grind
  have hsq : (0 : R) ≤ x j * x j := sq_nonneg (x j)
  have hsub : (0 : R) ≤ ((w1 * w1) / w0 - w2) * A j j * (x j * x j) :=
    mul_nonneg (mul_nonneg hgap hAjj) hsq
  have hw0q : w0 * quadForm n A D ≤ 0 := mul_nonpos_of_nonneg_of_nonpos (by grind) hqA
  grind

/-- **Bivariate 2×2 Lorentzian Characterization:**
If a symmetric 2×2 matrix `A` with `A 0 0 ≥ 0` has `AtMostOnePosEig`,
then `A 0 0 * A 1 1 ≤ A 0 1 * A 0 1`. -/
theorem atMostOnePosEig_two_by_two (A : Nat → Nat → R)
    (hsym : A 0 1 = A 1 0) (ha : (0 : R) ≤ A 0 0) (_hc : (0 : R) ≤ A 1 1)
    (hA : AtMostOnePosEig 2 A) :
    A 0 0 * A 1 1 ≤ A 0 1 * A 0 1 := by
  obtain ⟨ℓ, hℓ⟩ := hA
  let a := A 0 0
  let b := A 0 1
  let c := A 1 1
  have hqf : ∀ x : Nat → R, quadForm 2 A x = a * (x 0 * x 0) + 2 * b * (x 0 * x 1) + c * (x 1 * x 1) := by
    intro x
    simp only [quadForm, sumRange, a, b, c, hsym]
    grind
  have hdt : ∀ x : Nat → R, dot 2 ℓ x = ℓ 0 * x 0 + ℓ 1 * x 1 := by
    intro x
    simp only [dot, sumRange]
    grind
  by_cases ha0 : a = 0
  · dsimp [a] at ha0; rw [ha0]
    have hsq := sq_nonneg (A 0 1)
    grind
  · have hapos : (0 : R) < a := by grind
    by_cases h1 : ℓ 0 = 0
    · let x : Nat → R := fun i => if i = 0 then 1 else 0
      have hx : dot 2 ℓ x = 0 := by rw [hdt]; simp [x, h1]; grind
      have hle : quadForm 2 A x ≤ 0 := hℓ x hx
      rw [hqf] at hle
      simp [x] at hle
      grind
    · let x : Nat → R := fun i => if i = 0 then ℓ 1 else -(ℓ 0)
      have hx : dot 2 ℓ x = 0 := by rw [hdt]; simp [x]; grind
      have hle : quadForm 2 A x ≤ 0 := hℓ x hx
      rw [hqf] at hle
      simp only [x, ite_true, show (1 : Nat) ≠ 0 by omega, ite_false] at hle
      have hcomp : a * (a * (ℓ 1 * ℓ 1) + 2 * b * (ℓ 1 * -ℓ 0) + c * (-ℓ 0 * -ℓ 0)) =
          (a * ℓ 1 - b * ℓ 0) * (a * ℓ 1 - b * ℓ 0) + (a * c - b * b) * (ℓ 0 * ℓ 0) := by grind
      have hmul : a * (a * (ℓ 1 * ℓ 1) + 2 * b * (ℓ 1 * -ℓ 0) + c * (-ℓ 0 * -ℓ 0)) ≤ 0 :=
        mul_nonpos_of_nonneg_of_nonpos (by grind) hle
      have hsq1 : (0 : R) ≤ (a * ℓ 1 - b * ℓ 0) * (a * ℓ 1 - b * ℓ 0) := sq_nonneg _
      have hsq2 : (0 : R) < ℓ 0 * ℓ 0 := sq_pos h1
      have hterm : (a * c - b * b) * (ℓ 0 * ℓ 0) ≤ 0 := by grind
      have hle0 : a * c - b * b ≤ 0 := le_of_mul_le_mul_pos_right hsq2 (by grind)
      grind

/-! ### Geometric tail extension for interval-supported log-concave sequences -/

/-- Natural power `x ^ k` in `R`. -/
def rpow (x : R) (k : Nat) : R :=
  match k with
  | 0 => 1
  | k + 1 => x * rpow x k

theorem rpow_pos {x : R} (hx : (0 : R) < x) (k : Nat) : (0 : R) < rpow x k := by
  induction k with
  | zero => simp [rpow]; grind
  | succ k ih => simp only [rpow]; exact mul_pos hx ih

theorem rpow_nonneg {x : R} (hx : (0 : R) ≤ x) (k : Nat) : (0 : R) ≤ rpow x k := by
  induction k with
  | zero => simp [rpow]; grind
  | succ k ih => simp only [rpow]; exact mul_nonneg hx ih

theorem rpow_le_rpow {x y : R} (hx : (0 : R) ≤ x) (hxy : x ≤ y) (k : Nat) :
    rpow x k ≤ rpow y k := by
  induction k with
  | zero => simp [rpow]
  | succ k ih =>
    simp only [rpow]
    exact mul_le_mul_nonneg hx (rpow_nonneg (by grind) k) hxy ih

theorem rpow_add (x : R) (a b : Nat) : rpow x (a + b) = rpow x a * rpow x b := by
  induction a with
  | zero => simp [rpow]; grind
  | succ a ih =>
    have : a + 1 + b = (a + b) + 1 := by omega
    rw [this]; simp only [rpow, ih]; grind

theorem rpow_mul (x y : R) (k : Nat) : rpow (x * y) k = rpow x k * rpow y k := by
  induction k with
  | zero => simp [rpow]; grind
  | succ k ih => simp only [rpow, ih]; grind

/-- Geometric-tail extension of `w` supported on `[a, b]` with ratio `1 / M`. -/
def geomTail (w : Nat → R) (a b : Nat) (M : R) (k : Nat) : R :=
  if k < a then w a * rpow (1 / M) (a - k)
  else if k ≤ b then w k
  else w b * rpow (1 / M) (k - b)

theorem geomTail_pos {w : Nat → R} {a b : Nat} {M : R}
    (hsupp : ∀ k, a ≤ k → k ≤ b → (0 : R) < w k) (hab : a ≤ b) (hM : (0 : R) < M) :
    ∀ k, (0 : R) < geomTail w a b M k := by
  intro k
  dsimp [geomTail]
  have hinv : (0 : R) < 1 / M := div_pos (by grind) hM
  split
  · exact mul_pos (hsupp a (by omega) hab) (rpow_pos hinv (a - k))
  · split
    · exact hsupp k (by omega) (by assumption)
    · exact mul_pos (hsupp b hab (by omega)) (rpow_pos hinv (k - b))

/-- For all `M ≥ 1` with `w (a+1) ≤ M * w a` and `w (b-1) ≤ M * w b` (when `a < b`),
`geomTail w a b M` is strictly positive and `LogConcaveInterval`, including singleton supports `a = b`. -/
theorem geomTail_logConcave {w : Nat → R} (hw : LogConcaveInterval w)
    {a b : Nat} (hab : a ≤ b)
    (hsupp : ∀ k, a ≤ k → k ≤ b → (0 : R) < w k)
    {M : R} (hM1 : (1 : R) ≤ M)
    (hleft : a < b → w (a + 1) ≤ M * w a)
    (hright : a < b → w (b - 1) ≤ M * w b) :
    LogConcaveInterval (geomTail w a b M) := by
  have hMpos : (0 : R) < M := by grind
  have hpos : ∀ k, (0 : R) < geomTail w a b M k := geomTail_pos hsupp hab hMpos
  have hinv : (0 : R) < 1 / M := div_pos (by grind) hMpos
  refine ⟨fun k => by have := hpos k; grind, fun _ y _ _ _ _ _ => hpos y, ?_⟩
  intro k
  let p : R := 1 / M
  have hpM : p * M = 1 := by dsimp [p]; grind
  by_cases hk1_lt : k + 1 < a
  · have e0 : geomTail w a b M k = w a * rpow p (a - k) := by
      dsimp [geomTail, p]; rw [ite_eq_left (by omega)]
    have e1 : geomTail w a b M (k + 1) = w a * rpow p (a - (k + 1)) := by
      dsimp [geomTail, p]; rw [ite_eq_left (by omega)]
    have e2 : geomTail w a b M (k + 2) = w a * rpow p (a - (k + 2)) := by
      dsimp [geomTail, p]
      by_cases h2 : k + 2 < a
      · rw [ite_eq_left h2]
      · have hEq : k + 2 = a := by omega
        rw [ite_eq_right h2, ite_eq_left (by omega), hEq, Nat.sub_self, rpow]; grind
    rw [e0, e1, e2]
    have hs1 : a - k = (a - (k + 1)) + 1 := by omega
    have hs2 : a - (k + 1) = (a - (k + 2)) + 1 := by omega
    rw [hs1, hs2, rpow, rpow]
    grind
  · by_cases hk1_gt : b < k + 1
    · have e2 : geomTail w a b M (k + 2) = w b * rpow p (k + 2 - b) := by
        dsimp [geomTail, p]; rw [ite_eq_right (by omega), ite_eq_right (by omega)]
      have e1 : geomTail w a b M (k + 1) = w b * rpow p (k + 1 - b) := by
        dsimp [geomTail, p]; rw [ite_eq_right (by omega), ite_eq_right (by omega)]
      have e0 : geomTail w a b M k = w b * rpow p (k - b) := by
        dsimp [geomTail, p]
        by_cases h0 : k ≤ b
        · have hEq : k = b := by omega
          rw [ite_eq_right (by omega), ite_eq_left h0, hEq, Nat.sub_self, rpow]; grind
        · rw [ite_eq_right (by omega), ite_eq_right h0]
      rw [e0, e1, e2]
      have hs1 : k + 2 - b = (k + 1 - b) + 1 := by omega
      have hs2 : k + 1 - b = (k - b) + 1 := by omega
      rw [hs1, hs2, rpow, rpow]
      grind
    · have e1 : geomTail w a b M (k + 1) = w (k + 1) := by
        dsimp [geomTail]; rw [ite_eq_right (by omega), ite_eq_left (by omega)]
      rw [e1]
      by_cases hkeq_a : k + 1 = a
      · by_cases hkeq_b : k + 1 = b
        · have e0 : geomTail w a b M k = w a * p := by
            dsimp [geomTail, p]; rw [ite_eq_left (by omega)]
            have : a - k = 1 := by omega
            rw [this, rpow, rpow]; grind
          have e2 : geomTail w a b M (k + 2) = w b * p := by
            dsimp [geomTail, p]; rw [ite_eq_right (by omega), ite_eq_right (by omega)]
            have : k + 2 - b = 1 := by omega
            rw [this, rpow, rpow]; grind
          rw [e0, e2, hkeq_a, ← hkeq_b, hkeq_a]
          have hwa : (0 : R) < w a := hsupp a (by omega) hab
          have hp1 : p ≤ 1 := div_le_one_of_le hMpos hM1
          have hpp : p * p ≤ 1 := by
            have h1 := mul_le_mul_nonneg (by grind) (by grind) hp1 hp1
            grind
          have hmul := mul_le_mul_left (sq_nonneg (w a)) hpp
          grind
        · have hlt : a < b := by omega
          have e0 : geomTail w a b M k = w a * p := by
            dsimp [geomTail, p]; rw [ite_eq_left (by omega)]
            have : a - k = 1 := by omega
            rw [this, rpow, rpow]; grind
          have e2 : geomTail w a b M (k + 2) = w (a + 1) := by
            dsimp [geomTail]; rw [ite_eq_right (by omega), ite_eq_left (by omega)]
            have : k + 2 = a + 1 := by omega
            rw [this]
          rw [e0, e2, hkeq_a]
          have hwa : (0 : R) < w a := hsupp a (by omega) hab
          have hl := hleft hlt
          have hmul : p * w (a + 1) ≤ w a := by
            apply le_of_mul_le_mul_pos_left hMpos
            have : M * (p * w (a + 1)) = w (a + 1) := by grind
            grind
          have hmul2 := mul_le_mul_left (by grind : (0 : R) ≤ w a) hmul
          grind
      · by_cases hkeq_b : k + 1 = b
        · have hlt : a < b := by omega
          have e0 : geomTail w a b M k = w (b - 1) := by
            dsimp [geomTail]; rw [ite_eq_right (by omega), ite_eq_left (by omega)]
            have : k = b - 1 := by omega
            rw [this]
          have e2 : geomTail w a b M (k + 2) = w b * p := by
            dsimp [geomTail, p]; rw [ite_eq_right (by omega), ite_eq_right (by omega)]
            have : k + 2 - b = 1 := by omega
            rw [this, rpow, rpow]; grind
          rw [e0, e2, hkeq_b]
          have hwb : (0 : R) < w b := hsupp b hab (by omega)
          have hr := hright hlt
          have hmul : w (b - 1) * p ≤ w b := by
            apply le_of_mul_le_mul_pos_left hMpos
            have : M * (w (b - 1) * p) = w (b - 1) := by grind
            grind
          have hmul2 := mul_le_mul_right (by grind : (0 : R) ≤ w b) hmul
          grind
        · have e0 : geomTail w a b M k = w k := by
            dsimp [geomTail]; rw [ite_eq_right (by omega), ite_eq_left (by omega)]
          have e2 : geomTail w a b M (k + 2) = w (k + 2) := by
            dsimp [geomTail]; rw [ite_eq_right (by omega), ite_eq_left (by omega)]
          rw [e0, e2]
          exact hw.log_concave k

/-! ### 1D limit of log-concave interval sequences preserves both log-concavity and interval support -/

/-- Multiplicative convexity of `LogConcaveInterval`: for `a ≤ b ≤ c`,
`w a ^ (c - b) * w c ^ (b - a) ≤ w b ^ (c - a)`. -/
theorem LogConcaveInterval.rpow_mid_ge {w : Nat → R} (hw : LogConcaveInterval w) :
    ∀ {a b c : Nat}, a ≤ b → b ≤ c →
      rpow (w a) (c - b) * rpow (w c) (b - a) ≤ rpow (w b) (c - a) := by
  intro a b c hab hbc
  have hstep_gen : ∀ (a' b' c' : Nat), a' ≤ b' → b' ≤ c' →
      w a' * rpow (w (c' + 1)) (b' - a') ≤ w b' * rpow (w c') (b' - a') := by
    intro a' b' c' hab' hbc'
    obtain ⟨p, rfl⟩ := Nat.exists_eq_add_of_le hab'
    have hp : a' + p - a' = p := by omega
    rw [hp]
    clear hp
    induction p generalizing a' with
    | zero => simp [rpow]
    | succ p ihp =>
      have hsc := hw.shifted_cross_le (i := a') (j := c') (by omega)
      have hih := ihp (a' + 1) (by omega) (by omega)
      have heq : a' + 1 + p = a' + (p + 1) := by omega
      rw [heq] at hih
      have hr1 : (0 : R) ≤ rpow (w (c' + 1)) p := rpow_nonneg (hw.nonneg _) p
      have hwc : (0 : R) ≤ w c' := hw.nonneg c'
      simp only [rpow]
      have s1 : w a' * (w (c' + 1) * rpow (w (c' + 1)) p) =
          (w a' * w (c' + 1)) * rpow (w (c' + 1)) p := by grind
      have s2 : (w a' * w (c' + 1)) * rpow (w (c' + 1)) p ≤
          (w (a' + 1) * w c') * rpow (w (c' + 1)) p := mul_le_mul_right hr1 hsc
      have s3 : (w (a' + 1) * w c') * rpow (w (c' + 1)) p =
          w c' * (w (a' + 1) * rpow (w (c' + 1)) p) := by grind
      have s4 : w c' * (w (a' + 1) * rpow (w (c' + 1)) p) ≤
          w c' * (w (a' + (p + 1)) * rpow (w c') p) := mul_le_mul_left hwc hih
      have s5 : w c' * (w (a' + (p + 1)) * rpow (w c') p) =
          w (a' + (p + 1)) * (w c' * rpow (w c') p) := by grind
      clear ihp
      grind
  obtain ⟨q, rfl⟩ := Nat.exists_eq_add_of_le hbc
  have hcb : b + q - b = q := by omega
  have hca : b + q - a = (b - a) + q := by omega
  rw [hcb, hca]
  clear hcb hca
  induction q generalizing a b with
  | zero => simp [rpow]; grind
  | succ q ih =>
    have h1 := hstep_gen a b (b + q) hab (by omega)
    have h2 := ih hab (by omega)
    have hwa_q : (0 : R) ≤ rpow (w a) q := rpow_nonneg (hw.nonneg a) q
    have hwb_1 : (0 : R) ≤ w b := hw.nonneg b
    have heq_exp : b - a + (q + 1) = (b - a + q) + 1 := by omega
    have hbq : b + (q + 1) = b + q + 1 := by omega
    rw [heq_exp, hbq]
    have hmul1 : rpow (w a) (q + 1) * rpow (w (b + q + 1)) (b - a) =
        rpow (w a) q * (w a * rpow (w (b + q + 1)) (b - a)) := by
      simp only [rpow]; grind
    have hmul2 : rpow (w a) q * (w a * rpow (w (b + q + 1)) (b - a)) ≤
        rpow (w a) q * (w b * rpow (w (b + q)) (b - a)) := mul_le_mul_left hwa_q h1
    have hmul3 : rpow (w a) q * (w b * rpow (w (b + q)) (b - a)) =
        w b * (rpow (w a) q * rpow (w (b + q)) (b - a)) := by grind
    have hmul4 : w b * (rpow (w a) q * rpow (w (b + q)) (b - a)) ≤
        w b * rpow (w b) (b - a + q) := mul_le_mul_left hwb_1 h2
    have hmul5 : w b * rpow (w b) (b - a + q) = rpow (w b) ((b - a + q) + 1) := rfl
    clear hstep_gen ih
    grind

/-- **1D Limit Theorem (Zero Multivariate Closure Required):**
If `q : ℕ → R` can be approximated arbitrarily closely on `0..m` by `LogConcaveInterval`
sequences `q'`, then `q` satisfies nonnegativity, log-concavity, and no internal zeros on `0..m`. -/
theorem limit_logConcaveInterval (m : Nat) (q : Nat → R)
    (happrox : ∀ ε : R, (0 : R) < ε →
      ∃ q' : Nat → R, LogConcaveInterval q' ∧
        ∀ k, k ≤ m → q k - ε ≤ q' k ∧ q' k ≤ q k + ε) :
    (∀ k, k ≤ m → (0 : R) ≤ q k) ∧
    (∀ k, k + 2 ≤ m → q k * q (k + 2) ≤ q (k + 1) * q (k + 1)) ∧
    (∀ a b c, a ≤ b → b ≤ c → c ≤ m → (0 : R) < q a → (0 : R) < q c → (0 : R) < q b) := by
  have hnonneg : ∀ k, k ≤ m → (0 : R) ≤ q k := by
    intro k hk
    apply Classical.byContradiction; intro hneg
    have hε : (0 : R) < -q k / 2 := div_pos (by grind) (by grind)
    obtain ⟨q', hq', hclose⟩ := happrox (-q k / 2) hε
    have h1 := hq'.nonneg k
    have h2 := (hclose k hk).2
    grind
  refine ⟨hnonneg, ?_, ?_⟩
  · intro k hk2
    apply Classical.byContradiction; intro hviol
    let δ := q k * q (k + 2) - q (k + 1) * q (k + 1)
    have hδ : (0 : R) < δ := by dsimp [δ]; grind
    let B := q k + q (k + 1) + q (k + 2) + 1
    have n0 := hnonneg k (by omega)
    have n1 := hnonneg (k + 1) (by omega)
    have n2 := hnonneg (k + 2) (by omega)
    have hB : (0 : R) < B := by dsimp [B]; grind
    have h8B : (0 : R) < 8 * B := by grind
    have hε_ex : ∃ ε : R, (0 : R) < ε ∧ ε ≤ 1 ∧ ε * (4 * B) < δ := by
      by_cases hle1 : δ / (8 * B) ≤ 1
      · refine ⟨δ / (8 * B), div_pos hδ h8B, hle1, ?_⟩
        have h1 : (δ / (8 * B)) * (4 * B) = δ / 2 := by grind
        grind
      · refine ⟨1, by grind, by grind, ?_⟩
        have hgt : (1 : R) < δ / (8 * B) := by grind
        have hmul : (1 : R) * (8 * B) < (δ / (8 * B)) * (8 * B) := mul_lt_mul_right h8B hgt
        have heq : (δ / (8 * B)) * (8 * B) = δ := by grind
        grind
    obtain ⟨ε, hεpos, hε1, hεB⟩ := hε_ex
    obtain ⟨q', hq', hclose⟩ := happrox ε hεpos
    have c0 := hclose k (by omega)
    have c1 := hclose (k + 1) (by omega)
    have c2 := hclose (k + 2) (by omega)
    have hlc' := hq'.log_concave k
    have hq'0 := hq'.nonneg k
    have hq'1 := hq'.nonneg (k + 1)
    have hq'2 := hq'.nonneg (k + 2)
    have hlow : q k * q (k + 2) - q' k * q' (k + 2) ≤ ε * (q k + q (k + 2) + ε) := by
      have s1 : (q k - q' k) * q (k + 2) ≤ ε * q (k + 2) := mul_le_mul_right n2 (by grind)
      have s2 : q' k * (q (k + 2) - q' (k + 2)) ≤ (q k + ε) * ε := by
        by_cases hsign : q (k + 2) - q' (k + 2) ≤ 0
        · have h1 := mul_nonpos_of_nonneg_of_nonpos hq'0 hsign
          have h2 := mul_nonneg (by grind : (0 : R) ≤ q k + ε) (by grind : (0 : R) ≤ ε)
          grind
        · exact mul_le_mul_nonneg hq'0 (by grind : (0 : R) ≤ ε) (by grind) (by grind)
      have hdiff : q k * q (k + 2) - q' k * q' (k + 2) =
          (q k - q' k) * q (k + 2) + q' k * (q (k + 2) - q' (k + 2)) := by grind
      grind
    have hup : q' (k + 1) * q' (k + 1) - q (k + 1) * q (k + 1) ≤ ε * (2 * q (k + 1) + ε) := by
      have h1 : q' (k + 1) * q' (k + 1) ≤ (q (k + 1) + ε) * (q (k + 1) + ε) :=
        mul_le_mul_nonneg hq'1 (by grind : (0 : R) ≤ q (k + 1) + ε) c1.2 c1.2
      grind
    have hsum_le : ε * (q k + q (k + 2) + ε) + ε * (2 * q (k + 1) + ε) ≤ ε * (4 * B) := by
      have h2 : q k + q (k + 2) + ε + (2 * q (k + 1) + ε) ≤ 4 * B := by dsimp [B]; grind
      have h3 := mul_le_mul_left (by grind : (0 : R) ≤ ε) h2
      grind
    grind
  · intro a b c hab hbc hcm hqa hqc
    apply Classical.byContradiction; intro hnotpos
    have hqb0 : q b = 0 := by have := hnonneg b (by omega); grind
    have hqa2 : (0 : R) < q a / 2 := div_pos hqa (by grind)
    have hqc2 : (0 : R) < q c / 2 := div_pos hqc (by grind)
    have hL_ex : ∃ L : R, (0 : R) < L ∧ L ≤ q a / 2 ∧ L ≤ q c / 2 := by
      by_cases hle : q a / 2 ≤ q c / 2
      · exact ⟨q a / 2, hqa2, by grind, hle⟩
      · exact ⟨q c / 2, hqc2, by grind, by grind⟩
    obtain ⟨L, hLpos, hLa, hLc⟩ := hL_ex
    by_cases hba : b = a
    · subst hba; grind
    by_cases hbc' : b = c
    · subst hbc'; grind
    have hca_pos : 1 ≤ c - a := by omega
    have hεpos : (0 : R) < L / 2 := div_pos hLpos (by grind)
    obtain ⟨q', hq', hclose⟩ := happrox (L / 2) hεpos
    have ha' : L ≤ q' a := by have := (hclose a (by omega)).1; grind
    have hc' : L ≤ q' c := by have := (hclose c hcm).1; grind
    have hb' : q' b ≤ L / 2 := by have := (hclose b (by omega)).2; rw [hqb0] at this; grind
    have hmid := hq'.rpow_mid_ge hab hbc
    have h1 : rpow L (c - b) ≤ rpow (q' a) (c - b) := rpow_le_rpow (by grind) ha' (c - b)
    have h2 : rpow L (b - a) ≤ rpow (q' c) (b - a) := rpow_le_rpow (by grind) hc' (b - a)
    have h3 : rpow (q' b) (c - a) ≤ rpow (L / 2) (c - a) := rpow_le_rpow (hq'.nonneg b) hb' (c - a)
    have hLpow : rpow L (c - a) = rpow L (c - b) * rpow L (b - a) := by
      have : c - a = (c - b) + (b - a) := by omega
      rw [this, rpow_add]
    have hprod_le : rpow L (c - b) * rpow L (b - a) ≤
        rpow (q' a) (c - b) * rpow (q' c) (b - a) :=
      mul_le_mul_nonneg (rpow_nonneg (by grind) (c - b)) (rpow_nonneg (hq'.nonneg c) (b - a)) h1 h2
    have hstrict : rpow (L / 2) (c - a) < rpow L (c - a) := by
      obtain ⟨d, hd⟩ := Nat.exists_eq_add_of_le hca_pos
      have hd' : c - a = d + 1 := by omega
      rw [hd']
      simp only [rpow]
      have hle_d := rpow_le_rpow (x := L / 2) (y := L) (by grind) (by grind) d
      have hp_L := rpow_pos (x := L) hLpos d
      have s1 : (L / 2) * rpow (L / 2) d ≤ (L / 2) * rpow L d := mul_le_mul_left (by grind) hle_d
      have s2 : (L / 2) * rpow L d < L * rpow L d := mul_lt_mul_right hp_L (by grind)
      grind
    grind

end LorentzianCore

end IntervalUrnCNA
