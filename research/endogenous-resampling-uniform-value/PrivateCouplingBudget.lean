import Mathlib.Tactic

namespace PrivateCouplingBudget

/-- A probability of disagreement which contracts conditionally has at most
one inverse repair rate of total expected occupation, at every horizon. -/
theorem sum_disagreement (p : ℕ → ℝ) (r : ℝ) (hr : 0 < r)
    (hp : ∀ t, 0 ≤ p t) (h0 : p 0 ≤ 1)
    (hstep : ∀ t, p (t+1) ≤ (1-r)*p t) (n : ℕ) :
    ∑ t ∈ Finset.range n, p t ≤ 1/r := by
  have drift (k : ℕ) : r * (∑ t ∈ Finset.range k, p t) + p k ≤ p 0 := by
    induction k with
    | zero => simp
    | succ k ih =>
      rw [Finset.sum_range_succ, mul_add]
      linarith only [ih, hstep k]
  apply (le_div_iff₀ hr).2
  linarith only [drift n, hp n, h0]

/-- With respective repair rates δ and δ/2, a quadratic entropy cost
per unequal stage sums to a linear budget in δ. -/
theorem entropy_budget (p q cost : ℕ → ℝ) (δ k : ℝ) (hd : 0 < δ) (hk : 0 ≤ k)
    (hp : ∀ t, 0 ≤ p t) (hq : ∀ t, 0 ≤ q t) (hp0 : p 0 ≤ 1) (hq0 : q 0 ≤ 1)
    (h1 : ∀ t, p (t+1) ≤ (1-δ)*p t)
    (h2 : ∀ t, q (t+1) ≤ (1-δ/2)*q t)
    (hc : ∀ t, cost t ≤ (k*δ^2)*(p t+q t)) (n : ℕ) :
    ∑ t ∈ Finset.range n, cost t ≤ 3*k*δ := by
  have h := add_le_add (sum_disagreement p δ hd hp hp0 h1 n)
    (sum_disagreement q (δ/2) (by linarith) hq hq0 h2 n)
  calc
    _ ≤ ∑ t ∈ Finset.range n, (k*δ^2)*(p t+q t) := Finset.sum_le_sum fun t _ => hc t
    _ = _ := by rw [← Finset.mul_sum, Finset.sum_add_distrib]
    _ ≤ (k*δ^2)*(1/δ+1/(δ/2)) := mul_le_mul_of_nonneg_left h (mul_nonneg hk (sq_nonneg _))
    _ = _ := by field_simp; ring

end PrivateCouplingBudget
