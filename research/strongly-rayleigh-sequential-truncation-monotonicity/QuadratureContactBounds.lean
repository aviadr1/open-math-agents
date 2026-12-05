import Mathlib.Tactic

namespace QuadratureContactBounds

/-- At a real product, the exposure vanishes only at a zero of the chosen imaginary part. -/
theorem product_exposure (a b u v : ℝ) (onCurve : a*v+b*u = 0)
    (nonzero : a*u-b*v ≠ 0) :
    b*v/(a*u-b*v) = -(b^2)/(a^2+b^2) := by
  have hn : a^2+b^2 ≠ 0 := by
    intro hz
    have ha : a = 0 := by nlinarith [sq_nonneg a, sq_nonneg b]
    have hb : b = 0 := by nlinarith [sq_nonneg a, sq_nonneg b]
    simp [ha,hb] at nonzero
  field_simp
  nlinarith [congrArg (fun x : ℝ => a*b*x) onCurve]

/-- Intersection degrees lost by dividing out the common components pay for
    the additional atom when recompressing the remaining component measure. -/
theorem split_budget (d h dt ht du hu : ℕ)
    (hdt : 1 ≤ dt) (hht : 1 ≤ ht) (hdu : 1 ≤ du) (hhu : 1 ≤ hu)
    (hd : dt ≤ d) (hh : ht ≤ h) :
    1 + ((d-dt)*hu + (h-ht)*du)/2 + 1 + (d*ht+h*dt)/2 ≤
      1 + (d*(ht+hu)+h*(dt+du))/2 := by
  have hcross : 2 ≤ dt*hu + ht*du := by
    have hp : 1*1 ≤ dt*hu := Nat.mul_le_mul hdt hhu
    have hq : 1*1 ≤ ht*du := Nat.mul_le_mul hht hdu
    omega
  have hsum : d*(ht+hu)+h*(dt+du) =
      ((d-dt)*hu+(h-ht)*du) + (d*ht+h*dt) + (dt*hu+ht*du) := by
    conv_lhs =>
      rw [Nat.mul_add, Nat.mul_add]
    have eq1 : (d-dt)*hu+dt*hu=d*hu := by rw [← Nat.add_mul, Nat.sub_add_cancel hd]
    have eq2 : (h-ht)*du+ht*du=h*du := by rw [← Nat.add_mul, Nat.sub_add_cancel hh]
    omega
  omega

end QuadratureContactBounds
