import TwoPGroups

/-!
# `burnside-ring-view.md` §7.5 Lemma, U₂

U₂ = ⟨translation of class 0, translation of class 1, g⟩ with g(e, x) = (e + 1, u·x).
For a multiplier u that generates (ℤ/p)^× and has an odd power equal to −1
(both hold for a primitive root at p ≡ 3 (mod 4)), U₂'s orbitals are exactly
A = 2K_p and X = the p² cross pairs (`k2_orbitals`), the hypothesis `h₂` of
`TwoPOCR.ocr_two_p`, with |X| ≥ p² (`card_cross`).
-/

namespace TwoPK2
open Finset Equiv Classical TwoPGroups

variable {p : ℕ} [Fact p.Prime]

/-! ## Generic: relation-preserving generators, and orbits as predicate sets -/

theorem pres_closure {α : Type*} (S : Set (Perm α)) (R : α → α → Prop)
    (hS : ∀ s ∈ S, ∀ u v, R (s u) (s v) ↔ R u v) :
    ∀ g ∈ Subgroup.closure S, ∀ u v, R (g u) (g v) ↔ R u v := by
  intro g hg
  induction hg using Subgroup.closure_induction with
  | mem s hs => exact hS s hs
  | one => intro u v; rfl
  | mul a b _ _ ha hb => intro u v; simp only [Perm.coe_mul, Function.comp]; rw [ha, hb]
  | inv a _ ha =>
    intro u v
    have := ha (a⁻¹ u) (a⁻¹ v)
    simp at this; exact this.symm

