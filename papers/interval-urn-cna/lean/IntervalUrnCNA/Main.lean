/-
# Conditional Negative Association for Generalized Interval and Log-Concave Tilted Urn Models

Main formalization tying together:
- `IntervalUrnCNA.LogConcave` (`LogConcaveInterval`, falling-factorial slot likelihoods,
  symmetric-unimodal decomposition, ordered 2×2 minor reductions, same-urn ULC NC),
- `IntervalUrnCNA.LorentzianTilt` (Hessian diagonal tilting & geometric-tail limit),
- `IntervalUrnCNA.FederMihail` (Borcea–Brändén–Liggett 2009 Theorem 4.8), and
- `IntervalUrnCNA.OrientationLemma` (Kahn–Neiman 2012 Lemma 8).

## Main Theorems
1. `distinct_urns_2x2_minor` & `tilted_distinct_urns_2x2_minor` (**zero external hypotheses**):
   Ordered 2×2 minor (TP₂ / reverse-RR₂) inequality for any two distinct urns under arbitrary
   independent ball weights and arbitrary `LogConcaveInterval` tilts.
2. `distinct_urns_cov_nonpos` & `exact_count_regression_antitone` (**zero external hypotheses**):
   Negative covariance between increasing functions of distinct urn counts, and antitonicity of
   `E[g(S_v) | S_u = k]` in `k` (generalizing Kahn–Neiman 2012 & Chan 2025/2026 to all log-concave
   interval tilts).
3. `tilted_urn_slot_cna` & `tilted_urn_cna` (explicit hypothesis `BrandenHuhULCHyp`, justified by
   `LorentzianTilt.lean` + Brändén–Huh 2020 Theorems 2.10 & 2.25):
   Full Conditional Negative Association (CNA) for the exchangeable `m`-slot lift and for urn
   counts under arbitrary `LogConcaveInterval` tilts.
4. `interval_urn_cna` (**resolves Chan 2025/2026 Question 7.1 & Kahn–Neiman 2012 §5**):
   Generalized competing urns conditioned on arbitrary independent intervals `S_u ∈ [a_u, b_u]`
   are conditionally negatively associated.
5. `threshold_urn_cna` (**recovers Chan 2025/2026 Theorem 1.3**):
   Lower- and upper-threshold competing urns are conditionally negatively associated.
-/

import IntervalUrnCNA.LogConcave
import IntervalUrnCNA.LorentzianTilt
import IntervalUrnCNA.FederMihail
import IntervalUrnCNA.OrientationLemma

namespace IntervalUrnCNA

set_option linter.unusedSectionVars false

section Main

open Classical
open Orientation

variable {R : Type} [Lean.Grind.Field R] [LE R] [LT R]
  [Std.IsLinearOrder R] [Std.LawfulOrderLT R] [Lean.Grind.OrderedRing R]

/-! ### 1. Finite product and list-sum utilities -/

/-- Product over a list in `R`. -/
def listProd {α : Type} (xs : List α) (f : α → R) : R :=
  match xs with
  | [] => 1
  | x :: xs => f x * listProd xs f

theorem listProd_nil {α : Type} (f : α → R) : listProd (R := R) [] f = 1 := rfl

theorem listProd_cons {α : Type} (x : α) (xs : List α) (f : α → R) :
    listProd (R := R) (x :: xs) f = f x * listProd xs f := rfl

theorem listProd_congr {α : Type} {xs : List α} {f g : α → R}
    (h : ∀ x ∈ xs, f x = g x) : listProd xs f = listProd xs g := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [listProd_cons]
    rw [h x (List.mem_cons_self ..), ih (fun y hy => h y (List.mem_cons_of_mem _ hy))]

theorem listProd_nonneg {α : Type} {xs : List α} {f : α → R}
    (h : ∀ x ∈ xs, (0 : R) ≤ f x) : (0 : R) ≤ listProd xs f := by
  induction xs with
  | nil => simp only [listProd_nil]; grind
  | cons x xs ih =>
    simp only [listProd_cons]
    exact mul_nonneg (h x (List.mem_cons_self ..)) (ih (fun y hy => h y (List.mem_cons_of_mem _ hy)))

theorem listProd_mul {α : Type} (xs : List α) (f g : α → R) :
    listProd xs (fun x => f x * g x) = listProd xs f * listProd xs g := by
  induction xs with
  | nil => simp only [listProd_nil]; grind
  | cons x xs ih => simp only [listProd_cons, ih]; grind

theorem listProd_append {α : Type} (xs ys : List α) (f : α → R) :
    listProd (xs ++ ys) f = listProd xs f * listProd ys f := by
  induction xs with
  | nil => simp only [List.nil_append, listProd_nil]; grind
  | cons x xs ih => simp only [List.cons_append, listProd_cons, ih]; grind

theorem listProd_map {α β : Type} (xs : List α) (g : α → β) (f : β → R) :
    listProd (xs.map g) f = listProd xs (fun x => f (g x)) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [List.map_cons, listProd_cons, ih]

