import Std

/-!
A finite rational certificate for the three-card instance in the accompanying note.
The three deals are equally likely, indexed by the owner of the only unmarked card.
All payoff comparisons below use unnormalized positive information-set weights.
This file runs with Lean 4.36.0 and requires only Std.
-/

namespace ThreeSeat

inductive Seat | claimant | first | second deriving DecidableEq, Repr
inductive Observer | first | second deriving DecidableEq, Repr
inductive Protocol | simultaneous | sequential deriving DecidableEq, Repr

def marked (deal : Seat) (i : Observer) : Bool :=
  match deal, i with
  | .first, .first | .second, .second => false
  | _, _ => true

def other : Observer → Observer
  | .first => .second
  | .second => .first

def δ : Rat := 19/243
def bounty : Rat := 1/6

def called (deal : Seat) (selected : Bool) : Rat :=
  if deal = .claimant then
    if selected then 1/6 + bounty else 1/6 - bounty
  else
    if selected then -1/3 else 1/6 - δ

abbrev Policy := Observer → Bool → Rat

def mix (p call pass : Rat) := p*call + (1-p)*pass

def claimRate (β : Rat) (deal : Seat) : Rat :=
  if deal = .claimant then β else 1

/-- Expected utility conditional on reaching the observer. For simultaneous
    volunteering, the two volunteers have equal chances of being selected. -/
def utility (protocol : Protocol) (i : Observer) (deal : Seat)
    (q : Policy) (myCheck : Rat) : Rat :=
  let rival := q (other i) (marked deal (other i))
  let own := called deal true
  let bystander := called deal false
  let quiet := -δ/2
  match protocol, i with
  | .simultaneous, _ =>
      mix myCheck (mix rival ((own+bystander)/2) own) (mix rival bystander quiet)
  | .sequential, .first =>
      mix myCheck own (mix rival bystander quiet)
  | .sequential, .second =>
      mix myCheck own quiet

def reach (protocol : Protocol) (i : Observer) (deal : Seat) (q : Policy) : Rat :=
  match protocol, i with
  | .sequential, .second => 1 - q .first (marked deal .first)
  | _, _ => 1

def byType (p : Protocol) (i : Observer) (signal : Bool) (β : Rat)
    (q : Policy) (myCheck : Rat) : Rat :=
  ([Seat.claimant, .first, .second].map fun deal =>
    if marked deal i = signal then
      claimRate β deal * reach p i deal q * utility p i deal q myCheck
    else 0).sum

def detection (q : Policy) : Rat := 1 - (1-q .first true)*(1-q .second true)

def falseClaimGain (q : Policy) : Rat := mix (detection q) (-1/3) δ

def simPolicy (_ : Observer) (signal : Bool) : Rat := if signal then 1/10 else 0

def seqPolicy (i : Observer) (signal : Bool) : Rat :=
  if i = .first && signal then 19/100 else 0

/-- Compare the prescribed move against both pure deviations at each information
    set. The expression for utility is affine in the player's own check rate. -/
def optimal (p : Protocol) (β : Rat) (q : Policy) (i : Observer) (t : Bool) : Prop :=
  let u := byType p i t β q
  u 0 ≤ u (q i t) ∧ u 1 ≤ u (q i t)

theorem simultaneous_replies (i : Observer) (t : Bool) :
    optimal .simultaneous (143/171) simPolicy i t := by
  cases i <;> cases t <;> unfold optimal <;> decide +kernel

theorem sequential_replies (i : Observer) (t : Bool) :
    optimal .sequential (143/181) seqPolicy i t := by
  cases i <;> cases t <;> unfold optimal <;> decide +kernel

/-- The same seat-specific profile is also a simultaneous equilibrium when
    the observers are allowed to use different policies. -/
theorem asymmetric_simultaneous_replies (i : Observer) (t : Bool) :
    optimal .simultaneous (143/181) seqPolicy i t := by
  cases i <;> cases t <;> unfold optimal <;> decide +kernel

theorem claimant_and_protocol_comparison :
    falseClaimGain simPolicy = 0 ∧ falseClaimGain seqPolicy = 0 ∧
    detection simPolicy = 19/100 ∧ detection seqPolicy = 19/100 ∧
    (143/181 : Rat) < 143/171 := by decide +kernel

end ThreeSeat
