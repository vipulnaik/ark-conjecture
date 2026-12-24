/-
# `CycDef.lean` — μ\*_cyc as a quantity (`threshold-beyond-mu.md` §1.5), and the §3 Proposition for it

* `CycAt Γ m` — **a good foreign type of Γ worth m**, following §1.5's box: Γ has an Oliver chain
  with top prime q; an orbit R of Γ of prime size; R's orbitals are exactly O₀, …, O_{k−1}
  (distinct); an element σ of the normaliser N(Γ) carries O_j onto O_{j+1}; k is good for q; and
  m ≤ C(|R|, 2) and m ≤ every orbital outside R's own pairs.
* `CycVal Γ m` — m ≤ Γ's least orbital, or `CycAt Γ m`.  **`muCyc n`** is the sup over Oliver
  groups on `Fin n`, and `muStar_le_muCyc` is μ\* ≤ μ\*_cyc.
* `evasive_of_cycVal` — **the single-good-type Proposition (§3) at the group level**: under the
  KSS–Oliver input, `CycVal Γ m` makes every property with e_max < m evasive.  The normaliser
  clause is not used: `Evasive.chi_not_one` needs σ only to cycle the O_j, since a face of the
  fixed complex holds only O_j's and P is invariant under every permutation.
* `cycVal_transport` — `CycVal` along a bijection of point sets; hence `le_muCyc` (a group on any
  type of size n bounds μ\*_cyc(n) below) and **`evasive_below_muCyc`**: on any n-point type,
  every property with e_max < μ\*_cyc(n) is evasive.
-/
import Evasive
import Chiral
import Basic

set_option linter.unusedSectionVars false

namespace CycDef
open Finset Equiv Classical Part0Mu

variable {V : Type} [Fintype V] [DecidableEq V]

/-- The pairs inside a set of points. -/
noncomputable def pairsIn (R : Finset V) : Finset (Sym2 V) := R.offDiag.image Sym2.mk.uncurry

theorem card_pairsIn (R : Finset V) : (pairsIn R).card = ArkCore.pairs R.card := by
  rw [pairsIn, Sym2.card_image_offDiag, Ark.pairs_eq_choose]

/-- **A good foreign type of Γ worth m** (`threshold-beyond-mu.md` §1.5). -/
def CycAt (Γ : Subgroup (Perm V)) (m : ℕ) : Prop :=
  ∃ (p q k : ℕ) (hk : NeZero k) (R : Finset V) (O : ZMod k → Finset (Sym2 V)) (σ : Perm V),
    p.Prime ∧ q.Prime ∧ Nonempty (Chain.OliverChain Γ p q) ∧
    R.card.Prime ∧ (∀ g ∈ Γ, ∀ x ∈ R, g x ∈ R) ∧ (∀ x ∈ R, ∀ y ∈ R, ∃ g ∈ Γ, g x = y) ∧
    Function.Injective O ∧ (∀ j, O j ∈ Evasive.orbitals Γ) ∧ (∀ j, O j ⊆ pairsIn R) ∧
    (∀ o ∈ Evasive.orbitals Γ, o ⊆ pairsIn R → ∃ j, o = O j) ∧
    (∀ g ∈ Γ, σ * g * σ⁻¹ ∈ Γ) ∧ (∀ g ∈ Γ, σ⁻¹ * g * σ ∈ Γ) ∧
    (∀ j, (O j).image (Sym2.map σ) = O (j + 1)) ∧ @CycGood.Good k hk q ∧
    m ≤ ArkCore.pairs R.card ∧ (∀ o ∈ Evasive.orbitals Γ, ¬ o ⊆ pairsIn R → m ≤ o.card)

/-- m is one of the values μ\*_cyc maximises over, for Γ. -/
def CycVal (Γ : Subgroup (Perm V)) (m : ℕ) : Prop := m ≤ minOrb Γ ∨ CycAt Γ m

