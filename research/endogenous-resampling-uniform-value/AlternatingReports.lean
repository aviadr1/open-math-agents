import Mathlib.Tactic

namespace AlternatingReports

/-- Coefficients of the total mass after n consecutive reports opposite the previous one. -/
def weights (r t : ℝ) : ℕ → ℝ × ℝ
  | 0 => (1, 1)
  | n + 1 =>
    let w := weights r t n
    (r*w.1 + t*w.2, r*t*w.1 + w.2)

/-- The two inputs are the masses aligned and unaligned with the last report.
    A true bit repeats that report. A false bit reverses it. -/
def mass (r t : ℝ) : List Bool → ℝ → ℝ → ℝ
  | [], a, b => a+b
  | same :: tail, a, b =>
    let p := t*a+b
    let q := a+t*b
    if same then mass r t tail (r*p) q else mass r t tail (r*q) p

theorem weight_bounds (r t : ℝ) (ht : 1 ≤ t) (hr : t ≤ r) (n : ℕ) :
    0 ≤ (weights r t n).1 ∧ 0 ≤ (weights r t n).2 ∧
    (weights r t n).2 ≤ t * (weights r t n).1 := by
  induction n with
  | zero => simpa [weights] using (show (0:ℝ) ≤ 1 ∧ (0:ℝ) ≤ 1 ∧ 1 ≤ t from ⟨by norm_num, by norm_num, ht⟩)
  | succ n ih =>
    obtain ⟨hu, hv, _⟩ := ih
    simp only [weights]
    have ht0 : 0 ≤ t := by linarith
    have hr0 : 0 ≤ r := by linarith
    refine ⟨by positivity, by positivity, ?_⟩
    nlinarith [mul_nonneg (show 0 ≤ t*t-1 by nlinarith [sq_nonneg (t-1)]) hv]

theorem alternating_mass (r t a b : ℝ) (n : ℕ) :
    mass r t (List.replicate n false) a b =
    (weights r t n).1*a + (weights r t n).2*b := by
  induction n generalizing a b with
  | zero => simp [weights, mass]
  | succ n ih =>
    simp only [List.replicate_succ, mass, Bool.false_eq_true, if_false, weights]
    rw [ih]
    ring

/-- For ordered masses, alternating reports minimize the likelihood over every
    report word of the same length whenever observation odds dominate persistence odds. -/
theorem alternating_le (r t : ℝ) (ht : 1 ≤ t) (hr : t ≤ r)
    (word : List Bool) (a b : ℝ) (ha : b ≤ a) (hb : 0 ≤ b) :
    mass r t (List.replicate word.length false) a b ≤ mass r t word a b := by
  rw [alternating_mass]
  induction word generalizing a b with
  | nil => simp [weights, mass]
  | cons same tail ih =>
    let p := t*a+b
    let q := a+t*b
    have ht0 : 0 ≤ t := by linarith
    have ha0 : 0 ≤ a := by linarith
    have hq : 0 ≤ q := by dsimp [q]; positivity
    have hp : 0 ≤ p := by dsimp [p]; positivity
    have hpq : q ≤ p := by dsimp [p,q]; nlinarith [mul_nonneg (sub_nonneg.mpr ht) (sub_nonneg.mpr ha)]
    have hrq : p ≤ r*q := by
      have h := mul_nonneg (sub_nonneg.mpr hr) hq
      dsimp [q] at h
      dsimp [p,q]
      nlinarith [mul_nonneg (show 0 ≤ t*t-1 by nlinarith [sq_nonneg (t-1)]) hb]
    have hrp : q ≤ r*p := by nlinarith [mul_nonneg (show 0 ≤ r-1 by linarith) hp]
    obtain ⟨hu, _, hratio⟩ := weight_bounds r t ht hr tail.length
    have hratio' : (weights r t tail.length).2 ≤ r * (weights r t tail.length).1 := by
      nlinarith [mul_nonneg (sub_nonneg.mpr hr) hu]
    cases same
    · simpa only [List.length_cons, mass, Bool.false_eq_true, if_false, weights] using
        (show (r*(weights r t tail.length).1 + t*(weights r t tail.length).2)*a +
             (r*t*(weights r t tail.length).1 + (weights r t tail.length).2)*b ≤
             mass r t tail (r*q) p by
          calc
            _ = (weights r t tail.length).1*(r*q)+(weights r t tail.length).2*p := by dsimp [p,q]; ring
            _ ≤ _ := ih _ _ hrq hp)
    · simp only [List.length_cons, mass, if_true, weights]
      calc
        _ = (weights r t tail.length).1*(r*q)+(weights r t tail.length).2*p := by dsimp [p,q]; ring
        _ ≤ (weights r t tail.length).1*(r*p)+(weights r t tail.length).2*q := by
          nlinarith [mul_nonneg (sub_nonneg.mpr hpq) (sub_nonneg.mpr hratio')]
        _ ≤ _ := ih _ _ hrp hq

end AlternatingReports
