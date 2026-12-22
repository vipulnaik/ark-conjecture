import IsoLevel

set_option linter.unusedSectionVars false

/-!
# `threshold-beyond-mu.md` §6.3a: toward Step 3 of U_typ at level 1⁺

* `mIso_le_total` — m\*_iso ≤ the total of any nonempty, N\*-invariant, isomorphism-closed set of
  orbitals (the full simplex on it).
* `mIso_half` — if such a set splits into two nonempty N\*-invariant, isomorphism-closed parts,
  2·m\*_iso ≤ its total.
* `PinSz Γ a` — the pairs inside all orbits of size a; it is N\*-invariant (`map_PinSz`), and for a
  the **least** orbit size it is isomorphism-closed (`isoClosed_PinSz`): an orbital isomorphic to
  one inside an a-orbit spans a set of a points containing whole orbits, hence one orbit.
* `mIso_le_least` — **m\*_iso ≤ F·C(a, 2)** for a the least orbit size and F the number of orbits
  of that size (fixed-point-free Γ).

This is the size-class replacement for `Upper.mNstar_le_class`.
* `NInv_of_isoClosed` — an isomorphism-closed set of orbitals is N\*-invariant (Step 3, part 1).
* `card_sizeClass`, `caseB` — **Case B**: an orbit of size ≥ 2a beside the least size a gives
  16·m\*_iso ≤ (n − 2)².

Case A (the Σ√F counting over size classes, Lemma L and Huppert in the no-split case) is not yet
assembled here.
-/

namespace IsoStep3
open Finset Equiv Classical Evasive Upper IsoLevel

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- A set of orbitals closed under isomorphism (within the orbitals). -/
def IsoClosed (Γ : Subgroup (Perm V)) (T : Finset (Finset (Sym2 V))) : Prop :=
  ∀ o ∈ T, ∀ o' ∈ orbitals Γ, IsoRel o o' → o' ∈ T

theorem isoRel_symm {o o' : Finset (Sym2 V)} (h : IsoRel o o') : IsoRel o' o := by
  obtain ⟨σ, rfl⟩ := h
  exact ⟨σ⁻¹, by rw [← img_mul, inv_mul_cancel, img_one]⟩

/-- **The full simplex on an isomorphism-closed set.** -/
theorem mIso_le_total (Γ : Subgroup (Perm V)) {T : Finset (Finset (Sym2 V))}
    (hT : T ⊆ orbitals Γ) (hne : T.Nonempty) (hinv : NInv Γ T) (hiso : IsoClosed Γ T) :
    mIso Γ ≤ (T.biUnion id).card := by
  apply Nat.sInf_le
  refine ⟨T.powerset.filter (fun S => S.Nonempty), ⟨⟨?_, ?_, ?_, ?_⟩, ?_⟩, ?_, ?_⟩
  · intro S hS; exact (mem_powerset.mp (mem_filter.mp hS).1).trans hT
  · intro S hS; exact (mem_filter.mp hS).2
  · intro S hS U hU hUne
    simp only [mem_filter, mem_powerset] at hS ⊢
    exact ⟨hU.trans hS.1, hUne⟩
  · intro σ hσ S hS
    simp only [mem_filter, mem_powerset] at hS ⊢
    refine ⟨fun o ho => ?_, hS.2.image _⟩
    obtain ⟨o', ho', rfl⟩ := mem_image.mp ho
    exact hinv σ hσ o' (hS.1 ho')
  · intro o ho o' ho' hrel h
    simp only [mem_filter, mem_powerset, singleton_subset_iff] at h ⊢
    exact ⟨hiso o h.1 o' ho' hrel, singleton_nonempty _⟩
  · intro p q _ _ _; rw [chi_simplex hne]
  · intro S hS
    exact card_le_card (biUnion_subset_biUnion_of_subset_left _ (mem_powerset.mp (mem_filter.mp hS).1))

