/-
# Log-Concave Interval Sequences, Falling Factorials, and 2×2 Covariance Reductions

Core algebraic engine (over any linearly ordered field `R`, zero Mathlib, zero `sorry`):
1. Tiny ordered-field & finite-sum toolkit (`natToR`, `sumRange`, `listSum`).
2. `LogConcaveInterval w`: nonnegative sequences on `ℕ` with interval support and `w k * w (k+2) ≤ w (k+1)^2`.
3. `shifted_cross_le`: for all `i ≤ j`, `w i * w (j + 1) ≤ w (i + 1) * w j` (including boundary zeros).
4. Closure under pointwise products, interval indicators, and falling-factorial slot likelihoods `(s)_a * (m - s)_d`.
5. `symmetric_unimodal_decomp`: for `g k = w (h + k) * w (h + d - k)`, exact decomposition as a
   nonnegative linear combination of centered interval indicators `1_{ℓ ≤ k ∧ ℓ ≤ d - k}`.
6. `ordered_2x2_expectation_le`, `ordered_2x2_cov_nonpos`, and `ulc_same_urn_pair_nc`.
-/

namespace IntervalUrnCNA

set_option linter.unusedSectionVars false

section OrderedFieldHelpers

variable {R : Type} [Lean.Grind.Field R] [LE R] [LT R]
  [Std.IsLinearOrder R] [Std.LawfulOrderLT R] [Lean.Grind.OrderedRing R]

theorem mul_nonneg {a b : R} (ha : (0 : R) ≤ a) (hb : (0 : R) ≤ b) : (0 : R) ≤ a * b :=
  Lean.Grind.OrderedRing.mul_nonneg ha hb

theorem mul_pos {a b : R} (ha : (0 : R) < a) (hb : (0 : R) < b) : (0 : R) < a * b :=
  Lean.Grind.OrderedRing.mul_pos ha hb

theorem mul_nonneg_of_nonpos_of_nonpos {a b : R} (ha : a ≤ (0 : R)) (hb : b ≤ (0 : R)) :
    (0 : R) ≤ a * b := by
  have h1 : (0 : R) ≤ (-a) * (-b) := mul_nonneg (by grind) (by grind)
  grind

theorem mul_nonpos_of_nonneg_of_nonpos {a b : R} (ha : (0 : R) ≤ a) (hb : b ≤ (0 : R)) :
    a * b ≤ (0 : R) := by
  have h1 : (0 : R) ≤ a * (-b) := mul_nonneg ha (by grind)
  grind

theorem mul_nonpos_of_nonpos_of_nonneg {a b : R} (ha : a ≤ (0 : R)) (hb : (0 : R) ≤ b) :
    a * b ≤ (0 : R) := by
  have h1 : (0 : R) ≤ (-a) * b := mul_nonneg (by grind) hb
  grind

theorem mul_le_mul_left {a b c : R} (hc : (0 : R) ≤ c) (hab : a ≤ b) : c * a ≤ c * b := by
  have h1 : (0 : R) ≤ c * (b - a) := mul_nonneg hc (by grind)
  grind

theorem mul_le_mul_right {a b c : R} (hc : (0 : R) ≤ c) (hab : a ≤ b) : a * c ≤ b * c := by
  have h1 : (0 : R) ≤ (b - a) * c := mul_nonneg (by grind) hc
  grind

theorem mul_lt_mul_right {a b c : R} (hc : (0 : R) < c) (hab : a < b) : a * c < b * c := by
  have h1 : (0 : R) < (b - a) * c := mul_pos (by grind) hc
  grind

theorem mul_le_mul_nonneg {a b c d : R} (ha : (0 : R) ≤ a) (hd : (0 : R) ≤ d)
    (hab : a ≤ b) (hcd : c ≤ d) : a * c ≤ b * d := by
  have hb : (0 : R) ≤ b := by grind
  have s1 : a * c ≤ a * d := mul_le_mul_left ha hcd
  have s2 : a * d ≤ b * d := mul_le_mul_right hd hab
  grind

theorem le_of_mul_le_mul_pos_right {a b c : R} (hc : (0 : R) < c) (h : a * c ≤ b * c) : a ≤ b := by
  apply Classical.byContradiction; intro hlt
  have h1 : (0 : R) < (a - b) * c := mul_pos (by grind) hc
  grind

theorem le_of_mul_le_mul_pos_left {a b c : R} (hc : (0 : R) < c) (h : c * a ≤ c * b) : a ≤ b := by
  apply Classical.byContradiction; intro hlt
  have h1 : (0 : R) < c * (a - b) := mul_pos hc (by grind)
  grind

theorem sq_nonneg (a : R) : (0 : R) ≤ a * a := by
  by_cases ha : (0 : R) ≤ a
  · exact mul_nonneg ha ha
  · exact mul_nonneg_of_nonpos_of_nonpos (by grind) (by grind)

theorem sq_pos {a : R} (ha : a ≠ 0) : (0 : R) < a * a := by
  by_cases h : (0 : R) < a
  · exact mul_pos h h
  · have hneg : (0 : R) < -a := by grind
    have h1 := mul_pos hneg hneg
    grind

theorem div_pos {a b : R} (ha : (0 : R) < a) (hb : (0 : R) < b) : (0 : R) < a / b := by
  apply Classical.byContradiction; intro hle
  have h1 : (a / b) * b ≤ 0 := mul_nonpos_of_nonpos_of_nonneg (by grind) (by grind)
  have h2 : (a / b) * b = a := by grind
  grind

theorem div_nonneg {a b : R} (ha : (0 : R) ≤ a) (hb : (0 : R) < b) : (0 : R) ≤ a / b := by
  apply Classical.byContradiction; intro hlt
  have h1 : (0 : R) < (-(a / b)) * b := mul_pos (by grind) hb
  have h2 : (a / b) * b = a := by grind
  grind

