/-
  IntervalUrnCNA.OrientationLemma

  Self-contained formalization of Kahn–Neiman (2012, arXiv:1001.0610), Lemma 8:
  for any finite multigraph G = (V, E) (loops allowed, each loop having two
  orientations contributing +1 to both d^+ and d^-) and degree lower-bound
  vectors a, b, r, s : V → Nat satisfying
      a ≥ r,  a ≥ s,  and  a + b ≥ r + s   (pointwise),
  the number of orientations with d^+ ≥ a and d^- ≥ b is at most the number of
  orientations with d^+ ≥ r and d^- ≥ s:
      N_G(a, b) ≤ N_G(r, s).

  Proof-golfed unification:
  Instead of unordered β-matchings (which require quotienting by S_β and Z_2^β),
  we iterate a single-pair contraction step `contractPairs` β times. Both the
  N_G(a, b) and N_G(r, s) double-counting identities drop out as instances of a
  single unified decomposition theorem with zero rational arithmetic.
-/
import IntervalUrnCNA.FederMihail

namespace IntervalUrnCNA

namespace Orientation

/-! ### 1. Basic natural-number combinatorics -/

/-- Factorial `n!`. -/
def fact : Nat → Nat
  | 0 => 1
  | n + 1 => (n + 1) * fact n

/-- Falling factorial `n * (n - 1) * ... * (n - k + 1)`. -/
def fall : Nat → Nat → Nat
  | _, 0 => 1
  | n, k + 1 => n * fall (n - 1) k

/-- Binomial coefficient `C(n, k)`. -/
def binom : Nat → Nat → Nat
  | _, 0 => 1
  | 0, _ + 1 => 0
  | n + 1, k + 1 => binom n k + binom n (k + 1)

theorem fact_pos (n : Nat) : 0 < fact n := by
  induction n with
  | zero => decide
  | succ n ih => simp only [fact]; exact Nat.mul_pos (Nat.succ_pos n) ih

theorem fall_pos {n k : Nat} (hk : k ≤ n) : 0 < fall n k := by
  induction k generalizing n with
  | zero => simp [fall]
  | succ k ih =>
    simp only [fall]
    exact Nat.mul_pos (by omega) (ih (by omega))

theorem fall_mul_fact {n k : Nat} (hk : k ≤ n) :
    fall n k * fact (n - k) = fact n := by
  induction k generalizing n with
  | zero => simp [fall]
  | succ k ih =>
    cases n with
    | zero => omega
    | succ n =>
      have h1 : n + 1 - 1 = n := by omega
      have h2 : n + 1 - (k + 1) = n - k := by omega
      simp only [fall, fact, h1, h2]
      rw [Nat.mul_assoc, ih (by omega)]

theorem fall_self (n : Nat) : fall n n = fact n := by
  have h := fall_mul_fact (n := n) (k := n) (Nat.le_refl n)
  simp [fact] at h
  exact h

theorem binom_eq_zero_of_lt {n k : Nat} (h : n < k) : binom n k = 0 := by
  induction n generalizing k with
  | zero => cases k with | zero => omega | succ _ => rfl
  | succ n ih =>
    cases k with
    | zero => omega
    | succ k => simp [binom, ih (k := k) (by omega), ih (k := k + 1) (by omega)]

theorem binom_self (n : Nat) : binom n n = 1 := by
  induction n with
  | zero => rfl
  | succ n ih => simp [binom, ih, binom_eq_zero_of_lt (by omega : n < n + 1)]

theorem binom_mul_fact {n k : Nat} (hk : k ≤ n) :
    binom n k * fact k * fact (n - k) = fact n := by
  induction n generalizing k with
  | zero =>
    have : k = 0 := by omega
    subst this; decide
  | succ n ih =>
    cases k with
    | zero => simp [binom, fact]
    | succ k =>
      by_cases hle : k + 1 ≤ n
      · simp only [binom, Nat.succ_sub_succ]
        have h1 := ih (k := k) (by omega)
        have h2 := ih (k := k + 1) hle
        have hsub : n - k = (n - (k + 1)) + 1 := by omega
        have hf1 : fact (n - k) = (n - k) * fact (n - (k + 1)) := by
          conv => lhs; rw [hsub]
          simp only [fact]
          exact congrArg (· * fact (n - (k + 1))) (by omega)
        have hf2 : fact (k + 1) = (k + 1) * fact k := rfl
        have hfn : fact (n + 1) = (n + 1) * fact n := rfl
        rw [hfn, Nat.add_mul, Nat.add_mul]
        have t1 : binom n k * fact (k + 1) * fact (n - k) = (k + 1) * fact n := by
          rw [hf2]
          have : binom n k * ((k + 1) * fact k) * fact (n - k) =
              (k + 1) * (binom n k * fact k * fact (n - k)) := by
            rw [Nat.mul_left_comm (binom n k), Nat.mul_assoc, Nat.mul_assoc]
          rw [this, h1]
        have t2 : binom n (k + 1) * fact (k + 1) * fact (n - k) = (n - k) * fact n := by
          rw [hf1]
          have : binom n (k + 1) * fact (k + 1) * ((n - k) * fact (n - (k + 1))) =
              (n - k) * (binom n (k + 1) * fact (k + 1) * fact (n - (k + 1))) := by
            rw [Nat.mul_left_comm (binom n (k + 1) * fact (k + 1))]
          rw [this, h2]
        rw [t1, t2, ← Nat.add_mul]
        have : k + 1 + (n - k) = n + 1 := by omega
        rw [this]
      · have heq : k = n := by omega
        subst heq
        simp [binom_self, fact]

theorem fall_mono_left {n m k : Nat} (h : n ≤ m) : fall n k ≤ fall m k := by
  induction k generalizing n m with
  | zero => exact Nat.le_refl 1
  | succ k ih =>
    simp only [fall]
    exact Nat.mul_le_mul h (ih (by omega))

theorem fact_mul_le_of_majorized {α β ρ σ : Nat}
    (h1 : ρ ≤ α) (h2 : σ ≤ α) (hsum : α + β = ρ + σ) :
    fact ρ * fact σ ≤ fact α * fact β := by
  have hd : α - ρ = σ - β := by omega
  have hfall : fall σ (σ - β) ≤ fall α (α - ρ) := by
    rw [hd]; exact fall_mono_left h2
  have hmul : fall σ (σ - β) * (fact ρ * fact β) ≤ fall α (α - ρ) * (fact ρ * fact β) :=
    Nat.mul_le_mul_right _ hfall
  have hl : fall σ (σ - β) * (fact ρ * fact β) = fact ρ * fact σ := by
    have hfs : fall σ (σ - β) * fact β = fact σ := by
      have := fall_mul_fact (n := σ) (k := σ - β) (by omega)
      have hsub : σ - (σ - β) = β := by omega
      rw [hsub] at this; exact this
    calc fall σ (σ - β) * (fact ρ * fact β)
        = fact ρ * (fall σ (σ - β) * fact β) := by rw [Nat.mul_left_comm]
      _ = fact ρ * fact σ := by rw [hfs]
  have hr : fall α (α - ρ) * (fact ρ * fact β) = fact α * fact β := by
    have hfa : fall α (α - ρ) * fact ρ = fact α := by
      have := fall_mul_fact (n := α) (k := α - ρ) (by omega)
      have hsub : α - (α - ρ) = ρ := by omega
      rw [hsub] at this; exact this
    rw [← Nat.mul_assoc, hfa]
  rw [hl, hr] at hmul
  exact hmul

/-! ### 2. `natSum`, `allBools`, `masksOfWeight`, and `pickOne` -/

/-- Sum of a `Nat`-valued function over a list. -/
def natSum {α : Type} (xs : List α) (f : α → Nat) : Nat :=
  xs.foldr (fun a acc => f a + acc) 0

@[simp] theorem natSum_nil {α : Type} (f : α → Nat) : natSum [] f = 0 := rfl

@[simp] theorem natSum_cons {α : Type} (a : α) (xs : List α) (f : α → Nat) :
    natSum (a :: xs) f = f a + natSum xs f := rfl

theorem natSum_append {α : Type} (xs ys : List α) (f : α → Nat) :
    natSum (xs ++ ys) f = natSum xs f + natSum ys f := by
  induction xs with
  | nil => simp
  | cons a xs ih => simp [ih, Nat.add_assoc]

theorem natSum_map {α β : Type} (xs : List α) (g : α → β) (f : β → Nat) :
    natSum (xs.map g) f = natSum xs (fun a => f (g a)) := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [ih]

theorem natSum_flatMap {α β : Type} (xs : List α) (g : α → List β) (f : β → Nat) :
    natSum (xs.flatMap g) f = natSum xs (fun a => natSum (g a) f) := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [List.flatMap_cons, natSum_append, ih]

theorem natSum_congr {α : Type} {xs : List α} {f g : α → Nat}
    (h : ∀ a ∈ xs, f a = g a) : natSum xs f = natSum xs g := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    simp only [natSum_cons, h a (List.mem_cons_self ..),
      ih (fun x hx => h x (List.mem_cons_of_mem _ hx))]

theorem natSum_le_natSum {α : Type} {xs : List α} {f g : α → Nat}
    (h : ∀ a ∈ xs, f a ≤ g a) : natSum xs f ≤ natSum xs g := by
  induction xs with
  | nil => exact Nat.le_refl 0
  | cons a xs ih =>
    simp only [natSum_cons]
    exact Nat.add_le_add (h a (List.mem_cons_self ..))
      (ih (fun x hx => h x (List.mem_cons_of_mem _ hx)))

theorem natSum_const {α : Type} (xs : List α) (c : Nat) :
    natSum xs (fun _ => c) = xs.length * c := by
  induction xs with
  | nil => simp
  | cons a xs ih =>
    simp only [natSum_cons, ih, List.length_cons, Nat.succ_mul, Nat.add_comm]

theorem natSum_mul_left {α : Type} (xs : List α) (c : Nat) (f : α → Nat) :
    natSum xs (fun a => c * f a) = c * natSum xs f := by
  induction xs with
  | nil => simp
  | cons a xs ih => simp [ih, Nat.mul_add]

theorem natSum_add {α : Type} (xs : List α) (f g : α → Nat) :
    natSum xs (fun a => f a + g a) = natSum xs f + natSum xs g := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp only [natSum_cons, ih]; omega

theorem natSum_comm {α β : Type} (xs : List α) (ys : List β) (f : α → β → Nat) :
    natSum xs (fun a => natSum ys (fun b => f a b)) =
    natSum ys (fun b => natSum xs (fun a => f a b)) := by
  induction xs with
  | nil =>
    simp only [natSum_nil]
    symm
    rw [natSum_const]; simp
  | cons a xs ih =>
    simp only [natSum_cons, ih, natSum_add]

theorem countP_eq_natSum {α : Type} (xs : List α) (p : α → Bool) :
    xs.countP p = natSum xs (fun a => if p a then 1 else 0) := by
  induction xs with
  | nil => rfl
  | cons a xs ih =>
    simp only [List.countP_cons, natSum_cons, ih]
    cases p a <;> simp <;> omega

/-- All `2^k` boolean lists of length `k`. -/
def allBools : Nat → List (List Bool)
  | 0 => [[]]
  | k + 1 => (allBools k).map (false :: ·) ++ (allBools k).map (true :: ·)

