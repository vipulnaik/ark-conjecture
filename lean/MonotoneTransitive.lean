/-
# `MonotoneTransitive.lean` — a transitive Oliver subgroup forces evasiveness; Rivest–Vuillemin

`monotone-transitive-note.md` Propositions 1 and 2, on a general coordinate set X (not only the
pairs of a vertex set, as in `Evasive.lean`).

* `DownSetX` — a nontrivial monotone Boolean function on X, as the down-closed family of its
  non-members (KSS's fixed-complex presentation), invariant under a given group G ≤ Sym(X).
* `HypKSSOliverX` — the Kahn–Saks–Sturtevant reduction with Oliver's theorem, on coordinates: for
  an Oliver group Γ ≤ Sym(X) leaving P invariant, a non-evasive P has χ(Δ_P^Γ) ≡ 1 (mod q).  A
  named hypothesis, never an axiom: Mathlib has no decision trees, KSS or Oliver.
* `prop1` — **Proposition 1**: if P's symmetry group contains a transitive Oliver subgroup, then
  P is evasive.  With one Γ-orbit, the only candidate face is X itself, which is not in P, so
  Δ_P^Γ is empty and χ = 0 ≢ 1.
* `prop2` — **Proposition 2 (Rivest–Vuillemin)**: if |X| = p^a and P's symmetry group is
  transitive on X, then P is evasive.  A Sylow p-subgroup is transitive
  (`SylowTransitive.sylow_transitive`) and is an Oliver group with trivial cyclic and top layers.
-/
import Mathlib
import Chain
import SylowTransitive

namespace MonotoneTransitive
open Finset Equiv Classical

variable {X : Type*} [Fintype X] [DecidableEq X]

/-- A nontrivial monotone property of subsets of X, as a down-closed family invariant under G. -/
structure DownSetX (G : Subgroup (Perm X)) where
  mem : Finset X → Prop
  down : ∀ A B, mem A → B ⊆ A → mem B
  inv : ∀ σ ∈ G, ∀ A, mem A → mem (A.image σ)
  empty : mem ∅
  full : ¬ mem univ

/-- The orbits of Γ on X. -/
noncomputable def orbitsX (Γ : Subgroup (Perm X)) : Finset (Finset X) :=
  (univ : Finset X).image fun x => univ.filter fun y => ∃ g ∈ Γ, g x = y

/-- χ of the fixed complex: faces are the nonempty sets of Γ-orbits whose union is in P. -/
noncomputable def chiFixX {G : Subgroup (Perm X)} (P : DownSetX G) (Γ : Subgroup (Perm X)) : ℤ :=
  ∑ S ∈ (orbitsX Γ).powerset.filter (fun S => S.Nonempty ∧ P.mem (S.biUnion id)),
    (-1 : ℤ) ^ (S.card + 1)

/-- **KSS with Oliver, on coordinates.**  `Ev P` is "P is evasive", left abstract. -/
structure HypKSSOliverX (Ev : ∀ {G : Subgroup (Perm X)}, DownSetX G → Prop) : Prop where
  congr : ∀ (G Γ : Subgroup (Perm X)), Γ ≤ G → ∀ (p q : ℕ), p.Prime → q.Prime →
    Nonempty (Chain.OliverChain Γ p q) → ∀ P : DownSetX G, ¬ Ev P → chiFixX P Γ ≡ 1 [ZMOD q]

/-- With Γ transitive, the only orbit is X itself. -/
theorem orbitsX_transitive {Γ : Subgroup (Perm X)} (ht : ∀ x y : X, ∃ g ∈ Γ, g x = y)
    [Nonempty X] : orbitsX Γ = {univ} := by
  ext O
  simp only [orbitsX, mem_image, mem_univ, true_and, mem_singleton]
  constructor
  · rintro ⟨x, rfl⟩
    ext y; simp [ht x y]
  · rintro rfl
    obtain ⟨x⟩ := ‹Nonempty X›
    exact ⟨x, by ext y; simp [ht x y]⟩

/-- **Proposition 1.**  A transitive Oliver subgroup of P's symmetry group forces evasiveness. -/
theorem prop1 {Ev : ∀ {G : Subgroup (Perm X)}, DownSetX G → Prop} (H : HypKSSOliverX Ev)
    {G : Subgroup (Perm X)} (P : DownSetX G) {Γ : Subgroup (Perm X)} (hΓ : Γ ≤ G)
    (ht : ∀ x y : X, ∃ g ∈ Γ, g x = y) {p q : ℕ} (hp : p.Prime) (hq : q.Prime)
    (hO : Nonempty (Chain.OliverChain Γ p q)) : Ev P := by
  by_contra hne
  have hX : Nonempty X := by
    by_contra h0
    rw [not_nonempty_iff] at h0
    exact P.full (by rw [univ_eq_empty]; exact P.empty)
  have hc := H.congr G Γ hΓ p q hp hq hO P hne
  have h0 : chiFixX P Γ = 0 := by
    unfold chiFixX
    rw [orbitsX_transitive ht]
    apply sum_eq_zero
    intro S hS
    simp only [mem_filter, mem_powerset, subset_singleton_iff] at hS
    obtain ⟨rfl | rfl, hne', hmem⟩ := hS
    · exact absurd hne' (by simp)
    · exact absurd (by simpa using hmem) P.full
  rw [h0] at hc
  have h1 : ((0 : ℤ) % q) = (1 % q) := hc
  have hq2 : (1 : ℤ) < q := by exact_mod_cast hq.one_lt
  rw [Int.zero_emod, Int.emod_eq_of_lt (by norm_num) hq2] at h1
  omega

/-- A finite p-group carries an Oliver chain with trivial cyclic and top layers, for any q. -/
noncomputable def chain_of_pgroup {K : Type*} [Group K] {p : ℕ} (q : ℕ) (hK : IsPGroup p K) :
    Chain.OliverChain K p q where
  N₁ := ⊤
  N₂ := ⊤
  n₁ := inferInstance
  n₂ := inferInstance
  le := le_rfl
  bot := hK.of_equiv Subgroup.topEquiv.symm
  layer := by
    have : Subsingleton (↥(⊤ : Subgroup K) ⧸ (⊤ : Subgroup K).subgroupOf ⊤) := by
      rw [Subgroup.subgroupOf_self]; exact QuotientGroup.subsingleton_quotient_top
    exact isCyclic_of_subsingleton
  top := by
    have : Subsingleton (K ⧸ (⊤ : Subgroup K)) := QuotientGroup.subsingleton_quotient_top
    exact IsPGroup.of_card (n := 0) (by simp [Nat.card_unique])

/-- **Proposition 2 (Rivest–Vuillemin).**  On p^a coordinates, a property whose symmetry group is
transitive is evasive. -/
theorem prop2 {Ev : ∀ {G : Subgroup (Perm X)}, DownSetX G → Prop} (H : HypKSSOliverX Ev)
    {G : Subgroup (Perm X)} (P : DownSetX G) (ht : ∀ x y : X, ∃ g ∈ G, g x = y) {p a : ℕ}
    (hp : p.Prime) (hX : Fintype.card X = p ^ a) : Ev P := by
  have : Fact p.Prime := ⟨hp⟩
  have : MulAction.IsPretransitive G X := ⟨fun x y => by
    obtain ⟨g, hg, h⟩ := ht x y; exact ⟨⟨g, hg⟩, h⟩⟩
  obtain ⟨S⟩ : Nonempty (Sylow p G) := inferInstance
  have hS := SylowTransitive.sylow_transitive (G := G) (X := X) (by rw [Nat.card_eq_fintype_card, hX]) S
  set Γ : Subgroup (Perm X) := (S : Subgroup G).map G.subtype with hΓ
  have hle : Γ ≤ G := by rw [hΓ]; exact Subgroup.map_subtype_le _
  have htΓ : ∀ x y : X, ∃ g ∈ Γ, g x = y := by
    intro x y
    obtain ⟨⟨⟨g, hgG⟩, hgS⟩, hg⟩ := hS.exists_smul_eq x y
    exact ⟨g, ⟨⟨g, hgG⟩, hgS, rfl⟩, hg⟩
  have hpg : IsPGroup p Γ := by
    rw [hΓ]; exact S.isPGroup.map G.subtype
  exact prop1 H P hle htΓ hp (Nat.prime_two) ⟨chain_of_pgroup 2 hpg⟩

end MonotoneTransitive
