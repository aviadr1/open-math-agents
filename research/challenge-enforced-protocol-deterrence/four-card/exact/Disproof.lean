import ProtocolStatement

open ChallengeEnforcedProtocolDeterrence
open scoped BigOperators

noncomputable section

namespace ProtocolCounterexample

abbrev Hand := Fin 3 → Bool
abbrev Policy := Fin 2 → Bool → ℝ
abbrev delta : ℝ := 19/243
abbrev simRate : ℝ := 5639/21240
abbrev seqRate : ℝ := 143/536

lemma sumHands (f : Hand → ℝ) :
    ∑ x, f x =
      f ![false,false,false] + f ![false,false,true] + f ![false,true,false] +
      f ![false,true,true] + f ![true,false,false] + f ![true,false,true] +
      f ![true,true,false] + f ![true,true,true] := by
  have h : (Finset.univ : Finset Hand) =
    {![false,false,false], ![false,false,true], ![false,true,false], ![false,true,true],
     ![true,false,false], ![true,false,true], ![true,true,false], ![true,true,true]} := by decide
  rw [h]
  simp (disch := decide) only [Finset.sum_insert, Finset.sum_singleton]
  ring

lemma fourDeals (f : Hand → ℝ) :
    ∑ x, dealProb 3 4 3 x * f x =
      (f ![false,true,true] + f ![true,false,true] +
       f ![true,true,false] + f ![true,true,true]) / 4 := by
  rw [sumHands]
  have h : (Finset.univ : Finset (Fin 3)) = {0,1,2} := by decide
  have last (a b c : Bool) : ![a,b,c] (2 : Fin 3) = c := rfl
  have c12 : ({1,2} : Finset (Fin 3)).card = 2 := by decide
  have c02 : ({0,2} : Finset (Fin 3)).card = 2 := by decide
  have c012 : ({0,1,2} : Finset (Fin 3)).card = 3 := by decide
  norm_num [dealProb, h, last, c12, c02, c012, Finset.filter_insert, Finset.filter_singleton, Nat.choose]
  ring

lemma fourSubsets (f : Finset (Fin (3-1)) → ℝ) :
    ∑ C, f C = f ∅ + f {0} + f {1} + f {0,1} := by
  have h : (Finset.univ : Finset (Finset (Fin 2))) = {∅,{0},{1},{0,1}} := by decide
  rw [h]
  simp (disch := decide) only [Finset.sum_insert, Finset.sum_singleton]
  ring

lemma observerProd (f : Fin (3-1) → ℝ) : ∏ i, f i = f 0 * f 1 := Fin.prod_univ_two f

lemma observerSum (f : Fin (3-1) → ℝ) : ∑ i, f i = f 0 + f 1 := Fin.sum_univ_two f

def sym (t : Bool) : ℝ := if t then 1/10 else 0

def firstOnly (i : Fin 2) (t : Bool) : ℝ := if i = 0 ∧ t = true then 19/100 else 0

lemma simClaim (z : ℝ) :
    simClaimantPayoff 3 4 3 (by decide) delta z (fun _ => sym) =
    simClaimantPayoff 3 4 3 (by decide) delta simRate (fun _ => sym) := by
  unfold simClaimantPayoff
  simp only [mul_assoc, fourDeals]
  norm_num [simClaimantPayoffGivenDeal, fourSubsets, subsetChallengeProb, observerProd, Fin.prod_univ_two,
    claimProb, claimantPayoffSingle, bysSlice, sym, delta, simRate]

lemma simObserver (z : Bool → ℝ) :
    simBystanderPayoff 3 4 3 (by decide) delta 2 simRate
      (fun j => if j.val = 0 then z else sym) 0 -
    simBystanderPayoff 3 4 3 (by decide) delta 2 simRate (fun _ => sym) 0 =
      -(z false) * (143/486 - (1/10)/12) / 4 := by
  unfold simBystanderPayoff
  simp only [mul_assoc, fourDeals]
  norm_num [simBystanderPayoffGivenDeal, fourSubsets, subsetChallengeProb, observerProd, Fin.prod_univ_two,
    claimProb, bystanderPayoffSingle, bysSlice, sym, delta, simRate]
  ring

lemma simEquilibrium : IsSymSimBNE 3 4 3 (by decide) delta 2 simRate sym := by
  refine ⟨by norm_num [simRate], by norm_num [simRate], ?_, ?_, ?_⟩
  · intro t; cases t <;> norm_num [sym]
  · intro z _ _; exact (simClaim z).le
  · intro z hz
    apply sub_nonpos.mp
    exact (simObserver z).le.trans (by linarith [(hz false).1])

abbrev weight (β : ℝ) (q : Policy) (i : Fin 2) (t : Bool) :=
  seqReachWeight 3 4 3 (by decide) β q i t

abbrev cont (q : Policy) (i : Fin 2) (x : Hand) (p : ℝ) :=
  seqBystanderContinuation 3 delta 2 q i (x 0) (bysSlice (by decide : 3 ≤ 3) x) p

def mass (β : ℝ) (q : Policy) (i : Fin 2) (t : Bool) := ∑ x, weight β q i t x

