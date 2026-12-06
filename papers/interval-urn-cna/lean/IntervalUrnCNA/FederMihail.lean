/-
# Borcea–Brändén–Liggett (2009) Theorem 4.8 / Feder–Mihail (1992) + Lyons (2003)

Self-contained, zero-Mathlib, zero-`sorry` formalization over any linearly ordered field `R`:
If a class `𝒮` of nonnegative weight functions on `{0, 1}^N` is:
1. closed under single-coordinate conditioning (`condBit`),
2. homogeneous on its support (constant Hamming weight), and
3. pairwise negatively correlated on distinct coordinates,
then every `μ ∈ 𝒮` is **conditionally negatively associated (CNA)**: for any two increasing
functions `F, G : (Fin N → Bool) → R` depending on disjoint coordinate sets `I, J`,
`Cov_μ(F, G) ≤ 0` (stated in denominator-free unnormalized form `E[FG] * Z ≤ E[F] * E[G]`).

By conditioning via zeroing out `x i ≠ b` (without changing `N`), every coordinate keeps its
index and induction runs purely on `freeCount μ` (number of non-degenerate coordinates).
-/

import IntervalUrnCNA.LogConcave

namespace IntervalUrnCNA

set_option linter.unusedSectionVars false

section FederMihail

open Classical

variable {R : Type} [Lean.Grind.Field R] [LE R] [LT R]
  [Std.IsLinearOrder R] [Std.LawfulOrderLT R] [Lean.Grind.OrderedRing R]

/-! ### Boolean cube enumeration and basic functionals -/

/-- Append a last coordinate `b` to a configuration `x : Fin n → Bool`. -/
def snocCfg {n : Nat} (b : Bool) (x : Fin n → Bool) : Fin (n + 1) → Bool :=
  fun i => if h : i.val < n then x ⟨i.val, h⟩ else b

/-- Canonical list of all `2^n` configurations `Fin n → Bool`. -/
def allConfigs : (n : Nat) → List (Fin n → Bool)
  | 0 => [fun i => Fin.elim0 i]
  | n + 1 => (allConfigs n).map (snocCfg false) ++ (allConfigs n).map (snocCfg true)

