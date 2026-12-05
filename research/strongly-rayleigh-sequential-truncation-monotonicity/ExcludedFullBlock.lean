import Mathlib.Tactic

namespace ExcludedFullBlock

/-- Cleared covariance numerator after removing an all-included event.
The two real coordinates represent a Hermitian off-diagonal entry. -/
theorem covarianceNumerator (q x y a b u v d e : ℝ) :
    (1-q) * ((x*y - (a^2+b^2)) -
      q*((x-u)*(y-v) - ((a-d)^2+(b-e)^2))) -
      (x-q*(x-u))*(y-q*(y-v)) =
    -(((1-q)*a + q*d)^2 + ((1-q)*b + q*e)^2) -
      q*(u*v - (d^2+e^2)) := by ring

/-- A positive semidefinite two-by-two Schur decrement controls the sign. -/
theorem nonpositive (q x y a b u v d e : ℝ) (hq : 0 ≤ q)
    (hminor : d^2 + e^2 ≤ u*v) :
    (1-q) * ((x*y - (a^2+b^2)) -
      q*((x-u)*(y-v) - ((a-d)^2+(b-e)^2))) -
      (x-q*(x-u))*(y-q*(y-v)) ≤ 0 := by
  rw [covarianceNumerator]
  have h := mul_nonneg hq (sub_nonneg.mpr hminor)
  linarith [sq_nonneg ((1-q)*a + q*d), sq_nonneg ((1-q)*b + q*e)]

end ExcludedFullBlock
