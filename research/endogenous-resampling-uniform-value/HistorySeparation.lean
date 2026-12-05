import Mathlib.Tactic

namespace HistorySeparation

/-- At the center of the test interval the two induction margins are strict. -/
theorem center_margins (q u : ℝ) (hq : 0 < q) (hq' : q < 1)
    (hu : u < q / (2-q)) :
    u * (1-(1-q)*(1-q)) < 1-2*(1-q)+(1-q)*(1-q) ∧
    u * (1+(1-q)) < 1-(1-q) := by
  have h := (lt_div_iff₀ (show 0 < 2-q by linarith)).mp hu
  constructor
  · nlinarith [mul_pos hq (sub_pos.mpr h)]
  · linarith

/-- One tested false report followed by a truthful neighbor. -/
theorem backward_bounds (s t u w : ℝ) (hs : 0 ≤ s) (ht : 0 ≤ t)
    (margin : u*(1-s*t) ≤ 1-2*s+s*t) :
    (u ≤ w → u ≤ (1-s)-s*(1-t)+s*t*w) ∧
    (w ≤ -u → -(1-s)+s*(1-t)+s*t*w ≤ -u) := by
  constructor <;> intro hw
  · nlinarith [mul_nonneg (mul_nonneg hs ht) (sub_nonneg.mpr hw)]
  · nlinarith [mul_nonneg (mul_nonneg hs ht) (sub_nonneg.mpr hw)]

theorem final_guess (s u : ℝ) (margin : u*(1+s) ≤ 1-s) :
    s*u - (1-s) ≤ -u := by linarith

theorem signal_budget_obstruction (v₁ v₂ w₁ w₂ gap radius net : ℝ)
    (separated : gap ≤ v₁-v₂) (small : 2*radius+net < gap)
    (left : v₁-w₁ ≤ radius) (close : w₁-w₂ ≤ net)
    (right : w₂-v₂ ≤ radius) : False := by linarith

end HistorySeparation
