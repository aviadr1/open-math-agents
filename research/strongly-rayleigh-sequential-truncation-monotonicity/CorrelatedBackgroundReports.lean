import Mathlib.Tactic

namespace CorrelatedBackgroundReports

/-- Twice a minor of a matrix product as a sum over ordered pairs.
The two factors in each summand are minors of the component matrices. -/
theorem contracted_minor {ι : Type*} [Fintype ι] (a b c d : ι → ℝ) :
    (∑ i, ∑ j, (a i * b j - a j * b i) * (c i * d j - c j * d i)) =
    2 * ((∑ i, a i * c i) * (∑ j, b j * d j) -
         (∑ i, a i * d i) * (∑ j, b j * c j)) := by
  calc
    _ = ∑ i, ∑ j, (a i * c i * (b j * d j) - a i * d i * (b j * c j)
        - b i * c i * (a j * d j) + b i * d i * (a j * c j)) := by
          apply Finset.sum_congr rfl
          intro i _
          apply Finset.sum_congr rfl
          intro j _
          ring
    _ = _ := by
      simp only [Finset.sum_add_distrib, Finset.sum_sub_distrib,
        ← Finset.mul_sum, ← Finset.sum_mul]
      ring

/-- One step of the reverse-minor argument, with either choice of sign. -/
theorem contracted_minor_sign {ι : Type*} [Fintype ι] (a b c d : ι → ℝ) (s : ℝ)
    (h : ∀ i j, 0 ≤ s * ((a i * b j - a j * b i) * (c i * d j - c j * d i))) :
    0 ≤ s * ((∑ i, a i * c i) * (∑ j, b j * d j) -
             (∑ i, a i * d i) * (∑ j, b j * c j)) := by
  have hn := Finset.sum_nonneg (s := Finset.univ) fun i _ =>
    Finset.sum_nonneg (s := Finset.univ) fun j _ => h i j
  simp only [← Finset.mul_sum, contracted_minor] at hn
  linarith

def base (t a x : ℝ) := t * (1 + 2*x) + a*x^2

def slope (t a x : ℝ) := 2*t + 2*a*x

theorem wronskian (t a b c x : ℝ) :
    slope t a x * base b c x - base t a x * slope b c x =
    2 * (a*b - t*c) * x * (1+x) := by
  unfold base slope
  ring

/-- The signed derivative has the stability-compatible sign everywhere
exactly when the two background indicator masses satisfy independence. -/
theorem all_signs_iff (t a b c : ℝ) :
    (∀ x, 0 ≤ slope t a x * base b c x - base t a x * slope b c x) ↔
    a*b = t*c := by
  simp only [wronskian]
  constructor
  · intro h
    have h₁ := h 1
    have h₂ := h (-(1/2))
    nlinarith
  · intro h x
    simp [h]

end CorrelatedBackgroundReports
