import Std

/-! Independent finite-game certificate, Lean 4.36.0 (Std only).
A deal places marks on the claimant, first observer, second observer and reserve.
Transfers are multiplied by 486 in the three-mark example. -/
namespace FourCard
open Std Lean.Grind

inductive Seat | first | second deriving DecidableEq
inductive Protocol | simultaneous | sequential deriving DecidableEq

structure Deal where
  claimant : Bool
  first : Bool
  second : Bool
  reserve : Bool

def deals (marks : Nat) : List Deal :=
  [false,true].flatMap fun c => [false,true].flatMap fun f =>
    [false,true].flatMap fun s => [false,true].flatMap fun r =>
      if [c,f,s,r].count true = marks then [⟨c,f,s,r⟩] else []

private theorem threeDeals : deals 3 =
    [⟨false,true,true,true⟩, ⟨true,false,true,true⟩,
     ⟨true,true,false,true⟩, ⟨true,true,true,false⟩] := rfl

def observes (d : Deal) : Seat → Bool
  | .first => d.first
  | .second => d.second

def other : Seat → Seat
  | .first => .second
  | .second => .first

abbrev Policy (R : Type) := Seat → Bool → R

section Utilities
variable {R : Type} [CommRing R]

structure Transfers (R : Type) where
  falseAccepted : R
  falseCaught : R
  quiet : R
  checkerOnTruth : R
  checkerOnBluff : R
  bystanderOnTruth : R
  bystanderOnBluff : R

def threeMarkPay : Transfers R := ⟨38,-162,-19,-162,1053,43,-891⟩

def mix (p call pass : R) := p * call + (1-p) * pass

/-- Twice the gain from checking instead of passing at a reached observer node.
    Doubling lets a fair tie-break use integer coefficients. -/
def twiceGain (pay : Transfers R) (mode : Protocol) (seat : Seat) (d : Deal)
    (q : Policy R) : R :=
  let v := q (other seat) (observes d (other seat))
  let w := if d.claimant then pay.checkerOnTruth else pay.checkerOnBluff
  let z := if d.claimant then pay.bystanderOnTruth else pay.bystanderOnBluff
  match mode, seat with
  | .simultaneous, _ => mix v (w-z) (2*(w-pay.quiet))
  | .sequential, .first => 2 * (w - mix v z pay.quiet)
  | .sequential, .second => 2 * (w-pay.quiet)

def reach (mode : Protocol) (seat : Seat) (d : Deal) (q : Policy R) : R :=
  match mode, seat with
  | .sequential, .second => 1 - q .first d.first
  | _, _ => 1

/-- Multiply by the information set's ex ante mass, dropping the common deal
    normalization. A zero-reach node imposes no restriction in this relaxation. -/
def gain (marks : Nat) (pay : Transfers R) (mode : Protocol) (β : R)
    (q : Policy R) (seat : Seat) (signal : Bool) : R :=
  ((deals marks).map fun d =>
    if observes d seat = signal then
      (if d.claimant then 1 else β) * reach mode seat d q * twiceGain pay mode seat d q
    else 0).sum

def detectionAt (q : Policy R) (d : Deal) : R :=
  1 - (1-q .first d.first)*(1-q .second d.second)

def bluffGain (marks : Nat) (pay : Transfers R) (q : Policy R) : R :=
  (((deals marks).filter fun d => !d.claimant).map fun d =>
    mix (detectionAt q d) pay.falseCaught pay.falseAccepted).sum

end Utilities

section Equilibrium
variable {R : Type} [CommRing R] [LE R] [LT R]

def bestReply (p advantage : R) : Prop :=
  (0 < p → 0 ≤ advantage) ∧ (p < 1 → advantage ≤ 0)

def replies (marks : Nat) (pay : Transfers R) (mode : Protocol) (β : R)
    (q : Policy R) : Prop :=
  (0 ≤ β ∧ β ≤ 1) ∧ (∀ i t, 0 ≤ q i t ∧ q i t ≤ 1) ∧
  bestReply β (bluffGain marks pay q) ∧
  ∀ i t, bestReply (q i t) (gain marks pay mode β q i t)

