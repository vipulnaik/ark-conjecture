import TwoPLadder

/-!
# `burnside-ring-view.md` §7.5, the ladder below three: the pairs with U₃

* `k3_orbit_M` — M is a U₃-orbital; `k3_all` — every other U₃-orbital, of a pair at position
  difference δ ≠ 0, contains all pairs {(a, z), (b, z + δ)}; so it is not embeddable in 2K_p
  (`k3_other_notA`, it would force one class) nor in pK₂ (`k3_other_notM`, ≥ 2p edges).
* `subM` = Sub(pK₂); `pair13`: {U₁, U₃} is passed by Sub(pK₂); `pair23`: {U₂, U₃} by
  Sub(2K_p) ∪ Sub(pK₂). Both at budget ≤ p(p − 1).
-/

namespace TwoPLadder3
open Finset Equiv Classical TwoPGroups TwoPK2 TwoPK1 TwoPChains TwoPLadder Evasive

variable {p : ℕ} [Fact p.Prime]

/-! ## U₃'s orbitals -/

theorem k3_pos : ∀ g ∈ U3 p, ∀ u v : V p, (g u).2 = (g v).2 ↔ u.2 = v.2 := by
  intro g hg u v
  obtain ⟨c, hc⟩ := k3_shift g hg
  rw [hc, hc]; exact add_left_inj c

/-- M is the U₃-orbital of a block pair. -/
theorem k3_orbit_M : D2.orbit2 (U3 p) s(((0 : ZMod 2), (0 : ZMod p)), (1, 0)) = Mset p := by
  refine orbit2_eq (U3 p) MPred ⟨_, _, rfl, by simp, rfl⟩ ?_ ?_
  · intro g hg e' ⟨u, v, he, h1, h2⟩
    subst he
    refine ⟨g u, g v, rfl, ?_, (k3_pos g hg u v).mpr h2⟩
    intro h
    have huv : u ≠ v := fun h' => h1 (h' ▸ rfl)
    exact g.injective.ne huv (Prod.ext h ((k3_pos g hg u v).mpr h2))
  · rintro f ⟨⟨a, y⟩, ⟨b, y'⟩, rfl, h1, h2⟩
    simp only at h1 h2; subst h2
    have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
    refine ⟨tr y, tr_mem y, ?_⟩
    rcases h01 a with rfl | rfl <;> rcases h01 b with rfl | rfl
    · exact absurd rfl h1
    · simp [tr, Sym2.map_mk]
    · simp [tr, Sym2.map_mk, Sym2.eq_swap]
    · exact absurd rfl h1

omit [Fact p.Prime] in
/-- Toggling the class of one point by the swap of its block. -/
theorem sw_toggle (x : ZMod p) (e : ZMod 2) : sw x (e, x) = (e + 1, x) := by
  have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
  rcases h01 e with rfl | rfl
  · simp [sw, swap_apply_left]
  · simp [sw]; decide

omit [Fact p.Prime] in
theorem sw_other {x y : ZMod p} (h : y ≠ x) (e : ZMod 2) : sw x (e, y) = (e, y) :=
  swap_apply_of_ne_of_ne (by simp [h]) (by simp [h])

