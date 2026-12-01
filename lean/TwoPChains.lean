import TwoPK1
import Chain

/-!
# `burnside-ring-view.md` §7.5 Lemma: U₁, U₂, U₃ are p-by-cyclic

Each U_i gets an Oliver chain with trivial top, for every top prime q (`chain_of_hom`:
a homomorphism to a cyclic group with p-group kernel). So χ ≡ 1 (mod q) for every q,
i.e. χ = 1, is exactly what KSS–Oliver gives at these groups, and
`ocr_two_p_evasive` turns `TwoPK1.ocr_two_p_explicit` into: under `HypKSSOliver`,
every graph property on 2p points with e_max < p² is evasive — M\*_OCR(2p) ≥ p².
-/

namespace TwoPChains
open Finset Equiv Classical TwoPGroups TwoPK2 TwoPK1

/-! ## Generic: a cyclic quotient with p-group kernel -/

theorem chain_of_hom {H C : Type*} [Group H] [Group C] [IsCyclic C] (φ : H →* C) {p : ℕ}
    (hk : IsPGroup p φ.ker) (q : ℕ) : Nonempty (Chain.OliverChain H p q) := by
  let ψ : (⊤ : Subgroup H) →* C := φ.comp (⊤ : Subgroup H).subtype
  have hker : ψ.ker = φ.ker.subgroupOf ⊤ := by
    ext g; simp [ψ, Subgroup.mem_subgroupOf]
  have e : ((⊤ : Subgroup H) ⧸ φ.ker.subgroupOf ⊤) ≃* ψ.range :=
    (QuotientGroup.quotientMulEquivOfEq hker.symm).trans (QuotientGroup.quotientKerEquivRange ψ)
  refine ⟨⟨⊤, φ.ker, inferInstance, inferInstance, le_top, hk, ?_, ?_⟩⟩
  · exact isCyclic_of_surjective e.symm.toMonoidHom e.symm.surjective
  · intro g
    refine ⟨0, ?_⟩
    simp only [pow_zero, pow_one]
    induction g using QuotientGroup.induction_on with
    | H g => exact (QuotientGroup.eq_one_iff g).mpr (Subgroup.mem_top g)

variable {p : ℕ} [Fact p.Prime]

/-! ## U₃: shift of the second coordinate -/

/-- g shifts every second coordinate by c. -/
def Shift (g : Perm (V p)) (c : ZMod p) : Prop := ∀ v : V p, (g v).2 = v.2 + c

theorem k3_shift : ∀ g ∈ U3 p, ∃ c, Shift g c := by
  intro g hg
  induction hg using Subgroup.closure_induction with
  | mem s hs =>
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hs
    rcases hs with rfl | rfl
    · exact ⟨1, fun v => by simp [tr]⟩
    · refine ⟨0, fun ⟨e, x⟩ => ?_⟩
      have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
      by_cases hx : x = 0
      · subst hx
        rcases h01 e with rfl | rfl
        · simp [sw, swap_apply_left]
        · simp [sw, swap_apply_right]
      · rw [sw, swap_apply_of_ne_of_ne (by simp [hx]) (by simp [hx])]; simp
  | one => exact ⟨0, fun v => by simp⟩
  | mul a b _ _ ha hb =>
    obtain ⟨c, hc⟩ := ha; obtain ⟨d, hd⟩ := hb
    exact ⟨d + c, fun v => by simp only [Perm.coe_mul, Function.comp_apply]; rw [hc, hd]; ring⟩
  | inv a _ ha =>
    obtain ⟨c, hc⟩ := ha
    refine ⟨-c, fun v => ?_⟩
    have := hc (a⁻¹ v)
    simp at this
    linear_combination -this

theorem shift_eq {g : Perm (V p)} {c : ZMod p} (h : Shift g c) : c = (g (0, 0)).2 := by
  rw [h]; simp

