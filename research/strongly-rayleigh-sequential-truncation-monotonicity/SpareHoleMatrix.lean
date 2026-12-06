import Mathlib.Tactic

namespace SpareHoleMatrix

structure Form where
  a : ℝ
  b : ℝ
  c : ℝ
  d : ℝ
  e : ℝ
  f : ℝ

def det (k : Form) := k.a*k.d*k.f + 2*k.b*k.c*k.e
  - k.a*k.e^2 - k.d*k.c^2 - k.f*k.b^2

def g₀ (k : Form) := k.d*k.f-k.e^2 + (k.c*k.e-k.b*k.f) + (k.b*k.e-k.c*k.d)
def g₁ (k : Form) := k.c*k.e-k.b*k.f + (k.a*k.f-k.c^2) + (k.b*k.c-k.a*k.e)
def g₂ (k : Form) := k.b*k.e-k.c*k.d + (k.b*k.c-k.a*k.e) + (k.a*k.d-k.b^2)

def eval (k : Form) (x y z : ℝ) :=
  x*(k.a*x+k.b*y+k.c*z) + y*(k.b*x+k.d*y+k.e*z) + z*(k.c*x+k.e*y+k.f*z)

/-- Direct verification of the rational witness supplied by the adjugate. -/
theorem witness_value (k : Form) :
    eval k (g₀ k) (g₁ k) (g₂ k) = det k * (g₀ k + g₁ k + g₂ k) := by
  unfold eval det g₀ g₁ g₂
  ring

theorem strict_witness (k : Form) (hd : det k < 0)
    (h₀ : 0 < g₀ k) (h₁ : 0 < g₁ k) (h₂ : 0 < g₂ k) :
    ∃ x y z : ℝ, 0 < x ∧ 0 < y ∧ 0 < z ∧ eval k x y z < 0 := by
  refine ⟨_, _, _, h₀, h₁, h₂, ?_⟩
  rw [witness_value]
  exact mul_neg_of_neg_of_pos hd (by linarith)

theorem example_values :
    let k : Form := ⟨135028, -3586, -16820, 3000, 5624, 9664⟩
    det k = -650689792512 ∧ g₀ k = -32285616 ∧ g₁ k = 262976664 ∧ g₂ k = -276564012 := by
  norm_num [det, g₀, g₁, g₂]

end SpareHoleMatrix