/-- **Splitting into two closed parts halves it.** -/
theorem mIso_half (Γ : Subgroup (Perm V)) {S : Finset (Sym2 V)} {T : Finset (Finset (Sym2 V))}
    (hA : NInv Γ (orbitalsIn Γ S)) (hAiso : IsoClosed Γ (orbitalsIn Γ S))
    (hTsub : T ⊆ orbitalsIn Γ S) (hTne : T.Nonempty) (hTinv : NInv Γ T) (hTiso : IsoClosed Γ T)
    (hproper : T ≠ orbitalsIn Γ S) : 2 * mIso Γ ≤ S.card := by
  have hAo : orbitalsIn Γ S ⊆ orbitals Γ := filter_subset _ _
  set T2 := orbitalsIn Γ S \ T
  have hT2ne : T2.Nonempty := by
    rw [sdiff_nonempty]; intro h; exact hproper (subset_antisymm hTsub h)
  have hT2inv : NInv Γ T2 := NInv_compl hA hTinv
  have hT2iso : IsoClosed Γ T2 := by
    intro o ho o' ho' hrel
    obtain ⟨hoA, hoT⟩ := mem_sdiff.mp ho
    refine mem_sdiff.mpr ⟨hAiso o hoA o' ho' hrel, fun h => hoT ?_⟩
    exact hTiso o' h o (hAo hoA) (isoRel_symm hrel)
  have h1 := mIso_le_total Γ (hTsub.trans hAo) hTne hTinv hTiso
  have h2 : mIso Γ ≤ (T2.biUnion id).card :=
    mIso_le_total Γ (sdiff_subset.trans hAo) hT2ne hT2inv hT2iso
  have hdisj : Disjoint (T.biUnion id) (T2.biUnion id) := by
    rw [disjoint_biUnion_left]; intro o ho
    rw [disjoint_biUnion_right]; intro o' ho'
    have hne : o ≠ o' := by rintro rfl; exact (mem_sdiff.mp ho').2 ho
    exact orbitals_disj (hAo (hTsub ho)) (hAo (mem_sdiff.mp ho').1) hne
  have hsub : T.biUnion id ∪ T2.biUnion id ⊆ S := by
    apply union_subset
    · exact biUnion_subset.mpr (fun o ho => (mem_filter.mp (hTsub ho)).2)
    · exact biUnion_subset.mpr (fun o ho => (mem_filter.mp (mem_sdiff.mp ho).1).2)
  have := card_le_card hsub
  rw [card_union_of_disjoint hdisj] at this
  omega

/-! ## The least size class -/

/-- The orbits of size a. -/
noncomputable def orbsSz (Γ : Subgroup (Perm V)) (a : ℕ) : Finset (Finset V) :=
  (univ.filter (fun x => (orb Γ x).card = a)).image (orb Γ)

/-- The pairs inside the orbits of size a. -/
noncomputable def PinSz (Γ : Subgroup (Perm V)) (a : ℕ) : Finset (Sym2 V) :=
  (orbsSz Γ a).biUnion pairsIn

theorem mem_PinSz {Γ : Subgroup (Perm V)} {a : ℕ} {e : Sym2 V} :
    e ∈ PinSz Γ a ↔ ∃ x, (orb Γ x).card = a ∧ e ∈ pairsIn (orb Γ x) := by
  simp only [PinSz, orbsSz, mem_biUnion, mem_image, mem_filter, mem_univ, true_and]
  constructor
  · rintro ⟨O, ⟨x, hx, rfl⟩, he⟩; exact ⟨x, hx, he⟩
  · rintro ⟨x, hx, he⟩; exact ⟨_, ⟨x, hx, rfl⟩, he⟩

theorem map_PinSz {Γ : Subgroup (Perm V)} (hfp : FPF Γ) {a : ℕ} {τ : Perm V} (hτ : τ ∈ Nstar Γ)
    {e : Sym2 V} (he : e ∈ PinSz Γ a) : Sym2.map τ e ∈ PinSz Γ a := by
  obtain ⟨x, hx, he⟩ := mem_PinSz.mp he
  refine mem_PinSz.mpr ⟨τ x, ?_, ?_⟩
  · rw [← Nstar_orb hfp hτ, card_image_of_injective _ τ.injective, hx]
  · have := map_mem_pairsIn he τ; rwa [Nstar_orb hfp hτ] at this

theorem NInv_PinSz {Γ : Subgroup (Perm V)} (hfp : FPF Γ) (a : ℕ) :
    NInv Γ (orbitalsIn Γ (PinSz Γ a)) := by
  intro τ hτ o ho
  obtain ⟨ho1, ho2⟩ := mem_filter.mp ho
  refine mem_filter.mpr ⟨hτ o ho1, ?_⟩
  intro e he
  obtain ⟨e', he', rfl⟩ := mem_image.mp he
  exact map_PinSz hfp hτ (ho2 he')

theorem pairsIn_sub {O O' : Finset V} (h : O ⊆ O') : pairsIn O ⊆ pairsIn O' := by
  intro e he
  obtain ⟨⟨a, b⟩, hab, rfl⟩ := mem_image.mp he
  obtain ⟨ha, hb, hne⟩ := mem_offDiag.mp hab
  exact mk_mem_pairsIn (h ha) (h hb) hne

theorem mem_pairsIn_iff {O : Finset V} {a b : V} (h : s(a, b) ∈ pairsIn O) : a ∈ O ∧ b ∈ O := by
  obtain ⟨⟨u, v⟩, huv, he⟩ := mem_image.mp h
  obtain ⟨hu, hv, -⟩ := mem_offDiag.mp huv
  simp only [Function.uncurry_apply_pair] at he
  rcases Sym2.eq_iff.mp he with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> exact ⟨by assumption, by assumption⟩

theorem orb_image_self {Γ : Subgroup (Perm V)} {g : Perm V} (hg : g ∈ Γ) (x : V) :
    (orb Γ x).image g = orb Γ x := by
  apply eq_of_subset_of_card_le
  · intro z hz
    obtain ⟨w, hw, rfl⟩ := mem_image.mp hz
    obtain ⟨h, hh, rfl⟩ := mem_orb.mp hw
    exact mem_orb.mpr ⟨g * h, Γ.mul_mem hg hh, rfl⟩
  · rw [card_image_of_injective _ g.injective]

/-- **For the least orbit size, the pairs inside the orbits of that size are isomorphism-closed.** -/
theorem isoClosed_PinSz {Γ : Subgroup (Perm V)} {a : ℕ} (hleast : ∀ y, a ≤ (orb Γ y).card) :
    IsoClosed Γ (orbitalsIn Γ (PinSz Γ a)) := by
  intro o ho o' ho' ⟨σ, hσ⟩
  obtain ⟨ho1, ho2⟩ := mem_filter.mp ho
  refine mem_filter.mpr ⟨ho', ?_⟩
  -- o lies inside one orbit O of size a (it is an orbital: all its pairs are Γ-images of one)
  obtain ⟨e, -, rfl⟩ := mem_image.mp ho1
  have heP := ho2 (self_mem_orbit2 e)
  obtain ⟨x, hx, hex⟩ := mem_PinSz.mp heP
  have hoO : D2.orbit2 Γ e ⊆ pairsIn (orb Γ x) := by
    intro f hf
    obtain ⟨g, hg, rfl⟩ := mem_orbit2.mp hf
    have := map_mem_pairsIn hex g
    rwa [orb_image_self hg] at this
  set Oσ := (orb Γ x).image σ
  have hcard : Oσ.card = a := by rw [card_image_of_injective _ σ.injective, hx]
  have ho'sub : o' ⊆ pairsIn Oσ := by
    rw [← hσ]; intro f hf
    obtain ⟨f', hf', rfl⟩ := mem_image.mp hf
    exact map_mem_pairsIn (hoO hf') σ
  obtain ⟨e', -, rfl⟩ := mem_image.mp ho'
  induction e' using Sym2.ind with
  | mk u v =>
    have hsub : orb Γ u ⊆ Oσ := by
      intro z hz
      obtain ⟨g, hg, rfl⟩ := mem_orb.mp hz
      have : s(g u, g v) ∈ pairsIn Oσ := ho'sub (mem_orbit2.mpr ⟨g, hg, rfl⟩)
      exact (mem_pairsIn_iff this).1
    have heq : orb Γ u = Oσ := eq_of_subset_of_card_le hsub (by rw [hcard]; exact hleast u)
    intro f hf
    refine mem_PinSz.mpr ⟨u, by rw [heq, hcard], ?_⟩
    rw [heq]; exact ho'sub hf

/-- **The least-size bound**: for fixed-point-free Γ and a the least orbit size,
m\*_iso(Γ) ≤ (number of orbits of size a)·C(a, 2). -/
theorem mIso_le_least {Γ : Subgroup (Perm V)} (hfp : FPF Γ) {x₀ : V}
    (hleast : ∀ y, (orb Γ x₀).card ≤ (orb Γ y).card) :
    mIso Γ ≤ (orbsSz Γ (orb Γ x₀).card).card * (orb Γ x₀).card.choose 2 := by
  set a := (orb Γ x₀).card
  set T := orbitalsIn Γ (PinSz Γ a)
  have hTne : T.Nonempty := by
    obtain ⟨g, hg, hgx⟩ := hfp x₀
    have he : s(x₀, g x₀) ∈ PinSz Γ a :=
      mem_PinSz.mpr ⟨x₀, rfl, mk_mem_pairsIn (self_mem_orb Γ x₀) (mem_orb.mpr ⟨g, hg, rfl⟩)
        (Ne.symm hgx)⟩
    refine ⟨D2.orbit2 Γ s(x₀, g x₀), mem_filter.mpr ⟨?_, ?_⟩⟩
    · exact mem_image.mpr ⟨s(x₀, g x₀), by simp [Ne.symm hgx], rfl⟩
    · intro f hf
      obtain ⟨h, hh, rfl⟩ := mem_orbit2.mp hf
      exact map_PinSz hfp (mem_Nstar_of_mem hh) he
  calc mIso Γ ≤ (T.biUnion id).card :=
        mIso_le_total Γ (filter_subset _ _) hTne (NInv_PinSz hfp a) (isoClosed_PinSz hleast)
    _ ≤ (PinSz Γ a).card := card_le_card (biUnion_subset.mpr (fun o ho => (mem_filter.mp ho).2))
    _ ≤ _ := by
      unfold PinSz
      refine le_trans card_biUnion_le ?_
      rw [← smul_eq_mul]
      apply sum_le_card_nsmul
      intro O hO
      obtain ⟨y, hy, rfl⟩ := mem_image.mp hO
      rw [card_pairsIn, (mem_filter.mp hy).2]

/-- **The bookkeeping bound** (§6.3a, Step 3): F orbits of the least size a together with an orbit
of size ≥ 2a give F·C(a, 2) ≤ (n − 2)²/16, below C(n,2)/8. -/
theorem least_bookkeeping (F a n : ℕ) (h : F * a + 2 * a ≤ n) :
    16 * (F * a.choose 2) ≤ (n - 2) ^ 2 := by
  rcases Nat.eq_zero_or_pos a with rfl | ha
  · simp
  have h2 : 2 * a.choose 2 = a * (a - 1) := by rw [Nat.choose_two_right]; exact Nat.mul_div_cancel' (Nat.even_mul_pred_self a).two_dvd
  have hn : 2 ≤ n := by nlinarith
  obtain ⟨t, rfl⟩ : ∃ t, a = t + 1 := ⟨a - 1, by omega⟩
  obtain ⟨m, rfl⟩ : ∃ m, n = m + 2 := ⟨n - 2, by omega⟩
  simp only [Nat.add_sub_cancel] at h2 ⊢
  have hF : F * (t + 1) ≤ m - 2 * t := by omega
  have key : 8 * (t * (m - 2 * t)) ≤ m ^ 2 := by
    have : 2 * t ≤ m := by nlinarith
    obtain ⟨r, rfl⟩ : ∃ r, m = 2 * t + r := ⟨m - 2 * t, by omega⟩
    simp only [Nat.add_sub_cancel_left]
    nlinarith [sq_nonneg ((r : ℤ) - 2 * t)]
  calc 16 * (F * (t + 1).choose 2) = 8 * (F * (t + 1)) * t := by
        rw [show 16 * (F * (t + 1).choose 2) = 8 * F * (2 * (t + 1).choose 2) by ring, h2]; ring
    _ ≤ 8 * (m - 2 * t) * t := by gcongr
    _ = 8 * (t * (m - 2 * t)) := by ring
    _ ≤ m ^ 2 := key

/-! ## Isomorphism-closed sets are N\*-invariant, and Case B of Step 3 -/

/-- **(§6.3a, Step 3 part 1.)** A set of orbitals closed under isomorphism is N\*-invariant:
σ(o) is an orbital, and σ is an isomorphism o ≅ σ(o). -/
theorem NInv_of_isoClosed {Γ : Subgroup (Perm V)} {T : Finset (Finset (Sym2 V))}
    (hT : T ⊆ orbitals Γ) (hiso : IsoClosed Γ T) : NInv Γ T :=
  fun σ hσ o ho => hiso o ho _ (hσ o (hT ho)) ⟨σ, rfl⟩

/-- The points in orbits of size a number (orbits of size a)·a. -/
theorem card_sizeClass (Γ : Subgroup (Perm V)) (a : ℕ) :
    (univ.filter (fun z => (orb Γ z).card = a)).card = (orbsSz Γ a).card * a := by
  have hU : univ.filter (fun z => (orb Γ z).card = a) = (orbsSz Γ a).biUnion id := by
    ext z
    simp only [mem_filter, mem_univ, true_and, mem_biUnion, orbsSz, mem_image, id]
    constructor
    · intro hz; exact ⟨orb Γ z, ⟨z, hz, rfl⟩, self_mem_orb Γ z⟩
    · rintro ⟨O, ⟨y, hy, rfl⟩, hz⟩; rw [orb_eq_of_mem hz]; exact hy
  rw [hU, card_biUnion]
  · rw [← smul_eq_mul, ← sum_const]
    apply sum_congr rfl
    intro O hO
    obtain ⟨y, hy, rfl⟩ := mem_image.mp hO
    exact (mem_filter.mp hy).2
  · intro O hO O' hO' hne
    obtain ⟨y, -, rfl⟩ := mem_image.mp hO
    obtain ⟨y', -, rfl⟩ := mem_image.mp hO'
    rw [Function.onFun, disjoint_left]
    intro z hz hz'
    exact hne ((orb_eq_of_mem hz).symm.trans (orb_eq_of_mem hz'))

/-- **Case B of Step 3 at level 1⁺.** For fixed-point-free Γ with least orbit size a, if
some orbit has size at least 2a (as happens whenever an isomorphism closure of a size class
picks up cross orbitals), then 16·m\*_iso ≤ (n − 2)², below C(n,2)/8 and so below δ_cyc. -/
theorem caseB {Γ : Subgroup (Perm V)} (hfp : FPF Γ) {x₀ y : V}
    (hleast : ∀ z, (orb Γ x₀).card ≤ (orb Γ z).card)
    (hbig : 2 * (orb Γ x₀).card ≤ (orb Γ y).card) :
    16 * mIso Γ ≤ (Fintype.card V - 2) ^ 2 := by
  set a := (orb Γ x₀).card
  have h1 := mIso_le_least hfp hleast
  have hdisj : Disjoint (univ.filter (fun z => (orb Γ z).card = a)) (orb Γ y) := by
    rw [disjoint_left]
    intro z hz hzy
    simp only [mem_filter, mem_univ, true_and] at hz
    rw [orb_eq_of_mem hzy] at hz
    have ha : 1 ≤ a := card_pos.mpr ⟨x₀, self_mem_orb Γ x₀⟩
    omega
  have hcard := card_union_of_disjoint hdisj
  have hle : (univ.filter (fun z => (orb Γ z).card = a) ∪ orb Γ y).card ≤ Fintype.card V :=
    card_le_univ _
  rw [hcard, card_sizeClass] at hle
  have := least_bookkeeping (orbsSz Γ a).card a (Fintype.card V) (by omega)
  calc 16 * mIso Γ ≤ 16 * ((orbsSz Γ a).card * a.choose 2) := by gcongr
    _ ≤ _ := this

end IsoStep3
