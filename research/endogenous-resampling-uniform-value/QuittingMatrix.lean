import Mathlib.Tactic

namespace QuittingMatrix

/-- Play a max-optimal row mix at the higher fixed point against a min-optimal
column mix at the lower one. Only the continue/continue cell changes. -/
theorem rigidity {lo hi old new p q : ℝ} (gap : lo < hi)
    (lower : old ≤ lo) (upper : hi ≤ new)
    (cell : new - old = (hi - lo) * (p*q))
    (p0 : 0 ≤ p) (p1 : p ≤ 1) (q0 : 0 ≤ q) (q1 : q ≤ 1) :
    p = 1 ∧ q = 1 := by
  have prod : 1 ≤ p*q := by
    by_contra! h
    have := mul_lt_mul_of_pos_left h (sub_pos.mpr gap)
    linarith
  have hp := mul_le_mul_of_nonneg_left q1 p0
  have hq := mul_le_mul_of_nonneg_right p1 q0
  constructor <;> linarith

/-- The probability vectors for the three-by-three family have positive
entries, unit mass, and equalize each opposing pure action at value t. -/
theorem equalizers {x t : ℝ} (hx : 0 < x) (ht : 0 < t) (hhalf : t < 1/2)
    (hsmall : t < x) (root : t^2 - (2*x+1)*t + x = 0) :
    (0 < 1-2*t ∧ 0 < t/x ∧ 0 < t*(1-t/x)) ∧
    (t+t+(1-2*t) = 1 ∧ t/x+t*(1-t/x)+t = 1) ∧
    (t*t+(1-2*t)*x = t ∧ t*(t/x)+t*(1-t/x) = t ∧ x*(t/x) = t) := by
  have hxn : x ≠ 0 := ne_of_gt hx
  have htx : t / x < 1 := (div_lt_one hx).2 hsmall
  refine ⟨⟨by linarith, div_pos ht hx, mul_pos ht (sub_pos.mpr htx)⟩,
    ⟨by ring, ?_⟩, ⟨by nlinarith, by ring, ?_⟩⟩
  · field_simp
    nlinarith
  · field_simp

/-- For the diagonal example with stage weight λ = s² and running payoff 1,
the discounted fixed point is s/(1+s). -/
theorem diagonal_discount {s : ℝ} (hs : 0 < s) :
    let v := s/(1+s)
    let u := (1-s^2)*v+s^2
    u/(1+u) = v := by
  dsimp
  have hn : 1+s ≠ 0 := by linarith
  have hu : (1-s^2)*(s/(1+s))+s^2 = s := by field_simp; ring
  rw [hu]

end QuittingMatrix
