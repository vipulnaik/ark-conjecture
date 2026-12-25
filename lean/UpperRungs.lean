/-
# `UpperRungs.lean` — the rungs above μ\*_{N\*}^fpf as quantities, and their lower slots
(`threshold-beyond-mu.md` §§1.3–1.4, §11)

On n points (`Fin n`):

* `muNall`, `muNstarAll`, `muIso` — the sups of m\*_N, m\*_{N\*}, m\*_iso over all Oliver groups.
* `ChiRes Γ P` — P passes Γ's χ condition (χ(Δ_P^Γ) ≡ 1 mod q for each chain of Γ); `mChiR Γ` —
  **m\*_χ(Γ)**, the least e_max of a Γ-χ-resistant property; `muChiR n` — **μ\*_χ(n)**.
* `MOCR n` — **M\*_OCR(n)**, the least e_max of a property passing every Oliver group;
  `MNE Ev n` — **M\*_NE(n)**, the least e_max of a non-evasive property.  Both are C(n,2) when no
  property qualifies, so that ARK at n reads M\*_NE(n) = C(n,2).
* The ladder (`ladder`): μ\*_N^fpf ≤ μ\*_N ≤ μ\*_{N\*} ≤ μ\*_iso ≤ μ\*_χ ≤ M\*_OCR ≤ M\*_NE ≤ C(n,2),
  together with μ\*_{N\*}^fpf ≤ μ\*_{N\*}; the last link M\*_OCR ≤ M\*_NE is given `HypKSSOliver`.
* `rung_slots` — every quantity between μ\*_N^fpf and C(n,2) inherits, per parity, ess lim inf
  ≥ δ_cyc (almost-all threshold witness), lim inf ≥ δ_cyc (all-large-n witness) and lim sup = 1.
  Instances for all six rungs (`slots_*`).  No upper bound below these is claimed, as in §11's table.
-/
import NstarRung
import IsoLevel

set_option linter.unusedSectionVars false

namespace UpperRungs
open Finset Equiv Classical Part0Mu Upper Evasive Filter EssLimits

variable {n : ℕ}

/-! ## Per-group quantities on `Fin n` -/

/-- e_max(P) ≤ B. -/
def EmaxLe {V : Type} [Fintype V] [DecidableEq V] (P : DownProp V) (B : ℕ) : Prop :=
  ∀ G, P.mem G → G.card ≤ B

/-- P passes Γ's χ condition. -/
def ChiRes {V : Type} [Fintype V] [DecidableEq V] (Γ : Subgroup (Perm V)) (P : DownProp V) : Prop :=
  ∀ p q : ℕ, p.Prime → q.Prime → Nonempty (Chain.OliverChain Γ p q) → chiFix P Γ ≡ 1 [ZMOD q]

/-- **m\*_χ(Γ)**: the least e_max of a Γ-χ-resistant property (C(n,2) if there is none). -/
noncomputable def mChiR (Γ : Subgroup (Perm (Fin n))) : ℕ :=
  sInf ({B | ∃ P : DownProp (Fin n), ChiRes Γ P ∧ EmaxLe P B} ∪ {ArkCore.pairs n})

theorem fixCx_cond (Γ : Subgroup (Perm (Fin n))) {P : DownProp (Fin n)} (h : ChiRes Γ P) :
    OliverCond Γ ((orbitals Γ).powerset.filter (fun S => S.Nonempty ∧ P.mem (S.biUnion id))) :=
  fun p q hp hq hch => h p q hp hq hch

theorem fixCx_fits (Γ : Subgroup (Perm (Fin n))) {P : DownProp (Fin n)} {B : ℕ} (h : EmaxLe P B) :
    Fits ((orbitals Γ).powerset.filter (fun S => S.Nonempty ∧ P.mem (S.biUnion id))) B :=
  fun _ hS => h _ (mem_filter.mp hS).2.2

