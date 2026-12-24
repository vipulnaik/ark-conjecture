/-
# `SolvableLimits.lean` — μ\*_solv as a quantity, and its lim sup (`solvable-relaxation.md` §6)

* `muSolv n` — the largest least orbital of a **solvable** group on `Fin n` (§0's μ\*_solv;
  transitivity deliberately not imposed). `deltaSolv n` = μ\*_solv(n)/C(n,2).
* `oliver_solvable` — **every Oliver group is solvable**: p-group ◁ (cyclic over it) ◁ (q-group
  over that).  Hence `muStar_le_muSolv`, and δ ≤ δ_solv ≤ 1.
* `limsup_eq_one` — **lim sup δ_solv = 1 on even and on odd n**, unconditionally (prime powers,
  through δ ≤ δ_solv).
* Not here: the other slots of §6's table. They rest on μ\*_solv = B₀ (Kantor and Huppert, for the
  upper bound) and on ternary and four-prime Goldbach in short intervals (the floors 1/9, 1/16).
-/
import MuCyc

set_option linter.unusedSectionVars false

namespace SolvableLimits
open Equiv Finset Part0Mu Filter

/-- **Every group with an Oliver chain is solvable.** -/
theorem chain_solvable {H : Type*} [Group H] [Finite H] {p q : ℕ} (hp : p.Prime) (hq : q.Prime)
    (C : Chain.OliverChain H p q) : Group.IsSolvable H := by
  have : Fact p.Prime := ⟨hp⟩
  have : Fact q.Prime := ⟨hq⟩
  have := C.n₁
  have := C.n₂
  -- N₂ is a p-group, so nilpotent, so solvable
  have hN2 : Group.IsSolvable C.N₂ := by
    have := C.bot.isNilpotent
    infer_instance
  -- N₁: its normal subgroup N₂ is solvable, and the quotient is cyclic
  have hN1 : Group.IsSolvable C.N₁ := by
    have : (C.N₂.subgroupOf C.N₁).Normal := Subgroup.Normal.subgroupOf C.n₂ C.N₁
    have : Group.IsSolvable (C.N₂.subgroupOf C.N₁) :=
      Group.isSolvable_of_isSolvable_injective (f := (C.N₂.subgroupOfEquivOfLe C.le).toMonoidHom)
        (C.N₂.subgroupOfEquivOfLe C.le).injective
    have := C.layer
    have : Group.IsSolvable (C.N₁ ⧸ C.N₂.subgroupOf C.N₁) :=
      Group.isSolvable_of_comm (fun a b => IsCyclic.commGroup.mul_comm a b)
    exact Group.isSolvable_of_subgroup_quotient (C.N₂.subgroupOf C.N₁)
  have : Group.IsSolvable (H ⧸ C.N₁) := by
    have := C.top.isNilpotent
    infer_instance
  exact Group.isSolvable_of_subgroup_quotient C.N₁

theorem oliver_solvable {V : Type} [Fintype V] [DecidableEq V] {Γ : Subgroup (Perm V)}
    (hΓ : OliverG Γ) : Group.IsSolvable Γ := by
  obtain ⟨p, q, hp, hq, ⟨C⟩⟩ := hΓ
  exact chain_solvable hp hq C

/-- **μ\*_solv(n)**. -/
noncomputable def muSolv (n : ℕ) : ℕ :=
  sSup {m | ∃ Γ : Subgroup (Perm (Fin n)), Group.IsSolvable Γ ∧ minOrb Γ = m}

noncomputable def deltaSolv (n : ℕ) : ℝ := (muSolv n : ℝ) / (ArkCore.pairs n : ℝ)

/-- **μ\* ≤ μ\*_solv.** -/
theorem muStar_le_muSolv (n : ℕ) : muStar n ≤ muSolv n := by
  set S := {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ minOrb Γ = m}
  by_cases hS : S.Nonempty
  · obtain ⟨Γ, hΓ, hm⟩ := Nat.sSup_mem hS (Chiral.bdd n (fun Γ => OliverG Γ))
    show sSup S ≤ _
    rw [← hm]
    exact le_csSup (Chiral.bdd n (fun Γ => Group.IsSolvable Γ)) ⟨Γ, oliver_solvable hΓ, rfl⟩
  · rw [Set.not_nonempty_iff_eq_empty] at hS
    show sSup S ≤ _
    rw [hS, sSup_empty]; exact Nat.zero_le _

theorem muSolv_le_pairs (n : ℕ) : muSolv n ≤ ArkCore.pairs n := by
  apply csSup_le'
  rintro m ⟨Γ, -, rfl⟩
  have := minOrb_le_pairs Γ
  rwa [Fintype.card_fin] at this

theorem delta_le_deltaSolv (n : ℕ) : EssLimits.delta n ≤ deltaSolv n := by
  unfold EssLimits.delta deltaSolv
  apply div_le_div_of_nonneg_right _ (by positivity)
  exact_mod_cast muStar_le_muSolv n

theorem deltaSolv_le_one (n : ℕ) : deltaSolv n ≤ 1 := by
  unfold deltaSolv
  rcases Nat.eq_zero_or_pos (ArkCore.pairs n) with h | h
  · simp [h]
  · rw [div_le_one (by exact_mod_cast h)]
    exact_mod_cast muSolv_le_pairs n

/-- **lim sup δ_solv = 1 on even n and on odd n**, unconditionally. -/
theorem limsup_eq_one (e : ℕ) (he : e < 2) :
    LimsupForms.LimsupGe (MuCyc.Par e) deltaSolv 1 ∧ LimsupForms.LimsupLe (MuCyc.Par e) deltaSolv 1 := by
  refine ⟨?_, fun c' hc' => Eventually.of_forall fun n _ => (deltaSolv_le_one n).trans hc'.le⟩
  have := LimsupForms.limsupGe_of_family (S := MuCyc.Par e) (le_refl 1) (MuCyc.fam_par e he)
  rw [Nat.cast_one, div_one] at this
  exact MuCyc.limsupGe_mono delta_le_deltaSolv this

end SolvableLimits
