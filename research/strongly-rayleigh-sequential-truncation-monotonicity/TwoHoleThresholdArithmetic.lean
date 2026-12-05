import Mathlib.Tactic

namespace TwoHoleThresholdArithmetic

/-- This is the denominator-cleared optimal odds-to-probability conversion;
`s` is the square root of the odds ratio and `t` the starting odds. -/
theorem odds_gap (s t : ℝ) (hs : 1 ≤ s) :
    (s^2-1)*t*(s+1) ≤ (s-1)*(1+t)*(1+s^2*t) := by
  nlinarith only [mul_nonneg (sub_nonneg.mpr hs) (sq_nonneg (1-s*t))]

theorem odds_equality (s t : ℝ) (h : s*t = 1) :
    (s^2-1)*t*(s+1) = (s-1)*(1+t)*(1+s^2*t) := by
  have hz : (s-1)*(1-s*t)^2 = 0 := by rw [h]; ring
  linarith only [show (s-1)*(1+t)*(1+s^2*t) - (s^2-1)*t*(s+1) =
    (s-1)*(1-s*t)^2 by ring, hz]

/-- Direct bivariate certificate of the global 9/8 bound. -/
theorem four_site_odds {x y : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) :
    8*(1+x+3*y+x*y) ≤ 9*(1+x+y)^2 := by
  nlinarith only [hx, sq_nonneg x, mul_nonneg hx hy, sq_nonneg (3*y-1)]

theorem four_site_minimum {z w : ℝ} (hz : 1 ≤ z) :
    3/4 ≤ z^2+z*w+w^2 := by
  nlinarith only [sq_nonneg (z+2*w), mul_nonneg (sub_nonneg.mpr hz)
    (show 0 ≤ z+1 by linarith)]

/-- Diagonal discriminant of the paired cap with n exterior sites.
A nonnegative discriminant is necessary for real stability. -/
theorem paired_discriminant {n a : ℝ} (hn : 1 < n) :
    0 ≤ n^2 - 4*a*(n*(n-1)/2) ↔ a ≤ n/(2*(n-1)) := by
  rw [le_div_iff₀ (show 0 < 2*(n-1) by linarith)]
  have hpos : 0 < n := by linarith
  constructor
  · intro h
    apply (le_of_mul_le_mul_left _ hpos)
    nlinarith only [h]
  · intro h
    nlinarith only [mul_le_mul_of_nonneg_left h hpos.le]

end TwoHoleThresholdArithmetic
