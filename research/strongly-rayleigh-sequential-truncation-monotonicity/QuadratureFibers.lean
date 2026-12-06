import Mathlib.Tactic

namespace QuadratureFibers

/-- On an isolated fiber, positive normalized masses force its raw multiplier to be
nonzero. The multiplier can therefore be cancelled in the centered moment equation. -/
theorem forced_root (u a h : ℝ) (mass : 0 < u*a) (center : u*h = 0) : h = 0 := by
  rcases mul_eq_zero.mp center with hu | hh
  · simp [hu] at mass
  · exact hh

/-- Raw masses with one weak sign and strictly positive total are all nonnegative. -/
theorem positive_orientation {ι : Type*} [Fintype ι] (m : ι → ℝ)
    (same : ∀ i j, 0 ≤ m i * m j) (total : 0 < ∑ j, m j) (i : ι) : 0 ≤ m i := by
  have h : 0 ≤ m i * ∑ j, m j := by
    rw [Finset.mul_sum]
    exact Finset.sum_nonneg fun j _ => same i j
  by_contra! hi
  exact (not_lt_of_ge h) (mul_neg_of_neg_of_pos hi total)

/-- In an excluded-full-count fiber, simple roots on opposite sides of one have
opposite normalized signs, independently of the nonzero numerator. -/
theorem straddling (u z₁ z₂ : ℝ) (hu : u ≠ 0) (h₁ : z₁ < 1) (h₂ : 1 < z₂) :
    (u/(1-z₁)) * (u/(1-z₂)) < 0 := by
  rw [div_mul_div_comm]
  exact div_neg_of_pos_of_neg (mul_self_pos.mpr hu)
    (mul_neg_of_pos_of_neg (sub_pos.mpr h₁) (sub_neg.mpr h₂))

end QuadratureFibers