theorem mIso_le_pairs (Γ : Subgroup (Perm (Fin n))) : IsoLevel.mIso Γ ≤ ArkCore.pairs n := by
  by_cases hn : 2 ≤ n
  · have hne := NstarRung.orbitals_nonempty Γ (by rwa [Fintype.card_fin])
    have hiso : IsoLevel.IsoCx Γ ((orbitals Γ).powerset.filter (fun S => S.Nonempty)) := by
      refine ⟨⟨?_, ?_, ?_, ?_⟩, ?_⟩
      · intro S hS; exact mem_powerset.mp (mem_filter.mp hS).1
      · intro S hS; exact (mem_filter.mp hS).2
      · intro S hS U hU hUne
        simp only [mem_filter, mem_powerset] at hS ⊢
        exact ⟨hU.trans hS.1, hUne⟩
      · intro σ hσ S hS
        simp only [mem_filter, mem_powerset] at hS ⊢
        refine ⟨fun o ho => ?_, hS.2.image _⟩
        obtain ⟨o', ho', rfl⟩ := mem_image.mp ho
        exact hσ o' (hS.1 ho')
      · intro o _ o' ho' _ _
        simp [ho']
    have h1 : IsoLevel.mIso Γ ≤ ((orbitals Γ).biUnion id).card :=
      Nat.sInf_le ⟨_, hiso, fun p q _ _ _ => by rw [chi_simplex hne],
        fun S hS => card_le_card (biUnion_subset_biUnion_of_subset_left _
          (mem_powerset.mp (mem_filter.mp hS).1))⟩
    refine h1.trans ?_
    have h2 := mNstar_le_total Γ (subset_refl _) hne (fun σ hσ o ho => hσ o ho)
    -- the total of all orbitals is at most C(n,2)
    have : (orbitals Γ).biUnion id ⊆
        (univ : Finset (Sym2 (Fin n))).filter (fun e => ¬ e.IsDiag) := by
      intro e he
      obtain ⟨o, ho, he⟩ := mem_biUnion.mp he
      obtain ⟨x, hx, rfl⟩ := mem_image.mp ho
      simp only [mem_filter, mem_univ, true_and] at hx ⊢
      simp only [D2.orbit2, mem_image, mem_filter, mem_univ, true_and, id] at he
      obtain ⟨g, -, rfl⟩ := he
      rwa [Sym2.isDiag_map g.injective]
    refine (card_le_card this).trans (le_of_eq ?_)
    have hset : (univ : Finset (Sym2 (Fin n))).filter (fun e => ¬ e.IsDiag) =
        (univ : Finset (Fin n)).offDiag.image Sym2.mk.uncurry := by
      ext e
      induction e using Sym2.ind with
      | mk a b =>
        simp only [mem_filter, mem_univ, true_and, Sym2.mk_isDiag_iff, mem_image, mem_offDiag,
          Prod.exists, Function.uncurry_apply_pair, Sym2.eq_iff]
        constructor
        · intro hab; exact ⟨a, b, hab, Or.inl ⟨rfl, rfl⟩⟩
        · rintro ⟨a', b', hab', (⟨rfl, rfl⟩ | ⟨rfl, rfl⟩)⟩
          · exact hab'
          · exact fun h => hab' h.symm
    rw [hset, Sym2.card_image_offDiag, card_univ, Fintype.card_fin, Ark.pairs_eq_choose]
  · have horb := NstarRung.small_orbitals (by omega) Γ
    have : IsoLevel.mIso Γ = 0 := by
      unfold IsoLevel.mIso
      rw [Nat.sInf_eq_zero]
      by_cases hs : {B | ∃ K, IsoLevel.IsoCx Γ K ∧ OliverCond Γ K ∧ Fits K B} = ∅
      · exact Or.inr hs
      · left
        obtain ⟨B, K, hK, hc, hf⟩ := Set.ne_empty_iff_nonempty.mp hs
        refine ⟨K, hK, hc, fun S hS => ?_⟩
        exfalso
        obtain ⟨o, ho⟩ := hK.ne S hS
        have := hK.sub S hS ho
        rw [horb] at this
        exact absurd this (Finset.notMem_empty _)
    omega

/-- **m\*_iso ≤ m\*_χ**. -/
theorem mIso_le_mChiR (Γ : Subgroup (Perm (Fin n))) : IsoLevel.mIso Γ ≤ mChiR Γ := by
  apply le_csInf ⟨_, Or.inr rfl⟩
  rintro b (⟨P, hP, hB⟩ | hb)
  · exact Nat.sInf_le ⟨_, IsoLevel.fix_iso Γ P, fixCx_cond Γ hP, fixCx_fits Γ hB⟩
  · rw [Set.mem_singleton_iff.mp hb]; exact mIso_le_pairs Γ

theorem mNstar_le_mIso' (Γ : Subgroup (Perm (Fin n))) : mNstar Γ ≤ IsoLevel.mIso Γ := by
  by_cases hn : 2 ≤ n
  · have hne := NstarRung.orbitals_nonempty Γ (by rwa [Fintype.card_fin])
    apply IsoLevel.mNstar_le_mIso
    refine ⟨_, (orbitals Γ).powerset.filter (fun S => S.Nonempty), ⟨⟨?_, ?_, ?_, ?_⟩, ?_⟩,
      fun p q _ _ _ => by rw [chi_simplex hne], fun S hS => card_le_card
        (biUnion_subset_biUnion_of_subset_left _ (mem_powerset.mp (mem_filter.mp hS).1))⟩
    · intro S hS; exact mem_powerset.mp (mem_filter.mp hS).1
    · intro S hS; exact (mem_filter.mp hS).2
    · intro S hS U hU hUne
      simp only [mem_filter, mem_powerset] at hS ⊢
      exact ⟨hU.trans hS.1, hUne⟩
    · intro σ hσ S hS
      simp only [mem_filter, mem_powerset] at hS ⊢
      refine ⟨fun o ho => ?_, hS.2.image _⟩
      obtain ⟨o', ho', rfl⟩ := mem_image.mp ho
      exact hσ o' (hS.1 ho')
    · intro o _ o' ho' _ _
      simp [ho']
  · have horb := NstarRung.small_orbitals (by omega) Γ
    have : mNstar Γ = 0 := by
      have := NstarRung.mNstar_le_pairs Γ
      have h0 : ArkCore.pairs n = 0 := by interval_cases n <;> decide
      omega
    omega

theorem mChiR_le_pairs (Γ : Subgroup (Perm (Fin n))) : mChiR Γ ≤ ArkCore.pairs n :=
  Nat.sInf_le (Or.inr rfl)

/-! ## The per-n rungs -/

noncomputable def muNall (n : ℕ) : ℕ :=
  sSup {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ mN Γ = m}
noncomputable def muNstarAll (n : ℕ) : ℕ :=
  sSup {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ mNstar Γ = m}
noncomputable def muIso (n : ℕ) : ℕ :=
  sSup {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ IsoLevel.mIso Γ = m}
/-- **μ\*_χ(n)**. -/
noncomputable def muChiR (n : ℕ) : ℕ :=
  sSup {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ mChiR Γ = m}
/-- **M\*_OCR(n)**. -/
noncomputable def MOCR (n : ℕ) : ℕ :=
  sInf ({B | ∃ P : DownProp (Fin n), (∀ Γ : Subgroup (Perm (Fin n)), OliverG Γ → ChiRes Γ P) ∧
    EmaxLe P B} ∪ {ArkCore.pairs n})
/-- **M\*_NE(n)**, for an evasiveness predicate Ev. -/
noncomputable def MNE (Ev : DownProp (Fin n) → Prop) : ℕ :=
  sInf ({B | ∃ P : DownProp (Fin n), ¬ Ev P ∧ EmaxLe P B} ∪ {ArkCore.pairs n})

theorem bdd_of {f : Subgroup (Perm (Fin n)) → ℕ} (hf : ∀ Γ, f Γ ≤ ArkCore.pairs n) (Q : Subgroup (Perm (Fin n)) → Prop) :
    BddAbove {m | ∃ Γ, Q Γ ∧ f Γ = m} :=
  ⟨ArkCore.pairs n, by rintro m ⟨Γ, -, rfl⟩; exact hf Γ⟩

theorem mN_le_pairs' (Γ : Subgroup (Perm (Fin n))) : mN Γ ≤ ArkCore.pairs n :=
  (NstarRung.mN_le_mNstar_fin Γ).trans (NstarRung.mNstar_le_pairs Γ)

/-- **The ladder** above μ\*_N^fpf. -/
theorem ladder (n : ℕ) :
    NstarRung.muNfpf n ≤ muNall n ∧ NstarRung.muNstarfpf n ≤ muNstarAll n ∧
    muNall n ≤ muNstarAll n ∧ muNstarAll n ≤ muIso n ∧ muIso n ≤ muChiR n ∧ muChiR n ≤ MOCR n ∧
    MOCR n ≤ ArkCore.pairs n := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, Nat.sInf_le (Or.inr rfl)⟩
  · apply csSup_le'
    rintro m ⟨Γ, hΓ, -, rfl⟩
    exact le_csSup (bdd_of mN_le_pairs' _) ⟨Γ, hΓ, rfl⟩
  · apply csSup_le'
    rintro m ⟨Γ, hΓ, -, rfl⟩
    exact le_csSup (bdd_of NstarRung.mNstar_le_pairs _) ⟨Γ, hΓ, rfl⟩
  · apply csSup_le'
    rintro m ⟨Γ, hΓ, rfl⟩
    exact (NstarRung.mN_le_mNstar_fin Γ).trans
      (le_csSup (bdd_of NstarRung.mNstar_le_pairs _) ⟨Γ, hΓ, rfl⟩)
  · apply csSup_le'
    rintro m ⟨Γ, hΓ, rfl⟩
    exact (mNstar_le_mIso' Γ).trans (le_csSup (bdd_of mIso_le_pairs _) ⟨Γ, hΓ, rfl⟩)
  · apply csSup_le'
    rintro m ⟨Γ, hΓ, rfl⟩
    exact (mIso_le_mChiR Γ).trans (le_csSup (bdd_of mChiR_le_pairs _) ⟨Γ, hΓ, rfl⟩)
  · apply csSup_le'
    rintro m ⟨Γ, hΓ, rfl⟩
    apply le_csInf ⟨_, Or.inr rfl⟩
    rintro b (⟨P, hP, hB⟩ | hb)
    · exact Nat.sInf_le (Or.inl ⟨P, hP Γ hΓ, hB⟩)
    · rw [Set.mem_singleton_iff.mp hb]; exact mChiR_le_pairs Γ

/-- **M\*_OCR ≤ M\*_NE ≤ C(n,2)**, given the KSS–Oliver input. -/
theorem MOCR_le_MNE (Ev : DownProp (Fin n) → Prop) (H : HypKSSOliver Ev) :
    MOCR n ≤ MNE Ev ∧ MNE Ev ≤ ArkCore.pairs n := by
  refine ⟨?_, Nat.sInf_le (Or.inr rfl)⟩
  apply le_csInf ⟨_, Or.inr rfl⟩
  rintro b (⟨P, hP, hB⟩ | hb)
  · refine Nat.sInf_le (Or.inl ⟨P, fun Γ _ p q hp hq hch => H.congr Γ p q hp hq hch P hP, hB⟩)
  · rw [Set.mem_singleton_iff.mp hb]; exact Nat.sInf_le (Or.inr rfl)

/-! ## Limits -/

/-- A quantity g between μ\*_N^fpf and C(n,2), as a density. -/
noncomputable def dens (g : ℕ → ℕ) (n : ℕ) : ℝ := (g n : ℝ) / (ArkCore.pairs n : ℝ)

/-- **The lower slots and lim sup**, for any g with μ\*_N^fpf ≤ g ≤ C(n,2): per parity, ess lim inf
≥ δ_cyc and lim inf ≥ δ_cyc under the threshold witness (in the two quantifiers), lim sup = 1. -/
def Slots (g : ℕ → ℕ) (e : ℕ) : Prop :=
    ((∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (Threshold.WT ε) BCG.almostAll) →
      EssLiminfGe (MuCyc.Par e) (dens g) (MuCyc.capPar e)) ∧
    ((∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (Threshold.WT ε) atTop) →
      LiminfGe (MuCyc.Par e) (dens g) (MuCyc.capPar e)) ∧
    LimsupForms.LimsupGe (MuCyc.Par e) (dens g) 1 ∧ LimsupForms.LimsupLe (MuCyc.Par e) (dens g) 1

theorem rung_slots (g : ℕ → ℕ) (hlo : ∀ n, NstarRung.muNfpf n ≤ g n)
    (hhi : ∀ n, g n ≤ ArkCore.pairs n) (e : ℕ) (he : e < 2) : Slots g e := by
  have hmono : ∀ n, NstarRung.deltaN n ≤ dens g n := fun n => by
    unfold NstarRung.deltaN dens
    apply div_le_div_of_nonneg_right _ (by positivity)
    exact_mod_cast hlo n
  have hle1 : ∀ n, dens g n ≤ 1 := fun n => by
    unfold dens
    rcases Nat.eq_zero_or_pos (ArkCore.pairs n) with h | h
    · simp [h]
    · rw [div_le_one (by exact_mod_cast h)]; exact_mod_cast hhi n
  refine ⟨fun H => NstarRung.essLiminfGe_mono (fun n _ => hmono n) (NstarRung.ess_liminf_ge H e).1,
    fun H => NstarRung.liminfGe_mono (fun n _ => hmono n) (NstarRung.liminf_ge H e).1,
    MuCyc.limsupGe_mono hmono (NstarRung.limsup_eq_one e he).1.1,
    fun c' hc' => Eventually.of_forall fun n _ => (hle1 n).trans hc'.le⟩

theorem slots_N (e : ℕ) (he : e < 2) : Slots muNall e := rung_slots muNall (fun n => (ladder n).1)
  (fun n => (ladder n).2.2.1.trans ((ladder n).2.2.2.1.trans ((ladder n).2.2.2.2.1.trans
    ((ladder n).2.2.2.2.2.1.trans (ladder n).2.2.2.2.2.2)))) e he

theorem slots_Nstar (e : ℕ) (he : e < 2) : Slots muNstarAll e := rung_slots muNstarAll
  (fun n => (ladder n).1.trans (ladder n).2.2.1)
  (fun n => (ladder n).2.2.2.1.trans ((ladder n).2.2.2.2.1.trans
    ((ladder n).2.2.2.2.2.1.trans (ladder n).2.2.2.2.2.2))) e he

theorem slots_iso (e : ℕ) (he : e < 2) : Slots muIso e := rung_slots muIso
  (fun n => (ladder n).1.trans ((ladder n).2.2.1.trans (ladder n).2.2.2.1))
  (fun n => (ladder n).2.2.2.2.1.trans ((ladder n).2.2.2.2.2.1.trans (ladder n).2.2.2.2.2.2)) e he

theorem slots_chi (e : ℕ) (he : e < 2) : Slots muChiR e := rung_slots muChiR
  (fun n => (ladder n).1.trans ((ladder n).2.2.1.trans ((ladder n).2.2.2.1.trans (ladder n).2.2.2.2.1)))
  (fun n => (ladder n).2.2.2.2.2.1.trans (ladder n).2.2.2.2.2.2) e he

theorem slots_OCR (e : ℕ) (he : e < 2) : Slots MOCR e := rung_slots MOCR
  (fun n => (ladder n).1.trans ((ladder n).2.2.1.trans ((ladder n).2.2.2.1.trans
    ((ladder n).2.2.2.2.1.trans (ladder n).2.2.2.2.2.1))))
  (fun n => (ladder n).2.2.2.2.2.2) e he

/-- M\*_NE's slots, given the KSS–Oliver input at every n. -/
theorem slots_NE (Ev : ∀ n, DownProp (Fin n) → Prop) (H : ∀ n, HypKSSOliver (Ev n)) (e : ℕ)
    (he : e < 2) : Slots (fun n => MNE (Ev n)) e := rung_slots (fun n => MNE (Ev n))
  (fun n => ((ladder n).1.trans ((ladder n).2.2.1.trans ((ladder n).2.2.2.1.trans
    ((ladder n).2.2.2.2.1.trans (ladder n).2.2.2.2.2.1)))).trans (MOCR_le_MNE (Ev n) (H n)).1)
  (fun n => (MOCR_le_MNE (Ev n) (H n)).2) e he

end UpperRungs
