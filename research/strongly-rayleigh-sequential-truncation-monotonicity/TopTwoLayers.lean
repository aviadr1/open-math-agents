import Mathlib.Tactic

namespace TopTwoLayers

private theorem cubicAtMin (x y z : ℝ) (hz : 0 ≤ z) (hx : z ≤ x) (hy : z ≤ y) :
    27*x*y*z ≤ (x+y+z)^3 := by
  let a := x-z
  let b := y-z
  have ha : 0 ≤ a := sub_nonneg.mpr hx
  have hb : 0 ≤ b := sub_nonneg.mpr hy
  have quad : 0 ≤ a^2-a*b+b^2 := by nlinarith [sq_nonneg (a-b), sq_nonneg a, sq_nonneg b]
  have pos := add_nonneg (mul_nonneg (mul_nonneg (by norm_num : (0:ℝ) ≤ 9) hz) quad)
    (pow_nonneg (add_nonneg ha hb) 3)
  dsimp [a,b] at pos
  nlinarith only [pos]

private theorem tripleAMGM (x y z : ℝ) (hx : 0 ≤ x) (hy : 0 ≤ y) (hz : 0 ≤ z) :
    27*x*y*z ≤ (x+y+z)^3 := by
  rcases le_total x y with hxy | hyx
  · rcases le_total z x with hzx | hxz
    · exact cubicAtMin x y z hz hzx (hzx.trans hxy)
    · nlinarith only [cubicAtMin y z x hx hxy hxz]
  · rcases le_total z y with hzy | hyz
    · exact cubicAtMin x y z hz (hzy.trans hyx) hzy
    · nlinarith only [cubicAtMin x z y hy hyx hyz]

/-- Every rank-four Gram coefficient has the required sign once the determinant
of the summed adjugates bounds the cube of the excluded pure-layer mass. -/
theorem rankFourCoefficient (i j k l s : ℝ) (hi : 0 ≤ i) (hj : 0 ≤ j)
    (hk : 0 ≤ k) (hl : 0 ≤ l) (hdet : s^3 ≤ i*j*k*l) :
    0 ≤ (1-i)*(1-j) - (1-(i+j+k+l)+3*s) := by
  have am := tripleAMGM k l (i*j) hk hl (mul_nonneg hi hj)
  have hc : (3*s)^3 ≤ (k+l+i*j)^3 := by nlinarith only [am,hdet]
  have hle : 3*s ≤ k+l+i*j := (Odd.strictMono_pow (by decide : Odd 3)).le_iff_le.mp hc
  linarith

end TopTwoLayers
