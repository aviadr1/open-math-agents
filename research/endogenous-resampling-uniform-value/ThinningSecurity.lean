import Mathlib.Tactic

namespace ThinningSecurity

/-- After a previous test the remaining active probability and predictive
strength have complementary bounds.  The product is the guessing advantage. -/
theorem post_test_advantage {x t a s : ℝ} (hx : 0 ≤ x)
    (ht : 0 ≤ t) (ha : 0 ≤ a) (hat : a ≤ t) (hs : s ≤ (1-t)/2) :
    s*(2*(1/2+x+x*a)-1) ≤ x := by
  have hp : 0 ≤ 2*(1/2+x+x*a)-1 := by nlinarith [mul_nonneg hx ha]
  have hm := mul_le_mul_of_nonneg_right hs hp
  nlinarith only [hm, mul_le_mul_of_nonneg_left hat hx, mul_nonneg (mul_nonneg hx ha) ht]

/-- With a register report h dates old one may instead pay the residual
active probability even if the flag has heated for a long time. -/
theorem delayed_advantage {x a b s : ℝ} (hx : 0 ≤ x)
    (ha : 0 ≤ a) (hab : a ≤ b) (hs : s ≤ 1/2) :
    s*(2*(1/2+x+x*a)-1) ≤ x+x*b := by
  have hp : 0 ≤ 2*(1/2+x+x*a)-1 := by nlinarith [mul_nonneg hx ha]
  nlinarith only [mul_le_mul_of_nonneg_right hs hp, mul_le_mul_of_nonneg_left hab hx]

/-- The expected positive and negative matching deviations are balanced by
perpetual continuation. -/
theorem absolute_excess {up down ε : ℝ} (h : -ε ≤ up-down) :
    up+down ≤ 2*up+ε := by linarith

end ThinningSecurity
