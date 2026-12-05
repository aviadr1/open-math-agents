import Mathlib.Tactic

namespace ReportExclusion

/-- Sector weights after one nonempty-witness report. The last factor is
the neutral probability product over the other slots. -/
theorem witness_pair (x y f g r : ℝ) :
    (x*(1-g*r))*(y*(1-f*r))-(1-f*g*r)*(x*y*(1-r))
      = x*y*(1-f)*(1-g)*r := by ring

/-- Newton's inequality and its converse at three nonnegative fields. -/
theorem three_fields (s e : ℝ) (hs : 0 ≤ s) (he : 0 ≤ e) :
    (∃ x y z : ℝ, 0 ≤ x ∧ 0 ≤ y ∧ 0 ≤ z ∧ x+y+z=s ∧ x*y+y*z+z*x=e)
      ↔ 3*e ≤ s^2 := by
  constructor
  · rintro ⟨x, y, z, _, _, _, hsum, hpair⟩
    rw [← hsum, ← hpair]
    nlinarith [sq_nonneg (x-y), sq_nonneg (y-z), sq_nonneg (z-x)]
  · intro h
    let d := Real.sqrt (s^2-3*e)
    have hd : 0 ≤ d := Real.sqrt_nonneg _
    have hd2 : d^2 = s^2-3*e := Real.sq_sqrt (by linarith)
    have hds : d ≤ s := by
      by_contra! hlt
      nlinarith [sq_pos_of_pos (sub_pos.mpr hlt), mul_nonneg hs (sub_nonneg.mpr hlt.le)]
    refine ⟨(s-d)/3, (s-d)/3, (s+2*d)/3, by linarith, by linarith, by linarith,
      by ring, ?_⟩
    nlinarith [hd2]

/-- A sharp translation from an odds bound to a difference of probabilities. -/
theorem odds_gap {p q D : ℝ} (hp : 0 ≤ p) (hD : 1 ≤ D)
    (odds : q*(1-p) ≤ D^2*p*(1-q)) :
    (q-p)*(D+1) ≤ D-1 := by
  have pos : 0 < 1+(D^2-1)*p := by
    have hh : 0 ≤ D^2-1 := by nlinarith
    nlinarith [mul_nonneg hh hp]
  by_contra! hbad
  have h := mul_lt_mul_of_pos_right hbad pos
  have aux := mul_le_mul_of_nonneg_right odds (show 0 ≤ D+1 by linarith)
  nlinarith only [h, aux, mul_nonneg (sub_nonneg.mpr hD) (sq_nonneg ((D+1)*p-1))]

theorem two_four_site_bound {p q : ℝ} (h0 : 0 ≤ p)
    (odds : q*(1-p) ≤ (9/8:ℝ)^2*p*(1-q)) : q-p ≤ 1/17 := by
  have := odds_gap h0 (show (1:ℝ) ≤ 9/8 by norm_num) odds
  linarith

end ReportExclusion