theorem div_le_one_of_le {a b : R} (hb : (0 : R) < b) (hab : a ≤ b) : a / b ≤ (1 : R) := by
  apply le_of_mul_le_mul_pos_right hb
  have h1 : (a / b) * b = a := by grind
  grind

/-- Canonical embedding `ℕ → R` requiring only `Lean.Grind.Field R`. -/
def natToR (k : Nat) : R :=
  match k with
  | 0 => 0
  | k + 1 => natToR k + 1

theorem natToR_zero : natToR (R := R) 0 = 0 := rfl

theorem natToR_succ (k : Nat) : natToR (R := R) (k + 1) = natToR k + 1 := rfl

theorem natToR_add (a b : Nat) : natToR (R := R) (a + b) = natToR a + natToR b := by
  induction b with
  | zero => simp [natToR]; grind
  | succ b ih =>
    have : a + (b + 1) = (a + b) + 1 := by omega
    rw [this, natToR_succ, natToR_succ, ih]; grind

theorem natToR_mul (a b : Nat) : natToR (R := R) (a * b) = natToR a * natToR b := by
  induction b with
  | zero => simp [natToR]; grind
  | succ b ih =>
    rw [Nat.mul_succ, natToR_add, natToR_succ, ih]; grind

theorem natToR_nonneg (k : Nat) : (0 : R) ≤ natToR k := by
  induction k with
  | zero => rw [natToR_zero]; grind
  | succ k ih => rw [natToR_succ]; grind

theorem natToR_le_natToR {a b : Nat} (h : a ≤ b) : natToR (R := R) a ≤ natToR b := by
  induction h with
  | refl => grind
  | @step m _ ih => rw [natToR_succ]; grind

theorem natToR_lt_natToR {a b : Nat} (h : a < b) : natToR (R := R) a < natToR b := by
  have h1 : natToR (R := R) (a + 1) ≤ natToR b := natToR_le_natToR h
  rw [natToR_succ] at h1
  grind

theorem natToR_pos {k : Nat} (hk : 0 < k) : (0 : R) < natToR k :=
  natToR_lt_natToR hk

end OrderedFieldHelpers

section FiniteSums

variable {R : Type} [Lean.Grind.Field R] [LE R] [LT R]
  [Std.IsLinearOrder R] [Std.LawfulOrderLT R] [Lean.Grind.OrderedRing R]

/-- Sum of `f 0 + f 1 + ... + f (n - 1)` over `ℕ`. -/
def sumRange (n : Nat) (f : Nat → R) : R :=
  match n with
  | 0 => 0
  | n + 1 => sumRange n f + f n

/-- Sum over `List α`. -/
def listSum {α : Type} (xs : List α) (f : α → R) : R :=
  match xs with
  | [] => 0
  | x :: xs => f x + listSum xs f

theorem sumRange_zero (f : Nat → R) : sumRange (R := R) 0 f = 0 := rfl

theorem sumRange_succ (n : Nat) (f : Nat → R) :
    sumRange (R := R) (n + 1) f = sumRange n f + f n := rfl

theorem sumRange_congr {n : Nat} {f g : Nat → R} (h : ∀ i, i < n → f i = g i) :
    sumRange n f = sumRange n g := by
  induction n with
  | zero => rfl
  | succ n ih =>
    simp only [sumRange_succ]
    rw [ih (fun i hi => h i (Nat.lt_succ_of_lt hi)), h n (Nat.lt_succ_self n)]

theorem sumRange_add (n : Nat) (f g : Nat → R) :
    sumRange n (fun i => f i + g i) = sumRange n f + sumRange n g := by
  induction n with
  | zero => simp only [sumRange_zero]; grind
  | succ n ih => simp only [sumRange_succ, ih]; grind

theorem sumRange_sub (n : Nat) (f g : Nat → R) :
    sumRange n (fun i => f i - g i) = sumRange n f - sumRange n g := by
  induction n with
  | zero => simp only [sumRange_zero]; grind
  | succ n ih => simp only [sumRange_succ, ih]; grind

theorem sumRange_mul_left (n : Nat) (c : R) (f : Nat → R) :
    sumRange n (fun i => c * f i) = c * sumRange n f := by
  induction n with
  | zero => simp only [sumRange_zero]; grind
  | succ n ih => simp only [sumRange_succ, ih]; grind

theorem sumRange_mul_right (n : Nat) (f : Nat → R) (c : R) :
    sumRange n (fun i => f i * c) = sumRange n f * c := by
  induction n with
  | zero => simp only [sumRange_zero]; grind
  | succ n ih => simp only [sumRange_succ, ih]; grind

theorem sumRange_nonneg {n : Nat} {f : Nat → R} (h : ∀ i, i < n → (0 : R) ≤ f i) :
    (0 : R) ≤ sumRange n f := by
  induction n with
  | zero => simp only [sumRange_zero]; grind
  | succ n ih =>
    simp only [sumRange_succ]
    have h1 := ih (fun i hi => h i (Nat.lt_succ_of_lt hi))
    have h2 := h n (Nat.lt_succ_self n)
    grind

theorem sumRange_le_sumRange {n : Nat} {f g : Nat → R} (h : ∀ i, i < n → f i ≤ g i) :
    sumRange n f ≤ sumRange n g := by
  induction n with
  | zero => simp only [sumRange_zero]; grind
  | succ n ih =>
    simp only [sumRange_succ]
    have h1 := ih (fun i hi => h i (Nat.lt_succ_of_lt hi))
    have h2 := h n (Nat.lt_succ_self n)
    grind

theorem sumRange_comm (n m : Nat) (f : Nat → Nat → R) :
    sumRange n (fun i => sumRange m (fun j => f i j)) =
      sumRange m (fun j => sumRange n (fun i => f i j)) := by
  induction n with
  | zero =>
    simp only [sumRange_zero]
    induction m with
    | zero => rfl
    | succ m ihm => simp only [sumRange_succ, ← ihm]; grind
  | succ n ihn =>
    simp only [sumRange_succ, ihn, ← sumRange_add]