theorem listProd_filter_extract {α : Type} [DecidableEq α] {xs : List α} (hnodup : xs.Nodup)
    {a : α} (ha : a ∈ xs) (f : α → R) :
    listProd xs f = f a * listProd (xs.filter (fun z => decide (z ≠ a))) f := by
  induction xs with
  | nil => cases ha
  | cons x xs ih =>
    rcases List.nodup_cons.mp hnodup with ⟨hxnot, hxs⟩
    simp only [listProd_cons, List.filter_cons]
    rcases List.mem_cons.mp ha with hax | ha'
    · subst hax
      have hf : decide (a ≠ a) = false := decide_eq_false (fun h => h rfl)
      simp only [hf, Bool.false_eq_true, ↓reduceIte]
      have hfilt : xs.filter (fun z => decide (z ≠ a)) = xs := by
        apply List.filter_eq_self.mpr
        intro z hz
        exact decide_eq_true (fun h => hxnot (h ▸ hz))
      rw [hfilt]
    · have hne : x ≠ a := fun h => hxnot (h ▸ ha')
      have ht : decide (x ≠ a) = true := decide_eq_true hne
      simp only [ht, ↓reduceIte, listProd_cons]
      rw [ih hxs ha']
      grind

theorem listSum_sumRange_comm {α : Type} (xs : List α) (N : Nat) (f : α → Nat → R) :
    listSum xs (fun a => sumRange N (fun k => f a k)) =
    sumRange N (fun k => listSum xs (fun a => f a k)) := by
  induction N with
  | zero =>
    simp only [sumRange_zero]
    induction xs with
    | nil => rfl
    | cons _ _ ihx => simp only [listSum_cons, ihx]; grind
  | succ N ih =>
    simp only [sumRange_succ, ← ih, ← listSum_add]

theorem listSum_zero {α : Type} (xs : List α) : listSum (R := R) xs (fun _ => 0) = 0 := by
  induction xs with
  | nil => rfl
  | cons _ _ ih => simp only [listSum_cons, ih]; grind

theorem natToR_natSum {α : Type} (xs : List α) (f : α → Nat) :
    natToR (R := R) (natSum xs f) = listSum xs (fun a => natToR (f a)) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [natSum_cons, listSum_cons, natToR_add, ih]

theorem nodup_map_inj {α β : Type} {xs : List α} {f : α → β}
    (hnd : xs.Nodup) (hinj : ∀ a b, f a = f b → a = b) : (xs.map f).Nodup := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    rcases List.nodup_cons.mp hnd with ⟨hx, hxs⟩
    rw [List.map_cons, List.nodup_cons]
    refine ⟨?_, ih hxs⟩
    intro hm
    rcases List.mem_map.mp hm with ⟨y, hy, hfy⟩
    exact hx ((hinj y x hfy) ▸ hy)

theorem length_allFins (m : Nat) : (allFins m).length = m := by
  induction m with
  | zero => rfl
  | succ m ih => simp [allFins, ih]

theorem nodup_allFins (n : Nat) : (allFins n).Nodup := by
  induction n with
  | zero => simp [allFins]
  | succ n ih =>
    simp only [allFins]
    rw [List.nodup_append]
    refine ⟨?_, by simp, ?_⟩
    · exact nodup_map_inj ih (fun a b h => Fin.ext (by have := congrArg Fin.val h; exact this))
    · intro x hx y hy heq
      simp only [List.mem_map] at hx
      simp only [List.mem_singleton] at hy
      rcases hx with ⟨a, _, rfl⟩
      subst hy
      have hval : a.val = n := congrArg Fin.val heq
      omega

theorem nodup_filter {α : Type} {xs : List α} (h : xs.Nodup) (p : α → Bool) :
    (xs.filter p).Nodup := by
  induction xs with
  | nil => simp
  | cons x xs ih =>
    rcases List.nodup_cons.mp h with ⟨hx, hxs⟩
    simp only [List.filter_cons]
    cases hpx : p x with
    | false => exact ih hxs
    | true =>
      simp only [↓reduceIte, List.nodup_cons]
      exact ⟨fun hm => hx (List.mem_filter.mp hm).1, ih hxs⟩

theorem listSum_allFins_unique {n : Nat} (a : Fin n) (f : Fin n → R) :
    listSum (allFins n) (fun x => if x = a then f x else 0) = f a := by
  have hgen : ∀ (xs : List (Fin n)), xs.Nodup →
      listSum xs (fun x => if x = a then f x else 0) = if a ∈ xs then f a else 0 := by
    intro xs hnd
    induction xs with
    | nil => simp [listSum]
    | cons x xs ih =>
      rcases List.nodup_cons.mp hnd with ⟨hx, hxs⟩
      simp only [listSum_cons, ih hxs, List.mem_cons]
      by_cases hxa : x = a
      · subst hxa
        simp only [↓reduceIte, true_or, hx]
        grind
      · have hax : a ≠ x := fun h => hxa h.symm
        simp only [hxa, hax, false_or, ↓reduceIte]
        grind
  rw [hgen (allFins n) (nodup_allFins n), ite_eq_left (mem_allFins a)]

theorem sumRange_unique {N : Nat} (k : Nat) (hk : k < N) (f : Nat → R) :
    sumRange N (fun i => if i = k then f i else 0) = f k := by
  induction N with
  | zero => omega
  | succ N ih =>
    rw [sumRange_succ]
    by_cases hkn : k = N
    · subst hkn
      have h0 : sumRange k (fun i => if i = k then f i else 0) = 0 := by
        rw [sumRange_congr (fun i hi => by rw [ite_eq_right (by omega : i ≠ k)])]
        exact sumRange_const_zero k
      rw [h0, ite_eq_left rfl]; grind
    · rw [ih (by omega), ite_eq_right (by omega : N ≠ k)]; grind

theorem natToR_pow_two_pos (m : Nat) : (0 : R) < natToR (2 ^ m) :=
  natToR_pos (Nat.pow_pos (by decide : 0 < 2))

theorem binom_pos_of_le {n k : Nat} (h : k ≤ n) : 0 < binom n k := by
  have h1 := binom_mul_fact h
  have hpos : 0 < fact n := fact_pos n
  by_cases hb : binom n k = 0
  · rw [hb] at h1; simp at h1; omega
  · omega

theorem fall_eq_zero_of_lt {s a : Nat} (h : s < a) : fall s a = 0 := by
  induction a generalizing s with
  | zero => omega
  | succ a ih =>
    cases s with
    | zero => simp [fall]
    | succ s =>
      simp only [fall, Nat.add_sub_cancel]
      rw [ih (by omega), Nat.mul_zero]

theorem fallingFact_eq_fall (s a : Nat) : fallingFact s a = fall s a := by
  induction a generalizing s with
  | zero => rfl
  | succ a ih =>
    by_cases hlt : s < a + 1
    · rw [fallingFact_eq_zero_of_lt hlt, fall_eq_zero_of_lt hlt]
    · cases s with
      | zero => omega
      | succ s =>
        have h1 : fallingFact (s + 1) (a + 1) = (s + 1 - a) * fallingFact (s + 1) a := by
          simp only [fallingFact, ite_eq_right hlt]
        have h2 := fallingFact_succ_step s a (by omega)
        have h4 : fallingFact (s + 1) (a + 1) = (s + 1) * fallingFact s a := by
          rw [h1, Nat.mul_comm, h2]
        rw [h4, ih s]
        rfl

theorem binom_fallingFact_identity {m a d k : Nat} (ha : a ≤ k) (hd : k + d ≤ m) :
    binom (m - a - d) (k - a) * fall m (a + d) =
    binom m k * fall k a * fall (m - k) d := by
  have h1 := binom_mul_fact (n := m - a - d) (k := k - a) (by omega)
  have hsub1 : m - a - d - (k - a) = m - k - d := by omega
  rw [hsub1] at h1
  have h2 := fall_mul_fact (n := m) (k := a + d) (by omega)
  have hsub2 : m - (a + d) = m - a - d := by omega
  rw [hsub2] at h2
  have h3 := fall_mul_fact (n := k) (k := a) ha
  have h4 := fall_mul_fact (n := m - k) (k := d) (by omega)
  have h5 := binom_mul_fact (n := m) (k := k) (by omega)
  have hmul :
      (binom (m - a - d) (k - a) * fall m (a + d)) * (fact (k - a) * fact (m - k - d) * fact (m - a - d)) =
      (binom m k * fall k a * fall (m - k) d) * (fact (k - a) * fact (m - k - d) * fact (m - a - d)) := by
    calc (binom (m - a - d) (k - a) * fall m (a + d)) * (fact (k - a) * fact (m - k - d) * fact (m - a - d))
        = (binom (m - a - d) (k - a) * fact (k - a) * fact (m - k - d)) * (fall m (a + d) * fact (m - a - d)) := by ac_rfl
      _ = fact (m - a - d) * fact m := by rw [h1, h2]
      _ = (binom m k * fact k * fact (m - k)) * fact (m - a - d) := by rw [h5]; ac_rfl
      _ = (binom m k * (fall k a * fact (k - a)) * (fall (m - k) d * fact (m - k - d))) * fact (m - a - d) := by rw [h3, h4]
      _ = (binom m k * fall k a * fall (m - k) d) * (fact (k - a) * fact (m - k - d) * fact (m - a - d)) := by ac_rfl
  have hpos : 0 < fact (k - a) * fact (m - k - d) * fact (m - a - d) :=
    Nat.mul_pos (Nat.mul_pos (fact_pos _) (fact_pos _)) (fact_pos _)
  exact Nat.eq_of_mul_eq_mul_right hpos hmul

theorem LogConcaveInterval.scale {w : Nat → R} (hw : LogConcaveInterval w) {c : R} (hc : (0 : R) ≤ c) :
    LogConcaveInterval (fun k => c * w k) where
  nonneg k := mul_nonneg hc (hw.nonneg k)
  no_internal_zeros x y z hxy hyz hx hz := by
    have hcpos : (0 : R) < c := by
      apply Classical.byContradiction; intro h
      have h0 : c = 0 := by grind
      rw [h0] at hx; grind
    have hwx : (0 : R) < w x := by
      apply Classical.byContradiction; intro h
      have h0 : w x = 0 := by have := hw.nonneg x; grind
      rw [h0] at hx; grind
    have hwz : (0 : R) < w z := by
      apply Classical.byContradiction; intro h
      have h0 : w z = 0 := by have := hw.nonneg z; grind
      rw [h0] at hz; grind
    exact mul_pos hcpos (hw.no_internal_zeros x y z hxy hyz hwx hwz)
  log_concave k := by
    have hlc := hw.log_concave k
    have hmul := mul_le_mul_left (mul_nonneg hc hc) hlc
    grind

theorem LogConcaveInterval.zero : LogConcaveInterval (fun _ : Nat => (0 : R)) where
  nonneg _ := by grind
  no_internal_zeros _ _ _ _ _ hx _ := by grind
  log_concave _ := by grind

/-! ### 2. Generalized Competing Urn Model & 2-Copy Multigraph Coupling -/

/-- All ball allocations of `m` balls into `n` urns. -/
def allAllocs : Nat → (n : Nat) → List (List (Fin n))
  | 0, _ => [[]]
  | m + 1, n => (allFins n).flatMap (fun u => (allAllocs m n).map (fun xs => u :: xs))

theorem length_mem_allAllocs {m n : Nat} {xs : List (Fin n)} (h : xs ∈ allAllocs m n) :
    xs.length = m := by
  induction m generalizing xs with
  | zero =>
    simp only [allAllocs, List.mem_singleton] at h; subst h; rfl
  | succ m ih =>
    simp only [allAllocs, List.mem_flatMap, List.mem_map] at h
    rcases h with ⟨u, _, ys, hys, rfl⟩
    simp [ih hys]

/-- Number of balls placed in urn `u` by allocation `xs`. -/
def allocCount {n : Nat} (xs : List (Fin n)) (u : Fin n) : Nat :=
  xs.countP (fun v => decide (v = u))

theorem allocCount_le_length {n : Nat} (xs : List (Fin n)) (u : Fin n) :
    allocCount xs u ≤ xs.length := List.countP_le_length

theorem natSum_allocCount {n : Nat} (xs : List (Fin n)) :
    natSum (allFins n) (fun u => allocCount xs u) = xs.length := by
  induction xs with
  | nil =>
    have h0 : ∀ zs : List (Fin n), natSum zs (fun _ => 0) = 0 := by
      intro zs; induction zs with
      | nil => rfl
      | cons _ _ ihz => simp [natSum_cons, ihz]
    exact h0 (allFins n)
  | cons v xs ih =>
    have hstep : natSum (allFins n) (fun u => allocCount (v :: xs) u) =
        natSum (allFins n) (fun u => (if v = u then 1 else 0) + allocCount xs u) := by
      apply natSum_congr; intro u _
      dsimp [allocCount]; simp only [List.countP_cons]
      by_cases hvu : v = u <;> simp [hvu] <;> omega
    rw [hstep, natSum_add, ih]
    have h1 : ∀ (zs : List (Fin n)), zs.Nodup →
        natSum zs (fun u => if v = u then 1 else 0) = if v ∈ zs then 1 else 0 := by
      intro zs hnd; induction zs with
      | nil => rfl
      | cons z zs ihz =>
        rcases List.nodup_cons.mp hnd with ⟨hz, hzs⟩
        simp only [natSum_cons, ihz hzs, List.mem_cons]
        by_cases hvz : v = z
        · subst hvz; simp [hz]
        · simp [hvz]
    rw [h1 (allFins n) (nodup_allFins n), ite_eq_left (mem_allFins v)]
    simp [List.length_cons]; omega

/-- Product weight `∏_{b} p_b(xs[b])` of ball allocation `xs`. -/
def allocWeight {n : Nat} : List (Fin n → R) → List (Fin n) → R
  | [], [] => 1
  | p :: ps, x :: xs => p x * allocWeight ps xs
  | _, _ => 0

theorem allocWeight_nonneg {n : Nat} {ps : List (Fin n → R)} {xs : List (Fin n)}
    (hp : ∀ p ∈ ps, ∀ u, (0 : R) ≤ p u) : (0 : R) ≤ allocWeight ps xs := by
  induction ps generalizing xs with
  | nil =>
    cases xs with
    | nil => simp only [allocWeight]; grind
    | cons _ _ => simp only [allocWeight]; grind
  | cons p ps ih =>
    cases xs with
    | nil => simp only [allocWeight]; grind
    | cons x xs =>
      simp only [allocWeight]
      exact mul_nonneg (hp p (List.mem_cons_self ..) x)
        (ih (fun q hq => hp q (List.mem_cons_of_mem _ hq)))

/-- Unnormalized expectation of `F(S)` under ball weights `ps` and urn tilts `w`. -/
def urnExpSum {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (F : (Fin n → Nat) → R) : R :=
  listSum (allAllocs ps.length n) (fun xs =>
    F (allocCount xs) * (allocWeight ps xs * listProd (allFins n) (fun u => w u (allocCount xs u))))

/-- Total unnormalized mass `Z(ps, w)`. -/
def urnMass {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R) : R :=
  urnExpSum ps w (fun _ => 1)

/-- Unnormalized covariance numerator `E[FG] * Z - E[F] * E[G]` for urn counts. -/
def urnCovNum {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (F G : (Fin n → Nat) → R) : R :=
  urnExpSum ps w (fun c => F c * G c) * urnMass ps w -
  urnExpSum ps w F * urnExpSum ps w G

/-- Raw (partially tilted) joint table for distinct urns `u, v`, tilted on all `z ∉ {u, v}`. -/
def rawJoint {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (u v : Fin n) (k l : Nat) : R :=
  listSum (allAllocs ps.length n) (fun xs =>
    if allocCount xs u = k ∧ allocCount xs v = l then
      allocWeight ps xs *
        listProd ((allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v)))
          (fun z => w z (allocCount xs z))
    else 0)

/-- Fully tilted joint table for distinct urns `u, v`: `w u k * w v l * rawJoint ps w u v k l`. -/
def tiltedJoint {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (u v : Fin n) (k l : Nat) : R :=
  w u k * w v l * rawJoint ps w u v k l

/-- Raw marginal of urn `u` (tilted by `w z` on all `z ≠ u`, not yet tilted on `u`). -/
def rawMarg {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (u : Fin n) (k : Nat) : R :=
  listSum (allAllocs ps.length n) (fun xs =>
    if allocCount xs u = k then
      allocWeight ps xs *
        listProd ((allFins n).filter (fun z => decide (z ≠ u)))
          (fun z => w z (allocCount xs z))
    else 0)

theorem rawMarg_nonneg {n : Nat} {ps : List (Fin n → R)} {w : Fin n → Nat → R}
    (hp : ∀ p ∈ ps, ∀ z, (0 : R) ≤ p z) (hw : ∀ z, ∀ k, (0 : R) ≤ w z k)
    (u : Fin n) (k : Nat) : (0 : R) ≤ rawMarg ps w u k := by
  apply listSum_nonneg; intro xs _
  split
  · exact mul_nonneg (allocWeight_nonneg hp) (listProd_nonneg (fun z _ => hw z _))
  · grind

/-- Orientation projections of a multigraph `E` under `dir`: copy 1 (`outDeg`) and copy 2 (`inDeg`). -/
def orient1 {n : Nat} : List (Fin n × Fin n) → List Bool → List (Fin n)
  | [], _ => []
  | _, [] => []
  | (a, b) :: es, bit :: bs => (if bit then b else a) :: orient1 es bs

def orient2 {n : Nat} : List (Fin n × Fin n) → List Bool → List (Fin n)
  | [], _ => []
  | _, [] => []
  | (a, b) :: es, bit :: bs => (if bit then a else b) :: orient2 es bs

theorem allocCount_orient1 {n : Nat} (E : List (Fin n × Fin n)) (dir : List Bool) (z : Fin n) :
    allocCount (orient1 E dir) z = outDeg E dir z := by
  induction E generalizing dir with
  | nil => simp [orient1, allocCount, outDeg]
  | cons e es ih =>
    rcases e with ⟨a, b⟩
    cases dir with
    | nil => simp [orient1, allocCount, outDeg]
    | cons bit bs =>
      simp only [orient1, allocCount, List.countP_cons, outDeg]
      have hih := ih bs
      dsimp [allocCount] at hih
      rw [hih]
      by_cases h : (if bit then b else a) = z <;> simp [h] <;> omega

theorem allocCount_orient2 {n : Nat} (E : List (Fin n × Fin n)) (dir : List Bool) (z : Fin n) :
    allocCount (orient2 E dir) z = inDeg E dir z := by
  induction E generalizing dir with
  | nil => simp [orient2, allocCount, inDeg]
  | cons e es ih =>
    rcases e with ⟨a, b⟩
    cases dir with
    | nil => simp [orient2, allocCount, inDeg]
    | cons bit bs =>
      simp only [orient2, allocCount, List.countP_cons, inDeg]
      have hih := ih bs
      dsimp [allocCount] at hih
      rw [hih]
      by_cases h : (if bit then a else b) = z <;> simp [h] <;> omega

/-- **Two-copy orientation averaging identity:**
    Averaging any two-copy functional `F(X, Y)` over all `2^m` orientations of the multigraph
    `E = X.zip Y` leaves the two-copy expectation unchanged (up to the exact factor `2^m`). -/
theorem two_copy_orient_avg {n : Nat} (ps : List (Fin n → R))
    (F : List (Fin n) → List (Fin n) → R) :
    natToR (2 ^ ps.length) *
      listSum (allAllocs ps.length n) (fun xs =>
        listSum (allAllocs ps.length n) (fun ys =>
          allocWeight ps xs * allocWeight ps ys * F xs ys)) =
    listSum (allAllocs ps.length n) (fun xs =>
      listSum (allAllocs ps.length n) (fun ys =>
        allocWeight ps xs * allocWeight ps ys *
          listSum (allBools ps.length) (fun dir =>
            F (orient1 (xs.zip ys) dir) (orient2 (xs.zip ys) dir)))) := by
  induction ps generalizing F with
  | nil =>
    simp only [List.length_nil, Nat.pow_zero, allAllocs, allBools, listSum_cons, listSum_nil,
      allocWeight, List.zip_nil_left, orient1, orient2]
    have h1 : natToR (R := R) 1 = 1 := by simp [natToR]; grind
    rw [h1]; grind
  | cons p ps ih =>
    simp only [List.length_cons, Nat.pow_succ, natToR_mul, allAllocs, listSum_flatMap, listSum_map]
    -- Factor single-ball outer sum `(u, v)` out of `xs, ys`
    have hlhs_pull :
        listSum (allFins n) (fun u =>
          listSum (allAllocs ps.length n) (fun xs =>
            listSum (allFins n) (fun v =>
              listSum (allAllocs ps.length n) (fun ys =>
                allocWeight (p :: ps) (u :: xs) * allocWeight (p :: ps) (v :: ys) * F (u :: xs) (v :: ys))))) =
        listSum (allFins n) (fun u =>
          listSum (allFins n) (fun v =>
            (p u * p v) *
              listSum (allAllocs ps.length n) (fun xs =>
                listSum (allAllocs ps.length n) (fun ys =>
                  allocWeight ps xs * allocWeight ps ys * F (u :: xs) (v :: ys))))) := by
      apply listSum_congr; intro u _
      rw [listSum_comm (allAllocs ps.length n) (allFins n)]
      apply listSum_congr; intro v _
      rw [← listSum_mul_left]
      apply listSum_congr; intro xs _
      rw [← listSum_mul_left]
      apply listSum_congr; intro ys _
      simp only [allocWeight]; grind
    have hrhs_pull :
        listSum (allFins n) (fun u =>
          listSum (allAllocs ps.length n) (fun xs =>
            listSum (allFins n) (fun v =>
              listSum (allAllocs ps.length n) (fun ys =>
                allocWeight (p :: ps) (u :: xs) * allocWeight (p :: ps) (v :: ys) *
                  listSum (allBools (ps.length + 1)) (fun dir =>
                    F (orient1 ((u :: xs).zip (v :: ys)) dir)
                      (orient2 ((u :: xs).zip (v :: ys)) dir)))))) =
        listSum (allFins n) (fun u =>
          listSum (allFins n) (fun v =>
            (p u * p v) *
              listSum (allAllocs ps.length n) (fun xs =>
                listSum (allAllocs ps.length n) (fun ys =>
                  allocWeight ps xs * allocWeight ps ys *
                    listSum (allBools ps.length) (fun dir =>
                      F (u :: orient1 (xs.zip ys) dir) (v :: orient2 (xs.zip ys) dir) +
                      F (v :: orient1 (xs.zip ys) dir) (u :: orient2 (xs.zip ys) dir)))))) := by
      apply listSum_congr; intro u _
      rw [listSum_comm (allAllocs ps.length n) (allFins n)]
      apply listSum_congr; intro v _
      rw [← listSum_mul_left]
      apply listSum_congr; intro xs _
      rw [← listSum_mul_left]
      apply listSum_congr; intro ys _
      have hdir :
          listSum (allBools (ps.length + 1)) (fun dir =>
            F (orient1 ((u :: xs).zip (v :: ys)) dir)
              (orient2 ((u :: xs).zip (v :: ys)) dir)) =
          listSum (allBools ps.length) (fun dir =>
            F (u :: orient1 (xs.zip ys) dir) (v :: orient2 (xs.zip ys) dir) +
            F (v :: orient1 (xs.zip ys) dir) (u :: orient2 (xs.zip ys) dir)) := by
        simp only [allBools, listSum_append, listSum_map, List.zip_cons_cons, orient1, orient2,
          Bool.false_eq_true, ↓reduceIte, ← listSum_add]
      rw [hdir]; simp only [allocWeight]; grind
    rw [hlhs_pull, hrhs_pull]
    -- Apply `2 * ∑_{u,v} p u * p v * G u v = ∑_{u,v} p u * p v * (G u v + G v u)`!
    let G : Fin n → Fin n → R := fun u v =>
      natToR (2 ^ ps.length) *
        listSum (allAllocs ps.length n) (fun xs =>
          listSum (allAllocs ps.length n) (fun ys =>
            allocWeight ps xs * allocWeight ps ys * F (u :: xs) (v :: ys)))
    have h2 : natToR (R := R) 2 = 1 + 1 := by simp [natToR]; grind
    have hlhs_G :
        natToR (2 ^ ps.length) * natToR 2 *
          listSum (allFins n) (fun u =>
            listSum (allFins n) (fun v =>
              p u * p v *
                listSum (allAllocs ps.length n) (fun xs =>
                  listSum (allAllocs ps.length n) (fun ys =>
                    allocWeight ps xs * allocWeight ps ys * F (u :: xs) (v :: ys))))) =
        listSum (allFins n) (fun u => listSum (allFins n) (fun v => p u * p v * (G u v + G v u))) := by
      have hswap :
          listSum (allFins n) (fun u => listSum (allFins n) (fun v => p u * p v * G v u)) =
          listSum (allFins n) (fun u => listSum (allFins n) (fun v => p u * p v * G u v)) := by
        rw [listSum_comm (allFins n) (allFins n)]
        apply listSum_congr; intro u _
        apply listSum_congr; intro v _
        grind
      have hadd :
          listSum (allFins n) (fun u => listSum (allFins n) (fun v => p u * p v * (G u v + G v u))) =
          listSum (allFins n) (fun u => listSum (allFins n) (fun v => p u * p v * G u v)) +
          listSum (allFins n) (fun u => listSum (allFins n) (fun v => p u * p v * G v u)) := by
        rw [← listSum_add]
        apply listSum_congr; intro u _
        rw [← listSum_add]
        apply listSum_congr; intro v _
        grind
      rw [hadd, hswap, h2]
      have hpull :
          natToR (2 ^ ps.length) *
            listSum (allFins n) (fun u =>
              listSum (allFins n) (fun v =>
                p u * p v *
                  listSum (allAllocs ps.length n) (fun xs =>
                    listSum (allAllocs ps.length n) (fun ys =>
                      allocWeight ps xs * allocWeight ps ys * F (u :: xs) (v :: ys))))) =
          listSum (allFins n) (fun u => listSum (allFins n) (fun v => p u * p v * G u v)) := by
        rw [← listSum_mul_left]
        apply listSum_congr; intro u _
        rw [← listSum_mul_left]
        apply listSum_congr; intro v _
        dsimp [G]; grind
      rw [← hpull]; grind
    rw [hlhs_G]
    apply listSum_congr; intro u _
    apply listSum_congr; intro v _
    congr 1
    have hih1 := ih (fun xs ys => F (u :: xs) (v :: ys))
    have hih2 := ih (fun xs ys => F (v :: xs) (u :: ys))
    dsimp [G]
    rw [hih1, hih2, ← listSum_add]
    apply listSum_congr; intro xs _
    rw [← listSum_add]
    apply listSum_congr; intro ys _
    have hsum_dir :
        allocWeight ps xs * allocWeight ps ys *
          listSum (allBools ps.length) (fun dir => F (u :: orient1 (xs.zip ys) dir) (v :: orient2 (xs.zip ys) dir)) +
        allocWeight ps xs * allocWeight ps ys *
          listSum (allBools ps.length) (fun dir => F (v :: orient1 (xs.zip ys) dir) (u :: orient2 (xs.zip ys) dir)) =
        allocWeight ps xs * allocWeight ps ys *
          listSum (allBools ps.length) (fun dir =>
            F (u :: orient1 (xs.zip ys) dir) (v :: orient2 (xs.zip ys) dir) +
            F (v :: orient1 (xs.zip ys) dir) (u :: orient2 (xs.zip ys) dir)) := by
      rw [listSum_add]; grind
    exact hsum_dir

/-- **Weighted orientation comparison via symmetric-unimodal decomposition + Kahn–Neiman Lemma 8:**
    For any fixed multigraph `E`, any duplicate-free list `others` of vertices where `a, b, r, s`
    vanish, and any `LogConcaveInterval` tilts `w` on `others`, weighting orientations by
    `∏_{z ∈ others} w_z(d^+_z) w_z(d^-_z)` preserves `N_E(a, b) ≤ N_E(r, s)`. -/
theorem orient_weighted_le {n : Nat} (E : List (Fin n × Fin n)) (w : Fin n → Nat → R)
    (others : List (Fin n)) (hnodup : others.Nodup)
    (hw : ∀ z ∈ others, LogConcaveInterval (w z)) :
    ∀ (a b r s : Fin n → Nat),
      (∀ z ∈ others, a z = 0 ∧ b z = 0 ∧ r z = 0 ∧ s z = 0) →
      (∀ x, r x ≤ a x) → (∀ x, s x ≤ a x) → (∀ x, r x + s x ≤ a x + b x) →
      listSum (allBools E.length) (fun dir =>
        (if satisfies E a b dir then (1 : R) else 0) *
          listProd others (fun z => w z (outDeg E dir z) * w z (inDeg E dir z))) ≤
      listSum (allBools E.length) (fun dir =>
        (if satisfies E r s dir then (1 : R) else 0) *
          listProd others (fun z => w z (outDeg E dir z) * w z (inDeg E dir z))) := by
  induction others with
  | nil =>
    intro a b r s _ har has hsum
    have hl : listSum (allBools E.length) (fun dir =>
        (if satisfies E a b dir then (1 : R) else 0) * listProd [] (fun z => w z (outDeg E dir z) * w z (inDeg E dir z))) =
        natToR (orientCount E a b) := by
      rw [orientCount_eq_natSum, natToR_natSum]
      apply listSum_congr; intro dir _
      simp only [listProd_nil]
      cases satisfies E a b dir <;> simp [natToR] <;> grind
    have hr : listSum (allBools E.length) (fun dir =>
        (if satisfies E r s dir then (1 : R) else 0) * listProd [] (fun z => w z (outDeg E dir z) * w z (inDeg E dir z))) =
        natToR (orientCount E r s) := by
      rw [orientCount_eq_natSum, natToR_natSum]
      apply listSum_congr; intro dir _
      simp only [listProd_nil]
      cases satisfies E r s dir <;> simp [natToR] <;> grind
    rw [hl, hr]
    exact natToR_le_natToR (kahn_neiman_lemma8 E a b r s har has hsum)
  | cons z rest ih =>
    intro a b r s hzero har has hsum
    rcases List.nodup_cons.mp hnodup with ⟨hznot, hrest_nd⟩
    have hwz : LogConcaveInterval (w z) := hw z (List.mem_cons_self ..)
    have hwrest : ∀ y ∈ rest, LogConcaveInterval (w y) := fun y hy => hw y (List.mem_cons_of_mem _ hy)
    have ⟨haz, hbz, hrz, hsz⟩ := hzero z (List.mem_cons_self ..)
    let d := deg E z
    let c : Nat → R := symInc (fun t => w z (0 + t) * w z (0 + (d - t)))
    have ⟨hc_nonneg, hdecomp⟩ := hwz.symmetric_unimodal_decomp 0 d
    have hrewrite : ∀ (a0 b0 : Fin n → Nat), a0 z = 0 → b0 z = 0 →
        listSum (allBools E.length) (fun dir =>
          (if satisfies E a0 b0 dir then (1 : R) else 0) *
            listProd (z :: rest) (fun y => w y (outDeg E dir y) * w y (inDeg E dir y))) =
        sumRange (d / 2 + 1) (fun ℓ =>
          c ℓ * listSum (allBools E.length) (fun dir =>
            (if satisfies E (upd a0 z ℓ) (upd b0 z ℓ) dir then (1 : R) else 0) *
              listProd rest (fun y => w y (outDeg E dir y) * w y (inDeg E dir y)))) := by
      intro a0 b0 ha0 hb0
      have hstep1 :
          listSum (allBools E.length) (fun dir =>
            (if satisfies E a0 b0 dir then (1 : R) else 0) *
              listProd (z :: rest) (fun y => w y (outDeg E dir y) * w y (inDeg E dir y))) =
          listSum (allBools E.length) (fun dir =>
            sumRange (d / 2 + 1) (fun ℓ =>
              c ℓ * ((if satisfies E (upd a0 z ℓ) (upd b0 z ℓ) dir then (1 : R) else 0) *
                listProd rest (fun y => w y (outDeg E dir y) * w y (inDeg E dir y))))) := by
        apply listSum_congr; intro dir hdir
        have hlen : dir.length = E.length := length_mem_allBools hdir
        have hdsum : outDeg E dir z + inDeg E dir z = d := outDeg_add_inDeg E dir hlen z
        have hin_eq : inDeg E dir z = d - outDeg E dir z := by omega
        have hout_le : outDeg E dir z ≤ d := by omega
        have hwz_eq : w z (outDeg E dir z) * w z (inDeg E dir z) =
            sumRange (d / 2 + 1) (fun ℓ =>
              c ℓ * (if ℓ ≤ outDeg E dir z ∧ ℓ ≤ inDeg E dir z then (1 : R) else 0)) := by
          have hd := hdecomp (outDeg E dir z) hout_le
          have h0a : 0 + outDeg E dir z = outDeg E dir z := Nat.zero_add _
          have h0b : 0 + (d - outDeg E dir z) = d - outDeg E dir z := Nat.zero_add _
          rw [h0a, h0b] at hd
          rw [hin_eq]
          exact hd
        simp only [listProd_cons, hwz_eq]
        rw [← sumRange_mul_right, ← sumRange_mul_left]
        apply sumRange_congr; intro ℓ _
        have hsat_iff : (satisfies E a0 b0 dir = true ∧ (ℓ ≤ outDeg E dir z ∧ ℓ ≤ inDeg E dir z)) ↔
            satisfies E (upd a0 z ℓ) (upd b0 z ℓ) dir = true := by
          rw [satisfies_eq_true_iff, satisfies_eq_true_iff]
          constructor
          · intro ⟨h, h1, h2⟩ y
            by_cases hyz : y = z
            · subst hyz; simp [upd, h1, h2]
            · simp [upd, hyz]; exact h y
          · intro h
            refine ⟨fun y => ?_, ?_, ?_⟩
            · by_cases hyz : y = z
              · subst hyz; rw [ha0, hb0]; exact ⟨Nat.zero_le _, Nat.zero_le _⟩
              · have hy := h y; simp [upd, hyz] at hy; exact hy
            · have hz := h z; simp [upd] at hz; exact hz.1
            · have hz := h z; simp [upd] at hz; exact hz.2
        by_cases hs : satisfies E a0 b0 dir = true <;>
        by_cases hl : ℓ ≤ outDeg E dir z ∧ ℓ ≤ inDeg E dir z
        · have h' : satisfies E (upd a0 z ℓ) (upd b0 z ℓ) dir = true := hsat_iff.mp ⟨hs, hl⟩
          simp only [hs, hl, h', and_self, ↓reduceIte]; grind
        · have h' : ¬ satisfies E (upd a0 z ℓ) (upd b0 z ℓ) dir = true := fun hp => hl (hsat_iff.mpr hp).2
          simp only [hs, hl, h', ↓reduceIte]; grind
        · have h' : ¬ satisfies E (upd a0 z ℓ) (upd b0 z ℓ) dir = true := fun hp => hs (hsat_iff.mpr hp).1
          rw [ite_eq_right hs, ite_eq_right h']; grind
        · have h' : ¬ satisfies E (upd a0 z ℓ) (upd b0 z ℓ) dir = true := fun hp => hs (hsat_iff.mpr hp).1
          rw [ite_eq_right hs, ite_eq_right h']; grind
      rw [hstep1, listSum_sumRange_comm]
      apply sumRange_congr; intro ℓ _
      exact listSum_mul_left (allBools E.length) (c ℓ) _
    rw [hrewrite a b haz hbz, hrewrite r s hrz hsz]
    apply sumRange_le_sumRange; intro ℓ hℓ
    apply mul_le_mul_left (hc_nonneg ℓ (by omega))
    apply ih hrest_nd hwrest (upd a z ℓ) (upd b z ℓ) (upd r z ℓ) (upd s z ℓ)
    · intro y hy
      have hyz : y ≠ z := fun h => hznot (h ▸ hy)
      have ⟨h1, h2, h3, h4⟩ := hzero y (List.mem_cons_of_mem _ hy)
      simp [upd, hyz, h1, h2, h3, h4]
    · intro x; by_cases hxz : x = z <;> simp [upd, hxz]; exact har x
    · intro x; by_cases hxz : x = z <;> simp [upd, hxz]; exact has x
    · intro x; by_cases hxz : x = z <;> simp [upd, hxz]; exact hsum x

/-- **Headline Theorem 1 (Zero External Hypotheses): Distinct-Urn 2×2 Minor Inequality.**
    For any `m` independent balls with nonnegative weights `ps`, any two distinct urns `u ≠ v`,
    any `LogConcaveInterval` tilts `w` on all other urns `z ∉ {u, v}`, and any `k1 ≤ k2`, `l1 ≤ l2`:
        `rawJoint(k1, l1) * rawJoint(k2, l2) ≤ rawJoint(k1, l2) * rawJoint(k2, l1)`. -/
theorem distinct_urns_2x2_minor {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (hp : ∀ p ∈ ps, ∀ z, (0 : R) ≤ p z)
    {u v : Fin n} (huv : u ≠ v)
    (hw : ∀ z, z ≠ u → z ≠ v → LogConcaveInterval (w z))
    {k1 k2 l1 l2 : Nat} (hk : k1 ≤ k2) (hl : l1 ≤ l2) :
    rawJoint ps w u v k1 l1 * rawJoint ps w u v k2 l2 ≤
    rawJoint ps w u v k1 l2 * rawJoint ps w u v k2 l1 := by
  let others := (allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v))
  have hnodup : others.Nodup := nodup_filter (nodup_allFins n) _
  have hw_others : ∀ z ∈ others, LogConcaveInterval (w z) := by
    intro z hz
    have hmem := (List.mem_filter.mp hz).2
    have ⟨hzu, hzv⟩ := of_decide_eq_true hmem
    exact hw z hzu hzv
  let FL : List (Fin n) → List (Fin n) → R := fun xs ys =>
    (if allocCount xs u = k2 ∧ allocCount xs v = l2 ∧ allocCount ys u = k1 ∧ allocCount ys v = l1
      then (1 : R) else 0) *
    listProd others (fun z => w z (allocCount xs z) * w z (allocCount ys z))
  let FR : List (Fin n) → List (Fin n) → R := fun xs ys =>
    (if allocCount xs u = k2 ∧ allocCount xs v = l1 ∧ allocCount ys u = k1 ∧ allocCount ys v = l2
      then (1 : R) else 0) *
    listProd others (fun z => w z (allocCount xs z) * w z (allocCount ys z))
  have hprod_eq : ∀ (a1 b1 a2 b2 : Nat),
      rawJoint ps w u v a1 b1 * rawJoint ps w u v a2 b2 =
      listSum (allAllocs ps.length n) (fun xs =>
        listSum (allAllocs ps.length n) (fun ys =>
          allocWeight ps xs * allocWeight ps ys *
            ((if allocCount xs u = a1 ∧ allocCount xs v = b1 ∧ allocCount ys u = a2 ∧ allocCount ys v = b2
              then (1 : R) else 0) *
              listProd others (fun z => w z (allocCount xs z) * w z (allocCount ys z))))) := by
    intro a1 b1 a2 b2
    dsimp [rawJoint]
    rw [← listSum_mul_right]
    apply listSum_congr; intro xs _
    rw [← listSum_mul_left]
    apply listSum_congr; intro ys _
    rw [listProd_mul others (fun z => w z (allocCount xs z)) (fun z => w z (allocCount ys z))]
    by_cases h1 : allocCount xs u = a1 ∧ allocCount xs v = b1 <;>
    by_cases h2 : allocCount ys u = a2 ∧ allocCount ys v = b2 <;>
    simp [h1, h2, others] <;> grind
  have hL_eq : rawJoint ps w u v k2 l2 * rawJoint ps w u v k1 l1 =
      listSum (allAllocs ps.length n) (fun xs =>
        listSum (allAllocs ps.length n) (fun ys =>
          allocWeight ps xs * allocWeight ps ys * FL xs ys)) := hprod_eq k2 l2 k1 l1
  have hR_eq : rawJoint ps w u v k2 l1 * rawJoint ps w u v k1 l2 =
      listSum (allAllocs ps.length n) (fun xs =>
        listSum (allAllocs ps.length n) (fun ys =>
          allocWeight ps xs * allocWeight ps ys * FR xs ys)) := hprod_eq k2 l1 k1 l2
  apply le_of_mul_le_mul_pos_left (natToR_pow_two_pos ps.length)
  have hcommL : rawJoint ps w u v k1 l1 * rawJoint ps w u v k2 l2 =
      rawJoint ps w u v k2 l2 * rawJoint ps w u v k1 l1 := by grind
  have hcommR : rawJoint ps w u v k1 l2 * rawJoint ps w u v k2 l1 =
      rawJoint ps w u v k2 l1 * rawJoint ps w u v k1 l2 := by grind
  rw [hcommL, hcommR, hL_eq, hR_eq, two_copy_orient_avg ps FL, two_copy_orient_avg ps FR]
  apply listSum_le_listSum; intro xs hxs
  apply listSum_le_listSum; intro ys hys
  apply mul_le_mul_left (mul_nonneg (allocWeight_nonneg hp) (allocWeight_nonneg hp))
  let E := xs.zip ys
  have hElen : E.length = ps.length := by
    simp [E, length_mem_allAllocs hxs, length_mem_allAllocs hys]
  rw [← hElen]
  by_cases hdeg : deg E u = k1 + k2 ∧ deg E v = l1 + l2
  · rcases hdeg with ⟨hdu, hdv⟩
    let a : Fin n → Nat := upd (upd (fun _ => 0) u k2) v l2
    let b : Fin n → Nat := upd (upd (fun _ => 0) u k1) v l1
    let r : Fin n → Nat := upd (upd (fun _ => 0) u k2) v l1
    let s : Fin n → Nat := upd (upd (fun _ => 0) u k1) v l2
    have hFL_eq : ∀ dir ∈ allBools E.length,
        FL (orient1 E dir) (orient2 E dir) =
        (if satisfies E a b dir then (1 : R) else 0) *
          listProd others (fun z => w z (outDeg E dir z) * w z (inDeg E dir z)) := by
      intro dir hdir
      have hdl : dir.length = E.length := length_mem_allBools hdir
      have hsum_u := outDeg_add_inDeg E dir hdl u
      have hsum_v := outDeg_add_inDeg E dir hdl v
      dsimp [FL]
      simp only [allocCount_orient1, allocCount_orient2]
      have hiff : (outDeg E dir u = k2 ∧ outDeg E dir v = l2 ∧ inDeg E dir u = k1 ∧ inDeg E dir v = l1) ↔
          satisfies E a b dir = true := by
        rw [satisfies_eq_true_iff]
        constructor
        · intro ⟨h1, h2, h3, h4⟩ z
          by_cases hzv : z = v
          · subst hzv; simp [a, b, upd, h2, h4]
          · by_cases hzu : z = u
            · subst hzu; simp [a, b, upd, hzv, h1, h3]
            · simp [a, b, upd, hzu, hzv]
        · intro h
          have hu := h u; have hv := h v
          simp only [a, b, upd, huv, ↓reduceIte] at hu hv
          omega
      by_cases hsat : satisfies E a b dir = true
      · simp [hsat, hiff.mpr hsat]
      · have hnot : ¬ (outDeg E dir u = k2 ∧ outDeg E dir v = l2 ∧ inDeg E dir u = k1 ∧ inDeg E dir v = l1) :=
          fun hp => hsat (hiff.mp hp)
        simp [hsat, hnot]
    have hFR_eq : ∀ dir ∈ allBools E.length,
        FR (orient1 E dir) (orient2 E dir) =
        (if satisfies E r s dir then (1 : R) else 0) *
          listProd others (fun z => w z (outDeg E dir z) * w z (inDeg E dir z)) := by
      intro dir hdir
      have hdl : dir.length = E.length := length_mem_allBools hdir
      have hsum_u := outDeg_add_inDeg E dir hdl u
      have hsum_v := outDeg_add_inDeg E dir hdl v
      dsimp [FR]
      simp only [allocCount_orient1, allocCount_orient2]
      have hiff : (outDeg E dir u = k2 ∧ outDeg E dir v = l1 ∧ inDeg E dir u = k1 ∧ inDeg E dir v = l2) ↔
          satisfies E r s dir = true := by
        rw [satisfies_eq_true_iff]
        constructor
        · intro ⟨h1, h2, h3, h4⟩ z
          by_cases hzv : z = v
          · subst hzv; simp [r, s, upd, h2, h4]
          · by_cases hzu : z = u
            · subst hzu; simp [r, s, upd, hzv, h1, h3]
            · simp [r, s, upd, hzu, hzv]
        · intro h
          have hu := h u; have hv := h v
          simp only [r, s, upd, huv, ↓reduceIte] at hu hv
          omega
      by_cases hsat : satisfies E r s dir = true
      · simp [hsat, hiff.mpr hsat]
      · have hnot : ¬ (outDeg E dir u = k2 ∧ outDeg E dir v = l1 ∧ inDeg E dir u = k1 ∧ inDeg E dir v = l2) :=
          fun hp => hsat (hiff.mp hp)
        simp [hsat, hnot]
    rw [listSum_congr hFL_eq, listSum_congr hFR_eq]
    apply orient_weighted_le E w others hnodup hw_others a b r s
    · intro z hz
      have ⟨hzu, hzv⟩ := of_decide_eq_true (List.mem_filter.mp hz).2
      simp [a, b, r, s, upd, hzu, hzv]
    · intro z
      by_cases hzv : z = v
      · subst hzv; simp [a, r, upd]; omega
      · by_cases hzu : z = u
        · subst hzu; simp [a, r, upd, hzv]
        · simp [a, r, upd, hzu, hzv]
    · intro z
      by_cases hzv : z = v
      · subst hzv; simp [a, s, upd]
      · by_cases hzu : z = u
        · subst hzu; simp [a, s, upd, hzv]; omega
        · simp [a, s, upd, hzu, hzv]
    · intro z
      by_cases hzv : z = v
      · subst hzv; simp [a, b, r, s, upd]; omega
      · by_cases hzu : z = u
        · subst hzu; simp [a, b, r, s, upd, hzv]
        · simp [a, b, r, s, upd, hzu, hzv]
  · have hL0 : listSum (allBools E.length) (fun dir => FL (orient1 E dir) (orient2 E dir)) = 0 := by
      have hz : ∀ dir ∈ allBools E.length, FL (orient1 E dir) (orient2 E dir) = (0 : R) := by
        intro dir hdir
        have hdl : dir.length = E.length := length_mem_allBools hdir
        have hu := outDeg_add_inDeg E dir hdl u
        have hv := outDeg_add_inDeg E dir hdl v
        dsimp [FL]; simp only [allocCount_orient1, allocCount_orient2]
        have hnot : ¬ (outDeg E dir u = k2 ∧ outDeg E dir v = l2 ∧ inDeg E dir u = k1 ∧ inDeg E dir v = l1) := by
          intro ⟨h1, h2, h3, h4⟩; exact hdeg ⟨by omega, by omega⟩
        rw [ite_eq_right hnot]; grind
      rw [listSum_congr hz, listSum_zero]
    have hR0 : listSum (allBools E.length) (fun dir => FR (orient1 E dir) (orient2 E dir)) = 0 := by
      have hz : ∀ dir ∈ allBools E.length, FR (orient1 E dir) (orient2 E dir) = (0 : R) := by
        intro dir hdir
        have hdl : dir.length = E.length := length_mem_allBools hdir
        have hu := outDeg_add_inDeg E dir hdl u
        have hv := outDeg_add_inDeg E dir hdl v
        dsimp [FR]; simp only [allocCount_orient1, allocCount_orient2]
        have hnot : ¬ (outDeg E dir u = k2 ∧ outDeg E dir v = l1 ∧ inDeg E dir u = k1 ∧ inDeg E dir v = l2) := by
          intro ⟨h1, h2, h3, h4⟩; exact hdeg ⟨by omega, by omega⟩
        rw [ite_eq_right hnot]; grind
      rw [listSum_congr hz, listSum_zero]
    rw [hL0, hR0]; grind

/-- Fully tilted distinct-urn 2×2 minor inequality (zero external hypotheses). -/
theorem tilted_distinct_urns_2x2_minor {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (hp : ∀ p ∈ ps, ∀ z, (0 : R) ≤ p z)
    {u v : Fin n} (huv : u ≠ v)
    (hw_nonneg : ∀ k, (0 : R) ≤ w u k ∧ (0 : R) ≤ w v k)
    (hw : ∀ z, z ≠ u → z ≠ v → LogConcaveInterval (w z))
    {k1 k2 l1 l2 : Nat} (hk : k1 ≤ k2) (hl : l1 ≤ l2) :
    tiltedJoint ps w u v k1 l1 * tiltedJoint ps w u v k2 l2 ≤
    tiltedJoint ps w u v k1 l2 * tiltedJoint ps w u v k2 l1 := by
  dsimp [tiltedJoint]
  have hmin := distinct_urns_2x2_minor ps w hp huv hw hk hl
  have hfac : (0 : R) ≤ (w u k1 * w u k2) * (w v l1 * w v l2) :=
    mul_nonneg (mul_nonneg (hw_nonneg k1).1 (hw_nonneg k2).1)
      (mul_nonneg (hw_nonneg l1).2 (hw_nonneg l2).2)
  have hmul := mul_le_mul_left hfac hmin
  grind

/-- Express `urnExpSum ps w (fun c => f (c u) * g (c v))` via `tiltedJoint`. -/
theorem urnExpSum_pair_eq_tiltedJoint {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    {u v : Fin n} (huv : u ≠ v) (f g : Nat → R) :
    urnExpSum ps w (fun c => f (c u) * g (c v)) =
    sumRange (ps.length + 1) (fun k =>
      sumRange (ps.length + 1) (fun l => f k * g l * tiltedJoint ps w u v k l)) := by
  dsimp [urnExpSum, tiltedJoint, rawJoint]
  have hprod_extract : ∀ xs : List (Fin n),
      listProd (allFins n) (fun z => w z (allocCount xs z)) =
      w u (allocCount xs u) * (w v (allocCount xs v) *
        listProd ((allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v)))
          (fun z => w z (allocCount xs z))) := by
    intro xs
    have h1 := listProd_filter_extract (nodup_allFins n) (mem_allFins u) (fun z => w z (allocCount xs z))
    have hv_mem : v ∈ (allFins n).filter (fun z => decide (z ≠ u)) :=
      List.mem_filter.mpr ⟨mem_allFins v, decide_eq_true (fun h => huv h.symm)⟩
    have h2 := listProd_filter_extract (nodup_filter (nodup_allFins n) _) hv_mem
      (fun z => w z (allocCount xs z))
    have hfilt : ((allFins n).filter (fun z => decide (z ≠ u))).filter (fun z => decide (z ≠ v)) =
        (allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v)) := by
      rw [List.filter_filter]
      congr 1; funext z
      by_cases hzu : z = u <;> by_cases hzv : z = v <;> simp [hzu, hzv]
    rw [h1, h2, hfilt]
  have hrhs_swap :
      sumRange (ps.length + 1) (fun k =>
        sumRange (ps.length + 1) (fun l =>
          f k * g l * (w u k * w v l *
            listSum (allAllocs ps.length n) (fun xs =>
              if allocCount xs u = k ∧ allocCount xs v = l then
                allocWeight ps xs *
                  listProd ((allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v)))
                    (fun z => w z (allocCount xs z))
              else 0)))) =
      listSum (allAllocs ps.length n) (fun xs =>
        sumRange (ps.length + 1) (fun k =>
          sumRange (ps.length + 1) (fun l =>
            if allocCount xs u = k ∧ allocCount xs v = l then
              f k * g l * (w u k * w v l * (allocWeight ps xs *
                listProd ((allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v)))
                  (fun z => w z (allocCount xs z))))
            else 0))) := by
    have hpull_in :
        sumRange (ps.length + 1) (fun k =>
          sumRange (ps.length + 1) (fun l =>
            f k * g l * (w u k * w v l *
              listSum (allAllocs ps.length n) (fun xs =>
                if allocCount xs u = k ∧ allocCount xs v = l then
                  allocWeight ps xs *
                    listProd ((allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v)))
                      (fun z => w z (allocCount xs z))
                else 0)))) =
        sumRange (ps.length + 1) (fun k =>
          sumRange (ps.length + 1) (fun l =>
            listSum (allAllocs ps.length n) (fun xs =>
              if allocCount xs u = k ∧ allocCount xs v = l then
                f k * g l * (w u k * w v l * (allocWeight ps xs *
                  listProd ((allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v)))
                    (fun z => w z (allocCount xs z))))
              else 0))) := by
      apply sumRange_congr; intro k _
      apply sumRange_congr; intro l _
      rw [← listSum_mul_left, ← listSum_mul_left]
      apply listSum_congr; intro xs _
      split <;> grind
    rw [hpull_in]
    have hswap1 : ∀ k,
        sumRange (ps.length + 1) (fun l =>
          listSum (allAllocs ps.length n) (fun xs =>
            if allocCount xs u = k ∧ allocCount xs v = l then
              f k * g l * (w u k * w v l * (allocWeight ps xs *
                listProd ((allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v)))
                  (fun z => w z (allocCount xs z))))
            else 0)) =
        listSum (allAllocs ps.length n) (fun xs =>
          sumRange (ps.length + 1) (fun l =>
            if allocCount xs u = k ∧ allocCount xs v = l then
              f k * g l * (w u k * w v l * (allocWeight ps xs *
                listProd ((allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v)))
                  (fun z => w z (allocCount xs z))))
            else 0)) := fun k => (listSum_sumRange_comm (allAllocs ps.length n) (ps.length + 1) _).symm
    rw [sumRange_congr (fun k _ => hswap1 k)]
    exact (listSum_sumRange_comm (allAllocs ps.length n) (ps.length + 1) _).symm
  rw [hrhs_swap]
  apply listSum_congr; intro xs hxs
  have hlen : xs.length = ps.length := length_mem_allAllocs hxs
  have hku : allocCount xs u < ps.length + 1 := by have := allocCount_le_length xs u; omega
  have hkv : allocCount xs v < ps.length + 1 := by have := allocCount_le_length xs v; omega
  have hinner : ∀ k,
      sumRange (ps.length + 1) (fun l =>
        if allocCount xs u = k ∧ allocCount xs v = l then
          f k * g l * (w u k * w v l * (allocWeight ps xs *
            listProd ((allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v)))
              (fun z => w z (allocCount xs z))))
        else 0) =
      if k = allocCount xs u then
        f k * g (allocCount xs v) * (w u k * w v (allocCount xs v) * (allocWeight ps xs *
          listProd ((allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v)))
            (fun z => w z (allocCount xs z))))
      else 0 := by
    intro k
    by_cases hk : k = allocCount xs u
    · subst hk
      rw [ite_eq_left rfl]
      have heq : sumRange (ps.length + 1) (fun l =>
          if allocCount xs u = allocCount xs u ∧ allocCount xs v = l then
            f (allocCount xs u) * g l * (w u (allocCount xs u) * w v l * (allocWeight ps xs *
              listProd ((allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v)))
                (fun z => w z (allocCount xs z))))
          else 0) =
          sumRange (ps.length + 1) (fun l =>
            if l = allocCount xs v then
              f (allocCount xs u) * g l * (w u (allocCount xs u) * w v l * (allocWeight ps xs *
                listProd ((allFins n).filter (fun z => decide (z ≠ u ∧ z ≠ v)))
                  (fun z => w z (allocCount xs z))))
            else 0) := by
        apply sumRange_congr; intro l _
        by_cases hl : l = allocCount xs v
        · subst hl; simp
        · have hne : ¬ (allocCount xs v = l) := fun h => hl h.symm
          simp [hl, hne]
      rw [heq]
      exact sumRange_unique (allocCount xs v) hkv _
    · rw [ite_eq_right hk]
      have hne : ¬ (allocCount xs u = k) := fun h => hk h.symm
      rw [sumRange_congr (g := fun _ => (0 : R)) (fun l _ => by simp [hne])]
      exact sumRange_const_zero _
  rw [sumRange_congr (fun k _ => hinner k), sumRange_unique (allocCount xs u) hku _, hprod_extract xs]
  grind

/-- Express `urnMass ps w` via `rawMarg ps w u`. -/
theorem urnMass_eq_rawMarg {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R) (u : Fin n) :
    urnMass ps w = sumRange (ps.length + 1) (fun k => w u k * rawMarg ps w u k) := by
  dsimp [urnMass, urnExpSum, rawMarg]
  have hstep :
      sumRange (ps.length + 1) (fun k =>
        w u k * listSum (allAllocs ps.length n) (fun xs =>
          if allocCount xs u = k then
            allocWeight ps xs *
              listProd ((allFins n).filter (fun z => decide (z ≠ u))) (fun z => w z (allocCount xs z))
          else 0)) =
      listSum (allAllocs ps.length n) (fun xs =>
        sumRange (ps.length + 1) (fun k =>
          if k = allocCount xs u then
            w u k * (allocWeight ps xs *
              listProd ((allFins n).filter (fun z => decide (z ≠ u))) (fun z => w z (allocCount xs z)))
          else 0)) := by
    have h1 :
        sumRange (ps.length + 1) (fun k =>
          w u k * listSum (allAllocs ps.length n) (fun xs =>
            if allocCount xs u = k then
              allocWeight ps xs *
                listProd ((allFins n).filter (fun z => decide (z ≠ u))) (fun z => w z (allocCount xs z))
            else 0)) =
        sumRange (ps.length + 1) (fun k =>
          listSum (allAllocs ps.length n) (fun xs =>
            if k = allocCount xs u then
              w u k * (allocWeight ps xs *
                listProd ((allFins n).filter (fun z => decide (z ≠ u))) (fun z => w z (allocCount xs z)))
            else 0)) := by
      apply sumRange_congr; intro k _
      rw [← listSum_mul_left]
      apply listSum_congr; intro xs _
      by_cases hk : k = allocCount xs u
      · subst hk; simp
      · have hne : ¬ (allocCount xs u = k) := fun h => hk h.symm
        simp [hk, hne]; grind
    rw [h1]
    exact (listSum_sumRange_comm (allAllocs ps.length n) (ps.length + 1) _).symm
  rw [hstep]
  apply listSum_congr; intro xs hxs
  have hlen : xs.length = ps.length := length_mem_allAllocs hxs
  have hku : allocCount xs u < ps.length + 1 := by have := allocCount_le_length xs u; omega
  rw [sumRange_unique (allocCount xs u) hku _,
      listProd_filter_extract (nodup_allFins n) (mem_allFins u) (fun z => w z (allocCount xs z))]
  grind

/-! ### 3. Headline Consequence: Distinct-Urn Negative Covariance & Exact-Count Regression -/

/-- **Headline Theorem 2 (Zero External Hypotheses): Exact-Count Regression Antitonicity.**
    For any distinct urns `u ≠ v`, any nondecreasing `g : Nat → R`, and any `k1 ≤ k2`:
        `E[g(S_v) | S_u = k2] ≤ E[g(S_v) | S_u = k1]`
    stated in denominator-free unnormalized form over `tiltedJoint`. -/
theorem exact_count_regression_antitone {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (hp : ∀ p ∈ ps, ∀ z, (0 : R) ≤ p z)
    {u v : Fin n} (huv : u ≠ v)
    (hw_nonneg : ∀ k, (0 : R) ≤ w u k ∧ (0 : R) ≤ w v k)
    (hw : ∀ z, z ≠ u → z ≠ v → LogConcaveInterval (w z))
    (g : Nat → R) (hg : ∀ l1 l2, l1 ≤ l2 → l2 ≤ ps.length → g l1 ≤ g l2)
    {k1 k2 : Nat} (hk : k1 ≤ k2) :
    sumRange (ps.length + 1) (fun l => g l * tiltedJoint ps w u v k2 l) *
      sumRange (ps.length + 1) (fun l => tiltedJoint ps w u v k1 l) ≤
    sumRange (ps.length + 1) (fun l => g l * tiltedJoint ps w u v k1 l) *
      sumRange (ps.length + 1) (fun l => tiltedJoint ps w u v k2 l) := by
  apply ordered_2x2_expectation_le (fun l => tiltedJoint ps w u v k1 l)
    (fun l => tiltedJoint ps w u v k2 l) g
  · intro l1 l2 h12 h2; exact hg l1 l2 h12 (by omega)
  · intro l1 l2 h12 _; exact tilted_distinct_urns_2x2_minor ps w hp huv hw_nonneg hw hk h12

/-- **Headline Theorem 3 (Zero External Hypotheses): Distinct-Urn Negative Covariance.**
    For any distinct urns `u ≠ v` and any nondecreasing functions `f, g : Nat → R`:
        `Cov(f(S_u), g(S_v)) ≤ 0`
    in denominator-free unnormalized form (`urnCovNum`). -/
theorem distinct_urns_cov_nonpos {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (hp : ∀ p ∈ ps, ∀ z, (0 : R) ≤ p z)
    {u v : Fin n} (huv : u ≠ v)
    (hw_nonneg : ∀ k, (0 : R) ≤ w u k ∧ (0 : R) ≤ w v k)
    (hw : ∀ z, z ≠ u → z ≠ v → LogConcaveInterval (w z))
    (f g : Nat → R)
    (hf : ∀ k1 k2, k1 ≤ k2 → k2 ≤ ps.length → f k1 ≤ f k2)
    (hg : ∀ l1 l2, l1 ≤ l2 → l2 ≤ ps.length → g l1 ≤ g l2) :
    urnCovNum ps w (fun c => f (c u)) (fun c => g (c v)) ≤ 0 := by
  dsimp [urnCovNum, urnMass]
  have h1 := urnExpSum_pair_eq_tiltedJoint ps w huv f g
  have h2 := urnExpSum_pair_eq_tiltedJoint ps w huv (fun _ => (1 : R)) (fun _ => (1 : R))
  have h3 := urnExpSum_pair_eq_tiltedJoint ps w huv f (fun _ => (1 : R))
  have h4 := urnExpSum_pair_eq_tiltedJoint ps w huv (fun _ => (1 : R)) g
  have h2' : urnExpSum ps w (fun _ => (1 : R)) =
      sumRange (ps.length + 1) (fun k => sumRange (ps.length + 1) (fun l => tiltedJoint ps w u v k l)) := by
    have hmul : (fun c : Fin n → Nat => (1 : R) * 1) = (fun _ => (1 : R)) := by funext _; grind
    rw [← hmul, h2]
    apply sumRange_congr; intro k _; apply sumRange_congr; intro l _; grind
  have h3' : urnExpSum ps w (fun c => f (c u)) =
      sumRange (ps.length + 1) (fun k => sumRange (ps.length + 1) (fun l => f k * tiltedJoint ps w u v k l)) := by
    have hmul : (fun c : Fin n → Nat => f (c u) * 1) = (fun c => f (c u)) := by funext _; grind
    rw [← hmul, h3]
    apply sumRange_congr; intro k _; apply sumRange_congr; intro l _; grind
  have h4' : urnExpSum ps w (fun c => g (c v)) =
      sumRange (ps.length + 1) (fun k => sumRange (ps.length + 1) (fun l => g l * tiltedJoint ps w u v k l)) := by
    have hmul : (fun c : Fin n → Nat => 1 * g (c v)) = (fun c => g (c v)) := by funext _; grind
    rw [← hmul, h4]
    apply sumRange_congr; intro k _; apply sumRange_congr; intro l _; grind
  rw [h1, h2', h3', h4']
  have hle := ordered_2x2_cov_nonpos (n := ps.length + 1) (m := ps.length + 1) (tiltedJoint ps w u v) f g
    (fun k1 k2 h12 h2 => hf k1 k2 h12 (by omega))
    (fun l1 l2 h12 h2 => hg l1 l2 h12 (by omega))
    (fun k1 k2 l1 l2 hk _ hl _ => tilted_distinct_urns_2x2_minor ps w hp huv hw_nonneg hw hk hl)
  grind

/-! ### 4. Exchangeable `m`-Slot Lift & General Collapse Lemma -/

/-- Slot index `(u, j)` inside `Fin (m * n)` (note `m * (n + 1) = m * n + m` definitionally). -/
def slotIdx {m n : Nat} (u : Fin n) (j : Fin m) : Fin (m * n) :=
  ⟨u.val * m + j.val, by
    have hu : u.val + 1 ≤ n := u.isLt
    have hj : j.val < m := j.isLt
    have h1 : (u.val + 1) * m ≤ n * m := Nat.mul_le_mul_right m hu
    rw [Nat.add_mul, Nat.one_mul, Nat.mul_comm n m] at h1
    omega⟩

theorem pos_of_fin_mul {m n : Nat} (i : Fin (m * n)) : 0 < m ∧ 0 < n := by
  have h := i.isLt
  constructor
  · by_cases hm : m = 0
    · subst hm; simp at h
    · omega
  · by_cases hn : n = 0
    · subst hn; simp at h
    · omega

def urnOf {m n : Nat} (i : Fin (m * n)) : Fin n :=
  ⟨i.val / m, Nat.div_lt_of_lt_mul i.isLt⟩

def posOf {m n : Nat} (i : Fin (m * n)) : Fin m :=
  ⟨i.val % m, Nat.mod_lt i.val (pos_of_fin_mul i).1⟩

theorem slotIdx_urnOf_posOf {m n : Nat} (i : Fin (m * n)) :
    slotIdx (urnOf i) (posOf i) = i := by
  apply Fin.ext; dsimp [slotIdx, urnOf, posOf]
  have := Nat.div_add_mod i.val m; rw [Nat.mul_comm] at this; exact this

theorem urnOf_slotIdx {m n : Nat} (u : Fin n) (j : Fin m) :
    urnOf (slotIdx u j) = u := by
  apply Fin.ext; dsimp [urnOf, slotIdx]
  have hm : 0 < m := Nat.lt_of_le_of_lt (Nat.zero_le _) j.isLt
  rw [Nat.mul_comm u.val m, Nat.mul_add_div hm, Nat.div_eq_of_lt j.isLt, Nat.add_zero]

theorem posOf_slotIdx {m n : Nat} (u : Fin n) (j : Fin m) :
    posOf (slotIdx u j) = j := by
  apply Fin.ext; dsimp [posOf, slotIdx]
  rw [Nat.mul_comm u.val m, Nat.mul_add_mod, Nat.mod_eq_of_lt j.isLt]

/-- Number of active slots in urn `u` for a boolean slot configuration `x : Fin (m * n) → Bool`. -/
def slotCount {m n : Nat} (x : Fin (m * n) → Bool) (u : Fin n) : Nat :=
  (allFins m).countP (fun j => x (slotIdx u j))

theorem slotCount_le {m n : Nat} (x : Fin (m * n) → Bool) (u : Fin n) :
    slotCount x u ≤ m := by
  have h := List.countP_le_length (p := fun j : Fin m => x (slotIdx u j)) (l := allFins m)
  have hlen := length_allFins m
  dsimp [slotCount]; omega

/-- Concatenate two boolean configurations `x : Fin A → Bool` and `y : Fin B → Bool`. -/
def appendCfg {A B : Nat} (x : Fin A → Bool) (y : Fin B → Bool) : Fin (A + B) → Bool :=
  fun i => if h : i.val < A then x ⟨i.val, h⟩ else y ⟨i.val - A, by have := i.isLt; omega⟩

theorem listSum_allConfigs_add (A B : Nat) (f : (Fin (A + B) → Bool) → R) :
    listSum (allConfigs (A + B)) f =
    listSum (allConfigs A) (fun x => listSum (allConfigs B) (fun y => f (appendCfg x y))) := by
  induction B with
  | zero =>
    simp only [Nat.add_zero, allConfigs, listSum_cons, listSum_nil]
    apply listSum_congr; intro x _
    have heq : appendCfg x (fun i : Fin 0 => Fin.elim0 i) = x := by
      funext i; dsimp [appendCfg]; split
      · rfl
      · exact absurd i.isLt (by assumption)
    rw [heq]; grind
  | succ B ih =>
    have hsnoc : ∀ (b : Bool) (x : Fin A → Bool) (y : Fin B → Bool),
        snocCfg b (appendCfg x y) = appendCfg x (snocCfg b y) := by
      intro b x y; funext i
      dsimp [snocCfg, appendCfg]
      by_cases h1 : i.val < A + B
      · rw [dite_eq_left h1]
        by_cases h2 : i.val < A
        · simp only [h2, ↓reduceDIte]
        · have hsub : i.val - A < B := by omega
          simp only [h2, hsub, ↓reduceDIte]
      · have hnotA : ¬ (i.val < A) := by omega
        have hnotB : ¬ (i.val - A < B) := by omega
        simp only [h1, hnotA, hnotB, ↓reduceDIte]
    change listSum (allConfigs ((A + B) + 1)) f =
      listSum (allConfigs A) (fun x => listSum (allConfigs (B + 1)) (fun y => f (appendCfg x y)))
    simp only [allConfigs, listSum_append, listSum_map]
    rw [ih (fun z => f (snocCfg false z)), ih (fun z => f (snocCfg true z)), ← listSum_add]
    apply listSum_congr; intro x _
    congr 1
    · apply listSum_congr; intro y _; rw [hsnoc false x y]
    · apply listSum_congr; intro y _; rw [hsnoc true x y]

theorem hammingWeight_appendCfg {A B : Nat} (x : Fin A → Bool) (y : Fin B → Bool) :
    hammingWeight (appendCfg x y) = hammingWeight x + hammingWeight y := by
  induction B with
  | zero =>
    have heq : appendCfg x y = x := by
      funext i; dsimp [appendCfg]; split
      · rfl
      · exact absurd i.isLt (by assumption)
    rw [heq]; simp [hammingWeight, allFins]
  | succ B ih =>
    let y' : Fin B → Bool := fun j => y ⟨j.val, by omega⟩
    have hsnoc : appendCfg x y = snocCfg (y ⟨B, by omega⟩) (appendCfg x y') := by
      funext i; dsimp [appendCfg, snocCfg, y']
      by_cases h1 : i.val < A + B
      · rw [dite_eq_left h1]
      · have hnotA : ¬ (i.val < A) := by omega
        simp only [h1, hnotA, ↓reduceDIte]
        congr 1; apply Fin.ext; dsimp; have := i.isLt; omega
    have hhw_snoc : ∀ {N : Nat} (b : Bool) (z : Fin N → Bool),
        hammingWeight (snocCfg b z) = hammingWeight z + (if b then 1 else 0) := by
      intro N b z
      dsimp [hammingWeight]
      simp only [allFins, List.countP_append, List.countP_map, List.countP_singleton]
      have hpre : List.countP ((fun i => snocCfg b z i) ∘ fun i : Fin N => ⟨i.val, by omega⟩) (allFins N) =
          List.countP (fun i => z i) (allFins N) := by
        congr 1; funext i; dsimp [Function.comp, snocCfg]; split
        · rfl
        · exact absurd i.isLt (by assumption)
      have hlast : snocCfg b z ⟨N, by omega⟩ = b := by
        dsimp [snocCfg]; split
        · omega
        · rfl
      rw [hpre, hlast]
    have hy_snoc : y = snocCfg (y ⟨B, by omega⟩) y' := by
      funext j; dsimp [snocCfg, y']; split
      · rfl
      · congr 1; apply Fin.ext; dsimp; have := j.isLt; omega
    have hy_hw : hammingWeight y = hammingWeight y' + (if y ⟨B, by omega⟩ then 1 else 0) := by
      have h := hhw_snoc (y ⟨B, by omega⟩) y'
      rwa [← hy_snoc] at h
    rw [hsnoc, hhw_snoc, ih y', hy_hw]
    omega

theorem hammingWeight_eq_natSum_slotCount {m n : Nat} (x : Fin (m * n) → Bool) :
    hammingWeight x = natSum (allFins n) (fun u => slotCount x u) := by
  induction n with
  | zero => simp [hammingWeight, allFins, natSum]
  | succ n ih =>
    have hmn : m * (n + 1) = m * n + m := Nat.mul_succ m n
    let xL : Fin (m * n) → Bool := fun i => x ⟨i.val, by have := i.isLt; omega⟩
    let xR : Fin m → Bool := fun j => x ⟨m * n + j.val, by have := j.isLt; omega⟩
    have hx_eq : x = appendCfg xL xR := by
      funext i; dsimp [appendCfg, xL, xR]
      by_cases h : i.val < m * n
      · rw [dite_eq_left h]
      · rw [dite_eq_right h]; congr 1; apply Fin.ext; dsimp; omega
    rw [hx_eq, hammingWeight_appendCfg, ih xL]
    simp only [allFins, natSum_append, natSum_map, natSum_cons, natSum_nil, Nat.add_zero]
    congr 1
    · apply natSum_congr; intro u _
      dsimp [slotCount]; congr 1; funext j
      dsimp [appendCfg, slotIdx, xL]
      have hlt : u.val * m + j.val < m * n := by
        have hu : u.val + 1 ≤ n := u.isLt
        have hj : j.val < m := j.isLt
        have h1 : (u.val + 1) * m ≤ n * m := Nat.mul_le_mul_right m hu
        rw [Nat.add_mul, Nat.one_mul, Nat.mul_comm n m] at h1; omega
      rw [dite_eq_left hlt]
    · dsimp [hammingWeight, slotCount]
      congr 1; funext j
      dsimp [appendCfg, slotIdx]
      have hge : ¬ (n * m + j.val < m * n) := by rw [Nat.mul_comm n m]; omega
      rw [dite_eq_right hge]
      congr 1; apply Fin.ext; dsimp; rw [Nat.mul_comm n m]; omega

/-- Compatibility of a boolean vector `x` with a partial assignment `mask`. -/
def agrees {N : Nat} (mask : Fin N → Option Bool) (x : Fin N → Bool) : Prop :=
  ∀ i : Fin N, match mask i with
    | none => True
    | some b => x i = b

/-- Slice of a global mask `mask : Fin (m * n) → Option Bool` restricted to urn `u`. -/
def urnMask {m n : Nat} (mask : Fin (m * n) → Option Bool) (u : Fin n) : Fin m → Option Bool :=
  fun j => mask (slotIdx u j)

/-- Number of fixed `true` / `false` slots in a single-urn mask `mask_u : Fin m → Option Bool`. -/
def fixedOnes {m : Nat} (mask_u : Fin m → Option Bool) : Nat :=
  (allFins m).countP (fun j => decide (mask_u j = some true))

def fixedZeros {m : Nat} (mask_u : Fin m → Option Bool) : Nat :=
  (allFins m).countP (fun j => decide (mask_u j = some false))

theorem fixedOnes_add_fixedZeros_le {m : Nat} (mask_u : Fin m → Option Bool) :
    fixedOnes mask_u + fixedZeros mask_u ≤ m := by
  have hgen : ∀ (xs : List (Fin m)),
      xs.countP (fun j => decide (mask_u j = some true)) +
      xs.countP (fun j => decide (mask_u j = some false)) ≤ xs.length := by
    intro xs; induction xs with
    | nil => simp
    | cons j js ih =>
      simp only [List.countP_cons, List.length_cons]
      cases mask_u j with
      | none => simp; omega
      | some b => cases b <;> simp <;> omega
  have hlen := length_allFins m
  have := hgen (allFins m)
  dsimp [fixedOnes, fixedZeros]; omega

/-- Combinatorial count of single-urn slot assignments agreeing with `mask_u` and having `c` ones. -/
def singleUrnCount {m : Nat} (mask_u : Fin m → Option Bool) (c : Nat) : Nat :=
  if fixedOnes mask_u ≤ c ∧ c + fixedZeros mask_u ≤ m then
    binom (m - fixedOnes mask_u - fixedZeros mask_u) (c - fixedOnes mask_u)
  else 0

theorem count_single_urn_configs {m : Nat} (mask_u : Fin m → Option Bool) (c : Nat) :
    listSum (allConfigs m) (fun y =>
      if agrees mask_u y ∧ hammingWeight y = c then (1 : R) else 0) =
    natToR (singleUrnCount mask_u c) := by
  induction m generalizing c with
  | zero =>
    simp only [allConfigs, listSum_cons, listSum_nil, singleUrnCount, fixedOnes, fixedZeros,
      allFins, List.countP_nil, hammingWeight]
    cases c with
    | zero =>
      have ha : agrees mask_u (fun i => Fin.elim0 i) := fun i => Fin.elim0 i
      simp [ha, binom, natToR]; grind
    | succ c =>
      simp [natToR]; grind
  | succ m ih =>
    let mask' : Fin m → Option Bool := fun j => mask_u ⟨j.val, by omega⟩
    have hfo : fixedOnes mask_u = fixedOnes mask' + (if mask_u ⟨m, by omega⟩ = some true then 1 else 0) := by
      dsimp [fixedOnes, mask']
      simp only [allFins, List.countP_append, List.countP_map, List.countP_singleton]
      have h1 : List.countP ((fun j => decide (mask_u j = some true)) ∘ fun j : Fin m => ⟨j.val, by omega⟩) (allFins m) =
          List.countP (fun j => decide (mask_u ⟨j.val, by omega⟩ = some true)) (allFins m) := rfl
      rw [h1]
      cases mask_u ⟨m, by omega⟩ with
      | none => simp
      | some b => cases b <;> simp
    have hfz : fixedZeros mask_u = fixedZeros mask' + (if mask_u ⟨m, by omega⟩ = some false then 1 else 0) := by
      dsimp [fixedZeros, mask']
      simp only [allFins, List.countP_append, List.countP_map, List.countP_singleton]
      have h1 : List.countP ((fun j => decide (mask_u j = some false)) ∘ fun j : Fin m => ⟨j.val, by omega⟩) (allFins m) =
          List.countP (fun j => decide (mask_u ⟨j.val, by omega⟩ = some false)) (allFins m) := rfl
      rw [h1]
      cases mask_u ⟨m, by omega⟩ with
      | none => simp
      | some b => cases b <;> simp
    have hle' := fixedOnes_add_fixedZeros_le mask'
    have hhw : ∀ (b : Bool) (y : Fin m → Bool),
        hammingWeight (snocCfg b y) = hammingWeight y + (if b then 1 else 0) := by
      intro b y; dsimp [hammingWeight]
      simp only [allFins, List.countP_append, List.countP_map, List.countP_singleton]
      have hpre : List.countP ((fun i => snocCfg b y i) ∘ fun i : Fin m => ⟨i.val, by omega⟩) (allFins m) =
          List.countP (fun i => y i) (allFins m) := by
        congr 1; funext i; dsimp [Function.comp, snocCfg]; split
        · rfl
        · exact absurd i.isLt (by assumption)
      have hlast : snocCfg b y ⟨m, by omega⟩ = b := by
        dsimp [snocCfg]; split
        · omega
        · rfl
      rw [hpre, hlast]
    have hag : ∀ (b : Bool) (y : Fin m → Bool),
        agrees mask_u (snocCfg b y) ↔
        (agrees mask' y ∧ match mask_u ⟨m, by omega⟩ with | none => True | some b0 => b = b0) := by
      intro b y; constructor
      · intro h
        refine ⟨fun j => ?_, ?_⟩
        · have hj := h ⟨j.val, by omega⟩
          dsimp [snocCfg, mask'] at hj ⊢
          rwa [ite_eq_left j.isLt] at hj
        · have hm := h ⟨m, by omega⟩
          dsimp [snocCfg] at hm
          rwa [dite_eq_right (by omega : ¬ (m < m))] at hm
      · intro ⟨h1, h2⟩ i
        by_cases hi : i.val < m
        · have hj := h1 ⟨i.val, hi⟩
          dsimp [snocCfg, mask'] at hj ⊢
          rwa [dite_eq_left hi]
        · have heq : i = ⟨m, by omega⟩ := Fin.ext (by have := i.isLt; dsimp; omega)
          rw [heq]; dsimp [snocCfg]
          rwa [dite_eq_right (by omega : ¬ (m < m))]
    have hif_FT : (if (some false : Option Bool) = some true then 1 else 0) = 0 := rfl
    have hif_FF : (if (some false : Option Bool) = some false then 1 else 0) = 1 := rfl
    have hif_TT : (if (some true : Option Bool) = some true then 1 else 0) = 1 := rfl
    have hif_TF : (if (some true : Option Bool) = some false then 1 else 0) = 0 := rfl
    have hif_NT : (if (none : Option Bool) = some true then 1 else 0) = 0 := rfl
    have hif_NF : (if (none : Option Bool) = some false then 1 else 0) = 0 := rfl
    have hb0 : ∀ N, binom N 0 = 1 := fun N => by cases N <;> rfl
    simp only [allConfigs, listSum_append, listSum_map]
    cases hlast : mask_u ⟨m, by omega⟩ with
    | some b0 =>
      cases b0 with
      | false =>
        have hF : listSum (allConfigs m) (fun y =>
            if agrees mask_u (snocCfg false y) ∧ hammingWeight (snocCfg false y) = c then (1 : R) else 0) =
            natToR (singleUrnCount mask' c) := by
          rw [← ih mask' c]
          apply listSum_congr; intro y _
          have hiff : (agrees mask_u (snocCfg false y) ∧ hammingWeight (snocCfg false y) = c) ↔
              (agrees mask' y ∧ hammingWeight y = c) := by
            rw [hag false y, hlast, hhw false y]; simp
          by_cases h : agrees mask' y ∧ hammingWeight y = c
          · rw [ite_eq_left (hiff.mpr h), ite_eq_left h]
          · have h' : ¬ (agrees mask_u (snocCfg false y) ∧ hammingWeight (snocCfg false y) = c) :=
              fun hp => h (hiff.mp hp)
            rw [ite_eq_right h', ite_eq_right h]
        have hT : listSum (allConfigs m) (fun y =>
            if agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = c then (1 : R) else 0) = 0 := by
          have hz : ∀ y ∈ allConfigs m,
              (if agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = c then (1 : R) else 0) = 0 := by
            intro y _
            have hnot : ¬ (agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = c) := by
              intro ⟨ha, _⟩; have := (hag true y).mp ha; rw [hlast] at this; exact Bool.noConfusion this.2
            rw [ite_eq_right hnot]
          rw [listSum_congr hz, listSum_zero]
        rw [hF, hT]
        have hsc : singleUrnCount mask' c = singleUrnCount mask_u c := by
          dsimp [singleUrnCount]; rw [hfo, hfz, hlast, hif_FT, hif_FF, Nat.add_zero]
          have hsub : m + 1 - fixedOnes mask' - (fixedZeros mask' + 1) = m - fixedOnes mask' - fixedZeros mask' := by omega
          by_cases hcond : fixedOnes mask' ≤ c ∧ c + fixedZeros mask' ≤ m
          · have hcond' : fixedOnes mask' ≤ c ∧ c + (fixedZeros mask' + 1) ≤ m + 1 := by omega
            rw [ite_eq_left hcond, ite_eq_left hcond', hsub]
          · have hcond' : ¬ (fixedOnes mask' ≤ c ∧ c + (fixedZeros mask' + 1) ≤ m + 1) := by omega
            rw [ite_eq_right hcond, ite_eq_right hcond']
        rw [hsc]; grind
      | true =>
        have hF : listSum (allConfigs m) (fun y =>
            if agrees mask_u (snocCfg false y) ∧ hammingWeight (snocCfg false y) = c then (1 : R) else 0) = 0 := by
          have hz : ∀ y ∈ allConfigs m,
              (if agrees mask_u (snocCfg false y) ∧ hammingWeight (snocCfg false y) = c then (1 : R) else 0) = 0 := by
            intro y _
            have hnot : ¬ (agrees mask_u (snocCfg false y) ∧ hammingWeight (snocCfg false y) = c) := by
              intro ⟨ha, _⟩; have := (hag false y).mp ha; rw [hlast] at this; exact Bool.noConfusion this.2
            rw [ite_eq_right hnot]
          rw [listSum_congr hz, listSum_zero]
        rw [hF]
        cases c with
        | zero =>
          have hT : listSum (allConfigs m) (fun y =>
              if agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = 0 then (1 : R) else 0) = 0 := by
            have hz : ∀ y ∈ allConfigs m,
                (if agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = 0 then (1 : R) else 0) = 0 := by
              intro y _
              have hnot : ¬ (agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = 0) := by
                intro ⟨_, hw⟩; rw [hhw true y] at hw; simp at hw
              rw [ite_eq_right hnot]
            rw [listSum_congr hz, listSum_zero]
          have hsc : singleUrnCount mask_u 0 = 0 := by
            dsimp [singleUrnCount]; rw [hfo, hlast, hif_TT]; simp
          rw [hT, hsc, natToR_zero]; grind
        | succ c =>
          have hT : listSum (allConfigs m) (fun y =>
              if agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = c + 1 then (1 : R) else 0) =
              natToR (singleUrnCount mask' c) := by
            rw [← ih mask' c]
            apply listSum_congr; intro y _
            have hiff : (agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = c + 1) ↔
                (agrees mask' y ∧ hammingWeight y = c) := by
              rw [hag true y, hlast, hhw true y]; simp
            by_cases h : agrees mask' y ∧ hammingWeight y = c
            · rw [ite_eq_left (hiff.mpr h), ite_eq_left h]
            · have h' : ¬ (agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = c + 1) :=
                fun hp => h (hiff.mp hp)
              rw [ite_eq_right h', ite_eq_right h]
          rw [hT]
          have hsc : singleUrnCount mask' c = singleUrnCount mask_u (c + 1) := by
            have hfo' : fixedOnes mask_u = fixedOnes mask' + 1 := by rw [hfo, hlast, hif_TT]
            have hfz' : fixedZeros mask_u = fixedZeros mask' := by rw [hfz, hlast, hif_TF, Nat.add_zero]
            dsimp [singleUrnCount]; rw [hfo', hfz']
            have hsub1 : m + 1 - (fixedOnes mask' + 1) - fixedZeros mask' = m - fixedOnes mask' - fixedZeros mask' := by omega
            have hsub2 : c + 1 - (fixedOnes mask' + 1) = c - fixedOnes mask' := by omega
            split
            · split
              · rw [hsub1, hsub2]
              · omega
            · split
              · omega
              · rfl
          rw [hsc]; grind
    | none =>
      have hF : listSum (allConfigs m) (fun y =>
          if agrees mask_u (snocCfg false y) ∧ hammingWeight (snocCfg false y) = c then (1 : R) else 0) =
          natToR (singleUrnCount mask' c) := by
        rw [← ih mask' c]
        apply listSum_congr; intro y _
        have hiff : (agrees mask_u (snocCfg false y) ∧ hammingWeight (snocCfg false y) = c) ↔
            (agrees mask' y ∧ hammingWeight y = c) := by
          rw [hag false y, hlast, hhw false y]; simp
        by_cases h : agrees mask' y ∧ hammingWeight y = c
        · rw [ite_eq_left (hiff.mpr h), ite_eq_left h]
        · have h' : ¬ (agrees mask_u (snocCfg false y) ∧ hammingWeight (snocCfg false y) = c) :=
            fun hp => h (hiff.mp hp)
          rw [ite_eq_right h', ite_eq_right h]
      rw [hF]
      cases c with
      | zero =>
        have hT : listSum (allConfigs m) (fun y =>
            if agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = 0 then (1 : R) else 0) = 0 := by
          have hz : ∀ y ∈ allConfigs m,
              (if agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = 0 then (1 : R) else 0) = 0 := by
            intro y _
            have hnot : ¬ (agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = 0) := by
              intro ⟨_, hw⟩; rw [hhw true y] at hw; simp at hw
            rw [ite_eq_right hnot]
          rw [listSum_congr hz, listSum_zero]
        rw [hT]
        have hsc : singleUrnCount mask' 0 = singleUrnCount mask_u 0 := by
          dsimp [singleUrnCount]; rw [hfo, hfz, hlast, hif_NT, hif_NF]
          simp only [Nat.add_zero, Nat.zero_sub, Nat.zero_add]
          by_cases h0 : fixedOnes mask' = 0
          · have h1 : fixedOnes mask' ≤ 0 ∧ fixedZeros mask' ≤ m := by omega
            have h2 : fixedOnes mask' ≤ 0 ∧ fixedZeros mask' ≤ m + 1 := by omega
            rw [ite_eq_left h1, ite_eq_left h2, hb0, hb0]
          · have h1 : ¬ (fixedOnes mask' ≤ 0 ∧ fixedZeros mask' ≤ m) := by omega
            have h2 : ¬ (fixedOnes mask' ≤ 0 ∧ fixedZeros mask' ≤ m + 1) := by omega
            rw [ite_eq_right h1, ite_eq_right h2]
        rw [hsc]; grind
      | succ c =>
        have hT : listSum (allConfigs m) (fun y =>
            if agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = c + 1 then (1 : R) else 0) =
            natToR (singleUrnCount mask' c) := by
          rw [← ih mask' c]
          apply listSum_congr; intro y _
          have hiff : (agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = c + 1) ↔
              (agrees mask' y ∧ hammingWeight y = c) := by
            rw [hag true y, hlast, hhw true y]; simp
          by_cases h : agrees mask' y ∧ hammingWeight y = c
          · rw [ite_eq_left (hiff.mpr h), ite_eq_left h]
          · have h' : ¬ (agrees mask_u (snocCfg true y) ∧ hammingWeight (snocCfg true y) = c + 1) :=
              fun hp => h (hiff.mp hp)
            rw [ite_eq_right h', ite_eq_right h]
        rw [hT, ← natToR_add]
        congr 1
        dsimp [singleUrnCount]
        simp only [hfo, hfz, hlast, hif_NT, hif_NF, Nat.add_zero]
        have hM1 : m + 1 - fixedOnes mask' - fixedZeros mask' = (m - fixedOnes mask' - fixedZeros mask') + 1 := by omega
        by_cases h1 : fixedOnes mask' ≤ c + 1 ∧ c + 1 + fixedZeros mask' ≤ m + 1
        · rw [ite_eq_left h1, hM1]
          by_cases ha_eq : c + 1 = fixedOnes mask'
          · have hc1 : ¬ (fixedOnes mask' ≤ c ∧ c + fixedZeros mask' ≤ m) := by omega
            have hc2 : fixedOnes mask' ≤ c + 1 ∧ c + 1 + fixedZeros mask' ≤ m := by omega
            have hzero : c + 1 - fixedOnes mask' = 0 := by omega
            rw [ite_eq_left hc2, ite_eq_right hc1, hzero, Nat.add_zero, hb0, hb0]
          · have ha_le : fixedOnes mask' ≤ c := by omega
            have hsub : c + 1 - fixedOnes mask' = (c - fixedOnes mask') + 1 := by omega
            by_cases htop : c + 1 + fixedZeros mask' ≤ m
            · have hc2 : fixedOnes mask' ≤ c ∧ c + fixedZeros mask' ≤ m := by omega
              have hc3 : fixedOnes mask' ≤ c + 1 ∧ c + 1 + fixedZeros mask' ≤ m := by omega
              rw [ite_eq_left hc3, ite_eq_left hc2, hsub]
              simp only [binom]; omega
            · have hc2 : fixedOnes mask' ≤ c ∧ c + fixedZeros mask' ≤ m := by omega
              have hc3 : ¬ (fixedOnes mask' ≤ c + 1 ∧ c + 1 + fixedZeros mask' ≤ m) := by omega
              have hcm : c - fixedOnes mask' = m - fixedOnes mask' - fixedZeros mask' := by omega
              rw [ite_eq_right hc3, ite_eq_left hc2, hsub, hcm, Nat.zero_add]
              have hbself : ∀ k, binom k k = 1 := by
                intro k; induction k with
                | zero => rfl
                | succ k ihk =>
                  simp only [binom, ihk]
                  have hbgt : ∀ n j, n < j → binom n j = 0 := by
                    intro n; induction n with
                    | zero => intro j hj; cases j with | zero => omega | succ _ => rfl
                    | succ n ihn =>
                      intro j hj; cases j with
                      | zero => omega
                      | succ j => simp only [binom, ihn j (by omega), ihn (j + 1) (by omega)]
                  rw [hbgt k (k + 1) (by omega)]
              rw [hbself, hbself]
        · have hc1 : ¬ (fixedOnes mask' ≤ c + 1 ∧ c + 1 + fixedZeros mask' ≤ m) := by omega
          have hc2 : ¬ (fixedOnes mask' ≤ c ∧ c + fixedZeros mask' ≤ m) := by omega
          rw [ite_eq_right h1, ite_eq_right hc1, ite_eq_right hc2]

/-- Multi-urn configuration count factors as a product over all urns `u : Fin n`. -/
theorem count_multi_urn_configs {m n : Nat} (mask : Fin (m * n) → Option Bool) (c : Fin n → Nat) :
    listSum (allConfigs (m * n)) (fun x =>
      if agrees mask x ∧ (∀ u : Fin n, slotCount x u = c u) then (1 : R) else 0) =
    listProd (allFins n) (fun u => natToR (singleUrnCount (urnMask mask u) (c u))) := by
  induction n with
  | zero =>
    simp only [Nat.mul_zero, allConfigs, listSum_cons, listSum_nil, allFins, listProd_nil]
    have h1 : agrees mask (fun i : Fin 0 => Fin.elim0 i) ∧
        ∀ u : Fin 0, slotCount (m := m) (n := 0) (fun i : Fin 0 => Fin.elim0 i) u = c u :=
      ⟨fun i => Fin.elim0 i, fun u => Fin.elim0 u⟩
    rw [ite_eq_left h1]; grind
  | succ n ih =>
    have hmn : m * (n + 1) = m * n + m := Nat.mul_succ m n
    let maskL : Fin (m * n) → Option Bool := fun i => mask ⟨i.val, by have := i.isLt; omega⟩
    let maskR : Fin m → Option Bool := fun j => mask ⟨m * n + j.val, by have := j.isLt; omega⟩
    let cL : Fin n → Nat := fun u => c ⟨u.val, by omega⟩
    have hsplit : ∀ (x : Fin (m * n) → Bool) (y : Fin m → Bool),
        (agrees mask (appendCfg x y) ∧ ∀ u : Fin (n + 1), slotCount (appendCfg x y) u = c u) ↔
        ((agrees maskL x ∧ ∀ u : Fin n, slotCount x u = cL u) ∧
         (agrees maskR y ∧ hammingWeight y = c ⟨n, by omega⟩)) := by
      intro x y
      have hscL : ∀ u : Fin n, slotCount (appendCfg x y) ⟨u.val, Nat.lt_succ_of_lt u.isLt⟩ = slotCount x u := by
        intro u; dsimp [slotCount]; congr 1; funext j
        dsimp [appendCfg, slotIdx]
        have hlt : u.val * m + j.val < m * n := by
          have hu : u.val + 1 ≤ n := u.isLt
          have hj : j.val < m := j.isLt
          have h1 : (u.val + 1) * m ≤ n * m := Nat.mul_le_mul_right m hu
          rw [Nat.add_mul, Nat.one_mul, Nat.mul_comm n m] at h1; omega
        rw [dite_eq_left hlt]
      have hscR : slotCount (n := n + 1) (appendCfg x y) ⟨n, Nat.lt_succ_self n⟩ = hammingWeight y := by
        dsimp [slotCount, hammingWeight]; congr 1; funext j
        dsimp [appendCfg, slotIdx]
        have hge : ¬ (n * m + j.val < m * n) := by rw [Nat.mul_comm n m]; omega
        rw [dite_eq_right hge]; congr 1; apply Fin.ext; dsimp; rw [Nat.mul_comm n m]; omega
      constructor
      · intro ⟨hag, hsc⟩
        refine ⟨⟨fun i => ?_, fun u => ?_⟩, ⟨fun j => ?_, ?_⟩⟩
        · have hi := hag ⟨i.val, by have := i.isLt; omega⟩
          dsimp [appendCfg] at hi; rw [dite_eq_left i.isLt] at hi; exact hi
        · rw [← hscL u]; exact hsc ⟨u.val, by omega⟩
        · have hj := hag ⟨m * n + j.val, by have := j.isLt; omega⟩
          dsimp [appendCfg] at hj; rw [dite_eq_right (by omega)] at hj
          have hsub : m * n + j.val - m * n = j.val := by omega
          simpa [hsub] using hj
        · rw [← hscR]; exact hsc ⟨n, by omega⟩
      · intro ⟨⟨hagL, hscL'⟩, ⟨hagR, hhwR⟩⟩
        refine ⟨fun i => ?_, fun u => ?_⟩
        · dsimp [appendCfg]
          by_cases hi : i.val < m * n
          · rw [dite_eq_left hi]; exact hagL ⟨i.val, hi⟩
          · rw [dite_eq_right hi]
            have hlt : i.val - m * n < m := by have := i.isLt; omega
            have hj := hagR ⟨i.val - m * n, hlt⟩
            have heq : (⟨m * n + (i.val - m * n), by omega⟩ : Fin (m * (n + 1))) = i :=
              Fin.ext (by dsimp; omega)
            dsimp [maskR] at hj; rw [heq] at hj; exact hj
        · by_cases hu : u.val < n
          · have heq : u = ⟨u.val, by omega⟩ := Fin.ext rfl
            rw [heq, hscL ⟨u.val, hu⟩]; exact hscL' ⟨u.val, hu⟩
          · have heq : u = ⟨n, by omega⟩ := Fin.ext (by have := u.isLt; dsimp; omega)
            rw [heq, hscR]; exact hhwR
    change listSum (allConfigs (m * n + m)) _ = _
    rw [listSum_allConfigs_add (m * n) m]
    have hfactor :
        listSum (allConfigs (m * n)) (fun x =>
          listSum (allConfigs m) (fun y =>
            if agrees mask (appendCfg x y) ∧ ∀ u : Fin (n + 1), slotCount (appendCfg x y) u = c u then (1 : R) else 0)) =
        listSum (allConfigs (m * n)) (fun x =>
          (if agrees maskL x ∧ ∀ u : Fin n, slotCount x u = cL u then (1 : R) else 0) *
          listSum (allConfigs m) (fun y =>
            if agrees maskR y ∧ hammingWeight y = c ⟨n, by omega⟩ then (1 : R) else 0)) := by
      apply listSum_congr; intro x _
      rw [← listSum_mul_left]
      apply listSum_congr; intro y _
      by_cases h1 : agrees maskL x ∧ ∀ u : Fin n, slotCount x u = cL u <;>
      by_cases h2 : agrees maskR y ∧ hammingWeight y = c ⟨n, by omega⟩
      · have h12 := (hsplit x y).mpr ⟨h1, h2⟩
        simp only [h1, h2, h12, and_self, ↓reduceIte]; grind
      · have hnot : ¬ (agrees mask (appendCfg x y) ∧ ∀ u : Fin (n + 1), slotCount (appendCfg x y) u = c u) :=
          fun h => h2 ((hsplit x y).mp h).2
        simp only [h1, h2, hnot, ↓reduceIte]; grind
      · have hnot : ¬ (agrees mask (appendCfg x y) ∧ ∀ u : Fin (n + 1), slotCount (appendCfg x y) u = c u) :=
          fun h => h1 ((hsplit x y).mp h).1
        simp only [h1, h2, hnot, ↓reduceIte]; grind
      · have hnot : ¬ (agrees mask (appendCfg x y) ∧ ∀ u : Fin (n + 1), slotCount (appendCfg x y) u = c u) :=
          fun h => h1 ((hsplit x y).mp h).1
        simp only [h1, h2, hnot, ↓reduceIte]; grind
    rw [hfactor, listSum_mul_right, ih maskL cL, count_single_urn_configs maskR (c ⟨n, by omega⟩)]
    simp only [allFins, listProd_append, listProd_map, listProd_cons, listProd_nil]
    have hL_eq : listProd (allFins n) (fun u => natToR (R := R) (singleUrnCount (urnMask maskL u) (cL u))) =
        listProd (allFins n) (fun u => natToR (R := R) (singleUrnCount (urnMask mask ⟨u.val, by omega⟩) (c ⟨u.val, by omega⟩))) := by
      apply listProd_congr; intro u _
      have hm_eq : urnMask maskL u = urnMask mask ⟨u.val, by omega⟩ := by
        funext j; rfl
      rw [hm_eq]
    have hR_eq : maskR = urnMask mask ⟨n, by omega⟩ := by
      funext j; dsimp [maskR, urnMask, slotIdx]; congr 1; apply Fin.ext; dsimp; rw [Nat.mul_comm]
    rw [hL_eq, hR_eq]; grind

/-- Raw probability weight of exact urn-count vector `c : Fin n → Nat`. -/
def rawCountProb {n : Nat} (ps : List (Fin n → R)) (c : Fin n → Nat) : R :=
  listSum (allAllocs ps.length n) (fun xs =>
    if ∀ u : Fin n, allocCount xs u = c u then allocWeight ps xs else 0)

/-- Exchangeable `m`-slot lift measure on `{0, 1}^{m * n}`. -/
def slotMeasure {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (x : Fin (ps.length * n) → Bool) : R :=
  rawCountProb ps (slotCount x) *
    listProd (allFins n) (fun u => w u (slotCount x u) / natToR (binom ps.length (slotCount x u)))

/-- Conditioned `m`-slot lift measure under a partial slot assignment `mask`. -/
noncomputable def condSlotMeasure {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (mask : Fin (ps.length * n) → Option Bool) (x : Fin (ps.length * n) → Bool) : R :=
  if agrees mask x then slotMeasure ps w x else 0

/-- Effective urn tilt induced by conditioning slots on `mask`. -/
def effTilt (m : Nat) {n : Nat} (w : Fin n → Nat → R)
    (mask : Fin (m * n) → Option Bool) (u : Fin n) (k : Nat) : R :=
  if k ≤ m then (w u k / natToR (binom m k)) * natToR (singleUrnCount (urnMask mask u) k) else 0

theorem effTilt_logConcave (m : Nat) {n : Nat} {w : Fin n → Nat → R}
    (hw : ∀ u, LogConcaveInterval (w u)) (mask : Fin (m * n) → Option Bool) (u : Fin n) :
    LogConcaveInterval (effTilt m w mask u) := by
  let a := fixedOnes (urnMask mask u)
  let d := fixedZeros (urnMask mask u)
  have had : a + d ≤ m := fixedOnes_add_fixedZeros_le (urnMask mask u)
  have hfall_pos : 0 < fall m (a + d) := by
    rw [← fallingFact_eq_fall]; exact fallingFact_pos_of_le had
  have hden_pos : (0 : R) < natToR (fall m (a + d)) := natToR_pos hfall_pos
  have heq : effTilt m w mask u =
      fun k => ((1 : R) / natToR (fall m (a + d))) *
        (w u k * (natToR (fallingFact k a) * (if k ≤ m then natToR (fallingFact (m - k) d) else 0))) := by
    funext k
    dsimp [effTilt]
    by_cases hkm : k ≤ m
    · rw [ite_eq_left hkm, ite_eq_left hkm]
      have hb_pos : (0 : R) < natToR (binom m k) := natToR_pos (binom_pos_of_le hkm)
      dsimp [singleUrnCount]
      by_cases hcond : a ≤ k ∧ k + d ≤ m
      · rw [ite_eq_left hcond]
        have hid := binom_fallingFact_identity hcond.1 hcond.2
        have hcast : natToR (R := R) (binom (m - a - d) (k - a)) * natToR (fall m (a + d)) =
            natToR (binom m k) * natToR (fall k a) * natToR (fall (m - k) d) := by
          rw [← natToR_mul, ← natToR_mul, ← natToR_mul, hid]
        rw [fallingFact_eq_fall k a, fallingFact_eq_fall (m - k) d]
        have h1 : natToR (R := R) (binom m k) ≠ 0 := by grind
        have h2 : natToR (R := R) (fall m (a + d)) ≠ 0 := by grind
        -- Multiply both sides by `natToR (binom m k) * natToR (fall m (a + d))`
        have hclear :
            ((w u k / natToR (binom m k)) * natToR (binom (m - a - d) (k - a))) *
              (natToR (binom m k) * natToR (fall m (a + d))) =
            (((1 : R) / natToR (fall m (a + d))) *
              (w u k * (natToR (fall k a) * natToR (fall (m - k) d)))) *
              (natToR (binom m k) * natToR (fall m (a + d))) := by
          have hl : ((w u k / natToR (binom m k)) * natToR (binom (m - a - d) (k - a))) *
              (natToR (binom m k) * natToR (fall m (a + d))) =
              w u k * (natToR (binom (m - a - d) (k - a)) * natToR (fall m (a + d))) := by grind
          have hr : (((1 : R) / natToR (fall m (a + d))) *
              (w u k * (natToR (fall k a) * natToR (fall (m - k) d)))) *
              (natToR (binom m k) * natToR (fall m (a + d))) =
              w u k * (natToR (binom m k) * natToR (fall k a) * natToR (fall (m - k) d)) := by grind
          rw [hl, hr, hcast]
        have hne : natToR (R := R) (binom m k) * natToR (fall m (a + d)) ≠ 0 := by
          have := mul_pos hb_pos hden_pos; grind
        grind
      · rw [ite_eq_right hcond, natToR_zero]
        by_cases hka : k < a
        · rw [fallingFact_eq_zero_of_lt hka, natToR_zero]; grind
        · have hkd : m - k < d := by omega
          rw [fallingFact_eq_zero_of_lt hkd, natToR_zero]; grind
    · rw [ite_eq_right hkm, ite_eq_right hkm]; grind
  rw [heq]
  exact (LogConcaveInterval.mul (hw u) (LogConcaveInterval.slotLikelihood m a d)).scale
    (div_nonneg (by grind) hden_pos)

/-- **Master Slot-Collapse Lemma:**
    For any partial slot assignment `mask` and any urn-count functional `F : (Fin n → Nat) → R`,
    the unnormalized expectation of `F (slotCount x)` under `condSlotMeasure ps w mask` equals
    `urnExpSum ps (effTilt ps.length w mask) F`. -/
theorem slot_collapse {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (mask : Fin (ps.length * n) → Option Bool) (F : (Fin n → Nat) → R) :
    expSum (condSlotMeasure ps w mask) (fun x => F (slotCount x)) =
    urnExpSum ps (effTilt ps.length w mask) F := by
  dsimp [expSum, condSlotMeasure, slotMeasure, rawCountProb, urnExpSum]
  have h1 :
      listSum (allConfigs (ps.length * n)) (fun x =>
        F (slotCount x) * (if agrees mask x then
          listSum (allAllocs ps.length n) (fun xs =>
            if ∀ u, allocCount xs u = slotCount x u then allocWeight ps xs else 0) *
          listProd (allFins n) (fun u => w u (slotCount x u) / natToR (binom ps.length (slotCount x u)))
        else 0)) =
      listSum (allConfigs (ps.length * n)) (fun x =>
        listSum (allAllocs ps.length n) (fun xs =>
          if agrees mask x ∧ ∀ u, slotCount x u = allocCount xs u then
            F (allocCount xs) * allocWeight ps xs *
              listProd (allFins n) (fun u => w u (allocCount xs u) / natToR (binom ps.length (allocCount xs u)))
          else 0)) := by
    apply listSum_congr; intro x _
    by_cases hag : agrees mask x
    · rw [ite_eq_left hag, ← listSum_mul_right, ← listSum_mul_left]
      apply listSum_congr; intro xs _
      by_cases hcnt : ∀ u, slotCount x u = allocCount xs u
      · have hcnt' : ∀ u, allocCount xs u = slotCount x u := fun u => (hcnt u).symm
        have hfun : slotCount x = allocCount xs := funext hcnt
        rw [ite_eq_left hcnt', ite_eq_left ⟨hag, hcnt⟩, hfun]; grind
      · have hcnt' : ¬ ∀ u, allocCount xs u = slotCount x u := fun h => hcnt (fun u => (h u).symm)
        have hnot : ¬ (agrees mask x ∧ ∀ u, slotCount x u = allocCount xs u) := fun h => hcnt h.2
        rw [ite_eq_right hcnt', ite_eq_right hnot]; grind
    · rw [ite_eq_right hag]
      have hz : ∀ xs ∈ allAllocs ps.length n,
          (if agrees mask x ∧ ∀ u, slotCount x u = allocCount xs u then
            F (allocCount xs) * allocWeight ps xs *
              listProd (allFins n) (fun u => w u (allocCount xs u) / natToR (binom ps.length (allocCount xs u)))
          else 0) = 0 := by
        intro xs _; simp [hag]
      rw [listSum_congr hz, listSum_zero]; grind
  rw [h1, listSum_comm]
  apply listSum_congr; intro xs hxs
  have hlen : xs.length = ps.length := length_mem_allAllocs hxs
  have hpull :
      listSum (allConfigs (ps.length * n)) (fun x =>
        if agrees mask x ∧ ∀ u, slotCount x u = allocCount xs u then
          F (allocCount xs) * allocWeight ps xs *
            listProd (allFins n) (fun u => w u (allocCount xs u) / natToR (binom ps.length (allocCount xs u)))
        else 0) =
      (F (allocCount xs) * allocWeight ps xs *
        listProd (allFins n) (fun u => w u (allocCount xs u) / natToR (binom ps.length (allocCount xs u)))) *
      listSum (allConfigs (ps.length * n)) (fun x =>
        if agrees mask x ∧ ∀ u, slotCount x u = allocCount xs u then (1 : R) else 0) := by
    rw [← listSum_mul_left]
    apply listSum_congr; intro x _
    split <;> grind
  rw [hpull, count_multi_urn_configs mask (allocCount xs)]
  have hprod :
      listProd (allFins n) (fun u => w u (allocCount xs u) / natToR (binom ps.length (allocCount xs u))) *
      listProd (allFins n) (fun u => natToR (singleUrnCount (urnMask mask u) (allocCount xs u))) =
      listProd (allFins n) (fun u => effTilt ps.length w mask u (allocCount xs u)) := by
    rw [← listProd_mul]
    apply listProd_congr; intro u _
    have hle : allocCount xs u ≤ ps.length := by have := allocCount_le_length xs u; omega
    dsimp [effTilt]; rw [ite_eq_left hle]
  have hassoc :
      F (allocCount xs) * allocWeight ps xs *
        listProd (allFins n) (fun u => w u (allocCount xs u) / natToR (binom ps.length (allocCount xs u))) *
        listProd (allFins n) (fun u => natToR (singleUrnCount (urnMask mask u) (allocCount xs u))) =
      F (allocCount xs) * (allocWeight ps xs *
        (listProd (allFins n) (fun u => w u (allocCount xs u) / natToR (binom ps.length (allocCount xs u))) *
         listProd (allFins n) (fun u => natToR (singleUrnCount (urnMask mask u) (allocCount xs u))))) := by grind
  rw [hassoc, hprod]

/-- Unconditioned slot measure collapses directly to `urnExpSum ps w`. -/
theorem slot_collapse_uncond {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (F : (Fin n → Nat) → R) :
    expSum (slotMeasure ps w) (fun x => F (slotCount x)) = urnExpSum ps w F := by
  have hcond : slotMeasure ps w = condSlotMeasure ps w (fun _ => none) := by
    funext x; dsimp [condSlotMeasure]
    have hag : agrees (fun _ : Fin (ps.length * n) => (none : Option Bool)) x := fun _ => trivial
    rw [ite_eq_left hag]
  rw [hcond, slot_collapse ps w (fun _ => none) F]
  dsimp [urnExpSum]
  apply listSum_congr; intro xs hxs
  have hlen : xs.length = ps.length := length_mem_allAllocs hxs
  congr 1; congr 1
  apply listProd_congr; intro u _
  have hle : allocCount xs u ≤ ps.length := by have := allocCount_le_length xs u; omega
  have hfo : fixedOnes (urnMask (fun _ : Fin (ps.length * n) => (none : Option Bool)) u) = 0 := by
    dsimp [fixedOnes, urnMask]
    have hz : ∀ ls : List (Fin ps.length), ls.countP (fun _ => false) = 0 := by
      intro ls; induction ls with | nil => rfl | cons _ _ ih => simp [ih]
    simp [hz]
  have hfz : fixedZeros (urnMask (fun _ : Fin (ps.length * n) => (none : Option Bool)) u) = 0 := by
    dsimp [fixedZeros, urnMask]
    have hz : ∀ ls : List (Fin ps.length), ls.countP (fun _ => false) = 0 := by
      intro ls; induction ls with | nil => rfl | cons _ _ ih => simp [ih]
    simp [hz]
  dsimp [effTilt, singleUrnCount]
  rw [ite_eq_left hle, hfo, hfz]
  have hcond_le : 0 ≤ allocCount xs u ∧ allocCount xs u + 0 ≤ ps.length := by omega
  rw [ite_eq_left hcond_le]
  simp only [Nat.sub_zero]
  have hbpos : (0 : R) < natToR (binom ps.length (allocCount xs u)) :=
    natToR_pos (binom_pos_of_le hle)
  have hbne : natToR (R := R) (binom ps.length (allocCount xs u)) ≠ 0 := by grind
  grind

/-! ### 5. Verification of `HomogCNCClass` for `TiltedUrnSlotClass` -/

/-- **Explicit External Theorem Hypothesis — Brändén–Huh (2020) Theorems 2.10 & 2.25:**
    Combined with the Lorentzian Hessian tilting step and geometric-tail limit proved in
    `IntervalUrnCNA.LorentzianTilt`, the raw marginal `k ↦ rawMarg ps w u k` of urn `u` under any
    nonnegative ball weights `ps` and `LogConcaveInterval` tilts `w` on all other urns `z ≠ u` is
    ultra-log-concave (ULC) of order `m = ps.length`. -/
def BrandenHuhULCHyp (R : Type) [Lean.Grind.Field R] [LE R] [LT R]
    [Std.IsLinearOrder R] [Std.LawfulOrderLT R] [Lean.Grind.OrderedRing R] : Prop :=
  ∀ {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R) (u : Fin n),
    (∀ p ∈ ps, ∀ z, (0 : R) ≤ p z) →
    (∀ z, z ≠ u → LogConcaveInterval (w z)) →
    LogConcaveInterval (fun k =>
      if k ≤ ps.length then rawMarg ps w u k / natToR (binom ps.length k) else 0)

/-- The conditioning-closed class of `LogConcaveInterval`-tilted `m`-slot urn measures. -/
def TiltedUrnSlotClass {n : Nat} (ps : List (Fin n → R))
    (μ : (Fin (ps.length * n) → Bool) → R) : Prop :=
  ∃ (w : Fin n → Nat → R) (mask : Fin (ps.length * n) → Option Bool),
    (∀ u, LogConcaveInterval (w u)) ∧ μ = condSlotMeasure ps w mask

/-- Pointwise update of an `Option Bool` mask. -/
def updMask {m : Nat} (mask : Fin m → Option Bool) (j : Fin m) (v : Option Bool) :
    Fin m → Option Bool :=
  fun s => if s = j then v else mask s

theorem updMask_fixedOnes {m : Nat} (mask_u : Fin m → Option Bool) (j : Fin m)
    (hnone : mask_u j = none) (b : Bool) :
    fixedOnes (updMask mask_u j (some b)) = fixedOnes mask_u + (if b then 1 else 0) ∧
    fixedZeros (updMask mask_u j (some b)) = fixedZeros mask_u + (if b then 0 else 1) := by
  have hgen : ∀ (xs : List (Fin m)), xs.Nodup →
      (xs.countP (fun s => decide (updMask mask_u j (some b) s = some true)) =
        xs.countP (fun s => decide (mask_u s = some true)) + (if j ∈ xs ∧ b = true then 1 else 0)) ∧
      (xs.countP (fun s => decide (updMask mask_u j (some b) s = some false)) =
        xs.countP (fun s => decide (mask_u s = some false)) + (if j ∈ xs ∧ b = false then 1 else 0)) := by
    intro xs hnd; induction xs with
    | nil => simp
    | cons x xs ih =>
      rcases List.nodup_cons.mp hnd with ⟨hxnot, hxs⟩
      have ⟨h1, h2⟩ := ih hxs
      simp only [List.countP_cons, h1, h2, List.mem_cons]
      by_cases hxj : x = j
      · subst hxj
        simp only [updMask, ↓reduceIte, hnone, hxnot, false_and, true_or, true_and, reduceCtorEq]
        cases b <;> simp <;> omega
      · have hjx : j ≠ x := fun h => hxj h.symm
        simp only [updMask, hxj, hjx, ↓reduceIte, false_or]
        constructor <;> omega
  have ⟨h1, h2⟩ := hgen (allFins m) (nodup_allFins m)
  dsimp [fixedOnes, fixedZeros]
  rw [h1, h2]
  have hm := mem_allFins j
  cases b <;> simp [hm]

theorem fixedOnes_add_fixedZeros_le_of_two_none {m : Nat} (mask_u : Fin m → Option Bool)
    {j1 j2 : Fin m} (hne : j1 ≠ j2) (h1 : mask_u j1 = none) (h2 : mask_u j2 = none) :
    fixedOnes mask_u + fixedZeros mask_u + 2 ≤ m := by
  have hgen : ∀ (xs : List (Fin m)), xs.Nodup →
      xs.countP (fun j => decide (mask_u j = some true)) +
      xs.countP (fun j => decide (mask_u j = some false)) +
      (if j1 ∈ xs then 1 else 0) + (if j2 ∈ xs then 1 else 0) ≤ xs.length := by
    intro xs hnd; induction xs with
    | nil => simp
    | cons x xs ih =>
      rcases List.nodup_cons.mp hnd with ⟨hxnot, hxs⟩
      have hih := ih hxs
      simp only [List.countP_cons, List.length_cons, List.mem_cons]
      by_cases hx1 : j1 = x
      · rw [hx1] at h1 hne hih ⊢
        have hx2 : j2 ≠ x := fun h => hne h.symm
        simp only [h1, hxnot, hx2, reduceCtorEq, false_or, true_or, ↓reduceIte] at hih ⊢
        omega
      · by_cases hx2 : j2 = x
        · rw [hx2] at h2 hne hih ⊢
          simp only [h2, hxnot, hne, reduceCtorEq, false_or, true_or, ↓reduceIte] at hih ⊢
          omega
        · simp only [hx1, hx2, false_or]
          cases mask_u x with
          | none => simp; omega
          | some b => cases b <;> simp <;> omega
  have := hgen (allFins m) (nodup_allFins m)
  simp only [mem_allFins j1, mem_allFins j2, ↓reduceIte, length_allFins] at this
  dsimp [fixedOnes, fixedZeros]; omega

theorem fixedOnes_add_fixedZeros_le_of_one_none {m : Nat} (mask_u : Fin m → Option Bool)
    {j : Fin m} (h1 : mask_u j = none) :
    fixedOnes mask_u + fixedZeros mask_u + 1 ≤ m := by
  have hgen : ∀ (xs : List (Fin m)), xs.Nodup →
      xs.countP (fun s => decide (mask_u s = some true)) +
      xs.countP (fun s => decide (mask_u s = some false)) +
      (if j ∈ xs then 1 else 0) ≤ xs.length := by
    intro xs hnd; induction xs with
    | nil => simp
    | cons x xs ih =>
      rcases List.nodup_cons.mp hnd with ⟨hxnot, hxs⟩
      have hih := ih hxs
      simp only [List.countP_cons, List.length_cons, List.mem_cons]
      by_cases hxj : j = x
      · rw [hxj] at h1 hih ⊢
        simp only [h1, hxnot, reduceCtorEq, true_or, ↓reduceIte] at hih ⊢
        omega
      · simp only [hxj, false_or]
        cases mask_u x with
        | none => simp; omega
        | some b => cases b <;> simp <;> omega
  have := hgen (allFins m) (nodup_allFins m)
  simp only [mem_allFins j, ↓reduceIte, length_allFins] at this
  dsimp [fixedOnes, fixedZeros]; omega

theorem binom_absorb (M k : Nat) (hM : 1 ≤ M) (hk1 : 1 ≤ k) (hk : k ≤ M) :
    k * binom M k = M * binom (M - 1) (k - 1) := by
  cases k with
  | zero => omega
  | succ k =>
    simp only [Nat.add_sub_cancel]
    have h1 := binom_mul_fact (n := M) (k := k + 1) hk
    have h2 := binom_mul_fact (n := M - 1) (k := k) (by omega)
    have hsub : M - 1 - k = M - (k + 1) := by omega
    rw [hsub] at h2
    have hfm : M * fact (M - 1) = fact M := by
      cases M with | zero => omega | succ M => simp [fact]
    have hfk : (k + 1) * fact k = fact (k + 1) := rfl
    have hmul : ((k + 1) * binom M (k + 1)) * (fact k * fact (M - (k + 1))) =
        (M * binom (M - 1) k) * (fact k * fact (M - (k + 1))) := by
      calc ((k + 1) * binom M (k + 1)) * (fact k * fact (M - (k + 1)))
          = binom M (k + 1) * ((k + 1) * fact k) * fact (M - (k + 1)) := by ac_rfl
        _ = binom M (k + 1) * fact (k + 1) * fact (M - (k + 1)) := by rw [hfk]
        _ = fact M := h1
        _ = M * fact (M - 1) := hfm.symm
        _ = M * (binom (M - 1) k * fact k * fact (M - (k + 1))) := by rw [h2]
        _ = (M * binom (M - 1) k) * (fact k * fact (M - (k + 1))) := by ac_rfl
    exact Nat.eq_of_mul_eq_mul_right (Nat.mul_pos (fact_pos k) (fact_pos _)) hmul

theorem condBit_condSlotMeasure {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (mask : Fin (ps.length * n) → Option Bool) (i : Fin (ps.length * n)) (b : Bool) :
    match mask i with
    | none => condBit (condSlotMeasure ps w mask) i b = condSlotMeasure ps w (updMask mask i (some b))
    | some b0 =>
      if b = b0 then condBit (condSlotMeasure ps w mask) i b = condSlotMeasure ps w mask
      else condBit (condSlotMeasure ps w mask) i b = fun _ => 0 := by
  cases hm : mask i with
  | none =>
    funext x; dsimp [condBit, condSlotMeasure]
    by_cases hxi : x i = b
    · rw [ite_eq_left hxi]
      have hiff : agrees mask x ↔ agrees (updMask mask i (some b)) x := by
        constructor
        · intro h j; by_cases hji : j = i
          · subst hji; simp [updMask, hxi]
          · simp [updMask, hji]; exact h j
        · intro h j; by_cases hji : j = i
          · subst hji; rw [hm]; trivial
          · have hj := h j; simp [updMask, hji] at hj; exact hj
      by_cases ha : agrees mask x
      · rw [ite_eq_left ha, ite_eq_left (hiff.mp ha)]
      · have hnot : ¬ agrees (updMask mask i (some b)) x := fun h => ha (hiff.mpr h)
        rw [ite_eq_right ha, ite_eq_right hnot]
    · rw [ite_eq_right hxi]
      have hnot : ¬ agrees (updMask mask i (some b)) x := by
        intro h; have hi := h i; simp [updMask] at hi; exact hxi hi
      rw [ite_eq_right hnot]
  | some b0 =>
    by_cases hbb : b = b0
    · subst hbb; simp only [↓reduceIte]
      funext x; dsimp [condBit, condSlotMeasure]
      by_cases ha : agrees mask x
      · have hxi : x i = b := by have hi := ha i; rw [hm] at hi; exact hi
        simp [ha, hxi]
      · by_cases hxi : x i = b <;> simp [ha, hxi]
    · simp only [hbb, ↓reduceIte]
      funext x; dsimp [condBit, condSlotMeasure]
      by_cases hxi : x i = b
      · rw [ite_eq_left hxi]
        have hnot : ¬ agrees mask x := by
          intro ha; have hi := ha i; rw [hm] at hi; exact hbb (hxi.symm.trans hi)
        rw [ite_eq_right hnot]
      · rw [ite_eq_right hxi]

theorem sumRange_interval_shift (a0 M0 N : Nat) (hN : a0 + M0 < N) (F : Nat → R) :
    sumRange N (fun k => if a0 ≤ k ∧ k ≤ a0 + M0 then F k else 0) =
    sumRange (M0 + 1) (fun t => F (a0 + t)) := by
  induction N with
  | zero => omega
  | succ N ihN =>
    rw [sumRange_succ]
    by_cases hgt : a0 + M0 < N
    · have hnot : ¬ (a0 ≤ N ∧ N ≤ a0 + M0) := by omega
      rw [ihN hgt, ite_eq_right hnot]; grind
    · have hNeq : N = a0 + M0 := by omega
      subst hNeq
      clear hN hgt ihN
      induction M0 with
      | zero =>
        have hpre : sumRange (a0 + 0) (fun k => if a0 ≤ k ∧ k ≤ a0 + 0 then F k else 0) = 0 := by
          rw [sumRange_congr (g := fun _ => (0 : R)) (fun k hk => by rw [ite_eq_right (by omega)])]
          exact sumRange_const_zero (a0 + 0)
        have h0 : a0 ≤ a0 + 0 ∧ a0 + 0 ≤ a0 + 0 := by omega
        rw [hpre, ite_eq_left h0, sumRange_succ, sumRange_zero]
      | succ M0 ihM =>
        have hpre :
            sumRange (a0 + (M0 + 1)) (fun k => if a0 ≤ k ∧ k ≤ a0 + (M0 + 1) then F k else 0) =
            sumRange (a0 + M0) (fun k => if a0 ≤ k ∧ k ≤ a0 + M0 then F k else 0) +
              (if a0 ≤ a0 + M0 ∧ a0 + M0 ≤ a0 + M0 then F (a0 + M0) else 0) := by
          have heq : a0 + (M0 + 1) = (a0 + M0) + 1 := by omega
          have h1 :
              sumRange (a0 + (M0 + 1)) (fun k => if a0 ≤ k ∧ k ≤ a0 + (M0 + 1) then F k else 0) =
              sumRange ((a0 + M0) + 1) (fun k => if a0 ≤ k ∧ k ≤ a0 + (M0 + 1) then F k else 0) :=
            congrArg (fun K => sumRange K (fun k => if a0 ≤ k ∧ k ≤ a0 + (M0 + 1) then F k else 0)) heq
          rw [h1, sumRange_succ]
          congr 1
          · apply sumRange_congr; intro k hk
            by_cases ha : a0 ≤ k
            · rw [ite_eq_left (by omega : a0 ≤ k ∧ k ≤ a0 + (M0 + 1)),
                  ite_eq_left (by omega : a0 ≤ k ∧ k ≤ a0 + M0)]
            · rw [ite_eq_right (by omega : ¬ (a0 ≤ k ∧ k ≤ a0 + (M0 + 1))),
                  ite_eq_right (by omega : ¬ (a0 ≤ k ∧ k ≤ a0 + M0))]
          · rw [ite_eq_left (by omega : a0 ≤ a0 + M0 ∧ a0 + M0 ≤ a0 + (M0 + 1)),
                ite_eq_left (by omega : a0 ≤ a0 + M0 ∧ a0 + M0 ≤ a0 + M0)]
        have hlast : a0 ≤ a0 + (M0 + 1) ∧ a0 + (M0 + 1) ≤ a0 + (M0 + 1) := by omega
        rw [hpre, ihM, ite_eq_left hlast]
        symm; exact sumRange_succ (M0 + 1) (fun t => F (a0 + t))

theorem tiltedUrnSlot_homogCNCClass {n : Nat} (ps : List (Fin n → R))
    (hp : ∀ p ∈ ps, ∀ z, (0 : R) ≤ p z)
    (hBH : BrandenHuhULCHyp R) :
    HomogCNCClass (ps.length * n) (TiltedUrnSlotClass ps) where
  nonneg μ hμ x := by
    rcases hμ with ⟨w, mask, hw, rfl⟩
    dsimp [condSlotMeasure]
    split
    · dsimp [slotMeasure]
      apply mul_nonneg
      · dsimp [rawCountProb]
        apply listSum_nonneg; intro xs _
        split
        · exact allocWeight_nonneg hp
        · grind
      · apply listProd_nonneg; intro u _
        exact div_nonneg ((hw u).nonneg _) (natToR_pos (binom_pos_of_le (slotCount_le x u)))
    · grind
  cond_closed μ hμ i b := by
    rcases hμ with ⟨w, mask, hw, rfl⟩
    have hc := condBit_condSlotMeasure ps w mask i b
    cases hm : mask i with
    | none =>
      rw [hm] at hc; dsimp at hc
      exact ⟨w, updMask mask i (some b), hw, hc⟩
    | some b0 =>
      rw [hm] at hc; dsimp at hc
      by_cases hbb : b = b0
      · rw [ite_eq_left hbb] at hc
        exact ⟨w, mask, hw, hc⟩
      · rw [ite_eq_right hbb] at hc
        refine ⟨fun _ _ => 0, mask, fun _ => LogConcaveInterval.zero, ?_⟩
        rw [hc]; funext x; dsimp [condSlotMeasure, slotMeasure]
        by_cases ha : agrees mask x
        · rw [ite_eq_left ha]
          have hpos_n : 0 < n := (pos_of_fin_mul i).2
          have h0_mem : (⟨0, hpos_n⟩ : Fin n) ∈ allFins n := mem_allFins ⟨0, hpos_n⟩
          have hp0 : listProd (allFins n) (fun u => (0 : R) / natToR (binom ps.length (slotCount x u))) = 0 := by
            rw [listProd_filter_extract (nodup_allFins n) h0_mem]
            have h0div : (0 : R) / natToR (binom ps.length (slotCount x ⟨0, hpos_n⟩)) = 0 := by
              have hne : natToR (R := R) (binom ps.length (slotCount x ⟨0, hpos_n⟩)) ≠ 0 := by
                have := natToR_pos (R := R) (binom_pos_of_le (slotCount_le x ⟨0, hpos_n⟩)); grind
              grind
            rw [h0div]; grind
          rw [hp0]; grind
        · rw [ite_eq_right ha]
  homogeneous μ hμ := by
    rcases hμ with ⟨w, mask, hw, rfl⟩
    refine ⟨ps.length, fun x hx => ?_⟩
    dsimp [condSlotMeasure] at hx
    split at hx
    · dsimp [slotMeasure] at hx
      have hprod_nn : (0 : R) ≤ listProd (allFins n) (fun u => w u (slotCount x u) / natToR (binom ps.length (slotCount x u))) :=
        listProd_nonneg (fun u _ => div_nonneg ((hw u).nonneg _) (natToR_pos (binom_pos_of_le (slotCount_le x u))))
      have hrc_pos : (0 : R) < rawCountProb ps (slotCount x) := by
        apply Classical.byContradiction; intro hle
        have hrc_nn : (0 : R) ≤ rawCountProb ps (slotCount x) := by
          dsimp [rawCountProb]; apply listSum_nonneg; intro xs _; split
          · exact allocWeight_nonneg hp
          · grind
        have h0 : rawCountProb ps (slotCount x) = 0 := by grind
        rw [h0] at hx; grind
      -- Therefore some `xs ∈ allAllocs ps.length n` has `allocCount xs = slotCount x`!
      have hex : ∃ xs ∈ allAllocs ps.length n, ∀ u, allocCount xs u = slotCount x u := by
        apply Classical.byContradiction; intro hnone
        have hz : ∀ xs ∈ allAllocs ps.length n,
            (if ∀ u, allocCount xs u = slotCount x u then allocWeight ps xs else 0) = 0 := by
          intro xs hxs
          have hnot : ¬ ∀ u, allocCount xs u = slotCount x u := fun h => hnone ⟨xs, hxs, h⟩
          rw [ite_eq_right hnot]
        dsimp [rawCountProb] at hrc_pos
        rw [listSum_congr hz, listSum_zero] at hrc_pos
        grind
      obtain ⟨xs, hxs, hcnt⟩ := hex
      rw [hammingWeight_eq_natSum_slotCount x]
      have hsum : natSum (allFins n) (fun u => slotCount x u) = natSum (allFins n) (fun u => allocCount xs u) :=
        natSum_congr (fun u _ => (hcnt u).symm)
      rw [hsum, natSum_allocCount xs, length_mem_allAllocs hxs]
    · grind
  pairwise_nc μ hμ i j hij := by
    by_cases hfi : IsFree μ i
    · by_cases hfj : IsFree μ j
      · rcases hμ with ⟨w, mask, hw, rfl⟩
        let m := ps.length
        have hmi : mask i = none := by
          cases hm : mask i with
          | none => rfl
          | some b0 =>
            have hnb : ¬ IsFree (condSlotMeasure ps w mask) i := by
              intro ⟨ht, hf⟩
              cases b0 with
              | true =>
                have hc := condBit_condSlotMeasure ps w mask i false
                rw [hm] at hc; simp only [Bool.false_eq_true, ↓reduceIte] at hc
                rw [hc] at hf; dsimp [mass] at hf; rw [listSum_zero] at hf; grind
              | false =>
                have hc := condBit_condSlotMeasure ps w mask i true
                rw [hm] at hc; simp only [Bool.true_eq_false, ↓reduceIte] at hc
                rw [hc] at ht; dsimp [mass] at ht; rw [listSum_zero] at ht; grind
            exact absurd hfi hnb
        have hmj : mask j = none := by
          cases hm : mask j with
          | none => rfl
          | some b0 =>
            have hnb : ¬ IsFree (condSlotMeasure ps w mask) j := by
              intro ⟨ht, hf⟩
              cases b0 with
              | true =>
                have hc := condBit_condSlotMeasure ps w mask j false
                rw [hm] at hc; simp only [Bool.false_eq_true, ↓reduceIte] at hc
                rw [hc] at hf; dsimp [mass] at hf; rw [listSum_zero] at hf; grind
              | false =>
                have hc := condBit_condSlotMeasure ps w mask j true
                rw [hm] at hc; simp only [Bool.true_eq_false, ↓reduceIte] at hc
                rw [hc] at ht; dsimp [mass] at ht; rw [listSum_zero] at ht; grind
            exact absurd hfj hnb
        let u := urnOf i
        let v := urnOf j
        let s1 := posOf i
        let s2 := posOf j
        have hi_eq : slotIdx u s1 = i := slotIdx_urnOf_posOf i
        have hj_eq : slotIdx v s2 = j := slotIdx_urnOf_posOf j
        let w' := effTilt m w mask
        have hw'_lc : ∀ z, LogConcaveInterval (w' z) := fun z => effTilt_logConcave m hw mask z
        have hcond_i : ∀ b, condBit (condSlotMeasure ps w mask) i b =
            condSlotMeasure ps w (updMask mask i (some b)) := by
          intro b; have hc := condBit_condSlotMeasure ps w mask i b; rw [hmi] at hc; exact hc
        have hcond_j : ∀ b, condBit (condSlotMeasure ps w mask) j b =
            condSlotMeasure ps w (updMask mask j (some b)) := by
          intro b; have hc := condBit_condSlotMeasure ps w mask j b; rw [hmj] at hc; exact hc
        have hcond_ij : ∀ b1 b2, condBit (condBit (condSlotMeasure ps w mask) i b1) j b2 =
            condSlotMeasure ps w (updMask (updMask mask i (some b1)) j (some b2)) := by
          intro b1 b2
          rw [hcond_i b1]
          have hc := condBit_condSlotMeasure ps w (updMask mask i (some b1)) j b2
          have hmj' : updMask mask i (some b1) j = none := by simp [updMask, hij.symm, hmj]
          rw [hmj'] at hc; exact hc
        have hmass_eq : ∀ mask0, mass (condSlotMeasure ps w mask0) = urnMass ps (effTilt m w mask0) := by
          intro mask0
          have h1 : mass (condSlotMeasure ps w mask0) = expSum (condSlotMeasure ps w mask0) (fun _ => (1 : R)) := by
            rw [expSum_const]; grind
          rw [h1, slot_collapse ps w mask0 (fun _ => (1 : R))]; rfl
        have hcov_masses :
            covNum (condSlotMeasure ps w mask) (bitInd i) (bitInd j) =
            mass (condBit (condBit (condSlotMeasure ps w mask) i true) j true) * mass (condSlotMeasure ps w mask) -
            mass (condBit (condSlotMeasure ps w mask) i true) * mass (condBit (condSlotMeasure ps w mask) j true) := by
          dsimp [covNum]
          rw [expSum_bitInd, expSum_bitInd, expSum_bitInd_mul, expSum_bitInd, condBit_comm]
        by_cases huv : u = v
        · -- **CASE B: Same urn (`u = v`, `s1 ≠ s2`), via ULC (`BrandenHuhULCHyp`) + `ulc_same_urn_pair_nc`!**
          have hsne : s1 ≠ s2 := by
            intro heq
            have : i = j := by rw [← hi_eq, ← hj_eq, huv, heq]
            exact hij this
          have hmu1 : urnMask mask u s1 = none := by dsimp [urnMask]; rw [hi_eq]; exact hmi
          have hmu2 : urnMask mask u s2 = none := by
            dsimp [urnMask]; have : slotIdx u s2 = j := by rw [huv]; exact hj_eq
            rw [this]; exact hmj
          let a := fixedOnes (urnMask mask u)
          let d := fixedZeros (urnMask mask u)
          let M := m - a - d
          have hM_ge2 : 2 ≤ M := by
            have := fixedOnes_add_fixedZeros_le_of_two_none (urnMask mask u) hsne hmu1 hmu2
            omega
          -- Define the ULC-tilted 1D sequence `q k = (rawMarg ps w' u k / C(m, k)) * w u k`
          let q : Nat → R := fun k =>
            (if k ≤ m then rawMarg ps w' u k / natToR (binom m k) else 0) * w u k
          have hq_lc : LogConcaveInterval q :=
            LogConcaveInterval.mul (hBH ps w' u hp (fun z _ => hw'_lc z)) (hw u)
          -- Helper: updating mask only inside urn `u` does not change `effTilt` at `z ≠ u`!
          have hrawMarg_upd : ∀ (mask0 : Fin (m * n) → Option Bool),
              (∀ z, z ≠ u → urnMask mask0 z = urnMask mask z) →
              ∀ k, rawMarg ps (effTilt m w mask0) u k = rawMarg ps w' u k := by
            intro mask0 hsame k
            dsimp [rawMarg]
            apply listSum_congr; intro xs _
            split
            · congr 1
              apply listProd_congr; intro z hz
              have hzu : z ≠ u := of_decide_eq_true (List.mem_filter.mp hz).2
              dsimp [w', effTilt]; rw [hsame z hzu]
            · rfl
          -- Express `urnMass ps (effTilt m w mask0)` as a sum over `0 ≤ t < M0 + 1` of `C(M0, t) * q (a0 + t)`!
          have hmass_1d : ∀ (mask0 : Fin (m * n) → Option Bool) (a0 d0 M0 : Nat),
              (∀ z, z ≠ u → urnMask mask0 z = urnMask mask z) →
              fixedOnes (urnMask mask0 u) = a0 →
              fixedZeros (urnMask mask0 u) = d0 →
              a0 + d0 + M0 = m →
              urnMass ps (effTilt m w mask0) =
              sumRange (M0 + 1) (fun t => natToR (binom M0 t) * q (a0 + t)) := by
            intro mask0 a0 d0 M0 hsame ha0 hd0 hsum0
            rw [urnMass_eq_rawMarg ps (effTilt m w mask0) u]
            have hrew : sumRange (m + 1) (fun k => effTilt m w mask0 u k * rawMarg ps (effTilt m w mask0) u k) =
                sumRange (m + 1) (fun k =>
                  if a0 ≤ k ∧ k ≤ a0 + M0 then natToR (binom M0 (k - a0)) * q k else 0) := by
              apply sumRange_congr; intro k hk
              have hkm : k ≤ m := by omega
              rw [hrawMarg_upd mask0 hsame k]
              dsimp [effTilt, singleUrnCount, q]
              rw [ite_eq_left hkm, ite_eq_left hkm, ha0, hd0]
              have hM_eq : m - a0 - d0 = M0 := by omega
              by_cases hc : a0 ≤ k ∧ k + d0 ≤ m
              · have hc' : a0 ≤ k ∧ k ≤ a0 + M0 := by omega
                rw [ite_eq_left hc, ite_eq_left hc', hM_eq]; grind
              · have hc' : ¬ (a0 ≤ k ∧ k ≤ a0 + M0) := by omega
                rw [ite_eq_right hc, ite_eq_right hc', natToR_zero]; grind
            rw [hrew, sumRange_interval_shift a0 M0 (m + 1) (by omega) (fun k => natToR (binom M0 (k - a0)) * q k)]
            apply sumRange_congr; intro t _
            have hsub : a0 + t - a0 = t := by omega
            rw [hsub]
          -- Compute the 4 conditioned masses!
          have hupd_other : ∀ (k0 : Fin (m * n)) (b0 : Bool) (z : Fin n),
              urnOf k0 = u → z ≠ u → urnMask (updMask mask k0 (some b0)) z = urnMask mask z := by
            intro k0 b0 z hku hzu; funext s; dsimp [urnMask, updMask]
            have hne : slotIdx z s ≠ k0 := by
              intro h; have := congrArg urnOf h; rw [urnOf_slotIdx, hku] at this; exact hzu this
            simp [hne]
          have hupd_same_i : ∀ b0, urnMask (updMask mask i (some b0)) u = updMask (urnMask mask u) s1 (some b0) := by
            intro b0; funext s; dsimp [urnMask, updMask]
            by_cases hs : s = s1
            · subst hs; simp [hi_eq]
            · have hne : slotIdx u s ≠ i := by
                intro h; have := congrArg posOf h; rw [posOf_slotIdx] at this; exact hs this
              simp [hs, hne]
          have hupd_same_ij : ∀ b1 b2,
              urnMask (updMask (updMask mask i (some b1)) j (some b2)) u =
              updMask (updMask (urnMask mask u) s1 (some b1)) s2 (some b2) := by
            intro b1 b2; funext s; dsimp [urnMask, updMask]
            by_cases hs2 : s = s2
            · subst hs2; have hj_u : slotIdx u s2 = j := by rw [huv]; exact hj_eq
              simp [hj_u]
            · have hne2 : slotIdx u s ≠ j := by
                intro h; have := congrArg posOf h; rw [posOf_slotIdx] at this; exact hs2 this
              by_cases hs1 : s = s1
              · rw [hs1, hi_eq]; simp [hij, hsne]
              · have hne1 : slotIdx u s ≠ i := by
                  intro h; have := congrArg posOf h; rw [posOf_slotIdx] at this; exact hs1 this
                simp [hs1, hs2, hne1, hne2]
          have hfo_iT := updMask_fixedOnes (urnMask mask u) s1 hmu1 true
          have hfo_iF := updMask_fixedOnes (urnMask mask u) s1 hmu1 false
          have hmu2_T : updMask (urnMask mask u) s1 (some true) s2 = none := by simp [updMask, hsne.symm, hmu2]
          have hmu2_F : updMask (urnMask mask u) s1 (some false) s2 = none := by simp [updMask, hsne.symm, hmu2]
          have hfo_TT := updMask_fixedOnes (updMask (urnMask mask u) s1 (some true)) s2 hmu2_T true
          have hfo_FT := updMask_fixedOnes (updMask (urnMask mask u) s1 (some false)) s2 hmu2_F true
          have hP1 : mass (condBit (condSlotMeasure ps w mask) i true) =
              sumRange M (fun t => natToR (binom (M - 1) t) * q (a + 1 + t)) := by
            rw [hcond_i true, hmass_eq]
            have h := hmass_1d (updMask mask i (some true)) (a + 1) d (M - 1)
              (fun z hzu => hupd_other i true z rfl hzu)
              (by rw [hupd_same_i true, hfo_iT.1]; simp [a])
              (by rw [hupd_same_i true, hfo_iT.2]; simp [d])
              (by omega)
            have hM1 : M - 1 + 1 = M := by omega
            rw [hM1] at h; exact h
          have hP0 : mass (condBit (condSlotMeasure ps w mask) i false) =
              sumRange M (fun t => natToR (binom (M - 1) t) * q (a + t)) := by
            rw [hcond_i false, hmass_eq]
            have h := hmass_1d (updMask mask i (some false)) a (d + 1) (M - 1)
              (fun z hzu => hupd_other i false z rfl hzu)
              (by rw [hupd_same_i false, hfo_iF.1]; simp [a])
              (by rw [hupd_same_i false, hfo_iF.2]; simp [d])
              (by omega)
            have hM1 : M - 1 + 1 = M := by omega
            rw [hM1] at h; exact h
          have hP11 : mass (condBit (condBit (condSlotMeasure ps w mask) i true) j true) =
              sumRange (M - 1) (fun t => natToR (binom (M - 2) t) * q (a + 2 + t)) := by
            rw [hcond_ij true true, hmass_eq]
            have h := hmass_1d (updMask (updMask mask i (some true)) j (some true)) (a + 2) d (M - 2)
              (fun z hzu => by
                funext s; dsimp [urnMask, updMask]
                have hne1 : slotIdx z s ≠ i := by
                  intro h; have := congrArg urnOf h; rw [urnOf_slotIdx] at this; exact hzu this
                have hne2 : slotIdx z s ≠ j := by
                  intro h; have := congrArg urnOf h; rw [urnOf_slotIdx] at this; exact hzu (this.trans huv.symm)
                simp [hne1, hne2])
              (by rw [hupd_same_ij true true, hfo_TT.1, hfo_iT.1]; simp [a])
              (by rw [hupd_same_ij true true, hfo_TT.2, hfo_iT.2]; simp [d])
              (by omega)
            have hM2 : M - 2 + 1 = M - 1 := by omega
            rw [hM2] at h; exact h
          have hP01 : mass (condBit (condBit (condSlotMeasure ps w mask) i false) j true) =
              sumRange (M - 1) (fun t => natToR (binom (M - 2) t) * q (a + 1 + t)) := by
            rw [hcond_ij false true, hmass_eq]
            have h := hmass_1d (updMask (updMask mask i (some false)) j (some true)) (a + 1) (d + 1) (M - 2)
              (fun z hzu => by
                funext s; dsimp [urnMask, updMask]
                have hne1 : slotIdx z s ≠ i := by
                  intro h; have := congrArg urnOf h; rw [urnOf_slotIdx] at this; exact hzu this
                have hne2 : slotIdx z s ≠ j := by
                  intro h; have := congrArg urnOf h; rw [urnOf_slotIdx] at this; exact hzu (this.trans huv.symm)
                simp [hne1, hne2])
              (by rw [hupd_same_ij false true, hfo_FT.1, hfo_iF.1]; simp [a])
              (by rw [hupd_same_ij false true, hfo_FT.2, hfo_iF.2]; simp [d])
              (by omega)
            have hM2 : M - 2 + 1 = M - 1 := by omega
            rw [hM2] at h; exact h
          -- Relate `∑_{k=0}^{M-1} k * C(M-1, k) * f k` to `(M-1) * ∑_{t=0}^{M-2} C(M-2, t) * f (t+1)`
          have habs : ∀ (F : Nat → R),
              sumRange M (fun k => natToR (R := R) k * (natToR (binom (M - 1) k) * F k)) =
              natToR (M - 1) * sumRange (M - 1) (fun t => natToR (binom (M - 2) t) * F (t + 1)) := by
            intro F
            have hM1 : M = (M - 1) + 1 := by omega
            have hpull0 : ∀ (K : Nat) (G : Nat → R),
                sumRange (K + 1) G = G 0 + sumRange K (fun t => G (t + 1)) := by
              intro K G; induction K with
              | zero => simp [sumRange]; grind
              | succ K ihK => rw [sumRange_succ, ihK, sumRange_succ]; grind
            have hLHS :
                sumRange M (fun k => natToR (R := R) k * (natToR (binom (M - 1) k) * F k)) =
                sumRange ((M - 1) + 1) (fun k => natToR (R := R) k * (natToR (binom (M - 1) k) * F k)) :=
              congrArg (fun N => sumRange N (fun k => natToR (R := R) k * (natToR (binom (M - 1) k) * F k))) hM1
            rw [hLHS, hpull0 (M - 1), natToR_zero, ← sumRange_mul_left]
            have hbody : sumRange (M - 1) (fun t => natToR (R := R) (t + 1) * (natToR (binom (M - 1) (t + 1)) * F (t + 1))) =
                sumRange (M - 1) (fun t => natToR (M - 1) * (natToR (binom (M - 2) t) * F (t + 1))) := by
              apply sumRange_congr; intro t ht
              have ha := binom_absorb (M - 1) (t + 1) (by omega) (by omega) (by omega)
              have hsub : M - 1 - 1 = M - 2 := by omega
              have hsub2 : t + 1 - 1 = t := by omega
              rw [hsub, hsub2] at ha
              have hcast : natToR (R := R) (t + 1) * natToR (binom (M - 1) (t + 1)) =
                  natToR (M - 1) * natToR (binom (M - 2) t) := by
                rw [← natToR_mul, ← natToR_mul, ha]
              grind
            rw [hbody]; grind
          have hulc := ulc_same_urn_pair_nc hq_lc a M (fun k => natToR (binom (M - 1) k)) (fun _ => natToR_nonneg _)
          rw [habs (fun k => q (a + 1 + k)), habs (fun k => q (a + k))] at hulc
          have hq1_eq : sumRange (M - 1) (fun t => natToR (R := R) (binom (M - 2) t) * q (a + 1 + (t + 1))) =
              sumRange (M - 1) (fun t => natToR (binom (M - 2) t) * q (a + 2 + t)) := by
            apply sumRange_congr; intro t _
            have hadd : a + 1 + (t + 1) = a + 2 + t := by omega
            rw [hadd]
          have hq0_eq : sumRange (M - 1) (fun t => natToR (R := R) (binom (M - 2) t) * q (a + (t + 1))) =
              sumRange (M - 1) (fun t => natToR (binom (M - 2) t) * q (a + 1 + t)) := by
            apply sumRange_congr; intro t _
            have hadd : a + (t + 1) = a + 1 + t := by omega
            rw [hadd]
          rw [hq1_eq, hq0_eq, ← hP11, ← hP01, ← hP1, ← hP0] at hulc
          have hle_cross :
              mass (condBit (condBit (condSlotMeasure ps w mask) i true) j true) *
                mass (condBit (condSlotMeasure ps w mask) i false) ≤
              mass (condBit (condBit (condSlotMeasure ps w mask) i false) j true) *
                mass (condBit (condSlotMeasure ps w mask) i true) := by
            apply le_of_mul_le_mul_pos_left (natToR_pos (R := R) (by omega : 0 < M - 1))
            grind
          rw [hcov_masses]
          have hms : mass (condSlotMeasure ps w mask) =
              mass (condBit (condSlotMeasure ps w mask) i true) +
              mass (condBit (condSlotMeasure ps w mask) i false) := mass_split _ i
          have hmj_split : mass (condBit (condSlotMeasure ps w mask) j true) =
              mass (condBit (condBit (condSlotMeasure ps w mask) i true) j true) +
              mass (condBit (condBit (condSlotMeasure ps w mask) i false) j true) := by
            rw [mass_split (condBit (condSlotMeasure ps w mask) j true) i,
                condBit_comm _ j i true true, condBit_comm _ j i true false]
          rw [hms, hmj_split]; grind
        · -- **CASE A: Distinct urns (`u ≠ v`), via Kahn–Neiman Lemma 8 (`distinct_urns_cov_nonpos`, ZERO external hypotheses)!**
          let au := fixedOnes (urnMask mask u)
          let du := fixedZeros (urnMask mask u)
          let Mu := m - au - du
          let av := fixedOnes (urnMask mask v)
          let dv := fixedZeros (urnMask mask v)
          let Mv := m - av - dv
          have hmu_none : urnMask mask u s1 = none := by dsimp [urnMask]; rw [hi_eq]; exact hmi
          have hmv_none : urnMask mask v s2 = none := by dsimp [urnMask]; rw [hj_eq]; exact hmj
          have hMu_pos : 1 ≤ Mu := by
            have := fixedOnes_add_fixedZeros_le_of_one_none (urnMask mask u) hmu_none; omega
          have hMv_pos : 1 ≤ Mv := by
            have := fixedOnes_add_fixedZeros_le_of_one_none (urnMask mask v) hmv_none; omega
          -- Define increasing functions `fu k = natToR (k - au) / natToR Mu` and `gv l = natToR (l - av) / natToR Mv`
          let fu : Nat → R := fun k => natToR (k - au) / natToR Mu
          let gv : Nat → R := fun l => natToR (l - av) / natToR Mv
          -- Show `effTilt` after fixing a free slot `i` to `true` multiplies urn `u`'s weight by `fu k`!
          have heff_true : ∀ (k0 : Fin (m * n)) (z0 : Fin n) (s0 : Fin m),
              slotIdx z0 s0 = k0 → mask k0 = none →
              let a0 := fixedOnes (urnMask mask z0)
              let d0 := fixedZeros (urnMask mask z0)
              let M0 := m - a0 - d0
              ∀ (z : Fin n) (k : Nat),
                effTilt m w (updMask mask k0 (some true)) z k =
                (if z = z0 then (natToR (k - a0) / natToR M0) * w' z k else w' z k) := by
            intro k0 z0 s0 hk0 hmk0 a0 d0 M0 z k
            have hM0_pos : 1 ≤ M0 := by
              have hmn : urnMask mask z0 s0 = none := by dsimp [urnMask]; rw [hk0]; exact hmk0
              have := fixedOnes_add_fixedZeros_le_of_one_none (urnMask mask z0) hmn; omega
            by_cases hzz : z = z0
            · subst hzz
              simp only [↓reduceIte]
              dsimp [effTilt, w']
              by_cases hkm : k ≤ m
              · rw [ite_eq_left hkm, ite_eq_left hkm]
                have hmask_eq : urnMask (updMask mask k0 (some true)) z = updMask (urnMask mask z) s0 (some true) := by
                  funext s; dsimp [urnMask, updMask]
                  by_cases hs : s = s0
                  · subst hs; simp [hk0]
                  · have hne : slotIdx z s ≠ k0 := by
                      intro h; rw [← hk0] at h
                      have := congrArg posOf h; rw [posOf_slotIdx, posOf_slotIdx] at this; exact hs this
                    simp [hs, hne]
                have hmn : urnMask mask z s0 = none := by dsimp [urnMask]; rw [hk0]; exact hmk0
                have hfo := updMask_fixedOnes (urnMask mask z) s0 hmn true
                dsimp [singleUrnCount]
                rw [hmask_eq, hfo.1, hfo.2]
                simp only [↓reduceIte, Nat.add_zero]
                have hM0_ne : natToR (R := R) M0 ≠ 0 := by have := natToR_pos (R := R) hM0_pos; grind
                by_cases hc : a0 ≤ k ∧ k + d0 ≤ m
                · rw [ite_eq_left hc]
                  by_cases hka : k = a0
                  · subst hka
                    have hnot : ¬ (a0 + 1 ≤ a0 ∧ a0 + d0 ≤ m) := by omega
                    rw [ite_eq_right hnot, Nat.sub_self, natToR_zero]; grind
                  · have hc' : a0 + 1 ≤ k ∧ k + d0 ≤ m := by omega
                    rw [ite_eq_left hc']
                    have habs := binom_absorb M0 (k - a0) hM0_pos (by omega) (by omega)
                    have hsub1 : m - (a0 + 1) - d0 = M0 - 1 := by omega
                    have hsub2 : k - (a0 + 1) = k - a0 - 1 := by omega
                    rw [hsub1, hsub2]
                    have hcast : natToR (R := R) (k - a0) * natToR (binom M0 (k - a0)) =
                        natToR M0 * natToR (binom (M0 - 1) (k - a0 - 1)) := by
                      rw [← natToR_mul, ← natToR_mul, habs]
                    have hdiv : (natToR (R := R) (k - a0) / natToR M0) * natToR (binom M0 (k - a0)) =
                        natToR (binom (M0 - 1) (k - a0 - 1)) := by
                      have : ((natToR (R := R) (k - a0) / natToR M0) * natToR (binom M0 (k - a0))) * natToR M0 =
                          natToR (binom (M0 - 1) (k - a0 - 1)) * natToR M0 := by
                        have hl : ((natToR (R := R) (k - a0) / natToR M0) * natToR (binom M0 (k - a0))) * natToR M0 =
                            natToR (k - a0) * natToR (binom M0 (k - a0)) := by grind
                        rw [hl, hcast]; grind
                      grind
                    rw [← hdiv]; grind
                · have hc' : ¬ (a0 + 1 ≤ k ∧ k + d0 ≤ m) := by omega
                  rw [ite_eq_right hc, ite_eq_right hc', natToR_zero]; grind
              · rw [ite_eq_right hkm, ite_eq_right hkm]; grind
            · simp only [hzz, ↓reduceIte]
              dsimp [effTilt, w']
              have hsame : urnMask (updMask mask k0 (some true)) z = urnMask mask z := by
                funext s; dsimp [urnMask, updMask]
                have hne : slotIdx z s ≠ k0 := by
                  intro h; rw [← hk0] at h
                  have := congrArg urnOf h; rw [urnOf_slotIdx, urnOf_slotIdx] at this; exact hzz this
                simp [hne]
              rw [hsame]
          have hZ : mass (condSlotMeasure ps w mask) = urnMass ps w' := hmass_eq mask
          have hPi : mass (condBit (condSlotMeasure ps w mask) i true) =
              urnExpSum ps w' (fun c => fu (c u)) := by
            rw [hcond_i true, hmass_eq]
            dsimp [urnMass, urnExpSum]
            apply listSum_congr; intro xs _
            have hprod : listProd (allFins n) (fun z => effTilt m w (updMask mask i (some true)) z (allocCount xs z)) =
                fu (allocCount xs u) * listProd (allFins n) (fun z => w' z (allocCount xs z)) := by
              rw [listProd_filter_extract (nodup_allFins n) (mem_allFins u),
                  listProd_filter_extract (nodup_allFins n) (mem_allFins u) (fun z => w' z (allocCount xs z))]
              have hu_eq := heff_true i u s1 hi_eq hmi u (allocCount xs u)
              simp only [↓reduceIte] at hu_eq
              have hrest_eq : listProd ((allFins n).filter (fun z => decide (z ≠ u)))
                  (fun z => effTilt m w (updMask mask i (some true)) z (allocCount xs z)) =
                  listProd ((allFins n).filter (fun z => decide (z ≠ u)))
                    (fun z => w' z (allocCount xs z)) := by
                apply listProd_congr; intro z hz
                have hzu : z ≠ u := of_decide_eq_true (List.mem_filter.mp hz).2
                have := heff_true i u s1 hi_eq hmi z (allocCount xs z)
                simp only [hzu, ↓reduceIte] at this; exact this
              rw [hu_eq, hrest_eq]; dsimp [fu, au, du, Mu]; grind
            rw [hprod]; grind
          have hPj : mass (condBit (condSlotMeasure ps w mask) j true) =
              urnExpSum ps w' (fun c => gv (c v)) := by
            rw [hcond_j true, hmass_eq]
            dsimp [urnMass, urnExpSum]
            apply listSum_congr; intro xs _
            have hprod : listProd (allFins n) (fun z => effTilt m w (updMask mask j (some true)) z (allocCount xs z)) =
                gv (allocCount xs v) * listProd (allFins n) (fun z => w' z (allocCount xs z)) := by
              rw [listProd_filter_extract (nodup_allFins n) (mem_allFins v),
                  listProd_filter_extract (nodup_allFins n) (mem_allFins v) (fun z => w' z (allocCount xs z))]
              have hv_eq := heff_true j v s2 hj_eq hmj v (allocCount xs v)
              simp only [↓reduceIte] at hv_eq
              have hrest_eq : listProd ((allFins n).filter (fun z => decide (z ≠ v)))
                  (fun z => effTilt m w (updMask mask j (some true)) z (allocCount xs z)) =
                  listProd ((allFins n).filter (fun z => decide (z ≠ v)))
                    (fun z => w' z (allocCount xs z)) := by
                apply listProd_congr; intro z hz
                have hzv : z ≠ v := of_decide_eq_true (List.mem_filter.mp hz).2
                have := heff_true j v s2 hj_eq hmj z (allocCount xs z)
                simp only [hzv, ↓reduceIte] at this; exact this
              rw [hv_eq, hrest_eq]; dsimp [gv, av, dv, Mv]; grind
            rw [hprod]; grind
          have hPij : mass (condBit (condBit (condSlotMeasure ps w mask) i true) j true) =
              urnExpSum ps w' (fun c => fu (c u) * gv (c v)) := by
            rw [hcond_ij true true, hmass_eq]
            dsimp [urnMass, urnExpSum]
            apply listSum_congr; intro xs _
            -- Both `i` (in `u`) and `j` (in `v ≠ u`) act on disjoint urns!
            have hprod : listProd (allFins n)
                (fun z => effTilt m w (updMask (updMask mask i (some true)) j (some true)) z (allocCount xs z)) =
                (fu (allocCount xs u) * gv (allocCount xs v)) *
                listProd (allFins n) (fun z => w' z (allocCount xs z)) := by
              have hpt : ∀ z : Fin n,
                  effTilt m w (updMask (updMask mask i (some true)) j (some true)) z (allocCount xs z) =
                  (if z = u then fu (allocCount xs u) * w' u (allocCount xs u)
                   else if z = v then gv (allocCount xs v) * w' v (allocCount xs v)
                   else w' z (allocCount xs z)) := by
                intro z
                by_cases hzu : z = u
                · subst hzu
                  have hsame_u : urnMask (updMask (updMask mask i (some true)) j (some true)) u =
                      urnMask (updMask mask i (some true)) u := by
                    funext s; dsimp [urnMask, updMask]
                    have hne : slotIdx u s ≠ j := by
                      intro h; have := congrArg urnOf h; rw [urnOf_slotIdx] at this; exact huv this
                    simp [hne]
                  have he1 : effTilt m w (updMask (updMask mask i (some true)) j (some true)) u (allocCount xs u) =
                      effTilt m w (updMask mask i (some true)) u (allocCount xs u) := by
                    dsimp [effTilt]; rw [hsame_u]
                  rw [he1, heff_true i u s1 hi_eq hmi u (allocCount xs u)]
                  simp [fu, au, du, Mu]
                · by_cases hzv : z = v
                  · subst hzv
                    have hsame_v : urnMask (updMask (updMask mask i (some true)) j (some true)) v =
                        urnMask (updMask mask j (some true)) v := by
                      funext s; dsimp [urnMask, updMask]
                      have hne : slotIdx v s ≠ i := by
                        intro h; have := congrArg urnOf h; rw [urnOf_slotIdx] at this; exact hzu this
                      by_cases hj' : slotIdx v s = j <;> simp [hj', hne]
                    have he1 : effTilt m w (updMask (updMask mask i (some true)) j (some true)) v (allocCount xs v) =
                        effTilt m w (updMask mask j (some true)) v (allocCount xs v) := by
                      dsimp [effTilt]; rw [hsame_v]
                    rw [he1, heff_true j v s2 hj_eq hmj v (allocCount xs v)]
                    simp [hzu, gv, av, dv, Mv]
                  · have hsame_z : urnMask (updMask (updMask mask i (some true)) j (some true)) z = urnMask mask z := by
                      funext s; dsimp [urnMask, updMask]
                      have hne1 : slotIdx z s ≠ i := by
                        intro h; have := congrArg urnOf h; rw [urnOf_slotIdx] at this; exact hzu this
                      have hne2 : slotIdx z s ≠ j := by
                        intro h; have := congrArg urnOf h; rw [urnOf_slotIdx] at this; exact hzv this
                      simp [hne1, hne2]
                    dsimp [effTilt, w']; rw [hsame_z]; simp [hzu, hzv]
              rw [listProd_congr (fun z _ => hpt z)]
              rw [listProd_filter_extract (nodup_allFins n) (mem_allFins u),
                  listProd_filter_extract (nodup_allFins n) (mem_allFins u) (fun z => w' z (allocCount xs z))]
              have hvu : v ≠ u := fun h => huv h.symm
              have hv_mem : v ∈ (allFins n).filter (fun z => decide (z ≠ u)) :=
                List.mem_filter.mpr ⟨mem_allFins v, decide_eq_true hvu⟩
              rw [listProd_filter_extract (nodup_filter (nodup_allFins n) _) hv_mem,
                  listProd_filter_extract (nodup_filter (nodup_allFins n) _) hv_mem (fun z => w' z (allocCount xs z))]
              have hrest :
                  listProd (((allFins n).filter (fun z => decide (z ≠ u))).filter (fun z => decide (z ≠ v)))
                    (fun z => if z = u then fu (allocCount xs u) * w' u (allocCount xs u)
                              else if z = v then gv (allocCount xs v) * w' v (allocCount xs v)
                              else w' z (allocCount xs z)) =
                  listProd (((allFins n).filter (fun z => decide (z ≠ u))).filter (fun z => decide (z ≠ v)))
                    (fun z => w' z (allocCount xs z)) := by
                apply listProd_congr; intro z hz
                have h1 := List.mem_filter.mp hz
                have h2 := List.mem_filter.mp h1.1
                have hzv : z ≠ v := of_decide_eq_true h1.2
                have hzu : z ≠ u := of_decide_eq_true h2.2
                simp [hzu, hzv]
              rw [hrest]
              simp only [↓reduceIte, hvu]; grind
            rw [hprod]; grind
          rw [hcov_masses, hZ, hPi, hPj, hPij]
          change urnCovNum ps w' (fun c => fu (c u)) (fun c => gv (c v)) ≤ 0
          apply distinct_urns_cov_nonpos ps w' hp huv
            (fun k => ⟨(hw'_lc u).nonneg k, (hw'_lc v).nonneg k⟩)
            (fun z _ _ => hw'_lc z) fu gv
          · intro k1 k2 h12 _
            dsimp [fu]
            have hle : natToR (R := R) (k1 - au) ≤ natToR (k2 - au) := natToR_le_natToR (by omega)
            have hpos : (0 : R) < natToR Mu := natToR_pos hMu_pos
            apply le_of_mul_le_mul_pos_right hpos
            have h1 : (natToR (R := R) (k1 - au) / natToR Mu) * natToR Mu = natToR (k1 - au) := by grind
            have h2 : (natToR (R := R) (k2 - au) / natToR Mu) * natToR Mu = natToR (k2 - au) := by grind
            rw [h1, h2]; exact hle
          · intro l1 l2 h12 _
            dsimp [gv]
            have hle : natToR (R := R) (l1 - av) ≤ natToR (l2 - av) := natToR_le_natToR (by omega)
            have hpos : (0 : R) < natToR Mv := natToR_pos hMv_pos
            apply le_of_mul_le_mul_pos_right hpos
            have h1 : (natToR (R := R) (l1 - av) / natToR Mv) * natToR Mv = natToR (l1 - av) := by grind
            have h2 : (natToR (R := R) (l2 - av) / natToR Mv) * natToR Mv = natToR (l2 - av) := by grind
            rw [h1, h2]; exact hle
      · have hnn : ∀ x, (0 : R) ≤ μ x := by
          rcases hμ with ⟨w, mask, hw, rfl⟩; intro x
          dsimp [condSlotMeasure]; split
          · exact mul_nonneg
              (listSum_nonneg (fun xs _ => by split; exact allocWeight_nonneg hp; grind))
              (listProd_nonneg (fun u _ => div_nonneg ((hw u).nonneg _) (natToR_pos (binom_pos_of_le (slotCount_le x u)))))
          · grind
        rw [covNum_bitInd_eq_zero_of_not_free hnn (bitInd i) hfj]; grind
    · have hnn : ∀ x, (0 : R) ≤ μ x := by
        rcases hμ with ⟨w, mask, hw, rfl⟩; intro x
        dsimp [condSlotMeasure]; split
        · exact mul_nonneg
            (listSum_nonneg (fun xs _ => by split; exact allocWeight_nonneg hp; grind))
            (listProd_nonneg (fun u _ => div_nonneg ((hw u).nonneg _) (natToR_pos (binom_pos_of_le (slotCount_le x u)))))
        · grind
      rw [covNum_comm, covNum_bitInd_eq_zero_of_not_free hnn (bitInd j) hfi]; grind

/-! ### 6. Headline Theorems: CNA for Tilted, Interval, and Threshold Urn Models -/

/-- **Headline Theorem 4: Slot-Level Conditional Negative Association (CNA).**
    For any nonnegative ball weights `ps`, any `LogConcaveInterval` tilts `w`, any partial slot
    conditioning `mask`, and any two increasing functions `F, G` depending on disjoint slot sets
    `I, J`: `covNum (condSlotMeasure ps w mask) F G ≤ 0`. -/
theorem tilted_urn_slot_cna {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (hp : ∀ p ∈ ps, ∀ z, (0 : R) ≤ p z)
    (hw : ∀ u, LogConcaveInterval (w u))
    (hBH : BrandenHuhULCHyp R)
    (mask : Fin (ps.length * n) → Option Bool)
    {I J : Fin (ps.length * n) → Bool} (hdisj : ∀ i, ¬ (I i = true ∧ J i = true))
    {F G : (Fin (ps.length * n) → Bool) → R}
    (hFinc : IsIncreasingFn F) (hFdep : DependsOn I F)
    (hGinc : IsIncreasingFn G) (hGdep : DependsOn J G) :
    covNum (condSlotMeasure ps w mask) F G ≤ 0 :=
  homogeneous_cnc_implies_cna (tiltedUrnSlot_homogCNCClass ps hp hBH)
    ⟨w, mask, hw, rfl⟩ hdisj hFinc hFdep hGinc hGdep

/-- Coordinatewise monotonicity for urn-count functionals `f : (Fin n → Nat) → R`. -/
def IsUrnIncreasing {n : Nat} (f : (Fin n → Nat) → R) : Prop :=
  ∀ c1 c2 : Fin n → Nat, (∀ u, c1 u ≤ c2 u) → f c1 ≤ f c2

/-- Urn-count functional `f` depends only on urns in `U : Fin n → Bool`. -/
def UrnDependsOn {n : Nat} (U : Fin n → Bool) (f : (Fin n → Nat) → R) : Prop :=
  ∀ c1 c2 : Fin n → Nat, (∀ u, U u = true → c1 u = c2 u) → f c1 = f c2

/-- **Headline Theorem 5: Urn-Count Conditional Negative Association for Log-Concave Tilts.**
    For any nonnegative ball weights `ps`, any `LogConcaveInterval` tilts `w`, and any two
    increasing urn-count functions `f, g : (Fin n → Nat) → R` depending on disjoint urn sets
    `U, V`: `urnCovNum ps w f g ≤ 0`.
    Note: conditioning on arbitrary urn-count intervals `S_u ∈ [a_u, b_u]` or exact counts
    `S_u = c_u` multiplies `w u` by `indicator_interval`, which preserves `LogConcaveInterval`,
    so this theorem directly yields **full Conditional Negative Association (CNA)**. -/
theorem tilted_urn_cna {n : Nat} (ps : List (Fin n → R)) (w : Fin n → Nat → R)
    (hp : ∀ p ∈ ps, ∀ z, (0 : R) ≤ p z)
    (hw : ∀ u, LogConcaveInterval (w u))
    (hBH : BrandenHuhULCHyp R)
    {U V : Fin n → Bool} (hdisj : ∀ u, ¬ (U u = true ∧ V u = true))
    {f g : (Fin n → Nat) → R}
    (hf_inc : IsUrnIncreasing f) (hf_dep : UrnDependsOn U f)
    (hg_inc : IsUrnIncreasing g) (hg_dep : UrnDependsOn V g) :
    urnCovNum ps w f g ≤ 0 := by
  let I : Fin (ps.length * n) → Bool := fun i => U (urnOf i)
  let J : Fin (ps.length * n) → Bool := fun i => V (urnOf i)
  let F : (Fin (ps.length * n) → Bool) → R := fun x => f (slotCount x)
  let G : (Fin (ps.length * n) → Bool) → R := fun x => g (slotCount x)
  have hslot_mono : ∀ x y : Fin (ps.length * n) → Bool, cfgLe x y → ∀ u, slotCount x u ≤ slotCount y u := by
    intro x y hxy u
    dsimp [slotCount]
    have hgen : ∀ (js : List (Fin ps.length)),
        js.countP (fun j => x (slotIdx u j)) ≤ js.countP (fun j => y (slotIdx u j)) := by
      intro js; induction js with
      | nil => simp
      | cons j js ih =>
        simp only [List.countP_cons]
        cases hx : x (slotIdx u j) with
        | false => cases y (slotIdx u j) <;> simp <;> omega
        | true =>
          have hy := hxy (slotIdx u j) hx
          simp [hy]; omega
    exact hgen (allFins ps.length)
  have hFinc : IsIncreasingFn F := fun x y hxy => hf_inc _ _ (hslot_mono x y hxy)
  have hGinc : IsIncreasingFn G := fun x y hxy => hg_inc _ _ (hslot_mono x y hxy)
  have hFdep : DependsOn I F := by
    intro x y hxy; apply hf_dep; intro u hUu
    dsimp [slotCount]; congr 1; funext j
    apply hxy (slotIdx u j); dsimp [I]; rw [urnOf_slotIdx]; exact hUu
  have hGdep : DependsOn J G := by
    intro x y hxy; apply hg_dep; intro u hVu
    dsimp [slotCount]; congr 1; funext j
    apply hxy (slotIdx u j); dsimp [J]; rw [urnOf_slotIdx]; exact hVu
  have hdisj_slot : ∀ i, ¬ (I i = true ∧ J i = true) := fun i => hdisj (urnOf i)
  have hcna := tilted_urn_slot_cna ps w hp hw hBH (fun _ => none) hdisj_slot hFinc hFdep hGinc hGdep
  have hcond_eq : condSlotMeasure ps w (fun _ => none) = slotMeasure ps w := by
    funext x; dsimp [condSlotMeasure]
    have hag : agrees (fun _ : Fin (ps.length * n) => (none : Option Bool)) x := fun _ => trivial
    rw [ite_eq_left hag]
  rw [hcond_eq] at hcna
  dsimp [covNum] at hcna
  have h1 := slot_collapse_uncond ps w (fun c => f c * g c)
  have h2 := slot_collapse_uncond ps w (fun _ => (1 : R))
  have h3 := slot_collapse_uncond ps w f
  have h4 := slot_collapse_uncond ps w g
  have hmass : mass (slotMeasure ps w) = urnMass ps w := by
    have : mass (slotMeasure ps w) = expSum (slotMeasure ps w) (fun _ => (1 : R)) := by
      rw [expSum_const]; grind
    rw [this, h2]; rfl
  dsimp [urnCovNum]
  rw [← h1, ← hmass, ← h3, ← h4]
  exact hcna

/-- **Headline Theorem 6 — Resolution of Chan (2025/2026) Question 7.1 & Kahn–Neiman (2012) §5:**
    Generalized competing urns conditioned on arbitrary independent urn intervals `S_u ∈ [a_u, b_u]`
    (for every urn `u`) are **conditionally negatively associated (CNA)**. -/
theorem interval_urn_cna {n : Nat} (ps : List (Fin n → R)) (a b : Fin n → Nat)
    (hp : ∀ p ∈ ps, ∀ z, (0 : R) ≤ p z)
    (hBH : BrandenHuhULCHyp R)
    {U V : Fin n → Bool} (hdisj : ∀ u, ¬ (U u = true ∧ V u = true))
    {f g : (Fin n → Nat) → R}
    (hf_inc : IsUrnIncreasing f) (hf_dep : UrnDependsOn U f)
    (hg_inc : IsUrnIncreasing g) (hg_dep : UrnDependsOn V g) :
    urnCovNum ps (fun u k => if a u ≤ k ∧ k ≤ b u then (1 : R) else 0) f g ≤ 0 :=
  tilted_urn_cna ps (fun u k => if a u ≤ k ∧ k ≤ b u then (1 : R) else 0) hp
    (fun u => LogConcaveInterval.indicator_interval (a u) (b u)) hBH hdisj hf_inc hf_dep hg_inc hg_dep

/-- **Headline Theorem 7 — Recovery of Chan (2025/2026) Theorem 1.3 (Threshold Urns):**
    Generalized competing urns conditioned on arbitrary lower thresholds `S_u ≥ a_u` are CNA
    (and likewise for upper thresholds `S_u ≤ b_u` by setting `a u = 0` in `interval_urn_cna`). -/
theorem threshold_urn_cna {n : Nat} (ps : List (Fin n → R)) (a : Fin n → Nat)
    (hp : ∀ p ∈ ps, ∀ z, (0 : R) ≤ p z)
    (hBH : BrandenHuhULCHyp R)
    {U V : Fin n → Bool} (hdisj : ∀ u, ¬ (U u = true ∧ V u = true))
    {f g : (Fin n → Nat) → R}
    (hf_inc : IsUrnIncreasing f) (hf_dep : UrnDependsOn U f)
    (hg_inc : IsUrnIncreasing g) (hg_dep : UrnDependsOn V g) :
    urnCovNum ps (fun u k => if a u ≤ k then (1 : R) else 0) f g ≤ 0 := by
  have heq : urnCovNum ps (fun u k => if a u ≤ k then (1 : R) else 0) f g =
      urnCovNum ps (fun u k => if a u ≤ k ∧ k ≤ ps.length then (1 : R) else 0) f g := by
    have hsum_eq : ∀ F : (Fin n → Nat) → R,
        urnExpSum ps (fun u k => if a u ≤ k then (1 : R) else 0) F =
        urnExpSum ps (fun u k => if a u ≤ k ∧ k ≤ ps.length then (1 : R) else 0) F := by
      intro F; dsimp [urnExpSum]
      apply listSum_congr; intro xs hxs
      have hlen : xs.length = ps.length := length_mem_allAllocs hxs
      congr 1; congr 1
      apply listProd_congr; intro u _
      have hle : allocCount xs u ≤ ps.length := by have := allocCount_le_length xs u; omega
      simp [hle]
    dsimp [urnCovNum, urnMass]
    rw [hsum_eq, hsum_eq, hsum_eq, hsum_eq]
  rw [heq]
  exact interval_urn_cna ps a (fun _ => ps.length) hp hBH hdisj hf_inc hf_dep hg_inc hg_dep

end Main

end IntervalUrnCNA