/-- **μ\*_cyc(n)**. -/
noncomputable def muCyc (n : ℕ) : ℕ :=
  sSup {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ CycVal Γ m}

theorem cycVal_le (Γ : Subgroup (Perm V)) {m : ℕ} (h : CycVal Γ m) :
    m ≤ ArkCore.pairs (Fintype.card V) := by
  rcases h with h | ⟨p, q, k, hk, R, O, σ, -, -, -, -, -, -, -, -, -, -, -, -, -, -, hm, -⟩
  · exact h.trans (minOrb_le_pairs Γ)
  · exact hm.trans (ArkCore.pairs_mono (card_le_univ R))

theorem bddCyc (n : ℕ) : BddAbove {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ CycVal Γ m} :=
  ⟨ArkCore.pairs n, by
    rintro m ⟨Γ, -, h⟩
    have := cycVal_le Γ h
    rwa [Fintype.card_fin] at this⟩

/-- **μ\* ≤ μ\*_cyc.** -/
theorem muStar_le_muCyc (n : ℕ) : muStar n ≤ muCyc n := by
  set S := {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ minOrb Γ = m}
  by_cases hS : S.Nonempty
  · obtain ⟨Γ, hΓ, hm⟩ := Nat.sSup_mem hS (Chiral.bdd n (fun Γ => OliverG Γ))
    show sSup S ≤ _
    rw [← hm]
    exact le_csSup (bddCyc n) ⟨Γ, hΓ, Or.inl le_rfl⟩
  · rw [Set.not_nonempty_iff_eq_empty] at hS
    show sSup S ≤ _
    rw [hS, sSup_empty]; exact Nat.zero_le _

/-! ## The Proposition, at the group level -/

theorem orbit2_sub {Γ : Subgroup (Perm V)} {R : Finset V} (hinv : ∀ g ∈ Γ, ∀ x ∈ R, g x ∈ R)
    {e : Sym2 V} (he : e ∈ pairsIn R) : D2.orbit2 Γ e ⊆ pairsIn R := by
  intro x hx
  simp only [D2.orbit2, mem_image, mem_filter, mem_univ, true_and] at hx
  obtain ⟨g, hg, rfl⟩ := hx
  simp only [pairsIn, mem_image, mem_offDiag, Prod.exists] at he ⊢
  obtain ⟨a, b, ⟨ha, hb, hab⟩, rfl⟩ := he
  exact ⟨g a, g b, ⟨hinv g hg a ha, hinv g hg b hb, fun h => hab (g.injective h)⟩, rfl⟩

theorem mem_orbit2_self (Γ : Subgroup (Perm V)) (e : Sym2 V) : e ∈ D2.orbit2 Γ e := by
  simp only [D2.orbit2, mem_image, mem_filter, mem_univ, true_and]
  exact ⟨1, Γ.one_mem, by simp⟩

/-- If every orbital is ≥ M, a property with e_max < M has an empty fixed complex. -/
theorem chiFix_zero {Γ : Subgroup (Perm V)} {M : ℕ}
    (hbig : ∀ o ∈ Evasive.orbitals Γ, M ≤ o.card) (P : Evasive.DownProp V)
    (hP : Evasive.EmaxLt P M) : Evasive.chiFix P Γ = 0 := by
  unfold Evasive.chiFix
  rw [Finset.sum_eq_zero]
  intro S hS
  exfalso
  simp only [mem_filter, mem_powerset] at hS
  obtain ⟨hS1, ⟨o, ho⟩, hS3⟩ := hS
  have h1 := hbig o (hS1 ho)
  have h2 : o ⊆ S.biUnion id := fun e he => mem_biUnion.mpr ⟨o, ho, he⟩
  have := card_le_card h2
  have := hP _ hS3
  omega

