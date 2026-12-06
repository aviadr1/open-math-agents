import Mathlib.Tactic

namespace TwoHoleHitTests

/-- Finite mass of an event. The weights may be unnormalized. -/
noncomputable def mass {α : Type*} [Fintype α] (w : α → ℝ) (event : α → Prop) : ℝ := by
  classical
  exact ∑ s, if event s then w s else 0

/-- If the upper law lives on empty or singleton sets, hitting-set tests
suffice for all upward-closed events. -/
theorem events_of_hits {ι : Type*} [Fintype ι] [DecidableEq ι]
    (low high : Finset ι → ℝ) (nonneg : ∀ s, 0 ≤ low s)
    (totals : ∑ s, high s = ∑ s, low s)
    (support : ∀ s, high s ≠ 0 → s.card ≤ 1)
    (hits : ∀ T : Set ι, mass high (fun s => ∃ i ∈ s, i ∈ T) ≤
                           mass low (fun s => ∃ i ∈ s, i ∈ T))
    (E : Finset ι → Prop) (increasing : ∀ s t, s ⊆ t → E s → E t) :
    mass high E ≤ mass low E := by
  classical
  by_cases hempty : E ∅
  · have all_events (s : Finset ι) : E s := increasing ∅ s (Finset.empty_subset _) hempty
    simpa [mass, all_events] using totals.le
  let T : Set ι := {i | E {i}}
  have contains_event (s : Finset ι) (h : ∃ i ∈ s, i ∈ T) : E s := by
    obtain ⟨i, hi, he⟩ := h
    exact increasing {i} s (Finset.singleton_subset_iff.mpr hi) he
  have singleton_hit (s : Finset ι) (hs : high s ≠ 0) (he : E s) : ∃ i ∈ s, i ∈ T := by
    have hne : s.Nonempty := Finset.nonempty_iff_ne_empty.mpr (fun h => hempty (h ▸ he))
    have hpos := Finset.card_pos.mpr hne
    have hsmall := support s hs
    obtain ⟨i, rfl⟩ := Finset.card_eq_one.mp (show s.card = 1 by omega)
    exact ⟨i, Finset.mem_singleton_self _, he⟩
  have eq_high : mass high E = mass high (fun s => ∃ i ∈ s, i ∈ T) := by
    unfold mass
    apply Finset.sum_congr rfl
    intro s _
    by_cases hz : high s = 0
    · simp [hz]
    · have equiv := Iff.intro (singleton_hit s hz) (contains_event s)
      simp [equiv]
  rw [eq_high]
  refine (hits T).trans ?_
  unfold mass
  apply Finset.sum_le_sum
  intro s _
  by_cases h : ∃ i ∈ s, i ∈ T
  · simp [h, contains_event s h]
  · simp only [if_neg h]
    split_ifs <;> simp [nonneg]

/-- Summing the pair inequalities after fixing other tested bits to zero
and restoring the doubleton hit mass on the lower level. -/
theorem aggregate_pair_odds {ι κ : Type*} [Fintype ι] [Fintype κ]
    (a doubleHits : ℝ) (b : ι → ℝ) (c : κ → ℝ) (d : ι → κ → ℝ)
    (hb : ∀ i, 0 ≤ b i) (hd : 0 ≤ doubleHits)
    (pairs : ∀ i j, a * d i j ≤ b i * c j) :
    a * (∑ i, ∑ j, d i j) ≤ (∑ i, b i) * ((∑ j, c j) + doubleHits) := by
  calc
    _ = ∑ i, ∑ j, a * d i j := by simp only [Finset.mul_sum]
    _ ≤ ∑ i, ∑ j, b i * c j :=
      Finset.sum_le_sum (fun i _ => Finset.sum_le_sum (fun j _ => pairs i j))
    _ = (∑ i, b i) * (∑ j, c j) := by
      rw [Finset.sum_mul]
      simp only [Finset.mul_sum]
    _ ≤ _ := by
      exact mul_le_mul_of_nonneg_left (le_add_of_nonneg_right hd) (Finset.sum_nonneg (fun i _ => hb i))

end TwoHoleHitTests
