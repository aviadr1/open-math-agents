import Mathlib.Tactic
import Mathlib.LinearAlgebra.Matrix.Determinant.Basic

namespace RectangularOddsBound

/-- The Hessian after taking the indicated derivatives in the homogenizing variable. -/
def hessian (n a b c d : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![n * (n - 1) * a, (n - 1) * b, (n - 1) * c;
     (n - 1) * b, 0, d;
     (n - 1) * c, d, 0]

theorem odds_of_hessian (n a b c d : ℝ) (hn : 1 < n) (hb : 0 ≤ b)
    (hc : 0 ≤ c) (hd : 0 ≤ d) (h : 0 ≤ (hessian n a b c d).det) :
    n * a * d ≤ 2 * (n - 1) * b * c := by
  have hn' : 0 < n - 1 := sub_pos.mpr hn
  rcases hd.eq_or_lt with hz | hd'
  · subst d
    simpa using mul_nonneg (mul_nonneg (mul_nonneg (by norm_num) hn'.le) hb) hc
  have hid : (hessian n a b c d).det =
      (d * (n - 1)) * (2 * (n - 1) * b * c - n * a * d) := by
    rw [Matrix.det_fin_three]
    simp [hessian]
    ring
  rw [hid] at h
  exact sub_nonneg.mp (nonneg_of_mul_nonneg_right h (mul_pos hd' hn'))

/-- With squared odds multiplier u², the largest upward probability difference is
(u-1)/(u+1). Only nonnegativity of the baseline is needed for this implication. -/
theorem posterior_increase (u p q : ℝ) (hu : 1 ≤ u) (hp : 0 ≤ p)
    (h : q * (1 - p) ≤ u^2 * p * (1 - q)) :
    q - p ≤ (u - 1) / (u + 1) := by
  have h₁ : 0 < u + 1 := by linarith
  have h₂ : 0 < 1 + (u^2 - 1) * p := by
    have hu₂ : 0 ≤ u^2 - 1 := by nlinarith [sq_nonneg (u-1)]
    linarith [mul_nonneg hu₂ hp]
  apply (le_div_iff₀ h₁).mpr
  apply le_of_mul_le_mul_right (a := 1 + (u^2 - 1) * p) _ h₂
  have hh := mul_le_mul_of_nonneg_right h h₁.le
  nlinarith [mul_nonneg (sub_nonneg.mpr hu) (sq_nonneg ((u + 1) * p - 1))]

end RectangularOddsBound
