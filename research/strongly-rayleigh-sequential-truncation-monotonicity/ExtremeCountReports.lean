import Mathlib.Tactic

namespace ExtremeCountReports

/-- All two-pattern pooling weights preserve the cell inequality precisely under
the rational endpoint discriminant test, including degenerate cells. -/
theorem all_mixtures (a m d : ℝ) (ha : 0 ≤ a) (hd : 0 ≤ d) :
    (∀ t : ℝ, 0 < t → 0 ≤ a + t*m + t^2*d) ↔ 0 ≤ m ∨ m^2 ≤ 4*a*d := by
  constructor
  · intro h
    by_cases hm : 0 ≤ m
    · exact Or.inl hm
    · right
      have hn : m < 0 := lt_of_not_ge hm
      by_cases hz : d = 0
      · subst d
        have hbad := h ((a+1)/(-m)) (div_pos (by linarith) (by linarith))
        have hne : m ≠ 0 := ne_of_lt hn
        have he : ((a+1)/(-m))*m = -(a+1) := by field_simp
        rw [he] at hbad
        linarith
      · have hp : 0 < d := lt_of_le_of_ne hd (Ne.symm hz)
        have htest := h ((-m)/(2*d)) (div_pos (by linarith) (by positivity))
        field_simp [hz] at htest
        nlinarith
  · intro h t ht
    rcases h with hm | hdisc
    · positivity
    · by_cases hz : d = 0
      · subst d
        have : m = 0 := by nlinarith [sq_nonneg m]
        simpa [this] using ha
      · have hp : 0 < d := lt_of_le_of_ne hd (Ne.symm hz)
        have hprod : 0 ≤ (4*d)*(a+t*m+t^2*d) := by
          nlinarith [sq_nonneg (2*d*t+m)]
        exact nonneg_of_mul_nonneg_right hprod (by positivity : 0 < 4*d)

theorem four_slot_bound (r : ℝ) (hr : 1 ≤ r) :
    r/(r+2) - 2/3 = (r-4)/(3*(r+2)) := by
  have hd : r+2 ≠ 0 := by linarith
  field_simp
  ring

end ExtremeCountReports
