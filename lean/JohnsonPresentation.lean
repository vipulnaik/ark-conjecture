import Mathlib

/-!
# `johnson-presentations.md` Proposition 1

A k-Johnson presentation identifies `Ω` with the k-subsets of `X` as `G`-sets.
Transitivity of a subgroup `Γ ≤ G` transfers along any `G`-equivariant
bijection, and being Oliver is a property of `Γ` alone; so `G` has a transitive
Oliver subgroup on `Ω` iff it has an Oliver subgroup transitive on `X^{(k)}`,
i.e. Oliver and k-homogeneous on `X`. `Oliver` is left as an arbitrary
predicate on subgroups: the proposition does not depend on what it is.
-/

namespace JohnsonPresentation

variable {G Ω Y : Type*} [Group G] [MulAction G Ω] [MulAction G Y]

/-- `Γ` is transitive on `Z`. -/
def TransOn (Γ : Subgroup G) (Z : Type*) [MulAction G Z] : Prop :=
  ∀ a b : Z, ∃ g ∈ Γ, g • a = b

theorem transOn_iff (e : Ω ≃ Y) (he : ∀ (g : G) (a : Ω), e (g • a) = g • e a)
    (Γ : Subgroup G) : TransOn Γ Ω ↔ TransOn Γ Y := by
  constructor
  · intro h a b
    obtain ⟨g, hg, hab⟩ := h (e.symm a) (e.symm b)
    exact ⟨g, hg, by rw [← e.apply_symm_apply a, ← he, hab, e.apply_symm_apply]⟩
  · intro h a b
    obtain ⟨g, hg, hab⟩ := h (e a) (e b)
    exact ⟨g, hg, e.injective (by rw [he, hab])⟩

/-- **Proposition 1.** With `Y = X^{(k)}`, transitivity on `Y` is k-homogeneity on `X`. -/
theorem prop1 (Oliver : Subgroup G → Prop) (e : Ω ≃ Y)
    (he : ∀ (g : G) (a : Ω), e (g • a) = g • e a) :
    (∃ Γ, Oliver Γ ∧ TransOn Γ Ω) ↔ (∃ Γ, Oliver Γ ∧ TransOn Γ Y) := by
  simp only [transOn_iff e he]

end JohnsonPresentation
