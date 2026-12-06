import Mathlib.Tactic

namespace SimultaneousQueryCouplings

/-- A class of mass t accounts for at least this much normalized density. -/
theorem partition_inequality {D t l k : ℝ} (hl : t * l ≤ k)
    (hu : 1 - k ≤ (1-t) * (D*l)) (hD : 1 ≤ D) (ht : 0 ≤ t) (ht' : t ≤ 1) :
    t ≤ (D-(D-1)*t)*k := by
  have h₁ := mul_le_mul_of_nonneg_left hu ht
  have h₂ := mul_le_mul_of_nonneg_left hl
    (mul_nonneg (show 0 ≤ D by linarith) (sub_nonneg.mpr ht'))
  nlinarith only [h₁, h₂]

/-- Tangent lower bound for every member of the minimum-density partition. -/
theorem tangent {D t a k : ℝ} (hD : 1 ≤ D) (ht : t ≤ 1)
    (hk : t ≤ (D-(D-1)*t)*k) :
    D*t-(D-1)*a^2 ≤ (D-(D-1)*a)^2*k := by
  have hp : 0 < D-(D-1)*t := by
    nlinarith [mul_nonneg (sub_nonneg.mpr hD) (sub_nonneg.mpr ht)]
  apply le_of_mul_le_mul_left (a := D-(D-1)*t) _ hp
  have h₁ := mul_le_mul_of_nonneg_left hk (sq_nonneg (D-(D-1)*a))
  have h₂ := mul_nonneg (mul_nonneg (show 0 ≤ D by linarith) (sub_nonneg.mpr hD))
    (sq_nonneg (t-a))
  nlinarith only [h₁,h₂]

/-- A chain with n+1 prescribed marginals has this guaranteed good mass. -/
theorem common_mass (n : ℕ) (D : ℝ) (hD : 1 ≤ D)
    (t k : Fin (n+1) → ℝ) (total : ∑ i, t i = 1)
    (ht : ∀ i, t i ≤ 1) (hk : ∀ i, t i ≤ (D-(D-1)*t i)*k i) :
    ((n:ℝ)+1) / (1+(n:ℝ)*D) ≤ ∑ i, k i := by
  let a : ℝ := 1 / ((n:ℝ)+1)
  have hn : 0 < (n:ℝ)+1 := by positivity
  have hb : 0 < 1+(n:ℝ)*D := by positivity
  have hs := Finset.sum_le_sum (s := Finset.univ)
    (fun i _ => tangent (a := a) hD (ht i) (hk i))
  simp only [Finset.sum_sub_distrib, ← Finset.mul_sum, total, mul_one,
    Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul, Nat.cast_add_one] at hs
  unfold a at hs
  field_simp [ne_of_gt hn] at hs
  apply (div_le_iff₀ hb).2
  apply le_of_mul_le_mul_left (a := 1+(n:ℝ)*D) _ hb
  nlinarith only [hs]

end SimultaneousQueryCouplings
