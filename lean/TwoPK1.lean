import TwoPK2

/-!
# `burnside-ring-view.md` §7.5 Lemma, U₁, and the Theorem for the explicit groups

U₁ = ⟨(e,x) ↦ (e, x+1), (e,x) ↦ (e+1, x), (e,x) ↦ (e, u²x)⟩. With `GoodMult u`
its orbitals are exactly A, O, M (`k1_orbitals`), and any two of them together
have ≥ p² pairs (`k1_big`). `ocr_two_p_explicit` discharges every hypothesis of
`TwoPOCR.ocr_two_p` for U₁, U₂(u), U₃: no property with e_max < p² has χ = 1 on
all three fixed complexes.
-/

namespace TwoPK1
open Finset Equiv Classical TwoPGroups TwoPK2

variable {p : ℕ} [Fact p.Prime]

/-- Cross pair on one level (the matching M). -/
def MPred (e : Sym2 (V p)) : Prop := ∃ u v : V p, s(u, v) = e ∧ u.1 ≠ v.1 ∧ u.2 = v.2
/-- Cross pair on different levels (O). -/
def OPred (e : Sym2 (V p)) : Prop := ∃ u v : V p, s(u, v) = e ∧ u.1 ≠ v.1 ∧ u.2 ≠ v.2

variable (p) in
noncomputable def Mset : Finset (Sym2 (V p)) := univ.filter MPred
variable (p) in
noncomputable def Oset : Finset (Sym2 (V p)) := univ.filter OPred

/-- The class swap. -/
def cs : Perm (V p) := Equiv.prodCongr (Equiv.addRight 1) (Equiv.refl _)
/-- Multiplication by w ≠ 0. -/
def ms (w : ZMod p) (hw : w ≠ 0) : Perm (V p) := Equiv.prodCongr (Equiv.refl _) (Equiv.mulLeft₀ w hw)

variable (p) in
def U1 (u : ZMod p) (hu : u ≠ 0) : Subgroup (Perm (V p)) :=
  Subgroup.closure {tr 1, cs, ms (u ^ 2) (pow_ne_zero 2 hu)}

theorem tr1_mem {u : ZMod p} (hu : u ≠ 0) (j : ZMod p) : tr j ∈ U1 p u hu := by
  have : tr j = (tr (1 : ZMod p)) ^ j.val := by rw [tr_pow, ZMod.natCast_zmod_val]
  rw [this]; exact Subgroup.pow_mem _ (Subgroup.subset_closure (by simp)) _

theorem cs_mem {u : ZMod p} (hu : u ≠ 0) : (cs : Perm (V p)) ∈ U1 p u hu :=
  Subgroup.subset_closure (by simp)

theorem ms_pow_mem {u : ZMod p} (hu : u ≠ 0) (i : ℕ) :
    (ms (u ^ 2) (pow_ne_zero 2 hu)) ^ i ∈ U1 p u hu :=
  Subgroup.pow_mem _ (Subgroup.subset_closure (by simp)) _

