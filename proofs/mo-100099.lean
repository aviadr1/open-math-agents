import OMAStatements.S_mo_100099
import Mathlib

open OMA.S_mo_100099

private lemma A {a p t} {P : ℕ → Fin p → Sym2 (Mathematician a)} {u v} :
    (collab P t).Adj u v ↔ u ≠ v ∧ ∃ y ≤ t, ∃ j, P y j = s(u, v) := by
  simp only [collab, SimpleGraph.fromRel_adj, Sym2.eq_swap (a := v), or_self]

private lemma W {a p L t T} {P : ℕ → Fin p → Sym2 (Mathematician a)} (H : Admissible L P)
    {u v} (w : (collab P t).Walk u v) (hb : u.1 + w.length * L ≤ T) :
    ∃ w' : (collab P T).Walk u v, w'.length = w.length ∧ v.1 ≤ T := by
  induction w with
  | nil => exact ⟨.nil, rfl, by simpa using hb⟩
  | @cons u x v h w ih =>
    simp only [SimpleGraph.Walk.length_cons, Nat.add_mul, one_mul] at hb
    obtain ⟨ne, y, -, j, hj⟩ := A.1 h
    have hu : u.1 ≤ y ∧ y < u.1 + L := (H y j).2 u (hj ▸ Sym2.mem_mk_left u x)
    have hx : x.1 ≤ y ∧ y < x.1 + L := (H y j).2 x (hj ▸ Sym2.mem_mk_right u x)
    obtain ⟨w', l, hv⟩ := ih (by omega)
    exact ⟨.cons (A.2 ⟨ne, y, by omega, j, hj⟩) w', by simp [l], hv⟩

theorem OMA.solution : type_of% @OMA.S_mo_100099.main := by
  exact Bool.true
