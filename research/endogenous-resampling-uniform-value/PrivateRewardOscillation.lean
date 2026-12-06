import Mathlib.Tactic

namespace PrivateRewardOscillation

open scoped BigOperators

variable {ι : Type*} [Fintype ι]

def step (K : ι → ι → ℝ) (f : ι → ℝ) (i : ι) : ℝ := ∑ k, K i k * f k

/-- On stochastic rows the sum of positive row differences is total variation. -/
theorem step_bound (K : ι → ι → ℝ) (ρ d : ℝ) (f : ι → ℝ)
    (rows : ∀ i, ∑ k, K i k = 1)
    (tv : ∀ i j, ∑ k, max (K i k - K j k) 0 ≤ ρ)
    (osc : ∀ i j, f i - f j ≤ d) (i j : ι) :
    step K f i - step K f j ≤ ρ * d := by
  classical
  have : Nonempty ι := ⟨i⟩
  obtain ⟨m, _, hm⟩ := Finset.exists_min_image Finset.univ f Finset.univ_nonempty
  have hd : 0 ≤ d := by simpa using osc i i
  have centered (l : ι) :
      ∑ k, K l k * (f k - f m) = step K f l - f m := by
    simp only [mul_sub, Finset.sum_sub_distrib, ← Finset.sum_mul, rows, one_mul, step]
  calc
    step K f i - step K f j =
        ∑ k, (K i k - K j k) * (f k - f m) := by
          simp only [sub_mul, Finset.sum_sub_distrib, centered]
          ring
    _ ≤ ∑ k, max (K i k - K j k) 0 * d := by
          apply Finset.sum_le_sum
          intro k _
          exact (mul_le_mul_of_nonneg_right (le_max_left _ _)
            (sub_nonneg.mpr (hm k (Finset.mem_univ _)))).trans
            (mul_le_mul_of_nonneg_left (osc k m) (le_max_right _ _))
    _ ≤ ρ * d := by rw [← Finset.sum_mul]; exact mul_le_mul_of_nonneg_right (tv i j) hd

def atTime (K : ι → ι → ℝ) (f : ι → ℝ) : ℕ → ι → ℝ
  | 0 => f
  | n+1 => step K (atTime K f n)

theorem time_bound (K : ι → ι → ℝ) (ρ d : ℝ) (f : ι → ℝ)
    (rows : ∀ i, ∑ k, K i k = 1)
    (tv : ∀ i j, ∑ k, max (K i k - K j k) 0 ≤ ρ)
    (osc : ∀ i j, f i - f j ≤ d) (n : ℕ) (i j : ι) :
    atTime K f n i - atTime K f n j ≤ ρ^n * d := by
  induction n generalizing i j with
  | zero => simpa [atTime] using osc i j
  | succ n ih =>
    simpa [atTime, pow_succ, mul_assoc, mul_comm, mul_left_comm] using
      step_bound K ρ (ρ^n * d) (atTime K f n) rows tv ih i j

theorem block_bound (K : ι → ι → ℝ) (ρ d : ℝ) (f : ι → ℝ)
    (rows : ∀ i, ∑ k, K i k = 1)
    (tv : ∀ i j, ∑ k, max (K i k - K j k) 0 ≤ ρ)
    (osc : ∀ i j, f i - f j ≤ d) (H : ℕ) (i j : ι) :
    (∑ n ∈ Finset.range H, atTime K f n i) - (∑ n ∈ Finset.range H, atTime K f n j)
      ≤ (∑ n ∈ Finset.range H, ρ^n) * d := by
  rw [← Finset.sum_sub_distrib, Finset.sum_mul]
  exact Finset.sum_le_sum fun n _ => time_bound K ρ d f rows tv osc n i j

/-- Subtracting two rows of the persistent-redraw kernel cancels the fresh mean. -/
theorem persistent_step (ρ : ℝ) (q f : ι → ℝ) (i j : ι) [DecidableEq ι] :
    let K := fun (l k : ι) => (if l = k then ρ else 0) + (1-ρ)*q k
    step K f i - step K f j = ρ * (f i - f j) := by
  dsimp [step]
  simp only [add_mul, Finset.sum_add_distrib, ite_mul, zero_mul,
    Finset.sum_ite_eq, Finset.mem_univ, if_true]
  ring

theorem persistent_block (ρ : ℝ) (q f : ι → ℝ) (H : ℕ) (i j : ι) [DecidableEq ι] :
    let K := fun (l k : ι) => (if l = k then ρ else 0) + (1-ρ)*q k
    (∑ n ∈ Finset.range H, atTime K f n i) - (∑ n ∈ Finset.range H, atTime K f n j)
      = (∑ n ∈ Finset.range H, ρ^n) * (f i - f j) := by
  intro K
  have h (n : ℕ) : atTime K f n i - atTime K f n j = ρ^n * (f i - f j) := by
    induction n with
    | zero => simp [atTime]
    | succ n ih =>
      change step K (atTime K f n) i - step K (atTime K f n) j = _
      rw [persistent_step, ih, pow_succ]
      ring
  rw [← Finset.sum_sub_distrib, Finset.sum_mul]
  exact Finset.sum_congr rfl fun n _ => h n

end PrivateRewardOscillation
