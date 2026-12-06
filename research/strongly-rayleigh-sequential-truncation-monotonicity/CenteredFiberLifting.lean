import Mathlib.Tactic

namespace CenteredFiberLifting

/-- Raw signed inner weights with a common nonzero orientation become positive
when the scalar column is normalized to integrate to one. -/
theorem oriented_weights {ι : Type*} [Fintype ι] (v c : ι → ℝ)
    (hn : ∀ i, v i*c i ≠ 0)
    (hpair : ∀ i j, 0 ≤ (v i*c i)*(v j*c j))
    (hunit : ∑ i, v i*c i = 1) (i : ι) : 0 < v i*c i := by
  have h : 0 ≤ ∑ j, (v i*c i)*(v j*c j) :=
    Finset.sum_nonneg fun j _ => hpair i j
  rw [← Finset.mul_sum, hunit, mul_one] at h
  exact lt_of_le_of_ne h (Ne.symm (hn i))

/-- The product rule integrates an arbitrary table if the inner functional is
exact on every column and the outer functional integrates its contraction. -/
theorem lift_moment {ι κ : Type*} [Fintype ι] [Fintype κ]
    (v : ι → ℝ) (s inner : κ → ℝ) (D : ι → κ → ℝ) (target : ℝ)
    (hz : ∀ j, ∑ i, v i*D i j = inner j) (hx : ∑ j, s j*inner j = target) :
    ∑ j, ∑ i, (v i*s j)*D i j = target := by
  calc
    _ = ∑ j, s j*(∑ i, v i*D i j) := by
      apply Finset.sum_congr rfl
      intro j _
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro i _
      ring
    _ = target := by simpa only [hz] using hx

/-- When all poles stay outside the finite report interval, each moving-root
factor contributes a strictly positive logarithmic derivative. -/
theorem positive_log_derivative (s t z velocity : ℝ) (hst : s < t)
    (houtside : 0 < (s-z)*(t-z)) (hmotion : velocity < 0) :
    0 < (-velocity)*(t-s)/((s-z)*(t-z)) := by
  exact div_pos (mul_pos (neg_pos.mpr hmotion) (sub_pos.mpr hst)) houtside

end CenteredFiberLifting
