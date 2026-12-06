import Mathlib.Tactic

namespace FullExclusionMargin

/-- The diagonal corner identity and the product of squared sines control
    the smaller eigenvalue on every principal plane. -/
theorem corner_slack (p q a b vol : ℝ)
    (hp : 0 ≤ p) (hq : 0 ≤ q) (ha : a ≤ 1) (hb : 0 ≤ b)
    (hvol : vol ≤ (1-a)*(1-b)) (hcorner : p+q-1=p*q*vol) :
    (p+q-1)*b ≤ (1-p)*(1-q)-p*q*a := by
  have hpq : 0 ≤ p*q := mul_nonneg hp hq
  have hv : vol ≤ 1-a := by nlinarith [mul_nonneg (sub_nonneg.mpr ha) hb]
  have h : vol*b ≤ 1-a-vol := by nlinarith [mul_le_mul_of_nonneg_right hv hb]
  have key := mul_le_mul_of_nonneg_left h hpq
  rw [hcorner]
  nlinarith

/-- Dividing the plane determinant by the trace gives a lower eigenvalue bound. -/
theorem small_root_bound (p q lo hi δ : ℝ)
    (hs : lo+hi=2-p-q) (htrace : 0<2-p-q) (hproduct : δ ≤ lo*hi) :
    δ/(2-p-q) ≤ lo := by
  apply (div_le_iff₀ htrace).2
  rw [← hs]
  nlinarith [sq_nonneg lo]

/-- Every entrywise rational witness transferred through the rank-one repair
    has a strict positive diagonal excess under the same report. -/
theorem transferred_excess (a b c d : ℝ) (hab : a=b) (ha : 0<a)
    (hcd : c<d) : b*c<a*d := by
  rw [← hab]
  exact mul_lt_mul_of_pos_left hcd ha

end FullExclusionMargin