end Equilibrium

section Bound
variable {R : Type} [CommRing R] [LE R] [LT R] [IsLinearOrder R] [LawfulOrderLT R]
  [OrderedRing R]

/-- Every sequential PBE satisfies these reach-weighted best-reply conditions,
    even if some beliefs off path give further restrictions. -/
theorem sequential_floor {β : R} {q : Policy R}
    (eqm : replies 3 threeMarkPay .sequential β q) : 143 ≤ 536*β := by
  obtain ⟨_, bounds, claimant, obs⟩ := eqm
  have ha := bounds .first true
  have hu := bounds .first false
  have hy := bounds .second true
  have hv := bounds .second false
  have unmarked := (obs .first false).1
  have last := (obs .second true).1
  have first := (obs .first true).1
  have bluffer := claimant.2
  simp [gain, threeDeals, observes, reach, twiceGain, threeMarkPay, other, mix,
        bluffGain, detectionAt, List.sum_cons] at unmarked last first bluffer
  apply Classical.byContradiction
  intro small
  have u0 : q .first false = 0 := by grind
  rw [u0] at last
  have y0 : q .second true = 0 := by
    by_cases full : q .first true = 1
    · rw [full] at last
      grind only
    · have hprod := OrderedRing.mul_pos
          (show 0 < 143 - 536*β by grind) (show 0 < 1-q .first true by grind)
      grind
  rw [y0] at first bluffer
  have a0 : q .first true = 0 := by grind only
  rw [a0] at bluffer
  grind only

end Bound

def sym (q : Rat) : Policy Rat := fun _ marked => if marked then q else 0

def firstOnly (a : Rat) : Policy Rat := fun seat marked =>
  if seat = .first && marked then a else 0

private theorem finiteReplies (marks : Nat) (pay : Transfers Rat) (mode : Protocol)
    (β : Rat) (q : Policy Rat) (hβ : 0 ≤ β ∧ β ≤ 1)
    (hq : ∀ i t, 0 ≤ q i t ∧ q i t ≤ 1)
    (hc : bestReply β (bluffGain marks pay q))
    (ho : ∀ i t, bestReply (q i t) (gain marks pay mode β q i t)) :
    replies marks pay mode β q := ⟨hβ, hq, hc, ho⟩

theorem sim_witness : replies 3 threeMarkPay .simultaneous (5639/21240) (sym (1/10)) := by
  apply finiteReplies
  · decide +kernel
  · intro i t; cases i <;> cases t <;> decide +kernel
  · unfold bestReply; decide +kernel
  · intro i t; cases i <;> cases t <;> unfold bestReply <;> decide +kernel

theorem seq_attained : replies 3 threeMarkPay .sequential (143/536) (firstOnly (19/100)) := by
  apply finiteReplies
  · decide +kernel
  · intro i t; cases i <;> cases t <;> decide +kernel
  · unfold bestReply; decide +kernel
  · intro i t; cases i <;> cases t <;> unfold bestReply <;> decide +kernel

theorem reversal : (5639/21240 : Rat) < 143/536 := by decide +kernel

/-- Two marks, zero bounty, δ=19/168. Scale original payoffs by 336. -/
def twoMarkPay : Transfers Rat := ⟨38,-112,-19,-112,56,18,56⟩

theorem twoMark_symmetric :
    replies 2 twoMarkPay .simultaneous (31/45) (sym (1/5)) := by
  apply finiteReplies
  · decide +kernel
  · intro i t; cases i <;> cases t <;> decide +kernel
  · unfold bestReply; decide +kernel
  · intro i t; cases i <;> cases t <;> unfold bestReply <;> decide +kernel

theorem twoMark_sequential :
    replies 2 twoMarkPay .sequential (31/50) (firstOnly (19/50)) := by
  apply finiteReplies
  · decide +kernel
  · intro i t; cases i <;> cases t <;> decide +kernel
  · unfold bestReply; decide +kernel
  · intro i t; cases i <;> cases t <;> unfold bestReply <;> decide +kernel

end FourCard
