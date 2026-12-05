import Mathlib.Tactic

namespace RankBudget

/-- Some cap violations exhaust all marks. The counts may undercount the total
because further, unused groups are allowed. -/
theorem exterior_empty {rank cap inside query exterior : ℕ}
    (hbudget : inside + query + exterior ≤ rank) (hcap : rank ≤ cap + 1)
    (hviol : cap < inside) : query = 0 ∧ exterior = 0 := by omega

/-- At the last query level on which a violation is feasible, the exterior is empty. -/
theorem last_affected_level {rank cap inside query exterior : ℕ}
    (hbudget : inside + query + exterior ≤ rank) (hviol : cap < inside)
    (hlevel : rank ≤ query + cap + 1) : exterior = 0 := by omega

/-- Dropping mass supported at the minimum cannot lower a surviving stratum's mean. -/
theorem trim_minimum (mass total removed floor : ℝ)
    (hremoved : 0 ≤ removed) (hsurvive : 0 < mass - removed)
    (hfloor : mass * floor ≤ total) :
    total / mass ≤ (total - removed * floor) / (mass - removed) := by
  have hm : 0 < mass := by linarith
  apply (div_le_div_iff₀ hm hsurvive).mpr
  nlinarith only [mul_le_mul_of_nonneg_right hfloor hremoved]

end RankBudget
