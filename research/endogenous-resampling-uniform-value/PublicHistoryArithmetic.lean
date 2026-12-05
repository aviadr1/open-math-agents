import Mathlib.Tactic

namespace PublicHistoryArithmetic

/-- Finite identity behind the Lambert expression for geometric public rows. -/
theorem shifted_lambert (t : ℝ) (ht : t ≠ 1) (m : ℕ) :
    t^(m+1)/(1-t) = t/(1-t) - ∑ k ∈ Finset.range m, t^(k+1) := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [Finset.sum_range_succ, ← sub_sub, ← ih, pow_succ t (m+1)]
    field_simp [sub_ne_zero.mpr (Ne.symm ht)]
    ring

/-- The selected two-sided public chain has stationary good mass one third. -/
theorem good_mass {g : ℝ} (h : g = (1-g)/4+g/2) : g = 1/3 := by
  linarith

/-- Rational fractional-linear relation used for the two-sided example. -/
theorem mixed_root {x L : ℝ} (hL : 0 ≤ L)
    (h : 2*x = 1/3 - x*(2/3)*L) : x = 1/(6+2*L) := by
  apply (eq_div_iff (by positivity : 6+2*L ≠ 0)).2
  linarith only [show x*(6+2*L) = 6*x+2*x*L by ring,
                 show 2*x = 1/3 - (2/3)*(x*L) by linarith only [h]]

theorem prefix_charge {original added limit : ℝ}
    (hn : 0 ≤ original+added) (hc : added ≤ limit) : -limit ≤ original := by
  linarith

end PublicHistoryArithmetic
