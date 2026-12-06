import Mathlib.Tactic

namespace FullBlockBudget

/-- Adding an independent trial keeps the probability of at most one failure
below one, given the corresponding bound for the old trials. -/
theorem appendTrial (none one d : ℝ) (hd : 0 ≤ d)
    (hd' : d ≤ 1) (hn' : none ≤ 1) (ht : none + one ≤ 1) :
    none*d + (one*d + none*(1-d)) ≤ 1 := by
  nlinarith only [mul_nonneg hd (sub_nonneg.mpr ht),
    mul_nonneg (sub_nonneg.mpr hd') (sub_nonneg.mpr hn')]

/-- The diagonal budget available at one principal plane pays for all
four-dimensional comparisons involving that plane. -/
theorem exactlyOneBudget {ι : Type*} [DecidableEq ι] (J : Finset ι) (d : ι → ℝ)
    (lo : ∀ i, 0 ≤ d i) (hi : ∀ i, d i ≤ 1) :
    ∑ j ∈ J, (1-d j) * ∏ k ∈ J.erase j, d k ≤ 1 - ∏ k ∈ J, d k := by
  induction J using Finset.induction_on with
  | empty => simp
  | @insert i J hnot ih =>
    rw [Finset.sum_insert hnot, Finset.prod_insert hnot, Finset.erase_insert hnot]
    have rewriteSum :
        ∑ j ∈ J, (1-d j) * ∏ k ∈ (insert i J).erase j, d k =
        d i * ∑ j ∈ J, (1-d j) * ∏ k ∈ J.erase j, d k := by
      rw [Finset.mul_sum]
      apply Finset.sum_congr rfl
      intro j hj
      have hne : j ≠ i := fun h => hnot (h ▸ hj)
      rw [Finset.erase_insert_of_ne hne.symm, Finset.prod_insert]
      · ring
      · exact fun h => hnot (Finset.mem_of_mem_erase h)
    rw [rewriteSum]
    have hle : ∏ k ∈ J, d k ≤ 1 := Finset.prod_le_one (fun k _ => lo k) (fun k _ => hi k)
    have budget := appendTrial (∏ k ∈ J, d k)
      (∑ j ∈ J, (1-d j) * ∏ k ∈ J.erase j, d k) (d i)
      (lo i) (hi i) hle (by linarith only [ih])
    nlinarith only [budget]

end FullBlockBudget
