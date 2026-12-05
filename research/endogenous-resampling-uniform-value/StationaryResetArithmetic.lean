import Mathlib.Tactic

namespace StationaryResetArithmetic

noncomputable def value (b : ℝ) : ℝ := -b / (1 + 2*b)

theorem product_gap {b u η : ℝ} (hb : 0 ≤ b) (hbu : b ≤ u) (hu : u ≤ 1)
    (hη : 0 ≤ η) (shift : η/4 ≤ u-b) :
    η/36 ≤ value b - value u := by
  have bpos : 0 < 1+2*b := by linarith
  have upos : 0 < 1+2*u := by linarith
  have ident : value b - value u = (u-b)/((1+2*b)*(1+2*u)) := by
    unfold value
    field_simp
    ring
  rw [ident, le_div_iff₀ (mul_pos bpos upos)]
  have bound : (1+2*b)*(1+2*u) ≤ (3:ℝ)*3 :=
    mul_le_mul (by linarith) (by linarith) (le_of_lt upos) (by norm_num)
  nlinarith only [shift, mul_le_mul_of_nonneg_left bound hη]

theorem hazard_cancellation {w T s h m : ℝ} (hs : 0 < s)
    (balance : w*(1-h) = 2*s*T*h) :
    w*(1-h)*(m-1-value s) + T*h*(s*(1-2*m)-value s) = 0 := by
  rw [balance]
  unfold value
  field_simp [show (1+2*s) ≠ 0 by linarith]
  ring

noncomputable def periodValue (H : ℝ) : ℝ := -(H-1)/(4*H-2)

theorem root_equation {H : ℝ} (h : 1 ≤ H) :
    H*periodValue H = (H-1) * (-(1+2*periodValue H)/2) := by
  have denom : 4*H-2 ≠ 0 := by linarith
  unfold periodValue
  field_simp (disch := linarith)
  ring

theorem period_difference {H : ℝ} (h : 1 ≤ H) :
    periodValue H - value (1/4) = (2-H)/(6*(2*H-1)) := by
  unfold periodValue value
  norm_num
  field_simp (disch := linarith)
  ring

end StationaryResetArithmetic
