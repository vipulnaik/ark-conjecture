import PartE1
import ChiralOdd

/-!
# `ChiralEven.lean` — chiral ess lim = C_i on the even classes, under a strengthened supply

At the even classes Σ₀ uses F = 1: one block 𝔽_c, c = p^b, beside a foreign block ℤ/r
(`PartE1`). AGL(1, c) is odd at odd c, so the chiral realisation shrinks the multipliers to a
subgroup W ≤ 𝔽_c^× that keeps every pair inside the block in one orbit and is even:
* c ≡ 3 (mod 4): W = the squares (−1 is not a square, so t or −t is a square for every t);
* c = 2^a, a ≥ 2: W = everything (AGL(1, 2^a) is even, `ChiralLimsup.sign_agl_two`).
The foreign block is even at any r: z ↦ uz + v with u^q = 1, q odd, and r odd.

(BCG-AA) has no clause on c (`arithmetic-of-density.md` §3.5), so the strengthening enters as the
witness `W0chi ε n`: Σ₀'s witness with c ≡ 3 (mod 4) or p = 2. `chiral-graph-properties.md` §7
calls this a positive-density supply condition of the same kind; its derivation from (BH-SW) is
not written.

* `HqW W U`, its Oliver chain `chainW1` (the `PartE1` chain with Kˣ replaced by W, cyclic as a
  subgroup of a cyclic group), `GW` its image.
* `orbit_KK_W` (all pairs inside K, given t ∈ W ∨ −t ∈ W), and `PartE1`'s mixed and foreign bounds,
  which only use translations and U.
* `GW_even` — every element is even.
* `chi_sigma0_even` — under the strengthened witness, eventually at even n,
  2·μ\*_chi(n) ≥ ((1 − ε)·C_i − κ/n)·n(n − 1).
* `ess_liminf_ge`, `liminf_ge`, **`ess_lim`** — on each even class, ess lim δ_chi = C_i, the upper
  half given `HypHuppert`.
-/

set_option linter.unusedSectionVars false

namespace ChiralEven

open Equiv Finset Filter PartE1

variable {K : Type} [Field K] [Fintype K] [DecidableEq K]
variable {r : ℕ} [Fact r.Prime]

/-! ## The group with multipliers in W -/

def HqW (W : Subgroup Kˣ) (U : Subgroup (ZMod r)ˣ) : Subgroup (Aff1 K × Aff1 (ZMod r)) where
  carrier := {h | h.1.a ∈ W ∧ h.2.a ∈ U}
  mul_mem' := fun ha hb => ⟨by simpa using W.mul_mem ha.1 hb.1, by simpa using U.mul_mem ha.2 hb.2⟩
  one_mem' := ⟨by simp [W.one_mem], by simp [U.one_mem]⟩
  inv_mem' := fun ha => ⟨by simpa using W.inv_mem ha.1, by simpa using U.inv_mem ha.2⟩