theorem ms_pow_apply {w : ZMod p} (hw : w ≠ 0) (i : ℕ) (e : ZMod 2) (x : ZMod p) :
    ((ms w hw) ^ i) (e, x) = (e, w ^ i * x) := by
  induction i generalizing e x with
  | zero => simp
  | succ i ih =>
    rw [pow_succ', Perm.coe_mul, Function.comp_apply, ih]
    ext <;> simp [ms]; ring

theorem k1_pres {u : ZMod p} (hu : u ≠ 0) :
    ∀ g ∈ U1 p u hu, ∀ a b : V p, (g a).1 = (g b).1 ↔ a.1 = b.1 := by
  refine pres_closure _ (fun a b : V p => a.1 = b.1) ?_
  intro s hs a b
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hs
  rcases hs with rfl | rfl | rfl <;> simp [tr, cs, ms]

theorem k1_pres2 {u : ZMod p} (hu : u ≠ 0) :
    ∀ g ∈ U1 p u hu, ∀ a b : V p, (g a).2 = (g b).2 ↔ a.2 = b.2 := by
  refine pres_closure _ (fun a b : V p => a.2 = b.2) ?_
  intro s hs a b
  simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hs
  rcases hs with rfl | rfl | rfl <;> simp [tr, cs, ms, pow_ne_zero 2 hu]

/-- Even powers of u reach ± every unit. -/
theorem even_pow {u : ZMod p} (hu : GoodMult u) (w : ZMod p) (hw : w ≠ 0) :
    ∃ i : ℕ, (u ^ 2) ^ i = w ∨ (u ^ 2) ^ i = -w := by
  obtain ⟨j, hj⟩ := hu.gen w hw
  obtain ⟨m, ⟨r, rfl⟩, hm⟩ := hu.neg
  rcases Nat.even_or_odd j with ⟨i, hi⟩ | ⟨i, hi⟩
  · exact ⟨i, Or.inl (by rw [hj, hi, ← pow_mul]; ring_nf)⟩
  · refine ⟨i + r + 1, Or.inr ?_⟩
    have : (u ^ 2) ^ (i + r + 1) = u ^ j * u ^ (2 * r + 1) := by
      rw [hi, ← pow_add, ← pow_mul]; ring_nf
    rw [this, hm, hj]; ring

/-! ## Transitivity -/

theorem k1_same_tr {u : ZMod p} (hu : GoodMult u) (a : ZMod 2) (x δ : ZMod p) (hδ : δ ≠ 0)
    {f : Sym2 (V p)} (hf : SameCls f) :
    ∃ g ∈ U1 p u hu.ne, Sym2.map g s((a, x), (a, x + δ)) = f := by
  obtain ⟨⟨b, y⟩, ⟨b', y'⟩, rfl, hne, hb⟩ := hf
  simp only at hb; subst hb
  have hε : y' - y ≠ 0 := fun h => hne (by rw [sub_eq_zero] at h; rw [h])
  obtain ⟨i, hi⟩ := even_pow hu ((y' - y) / δ) (div_ne_zero hε hδ)
  have hc : ((cs : Perm (V p)) ^ (b - a).val) (a, x) = (b, x) ∧
      ∀ z, ((cs : Perm (V p)) ^ (b - a).val) (a, z) = (b, z) := by
    have key : ∀ (n : ℕ) (e : ZMod 2) (z : ZMod p), ((cs : Perm (V p)) ^ n) (e, z) = (e + n, z) := by
      intro n; induction n with
      | zero => intro e z; simp
      | succ n ih =>
        intro e z; rw [pow_succ', Perm.coe_mul, Function.comp_apply, ih]
        ext <;> simp [cs]; ring
    refine ⟨?_, fun z => ?_⟩ <;> rw [key, ZMod.natCast_zmod_val] <;> simp
  have hmem : ∀ t, tr t * (cs ^ (b - a).val * ms (u ^ 2) (pow_ne_zero 2 hu.ne) ^ i)
      ∈ U1 p u hu.ne := fun t =>
    mul_mem (tr1_mem hu.ne t) (mul_mem (Subgroup.pow_mem _ (cs_mem hu.ne) _) (ms_pow_mem hu.ne i))
  rcases hi with hs | hs
  · refine ⟨_, hmem (y - (u ^ 2) ^ i * x), ?_⟩
    simp only [Sym2.map_mk, Perm.coe_mul, Function.comp_apply, ms_pow_apply, hc.2, tr]
    have : (u ^ 2) ^ i * δ = y' - y := by rw [hs]; field_simp
    congr 1 <;> ext <;> simp
    linear_combination this
  · refine ⟨_, hmem (y' - (u ^ 2) ^ i * x), ?_⟩
    rw [Sym2.eq_swap]
    simp only [Sym2.map_mk, Perm.coe_mul, Function.comp_apply, ms_pow_apply, hc.2, tr]
    have : (u ^ 2) ^ i * δ = -(y' - y) := by rw [hs]; field_simp
    congr 1 <;> ext <;> simp
    linear_combination this

theorem k1_m_tr {u : ZMod p} (hu : u ≠ 0) (x : ZMod p) {f : Sym2 (V p)} (hf : MPred f) :
    ∃ g ∈ U1 p u hu, Sym2.map g s(((0 : ZMod 2), x), (1, x)) = f := by
  obtain ⟨⟨a, y⟩, ⟨b, y'⟩, rfl, hab, h2⟩ := hf
  simp only at h2 hab; subst h2
  have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
  rcases h01 a with rfl | rfl <;> rcases h01 b with rfl | rfl
  · exact absurd rfl hab
  · exact ⟨tr (y - x), tr1_mem hu _, by simp [Sym2.map_mk, tr]⟩
  · exact ⟨tr (y - x), tr1_mem hu _, by simp [Sym2.map_mk, tr, Sym2.eq_swap]⟩
  · exact absurd rfl hab

theorem k1_o_tr {u : ZMod p} (hu : GoodMult u) (x δ : ZMod p) (hδ : δ ≠ 0)
    {f : Sym2 (V p)} (hf : OPred f) :
    ∃ g ∈ U1 p u hu.ne, Sym2.map g s(((0 : ZMod 2), x), (1, x + δ)) = f := by
  obtain ⟨⟨a, y⟩, ⟨b, y'⟩, rfl, hab, h2⟩ := hf
  simp only at h2 hab
  have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
  -- reduce to a = 0, b = 1
  suffices H : ∀ y y' : ZMod p, y ≠ y' →
      ∃ g ∈ U1 p u hu.ne, Sym2.map g s(((0 : ZMod 2), x), (1, x + δ)) = s((0, y), (1, y')) by
    rcases h01 a with rfl | rfl <;> rcases h01 b with rfl | rfl
    · exact absurd rfl hab
    · exact H y y' h2
    · obtain ⟨g, hg, h⟩ := H y' y (Ne.symm h2); exact ⟨g, hg, by rw [h, Sym2.eq_swap]⟩
    · exact absurd rfl hab
  intro y y' hyy
  have hε : y' - y ≠ 0 := fun h => hyy (by rw [sub_eq_zero] at h; rw [h])
  obtain ⟨i, hi⟩ := even_pow hu ((y' - y) / δ) (div_ne_zero hε hδ)
  have hm := ms_pow_mem hu.ne i
  rcases hi with hs | hs
  · refine ⟨tr (y - (u ^ 2) ^ i * x) * ms (u ^ 2) (pow_ne_zero 2 hu.ne) ^ i,
      mul_mem (tr1_mem hu.ne _) hm, ?_⟩
    simp only [Sym2.map_mk, Perm.coe_mul, Function.comp_apply, ms_pow_apply, tr]
    have : (u ^ 2) ^ i * δ = y' - y := by rw [hs]; field_simp
    congr 1 <;> ext <;> simp
    linear_combination this
  · refine ⟨tr (y' - (u ^ 2) ^ i * x) * (cs * ms (u ^ 2) (pow_ne_zero 2 hu.ne) ^ i),
      mul_mem (tr1_mem hu.ne _) (mul_mem (cs_mem hu.ne) hm), ?_⟩
    rw [Sym2.eq_swap]
    simp only [Sym2.map_mk, Perm.coe_mul, Function.comp_apply, ms_pow_apply, tr, cs]
    have : (u ^ 2) ^ i * δ = -(y' - y) := by rw [hs]; field_simp
    congr 1 <;> ext <;> simp <;> first | rfl | linear_combination this

/-! ## A good multiplier exists at p ≡ 3 (mod 4) -/

theorem goodMult_exists (hp4 : p % 4 = 3) : ∃ u : ZMod p, GoodMult u := by
  obtain ⟨g, hg⟩ := IsCyclic.exists_generator (α := (ZMod p)ˣ)
  have hpow : ∀ x : (ZMod p)ˣ, ∃ n : ℕ, g ^ n = x := fun x =>
    (mem_powers_iff_mem_zpowers.mpr (hg x))
  have gen : ∀ w : ZMod p, w ≠ 0 → ∃ j, w = (g : ZMod p) ^ j := by
    intro w hw
    obtain ⟨n, hn⟩ := hpow (Units.mk0 w hw)
    exact ⟨n, by rw [← Units.val_pow_eq_pow_val, hn]; rfl⟩
  refine ⟨g, ⟨g.ne_zero, gen, ?_⟩⟩
  obtain ⟨k, hk⟩ := gen (-1) (neg_ne_zero.mpr one_ne_zero)
  refine ⟨k, ?_, hk.symm⟩
  rcases Nat.even_or_odd k with ⟨r, rfl⟩ | h
  · exfalso
    have : IsSquare (-1 : ZMod p) := ⟨(g : ZMod p) ^ r, by rw [hk, pow_add]⟩
    exact (ZMod.exists_sq_eq_neg_one_iff.mp this) hp4
  · exact h

/-! ## The orbitals of U₁ -/

omit [Fact p.Prime] in
theorem m_pres {g : Perm (V p)} (h1 : ∀ a b : V p, (g a).1 = (g b).1 ↔ a.1 = b.1)
    (h2 : ∀ a b : V p, (g a).2 = (g b).2 ↔ a.2 = b.2) {e : Sym2 (V p)} (he : MPred e) :
    MPred (Sym2.map g e) := by
  obtain ⟨a, b, rfl, hab, h⟩ := he
  exact ⟨g a, g b, rfl, fun h' => hab ((h1 a b).mp h'), (h2 a b).mpr h⟩

omit [Fact p.Prime] in
theorem o_pres {g : Perm (V p)} (h1 : ∀ a b : V p, (g a).1 = (g b).1 ↔ a.1 = b.1)
    (h2 : ∀ a b : V p, (g a).2 = (g b).2 ↔ a.2 = b.2) {e : Sym2 (V p)} (he : OPred e) :
    OPred (Sym2.map g e) := by
  obtain ⟨a, b, rfl, hab, h⟩ := he
  exact ⟨g a, g b, rfl, fun h' => hab ((h1 a b).mp h'), fun h' => h ((h2 a b).mp h')⟩

theorem k1_orbit_same {u : ZMod p} (hu : GoodMult u) {e : Sym2 (V p)} (he : SameCls e) :
    D2.orbit2 (U1 p u hu.ne) e = Aset p := by
  obtain ⟨⟨a, x⟩, ⟨a', y⟩, rfl, hne, h⟩ := he
  simp only at h; subst h
  have hδ : y - x ≠ 0 := fun h0 => hne (by rw [sub_eq_zero] at h0; rw [h0])
  have he : s(((a, x) : V p), (a, y)) = s((a, x), (a, x + (y - x))) := by
    rw [show x + (y - x) = y by ring]
  rw [he]
  exact orbit2_eq _ SameCls (he ▸ ⟨_, _, rfl, hne, rfl⟩)
    (fun g hg e' h' => sameCls_pres (k1_pres hu.ne g hg) h')
    (fun f hf => k1_same_tr hu a x (y - x) hδ hf)

theorem k1_orbit_m {u : ZMod p} (hu : u ≠ 0) {e : Sym2 (V p)} (he : MPred e) :
    D2.orbit2 (U1 p u hu) e = Mset p := by
  obtain ⟨⟨a, x⟩, ⟨b, y⟩, rfl, hab, h⟩ := he
  simp only at h hab; subst h
  have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
  have pres := fun g hg e' (h' : MPred e') => m_pres (k1_pres hu g hg) (k1_pres2 hu g hg) h'
  rcases h01 a with rfl | rfl <;> rcases h01 b with rfl | rfl
  · exact absurd rfl hab
  · exact orbit2_eq _ MPred ⟨_, _, rfl, by simp, rfl⟩ pres (fun f hf => k1_m_tr hu x hf)
  · rw [Sym2.eq_swap]
    exact orbit2_eq _ MPred ⟨_, _, rfl, by simp, rfl⟩ pres (fun f hf => k1_m_tr hu x hf)
  · exact absurd rfl hab

theorem k1_orbit_o {u : ZMod p} (hu : GoodMult u) {e : Sym2 (V p)} (he : OPred e) :
    D2.orbit2 (U1 p u hu.ne) e = Oset p := by
  obtain ⟨⟨a, x⟩, ⟨b, y⟩, rfl, hab, h⟩ := he
  simp only at h hab
  have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
  have pres := fun g hg e' (h' : OPred e') =>
    o_pres (k1_pres hu.ne g hg) (k1_pres2 hu.ne g hg) h'
  have go : ∀ x y : ZMod p, x ≠ y →
      D2.orbit2 (U1 p u hu.ne) s(((0 : ZMod 2), x), (1, y)) = Oset p := by
    intro x y hxy
    have hδ : y - x ≠ 0 := fun h0 => hxy (by rw [sub_eq_zero] at h0; rw [h0])
    have he : s((((0 : ZMod 2), x) : V p), (1, y)) = s((0, x), (1, x + (y - x))) := by
      rw [show x + (y - x) = y by ring]
    rw [he]
    exact orbit2_eq _ OPred (he ▸ ⟨_, _, rfl, by simp, hxy⟩) pres
      (fun f hf => k1_o_tr hu x (y - x) hδ hf)
  rcases h01 a with rfl | rfl <;> rcases h01 b with rfl | rfl
  · exact absurd rfl hab
  · exact go x y h
  · rw [Sym2.eq_swap]; exact go y x (Ne.symm h)
  · exact absurd rfl hab

theorem k1_orbitals {u : ZMod p} (hu : GoodMult u) :
    Evasive.orbitals (U1 p u hu.ne) = {Aset p, Oset p, Mset p} := by
  ext Q
  simp only [Evasive.orbitals, mem_image, mem_filter, mem_univ, true_and, mem_insert,
    mem_singleton]
  constructor
  · rintro ⟨e, hnd, rfl⟩
    induction e using Sym2.ind with
    | mk a b =>
      have hne : a ≠ b := fun h => hnd (Sym2.mk_isDiag_iff.mpr h)
      by_cases h1 : a.1 = b.1
      · exact Or.inl (k1_orbit_same hu ⟨a, b, rfl, hne, h1⟩)
      · by_cases h2 : a.2 = b.2
        · exact Or.inr (Or.inr (k1_orbit_m hu.ne ⟨a, b, rfl, h1, h2⟩))
        · exact Or.inr (Or.inl (k1_orbit_o hu ⟨a, b, rfl, h1, h2⟩))
  · rintro (rfl | rfl | rfl)
    · refine ⟨s(((0 : ZMod 2), (0 : ZMod p)), (0, 1)), ?_, k1_orbit_same hu ⟨_, _, rfl, ?_, rfl⟩⟩
      · rw [Sym2.mk_isDiag_iff]; simp
      · simp
    · refine ⟨s(((0 : ZMod 2), (0 : ZMod p)), (1, 1)), ?_, k1_orbit_o hu ⟨_, _, rfl, by simp, by simp⟩⟩
      rw [Sym2.mk_isDiag_iff]; simp
    · refine ⟨s(((0 : ZMod 2), (0 : ZMod p)), (1, 0)), ?_, k1_orbit_m hu.ne ⟨_, _, rfl, by simp, rfl⟩⟩
      rw [Sym2.mk_isDiag_iff]; simp

/-! ## Sizes -/

theorem card_M : (Mset p).card ≤ p := by
  have hsub : Mset p ⊆ (univ : Finset (ZMod p)).image (fun x => s(((0 : ZMod 2), x), (1, x))) := by
    intro f hf
    simp only [Mset, mem_filter, mem_univ, true_and] at hf
    obtain ⟨⟨a, x⟩, ⟨b, y⟩, rfl, hab, h⟩ := hf
    simp only at h hab; subst h
    have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
    simp only [mem_image, mem_univ, true_and]
    rcases h01 a with rfl | rfl <;> rcases h01 b with rfl | rfl
    · exact absurd rfl hab
    · exact ⟨x, rfl⟩
    · exact ⟨x, Sym2.eq_swap⟩
    · exact absurd rfl hab
  calc _ ≤ _ := card_le_card hsub
    _ ≤ (univ : Finset (ZMod p)).card := card_image_le
    _ = p := by simp

theorem card_O : (Oset p).card ≤ p * p - p := by
  have hsub : Oset p ⊆ (univ : Finset (ZMod p)).offDiag.image
      (fun xy => s(((0 : ZMod 2), xy.1), (1, xy.2))) := by
    intro f hf
    simp only [Oset, mem_filter, mem_univ, true_and] at hf
    obtain ⟨⟨a, x⟩, ⟨b, y⟩, rfl, hab, h⟩ := hf
    simp only at h hab
    have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
    simp only [mem_image, mem_offDiag, mem_univ, true_and]
    rcases h01 a with rfl | rfl <;> rcases h01 b with rfl | rfl
    · exact absurd rfl hab
    · exact ⟨(x, y), h, rfl⟩
    · exact ⟨(y, x), Ne.symm h, Sym2.eq_swap⟩
    · exact absurd rfl hab
  calc _ ≤ _ := card_le_card hsub
    _ ≤ _ := card_image_le
    _ = p * p - p := by rw [offDiag_card]; simp

theorem card_nondiag :
    ((univ : Finset (Sym2 (V p))).filter (fun e => ¬ e.IsDiag)).card = p * (2 * p - 1) := by
  rw [← Fintype.card_subtype, Sym2.card_subtype_not_diag, Fintype.card_prod, ZMod.card, ZMod.card,
    Nat.choose_two_right]
  have hp := (Fact.out : p.Prime).two_le
  obtain ⟨q, rfl⟩ : ∃ q, p = q + 1 := ⟨p - 1, by omega⟩
  rw [show 2 * (q + 1) * (2 * (q + 1) - 1) = 2 * ((q + 1) * (2 * (q + 1) - 1)) by ring]
  simp

theorem nondiag_sub : (univ : Finset (Sym2 (V p))).filter (fun e => ¬ e.IsDiag) ⊆
    Aset p ∪ Oset p ∪ Mset p := by
  intro e he
  simp only [mem_filter, mem_univ, true_and] at he
  induction e using Sym2.ind with
  | mk a b =>
    have hne : a ≠ b := fun h => he (Sym2.mk_isDiag_iff.mpr h)
    simp only [mem_union, Aset, Oset, Mset, mem_filter, mem_univ, true_and]
    by_cases h1 : a.1 = b.1
    · exact Or.inl (Or.inl ⟨a, b, rfl, hne, h1⟩)
    · by_cases h2 : a.2 = b.2
      · exact Or.inr ⟨a, b, rfl, h1, h2⟩
      · exact Or.inl (Or.inr ⟨a, b, rfl, h1, h2⟩)

theorem cross_sub : Xset p ⊆ Oset p ∪ Mset p := by
  intro e he
  simp only [Xset, mem_filter, mem_univ, true_and] at he
  obtain ⟨a, b, rfl, h1⟩ := he
  simp only [mem_union, Oset, Mset, mem_filter, mem_univ, true_and]
  by_cases h2 : a.2 = b.2
  · exact Or.inr ⟨a, b, rfl, h1, h2⟩
  · exact Or.inl ⟨a, b, rfl, h1, h2⟩

theorem big_AM : p ^ 2 ≤ (Aset p ∪ Mset p).card := by
  have h1 := card_le_card (nondiag_sub (p := p))
  have h2 := card_union_le (Aset p ∪ Mset p) (Oset p)
  rw [show Aset p ∪ Oset p ∪ Mset p = Aset p ∪ Mset p ∪ Oset p by
    ext; simp [or_comm, or_assoc]] at h1
  rw [card_nondiag] at h1
  have hO := card_O (p := p)
  have hp := (Fact.out : p.Prime).two_le
  have e1 : p * (2 * p - 1) = p * p + (p * p - p) := by
    rw [Nat.mul_sub_one, show p * (2 * p) = p * p + p * p by ring]
    have := Nat.le_mul_self p; omega
  rw [sq]; omega

theorem big_AO : p ^ 2 ≤ (Aset p ∪ Oset p).card := by
  have h1 := card_le_card (nondiag_sub (p := p))
  have h2 := card_union_le (Aset p ∪ Oset p) (Mset p)
  rw [card_nondiag] at h1
  have hM := card_M (p := p)
  have hp := (Fact.out : p.Prime).two_le
  have e1 : p * (2 * p - 1) ≥ p * p + p := by
    have : 2 * p - 1 ≥ p + 1 := by omega
    calc p * (2 * p - 1) ≥ p * (p + 1) := Nat.mul_le_mul_left _ this
      _ = p * p + p := by ring
  rw [sq]; omega

theorem big_OM : p ^ 2 ≤ (Oset p ∪ Mset p).card :=
  card_cross.trans (card_le_card cross_sub)

theorem k1_big {u : ZMod p} (hu : GoodMult u) :
    ∀ a ∈ Evasive.orbitals (U1 p u hu.ne), ∀ b ∈ Evasive.orbitals (U1 p u hu.ne), a ≠ b →
      p ^ 2 ≤ (a ∪ b).card := by
  rw [k1_orbitals hu]
  intro a ha b hb hab
  simp only [mem_insert, mem_singleton] at ha hb
  have hAO := big_AO (p := p); have hAM := big_AM (p := p); have hOM := big_OM (p := p)
  rcases ha with rfl | rfl | rfl <;> rcases hb with rfl | rfl | rfl <;>
    first | exact absurd rfl hab | assumption | (rwa [union_comm])

/-! ## Distinctness -/

theorem m_mem : s(((0 : ZMod 2), (0 : ZMod p)), (1, 0)) ∈ Mset p := by
  simp only [Mset, mem_filter, mem_univ, true_and]; exact ⟨_, _, rfl, by simp, rfl⟩

theorem o_mem : s(((0 : ZMod 2), (0 : ZMod p)), (1, 1)) ∈ Oset p := by
  simp only [Oset, mem_filter, mem_univ, true_and]; exact ⟨_, _, rfl, by simp, by simp⟩

theorem not_A_of_cross {x y : ZMod p} : s(((0 : ZMod 2), x), (1, y)) ∉ Aset p := by
  simp only [Aset, mem_filter, mem_univ, true_and]
  rintro ⟨a, b, h, -, h1⟩
  rw [Sym2.eq_iff] at h
  rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> simp at h1

theorem A_ne_O : Aset p ≠ Oset p := fun h => not_A_of_cross (h ▸ o_mem)
theorem A_ne_M : Aset p ≠ Mset p := fun h => not_A_of_cross (h ▸ m_mem)
theorem O_ne_M : Oset p ≠ Mset p := by
  intro h
  have := h ▸ m_mem (p := p)
  simp only [Oset, mem_filter, mem_univ, true_and] at this
  obtain ⟨a, b, hab, -, h2⟩ := this
  rw [Sym2.eq_iff] at hab
  rcases hab with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> simp at h2

theorem Mset_eq : Mset p = Mm p := by
  ext f
  simp only [Mset, Mm, mem_filter, mem_univ, true_and, mem_image]
  constructor
  · rintro ⟨⟨a, x⟩, ⟨b, y⟩, rfl, hab, h⟩
    simp only at h hab; subst h
    have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
    rcases h01 a with rfl | rfl <;> rcases h01 b with rfl | rfl
    · exact absurd rfl hab
    · exact ⟨x, rfl⟩
    · exact ⟨x, Sym2.eq_swap⟩
    · exact absurd rfl hab
  · rintro ⟨x, rfl⟩; exact ⟨_, _, rfl, by simp, rfl⟩

/-! ## The Theorem for the explicit groups -/

/-- **`burnside-ring-view.md` §7.5 Theorem, for the explicit U₁, U₂, U₃** (p ≡ 3 (mod 4)):
no graph property P on {0,1} × ℤ/p with e_max < p² has χ(Δ_P^{U_i}) = 1 for all three. -/
theorem ocr_two_p_explicit (hp4 : p % 4 = 3) :
    ∃ u : ZMod p, ∃ hu : GoodMult u, ∀ P : Evasive.DownProp (V p), Evasive.EmaxLt P (p ^ 2) →
      ¬ (Evasive.chiFix P (U1 p u hu.ne) = 1 ∧ Evasive.chiFix P (U2 p u hu.ne) = 1 ∧
        Evasive.chiFix P (U3 p) = 1) := by
  obtain ⟨u, hu⟩ := goodMult_exists hp4
  refine ⟨u, hu, fun P hP => ?_⟩
  have h3 := k3_copy (p := p)
  rw [← Mset_eq] at h3
  exact TwoPOCR.ocr_two_p P hP (U1 p u hu.ne) (U2 p u hu.ne) (U3 p)
    (k2_orbitals hu) A_ne_X card_cross h3 (k1_orbitals hu) A_ne_O A_ne_M O_ne_M (k1_big hu)

end TwoPK1