/-- **Every pair at difference δ lies in the orbital of any one of them.** -/
theorem k3_all {a b : ZMod 2} {x δ : ZMod p} (hδ : δ ≠ 0) (a' b' : ZMod 2) (z : ZMod p) :
    s((a', z), (b', z + δ)) ∈ D2.orbit2 (U3 p) s((a, x), (b, x + δ)) := by
  have hne : x + δ ≠ x := by intro h; apply hδ; linear_combination h
  -- fix the classes with block swaps, then translate
  obtain ⟨s1, hs1, h1a, h1b⟩ : ∃ s1 ∈ U3 p, s1 (a, x) = (a', x) ∧ s1 (b, x + δ) = (b, x + δ) := by
    by_cases h : a = a'
    · exact ⟨1, Subgroup.one_mem _, by simp [h], rfl⟩
    · refine ⟨sw x, sw_mem x, ?_, sw_other hne b⟩
      rw [sw_toggle]; congr 1
      have h01 : ∀ c d : ZMod 2, c ≠ d → c + 1 = d := by decide
      exact h01 a a' h
  obtain ⟨s2, hs2, h2a, h2b⟩ : ∃ s2 ∈ U3 p, s2 (a', x) = (a', x) ∧ s2 (b, x + δ) = (b', x + δ) := by
    by_cases h : b = b'
    · exact ⟨1, Subgroup.one_mem _, rfl, by simp [h]⟩
    · refine ⟨sw (x + δ), sw_mem _, sw_other (Ne.symm hne) a', ?_⟩
      rw [sw_toggle]; congr 1
      have h01 : ∀ c d : ZMod 2, c ≠ d → c + 1 = d := by decide
      exact h01 b b' h
  refine mem_orbit2.mpr ⟨tr (z - x) * s2 * s1, mul_mem (mul_mem (tr_mem _) hs2) hs1, ?_⟩
  simp only [Sym2.map_mk, Perm.coe_mul, Function.comp_apply, h1a, h1b, h2a, h2b, tr]
  congr 1 <;> ext <;> simp; ring

theorem k3_other_notA (_hp3 : 3 ≤ p) {a b : ZMod 2} {x δ : ZMod p} (hδ : δ ≠ 0) :
    ¬ (subA p).mem (D2.orbit2 (U3 p) s((a, x), (b, x + δ))) := by
  rintro ⟨σ, hσ⟩
  have hc : ∀ a' b' z, (σ (a', z)).1 = (σ (b', z + δ)).1 := by
    intro a' b' z
    apply mem_A_cls
    simpa [Sym2.map_mk] using hσ (mem_image_of_mem _ (k3_all hδ a' b' z))
  -- every point has the class of σ(0, 0)
  have hstep : ∀ (n : ℕ) (e : ZMod 2), (σ (e, (n : ZMod p) * δ)).1 = (σ ((0 : ZMod 2), 0)).1 := by
    intro n; induction n with
    | zero =>
      intro e
      have h1 := hc 0 e (-δ); have h2 := hc 0 0 (-δ)
      simp only [neg_add_cancel] at h1 h2
      simp only [Nat.cast_zero, zero_mul]; rw [← h1, h2]
    | succ n ih =>
      intro e
      have h1 := hc 0 e ((n : ZMod p) * δ)
      rw [show ((n + 1 : ℕ) : ZMod p) * δ = (n : ZMod p) * δ + δ by push_cast; ring, ← h1, ih 0]
  have hall : ∀ w : V p, (σ w).1 = (σ ((0 : ZMod 2), 0)).1 := by
    rintro ⟨e, y⟩
    have : y = (((y / δ).val : ℕ) : ZMod p) * δ := by
      rw [ZMod.natCast_zmod_val]; field_simp
    rw [this]; exact hstep _ e
  have := hall (σ⁻¹ ((σ ((0 : ZMod 2), 0)).1 + 1, 0))
  simp at this

/-! ## Sub(pK₂) -/

/-- The graphs embeddable in M = pK₂. -/
noncomputable def subM (p : ℕ) [Fact p.Prime] : DownProp (V p) where
  mem G := ∃ σ : Perm (V p), G.image (Sym2.map σ) ⊆ Mset p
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
    have := card_le_card hσ
    rw [card_image_of_injective _ (Sym2.map.injective σ.injective), card_nondiag] at this
    have := card_M (p := p)
    have hp := (Fact.out : p.Prime).two_le
    have : p < p * (2 * p - 1) := by
      calc p = p * 1 := (mul_one p).symm
        _ < p * (2 * p - 1) := Nat.mul_lt_mul_of_pos_left (by omega) (by omega)
    omega

theorem subM_card {G : Finset (Sym2 (V p))} (h : (subM p).mem G) : G.card ≤ p := by
  obtain ⟨σ, hσ⟩ := h
  have := card_le_card hσ
  rw [card_image_of_injective _ (Sym2.map.injective σ.injective)] at this
  exact this.trans card_M

theorem k3_other_notM (hp3 : 3 ≤ p) {a b : ZMod 2} {x δ : ZMod p} (hδ : δ ≠ 0) :
    ¬ (subM p).mem (D2.orbit2 (U3 p) s((a, x), (b, x + δ))) := by
  intro h
  have hc := subM_card h
  let f : ZMod p × ZMod 2 → Sym2 (V p) := fun zc => s(((0 : ZMod 2), zc.1), (zc.2, zc.1 + δ))
  have hf : Function.Injective f := by
    rintro ⟨z, c⟩ ⟨z', c'⟩ h
    simp only [f, Sym2.eq_iff, Prod.mk.injEq] at h
    rcases h with ⟨⟨-, h1⟩, h2, -⟩ | ⟨⟨h1, h3⟩, h2, h4⟩
    · subst h1; simp_all
    · exfalso
      have : z = z' + δ := h3; have : z' = z + δ := h4.symm
      have : δ + δ = 0 := by linear_combination h4 - h3
      have h2p : (2 : ZMod p) ≠ 0 := by
        intro h0
        have : (p : ℕ) ∣ 2 := (ZMod.natCast_eq_zero_iff 2 p).mp (by exact_mod_cast h0)
        have := Nat.le_of_dvd (by norm_num) this; omega
      apply hδ; have : (2 : ZMod p) * δ = 0 := by linear_combination this
      exact (mul_eq_zero.mp this).resolve_left h2p
  have hsub : univ.image f ⊆ D2.orbit2 (U3 p) s((a, x), (b, x + δ)) := by
    intro e he
    obtain ⟨⟨z, c⟩, -, rfl⟩ := mem_image.mp he
    exact k3_all hδ 0 c z
  have := card_le_card hsub
  rw [card_image_of_injective _ hf, card_univ, Fintype.card_prod, ZMod.card, ZMod.card] at this
  omega

theorem orbit2_eq_of_mem' {Γ : Subgroup (Perm (V p))} {e e' : Sym2 (V p)}
    (h : e' ∈ D2.orbit2 Γ e) : D2.orbit2 Γ e' = D2.orbit2 Γ e := by
  obtain ⟨h0, hh0, rfl⟩ := mem_orbit2.mp h
  ext x; rw [mem_orbit2, mem_orbit2]
  constructor
  · rintro ⟨g, hg, rfl⟩; exact ⟨g * h0, Γ.mul_mem hg hh0, by rw [Sym2.map_map]; rfl⟩
  · rintro ⟨g, hg, rfl⟩
    refine ⟨g * h0⁻¹, Γ.mul_mem hg (Γ.inv_mem hh0), ?_⟩
    rw [Sym2.map_map]; congr 1; funext a; simp

/-- Every U₃-orbital other than M is of the form above. -/
theorem k3_orbital_cases {o : Finset (Sym2 (V p))} (ho : o ∈ orbitals (U3 p)) :
    o = Mset p ∨ ∃ (a b : ZMod 2) (x δ : ZMod p), δ ≠ 0 ∧ o = D2.orbit2 (U3 p) s((a, x), (b, x + δ)) := by
  obtain ⟨e, hnd, rfl⟩ := mem_image.mp ho
  simp only [mem_filter, mem_univ, true_and] at hnd
  induction e using Sym2.ind with
  | mk u v =>
    obtain ⟨a, x⟩ := u; obtain ⟨b, y⟩ := v
    by_cases hxy : y = x
    · subst hxy
      left
      have hab : a ≠ b := fun h => hnd (Sym2.mk_isDiag_iff.mpr (by rw [h]))
      rw [← k3_orbit_M]
      apply orbit2_eq_of_mem'
      rw [k3_orbit_M]
      exact mem_filter.mpr ⟨mem_univ _, _, _, rfl, by simpa using hab, rfl⟩
    · right
      refine ⟨a, b, x, y - x, sub_ne_zero.mpr hxy, ?_⟩
      rw [show x + (y - x) = y by ring]

/-- χ is 1 at U₃ for a property containing M and no other U₃-orbital. -/
theorem k3_chi (P : DownProp (V p)) (hM : P.mem (Mset p))
    (hother : ∀ (a b : ZMod 2) (x δ : ZMod p), δ ≠ 0 →
      ¬ P.mem (D2.orbit2 (U3 p) s((a, x), (b, x + δ)))) :
    chiFix P (U3 p) = 1 := by
  have hnot : ∀ o ∈ orbitals (U3 p), o ≠ Mset p → ¬ P.mem o := by
    intro o ho hne
    rcases k3_orbital_cases ho with h | ⟨a, b, x, δ, hδ, rfl⟩
    · exact absurd h hne
    · exact hother a b x δ hδ
  have hMo : Mset p ∈ orbitals (U3 p) := by
    rw [← k3_orbit_M]; exact mem_image.mpr ⟨_, by simp, rfl⟩
  rw [TwoPOCR.chiFix_of_no_pairs]
  · rw [Nat.cast_eq_one, card_eq_one]; refine ⟨Mset p, ?_⟩
    ext o; simp only [mem_filter, mem_singleton]
    constructor
    · rintro ⟨ho, hP⟩; by_contra h; exact hnot o ho h hP
    · rintro rfl; exact ⟨hMo, hM⟩
  · intro a ha b hb hab hu
    by_cases haM : a = Mset p
    · subst haM; exact hnot b hb (Ne.symm hab) (P.down _ _ hu subset_union_right)
    · exact hnot a ha haM (P.down _ _ hu subset_union_left)

/-! ## The two pairs -/

theorem M_in : (subM p).mem (Mset p) := ⟨1, by simp⟩

theorem card_A_gt (hp3 : 3 ≤ p) : p < (Aset p).card := by
  have h1 := card_le_card (A_X_cover (p := p))
  rw [card_nondiag] at h1
  have hX : (Xset p).card ≤ p ^ 2 := by
    have : Xset p ⊆ (univ : Finset (ZMod p × ZMod p)).image
        (fun xy => s(((0 : ZMod 2), xy.1), (1, xy.2))) := by
      intro e he
      simp only [Xset, mem_filter, mem_univ, true_and] at he
      obtain ⟨⟨a, x⟩, ⟨b, y⟩, rfl, hab⟩ := he
      have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
      simp only [mem_image, mem_univ, true_and]
      rcases h01 a with rfl | rfl <;> rcases h01 b with rfl | rfl
      · exact absurd rfl hab
      · exact ⟨(x, y), rfl⟩
      · exact ⟨(y, x), Sym2.eq_swap⟩
      · exact absurd rfl hab
    have := (card_le_card this).trans card_image_le
    rwa [card_univ, Fintype.card_prod, ZMod.card, ← sq] at this
  have := card_union_le (Aset p) (Xset p)
  have : p * (2 * p - 1) = p ^ 2 + p * (p - 1) := by
    cases p with
    | zero => simp
    | succ q => simp [sq, Nat.mul_sub_one]; ring_nf; omega
  have : p < p * (p - 1) := by
    calc p = p * 1 := (mul_one p).symm
      _ < p * (p - 1) := Nat.mul_lt_mul_of_pos_left (by omega) (by omega)
  omega

/-- **{U₁, U₃} is passed by Sub(pK₂).** -/
theorem pair13 (hp4 : p % 4 = 3) {u : ZMod p} (hu : GoodMult u) :
    (∀ G, (subM p).mem G → G.card ≤ p) ∧
      chiFix (subM p) (U1 p u hu.ne) = 1 ∧ chiFix (subM p) (U3 p) = 1 := by
  have hp3 : 3 ≤ p := by have := (Fact.out : p.Prime).two_le; omega
  have hbig : ∀ G : Finset (Sym2 (V p)), p < G.card → ¬ (subM p).mem G :=
    fun G hG h => by have := subM_card h; omega
  refine ⟨fun G h => subM_card h, ?_, k3_chi _ M_in (fun a b x δ hδ => k3_other_notM hp3 hδ)⟩
  have hA := hbig _ (card_A_gt hp3)
  have hO : ¬ (subM p).mem (Oset p) := by
    apply hbig
    have h1 := card_le_card (cross_sub (p := p))
    have h2 := card_union_le (Oset p) (Mset p)
    have h3 := card_cross (p := p); have h4 := card_M (p := p)
    have : 2 * p < p ^ 2 := by rw [sq]; exact Nat.mul_lt_mul_of_pos_right (by omega) (by omega)
    omega
  rw [TwoPOCR.chiFix_of_no_pairs, k1_orbitals hu]
  · rw [filter_insert, filter_insert, filter_singleton]
    simp [hA, hO, M_in]
  · intro a ha b hb hab hu'
    rw [k1_orbitals hu] at ha hb
    simp only [mem_insert, mem_singleton] at ha hb
    have : a ∈ ({Aset p, Oset p} : Finset _) ∨ b ∈ ({Aset p, Oset p} : Finset _) := by
      rcases ha with rfl | rfl | rfl <;> rcases hb with rfl | rfl | rfl <;> simp_all
    rcases this with h | h <;> simp only [mem_insert, mem_singleton] at h
    · rcases h with rfl | rfl
      · exact hA ((subM p).down _ _ hu' subset_union_left)
      · exact hO ((subM p).down _ _ hu' subset_union_left)
    · rcases h with rfl | rfl
      · exact hA ((subM p).down _ _ hu' subset_union_right)
      · exact hO ((subM p).down _ _ hu' subset_union_right)

/-- Sub(2K_p) ∪ Sub(pK₂). -/
noncomputable def subAM (p : ℕ) [Fact p.Prime] : DownProp (V p) where
  mem G := (subA p).mem G ∨ (subM p).mem G
  down _ _ h hHG := h.imp (fun h => (subA p).down _ _ h hHG) (fun h => (subM p).down _ _ h hHG)
  inv σ G h := h.imp ((subA p).inv σ G) ((subM p).inv σ G)
  empty := Or.inl (subA p).empty
  full := fun h => h.elim (subA p).full (subM p).full

/-- **{U₂, U₃} is passed by Sub(2K_p) ∪ Sub(pK₂).** -/
theorem pair23 (hp4 : p % 4 = 3) {u : ZMod p} (hu : GoodMult u) :
    chiFix (subAM p) (U2 p u hu.ne) = 1 ∧ chiFix (subAM p) (U3 p) = 1 := by
  have hp3 : 3 ≤ p := by have := (Fact.out : p.Prime).two_le; omega
  have hXnot : ∀ G : Finset (Sym2 (V p)), p ^ 2 ≤ G.card → ¬ (subAM p).mem G := by
    intro G hG h
    rcases h with h | h
    · exact big_not hG h
    · have := subM_card h
      have : p < p ^ 2 := by rw [sq]; exact Nat.lt_mul_self_iff.mpr (by omega)
      omega
  refine ⟨?_, k3_chi _ (Or.inr M_in) (fun a b x δ hδ h =>
    h.elim (k3_other_notA hp3 hδ) (k3_other_notM hp3 hδ))⟩
  have hA : (subAM p).mem (Aset p) := Or.inl ⟨1, by simp⟩
  have hX := hXnot _ card_cross
  rw [TwoPOCR.chiFix_of_no_pairs, k2_orbitals hu]
  · rw [filter_insert, filter_singleton]; simp [hA, hX]
  · intro a ha b hb hab hu'
    rw [k2_orbitals hu] at ha hb
    simp only [mem_insert, mem_singleton] at ha hb
    rcases ha with rfl | rfl <;> rcases hb with rfl | rfl
    · exact absurd rfl hab
    · exact hX ((subAM p).down _ _ hu' subset_union_right)
    · exact hX ((subAM p).down _ _ hu' subset_union_left)
    · exact absurd rfl hab

end TwoPLadder3
