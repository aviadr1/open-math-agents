import Mathlib.Tactic
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic

namespace LaminarReportOdds

/-- The determinant inequality at a positive slack pivot, in the six
multinomial-normalized cells. -/
theorem six_cell_bound (a b c e f g : ℝ) (ha : 0 ≤ a)
    (hd : 0 ≤ (!![a, b, c; b, e, f; c, f, g] : Matrix (Fin 3) (Fin 3) ℝ).det) :
    (a*f-b*c)^2 ≤ (b^2-a*e)*(c^2-a*g) := by
  rw [Matrix.det_fin_three] at hd
  simp at hd
  nlinarith [mul_nonneg ha (sub_nonneg.mpr hd)]

/-- A curvature test with no division or square roots. The conclusion
undoes the multinomial factor k/(k-1) for the adjacent raw odds. -/
theorem no_rise (k a b c e f g : ℝ) (hbc : 0 ≤ b*c)
    (hdet : (a*f-b*c)^2 ≤ (b^2-a*e)*(c^2-a*g))
    (hcurv : (k-1)^2*((b^2-a*e)*(c^2-a*g)) ≤ (b*c)^2) :
    (k-1)*(a*f) ≤ k*(b*c) := by
  have hh := (mul_le_mul_of_nonneg_left hdet (sq_nonneg (k-1))).trans hcurv
  have hs : ((k-1)*(a*f-b*c))^2 ≤ (b*c)^2 := by
    calc
      _ = (k-1)^2*(a*f-b*c)^2 := mul_pow _ _ _
      _ ≤ _ := hh
  have hlin : (k-1)*(a*f-b*c) ≤ b*c := by
    by_contra! h
    have := mul_self_lt_mul_self hbc h
    nlinarith only [this, hs]
  linarith only [hlin]

end LaminarReportOdds