theorem sumRange_const_zero (n : Nat) : sumRange (R := R) n (fun _ => 0) = 0 := by
  induction n with
  | zero => rfl
  | succ n ih => simp only [sumRange_succ, ih]; grind

theorem listSum_nil {α : Type} (f : α → R) : listSum (R := R) [] f = 0 := rfl

theorem listSum_cons {α : Type} (x : α) (xs : List α) (f : α → R) :
    listSum (R := R) (x :: xs) f = f x + listSum xs f := rfl

theorem listSum_append {α : Type} (xs ys : List α) (f : α → R) :
    listSum (xs ++ ys) f = listSum xs f + listSum ys f := by
  induction xs with
  | nil => simp only [List.nil_append, listSum_nil]; grind
  | cons x xs ih => simp only [List.cons_append, listSum_cons, ih]; grind

theorem listSum_congr {α : Type} {xs : List α} {f g : α → R} (h : ∀ x ∈ xs, f x = g x) :
    listSum xs f = listSum xs g := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [listSum_cons]
    rw [h x (by simp), ih (fun y hy => h y (by simp [hy]))]

theorem listSum_add {α : Type} (xs : List α) (f g : α → R) :
    listSum xs (fun x => f x + g x) = listSum xs f + listSum xs g := by
  induction xs with
  | nil => simp only [listSum_nil]; grind
  | cons x xs ih => simp only [listSum_cons, ih]; grind

theorem listSum_sub {α : Type} (xs : List α) (f g : α → R) :
    listSum xs (fun x => f x - g x) = listSum xs f - listSum xs g := by
  induction xs with
  | nil => simp only [listSum_nil]; grind
  | cons x xs ih => simp only [listSum_cons, ih]; grind

theorem listSum_mul_left {α : Type} (xs : List α) (c : R) (f : α → R) :
    listSum xs (fun x => c * f x) = c * listSum xs f := by
  induction xs with
  | nil => simp only [listSum_nil]; grind
  | cons x xs ih => simp only [listSum_cons, ih]; grind

theorem listSum_mul_right {α : Type} (xs : List α) (f : α → R) (c : R) :
    listSum xs (fun x => f x * c) = listSum xs f * c := by
  induction xs with
  | nil => simp only [listSum_nil]; grind
  | cons x xs ih => simp only [listSum_cons, ih]; grind

theorem listSum_nonneg {α : Type} {xs : List α} {f : α → R} (h : ∀ x ∈ xs, (0 : R) ≤ f x) :
    (0 : R) ≤ listSum xs f := by
  induction xs with
  | nil => simp only [listSum_nil]; grind
  | cons x xs ih =>
    simp only [listSum_cons]
    have h1 := h x (by simp)
    have h2 := ih (fun y hy => h y (by simp [hy]))
    grind

theorem listSum_le_listSum {α : Type} {xs : List α} {f g : α → R}
    (h : ∀ x ∈ xs, f x ≤ g x) : listSum xs f ≤ listSum xs g := by
  induction xs with
  | nil => simp only [listSum_nil]; grind
  | cons x xs ih =>
    simp only [listSum_cons]
    have h1 := h x (by simp)
    have h2 := ih (fun y hy => h y (by simp [hy]))
    grind

theorem listSum_comm {α β : Type} (xs : List α) (ys : List β) (f : α → β → R) :
    listSum xs (fun x => listSum ys (fun y => f x y)) =
      listSum ys (fun y => listSum xs (fun x => f x y)) := by
  induction xs with
  | nil =>
    simp only [listSum_nil]
    induction ys with
    | nil => rfl
    | cons y ys ihy => simp only [listSum_cons, ← ihy]; grind
  | cons x xs ihx =>
    simp only [listSum_cons, ihx, ← listSum_add]

theorem listSum_map {α β : Type} (xs : List α) (g : α → β) (f : β → R) :
    listSum (xs.map g) f = listSum xs (fun x => f (g x)) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [List.map_cons, listSum_cons, ih]

theorem listSum_flatMap {α β : Type} (xs : List α) (g : α → List β) (f : β → R) :
    listSum (xs.flatMap g) f = listSum xs (fun x => listSum (g x) f) := by
  induction xs with
  | nil => rfl
  | cons x xs ih => simp only [List.flatMap_cons, listSum_append, listSum_cons, ih]

end FiniteSums

section LogConcave

variable {R : Type} [Lean.Grind.Field R] [LE R] [LT R]
  [Std.IsLinearOrder R] [Std.LawfulOrderLT R] [Lean.Grind.OrderedRing R]

/-- A nonnegative sequence `w : ℕ → R` is log-concave with interval support (no internal zeros). -/
structure LogConcaveInterval (w : Nat → R) : Prop where
  nonneg : ∀ k, (0 : R) ≤ w k
  no_internal_zeros : ∀ a b c, a ≤ b → b ≤ c → (0 : R) < w a → (0 : R) < w c → (0 : R) < w b
  log_concave : ∀ k, w k * w (k + 2) ≤ w (k + 1) * w (k + 1)

