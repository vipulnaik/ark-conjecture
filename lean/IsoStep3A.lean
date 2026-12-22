import IsoStep3

set_option linter.unusedSectionVars false

/-!
# `threshold-beyond-mu.md` §6.3a: Step 3 at level 1⁺, Case A and the even-n ceiling

* `isoClosed_PinSz_gen` — the pairs inside the orbits of size a are isomorphism-closed whenever
  any two orbits together have more than a points. An orbital isomorphic to one inside an
  a-orbit O covers a set of a points (the image of O), which lies inside the orbits of its
  generating pair, so those must be one orbit, equal to the image.
* `mIso_le_size` — then m\*_iso ≤ F_a·C(a, 2) for that size a.
* `W_iso`, `iso_lt_intrans` — level 1's Σ√F count, on size classes: 2·m\*_iso·W² < n(n − 1).
* `sizeClass_weight`, `iso_quarter` — m\*_iso ≥ C(n,2)/4 forces one size class of F ≤ 3 orbits.
* `HypIsoStep2` — the group-level input as a named hypothesis: if the orbitals inside the orbits
  of size a are pairwise isomorphic, a is a prime power. (§6.3a derives it from Lemma L in the
  solvable case and Huppert, applied to an orbit's constituent group.)
* **`iso_intrans_even`** — the level-1⁺ intransitive ceiling at even n: a fixed-point-free
  intransitive Oliver Γ with m\*_iso ≥ C(n,2)/4 forces n into E's first clause. Case B
  (`IsoStep3.caseB`) covers the orbits of size ≥ 2a₁.

* `iso_silver`, **`iso_intrans_odd`** — the odd-n counterparts, with `pp_or_half` (a closed size
  class has prime-power size or halves the bound). Comparisons with 3 − 2√2 are exact
  (8δ > 1 as 529 > 512, 6δ > 1 as 289 > 288, 1 + √2 < √6 as 8 < 9).
-/

namespace IsoStep3
open Finset Equiv Classical Evasive Upper IsoLevel

variable {V : Type*} [Fintype V] [DecidableEq V]

/-! ## Closure for every size, when no two orbits fit inside one -/

theorem isoClosed_PinSz_gen {Γ : Subgroup (Perm V)} {a : ℕ}
    (h2 : ∀ y z, orb Γ y ≠ orb Γ z → a < (orb Γ y).card + (orb Γ z).card) :
    IsoClosed Γ (orbitalsIn Γ (PinSz Γ a)) := by
  intro o ho o' ho' ⟨σ, hσ⟩
  obtain ⟨ho1, ho2⟩ := mem_filter.mp ho
  refine mem_filter.mpr ⟨ho', ?_⟩
  obtain ⟨e, -, rfl⟩ := mem_image.mp ho1
  have heP := ho2 (self_mem_orbit2 e)
  obtain ⟨x, hx, hex⟩ := mem_PinSz.mp heP
  have hoO : D2.orbit2 Γ e ⊆ pairsIn (orb Γ x) := by
    intro f hf
    obtain ⟨g, hg, rfl⟩ := mem_orbit2.mp hf
    have := map_mem_pairsIn hex g
    rwa [orb_image_self hg] at this
  -- every point of orb x lies on an edge of o
  have hcover : ∀ w ∈ orb Γ x, ∃ f ∈ D2.orbit2 Γ e, w ∈ f := by
    intro w hw
    induction e using Sym2.ind with
    | mk x1 y1 =>
      have hx1 := (mem_pairsIn_iff hex).1
      have : w ∈ orb Γ x1 := by rw [orb_eq_of_mem hx1]; exact hw
      obtain ⟨g, hg, rfl⟩ := mem_orb.mp this
      exact ⟨s(g x1, g y1), mem_orbit2.mpr ⟨g, hg, rfl⟩, Sym2.mem_mk_left _ _⟩
  set Oσ := (orb Γ x).image σ
  have hcard : Oσ.card = a := by rw [card_image_of_injective _ σ.injective, hx]
  have ho'sub : o' ⊆ pairsIn Oσ := by
    rw [← hσ]; intro f hf
    obtain ⟨f', hf', rfl⟩ := mem_image.mp hf
    exact map_mem_pairsIn (hoO hf') σ
  obtain ⟨e', -, rfl⟩ := mem_image.mp ho'
  induction e' using Sym2.ind with
  | mk u v =>
    have hsubu : orb Γ u ⊆ Oσ := by
      intro z hz
      obtain ⟨g, hg, rfl⟩ := mem_orb.mp hz
      have : s(g u, g v) ∈ pairsIn Oσ := ho'sub (mem_orbit2.mpr ⟨g, hg, rfl⟩)
      exact (mem_pairsIn_iff this).1
    have hsubv : orb Γ v ⊆ Oσ := by
      intro z hz
      obtain ⟨g, hg, rfl⟩ := mem_orb.mp hz
      have : s(g u, g v) ∈ pairsIn Oσ := ho'sub (mem_orbit2.mpr ⟨g, hg, rfl⟩)
      exact (mem_pairsIn_iff this).2
    -- u and v lie in one orbit
    have huv : orb Γ u = orb Γ v := by
      by_contra hne
      have hd : Disjoint (orb Γ u) (orb Γ v) := by
        rw [disjoint_left]; intro z hz hz'
        exact hne ((orb_eq_of_mem hz).symm.trans (orb_eq_of_mem hz'))
      have := card_le_card (union_subset hsubu hsubv)
      rw [card_union_of_disjoint hd, hcard] at this
      have := h2 u v hne
      omega
    -- and that orbit is all of Oσ
    have hOσ : Oσ ⊆ orb Γ u := by
      intro z hz
      obtain ⟨w, hw, rfl⟩ := mem_image.mp hz
      obtain ⟨f, hf, hwf⟩ := hcover w hw
      have hσf : Sym2.map σ f ∈ D2.orbit2 Γ s(u, v) := by
        rw [← hσ]; exact mem_image_of_mem _ hf
      obtain ⟨g, hg, hgf⟩ := mem_orbit2.mp hσf
      have : σ w ∈ Sym2.map σ f := Sym2.mem_map.mpr ⟨w, hwf, rfl⟩
      rw [← hgf, Sym2.map_mk, Sym2.mem_iff] at this
      rcases this with h | h
      · rw [h]; exact mem_orb.mpr ⟨g, hg, rfl⟩
      · rw [h, huv]; exact mem_orb.mpr ⟨g, hg, rfl⟩
    have heq : orb Γ u = Oσ := subset_antisymm hsubu hOσ
    intro f hf
    exact mem_PinSz.mpr ⟨u, by rw [heq, hcard], by rw [heq]; exact ho'sub hf⟩

/-- **The size-class bound**: m\*_iso ≤ F_a·C(a, 2) for the size a of any orbit, when no two
orbits fit inside a. -/
theorem mIso_le_size {Γ : Subgroup (Perm V)} (hfp : FPF Γ) (x₀ : V)
    (h2 : ∀ y z, orb Γ y ≠ orb Γ z → (orb Γ x₀).card < (orb Γ y).card + (orb Γ z).card) :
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
        mIso_le_total Γ (filter_subset _ _) hTne (NInv_PinSz hfp a) (isoClosed_PinSz_gen h2)
    _ ≤ (PinSz Γ a).card := card_le_card (biUnion_subset.mpr (fun o ho => (mem_filter.mp ho).2))
    _ ≤ _ := by
      unfold PinSz
      refine le_trans card_biUnion_le ?_
      rw [← smul_eq_mul]
      apply sum_le_card_nsmul
      intro O hO
      obtain ⟨y, hy, rfl⟩ := mem_image.mp hO
      rw [card_pairsIn, (mem_filter.mp hy).2]

/-! ## Step 3's count on size classes -/

/-- The number of orbits of x's size. -/
noncomputable def Fs (Γ : Subgroup (Perm V)) (x : V) : ℕ := (orbsSz Γ (orb Γ x).card).card

theorem Fs_pos (Γ : Subgroup (Perm V)) (x : V) : 0 < Fs Γ x :=
  card_pos.mpr ⟨orb Γ x, mem_image.mpr ⟨x, by simp, rfl⟩⟩

/-- The weight on size classes. -/
noncomputable def W_iso (Γ : Subgroup (Perm V)) : ℝ :=
  ∑ x, 1 / (Real.sqrt (Fs Γ x) * (orb Γ x).card)

/-- **Step 3's count, on size classes.** Given the size-class bounds,
2·m\*_iso·W² < n(n − 1). -/
theorem iso_lt_intrans {Γ : Subgroup (Perm V)} {x y : V} (hxy : orb Γ x ≠ orb Γ y)
    (hb : ∀ z, mIso Γ ≤ Fs Γ z * (orb Γ z).card.choose 2) :
    2 * (mIso Γ : ℝ) * W_iso Γ ^ 2 < (Fintype.card V : ℝ) * (Fintype.card V - 1) := by
  set X := (mIso Γ : ℝ)
  set n := (Fintype.card V : ℝ)
  have hX0 : 0 ≤ X := by positivity
  have hpt : ∀ z : V, Real.sqrt (2 * X) * (1 / (Real.sqrt (Fs Γ z) * (orb Γ z).card)) ≤
      1 - 1 / (2 * (orb Γ z).card) := by
    intro z
    have hF : (0 : ℝ) < Fs Γ z := by exact_mod_cast Fs_pos Γ z
    have ha1 : 1 ≤ (orb Γ z).card := card_pos.mpr ⟨z, self_mem_orb Γ z⟩
    have ha : (1 : ℝ) ≤ (orb Γ z).card := by exact_mod_cast ha1
    set a : ℝ := ((orb Γ z).card : ℝ) with ha_def
    have hb' : 2 * X ≤ Fs Γ z * (a - 1 / 2) ^ 2 := by
      have h2 : (2 * ((orb Γ z).card.choose 2) : ℝ) = a * (a - 1) := by
        rw [Nat.cast_choose_two]; ring
      have : (2 * mIso Γ : ℝ) ≤ 2 * (Fs Γ z * (orb Γ z).card.choose 2) := by
        exact_mod_cast Nat.mul_le_mul_left 2 (hb z)
      have hF0 : (0 : ℝ) ≤ Fs Γ z := hF.le
      nlinarith
    have hs : Real.sqrt (2 * X) ≤ Real.sqrt (Fs Γ z) * (a - 1 / 2) := by
      rw [← Real.sqrt_sq (show (0 : ℝ) ≤ a - 1 / 2 by linarith), ← Real.sqrt_mul hF.le]
      exact Real.sqrt_le_sqrt hb'
    have hpos : 0 < Real.sqrt (Fs Γ z) * a := mul_pos (Real.sqrt_pos.mpr hF) (by linarith)
    rw [mul_one_div, div_le_iff₀ hpos]
    have : (1 - 1 / (2 * a)) * (Real.sqrt (Fs Γ z) * a) = Real.sqrt (Fs Γ z) * (a - 1 / 2) := by
      field_simp
    linarith
  have hsum : Real.sqrt (2 * X) * W_iso Γ ≤ n - ∑ z : V, 1 / (2 * (orb Γ z).card : ℝ) := by
    unfold W_iso; rw [mul_sum]
    calc ∑ z, Real.sqrt (2 * X) * (1 / (Real.sqrt (Fs Γ z) * (orb Γ z).card))
        ≤ ∑ z : V, (1 - 1 / (2 * (orb Γ z).card : ℝ)) := sum_le_sum (fun z _ => hpt z)
      _ = n - ∑ z : V, 1 / (2 * (orb Γ z).card : ℝ) := by rw [sum_sub_distrib]; simp [n]
  have hdisj : Disjoint (orb Γ x) (orb Γ y) := by
    rw [disjoint_left]; intro z hz hz'
    exact hxy ((orb_eq_of_mem hz).symm.trans (orb_eq_of_mem hz'))
  have htwo : 1 ≤ ∑ z : V, 1 / (2 * (orb Γ z).card : ℝ) := by
    have e : ∀ z : V, 1 / (2 * (orb Γ z).card : ℝ) = (1 / 2) * (1 / (orb Γ z).card) := by
      intro z; field_simp
    simp_rw [e, ← mul_sum]
    have : ∑ z ∈ orb Γ x ∪ orb Γ y, (1 : ℝ) / (orb Γ z).card ≤ ∑ z : V, (1 : ℝ) / (orb Γ z).card :=
      sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun _ _ _ => by positivity)
    rw [sum_union hdisj, sum_orb_inv, sum_orb_inv] at this
    linarith
  have hW0 : 0 ≤ W_iso Γ := sum_nonneg (fun _ _ => by positivity)
  have hn2 : (2 : ℝ) ≤ n := by
    have : 2 ≤ Fintype.card V := by
      have : (orb Γ x ∪ orb Γ y).card ≤ Fintype.card V := card_le_univ _
      rw [card_union_of_disjoint hdisj] at this
      have := card_pos.mpr ⟨x, self_mem_orb Γ x⟩
      have := card_pos.mpr ⟨y, self_mem_orb Γ y⟩
      omega
    show (2 : ℝ) ≤ (Fintype.card V : ℝ)
    exact_mod_cast this
  have h1 : Real.sqrt (2 * X) * W_iso Γ ≤ n - 1 := by linarith
  have h2 : (Real.sqrt (2 * X) * W_iso Γ) ^ 2 ≤ (n - 1) ^ 2 :=
    pow_le_pow_left₀ (mul_nonneg (Real.sqrt_nonneg _) hW0) h1 2
  rw [mul_pow, Real.sq_sqrt (by positivity)] at h2
  nlinarith

/-- A size class contributes √F to W. -/
theorem sizeClass_weight (Γ : Subgroup (Perm V)) (x : V) :
    ∑ z ∈ univ.filter (fun z => (orb Γ z).card = (orb Γ x).card),
      1 / (Real.sqrt (Fs Γ z) * (orb Γ z).card) = Real.sqrt (Fs Γ x) := by
  have hconst : ∀ z ∈ univ.filter (fun z => (orb Γ z).card = (orb Γ x).card),
      1 / (Real.sqrt (Fs Γ z) * (orb Γ z).card) = 1 / (Real.sqrt (Fs Γ x) * (orb Γ x).card) := by
    intro z hz
    have hz := (mem_filter.mp hz).2
    unfold Fs; rw [hz]
  rw [sum_congr rfl hconst, sum_const, card_sizeClass, nsmul_eq_mul]
  have hF : (0 : ℝ) < Fs Γ x := by exact_mod_cast Fs_pos Γ x
  have ha : (0 : ℝ) < (orb Γ x).card := by exact_mod_cast card_pos.mpr ⟨x, self_mem_orb Γ x⟩
  have hs := Real.mul_self_sqrt hF.le
  unfold Fs at hF hs ⊢
  push_cast
  field_simp
  nlinarith [Real.sqrt_pos.mpr hF]

/-- **Even n, on size classes.** m\*_iso ≥ C(n,2)/4 forces a single size class of F ≤ 3. -/
theorem iso_quarter {Γ : Subgroup (Perm V)} {x y : V} (hxy : orb Γ x ≠ orb Γ y)
    (hb : ∀ z, mIso Γ ≤ Fs Γ z * (orb Γ z).card.choose 2)
    (h : (Fintype.card V : ℝ) * (Fintype.card V - 1) ≤ 8 * mIso Γ) :
    (∀ z, (orb Γ z).card = (orb Γ x).card) ∧ Fs Γ x ≤ 3 := by
  have hlt := iso_lt_intrans hxy hb
  have hW0 : 0 ≤ W_iso Γ := sum_nonneg (fun _ _ => by positivity)
  have hX : (0 : ℝ) < mIso Γ := by
    by_contra h0; push Not at h0
    have : (mIso Γ : ℝ) = 0 := le_antisymm h0 (by positivity)
    rw [this] at hlt h; nlinarith
  have hW2 : W_iso Γ < 2 := by
    by_contra hc; push Not at hc
    have : 4 ≤ W_iso Γ ^ 2 := by nlinarith
    nlinarith
  have hnn : ∀ w, 0 ≤ 1 / (Real.sqrt (Fs Γ w) * (orb Γ w).card) := fun w => by positivity
  have hone : ∀ w, 1 ≤ Real.sqrt (Fs Γ w) := fun w => by
    rw [Real.one_le_sqrt]; exact_mod_cast Fs_pos Γ w
  constructor
  · intro z
    by_contra hz
    set Cz := univ.filter (fun w => (orb Γ w).card = (orb Γ z).card)
    set Cx := univ.filter (fun w => (orb Γ w).card = (orb Γ x).card)
    have hd : Disjoint Cz Cx := by
      rw [disjoint_left]; intro w hw hw'
      exact hz ((mem_filter.mp hw).2.symm.trans (mem_filter.mp hw').2)
    have : ∑ w ∈ Cz ∪ Cx, 1 / (Real.sqrt (Fs Γ w) * (orb Γ w).card) ≤ W_iso Γ :=
      sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun w _ _ => hnn w)
    rw [sum_union hd, sizeClass_weight, sizeClass_weight] at this
    linarith [hone z, hone x]
  · by_contra hc; push Not at hc
    have : ∑ w ∈ univ.filter (fun w => (orb Γ w).card = (orb Γ x).card),
        1 / (Real.sqrt (Fs Γ w) * (orb Γ w).card) ≤ W_iso Γ :=
      sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun w _ _ => hnn w)
    rw [sizeClass_weight] at this
    have : (2 : ℝ) ≤ Real.sqrt (Fs Γ x) := by
      rw [show (2 : ℝ) = Real.sqrt 4 by rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num)]]
      exact Real.sqrt_le_sqrt (by exact_mod_cast hc)
    linarith

/-! ## The ceiling at even n -/

/-- **The group-level input at level 1⁺**, as a named hypothesis (a structure, not an axiom):
for a fixed-point-free Oliver Γ, if the orbitals inside the orbits of size a are pairwise
isomorphic, then a is a prime power. -/
structure HypIsoStep2 (V : Type*) [Fintype V] [DecidableEq V] : Prop where
  prime_pow : ∀ Γ : Subgroup (Perm V), FPF Γ →
    (∃ p q : ℕ, p.Prime ∧ q.Prime ∧ Nonempty (Chain.OliverChain Γ p q)) →
    ∀ x, (∀ o ∈ orbitalsIn Γ (PinSz Γ (orb Γ x).card),
      ∀ o' ∈ orbitalsIn Γ (PinSz Γ (orb Γ x).card), IsoRel o o') →
    IsPrimePow (orb Γ x).card

/-- **The intransitive ceiling at even n, at level 1⁺.** A fixed-point-free intransitive Oliver Γ
with m\*_iso(Γ) ≥ C(n,2)/4 forces n into E's first clause: a prime power a ∣ n, a < n, with
(a − 1)/(n − 1) ≥ 1/4. (Given `HypIsoStep2`.) -/
theorem iso_intrans_even (H : HypIsoStep2 V) {Γ : Subgroup (Perm V)} (hfp : FPF Γ)
    (hOl : ∃ p q : ℕ, p.Prime ∧ q.Prime ∧ Nonempty (Chain.OliverChain Γ p q))
    {x y : V} (hxy : orb Γ x ≠ orb Γ y)
    (h : (Fintype.card V : ℝ) * (Fintype.card V - 1) ≤ 8 * mIso Γ) :
    ∃ a, IsPrimePow a ∧ a ∣ Fintype.card V ∧ a < Fintype.card V ∧
      Fintype.card V - 1 ≤ 4 * (a - 1) := by
  -- the least orbit
  obtain ⟨x₀, -, hx₀⟩ := exists_min_image univ (fun z => (orb Γ z).card) ⟨x, mem_univ x⟩
  have hleast : ∀ z, (orb Γ x₀).card ≤ (orb Γ z).card := fun z => hx₀ z (mem_univ z)
  set a₁ := (orb Γ x₀).card
  have hn2 : 2 ≤ Fintype.card V := by
    have hd : Disjoint (orb Γ x) (orb Γ y) := by
      rw [disjoint_left]; intro z hz hz'
      exact hxy ((orb_eq_of_mem hz).symm.trans (orb_eq_of_mem hz'))
    have := card_le_card (subset_univ (orb Γ x ∪ orb Γ y))
    rw [card_union_of_disjoint hd, card_univ] at this
    have := card_pos.mpr ⟨x, self_mem_orb Γ x⟩
    have := card_pos.mpr ⟨y, self_mem_orb Γ y⟩
    omega
  have hnR : (2 : ℝ) ≤ Fintype.card V := by exact_mod_cast hn2
  -- Case B: an orbit of size ≥ 2a₁ is impossible
  have hsmall : ∀ z, (orb Γ z).card < 2 * a₁ := by
    intro z; by_contra hz; push Not at hz
    have hB := caseB hfp hleast hz
    have : (16 * mIso Γ : ℝ) ≤ ((Fintype.card V - 2 : ℕ) : ℝ) ^ 2 := by exact_mod_cast hB
    rw [Nat.cast_sub hn2] at this
    push_cast at this
    nlinarith
  -- Case A: every size class is closed
  have hb : ∀ z, mIso Γ ≤ Fs Γ z * (orb Γ z).card.choose 2 := by
    intro z
    apply mIso_le_size hfp z
    intro u v _
    have := hsmall z
    have := hleast u; have := hleast v
    omega
  obtain ⟨hall, hF3⟩ := iso_quarter hxy hb h
  set a := (orb Γ x).card
  set F := Fs Γ x
  have hclass : univ.filter (fun z => (orb Γ z).card = a) = univ := by
    ext z; simp [hall z]
  have hn : Fintype.card V = F * a := by
    rw [← card_univ, ← hclass, card_sizeClass]; rfl
  have ha1 : 1 ≤ a := card_pos.mpr ⟨x, self_mem_orb Γ x⟩
  have hF2 : 2 ≤ F := by
    have h1 : orb Γ x ∈ orbsSz Γ a := mem_image.mpr ⟨x, by simp [a], rfl⟩
    have h2 : orb Γ y ∈ orbsSz Γ a := mem_image.mpr ⟨y, by simp [a, hall y], rfl⟩
    have := card_le_card (insert_subset h1 (singleton_subset_iff.mpr h2))
    rw [card_pair hxy] at this; exact this
  have hnR' : (Fintype.card V : ℝ) = F * a := by rw [hn]; push_cast; ring
  have aR : (1 : ℝ) ≤ a := by exact_mod_cast ha1
  have FR : (2 : ℝ) ≤ F := by exact_mod_cast hF2
  have hca : (2 * a.choose 2 : ℝ) = a * (a - 1) := by rw [Nat.cast_choose_two]; ring
  have hcl : IsoClosed Γ (orbitalsIn Γ (PinSz Γ a)) := isoClosed_PinSz_gen (by
    intro u v _; have := hsmall x; have := hleast u; have := hleast v; omega)
  have hPin : (PinSz Γ a).card ≤ F * a.choose 2 := by
    unfold PinSz
    refine le_trans card_biUnion_le ?_
    rw [← smul_eq_mul]
    apply sum_le_card_nsmul
    intro O hO
    obtain ⟨z, hz, rfl⟩ := mem_image.mp hO
    rw [card_pairsIn, (mem_filter.mp hz).2]
  by_cases hone : ∀ o ∈ orbitalsIn Γ (PinSz Γ a), ∀ o' ∈ orbitalsIn Γ (PinSz Γ a), IsoRel o o'
  · have hpp := H.prime_pow Γ hfp hOl x hone
    refine ⟨a, hpp, ⟨F, by rw [hn, mul_comm]⟩, ?_, ?_⟩
    · rw [hn]; nlinarith
    · have hb' : (mIso Γ : ℝ) ≤ F * a.choose 2 := by exact_mod_cast hb x
      rw [hnR'] at h
      have hpos : (0 : ℝ) < F * a := by positivity
      have : (F * a : ℝ) - 1 ≤ 4 * (a - 1) := by nlinarith
      have e : ((Fintype.card V - 1 : ℕ) : ℝ) = F * a - 1 := by
        rw [Nat.cast_sub (by omega), hnR']; simp
      have e2 : ((4 * (a - 1) : ℕ) : ℝ) = 4 * (a - 1) := by
        rw [Nat.cast_mul, Nat.cast_sub ha1]; simp
      exact_mod_cast (show ((Fintype.card V - 1 : ℕ) : ℝ) ≤ ((4 * (a - 1) : ℕ) : ℝ) by
        rw [e, e2]; exact this)
  · exfalso
    push Not at hone
    obtain ⟨o, ho, o', ho', hno⟩ := hone
    -- the isomorphism class of o is a proper closed part
    set T := (orbitalsIn Γ (PinSz Γ a)).filter (fun q => IsoRel o q)
    have hTsub : T ⊆ orbitalsIn Γ (PinSz Γ a) := filter_subset _ _
    have hTiso : IsoClosed Γ T := by
      intro q hq q' hq' hrel
      obtain ⟨hqA, hoq⟩ := mem_filter.mp hq
      refine mem_filter.mpr ⟨hcl q hqA q' hq' hrel, ?_⟩
      obtain ⟨σ, rfl⟩ := hoq
      obtain ⟨τ, rfl⟩ := hrel
      exact ⟨τ * σ, by rw [img_mul]⟩
    have hTne : T.Nonempty := ⟨o, mem_filter.mpr ⟨ho, ⟨1, img_one _⟩⟩⟩
    have hproper : T ≠ orbitalsIn Γ (PinSz Γ a) := by
      intro heq
      have : o' ∈ T := heq ▸ ho'
      exact hno (mem_filter.mp this).2
    have hAo : orbitalsIn Γ (PinSz Γ a) ⊆ orbitals Γ := filter_subset _ _
    have hh := mIso_half Γ (NInv_of_isoClosed hAo hcl) hcl hTsub hTne
      (NInv_of_isoClosed (hTsub.trans hAo) hTiso) hTiso hproper
    have : (2 * mIso Γ : ℝ) ≤ F * a.choose 2 := by exact_mod_cast le_trans hh hPin
    rw [hnR'] at h
    have k : (F * a : ℝ) * (F * a - 1) ≤ (F * a) * (2 * (a - 1)) := by nlinarith
    have hpos : (0 : ℝ) < F * a := by positivity
    have k2 : (F * a : ℝ) - 1 ≤ 2 * (a - 1) := le_of_mul_le_mul_left k hpos
    nlinarith

/-! ## The ceiling at odd n -/

theorem card_PinSz_le (Γ : Subgroup (Perm V)) (x : V) :
    (PinSz Γ (orb Γ x).card).card ≤ Fs Γ x * (orb Γ x).card.choose 2 := by
  unfold PinSz
  refine le_trans card_biUnion_le ?_
  rw [← smul_eq_mul]
  apply sum_le_card_nsmul
  intro O hO
  obtain ⟨z, hz, rfl⟩ := mem_image.mp hO
  rw [card_pairsIn, (mem_filter.mp hz).2]

/-- **A closed size class either has prime-power size or halves the bound.** -/
theorem pp_or_half (H : HypIsoStep2 V) {Γ : Subgroup (Perm V)} (hfp : FPF Γ)
    (hOl : ∃ p q : ℕ, p.Prime ∧ q.Prime ∧ Nonempty (Chain.OliverChain Γ p q)) (x : V)
    (hcl : IsoClosed Γ (orbitalsIn Γ (PinSz Γ (orb Γ x).card))) :
    IsPrimePow (orb Γ x).card ∨ 2 * mIso Γ ≤ Fs Γ x * (orb Γ x).card.choose 2 := by
  set a := (orb Γ x).card
  by_cases hone : ∀ o ∈ orbitalsIn Γ (PinSz Γ a), ∀ o' ∈ orbitalsIn Γ (PinSz Γ a), IsoRel o o'
  · exact Or.inl (H.prime_pow Γ hfp hOl x hone)
  · right
    push Not at hone
    obtain ⟨o, ho, o', ho', hno⟩ := hone
    set T := (orbitalsIn Γ (PinSz Γ a)).filter (fun q => IsoRel o q)
    have hTsub : T ⊆ orbitalsIn Γ (PinSz Γ a) := filter_subset _ _
    have hTiso : IsoClosed Γ T := by
      intro q hq q' hq' hrel
      obtain ⟨hqA, hoq⟩ := mem_filter.mp hq
      refine mem_filter.mpr ⟨hcl q hqA q' hq' hrel, ?_⟩
      obtain ⟨σ, rfl⟩ := hoq
      obtain ⟨τ, rfl⟩ := hrel
      exact ⟨τ * σ, by rw [img_mul]⟩
    have hTne : T.Nonempty := ⟨o, mem_filter.mpr ⟨ho, ⟨1, img_one _⟩⟩⟩
    have hproper : T ≠ orbitalsIn Γ (PinSz Γ a) := by
      intro heq
      have : o' ∈ T := heq ▸ ho'
      exact hno (mem_filter.mp this).2
    have hAo : orbitalsIn Γ (PinSz Γ a) ⊆ orbitals Γ := filter_subset _ _
    exact le_trans (mIso_half Γ (NInv_of_isoClosed hAo hcl) hcl hTsub hTne
      (NInv_of_isoClosed (hTsub.trans hAo) hTiso) hTiso hproper) (card_PinSz_le Γ x)

/-- Two size classes contribute their √F's. -/
theorem two_classes (Γ : Subgroup (Perm V)) {u v : V} (huv : (orb Γ u).card ≠ (orb Γ v).card) :
    Real.sqrt (Fs Γ u) + Real.sqrt (Fs Γ v) ≤ W_iso Γ := by
  set Cu := univ.filter (fun w => (orb Γ w).card = (orb Γ u).card)
  set Cv := univ.filter (fun w => (orb Γ w).card = (orb Γ v).card)
  have hd : Disjoint Cu Cv := by
    rw [disjoint_left]; intro w hw hw'
    exact huv ((mem_filter.mp hw).2.symm.trans (mem_filter.mp hw').2)
  have : ∑ w ∈ Cu ∪ Cv, 1 / (Real.sqrt (Fs Γ w) * (orb Γ w).card) ≤ W_iso Γ :=
    sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun w _ _ => by positivity)
  rwa [sum_union hd, sizeClass_weight, sizeClass_weight] at this

theorem three_classes (Γ : Subgroup (Perm V)) {u v w : V} (h1 : (orb Γ u).card ≠ (orb Γ v).card)
    (h2 : (orb Γ u).card ≠ (orb Γ w).card) (h3 : (orb Γ v).card ≠ (orb Γ w).card) :
    Real.sqrt (Fs Γ u) + Real.sqrt (Fs Γ v) + Real.sqrt (Fs Γ w) ≤ W_iso Γ := by
  set Cu := univ.filter (fun z => (orb Γ z).card = (orb Γ u).card)
  set Cv := univ.filter (fun z => (orb Γ z).card = (orb Γ v).card)
  set Cw := univ.filter (fun z => (orb Γ z).card = (orb Γ w).card)
  have d1 : Disjoint Cu Cv := by
    rw [disjoint_left]; intro z hz hz'; exact h1 ((mem_filter.mp hz).2.symm.trans (mem_filter.mp hz').2)
  have d2 : Disjoint (Cu ∪ Cv) Cw := by
    rw [disjoint_left]; intro z hz hz'
    rcases mem_union.mp hz with hz | hz
    · exact h2 ((mem_filter.mp hz).2.symm.trans (mem_filter.mp hz').2)
    · exact h3 ((mem_filter.mp hz).2.symm.trans (mem_filter.mp hz').2)
  have : ∑ z ∈ Cu ∪ Cv ∪ Cw, 1 / (Real.sqrt (Fs Γ z) * (orb Γ z).card) ≤ W_iso Γ :=
    sum_le_sum_of_subset_of_nonneg (subset_univ _) (fun z _ _ => by positivity)
  rwa [sum_union d2, sum_union d1, sizeClass_weight, sizeClass_weight, sizeClass_weight] at this

theorem one_le_sqrt_Fs (Γ : Subgroup (Perm V)) (x : V) : 1 ≤ Real.sqrt (Fs Γ x) := by
  rw [Real.one_le_sqrt]; exact_mod_cast Fs_pos Γ x

/-- **Odd n, on size classes.** m\*_iso ≥ (3 − 2√2)·C(n,2) forces one size class of F ≤ 5, or
two size classes of one orbit each. -/
theorem iso_silver {Γ : Subgroup (Perm V)} {x y : V} (hxy : orb Γ x ≠ orb Γ y)
    (hb : ∀ z, mIso Γ ≤ Fs Γ z * (orb Γ z).card.choose 2)
    (h : (3 - 2 * Real.sqrt 2) * ((Fintype.card V : ℝ) * (Fintype.card V - 1)) ≤ 2 * mIso Γ) :
    ((∀ z, (orb Γ z).card = (orb Γ x).card) ∧ Fs Γ x ≤ 5) ∨
    (∃ w, (orb Γ w).card ≠ (orb Γ x).card ∧ Fs Γ x = 1 ∧ Fs Γ w = 1 ∧
      ∀ z, (orb Γ z).card = (orb Γ x).card ∨ (orb Γ z).card = (orb Γ w).card) := by
  have hlt := iso_lt_intrans hxy hb
  have hW0 : 0 ≤ W_iso Γ := sum_nonneg (fun _ _ => by positivity)
  have s2 := Real.sq_sqrt (show (0 : ℝ) ≤ 2 by norm_num)
  have s20 : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
  have hδ : 0 < 3 - 2 * Real.sqrt 2 := by nlinarith
  have hX : (0 : ℝ) < mIso Γ := by
    by_contra h0; push Not at h0
    have : (mIso Γ : ℝ) = 0 := le_antisymm h0 (by positivity)
    rw [this] at hlt h
    have : (0 : ℝ) < (Fintype.card V : ℝ) * (Fintype.card V - 1) := by nlinarith
    nlinarith
  -- W < 1 + √2, since (3 − 2√2)(1 + √2)² = 1
  have hW : W_iso Γ < 1 + Real.sqrt 2 := by
    by_contra hc; push Not at hc
    have h1 : (1 + Real.sqrt 2) ^ 2 ≤ W_iso Γ ^ 2 := pow_le_pow_left₀ (by positivity) hc 2
    have h2 : (3 - 2 * Real.sqrt 2) * (1 + Real.sqrt 2) ^ 2 = 1 := by nlinarith
    have : (Fintype.card V : ℝ) * (Fintype.card V - 1) ≤ 2 * mIso Γ * W_iso Γ ^ 2 := by
      calc (Fintype.card V : ℝ) * (Fintype.card V - 1)
          = (3 - 2 * Real.sqrt 2) * (1 + Real.sqrt 2) ^ 2 *
            ((Fintype.card V : ℝ) * (Fintype.card V - 1)) := by rw [h2, one_mul]
        _ ≤ 2 * mIso Γ * (1 + Real.sqrt 2) ^ 2 := by nlinarith
        _ ≤ 2 * mIso Γ * W_iso Γ ^ 2 := by nlinarith
    linarith
  -- √2 < 2, and 1 + √2 < √6 (since (1 + √2)² = 3 + 2√2 < 6, as 8 < 9)
  have hs2 : Real.sqrt 2 < 2 := by rw [Real.sqrt_lt' two_pos]; norm_num
  have sqF2 : ∀ a : V, 2 ≤ Fs Γ a → Real.sqrt 2 ≤ Real.sqrt (Fs Γ a) :=
    fun a ha => Real.sqrt_le_sqrt (by exact_mod_cast ha)
  by_cases hone : ∀ z, (orb Γ z).card = (orb Γ x).card
  · left
    refine ⟨hone, ?_⟩
    by_contra hc; push Not at hc
    have hw := (sizeClass_weight Γ x).symm.le.trans (sum_le_sum_of_subset_of_nonneg (subset_univ _)
      (fun w _ _ => by positivity) : _ ≤ W_iso Γ)
    have h6 : Real.sqrt 6 ≤ Real.sqrt (Fs Γ x) := Real.sqrt_le_sqrt (by exact_mod_cast hc)
    have h16 : 1 + Real.sqrt 2 < Real.sqrt 6 := by
      rw [Real.lt_sqrt (by positivity)]
      have : 2 * Real.sqrt 2 < 3 := by
        have : (2 * Real.sqrt 2) ^ 2 < 3 ^ 2 := by nlinarith
        exact lt_of_pow_lt_pow_left₀ 2 (by norm_num) this
      nlinarith
    have hWe : W_iso Γ = ∑ i, 1 / (Real.sqrt (Fs Γ i) * (orb Γ i).card) := rfl
    linarith
  · right
    push Not at hone
    obtain ⟨w, hw⟩ := hone
    have hF1 : ∀ a b : V, (orb Γ a).card ≠ (orb Γ b).card → Fs Γ a = 1 := by
      intro a b hab
      by_contra hc
      have := Fs_pos Γ a
      have := two_classes Γ hab
      have := sqF2 a (by omega)
      linarith [one_le_sqrt_Fs Γ b]
    refine ⟨w, hw, hF1 x w (Ne.symm hw), hF1 w x hw, fun z => ?_⟩
    by_contra hz; push Not at hz
    have := three_classes Γ hz.1 hz.2 (Ne.symm hw)
    linarith [one_le_sqrt_Fs Γ z, one_le_sqrt_Fs Γ x, one_le_sqrt_Fs Γ w]

/-- **The intransitive ceiling at odd n, at level 1⁺.** A fixed-point-free intransitive Oliver Γ
on an odd number n of points with m\*_iso(Γ) ≥ (3 − 2√2)·C(n,2) forces n into E: a prime power
a ∣ n, a < n, with (a − 1)/(n − 1) ≥ 3 − 2√2, or n = a + b with a, b prime powers whose C(a,2),
C(b,2) both exceed (3 − 2√2)·C(n,2). (Given `HypIsoStep2`.) -/
theorem iso_intrans_odd (H : HypIsoStep2 V) {Γ : Subgroup (Perm V)} (hfp : FPF Γ)
    (hOl : ∃ p q : ℕ, p.Prime ∧ q.Prime ∧ Nonempty (Chain.OliverChain Γ p q))
    (hodd : Fintype.card V % 2 = 1) {x y : V} (hxy : orb Γ x ≠ orb Γ y)
    (h : (3 - 2 * Real.sqrt 2) * ((Fintype.card V : ℝ) * (Fintype.card V - 1)) ≤ 2 * mIso Γ) :
    (∃ a, IsPrimePow a ∧ a ∣ Fintype.card V ∧ a < Fintype.card V ∧
      (3 - 2 * Real.sqrt 2) * ((Fintype.card V : ℝ) - 1) ≤ (a : ℝ) - 1) ∨
    (∃ a b, IsPrimePow a ∧ IsPrimePow b ∧ a + b = Fintype.card V ∧
      (3 - 2 * Real.sqrt 2) * ((Fintype.card V : ℝ) * (Fintype.card V - 1)) < a * ((a : ℝ) - 1) ∧
      (3 - 2 * Real.sqrt 2) * ((Fintype.card V : ℝ) * (Fintype.card V - 1)) < b * ((b : ℝ) - 1)) := by
  have s2 := Real.sq_sqrt (show (0 : ℝ) ≤ 2 by norm_num)
  have s20 : 0 ≤ Real.sqrt 2 := Real.sqrt_nonneg 2
  set δ := 3 - 2 * Real.sqrt 2 with hδdef
  -- 8δ > 1 (529 > 512) and 6δ > 1 (289 > 288)
  have h8 : 1 < 8 * δ := by
    have : 16 * Real.sqrt 2 < 23 := by
      have : (16 * Real.sqrt 2) ^ 2 < 23 ^ 2 := by nlinarith
      exact lt_of_pow_lt_pow_left₀ 2 (by norm_num) this
    rw [hδdef]; linarith
  have h6 : 1 < 6 * δ := by
    have : 12 * Real.sqrt 2 < 17 := by
      have : (12 * Real.sqrt 2) ^ 2 < 17 ^ 2 := by nlinarith
      exact lt_of_pow_lt_pow_left₀ 2 (by norm_num) this
    rw [hδdef]; linarith
  have hca : ∀ a : ℕ, (2 * a.choose 2 : ℝ) = a * (a - 1) := by
    intro a; rw [Nat.cast_choose_two]; ring
  obtain ⟨x₀, -, hx₀⟩ := exists_min_image univ (fun z => (orb Γ z).card) ⟨x, mem_univ x⟩
  have hleast : ∀ z, (orb Γ x₀).card ≤ (orb Γ z).card := fun z => hx₀ z (mem_univ z)
  set a₁ := (orb Γ x₀).card
  have hn2 : 2 ≤ Fintype.card V := by
    have hd : Disjoint (orb Γ x) (orb Γ y) := by
      rw [disjoint_left]; intro z hz hz'
      exact hxy ((orb_eq_of_mem hz).symm.trans (orb_eq_of_mem hz'))
    have := card_le_card (subset_univ (orb Γ x ∪ orb Γ y))
    rw [card_union_of_disjoint hd, card_univ] at this
    have := card_pos.mpr ⟨x, self_mem_orb Γ x⟩
    have := card_pos.mpr ⟨y, self_mem_orb Γ y⟩
    omega
  have hnR : (2 : ℝ) ≤ Fintype.card V := by exact_mod_cast hn2
  have hNpos : (0 : ℝ) < (Fintype.card V : ℝ) * (Fintype.card V - 1) := by nlinarith
  -- Case B is impossible: 16·m ≤ (n − 2)² < n(n − 1) < 8δ·n(n − 1) ≤ 16·m
  have hsmall : ∀ z, (orb Γ z).card < 2 * a₁ := by
    intro z; by_contra hz; push Not at hz
    have hB := caseB hfp hleast hz
    have : (16 * mIso Γ : ℝ) ≤ ((Fintype.card V - 2 : ℕ) : ℝ) ^ 2 := by exact_mod_cast hB
    rw [Nat.cast_sub hn2] at this
    push_cast at this
    nlinarith
  have h2gen : ∀ z, ∀ u v : V, orb Γ u ≠ orb Γ v →
      (orb Γ z).card < (orb Γ u).card + (orb Γ v).card := by
    intro z u v _; have := hsmall z; have := hleast u; have := hleast v; omega
  have hb : ∀ z, mIso Γ ≤ Fs Γ z * (orb Γ z).card.choose 2 := fun z => mIso_le_size hfp z (h2gen z)
  have hcl : ∀ z, IsoClosed Γ (orbitalsIn Γ (PinSz Γ (orb Γ z).card)) :=
    fun z => isoClosed_PinSz_gen (h2gen z)
  rcases iso_silver hxy hb h with ⟨hall, hF5⟩ | ⟨w, hw, hFx, hFw, hzz⟩
  · -- one size class of F ≤ 5 orbits; n odd makes F ≥ 3
    set a := (orb Γ x).card
    set F := Fs Γ x
    have hclass : univ.filter (fun z => (orb Γ z).card = a) = univ := by
      ext z; simp [hall z]
    have hn : Fintype.card V = F * a := by
      rw [← card_univ, ← hclass, card_sizeClass]; rfl
    have ha1 : 1 ≤ a := card_pos.mpr ⟨x, self_mem_orb Γ x⟩
    have hF2 : 2 ≤ F := by
      have h1 : orb Γ x ∈ orbsSz Γ a := mem_image.mpr ⟨x, by simp [a], rfl⟩
      have h2 : orb Γ y ∈ orbsSz Γ a := mem_image.mpr ⟨y, by simp [a, hall y], rfl⟩
      have := card_le_card (insert_subset h1 (singleton_subset_iff.mpr h2))
      rw [card_pair hxy] at this; exact this
    have hF3 : 3 ≤ F := by
      by_contra hc
      have : F = 2 := by omega
      rw [hn, this] at hodd; omega
    have hnR' : (Fintype.card V : ℝ) = F * a := by rw [hn]; push_cast; ring
    have aR : (1 : ℝ) ≤ a := by exact_mod_cast ha1
    have FR : (3 : ℝ) ≤ F := by exact_mod_cast hF3
    have hpos : (0 : ℝ) < F * a := by positivity
    rcases pp_or_half H hfp hOl x (hcl x) with hpp | hh
    · left
      refine ⟨a, hpp, ⟨F, by rw [hn, mul_comm]⟩, by rw [hn]; nlinarith, ?_⟩
      have hb' : (mIso Γ : ℝ) ≤ F * a.choose 2 := by exact_mod_cast hb x
      have := hca a
      rw [hnR'] at h ⊢
      have k : (F * a : ℝ) * (δ * (F * a - 1)) ≤ (F * a) * (a - 1) := by nlinarith
      exact le_of_mul_le_mul_left k hpos
    · exfalso
      have : (2 * mIso Γ : ℝ) ≤ F * a.choose 2 := by exact_mod_cast hh
      have := hca a
      rw [hnR'] at h
      have k : (F * a : ℝ) * (2 * δ * (F * a - 1)) ≤ (F * a) * (a - 1) := by nlinarith
      have k2 : 2 * δ * ((F : ℝ) * a - 1) ≤ a - 1 := le_of_mul_le_mul_left k hpos
      -- (2δF − 1)·a ≤ 2δ − 1 < 0, but 2δF ≥ 6δ > 1
      have hδ1 : 2 * δ < 1 := by nlinarith
      nlinarith
  · -- two size classes, each one orbit
    set a := (orb Γ x).card
    set b := (orb Γ w).card
    have hcx : univ.filter (fun z => (orb Γ z).card = a) ∪
        univ.filter (fun z => (orb Γ z).card = b) = univ := by
      ext z; simp only [mem_union, mem_filter, mem_univ, true_and, iff_true]; exact hzz z
    have hd : Disjoint (univ.filter (fun z => (orb Γ z).card = a))
        (univ.filter (fun z => (orb Γ z).card = b)) := by
      rw [disjoint_left]; intro z hz hz'
      exact hw ((mem_filter.mp hz').2.symm.trans (mem_filter.mp hz).2)
    have hn : a + b = Fintype.card V := by
      have := card_union_of_disjoint hd
      rw [hcx, card_univ, card_sizeClass, card_sizeClass] at this
      have e1 : (orbsSz Γ a).card = 1 := hFx
      have e2 : (orbsSz Γ b).card = 1 := hFw
      rw [e1, e2] at this; omega
    have hax : mIso Γ ≤ a.choose 2 := by have := hb x; rwa [hFx, one_mul] at this
    have hbw : mIso Γ ≤ b.choose 2 := by have := hb w; rwa [hFw, one_mul] at this
    have hnR' : (Fintype.card V : ℝ) = (a + b : ℕ) := by rw [hn]
    have hX : (0 : ℝ) < mIso Γ := by
      have : 0 < δ := by linarith
      nlinarith
    have ea := hca a
    have eb := hca b
    rcases pp_or_half H hfp hOl x (hcl x) with hpx | hhx
    · rcases pp_or_half H hfp hOl w (hcl w) with hpw | hhw
      · right
        refine ⟨a, b, hpx, hpw, hn, ?_, ?_⟩
        · have h1 : (2 * mIso Γ : ℝ) ≤ 2 * a.choose 2 := by exact_mod_cast Nat.mul_le_mul_left 2 hax
          have hle : δ * ((Fintype.card V : ℝ) * (Fintype.card V - 1)) ≤ a * ((a : ℝ) - 1) := by
            linarith
          refine lt_of_le_of_ne hle ?_
          intro heq
          have hN0 : Fintype.card V * (Fintype.card V - 1) ≠ 0 := by
            have : 1 ≤ Fintype.card V - 1 := by omega
            positivity
          apply silver_irr hN0 (M := 2 * a.choose 2)
          rw [Nat.cast_mul, Nat.cast_sub (by omega)]; push_cast; rw [heq, ← ea]
        · have h1 : (2 * mIso Γ : ℝ) ≤ 2 * b.choose 2 := by exact_mod_cast Nat.mul_le_mul_left 2 hbw
          have hle : δ * ((Fintype.card V : ℝ) * (Fintype.card V - 1)) ≤ b * ((b : ℝ) - 1) := by
            linarith
          refine lt_of_le_of_ne hle ?_
          intro heq
          have hN0 : Fintype.card V * (Fintype.card V - 1) ≠ 0 := by
            have : 1 ≤ Fintype.card V - 1 := by omega
            positivity
          apply silver_irr hN0 (M := 2 * b.choose 2)
          rw [Nat.cast_mul, Nat.cast_sub (by omega)]; push_cast; rw [heq, ← eb]
      · exfalso
        rw [hFw, one_mul] at hhw
        have h4 : 4 * (mIso Γ : ℝ) ≤ b * ((b : ℝ) - 1) := by
          have : (2 * mIso Γ : ℝ) ≤ b.choose 2 := by exact_mod_cast hhw
          linarith
        have h2' : 2 * (mIso Γ : ℝ) ≤ a * ((a : ℝ) - 1) := by
          have : (mIso Γ : ℝ) ≤ a.choose 2 := by exact_mod_cast hax
          linarith
        have := two_orbit_strict hX h4 h2'
        rw [add_comm b a, ← hnR'] at this
        have key := three_sub_two_sqrt_two
        nlinarith
    · exfalso
      rw [hFx, one_mul] at hhx
      have h4 : 4 * (mIso Γ : ℝ) ≤ a * ((a : ℝ) - 1) := by
        have : (2 * mIso Γ : ℝ) ≤ a.choose 2 := by exact_mod_cast hhx
        linarith
      have h2' : 2 * (mIso Γ : ℝ) ≤ b * ((b : ℝ) - 1) := by
        have : (mIso Γ : ℝ) ≤ b.choose 2 := by exact_mod_cast hbw
        linarith
      have := two_orbit_strict hX h4 h2'
      rw [← hnR'] at this
      have key := three_sub_two_sqrt_two
      nlinarith

end IsoStep3