def diff (β : ℝ) (q : Policy) (i : Fin 2) (t : Bool) (p s : ℝ) :=
  ∑ x, weight β q i t x * (cont q i x p - cont q i x s)

/-- The unnormalized effect of deviating, in payoff units multiplied by 4·486. -/
def slope (β : ℝ) (q : Policy) (i : Fin 2) (t : Bool) : ℝ :=
  if i = 0 then
    if t then β * (1072 + 872*q 1 true) - 286 - 62*(q 1 false + q 1 true)
    else -143 - 62*q 1 true
  else
    if t then 1072*β*(1-q 0 true) - 143*((1-q 0 false)+(1-q 0 true))
    else -143*(1-q 0 true)

lemma sumWeight (β : ℝ) (q : Policy) (i : Fin 2) (t : Bool) (f : Hand → ℝ) :
    ∑ x, weight β q i t x * f x =
    let term := fun (x : Hand) =>
      if bysSlice (by decide : 3 ≤ 3) x i = t then
        claimProb β (x 0) * passBeforeProb q (bysSlice (by decide : 3 ≤ 3) x) i * f x else 0
    (term ![false,true,true] + term ![true,false,true] +
     term ![true,true,false] + term ![true,true,true]) / 4 := by
  let term (x : Hand) := if bysSlice (by decide : 3 ≤ 3) x i = t then
    claimProb β (x 0) * passBeforeProb q (bysSlice (by decide : 3 ≤ 3) x) i * f x else 0
  refine Eq.trans ?_ (fourDeals term)
  apply Finset.sum_congr rfl
  intro x _
  dsimp only [term]
  unfold weight seqReachWeight
  split_ifs <;> simp only [mul_assoc, mul_zero, zero_mul]
  rfl

lemma masses (β : ℝ) (q : Policy) (i : Fin 2) (t : Bool) :
    mass β q i t = (if i = 0 then (if t then β+2 else 1)
      else if t then β*(1-q 0 true)+(1-q 0 false)+(1-q 0 true) else 1-q 0 true) / 4 := by
  unfold mass
  have hw := sumWeight β q i t (fun _ => 1)
  simp only [mul_one] at hw
  rw [hw]
  fin_cases i <;> cases t <;>
    norm_num [claimProb, passBeforeProb, Finset.prod_filter, observerProd, Fin.prod_univ_two, bysSlice]
  ring

lemma differences (β : ℝ) (q : Policy) (i : Fin 2) (t : Bool) (p s : ℝ) :
    diff β q i t p s = (p-s)*slope β q i t / 1944 := by
  unfold diff
  rw [sumWeight]
  fin_cases i <;> cases t <;>
    norm_num [cont, seqBystanderContinuation, bystanderPayoffSingle, delta, slope,
      claimProb, passBeforeProb, Finset.prod_filter, Finset.sum_filter, observerProd, Fin.prod_univ_two,
      observerSum, Fin.sum_univ_two, bysSlice] <;> ring

lemma claimantDiff (q : Policy) (p s : ℝ) :
    seqClaimantPayoff 3 4 3 (by decide) delta p q -
    seqClaimantPayoff 3 4 3 (by decide) delta s q =
      (p-s)*(38 - 200*(1-(1-q 0 true)*(1-q 1 true)))/1944 := by
  unfold seqClaimantPayoff
  simp only [mul_assoc, fourDeals]
  norm_num [seqClaimantPayoffGivenDeal, allPassProb, observerProd, Fin.prod_univ_two,
    claimProb, claimantPayoffSingle, bysSlice, delta]
  ring

lemma normalizedDiff (β : ℝ) (q : Policy) (i : Fin 2) (t : Bool) (p s : ℝ) :
    (∑ x, (weight β q i t x / mass β q i t) * cont q i x p) -
    (∑ x, (weight β q i t x / mass β q i t) * cont q i x s) =
      diff β q i t p s / mass β q i t := by
  rw [← Finset.sum_sub_distrib, diff, Finset.sum_div]
  apply Finset.sum_congr rfl
  intro x _
  ring

lemma necessary (β : ℝ) (q : Policy) (e : IsSeqPBE 3 4 3 (by decide) delta 2 β q)
    (i : Fin 2) (t : Bool) (hm : 0 < mass β q i t) :
    0 ≤ q i t * slope β q i t := by
  obtain ⟨_, _, _, _, μ, _, bayes, best⟩ := e
  have post : ∀ x, μ i t x = weight β q i t x / mass β q i t := bayes i t hm
  have h := best i t 0 (by norm_num) (by norm_num)
  change (∑ x, μ i t x * cont q i x 0) ≤ ∑ x, μ i t x * cont q i x (q i t) at h
  simp_rw [post] at h
  have hd := sub_nonpos.mpr h
  rw [normalizedDiff, div_le_iff₀ hm, zero_mul, differences] at hd
  linarith

