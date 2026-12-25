/-
# `NstarRung.lean` — μ\*_N^fpf and μ\*_{N\*}^fpf as quantities, and their limits
(`threshold-beyond-mu.md` §1.4–§1.5, §6.3, §11)

* `mN_ge_cycVal` — **a good foreign type raises the normaliser level**: for an Oliver Γ,
  `CycVal Γ m` gives m ≤ m\*_N(Γ).  This is where §1.5's normaliser clause is used: a
  normaliser-invariant complex whose faces all fit below m lives on the O_j and is invariant under
  the cycling σ, so it is a C_k-invariant complex, and goodness forbids χ ≡ 1.
* `mN_le_mNstar'` — m\*_N(Γ) ≤ m\*_{N\*}(Γ) whenever Γ has an orbital.
* `muNfpf n`, `muNstarfpf n` — the sups over fixed-point-free Oliver groups on `Fin n`.
* `muCyc_le_muNfpf` — **μ\*_cyc(n) ≤ μ\*_N^fpf(n) ≤ μ\*_{N\*}^fpf(n)** for n ≥ 3 (§1.5's claim).
  A maximiser with a fixed point is worth ≤ n − 1, and the vertex-transitive group of
  `VertexTransitive` already gives μ\*_N^fpf(n) ≥ n(q(n) − 1)/2 ≥ n − 1.
* Limits, per parity: the three rungs μ\*_cyc ≤ μ\*_N^fpf ≤ μ\*_{N\*}^fpf have ess lim inf and
  lim inf ≥ δ_cyc under the threshold witness, through μ\*_cyc (`ess_liminf_ge`, `liminf_ge`);
  ess lim sup ≤ δ_cyc given the upper side's named hypotheses, through U_typ
  (`UpperDensity.ceiling_density`; `ess_limsup_le`); so **ess lim = δ_cyc for all three**
  (`ess_lim`); and lim sup = 1, unconditionally.
-/
import MuCyc
import UpperDensity

set_option linter.unusedSectionVars false

namespace NstarRung
open Finset Equiv Classical Part0Mu Upper Filter EssLimits

variable {V : Type} [Fintype V] [DecidableEq V]

/-! ## m\*_N ≥ a good foreign type -/

/-- With Γ having an orbital, the full simplex on its orbitals meets the N\*-level problem. -/
theorem nstar_nonempty (Γ : Subgroup (Perm V)) (hne : (Evasive.orbitals Γ).Nonempty) :
    {B | ∃ K, NstarCx Γ K ∧ OliverCond Γ K ∧ Fits K B}.Nonempty := by
  refine ⟨_, (Evasive.orbitals Γ).powerset.filter (fun S => S.Nonempty), ⟨?_, ?_, ?_, ?_⟩, ?_,
    fun S hS => card_le_card (biUnion_subset_biUnion_of_subset_left _
      (mem_powerset.mp (mem_filter.mp hS).1))⟩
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
  · intro p q _ _ _
    rw [chi_simplex hne]

theorem mN_le_mNstar' (Γ : Subgroup (Perm V)) (hne : (Evasive.orbitals Γ).Nonempty) :
    mN Γ ≤ mNstar Γ := mN_le_mNstar Γ (nstar_nonempty Γ hne)

theorem norm_nonempty (Γ : Subgroup (Perm V)) (hne : (Evasive.orbitals Γ).Nonempty) :
    {B | ∃ K, NormCx Γ K ∧ OliverCond Γ K ∧ Fits K B}.Nonempty := by
  obtain ⟨B, K, hK, hc, hf⟩ := nstar_nonempty Γ hne
  exact ⟨B, K, hK.toNorm, hc, hf⟩

theorem orbitals_nonempty (Γ : Subgroup (Perm V)) (hV : 2 ≤ Fintype.card V) :
    (Evasive.orbitals Γ).Nonempty := by
  obtain ⟨a, b, hab⟩ := Fintype.exists_pair_of_one_lt_card (by omega : 1 < Fintype.card V)
  exact ⟨_, mem_image.mpr ⟨s(a, b), by simpa using hab, rfl⟩⟩

theorem chi_zero_not_one {q : ℕ} (hq : q.Prime) : ¬ ((0 : ℤ) ≡ 1 [ZMOD q]) := by
  intro h
  have h1 : ((q : ℤ)) ∣ 1 := by have := h.symm.dvd; simpa using this
  have : q = 1 := by exact_mod_cast Int.eq_one_of_dvd_one (by positivity) h1
  exact hq.one_lt.ne' this

/-- **A good foreign type raises m\*_N**: for Γ Oliver, `CycVal Γ m` gives m ≤ m\*_N(Γ). -/
theorem mN_ge_cycVal (Γ : Subgroup (Perm V)) (hΓ : OliverG Γ) {m : ℕ} (h : CycDef.CycVal Γ m) :
    m ≤ mN Γ := by
  by_cases hV : 2 ≤ Fintype.card V
  swap
  · -- fewer than two points: there is nothing to beat
    have hm : m ≤ ArkCore.pairs (Fintype.card V) := CycDef.cycVal_le Γ h
    have : ArkCore.pairs (Fintype.card V) = 0 := by
      interval_cases (Fintype.card V) <;> decide
    omega
  obtain ⟨K, hK, hc, hf⟩ := Nat.sInf_mem (norm_nonempty Γ (orbitals_nonempty Γ hV))
  replace hf : Fits K (mN Γ) := hf
  by_contra hlt
  push Not at hlt
  rcases h with h | ⟨p, q, k, hk, R, O, σ, hp, hq, hch, -, hinv, -, hOinj, hOorb, hOsub, hOall,
      hn1, hn2, hσ, hgood, hm, hout⟩
  · -- every face would contain an orbital ≥ m > B: K is empty, χ = 0
    obtain ⟨p, q, hp, hq, hch⟩ := hΓ
    have hK0 : K = ∅ := by
      rw [eq_empty_iff_forall_notMem]
      intro S hS
      obtain ⟨o, ho⟩ := hK.ne S hS
      have h1 : m ≤ o.card := h.trans (Nat.sInf_le ⟨o, hK.sub S hS ho, rfl⟩)
      have h2 : o.card ≤ (S.biUnion id).card :=
        card_le_card (fun e he => mem_biUnion.mpr ⟨o, ho, he⟩)
      have := hf S hS
      omega
    have := hc p q hp hq hch
    rw [hK0] at this
    exact chi_zero_not_one hq (by simpa [chiK] using this)
  · have := hk
    -- every orbital in a face is one of the O_j
    have hface : ∀ S ∈ K, ∀ o ∈ S, ∃ j, o = O j := by
      intro S hS o ho
      by_cases hsub : o ⊆ CycDef.pairsIn R
      · exact hOall o (hK.sub S hS ho) hsub
      · exfalso
        have h1 := hout o (hK.sub S hS ho) hsub
        have h2 : o.card ≤ (S.biUnion id).card :=
          card_le_card (fun e he => mem_biUnion.mpr ⟨o, ho, he⟩)
        have := hf S hS
        omega
    have hσN : σ ∈ Subgroup.normalizer (Γ : Set (Perm V)) := by
      rw [Subgroup.mem_normalizer_iff]
      intro g
      constructor
      · intro hg; exact hn1 g hg
      · intro hg
        have := hn2 _ hg
        simpa [mul_assoc] using this
    set 𝓕 : Finset (Finset (ZMod k)) := univ.filter (fun J => J.Nonempty ∧ J.image O ∈ K)
    have himO : ∀ S ∈ K, (univ.filter (fun j => O j ∈ S)).image O = S := by
      intro S hS
      ext o; simp only [mem_image, mem_filter, mem_univ, true_and]
      constructor
      · rintro ⟨j, hj, rfl⟩; exact hj
      · intro ho; obtain ⟨j, rfl⟩ := hface S hS o ho; exact ⟨j, ho, rfl⟩
    have hchi : chiK K = CycGood.chi 𝓕 := by
      unfold chiK CycGood.chi
      symm
      apply Finset.sum_nbij' (fun J => J.image O) (fun S => univ.filter (fun j => O j ∈ S))
      · intro J hJ
        simp only [𝓕, mem_filter, mem_univ, true_and] at hJ
        exact hJ.2
      · intro S hS
        simp only [𝓕, mem_filter, mem_univ, true_and]
        refine ⟨?_, by rw [himO S hS]; exact hS⟩
        obtain ⟨o, ho⟩ := hK.ne S hS
        obtain ⟨j, rfl⟩ := hface S hS o ho
        exact ⟨j, by simp [ho]⟩
      · intro J _
        ext j; simp [hOinj.eq_iff]
      · intro S hS; exact himO S hS
      · intro J _
        rw [card_image_of_injective _ hOinj]
    have hinvC : CycGood.InvCx 𝓕 := by
      refine ⟨?_, ?_, ?_, ?_⟩
      · intro J hJ; exact (mem_filter.mp hJ).2.1
      · intro J hJ T hT hTne
        simp only [𝓕, mem_filter, mem_univ, true_and] at hJ ⊢
        refine ⟨hTne, hK.down _ hJ.2 _ (image_subset_image hT) (hTne.image _)⟩
      · intro J hJ
        simp only [𝓕, mem_filter, mem_univ, true_and] at hJ ⊢
        refine ⟨hJ.1.image _, ?_⟩
        have := hK.inv σ hσN _ hJ.2
        have heq : (J.image O).image (img σ) = (CycGood.sh 1 J).image O := by
          rw [CycGood.sh, image_image, image_image]
          apply image_congr
          intro j _
          exact hσ j
        rwa [heq] at this
      · intro hu
        simp only [𝓕, mem_filter, mem_univ, true_and] at hu
        have hfit := hf _ hu.2
        -- the union of all O_j holds R's C(|R|,2) pairs ≥ m > B
        have hcov : CycDef.pairsIn R ⊆ ((univ : Finset (ZMod k)).image O).biUnion id := by
          intro e he
          have hnd : ¬ e.IsDiag := by
            simp only [CycDef.pairsIn, mem_image, mem_offDiag, Prod.exists] at he
            obtain ⟨a, b, ⟨-, -, hab⟩, rfl⟩ := he
            simpa using hab
          have horb : D2.orbit2 Γ e ∈ Evasive.orbitals Γ := mem_image.mpr ⟨e, by simpa using hnd, rfl⟩
          obtain ⟨j, hj⟩ := hOall _ horb (CycDef.orbit2_sub hinv he)
          exact mem_biUnion.mpr ⟨O j, mem_image_of_mem _ (mem_univ j),
            hj ▸ CycDef.mem_orbit2_self Γ e⟩
        have := card_le_card hcov
        rw [CycDef.card_pairsIn] at this
        omega
    have := hc p q hp hq hch
    rw [hchi] at this
    exact hgood 𝓕 hinvC this

/-! ## The per-n rungs -/

/-- **μ\*_N^fpf(n)**. -/
noncomputable def muNfpf (n : ℕ) : ℕ :=
  sSup {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ FPF Γ ∧ mN Γ = m}

/-- **μ\*_{N\*}^fpf(n)**. -/
noncomputable def muNstarfpf (n : ℕ) : ℕ :=
  sSup {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ FPF Γ ∧ mNstar Γ = m}

theorem mNstar_le_pairs (Γ : Subgroup (Perm (Fin n))) : mNstar Γ ≤ ArkCore.pairs n := by
  by_cases hn : 2 ≤ n
  · have hne := orbitals_nonempty Γ (by rwa [Fintype.card_fin])
    have h := mNstar_le_total Γ (subset_refl _) hne (fun σ hσ o ho => hσ o ho)
    refine h.trans ?_
    have : (Evasive.orbitals Γ).biUnion id ⊆
        (univ : Finset (Sym2 (Fin n))).filter (fun e => ¬ e.IsDiag) := by
      intro e he
      obtain ⟨o, ho, he⟩ := mem_biUnion.mp he
      obtain ⟨x, hx, rfl⟩ := mem_image.mp ho
      simp only [mem_filter, mem_univ, true_and] at hx ⊢
      simp only [D2.orbit2, mem_image, mem_filter, mem_univ, true_and, id] at he
      obtain ⟨g, -, rfl⟩ := he
      rwa [Sym2.isDiag_map g.injective]
    refine (card_le_card this).trans ?_
    have := Sym2.card_image_offDiag (univ : Finset (Fin n))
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
    rw [hset, this, card_univ, Fintype.card_fin, Ark.pairs_eq_choose]
  · have hsub : Subsingleton (Fin n) := Fin.subsingleton_iff_le_one.mpr (by omega)
    have horb : Evasive.orbitals Γ = ∅ := by
      rw [eq_empty_iff_forall_notMem]
      intro o ho
      obtain ⟨e, he, -⟩ := mem_image.mp ho
      simp only [mem_filter, mem_univ, true_and] at he
      apply he
      induction e using Sym2.ind with
      | mk a b => exact Sym2.mk_isDiag_iff.mpr (Subsingleton.elim a b)
    have : mNstar Γ = 0 := by
      unfold mNstar
      rw [Nat.sInf_eq_zero]
      by_cases hs : {B | ∃ K, NstarCx Γ K ∧ OliverCond Γ K ∧ Fits K B} = ∅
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

theorem small_orbitals {n : ℕ} (hn : n < 2) (Γ : Subgroup (Perm (Fin n))) :
    Evasive.orbitals Γ = ∅ := by
  have hsub : Subsingleton (Fin n) := Fin.subsingleton_iff_le_one.mpr (by omega)
  rw [eq_empty_iff_forall_notMem]
  intro o ho
  obtain ⟨e, he, -⟩ := mem_image.mp ho
  simp only [mem_filter, mem_univ, true_and] at he
  apply he
  induction e using Sym2.ind with
  | mk a b => exact Sym2.mk_isDiag_iff.mpr (Subsingleton.elim a b)

theorem mN_small {n : ℕ} (hn : n < 2) (Γ : Subgroup (Perm (Fin n))) : mN Γ = 0 := by
  unfold mN
  rw [Nat.sInf_eq_zero]
  by_cases hs : {B | ∃ K, NormCx Γ K ∧ OliverCond Γ K ∧ Fits K B} = ∅
  · exact Or.inr hs
  · left
    obtain ⟨B, K, hK, hc, hf⟩ := Set.ne_empty_iff_nonempty.mp hs
    refine ⟨K, hK, hc, fun S hS => ?_⟩
    exfalso
    obtain ⟨o, ho⟩ := hK.ne S hS
    have := hK.sub S hS ho
    rw [small_orbitals hn] at this
    exact absurd this (Finset.notMem_empty _)

theorem mN_le_mNstar_fin {n : ℕ} (Γ : Subgroup (Perm (Fin n))) : mN Γ ≤ mNstar Γ := by
  by_cases hn : 2 ≤ n
  · exact mN_le_mNstar' Γ (orbitals_nonempty Γ (by rwa [Fintype.card_fin]))
  · rw [mN_small (by omega)]; exact Nat.zero_le _

theorem bddNstar (n : ℕ) :
    BddAbove {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ FPF Γ ∧ mNstar Γ = m} :=
  ⟨ArkCore.pairs n, by rintro m ⟨Γ, -, -, rfl⟩; exact mNstar_le_pairs Γ⟩

theorem bddN (n : ℕ) :
    BddAbove {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ FPF Γ ∧ mN Γ = m} :=
  ⟨ArkCore.pairs n, by rintro m ⟨Γ, -, -, rfl⟩; exact (mN_le_mNstar_fin Γ).trans (mNstar_le_pairs Γ)⟩

/-- **μ\*_N^fpf ≤ μ\*_{N\*}^fpf.** -/
theorem muNfpf_le_muNstarfpf (n : ℕ) : muNfpf n ≤ muNstarfpf n := by
  apply csSup_le'
  rintro m ⟨Γ, hΓ, hfp, rfl⟩
  exact (mN_le_mNstar_fin Γ).trans (le_csSup (bddNstar n) ⟨Γ, hΓ, hfp, rfl⟩)

theorem muNstarfpf_le_pairs (n : ℕ) : muNstarfpf n ≤ ArkCore.pairs n := by
  apply csSup_le'
  rintro m ⟨Γ, -, -, rfl⟩
  exact mNstar_le_pairs Γ

/-! ## μ\*_cyc ≤ μ\*_N^fpf -/

/-- **q(n) ≥ 3 for n ≥ 3**: n has a prime-power divisor ≥ 3. -/
theorem qmax_ge_three {n : ℕ} (hn : 3 ≤ n) : 3 ≤ VT.qmax n := by
  have key : ∀ d, 3 ≤ d → d ≤ n → IsPrimePow d → d ∣ n → 3 ≤ VT.qmax n := fun d h3 hdn hpp hdvd =>
    h3.trans (Nat.le_findGreatest hdn ⟨hpp, hdvd⟩)
  by_cases h4 : 4 ∣ n
  · exact key 4 (by norm_num) (Nat.le_of_dvd (by omega) h4)
      ⟨2, 2, Nat.prime_two.prime, by norm_num, by norm_num⟩ h4
  · set m := if n % 2 = 0 then n / 2 else n with hm
    have hmodd : m % 2 = 1 := by
      simp only [hm]; split_ifs with h <;> omega
    have hm1 : m ≠ 1 := by simp only [hm]; split_ifs with h <;> omega
    have hmn : m ∣ n := by
      simp only [hm]; split_ifs with h
      · exact Nat.div_dvd_of_dvd (Nat.dvd_of_mod_eq_zero h)
      · exact dvd_rfl
    have hp := Nat.minFac_prime hm1
    have hpm : m.minFac ∣ m := Nat.minFac_dvd m
    have hp2 : m.minFac ≠ 2 := by
      intro h; rw [h] at hpm; omega
    have hp3 : 3 ≤ m.minFac := by have := hp.two_le; omega
    exact key _ hp3 (Nat.le_of_dvd (by omega) (hpm.trans hmn)) hp.isPrimePow (hpm.trans hmn)

theorem trans_fpf {n : ℕ} (hn : 2 ≤ n) {Γ : Subgroup (Perm (Fin n))} (ht : VT.Transitive Γ) :
    FPF Γ := by
  intro x
  obtain ⟨y, hy⟩ : ∃ y : Fin n, y ≠ x := by
    by_cases h : x = ⟨0, by omega⟩
    · exact ⟨⟨1, by omega⟩, by rw [h]; simp⟩
    · exact ⟨⟨0, by omega⟩, fun h' => h h'.symm⟩
  obtain ⟨g, hg, hgx⟩ := ht x y
  exact ⟨g, hg, by rw [hgx]; exact hy⟩

/-- **n − 1 ≤ μ\*_N^fpf(n)** for n ≥ 3, from the vertex-transitive group. -/
theorem nsub_le_muNfpf {n : ℕ} (hn : 3 ≤ n) : n - 1 ≤ muNfpf n := by
  have hvt := VT.muVT_ge (n := n) (by omega)
  have hQ := qmax_ge_three hn
  set S := {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ VT.Transitive Γ ∧ minOrb Γ = m}
  have hbdd : BddAbove S := ⟨ArkCore.pairs n, by
    rintro m ⟨Γ, -, -, rfl⟩; have := minOrb_le_pairs Γ; rwa [Fintype.card_fin] at this⟩
  have hge : n - 1 ≤ n * (VT.qmax n - 1) / 2 := by
    rw [Nat.le_div_iff_mul_le (by norm_num)]
    have : 2 ≤ VT.qmax n - 1 := by omega
    calc (n - 1) * 2 ≤ n * 2 := by omega
      _ ≤ n * (VT.qmax n - 1) := Nat.mul_le_mul_left n this
  have hne : S.Nonempty := by
    by_contra h
    rw [Set.not_nonempty_iff_eq_empty] at h
    have h0 : VT.muVT n = 0 := by show sSup S = 0; rw [h, sSup_empty]; rfl
    omega
  obtain ⟨Γ, hΓ, ht, hm⟩ := Nat.sSup_mem hne hbdd
  have hmin : minOrb Γ ≤ mN Γ := mN_ge_cycVal Γ hΓ (Or.inl le_rfl)
  have : VT.muVT n ≤ muNfpf n := by
    show sSup S ≤ _
    rw [← hm]
    exact hmin.trans (le_csSup (bddN n) ⟨Γ, hΓ, trans_fpf (by omega) ht, rfl⟩)
  omega

/-- A group with a fixed point is worth at most n − 1. -/
theorem cycVal_le_of_fixed {n : ℕ} (hn : 2 ≤ n) {Γ : Subgroup (Perm (Fin n))} {m : ℕ}
    (h : CycDef.CycVal Γ m) {x : Fin n} (hx : ∀ g ∈ Γ, g x = x) : m ≤ n - 1 := by
  obtain ⟨y, hy⟩ : ∃ y : Fin n, y ≠ x := by
    by_cases h : x = ⟨0, by omega⟩
    · exact ⟨⟨1, by omega⟩, by rw [h]; simp⟩
    · exact ⟨⟨0, by omega⟩, fun h' => h h'.symm⟩
  set e : Sym2 (Fin n) := s(x, y)
  have hsub : D2.orbit2 Γ e ⊆ ((univ : Finset (Fin n)).erase x).image (fun z => s(x, z)) := by
    intro f hf
    simp only [D2.orbit2, mem_image, mem_filter, mem_univ, true_and] at hf
    obtain ⟨g, hg, rfl⟩ := hf
    refine mem_image.mpr ⟨g y, mem_erase.mpr ⟨fun h => hy ?_, mem_univ _⟩, ?_⟩
    · exact g.injective (h.trans (hx g hg).symm)
    · simp [e, Sym2.map_mk, hx g hg]
  have hcard : (D2.orbit2 Γ e).card ≤ n - 1 := by
    refine (card_le_card hsub).trans (card_image_le.trans ?_)
    rw [card_erase_of_mem (mem_univ _), card_univ, Fintype.card_fin]
  have horb : D2.orbit2 Γ e ∈ Evasive.orbitals Γ :=
    mem_image.mpr ⟨e, by simp [e, Sym2.mk_isDiag_iff, Ne.symm hy], rfl⟩
  rcases h with h | ⟨p, q, k, hk, R, O, σ, -, -, -, hR, -, htr, -, -, -, -, -, -, -, -, -, hout⟩
  · have hmo : minOrb Γ ≤ (D2.orbit2 Γ e).card := Nat.sInf_le ⟨_, horb, rfl⟩
    exact h.trans (hmo.trans hcard)
  · have hxR : x ∉ R := by
      intro hxR
      have h2 : 2 ≤ R.card := hR.two_le
      obtain ⟨z, hz, hzx⟩ := Finset.exists_mem_ne (by omega : 1 < R.card) x
      obtain ⟨g, hg, hgz⟩ := htr x hxR z hz
      exact hzx (hgz ▸ hx g hg)
    apply (hout _ horb ?_).trans hcard
    intro hs
    have he := hs (CycDef.mem_orbit2_self Γ e)
    simp only [CycDef.pairsIn, mem_image, mem_offDiag, Prod.exists] at he
    obtain ⟨a, b, ⟨ha, hb, -⟩, hab⟩ := he
    simp only [e, Function.uncurry_apply_pair, Sym2.eq_iff] at hab
    rcases hab with ⟨rfl, -⟩ | ⟨-, rfl⟩
    · exact hxR ha
    · exact hxR hb

/-- **μ\*_cyc(n) ≤ μ\*_N^fpf(n)** for n ≥ 3 (`threshold-beyond-mu.md` §1.5). -/
theorem muCyc_le_muNfpf {n : ℕ} (hn : 3 ≤ n) : CycDef.muCyc n ≤ muNfpf n := by
  set S := {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ CycDef.CycVal Γ m}
  by_cases hS : S.Nonempty
  · obtain ⟨Γ, hΓ, hval⟩ := Nat.sSup_mem hS (CycDef.bddCyc n)
    by_cases hfp : FPF Γ
    · exact (mN_ge_cycVal Γ hΓ hval).trans (le_csSup (bddN n) ⟨Γ, hΓ, hfp, rfl⟩)
    · unfold FPF at hfp
      push Not at hfp
      obtain ⟨x, hx⟩ := hfp
      exact (cycVal_le_of_fixed (by omega) hval hx).trans (nsub_le_muNfpf hn)
  · rw [Set.not_nonempty_iff_eq_empty] at hS
    have : CycDef.muCyc n = 0 := by show sSup S = 0; rw [hS, sSup_empty]; rfl
    rw [this]; exact Nat.zero_le _

/-! ## Limits -/

noncomputable def deltaN (n : ℕ) : ℝ := (muNfpf n : ℝ) / (ArkCore.pairs n : ℝ)
noncomputable def deltaNstar (n : ℕ) : ℝ := (muNstarfpf n : ℝ) / (ArkCore.pairs n : ℝ)

theorem cyc_le_N {n : ℕ} (hn : 3 ≤ n) : MuCyc.deltaCyc n ≤ deltaN n := by
  unfold MuCyc.deltaCyc deltaN
  apply div_le_div_of_nonneg_right _ (by positivity)
  exact_mod_cast muCyc_le_muNfpf hn

theorem N_le_Nstar (n : ℕ) : deltaN n ≤ deltaNstar n := by
  unfold deltaN deltaNstar
  apply div_le_div_of_nonneg_right _ (by positivity)
  exact_mod_cast muNfpf_le_muNstarfpf n

theorem Nstar_le_one (n : ℕ) : deltaNstar n ≤ 1 := by
  unfold deltaNstar
  rcases Nat.eq_zero_or_pos (ArkCore.pairs n) with h | h
  · simp [h]
  · rw [div_le_one (by exact_mod_cast h)]
    exact_mod_cast muNstarfpf_le_pairs n

theorem essLiminfGe_mono {S : Set ℕ} {f g : ℕ → ℝ} {c : ℝ} (hfg : ∀ n ∈ S, f n ≤ g n)
    (h : EssLiminfGe S f c) : EssLiminfGe S g c := fun c' hc' => by
  filter_upwards [h c' hc'] with n hn hS using (hn hS).trans (hfg n hS)

theorem liminfGe_mono {S : Set ℕ} {f g : ℕ → ℝ} {c : ℝ} (hfg : ∀ n ∈ S, f n ≤ g n)
    (h : LiminfGe S f c) : LiminfGe S g c := fun c' hc' => by
  filter_upwards [h c' hc'] with n hn hS using (hn hS).trans (hfg n hS)

theorem essLimsupLe_mono {S : Set ℕ} {f g : ℕ → ℝ} {c : ℝ} (hfg : ∀ n ∈ S, f n ≤ g n)
    (h : EssUpperA.EssLimsupLe S g c) : EssUpperA.EssLimsupLe S f c := fun c' hc' => by
  filter_upwards [h c' hc'] with n hn hS using (hfg n hS).trans (hn hS)

theorem par3 {e n : ℕ} (h : n ∈ MuCyc.Par e) : 3 ≤ n := by have := h.1; omega

/-- **ess lim inf ≥ δ_cyc for μ\*_N^fpf and μ\*_{N\*}^fpf, per parity**, under the almost-all
threshold witness (through μ\*_cyc). -/
theorem ess_liminf_ge (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (Threshold.WT ε) BCG.almostAll)
    (e : ℕ) : EssLiminfGe (MuCyc.Par e) deltaN (MuCyc.capPar e) ∧
      EssLiminfGe (MuCyc.Par e) deltaNstar (MuCyc.capPar e) := by
  have h1 := essLiminfGe_mono (fun n hn => cyc_le_N (par3 hn)) (MuCyc.ess_liminf_ge H e)
  exact ⟨h1, essLiminfGe_mono (fun n _ => N_le_Nstar n) h1⟩

/-- **lim inf ≥ δ_cyc for both rungs, per parity**, under the all-large-n threshold witness. -/
theorem liminf_ge (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (Threshold.WT ε) atTop)
    (e : ℕ) : LiminfGe (MuCyc.Par e) deltaN (MuCyc.capPar e) ∧
      LiminfGe (MuCyc.Par e) deltaNstar (MuCyc.capPar e) := by
  have h1 := liminfGe_mono (fun n hn => cyc_le_N (par3 hn)) (MuCyc.liminf_ge H e)
  exact ⟨h1, liminfGe_mono (fun n _ => N_le_Nstar n) h1⟩

/-- Where `UpperDensity.Ceiling n` holds, δ_{N\*}^fpf(n) ≤ δ_cyc(n). -/
theorem deltaNstar_le_of_ceiling {n : ℕ} (hn : 2 ≤ n) (hc : UpperDensity.Ceiling n) :
    deltaNstar n ≤ MuCyc.capPar (n % 2) := by
  have hp : 0 < (ArkCore.pairs n : ℝ) := by
    have := ArkCore.pairs_mono hn
    have h2 : ArkCore.pairs 2 = 1 := by decide
    exact_mod_cast (show 0 < ArkCore.pairs n by omega)
  have h2p := two_pairs_real n (by omega)
  have hall : ∀ m ∈ {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ FPF Γ ∧ mNstar Γ = m},
      (m : ℝ) ≤ MuCyc.capPar (n % 2) * ArkCore.pairs n := by
    rintro m ⟨Γ, ⟨p, q, hpp, hq, hch⟩, hfp, rfl⟩
    have := hc (Fin n) (Fintype.card_fin n) Γ hfp ⟨p, q, hpp, hq, hch⟩
    rcases Nat.mod_two_eq_zero_or_one n with h | h
    · have hc' : 8 * (mNstar Γ : ℝ) < n * (n - 1) := by simpa [h] using this
      rw [h]; simp only [MuCyc.capPar, ite_true]; linarith
    · have hc' : 2 * (mNstar Γ : ℝ) < (3 - 2 * Real.sqrt 2) * (n * (n - 1)) := by
        simpa [h] using this
      rw [h]; simp only [MuCyc.capPar, one_ne_zero, ite_false]; rw [h2p] at hc'; linarith
  unfold deltaNstar
  rw [div_le_iff₀ hp]
  set S := {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ FPF Γ ∧ mNstar Γ = m}
  by_cases hS : S.Nonempty
  · exact hall _ (Nat.sSup_mem hS (bddNstar n))
  · rw [Set.not_nonempty_iff_eq_empty] at hS
    have : muNstarfpf n = 0 := by show sSup S = 0; rw [hS, sSup_empty]; rfl
    rw [this, Nat.cast_zero]
    exact mul_nonneg (MuCyc.capPar_pos _).le hp.le

/-- **ess lim sup ≤ δ_cyc for μ\*_cyc, μ\*_N^fpf and μ\*_{N\*}^fpf, per parity**, given the upper
side's named hypotheses (Proposition U_typ, through `UpperDensity.ceiling_density`). -/
theorem ess_limsup_le
    (H : ∀ (V : Type) [Fintype V] [DecidableEq V], HypStep2 V ∧ HypStep2Block V ∧ HypStep5 V)
    (e : ℕ) :
    EssUpperA.EssLimsupLe (MuCyc.Par e) deltaNstar (MuCyc.capPar e) ∧
    EssUpperA.EssLimsupLe (MuCyc.Par e) deltaN (MuCyc.capPar e) ∧
    EssUpperA.EssLimsupLe (MuCyc.Par e) MuCyc.deltaCyc (MuCyc.capPar e) := by
  have h1 : EssUpperA.EssLimsupLe (MuCyc.Par e) deltaNstar (MuCyc.capPar e) := by
    intro c' hc'
    filter_upwards [densityOne_of_excBound1 (UpperDensity.ceiling_density H)] with n hn hS
    have := deltaNstar_le_of_ceiling (by have := hS.1; omega) hn
    rw [hS.2] at this
    linarith
  have h2 := essLimsupLe_mono (fun n _ => N_le_Nstar n) h1
  exact ⟨h1, h2, essLimsupLe_mono (fun n hn => cyc_le_N (par3 hn)) h2⟩

/-- **ess lim = δ_cyc for μ\*_cyc, μ\*_N^fpf and μ\*_{N\*}^fpf, per parity**, under the almost-all
threshold witness and the upper side's named hypotheses (`threshold-beyond-mu.md` §11). -/
theorem ess_lim
    (HW : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (Threshold.WT ε) BCG.almostAll)
    (HU : ∀ (V : Type) [Fintype V] [DecidableEq V], HypStep2 V ∧ HypStep2Block V ∧ HypStep5 V)
    (e : ℕ) :
    (EssLiminfGe (MuCyc.Par e) MuCyc.deltaCyc (MuCyc.capPar e) ∧
      EssUpperA.EssLimsupLe (MuCyc.Par e) MuCyc.deltaCyc (MuCyc.capPar e)) ∧
    (EssLiminfGe (MuCyc.Par e) deltaN (MuCyc.capPar e) ∧
      EssUpperA.EssLimsupLe (MuCyc.Par e) deltaN (MuCyc.capPar e)) ∧
    (EssLiminfGe (MuCyc.Par e) deltaNstar (MuCyc.capPar e) ∧
      EssUpperA.EssLimsupLe (MuCyc.Par e) deltaNstar (MuCyc.capPar e)) := by
  obtain ⟨u1, u2, u3⟩ := ess_limsup_le HU e
  obtain ⟨l2, l3⟩ := ess_liminf_ge HW e
  exact ⟨⟨MuCyc.ess_liminf_ge HW e, u3⟩, ⟨l2, u2⟩, ⟨l3, u1⟩⟩

/-- **lim sup = 1 for both rungs, per parity**, unconditionally. -/
theorem limsup_eq_one (e : ℕ) (he : e < 2) :
    (LimsupForms.LimsupGe (MuCyc.Par e) deltaN 1 ∧ LimsupForms.LimsupLe (MuCyc.Par e) deltaN 1) ∧
    (LimsupForms.LimsupGe (MuCyc.Par e) deltaNstar 1 ∧
      LimsupForms.LimsupLe (MuCyc.Par e) deltaNstar 1) := by
  have hlo := (MuCyc.limsup_eq_one e he).1
  have hN : LimsupForms.LimsupGe (MuCyc.Par e) deltaN 1 := by
    intro c' hc' N
    obtain ⟨n, hn, hS, hf⟩ := hlo c' hc' N
    exact ⟨n, hn, hS, hf.trans (cyc_le_N (par3 hS))⟩
  refine ⟨⟨hN, fun c' hc' => Eventually.of_forall fun n _ =>
      ((N_le_Nstar n).trans (Nstar_le_one n)).trans hc'.le⟩,
    ⟨MuCyc.limsupGe_mono N_le_Nstar hN, fun c' hc' => Eventually.of_forall fun n _ =>
      (Nstar_le_one n).trans hc'.le⟩⟩

end NstarRung
