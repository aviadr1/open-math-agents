import Mathlib

namespace ZeroBountySignals

/-- An observer's gain after normalizing the truthful deal mass to one.
Here z = β O_t H, F and T are the rival's check probabilities on false and true deals. -/
def advantage (z L K F T : ℝ) : ℝ := z*(1-F)-L+K*T

lemma gainBound {z L K F T : ℝ} (hK : 0 ≤ K) (h : T ≤ 2*F) :
    advantage z L K F T ≤ (z-L)*(1-F) - (L-2*K)*F := by
  unfold advantage
  nlinarith [mul_nonneg hK (sub_nonneg.mpr h)]

theorem strictWhenRivalMayCall {z L K F T : ℝ} (hz : z ≤ L)
    (hK : 0 ≤ K) (hL : 2*K < L) (hf : 0 < F) (hf' : F ≤ 1) (h : T ≤ 2*F) :
    advantage z L K F T < 0 := by
  apply lt_of_le_of_lt (gainBound hK h)
  nlinarith [mul_nonpos_of_nonpos_of_nonneg (sub_nonpos.mpr hz) (sub_nonneg.mpr hf'),
    mul_pos (sub_pos.mpr hL) hf]

theorem strictBelowPivotal {z L K F T : ℝ} (hz : z < L)
    (hK : 0 ≤ K) (hL : 2*K < L) (hf : 0 ≤ F) (hf' : F ≤ 1) (h : T ≤ 2*F) :
    advantage z L K F T < 0 := by
  by_cases h0 : F = 0
  · subst F
    have := gainBound (z := z) (L := L) hK h
    linarith
  · exact strictWhenRivalMayCall hz.le hK hL (lt_of_le_of_ne hf (Ne.symm h0)) hf' h

/-- At the unmarked signal with only two unmarked cards,
the odds supply a bound even when a truth-to-bluff likelihood ratio is infinite. -/
theorem rareUnmarked {z L K F T : ℝ} (hz : z ≤ L/2) (hz0 : 0 ≤ z)
    (hK : 0 ≤ K) (hL : 2*K < L) (hf : 0 ≤ F) (ht : T ≤ 1) :
    advantage z L K F T < 0 := by
  unfold advantage
  nlinarith [mul_nonneg hz0 hf, mul_nonneg hK (sub_nonneg.mpr ht)]

end ZeroBountySignals
