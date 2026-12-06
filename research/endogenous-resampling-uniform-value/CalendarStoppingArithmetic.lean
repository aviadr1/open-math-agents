import Mathlib.Tactic

namespace CalendarStoppingArithmetic

/-- At the matching threshold the absorbing excess estimates the negative
running drift at the privately selected trial. -/
theorem stop_drift {s f l m : ℝ} (hs : 0 < s) :
    (f/s)*(s*(1-2*m)-l) = -2*f*(m-(1-l/s)/2) := by
  field_simp (disch := positivity)
  ring

/-- Calibrating a trial after a continued opportunity estimates unweighted drift. -/
theorem continued_score {s δ f m mstar : ℝ} (hs : 0 < s) (h : f/s < δ) :
    (δ-f/s) * (((1-s)/2+s*m-((1-s)/2+s*mstar))/(s*(δ-f/s))) = m-mstar := by
  have hn : δ-f/s ≠ 0 := ne_of_gt (sub_pos.mpr h)
  generalize hr : δ-f/s = r at hn ⊢
  field_simp [hn, ne_of_gt hs]
  ring

/-- All signed weights in the mean-payoff reduction correspond to active tests. -/
theorem encoded_weight {W w : ℝ} (hW : 0 < W) (low : -W ≤ w) (high : w ≤ W) :
    let s := W/(2*W+w)
    1/4 < s ∧ s ≤ 1 ∧ -(1-1/(4*s))/2+1/4 = w/(8*W) := by
  dsimp only
  have hD : 0 < 2*W+w := by linarith
  refine ⟨(lt_div_iff₀ hD).2 (by linarith), (div_le_one hD).2 (by linarith), ?_⟩
  field_simp (disch := first | positivity | linarith)
  ring

end CalendarStoppingArithmetic
