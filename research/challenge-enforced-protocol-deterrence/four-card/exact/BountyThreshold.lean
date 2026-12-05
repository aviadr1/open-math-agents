import Mathlib

namespace ProtocolBounty

/-- An uncapped rate must beat both the unit cap and the competing rate. -/
lemma capped_lt (x y : ℝ) : min 1 x < min 1 y ↔ x < 1 ∧ x < y := by
  rw [lt_min_iff, min_lt_iff, min_lt_iff]
  constructor
  · rintro ⟨h, k⟩
    rcases h with h | h
    · exact (lt_irrefl _ h).elim
    · exact ⟨h, k.elim (lt_trans h) id⟩
  · rintro ⟨h, k⟩
    exact ⟨Or.inr h, Or.inr k⟩

/-- Algebraic comparison after reducing the game to its two rate formulas. -/
theorem bountyCriterion {W H b u v c : ℝ}
    (hW : 0 < W) (hG : 0 < H + b) (hF : 0 < H*u + b*v) :
    min 1 (W*c/(H*u+b*v)) < min 1 (W/(H+b)) ↔
      W*c < H*u+b*v ∧ H*(c-u) < b*(v-c) := by
  rw [capped_lt, div_lt_iff₀ hF, div_lt_div_iff₀ hF hG, one_mul,
    show W*c*(H+b) = W*(c*(H+b)) by ring, mul_lt_mul_iff_right₀ hW]
  constructor <;> rintro ⟨h, k⟩ <;> exact ⟨h, by linarith⟩

theorem zeroBounty {W H u c : ℝ} (hW : 0 < W) (hH : 0 < H)
    (hu : 0 < u) (hcu : u ≤ c) :
    min 1 (W/H) ≤ min 1 (W*c/(H*u)) := by
  apply le_of_not_gt
  intro h
  have hh := (bountyCriterion (b := 0) (v := 1) (c := c) hW
    (by simpa using hH) (by simpa using mul_pos hH hu)).mp (by simpa using h)
  have := mul_nonneg hH.le (sub_nonneg.mpr hcu)
  linarith [hh.2]

/-- At δ = 19/243 for three seats and three marks in four cards,
    this is the exact strict-reversal threshold assuming the derived rate formulas. -/
theorem fourCardThreshold (b : ℝ) (hb : 0 ≤ b) :
    min 1 (((143/243)*(5639/5720))/((50/243)*(9/10)+b)) <
      min 1 ((143/243)/(50/243 + b)) ↔ 24550/19683 < b := by
  have h := bountyCriterion (W := (143/243 : ℝ)) (H := 50/243)
    (u := 9/10) (v := 1) (c := 5639/5720) (b := b)
    (by norm_num) (by positivity) (by positivity)
  simp only [mul_one] at h
  rw [h]
  constructor
  · rintro ⟨_, k⟩
    linarith
  · intro k
    constructor <;> linarith

end ProtocolBounty