/-- **The single-good-type Proposition (§3), group level**: under the KSS–Oliver input, an
Oliver group Γ with `CycVal Γ m` makes every property with e_max < m evasive. -/
theorem evasive_of_cycVal (Ev : Evasive.DownProp V → Prop) (H : Evasive.HypKSSOliver Ev)
    (Γ : Subgroup (Perm V)) (hΓ : OliverG Γ) {m : ℕ} (h : CycVal Γ m)
    (P : Evasive.DownProp V) (hP : Evasive.EmaxLt P m) : Ev P := by
  rcases h with h | ⟨p, q, k, hk, R, O, σ, hp, hq, hch, -, hinv, -, hOinj, hOorb, hOsub, hOall,
      -, -, hσ, hgood, hm, hout⟩
  · by_contra hne
    obtain ⟨p, q, hp, hq, hch⟩ := hΓ
    have hc := H.congr Γ p q hp hq hch P hne
    have hbig : ∀ o ∈ Evasive.orbitals Γ, m ≤ o.card := fun o ho =>
      h.trans (Nat.sInf_le ⟨o, ho, rfl⟩)
    rw [chiFix_zero hbig P hP] at hc
    have := Int.emod_emod_of_dvd 1 (dvd_refl (q : ℤ))
    have h1 : ((q : ℤ)) ∣ 1 := by
      have := hc.symm.dvd; simpa using this
    have := Int.eq_one_of_dvd_one (by positivity) h1
    have : q = 1 := by exact_mod_cast this
    exact hq.one_lt.ne' this
  · refine Evasive.evasive_of_good_type Ev H Γ hp hq hch O hOinj hOorb σ hσ ?_ ?_ hgood P hP
    · intro o ho hne
      apply hout o ho
      intro hsub
      obtain ⟨j, rfl⟩ := hOall o ho hsub
      exact hne j rfl
    · refine hm.trans ?_
      rw [← card_pairsIn]
      apply card_le_card
      intro e he
      have hnd : ¬ e.IsDiag := by
        simp only [pairsIn, mem_image, mem_offDiag, Prod.exists] at he
        obtain ⟨a, b, ⟨-, -, hab⟩, rfl⟩ := he
        simpa using hab
      have horb : D2.orbit2 Γ e ∈ Evasive.orbitals Γ :=
        mem_image.mpr ⟨e, by simpa using hnd, rfl⟩
      obtain ⟨j, hj⟩ := hOall _ horb (orbit2_sub hinv he)
      exact mem_biUnion.mpr ⟨j, mem_univ _, hj ▸ mem_orbit2_self Γ e⟩

/-! ## Transport along a bijection -/

section transport
variable {W : Type} [Fintype W] [DecidableEq W] (e : V ≃ W)

local notation "φ" => e.permCongrHom.toMonoidHom

theorem pc_apply (g : Perm V) (w : W) : (φ g) w = e (g (e.symm w)) := rfl

theorem orbit2_map (Γ : Subgroup (Perm V)) (x : Sym2 V) :
    D2.orbit2 (Γ.map φ) (Sym2.map e x) = (D2.orbit2 Γ x).image (Sym2.map e) := by
  ext y
  simp only [D2.orbit2, mem_image, mem_filter, mem_univ, true_and, Subgroup.mem_map]
  constructor
  · rintro ⟨g, ⟨h, hh, rfl⟩, rfl⟩
    refine ⟨Sym2.map h x, ⟨h, hh, rfl⟩, ?_⟩
    rw [Sym2.map_map, Sym2.map_map]
    congr 1; funext a; simp
  · rintro ⟨_, ⟨h, hh, rfl⟩, rfl⟩
    refine ⟨φ h, ⟨h, hh, rfl⟩, ?_⟩
    rw [Sym2.map_map, Sym2.map_map]
    congr 1; funext a; simp

theorem map_inj : Function.Injective (Sym2.map e) := Sym2.map.injective e.injective

