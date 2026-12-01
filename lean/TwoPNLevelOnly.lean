import TwoPNLevel

/-!
# `burnside-ring-view.md` §7.6: the N-level Proposition at n = 2p, "only if" direction

A counterexample 𝓧 to L(k) gives a feasible N-level system at budget p(p − 1) < p²
(`nlevel_only_if`). In the system:
* U₁ and U₂ see {A};
* U₃ sees 𝓧 on its difference orbitals C_δ;
* M and O lie in no complex.

With `TwoPNLevel.nlevel_if` this gives the Proposition: the system on U₁, U₂, U₃ is infeasible
below p² **iff** L(k) holds (`nlevel_iff`).

The one group-theoretic input is the caveat the note raised at §7.6: **N(U₃) acts on the C_δ
only through multipliers** (`norm_C`). An element σ of N(U₃) fixes M, since M is U₃'s only
orbital of size p. So σ permutes the blocks {(0, z), (1, z)} through a map τ. Conjugating the
translation by σ gives an element of U₃, which shifts blocks by a constant c (`k3_shift`), so
τ(z + 1) = τ(z) + c and τ is affine. Hence σ(C_δ) = C_{cδ}.
-/

namespace TwoPNLevel
open Finset Equiv Classical Evasive TwoPGroups TwoPK1 TwoPK2

variable {p : ℕ} [Fact p.Prime]

/-! ## |C_δ| = 4p -/

theorem C_sub (δ : ZMod p) : C δ ⊆ (univ : Finset (ZMod 2 × ZMod 2 × ZMod p)).image
    (fun t => s((t.1, t.2.2), (t.2.1, t.2.2 + δ))) := by
  intro e he
  obtain ⟨g, hg, rfl⟩ := Upper.mem_orbit2.mp he
  obtain ⟨c, hc⟩ := k3_shift g hg
  refine mem_image.mpr ⟨((g (0, 0)).1, (g (0, δ)).1, c), mem_univ _, ?_⟩
  rw [Sym2.map_mk]
  have h1 : g ((0 : ZMod 2), (0 : ZMod p)) = ((g (0, 0)).1, c) := by
    ext; rfl; rw [hc]; simp
  have h2 : g ((0 : ZMod 2), δ) = ((g (0, δ)).1, c + δ) := by
    ext; rfl; rw [hc]; ring
  rw [h1, h2]

theorem card_C_le (δ : ZMod p) : (C δ).card ≤ 4 * p := by
  have := (card_le_card (C_sub δ)).trans card_image_le
  simp only [card_univ, Fintype.card_prod, ZMod.card] at this
  linarith

/-! ## The normaliser of U₃ acts on the C_δ by multipliers -/

theorem card_M_pos : 0 < (Mset p).card :=
  card_pos.mpr ⟨s((0, 0), (1, 0)), by
    simp only [Mset, mem_filter, mem_univ, true_and]
    exact ⟨_, _, rfl, zero_ne_one, rfl⟩⟩

/-- σ ∈ N(U₃) fixes M. -/
theorem norm_M {σ : Perm (V p)} (hσ : σ ∈ Subgroup.normalizer ((U3 p : Set (Perm (V p)))))
    (hp2 : p ≠ 2) : Upper.img σ (Mset p) = Mset p := by
  have hMo : Mset p ∈ orbitals (U3 p) := by
    rw [← TwoPLadder3.k3_orbit_M]
    unfold orbitals
    refine mem_image.mpr ⟨_, ?_, rfl⟩
    simp only [mem_filter, mem_univ, true_and, Sym2.mk_isDiag_iff]
    intro h; have := congrArg Prod.fst h; simp at this
  have ho := Upper.normalizer_sub_Nstar (U3 p) hσ _ hMo
  rcases TwoPLadder3.k3_orbital_cases ho with h | ⟨a, b, x, δ, hδ, h⟩
  · exact h
  · exfalso
    rw [C_eq_of hδ] at h
    have h1 : (Upper.img σ (Mset p)).card = (Mset p).card :=
      card_image_of_injective _ (Sym2.map.injective σ.injective)
    have h2 := card_C hδ hp2
    rw [← h, h1] at h2
    have := card_M (p := p)
    have := card_M_pos (p := p)
    omega