lemma sequentialFloor (β : ℝ) (q : Policy) (e : IsSeqPBE 3 4 3 (by decide) delta 2 β q) :
    seqRate ≤ β := by
  by_contra! h
  have unmarked := necessary β q e 0 false (by rw [masses]; norm_num)
  have hy := e.2.2.1 1 true
  have hu := e.2.2.1 0 false
  have ha := e.2.2.1 0 true
  have hv := e.2.2.1 1 false
  have hb := e.1
  norm_num [slope] at unmarked
  have u0 : q 0 false = 0 := by
    by_contra! hn
    have := mul_neg_of_pos_of_neg (show 0 < q 0 false by grind) (show -143 - 62*q 1 true < 0 by linarith)
    linarith
  have last := necessary β q e 1 true (by
    rw [masses]; norm_num [u0]; nlinarith [mul_nonneg hb (sub_nonneg.mpr ha.2)])
  norm_num [slope, u0] at last
  have hgap : 0 < 286-1072*β := by unfold seqRate at h; linarith
  have neg : 1072*β*(1-q 0 true) - 143*((1-q 0 false)+(1-q 0 true)) < 0 := by
    rw [u0]
    by_cases hz : q 0 true = 0
    · rw [hz]; linarith
    · nlinarith [mul_nonneg hgap.le (sub_nonneg.mpr ha.2)]
  have y0 : q 1 true = 0 := by
    by_contra! hn
    have := mul_neg_of_pos_of_neg (show 0 < q 1 true by grind) neg
    rw [u0] at this
    nlinarith
  have first := necessary β q e 0 true (by rw [masses]; norm_num; linarith)
  norm_num [slope, y0] at first
  have a0 : q 0 true = 0 := by
    by_contra! hn
    have := mul_neg_of_pos_of_neg (show 0 < q 0 true by grind)
      (show β*1072 - 286 - 62*q 1 false < 0 by linarith)
    nlinarith
  have hc := e.2.2.2.1 1 (by norm_num) (by norm_num)
  have hd := sub_nonpos.mpr hc
  rw [claimantDiff, y0, a0] at hd
  norm_num at hd
  linarith

lemma seqEquilibrium : IsSeqPBE 3 4 3 (by decide) delta 2 seqRate firstOnly := by
  have hm (i : Fin 2) (t : Bool) : 0 < mass seqRate firstOnly i t := by
    rw [masses]; fin_cases i <;> cases t <;> norm_num [seqRate, firstOnly]
  refine ⟨by norm_num [seqRate], by norm_num [seqRate], ?_, ?_,
    fun i t x => weight seqRate firstOnly i t x / mass seqRate firstOnly i t, ?_, ?_, ?_⟩
  · intro i t; fin_cases i <;> cases t <;> norm_num [firstOnly]
  · intro z _ _
    have h := claimantDiff firstOnly z seqRate
    norm_num [firstOnly] at h
    linarith
  · intro i t
    refine ⟨?_, ?_, ?_⟩
    · intro x
      apply div_nonneg _ (hm i t).le
      unfold weight seqReachWeight
      split_ifs
      · apply mul_nonneg
        · apply mul_nonneg
          · unfold dealProb; dsimp only; split_ifs <;> positivity
          · unfold claimProb; split <;> norm_num [seqRate]
        · apply Finset.prod_nonneg
          intro j _
          unfold firstOnly
          split <;> norm_num
      · rfl
    · rw [← Finset.sum_div]; exact div_self (hm i t).ne'
    · intro x hx
      simp [weight, seqReachWeight, hx]
  · intro i t; dsimp only; intro _ x; rfl
  · intro i t p hp hp'
    change (∑ x, (weight _ _ i t x / mass _ _ i t) * cont firstOnly i x p) ≤
      ∑ x, (weight _ _ i t x / mass _ _ i t) * cont firstOnly i x (firstOnly i t)
    apply sub_nonpos.mp
    rw [normalizedDiff, div_le_iff₀ (hm i t), zero_mul, differences]
    fin_cases i <;> cases t <;> norm_num [slope, firstOnly, seqRate] <;> linarith

end ProtocolCounterexample

open ProtocolCounterexample

theorem OMA.disproof : ¬ (type_of% @main) := by
  intro proposed
  have ordering := proposed 3 4 3 (by decide) (by decide) (by decide) (by decide)
    delta 2 (by norm_num [delta]) (by norm_num [delta]) (by norm_num)
  let S := {β : ℝ | ∃ q, IsSeqPBE 3 4 3 (by decide) delta 2 β q}
  let T := {β : ℝ | ∃ q, IsSymSimBNE 3 4 3 (by decide) delta 2 β q}
  change sInf S ≤ sInf T at ordering
  have low : seqRate ≤ sInf S := by
    apply le_csInf (s := S) ⟨seqRate, firstOnly, seqEquilibrium⟩
    rintro β ⟨q, hq⟩
    exact sequentialFloor β q hq
  have high : sInf T ≤ simRate := by
    apply csInf_le (s := T) _ ⟨sym, simEquilibrium⟩
    refine ⟨0, ?_⟩
    rintro β ⟨q, hq⟩
    exact hq.1
  have gap := low.trans (ordering.trans high)
  norm_num [seqRate, simRate] at gap