theorem orbitals_map (Γ : Subgroup (Perm V)) :
    Evasive.orbitals (Γ.map φ) = (Evasive.orbitals Γ).image (fun o => o.image (Sym2.map e)) := by
  ext o
  simp only [Evasive.orbitals, mem_image, mem_filter, mem_univ, true_and]
  constructor
  · rintro ⟨y, hy, rfl⟩
    refine ⟨D2.orbit2 Γ (Sym2.map e.symm y), ⟨Sym2.map e.symm y, ?_, rfl⟩, ?_⟩
    · intro hd; apply hy
      have : y = Sym2.map e (Sym2.map e.symm y) := by rw [Sym2.map_map]; simp
      rw [this]; exact (Sym2.isDiag_map e.injective).mpr hd
    · rw [← orbit2_map]; congr 1; rw [Sym2.map_map]; simp
  · rintro ⟨_, ⟨x, hx, rfl⟩, rfl⟩
    exact ⟨Sym2.map e x, fun hd => hx ((Sym2.isDiag_map e.injective).mp hd), orbit2_map e Γ x⟩

theorem pairsIn_map (R : Finset V) :
    pairsIn (R.map e.toEmbedding) = (pairsIn R).image (Sym2.map e) := by
  ext y
  simp only [pairsIn, mem_image, mem_offDiag, mem_map_equiv, Prod.exists]
  constructor
  · rintro ⟨a, b, ⟨ha, hb, hab⟩, rfl⟩
    refine ⟨s(e.symm a, e.symm b), ⟨e.symm a, e.symm b, ⟨ha, hb, fun h => hab ?_⟩, rfl⟩, ?_⟩
    · simpa using congrArg e h
    simp
  · rintro ⟨_, ⟨a, b, ⟨ha, hb, hab⟩, rfl⟩, rfl⟩
    exact ⟨e a, e b, ⟨by simpa using ha, by simpa using hb, fun h => hab (e.injective h)⟩, by simp⟩

theorem cycAt_transport {Γ : Subgroup (Perm V)} {m : ℕ} (h : CycAt Γ m) : CycAt (Γ.map φ) m := by
  obtain ⟨p, q, k, hk, R, O, σ, hp, hq, ⟨C⟩, hR, hinv, htr, hOinj, hOorb, hOsub, hOall, hn1, hn2,
    hσ, hgood, hm, hout⟩ := h
  have him : ∀ {s t : Finset (Sym2 V)}, s.image (Sym2.map e) ⊆ t.image (Sym2.map e) ↔ s ⊆ t :=
    fun {s t} => image_subset_image_iff (map_inj e)
  refine ⟨p, q, k, hk, R.map e.toEmbedding, fun j => (O j).image (Sym2.map e), φ σ, hp, hq,
    ⟨C.map ((e.permCongrHom.toMonoidHom).subgroupMap Γ) (MonoidHom.subgroupMap_surjective _ _)⟩, by rwa [card_map], ?_, ?_,
    ?_, ?_, ?_, ?_, ?_, ?_, ?_, hgood, by rwa [card_map], ?_⟩
  · rintro _ ⟨g, hg, rfl⟩ x hx
    rw [mem_map_equiv] at hx ⊢
    simpa [pc_apply] using hinv g hg _ hx
  · intro x hx y hy
    rw [mem_map_equiv] at hx hy
    obtain ⟨g, hg, hgxy⟩ := htr _ hx _ hy
    exact ⟨φ g, ⟨g, hg, rfl⟩, by simp [hgxy]⟩
  · intro j j' hjj
    exact hOinj (image_injective (map_inj e) hjj)
  · intro j; rw [orbitals_map]; exact mem_image_of_mem _ (hOorb j)
  · intro j; rw [pairsIn_map]; exact him.mpr (hOsub j)
  · intro o ho hsub
    rw [orbitals_map] at ho
    obtain ⟨o', ho', rfl⟩ := mem_image.mp ho
    rw [pairsIn_map, him] at hsub
    obtain ⟨j, rfl⟩ := hOall o' ho' hsub
    exact ⟨j, rfl⟩
  · rintro _ ⟨g, hg, rfl⟩
    exact ⟨σ * g * σ⁻¹, hn1 g hg, by simp [map_mul, map_inv]⟩
  · rintro _ ⟨g, hg, rfl⟩
    exact ⟨σ⁻¹ * g * σ, hn2 g hg, by simp [map_mul, map_inv]⟩
  · intro j
    dsimp only
    rw [← hσ j, image_image, image_image]
    congr 1; funext x
    rw [Function.comp_apply, Function.comp_apply, Sym2.map_map, Sym2.map_map]
    congr 1; funext a; simp
  · intro o ho hsub
    rw [orbitals_map] at ho
    obtain ⟨o', ho', rfl⟩ := mem_image.mp ho
    rw [pairsIn_map, him] at hsub
    rw [card_image_of_injective _ (map_inj e)]
    exact hout o' ho' hsub