theorem N2_pgroupW (p : ℕ) [Fact p.Prime] [CharP K p] (W : Subgroup Kˣ) (U : Subgroup (ZMod r)ˣ) :
    IsPGroup p ((N2 : Subgroup (Aff1 K × Aff1 (ZMod r))).subgroupOf (HqW W U)) := by
  intro x
  refine ⟨1, ?_⟩
  obtain ⟨⟨h, hU⟩, hN⟩ := x
  obtain ⟨h1, h2⟩ := (Subgroup.mem_subgroupOf.mp hN : h ∈ (N2 : Subgroup _))
  apply Subtype.ext; apply Subtype.ext
  simp only [pow_one, Subgroup.coe_pow, OneMemClass.coe_one]
  obtain ⟨hk, hr⟩ := h
  simp only at h1 h2
  have hk' : hk = ⟨1, hk.s⟩ := by ext <;> simp [h1]
  rw [Prod.pow_mk, h2, one_pow, hk', pow_trans]
  simp
  rfl

theorem top_pgroupW (q : ℕ) (W : Subgroup Kˣ) (U : Subgroup (ZMod r)ˣ) (hU : ∀ u ∈ U, u ^ q = 1) :
    IsPGroup q (HqW W U ⧸ (N1 : Subgroup (Aff1 K × Aff1 (ZMod r))).subgroupOf (HqW W U)) := by
  intro x
  refine ⟨1, ?_⟩
  induction x using QuotientGroup.induction_on with
  | H h =>
    rw [pow_one, ← QuotientGroup.mk_pow, QuotientGroup.eq_one_iff]
    rw [Subgroup.mem_subgroupOf]
    show ((h : Aff1 K × Aff1 (ZMod r)) ^ q).2.a = 1
    rw [Prod.pow_snd, pow_a]
    exact hU _ h.2.2

theorem layer_cyclicW (W : Subgroup Kˣ) (U : Subgroup (ZMod r)ˣ)
    (ω : Kˣ) (hωW : ω ∈ W) (hω : ∀ a ∈ W, a ∈ Subgroup.zpowers ω)
    (hco : Nat.Coprime (orderOf ω) r) :
    IsCyclic (((N1 : Subgroup (Aff1 K × Aff1 (ZMod r))).subgroupOf (HqW W U)) ⧸
      ((N2 : Subgroup (Aff1 K × Aff1 (ZMod r))).subgroupOf (HqW W U)).subgroupOf
        ((N1 : Subgroup (Aff1 K × Aff1 (ZMod r))).subgroupOf (HqW W U))) := by
  set h0 : Aff1 K × Aff1 (ZMod r) := (⟨ω, 0⟩, ⟨1, 1⟩) with hh0
  have h0U : h0 ∈ HqW W U := ⟨hωW, U.one_mem⟩
  have h0N : (⟨h0, h0U⟩ : HqW W U) ∈ (N1 : Subgroup _).subgroupOf (HqW W U) := by
    rw [Subgroup.mem_subgroupOf]; rfl
  let g0 : ((N1 : Subgroup (Aff1 K × Aff1 (ZMod r))).subgroupOf (HqW W U)) := ⟨⟨h0, h0U⟩, h0N⟩
  refine ⟨⟨(g0 : _ ⧸ _), fun x => ?_⟩⟩
  induction x using QuotientGroup.induction_on with
  | H y =>
    obtain ⟨⟨h, hU⟩, hN⟩ := y
    have h2a : h.2.a = 1 := (Subgroup.mem_subgroupOf.mp hN : h ∈ (N1 : Subgroup _))
    obtain ⟨j, hj⟩ : ∃ j : ℕ, ω ^ j = h.1.a := by
      have := hω h.1.a hU.1
      rw [← mem_powers_iff_mem_zpowers] at this
      exact this
    obtain ⟨k, hk1, hk2⟩ := Nat.chineseRemainder hco j h.2.s.val
    refine ⟨k, ?_⟩
    simp only [zpow_natCast]
    rw [← QuotientGroup.mk_pow, QuotientGroup.eq, Subgroup.mem_subgroupOf, Subgroup.mem_subgroupOf]
    have hpow : ((g0 ^ k : _) : HqW W U).1 = (⟨ω ^ k, 0⟩, ⟨1, (k : ZMod r)⟩) := by
      show h0 ^ k = _
      rw [hh0, Prod.pow_mk, pow_mul0]
      congr 1
      rw [pow_trans]; ext <;> simp
    have hωk : ω ^ k = h.1.a := by
      rw [← hj]; exact (pow_eq_pow_iff_modEq.mpr hk1)
    have hrk : (k : ZMod r) = h.2.s := by
      rw [← ZMod.natCast_zmod_val h.2.s, ZMod.natCast_eq_natCast_iff]; exact hk2
    show ((g0 ^ k)⁻¹ * ⟨⟨h, hU⟩, hN⟩ : _).1.1 ∈ N2
    simp only [Subgroup.coe_mul, Subgroup.coe_inv, Subgroup.coe_pow]
    refine ⟨?_, ?_⟩
    · show (((g0 ^ k : _) : HqW W U).1⁻¹ * h).1.a = 1
      rw [hpow]; simp [hωk]
    · show (((g0 ^ k : _) : HqW W U).1⁻¹ * h).2 = 1
      rw [hpow]
      obtain ⟨⟨h1, h1s⟩, ⟨h2, h2s⟩⟩ := h
      simp only at h2a hrk ⊢
      ext <;> simp [h2a, hrk]

def chainW1 (p q : ℕ) [Fact p.Prime] [CharP K p] (W : Subgroup Kˣ)
    (U : Subgroup (ZMod r)ˣ) (hU : ∀ u ∈ U, u ^ q = 1)
    (ω : Kˣ) (hωW : ω ∈ W) (hω : ∀ a ∈ W, a ∈ Subgroup.zpowers ω) (hco : Nat.Coprime (orderOf ω) r) :
    Chain.OliverChain (HqW W U) p q where
  N₁ := (N1 : Subgroup (Aff1 K × Aff1 (ZMod r))).subgroupOf (HqW W U)
  N₂ := (N2 : Subgroup (Aff1 K × Aff1 (ZMod r))).subgroupOf (HqW W U)
  n₁ := Subgroup.normal_subgroupOf
  n₂ := Subgroup.normal_subgroupOf
  le := fun x hx => by
    rw [Subgroup.mem_subgroupOf] at hx ⊢; exact N2_le_N1 hx
  bot := N2_pgroupW p W U
  layer := layer_cyclicW W U ω hωW hω hco
  top := top_pgroupW q W U hU

def GW (W : Subgroup Kˣ) (U : Subgroup (ZMod r)ˣ) : Subgroup (Perm (K ⊕ ZMod r)) :=
  (HqW W U).map (Φ K (ZMod r))

def chainGW (p q : ℕ) [Fact p.Prime] [CharP K p] (W : Subgroup Kˣ)
    (U : Subgroup (ZMod r)ˣ) (hU : ∀ u ∈ U, u ^ q = 1)
    (ω : Kˣ) (hωW : ω ∈ W) (hω : ∀ a ∈ W, a ∈ Subgroup.zpowers ω) (hco : Nat.Coprime (orderOf ω) r) :
    Chain.OliverChain (GW W U) p q :=
  (chainW1 p q W U hU ω hωW hω hco).map ((Φ K (ZMod r)).subgroupMap (HqW W U))
    ((Φ K (ZMod r)).subgroupMap_surjective (HqW W U))

/-! ## Orbits -/

theorem GW_le (W : Subgroup Kˣ) (U : Subgroup (ZMod r)ˣ) : GW W U ≤ PartE1.G (K := K) U := by
  intro g hg
  obtain ⟨h, hh, rfl⟩ := Subgroup.mem_map.mp hg
  exact Subgroup.mem_map.mpr ⟨h, hh.2, rfl⟩

theorem map_mem_orbitW (W : Subgroup Kˣ) (U : Subgroup (ZMod r)ˣ) (h : Aff1 K × Aff1 (ZMod r))
    (hh : h ∈ HqW W U) (e : Sym2 (K ⊕ ZMod r)) :
    Sym2.map (Φ K (ZMod r) h) e ∈ D2.orbit2 (GW W U) e := by
  unfold D2.orbit2
  rw [Finset.mem_image]
  exact ⟨Φ K (ZMod r) h, by
    simp only [Finset.mem_filter, Finset.mem_univ, true_and]
    exact Subgroup.mem_map.mpr ⟨h, hh, rfl⟩, rfl⟩

theorem orbit_KK_W (W : Subgroup Kˣ) (U : Subgroup (ZMod r)ˣ) (hW : ∀ t : Kˣ, t ∈ W ∨ -t ∈ W)
    {x y : K} (hxy : x ≠ y) :
    (Fintype.card K).choose 2 ≤ (D2.orbit2 (GW W U) s(Sum.inl x, Sum.inl y)).card := by
  set T : Finset (Sym2 K) := (Finset.univ.offDiag).image Sym2.mk.uncurry
  have hT : T.card = (Fintype.card K).choose 2 := Sym2.card_image_offDiag _
  rw [← hT, ← Finset.card_image_of_injective T (Sym2.map.injective (Sum.inl_injective (β := ZMod r)))]
  apply Finset.card_le_card
  intro f hf
  simp only [T, Finset.mem_image, Finset.mem_offDiag, Finset.mem_univ, true_and, Prod.exists,
    Function.uncurry_apply_pair] at hf
  obtain ⟨g, ⟨x', y', hne, rfl⟩, rfl⟩ := hf
  have hd : y - x ≠ 0 := sub_ne_zero.mpr (Ne.symm hxy)
  set a : K := (y' - x') / (y - x)
  have ha : a ≠ 0 := div_ne_zero (sub_ne_zero.mpr (Ne.symm hne)) hd
  rcases hW (Units.mk0 a ha) with hw | hw
  · let h : Aff1 K × Aff1 (ZMod r) := (⟨Units.mk0 a ha, x' - a * x⟩, 1)
    have hh : h ∈ HqW W U := ⟨hw, U.one_mem⟩
    have := map_mem_orbitW W U h hh s(Sum.inl x, Sum.inl y)
    convert this using 1
    simp only [Sym2.map_mk, Φ_inl, h, Units.val_mk0]
    congr 2
    · ring
    · simp only [a]; field_simp; ring
  · let h : Aff1 K × Aff1 (ZMod r) := (⟨-Units.mk0 a ha, y' + a * x⟩, 1)
    have hh : h ∈ HqW W U := ⟨hw, U.one_mem⟩
    have := map_mem_orbitW W U h hh s(Sum.inl x, Sum.inl y)
    convert this using 1
    simp only [Sym2.map_mk, Φ_inl, h, Units.val_neg, Units.val_mk0]
    rw [Sym2.eq_swap]
    congr 2 <;> (simp only [a]; field_simp; ring)

theorem orbit_KR_W (W : Subgroup Kˣ) (U : Subgroup (ZMod r)ˣ) (x : K) (z : ZMod r) :
    Fintype.card K * r ≤ (D2.orbit2 (GW W U) s(Sum.inl x, Sum.inr z)).card := by
  set T : Finset (Sym2 (K ⊕ ZMod r)) :=
    (Finset.univ : Finset (K × ZMod r)).image (fun w => s(Sum.inl w.1, Sum.inr w.2))
  have hT : T.card = Fintype.card K * r := by
    rw [Finset.card_image_of_injective]
    · simp [ZMod.card]
    · intro w w' h
      simp only [Sym2.eq_iff, Sum.inl.injEq, Sum.inr.injEq, reduceCtorEq, and_false,
        or_false] at h
      exact Prod.ext h.1 h.2
  rw [← hT]
  apply Finset.card_le_card
  intro f hf
  simp only [T, Finset.mem_image, Finset.mem_univ, true_and] at hf
  obtain ⟨⟨x', z'⟩, rfl⟩ := hf
  let h : Aff1 K × Aff1 (ZMod r) := (⟨1, x' - x⟩, ⟨1, z' - z⟩)
  have hh : h ∈ HqW W U := ⟨W.one_mem, U.one_mem⟩
  have := map_mem_orbitW W U h hh s(Sum.inl x, Sum.inr z)
  convert this using 1
  simp [Sym2.map_mk, Φ_inl, Φ_inr, h]

theorem orbit_RR_W (W : Subgroup Kˣ) (U : Subgroup (ZMod r)ˣ) [Fintype U] {z1 z2 : ZMod r}
    (hz : z1 ≠ z2) (hneg : (-1 : (ZMod r)ˣ) ∉ U) :
    Fintype.card U * r ≤ (D2.orbit2 (GW W U) s(Sum.inr z1, Sum.inr z2)).card := by
  set T : Finset (Sym2 (K ⊕ ZMod r)) :=
    (Finset.univ : Finset (U × ZMod r)).image
      (fun w => s(Sum.inr (((w.1 : (ZMod r)ˣ) : ZMod r) * z1 + w.2),
                  Sum.inr (((w.1 : (ZMod r)ˣ) : ZMod r) * z2 + w.2)))
  have hd : z1 - z2 ≠ 0 := sub_ne_zero.mpr hz
  have hT : T.card = Fintype.card U * r := by
    rw [Finset.card_image_of_injective]
    · simp [ZMod.card]
    · rintro ⟨⟨u, hu⟩, v⟩ ⟨⟨u', hu'⟩, v'⟩ h
      simp only [Sym2.eq_iff, Sum.inr.injEq] at h
      rcases h with ⟨h1, h2⟩ | ⟨h1, h2⟩
      · have huu : (u : ZMod r) = u' := by
          have : ((u : ZMod r) - u') * (z1 - z2) = 0 := by linear_combination h1 - h2
          rcases mul_eq_zero.mp this with h | h
          · exact sub_eq_zero.mp h
          · exact absurd h hd
        have hu2 : u = u' := Units.ext huu
        subst hu2
        have : v = v' := by linear_combination h1
        subst this; rfl
      · exfalso
        have huu : (u : ZMod r) = -(u' : ZMod r) := by
          have : ((u : ZMod r) + u') * (z1 - z2) = 0 := by linear_combination h1 - h2
          rcases mul_eq_zero.mp this with h | h
          · linear_combination h
          · exact absurd h hd
        apply hneg
        have : (-1 : (ZMod r)ˣ) = u * u'⁻¹ := by
          apply Units.ext
          rw [Units.val_mul, huu, neg_mul, Units.mul_inv, Units.val_neg, Units.val_one]
        rw [this]; exact U.mul_mem hu (U.inv_mem hu')
  rw [← hT]
  apply Finset.card_le_card
  intro f hf
  simp only [T, Finset.mem_image, Finset.mem_univ, true_and] at hf
  obtain ⟨⟨⟨u, hu⟩, v⟩, rfl⟩ := hf
  let h : Aff1 K × Aff1 (ZMod r) := (1, ⟨u, v⟩)
  have hh : h ∈ HqW W U := ⟨W.one_mem, hu⟩
  have := map_mem_orbitW W U h hh s(Sum.inr z1, Sum.inr z2)
  convert this using 1
  simp [Sym2.map_mk, Φ_inr, h]

theorem orbit_geW (W : Subgroup Kˣ) (U : Subgroup (ZMod r)ˣ) [Fintype U]
    (hW : ∀ t : Kˣ, t ∈ W ∨ -t ∈ W) (hneg : (-1 : (ZMod r)ˣ) ∉ U)
    (e : Sym2 (K ⊕ ZMod r)) (he : ¬ e.IsDiag) :
    min ((Fintype.card K).choose 2) (min (Fintype.card U * r) (Fintype.card K * r)) ≤
      (D2.orbit2 (GW W U) e).card := by
  induction e using Sym2.ind with
  | mk x y =>
    rw [Sym2.mk_isDiag_iff] at he
    rcases x with x | z <;> rcases y with y | w
    · exact le_trans (min_le_left _ _) (orbit_KK_W W U hW (fun h => he (by rw [h])))
    · exact le_trans (le_trans (min_le_right _ _) (min_le_right _ _)) (orbit_KR_W W U x w)
    · rw [Sym2.eq_swap]
      exact le_trans (le_trans (min_le_right _ _) (min_le_right _ _)) (orbit_KR_W W U y z)
    · exact le_trans (le_trans (min_le_right _ _) (min_le_left _ _))
        (orbit_RR_W W U (fun h => he (by rw [h])) hneg)

/-! ## Parity -/

theorem act_eq_aff (x : Aff1 K) : act x = KUnifPP.aff x.a x.s := by
  ext y; simp

theorem Φ_eq (h : Aff1 K × Aff1 (ZMod r)) :
    Φ K (ZMod r) h = Perm.sumCongr (act h.1) (act h.2) := rfl

/-- The foreign block is even: a translation has odd order r, a multiplier odd order dividing q. -/
theorem sign_R {q : ℕ} (hqo : q % 2 = 1) (hr2 : r ≠ 2) (u : (ZMod r)ˣ) (hu : u ^ q = 1)
    (v : ZMod r) : Perm.sign (KUnifPP.aff u v) = 1 := by
  have hro : Odd r := (Fact.out : r.Prime).odd_of_ne_two hr2
  rw [ChiralLimsup.aff_split, map_mul]
  have h1 : Perm.sign (KUnifPP.aff (1 : (ZMod r)ˣ) v) = 1 := by
    apply ChiralLimsup.sign_of_pow_odd hro
    rw [KUnifPP.aff_one_pow]
    have : ((r : ℕ) : ZMod r) * v = 0 := by rw [ZMod.natCast_self, zero_mul]
    rw [this, KUnifPP.aff_one]
  have h2 : Perm.sign (KUnifPP.aff u 0) = 1 := by
    apply ChiralLimsup.sign_of_pow_odd (Nat.odd_iff.mpr hqo)
    rw [ChiralLimsup.aff_pow_mul, hu, KUnifPP.aff_one]
  rw [h1, h2, one_mul]

/-- **Every element of GW is even**, given that every element of KUnifPP.H W is. -/
theorem GW_even (W : Subgroup Kˣ) (U : Subgroup (ZMod r)ˣ) {q : ℕ} (hqo : q % 2 = 1)
    (hr2 : r ≠ 2) (hU : ∀ u ∈ U, u ^ q = 1)
    (hK : ∀ g ∈ KUnifPP.H (F := K) W, Perm.sign g = 1) :
    ∀ g ∈ GW W U, Perm.sign g = 1 := by
  intro g hg
  obtain ⟨h, hh, rfl⟩ := Subgroup.mem_map.mp hg
  rw [Φ_eq, Perm.sign_sumCongr, act_eq_aff, act_eq_aff]
  rw [hK _ ⟨h.1.a, hh.1, h.1.s, rfl⟩, sign_R hqo hr2 h.2.a (hU _ hh.2) h.2.s, one_mul]

/-! ## The two kinds of W -/

theorem hW_sq (p : ℕ) [Fact p.Prime] [CharP K p] (hp : Odd p) (h3 : Fintype.card K % 4 = 3) :
    ∀ t : Kˣ, t ∈ ChiralLimsup.Wsq ∨ -t ∈ ChiralLimsup.Wsq := by
  have hneg : ¬ IsSquare (-1 : K) := by rw [FiniteField.isSquare_neg_one_iff]; omega
  intro t
  have hsq : ∀ s : Kˣ, s ∈ ChiralLimsup.Wsq ↔ IsSquare (s : K) := by
    intro s
    constructor
    · rintro ⟨w, rfl⟩; exact ⟨w, by simp [pow_two]⟩
    · rintro ⟨r, hr⟩
      have hr0 : r ≠ 0 := by rintro rfl; simp at hr
      exact ⟨Units.mk0 r hr0, by ext; simp [hr, pow_two]⟩
  rw [hsq, hsq]
  by_contra hc; push Not at hc
  have hF : ringChar K ≠ 2 := by
    rw [ringChar.eq K p]; intro h2; rw [h2] at hp; exact absurd hp (by decide)
  have h1 := (quadraticChar_neg_one_iff_not_isSquare).mpr hc.1
  have h2 := (quadraticChar_neg_one_iff_not_isSquare).mpr hc.2
  have h3 := (quadraticChar_neg_one_iff_not_isSquare).mpr hneg
  have : quadraticChar K ((t : K) * -1) = quadraticChar K t * quadraticChar K (-1) :=
    map_mul _ _ _
  rw [mul_neg_one] at this
  rw [Units.val_neg] at h2
  rw [h1, h2, h3] at this
  norm_num at this

/-- A cyclic generator for W: ω² for the squares, ω for everything. -/
theorem gen_sq (ω : Kˣ) (hω : ∀ a : Kˣ, a ∈ Subgroup.zpowers ω) :
    ω ^ 2 ∈ ChiralLimsup.Wsq ∧ ∀ a ∈ ChiralLimsup.Wsq, a ∈ Subgroup.zpowers (ω ^ 2) := by
  refine ⟨⟨ω, rfl⟩, ?_⟩
  rintro _ ⟨w, rfl⟩
  obtain ⟨k, rfl⟩ := Subgroup.mem_zpowers_iff.mp (hω w)
  refine Subgroup.mem_zpowers_iff.mpr ⟨k, ?_⟩
  show (ω ^ 2) ^ k = (ω ^ k) ^ 2
  rw [← zpow_natCast, ← zpow_natCast, ← zpow_mul, ← zpow_mul, mul_comm]

/-! ## The strengthened witness and the floor at even n -/

open SigmaHalf Sigma in
/-- **Σ₀'s witness with the chiral strengthening**: as `SigmaHalf.ClassSpec.Witness` for the
class of n, with in addition c = p^b ≡ 3 (mod 4) or p = 2. -/
def W0chi (ε : ℝ) (n : ℕ) : Prop :=
  ∃ p b q r : ℕ, p.Prime ∧ 1 ≤ b ∧ q.Prime ∧ q % 2 = 1 ∧ r.Prime ∧ r ≠ p ∧
    r = (spec0 ε (cls n)).d * q + 1 ∧ n = (spec0 ε (cls n)).F * p ^ b + r ∧
    (spec0 ε (cls n)).xlo * n ≤ (p ^ b : ℕ) ∧ ((p ^ b : ℕ) : ℝ) ≤ (spec0 ε (cls n)).xhi * n ∧
    ¬ r ∣ p ^ b - 1 ∧ (p ^ b % 4 = 3 ∨ p = 2)

theorem F0_even {n : ℕ} (he : n % 2 = 0) : Sigma.F0 (SigmaHalf.cls n) = 1 := by
  have h12 : (SigmaHalf.cls n).val = n % 12 := by simp [SigmaHalf.cls]
  have : (SigmaHalf.cls n).val % 2 = 0 := by rw [h12]; omega
  generalize SigmaHalf.cls n = a at this
  fin_cases a <;> simp_all [Sigma.F0]

open ArkCore E6 E5Assembly in
/-- **The chiral Σ₀ floor at even n**, under the strengthened witness. -/
theorem chi_sigma0_even {ε : ℝ} (hε1 : ε < 1) {L : Filter ℕ} (hL : L ≤ atTop)
    (H : BCG.Hyp (W0chi ε) L) :
    ∀ᶠ n in L, n % 2 = 0 → ((1 - ε) * Sigma.capCol (SigmaHalf.cls n) -
      (SigmaHalf.spec0 ε (SigmaHalf.cls n)).kap / n) * (n * (n - 1)) ≤ 2 * (Chiral.muChi n : ℝ) := by
  classical
  have hx4 : ∀ᶠ n : ℕ in atTop, ∀ a : Fin 12, 4 ≤ (SigmaHalf.spec0 ε a).xlo * n := by
    rw [eventually_all]
    intro a
    have hpos : 0 < (SigmaHalf.spec0 ε a).xlo := by
      obtain ⟨N0, hN0⟩ := Filter.eventually_atTop.mp (SigmaHalf.spec0_eventually hε1)
      have h1 := (hN0 N0 le_rfl a).1
      by_contra hle; push Not at hle
      have : (SigmaHalf.spec0 ε a).xlo * (N0 : ℝ) ≤ 0 :=
        mul_nonpos_of_nonpos_of_nonneg hle (Nat.cast_nonneg _)
      linarith
    exact (tendsto_natCast_atTop_atTop.const_mul_atTop hpos).eventually_ge_atTop 4
  filter_upwards [H, hL (SigmaHalf.spec0_eventually hε1), hL hx4] with n hW hl h4 he
  obtain ⟨hx, hy⟩ := hl (SigmaHalf.cls n)
  have hg := SigmaHalf.specEps_good (Sigma.F0 (SigmaHalf.cls n)) (Sigma.d0 (SigmaHalf.cls n))
    (ε := ε) (SigmaHalf.F0_pos _) (SigmaHalf.d0_ge _) hε1.le
  obtain ⟨p, b, q, r, hp, hb, hq, hqo, hr, hrp, hrd, hn, hlo, hhi, hco, hc3⟩ := hW
  obtain ⟨-, hs⟩ := SigmaHalf.cfg_half (SigmaHalf.spec0 ε (SigmaHalf.cls n)) hg hp hb hq hqo hr hrp
    hrd hn hlo hhi hx hy
  have : Fact p.Prime := ⟨hp⟩
  have : Fact r.Prime := ⟨hr⟩
  have : Fact q.Prime := ⟨hq⟩
  have hF : (SigmaHalf.spec0 ε (SigmaHalf.cls n)).F = 1 := F0_even he
  rw [hF] at hs hn
  rw [← SigmaHalf.spec0_tgt ε hε1.le] at *
  have hqr : q ∣ r - 1 := ⟨(SigmaHalf.spec0 ε (SigmaHalf.cls n)).d, by rw [hrd]; simp [Nat.mul_comm]⟩
  have hd2 := SigmaHalf.d0_ge (SigmaHalf.cls n)
  have hq3 : 3 ≤ q := by
    rcases hq.eq_two_or_odd with h | h
    · omega
    · have := hq.two_le; omega
  have hdd : (SigmaHalf.spec0 ε (SigmaHalf.cls n)).d = Sigma.d0 (SigmaHalf.cls n) := rfl
  have hr7 : 7 ≤ r := by rw [hrd, hdd]; nlinarith
  -- the field and its generator
  let K := GaloisField p b
  let _ : Fintype K := Fintype.ofFinite K
  have hK : Fintype.card K = p ^ b := by
    rw [← Nat.card_eq_fintype_card]; exact GaloisField.card p b (by omega)
  have hc4 : 4 ≤ p ^ b := by
    have := h4 (SigmaHalf.cls n)
    have : (4 : ℝ) ≤ (p ^ b : ℕ) := le_trans this hlo
    exact_mod_cast this
  obtain ⟨ω, hω⟩ := IsCyclic.exists_generator (α := Kˣ)
  have hord : orderOf ω = p ^ b - 1 := by
    rw [orderOf_eq_card_of_forall_mem_zpowers hω, Nat.card_eq_fintype_card, Fintype.card_units, hK]
  have hcopr : Nat.Coprime (p ^ b - 1) r :=
    Nat.Coprime.symm ((Nat.Prime.coprime_iff_not_dvd Fact.out).mpr hco)
  -- the foreign twist
  have hcard : q ∣ Fintype.card (ZMod r)ˣ := by rw [ZMod.card_units]; exact hqr
  obtain ⟨g, hg⟩ := exists_prime_orderOf_dvd_card q hcard
  set U := Subgroup.zpowers g with hUdef
  have hU : ∀ u ∈ U, u ^ q = 1 := by
    intro u hu
    obtain ⟨k, rfl⟩ := Subgroup.mem_zpowers_iff.mp hu
    rw [← zpow_natCast, ← zpow_mul, mul_comm, zpow_mul, zpow_natCast, ← hg, pow_orderOf_eq_one,
      one_zpow]
  have hneg : (-1 : (ZMod r)ˣ) ∉ U := by
    intro h
    have h1 := hU _ h
    rw [(Nat.odd_iff.mpr hqo).neg_one_pow] at h1
    have : ((-1 : (ZMod r)ˣ) : ZMod r) = 1 := by rw [h1]; rfl
    simp only [Units.val_neg, Units.val_one] at this
    have h2 : ((2 : ℕ) : ZMod r) = 0 := by push_cast; linear_combination -this
    rw [ZMod.natCast_eq_zero_iff] at h2
    have := Nat.le_of_dvd (by norm_num) h2
    omega
  have hUc : Fintype.card U = q := by rw [Fintype.card_zpowers, hg]
  -- W, its generator, and the parity of K's part
  obtain ⟨W, ω0, hω0W, hω0, hord0, hWall, hKeven⟩ : ∃ (W : Subgroup Kˣ) (ω0 : Kˣ), ω0 ∈ W ∧
      (∀ a ∈ W, a ∈ Subgroup.zpowers ω0) ∧ orderOf ω0 ∣ p ^ b - 1 ∧
      (∀ t : Kˣ, t ∈ W ∨ -t ∈ W) ∧ ∀ g ∈ KUnifPP.H (F := K) W, Perm.sign g = 1 := by
    rcases hc3 with h3 | h2
    · have hpo : Odd p := by
        rcases hp.eq_two_or_odd' with h | h
        · subst h
          have : 2 ∣ 2 ^ b := dvd_pow_self 2 (by omega)
          omega
        · exact h
      obtain ⟨hg1, hg2⟩ := gen_sq ω hω
      refine ⟨ChiralLimsup.Wsq, ω ^ 2, hg1, hg2, ?_, hW_sq p hpo (by rw [hK]; exact h3),
        fun g hg => ChiralLimsup.sign_sq p hpo hg⟩
      rw [← hord]; exact orderOf_pow_dvd 2
    · subst h2
      refine ⟨⊤, ω, Subgroup.mem_top _, fun a _ => hω a, by rw [hord], fun _ => Or.inl (Subgroup.mem_top _),
        fun g hg => ChiralLimsup.sign_agl_two (by rw [hK]; exact hc4) g hg⟩
  have hcop0 : Nat.Coprime (orderOf ω0) r := Nat.Coprime.coprime_dvd_left hord0 hcopr
  have hch := chainGW (K := K) p q W U hU ω0 hω0W hω0 hcop0
  have heven := GW_even (K := K) W U hqo (by omega) hU hKeven
  -- SAFE ≤ every orbit
  have hd : 2 ≤ (r - 1) / q := by
    rw [hrd, hdd, Nat.add_sub_cancel, Nat.mul_div_cancel _ (by omega)]; exact hd2
  have horb : orb r q false = r * q := by
    apply SigmaHalf.orb_dq hqo hd
    have := Nat.div_mul_cancel hqr
    omega
  have h1 : (SigmaHalf.cfg p q 1 (p ^ b) r).safe ≤ 1 * pairs (p ^ b) :=
    minL_le (by simp [SigmaHalf.cfg, CPart.safeTerms, Part.terms])
  have h2 : (SigmaHalf.cfg p q 1 (p ^ b) r).safe ≤ orb r q false :=
    minL_le (by simp [SigmaHalf.cfg, CPart.safeTerms, Part.terms])
  have h3 : (SigmaHalf.cfg p q 1 (p ^ b) r).safe ≤ 1 * p ^ b * r :=
    minL_le (by simp [SigmaHalf.cfg, CPart.safeTerms, Part.terms, Config.sizes, CPart.sizeC, crossN])
  rw [horb] at h2
  simp only [one_mul] at h1 h3
  have hall : ∀ e : Sym2 (K ⊕ ZMod r), ¬ e.IsDiag →
      (SigmaHalf.cfg p q 1 (p ^ b) r).safe ≤ (D2.orbit2 (GW W U) e).card := by
    intro e he
    have hmin := orbit_geW (K := K) W U hWall hneg e he
    rw [hUc, hK, ← Ark.pairs_eq_choose] at hmin
    have : min (pairs (p ^ b)) (min (q * r) (p ^ b * r)) ≥ (SigmaHalf.cfg p q 1 (p ^ b) r).safe := by
      simp only [ge_iff_le, le_min_iff]; refine ⟨h1, ?_, h3⟩; rw [mul_comm]; exact h2
    omega
  have hX : Fintype.card (K ⊕ ZMod r) = n := by
    rw [Fintype.card_sum, ZMod.card, hK, hn, one_mul]
  have hm := ChiralLimsup.muChi_ge (GW W U) ⟨p, q, hp, hq, ⟨hch⟩⟩ heven (by rw [hX]; omega)
    (fun a b hab => hall _ (by simpa using hab))
  rw [hX] at hm
  have : ((SigmaHalf.cfg p q 1 (p ^ b) r).safe : ℝ) ≤ Chiral.muChi n := by exact_mod_cast hm
  linarith

/-! ## The limit statements -/

open EssLimits

theorem even_of_cls {i : Fin 12} (hi : i.val % 2 = 0) {n : ℕ} (hn : n ∈ cls i) : n % 2 = 0 := by
  obtain ⟨-, hc⟩ := hn
  have := congrArg Fin.val hc
  simp only [SigmaHalf.cls] at this
  rw [← this] at hi
  rwa [Nat.mod_mod_of_dvd n (by norm_num)] at hi

theorem lower_step_even {L : Filter ℕ} (hL : L ≤ atTop) (i : Fin 12) (hi : i.val % 2 = 0) {c' : ℝ}
    (hc0 : 0 ≤ c') (hc : c' < Sigma.capCol i)
    (H : BCG.Hyp (W0chi ((Sigma.capCol i - c') / (2 * Sigma.capCol i))) L) :
    ∀ᶠ n in L, n ∈ cls i → c' ≤ LimitForms.deltaChi n := by
  set C := Sigma.capCol i
  have hC : 0 < C := lt_of_le_of_lt hc0 hc
  set ε := (C - c') / (2 * C)
  have hε1 : ε < 1 := by
    rw [div_lt_one (by positivity)]; linarith
  have h1ε : (1 - ε) * C = (C + c') / 2 := by
    simp only [ε]; field_simp; ring
  have hk : ∀ᶠ n : ℕ in atTop, (SigmaHalf.spec0 ε i).kap / n ≤ (C - c') / 2 :=
    (tendsto_const_div_atTop_nhds_zero_nat _).eventually (ge_mem_nhds (by linarith))
  filter_upwards [chi_sigma0_even hε1 hL H, hL hk, hL (eventually_ge_atTop 2)] with n hmu hkn hn2 hS
  have hev := even_of_cls hi hS
  have hmu := hmu hev
  obtain ⟨-, hcls⟩ := hS
  rw [hcls] at hmu
  have hp : 0 < (ArkCore.pairs n : ℝ) := by
    have := ArkCore.pairs_mono hn2
    have h2 : ArkCore.pairs 2 = 1 := by decide
    exact_mod_cast (show 0 < ArkCore.pairs n by omega)
  rw [two_pairs_real n (by omega)] at hmu
  unfold LimitForms.deltaChi
  rw [le_div_iff₀ hp]
  have : c' ≤ (1 - ε) * C - (SigmaHalf.spec0 ε i).kap / n := by rw [h1ε]; linarith
  nlinarith

/-- **ess lim inf δ_chi ≥ C_i on each even class**, under the strengthened (BCG-AA). -/
theorem ess_liminf_ge (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (W0chi ε) BCG.almostAll)
    (i : Fin 12) (hi : i.val % 2 = 0) : EssLiminfGe (cls i) LimitForms.deltaChi (Sigma.capCol i) := by
  intro c' hc
  rcases lt_or_ge c' 0 with h0 | h0
  · exact Eventually.of_forall fun n _ => h0.le.trans (by unfold LimitForms.deltaChi; positivity)
  · have hC : 0 < Sigma.capCol i := lt_of_le_of_lt h0 hc
    have hε0 : 0 < (Sigma.capCol i - c') / (2 * Sigma.capCol i) := by apply div_pos <;> linarith
    have hε1 : (Sigma.capCol i - c') / (2 * Sigma.capCol i) < 1 := by
      rw [div_lt_one (by positivity)]; linarith
    exact densityOne_le_almostAll (lower_step_even BCG.atTop_le_almostAll i hi h0 hc (H _ hε0 hε1))

/-- **lim inf δ_chi ≥ C_i on each even class**, under the strengthened (BCG-AL). -/
theorem liminf_ge (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (W0chi ε) atTop)
    (i : Fin 12) (hi : i.val % 2 = 0) : LiminfGe (cls i) LimitForms.deltaChi (Sigma.capCol i) := by
  intro c' hc
  rcases lt_or_ge c' 0 with h0 | h0
  · exact Eventually.of_forall fun n _ => h0.le.trans (by unfold LimitForms.deltaChi; positivity)
  · have hC : 0 < Sigma.capCol i := lt_of_le_of_lt h0 hc
    have hε0 : 0 < (Sigma.capCol i - c') / (2 * Sigma.capCol i) := by apply div_pos <;> linarith
    have hε1 : (Sigma.capCol i - c') / (2 * Sigma.capCol i) < 1 := by
      rw [div_lt_one (by positivity)]; linarith
    exact lower_step_even le_rfl i hi h0 hc (H _ hε0 hε1)

/-- **ess lim δ_chi = C_i on each even class**, under the strengthened (BCG-AA), the upper half
given `HypHuppert`. -/
theorem ess_lim (HH : Part0Fr.HypHuppert)
    (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (W0chi ε) BCG.almostAll)
    (i : Fin 12) (hi : i.val % 2 = 0) :
    EssLiminfGe (cls i) LimitForms.deltaChi (Sigma.capCol i) ∧
    EssUpperA.EssLimsupLe (cls i) LimitForms.deltaChi (Sigma.capCol i) :=
  ⟨ess_liminf_ge H i hi, (LimitForms.chi_slots HH i).1⟩

end ChiralEven
