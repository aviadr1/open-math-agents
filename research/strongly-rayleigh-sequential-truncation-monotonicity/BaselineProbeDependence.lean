import Mathlib.Tactic

namespace BaselineProbeDependence

/-- The nonnegative local loss can absorb the smaller global factor. -/
theorem component_bound (θ a b c d D : ℝ)
    (hlt : d < 1) (hle : d ≤ D) (hD : D ≤ 1) (hb : d ≤ b) (hc : d ≤ c)
    (h : θ * (1-a)*(1-d) ≤ (1-b)*(1-c)) :
    -(1-θ)*(1-a)*(1-D) ≤ (b-d)*(c-d)+(1-D)*(a+d-b-c) := by
  apply le_of_mul_le_mul_right (a := 1-d) _ (sub_pos.mpr hlt)
  have h₁ := mul_le_mul_of_nonneg_right h (sub_nonneg.mpr hD)
  have h₂ := mul_nonneg (sub_nonneg.mpr hle)
      (mul_nonneg (sub_nonneg.mpr hb) (sub_nonneg.mpr hc))
  nlinarith only [h₁, h₂]

/-- The matching bound for arbitrary finitely many component tables.
The cross term is the full product less its same-index terms. -/
theorem aggregate_bound {ι : Type*} (J : Finset ι) (a b c d : ι → ℝ) (θ : ℝ)
    (hD : (∑ i ∈ J, d i) ≤ 1) (hlt : ∀ i ∈ J, d i < 1)
    (hle : ∀ i ∈ J, d i ≤ ∑ j ∈ J, d j)
    (hb : ∀ i ∈ J, d i ≤ b i) (hc : ∀ i ∈ J, d i ≤ c i)
    (h : ∀ i ∈ J, θ*(1-a i)*(1-d i) ≤ (1-b i)*(1-c i)) :
    ((∑ i ∈ J, (b i - d i))*(∑ i ∈ J, (c i - d i)) -
      ∑ i ∈ J, (b i-d i)*(c i-d i)) -
      (J.card-1 : ℝ)*(1-θ)*(1-∑ i ∈ J, d i) ≤
    (1-∑ i ∈ J, b i)*(1-∑ i ∈ J, c i) -
      θ*(1-∑ i ∈ J, a i)*(1-∑ i ∈ J, d i) := by
  have hh := Finset.sum_le_sum fun i hi =>
    component_bound θ (a i) (b i) (c i) (d i) (∑ j ∈ J, d j)
      (hlt i hi) (hle i hi) hD (hb i hi) (hc i hi) (h i hi)
  simp_rw [Finset.sum_add_distrib, ← Finset.sum_mul, ← Finset.mul_sum,
    Finset.sum_sub_distrib] at hh
  simp only [Finset.sum_add_distrib, Finset.sum_const, nsmul_eq_mul, mul_one] at hh
  simp only [Finset.sum_sub_distrib]
  linarith only [hh]

/-- Every component is tight and the combined sign is strictly reversed. -/
theorem sharp_scalar_family (m t : ℝ) (hm : 1 < m) (ht : 0 < t) (hmt : m*t < 1) :
    (1-m*t)^2-(1-t)*(1-m*t) = -(m-1)*t*(1-m*t) ∧
    (1-m*t)^2-(1-t)*(1-m*t) < 0 := by
  have he : (1-m*t)^2-(1-t)*(1-m*t) = -(m-1)*t*(1-m*t) := by ring
  refine ⟨he, ?_⟩
  rw [he]
  exact mul_neg_of_neg_of_pos (mul_neg_of_neg_of_pos (neg_lt_zero.mpr (sub_pos.mpr hm)) ht)
    (sub_pos.mpr hmt)

end BaselineProbeDependence