theorem minOrb_transport (Γ : Subgroup (Perm V)) : minOrb (Γ.map φ) = minOrb Γ := by
  unfold minOrb
  rw [orbitals_map]
  congr 1
  ext m
  simp only [Set.mem_image, mem_coe, mem_image]
  constructor
  · rintro ⟨_, ⟨o, ho, rfl⟩, rfl⟩
    exact ⟨o, ho, (card_image_of_injective _ (map_inj e)).symm⟩
  · rintro ⟨o, ho, rfl⟩
    exact ⟨_, ⟨o, ho, rfl⟩, card_image_of_injective _ (map_inj e)⟩

theorem oliver_transport {Γ : Subgroup (Perm V)} (hΓ : OliverG Γ) : OliverG (Γ.map φ) := by
  obtain ⟨p, q, hp, hq, ⟨C⟩⟩ := hΓ
  exact ⟨p, q, hp, hq, ⟨C.map ((e.permCongrHom.toMonoidHom).subgroupMap Γ) (MonoidHom.subgroupMap_surjective _ _)⟩⟩

theorem cycVal_transport {Γ : Subgroup (Perm V)} {m : ℕ} (h : CycVal Γ m) : CycVal (Γ.map φ) m := by
  rcases h with h | h
  · exact Or.inl (by rwa [minOrb_transport])
  · exact Or.inr (cycAt_transport e h)

end transport

/-- A group on any n-point type bounds μ\*_cyc(n) below. -/
theorem le_muCyc (Γ : Subgroup (Perm V)) (hΓ : OliverG Γ) {m : ℕ} (h : CycVal Γ m) :
    m ≤ muCyc (Fintype.card V) := by
  let e : V ≃ Fin (Fintype.card V) := Fintype.equivFin V
  exact le_csSup (bddCyc _) ⟨_, oliver_transport e hΓ, cycVal_transport e h⟩

/-- **The Proposition for μ\*_cyc**: under the KSS–Oliver input, on any n-point set, every graph
property with e_max < μ\*_cyc(n) is evasive. -/
theorem evasive_below_muCyc (Ev : Evasive.DownProp V → Prop) (H : Evasive.HypKSSOliver Ev)
    (P : Evasive.DownProp V) (hP : Evasive.EmaxLt P (muCyc (Fintype.card V))) : Ev P := by
  set n := Fintype.card V
  set S := {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ CycVal Γ m}
  by_cases hS : S.Nonempty
  · obtain ⟨Γ, hΓ, hm⟩ := Nat.sSup_mem hS (bddCyc n)
    let e : Fin n ≃ V := (Fintype.equivFin V).symm
    exact evasive_of_cycVal Ev H _ (oliver_transport e hΓ) (cycVal_transport e hm) P hP
  · rw [Set.not_nonempty_iff_eq_empty] at hS
    have h0 : muCyc n = 0 := by
      show sSup S = 0
      rw [hS, sSup_empty]; rfl
    rw [h0] at hP
    exact absurd (hP ∅ P.empty) (by simp)

end CycDef
