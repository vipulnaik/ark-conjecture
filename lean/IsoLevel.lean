import Upper

set_option linter.unusedSectionVars false

/-!
# `threshold-beyond-mu.md` §6.3a: level 1⁺, isomorphism of single orbitals

* `IsoCx Γ K` — an N\*-invariant complex on Γ's orbitals whose vertex set is closed under
  isomorphism of single orbitals (σ(o) = o′ for some permutation σ); `mIso Γ` — **m\*_iso(Γ)**.
* `fix_iso`, `evasive_below_mIso` — the fixed complex of a property is such a complex, so level 1⁺
  is sound under the KSS–Oliver input; `mNstar_le_mIso` — m\*_{N\*} ≤ m\*_iso.
* `mIso_le_cone` — **the cone bound**: for an isomorphism-closed, N\*-invariant set I of orbitals,
  all of size ≤ s, and a nonempty N\*-invariant T ⊆ I, m\*_iso(Γ) ≤ total(T) + s. The complex is
  the union of the simplices on T ∪ {O}, O ∈ I ∖ T, with the simplex on T: a union of cones over
  a simplex, χ = 1.
-/

namespace IsoLevel
open Finset Equiv Classical Evasive Upper

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- Isomorphism of single orbitals (as edge sets). -/
def IsoRel (o o' : Finset (Sym2 V)) : Prop := ∃ σ : Perm V, img σ o = o'

/-- A level-1⁺ complex. -/
structure IsoCx (Γ : Subgroup (Perm V)) (K : Finset (Finset (Finset (Sym2 V)))) : Prop
    extends NstarCx Γ K where
  iso : ∀ o ∈ orbitals Γ, ∀ o' ∈ orbitals Γ, IsoRel o o' → {o} ∈ K → {o'} ∈ K

/-- **m\*_iso(Γ)**. -/
noncomputable def mIso (Γ : Subgroup (Perm V)) : ℕ :=
  sInf {B | ∃ K, IsoCx Γ K ∧ OliverCond Γ K ∧ Fits K B}

theorem fix_iso (Γ : Subgroup (Perm V)) (P : DownProp V) :
    IsoCx Γ ((orbitals Γ).powerset.filter (fun S => S.Nonempty ∧ P.mem (S.biUnion id))) := by
  refine ⟨fix_NCx Γ P, ?_⟩
  rintro o ho o' ho' ⟨σ, rfl⟩ h
  simp only [mem_filter, mem_powerset, singleton_subset_iff, singleton_biUnion, id] at h ⊢
  exact ⟨ho', singleton_nonempty _, P.inv σ _ h.2.2⟩

/-- **Level 1⁺ is sound.** -/
theorem evasive_below_mIso (Ev : DownProp V → Prop) (H : HypKSSOliver Ev) (Γ : Subgroup (Perm V))
    (P : DownProp V) (hP : EmaxLt P (mIso Γ)) : Ev P := by
  by_contra hne
  set K := (orbitals Γ).powerset.filter (fun S => S.Nonempty ∧ P.mem (S.biUnion id))
  obtain ⟨B, hB, hfit⟩ : ∃ B, B < mIso Γ ∧ Fits K B := by
    refine ⟨mIso Γ - 1, ?_, ?_⟩
    · have : 0 < mIso Γ := by
        have := hP ∅ P.empty; simp at this; omega
      omega
    · intro S hS
      have := hP _ (mem_filter.mp hS).2.2
      omega
  have hcond : OliverCond Γ K := fun p' q' hp' hq' hch' => H.congr Γ p' q' hp' hq' hch' P hne
  have : mIso Γ ≤ B := Nat.sInf_le ⟨K, fix_iso Γ P, hcond, hfit⟩
  omega

/-- **m\*_{N\*} ≤ m\*_iso** (when the level-1⁺ problem has a solution). -/
theorem mNstar_le_mIso (Γ : Subgroup (Perm V))
    (hne : {B | ∃ K, IsoCx Γ K ∧ OliverCond Γ K ∧ Fits K B}.Nonempty) : mNstar Γ ≤ mIso Γ := by
  obtain ⟨K, hK, hc, hf⟩ := Nat.sInf_mem hne
  exact Nat.sInf_le ⟨K, hK.toNstarCx, hc, hf⟩

/-! ## The cone bound -/

/-- The cone complex: the simplex on T, and the simplices on T ∪ {O} for O ∈ I ∖ T. -/
noncomputable def coneA (T : Finset (Finset (Sym2 V))) : Finset (Finset (Finset (Sym2 V))) :=
  T.powerset.filter (fun S => S.Nonempty)
noncomputable def coneB (T I : Finset (Finset (Sym2 V))) : Finset (Finset (Finset (Sym2 V))) :=
  (I \ T).biUnion (fun O => T.powerset.image (insert O))

theorem mem_coneB {T I : Finset (Finset (Sym2 V))} {S : Finset (Finset (Sym2 V))} :
    S ∈ coneB T I ↔ ∃ O ∈ I, O ∉ T ∧ ∃ U ⊆ T, insert O U = S := by
  simp [coneB, and_assoc]

theorem cone_disj (T I : Finset (Finset (Sym2 V))) : Disjoint (coneA T) (coneB T I) := by
  rw [disjoint_left]
  intro S hA hB
  obtain ⟨O, -, hO, U, -, rfl⟩ := mem_coneB.mp hB
  exact hO ((mem_powerset.mp (mem_filter.mp hA).1) (mem_insert_self O U))

theorem chi_coneB {T I : Finset (Finset (Sym2 V))} (hT : T.Nonempty) : chiK (coneB T I) = 0 := by
  unfold chiK coneB
  rw [sum_biUnion]
  · apply sum_eq_zero
    intro O hO
    have hOT : O ∉ T := (mem_sdiff.mp hO).2
    rw [sum_image]
    · have : ∀ U ∈ T.powerset, (-1 : ℤ) ^ ((insert O U).card + 1) = (-1) ^ U.card := by
        intro U hU
        have hOU : O ∉ U := fun h => hOT (mem_powerset.mp hU h)
        rw [card_insert_of_notMem hOU]; ring
      rw [sum_congr rfl this]
      exact sum_powerset_neg_one_pow_card_of_nonempty hT
    · intro U hU W hW h
      have hOU : O ∉ U := fun h' => hOT (mem_powerset.mp hU h')
      have hOW : O ∉ W := fun h' => hOT (mem_powerset.mp hW h')
      rw [← erase_insert hOU, ← erase_insert hOW]; exact congrArg (·.erase O) h
  · intro O hO O' hO' hne
    simp only [Function.onFun]
    rw [disjoint_left]
    intro S h1 h2
    obtain ⟨U, hU, rfl⟩ := mem_image.mp h1
    obtain ⟨W, hW, hWe⟩ := mem_image.mp h2
    have : O ∈ insert O' W := hWe ▸ mem_insert_self O U
    rcases mem_insert.mp this with h | h
    · exact hne h
    · exact (mem_sdiff.mp hO).2 (mem_powerset.mp hW h)

