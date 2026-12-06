import Mathlib.Tactic

namespace GridSeparation

open scoped BigOperators

/-- On a product grid, the mean-zero column gauge cancels the mixed term in the local support bound. -/
theorem square_average {ι κ : Type*} [Fintype ι] [Fintype κ]
    (p : ι → ℝ) (q U : κ → ℝ) (V : ι → ℝ) (e : ι → κ → ℝ)
    (hu : ∑ j, q j * U j = 0) :
    (∑ i, p i * ∑ j, q j * (V i * e i j - (U j - V i - e i j)^2 / 4)) =
    ∑ i, p i * ∑ j, q j * (-(U j + V i - e i j)^2 / 4) := by
  apply Finset.sum_congr rfl
  intro i _
  congr 1
  have he (j : κ) : q j * (V i * e i j - (U j - V i - e i j)^2 / 4) =
      q j * (-(U j + V i - e i j)^2 / 4) + (q j * U j) * V i := by ring
  simp only [he, Finset.sum_add_distrib, ← Finset.sum_mul, hu, zero_mul, add_zero]

/-- Every residual with zero row and column means is orthogonal to additive tables. -/
theorem interaction_projection {ι κ : Type*} [Fintype ι] [Fintype κ]
    (p : ι → ℝ) (q U : κ → ℝ) (V : ι → ℝ) (r : ι → κ → ℝ)
    (hr : ∀ i, ∑ j, q j * r i j = 0) (hc : ∀ j, ∑ i, p i * r i j = 0) :
    ∑ i, ∑ j, p i * q j * r i j * (U j + V i) = 0 := by
  have he (i : ι) (j : κ) :
      p i * q j * r i j * (U j + V i) =
      (p i * r i j) * (q j * U j) + (q j * r i j) * (p i * V i) := by ring
  simp only [he, Finset.sum_add_distrib]
  rw [Finset.sum_comm (f := fun i j => p i * r i j * (q j * U j))]
  simp only [← Finset.sum_mul, hr, hc, zero_mul, Finset.sum_const_zero, add_zero]

def det3 (a b c d e f g h i : ℝ) : ℝ := a*(e*i-f*h)-b*(d*i-f*g)+c*(d*h-e*g)

/-- At the exhibited unit pivot its determinant is -1, so minus the full
    determinant gives the Schur residual for all four straight lines. -/
theorem residual_orders (t : ℝ) :
    -det3 0 1 0 1 0 0 0 0 t = t ∧
    -det3 0 1 0 1 0 t t 0 0 = -t^2 ∧
    -det3 0 1 t 1 t 0 t 0 0 = t^3 ∧
    -det3 0 1 0 1 0 0 t 0 0 = 0 := by
  unfold det3
  constructor
  · ring
  constructor
  · ring
  constructor <;> ring

end GridSeparation
