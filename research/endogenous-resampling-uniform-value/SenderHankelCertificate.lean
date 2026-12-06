import Mathlib.LinearAlgebra.Vandermonde
import Mathlib.Tactic

namespace SenderHankelCertificate

open Matrix

/-- Finite atomic moments realized as a weighted evaluation Gram matrix. -/
theorem moment_entry {h : ℕ} (node weight : Fin h → ℝ) (i j : Fin h) :
    ((vandermonde node)ᵀ * diagonal weight * vandermonde node) i j =
      ∑ k, weight k * node k ^ (i.val+j.val) := by
  classical
  rw [Matrix.mul_apply]
  apply Finset.sum_congr rfl
  intro k _
  rw [Matrix.mul_diagonal, Matrix.transpose_apply, pow_add]
  simp [Matrix.vandermonde]
  ring

/-- Every distinct set of positive-mass nodes certifies a nonsingular finite
moment minor. The application uses the dyadic nodes 1, 1/2, ... . -/
theorem moment_det_pos {h : ℕ} (node weight : Fin h → ℝ)
    (distinct : Function.Injective node) (positive : ∀ i, 0 < weight i) :
    0 < ((vandermonde node)ᵀ * diagonal weight * vandermonde node).det := by
  rw [Matrix.det_mul, Matrix.det_mul, Matrix.det_transpose, Matrix.det_diagonal]
  have hv := Matrix.det_vandermonde_ne_zero_iff.mpr distinct
  have hw : 0 < ∏ i, weight i := Finset.prod_pos (fun i _ => positive i)
  nlinarith only [mul_pos (sq_pos_of_ne_zero hv) hw]

end SenderHankelCertificate