/-- **The cone bound.** -/
theorem mIso_le_cone (Γ : Subgroup (Perm V)) {T I : Finset (Finset (Sym2 V))} {s : ℕ}
    (hTI : T ⊆ I) (hI : I ⊆ orbitals Γ) (hT : T.Nonempty) (hinvT : NInv Γ T) (hinvI : NInv Γ I)
    (hclosed : ∀ o ∈ I, ∀ o' ∈ orbitals Γ, IsoRel o o' → o' ∈ I)
    (hs : ∀ O ∈ I, O.card ≤ s) :
    mIso Γ ≤ (T.biUnion id).card + s := by
  have hinvT' : ∀ σ ∈ Nstar Γ, ∀ o, img σ o ∈ T → o ∈ T := by
    intro σ hσ o ho
    have := hinvT σ⁻¹ (Nstar_inv hσ) _ ho
    rwa [← img_mul, inv_mul_cancel, img_one] at this
  apply Nat.sInf_le
  refine ⟨coneA T ∪ coneB T I, ⟨⟨?_, ?_, ?_, ?_⟩, ?_⟩, ?_, ?_⟩
  · -- faces are sets of orbitals
    intro S hS
    rcases mem_union.mp hS with h | h
    · exact (mem_powerset.mp (mem_filter.mp h).1).trans (hTI.trans hI)
    · obtain ⟨O, hO, -, U, hU, rfl⟩ := mem_coneB.mp h
      exact insert_subset (hI hO) (hU.trans (hTI.trans hI))
  · intro S hS
    rcases mem_union.mp hS with h | h
    · exact (mem_filter.mp h).2
    · obtain ⟨O, -, -, U, -, rfl⟩ := mem_coneB.mp h; exact insert_nonempty _ _
  · -- down-closed
    intro S hS W hW hWne
    rcases mem_union.mp hS with h | h
    · exact mem_union_left _ (mem_filter.mpr ⟨mem_powerset.mpr
        (hW.trans (mem_powerset.mp (mem_filter.mp h).1)), hWne⟩)
    · obtain ⟨O, hO, hOT, U, hU, rfl⟩ := mem_coneB.mp h
      by_cases hOW : O ∈ W
      · refine mem_union_right _ (mem_coneB.mpr ⟨O, hO, hOT, W.erase O, ?_, insert_erase hOW⟩)
        intro x hx
        have hx' := hW (mem_of_mem_erase hx)
        rcases mem_insert.mp hx' with rfl | hxU
        · exact absurd rfl (ne_of_mem_erase hx)
        · exact hU hxU
      · refine mem_union_left _ (mem_filter.mpr ⟨mem_powerset.mpr ?_, hWne⟩)
        intro x hx
        rcases mem_insert.mp (hW hx) with rfl | hxU
        · exact absurd hx hOW
        · exact hU hxU
  · -- N*-invariant
    intro σ hσ S hS
    rcases mem_union.mp hS with h | h
    · refine mem_union_left _ (mem_filter.mpr ⟨mem_powerset.mpr ?_, ?_⟩)
      · intro x hx
        obtain ⟨y, hy, rfl⟩ := mem_image.mp hx
        exact hinvT σ hσ y (mem_powerset.mp (mem_filter.mp h).1 hy)
      · exact (mem_filter.mp h).2.image _
    · obtain ⟨O, hO, hOT, U, hU, rfl⟩ := mem_coneB.mp h
      refine mem_union_right _ (mem_coneB.mpr ⟨img σ O, hinvI σ hσ O hO,
        fun h' => hOT (hinvT' σ hσ O h'), U.image (img σ), ?_, by rw [image_insert]⟩)
      intro x hx
      obtain ⟨y, hy, rfl⟩ := mem_image.mp hx
      exact hinvT σ hσ y (hU hy)
  · -- iso-closed on vertices: {o} is a face iff o ∈ I
    have hsing : ∀ o, {o} ∈ coneA T ∪ coneB T I → o ∈ I := by
      intro o h
      rcases mem_union.mp h with h | h
      · exact hTI ((mem_powerset.mp (mem_filter.mp h).1) (mem_singleton_self o))
      · obtain ⟨O, hO, -, U, -, hU⟩ := mem_coneB.mp h
        have : O ∈ ({o} : Finset _) := hU ▸ mem_insert_self O U
        rw [mem_singleton] at this; rwa [← this]
    have hsing' : ∀ o ∈ I, {o} ∈ coneA T ∪ coneB T I := by
      intro o ho
      by_cases hoT : o ∈ T
      · exact mem_union_left _ (mem_filter.mpr ⟨by simpa using hoT, singleton_nonempty o⟩)
      · exact mem_union_right _ (mem_coneB.mpr ⟨o, ho, hoT, ∅, empty_subset _, by simp⟩)
    intro o ho o' ho' hiso h
    exact hsing' o' (hclosed o (hsing o h) o' ho' hiso)
  · -- χ = 1
    intro p q _ _ _
    unfold chiK
    rw [sum_union (cone_disj T I)]
    have hA : chiK (coneA T) = 1 := chi_simplex hT
    have hB : chiK (coneB T I) = 0 := chi_coneB hT
    unfold chiK at hA hB
    rw [hA, hB, add_zero]
  · -- face totals
    intro S hS
    rcases mem_union.mp hS with h | h
    · exact (card_le_card (biUnion_subset_biUnion_of_subset_left _
        (mem_powerset.mp (mem_filter.mp h).1))).trans (Nat.le_add_right _ _)
    · obtain ⟨O, hO, -, U, hU, rfl⟩ := mem_coneB.mp h
      rw [biUnion_insert]
      calc _ ≤ (id O).card + (U.biUnion id).card := card_union_le _ _
        _ ≤ s + (T.biUnion id).card :=
          Nat.add_le_add (hs O hO) (card_le_card (biUnion_subset_biUnion_of_subset_left _ hU))
        _ = _ := Nat.add_comm _ _

end IsoLevel