/-- A permutation fixing every second coordinate is an involution. -/
theorem involution_of_shift0 {g : Perm (V p)} (h : Shift g 0) : g * g = 1 := by
  ext1 ⟨e, x⟩
  simp only [Perm.coe_mul, Function.comp_apply, Perm.coe_one, id]
  have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
  have hg1 : (g (e, x)).2 = x := by rw [h]; simp
  have h2 : ∀ a b : ZMod 2, a ≠ b → a = b + 1 := by decide
  have h3 : ∀ a : ZMod 2, a + 1 + 1 = a := by decide
  by_cases hfix : g (e, x) = (e, x)
  · rw [hfix, hfix]
  · have hw : g (e, x) = (e + 1, x) := by
      refine Prod.ext (h2 _ _ (fun h' => hfix (Prod.ext h' hg1))) hg1
    have hg2 : (g (e + 1, x)).2 = x := by rw [h]; simp
    have hne : g (e + 1, x) ≠ (e + 1, x) := fun h' => hfix (g.injective (by rw [hw, h']))
    rw [hw]
    refine Prod.ext ?_ hg2
    have hne1 : (g (e + 1, x)).1 ≠ e + 1 := fun h' => hne (Prod.ext h' hg2)
    rw [h2 _ _ hne1]; exact h3 e

noncomputable def k3Hom : (U3 p) →* Multiplicative (ZMod p) where
  toFun g := Multiplicative.ofAdd ((g.1 (0, 0)).2)
  map_one' := by simp
  map_mul' a b := by
    obtain ⟨c, hc⟩ := k3_shift a.1 a.2
    obtain ⟨d, hd⟩ := k3_shift b.1 b.2
    simp only [Subgroup.coe_mul, Perm.coe_mul, Function.comp_apply]
    rw [hc, ← ofAdd_add, shift_eq hc]
    congr 1; ring

theorem k3_kernel : IsPGroup 2 (k3Hom (p := p)).ker := by
  intro ⟨g, hg⟩
  refine ⟨1, ?_⟩
  obtain ⟨c, hc⟩ := k3_shift g.1 g.2
  have h0 : c = 0 := by
    have := (MonoidHom.mem_ker.mp hg)
    simp only [k3Hom, MonoidHom.coe_mk] at this
    rw [shift_eq hc]; exact (ofAdd_eq_one.mp this)
  subst h0
  apply Subtype.ext; apply Subtype.ext
  simp only [pow_one, pow_two, Subgroup.coe_mul, Subgroup.coe_one]
  exact involution_of_shift0 hc

theorem k3_chain (q : ℕ) : Nonempty (Chain.OliverChain (U3 p) 2 q) :=
  chain_of_hom k3Hom k3_kernel q

/-! ## Translations have order p -/