theorem mem_allConfigs {n : Nat} (x : Fin n → Bool) : x ∈ allConfigs n := by
  induction n with
  | zero =>
    simp only [allConfigs, List.mem_singleton]
    funext i; exact Fin.elim0 i
  | succ n ih =>
    simp only [allConfigs, List.mem_append, List.mem_map]
    let x' : Fin n → Bool := fun i => x ⟨i.val, by omega⟩
    have hx' : x' ∈ allConfigs n := ih x'
    cases hlast : x ⟨n, by omega⟩ with
    | false =>
      left
      refine ⟨x', hx', ?_⟩
      funext i
      dsimp [snocCfg, x']
      split
      · rfl
      · have : i = ⟨n, by omega⟩ := Fin.ext (by have := i.isLt; dsimp; omega)
        rw [this, hlast]
    | true =>
      right
      refine ⟨x', hx', ?_⟩
      funext i
      dsimp [snocCfg, x']
      split
      · rfl
      · have : i = ⟨n, by omega⟩ := Fin.ext (by have := i.isLt; dsimp; omega)
        rw [this, hlast]

/-- List of all `Fin n` indices `0, 1, ..., n-1`. -/
def allFins : (n : Nat) → List (Fin n)
  | 0 => []
  | n + 1 => (allFins n).map (fun i => ⟨i.val, by omega⟩) ++ [⟨n, by omega⟩]

theorem mem_allFins {n : Nat} (i : Fin n) : i ∈ allFins n := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
    simp only [allFins, List.mem_append, List.mem_map, List.mem_singleton]
    by_cases h : i.val < n
    · left
      refine ⟨⟨i.val, h⟩, ih ⟨i.val, h⟩, Fin.ext rfl⟩
    · right
      exact Fin.ext (by have := i.isLt; dsimp; omega)

/-- Indicator `0/1` of coordinate `i` being `true`. -/
def bitInd {N : Nat} (i : Fin N) (x : Fin N → Bool) : R :=
  if x i then 1 else 0

/-- Indicator `0/1` of a boolean event `A`. -/
def evInd {N : Nat} (A : (Fin N → Bool) → Bool) (x : Fin N → Bool) : R :=
  if A x then 1 else 0

/-- Total mass of a weight function `μ` on `{0, 1}^N`. -/
def mass {N : Nat} (μ : (Fin N → Bool) → R) : R :=
  listSum (allConfigs N) μ

/-- Unnormalized expectation `∑_x F(x) μ(x)`. -/
def expSum {N : Nat} (μ : (Fin N → Bool) → R) (F : (Fin N → Bool) → R) : R :=
  listSum (allConfigs N) (fun x => F x * μ x)

/-- Unnormalized covariance numerator `E[FG] * Z - E[F] * E[G]`. -/
def covNum {N : Nat} (μ : (Fin N → Bool) → R) (F G : (Fin N → Bool) → R) : R :=
  expSum μ (fun x => F x * G x) * mass μ - expSum μ F * expSum μ G

/-- Conditioning `μ` on coordinate `i` taking value `b` (by zeroing out `x i ≠ b`). -/
def condBit {N : Nat} (μ : (Fin N → Bool) → R) (i : Fin N) (b : Bool) : (Fin N → Bool) → R :=
  fun x => if x i = b then μ x else 0

/-- Hamming weight `∑_{i : Fin N} 1_{x i = true}` as a `Nat`. -/
def hammingWeight {N : Nat} (x : Fin N → Bool) : Nat :=
  (allFins N).countP (fun i => x i)

/-- Coordinatewise order on `{0, 1}^N`. -/
def cfgLe {N : Nat} (x y : Fin N → Bool) : Prop :=
  ∀ i : Fin N, x i = true → y i = true

/-- A function `F : (Fin N → Bool) → R` is increasing under `cfgLe`. -/
def IsIncreasingFn {N : Nat} (F : (Fin N → Bool) → R) : Prop :=
  ∀ x y : Fin N → Bool, cfgLe x y → F x ≤ F y

/-- A boolean event `A : (Fin N → Bool) → Bool` is increasing under `cfgLe`. -/
def IsIncreasingEv {N : Nat} (A : (Fin N → Bool) → Bool) : Prop :=
  ∀ x y : Fin N → Bool, cfgLe x y → A x = true → A y = true

/-- `F` depends only on coordinates where `S i = true`. -/
def DependsOn {N : Nat} {α : Type} (S : Fin N → Bool) (F : (Fin N → Bool) → α) : Prop :=
  ∀ x y : Fin N → Bool, (∀ i, S i = true → x i = y i) → F x = F y

/-- `F` ignores coordinate `j`. -/
def Ignores {N : Nat} {α : Type} (j : Fin N) (F : (Fin N → Bool) → α) : Prop :=
  ∀ x y : Fin N → Bool, (∀ i, i ≠ j → x i = y i) → F x = F y

theorem dependsOn_ignores {N : Nat} {α : Type} {S : Fin N → Bool} {F : (Fin N → Bool) → α}
    (hS : DependsOn S F) {j : Fin N} (hj : S j = false) : Ignores j F := by
  intro x y hxy
  apply hS
  intro i hi
  have hij : i ≠ j := by intro heq; subst heq; rw [hj] at hi; cases hi
  exact hxy i hij

/-! ### Basic properties of `mass`, `expSum`, `condBit`, `covNum` -/

theorem mass_nonneg {N : Nat} {μ : (Fin N → Bool) → R} (hμ : ∀ x, (0 : R) ≤ μ x) :
    (0 : R) ≤ mass μ :=
  listSum_nonneg (fun x _ => hμ x)

theorem condBit_nonneg {N : Nat} {μ : (Fin N → Bool) → R} (hμ : ∀ x, (0 : R) ≤ μ x)
    (i : Fin N) (b : Bool) : ∀ x, (0 : R) ≤ condBit μ i b x := by
  intro x; dsimp [condBit]; split
  · exact hμ x
  · grind

theorem mass_condBit_le {N : Nat} {μ : (Fin N → Bool) → R} (hμ : ∀ x, (0 : R) ≤ μ x)
    (i : Fin N) (b : Bool) : mass (condBit μ i b) ≤ mass μ := by
  apply listSum_le_listSum
  intro x _; dsimp [condBit]; split
  · grind
  · exact hμ x

theorem condBit_comm {N : Nat} (μ : (Fin N → Bool) → R) (i j : Fin N) (a b : Bool) :
    condBit (condBit μ i a) j b = condBit (condBit μ j b) i a := by
  funext x; dsimp [condBit]
  by_cases hi : x i = a <;> by_cases hj : x j = b <;> simp [hi, hj]

theorem mass_split {N : Nat} (μ : (Fin N → Bool) → R) (i : Fin N) :
    mass μ = mass (condBit μ i true) + mass (condBit μ i false) := by
  dsimp [mass]
  rw [← listSum_add]
  apply listSum_congr
  intro x _
  dsimp [condBit]
  cases x i <;> simp <;> grind

theorem expSum_split {N : Nat} (μ : (Fin N → Bool) → R) (F : (Fin N → Bool) → R) (i : Fin N) :
    expSum μ F = expSum (condBit μ i true) F + expSum (condBit μ i false) F := by
  dsimp [expSum, condBit]
  rw [← listSum_add]
  apply listSum_congr
  intro x _
  cases x i <;> simp <;> grind

theorem expSum_bitInd {N : Nat} (μ : (Fin N → Bool) → R) (i : Fin N) :
    expSum μ (bitInd i) = mass (condBit μ i true) := by
  dsimp [expSum, mass]
  apply listSum_congr
  intro x _
  dsimp [bitInd, condBit]
  cases x i <;> simp <;> grind

theorem expSum_mul_bitInd {N : Nat} (μ : (Fin N → Bool) → R) (F : (Fin N → Bool) → R) (i : Fin N) :
    expSum μ (fun x => F x * bitInd i x) = expSum (condBit μ i true) F := by
  dsimp [expSum, bitInd, condBit]
  apply listSum_congr
  intro x _
  cases x i <;> simp <;> grind

theorem expSum_bitInd_mul {N : Nat} (μ : (Fin N → Bool) → R) (F : (Fin N → Bool) → R) (i : Fin N) :
    expSum μ (fun x => bitInd i x * F x) = expSum (condBit μ i true) F := by
  dsimp [expSum, bitInd, condBit]
  apply listSum_congr
  intro x _
  cases x i <;> simp <;> grind

theorem expSum_const {N : Nat} (μ : (Fin N → Bool) → R) (c : R) :
    expSum μ (fun _ => c) = c * mass μ := by
  dsimp [expSum, mass]
  exact listSum_mul_left (allConfigs N) c μ

theorem expSum_add {N : Nat} (μ : (Fin N → Bool) → R) (F G : (Fin N → Bool) → R) :
    expSum μ (fun x => F x + G x) = expSum μ F + expSum μ G := by
  dsimp [expSum]
  have h : listSum (allConfigs N) (fun x => (F x + G x) * μ x) =
      listSum (allConfigs N) (fun x => F x * μ x + G x * μ x) :=
    listSum_congr (fun x _ => by grind)
  rw [h, listSum_add]

theorem expSum_mul_const {N : Nat} (μ : (Fin N → Bool) → R) (c : R) (F : (Fin N → Bool) → R) :
    expSum μ (fun x => c * F x) = c * expSum μ F := by
  dsimp [expSum]
  have h : listSum (allConfigs N) (fun x => (c * F x) * μ x) =
      listSum (allConfigs N) (fun x => c * (F x * μ x)) :=
    listSum_congr (fun x _ => by grind)
  rw [h, listSum_mul_left]

theorem expSum_congr_on_supp {N : Nat} {μ : (Fin N → Bool) → R} {F G : (Fin N → Bool) → R}
    (hμ : ∀ x, (0 : R) ≤ μ x) (h : ∀ x, (0 : R) < μ x → F x = G x) :
    expSum μ F = expSum μ G := by
  dsimp [expSum]
  apply listSum_congr
  intro x _
  by_cases hx : (0 : R) < μ x
  · rw [h x hx]
  · have h0 : μ x = 0 := by have := hμ x; grind
    rw [h0]; grind

theorem eq_zero_of_mass_eq_zero {N : Nat} {μ : (Fin N → Bool) → R}
    (hμ : ∀ x, (0 : R) ≤ μ x) (hZ : mass μ = 0) (x : Fin N → Bool) : μ x = 0 := by
  have hle : ∀ (xs : List (Fin N → Bool)), (∀ y ∈ xs, (0 : R) ≤ μ y) →
      x ∈ xs → μ x ≤ listSum xs μ := by
    intro xs hnn hmem
    induction xs with
    | nil => cases hmem
    | cons y ys ih =>
      simp only [listSum_cons]
      rcases List.mem_cons.mp hmem with rfl | hmem'
      · have hrest := listSum_nonneg (fun z hz => hnn z (List.mem_cons_of_mem _ hz))
        grind
      · have hy := hnn y (List.mem_cons_self ..)
        have hrec := ih (fun z hz => hnn z (List.mem_cons_of_mem _ hz)) hmem'
        grind
  have h1 := hle (allConfigs N) (fun y _ => hμ y) (mem_allConfigs x)
  have h2 := hμ x
  dsimp [mass] at hZ
  grind

theorem exists_pos_of_mass_pos {N : Nat} {μ : (Fin N → Bool) → R}
    (hμ : ∀ x, (0 : R) ≤ μ x) (hZ : (0 : R) < mass μ) :
    ∃ x : Fin N → Bool, (0 : R) < μ x := by
  apply Classical.byContradiction; intro hnone
  have hall0 : ∀ x, μ x = 0 := by
    intro x
    have hx := hμ x
    have hnot : ¬ (0 : R) < μ x := fun hp => hnone ⟨x, hp⟩
    grind
  have hZ0 : mass μ = 0 := by
    dsimp [mass]
    have : listSum (allConfigs N) μ = listSum (allConfigs N) (fun _ => (0 : R)) :=
      listSum_congr (fun x _ => hall0 x)
    rw [this]
    have hz : ∀ xs : List (Fin N → Bool), listSum xs (fun _ => (0 : R)) = 0 := by
      intro xs; induction xs with
      | nil => rfl
      | cons _ _ ih => simp only [listSum_cons, ih]; grind
    exact hz (allConfigs N)
  grind

theorem covNum_comm {N : Nat} (μ : (Fin N → Bool) → R) (F G : (Fin N → Bool) → R) :
    covNum μ F G = covNum μ G F := by
  dsimp [covNum]
  have h : expSum μ (fun x => F x * G x) = expSum μ (fun x => G x * F x) := by
    dsimp [expSum]; apply listSum_congr; intro x _; grind
  rw [h]; grind

theorem covNum_const_left {N : Nat} (μ : (Fin N → Bool) → R) (c : R) (G : (Fin N → Bool) → R) :
    covNum μ (fun _ => c) G = 0 := by
  dsimp [covNum]
  rw [expSum_mul_const, expSum_const]
  grind

theorem covNum_const_right {N : Nat} (μ : (Fin N → Bool) → R) (F : (Fin N → Bool) → R) (c : R) :
    covNum μ F (fun _ => c) = 0 := by
  rw [covNum_comm, covNum_const_left]

theorem covNum_add_left {N : Nat} (μ : (Fin N → Bool) → R) (F1 F2 G : (Fin N → Bool) → R) :
    covNum μ (fun x => F1 x + F2 x) G = covNum μ F1 G + covNum μ F2 G := by
  dsimp [covNum]
  have h1 : expSum μ (fun x => (F1 x + F2 x) * G x) =
      expSum μ (fun x => F1 x * G x) + expSum μ (fun x => F2 x * G x) := by
    rw [← expSum_add]; dsimp [expSum]; apply listSum_congr; intro x _; grind
  rw [h1, expSum_add]; grind

theorem covNum_mul_const_left {N : Nat} (μ : (Fin N → Bool) → R) (c : R)
    (F G : (Fin N → Bool) → R) :
    covNum μ (fun x => c * F x) G = c * covNum μ F G := by
  dsimp [covNum]
  have h1 : expSum μ (fun x => (c * F x) * G x) = c * expSum μ (fun x => F x * G x) := by
    rw [← expSum_mul_const]; dsimp [expSum]; apply listSum_congr; intro x _; grind
  rw [h1, expSum_mul_const]; grind

theorem covNum_congr_left {N : Nat} {μ : (Fin N → Bool) → R} {F1 F2 G : (Fin N → Bool) → R}
    (hμ : ∀ x, (0 : R) ≤ μ x) (h : ∀ x, (0 : R) < μ x → F1 x = F2 x) :
    covNum μ F1 G = covNum μ F2 G := by
  dsimp [covNum]
  rw [expSum_congr_on_supp hμ h,
      expSum_congr_on_supp hμ (fun x hx => by rw [h x hx])]

/-- Unnormalized covariance with a single bit `X_i`:
`covNum μ F (bitInd i) = E_{μ₁}[F] * Z₀ - E_{μ₀}[F] * Z₁`. -/
theorem covNum_bitInd_eq {N : Nat} (μ : (Fin N → Bool) → R) (F : (Fin N → Bool) → R) (i : Fin N) :
    covNum μ F (bitInd i) =
      expSum (condBit μ i true) F * mass (condBit μ i false) -
      expSum (condBit μ i false) F * mass (condBit μ i true) := by
  dsimp [covNum]
  rw [expSum_mul_bitInd, expSum_bitInd, mass_split μ i, expSum_split μ F i]
  grind

/-- Exact denominator-free Law of Total Covariance for conditioning on binary variable `X_i`:
`Z₁ * Z₀ * covNum μ F G = Z * (Z₀ * covNum μ₁ F G + Z₁ * covNum μ₀ F G) + covNum μ F X_i * covNum μ G X_i`. -/
theorem law_of_total_cov {N : Nat} (μ : (Fin N → Bool) → R) (F G : (Fin N → Bool) → R) (i : Fin N) :
    let μ1 := condBit μ i true
    let μ0 := condBit μ i false
    mass μ1 * mass μ0 * covNum μ F G =
      mass μ * (mass μ0 * covNum μ1 F G + mass μ1 * covNum μ0 F G) +
      covNum μ F (bitInd i) * covNum μ G (bitInd i) := by
  intro μ1 μ0
  have hZ : mass μ = mass μ1 + mass μ0 := mass_split μ i
  have hF : expSum μ F = expSum μ1 F + expSum μ0 F := expSum_split μ F i
  have hG : expSum μ G = expSum μ1 G + expSum μ0 G := expSum_split μ G i
  have hFG : expSum μ (fun x => F x * G x) =
      expSum μ1 (fun x => F x * G x) + expSum μ0 (fun x => F x * G x) :=
    expSum_split μ (fun x => F x * G x) i
  have hcF : covNum μ F (bitInd i) = expSum μ1 F * mass μ0 - expSum μ0 F * mass μ1 :=
    covNum_bitInd_eq μ F i
  have hcG : covNum μ G (bitInd i) = expSum μ1 G * mass μ0 - expSum μ0 G * mass μ1 :=
    covNum_bitInd_eq μ G i
  dsimp [covNum] at hcF hcG ⊢
  rw [hZ, hF, hG, hFG]
  grind

/-! ### Homogeneity and positive influence -/

/-- `μ` is homogeneous if every configuration in its support has the same Hamming weight. -/
def IsHomogeneous {N : Nat} (μ : (Fin N → Bool) → R) : Prop :=
  ∃ k : Nat, ∀ x : Fin N → Bool, (0 : R) < μ x → hammingWeight x = k

theorem IsHomogeneous.condBit {N : Nat} {μ : (Fin N → Bool) → R}
    (_hμ : ∀ x, (0 : R) ≤ μ x) (hH : IsHomogeneous μ) (i : Fin N) (b : Bool) :
    IsHomogeneous (condBit μ i b) := by
  obtain ⟨k, hk⟩ := hH
  refine ⟨k, fun x hx => hk x ?_⟩
  dsimp [IntervalUrnCNA.condBit] at hx
  split at hx
  · exact hx
  · grind

/-- Sum of `bitInd i x` over all `i ∈ allFins N` equals `natToR (hammingWeight x)`. -/
theorem sum_bitInd_eq_hammingWeight {N : Nat} (x : Fin N → Bool) :
    listSum (allFins N) (fun i => bitInd (R := R) i x) = natToR (hammingWeight x) := by
  dsimp [hammingWeight]
  have hgen : ∀ (xs : List (Fin N)),
      listSum xs (fun i => bitInd (R := R) i x) = natToR (xs.countP (fun i => x i)) := by
    intro xs
    induction xs with
    | nil => rfl
    | cons i xs ih =>
      rw [listSum_cons, List.countP_cons, ih]
      dsimp [bitInd]
      cases x i <;> simp [natToR_succ] <;> grind
  exact hgen (allFins N)

/-- For any homogeneous `μ`, `∑_{i : Fin N} covNum μ F (bitInd i) = 0`. -/
theorem sum_covNum_bitInd_eq_zero {N : Nat} {μ : (Fin N → Bool) → R}
    (hμ : ∀ x, (0 : R) ≤ μ x) (hH : IsHomogeneous μ) (F : (Fin N → Bool) → R) :
    listSum (allFins N) (fun i => covNum μ F (bitInd i)) = 0 := by
  obtain ⟨k, hk⟩ := hH
  have hsum : listSum (allFins N) (fun i => covNum μ F (bitInd i)) =
      covNum μ F (fun x => listSum (allFins N) (fun i => bitInd i x)) := by
    have hgen : ∀ (xs : List (Fin N)),
        listSum xs (fun i => covNum μ F (bitInd i)) =
          covNum μ F (fun x => listSum xs (fun i => bitInd i x)) := by
      intro xs
      induction xs with
      | nil =>
        simp only [listSum_nil]
        exact (covNum_const_right μ F 0).symm
      | cons i xs ih =>
        simp only [listSum_cons, ih]
        rw [covNum_comm μ F (bitInd i), covNum_comm μ F (fun x => listSum xs (fun j => bitInd j x)),
            ← covNum_add_left, covNum_comm]
    exact hgen (allFins N)
  rw [hsum]
  have hconst : ∀ x, (0 : R) < μ x →
      listSum (allFins N) (fun i => bitInd (R := R) i x) = natToR k := by
    intro x hx
    rw [sum_bitInd_eq_hammingWeight, hk x hx]
  rw [covNum_comm, covNum_congr_left hμ hconst, covNum_const_left]

/-! ### Free coordinates and conditioning-closed pairwise-NC classes -/

/-- Coordinate `i` is non-degenerate ("free") under `μ` if both `X_i = 1` and `X_i = 0` have positive mass. -/
def IsFree {N : Nat} (μ : (Fin N → Bool) → R) (i : Fin N) : Prop :=
  (0 : R) < mass (condBit μ i true) ∧ (0 : R) < mass (condBit μ i false)

/-- Number of free coordinates of `μ`. -/
noncomputable def freeCount {N : Nat} (μ : (Fin N → Bool) → R) : Nat :=
  (allFins N).countP (fun i => decide (IsFree μ i))

theorem not_isFree_condBit_self {N : Nat} {μ : (Fin N → Bool) → R}
    (i : Fin N) (b : Bool) : ¬ IsFree (condBit μ i b) i := by
  intro ⟨ht, hf⟩
  cases b with
  | true =>
    have h0 : mass (condBit (condBit μ i true) i false) = 0 := by
      dsimp [mass]
      have : listSum (allConfigs N) (condBit (condBit μ i true) i false) =
          listSum (allConfigs N) (fun _ => (0 : R)) :=
        listSum_congr (fun x _ => by dsimp [condBit]; cases x i <;> simp)
      rw [this]
      have hz : ∀ xs : List (Fin N → Bool), listSum xs (fun _ => (0 : R)) = 0 := by
        intro xs; induction xs with
        | nil => rfl
        | cons _ _ ih => simp only [listSum_cons, ih]; grind
      exact hz (allConfigs N)
    grind
  | false =>
    have h0 : mass (condBit (condBit μ i false) i true) = 0 := by
      dsimp [mass]
      have : listSum (allConfigs N) (condBit (condBit μ i false) i true) =
          listSum (allConfigs N) (fun _ => (0 : R)) :=
        listSum_congr (fun x _ => by dsimp [condBit]; cases x i <;> simp)
      rw [this]
      have hz : ∀ xs : List (Fin N → Bool), listSum xs (fun _ => (0 : R)) = 0 := by
        intro xs; induction xs with
        | nil => rfl
        | cons _ _ ih => simp only [listSum_cons, ih]; grind
      exact hz (allConfigs N)
    grind

theorem isFree_of_condBit {N : Nat} {μ : (Fin N → Bool) → R} (hμ : ∀ x, (0 : R) ≤ μ x)
    {i j : Fin N} {b : Bool} (hf : IsFree (condBit μ i b) j) : IsFree μ j := by
  rcases hf with ⟨ht, hf'⟩
  have h1 : mass (condBit (condBit μ i b) j true) ≤ mass (condBit μ j true) := by
    rw [condBit_comm]; exact mass_condBit_le (condBit_nonneg hμ j true) i b
  have h2 : mass (condBit (condBit μ i b) j false) ≤ mass (condBit μ j false) := by
    rw [condBit_comm]; exact mass_condBit_le (condBit_nonneg hμ j false) i b
  exact ⟨by grind, by grind⟩

theorem freeCount_condBit_lt {N : Nat} {μ : (Fin N → Bool) → R} (hμ : ∀ x, (0 : R) ≤ μ x)
    {i : Fin N} (hi : IsFree μ i) (b : Bool) :
    freeCount (condBit μ i b) < freeCount μ := by
  dsimp [freeCount]
  have hgen : ∀ (xs : List (Fin N)),
      (∀ j ∈ xs, IsFree (condBit μ i b) j → IsFree μ j) →
      (i ∈ xs → xs.countP (fun j => decide (IsFree (condBit μ i b) j)) <
          xs.countP (fun j => decide (IsFree μ j))) ∧
      xs.countP (fun j => decide (IsFree (condBit μ i b) j)) ≤
          xs.countP (fun j => decide (IsFree μ j)) := by
    intro xs hsub
    induction xs with
    | nil =>
      constructor
      · intro h; cases h
      · simp
    | cons x xs ih =>
      have hsub' := ih (fun j hj => hsub j (List.mem_cons_of_mem _ hj))
      simp only [List.countP_cons]
      have hstep : (if decide (IsFree (condBit μ i b) x) then 1 else 0) ≤
          (if decide (IsFree μ x) then 1 else 0) := by
        by_cases hx : IsFree (condBit μ i b) x
        · have hx' := hsub x (List.mem_cons_self ..) hx
          simp [hx, hx']
        · simp [hx]
      constructor
      · intro hmem
        rcases List.mem_cons.mp hmem with rfl | hmem'
        · have hnot := not_isFree_condBit_self (μ := μ) i b
          simp [hnot, hi]
          omega
        · have hlt := hsub'.1 hmem'
          by_cases hx1 : IsFree (condBit μ i b) x <;> by_cases hx2 : IsFree μ x
          · simp [hx1, hx2]; omega
          · exact absurd (hsub x (List.mem_cons_self ..) hx1) hx2
          · simp [hx1, hx2]; omega
          · simp [hx1, hx2]; omega
      · by_cases hx1 : IsFree (condBit μ i b) x <;> by_cases hx2 : IsFree μ x
        · simp [hx1, hx2]; omega
        · exact absurd (hsub x (List.mem_cons_self ..) hx1) hx2
        · simp [hx1, hx2]; omega
        · simp [hx1, hx2]; omega
  exact (hgen (allFins N) (fun j _ hj => isFree_of_condBit hμ hj)).1 (mem_allFins i)

theorem covNum_bitInd_eq_zero_of_not_free {N : Nat} {μ : (Fin N → Bool) → R}
    (hμ : ∀ x, (0 : R) ≤ μ x) (F : (Fin N → Bool) → R) {i : Fin N} (hnot : ¬ IsFree μ i) :
    covNum μ F (bitInd i) = 0 := by
  rw [covNum_bitInd_eq]
  have h1 := mass_nonneg (condBit_nonneg hμ i true)
  have h0 := mass_nonneg (condBit_nonneg hμ i false)
  by_cases ht : (0 : R) < mass (condBit μ i true)
  · have hf0 : mass (condBit μ i false) = 0 := by
      have : ¬ (0 : R) < mass (condBit μ i false) := fun hf => hnot ⟨ht, hf⟩
      grind
    have he0 : expSum (condBit μ i false) F = 0 := by
      have hzero := eq_zero_of_mass_eq_zero (condBit_nonneg hμ i false) hf0
      dsimp [expSum]
      have : listSum (allConfigs N) (fun x => F x * condBit μ i false x) =
          listSum (allConfigs N) (fun _ => (0 : R)) :=
        listSum_congr (fun x _ => by rw [hzero x]; grind)
      rw [this]
      have hz : ∀ xs : List (Fin N → Bool), listSum xs (fun _ => (0 : R)) = 0 := by
        intro xs; induction xs with
        | nil => rfl
        | cons _ _ ih => simp only [listSum_cons, ih]; grind
      exact hz (allConfigs N)
    rw [hf0, he0]; grind
  · have ht0 : mass (condBit μ i true) = 0 := by grind
    have he1 : expSum (condBit μ i true) F = 0 := by
      have hzero := eq_zero_of_mass_eq_zero (condBit_nonneg hμ i true) ht0
      dsimp [expSum]
      have : listSum (allConfigs N) (fun x => F x * condBit μ i true x) =
          listSum (allConfigs N) (fun _ => (0 : R)) :=
        listSum_congr (fun x _ => by rw [hzero x]; grind)
      rw [this]
      have hz : ∀ xs : List (Fin N → Bool), listSum xs (fun _ => (0 : R)) = 0 := by
        intro xs; induction xs with
        | nil => rfl
        | cons _ _ ih => simp only [listSum_cons, ih]; grind
      exact hz (allConfigs N)
    rw [ht0, he1]; grind

/-- If a sum over a list is `≥ 0`, and all entries outside a predicate `P` are `0`, and at least
one element satisfies `P`, then some element satisfying `P` has value `≥ 0`. -/
theorem exists_nonneg_of_listSum_nonneg {α : Type} {xs : List α} {P : α → Prop} {f : α → R}
    (hsum : (0 : R) ≤ listSum xs f)
    (hzero : ∀ a ∈ xs, ¬ P a → f a = 0)
    (hex : ∃ a ∈ xs, P a) :
    ∃ a ∈ xs, P a ∧ (0 : R) ≤ f a := by
  induction xs with
  | nil => obtain ⟨a, ha, _⟩ := hex; cases ha
  | cons x xs ih =>
    simp only [listSum_cons] at hsum
    by_cases hPx : P x
    · by_cases hfx : (0 : R) ≤ f x
      · exact ⟨x, List.mem_cons_self .., hPx, hfx⟩
      · have hrest : (0 : R) < listSum xs f := by grind
        have hex' : ∃ a ∈ xs, P a := by
          apply Classical.byContradiction; intro hnone
          have hall0 : listSum xs f = 0 := by
            have : listSum xs f = listSum xs (fun _ => (0 : R)) :=
              listSum_congr (fun a ha => hzero a (List.mem_cons_of_mem _ ha) (fun hPa => hnone ⟨a, ha, hPa⟩))
            rw [this]
            have hz : ∀ ys : List α, listSum ys (fun _ => (0 : R)) = 0 := by
              intro ys; induction ys with
              | nil => rfl
              | cons _ _ ihy => simp only [listSum_cons, ihy]; grind
            exact hz xs
          grind
        obtain ⟨a, ha, hPa, hfa⟩ := ih (by grind) (fun y hy => hzero y (List.mem_cons_of_mem _ hy)) hex'
        exact ⟨a, List.mem_cons_of_mem _ ha, hPa, hfa⟩
    · have hfx0 : f x = 0 := hzero x (List.mem_cons_self ..) hPx
      have hex' : ∃ a ∈ xs, P a := by
        obtain ⟨a, ha, hPa⟩ := hex
        rcases List.mem_cons.mp ha with rfl | ha'
        · exact absurd hPa hPx
        · exact ⟨a, ha', hPa⟩
      obtain ⟨a, ha, hPa, hfa⟩ := ih (by rw [hfx0] at hsum; grind)
        (fun y hy => hzero y (List.mem_cons_of_mem _ hy)) hex'
      exact ⟨a, List.mem_cons_of_mem _ ha, hPa, hfa⟩

/-- A conditioning-closed class of homogeneous, pairwise negatively correlated measures on `{0, 1}^N`. -/
structure HomogCNCClass (N : Nat) (𝒮 : ((Fin N → Bool) → R) → Prop) : Prop where
  nonneg : ∀ μ, 𝒮 μ → ∀ x, (0 : R) ≤ μ x
  cond_closed : ∀ μ, 𝒮 μ → ∀ i b, 𝒮 (condBit μ i b)
  homogeneous : ∀ μ, 𝒮 μ → IsHomogeneous μ
  pairwise_nc : ∀ μ, 𝒮 μ → ∀ i j : Fin N, i ≠ j → covNum μ (bitInd i) (bitInd j) ≤ 0

/-! ### Stage 1: Feder–Mihail (1992) — single coordinate vs. increasing event -/

theorem feder_mihail_stage1 {N : Nat} {𝒮 : ((Fin N → Bool) → R) → Prop}
    (hS : HomogCNCClass N 𝒮) :
    ∀ (k : Nat) (μ : (Fin N → Bool) → R), 𝒮 μ → freeCount μ ≤ k →
      ∀ (j : Fin N) (B : (Fin N → Bool) → Bool),
        IsIncreasingEv B → Ignores j B → covNum μ (evInd B) (bitInd j) ≤ 0 := by
  intro k
  induction k with
  | zero =>
    intro μ hμ hfc j B _ _
    have hnot : ¬ IsFree μ j := by
      intro hj
      have hpos : 0 < freeCount μ := by
        dsimp [freeCount]
        have hmem := mem_allFins j
        have hcnt : ∀ (xs : List (Fin N)), j ∈ xs →
            0 < xs.countP (fun i => decide (IsFree μ i)) := by
          intro xs hm
          induction xs with
          | nil => cases hm
          | cons x xs ih =>
            simp only [List.countP_cons]
            rcases List.mem_cons.mp hm with rfl | hm'
            · simp [hj]
            · have := ih hm'; split <;> omega
        exact hcnt (allFins N) hmem
      omega
    have := covNum_bitInd_eq_zero_of_not_free (hS.nonneg μ hμ) (evInd B) hnot
    grind
  | succ k ih =>
    intro μ hμ hfc j B hBinc hBign
    have hnn := hS.nonneg μ hμ
    by_cases hj : IsFree μ j
    · -- Both μ1 = condBit μ j true and μ0 = condBit μ j false have positive mass
      let μ1 := condBit μ j true
      let μ0 := condBit μ j false
      have hμ1 : 𝒮 μ1 := hS.cond_closed μ hμ j true
      have hμ0 : 𝒮 μ0 := hS.cond_closed μ hμ j false
      have hZ1 : (0 : R) < mass μ1 := hj.1
      have hZ0 : (0 : R) < mass μ0 := hj.2
      have hnn1 := hS.nonneg μ1 hμ1
      have hnn0 := hS.nonneg μ0 hμ0
      rw [covNum_bitInd_eq]
      -- Goal: expSum μ1 (evInd B) * mass μ0 - expSum μ0 (evInd B) * mass μ1 ≤ 0
      by_cases hfree1 : ∃ i : Fin N, IsFree μ1 i
      · -- Case 2: μ1 is non-degenerate! Find positive-influence free coordinate `i` of `μ1`!
        have hsum0 := sum_covNum_bitInd_eq_zero hnn1 (hS.homogeneous μ1 hμ1) (evInd B)
        have hzero : ∀ i ∈ allFins N, ¬ IsFree μ1 i → covNum μ1 (evInd B) (bitInd i) = 0 :=
          fun i _ hni => covNum_bitInd_eq_zero_of_not_free hnn1 (evInd B) hni
        obtain ⟨i, _, hiFree1, hposInf⟩ := exists_nonneg_of_listSum_nonneg
          (P := IsFree μ1) (by rw [hsum0]; grind) hzero
          (let ⟨i0, hi0⟩ := hfree1; ⟨i0, mem_allFins i0, hi0⟩)
        have hij : i ≠ j := by
          intro heq; subst heq
          exact not_isFree_condBit_self (μ := μ) i true hiFree1
        have hiFree : IsFree μ i := isFree_of_condBit hnn hiFree1
        -- Define the 4 pieces: μ11, μ10, μ01, μ00
        let μ11 := condBit μ1 i true
        let μ10 := condBit μ1 i false
        let μ01 := condBit μ0 i true
        let μ00 := condBit μ0 i false
        have hZ11 : (0 : R) < mass μ11 := hiFree1.1
        have hZ10 : (0 : R) < mass μ10 := hiFree1.2
        have hZ01_nn : (0 : R) ≤ mass μ01 := mass_nonneg (condBit_nonneg hnn0 i true)
        have hZ00_nn : (0 : R) ≤ mass μ00 := mass_nonneg (condBit_nonneg hnn0 i false)
        have hZ1_eq : mass μ1 = mass μ11 + mass μ10 := mass_split μ1 i
        have hZ0_eq : mass μ0 = mass μ01 + mass μ00 := mass_split μ0 i
        have hE1_eq : expSum μ1 (evInd B) = expSum μ11 (evInd B) + expSum μ10 (evInd B) :=
          expSum_split μ1 (evInd B) i
        have hE0_eq : expSum μ0 (evInd B) = expSum μ01 (evInd B) + expSum μ00 (evInd B) :=
          expSum_split μ0 (evInd B) i
        -- Positive influence under μ1: a ≥ b, i.e., E11 * Z10 ≥ E10 * Z11
        have hab : expSum μ10 (evInd B) * mass μ11 ≤ expSum μ11 (evInd B) * mass μ10 := by
          rw [covNum_bitInd_eq] at hposInf; grind
        -- Pairwise NC between i and j under μ: p ≤ p', i.e., Z11 * Z0 ≤ Z01 * Z1 (equivalently Z11 * Z00 ≤ Z01 * Z10)
        have hpp : mass μ11 * mass μ00 ≤ mass μ01 * mass μ10 := by
          have hpnc := hS.pairwise_nc μ hμ i j hij
          rw [covNum_bitInd_eq, expSum_bitInd, expSum_bitInd] at hpnc
          change mass μ11 * mass μ0 - mass μ01 * mass μ1 ≤ 0 at hpnc
          rw [hZ1_eq, hZ0_eq] at hpnc
          grind
        -- IH on condBit μ i true: a ≤ c, i.e., E11 * Z01 ≤ E01 * Z11
        have hac : expSum μ11 (evInd B) * mass μ01 ≤ expSum μ01 (evInd B) * mass μ11 := by
          have hci := hS.cond_closed μ hμ i true
          have hlt := freeCount_condBit_lt hnn hiFree true
          have hih := ih (condBit μ i true) hci (by omega) j B hBinc hBign
          rw [covNum_bitInd_eq] at hih
          have e1 : condBit (condBit μ i true) j true = μ11 := condBit_comm μ i j true true
          have e2 : condBit (condBit μ i true) j false = μ01 := condBit_comm μ i j true false
          rw [e1, e2] at hih; grind
        -- IH on condBit μ i false: b ≤ d, i.e., E10 * Z00 ≤ E00 * Z10
        have hbd : expSum μ10 (evInd B) * mass μ00 ≤ expSum μ00 (evInd B) * mass μ10 := by
          have hci := hS.cond_closed μ hμ i false
          have hlt := freeCount_condBit_lt hnn hiFree false
          have hih := ih (condBit μ i false) hci (by omega) j B hBinc hBign
          rw [covNum_bitInd_eq] at hih
          have e1 : condBit (condBit μ i false) j true = μ10 := condBit_comm μ i j false true
          have e2 : condBit (condBit μ i false) j false = μ00 := condBit_comm μ i j false false
          rw [e1, e2] at hih; grind
        have hpos_prod : (0 : R) < mass μ11 * mass μ10 := mul_pos hZ11 hZ10
        have hterm1 : (0 : R) ≤ (mass μ11 + mass μ10) * mass μ10 *
            (expSum μ01 (evInd B) * mass μ11 - expSum μ11 (evInd B) * mass μ01) :=
          mul_nonneg (mul_nonneg (by grind) (by grind)) (by grind)
        have hterm2 : (0 : R) ≤ (mass μ11 + mass μ10) * mass μ11 *
            (expSum μ00 (evInd B) * mass μ10 - expSum μ10 (evInd B) * mass μ00) :=
          mul_nonneg (mul_nonneg (by grind) (by grind)) (by grind)
        have hterm3 : (0 : R) ≤ (expSum μ11 (evInd B) * mass μ10 - expSum μ10 (evInd B) * mass μ11) *
            (mass μ01 * mass μ10 - mass μ11 * mass μ00) :=
          mul_nonneg (by grind) (by grind)
        have hid : mass μ11 * mass μ10 * (expSum μ0 (evInd B) * mass μ1 - expSum μ1 (evInd B) * mass μ0) =
            (mass μ11 + mass μ10) * mass μ10 * (expSum μ01 (evInd B) * mass μ11 - expSum μ11 (evInd B) * mass μ01) +
            (mass μ11 + mass μ10) * mass μ11 * (expSum μ00 (evInd B) * mass μ10 - expSum μ10 (evInd B) * mass μ00) +
            (expSum μ11 (evInd B) * mass μ10 - expSum μ10 (evInd B) * mass μ11) *
              (mass μ01 * mass μ10 - mass μ11 * mass μ00) := by
          rw [hZ1_eq, hZ0_eq, hE1_eq, hE0_eq]; grind
        have hge0 : (0 : R) ≤ mass μ11 * mass μ10 *
            (expSum μ0 (evInd B) * mass μ1 - expSum μ1 (evInd B) * mass μ0) := by grind
        have hge : (0 : R) ≤ expSum μ0 (evInd B) * mass μ1 - expSum μ1 (evInd B) * mass μ0 :=
          le_of_mul_le_mul_pos_left hpos_prod (by grind)
        grind
      · -- Case 1: μ1 is degenerate (no coordinate is free in μ1)
        obtain ⟨xstar, hxstar⟩ := exists_pos_of_mass_pos hnn1 hZ1
        have hxstar_eq : ∀ x, (0 : R) < μ1 x → x = xstar := by
          intro x hx
          funext i
          apply Classical.byContradiction; intro hneq
          have hfi : IsFree μ1 i := by
            have hle_pos : ∀ (b : Bool) (y : Fin N → Bool), (0 : R) < μ1 y → y i = b →
                (0 : R) < mass (condBit μ1 i b) := by
              intro b y hy hyb
              have hcy : (0 : R) < condBit μ1 i b y := by dsimp [condBit]; rw [ite_eq_left hyb]; exact hy
              have hle : ∀ xs : List (Fin N → Bool), (∀ z ∈ xs, (0 : R) ≤ condBit μ1 i b z) →
                  y ∈ xs → condBit μ1 i b y ≤ listSum xs (condBit μ1 i b) := by
                intro xs hnn' hm
                induction xs with
                | nil => cases hm
                | cons z zs ih' =>
                  simp only [listSum_cons]
                  rcases List.mem_cons.mp hm with rfl | hm'
                  · have := listSum_nonneg (fun w hw => hnn' w (List.mem_cons_of_mem _ hw)); grind
                  · have := hnn' z (List.mem_cons_self ..)
                    have := ih' (fun w hw => hnn' w (List.mem_cons_of_mem _ hw)) hm'; grind
              have := hle (allConfigs N) (fun z _ => condBit_nonneg hnn1 i b z) (mem_allConfigs y)
              dsimp [mass]; grind
            cases hx_i : x i <;> cases hxs_i : xstar i
            · rw [hx_i, hxs_i] at hneq; exact absurd rfl hneq
            · exact ⟨hle_pos true xstar hxstar hxs_i, hle_pos false x hx hx_i⟩
            · exact ⟨hle_pos true x hx hx_i, hle_pos false xstar hxstar hxs_i⟩
            · rw [hx_i, hxs_i] at hneq; exact absurd rfl hneq
          exact hfree1 ⟨i, hfi⟩
        -- For every i ≠ j with xstar i = true, every y with μ0 y > 0 has y i = true!
        have hdom : ∀ y, (0 : R) < μ0 y → ∀ i, i ≠ j → xstar i = true → y i = true := by
          intro y hy i hij hxi
          have h10_zero : mass (condBit μ1 i false) = 0 := by
            dsimp [mass]
            have : listSum (allConfigs N) (condBit μ1 i false) =
                listSum (allConfigs N) (fun _ => (0 : R)) := by
              apply listSum_congr; intro z _
              dsimp [condBit]
              by_cases hz : (0 : R) < μ1 z
              · have heq := hxstar_eq z hz
                rw [heq, hxi]; simp
              · have hz0 : μ1 z = 0 := by have := hnn1 z; grind
                rw [hz0]; split <;> rfl
            rw [this]
            have hz : ∀ xs : List (Fin N → Bool), listSum xs (fun _ => (0 : R)) = 0 := by
              intro xs; induction xs with
              | nil => rfl
              | cons _ _ ih' => simp only [listSum_cons, ih']; grind
            exact hz (allConfigs N)
          have h11_eq : mass (condBit μ1 i true) = mass μ1 := by
            have := mass_split μ1 i; rw [h10_zero] at this; grind
          -- Pairwise NC: mass (condBit μ1 i true) * mass (condBit μ0 i false) ≤ mass (condBit μ0 i true) * mass (condBit μ1 i false) = 0
          have hpnc := hS.pairwise_nc μ hμ i j hij
          rw [covNum_bitInd_eq, expSum_bitInd, expSum_bitInd] at hpnc
          have h00_zero : mass (condBit μ0 i false) = 0 := by
            have hZ0_eq := mass_split μ0 i
            have h00_nn := mass_nonneg (condBit_nonneg hnn0 i false)
            have hmul : mass μ1 * mass (condBit μ0 i false) ≤ 0 := by
              dsimp [μ1, μ0] at h11_eq hZ0_eq hpnc ⊢
              grind
            have hle0 : mass (condBit μ0 i false) ≤ 0 := le_of_mul_le_mul_pos_left hZ1 (by grind)
            grind
          have hy0 : condBit μ0 i false y = 0 :=
            eq_zero_of_mass_eq_zero (condBit_nonneg hnn0 i false) h00_zero y
          dsimp [condBit] at hy0
          cases hyi : y i
          · rw [hyi] at hy0; simp at hy0; grind
          · rfl
        -- Now evaluate E_{μ1}[B] = evInd B xstar * Z1 and compare with E_{μ0}[B]
        have hE1 : expSum μ1 (evInd B) = evInd B xstar * mass μ1 := by
          rw [← expSum_const]
          exact expSum_congr_on_supp hnn1 (fun x hx => by rw [hxstar_eq x hx])
        cases hBxs : B xstar with
        | false =>
          have hE1_0 : expSum μ1 (evInd B) = 0 := by rw [hE1]; dsimp [evInd]; rw [hBxs]; simp; grind
          have hE0_nn : (0 : R) ≤ expSum μ0 (evInd B) := by
            dsimp [expSum]; apply listSum_nonneg; intro x _
            have := hnn0 x; dsimp [evInd]; split <;> grind
          have hprod := mul_nonneg hE0_nn (by grind : (0 : R) ≤ mass μ1)
          rw [hE1_0]; grind
        | true =>
          -- Every y with μ0 y > 0 satisfies B y = true!
          have hBy : ∀ y, (0 : R) < μ0 y → evInd (R := R) B y = 1 := by
            intro y hy
            let y' : Fin N → Bool := fun i => if i = j then true else y i
            have hBy_eq : B y = B y' := hBign y y' (fun i hij => by dsimp [y']; rw [ite_eq_right hij])
            have hle_cfg : cfgLe xstar y' := by
              intro i hxi
              dsimp [y']
              by_cases hij : i = j
              · rw [ite_eq_left hij]
              · rw [ite_eq_right hij]; exact hdom y hy i hij hxi
            have hBy' : B y' = true := hBinc xstar y' hle_cfg hBxs
            dsimp [evInd]; rw [hBy_eq, hBy']; simp
          have hE0 : expSum μ0 (evInd B) = mass μ0 := by
            have := expSum_congr_on_supp hnn0 hBy
            rw [this, expSum_const]; grind
          have hE1' : expSum μ1 (evInd B) = mass μ1 := by
            rw [hE1]; dsimp [evInd]; rw [hBxs]; simp; grind
          rw [hE1', hE0]; grind
    · have := covNum_bitInd_eq_zero_of_not_free hnn (evInd B) hj
      grind

/-! ### Stage 2: Lyons (2003) Theorem 6.5 — disjoint increasing events -/

theorem lyons_stage2_events {N : Nat} {𝒮 : ((Fin N → Bool) → R) → Prop}
    (hS : HomogCNCClass N 𝒮) :
    ∀ (k : Nat) (μ : (Fin N → Bool) → R), 𝒮 μ → freeCount μ ≤ k →
      ∀ (I J : Fin N → Bool), (∀ i, ¬ (I i = true ∧ J i = true)) →
      ∀ (A B : (Fin N → Bool) → Bool),
        IsIncreasingEv A → DependsOn I A →
        IsIncreasingEv B → DependsOn J B →
        covNum μ (evInd A) (evInd B) ≤ 0 := by
  intro k
  induction k with
  | zero =>
    intro μ hμ hfc I J _ A B _ _ _ _
    have hnn := hS.nonneg μ hμ
    by_cases hZ : (0 : R) < mass μ
    · -- No free coordinate, so μ is supported on a single xstar, hence A is constant on supp(μ)
      obtain ⟨xstar, hxstar⟩ := exists_pos_of_mass_pos hnn hZ
      have hconst : ∀ x, (0 : R) < μ x → evInd (R := R) A x = evInd A xstar := by
        intro x hx
        have heq : x = xstar := by
          funext i
          apply Classical.byContradiction; intro hneq
          have hfi : IsFree μ i := by
            have hle_pos : ∀ (b : Bool) (y : Fin N → Bool), (0 : R) < μ y → y i = b →
                (0 : R) < mass (condBit μ i b) := by
              intro b y hy hyb
              have hcy : (0 : R) < condBit μ i b y := by dsimp [condBit]; rw [ite_eq_left hyb]; exact hy
              have hle : ∀ xs : List (Fin N → Bool), (∀ z ∈ xs, (0 : R) ≤ condBit μ i b z) →
                  y ∈ xs → condBit μ i b y ≤ listSum xs (condBit μ i b) := by
                intro xs hnn' hm
                induction xs with
                | nil => cases hm
                | cons z zs ih' =>
                  simp only [listSum_cons]
                  rcases List.mem_cons.mp hm with rfl | hm'
                  · have := listSum_nonneg (fun w hw => hnn' w (List.mem_cons_of_mem _ hw)); grind
                  · have := hnn' z (List.mem_cons_self ..)
                    have := ih' (fun w hw => hnn' w (List.mem_cons_of_mem _ hw)) hm'; grind
              have := hle (allConfigs N) (fun z _ => condBit_nonneg hnn i b z) (mem_allConfigs y)
              dsimp [mass]; grind
            cases hx_i : x i <;> cases hxs_i : xstar i
            · rw [hx_i, hxs_i] at hneq; exact absurd rfl hneq
            · exact ⟨hle_pos true xstar hxstar hxs_i, hle_pos false x hx hx_i⟩
            · exact ⟨hle_pos true x hx hx_i, hle_pos false xstar hxstar hxs_i⟩
            · rw [hx_i, hxs_i] at hneq; exact absurd rfl hneq
          have hpos : 0 < freeCount μ := by
            dsimp [freeCount]
            have hcnt : ∀ (xs : List (Fin N)), i ∈ xs →
                0 < xs.countP (fun t => decide (IsFree μ t)) := by
              intro xs hm
              induction xs with
              | nil => cases hm
              | cons t ts ih' =>
                simp only [List.countP_cons]
                rcases List.mem_cons.mp hm with rfl | hm'
                · simp [hfi]
                · have := ih' hm'; split <;> omega
            exact hcnt (allFins N) (mem_allFins i)
          omega
        rw [heq]
      rw [covNum_congr_left hnn hconst, covNum_const_left]; grind
    · have hZ0 : mass μ = 0 := by have := mass_nonneg hnn; grind
      have hall0 := eq_zero_of_mass_eq_zero hnn hZ0
      have hE0 : ∀ F : (Fin N → Bool) → R, expSum μ F = 0 := by
        intro F; dsimp [expSum]
        have : listSum (allConfigs N) (fun x => F x * μ x) =
            listSum (allConfigs N) (fun _ => (0 : R)) :=
          listSum_congr (fun x _ => by rw [hall0 x]; grind)
        rw [this]
        have hz : ∀ xs : List (Fin N → Bool), listSum xs (fun _ => (0 : R)) = 0 := by
          intro xs; induction xs with
          | nil => rfl
          | cons _ _ ih' => simp only [listSum_cons, ih']; grind
        exact hz (allConfigs N)
      dsimp [covNum]; rw [hZ0, hE0, hE0]; grind
  | succ k ih =>
    intro μ hμ hfc I J hdisj A B hAinc hAdep hBinc hBdep
    have hnn := hS.nonneg μ hμ
    by_cases hZ : (0 : R) < mass μ
    · by_cases hfreeI : ∃ i : Fin N, I i = true ∧ IsFree μ i
      · -- Positive influence on I: ∑_{i ∈ I, free} covNum μ A X_i ≥ 0!
        have hsum0 := sum_covNum_bitInd_eq_zero hnn (hS.homogeneous μ hμ) (evInd A)
        -- Split sum over allFins N into (I i = true) and (I i = false):
        let f : Fin N → R := fun i => if I i = true then covNum μ (evInd A) (bitInd i) else 0
        have hf_sum_ge : (0 : R) ≤ listSum (allFins N) f := by
          have hsplit : listSum (allFins N) (fun i => covNum μ (evInd A) (bitInd i)) =
              listSum (allFins N) f +
              listSum (allFins N) (fun i => if I i = true then 0 else covNum μ (evInd A) (bitInd i)) := by
            rw [← listSum_add]; apply listSum_congr; intro i _
            dsimp [f]; split <;> grind
          have hout_le : listSum (allFins N) (fun i => if I i = true then 0 else covNum μ (evInd A) (bitInd i)) ≤ 0 := by
            have hle : listSum (allFins N) (fun i => if I i = true then 0 else covNum μ (evInd A) (bitInd i)) ≤
                listSum (allFins N) (fun _ => (0 : R)) := by
              apply listSum_le_listSum; intro i _
              cases hIi : I i
              · simp only [Bool.false_eq_true, ite_false]
                exact feder_mihail_stage1 hS (freeCount μ) μ hμ (Nat.le_refl _) i A hAinc
                  (dependsOn_ignores hAdep hIi)
              · simp
            have hz : ∀ xs : List (Fin N), listSum xs (fun _ => (0 : R)) = 0 := by
              intro xs; induction xs with
              | nil => rfl
              | cons _ _ ih' => simp only [listSum_cons, ih']; grind
            rw [hz] at hle; exact hle
          grind
        have hf_zero : ∀ i ∈ allFins N, ¬ (I i = true ∧ IsFree μ i) → f i = 0 := by
          intro i _ hnot
          dsimp [f]
          by_cases hIi : I i = true
          · rw [ite_eq_left hIi]
            have hnf : ¬ IsFree μ i := fun hfi => hnot ⟨hIi, hfi⟩
            exact covNum_bitInd_eq_zero_of_not_free hnn (evInd A) hnf
          · rw [ite_eq_right hIi]
        obtain ⟨i, _, ⟨hIi, hiFree⟩, hfi_ge⟩ := exists_nonneg_of_listSum_nonneg
          (P := fun i => I i = true ∧ IsFree μ i) hf_sum_ge hf_zero
          (let ⟨i0, hi0⟩ := hfreeI; ⟨i0, mem_allFins i0, hi0⟩)
        have hcovA : (0 : R) ≤ covNum μ (evInd A) (bitInd i) := by
          dsimp [f] at hfi_ge; rw [ite_eq_left hIi] at hfi_ge; exact hfi_ge
        have hJi : J i = false := by
          cases hJ : J i
          · rfl
          · exact absurd ⟨hIi, hJ⟩ (hdisj i)
        have hcovB : covNum μ (evInd B) (bitInd i) ≤ 0 :=
          feder_mihail_stage1 hS (freeCount μ) μ hμ (Nat.le_refl _) i B hBinc
            (dependsOn_ignores hBdep hJi)
        -- Law of Total Covariance at coordinate i!
        have htot := law_of_total_cov μ (evInd A) (evInd B) i
        have hlt1 := freeCount_condBit_lt hnn hiFree true
        have hlt0 := freeCount_condBit_lt hnn hiFree false
        have hih1 := ih (condBit μ i true) (hS.cond_closed μ hμ i true) (by omega)
          I J hdisj A B hAinc hAdep hBinc hBdep
        have hih0 := ih (condBit μ i false) (hS.cond_closed μ hμ i false) (by omega)
          I J hdisj A B hAinc hAdep hBinc hBdep
        have hZ1 : (0 : R) < mass (condBit μ i true) := hiFree.1
        have hZ0 : (0 : R) < mass (condBit μ i false) := hiFree.2
        have ht1 : mass (condBit μ i false) * covNum (condBit μ i true) (evInd A) (evInd B) ≤ 0 :=
          mul_nonpos_of_nonneg_of_nonpos (by grind) hih1
        have ht0 : mass (condBit μ i true) * covNum (condBit μ i false) (evInd A) (evInd B) ≤ 0 :=
          mul_nonpos_of_nonneg_of_nonpos (by grind) hih0
        have ht_first : mass μ * (mass (condBit μ i false) * covNum (condBit μ i true) (evInd A) (evInd B) +
            mass (condBit μ i true) * covNum (condBit μ i false) (evInd A) (evInd B)) ≤ 0 :=
          mul_nonpos_of_nonneg_of_nonpos (by grind) (by grind)
        have ht_second : covNum μ (evInd A) (bitInd i) * covNum μ (evInd B) (bitInd i) ≤ 0 :=
          mul_nonpos_of_nonneg_of_nonpos hcovA hcovB
        have hprod_pos : (0 : R) < mass (condBit μ i true) * mass (condBit μ i false) :=
          mul_pos hZ1 hZ0
        exact le_of_mul_le_mul_pos_left hprod_pos (by grind)
      · -- No coordinate in I is free, so A is constant on supp(μ)!
        obtain ⟨xstar, hxstar⟩ := exists_pos_of_mass_pos hnn hZ
        have hconst : ∀ x, (0 : R) < μ x → evInd (R := R) A x = evInd A xstar := by
          intro x hx
          have hAeq : A x = A xstar := by
            apply hAdep
            intro i hIi
            apply Classical.byContradiction; intro hneq
            have hfi : IsFree μ i := by
              have hle_pos : ∀ (b : Bool) (y : Fin N → Bool), (0 : R) < μ y → y i = b →
                  (0 : R) < mass (condBit μ i b) := by
                intro b y hy hyb
                have hcy : (0 : R) < condBit μ i b y := by dsimp [condBit]; rw [ite_eq_left hyb]; exact hy
                have hle : ∀ xs : List (Fin N → Bool), (∀ z ∈ xs, (0 : R) ≤ condBit μ i b z) →
                    y ∈ xs → condBit μ i b y ≤ listSum xs (condBit μ i b) := by
                  intro xs hnn' hm
                  induction xs with
                  | nil => cases hm
                  | cons z zs ih' =>
                    simp only [listSum_cons]
                    rcases List.mem_cons.mp hm with rfl | hm'
                    · have := listSum_nonneg (fun w hw => hnn' w (List.mem_cons_of_mem _ hw)); grind
                    · have := hnn' z (List.mem_cons_self ..)
                      have := ih' (fun w hw => hnn' w (List.mem_cons_of_mem _ hw)) hm'; grind
                have := hle (allConfigs N) (fun z _ => condBit_nonneg hnn i b z) (mem_allConfigs y)
                dsimp [mass]; grind
              cases hx_i : x i <;> cases hxs_i : xstar i
              · rw [hx_i, hxs_i] at hneq; exact absurd rfl hneq
              · exact ⟨hle_pos true xstar hxstar hxs_i, hle_pos false x hx hx_i⟩
              · exact ⟨hle_pos true x hx hx_i, hle_pos false xstar hxstar hxs_i⟩
              · rw [hx_i, hxs_i] at hneq; exact absurd rfl hneq
            exact hfreeI ⟨i, hIi, hfi⟩
          dsimp [evInd]; rw [hAeq]
        rw [covNum_congr_left hnn hconst, covNum_const_left]; grind
    · have hZ0 : mass μ = 0 := by have := mass_nonneg hnn; grind
      have hall0 := eq_zero_of_mass_eq_zero hnn hZ0
      have hE0 : ∀ F : (Fin N → Bool) → R, expSum μ F = 0 := by
        intro F; dsimp [expSum]
        have : listSum (allConfigs N) (fun x => F x * μ x) =
            listSum (allConfigs N) (fun _ => (0 : R)) :=
          listSum_congr (fun x _ => by rw [hall0 x]; grind)
        rw [this]
        have hz : ∀ xs : List (Fin N → Bool), listSum xs (fun _ => (0 : R)) = 0 := by
          intro xs; induction xs with
          | nil => rfl
          | cons _ _ ih' => simp only [listSum_cons, ih']; grind
        exact hz (allConfigs N)
      dsimp [covNum]; rw [hZ0, hE0, hE0]; grind

/-! ### Layer-cake lift from increasing events to arbitrary increasing functions -/

theorem exists_min_in_list {xs : List R} (hne : xs ≠ []) :
    ∃ m ∈ xs, ∀ v ∈ xs, m ≤ v := by
  induction xs with
  | nil => exact absurd rfl hne
  | cons x xs ih =>
    cases xs with
    | nil =>
      refine ⟨x, List.mem_cons_self .., fun v hv => ?_⟩
      simp only [List.mem_singleton] at hv; rw [hv]; grind
    | cons y ys =>
      obtain ⟨m, hm, hle⟩ := ih (by simp)
      by_cases hxm : x ≤ m
      · refine ⟨x, List.mem_cons_self .., fun v hv => ?_⟩
        rcases List.mem_cons.mp hv with rfl | hv'
        · grind
        · have := hle v hv'; grind
      · refine ⟨m, List.mem_cons_of_mem _ hm, fun v hv => ?_⟩
        rcases List.mem_cons.mp hv with rfl | hv'
        · grind
        · exact hle v hv'

/-- Layer-cake lemma: if `covNum μ (evInd A) G ≤ 0` for every increasing event `A` depending on `I`,
then `covNum μ F G ≤ 0` for every increasing function `F : (Fin N → Bool) → R` depending on `I`. -/
theorem covNum_nonpos_of_events_left {N : Nat} (μ : (Fin N → Bool) → R)
    (I : Fin N → Bool) (G : (Fin N → Bool) → R)
    (hev : ∀ A : (Fin N → Bool) → Bool, IsIncreasingEv A → DependsOn I A →
      covNum μ (evInd A) G ≤ 0) :
    ∀ (F : (Fin N → Bool) → R), IsIncreasingFn F → DependsOn I F →
      covNum μ F G ≤ 0 := by
  have hmain : ∀ (d : Nat) (F : (Fin N → Bool) → R),
      IsIncreasingFn F → DependsOn I F →
      ∀ (vals : List R), vals.length ≤ d → (∀ x, F x ∈ vals) →
        covNum μ F G ≤ 0 := by
    intro d
    induction d with
    | zero =>
      intro F _ _ vals hlen hmem
      cases vals with
      | nil =>
        have h0 := hmem (fun _ => false)
        cases h0
      | cons _ _ => simp at hlen
    | succ d ih =>
      intro F hFinc hFdep vals hlen hmem
      have hne : vals ≠ [] := by
        intro hemp; rw [hemp] at hmem; cases hmem (fun _ => false)
      obtain ⟨m, hm_mem, hm_min⟩ := exists_min_in_list hne
      let above := vals.filter (fun v => decide (m < v))
      by_cases habove : above = []
      · have hconst : F = fun _ => m := by
          funext x
          have hx := hmem x
          have hge := hm_min (F x) hx
          have hnotgt : ¬ (m < F x) := by
            intro hgt
            have hmem_ab : F x ∈ above := by
              dsimp [above]; rw [List.mem_filter]; exact ⟨hx, by simp [hgt]⟩
            rw [habove] at hmem_ab; cases hmem_ab
          grind
        rw [hconst, covNum_const_left]; grind
      · obtain ⟨m', hm'_mem, hm'_min⟩ := exists_min_in_list habove
        have hm'_gt : m < m' := by
          dsimp [above] at hm'_mem
          rw [List.mem_filter] at hm'_mem
          exact of_decide_eq_true hm'_mem.2
        let Δ : R := m' - m
        have hΔ : (0 : R) < Δ := by dsimp [Δ]; grind
        let A : (Fin N → Bool) → Bool := fun x => decide (m < F x)
        have hAinc : IsIncreasingEv A := by
          intro x y hxy hAx
          dsimp [A] at hAx ⊢
          have h1 : m < F x := of_decide_eq_true hAx
          have h2 : F x ≤ F y := hFinc x y hxy
          exact decide_eq_true (by grind)
        have hAdep : DependsOn I A := by
          intro x y hxy
          dsimp [A]; rw [hFdep x y hxy]
        let F' : (Fin N → Bool) → R := fun x => if m < F x then F x - Δ else F x
        have hF_eq : F = fun x => F' x + Δ * evInd A x := by
          funext x
          dsimp [F', evInd, A]
          by_cases hgt : m < F x
          · simp [hgt]; grind
          · simp [hgt]; grind
        have hF'inc : IsIncreasingFn F' := by
          intro x y hxy
          have hle : F x ≤ F y := hFinc x y hxy
          dsimp [F']
          by_cases hgx : m < F x
          · have hgy : m < F y := by grind
            simp [hgx, hgy]; grind
          · by_cases hgy : m < F y
            · simp [hgx, hgy]
              have hfx_eq : F x = m := by have := hm_min (F x) (hmem x); grind
              have hfy_ge : m' ≤ F y := hm'_min (F y) (by dsimp [above]; rw [List.mem_filter]; exact ⟨hmem y, by simp [hgy]⟩)
              dsimp [Δ]; grind
            · simp [hgx, hgy]; exact hle
        have hF'dep : DependsOn I F' := by
          intro x y hxy
          dsimp [F']; rw [hFdep x y hxy]
        let above2 := above.filter (fun v => decide (v ≠ m'))
        let vals' := m :: above2.map (fun v => v - Δ)
        have hfilt_strict : ∀ (p : R → Bool) (xs : List R) (a : R), a ∈ xs → p a = false →
            (xs.filter p).length < xs.length := by
          intro p xs a ha hpa
          induction xs with
          | nil => cases ha
          | cons z zs ihz =>
            simp only [List.filter_cons]
            rcases List.mem_cons.mp ha with rfl | ha'
            · rw [hpa]; simp only [List.length_cons]
              exact Nat.lt_succ_of_le (List.length_filter_le ..)
            · have hlt := ihz ha'
              cases p z <;> simp only [Bool.false_eq_true, ite_true, ite_false, List.length_cons] <;> omega
        have hlen_above : above.length < vals.length :=
          hfilt_strict (fun v => decide (m < v)) vals m hm_mem (decide_eq_false (by grind))
        have hlen_above2 : above2.length < above.length :=
          hfilt_strict (fun v => decide (v ≠ m')) above m' hm'_mem (decide_eq_false (by intro h; exact h rfl))
        have hlen_vals' : vals'.length ≤ d := by
          dsimp [vals']; simp; omega
        have hmem_vals' : ∀ x, F' x ∈ vals' := by
          intro x
          dsimp [F', vals']
          by_cases hgt : m < F x
          · rw [ite_eq_left hgt]
            by_cases heq : F x = m'
            · rw [heq]; dsimp [Δ]
              have : m' - (m' - m) = m := by grind
              rw [this]; exact List.mem_cons_self ..
            · apply List.mem_cons_of_mem
              rw [List.mem_map]
              refine ⟨F x, ?_, rfl⟩
              dsimp [above2, above]
              rw [List.mem_filter, List.mem_filter]
              exact ⟨⟨hmem x, by simp [hgt]⟩, by simp [heq]⟩
          · rw [ite_eq_right hgt]
            have hfx_eq : F x = m := by have := hm_min (F x) (hmem x); grind
            rw [hfx_eq]; exact List.mem_cons_self ..
        have hih := ih F' hF'inc hF'dep vals' hlen_vals' hmem_vals'
        have hevA := hev A hAinc hAdep
        rw [hF_eq, covNum_add_left, covNum_mul_const_left]
        have hmul := mul_nonpos_of_nonneg_of_nonpos (by grind : (0 : R) ≤ Δ) hevA
        grind
  intro F hFinc hFdep
  exact hmain ((allConfigs N).map F).length F hFinc hFdep ((allConfigs N).map F)
    (Nat.le_refl _) (fun x => List.mem_map.mpr ⟨x, mem_allConfigs x, rfl⟩)

/-! ### Headline Theorem: Borcea–Brändén–Liggett (2009) Theorem 4.8 -/

/-- **Borcea–Brändén–Liggett (2009) Theorem 4.8 (Feder–Mihail + Lyons):**
Any measure `μ` in a conditioning-closed class `𝒮` of homogeneous, pairwise negatively correlated
measures on `{0, 1}^N` is **negatively associated** (and hence conditionally negatively associated):
for all increasing functions `F, G : (Fin N → Bool) → R` depending on disjoint coordinate sets `I, J`,
`Cov_μ(F, G) ≤ 0` (i.e., `E[FG] * Z ≤ E[F] * E[G]`). -/
theorem homogeneous_cnc_implies_cna {N : Nat} {𝒮 : ((Fin N → Bool) → R) → Prop}
    (hS : HomogCNCClass N 𝒮) {μ : (Fin N → Bool) → R} (hμ : 𝒮 μ)
    {I J : Fin N → Bool} (hdisj : ∀ i, ¬ (I i = true ∧ J i = true))
    {F G : (Fin N → Bool) → R}
    (hFinc : IsIncreasingFn F) (hFdep : DependsOn I F)
    (hGinc : IsIncreasingFn G) (hGdep : DependsOn J G) :
    covNum μ F G ≤ 0 := by
  -- Lift on F (left) first, then on G (right) by symmetry of covNum!
  apply covNum_nonpos_of_events_left μ I G
  · intro A hAinc hAdep
    rw [covNum_comm]
    apply covNum_nonpos_of_events_left μ J (evInd A)
    · intro B hBinc hBdep
      rw [covNum_comm]
      exact lyons_stage2_events hS (freeCount μ) μ hμ (Nat.le_refl _) I J hdisj A B hAinc hAdep hBinc hBdep
    · exact hGinc
    · exact hGdep
  · exact hFinc
  · exact hFdep

end FederMihail

end IntervalUrnCNA