/-- Key shifted 2×2 inequality: for all `i ≤ j`, `w i * w (j + 1) ≤ w (i + 1) * w j`,
including boundary zeros. -/
theorem LogConcaveInterval.shifted_cross_le {w : Nat → R} (hw : LogConcaveInterval w) :
    ∀ {i j : Nat}, i ≤ j → w i * w (j + 1) ≤ w (i + 1) * w j := by
  intro i j hij
  obtain ⟨d, rfl⟩ := Nat.exists_eq_add_of_le hij
  induction d with
  | zero =>
    simp only [Nat.add_zero]
    grind
  | succ d ih =>
    have h1 : w i * w (i + d + 1) ≤ w (i + 1) * w (i + d) := ih (Nat.le_add_right i d)
    have h2 : w (i + d) * w (i + d + 2) ≤ w (i + d + 1) * w (i + d + 1) := hw.log_concave (i + d)
    have hwi : (0 : R) ≤ w i := hw.nonneg i
    have hwi1 : (0 : R) ≤ w (i + 1) := hw.nonneg (i + 1)
    have hwid : (0 : R) ≤ w (i + d) := hw.nonneg (i + d)
    have hwid1 : (0 : R) ≤ w (i + d + 1) := hw.nonneg (i + d + 1)
    have hwid2 : (0 : R) ≤ w (i + d + 2) := hw.nonneg (i + d + 2)
    have heqA : i + (d + 1) + 1 = i + d + 2 := by omega
    have heqB : i + (d + 1) = i + d + 1 := by omega
    rw [heqA, heqB]
    by_cases hzero : w i = 0 ∨ w (i + d + 2) = 0
    · rcases hzero with hi0 | hd0
      · rw [hi0]
        have := mul_nonneg hwi1 hwid1
        grind
      · rw [hd0]
        have := mul_nonneg hwi1 hwid1
        grind
    · have hpi : (0 : R) < w i := by grind
      have hp2 : (0 : R) < w (i + d + 2) := by grind
      have hpd : (0 : R) < w (i + d) :=
        hw.no_internal_zeros i (i + d) (i + d + 2) (by omega) (by omega) hpi hp2
      have hpd1 : (0 : R) < w (i + d + 1) :=
        hw.no_internal_zeros i (i + d + 1) (i + d + 2) (by omega) (by omega) hpi hp2
      have hprod : (w i * w (i + d + 1)) * (w (i + d) * w (i + d + 2)) ≤
          (w (i + 1) * w (i + d)) * (w (i + d + 1) * w (i + d + 1)) :=
        mul_le_mul_nonneg (mul_nonneg hwi hwid1) (mul_nonneg hwid1 hwid1) h1 h2
      have hpos : (0 : R) < w (i + d) * w (i + d + 1) := mul_pos hpd hpd1
      apply le_of_mul_le_mul_pos_right hpos
      have eL : (w i * w (i + d + 2)) * (w (i + d) * w (i + d + 1)) =
          (w i * w (i + d + 1)) * (w (i + d) * w (i + d + 2)) := by grind
      have eR : (w (i + 1) * w (i + d + 1)) * (w (i + d) * w (i + d + 1)) =
          (w (i + 1) * w (i + d)) * (w (i + d + 1) * w (i + d + 1)) := by grind
      grind

/-- Pointwise product of two `LogConcaveInterval` sequences is `LogConcaveInterval`. -/
theorem LogConcaveInterval.mul {u v : Nat → R}
    (hu : LogConcaveInterval u) (hv : LogConcaveInterval v) :
    LogConcaveInterval (fun k => u k * v k) where
  nonneg k := mul_nonneg (hu.nonneg k) (hv.nonneg k)
  no_internal_zeros a b c hab hbc ha hc := by
    have hua := hu.nonneg a; have hva := hv.nonneg a
    have huc := hu.nonneg c; have hvc := hv.nonneg c
    have hua' : (0 : R) < u a := by
      apply Classical.byContradiction; intro h; have : u a = 0 := by grind
      rw [this] at ha; grind
    have hva' : (0 : R) < v a := by
      apply Classical.byContradiction; intro h; have : v a = 0 := by grind
      rw [this] at ha; grind
    have huc' : (0 : R) < u c := by
      apply Classical.byContradiction; intro h; have : u c = 0 := by grind
      rw [this] at hc; grind
    have hvc' : (0 : R) < v c := by
      apply Classical.byContradiction; intro h; have : v c = 0 := by grind
      rw [this] at hc; grind
    exact mul_pos (hu.no_internal_zeros a b c hab hbc hua' huc')
      (hv.no_internal_zeros a b c hab hbc hva' hvc')
  log_concave k := by
    have hprod := mul_le_mul_nonneg
      (mul_nonneg (hu.nonneg k) (hu.nonneg (k + 2)))
      (mul_nonneg (hv.nonneg (k + 1)) (hv.nonneg (k + 1)))
      (hu.log_concave k) (hv.log_concave k)
    grind

/-- Constant `1` sequence is `LogConcaveInterval`. -/
theorem LogConcaveInterval.const_one : LogConcaveInterval (fun _ => (1 : R)) where
  nonneg _ := by grind
  no_internal_zeros _ _ _ _ _ _ _ := by grind
  log_concave _ := by grind

/-- Interval indicator `1_{a ≤ k ≤ b}` is `LogConcaveInterval`. -/
theorem LogConcaveInterval.indicator_interval (a b : Nat) :
    LogConcaveInterval (fun k => if a ≤ k ∧ k ≤ b then (1 : R) else 0) where
  nonneg k := by split <;> grind
  no_internal_zeros x y z hxy hyz hx hz := by
    split at hx <;> split at hz <;> split <;> (try omega) <;> grind
  log_concave k := by
    split <;> split <;> split <;> (try omega) <;> grind

/-- Falling factorial `(s)_a = s * (s - 1) * ... * (s - a + 1)` as a natural number. -/
def fallingFact (s a : Nat) : Nat :=
  match a with
  | 0 => 1
  | a + 1 => if s < a + 1 then 0 else (s - a) * fallingFact s a

theorem fallingFact_eq_zero_of_lt {s a : Nat} (h : s < a) : fallingFact s a = 0 := by
  cases a with
  | zero => omega
  | succ a =>
    simp only [fallingFact]
    split
    · rfl
    · omega

theorem fallingFact_pos_of_le {s a : Nat} (h : a ≤ s) : 0 < fallingFact s a := by
  induction a with
  | zero => simp [fallingFact]
  | succ a ih =>
    simp only [fallingFact]
    have hnot : ¬ (s < a + 1) := by omega
    rw [ite_eq_right hnot]
    exact Nat.mul_pos (by omega) (ih (by omega))