theorem trans_pow {g : Perm (V p)} {t : ZMod p} (h : ∀ v : V p, g v = (v.1, v.2 + t)) :
    ∀ n : ℕ, ∀ v : V p, (g ^ n) v = (v.1, v.2 + n * t) := by
  intro n; induction n with
  | zero => intro v; simp
  | succ n ih => intro v; rw [pow_succ', Perm.coe_mul, Function.comp_apply, ih, h]; push_cast; ext <;> simp; ring

theorem trans_order {g : Perm (V p)} {t : ZMod p} (h : ∀ v : V p, g v = (v.1, v.2 + t)) :
    g ^ p = 1 := by
  ext1 v; rw [trans_pow h p v]; simp

/-! ## Squares -/

theorem sq_mul_iff {a b : ZMod p} (ha : a ≠ 0) (hb : b ≠ 0) :
    IsSquare (a * b) ↔ (IsSquare a ↔ IsSquare b) := by
  have hab : a * b ≠ 0 := mul_ne_zero ha hb
  rw [← quadraticChar_one_iff_isSquare ha, ← quadraticChar_one_iff_isSquare hb,
    ← quadraticChar_one_iff_isSquare hab, map_mul]
  rcases quadraticChar_dichotomy ha with h1 | h1 <;> rcases quadraticChar_dichotomy hb with h2 | h2 <;>
    rw [h1, h2] <;> norm_num

/-! ## U₁: (e, x) ↦ (e + s, w·x + t), w a nonzero square -/

def Aff1 (g : Perm (V p)) (s : ZMod 2) (w t : ZMod p) : Prop :=
  w ≠ 0 ∧ IsSquare w ∧ ∀ e x, g (e, x) = (e + s, w * x + t)

theorem k1_aff {u : ZMod p} (hu : u ≠ 0) : ∀ g ∈ U1 p u hu, ∃ s w t, Aff1 g s w t := by
  intro g hg
  induction hg using Subgroup.closure_induction with
  | mem s hs =>
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hs
    rcases hs with rfl | rfl | rfl
    · exact ⟨0, 1, 1, one_ne_zero, ⟨1, by ring⟩, fun e x => by simp [tr]⟩
    · exact ⟨1, 1, 0, one_ne_zero, ⟨1, by ring⟩, fun e x => by simp [cs]⟩
    · exact ⟨0, u ^ 2, 0, pow_ne_zero 2 hu, ⟨u, by ring⟩, fun e x => by simp [ms]⟩
  | one => exact ⟨0, 1, 0, one_ne_zero, ⟨1, by ring⟩, fun e x => by simp⟩
  | mul a b _ _ ha hb =>
    obtain ⟨s1, w1, t1, h1, q1, f1⟩ := ha
    obtain ⟨s2, w2, t2, h2, q2, f2⟩ := hb
    refine ⟨s2 + s1, w1 * w2, w1 * t2 + t1, mul_ne_zero h1 h2, q1.mul q2, fun e x => ?_⟩
    simp only [Perm.coe_mul, Function.comp_apply, f2, f1]; ext <;> simp <;> ring
  | inv a _ ha =>
    obtain ⟨s, w, t, h, q, f⟩ := ha
    refine ⟨-s, w⁻¹, -(w⁻¹ * t), inv_ne_zero h, q.inv, fun e x => ?_⟩
    rw [Perm.inv_eq_iff_eq, f]; refine Prod.ext (by dsimp only; abel) ?_; dsimp only; field_simp; ring

theorem aff1_s {g : Perm (V p)} {s w t} (h : Aff1 g s w t) : s = (g (0, 0)).1 := by
  rw [h.2.2]; simp
theorem aff1_t {g : Perm (V p)} {s w t} (h : Aff1 g s w t) : t = (g (0, 0)).2 := by
  rw [h.2.2]; simp
theorem aff1_w {g : Perm (V p)} {s w t} (h : Aff1 g s w t) : w = (g (0, 1)).2 - (g (0, 0)).2 := by
  rw [h.2.2, h.2.2]; simp

/-- ±1 by the class shift. -/
def sg (s : ZMod 2) : ZMod p := if s = 0 then 1 else -1

theorem sg_add (a b : ZMod 2) : sg (p := p) (a + b) = sg a * sg b := by
  have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
  have h11 : (1 : ZMod 2) + 1 = 0 := by decide
  have h10 : (1 : ZMod 2) ≠ 0 := by decide
  rcases h01 a with rfl | rfl <;> rcases h01 b with rfl | rfl <;> simp [sg, h11, h10]

theorem sg_ne (s : ZMod 2) : sg (p := p) s ≠ 0 := by
  unfold sg; split_ifs <;> simp

/-- The value of g's affine form: sg(s)·w. -/
noncomputable def k1Val (g : Perm (V p)) : ZMod p :=
  sg (g (0, 0)).1 * ((g (0, 1)).2 - (g (0, 0)).2)

theorem k1Val_eq {g : Perm (V p)} {s w t} (h : Aff1 g s w t) : k1Val g = sg s * w := by
  rw [k1Val, ← aff1_s h, ← aff1_w h]

noncomputable def k1Hom {u : ZMod p} (hu : u ≠ 0) : (U1 p u hu) →* (ZMod p)ˣ where
  toFun g := if h : k1Val g.1 ≠ 0 then Units.mk0 _ h else 1
  map_one' := by
    have : k1Val (1 : Perm (V p)) = 1 := by simp [k1Val, sg]
    simp [this]
  map_mul' a b := by
    obtain ⟨s1, w1, t1, A⟩ := k1_aff hu a.1 a.2
    obtain ⟨s2, w2, t2, B⟩ := k1_aff hu b.1 b.2
    have AB : Aff1 (a.1 * b.1) (s2 + s1) (w1 * w2) (w1 * t2 + t1) :=
      ⟨mul_ne_zero A.1 B.1, A.2.1.mul B.2.1, fun e x => by
        simp only [Perm.coe_mul, Function.comp_apply, A.2.2, B.2.2]; ext <;> simp <;> ring⟩
    have ha : k1Val a.1 ≠ 0 := by rw [k1Val_eq A]; exact mul_ne_zero (sg_ne _) A.1
    have hb : k1Val b.1 ≠ 0 := by rw [k1Val_eq B]; exact mul_ne_zero (sg_ne _) B.1
    have hab : k1Val (a * b).1 ≠ 0 := by
      rw [Subgroup.coe_mul, k1Val_eq AB]; exact mul_ne_zero (sg_ne _) (mul_ne_zero A.1 B.1)
    simp only [ne_eq, ha, hb, hab, not_false_eq_true, ↓reduceDIte]
    ext
    simp only [Units.val_mk0, Units.val_mul, Subgroup.coe_mul]
    rw [k1Val_eq AB, k1Val_eq A, k1Val_eq B, sg_add]; ring

theorem k1_kernel {u : ZMod p} (hu : u ≠ 0) (hp4 : p % 4 = 3) : IsPGroup p (k1Hom hu).ker := by
  intro ⟨g, hg⟩
  refine ⟨1, ?_⟩
  obtain ⟨s, w, t, A⟩ := k1_aff hu g.1 g.2
  have hv : k1Val g.1 = 1 := by
    have h1 := MonoidHom.mem_ker.mp hg
    have hne : k1Val g.1 ≠ 0 := by rw [k1Val_eq A]; exact mul_ne_zero (sg_ne _) A.1
    simp only [k1Hom, MonoidHom.coe_mk, OneHom.coe_mk, ne_eq, hne, not_false_eq_true, ↓reduceDIte] at h1
    exact congrArg Units.val h1 |>.trans (by simp)
  rw [k1Val_eq A] at hv
  have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
  have hs : s = 0 := by
    rcases h01 s with h | h
    · exact h
    · exfalso
      have h10 : (1 : ZMod 2) ≠ 0 := by decide
      simp only [h, sg, h10, ↓reduceIte] at hv
      have : w = -1 := by linear_combination -hv
      exact (ZMod.exists_sq_eq_neg_one_iff.mp (this ▸ A.2.1)) hp4
  simp only [hs, sg, ↓reduceIte, one_mul] at hv
  subst hs hv
  apply Subtype.ext; apply Subtype.ext
  simp only [pow_one, Subgroup.coe_pow, Subgroup.coe_one]
  exact trans_order (t := t) (fun v => by rw [A.2.2]; simp)

theorem k1_chain {u : ZMod p} (hu : u ≠ 0) (hp4 : p % 4 = 3) (q : ℕ) :
    Nonempty (Chain.OliverChain (U1 p u hu) p q) :=
  chain_of_hom (k1Hom hu) (k1_kernel hu hp4) q

/-! ## U₂: (e, x) ↦ (e + s, w·x + t(e)), w a square exactly when s = 0 -/

def Aff2 (g : Perm (V p)) (s : ZMod 2) (w : ZMod p) (t : ZMod 2 → ZMod p) : Prop :=
  w ≠ 0 ∧ (IsSquare w ↔ s = 0) ∧ ∀ e x, g (e, x) = (e + s, w * x + t e)

theorem not_square_u {u : ZMod p} (hu : GoodMult u) (hp4 : p % 4 = 3) : ¬ IsSquare u := by
  rintro ⟨v, rfl⟩
  obtain ⟨m, -, hm⟩ := hu.neg
  apply ZMod.exists_sq_eq_neg_one_iff.mp _ hp4
  exact ⟨v ^ m, by rw [← hm]; ring⟩

theorem k2_aff {u : ZMod p} (hu : GoodMult u) (hp4 : p % 4 = 3) :
    ∀ g ∈ U2 p u hu.ne, ∃ s w t, Aff2 g s w t := by
  have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
  intro g hg
  induction hg using Subgroup.closure_induction with
  | mem s hs =>
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hs
    rcases hs with rfl | rfl | rfl
    · exact ⟨0, 1, fun e => if e = 0 then 1 else 0, one_ne_zero, by simp [show IsSquare (1 : ZMod p) from ⟨1, (mul_one 1).symm⟩],
        fun e x => by simp [tc_apply]⟩
    · exact ⟨0, 1, fun e => if e = 1 then 1 else 0, one_ne_zero, by simp [show IsSquare (1 : ZMod p) from ⟨1, (mul_one 1).symm⟩],
        fun e x => by simp [tc_apply]⟩
    · refine ⟨1, u, fun _ => 0, hu.ne, ?_, fun e x => by simp [gm]⟩
      exact ⟨fun h => absurd h (not_square_u hu hp4), fun h => absurd h (by decide)⟩
  | one => exact ⟨0, 1, fun _ => 0, one_ne_zero, by simp [show IsSquare (1 : ZMod p) from ⟨1, (mul_one 1).symm⟩], fun e x => by simp⟩
  | mul a b _ _ ha hb =>
    obtain ⟨s1, w1, t1, h1, q1, f1⟩ := ha
    obtain ⟨s2, w2, t2, h2, q2, f2⟩ := hb
    refine ⟨s2 + s1, w1 * w2, fun e => w1 * t2 e + t1 (e + s2), mul_ne_zero h1 h2, ?_, fun e x => ?_⟩
    · rw [sq_mul_iff h1 h2, q1, q2]
      rcases h01 s1 with rfl | rfl <;> rcases h01 s2 with rfl | rfl <;> decide
    · simp only [Perm.coe_mul, Function.comp_apply, f2, f1]; ext <;> simp <;> ring
  | inv a _ ha =>
    obtain ⟨s, w, t, h, q, f⟩ := ha
    refine ⟨-s, w⁻¹, fun e => -(w⁻¹ * t (e + -s)), inv_ne_zero h, ?_, fun e x => ?_⟩
    · rw [isSquare_inv, q]; rcases h01 s with rfl | rfl <;> decide
    · rw [Perm.inv_eq_iff_eq, f]; refine Prod.ext (by dsimp only; abel) ?_; dsimp only; field_simp; ring

theorem aff2_w {g : Perm (V p)} {s w t} (h : Aff2 g s w t) : w = (g (0, 1)).2 - (g (0, 0)).2 := by
  rw [h.2.2, h.2.2]; simp

noncomputable def k2Val (g : Perm (V p)) : ZMod p := (g (0, 1)).2 - (g (0, 0)).2

noncomputable def k2Hom {u : ZMod p} (hu : GoodMult u) (hp4 : p % 4 = 3) :
    (U2 p u hu.ne) →* (ZMod p)ˣ where
  toFun g := if h : k2Val g.1 ≠ 0 then Units.mk0 _ h else 1
  map_one' := by
    have : k2Val (1 : Perm (V p)) = 1 := by simp [k2Val]
    simp [this]
  map_mul' a b := by
    obtain ⟨s1, w1, t1, A⟩ := k2_aff hu hp4 a.1 a.2
    obtain ⟨s2, w2, t2, B⟩ := k2_aff hu hp4 b.1 b.2
    have hw : ∀ g : Perm (V p), ∀ s w t, Aff2 g s w t → k2Val g = w := fun g s w t h =>
      (aff2_w h).symm
    have hab : k2Val (a.1 * b.1) = w1 * w2 := by
      simp only [k2Val, Perm.coe_mul, Function.comp_apply, A.2.2, B.2.2]; ring
    have ha : k2Val a.1 ≠ 0 := by rw [hw _ _ _ _ A]; exact A.1
    have hb : k2Val b.1 ≠ 0 := by rw [hw _ _ _ _ B]; exact B.1
    have hab' : k2Val (a * b).1 ≠ 0 := by
      rw [Subgroup.coe_mul, hab]; exact mul_ne_zero A.1 B.1
    simp only [ne_eq, ha, hb, hab', not_false_eq_true, ↓reduceDIte]
    ext
    simp only [Units.val_mk0, Units.val_mul, Subgroup.coe_mul]
    rw [hab, hw _ _ _ _ A, hw _ _ _ _ B]

theorem k2_kernel {u : ZMod p} (hu : GoodMult u) (hp4 : p % 4 = 3) :
    IsPGroup p (k2Hom hu hp4).ker := by
  intro ⟨g, hg⟩
  refine ⟨1, ?_⟩
  obtain ⟨s, w, t, A⟩ := k2_aff hu hp4 g.1 g.2
  have hv : w = 1 := by
    have h1 := MonoidHom.mem_ker.mp hg
    have hne : k2Val g.1 ≠ 0 := by rw [k2Val, ← aff2_w A]; exact A.1
    simp only [k2Hom, MonoidHom.coe_mk, OneHom.coe_mk, ne_eq, hne, not_false_eq_true,
      ↓reduceDIte] at h1
    rw [aff2_w A]; exact congrArg Units.val h1 |>.trans (by simp)
  have hs : s = 0 := A.2.1.mp (hv ▸ ⟨1, (mul_one 1).symm⟩)
  subst hs hv
  -- g translates class e by t e; its p-th power is trivial
  apply Subtype.ext; apply Subtype.ext
  simp only [pow_one, Subgroup.coe_pow, Subgroup.coe_one]
  have key : ∀ n : ℕ, ∀ e x, ((g.1 : Perm (V p)) ^ n) (e, x) = (e, x + n * t e) := by
    intro n; induction n with
    | zero => intro e x; simp
    | succ n ih =>
      intro e x; rw [pow_succ', Perm.coe_mul, Function.comp_apply, ih, A.2.2]
      push_cast; ext <;> simp; ring
  ext1 ⟨e, x⟩; rw [key]; simp

theorem k2_chain {u : ZMod p} (hu : GoodMult u) (hp4 : p % 4 = 3) (q : ℕ) :
    Nonempty (Chain.OliverChain (U2 p u hu.ne) p q) :=
  chain_of_hom (k2Hom hu hp4) (k2_kernel hu hp4) q

/-! ## M\*_OCR(2p) ≥ p² -/

/-- χ ≡ 1 modulo every prime forces χ = 1. -/
theorem eq_one_of_modEq_all {χ : ℤ} (h : ∀ q : ℕ, q.Prime → χ ≡ 1 [ZMOD q]) : χ = 1 := by
  obtain ⟨q, hq1, hq⟩ := Nat.exists_infinite_primes ((χ - 1).natAbs + 1)
  have hd : (q : ℤ) ∣ χ - 1 := (Int.ModEq.dvd (h q hq).symm)
  by_contra hne
  have hpos : 0 < (χ - 1).natAbs := Int.natAbs_pos.mpr (sub_ne_zero.mpr hne)
  have := Int.natAbs_dvd_natAbs.mpr hd
  have := Nat.le_of_dvd hpos this
  simp at this; omega

/-- **M\*_OCR(2p) ≥ p² for p ≡ 3 (mod 4)** (`burnside-ring-view.md` §7.5 Theorem), given the
KSS–Oliver input: on {0,1} × ℤ/p every graph property with e_max < p² is evasive. -/
theorem ocr_two_p_evasive (hp4 : p % 4 = 3) (Ev : Evasive.DownProp (V p) → Prop)
    (H : Evasive.HypKSSOliver Ev) (P : Evasive.DownProp (V p))
    (hP : Evasive.EmaxLt P (p ^ 2)) : Ev P := by
  obtain ⟨u, hu, hthm⟩ := ocr_two_p_explicit hp4
  by_contra hne
  have hp : p.Prime := Fact.out
  have c1 : Evasive.chiFix P (U1 p u hu.ne) = 1 := eq_one_of_modEq_all fun q hq =>
    H.congr _ p q hp hq (k1_chain hu.ne hp4 q) P hne
  have c2 : Evasive.chiFix P (U2 p u hu.ne) = 1 := eq_one_of_modEq_all fun q hq =>
    H.congr _ p q hp hq (k2_chain hu hp4 q) P hne
  have c3 : Evasive.chiFix P (U3 p) = 1 := eq_one_of_modEq_all fun q hq =>
    H.congr _ 2 q Nat.prime_two hq (k3_chain q) P hne
  exact hthm P hP ⟨c1, c2, c3⟩

end TwoPChains
