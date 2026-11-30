import TwoPChains

/-!
# `burnside-ring-view.md` §7.5, the ladder below three: {K₁, K₂} is passed at p(p − 1)

`subA`: the graphs embeddable in A = 2K_p. Its members have at most p(p − 1) edges
(`subA_emax`), and it meets χ = 1 at both K₁ and K₂ (`pair12`): A is in it, while
* O = K_{p,p} − M is not, since O links every point to (0, 0) by paths and so cannot sit inside
  one class (`O_not`),
* M = pK₂ is not, since p is odd and a perfect matching inside the classes would pair up the
  p points of one class (`M_not`),
* X = K_{p,p} and every union of two of A, O, M have ≥ p² > p(p − 1) edges.
So the obstruction of §7.5 needs K₃: the pair {K₁, K₂} forces nothing above μ\*(2p) = p(p − 1).
-/

namespace TwoPLadder
open Finset Equiv Classical TwoPGroups TwoPK2 TwoPK1 Evasive

variable {p : ℕ} [Fact p.Prime]

theorem cross_not_A {u v : V p} (h : u.1 ≠ v.1) : s(u, v) ∉ Aset p := by
  simp only [Aset, mem_filter, mem_univ, true_and]
  rintro ⟨a, b, he, -, hab⟩
  rcases Sym2.eq_iff.mp he with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · exact h hab
  · exact h hab.symm

theorem mem_A_cls {u v : V p} (h : s(u, v) ∈ Aset p) : u.1 = v.1 := by
  by_contra h'; exact cross_not_A h' h

/-- The graphs embeddable in A. -/
noncomputable def subA (p : ℕ) [Fact p.Prime] : DownProp (V p) where
  mem G := ∃ σ : Perm (V p), G.image (Sym2.map σ) ⊆ Aset p
  down G H := by
    rintro ⟨σ, hσ⟩ hHG
    exact ⟨σ, (image_subset_image hHG).trans hσ⟩
  inv τ G := by
    rintro ⟨σ, hσ⟩
    refine ⟨σ * τ⁻¹, ?_⟩
    rw [image_image]
    convert hσ using 2
    funext e; simp only [Function.comp_apply, Sym2.map_map]
    congr 1; funext x; simp
  empty := ⟨1, by simp⟩
  full := by
    rintro ⟨σ, hσ⟩
    set e : Sym2 (V p) := s(σ.symm ((0 : ZMod 2), (0 : ZMod p)), σ.symm (1, 0))
    have he : e ∈ (univ : Finset (Sym2 (V p))).filter (fun e => ¬ e.IsDiag) := by
      simp only [mem_filter, mem_univ, true_and, e, Sym2.mk_isDiag_iff]
      intro h; have := congrArg (fun v => σ v) h; simp at this
    have := hσ (mem_image_of_mem _ he)
    simp only [e, Sym2.map_mk, Equiv.apply_symm_apply] at this
    exact cross_not_A (by simp) this

/-! ## Sizes -/

theorem A_X_disj : Disjoint (Aset p) (Xset p) := by
  rw [disjoint_left]
  intro e hA hX
  simp only [Xset, mem_filter, mem_univ, true_and] at hX
  obtain ⟨u, v, rfl, h⟩ := hX
  exact cross_not_A h hA

theorem A_X_cover : (univ : Finset (Sym2 (V p))).filter (fun e => ¬ e.IsDiag) ⊆ Aset p ∪ Xset p := by
  intro e he
  have := nondiag_sub he
  simp only [mem_union] at this ⊢
  rcases this with (h | h) | h
  · exact Or.inl h
  · simp only [Oset, mem_filter, mem_univ, true_and] at h
    obtain ⟨u, v, rfl, h1, -⟩ := h
    exact Or.inr (mem_filter.mpr ⟨mem_univ _, u, v, rfl, h1⟩)
  · simp only [Mset, mem_filter, mem_univ, true_and] at h
    obtain ⟨u, v, rfl, h1, -⟩ := h
    exact Or.inr (mem_filter.mpr ⟨mem_univ _, u, v, rfl, h1⟩)

theorem A_X_sub : Aset p ∪ Xset p ⊆ (univ : Finset (Sym2 (V p))).filter (fun e => ¬ e.IsDiag) := by
  intro e he
  simp only [mem_union, Aset, Xset, mem_filter, mem_univ, true_and] at he ⊢
  rcases he with ⟨u, v, rfl, huv, -⟩ | ⟨u, v, rfl, huv⟩
  · rw [Sym2.mk_isDiag_iff]; exact huv
  · rw [Sym2.mk_isDiag_iff]; intro h; exact huv (h ▸ rfl)