theorem fallingFact_succ_step (s a : Nat) (h : a ≤ s) :
    fallingFact (s + 1) a * (s + 1 - a) = (s + 1) * fallingFact s a := by
  induction a with
  | zero => simp [fallingFact]
  | succ a ih =>
    simp only [fallingFact]
    have h1 : ¬ (s + 1 < a + 1) := by omega
    have h2 : ¬ (s < a + 1) := by omega
    rw [ite_eq_right h1, ite_eq_right h2]
    have ih' := ih (by omega)
    have eq2 : s + 1 - (a + 1) = s - a := by omega
    rw [eq2]
    calc (s + 1 - a) * fallingFact (s + 1) a * (s - a)
        = (fallingFact (s + 1) a * (s + 1 - a)) * (s - a) := by grind
      _ = ((s + 1) * fallingFact s a) * (s - a) := by rw [ih']
      _ = (s + 1) * ((s - a) * fallingFact s a) := by grind

theorem fallingFact_log_concave_nat (k a : Nat) :
    fallingFact k a * fallingFact (k + 2) a ≤ fallingFact (k + 1) a * fallingFact (k + 1) a := by
  by_cases hka : k < a
  · rw [fallingFact_eq_zero_of_lt hka]; simp
  · have hge : a ≤ k := by omega
    have hs1 := fallingFact_succ_step k a hge
    have hs2 := fallingFact_succ_step (k + 1) a (by omega)
    have hmul : (k + 1) * (k + 2 - a) * (fallingFact k a * fallingFact (k + 2) a) =
        (k + 1 - a) * (k + 2) * (fallingFact (k + 1) a * fallingFact (k + 1) a) := by
      calc (k + 1) * (k + 2 - a) * (fallingFact k a * fallingFact (k + 2) a)
          = ((k + 1) * fallingFact k a) * (fallingFact (k + 2) a * (k + 2 - a)) := by grind
        _ = (fallingFact (k + 1) a * (k + 1 - a)) * ((k + 2) * fallingFact (k + 1) a) := by rw [hs1, hs2]
        _ = (k + 1 - a) * (k + 2) * (fallingFact (k + 1) a * fallingFact (k + 1) a) := by grind
    have hcoeff : (k + 1 - a) * (k + 2) ≤ (k + 1) * (k + 2 - a) := by
      have : (k + 1 - a) * (k + 2) + a = (k + 1) * (k + 2 - a) := by
        have h1 : k + 2 - a = (k + 1 - a) + 1 := by omega
        rw [h1]
        have h2 : (k + 1 - a) + a = k + 1 := by omega
        grind
      omega
    have hpos : 0 < (k + 1) * (k + 2 - a) := Nat.mul_pos (by omega) (by omega)
    have hle : (k + 1) * (k + 2 - a) * (fallingFact k a * fallingFact (k + 2) a) ≤
        (k + 1) * (k + 2 - a) * (fallingFact (k + 1) a * fallingFact (k + 1) a) := by
      rw [hmul]
      exact Nat.mul_le_mul_right _ hcoeff
    exact Nat.le_of_mul_le_mul_left hle hpos

/-- `s ↦ (s)_a` is `LogConcaveInterval` over `R`. -/
theorem LogConcaveInterval.fallingFact_seq (a : Nat) :
    LogConcaveInterval (fun s => natToR (R := R) (fallingFact s a)) where
  nonneg s := natToR_nonneg _
  no_internal_zeros x y z hxy hyz hx _ := by
    have hxa : a ≤ x := by
      apply Classical.byContradiction; intro hlt
      have h0 : fallingFact x a = 0 := fallingFact_eq_zero_of_lt (by omega)
      rw [h0, natToR_zero] at hx
      grind
    exact natToR_pos (fallingFact_pos_of_le (by omega))
  log_concave k := by
    have hnat := fallingFact_log_concave_nat k a
    have hcast : natToR (R := R) (fallingFact k a * fallingFact (k + 2) a) ≤
        natToR (R := R) (fallingFact (k + 1) a * fallingFact (k + 1) a) := natToR_le_natToR hnat
    rw [natToR_mul, natToR_mul] at hcast
    exact hcast

/-- Reversing a `LogConcaveInterval` sequence on `0..m` preserves `LogConcaveInterval`. -/
theorem LogConcaveInterval.reverse {w : Nat → R} (hw : LogConcaveInterval w) (m : Nat) :
    LogConcaveInterval (fun s => if s ≤ m then w (m - s) else 0) where
  nonneg s := by
    split
    · exact hw.nonneg _
    · grind
  no_internal_zeros x y z hxy hyz hx hz := by
    split at hx
    · split at hz
      · split
        · exact hw.no_internal_zeros (m - z) (m - y) (m - x) (by omega) (by omega) hz hx
        · omega
      · grind
    · grind
  log_concave k := by
    by_cases h2 : k + 2 ≤ m
    · have h0 : k ≤ m := by omega
      have h1 : k + 1 ≤ m := by omega
      simp only [ite_eq_left h0, ite_eq_left h1, ite_eq_left h2]
      have e1 : m - (k + 1) = (m - (k + 2)) + 1 := by omega
      have e2 : m - k = (m - (k + 2)) + 2 := by omega
      rw [e1, e2]
      have hlc := hw.log_concave (m - (k + 2))
      grind
    · simp only [ite_eq_right h2]
      have hnon : (0 : R) ≤ (if k + 1 ≤ m then w (m - (k + 1)) else 0) := by
        split
        · exact hw.nonneg _
        · grind
      have hsq := mul_nonneg hnon hnon
      grind

/-- The slot-conditioning likelihood `s ↦ (s)_a * (m - s)_d` (zero for `s > m`) is `LogConcaveInterval`. -/
theorem LogConcaveInterval.slotLikelihood (m a d : Nat) :
    LogConcaveInterval (fun s =>
      natToR (R := R) (fallingFact s a) * (if s ≤ m then natToR (R := R) (fallingFact (m - s) d) else 0)) :=
  LogConcaveInterval.mul
    (LogConcaveInterval.fallingFact_seq a)
    (LogConcaveInterval.reverse (LogConcaveInterval.fallingFact_seq d) m)

/-! ### Symmetric unimodal decomposition of `g(k) = w(h + k) * w(h + d - k)` -/

/-- Step toward the middle: for `2 * k < d`, `w(h+k)w(h+d-k) ≤ w(h+k+1)w(h+d-k-1)`. -/
theorem LogConcaveInterval.toward_center {w : Nat → R} (hw : LogConcaveInterval w)
    (h d k : Nat) (hk : 2 * k < d) :
    w (h + k) * w (h + (d - k)) ≤ w (h + (k + 1)) * w (h + (d - (k + 1))) := by
  have h1 := hw.shifted_cross_le (i := h + k) (j := h + (d - (k + 1))) (by omega)
  have heq1 : h + (d - (k + 1)) + 1 = h + (d - k) := by omega
  have heq2 : h + k + 1 = h + (k + 1) := by omega
  rw [heq1, heq2] at h1
  exact h1

/-- Step increments `c(0) = g(0)`, `c(ℓ + 1) = g(ℓ + 1) - g(ℓ)`. -/
def symInc (g : Nat → R) (ℓ : Nat) : R :=
  match ℓ with
  | 0 => g 0
  | ℓ + 1 => g (ℓ + 1) - g ℓ

theorem sumRange_symInc (g : Nat → R) (m : Nat) :
    sumRange (m + 1) (symInc g) = g m := by
  induction m with
  | zero => simp [sumRange, symInc]; grind
  | succ m ih =>
    rw [sumRange_succ, ih]
    dsimp [symInc]
    grind

/-- Centered interval indicator decomposition: for any `w` with `LogConcaveInterval w`,
`g(k) = w(h+k) * w(h + d - k)` equals a nonnegative linear combination of
`1_{ℓ ≤ k ∧ ℓ ≤ d - k}` over `0 ≤ ℓ ≤ d / 2`. -/
theorem LogConcaveInterval.symmetric_unimodal_decomp {w : Nat → R} (hw : LogConcaveInterval w)
    (h d : Nat) :
    (∀ ℓ, ℓ ≤ d / 2 → (0 : R) ≤ symInc (fun k => w (h + k) * w (h + (d - k))) ℓ) ∧
    (∀ k, k ≤ d →
      w (h + k) * w (h + (d - k)) =
        sumRange (d / 2 + 1) (fun ℓ =>
          symInc (fun t => w (h + t) * w (h + (d - t))) ℓ *
            (if ℓ ≤ k ∧ ℓ ≤ d - k then (1 : R) else 0))) := by
  let g : Nat → R := fun k => w (h + k) * w (h + (d - k))
  constructor
  · intro ℓ hℓ
    cases ℓ with
    | zero =>
      dsimp [symInc]
      exact mul_nonneg (hw.nonneg (h + 0)) (hw.nonneg (h + (d - 0)))
    | succ ℓ =>
      dsimp [symInc]
      have hstep := hw.toward_center h d ℓ (by omega)
      grind
  · intro k hk
    let m := min k (d - k)
    have hgm : g m = g k := by
      dsimp [g, m]
      by_cases hkd : k ≤ d - k
      · rw [Nat.min_eq_left hkd]
      · rw [Nat.min_eq_right (by omega)]
        have hdd : d - (d - k) = k := by omega
        rw [hdd]; grind
    have hsplit : ∀ N, m < N →
        sumRange N (fun ℓ => symInc g ℓ * (if ℓ ≤ k ∧ ℓ ≤ d - k then (1 : R) else 0)) =
          sumRange (m + 1) (symInc g) := by
      intro N hN
      induction N with
      | zero => omega
      | succ N ih =>
        by_cases hEq : N = m
        · subst hEq
          apply sumRange_congr
          intro ℓ hℓ
          have hcond : ℓ ≤ k ∧ ℓ ≤ d - k := by omega
          rw [ite_eq_left hcond]; grind
        · rw [sumRange_succ, ih (by omega)]
          have hnot : ¬ (N ≤ k ∧ N ≤ d - k) := by omega
          rw [ite_eq_right hnot]; grind
    change g k = _
    rw [← hgm, ← sumRange_symInc g m, ← hsplit (d / 2 + 1) (by omega)]

/-! ### Ordered 2×2 minor inequalities imply covariance ≤ 0 and expectation order -/

/-- General unnormalized expectation comparison under ordered 2×2 minors. -/
theorem ordered_2x2_expectation_le {n : Nat} (p q g : Nat → R)
    (hg : ∀ i j, i ≤ j → j < n → g i ≤ g j)
    (h : ∀ i j, i ≤ j → j < n → p i * q j ≤ p j * q i) :
    sumRange n (fun i => g i * q i) * sumRange n p ≤
      sumRange n (fun i => g i * p i) * sumRange n q := by
  let D : Nat → Nat → R := fun i j => g i * p i * q j - g i * q i * p j
  have hpair : ∀ i j, i < n → j < n → (0 : R) ≤ D i j + D j i := by
    intro i j hi hj
    have heq : D i j + D j i = (g j - g i) * (p j * q i - p i * q j) := by dsimp [D]; grind
    rw [heq]
    by_cases hij : i ≤ j
    · exact mul_nonneg (by have := hg i j hij hj; grind) (by have := h i j hij hj; grind)
    · have hji : j ≤ i := by omega
      exact mul_nonneg_of_nonpos_of_nonpos
        (by have := hg j i hji hi; grind) (by have := h j i hji hi; grind)
  have hsum : (0 : R) ≤ sumRange n (fun i => sumRange n (fun j => D i j + D j i)) :=
    sumRange_nonneg fun i hi => sumRange_nonneg fun j hj => hpair i j hi hj
  have hsplit : sumRange n (fun i => sumRange n (fun j => D i j + D j i)) =
      sumRange n (fun i => sumRange n (fun j => D i j)) +
      sumRange n (fun i => sumRange n (fun j => D j i)) := by
    rw [← sumRange_add]
    apply sumRange_congr; intro i _
    exact sumRange_add n (fun j => D i j) (fun j => D j i)
  have hcomm : sumRange n (fun i => sumRange n (fun j => D j i)) =
      sumRange n (fun i => sumRange n (fun j => D i j)) := (sumRange_comm n n D).symm
  have hDnonneg : (0 : R) ≤ sumRange n (fun i => sumRange n (fun j => D i j)) := by grind
  have hDeval : sumRange n (fun i => sumRange n (fun j => D i j)) =
      sumRange n (fun i => g i * p i) * sumRange n q -
      sumRange n (fun i => g i * q i) * sumRange n p := by
    have hinner : ∀ i, sumRange n (fun j => D i j) =
        (g i * p i) * sumRange n q - (g i * q i) * sumRange n p := by
      intro i; dsimp [D]
      rw [sumRange_sub, sumRange_mul_left, sumRange_mul_left]
    rw [sumRange_congr (fun i _ => hinner i), sumRange_sub, sumRange_mul_right, sumRange_mul_right]
  grind

/-- If a joint table `p i j` on `{0..n-1} × {0..m-1}` satisfies `p i j * p i' j' ≤ p i j' * p i' j`
for all `i ≤ i'` and `j ≤ j'`, then `Cov(f(I), g(J)) ≤ 0` in unnormalized form. -/
theorem ordered_2x2_cov_nonpos {n m : Nat} (p : Nat → Nat → R) (f g : Nat → R)
    (hf : ∀ i i', i ≤ i' → i' < n → f i ≤ f i')
    (hg : ∀ j j', j ≤ j' → j' < m → g j ≤ g j')
    (hminor : ∀ i i' j j', i ≤ i' → i' < n → j ≤ j' → j' < m →
      p i j * p i' j' ≤ p i j' * p i' j) :
    sumRange n (fun i => sumRange m (fun j => f i * g j * p i j)) *
        sumRange n (fun i => sumRange m (fun j => p i j)) ≤
      sumRange n (fun i => sumRange m (fun j => f i * p i j)) *
        sumRange n (fun i => sumRange m (fun j => g j * p i j)) := by
  let S : Nat → Nat → R := fun i i' =>
    sumRange m (fun j => sumRange m (fun j' =>
      (f i' - f i) * (g j' - g j) * (p i j' * p i' j - p i j * p i' j')))
  have hSnonneg : (0 : R) ≤ sumRange n (fun i => sumRange n (fun i' => S i i')) := by
    apply sumRange_nonneg; intro i hi
    apply sumRange_nonneg; intro i' hi'
    apply sumRange_nonneg; intro j hj
    apply sumRange_nonneg; intro j' hj'
    by_cases hii' : i ≤ i' <;> by_cases hjj' : j ≤ j'
    · have h1 := hf i i' hii' hi'; have h2 := hg j j' hjj' hj'
      have h3 := hminor i i' j j' hii' hi' hjj' hj'
      exact mul_nonneg (mul_nonneg (by grind) (by grind)) (by grind)
    · have h1 := hf i i' hii' hi'; have h2 := hg j' j (by omega) hj
      have h3 := hminor i i' j' j hii' hi' (by omega) hj
      exact mul_nonneg_of_nonpos_of_nonpos
        (mul_nonpos_of_nonneg_of_nonpos (by grind) (by grind)) (by grind)
    · have h1 := hf i' i (by omega) hi; have h2 := hg j j' hjj' hj'
      have h3 := hminor i' i j j' (by omega) hi hjj' hj'
      exact mul_nonneg_of_nonpos_of_nonpos
        (mul_nonpos_of_nonpos_of_nonneg (by grind) (by grind)) (by grind)
    · have h1 := hf i' i (by omega) hi; have h2 := hg j' j (by omega) hj
      have h3 := hminor i' i j' j (by omega) hi (by omega) hj
      exact mul_nonneg (mul_nonneg_of_nonpos_of_nonpos (by grind) (by grind)) (by grind)
  let Z := sumRange n (fun i => sumRange m (fun j => p i j))
  let F := sumRange n (fun i => sumRange m (fun j => f i * p i j))
  let G := sumRange n (fun i => sumRange m (fun j => g j * p i j))
  let FG := sumRange n (fun i => sumRange m (fun j => f i * g j * p i j))
  have hprod4 : ∀ (A B : Nat → Nat → R),
      sumRange n (fun i => sumRange n (fun i' =>
        sumRange m (fun j => sumRange m (fun j' => A i j * B i' j')))) =
      sumRange n (fun i => sumRange m (fun j => A i j)) *
        sumRange n (fun i' => sumRange m (fun j' => B i' j')) := by
    intro A B
    have step1 : ∀ i i',
        sumRange m (fun j => sumRange m (fun j' => A i j * B i' j')) =
          sumRange m (fun j => A i j) * sumRange m (fun j' => B i' j') := by
      intro i i'
      rw [sumRange_congr (fun j _ => sumRange_mul_left m (A i j) (fun j' => B i' j')), sumRange_mul_right]
    have h2 : ∀ i, sumRange n (fun i' => sumRange m (fun j => sumRange m (fun j' => A i j * B i' j'))) =
        sumRange m (fun j => A i j) * sumRange n (fun i' => sumRange m (fun j' => B i' j')) := by
      intro i
      rw [sumRange_congr (fun i' _ => step1 i i'), sumRange_mul_left]
    rw [sumRange_congr (fun i _ => h2 i), sumRange_mul_right]
  have hprod4_swap : ∀ (A B : Nat → Nat → R),
      sumRange n (fun i => sumRange n (fun i' =>
        sumRange m (fun j => sumRange m (fun j' => A i j' * B i' j)))) =
      sumRange n (fun i => sumRange m (fun j => A i j)) *
        sumRange n (fun i' => sumRange m (fun j' => B i' j')) := by
    intro A B
    have hswap : ∀ i i',
        sumRange m (fun j => sumRange m (fun j' => A i j' * B i' j)) =
          sumRange m (fun j => sumRange m (fun j' => A i j * B i' j')) :=
      fun i i' => sumRange_comm m m (fun j j' => A i j' * B i' j)
    rw [sumRange_congr (fun i _ => sumRange_congr (fun i' _ => hswap i i'))]
    exact hprod4 A B
  have hS_eq : sumRange n (fun i => sumRange n (fun i' => S i i')) = 4 * (F * G - FG * Z) := by
    let T1 i i' j j' := (g j' * p i j') * (f i' * p i' j)
    let T2 i i' j j' := (p i j') * (f i' * g j * p i' j)
    let T3 i i' j j' := (f i * g j' * p i j') * (p i' j)
    let T4 i i' j j' := (f i * p i j') * (g j * p i' j)
    let T5 i i' j j' := (p i j) * (f i' * g j' * p i' j')
    let T6 i i' j j' := (g j * p i j) * (f i' * p i' j')
    let T7 i i' j j' := (f i * p i j) * (g j' * p i' j')
    let T8 i i' j j' := (f i * g j * p i j) * (p i' j')
    have hpt : ∀ i i' j j',
        (f i' - f i) * (g j' - g j) * (p i j' * p i' j - p i j * p i' j') =
          (T1 i i' j j' + T4 i i' j j' + T6 i i' j j' + T7 i i' j j') -
          (T2 i i' j j' + T3 i i' j j' + T5 i i' j j' + T8 i i' j j') := by
      intro i i' j j'; dsimp [T1, T2, T3, T4, T5, T6, T7, T8]; grind
    let sum4 (T : Nat → Nat → Nat → Nat → R) : R :=
      sumRange n (fun i => sumRange n (fun i' => sumRange m (fun j => sumRange m (fun j' => T i i' j j'))))
    have h4add : ∀ (A B : Nat → Nat → Nat → Nat → R),
        sum4 (fun i i' j j' => A i i' j j' + B i i' j j') = sum4 A + sum4 B := by
      intro A B; dsimp [sum4]; simp only [sumRange_add]
    have h4sub : ∀ (A B : Nat → Nat → Nat → Nat → R),
        sum4 (fun i i' j j' => A i i' j j' - B i i' j j') = sum4 A - sum4 B := by
      intro A B; dsimp [sum4]; simp only [sumRange_sub]
    have hcongr : sumRange n (fun i => sumRange n (fun i' => S i i')) =
        sum4 (fun i i' j j' =>
          (T1 i i' j j' + T4 i i' j j' + T6 i i' j j' + T7 i i' j j') -
          (T2 i i' j j' + T3 i i' j j' + T5 i i' j j' + T8 i i' j j')) := by
      dsimp [S, sum4]
      apply sumRange_congr; intro i _
      apply sumRange_congr; intro i' _
      apply sumRange_congr; intro j _
      apply sumRange_congr; intro j' _
      exact hpt i i' j j'
    rw [hcongr, h4sub, h4add, h4add, h4add, h4add, h4add, h4add]
    have e1 : sum4 T1 = G * F := hprod4_swap (fun i j => g j * p i j) (fun i' j' => f i' * p i' j')
    have e2 : sum4 T2 = Z * FG := hprod4_swap (fun i j => p i j) (fun i' j' => f i' * g j' * p i' j')
    have e3 : sum4 T3 = FG * Z := hprod4_swap (fun i j => f i * g j * p i j) (fun i' j' => p i' j')
    have e4 : sum4 T4 = F * G := hprod4_swap (fun i j => f i * p i j) (fun i' j' => g j' * p i' j')
    have e5 : sum4 T5 = Z * FG := hprod4 (fun i j => p i j) (fun i' j' => f i' * g j' * p i' j')
    have e6 : sum4 T6 = G * F := hprod4 (fun i j => g j * p i j) (fun i' j' => f i' * p i' j')
    have e7 : sum4 T7 = F * G := hprod4 (fun i j => f i * p i j) (fun i' j' => g j' * p i' j')
    have e8 : sum4 T8 = FG * Z := hprod4 (fun i j => f i * g j * p i j) (fun i' j' => p i' j')
    rw [e1, e2, e3, e4, e5, e6, e7, e8]
    grind
  have hfinal : FG * Z ≤ F * G := by rw [hS_eq] at hSnonneg; grind
  exact hfinal

/-- Same-urn pairwise negative correlation from ULC:
Given `q : ℕ → R` with `LogConcaveInterval q`, `M` free slots, `a` fixed ones,
and nonnegative multiplicities `c k` (e.g., `C(M - 1, k)`), the unnormalized expected count
of remaining ones given a free slot is `1` is at most that given it is `0`. -/
theorem ulc_same_urn_pair_nc {q : Nat → R} (hq : LogConcaveInterval q)
    (a M : Nat) (c : Nat → R) (hc : ∀ k, (0 : R) ≤ c k) :
    sumRange M (fun k => natToR (R := R) k * (c k * q (a + 1 + k))) *
        sumRange M (fun k => c k * q (a + k)) ≤
      sumRange M (fun k => natToR (R := R) k * (c k * q (a + k))) *
        sumRange M (fun k => c k * q (a + 1 + k)) := by
  apply ordered_2x2_expectation_le (fun k => c k * q (a + k)) (fun k => c k * q (a + 1 + k))
    (fun k => natToR (R := R) k)
  · intro i j hij _
    exact natToR_le_natToR hij
  · intro i j hij _
    have hshift := hq.shifted_cross_le (i := a + i) (j := a + j) (by omega)
    have heq1 : a + i + 1 = a + 1 + i := by omega
    have heq2 : a + j + 1 = a + 1 + j := by omega
    rw [heq1, heq2] at hshift
    have hmul := mul_le_mul_left (mul_nonneg (hc i) (hc j)) hshift
    grind

end LogConcave

end IntervalUrnCNA
