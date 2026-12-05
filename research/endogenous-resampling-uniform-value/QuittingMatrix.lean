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

/-- Equalizing public strategies when mutual continuation moves to a
different live state of value z.  Each omitted pure-action payoff is v
directly from the corresponding coordinate of the mix. -/
theorem switching_equalizers {x z v : ℝ} (hx : 0 < x) (hv : 0 < v)
    (half : v < 1/2) (small : z < x) (eqn : v*(1+2*x-z) = x) :
    (0 < 1-2*v ∧ 0 < v/x ∧ 0 < v*(1-z/x)) ∧
    (v+v+(1-2*v) = 1 ∧ v/x+v*(1-z/x)+v = 1) ∧
    (v*z+(1-2*v)*x = v ∧ z*(v/x)+v*(1-z/x) = v ∧ x*(v/x) = v) := by
  have hn : x ≠ 0 := ne_of_gt hx
  refine ⟨⟨by linarith, div_pos hv hx, mul_pos hv (sub_pos.mpr ((div_lt_one hx).2 small))⟩,
    ⟨by ring, ?_⟩, ⟨by nlinarith only [eqn], by ring, ?_⟩⟩
  · field_simp
    nlinarith only [eqn]
  · field_simp

theorem two_mode_values :
    let a : ℝ := (13 - Real.sqrt 73)/12
    let b := 1/(4-2*a)
    (1/3 < a ∧ a < 1/2) ∧ (0 < b ∧ b < 1/3) ∧
    (a*(3-b) = 1 ∧ b*(2-a) = 1/2) := by
  let a : ℝ := (13 - Real.sqrt 73)/12
  change (1/3 < a ∧ a < 1/2) ∧ (0 < 1/(4-2*a) ∧ 1/(4-2*a) < 1/3) ∧ _
  have sq := Real.sq_sqrt (show (0:ℝ) ≤ 73 by norm_num)
  have nn := Real.sqrt_nonneg (73:ℝ)
  have lo : 1/3 < a := by
    dsimp [a]
    nlinarith [sq_nonneg (Real.sqrt 73 - 9)]
  have hi : a < 1/2 := by
    dsimp [a]
    by_contra! contra
    nlinarith [mul_nonneg nn (show 0 ≤ 7 - Real.sqrt 73 by linarith)]
  have quad : 6*a^2-13*a+4=0 := by dsimp [a]; nlinarith
  have hd : 0 < 4-2*a := by linarith
  refine ⟨⟨lo, hi⟩, ⟨div_pos zero_lt_one hd, (div_lt_iff₀ hd).2 (by linarith)⟩, ?_, ?_⟩
  · change a*(3-1/(4-2*a))=1
    have transfer : 3-1/(4-2*a) = (3*(4-2*a)-1)/(4-2*a) := by
      rw [sub_div, mul_div_cancel_right₀ _ (ne_of_gt hd)]
    rw [transfer, ← mul_div_assoc, div_eq_iff (ne_of_gt hd)]
    nlinarith
  · change 1/(4-2*a)*(2-a)=1/2
    field_simp
    ring

end QuittingMatrix
