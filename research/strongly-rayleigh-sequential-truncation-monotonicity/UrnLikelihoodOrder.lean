import Mathlib.Tactic

namespace UrnLikelihoodOrder

/-- An ordered two-by-two mass comparison controls the expectation of every increasing
test. The conclusion uses unnormalized masses, so zero cells are allowed. -/
theorem weighted_test {n : ℕ} (p q g : Fin n → ℝ) (hg : Monotone g)
    (h : ∀ i j, i ≤ j → p i * q j ≤ p j * q i) :
    (∑ i, g i * q i) * (∑ j, p j) ≤ (∑ i, g i * p i) * (∑ j, q j) := by
  let D := fun i j => g i * p i * q j - g i * q i * p j
  have pair (i j : Fin n) : 0 ≤ D i j + D j i := by
    have eqn : D i j + D j i = (g j - g i) * (p j * q i - p i * q j) := by
      dsimp [D]
      ring
    rw [eqn]
    rcases le_total i j with hij | hji
    · exact mul_nonneg (sub_nonneg.mpr (hg hij)) (sub_nonneg.mpr (h i j hij))
    · exact mul_nonneg_of_nonpos_of_nonpos (sub_nonpos.mpr (hg hji)) (sub_nonpos.mpr (h j i hji))
  have hs : 0 ≤ ∑ i, ∑ j, (D i j + D j i) :=
    Finset.sum_nonneg fun i _ => Finset.sum_nonneg fun j _ => pair i j
  simp_rw [Finset.sum_add_distrib] at hs
  have swap : (∑ i, ∑ j, D j i) = ∑ i, ∑ j, D i j := Finset.sum_comm
  rw [swap] at hs
  have nonneg : 0 ≤ ∑ i, ∑ j, D i j := by linarith
  dsimp [D] at nonneg
  simp_rw [Finset.sum_sub_distrib, ← Finset.mul_sum, ← Finset.sum_mul] at nonneg
  linarith

/-- A common nonnegative set of multiplicities preserves every two-by-two comparison. -/
theorem common_weights {n : ℕ} (p q g w : Fin n → ℝ) (hg : Monotone g)
    (hw : ∀ i, 0 ≤ w i) (h : ∀ i j, i ≤ j → p i * q j ≤ p j * q i) :
    (∑ i, g i * (w i * q i)) * (∑ j, w j * p j) ≤
      (∑ i, g i * (w i * p i)) * (∑ j, w j * q j) := by
  apply weighted_test (fun i => w i * p i) (fun i => w i * q i) g hg
  intro i j hij
  have bound := mul_le_mul_of_nonneg_left (h i j hij) (mul_nonneg (hw i) (hw j))
  nlinarith only [bound]

/-- The symmetric product of two copies' weights increases toward the center whenever
the weight sequence has the shifted two-by-two inequalities of interval log-concavity. -/
theorem toward_center (w : ℕ → ℝ)
    (h : ∀ i j, i ≤ j → w i * w (j + 1) ≤ w (i + 1) * w j)
    (offset degree k : ℕ) (hk : 2 * k < degree) :
    w (offset + k) * w (offset + (degree - k)) ≤
      w (offset + (k + 1)) * w (offset + (degree - (k + 1))) := by
  have inc := h (offset + k) (offset + (degree - (k + 1))) (by omega)
  have heq : offset + (degree - (k + 1)) + 1 = offset + (degree - k) := by omega
  simpa only [heq, Nat.add_assoc] using inc

/-- Scaled posterior weights in the four-card example. Cards 0 and 1 belong to the
claimant and verifier. The other two slots belong to the bystander. -/
def passMass (claim verify : Bool) : ℕ :=
  ∑ hand ∈ (Finset.univ : Finset (Fin 4)).powersetCard 2,
    if decide ((0 : Fin 4) ∈ hand) == claim && decide ((1 : Fin 4) ∈ hand) == verify then
      if (2 : Fin 4) ∈ hand ∨ (3 : Fin 4) ∈ hand then 1 else 8
    else 0

theorem four_card_cells :
    (passMass false false, passMass true false, passMass false true, passMass true true) =
      (1, 2, 2, 8) := by decide +kernel

theorem bluff_chance_drops :
    (passMass false false : ℚ) / (passMass false false + passMass true false) = 1/3 ∧
    (passMass false true : ℚ) / (passMass false true + passMass true true) = 1/5 := by
  decide +kernel

end UrnLikelihoodOrder
