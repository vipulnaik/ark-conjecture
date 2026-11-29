import Mathlib

/-!
# `three-uniform-note.md` Lemma (fusion), general form

For `N ⊴ G` acting on `X`, the `G`-orbit of `x` has size
`|N·x| · [G : N ⊔ G_x]`. The note's case is `G = Γ(d, m)`, `N = Γ(d, 1)`,
`G/N = C_m`, `X` = the 3-sets: `[G : N ⊔ G_x] = m/t`, where `t` is the order of
the `C_m`-stabiliser of the `N`-orbit `A ∋ x`, giving `|A|·m/t`.
-/

namespace FusionLemma
open MulAction Subgroup

variable {G X : Type*} [Group G] [Finite G] [MulAction G X]

omit [Finite G] in
theorem stab_sub (N : Subgroup G) (x : X) :
    stabilizer N x = (stabilizer G x).subgroupOf N := by
  ext g; simp [mem_stabilizer_iff, Subgroup.smul_def]

/-- `[N ⊔ H : H] = [N : N ⊓ H]` for `N` normal (finite `G`). -/
theorem relIndex_sup_eq (N H : Subgroup G) [N.Normal] :
    H.relIndex (N ⊔ H) = H.relIndex N := by
  have e1 := relIndex_mul_card H N
  have e2 := relIndex_mul_card H (N ⊔ H)
  have e3 := relIndex_mul_card N (N ⊔ H)
  have e4 := relIndex_mul_card N H
  rw [relIndex_sup_left] at e3
  rw [inf_of_le_left (le_sup_right : H ≤ N ⊔ H)] at e2
  rw [inf_of_le_left (le_sup_left : N ≤ N ⊔ H)] at e3
  have hpos : 0 < Nat.card (N ⊓ H : Subgroup G) := Nat.card_pos
  have hr : 0 < N.relIndex H := by
    have := relIndex_mul_card N H
    rcases Nat.eq_zero_or_pos (N.relIndex H) with h | h
    · rw [h, zero_mul] at this; exact absurd this.symm Nat.card_pos.ne'
    · exact h
  rw [inf_comm] at e1
  have : H.relIndex (N ⊔ H) * Nat.card (N ⊓ H : Subgroup G) * N.relIndex H
      = H.relIndex N * Nat.card (N ⊓ H : Subgroup G) * N.relIndex H := by
    calc _ = H.relIndex (N ⊔ H) * (N.relIndex H * Nat.card (N ⊓ H : Subgroup G)) := by ring
      _ = N.relIndex H * Nat.card N := by rw [e4, e2, e3]
      _ = _ := by rw [← e1]; ring
  exact Nat.eq_of_mul_eq_mul_right hpos (Nat.eq_of_mul_eq_mul_right hr this)

/-- **Fusion lemma.** `|G·x| = |N·x| · [G : N ⊔ G_x]`. -/
theorem orbit_card (N : Subgroup G) [N.Normal] (x : X) :
    (orbit G x).ncard = (orbit N x).ncard * (N ⊔ stabilizer G x).index := by
  rw [← index_stabilizer, ← index_stabilizer, stab_sub,
    ← relIndex_mul_index (le_sup_right : stabilizer G x ≤ N ⊔ stabilizer G x),
    relIndex_sup_eq]
  rfl

end FusionLemma