theorem card_A_le : (Aset p).card + p ^ 2 ≤ p * (2 * p - 1) := by
  have h1 := card_le_card (A_X_sub (p := p))
  rw [card_union_of_disjoint A_X_disj, card_nondiag] at h1
  have := card_cross (p := p)
  omega

theorem subA_emax : EmaxLt (subA p) ((Aset p).card + 1) := by
  rintro G ⟨σ, hσ⟩
  have := card_le_card hσ
  rw [card_image_of_injective _ (Sym2.map.injective σ.injective)] at this
  omega

theorem card_A_lt : (Aset p).card < p ^ 2 := by
  have h := card_A_le (p := p)
  have hp := (Fact.out : p.Prime).two_le
  have : p * (2 * p - 1) < 2 * p ^ 2 := by
    calc p * (2 * p - 1) < p * (2 * p) := Nat.mul_lt_mul_of_pos_left (by omega) (by omega)
      _ = 2 * p ^ 2 := by ring
  omega

theorem big_not {G : Finset (Sym2 (V p))} (hG : p ^ 2 ≤ G.card) : ¬ (subA p).mem G := by
  intro h
  have := subA_emax G h
  have := card_A_lt (p := p)
  omega

/-! ## O and M are not embeddable -/

theorem exists_ne2 (hp3 : 3 ≤ p) (a b : ZMod p) : ∃ z : ZMod p, z ≠ a ∧ z ≠ b := by
  by_contra hc
  simp only [not_exists, not_and, not_not] at hc
  have hsub : (univ : Finset (ZMod p)) ⊆ {a, b} := by
    intro z _; by_cases h : z = a
    · simp [h]
    · simp [hc z h]
  have h1 := card_le_card hsub
  rw [card_univ, ZMod.card] at h1
  have := card_insert_le a {b}; simp at this; omega

theorem O_not (hp3 : 3 ≤ p) : ¬ (subA p).mem (Oset p) := by
  rintro ⟨σ, hσ⟩
  have hO : ∀ u v : V p, u.1 ≠ v.1 → u.2 ≠ v.2 → (σ u).1 = (σ v).1 := by
    intro u v h1 h2
    apply mem_A_cls
    have : s(u, v) ∈ Oset p := mem_filter.mpr ⟨mem_univ _, u, v, rfl, h1, h2⟩
    have := hσ (mem_image_of_mem _ this)
    simpa [Sym2.map_mk] using this
  have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
  have h10 : (0 : ZMod 2) ≠ 1 := by decide
  set c := (σ ((0 : ZMod 2), (0 : ZMod p))).1
  have s1 : ∀ y : ZMod p, y ≠ 0 → (σ ((1 : ZMod 2), y)).1 = c := fun y hy =>
    (hO _ _ h10 (Ne.symm hy)).symm
  have s0 : ∀ y : ZMod p, (σ ((0 : ZMod 2), y)).1 = c := by
    intro y
    obtain ⟨z, hz0, hzy⟩ := exists_ne2 hp3 0 y
    rw [hO ((0 : ZMod 2), y) ((1 : ZMod 2), z) h10 (Ne.symm hzy), s1 z hz0]
  have s10 : (σ ((1 : ZMod 2), (0 : ZMod p))).1 = c := by
    rw [← hO ((0 : ZMod 2), (1 : ZMod p)) ((1 : ZMod 2), 0) h10 one_ne_zero, s0]
  have hall : ∀ w : V p, (σ w).1 = c := by
    rintro ⟨e, y⟩
    rcases h01 e with rfl | rfl
    · exact s0 y
    · by_cases hy : y = 0
      · rw [hy]; exact s10
      · exact s1 y hy
  have := hall (σ⁻¹ (c + 1, 0))
  simp at this

omit [Fact p.Prime] in
theorem odd_p (hp4 : p % 4 = 3) : p % 2 = 1 := by omega

