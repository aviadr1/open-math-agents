import Mathlib.Tactic

namespace ExclusiveCaps

/-- The determinant identity on the common exterior plane. The parameter
`offSq` is the squared modulus of the combined off-diagonal entry. -/
theorem planeIdentity (a c b₁ b₂ offSq : ℝ) :
    (1-b₁)*(1-b₂)-offSq-(1-a)*(1-c) =
      (b₁-c)*(b₂-c)-offSq+(1-c)*(a+c-b₁-b₂) := by
  ring

/-- Combine the one-report certificates when the surviving double-occupancy
mass is bounded by the mass surviving each individual report. -/
theorem aggregate {ι : Type*} (J : Finset ι) (localDet err loss : ι → ℝ)
    (C combinedDet : ℝ) (hC : 0 ≤ C)
    (hbound : ∀ i ∈ J, C ≤ 1 - loss i)
    (hdet : ∀ i ∈ J, 0 ≤ localDet i)
    (hsingle : ∀ i ∈ J, 0 ≤ localDet i + (1-loss i)*err i)
    (hsuper : (∑ i ∈ J, localDet i) ≤ combinedDet) :
    0 ≤ combinedDet + C * ∑ i ∈ J, err i := by
  have pointwise (i : ι) (hi : i ∈ J) : 0 ≤ localDet i + C * err i := by
    rcases le_total 0 (err i) with h | h
    · exact add_nonneg (hdet i hi) (mul_nonneg hC h)
    · exact (hsingle i hi).trans (add_le_add_right
        (mul_le_mul_of_nonpos_right (hbound i hi) h) _)
  have total := Finset.sum_nonneg pointwise
  rw [Finset.sum_add_distrib, ← Finset.mul_sum] at total
  linarith

end ExclusiveCaps