theorem orbit2_eq {α : Type*} [Fintype α] [DecidableEq α] (G : Subgroup (Perm α))
    (Pred : Sym2 α → Prop) {e : Sym2 α} (he : Pred e)
    (hpres : ∀ g ∈ G, ∀ e', Pred e' → Pred (Sym2.map g e'))
    (htr : ∀ f, Pred f → ∃ g ∈ G, Sym2.map g e = f) :
    D2.orbit2 G e = univ.filter Pred := by
  ext f
  simp only [D2.orbit2, mem_image, mem_filter, mem_univ, true_and]
  constructor
  · rintro ⟨g, hg, rfl⟩; exact hpres g hg e he
  · intro hf; obtain ⟨g, hg, rfl⟩ := htr f hf; exact ⟨g, hg, rfl⟩

/-! ## The predicates -/

/-- Same class, distinct points. -/
def SameCls (e : Sym2 (V p)) : Prop := ∃ u v : V p, s(u, v) = e ∧ u ≠ v ∧ u.1 = v.1
/-- Cross pair. -/
def Cross (e : Sym2 (V p)) : Prop := ∃ u v : V p, s(u, v) = e ∧ u.1 ≠ v.1

variable (p) in
noncomputable def Aset : Finset (Sym2 (V p)) := univ.filter SameCls
variable (p) in
noncomputable def Xset : Finset (Sym2 (V p)) := univ.filter Cross

omit [Fact p.Prime] in
theorem sameCls_pres {g : Perm (V p)} (hg : ∀ u v : V p, (g u).1 = (g v).1 ↔ u.1 = v.1)
    {e : Sym2 (V p)} (he : SameCls e) : SameCls (Sym2.map g e) := by
  obtain ⟨u, v, rfl, huv, h1⟩ := he
  exact ⟨g u, g v, rfl, g.injective.ne huv, (hg u v).mpr h1⟩

omit [Fact p.Prime] in
theorem cross_pres {g : Perm (V p)} (hg : ∀ u v : V p, (g u).1 = (g v).1 ↔ u.1 = v.1)
    {e : Sym2 (V p)} (he : Cross e) : Cross (Sym2.map g e) := by
  obtain ⟨u, v, rfl, h1⟩ := he
  exact ⟨g u, g v, rfl, fun h => h1 ((hg u v).mp h)⟩

/-! ## The group -/

/-- Translate class c only, by t. -/
def tc (c : ZMod 2) (t : ZMod p) : Perm (V p) :=
  Equiv.prodShear (Equiv.refl _) (fun e => Equiv.addRight (if e = c then t else 0))

/-- g(e, x) = (e + 1, u·x). -/
def gm (u : ZMod p) (hu : u ≠ 0) : Perm (V p) :=
  Equiv.prodCongr (Equiv.addRight 1) (Equiv.mulLeft₀ u hu)

variable (p) in
def U2 (u : ZMod p) (hu : u ≠ 0) : Subgroup (Perm (V p)) :=
  Subgroup.closure {tc 0 1, tc 1 1, gm u hu}

theorem tc_apply (c : ZMod 2) (t : ZMod p) (e : ZMod 2) (x : ZMod p) :
    tc c t (e, x) = (e, x + if e = c then t else 0) := rfl

theorem tc_pow (c : ZMod 2) (n : ℕ) : (tc c (1 : ZMod p)) ^ n = tc c (n : ZMod p) := by
  induction n with
  | zero => ext ⟨a, x⟩ <;> simp [tc_apply]
  | succ n ih =>
    rw [pow_succ, ih]; ext ⟨a, x⟩
    · rfl
    · simp only [Perm.coe_mul, Function.comp, tc_apply]; split_ifs <;> push_cast <;> ring

theorem tc_mem {u : ZMod p} (hu : u ≠ 0) (c : ZMod 2) (t : ZMod p) : tc c t ∈ U2 p u hu := by
  have h01 : c = 0 ∨ c = 1 := by revert c; decide
  have : tc c t = (tc c (1 : ZMod p)) ^ t.val := by rw [tc_pow, ZMod.natCast_zmod_val]
  rw [this]
  exact Subgroup.pow_mem _ (Subgroup.subset_closure (by rcases h01 with rfl | rfl <;> simp)) _

theorem gm_pow_apply {u : ZMod p} (hu : u ≠ 0) (m : ℕ) (e : ZMod 2) (x : ZMod p) :
    ((gm u hu) ^ m) (e, x) = (e + m, u ^ m * x) := by
  induction m generalizing e x with
  | zero => simp
  | succ m ih =>
    rw [pow_succ', Perm.coe_mul, Function.comp_apply, ih]
    ext <;> simp [gm] <;> ring

theorem gm_mem {u : ZMod p} (hu : u ≠ 0) (m : ℕ) : (gm u hu) ^ m ∈ U2 p u hu :=
  Subgroup.pow_mem _ (Subgroup.subset_closure (by simp)) _

theorem k2_cls {u : ZMod p} (hu : u ≠ 0) :
    ∀ g ∈ U2 p u hu, ∀ a b : V p, (g a).1 = (g b).1 ↔ a.1 = b.1 := by
  refine pres_closure _ (fun a b : V p => a.1 = b.1) ?_
  intro s hs a b
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hs
  rcases hs with rfl | rfl | rfl
  · rfl
  · rfl
  · simp [gm]

/-! ## Transitivity -/

theorem k2_cross_tr {u : ZMod p} (hu : u ≠ 0) (x y : ZMod p) {f : Sym2 (V p)} (hf : Cross f) :
    ∃ g ∈ U2 p u hu, Sym2.map g s(((0 : ZMod 2), x), (1, y)) = f := by
  obtain ⟨a, b, rfl, hab⟩ := hf
  obtain ⟨a1, a2⟩ := a; obtain ⟨b1, b2⟩ := b
  have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
  rcases h01 a1 with rfl | rfl <;> rcases h01 b1 with rfl | rfl
  · exact absurd rfl hab
  · refine ⟨tc 0 (a2 - x) * tc 1 (b2 - y), mul_mem (tc_mem hu _ _) (tc_mem hu _ _), ?_⟩
    simp [Sym2.map_mk, tc_apply]
  · refine ⟨tc 0 (b2 - x) * tc 1 (a2 - y), mul_mem (tc_mem hu _ _) (tc_mem hu _ _), ?_⟩
    simp [Sym2.map_mk, tc_apply, Sym2.eq_swap]
  · exact absurd rfl hab

/-- Hypotheses on u: it generates (ℤ/p)^×, and some odd power is −1. -/
structure GoodMult (u : ZMod p) : Prop where
  ne : u ≠ 0
  gen : ∀ w : ZMod p, w ≠ 0 → ∃ j, w = u ^ j
  neg : ∃ m, Odd m ∧ u ^ m = -1

theorem k2_same_tr {u : ZMod p} (hu : GoodMult u) (a : ZMod 2) (x δ : ZMod p) (hδ : δ ≠ 0)
    {f : Sym2 (V p)} (hf : SameCls f) :
    ∃ g ∈ U2 p u hu.ne, Sym2.map g s((a, x), (a, x + δ)) = f := by
  obtain ⟨⟨b, y⟩, ⟨b', y'⟩, rfl, hne, hb⟩ := hf
  simp only at hb; subst hb
  have hε : y' - y ≠ 0 := fun h => hne (by rw [sub_eq_zero] at h; rw [h])
  obtain ⟨j, hj⟩ := hu.gen ((y' - y) / δ) (div_ne_zero hε hδ)
  obtain ⟨m0, hm0, hum⟩ := hu.neg
  have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
  -- choose m with the right parity
  have key : ∃ m : ℕ, (a + m = b) ∧ (u ^ m * δ = y' - y ∨ u ^ m * δ = -(y' - y)) := by
    have hpar : ∀ n : ℕ, ((n : ZMod 2) = 0 ∨ (n : ZMod 2) = 1) := fun n => h01 _
    have hj' : u ^ j * δ = y' - y := by rw [← hj]; field_simp
    by_cases hp : a + (j : ZMod 2) = b
    · exact ⟨j, hp, Or.inl hj'⟩
    · refine ⟨j + m0, ?_, Or.inr ?_⟩
      · have hodd : ((m0 : ℕ) : ZMod 2) = 1 := by
          obtain ⟨r, rfl⟩ := hm0; push_cast
          rw [show (2 : ZMod 2) = 0 from rfl]; ring
        have h2 : ∀ x y : ZMod 2, x ≠ y → x + 1 = y := by decide
        push_cast; rw [hodd, ← add_assoc]; exact h2 _ _ hp
      · rw [pow_add, hum, mul_neg, mul_one, ← hj', neg_mul]
  obtain ⟨m, hm, hsign⟩ := key
  rcases hsign with hs | hs
  · refine ⟨tc b (y - u ^ m * x) * (gm u hu.ne) ^ m,
      mul_mem (tc_mem hu.ne _ _) (gm_mem hu.ne _), ?_⟩
    rw [Sym2.map_mk]
    simp only [Perm.coe_mul, Function.comp_apply, gm_pow_apply, hm, tc_apply, ite_true]
    congr 1 <;> ext <;> simp
    linear_combination hs
  · refine ⟨tc b (y' - u ^ m * x) * (gm u hu.ne) ^ m,
      mul_mem (tc_mem hu.ne _ _) (gm_mem hu.ne _), ?_⟩
    rw [Sym2.map_mk, Sym2.eq_swap]
    simp only [Perm.coe_mul, Function.comp_apply, gm_pow_apply, hm, tc_apply, ite_true]
    congr 1 <;> ext <;> simp
    linear_combination hs

/-! ## The orbitals -/

theorem orbit_same {u : ZMod p} (hu : GoodMult u) {e : Sym2 (V p)} (he : SameCls e) :
    D2.orbit2 (U2 p u hu.ne) e = Aset p := by
  obtain ⟨⟨a, x⟩, ⟨a', y⟩, rfl, hne, h⟩ := he
  simp only at h; subst h
  have hδ : y - x ≠ 0 := fun h0 => hne (by rw [sub_eq_zero] at h0; rw [h0])
  have hy : y = x + (y - x) := by ring
  have he : s(((a, x) : V p), (a, y)) = s((a, x), (a, x + (y - x))) := by rw [← hy]
  rw [he]
  exact orbit2_eq _ SameCls (he ▸ ⟨_, _, rfl, hne, rfl⟩)
    (fun g hg e' h' => sameCls_pres (k2_cls hu.ne g hg) h')
    (fun f hf => k2_same_tr hu a x (y - x) hδ hf)

theorem orbit_cross {u : ZMod p} (hu : u ≠ 0) {e : Sym2 (V p)} (he : Cross e) :
    D2.orbit2 (U2 p u hu) e = Xset p := by
  obtain ⟨⟨a, x⟩, ⟨b, y⟩, rfl, hab⟩ := he
  have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
  rcases h01 a with rfl | rfl <;> rcases h01 b with rfl | rfl
  · exact absurd rfl hab
  · exact orbit2_eq _ Cross ⟨_, _, rfl, hab⟩
      (fun g hg e' h' => cross_pres (k2_cls hu g hg) h') (fun f hf => k2_cross_tr hu x y hf)
  · rw [Sym2.eq_swap]
    exact orbit2_eq _ Cross ⟨_, _, rfl, by simp⟩
      (fun g hg e' h' => cross_pres (k2_cls hu g hg) h') (fun f hf => k2_cross_tr hu y x hf)
  · exact absurd rfl hab

theorem zero_ne_one_p : (0 : ZMod p) ≠ 1 := by
  have : Nontrivial (ZMod p) := ZMod.nontrivial_iff.mpr (Fact.out : p.Prime).one_lt.ne'
  exact zero_ne_one

/-- **U₂'s orbitals are A and X.** -/
theorem k2_orbitals {u : ZMod p} (hu : GoodMult u) :
    Evasive.orbitals (U2 p u hu.ne) = {Aset p, Xset p} := by
  ext Q
  simp only [Evasive.orbitals, mem_image, mem_filter, mem_univ, true_and, mem_insert,
    mem_singleton]
  constructor
  · rintro ⟨e, hnd, rfl⟩
    induction e using Sym2.ind with
    | mk a b =>
      have hne : a ≠ b := fun h => hnd (Sym2.mk_isDiag_iff.mpr h)
      by_cases h : a.1 = b.1
      · exact Or.inl (orbit_same hu ⟨a, b, rfl, hne, h⟩)
      · exact Or.inr (orbit_cross hu.ne ⟨a, b, rfl, h⟩)
  · rintro (rfl | rfl)
    · refine ⟨s(((0 : ZMod 2), (0 : ZMod p)), (0, 1)), ?_, orbit_same hu ⟨_, _, rfl, ?_, rfl⟩⟩
      · rw [Sym2.mk_isDiag_iff]; simp
      · simp
    · refine ⟨s(((0 : ZMod 2), (0 : ZMod p)), (1, 0)), ?_, orbit_cross hu.ne ⟨_, _, rfl, by simp⟩⟩
      rw [Sym2.mk_isDiag_iff]; simp

/-- |X| ≥ p². -/
theorem card_cross : p ^ 2 ≤ (Xset p).card := by
  have hsub : (univ : Finset (ZMod p × ZMod p)).image
      (fun xy => s(((0 : ZMod 2), xy.1), (1, xy.2))) ⊆ Xset p := by
    intro f hf
    simp only [mem_image, mem_univ, true_and] at hf
    obtain ⟨xy, rfl⟩ := hf
    simp only [Xset, mem_filter, mem_univ, true_and]
    exact ⟨_, _, rfl, by simp⟩
  have hinj : Function.Injective (fun xy : ZMod p × ZMod p => s(((0 : ZMod 2), xy.1), (1, xy.2))) := by
    rintro ⟨x, y⟩ ⟨x', y'⟩ h
    simp only [Sym2.eq_iff, Prod.mk.injEq] at h
    rcases h with ⟨⟨-, h1⟩, -, h2⟩ | ⟨⟨h, -⟩, -⟩
    · simp [h1, h2]
    · exact absurd h (by decide)
  have := card_le_card hsub
  rw [card_image_of_injective _ hinj, card_univ, Fintype.card_prod, ZMod.card] at this
  rw [sq]; exact this

theorem A_ne_X : Aset p ≠ Xset p := by
  intro h
  have hx : s(((0 : ZMod 2), (0 : ZMod p)), (1, 0)) ∈ Xset p := by
    simp only [Xset, mem_filter, mem_univ, true_and]; exact ⟨_, _, rfl, by simp⟩
  rw [← h] at hx
  simp only [Aset, mem_filter, mem_univ, true_and] at hx
  obtain ⟨u, v, huv, -, h1⟩ := hx
  rw [Sym2.eq_iff] at huv
  rcases huv with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> simp at h1

end TwoPK2
