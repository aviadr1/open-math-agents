import Mathlib.Tactic

namespace ZeroCurveQuadrature

/-- A common real fractional-linear probe change preserves the Rayleigh difference. -/
theorem shift (a b d c : ℝ) :
    (b+c*a)^2 - a*(d+2*c*b+c^2*a) = b^2-a*d := by ring

/-- At a zero of the centered single-probe term the normalized completion is nonpositive. -/
theorem ratio_at_node (a d : ℝ) (ha : a ≠ 0) (h : a*d ≤ 0) : d/a ≤ 0 := by
  rcases lt_or_gt_of_ne ha with hneg | hpos
  · apply div_nonpos_of_nonneg_of_nonpos _ hneg.le
    by_contra! hbad
    exact (not_lt_of_ge h) (mul_pos_of_neg_of_neg hneg hbad)
  · apply div_nonpos_of_nonpos_of_nonneg _ hpos.le
    by_contra! hbad
    exact (not_lt_of_ge h) (mul_pos hpos hbad)

/-- The probability quadrature certifies the sign simultaneously for any completion
having the indicated Rayleigh inequalities at its nodes. -/
theorem quadrature_sign {ι : Type*} [Fintype ι] (p a d : ι → ℝ)
    (hp : ∀ i, 0 ≤ p i) (ha : ∀ i, a i ≠ 0) (h : ∀ i, a i * d i ≤ 0)
    (reported base : ℝ) (hb : 0 < base)
    (rep : reported / base = ∑ i, p i * (d i / a i)) : reported ≤ 0 := by
  have hn : reported / base ≤ 0 := rep ▸ Finset.sum_nonpos
    (fun i _ => mul_nonpos_of_nonneg_of_nonpos (hp i) (ratio_at_node _ _ (ha i) (h i)))
  simpa using (div_le_iff₀ hb).mp hn

end ZeroCurveQuadrature