/-- σ ∈ N(U₃) sends the two points of a block to one block. -/
theorem norm_block {σ : Perm (V p)} (hσ : σ ∈ Subgroup.normalizer ((U3 p : Set (Perm (V p)))))
    (hp2 : p ≠ 2) (e : ZMod 2) (z : ZMod p) : (σ (e, z)).2 = (σ (0, z)).2 := by
  have hm : s(((0 : ZMod 2), z), (1, z)) ∈ Mset p := by
    simp only [Mset, mem_filter, mem_univ, true_and]; exact ⟨_, _, rfl, zero_ne_one, rfl⟩
  have : Sym2.map σ s(((0 : ZMod 2), z), (1, z)) ∈ Upper.img σ (Mset p) := mem_image_of_mem _ hm
  rw [norm_M hσ hp2, Sym2.map_mk] at this
  simp only [Mset, mem_filter, mem_univ, true_and] at this
  obtain ⟨u, v, huv, -, h2⟩ := this
  have : (σ (0, z)).2 = (σ (1, z)).2 := by
    rcases Sym2.eq_iff.mp huv with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
    · exact h2
    · exact h2.symm
  fin_cases e
  · rfl
  · exact this.symm

/-- The block map is affine: τ(z) = τ(0) + c·z. -/
theorem norm_affine {σ : Perm (V p)} (hσ : σ ∈ Subgroup.normalizer ((U3 p : Set (Perm (V p)))))
    (hp2 : p ≠ 2) : ∃ c : ZMod p, ∀ e z, (σ (e, z)).2 = (σ (0, 0)).2 + c * z := by
  have hconj : σ * tr 1 * σ⁻¹ ∈ U3 p := (Subgroup.mem_normalizer_iff.mp hσ (tr 1)).mp (tr_mem 1)
  obtain ⟨c, hc⟩ := k3_shift _ hconj
  refine ⟨c, fun e z => ?_⟩
  rw [norm_block hσ hp2 e z]
  have step : ∀ w : ZMod p, (σ (0, w + 1)).2 = (σ (0, w)).2 + c := by
    intro w
    have := hc (σ (0, w))
    simp only [Perm.mul_apply] at this
    rw [show σ⁻¹ (σ ((0 : ZMod 2), w)) = (0, w) from by simp, tr_apply'] at this
    exact this
  have hn : ∀ n : ℕ, (σ (0, (n : ZMod p))).2 = (σ (0, 0)).2 + c * n := by
    intro n; induction n with
    | zero => simp
    | succ n ih => push_cast; rw [step, ih]; ring
  have := hn z.val
  rwa [ZMod.natCast_zmod_val] at this

/-- **N(U₃) acts on the C_δ by multipliers.** -/
theorem norm_C {σ : Perm (V p)} (hσ : σ ∈ Subgroup.normalizer ((U3 p : Set (Perm (V p)))))
    (hp2 : p ≠ 2) : ∃ c : (ZMod p)ˣ, ∀ δ : ZMod p, δ ≠ 0 →
      Upper.img σ (C δ) = C ((c : ZMod p) * δ) := by
  obtain ⟨c, hc⟩ := norm_affine hσ hp2
  have hc0 : c ≠ 0 := by
    intro h0
    -- then (0,0), (0,1), (1,0) ... all land in one block; three distinct points, two values of .1
    have hp3 : 3 ≤ p := by have := (Fact.out : p.Prime).two_le; omega
    have h01 : (1 : ZMod p) ≠ 0 := one_ne_zero
    have key : ∀ e z, (σ (e, z)).2 = (σ (0, 0)).2 := fun e z => by rw [hc, h0, zero_mul, add_zero]
    have hpts : ((0 : ZMod 2), (0 : ZMod p)) ≠ (0, 1) ∧ ((0 : ZMod 2), (0 : ZMod p)) ≠ (1, 0) ∧
        ((0 : ZMod 2), (1 : ZMod p)) ≠ (1, 0) := by
      refine ⟨fun h => h01 (congrArg Prod.snd h).symm, fun h => by simpa using congrArg Prod.fst h,
        fun h => by simpa using congrArg Prod.fst h⟩
    have i1 := σ.injective.ne hpts.1
    have i2 := σ.injective.ne hpts.2.1
    have i3 := σ.injective.ne hpts.2.2
    have k1 := key 0 1; have k2 := key 1 0
    -- three points of V p with equal second coordinates and pairwise distinct: impossible
    have f1 : (σ (0, 0)).1 ≠ (σ (0, 1)).1 := fun h => i1 (Prod.ext h k1.symm)
    have f2 : (σ (0, 0)).1 ≠ (σ (1, 0)).1 := fun h => i2 (Prod.ext h k2.symm)
    have f3 : (σ (0, 1)).1 ≠ (σ (1, 0)).1 := fun h => i3 (Prod.ext h (k1.trans k2.symm))
    revert f1 f2 f3
    generalize (σ (0, 0)).1 = x; generalize (σ (0, 1)).1 = y; generalize (σ (1, 0)).1 = w
    revert x y w; decide
  refine ⟨Units.mk0 c hc0, fun δ hδ => ?_⟩
  rw [Units.val_mk0]
  have hcδ : c * δ ≠ 0 := mul_ne_zero hc0 hδ
  -- img σ (C δ) is a U₃-orbital other than M, containing an edge of C (cδ)
  have ho := Upper.normalizer_sub_Nstar (U3 p) hσ _ (C_mem_orbitals hδ)
  have hedge : Sym2.map σ s(((0 : ZMod 2), (0 : ZMod p)), (0, δ)) ∈ Upper.img σ (C δ) :=
    mem_image_of_mem _ (Upper.self_mem_orbit2 _)
  have hedge' : Sym2.map σ s(((0 : ZMod 2), (0 : ZMod p)), (0, δ)) ∈ C (c * δ) := by
    rw [Sym2.map_mk]
    have e1 : σ ((0 : ZMod 2), (0 : ZMod p)) = ((σ (0, 0)).1, (σ (0, 0)).2) := rfl
    have e2 : σ ((0 : ZMod 2), δ) = ((σ (0, δ)).1, (σ (0, 0)).2 + c * δ) := by
      ext; rfl; rw [hc]
    rw [e1, e2, ← C_eq_of hcδ]
    exact Upper.self_mem_orbit2 _
  by_contra hne
  exact disjoint_left.mp (Upper.orbitals_disj ho (C_mem_orbitals hcδ) hne) hedge hedge'

/-! ## Facts used by the construction -/

theorem orbital_nonempty {W : Type*} [Fintype W] [DecidableEq W] {Γ : Subgroup (Perm W)}
    {o : Finset (Sym2 W)} (ho : o ∈ orbitals Γ) : o.Nonempty := by
  obtain ⟨e, -, rfl⟩ := mem_image.mp ho
  exact ⟨e, Upper.self_mem_orbit2 e⟩

/-- Two orbitals sharing a pair are equal. -/
theorem orbital_eq_of_mem {W : Type*} [Fintype W] [DecidableEq W] {Γ : Subgroup (Perm W)}
    {o o' : Finset (Sym2 W)} (ho : o ∈ orbitals Γ) (ho' : o' ∈ orbitals Γ) {e : Sym2 W}
    (he : e ∈ o) (he' : e ∈ o') : o = o' := by
  by_contra hne
  exact disjoint_left.mp (Upper.orbitals_disj ho ho' hne) he he'

/-- No σ carries A into X: A contains an odd cycle inside one class. -/
theorem img_A_not_sub_X (hodd : p % 2 = 1) (σ : Perm (V p)) :
    ¬ Upper.img σ (Aset p) ⊆ Xset p := by
  intro h
  apply cycle_not_of (hodd := hodd)
  exact ⟨σ, h⟩
where
  cycle_not_of (hodd : p % 2 = 1) : ¬ (TwoPKpp.subX p).mem (Aset p) :=
    TwoPKpp.cycle_not hodd (δ := 1) TwoPKpp.A_cycle

/-- An A-edge of C_δ. -/
theorem C_A_edge {δ : ZMod p} (hδ : δ ≠ 0) :
    s(((0 : ZMod 2), (0 : ZMod p)), (0, δ)) ∈ C δ ∩ Aset p := by
  refine mem_inter.mpr ⟨Upper.self_mem_orbit2 _, ?_⟩
  simp only [Aset, mem_filter, mem_univ, true_and]
  exact ⟨_, _, rfl, fun h => hδ (congrArg Prod.snd h).symm, rfl⟩

/-- A cross edge of C_δ. -/
theorem C_cross_edge {δ : ZMod p} (hδ : δ ≠ 0) :
    s(((0 : ZMod 2), (0 : ZMod p)), (1, δ)) ∈ C δ := by
  have := TwoPLadder3.k3_all (p := p) (a := 0) (b := 0) (x := 0) hδ 0 1 0
  simp only [zero_add] at this
  exact this

theorem not_sub_A_of_k3 {o : Finset (Sym2 (V p))} (ho : o ∈ orbitals (U3 p)) : ¬ o ⊆ Aset p := by
  intro h
  rcases TwoPLadder3.k3_orbital_cases ho with rfl | ⟨a, b, x, δ, hδ, rfl⟩
  · have hm : s(((0 : ZMod 2), (0 : ZMod p)), (1, 0)) ∈ Mset p := by
      simp only [Mset, mem_filter, mem_univ, true_and]; exact ⟨_, _, rfl, zero_ne_one, rfl⟩
    have := h hm
    simp only [Aset, mem_filter, mem_univ, true_and] at this
    obtain ⟨u, v, huv, -, h1⟩ := this
    rcases Sym2.eq_iff.mp huv with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;>
      first | exact absurd h1 zero_ne_one | exact absurd h1 one_ne_zero
  · rw [C_eq_of hδ] at h
    have := h (C_cross_edge hδ)
    simp only [Aset, mem_filter, mem_univ, true_and] at this
    obtain ⟨u, v, huv, -, h1⟩ := this
    rcases Sym2.eq_iff.mp huv with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;>
      first | exact absurd h1 zero_ne_one | exact absurd h1 one_ne_zero

theorem sh_add {k : ℕ} (a b : ZMod k) (S : Finset (ZMod k)) :
    CycGood.sh a (CycGood.sh b S) = CycGood.sh (b + a) S := by
  unfold CycGood.sh; rw [image_image]; congr 1; funext x; simp [add_assoc]

theorem sh_mem {k : ℕ} [NeZero k] {𝓧 : Finset (Finset (ZMod k))} (h : CycGood.InvCx 𝓧) (m : ℕ) :
    ∀ S ∈ 𝓧, CycGood.sh (m : ZMod k) S ∈ 𝓧 := by
  induction m with
  | zero => intro S hS; simpa [CycGood.sh] using hS
  | succ m ih =>
    intro S hS
    have := h.inv _ (ih S hS)
    rwa [sh_add, show ((m : ZMod k) + 1) = ((m + 1 : ℕ) : ZMod k) by push_cast; ring] at this

/-! ## The construction -/

section Construction
variable {k : ℕ} [NeZero k] {g : (ZMod p)ˣ}

/-- The system built from a counterexample 𝓧 to L(k). -/
def Fsys (g : (ZMod p)ˣ) (k : ℕ) [NeZero k] (𝓧 : Finset (Finset (ZMod k)))
    (G : Finset (Sym2 (V p))) : Prop :=
  G = Aset p ∨ ∃ T ∈ 𝓧, G = T.biUnion (φ g k)

/-- The pair s((0,0),(0, g^j)) of A lies in φ j. -/
theorem φ_A_edge (j : ZMod k) :
    s(((0 : ZMod 2), (0 : ZMod p)), (0, ((g ^ j.val : (ZMod p)ˣ) : ZMod p))) ∈ φ g k j ∩ Aset p :=
  C_A_edge (unit_ne_zero _)

/-- If A lies inside ⋃_{j ∈ T} φ j, then T is everything. -/
theorem T_univ_of_A (hk : g ^ k = -1) (hord : orderOf g = 2 * k) {T : Finset (ZMod k)}
    (h : Aset p ⊆ T.biUnion (φ g k)) : T = univ := by
  refine eq_univ_of_forall (fun j => ?_)
  have he := φ_A_edge (g := g) j
  obtain ⟨j', hj', hj'e⟩ := mem_biUnion.mp (h (mem_inter.mp he).2)
  have := orbital_eq_of_mem (φ_mem j) (φ_mem j') (mem_inter.mp he).1 hj'e
  rw [φ_inj hk hord this]; exact hj'

/-- **The faces at U₁ and U₂**: in a group with A as an orbital, the only face is {A}. -/
theorem face_A {Γ : Subgroup (Perm (V p))} (hA : Aset p ∈ orbitals Γ) (hk : g ^ k = -1)
    (hord : orderOf g = 2 * k) {𝓧 : Finset (Finset (ZMod k))} (hX : CycGood.InvCx 𝓧)
    {S : Finset (Finset (Sym2 (V p)))} (hS : S ⊆ orbitals Γ) (hne : S.Nonempty)
    (hF : Fsys g k 𝓧 (S.biUnion id)) : S = {Aset p} := by
  rcases hF with h | ⟨T, hT, h⟩
  · refine eq_singleton_iff_unique_mem.mpr ⟨?_, fun o ho => ?_⟩
    · obtain ⟨o, ho⟩ := hne
      obtain ⟨e, he⟩ := orbital_nonempty (hS ho)
      have : e ∈ Aset p := h ▸ mem_biUnion.mpr ⟨o, ho, he⟩
      rwa [orbital_eq_of_mem (hS ho) hA he this] at ho
    · obtain ⟨e, he⟩ := orbital_nonempty (hS ho)
      have : e ∈ Aset p := h ▸ mem_biUnion.mpr ⟨o, ho, he⟩
      exact orbital_eq_of_mem (hS ho) hA he this
  · exfalso
    obtain ⟨j, hj⟩ := hX.ne T hT
    have he := φ_A_edge (g := g) j
    have : _ ∈ S.biUnion id := h ▸ mem_biUnion.mpr ⟨j, hj, (mem_inter.mp he).1⟩
    obtain ⟨o, ho, heo⟩ := mem_biUnion.mp this
    have hoA := orbital_eq_of_mem (hS ho) hA heo (mem_inter.mp he).2
    subst hoA
    have hsub : Aset p ⊆ T.biUnion (φ g k) := fun e he' => h ▸ mem_biUnion.mpr ⟨_, ho, he'⟩
    exact hX.proper (T_univ_of_A hk hord hsub ▸ hT)

theorem face_A_iff {Γ : Subgroup (Perm (V p))} (hA : Aset p ∈ orbitals Γ) (hk : g ^ k = -1)
    (hord : orderOf g = 2 * k) {𝓧 : Finset (Finset (ZMod k))} (hX : CycGood.InvCx 𝓧)
    {S : Finset (Finset (Sym2 (V p)))} (hS : S ⊆ orbitals Γ) (hne : S.Nonempty) :
    Fsys g k 𝓧 (S.biUnion id) ↔ S = {Aset p} := by
  constructor
  · exact face_A hA hk hord hX hS hne
  · rintro rfl; left; simp

/-- **U₁ and U₂ are satisfied**: their complex is {A}, fixed by the normaliser. -/
theorem ncx_A {Γ : Subgroup (Perm (V p))} (hp4 : p % 4 = 3) (hA : Aset p ∈ orbitals Γ)
    (hrest : ∀ o ∈ orbitals Γ, o ≠ Aset p → o ⊆ Xset p) (hk : g ^ k = -1)
    (hord : orderOf g = 2 * k) {𝓧 : Finset (Finset (ZMod k))} (hX : CycGood.InvCx 𝓧) :
    NCx (Fsys g k 𝓧) Γ := by
  refine ⟨?_, ?_, ?_⟩
  · intro S hS T hTS hTne hF
    rw [face_A_iff hA hk hord hX hS (hTne.mono hTS)] at hF
    subst hF
    rw [face_A_iff hA hk hord hX (hTS.trans hS) hTne]
    exact (subset_singleton_iff.mp hTS).resolve_left hTne.ne_empty
  · intro σ hσ S hS hF
    have hne : S.Nonempty := by
      rcases hF with h | ⟨T, hT, h⟩
      · by_contra h0; rw [not_nonempty_iff_eq_empty] at h0; subst h0
        simp at h; exact (orbital_nonempty hA).ne_empty h.symm
      · by_contra h0; rw [not_nonempty_iff_eq_empty] at h0; subst h0
        obtain ⟨j, hj⟩ := hX.ne T hT
        have := (mem_inter.mp (φ_A_edge (g := g) j)).1
        have : _ ∈ (∅ : Finset (Finset (Sym2 (V p)))).biUnion id := h ▸ mem_biUnion.mpr ⟨j, hj, this⟩
        simp at this
    rw [face_A hA hk hord hX hS hne hF]
    left
    simp only [singleton_biUnion, id]
    have ho := Upper.normalizer_sub_Nstar Γ hσ _ hA
    by_contra hne'
    exact img_A_not_sub_X (by omega) σ (hrest _ ho hne')
  · unfold chiN
    have hset : (orbitals Γ).powerset.filter (fun S => S.Nonempty ∧ Fsys g k 𝓧 (S.biUnion id)) =
        {{Aset p}} := by
      ext S
      simp only [mem_filter, mem_powerset, mem_singleton]
      constructor
      · rintro ⟨hS, hne, hF⟩; exact face_A hA hk hord hX hS hne hF
      · rintro rfl
        exact ⟨singleton_subset_iff.mpr hA, singleton_nonempty _, by left; simp⟩
    rw [hset]; simp

/-- At U₃ the faces are exactly the images of 𝓧. -/
theorem face_K3 {𝓧 : Finset (Finset (ZMod k))}
    {S : Finset (Finset (Sym2 (V p)))} (hS : S ⊆ orbitals (U3 p)) (hne : S.Nonempty)
    (hF : Fsys g k 𝓧 (S.biUnion id)) : ∃ T ∈ 𝓧, S = T.image (φ g k) := by
  rcases hF with h | ⟨T, hT, h⟩
  · exfalso
    obtain ⟨o, ho⟩ := hne
    exact not_sub_A_of_k3 (hS ho) (fun e he => h ▸ mem_biUnion.mpr ⟨o, ho, he⟩)
  · refine ⟨T, hT, ?_⟩
    ext o
    simp only [mem_image]
    constructor
    · intro ho
      obtain ⟨e, he⟩ := orbital_nonempty (hS ho)
      have : e ∈ T.biUnion (φ g k) := h ▸ mem_biUnion.mpr ⟨o, ho, he⟩
      obtain ⟨j, hj, hje⟩ := mem_biUnion.mp this
      exact ⟨j, hj, orbital_eq_of_mem (φ_mem j) (hS ho) hje he⟩
    · rintro ⟨j, hj, rfl⟩
      obtain ⟨e, he⟩ := orbital_nonempty (φ_mem (g := g) j)
      have : e ∈ S.biUnion id := h ▸ mem_biUnion.mpr ⟨j, hj, he⟩
      obtain ⟨o, ho, heo⟩ := mem_biUnion.mp this
      rwa [orbital_eq_of_mem (hS ho) (φ_mem j) heo he] at ho

/-- **U₃ is satisfied**: its complex is 𝓧, carried by φ. -/
theorem ncx_K3 (hp4 : p % 4 = 3) (hk : g ^ k = -1) (hord : orderOf g = 2 * k)
    (hgen : ∀ x : (ZMod p)ˣ, x ∈ Subgroup.zpowers g) {𝓧 : Finset (Finset (ZMod k))}
    (hX : CycGood.InvCx 𝓧) (hchi : CycGood.chi 𝓧 = 1) : NCx (Fsys g k 𝓧) (U3 p) := by
  have hinj := φ_inj hk hord
  have hsubO : ∀ T : Finset (ZMod k), T.image (φ g k) ⊆ orbitals (U3 p) := by
    intro T o ho; obtain ⟨j, -, rfl⟩ := mem_image.mp ho; exact φ_mem j
  refine ⟨?_, ?_, ?_⟩
  · intro S hS S' hS' hne hF
    obtain ⟨T, hT, rfl⟩ := face_K3 hS (by
      obtain ⟨o, ho⟩ := hne; exact ⟨o, hS' ho⟩) hF
    set T' := T.filter (fun j => φ g k j ∈ S')
    have hT'S : T'.image (φ g k) = S' := by
      ext o; simp only [mem_image, mem_filter, T']
      constructor
      · rintro ⟨j, ⟨-, hj⟩, rfl⟩; exact hj
      · intro ho
        obtain ⟨j, hj, rfl⟩ := mem_image.mp (hS' ho)
        exact ⟨j, ⟨hj, ho⟩, rfl⟩
    right
    refine ⟨T', hX.down T hT T' (filter_subset _ _) ?_, ?_⟩
    · obtain ⟨o, ho⟩ := hne
      obtain ⟨j, hj, rfl⟩ := mem_image.mp (hS' ho)
      exact ⟨j, mem_filter.mpr ⟨hj, ho⟩⟩
    · rw [← hT'S, biUnion_image_φ]
  · intro σ hσ S hS hF
    have hne : S.Nonempty := by
      by_contra h0; rw [not_nonempty_iff_eq_empty] at h0; subst h0
      rcases hF with h | ⟨T, hT, h⟩
      · simp at h; exact (Finset.nonempty_iff_ne_empty.mp
          ⟨_, (mem_inter.mp (C_A_edge (p := p) (δ := 1) one_ne_zero)).2⟩) h.symm
      · obtain ⟨j, hj⟩ := hX.ne T hT
        have := (mem_inter.mp (φ_A_edge (g := g) j)).1
        have : _ ∈ (∅ : Finset (Finset (Sym2 (V p)))).biUnion id := h ▸ mem_biUnion.mpr ⟨j, hj, this⟩
        simp at this
    obtain ⟨T, hT, rfl⟩ := face_K3 hS hne hF
    obtain ⟨c, hc⟩ := norm_C hσ (by omega)
    obtain ⟨m, hm⟩ := mem_powers_iff_mem_zpowers.mpr (hgen c)
    simp only at hm
    right
    refine ⟨CycGood.sh (m : ZMod k) T, sh_mem hX m T hT, ?_⟩
    rw [biUnion_image_φ, biUnion_image, CycGood.sh, image_biUnion]
    refine biUnion_congr rfl (fun j _ => ?_)
    show Upper.img σ (φ g k j) = φ g k (j + m)
    unfold φ Cpow
    rw [hc _ (unit_ne_zero _), ← hm, ← Units.val_mul, ← pow_add]
    have : (j + (m : ZMod k)).val = (m + j.val) % k := by
      rw [ZMod.val_add, ZMod.val_natCast, Nat.add_mod_mod, add_comm]
    rw [this]
    exact Cpow_mod g k hk _
  · unfold chiN
    have hset : (orbitals (U3 p)).powerset.filter
        (fun S => S.Nonempty ∧ Fsys g k 𝓧 (S.biUnion id)) = 𝓧.image (fun T => T.image (φ g k)) := by
      ext S
      simp only [mem_filter, mem_powerset, mem_image]
      constructor
      · rintro ⟨hS, hne, hF⟩
        obtain ⟨T, hT, rfl⟩ := face_K3 hS hne hF
        exact ⟨T, hT, rfl⟩
      · rintro ⟨T, hT, rfl⟩
        exact ⟨hsubO T, (hX.ne T hT).image _, Or.inr ⟨T, hT, by rw [biUnion_image_φ]⟩⟩
    rw [hset, sum_image (fun T _ T' _ h => image_injective hinj h)]
    refine Eq.trans ?_ hchi
    unfold CycGood.chi
    refine sum_congr rfl (fun T _ => ?_)
    rw [card_image_of_injective _ hinj]

/-- **The budget**: every graph in the system has at most p(p − 1) edges. -/
theorem fits (hp4 : p % 4 = 3) (hkp : k = (p - 1) / 2) {𝓧 : Finset (Finset (ZMod k))}
    (hb : ∀ S ∈ 𝓧, 2 * S.card + 1 ≤ k) : Fits (Fsys g k 𝓧) (p * (p - 1)) := by
  rintro G (rfl | ⟨T, hT, rfl⟩)
  · have h := TwoPLadder.card_A_le (p := p)
    rw [Nat.mul_sub_one, show p * (2 * p) = 2 * (p * p) by ring, sq] at h
    rw [Nat.mul_sub_one]
    have := Nat.le_mul_self p
    omega
  · have h1 : (T.biUnion (φ g k)).card ≤ 4 * p * T.card := by
      refine card_biUnion_le.trans ?_
      rw [mul_comm, ← smul_eq_mul, ← sum_const]
      exact sum_le_sum (fun j _ => card_C_le _)
    have h2 := hb T hT
    have : 4 * T.card ≤ p - 1 := by omega
    calc (T.biUnion (φ g k)).card ≤ 4 * p * T.card := h1
      _ = p * (4 * T.card) := by ring
      _ ≤ p * (p - 1) := Nat.mul_le_mul_left _ this

end Construction

/-! ## The Proposition -/

/-- **The N-level Proposition at 2p, "only if" direction.** A counterexample to L(k) gives a
feasible N-level system on U₁, U₂, U₃ at budget p(p − 1) < p². -/
theorem nlevel_only_if (hp4 : p % 4 = 3) [NeZero ((p - 1) / 2)] (hnot : ¬ Lk ((p - 1) / 2))
    {u : ZMod p} (hu : GoodMult u) :
    ∃ F : Finset (Sym2 (V p)) → Prop, Fits F (p * (p - 1)) ∧ NCx F (U1 p u hu.ne) ∧
      NCx F (U2 p u hu.ne) ∧ NCx F (U3 p) := by
  obtain ⟨g, hgen, hord, hk⟩ := generator (p := p) hp4
  unfold Lk at hnot
  push Not at hnot
  obtain ⟨𝓧, hX, hb, hchi⟩ := hnot
  refine ⟨Fsys g _ 𝓧, fits hp4 rfl hb, ?_, ?_, ncx_K3 hp4 hk hord hgen hX hchi⟩
  · refine ncx_A hp4 (by rw [k1_orbitals hu]; simp) (fun o ho hne => ?_) hk hord hX
    rw [k1_orbitals hu] at ho
    simp only [mem_insert, mem_singleton] at ho
    rcases ho with rfl | rfl | rfl
    · exact absurd rfl hne
    · exact TwoPKpp.O_sub_X
    · exact TwoPKpp.M_sub_X
  · refine ncx_A hp4 (by rw [k2_orbitals hu]; simp) (fun o ho hne => ?_) hk hord hX
    rw [k2_orbitals hu] at ho
    simp only [mem_insert, mem_singleton] at ho
    rcases ho with rfl | rfl
    · exact absurd rfl hne
    · exact subset_rfl

/-- **The N-level Proposition at 2p.** For p ≡ 3 (mod 4) and k = (p − 1)/2, the N-level system
on U₁, U₂, U₃ is infeasible at every budget below p² **iff** L(k) holds. -/
theorem nlevel_iff (hp4 : p % 4 = 3) [NeZero ((p - 1) / 2)] {u : ZMod p} (hu : GoodMult u) :
    Lk ((p - 1) / 2) ↔ ∀ (F : Finset (Sym2 (V p)) → Prop) (B : ℕ), Fits F B → B < p ^ 2 →
      ¬ (NCx F (U1 p u hu.ne) ∧ NCx F (U2 p u hu.ne) ∧ NCx F (U3 p)) := by
  constructor
  · rintro hL F B hF hB ⟨h1, h2, h3⟩
    exact nlevel_if hp4 hL hu hF hB h1 h2 h3
  · intro h
    by_contra hnot
    obtain ⟨F, hF, h1, h2, h3⟩ := nlevel_only_if hp4 hnot hu
    have hp := (Fact.out : p.Prime).two_le
    exact h F _ hF (by
      have : p * (p - 1) < p * p := Nat.mul_lt_mul_of_pos_left (by omega) (by omega)
      rw [sq]; exact this) ⟨h1, h2, h3⟩

end TwoPNLevel