theorem M_not (hp4 : p % 4 = 3) : ¬ (subA p).mem (Mset p) := by
  rintro ⟨σ, hσ⟩
  -- σ ∘ cs ∘ σ⁻¹ keeps classes and has no fixed point
  set τ : Perm (V p) := σ * cs * σ⁻¹
  have hcls : ∀ w : V p, (τ w).1 = w.1 := by
    intro w
    set v := σ⁻¹ w
    have hm : s(v, cs v) ∈ Mset p := by
      refine mem_filter.mpr ⟨mem_univ _, v, cs v, rfl, ?_, ?_⟩ <;> simp [cs]
    have := mem_A_cls (by simpa [Sym2.map_mk] using hσ (mem_image_of_mem _ hm))
    simp only [τ, Perm.coe_mul, Function.comp_apply]
    rw [← this]; simp [v]
  have hfree : ∀ w : V p, τ w ≠ w := by
    intro w h
    simp only [τ, Perm.coe_mul, Function.comp_apply] at h
    have : cs (σ⁻¹ w) = σ⁻¹ w := by
      apply σ.injective; rw [h]; simp
    simp [cs, Prod.ext_iff] at this
  have hcs : (cs : Perm (V p)) * cs = 1 := by
    have h2 : ∀ e : ZMod 2, e + 1 + 1 = e := by decide
    ext ⟨e, x⟩
    · simp only [cs, Perm.coe_mul, Function.comp_apply, prodCongr_apply, Prod.map, coe_addRight,
        Perm.coe_one, id]; exact h2 e
    · simp [cs]
  have hinv : ∀ w, τ (τ w) = w := by
    intro w
    have : τ * τ = 1 := by
      calc τ * τ = σ * (cs * cs) * σ⁻¹ := by simp only [τ, mul_assoc, inv_mul_cancel_left]
        _ = 1 := by rw [hcs, mul_one, mul_inv_cancel]
    exact congrArg (fun f : Perm (V p) => f w) this
  -- restrict to class 0
  let S := {w : V p // w.1 = 0}
  let f : S → S := fun w => ⟨τ w.1, by rw [hcls]; exact w.2⟩
  have hf2 : f^[2 ^ 1] = id := by
    funext w; apply Subtype.ext; simp [f, hinv]
  have hfix : Fintype.card (Function.fixedPoints f) = 0 := by
    rw [Fintype.card_eq_zero_iff]
    exact ⟨fun ⟨w, hw⟩ => hfree w.1 (congrArg Subtype.val hw)⟩
  have hmod := Equiv.Perm.card_fixedPoints_modEq (p := 2) (n := 1) hf2
  rw [hfix] at hmod
  have hcard : Fintype.card S = p := by
    rw [Fintype.card_subtype]
    have : (univ.filter fun w : V p => w.1 = 0) = (univ : Finset (ZMod p)).image (fun y => ((0 : ZMod 2), y)) := by
      ext ⟨e, y⟩; simp [eq_comm]
    rw [this, card_image_of_injective _ (fun a b h => by simpa using h), card_univ, ZMod.card]
  rw [hcard] at hmod
  have := Nat.ModEq.comm.mp hmod
  unfold Nat.ModEq at this; omega

/-! ## The pair {K₁, K₂} -/

/-- **{K₁, K₂} is passed at p(p − 1)**: `subA` has e_max ≤ p(p − 1) and χ = 1 at both groups. -/
theorem pair12 (hp4 : p % 4 = 3) {u : ZMod p} (hu : GoodMult u) :
    EmaxLt (subA p) ((Aset p).card + 1) ∧ (Aset p).card ≤ p * (p - 1) ∧
      chiFix (subA p) (K1 p u hu.ne) = 1 ∧ chiFix (subA p) (K2 p u hu.ne) = 1 := by
  have hp3 : 3 ≤ p := by have := (Fact.out : p.Prime).two_le; omega
  have hA : (subA p).mem (Aset p) := ⟨1, by simp⟩
  refine ⟨subA_emax, ?_, ?_, ?_⟩
  · have := card_A_le (p := p)
    have : p * (2 * p - 1) = p ^ 2 + p * (p - 1) := by
      cases p with
      | zero => simp
      | succ q => simp [sq, Nat.mul_sub_one]; ring_nf; omega
    omega
  · rw [TwoPOCR.chiFix_of_no_pairs _ _ (fun a ha b hb hab => big_not (k1_big hu a ha b hb hab)),
      k1_orbitals hu]
    rw [filter_insert, filter_insert, filter_singleton]
    simp [hA, O_not hp3, M_not hp4]
  · rw [TwoPOCR.chiFix_of_no_pairs _ _ ?_, k2_orbitals hu]
    · have hX : ¬ (subA p).mem (Xset p) := big_not card_cross
      rw [filter_insert, filter_singleton]
      simp [hA, hX]
    · intro a ha b hb hab
      rw [k2_orbitals hu] at ha hb
      simp only [mem_insert, mem_singleton] at ha hb
      apply big_not
      rcases ha with rfl | rfl <;> rcases hb with rfl | rfl
      · exact absurd rfl hab
      · exact card_cross.trans (card_le_card subset_union_right)
      · exact card_cross.trans (card_le_card subset_union_left)
      · exact absurd rfl hab

end TwoPLadder
