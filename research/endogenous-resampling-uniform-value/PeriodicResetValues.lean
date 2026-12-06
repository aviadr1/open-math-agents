import Mathlib.Tactic

namespace PeriodicResetValues

noncomputable def value (b : ℝ) : ℝ := -b / (1 + 2 * b)

def biased (b δ : ℝ) : ℝ := (1 - δ) * b + δ

theorem gap_identity {b δ : ℝ} (hb : 0 ≤ b) (hd : 0 ≤ δ) (hd' : δ ≤ 1) :
    value b - value (biased b δ) =
      δ * (1 - b) / ((1 + 2 * b) * (1 + 2 * biased b δ)) := by
  have hu : 0 ≤ biased b δ := add_nonneg (mul_nonneg (sub_nonneg.mpr hd') hb) hd
  have h : 0 < 1 + 2 * b := by linarith
  have h' : 0 < 1 + 2 * biased b δ := by linarith
  unfold value
  field_simp [ne_of_gt h, ne_of_gt h']
  unfold biased
  ring

theorem promise_gap {b δ : ℝ} (hb : 0 ≤ b) (hb' : b ≤ 9 / 16)
    (hd : 0 ≤ δ) (hd' : δ ≤ 1) :
    7 * δ / 102 ≤ value b - value (biased b δ) := by
  rw [gap_identity hb hd hd']
  have hu : 0 ≤ biased b δ := add_nonneg (mul_nonneg (sub_nonneg.mpr hd') hb) hd
  have hU : biased b δ ≤ 1 := by
    unfold biased
    nlinarith [mul_nonneg (sub_nonneg.mpr hd') (show 0 ≤ 1 - b by linarith)]
  have hp : 0 < (1 + 2 * b) * (1 + 2 * biased b δ) := by positivity
  apply (le_div_iff₀ hp).2
  calc
    7 * δ / 102 * ((1 + 2 * b) * (1 + 2 * biased b δ)) ≤
        7 * δ / 102 * ((17 / 8) * 3) := by
          apply mul_le_mul_of_nonneg_left _ (by positivity)
          exact mul_le_mul (by linarith) (by linarith) (by positivity) (by norm_num)
    _ ≤ δ * (1 - b) := by nlinarith [mul_nonneg hd (sub_nonneg.mpr hb')]

theorem same_at_one (δ : ℝ) : value 1 = value (biased 1 δ) := by
  simp [biased]

theorem concrete_gap : value (1/4) - value (3/4) = 2/15 := by norm_num [value]

end PeriodicResetValues