theorem length_mem_allBools {k : Nat} {bs : List Bool} (h : bs ∈ allBools k) :
    bs.length = k := by
  induction k generalizing bs with
  | zero => simp [allBools] at h; subst h; rfl
  | succ k ih =>
    simp only [allBools, List.mem_append, List.mem_map] at h
    rcases h with ⟨bs', hbs', rfl⟩ | ⟨bs', hbs', rfl⟩
    · simp [ih hbs']
    · simp [ih hbs']

theorem natSum_allBools_add (m k : Nat) (f : List Bool → Nat) :
    natSum (allBools (m + k)) f =
    natSum (allBools m) (fun bs1 => natSum (allBools k) (fun bs2 => f (bs1 ++ bs2))) := by
  induction m generalizing f with
  | zero => simp [allBools]
  | succ m ih =>
    have hsucc : m + 1 + k = (m + k) + 1 := by omega
    rw [hsucc]
    simp only [allBools, natSum_append, natSum_map]
    rw [ih (fun bs => f (false :: bs)), ih (fun bs => f (true :: bs))]
    rfl

theorem natSum_allBools_flip (k : Nat) (f : List Bool → Nat) :
    natSum (allBools k) (fun bs => f (bs.map (! ·))) = natSum (allBools k) f := by
  induction k generalizing f with
  | zero => simp [allBools]
  | succ k ih =>
    simp only [allBools, natSum_append, natSum_map, List.map_cons, Bool.not_false, Bool.not_true]
    rw [ih (fun bs => f (true :: bs)), ih (fun bs => f (false :: bs)), Nat.add_comm]

/-- All boolean lists of length `m` containing exactly `k` occurrences of `true`. -/
def masksOfWeight : Nat → Nat → List (List Bool)
  | 0, 0 => [[]]
  | 0, _ + 1 => []
  | m + 1, 0 => (masksOfWeight m 0).map (false :: ·)
  | m + 1, k + 1 =>
      (masksOfWeight m k).map (true :: ·) ++ (masksOfWeight m (k + 1)).map (false :: ·)

theorem length_masksOfWeight (m k : Nat) :
    (masksOfWeight m k).length = binom m k := by
  induction m generalizing k with
  | zero => cases k <;> rfl
  | succ m ih =>
    cases k with
    | zero => simp [masksOfWeight, binom, ih]
    | succ k => simp [masksOfWeight, binom, ih]

theorem masksOfWeight_self (m : Nat) :
    masksOfWeight m m = [List.replicate m true] := by
  induction m with
  | zero => rfl
  | succ m ih =>
    have h0 : ∀ a b, a < b → masksOfWeight a b = [] := by
      intro a; induction a with
      | zero => intro b hb; cases b with | zero => omega | succ _ => rfl
      | succ a iha =>
        intro b hb; cases b with
        | zero => omega
        | succ b => simp [masksOfWeight, iha b (by omega), iha (b + 1) (by omega)]
    simp [masksOfWeight, ih, h0 m (m + 1) (by omega), List.replicate_succ]

theorem natSum_allBools_filter_count (m k : Nat) (f : List Bool → Nat) :
    natSum (allBools m) (fun bs => if bs.countP id = k then f bs else 0) =
    natSum (masksOfWeight m k) f := by
  induction m generalizing k f with
  | zero =>
    cases k with
    | zero => simp [allBools, masksOfWeight]
    | succ k => simp [allBools, masksOfWeight]
  | succ m ih =>
    cases k with
    | zero =>
      simp only [allBools, masksOfWeight, natSum_append, natSum_map]
      have hfalse : natSum (allBools m) (fun bs => if (false :: bs).countP id = 0 then f (false :: bs) else 0) =
          natSum (masksOfWeight m 0) (fun bs => f (false :: bs)) := by
        have h1 : ∀ bs, (false :: bs).countP id = bs.countP id := by intro bs; simp
        simp only [h1]
        exact ih 0 (fun bs => f (false :: bs))
      have htrue : natSum (allBools m) (fun bs => if (true :: bs).countP id = 0 then f (true :: bs) else 0) = 0 := by
        have h0 : ∀ bs, ((true :: bs).countP id = 0) ↔ False := by intro bs; simp
        simp only [h0, ↓reduceIte]
        rw [natSum_const]; simp
      rw [hfalse, htrue, Nat.add_zero]
    | succ k =>
      simp only [allBools, masksOfWeight, natSum_append, natSum_map]
      have hfalse : natSum (allBools m) (fun bs => if (false :: bs).countP id = k + 1 then f (false :: bs) else 0) =
          natSum (masksOfWeight m (k + 1)) (fun bs => f (false :: bs)) := by
        have h1 : ∀ bs, (false :: bs).countP id = bs.countP id := by intro bs; simp
        simp only [h1]
        exact ih (k + 1) (fun bs => f (false :: bs))
      have htrue : natSum (allBools m) (fun bs => if (true :: bs).countP id = k + 1 then f (true :: bs) else 0) =
          natSum (masksOfWeight m k) (fun bs => f (true :: bs)) := by
        have h2 : natSum (allBools m) (fun bs => if (true :: bs).countP id = k + 1 then f (true :: bs) else 0) =
            natSum (allBools m) (fun bs => if bs.countP id = k then f (true :: bs) else 0) :=
          natSum_congr (fun bs _ => by simp)
        rw [h2]
        exact ih k (fun bs => f (true :: bs))
      rw [hfalse, htrue, Nat.add_comm]

/-- All ways to pick one element from `xs`, returning `(picked, remaining)`. -/
def pickOne {α : Type} : List α → List (α × List α)
  | [] => []
  | a :: xs => (a, xs) :: (pickOne xs).map (fun p => (p.1, a :: p.2))

theorem mem_pickOne_length {α : Type} {xs : List α} {a : α} {rest : List α}
    (h : (a, rest) ∈ pickOne xs) : rest.length + 1 = xs.length := by
  induction xs generalizing a rest with
  | nil => simp [pickOne] at h
  | cons x xs ih =>
    simp only [pickOne, List.mem_cons, List.mem_map, Prod.mk.injEq] at h
    rcases h with ⟨rfl, rfl⟩ | ⟨⟨b, r⟩, hmem, rfl, rfl⟩
    · simp
    · have := ih hmem; simp; omega

theorem mem_pickOne_subset {α : Type} {xs : List α} {a : α} {rest : List α}
    (h : (a, rest) ∈ pickOne xs) : a ∈ xs ∧ ∀ y ∈ rest, y ∈ xs := by
  induction xs generalizing a rest with
  | nil => simp [pickOne] at h
  | cons x xs ih =>
    simp only [pickOne, List.mem_cons, List.mem_map, Prod.mk.injEq] at h
    rcases h with ⟨rfl, rfl⟩ | ⟨⟨b, r⟩, hmem, rfl, rfl⟩
    · exact ⟨List.mem_cons_self .., fun y hy => List.mem_cons_of_mem _ hy⟩
    · have ⟨hb, hr⟩ := ih hmem
      refine ⟨List.mem_cons_of_mem _ hb, fun y hy => ?_⟩
      rcases List.mem_cons.mp hy with rfl | hy'
      · exact List.mem_cons_self ..
      · exact List.mem_cons_of_mem _ (hr y hy')

theorem mem_pickOne_count {α : Type} [DecidableEq α] {xs : List α} {a : α} {rest : List α}
    (h : (a, rest) ∈ pickOne xs) (z : α) :
    (if a = z then 1 else 0) + rest.countP (fun y => decide (y = z)) =
    xs.countP (fun y => decide (y = z)) := by
  induction xs generalizing a rest with
  | nil => simp [pickOne] at h
  | cons x xs ih =>
    simp only [pickOne, List.mem_cons, List.mem_map, Prod.mk.injEq] at h
    rcases h with ⟨rfl, rfl⟩ | ⟨⟨b, r⟩, hmem, rfl, rfl⟩
    · simp only [List.countP_cons]
      by_cases hxz : a = z <;> simp [hxz] <;> omega
    · have hih := ih hmem
      simp only [List.countP_cons]
      by_cases hxz : x = z <;> simp [hxz] <;> omega

/-! ### 3. Multigraph orientations and basic invariants -/

/-- Degree of vertex `x` in multigraph `E` (each loop `(x, x)` contributes 2). -/
def deg {n : Nat} : List (Fin n × Fin n) → Fin n → Nat
  | [], _ => 0
  | (u, v) :: es, x => (if u = x then 1 else 0) + (if v = x then 1 else 0) + deg es x

/-- Out-degree of vertex `x` under orientation `dir`:
    `false` orients `(u, v)` as `u → v`; `true` orients `(u, v)` as `v → u`. -/
def outDeg {n : Nat} : List (Fin n × Fin n) → List Bool → Fin n → Nat
  | (u, v) :: es, b :: bs, x =>
      (if (if b then v else u) = x then 1 else 0) + outDeg es bs x
  | _, _, _ => 0

/-- In-degree of vertex `x` under orientation `dir`. -/
def inDeg {n : Nat} : List (Fin n × Fin n) → List Bool → Fin n → Nat
  | (u, v) :: es, b :: bs, x =>
      (if (if b then u else v) = x then 1 else 0) + inDeg es bs x
  | _, _, _ => 0

theorem outDeg_add_inDeg {n : Nat} (E : List (Fin n × Fin n)) (dir : List Bool)
    (hlen : dir.length = E.length) (x : Fin n) :
    outDeg E dir x + inDeg E dir x = deg E x := by
  induction E generalizing dir with
  | nil => cases dir <;> simp [outDeg, inDeg, deg]
  | cons e es ih =>
    cases dir with
    | nil => simp at hlen
    | cons b bs =>
      rcases e with ⟨u, v⟩
      simp only [List.length_cons, Nat.succ.injEq] at hlen
      have hih := ih bs hlen
      simp only [outDeg, inDeg, deg]
      cases b <;> simp <;> omega

theorem deg_append {n : Nat} (E1 E2 : List (Fin n × Fin n)) (x : Fin n) :
    deg (E1 ++ E2) x = deg E1 x + deg E2 x := by
  induction E1 with
  | nil => simp [deg]
  | cons e es ih =>
    rcases e with ⟨u, v⟩
    simp only [List.cons_append, deg, ih]; omega

theorem outDeg_append {n : Nat} (E1 E2 : List (Fin n × Fin n)) (d1 d2 : List Bool)
    (h1 : d1.length = E1.length) (x : Fin n) :
    outDeg (E1 ++ E2) (d1 ++ d2) x = outDeg E1 d1 x + outDeg E2 d2 x := by
  induction E1 generalizing d1 with
  | nil =>
    cases d1 with
    | nil => simp [outDeg]
    | cons _ _ => simp at h1
  | cons e es ih =>
    cases d1 with
    | nil => simp at h1
    | cons b bs =>
      rcases e with ⟨u, v⟩
      simp only [List.length_cons, Nat.succ.injEq] at h1
      simp only [List.cons_append, outDeg, ih bs h1]; omega

theorem inDeg_append {n : Nat} (E1 E2 : List (Fin n × Fin n)) (d1 d2 : List Bool)
    (h1 : d1.length = E1.length) (x : Fin n) :
    inDeg (E1 ++ E2) (d1 ++ d2) x = inDeg E1 d1 x + inDeg E2 d2 x := by
  induction E1 generalizing d1 with
  | nil =>
    cases d1 with
    | nil => simp [inDeg]
    | cons _ _ => simp at h1
  | cons e es ih =>
    cases d1 with
    | nil => simp at h1
    | cons b bs =>
      rcases e with ⟨u, v⟩
      simp only [List.length_cons, Nat.succ.injEq] at h1
      simp only [List.cons_append, inDeg, ih bs h1]; omega

/-- Whether orientation `dir` satisfies `outDeg ≥ a` and `inDeg ≥ b` at every vertex. -/
def satisfies {n : Nat} (E : List (Fin n × Fin n)) (a b : Fin n → Nat) (dir : List Bool) : Bool :=
  (allFins n).all (fun x => decide (a x ≤ outDeg E dir x ∧ b x ≤ inDeg E dir x))

theorem satisfies_eq_true_iff {n : Nat} (E : List (Fin n × Fin n)) (a b : Fin n → Nat)
    (dir : List Bool) :
    satisfies E a b dir = true ↔ ∀ x : Fin n, a x ≤ outDeg E dir x ∧ b x ≤ inDeg E dir x := by
  simp only [satisfies, List.all_eq_true, decide_eq_true_eq]
  constructor
  · intro h x; exact h x (mem_allFins x)
  · intro h x _; exact h x

/-- Number of orientations of `E` with `d^+ ≥ a` and `d^- ≥ b`. -/
def orientCount {n : Nat} (E : List (Fin n × Fin n)) (a b : Fin n → Nat) : Nat :=
  (allBools E.length).countP (satisfies E a b)

theorem orientCount_eq_natSum {n : Nat} (E : List (Fin n × Fin n)) (a b : Fin n → Nat) :
    orientCount E a b = natSum (allBools E.length) (fun dir => if satisfies E a b dir then 1 else 0) :=
  countP_eq_natSum ..

/-- `orientCount` is antitonic (nonincreasing) in `a` and `b`. -/
theorem orientCount_anti {n : Nat} (E : List (Fin n × Fin n))
    {a b a' b' : Fin n → Nat} (ha : ∀ x, a' x ≤ a x) (hb : ∀ x, b' x ≤ b x) :
    orientCount E a b ≤ orientCount E a' b' := by
  rw [orientCount_eq_natSum, orientCount_eq_natSum]
  apply natSum_le_natSum
  intro dir _
  by_cases h : satisfies E a b dir = true
  · have h' : satisfies E a' b' dir = true := by
      rw [satisfies_eq_true_iff] at h ⊢
      intro x; have ⟨h1, h2⟩ := h x
      exact ⟨Nat.le_trans (ha x) h1, Nat.le_trans (hb x) h2⟩
    simp [h, h']
  · simp [h]

/-- If any vertex has `deg E x < a x + b x`, then `orientCount E a b = 0`. -/
theorem orientCount_eq_zero_of_infeasible {n : Nat} (E : List (Fin n × Fin n))
    (a b : Fin n → Nat) {x : Fin n} (hx : deg E x < a x + b x) :
    orientCount E a b = 0 := by
  rw [orientCount_eq_natSum]
  have h0 : natSum (allBools E.length) (fun dir => if satisfies E a b dir then 1 else 0) =
      natSum (allBools E.length) (fun _ => 0) := by
    apply natSum_congr
    intro dir hdir
    have hfalse : satisfies E a b dir = false := by
      cases hs : satisfies E a b dir with
      | false => rfl
      | true =>
        have ⟨h1, h2⟩ := (satisfies_eq_true_iff E a b dir).mp hs x
        have hsum := outDeg_add_inDeg E dir (length_mem_allBools hdir) x
        omega
    simp [hfalse]
  rw [h0, natSum_const]; simp

/-- Flipping an edge `(u, v)` to `(v, u)` preserves `orientCount`. -/
theorem orientCount_cons_swap {n : Nat} (u v : Fin n) (E : List (Fin n × Fin n))
    (a b : Fin n → Nat) :
    orientCount ((u, v) :: E) a b = orientCount ((v, u) :: E) a b := by
  simp only [orientCount_eq_natSum, List.length_cons, allBools, natSum_append, natSum_map]
  rw [Nat.add_comm]
  have h1 :
      natSum (allBools E.length) (fun dir => if satisfies ((u, v) :: E) a b (true :: dir) then 1 else 0) =
      natSum (allBools E.length) (fun dir => if satisfies ((v, u) :: E) a b (false :: dir) then 1 else 0) := by
    apply natSum_congr; intro dir _
    have hs : satisfies ((u, v) :: E) a b (true :: dir) = satisfies ((v, u) :: E) a b (false :: dir) := by
      simp [satisfies, outDeg, inDeg]
    rw [hs]
  have h2 :
      natSum (allBools E.length) (fun dir => if satisfies ((u, v) :: E) a b (false :: dir) then 1 else 0) =
      natSum (allBools E.length) (fun dir => if satisfies ((v, u) :: E) a b (true :: dir) then 1 else 0) := by
    apply natSum_congr; intro dir _
    have hs : satisfies ((u, v) :: E) a b (false :: dir) = satisfies ((v, u) :: E) a b (true :: dir) := by
      simp [satisfies, outDeg, inDeg]
    rw [hs]
  rw [h1, h2]

/-- Moving an edge from the middle of `E` to the front preserves `orientCount`. -/
theorem orientCount_cons_middle {n : Nat} (E1 : List (Fin n × Fin n)) (e : Fin n × Fin n)
    (E2 : List (Fin n × Fin n)) (a b : Fin n → Nat) :
    orientCount (E1 ++ e :: E2) a b = orientCount (e :: (E1 ++ E2)) a b := by
  rw [orientCount_eq_natSum, orientCount_eq_natSum]
  have hlen1 : (E1 ++ e :: E2).length = E1.length + (1 + E2.length) := by simp; omega
  have hlen2 : (e :: (E1 ++ E2)).length = 1 + (E1.length + E2.length) := by simp; omega
  rw [hlen1, hlen2, natSum_allBools_add, natSum_allBools_add]
  simp only [natSum_allBools_add]
  rw [natSum_comm (allBools E1.length) (allBools 1)]
  apply natSum_congr; intro d0 hd0
  apply natSum_congr; intro d1 hd1
  apply natSum_congr; intro d2 hd2
  have hl0 : d0.length = 1 := length_mem_allBools hd0
  have hl1 : d1.length = E1.length := length_mem_allBools hd1
  have hsat : satisfies (E1 ++ e :: E2) a b (d1 ++ (d0 ++ d2)) =
      satisfies (e :: (E1 ++ E2)) a b (d0 ++ (d1 ++ d2)) := by
    cases d0 with
    | nil => simp at hl0
    | cons bit d0' =>
      cases d0' with
      | cons _ _ => simp at hl0
      | nil =>
        have hout : ∀ x, outDeg (E1 ++ e :: E2) (d1 ++ ([bit] ++ d2)) x =
            outDeg (e :: (E1 ++ E2)) ([bit] ++ (d1 ++ d2)) x := by
          intro x
          simp only [List.singleton_append]
          rw [outDeg_append E1 (e :: E2) d1 (bit :: d2) hl1 x]
          simp only [outDeg]
          rw [outDeg_append E1 E2 d1 d2 hl1 x]
          omega
        have hin : ∀ x, inDeg (E1 ++ e :: E2) (d1 ++ ([bit] ++ d2)) x =
            inDeg (e :: (E1 ++ E2)) ([bit] ++ (d1 ++ d2)) x := by
          intro x
          simp only [List.singleton_append]
          rw [inDeg_append E1 (e :: E2) d1 (bit :: d2) hl1 x]
          simp only [inDeg]
          rw [inDeg_append E1 E2 d1 d2 hl1 x]
          omega
        simp only [satisfies]
        congr 1; funext x; rw [hout x, hin x]
  rw [hsat]

/-- Pointwise update of a vertex function `f` at `x`. -/
def upd {n : Nat} (f : Fin n → Nat) (x : Fin n) (v : Nat) : Fin n → Nat :=
  fun z => if z = x then v else f z

/-- Deleting a loop `(x, x)` at the head multiplies `orientCount` by 2. -/
theorem orientCount_loop_cons {n : Nat} (x : Fin n) (E : List (Fin n × Fin n))
    (a b : Fin n → Nat) :
    orientCount ((x, x) :: E) a b =
    2 * orientCount E (upd a x (a x - 1)) (upd b x (b x - 1)) := by
  simp only [orientCount_eq_natSum, List.length_cons, allBools, natSum_append, natSum_map]
  have hbit : ∀ (bit : Bool) (dir : List Bool),
      satisfies ((x, x) :: E) a b (bit :: dir) =
      satisfies E (upd a x (a x - 1)) (upd b x (b x - 1)) dir := by
    intro bit dir
    apply Bool.eq_iff_iff.mpr
    rw [satisfies_eq_true_iff, satisfies_eq_true_iff]
    constructor <;> intro h z <;> have hz := h z <;>
      by_cases hzx : z = x
    · subst hzx
      simp only [outDeg, inDeg, upd, ite_self, ↓reduceIte] at hz ⊢
      omega
    · simp only [outDeg, inDeg, upd, ite_self, hzx, ↓reduceIte] at hz ⊢
      have hne : ¬ (x = z) := fun h => hzx h.symm
      simp only [hne, ↓reduceIte, Nat.zero_add] at hz
      exact hz
    · subst hzx
      simp only [outDeg, inDeg, upd, ite_self, ↓reduceIte] at hz ⊢
      omega
    · simp only [outDeg, inDeg, upd, ite_self, hzx, ↓reduceIte] at hz ⊢
      have hne : ¬ (x = z) := fun h => hzx h.symm
      simp only [hne, ↓reduceIte, Nat.zero_add]
      exact hz
  have h1 : natSum (allBools E.length) (fun dir => if satisfies ((x, x) :: E) a b (false :: dir) then 1 else 0) =
      natSum (allBools E.length) (fun dir => if satisfies E (upd a x (a x - 1)) (upd b x (b x - 1)) dir then 1 else 0) :=
    natSum_congr (fun dir _ => by rw [hbit false dir])
  have h2 : natSum (allBools E.length) (fun dir => if satisfies ((x, x) :: E) a b (true :: dir) then 1 else 0) =
      natSum (allBools E.length) (fun dir => if satisfies E (upd a x (a x - 1)) (upd b x (b x - 1)) dir then 1 else 0) :=
    natSum_congr (fun dir _ => by rw [hbit true dir])
  rw [h1, h2]; omega

/-! ### 4. Splitting edges at a loopless vertex -/

/-- Split a loopless-at-`x` edge list `E` into `(E_rest, nbrs)` where `E_rest` avoids `x`
    and `nbrs` lists all neighbors of `x` (with multiplicity). -/
def splitAtVertex {n : Nat} (x : Fin n) :
    List (Fin n × Fin n) → List (Fin n × Fin n) × List (Fin n)
  | [] => ([], [])
  | (u, v) :: es =>
      let (rest, nbrs) := splitAtVertex x es
      if u = x then (rest, v :: nbrs)
      else if v = x then (rest, u :: nbrs)
      else ((u, v) :: rest, nbrs)

theorem splitAtVertex_spec {n : Nat} (x : Fin n) (E : List (Fin n × Fin n))
    (hloopless : ∀ e ∈ E, ¬ (e.1 = x ∧ e.2 = x)) :
    let (rest, nbrs) := splitAtVertex x E
    (∀ e ∈ rest, e.1 ≠ x ∧ e.2 ≠ x) ∧
    (∀ y ∈ nbrs, y ≠ x) ∧
    rest.length + nbrs.length = E.length ∧
    (∀ z : Fin n, deg (rest ++ nbrs.map (fun y => (x, y))) z = deg E z) ∧
    (∀ a b : Fin n → Nat, orientCount E a b = orientCount (rest ++ nbrs.map (fun y => (x, y))) a b) := by
  induction E with
  | nil =>
    simp [splitAtVertex]
  | cons e es ih =>
    rcases e with ⟨u, v⟩
    have hloop_head : ¬ (u = x ∧ v = x) := hloopless (u, v) (List.mem_cons_self ..)
    have hloop_tail : ∀ e' ∈ es, ¬ (e'.1 = x ∧ e'.2 = x) :=
      fun e' he' => hloopless e' (List.mem_cons_of_mem _ he')
    have hih := ih hloop_tail
    dsimp only at hih
    cases hsplit : splitAtVertex x es with
    | mk rest nbrs =>
      rw [hsplit] at hih
      dsimp only at hih
      rcases hih with ⟨hrest, hnbrs, hlen, hdeg, horient⟩
      dsimp only [splitAtVertex]
      rw [hsplit]
      by_cases hu : u = x
      · subst hu
        simp only [↓reduceIte]
        have hv : v ≠ u := fun h => hloop_head ⟨rfl, h⟩
        refine ⟨hrest, ?_, ?_, ?_, ?_⟩
        · intro y hy
          rcases List.mem_cons.mp hy with rfl | hy'
          · exact hv
          · exact hnbrs y hy'
        · simp only [List.length_cons]; omega
        · intro z
          have hdz := hdeg z
          rw [deg_append] at hdz
          rw [deg_append, List.map_cons, deg, deg]
          by_cases h1 : u = z <;> by_cases h2 : v = z <;> simp [h1, h2] at hdz ⊢ <;> omega
        · intro a b
          rw [List.map_cons, orientCount_cons_middle rest (u, v) (nbrs.map (fun y => (u, y)))]
          -- orientCount ((u, v) :: es) a b = orientCount ((u, v) :: (rest ++ nbrs.map ...)) a b
          have hcons : ∀ (E1 E2 : List (Fin n × Fin n)),
              (∀ a' b', orientCount E1 a' b' = orientCount E2 a' b') →
              orientCount ((u, v) :: E1) a b = orientCount ((u, v) :: E2) a b := by
            intro E1 E2 heq
            -- Split on head bit!
            simp only [orientCount_eq_natSum, List.length_cons, allBools, natSum_append, natSum_map]
            have hstep : ∀ (bit : Bool),
                natSum (allBools E1.length) (fun dir => if satisfies ((u, v) :: E1) a b (bit :: dir) then 1 else 0) =
                orientCount E1
                  (upd a (if bit then v else u) (a (if bit then v else u) - 1))
                  (upd b (if bit then u else v) (b (if bit then u else v) - 1)) := by
              intro bit
              rw [orientCount_eq_natSum]
              apply natSum_congr; intro dir _
              have hiff : satisfies ((u, v) :: E1) a b (bit :: dir) =
                  satisfies E1
                    (upd a (if bit then v else u) (a (if bit then v else u) - 1))
                    (upd b (if bit then u else v) (b (if bit then u else v) - 1)) dir := by
                apply Bool.eq_iff_iff.mpr
                rw [satisfies_eq_true_iff, satisfies_eq_true_iff]
                constructor <;> intro h z <;> have hz := h z <;>
                  simp only [outDeg, inDeg, upd] at hz ⊢ <;>
                  by_cases h1 : (if bit then v else u) = z <;>
                  by_cases h2 : (if bit then u else v) = z <;>
                  simp only [h1, h2, eq_comm (a := z), ↓reduceIte, Nat.zero_add] at hz ⊢ <;>
                  omega
              rw [hiff]
            have hstep2 : ∀ (bit : Bool),
                natSum (allBools E2.length) (fun dir => if satisfies ((u, v) :: E2) a b (bit :: dir) then 1 else 0) =
                orientCount E2
                  (upd a (if bit then v else u) (a (if bit then v else u) - 1))
                  (upd b (if bit then u else v) (b (if bit then u else v) - 1)) := by
              intro bit
              rw [orientCount_eq_natSum]
              apply natSum_congr; intro dir _
              have hiff : satisfies ((u, v) :: E2) a b (bit :: dir) =
                  satisfies E2
                    (upd a (if bit then v else u) (a (if bit then v else u) - 1))
                    (upd b (if bit then u else v) (b (if bit then u else v) - 1)) dir := by
                apply Bool.eq_iff_iff.mpr
                rw [satisfies_eq_true_iff, satisfies_eq_true_iff]
                constructor <;> intro h z <;> have hz := h z <;>
                  simp only [outDeg, inDeg, upd] at hz ⊢ <;>
                  by_cases h1 : (if bit then v else u) = z <;>
                  by_cases h2 : (if bit then u else v) = z <;>
                  simp only [h1, h2, eq_comm (a := z), ↓reduceIte, Nat.zero_add] at hz ⊢ <;>
                  omega
              rw [hiff]
            rw [hstep false, hstep true, hstep2 false, hstep2 true, heq, heq]
          exact hcons es (rest ++ nbrs.map (fun y => (u, y))) horient
      · by_cases hv : v = x
        · subst hv
          simp only [hu, ↓reduceIte]
          refine ⟨hrest, ?_, ?_, ?_, ?_⟩
          · intro y hy
            rcases List.mem_cons.mp hy with rfl | hy'
            · exact hu
            · exact hnbrs y hy'
          · simp only [List.length_cons]; omega
          · intro z
            have hdz := hdeg z
            rw [deg_append] at hdz
            rw [deg_append, List.map_cons, deg, deg]
            by_cases h1 : u = z <;> by_cases h2 : v = z <;> simp [h1, h2] at hdz ⊢ <;> omega
          · intro a b
            rw [orientCount_cons_swap u v es a b, List.map_cons,
              orientCount_cons_middle rest (v, u) (nbrs.map (fun y => (v, y)))]
            -- Same cons congruence
            simp only [orientCount_eq_natSum, List.length_cons, allBools, natSum_append, natSum_map]
            have hstep : ∀ (E0 : List (Fin n × Fin n)) (bit : Bool),
                natSum (allBools E0.length) (fun dir => if satisfies ((v, u) :: E0) a b (bit :: dir) then 1 else 0) =
                orientCount E0
                  (upd a (if bit then u else v) (a (if bit then u else v) - 1))
                  (upd b (if bit then v else u) (b (if bit then v else u) - 1)) := by
              intro E0 bit
              rw [orientCount_eq_natSum]
              apply natSum_congr; intro dir _
              have hiff : satisfies ((v, u) :: E0) a b (bit :: dir) =
                  satisfies E0
                    (upd a (if bit then u else v) (a (if bit then u else v) - 1))
                    (upd b (if bit then v else u) (b (if bit then v else u) - 1)) dir := by
                apply Bool.eq_iff_iff.mpr
                rw [satisfies_eq_true_iff, satisfies_eq_true_iff]
                constructor <;> intro h z <;> have hz := h z <;>
                  simp only [outDeg, inDeg, upd] at hz ⊢ <;>
                  by_cases h1 : (if bit then u else v) = z <;>
                  by_cases h2 : (if bit then v else u) = z <;>
                  simp only [h1, h2, eq_comm (a := z), ↓reduceIte, Nat.zero_add] at hz ⊢ <;>
                  omega
              rw [hiff]
            rw [hstep es false, hstep es true,
                hstep (rest ++ nbrs.map (fun y => (v, y))) false,
                hstep (rest ++ nbrs.map (fun y => (v, y))) true,
                horient, horient]
        · simp only [hu, hv, ↓reduceIte]
          refine ⟨?_, hnbrs, ?_, ?_, ?_⟩
          · intro e' he'
            rcases List.mem_cons.mp he' with rfl | he''
            · exact ⟨hu, hv⟩
            · exact hrest e' he''
          · simp only [List.length_cons]; omega
          · intro z
            simp only [List.cons_append, deg, hdeg z]
          · intro a b
            simp only [List.cons_append, orientCount_eq_natSum, List.length_cons, allBools,
              natSum_append, natSum_map]
            have hstep : ∀ (E0 : List (Fin n × Fin n)) (bit : Bool),
                natSum (allBools E0.length) (fun dir => if satisfies ((u, v) :: E0) a b (bit :: dir) then 1 else 0) =
                orientCount E0
                  (upd a (if bit then v else u) (a (if bit then v else u) - 1))
                  (upd b (if bit then u else v) (b (if bit then u else v) - 1)) := by
              intro E0 bit
              rw [orientCount_eq_natSum]
              apply natSum_congr; intro dir _
              have hiff : satisfies ((u, v) :: E0) a b (bit :: dir) =
                  satisfies E0
                    (upd a (if bit then v else u) (a (if bit then v else u) - 1))
                    (upd b (if bit then u else v) (b (if bit then u else v) - 1)) dir := by
                apply Bool.eq_iff_iff.mpr
                rw [satisfies_eq_true_iff, satisfies_eq_true_iff]
                constructor <;> intro h z <;> have hz := h z <;>
                  simp only [outDeg, inDeg, upd] at hz ⊢ <;>
                  by_cases h1 : (if bit then v else u) = z <;>
                  by_cases h2 : (if bit then u else v) = z <;>
                  simp only [h1, h2, eq_comm (a := z), ↓reduceIte, Nat.zero_add] at hz ⊢ <;>
                  omega
              rw [hiff]
            rw [hstep es false, hstep es true,
                hstep (rest ++ nbrs.map (fun y => (x, y))) false,
                hstep (rest ++ nbrs.map (fun y => (x, y))) true,
                horient, horient]

/-! ### 5. Unified saturated-vertex pair-contraction decomposition -/

/-- Count elements of `nbrs` equal to `z` whose paired mask bit equals `target`. -/
def maskCount {n : Nat} : List (Fin n) → List Bool → Bool → Fin n → Nat
  | y :: ys, b :: bs, target, z =>
      (if y = z ∧ b = target then 1 else 0) + maskCount ys bs target z
  | _, _, _, _ => 0

theorem maskCount_add {n : Nat} (nbrs : List (Fin n)) (mask : List Bool)
    (hlen : mask.length = nbrs.length) (z : Fin n) :
    maskCount nbrs mask true z + maskCount nbrs mask false z =
    nbrs.countP (fun y => decide (y = z)) := by
  induction nbrs generalizing mask with
  | nil => cases mask <;> simp [maskCount]
  | cons y ys ih =>
    cases mask with
    | nil => simp at hlen
    | cons b bs =>
      simp only [List.length_cons, Nat.succ.injEq] at hlen
      have hih := ih bs hlen
      simp only [maskCount, List.countP_cons]
      by_cases hy : y = z <;> cases b <;> simp [hy] <;> omega

theorem maskCount_replicate_true {n : Nat} (nbrs : List (Fin n)) (z : Fin n) :
    maskCount nbrs (List.replicate nbrs.length true) true z =
      nbrs.countP (fun y => decide (y = z)) ∧
    maskCount nbrs (List.replicate nbrs.length true) false z = 0 := by
  induction nbrs with
  | nil => simp [maskCount]
  | cons y ys ih =>
    simp only [List.length_cons, List.replicate_succ, maskCount, List.countP_cons,
      ih.1, ih.2]
    by_cases hy : y = z <;> simp [hy] <;> omega

/-- Out-degree of `z` from `nbrs.map (x, ·)` under orientation `dirX`
    (with `mask := dirX.map (! ·)`). -/
theorem outDeg_star {n : Nat} (x : Fin n) (nbrs : List (Fin n)) (dirX : List Bool)
    (hlen : dirX.length = nbrs.length) (hnbrs : ∀ y ∈ nbrs, y ≠ x) :
    outDeg (nbrs.map (fun y => (x, y))) dirX x = (dirX.map (! ·)).countP id ∧
    inDeg (nbrs.map (fun y => (x, y))) dirX x = dirX.countP id ∧
    (∀ z : Fin n, z ≠ x →
      outDeg (nbrs.map (fun y => (x, y))) dirX z = maskCount nbrs (dirX.map (! ·)) false z ∧
      inDeg (nbrs.map (fun y => (x, y))) dirX z = maskCount nbrs (dirX.map (! ·)) true z) := by
  induction nbrs generalizing dirX with
  | nil =>
    cases dirX with
    | nil => simp [outDeg, inDeg, maskCount]
    | cons _ _ => simp at hlen
  | cons y ys ih =>
    cases dirX with
    | nil => simp at hlen
    | cons b bs =>
      simp only [List.length_cons, Nat.succ.injEq] at hlen
      have hyx : y ≠ x := hnbrs y (List.mem_cons_self ..)
      have hys : ∀ y' ∈ ys, y' ≠ x := fun y' hy' => hnbrs y' (List.mem_cons_of_mem _ hy')
      have ⟨h1, h2, h3⟩ := ih bs hlen hys
      refine ⟨?_, ?_, ?_⟩
      · simp only [List.map_cons, outDeg, List.countP_cons, id_eq, h1]
        cases b <;> simp [hyx] <;> omega
      · simp only [List.map_cons, inDeg, List.countP_cons, id_eq, h2]
        cases b <;> simp [hyx] <;> omega
      · intro z hzx
        have ⟨hz1, hz2⟩ := h3 z hzx
        have hxz : x ≠ z := fun h => hzx h.symm
        constructor
        · simp only [List.map_cons, outDeg, maskCount, hz1]
          cases b <;> by_cases hyz : y = z <;> simp [hxz, hyz] <;> omega
        · simp only [List.map_cons, inDeg, maskCount, hz2]
          cases b <;> by_cases hyz : y = z <;> simp [hxz, hyz] <;> omega

theorem zip_map_fst {α β : Type} (xs : List α) (ys : List β) (h : ys.length = xs.length) :
    (xs.zip ys).map Prod.fst = xs := by
  induction xs generalizing ys with
  | nil => cases ys <;> rfl
  | cons x xs ih =>
    cases ys with
    | nil => simp at h
    | cons y ys => simp only [List.length_cons, Nat.succ.injEq] at h; simp [ih ys h]

theorem zip_map_snd {α β : Type} (xs : List α) (ys : List β) (h : ys.length = xs.length) :
    (xs.zip ys).map Prod.snd = ys := by
  induction xs generalizing ys with
  | nil => cases ys <;> simp at h ⊢
  | cons x xs ih =>
    cases ys with
    | nil => simp at h
    | cons y ys => simp only [List.length_cons, Nat.succ.injEq] at h; simp [ih ys h]

theorem map_not_map_not (bs : List Bool) : (bs.map (! ·)).map (! ·) = bs := by
  induction bs with
  | nil => rfl
  | cons b bs ih => simp [ih]

theorem countP_map_not_add (bs : List Bool) :
    (bs.map (! ·)).countP id + bs.countP id = bs.length := by
  induction bs with
  | nil => rfl
  | cons b bs ih =>
    simp only [List.map_cons, List.countP_cons, id_eq, List.length_cons]
    cases b <;> simp only [Bool.not_true, Bool.not_false, Bool.false_eq_true, ↓reduceIte] <;> omega

theorem zip_countP_not {α : Type} (xs : List α) (bs : List Bool) (h : bs.length = xs.length) :
    (xs.zip bs).countP (fun t => !t.2) = (bs.map (! ·)).countP id := by
  induction xs generalizing bs with
  | nil => cases bs <;> simp at h ⊢
  | cons x xs ih =>
    cases bs with
    | nil => simp at h
    | cons b bs =>
      simp only [List.length_cons, Nat.succ.injEq] at h
      simp only [List.zip_cons_cons, List.map_cons, List.countP_cons, id_eq, ih bs h]

theorem zip_countP_id {α : Type} (xs : List α) (bs : List Bool) (h : bs.length = xs.length) :
    (xs.zip bs).countP (fun t => t.2) = bs.countP id := by
  induction xs generalizing bs with
  | nil => cases bs <;> simp at h ⊢
  | cons x xs ih =>
    cases bs with
    | nil => simp at h
    | cons b bs =>
      simp only [List.length_cons, Nat.succ.injEq] at h
      simp only [List.zip_cons_cons, List.countP_cons, id_eq, ih bs h]

theorem outDeg_avoid {n : Nat} (x : Fin n) (E : List (Fin n × Fin n)) (dir : List Bool)
    (havoid : ∀ e ∈ E, e.1 ≠ x ∧ e.2 ≠ x) :
    outDeg E dir x = 0 ∧ inDeg E dir x = 0 := by
  induction E generalizing dir with
  | nil => simp [outDeg, inDeg]
  | cons e es ih =>
    rcases e with ⟨u, v⟩
    have ⟨hu, hv⟩ := havoid (u, v) (List.mem_cons_self ..)
    cases dir with
    | nil => simp [outDeg, inDeg]
    | cons b bs =>
      have ⟨h1, h2⟩ := ih bs (fun e' he' => havoid e' (List.mem_cons_of_mem _ he'))
      simp only [outDeg, inDeg, h1, h2]
      cases b <;> simp [hu, hv]

/-- Adjusted demand vectors after fixing unpaired edges `rem` according to `mask`. -/
def adjOut {n : Nat} (x : Fin n) (r : Fin n → Nat) (rem : List (Fin n)) (mask : List Bool) :
    Fin n → Nat :=
  fun z => if z = x then 0 else r z - maskCount rem mask false z

def adjIn {n : Nat} (x : Fin n) (s : Fin n → Nat) (rem : List (Fin n)) (mask : List Bool) :
    Fin n → Nat :=
  fun z => if z = x then 0 else s z - maskCount rem mask true z

/-- Base case (`β = 0`) of the unified saturated-vertex decomposition. -/
theorem decomp_base {n : Nat} (x : Fin n) (E_acc : List (Fin n × Fin n)) (nbrs : List (Fin n))
    (r s : Fin n → Nat) {ρ σ : Nat}
    (havoid : ∀ e ∈ E_acc, e.1 ≠ x ∧ e.2 ≠ x)
    (hnbrs : ∀ y ∈ nbrs, y ≠ x)
    (hdeg : nbrs.length = ρ + σ)
    (hrx : r x = ρ) (hsx : s x = σ) :
    orientCount (E_acc ++ nbrs.map (fun y => (x, y))) r s =
    natSum (masksOfWeight nbrs.length ρ)
      (fun mask => orientCount E_acc (adjOut x r nbrs mask) (adjIn x s nbrs mask)) := by
  rw [orientCount_eq_natSum]
  have hlen : (E_acc ++ nbrs.map (fun y => (x, y))).length = E_acc.length + nbrs.length := by simp
  rw [hlen, natSum_allBools_add, natSum_comm]
  rw [← natSum_allBools_flip nbrs.length]
  rw [← natSum_allBools_filter_count nbrs.length ρ]
  apply natSum_congr
  intro mask hmask
  have hml : mask.length = nbrs.length := length_mem_allBools hmask
  have hfl : (mask.map (! ·)).length = nbrs.length := by simp [hml]
  have ⟨hx_out, hx_in, hz_star⟩ := outDeg_star x nbrs (mask.map (! ·)) hfl hnbrs
  rw [map_not_map_not mask] at hx_out hz_star
  have hcount_sum : (mask.map (! ·)).countP id + mask.countP id = mask.length :=
    countP_map_not_add mask
  by_cases hcnt : mask.countP id = ρ
  · simp only [hcnt, ↓reduceIte, orientCount_eq_natSum]
    apply natSum_congr; intro dE hdE
    have hdEl : dE.length = E_acc.length := length_mem_allBools hdE
    have ⟨hE_out, hE_in⟩ := outDeg_avoid x E_acc dE havoid
    have hsat : satisfies (E_acc ++ nbrs.map (fun y => (x, y))) r s (dE ++ mask.map (! ·)) =
        satisfies E_acc (adjOut x r nbrs mask) (adjIn x s nbrs mask) dE := by
      apply Bool.eq_iff_iff.mpr
      rw [satisfies_eq_true_iff, satisfies_eq_true_iff]
      constructor <;> intro h z <;> have hz := h z
      · by_cases hzx : z = x
        · subst hzx; simp [adjOut, adjIn]
        · have ⟨hso, hsi⟩ := hz_star z hzx
          rw [outDeg_append E_acc _ dE _ hdEl z, inDeg_append E_acc _ dE _ hdEl z, hso, hsi] at hz
          simp only [adjOut, adjIn, hzx, ↓reduceIte]; omega
      · by_cases hzx : z = x
        · subst hzx
          rw [outDeg_append E_acc _ dE _ hdEl z, inDeg_append E_acc _ dE _ hdEl z,
              hE_out, hE_in, hx_out, hx_in]
          omega
        · have ⟨hso, hsi⟩ := hz_star z hzx
          rw [outDeg_append E_acc _ dE _ hdEl z, inDeg_append E_acc _ dE _ hdEl z, hso, hsi]
          simp only [adjOut, adjIn, hzx, ↓reduceIte] at hz
          omega
    rw [hsat]
  · simp only [hcnt, ↓reduceIte]
    have h0 : natSum (allBools E_acc.length)
        (fun dE => if satisfies (E_acc ++ nbrs.map (fun y => (x, y))) r s (dE ++ mask.map (! ·)) then 1 else 0) =
        natSum (allBools E_acc.length) (fun _ => 0) := by
      apply natSum_congr; intro dE hdE
      have hdEl : dE.length = E_acc.length := length_mem_allBools hdE
      have ⟨hE_out, hE_in⟩ := outDeg_avoid x E_acc dE havoid
      have hfalse : satisfies (E_acc ++ nbrs.map (fun y => (x, y))) r s (dE ++ mask.map (! ·)) = false := by
        cases hs : satisfies (E_acc ++ nbrs.map (fun y => (x, y))) r s (dE ++ mask.map (! ·)) with
        | false => rfl
        | true =>
          have ⟨h1, h2⟩ := (satisfies_eq_true_iff ..).mp hs x
          rw [outDeg_append E_acc _ dE _ hdEl x, hE_out, hx_out] at h1
          rw [inDeg_append E_acc _ dE _ hdEl x, hE_in, hx_in] at h2
          omega
      simp [hfalse]
    rw [h0, natSum_const]; simp

/-- Picking one edge out of `nbrs.map (x, ·)` and moving it to the front:
    sum over `(a, nbrs1) ∈ pickOne nbrs` of `f a nbrs1 (dir_a) (dir_rest)` equals
    summing over positions of a fixed `dirX`! -/
theorem pickOne_orient_sum {n : Nat} (nbrs : List (Fin n))
    (g : Fin n → List (Fin n) → Bool → List Bool → Nat) :
    natSum (pickOne nbrs) (fun p =>
      natSum (allBools p.2.length) (fun bs =>
        g p.1 p.2 false bs + g p.1 p.2 true bs)) =
    natSum (allBools nbrs.length) (fun dirX =>
      natSum (pickOne (nbrs.zip dirX)) (fun q =>
        g q.1.1 (q.2.map Prod.fst) q.1.2 (q.2.map Prod.snd))) := by
  induction nbrs generalizing g with
  | nil => simp [pickOne, allBools]
  | cons y ys ih =>
    simp only [pickOne, natSum_cons, natSum_map, List.length_cons]
    have hlhs2 :
        natSum (pickOne ys) (fun p =>
          natSum (allBools (p.2.length + 1)) (fun bs =>
            g p.1 (y :: p.2) false bs + g p.1 (y :: p.2) true bs)) =
        natSum (pickOne ys) (fun p =>
          natSum (allBools p.2.length) (fun bs =>
            g p.1 (y :: p.2) false (false :: bs) + g p.1 (y :: p.2) true (false :: bs))) +
        natSum (pickOne ys) (fun p =>
          natSum (allBools p.2.length) (fun bs =>
            g p.1 (y :: p.2) false (true :: bs) + g p.1 (y :: p.2) true (true :: bs))) := by
      rw [← natSum_add]
      apply natSum_congr; intro p _
      simp only [allBools, natSum_append, natSum_map]
    have hrhs_split :
        natSum (allBools (ys.length + 1)) (fun dirX =>
          natSum (pickOne ((y :: ys).zip dirX)) (fun q =>
            g q.1.1 (q.2.map Prod.fst) q.1.2 (q.2.map Prod.snd))) =
        natSum (allBools ys.length) (fun bs =>
          natSum (pickOne ((y :: ys).zip (false :: bs))) (fun q =>
            g q.1.1 (q.2.map Prod.fst) q.1.2 (q.2.map Prod.snd))) +
        natSum (allBools ys.length) (fun bs =>
          natSum (pickOne ((y :: ys).zip (true :: bs))) (fun q =>
            g q.1.1 (q.2.map Prod.fst) q.1.2 (q.2.map Prod.snd))) := by
      simp only [allBools, natSum_append, natSum_map]
    have hihF := ih (fun a r b bs => g a (y :: r) b (false :: bs))
    have hihT := ih (fun a r b bs => g a (y :: r) b (true :: bs))
    have hrhsF :
        natSum (allBools ys.length) (fun bs =>
          natSum (pickOne ((y :: ys).zip (false :: bs))) (fun q =>
            g q.1.1 (q.2.map Prod.fst) q.1.2 (q.2.map Prod.snd))) =
        natSum (allBools ys.length) (fun bs => g y ys false bs) +
        natSum (allBools ys.length) (fun bs =>
          natSum (pickOne (ys.zip bs)) (fun q =>
            g q.1.1 (y :: q.2.map Prod.fst) q.1.2 (false :: q.2.map Prod.snd))) := by
      rw [← natSum_add]
      apply natSum_congr; intro bs hbs
      have hl : bs.length = ys.length := length_mem_allBools hbs
      simp only [List.zip_cons_cons, pickOne, natSum_cons, natSum_map, List.map_cons,
        zip_map_fst ys bs hl, zip_map_snd ys bs hl]
    have hrhsT :
        natSum (allBools ys.length) (fun bs =>
          natSum (pickOne ((y :: ys).zip (true :: bs))) (fun q =>
            g q.1.1 (q.2.map Prod.fst) q.1.2 (q.2.map Prod.snd))) =
        natSum (allBools ys.length) (fun bs => g y ys true bs) +
        natSum (allBools ys.length) (fun bs =>
          natSum (pickOne (ys.zip bs)) (fun q =>
            g q.1.1 (y :: q.2.map Prod.fst) q.1.2 (true :: q.2.map Prod.snd))) := by
      rw [← natSum_add]
      apply natSum_congr; intro bs hbs
      have hl : bs.length = ys.length := length_mem_allBools hbs
      simp only [List.zip_cons_cons, pickOne, natSum_cons, natSum_map, List.map_cons,
        zip_map_fst ys bs hl, zip_map_snd ys bs hl]
    have hsplit_head :
        natSum (allBools ys.length) (fun bs => g y ys false bs + g y ys true bs) =
        natSum (allBools ys.length) (fun bs => g y ys false bs) +
        natSum (allBools ys.length) (fun bs => g y ys true bs) := natSum_add ..
    rw [hlhs2, hrhs_split, hihF, hihT, hrhsF, hrhsT, hsplit_head]
    omega

/-- Counting opposite-bit pairs picked from a list of `(vertex, bit)` pairs. -/
theorem count_opp_pairs {α : Type} (xs : List (α × Bool)) :
    natSum (pickOne xs) (fun p =>
      natSum (pickOne p.2) (fun q =>
        if p.1.2 ≠ q.1.2 then 1 else 0)) =
    2 * xs.countP (fun t => !t.2) * xs.countP (fun t => t.2) := by
  have h1 : ∀ (zs : List (α × Bool)) (b : Bool),
      natSum (pickOne zs) (fun q => if b ≠ q.1.2 then 1 else 0) =
      zs.countP (fun t => b != t.2) := by
    intro zs b
    induction zs with
    | nil => rfl
    | cons z zs ih =>
      simp only [pickOne, natSum_cons, natSum_map, ih, List.countP_cons]
      cases b <;> cases z.2 <;> simp <;> omega
  have hstep : natSum (pickOne xs) (fun p =>
      natSum (pickOne p.2) (fun q => if p.1.2 ≠ q.1.2 then 1 else 0)) =
      natSum (pickOne xs) (fun p => p.2.countP (fun t => p.1.2 != t.2)) :=
    natSum_congr (fun p _ => h1 p.2 p.1.2)
  rw [hstep]
  have hsame : ∀ {zs : List (α × Bool)} {p : (α × Bool) × List (α × Bool)},
      p ∈ pickOne zs →
      p.2.countP (fun t => p.1.2 != t.2) = zs.countP (fun t => p.1.2 != t.2) := by
    intro zs; induction zs with
    | nil => intro p hp; simp [pickOne] at hp
    | cons z zs ih =>
      intro p hp
      simp only [pickOne, List.mem_cons, List.mem_map] at hp
      rcases hp with rfl | ⟨q, hq, rfl⟩
      · simp only [List.countP_cons, bne_self_eq_false, Bool.false_eq_true, ↓reduceIte, Nat.add_zero]
      · simp only [List.countP_cons, ih hq]
  rw [natSum_congr (fun p hp => hsame hp)]
  have hgen : ∀ (ys : List (α × Bool)) (cF cT : Nat),
      natSum (pickOne ys) (fun p => if p.1.2 then cF else cT) =
      ys.countP (fun t => t.2) * cF + ys.countP (fun t => !t.2) * cT := by
    intro ys cF cT
    induction ys with
    | nil => simp [pickOne]
    | cons y ys ih =>
      simp only [pickOne, natSum_cons, natSum_map, ih, List.countP_cons]
      cases y.2 <;> simp [Nat.succ_mul] <;> omega
  have hrew : natSum (pickOne xs) (fun p => xs.countP (fun t => p.1.2 != t.2)) =
      natSum (pickOne xs) (fun p => if p.1.2 then xs.countP (fun t => !t.2) else xs.countP (fun t => t.2)) := by
    apply natSum_congr; intro p _
    cases p.1.2
    · simp only [Bool.false_bne, Bool.false_eq_true, ↓reduceIte]
    · simp only [Bool.true_bne, ↓reduceIte]
  rw [hrew, hgen]
  have hcomm : xs.countP (fun t => t.2) * xs.countP (fun t => !t.2) =
      xs.countP (fun t => !t.2) * xs.countP (fun t => t.2) := Nat.mul_comm ..
  rw [hcomm, Nat.mul_assoc]
  omega

/-- Out-degree / in-degree invariant when pulling one edge out of `nbrs.zip dirX`. -/
theorem pickOne_zip_deg {n : Nat} (x : Fin n) (zs : List (Fin n × Bool))
    {p : (Fin n × Bool) × List (Fin n × Bool)} (hp : p ∈ pickOne zs) (z : Fin n) :
    outDeg ((p.2.map Prod.fst).map (fun y => (x, y))) (p.2.map Prod.snd) z +
      (if (if p.1.2 then p.1.1 else x) = z then 1 else 0) =
    outDeg ((zs.map Prod.fst).map (fun y => (x, y))) (zs.map Prod.snd) z ∧
    inDeg ((p.2.map Prod.fst).map (fun y => (x, y))) (p.2.map Prod.snd) z +
      (if (if p.1.2 then x else p.1.1) = z then 1 else 0) =
    inDeg ((zs.map Prod.fst).map (fun y => (x, y))) (zs.map Prod.snd) z := by
  induction zs generalizing p with
  | nil => simp [pickOne] at hp
  | cons w ws ih =>
    simp only [pickOne, List.mem_cons, List.mem_map] at hp
    rcases hp with rfl | ⟨q, hq, rfl⟩
    · simp only [List.map_cons, outDeg, inDeg]; omega
    · have ⟨h1, h2⟩ := ih hq
      simp only [List.map_cons, outDeg, inDeg]; omega

/-- Single-pair contraction step: the heart of Kahn–Neiman Lemma 8. -/
theorem decomp_step {n : Nat} (x : Fin n) (E_acc : List (Fin n × Fin n)) (nbrs : List (Fin n))
    (r s : Fin n → Nat) {ρ σ : Nat}
    (havoid : ∀ e ∈ E_acc, e.1 ≠ x ∧ e.2 ≠ x)
    (hnbrs : ∀ y ∈ nbrs, y ≠ x)
    (hdeg : nbrs.length = ρ + σ)
    (hrx : r x = ρ) (hsx : s x = σ) (hρ : 1 ≤ ρ) (hσ : 1 ≤ σ) :
    2 * ρ * σ * orientCount (E_acc ++ nbrs.map (fun y => (x, y))) r s =
    natSum (pickOne nbrs) (fun p =>
      natSum (pickOne p.2) (fun q =>
        orientCount (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
          (upd r x (ρ - 1)) (upd s x (σ - 1)))) := by
  have hinner : ∀ (a b : Fin n) (r2 : List (Fin n)),
      orientCount (((a, b) :: E_acc) ++ r2.map (fun y => (x, y)))
        (upd r x (ρ - 1)) (upd s x (σ - 1)) =
      natSum (allBools E_acc.length) (fun dE =>
        natSum (allBools r2.length) (fun dX2 =>
          (if satisfies (((a, b) :: E_acc) ++ r2.map (fun y => (x, y)))
              (upd r x (ρ - 1)) (upd s x (σ - 1)) (false :: (dE ++ dX2)) then 1 else 0) +
          (if satisfies (((a, b) :: E_acc) ++ r2.map (fun y => (x, y)))
              (upd r x (ρ - 1)) (upd s x (σ - 1)) (true :: (dE ++ dX2)) then 1 else 0))) := by
    intro a b r2
    rw [orientCount_eq_natSum]
    have hlen : (((a, b) :: E_acc) ++ r2.map (fun y => (x, y))).length =
        (E_acc.length + r2.length) + 1 := by simp
    rw [hlen, allBools, natSum_append, natSum_map, natSum_map,
        natSum_allBools_add, natSum_allBools_add, ← natSum_add]
    apply natSum_congr; intro dE _
    exact (natSum_add ..).symm
  have hrhs_pull :
      natSum (pickOne nbrs) (fun p =>
        natSum (pickOne p.2) (fun q =>
          orientCount (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
            (upd r x (ρ - 1)) (upd s x (σ - 1)))) =
      natSum (allBools E_acc.length) (fun dE =>
        natSum (pickOne nbrs) (fun p =>
          natSum (pickOne p.2) (fun q =>
            natSum (allBools q.2.length) (fun dX2 =>
              (if satisfies (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
                  (upd r x (ρ - 1)) (upd s x (σ - 1)) (false :: (dE ++ dX2)) then 1 else 0) +
              (if satisfies (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
                  (upd r x (ρ - 1)) (upd s x (σ - 1)) (true :: (dE ++ dX2)) then 1 else 0))))) := by
    simp only [hinner]
    have h1 : ∀ p : Fin n × List (Fin n),
        natSum (pickOne p.2) (fun q =>
          natSum (allBools E_acc.length) (fun dE =>
            natSum (allBools q.2.length) (fun dX2 =>
              (if satisfies (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
                  (upd r x (ρ - 1)) (upd s x (σ - 1)) (false :: (dE ++ dX2)) then 1 else 0) +
              (if satisfies (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
                  (upd r x (ρ - 1)) (upd s x (σ - 1)) (true :: (dE ++ dX2)) then 1 else 0)))) =
        natSum (allBools E_acc.length) (fun dE =>
          natSum (pickOne p.2) (fun q =>
            natSum (allBools q.2.length) (fun dX2 =>
              (if satisfies (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
                  (upd r x (ρ - 1)) (upd s x (σ - 1)) (false :: (dE ++ dX2)) then 1 else 0) +
              (if satisfies (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
                  (upd r x (ρ - 1)) (upd s x (σ - 1)) (true :: (dE ++ dX2)) then 1 else 0)))) :=
      fun p => natSum_comm (pickOne p.2) (allBools E_acc.length) _
    simp only [h1]
    exact natSum_comm (pickOne nbrs) (allBools E_acc.length) _
  rw [hrhs_pull, orientCount_eq_natSum]
  have hlenL : (E_acc ++ nbrs.map (fun y => (x, y))).length = E_acc.length + nbrs.length := by simp
  rw [hlenL, natSum_allBools_add, ← natSum_mul_left]
  apply natSum_congr
  intro dE hdE
  have hdEl : dE.length = E_acc.length := length_mem_allBools hdE
  let G : Fin n → Fin n → List (Fin n) → Bool → Bool → List Bool → Nat :=
    fun a b r2 ba bb dX2 =>
      if ba ≠ bb then
        if satisfies (((a, b) :: E_acc) ++ r2.map (fun y => (x, y)))
            (upd r x (ρ - 1)) (upd s x (σ - 1)) (bb :: (dE ++ dX2)) then 1 else 0
      else 0
  have hG_sum : ∀ a b r2 dX2,
      (if satisfies (((a, b) :: E_acc) ++ r2.map (fun y => (x, y)))
          (upd r x (ρ - 1)) (upd s x (σ - 1)) (false :: (dE ++ dX2)) then 1 else 0) +
      (if satisfies (((a, b) :: E_acc) ++ r2.map (fun y => (x, y)))
          (upd r x (ρ - 1)) (upd s x (σ - 1)) (true :: (dE ++ dX2)) then 1 else 0) =
      (G a b r2 false false dX2 + G a b r2 false true dX2) +
      (G a b r2 true false dX2 + G a b r2 true true dX2) := by
    intro a b r2 dX2; dsimp [G]; omega
  have hrhs_G :
      natSum (pickOne nbrs) (fun p =>
        natSum (pickOne p.2) (fun q =>
          natSum (allBools q.2.length) (fun dX2 =>
            (if satisfies (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
                (upd r x (ρ - 1)) (upd s x (σ - 1)) (false :: (dE ++ dX2)) then 1 else 0) +
            (if satisfies (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
                (upd r x (ρ - 1)) (upd s x (σ - 1)) (true :: (dE ++ dX2)) then 1 else 0)))) =
      natSum (allBools nbrs.length) (fun dirX =>
        natSum (pickOne (nbrs.zip dirX)) (fun p =>
          natSum (pickOne p.2) (fun q =>
            G p.1.1 q.1.1 (q.2.map Prod.fst) p.1.2 q.1.2 (q.2.map Prod.snd)))) := by
    have hstep1 :
        natSum (pickOne nbrs) (fun p =>
          natSum (pickOne p.2) (fun q =>
            natSum (allBools q.2.length) (fun dX2 =>
              (if satisfies (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
                  (upd r x (ρ - 1)) (upd s x (σ - 1)) (false :: (dE ++ dX2)) then 1 else 0) +
              (if satisfies (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
                  (upd r x (ρ - 1)) (upd s x (σ - 1)) (true :: (dE ++ dX2)) then 1 else 0)))) =
        natSum (pickOne nbrs) (fun p =>
          natSum (allBools p.2.length) (fun dX1 =>
            natSum (pickOne (p.2.zip dX1)) (fun q =>
              G p.1 q.1.1 (q.2.map Prod.fst) false q.1.2 (q.2.map Prod.snd)) +
            natSum (pickOne (p.2.zip dX1)) (fun q =>
              G p.1 q.1.1 (q.2.map Prod.fst) true q.1.2 (q.2.map Prod.snd)))) := by
      apply natSum_congr; intro p _
      have hsplit :
          natSum (pickOne p.2) (fun q =>
            natSum (allBools q.2.length) (fun dX2 =>
              (if satisfies (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
                  (upd r x (ρ - 1)) (upd s x (σ - 1)) (false :: (dE ++ dX2)) then 1 else 0) +
              (if satisfies (((p.1, q.1) :: E_acc) ++ q.2.map (fun y => (x, y)))
                  (upd r x (ρ - 1)) (upd s x (σ - 1)) (true :: (dE ++ dX2)) then 1 else 0))) =
          natSum (pickOne p.2) (fun q =>
            natSum (allBools q.2.length) (fun dX2 =>
              G p.1 q.1 q.2 false false dX2 + G p.1 q.1 q.2 false true dX2)) +
          natSum (pickOne p.2) (fun q =>
            natSum (allBools q.2.length) (fun dX2 =>
              G p.1 q.1 q.2 true false dX2 + G p.1 q.1 q.2 true true dX2)) := by
        rw [← natSum_add]
        apply natSum_congr; intro q _
        rw [← natSum_add]
        apply natSum_congr; intro dX2 _
        exact hG_sum p.1 q.1 q.2 dX2
      rw [hsplit, pickOne_orient_sum p.2 (fun b r2 bb dX2 => G p.1 b r2 false bb dX2),
          pickOne_orient_sum p.2 (fun b r2 bb dX2 => G p.1 b r2 true bb dX2), ← natSum_add]
    rw [hstep1]
    have hstep2 := pickOne_orient_sum nbrs (fun a r1 ba dX1 =>
      natSum (pickOne (r1.zip dX1)) (fun q =>
        G a q.1.1 (q.2.map Prod.fst) ba q.1.2 (q.2.map Prod.snd)))
    rw [hstep2]
    apply natSum_congr; intro dirX hdirX
    apply natSum_congr; intro p hp
    have hzip_eq : (p.2.map Prod.fst).zip (p.2.map Prod.snd) = p.2 := by
      clear hstep1 hstep2 hinner hrhs_pull hG_sum hdirX hp
      induction p.2 with
      | nil => rfl
      | cons w ws ihw => simp [ihw]
    rw [hzip_eq]
  rw [hrhs_G, ← natSum_mul_left]
  apply natSum_congr
  intro dirX hdirX
  have hdl : dirX.length = nbrs.length := length_mem_allBools hdirX
  have hsat_eq : ∀ p ∈ pickOne (nbrs.zip dirX), ∀ q ∈ pickOne p.2,
      p.1.2 ≠ q.1.2 →
      satisfies (((p.1.1, q.1.1) :: E_acc) ++ (q.2.map Prod.fst).map (fun y => (x, y)))
        (upd r x (ρ - 1)) (upd s x (σ - 1)) (q.1.2 :: (dE ++ q.2.map Prod.snd)) =
      satisfies (E_acc ++ nbrs.map (fun y => (x, y))) r s (dE ++ dirX) := by
    intro p hp q hq hne
    have hpmem : p.1 ∈ nbrs.zip dirX := (mem_pickOne_subset hp).1
    have hqmem : q.1 ∈ nbrs.zip dirX := (mem_pickOne_subset hp).2 q.1 (mem_pickOne_subset hq).1
    have hp_ne_x : p.1.1 ≠ x := hnbrs p.1.1 (List.of_mem_zip hpmem).1
    have hq_ne_x : q.1.1 ≠ x := hnbrs q.1.1 (List.of_mem_zip hqmem).1
    have ⟨hEo, hEi⟩ := outDeg_avoid x E_acc dE havoid
    apply Bool.eq_iff_iff.mpr
    rw [satisfies_eq_true_iff, satisfies_eq_true_iff]
    have hdeg_z : ∀ z : Fin n,
        (outDeg ((q.2.map Prod.fst).map (fun y => (x, y))) (q.2.map Prod.snd) z +
          (if (if p.1.2 then p.1.1 else x) = z then 1 else 0) +
          (if (if q.1.2 then q.1.1 else x) = z then 1 else 0) =
          outDeg (nbrs.map (fun y => (x, y))) dirX z) ∧
        (inDeg ((q.2.map Prod.fst).map (fun y => (x, y))) (q.2.map Prod.snd) z +
          (if (if p.1.2 then x else p.1.1) = z then 1 else 0) +
          (if (if q.1.2 then x else q.1.1) = z then 1 else 0) =
          inDeg (nbrs.map (fun y => (x, y))) dirX z) := by
      intro z
      have ⟨ho1, hi1⟩ := pickOne_zip_deg x (nbrs.zip dirX) hp z
      have ⟨ho2, hi2⟩ := pickOne_zip_deg x p.2 hq z
      rw [zip_map_fst nbrs dirX hdl, zip_map_snd nbrs dirX hdl] at ho1 hi1
      constructor <;> omega
    have hcons_app : ∀ (e0 : Fin n × Fin n) (E1 E2 : List (Fin n × Fin n)) (b0 : Bool) (d1 d2 : List Bool),
        d1.length = E1.length →
        ∀ z,
          outDeg ((e0 :: E1) ++ E2) (b0 :: (d1 ++ d2)) z =
            (if (if b0 then e0.2 else e0.1) = z then 1 else 0) + outDeg E1 d1 z + outDeg E2 d2 z ∧
          inDeg ((e0 :: E1) ++ E2) (b0 :: (d1 ++ d2)) z =
            (if (if b0 then e0.1 else e0.2) = z then 1 else 0) + inDeg E1 d1 z + inDeg E2 d2 z := by
      intro e0 E1 E2 b0 d1 d2 hl1 z
      simp only [List.cons_append, outDeg, inDeg]
      rw [outDeg_append E1 E2 d1 d2 hl1 z, inDeg_append E1 E2 d1 d2 hl1 z]
      constructor <;> omega
    constructor <;> intro h z <;> have hz := h z <;>
      have ⟨ho_new, hi_new⟩ := hcons_app (p.1.1, q.1.1) E_acc ((q.2.map Prod.fst).map (fun y => (x, y))) q.1.2 dE (q.2.map Prod.snd) hdEl z <;>
      have ⟨ho_rel, hi_rel⟩ := hdeg_z z
    · rw [ho_new, hi_new] at hz
      rw [outDeg_append E_acc _ dE dirX hdEl z, inDeg_append E_acc _ dE dirX hdEl z]
      by_cases hzx : z = x
      · subst hzx
        simp only [upd, ↓reduceIte] at hz
        cases hbp : p.1.2 <;> cases hbq : q.1.2
        · rw [hbp, hbq] at hne; exact absurd rfl hne
        · simp only [hbp, hbq, Bool.false_eq_true, ↓reduceIte, hp_ne_x, hq_ne_x] at hz ho_rel hi_rel ⊢
          omega
        · simp only [hbp, hbq, Bool.false_eq_true, ↓reduceIte, hp_ne_x, hq_ne_x] at hz ho_rel hi_rel ⊢
          omega
        · rw [hbp, hbq] at hne; exact absurd rfl hne
      · simp only [upd, hzx, ↓reduceIte] at hz
        have hxz : ¬ (x = z) := fun h => hzx h.symm
        cases hbp : p.1.2 <;> cases hbq : q.1.2
        · rw [hbp, hbq] at hne; exact absurd rfl hne
        · simp only [hbp, hbq, Bool.false_eq_true, ↓reduceIte, hxz] at hz ho_rel hi_rel ⊢
          omega
        · simp only [hbp, hbq, Bool.false_eq_true, ↓reduceIte, hxz] at hz ho_rel hi_rel ⊢
          omega
        · rw [hbp, hbq] at hne; exact absurd rfl hne
    · rw [outDeg_append E_acc _ dE dirX hdEl z, inDeg_append E_acc _ dE dirX hdEl z] at hz
      rw [ho_new, hi_new]
      by_cases hzx : z = x
      · subst hzx
        simp only [upd, ↓reduceIte]
        cases hbp : p.1.2 <;> cases hbq : q.1.2
        · rw [hbp, hbq] at hne; exact absurd rfl hne
        · simp only [hbp, hbq, Bool.false_eq_true, ↓reduceIte, hp_ne_x, hq_ne_x] at hz ho_rel hi_rel ⊢
          omega
        · simp only [hbp, hbq, Bool.false_eq_true, ↓reduceIte, hp_ne_x, hq_ne_x] at hz ho_rel hi_rel ⊢
          omega
        · rw [hbp, hbq] at hne; exact absurd rfl hne
      · simp only [upd, hzx, ↓reduceIte]
        have hxz : ¬ (x = z) := fun h => hzx h.symm
        cases hbp : p.1.2 <;> cases hbq : q.1.2
        · rw [hbp, hbq] at hne; exact absurd rfl hne
        · simp only [hbp, hbq, Bool.false_eq_true, ↓reduceIte, hxz] at hz ho_rel hi_rel ⊢
          omega
        · simp only [hbp, hbq, Bool.false_eq_true, ↓reduceIte, hxz] at hz ho_rel hi_rel ⊢
          omega
        · rw [hbp, hbq] at hne; exact absurd rfl hne
  cases hsat : satisfies (E_acc ++ nbrs.map (fun y => (x, y))) r s (dE ++ dirX) with
  | false =>
    simp only [Bool.false_eq_true, ↓reduceIte, Nat.mul_zero]
    symm
    have h0 : natSum (pickOne (nbrs.zip dirX)) (fun p =>
        natSum (pickOne p.2) (fun q =>
          G p.1.1 q.1.1 (q.2.map Prod.fst) p.1.2 q.1.2 (q.2.map Prod.snd))) =
        natSum (pickOne (nbrs.zip dirX)) (fun _ => 0) := by
      apply natSum_congr; intro p hp
      have h0' : natSum (pickOne p.2) (fun q =>
          G p.1.1 q.1.1 (q.2.map Prod.fst) p.1.2 q.1.2 (q.2.map Prod.snd)) =
          natSum (pickOne p.2) (fun _ => 0) := by
        apply natSum_congr; intro q hq
        dsimp [G]
        by_cases hne : p.1.2 ≠ q.1.2
        · have h := hsat_eq p hp q hq hne
          simp only [List.cons_append, List.map_map, hsat] at h
          simp [hne, h]
        · simp [hne]
      rw [h0', natSum_const]; simp
    rw [h0, natSum_const]; simp
  | true =>
    simp only [↓reduceIte, Nat.mul_one]
    have hcount_rhs :
        natSum (pickOne (nbrs.zip dirX)) (fun p =>
          natSum (pickOne p.2) (fun q =>
            G p.1.1 q.1.1 (q.2.map Prod.fst) p.1.2 q.1.2 (q.2.map Prod.snd))) =
        natSum (pickOne (nbrs.zip dirX)) (fun p =>
          natSum (pickOne p.2) (fun q => if p.1.2 ≠ q.1.2 then 1 else 0)) := by
      apply natSum_congr; intro p hp
      apply natSum_congr; intro q hq
      dsimp [G]
      by_cases hne : p.1.2 ≠ q.1.2
      · have h := hsat_eq p hp q hq hne
        simp only [List.cons_append, List.map_map, hsat] at h
        simp [hne, h]
      · simp [hne]
    rw [hcount_rhs, count_opp_pairs]
    have ⟨hx1, hx2⟩ := (satisfies_eq_true_iff ..).mp hsat x
    have ⟨hEo, hEi⟩ := outDeg_avoid x E_acc dE havoid
    have ⟨hSo, hSi, _⟩ := outDeg_star x nbrs dirX hdl hnbrs
    rw [outDeg_append E_acc _ dE dirX hdEl x, hEo, Nat.zero_add, hSo] at hx1
    rw [inDeg_append E_acc _ dE dirX hdEl x, hEi, Nat.zero_add, hSi] at hx2
    have hsum_dir := countP_map_not_add dirX
    rw [zip_countP_not nbrs dirX hdl, zip_countP_id nbrs dirX hdl]
    have hρeq : (dirX.map (! ·)).countP id = ρ := by omega
    have hσeq : dirX.countP id = σ := by omega
    rw [hρeq, hσeq]

/-- Iterated `β`-pair contraction at a loopless vertex. -/
def contractPairs {n : Nat} : Nat → List (Fin n × Fin n) → List (Fin n) →
    List (List (Fin n × Fin n) × List (Fin n))
  | 0, E_acc, nbrs => [(E_acc, nbrs)]
  | β + 1, E_acc, nbrs =>
      (pickOne nbrs).flatMap (fun p =>
        (pickOne p.2).flatMap (fun q =>
          contractPairs β ((p.1, q.1) :: E_acc) q.2))

theorem mem_contractPairs_spec {n : Nat} (x : Fin n) (β : Nat)
    (E_acc : List (Fin n × Fin n)) (nbrs : List (Fin n))
    (havoid : ∀ e ∈ E_acc, e.1 ≠ x ∧ e.2 ≠ x)
    (hnbrs : ∀ y ∈ nbrs, y ≠ x)
    (h2β : 2 * β ≤ nbrs.length)
    {E' : List (Fin n × Fin n)} {rem : List (Fin n)}
    (hmem : (E', rem) ∈ contractPairs β E_acc nbrs) :
    E'.length = E_acc.length + β ∧
    rem.length = nbrs.length - 2 * β ∧
    (∀ e ∈ E', e.1 ≠ x ∧ e.2 ≠ x) ∧
    (∀ z : Fin n, z ≠ x →
      deg E' z + rem.countP (fun y => decide (y = z)) =
      deg E_acc z + nbrs.countP (fun y => decide (y = z))) := by
  induction β generalizing E_acc nbrs with
  | zero =>
    simp only [contractPairs, List.mem_singleton, Prod.mk.injEq] at hmem
    rcases hmem with ⟨rfl, rfl⟩
    exact ⟨by omega, by omega, havoid, fun _ _ => rfl⟩
  | succ β ih =>
    simp only [contractPairs, List.mem_flatMap] at hmem
    rcases hmem with ⟨p, hp, q, hq, hrec⟩
    have hp_sub := mem_pickOne_subset hp
    have hq_sub := mem_pickOne_subset hq
    have hp_len := mem_pickOne_length hp
    have hq_len := mem_pickOne_length hq
    have havoid' : ∀ e ∈ ((p.1, q.1) :: E_acc), e.1 ≠ x ∧ e.2 ≠ x := by
      intro e he
      rcases List.mem_cons.mp he with rfl | he'
      · exact ⟨hnbrs p.1 hp_sub.1, hnbrs q.1 (hp_sub.2 q.1 hq_sub.1)⟩
      · exact havoid e he'
    have hnbrs' : ∀ y ∈ q.2, y ≠ x := fun y hy => hnbrs y (hp_sub.2 y (hq_sub.2 y hy))
    have ⟨hl1, hl2, ha', hd'⟩ := ih ((p.1, q.1) :: E_acc) q.2 havoid' hnbrs' (by omega) hrec
    refine ⟨by simp at hl1; omega, by omega, ha', ?_⟩
    intro z hzx
    have hdz := hd' z hzx
    have hcp := mem_pickOne_count hp z
    have hcq := mem_pickOne_count hq z
    simp only [deg] at hdz
    omega

/-- Unified saturated-vertex decomposition: applies to BOTH `(a, b)` and `(r, s)`. -/
theorem saturated_vertex_decomp {n : Nat} (x : Fin n) (β : Nat)
    (E_acc : List (Fin n × Fin n)) (nbrs : List (Fin n))
    (r s : Fin n → Nat) {ρ σ : Nat}
    (havoid : ∀ e ∈ E_acc, e.1 ≠ x ∧ e.2 ≠ x)
    (hnbrs : ∀ y ∈ nbrs, y ≠ x)
    (hdeg : nbrs.length = ρ + σ)
    (hrx : r x = ρ) (hsx : s x = σ) (hβρ : β ≤ ρ) (hβσ : β ≤ σ) :
    2 ^ β * fall ρ β * fall σ β * orientCount (E_acc ++ nbrs.map (fun y => (x, y))) r s =
    natSum (contractPairs β E_acc nbrs) (fun pair =>
      natSum (masksOfWeight pair.2.length (ρ - β)) (fun mask =>
        orientCount pair.1 (adjOut x r pair.2 mask) (adjIn x s pair.2 mask))) := by
  induction β generalizing E_acc nbrs r s ρ σ with
  | zero =>
    simp only [Nat.pow_zero, fall, Nat.mul_one, Nat.one_mul, Nat.sub_zero,
      contractPairs, natSum_cons, natSum_nil, Nat.add_zero]
    exact decomp_base x E_acc nbrs r s havoid hnbrs hdeg hrx hsx
  | succ β ih =>
    have hstep := decomp_step x E_acc nbrs r s havoid hnbrs hdeg hrx hsx (by omega) (by omega)
    have hcoeff :
        2 ^ (β + 1) * fall ρ (β + 1) * fall σ (β + 1) =
        (2 ^ β * fall (ρ - 1) β * fall (σ - 1) β) * (2 * ρ * σ) := by
      simp only [Nat.pow_succ, fall]
      ac_rfl
    rw [hcoeff, Nat.mul_assoc, hstep, ← natSum_mul_left]
    simp only [contractPairs, natSum_flatMap]
    apply natSum_congr; intro p hp
    rw [← natSum_mul_left]
    apply natSum_congr; intro q hq
    have hp_sub := mem_pickOne_subset hp
    have hq_sub := mem_pickOne_subset hq
    have hp_len := mem_pickOne_length hp
    have hq_len := mem_pickOne_length hq
    have havoid' : ∀ e ∈ ((p.1, q.1) :: E_acc), e.1 ≠ x ∧ e.2 ≠ x := by
      intro e he
      rcases List.mem_cons.mp he with rfl | he'
      · exact ⟨hnbrs p.1 hp_sub.1, hnbrs q.1 (hp_sub.2 q.1 hq_sub.1)⟩
      · exact havoid e he'
    have hnbrs' : ∀ y ∈ q.2, y ≠ x := fun y hy => hnbrs y (hp_sub.2 y (hq_sub.2 y hy))
    have hrec := ih ((p.1, q.1) :: E_acc) q.2 (upd r x (ρ - 1)) (upd s x (σ - 1))
      (ρ := ρ - 1) (σ := σ - 1)
      havoid' hnbrs' (by omega) (by simp [upd]) (by simp [upd]) (by omega) (by omega)
    have hsub_eq : ρ - 1 - β = ρ - (β + 1) := by omega
    rw [hsub_eq] at hrec
    rw [hrec]
    apply natSum_congr; intro pair _
    apply natSum_congr; intro mask _
    have hadjO : adjOut x (upd r x (ρ - 1)) pair.2 mask = adjOut x r pair.2 mask := by
      funext z; dsimp [adjOut, upd]; by_cases hzx : z = x <;> simp [hzx]
    have hadjI : adjIn x (upd s x (σ - 1)) pair.2 mask = adjIn x s pair.2 mask := by
      funext z; dsimp [adjIn, upd]; by_cases hzx : z = x <;> simp [hzx]
    rw [hadjO, hadjI]

/-! ### 6. Kahn–Neiman (2012) Lemma 8 -/

/-- Potential function `φ(E, a, b) = |E| + ∑_{x : Fin n} (deg E x - a x - b x)`. -/
def phi {n : Nat} (E : List (Fin n × Fin n)) (a b : Fin n → Nat) : Nat :=
  E.length + natSum (allFins n) (fun x => deg E x - a x - b x)

/-- Splitting identity for unsaturated vertex `x`:
    `N(a, b) = N(a, b + e_x) + N(a[x := d_x - b_x], b)`. -/
theorem orientCount_split_in {n : Nat} (E : List (Fin n × Fin n)) (a b : Fin n → Nat)
    (x : Fin n) (hunsat : a x + b x < deg E x) :
    orientCount E a b =
    orientCount E a (upd b x (b x + 1)) +
    orientCount E (upd a x (deg E x - b x)) b := by
  rw [orientCount_eq_natSum, orientCount_eq_natSum, orientCount_eq_natSum, ← natSum_add]
  apply natSum_congr; intro dir hdir
  have hsum := outDeg_add_inDeg E dir (length_mem_allBools hdir) x
  by_cases h1 : satisfies E a b dir = true
  · have hall := (satisfies_eq_true_iff E a b dir).mp h1
    have ⟨hox, hix⟩ := hall x
    by_cases hgt : b x + 1 ≤ inDeg E dir x
    · have hs1 : satisfies E a (upd b x (b x + 1)) dir = true := by
        rw [satisfies_eq_true_iff]; intro z
        by_cases hzx : z = x
        · subst hzx; simp [upd]; exact ⟨hox, hgt⟩
        · simp [upd, hzx]; exact hall z
      have hs2 : satisfies E (upd a x (deg E x - b x)) b dir = false := by
        cases h2 : satisfies E (upd a x (deg E x - b x)) b dir with
        | false => rfl
        | true =>
          have ⟨hox', _⟩ := (satisfies_eq_true_iff ..).mp h2 x
          simp [upd] at hox'; omega
      simp [h1, hs1, hs2]
    · have hs1 : satisfies E a (upd b x (b x + 1)) dir = false := by
        cases h2 : satisfies E a (upd b x (b x + 1)) dir with
        | false => rfl
        | true =>
          have ⟨_, hix'⟩ := (satisfies_eq_true_iff ..).mp h2 x
          simp [upd] at hix'; omega
      have hs2 : satisfies E (upd a x (deg E x - b x)) b dir = true := by
        rw [satisfies_eq_true_iff]; intro z
        by_cases hzx : z = x
        · subst hzx; simp [upd]; omega
        · simp [upd, hzx]; exact hall z
      simp [h1, hs1, hs2]
  · have h1f : satisfies E a b dir = false := by
      cases hs : satisfies E a b dir with | false => rfl | true => exact absurd hs h1
    have hs1 : satisfies E a (upd b x (b x + 1)) dir = false := by
      cases h2 : satisfies E a (upd b x (b x + 1)) dir with
      | false => rfl
      | true =>
        have h2all := (satisfies_eq_true_iff ..).mp h2
        have htrue : satisfies E a b dir = true := by
          rw [satisfies_eq_true_iff]; intro z; have hz := h2all z
          by_cases hzx : z = x
          · subst hzx; simp [upd] at hz; omega
          · simp [upd, hzx] at hz; exact hz
        exact absurd htrue h1
    have hs2 : satisfies E (upd a x (deg E x - b x)) b dir = false := by
      cases h2 : satisfies E (upd a x (deg E x - b x)) b dir with
      | false => rfl
      | true =>
        have h2all := (satisfies_eq_true_iff ..).mp h2
        have htrue : satisfies E a b dir = true := by
          rw [satisfies_eq_true_iff]; intro z; have hz := h2all z
          by_cases hzx : z = x
          · subst hzx; simp [upd] at hz; omega
          · simp [upd, hzx] at hz; exact hz
        exact absurd htrue h1
    simp [h1f, hs1, hs2]

/-- Symmetric splitting identity for unsaturated vertex `x`:
    `N(r, s) = N(r + e_x, s) + N(r, s[x := d_x - r_x])`. -/
theorem orientCount_split_out {n : Nat} (E : List (Fin n × Fin n)) (r s : Fin n → Nat)
    (x : Fin n) (hunsat : r x + s x < deg E x) :
    orientCount E r s =
    orientCount E (upd r x (r x + 1)) s +
    orientCount E r (upd s x (deg E x - r x)) := by
  rw [orientCount_eq_natSum, orientCount_eq_natSum, orientCount_eq_natSum, ← natSum_add]
  apply natSum_congr; intro dir hdir
  have hsum := outDeg_add_inDeg E dir (length_mem_allBools hdir) x
  by_cases h1 : satisfies E r s dir = true
  · have hall := (satisfies_eq_true_iff E r s dir).mp h1
    have ⟨hox, hix⟩ := hall x
    by_cases hgt : r x + 1 ≤ outDeg E dir x
    · have hs1 : satisfies E (upd r x (r x + 1)) s dir = true := by
        rw [satisfies_eq_true_iff]; intro z
        by_cases hzx : z = x
        · subst hzx; simp [upd]; exact ⟨hgt, hix⟩
        · simp [upd, hzx]; exact hall z
      have hs2 : satisfies E r (upd s x (deg E x - r x)) dir = false := by
        cases h2 : satisfies E r (upd s x (deg E x - r x)) dir with
        | false => rfl
        | true =>
          have ⟨_, hix'⟩ := (satisfies_eq_true_iff ..).mp h2 x
          simp [upd] at hix'; omega
      simp [h1, hs1, hs2]
    · have hs1 : satisfies E (upd r x (r x + 1)) s dir = false := by
        cases h2 : satisfies E (upd r x (r x + 1)) s dir with
        | false => rfl
        | true =>
          have ⟨hox', _⟩ := (satisfies_eq_true_iff ..).mp h2 x
          simp [upd] at hox'; omega
      have hs2 : satisfies E r (upd s x (deg E x - r x)) dir = true := by
        rw [satisfies_eq_true_iff]; intro z
        by_cases hzx : z = x
        · subst hzx; simp [upd]; omega
        · simp [upd, hzx]; exact hall z
      simp [h1, hs1, hs2]
  · have h1f : satisfies E r s dir = false := by
      cases hs : satisfies E r s dir with | false => rfl | true => exact absurd hs h1
    have hs1 : satisfies E (upd r x (r x + 1)) s dir = false := by
      cases h2 : satisfies E (upd r x (r x + 1)) s dir with
      | false => rfl
      | true =>
        have h2all := (satisfies_eq_true_iff ..).mp h2
        have htrue : satisfies E r s dir = true := by
          rw [satisfies_eq_true_iff]; intro z; have hz := h2all z
          by_cases hzx : z = x
          · subst hzx; simp [upd] at hz; omega
          · simp [upd, hzx] at hz; exact hz
        exact absurd htrue h1
    have hs2 : satisfies E r (upd s x (deg E x - r x)) dir = false := by
      cases h2 : satisfies E r (upd s x (deg E x - r x)) dir with
      | false => rfl
      | true =>
        have h2all := (satisfies_eq_true_iff ..).mp h2
        have htrue : satisfies E r s dir = true := by
          rw [satisfies_eq_true_iff]; intro z; have hz := h2all z
          by_cases hzx : z = x
          · subst hzx; simp [upd] at hz; omega
          · simp [upd, hzx] at hz; exact hz
        exact absurd htrue h1
    simp [h1f, hs1, hs2]

/-- Strictly decreasing a single term in a `natSum` strictly decreases the sum. -/
theorem natSum_lt_of_le_and_lt {α : Type} {xs : List α} {f g : α → Nat}
    (hle : ∀ a ∈ xs, f a ≤ g a) {x : α} (hx : x ∈ xs) (hlt : f x < g x) :
    natSum xs f < natSum xs g := by
  induction xs with
  | nil => cases hx
  | cons a xs ih =>
    simp only [natSum_cons]
    rcases List.mem_cons.mp hx with rfl | hx'
    · have htail := natSum_le_natSum (fun y hy => hle y (List.mem_cons_of_mem _ hy))
      omega
    · have hhead := hle a (List.mem_cons_self ..)
      have htail := ih (fun y hy => hle y (List.mem_cons_of_mem _ hy)) hx'
      omega

/-- Core induction for Kahn–Neiman Lemma 8 (by strong induction on `k ≥ phi E a b`). -/
theorem kahn_neiman_lemma8_aux {n : Nat} :
    ∀ (k : Nat) (E : List (Fin n × Fin n)) (a b r s : Fin n → Nat),
      phi E a b ≤ k →
      (∀ x, b x ≤ a x) →
      (∀ x, r x ≤ a x) →
      (∀ x, s x ≤ a x) →
      (∀ x, r x + s x ≤ a x + b x) →
      orientCount E a b ≤ orientCount E r s := by
  intro k
  induction k with
  | zero =>
    intro E a b r s hphi _ har has hsum
    have hE0 : E = [] := by
      dsimp [phi] at hphi
      cases E with | nil => rfl | cons _ _ => simp at hphi
    subst hE0
    by_cases hinf : ∃ x : Fin n, 0 < a x + b x
    · obtain ⟨x, hx⟩ := hinf
      rw [orientCount_eq_zero_of_infeasible [] a b (x := x) (by simp [deg]; omega)]
      exact Nat.zero_le _
    · have hall0 : ∀ x, a x = 0 ∧ b x = 0 ∧ r x = 0 ∧ s x = 0 := by
        intro x
        have hnot : ¬ (0 < a x + b x) := fun h => hinf ⟨x, h⟩
        have h1 := har x; have h2 := has x; have h3 := hsum x
        omega
      have ha : a = r := funext (fun x => by have := hall0 x; omega)
      have hb : b = s := funext (fun x => by have := hall0 x; omega)
      rw [ha, hb]
      exact Nat.le_refl _
  | succ k ih =>
    intro E a b r s hphi hba_all har has hsum
    -- Step 1: If any vertex is infeasible (`deg E x < a x + b x`), LHS = 0.
    by_cases hinf : ∃ x : Fin n, deg E x < a x + b x
    · obtain ⟨x, hx⟩ := hinf
      rw [orientCount_eq_zero_of_infeasible E a b hx]
      exact Nat.zero_le _
    have hfeas : ∀ x : Fin n, a x + b x ≤ deg E x := fun x =>
      Nat.le_of_not_lt (fun h => hinf ⟨x, h⟩)
    -- Step 2: Reduce to `r x + s x = a x + b x` by increasing `r` and `s` up to `a` (using monotonicity).
    have hstep2 : ∀ (r' s' : Fin n → Nat),
        (∀ x, r' x ≤ a x) → (∀ x, s' x ≤ a x) → (∀ x, r' x + s' x = a x + b x) →
        orientCount E a b ≤ orientCount E r' s' := by
      intro r' s' hr1_a hs1_a hsum1
      -- Step 3: Check if there is an active saturated vertex (`0 < deg E x ∧ a x + b x = deg E x`).
      by_cases hsat : ∃ x : Fin n, 0 < deg E x ∧ a x + b x = deg E x
      · obtain ⟨x, hdx_pos, hdx_eq⟩ := hsat
        -- Subcase 3a: `E` has a loop `(x, x)` at `x`.
        by_cases hloop : (x, x) ∈ E
        · obtain ⟨E1, E2, rfl⟩ := List.append_of_mem hloop
          rw [orientCount_cons_middle E1 (x, x) E2 a b,
              orientCount_cons_middle E1 (x, x) E2 r' s',
              orientCount_loop_cons x (E1 ++ E2) a b,
              orientCount_loop_cons x (E1 ++ E2) r' s']
          apply Nat.mul_le_mul_left 2
          apply ih (E1 ++ E2) (upd a x (a x - 1)) (upd b x (b x - 1))
            (upd r' x (r' x - 1)) (upd s' x (s' x - 1))
          · have hdeg_rel : ∀ z : Fin n,
                deg (E1 ++ (x, x) :: E2) z = (if x = z then 2 else 0) + deg (E1 ++ E2) z := by
              intro z
              rw [deg_append, deg_append, deg]
              by_cases hxz : x = z <;> simp [hxz] <;> omega
            have hlen_lt : (E1 ++ E2).length + 1 = (E1 ++ (x, x) :: E2).length := by simp; omega
            have hsum_le : natSum (allFins n) (fun z => deg (E1 ++ E2) z - upd a x (a x - 1) z - upd b x (b x - 1) z) ≤
                natSum (allFins n) (fun z => deg (E1 ++ (x, x) :: E2) z - a z - b z) := by
              apply natSum_le_natSum; intro z _
              have hdz := hdeg_rel z
              by_cases hzx : z = x
              · subst hzx
                simp only [upd, ↓reduceIte] at hdz ⊢
                omega
              · have hxz : ¬ (x = z) := fun h => hzx h.symm
                simp only [upd, hzx, hxz, ↓reduceIte, Nat.zero_add] at hdz ⊢
                omega
            dsimp [phi] at hphi ⊢; omega
          · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
            · have := hba_all x; omega
            · exact hba_all z
          · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
            · have := hr1_a x; omega
            · exact hr1_a z
          · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
            · have := hs1_a x; omega
            · exact hs1_a z
          · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
            · have := hr1_a x; have := hs1_a x; have := hsum1 x; omega
            · have := hsum1 z; omega
        · -- Subcase 3b: `x` is loopless and active saturated!
          have hloopless : ∀ e ∈ E, ¬ (e.1 = x ∧ e.2 = x) := by
            intro e he ⟨h1, h2⟩
            rcases e with ⟨u, v⟩
            dsimp at h1 h2; subst h1; subst h2
            exact hloop he
          have hspec := splitAtVertex_spec x E hloopless
          cases hsp : splitAtVertex x E with
          | mk E_rest nbrs =>
            rw [hsp] at hspec
            rcases hspec with ⟨havoid, hnbrs, hlen_sp, hdeg_sp, horient_sp⟩
            let α := a x
            let β := b x
            let ρ := r' x
            let σ := s' x
            have hα_ge_ρ : ρ ≤ α := hr1_a x
            have hα_ge_σ : σ ≤ α := hs1_a x
            have hαβ_eq : α + β = ρ + σ := (hsum1 x).symm
            have hβ_le_ρ : β ≤ ρ := by omega
            have hβ_le_σ : β ≤ σ := by omega
            have hβ_le_α : β ≤ α := by omega
            have hdeg_nbrs : nbrs.length = α + β := by
              have hdx := hdeg_sp x
              have hdeg_star : ∀ (ys : List (Fin n)), (∀ y ∈ ys, y ≠ x) →
                  deg (ys.map (fun y => (x, y))) x = ys.length := by
                intro ys hys; induction ys with
                | nil => rfl
                | cons y ys ihys =>
                  have hyx : y ≠ x := hys y (List.mem_cons_self ..)
                  have htail := ihys (fun y' hy' => hys y' (List.mem_cons_of_mem _ hy'))
                  simp [deg, hyx, htail]; omega
              have hdeg_av : deg E_rest x = 0 := by
                clear hdeg_star hdx hlen_sp hdeg_sp horient_sp hsp
                induction E_rest with
                | nil => rfl
                | cons e es ihes =>
                  rcases e with ⟨u, v⟩
                  have ⟨hu, hv⟩ := havoid (u, v) (List.mem_cons_self ..)
                  have htail := ihes (fun e' he' => havoid e' (List.mem_cons_of_mem _ he'))
                  simp [deg, hu, hv, htail]
              rw [deg_append, hdeg_av, Nat.zero_add, hdeg_star nbrs hnbrs] at hdx
              omega
            have hα_pos : 1 ≤ α := by omega
            have hdec_ab := saturated_vertex_decomp x β E_rest nbrs a b havoid hnbrs
              hdeg_nbrs rfl rfl hβ_le_α (Nat.le_refl β)
            have hdec_rs := saturated_vertex_decomp x β E_rest nbrs r' s' havoid hnbrs
              (by omega : nbrs.length = ρ + σ) rfl rfl hβ_le_ρ hβ_le_σ
            rw [← horient_sp a b] at hdec_ab
            rw [← horient_sp r' s'] at hdec_rs
            have hterm_le :
                binom (α - β) (ρ - β) *
                  natSum (contractPairs β E_rest nbrs) (fun pair =>
                    natSum (masksOfWeight pair.2.length (α - β)) (fun mask =>
                      orientCount pair.1 (adjOut x a pair.2 mask) (adjIn x b pair.2 mask))) ≤
                natSum (contractPairs β E_rest nbrs) (fun pair =>
                  natSum (masksOfWeight pair.2.length (ρ - β)) (fun mask =>
                    orientCount pair.1 (adjOut x r' pair.2 mask) (adjIn x s' pair.2 mask))) := by
              rw [← natSum_mul_left]
              apply natSum_le_natSum
              intro pair hpair
              rcases pair with ⟨E', rem⟩
              have ⟨hE'len, hremlen, hE'av, hE'deg⟩ :=
                mem_contractPairs_spec x β E_rest nbrs havoid hnbrs (by omega) hpair
              have hrem_eq : rem.length = α - β := by omega
              rw [← hrem_eq, masksOfWeight_self rem.length, natSum_cons, natSum_nil, Nat.add_zero]
              have hlen_masks : (masksOfWeight rem.length (ρ - β)).length = binom rem.length (ρ - β) :=
                length_masksOfWeight rem.length (ρ - β)
              rw [← hlen_masks, ← natSum_const (masksOfWeight rem.length (ρ - β))]
              apply natSum_le_natSum
              intro mask hmask
              have hml : mask.length = rem.length := by
                have hlen_m : ∀ (m j : Nat) (bs : List Bool), bs ∈ masksOfWeight m j → bs.length = m := by
                  intro m; induction m with
                  | zero =>
                    intro j bs hbs; cases j with
                    | zero => simp [masksOfWeight] at hbs; subst hbs; rfl
                    | succ _ => simp [masksOfWeight] at hbs
                  | succ m ihm =>
                    intro j bs hbs; cases j with
                    | zero =>
                      simp only [masksOfWeight, List.mem_map] at hbs
                      rcases hbs with ⟨bs', hbs', rfl⟩; simp [ihm 0 bs' hbs']
                    | succ j =>
                      simp only [masksOfWeight, List.mem_append, List.mem_map] at hbs
                      rcases hbs with ⟨bs', hbs', rfl⟩ | ⟨bs', hbs', rfl⟩
                      · simp [ihm j bs' hbs']
                      · simp [ihm (j + 1) bs' hbs']
                exact hlen_m rem.length (ρ - β) mask hmask
              apply ih E'
                (adjOut x a rem (List.replicate rem.length true))
                (adjIn x b rem (List.replicate rem.length true))
                (adjOut x r' rem mask)
                (adjIn x s' rem mask)
              · have hE'_lt : E'.length < E.length := by omega
                have hdeg_z_E : ∀ z : Fin n, z ≠ x →
                    deg E z = deg E_rest z + nbrs.countP (fun y => decide (y = z)) := by
                  intro z hzx
                  rw [← hdeg_sp z, deg_append]
                  congr 1
                  have hxz : x ≠ z := fun h => hzx h.symm
                  have hstar : ∀ (ys : List (Fin n)),
                      deg (ys.map (fun y => (x, y))) z = ys.countP (fun y => decide (y = z)) := by
                    intro ys; induction ys with
                    | nil => rfl
                    | cons y ys ihys =>
                      simp only [List.map_cons, deg, List.countP_cons, hxz, ↓reduceIte, Nat.zero_add, ihys]
                      by_cases hyz : y = z <;> simp [hyz] <;> omega
                  exact hstar nbrs
                have hdeg_x_E' : deg E' x = 0 := by
                  have hav : ∀ (es : List (Fin n × Fin n)),
                      (∀ e ∈ es, e.1 ≠ x ∧ e.2 ≠ x) → deg es x = 0 := by
                    intro es; induction es with
                    | nil => intro _; rfl
                    | cons e es ihes =>
                      intro h
                      rcases e with ⟨u, v⟩
                      have ⟨hu, hv⟩ := h (u, v) (List.mem_cons_self ..)
                      have htail := ihes (fun e' he' => h e' (List.mem_cons_of_mem _ he'))
                      simp [deg, hu, hv, htail]
                  exact hav E' hE'av
                have hsum_le :
                    natSum (allFins n) (fun z =>
                      deg E' z - adjOut x a rem (List.replicate rem.length true) z -
                      adjIn x b rem (List.replicate rem.length true) z) ≤
                    natSum (allFins n) (fun z => deg E z - a z - b z) := by
                  apply natSum_le_natSum; intro z _
                  by_cases hzx : z = x
                  · subst hzx
                    simp only [hdeg_x_E', adjOut, adjIn, ↓reduceIte]; omega
                  · have ⟨hmT, hmF⟩ := maskCount_replicate_true rem z
                    have hdz1 := hE'deg z hzx
                    have hdz2 := hdeg_z_E z hzx
                    have hfz := hfeas z
                    simp only [adjOut, adjIn, hzx, ↓reduceIte, hmT, hmF, Nat.sub_zero]
                    omega
                dsimp [phi] at hphi ⊢; omega
              · intro z
                by_cases hzx : z = x
                · subst hzx; simp [adjOut, adjIn]
                · have ⟨_, hmF⟩ := maskCount_replicate_true rem z
                  have := hba_all z
                  simp only [adjOut, adjIn, hzx, ↓reduceIte, hmF, Nat.sub_zero]; omega
              · intro z
                by_cases hzx : z = x
                · subst hzx; simp [adjOut]
                · have ⟨_, hmF⟩ := maskCount_replicate_true rem z
                  have := hr1_a z
                  simp only [adjOut, hzx, ↓reduceIte, hmF, Nat.sub_zero]; omega
              · intro z
                by_cases hzx : z = x
                · subst hzx; simp [adjOut, adjIn]
                · have ⟨_, hmF⟩ := maskCount_replicate_true rem z
                  have := hs1_a z
                  simp only [adjOut, adjIn, hzx, ↓reduceIte, hmF, Nat.sub_zero]; omega
              · intro z
                by_cases hzx : z = x
                · subst hzx; simp [adjOut, adjIn]
                · have ⟨hmT, hmF⟩ := maskCount_replicate_true rem z
                  have hma := maskCount_add rem mask hml z
                  have := hr1_a z; have := hs1_a z; have := hsum1 z
                  simp only [adjOut, adjIn, hzx, ↓reduceIte, hmT, hmF, Nat.sub_zero]; omega
            rw [← hdec_ab, ← hdec_rs] at hterm_le
            have hmul := Nat.mul_le_mul_left (fact (ρ - β) * fact (σ - β)) hterm_le
            have hlhs_simp :
                fact (ρ - β) * fact (σ - β) *
                  (binom (α - β) (ρ - β) * (2 ^ β * fall α β * fall β β * orientCount E a b)) =
                2 ^ β * (fact α * fact β) * orientCount E a b := by
              have hbin := binom_mul_fact (n := α - β) (k := ρ - β) (by omega)
              have hsub : α - β - (ρ - β) = σ - β := by omega
              rw [hsub] at hbin
              have hfa := fall_mul_fact (n := α) (k := β) hβ_le_α
              have hfb := fall_self β
              calc fact (ρ - β) * fact (σ - β) *
                    (binom (α - β) (ρ - β) * (2 ^ β * fall α β * fall β β * orientCount E a b))
                  = 2 ^ β * ((binom (α - β) (ρ - β) * fact (ρ - β) * fact (σ - β)) *
                      fall α β) * fall β β * orientCount E a b := by ac_rfl
                _ = 2 ^ β * (fact (α - β) * fall α β) * fact β * orientCount E a b := by
                    rw [hbin, hfb]
                _ = 2 ^ β * (fall α β * fact (α - β)) * fact β * orientCount E a b := by
                    rw [Nat.mul_comm (fact (α - β)) (fall α β)]
                _ = 2 ^ β * (fact α * fact β) * orientCount E a b := by
                    rw [hfa]; ac_rfl
            have hrhs_simp :
                fact (ρ - β) * fact (σ - β) *
                  (2 ^ β * fall ρ β * fall σ β * orientCount E r' s') =
                2 ^ β * (fact ρ * fact σ) * orientCount E r' s' := by
              have hfr := fall_mul_fact (n := ρ) (k := β) hβ_le_ρ
              have hfs := fall_mul_fact (n := σ) (k := β) hβ_le_σ
              calc fact (ρ - β) * fact (σ - β) *
                    (2 ^ β * fall ρ β * fall σ β * orientCount E r' s')
                  = 2 ^ β * ((fall ρ β * fact (ρ - β)) * (fall σ β * fact (σ - β))) * orientCount E r' s' := by ac_rfl
                _ = 2 ^ β * (fact ρ * fact σ) * orientCount E r' s' := by
                    rw [hfr, hfs]
            rw [hlhs_simp, hrhs_simp] at hmul
            have hfact_le : fact ρ * fact σ ≤ fact α * fact β :=
              fact_mul_le_of_majorized hα_ge_ρ hα_ge_σ hαβ_eq
            have hchain :
                2 ^ β * (fact ρ * fact σ) * orientCount E a b ≤
                2 ^ β * (fact ρ * fact σ) * orientCount E r' s' :=
              Nat.le_trans
                (Nat.mul_le_mul_right _ (Nat.mul_le_mul_left (2 ^ β) hfact_le))
                hmul
            have hpos : 0 < 2 ^ β * (fact ρ * fact σ) :=
              Nat.mul_pos (Nat.pow_pos (by decide : 0 < 2))
                (Nat.mul_pos (fact_pos ρ) (fact_pos σ))
            exact Nat.le_of_mul_le_mul_left hchain hpos
      · -- Step 4: No active saturated vertex!
        by_cases hgt : ∃ x : Fin n, b x < a x
        · obtain ⟨x, hba⟩ := hgt
          have hdx_pos : 0 < deg E x := by have := hfeas x; omega
          have hunsat_ab : a x + b x < deg E x := by
            have hf := hfeas x
            have hne : a x + b x ≠ deg E x := fun heq => hsat ⟨x, hdx_pos, heq⟩
            omega
          have hunsat_rs : r' x + s' x < deg E x := by have := hsum1 x; omega
          rw [orientCount_split_in E a b x hunsat_ab]
          have hphi_dec : ∀ (a' b' : Fin n → Nat),
              (∀ z, z ≠ x → a' z = a z ∧ b' z = b z) →
              a x + b x < a' x + b' x →
              phi E a' b' ≤ k := by
            intro a' b' heq hinc
            have hlt : natSum (allFins n) (fun z => deg E z - a' z - b' z) <
                natSum (allFins n) (fun z => deg E z - a z - b z) := by
              apply natSum_lt_of_le_and_lt _ (mem_allFins x) (by omega)
              intro z _
              by_cases hzx : z = x
              · subst hzx; omega
              · have ⟨h1, h2⟩ := heq z hzx; rw [h1, h2]; exact Nat.le_refl _
            dsimp [phi] at hphi ⊢; omega
          by_cases has_gt : s' x < a x
          · rw [orientCount_split_in E r' s' x hunsat_rs]
            apply Nat.add_le_add
            · apply ih E a (upd b x (b x + 1)) r' (upd s' x (s' x + 1))
              · exact hphi_dec a (upd b x (b x + 1))
                  (fun z hzx => ⟨rfl, by simp [upd, hzx]⟩) (by simp [upd])
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · omega
                · exact hba_all z
              · exact hr1_a
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · omega
                · exact hs1_a z
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · have := hsum1 x; omega
                · have := hsum1 z; omega
            · apply ih E (upd a x (deg E x - b x)) b (upd r' x (deg E x - s' x)) s'
              · exact hphi_dec (upd a x (deg E x - b x)) b
                  (fun z hzx => ⟨by simp [upd, hzx], rfl⟩) (by simp [upd]; omega)
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · omega
                · exact hba_all z
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · have := hr1_a x; have := hsum1 x; omega
                · exact hr1_a z
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · omega
                · exact hs1_a z
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · omega
                · have := hsum1 z; omega
          · have har_gt : r' x < a x := by have := hsum1 x; omega
            rw [orientCount_split_out E r' s' x hunsat_rs]
            apply Nat.add_le_add
            · apply ih E a (upd b x (b x + 1)) (upd r' x (r' x + 1)) s'
              · exact hphi_dec a (upd b x (b x + 1))
                  (fun z hzx => ⟨rfl, by simp [upd, hzx]⟩) (by simp [upd])
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · omega
                · exact hba_all z
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · omega
                · exact hr1_a z
              · exact hs1_a
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · have := hsum1 x; omega
                · have := hsum1 z; omega
            · apply ih E (upd a x (deg E x - b x)) b r' (upd s' x (deg E x - r' x))
              · exact hphi_dec (upd a x (deg E x - b x)) b
                  (fun z hzx => ⟨by simp [upd, hzx], rfl⟩) (by simp [upd]; omega)
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · omega
                · exact hba_all z
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · have := hr1_a x; omega
                · exact hr1_a z
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · have := hs1_a x; have := hsum1 x; omega
                · exact hs1_a z
              · intro z; by_cases hzx : z = x <;> simp [upd, hzx]
                · omega
                · have := hsum1 z; omega
        · have ha : a = r' := funext (fun x => by
            have hnot : ¬ (b x < a x) := fun h => hgt ⟨x, h⟩
            have := hr1_a x; have := hs1_a x; have := hsum1 x; omega)
          have hb : b = s' := funext (fun x => by
            have hnot : ¬ (b x < a x) := fun h => hgt ⟨x, h⟩
            have := hr1_a x; have := hs1_a x; have := hsum1 x; omega)
          rw [ha, hb]
          exact Nat.le_refl _
    -- Apply `hstep2` to `(r1, s1)` raised from `(r, s)` up to `a` (valid since `b ≤ a`)!
    let r1 : Fin n → Nat := fun x => min (a x) (r x + (a x + b x - (r x + s x)))
    let s1 : Fin n → Nat := fun x => a x + b x - r1 x
    have hr_le : ∀ x, r x ≤ r1 x := by
      intro x; dsimp [r1]; have := har x; have := hsum x; omega
    have hs_le : ∀ x, s x ≤ s1 x := by
      intro x; dsimp [s1, r1]; have := har x; have := has x; have := hsum x; omega
    have hr1_a : ∀ x, r1 x ≤ a x := by intro x; dsimp [r1]; omega
    have hs1_a : ∀ x, s1 x ≤ a x := by
      intro x; dsimp [s1, r1]; have := hba_all x; have := har x; have := has x; have := hsum x; omega
    have hsum1 : ∀ x, r1 x + s1 x = a x + b x := by
      intro x; dsimp [s1, r1]; have := har x; have := has x; have := hsum x; omega
    exact Nat.le_trans (hstep2 r1 s1 hr1_a hs1_a hsum1) (orientCount_anti E hr_le hs_le)

/-- **Kahn–Neiman (2012) Lemma 8.**
    For any finite multigraph `E` on `Fin n` and degree lower bounds `a, b, r, s : Fin n → Nat`
    satisfying `a ≥ r`, `a ≥ s`, and `a + b ≥ r + s` pointwise,
        `orientCount E a b ≤ orientCount E r s`. -/
theorem kahn_neiman_lemma8 {n : Nat} (E : List (Fin n × Fin n)) (a b r s : Fin n → Nat)
    (har : ∀ x, r x ≤ a x) (has : ∀ x, s x ≤ a x) (hsum : ∀ x, r x + s x ≤ a x + b x) :
    orientCount E a b ≤ orientCount E r s := by
  let b0 : Fin n → Nat := fun x => min (b x) (a x)
  have hb0_le_b : ∀ x, b0 x ≤ b x := fun x => by dsimp [b0]; omega
  have hb0_le_a : ∀ x, b0 x ≤ a x := fun x => by dsimp [b0]; omega
  have hsum0 : ∀ x, r x + s x ≤ a x + b0 x := fun x => by
    dsimp [b0]; have := har x; have := has x; have := hsum x; omega
  exact Nat.le_trans
    (orientCount_anti E (fun _ => Nat.le_refl _) hb0_le_b)
    (kahn_neiman_lemma8_aux (phi E a b0) E a b0 r s (Nat.le_refl _) hb0_le_a har has hsum0)

end Orientation

end IntervalUrnCNA

