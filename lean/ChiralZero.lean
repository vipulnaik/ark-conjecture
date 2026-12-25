/-
# `ChiralZero.lean` — chiral lim sup = 1/3 on class 0 (`chiral-graph-properties.md` §7)

At n = 3·2^a (a ≥ 2): Γ = {τ_v·γ^n} on three blocks of K = 𝔽_{2^a}, γ = `PartEF.zc` (F = 3).

* `G3`, `chain` — as in `ChiralFused`, with three blocks.
* Parity: γ = (block 3-cycle)·(ω on one block) (`zc_eq3`). The block 3-cycle is c disjoint
  3-cycles, and multiplication by ω has odd order 2^a − 1, so both are even.  A translation is a
  product of block translations, each even by `ChiralLimsup.sign_agl_two`.
* `orbit_ge` — every orbital is ≥ 3·C(c, 2): within blocks, every pair of every block; across
  blocks, γ^k rotates the block pair through all three, and translations fill each.
* **`limsup_eq_third`**: lim sup δ_chi = 1/3 on class 0 (lower half unconditional, upper given
  `HypHuppert`).
-/
import ChiralFused

set_option linter.unusedSectionVars false

namespace ChiralZero
open Equiv Finset Classical Part0Mu

instance : Fact (1 < 3) := ⟨by norm_num⟩

variable {K : Type} [Field K] [Fintype K] [DecidableEq K]

local notation "X" => ZMod 3 × K

/-! ## Translations and γ -/

theorem trE_mul (v w : ZMod 3 → K) : PartEF.trE v * PartEF.trE w = PartEF.trE (v + w) := by
  ext ⟨i, x⟩ <;> simp [PartEF.trE]; ring

theorem trE_zero : PartEF.trE (0 : ZMod 3 → K) = 1 := by ext ⟨i, x⟩ <;> simp [PartEF.trE]

theorem trE_inv (v : ZMod 3 → K) : (PartEF.trE v)⁻¹ = PartEF.trE (-v) := by
  rw [inv_eq_iff_mul_eq_one, trE_mul, add_neg_cancel, trE_zero]

theorem trE_pow (v : ZMod 3 → K) (n : ℕ) : PartEF.trE v ^ n = PartEF.trE (n • v) := by
  induction n with
  | zero => simp [trE_zero]
  | succ n ih => rw [pow_succ, ih, trE_mul, succ_nsmul]

/-- γ normalises the translations. -/
theorem zc_tr (ω : Kˣ) (v : ZMod 3 → K) :
    ∃ w, PartEF.zc (F := 3) ω * PartEF.trE v = PartEF.trE w * PartEF.zc ω := by
  refine ⟨fun j => PartEF.wrap ω (j - 1) * v (j - 1), ?_⟩
  ext ⟨i, x⟩
  · simp [Perm.mul_apply, PartEF.zc_apply, PartEF.trE]
  · simp only [Perm.mul_apply, PartEF.zc_apply, PartEF.trE, coe_fn_mk, add_sub_cancel_right]
    ring

theorem zcpow_tr (ω : Kˣ) (n : ℕ) (v : ZMod 3 → K) :
    ∃ w, PartEF.zc (F := 3) ω ^ n * PartEF.trE v = PartEF.trE w * PartEF.zc ω ^ n := by
  induction n generalizing v with
  | zero => exact ⟨v, by simp⟩
  | succ n ih =>
    obtain ⟨w, hw⟩ := zc_tr ω v
    obtain ⟨w', hw'⟩ := ih w
    refine ⟨w', ?_⟩
    rw [pow_succ, mul_assoc, hw, ← mul_assoc, hw', mul_assoc]

/-- Γ = {τ_v·γ^n}. -/
def G3 (ω : Kˣ) : Subgroup (Perm X) where
  carrier := {g | ∃ v n, g = PartEF.trE v * PartEF.zc ω ^ n}
  mul_mem' := by
    rintro _ _ ⟨v, n, rfl⟩ ⟨w, m, rfl⟩
    obtain ⟨w', hw'⟩ := zcpow_tr ω n w
    refine ⟨v + w', n + m, ?_⟩
    rw [mul_assoc, ← mul_assoc (PartEF.zc ω ^ n), hw', mul_assoc, ← pow_add, ← mul_assoc, trE_mul]
  one_mem' := ⟨0, 0, by simp [trE_zero]⟩
  inv_mem' := by
    rintro _ ⟨v, n, rfl⟩
    set N := orderOf (PartEF.zc (F := 3) ω)
    have hN0 : 0 < N := orderOf_pos _
    have hinv : (PartEF.zc (F := 3) ω ^ n)⁻¹ = PartEF.zc ω ^ (N * n - n) := by
      rw [inv_eq_iff_mul_eq_one, ← pow_add]
      have hle : n ≤ N * n := Nat.le_mul_of_pos_left n hN0
      rw [show n + (N * n - n) = N * n by omega, pow_mul, pow_orderOf_eq_one, one_pow]
    obtain ⟨w, hw⟩ := zcpow_tr ω (N * n - n) (-v)
    refine ⟨w, N * n - n, ?_⟩
    rw [mul_inv_rev, hinv, trE_inv, hw]

/-! ## The chain -/

section chain
variable (ω : Kˣ)

def T3 : Subgroup (G3 ω) where
  carrier := {g | ∃ v, (g : Perm X) = PartEF.trE v}
  mul_mem' := by
    rintro a b ⟨v, ha⟩ ⟨w, hb⟩
    exact ⟨v + w, by rw [Subgroup.coe_mul, ha, hb, trE_mul]⟩
  one_mem' := ⟨0, by simp [trE_zero]⟩
  inv_mem' := by
    rintro a ⟨v, ha⟩
    exact ⟨-v, by rw [Subgroup.coe_inv, ha, trE_inv]⟩

instance T3_normal : (T3 ω).Normal := by
  constructor
  rintro n ⟨v, hv⟩ ⟨g, w, m, rfl⟩
  show ∃ u, ((PartEF.trE w * PartEF.zc ω ^ m) * (n : Perm X) *
      (PartEF.trE w * PartEF.zc ω ^ m)⁻¹) = PartEF.trE u
  obtain ⟨v', hv'⟩ := zcpow_tr ω m v
  refine ⟨w + v' + -w, ?_⟩
  rw [hv, mul_inv_rev, trE_inv]
  calc PartEF.trE w * PartEF.zc ω ^ m * PartEF.trE v * ((PartEF.zc ω ^ m)⁻¹ * PartEF.trE (-w))
      = PartEF.trE w * (PartEF.zc ω ^ m * PartEF.trE v) * (PartEF.zc ω ^ m)⁻¹ * PartEF.trE (-w) := by
        group
    _ = PartEF.trE w * PartEF.trE v' * PartEF.trE (-w) := by rw [hv']; group
    _ = PartEF.trE (w + v' + -w) := by rw [trE_mul, trE_mul]

theorem T3_pgroup (p : ℕ) [Fact p.Prime] [CharP K p] : IsPGroup p (T3 ω) := by
  intro x
  refine ⟨1, ?_⟩
  obtain ⟨v, hv⟩ := x.2
  apply Subtype.ext; apply Subtype.ext
  show ((x : G3 ω) : Perm X) ^ (p ^ 1) = 1
  rw [hv, pow_one, trE_pow]
  have : p • v = 0 := by funext i; simp [nsmul_eq_mul, CharP.cast_eq_zero]
  rw [this, trE_zero]

theorem layer_cyclic : IsCyclic (↥(⊤ : Subgroup (G3 ω)) ⧸ (T3 ω).subgroupOf ⊤) := by
  set γ : G3 ω := ⟨PartEF.zc ω, 0, 1, by simp [trE_zero]⟩
  set g0 : ↥(⊤ : Subgroup (G3 ω)) := ⟨γ, Subgroup.mem_top _⟩
  refine ⟨⟨QuotientGroup.mk g0, fun x => ?_⟩⟩
  induction x using QuotientGroup.induction_on with
  | H g =>
    obtain ⟨⟨g, v, n, hg⟩, hgt⟩ := g
    refine ⟨n, ?_⟩
    show (QuotientGroup.mk g0 : _ ⧸ (T3 ω).subgroupOf ⊤) ^ (n : ℤ) = QuotientGroup.mk _
    rw [← QuotientGroup.mk_zpow, QuotientGroup.eq, Subgroup.mem_subgroupOf]
    set tv : G3 ω := ⟨PartEF.trE v, v, 0, by simp⟩
    have htv : tv ∈ T3 ω := ⟨v, rfl⟩
    have hgeq : (⟨g, v, n, hg⟩ : G3 ω) = tv * γ ^ n := by
      apply Subtype.ext; show g = _; rw [Subgroup.coe_mul, Subgroup.coe_pow, hg]
    have key : ((g0 ^ (n : ℤ))⁻¹ * ⟨⟨g, v, n, hg⟩, hgt⟩ : ↥(⊤ : Subgroup (G3 ω))).1 =
        (γ ^ n)⁻¹ * tv * ((γ ^ n)⁻¹)⁻¹ := by
      rw [inv_inv, mul_assoc]
      show (g0 ^ (n : ℤ))⁻¹.1 * (⟨g, v, n, hg⟩ : G3 ω) = _
      rw [hgeq, zpow_natCast]
      rfl
    rw [key]
    exact (T3_normal ω).conj_mem _ htv _

end chain

noncomputable def chain (p : ℕ) [Fact p.Prime] [CharP K p] (ω : Kˣ) :
    Chain.OliverChain (G3 ω) p 2 where
  N₁ := ⊤
  N₂ := T3 ω
  n₁ := inferInstance
  n₂ := T3_normal ω
  le := le_top
  bot := T3_pgroup ω p
  layer := layer_cyclic ω
  top := by
    intro x
    refine ⟨0, ?_⟩
    induction x using QuotientGroup.induction_on with
    | H g => rw [pow_zero, pow_one]; exact (QuotientGroup.eq_one_iff _).mpr (Subgroup.mem_top _)


/-! ## Parity -/

def rot3 : Perm X := Equiv.prodCongrLeft (fun _ : K => Equiv.addRight (1 : ZMod 3))

def mulB3 (ω : Kˣ) : Perm X :=
  Equiv.prodCongrRight (fun i : ZMod 3 => if i = 2 then MulAction.toPerm ω else 1)

theorem zc_eq3 (ω : Kˣ) : PartEF.zc (F := 3) ω = rot3 * mulB3 ω := by
  have hi : ∀ i : ZMod 3, i = 0 ∨ i = 1 ∨ i = 2 := by decide
  ext ⟨i, x⟩
  · rcases hi i with rfl | rfl | rfl <;> rfl
  · rcases hi i with rfl | rfl | rfl
    · show (if (0 : ZMod 3).val + 1 = 3 then (ω : K) * x else x) = _
      simp [mulB3, rot3, show (0 : ZMod 3) ≠ 2 by decide]
    · show (if (1 : ZMod 3).val + 1 = 3 then (ω : K) * x else x) = _
      simp [mulB3, rot3, ZMod.val_one, show (1 : ZMod 3) ≠ 2 by decide]
    · show (if (2 : ZMod 3).val + 1 = 3 then (ω : K) * x else x) = _
      simp [mulB3, rot3, Units.smul_def, show (2 : ZMod 3).val = 2 by decide]

theorem sign_rot3 : Perm.sign (rot3 (K := K)) = 1 := by
  rw [rot3, Equiv.Perm.sign_prodCongrLeft]
  have : Perm.sign (Equiv.addRight (1 : ZMod 3)) = 1 := by
    exact ChiralLimsup.sign_of_pow_odd (n := 3) (by decide) (by decide)
  simp [this]

theorem sign_mulB3 (ω : Kˣ) [CharP K 2] (_h4 : 4 ≤ Fintype.card K) :
    Perm.sign (mulB3 ω) = 1 := by
  rw [mulB3, Equiv.Perm.sign_prodCongrRight]
  have hodd : Odd (Fintype.card K - 1) := by
    obtain ⟨n, hn⟩ := FiniteField.card K 2
    have hn' : Fintype.card K = 2 ^ (n : ℕ) := hn.2
    rw [hn']
    exact Nat.Even.sub_odd (Nat.one_le_two_pow) (Nat.even_pow.mpr ⟨even_two, n.ne_zero⟩) odd_one
  have hs : Perm.sign (MulAction.toPerm ω : Perm K) = 1 := by
    apply ChiralLimsup.sign_of_pow_odd hodd
    have : ω ^ (Fintype.card K - 1) = 1 := by
      have := pow_card_eq_one (x := ω); rwa [Fintype.card_units] at this
    rw [← MulAction.toPermHom_apply, ← map_pow, this, map_one]
  apply Finset.prod_eq_one
  intro i _
  split_ifs
  · exact hs
  · exact map_one _

theorem sign_tr3 [CharP K 2] (h4 : 4 ≤ Fintype.card K) (v : ZMod 3 → K) :
    Perm.sign (PartEF.trE (F := 3) v) = 1 := by
  have heq : PartEF.trE (F := 3) v = Equiv.prodCongrRight (fun k => KUnifPP.aff (1 : Kˣ) (v k)) := by
    ext ⟨i, x⟩ <;> simp [PartEF.trE]
  rw [heq, Equiv.Perm.sign_prodCongrRight]
  apply Finset.prod_eq_one
  intro k _
  exact ChiralLimsup.sign_agl_two h4 _ ⟨1, Subgroup.mem_top _, v k, rfl⟩

theorem sign_G3 [CharP K 2] (h4 : 4 ≤ Fintype.card K) (ω : Kˣ) {g : Perm X} (hg : g ∈ G3 ω) :
    Perm.sign g = 1 := by
  obtain ⟨v, n, rfl⟩ := hg
  rw [map_mul, map_pow, sign_tr3 h4, zc_eq3, map_mul, sign_rot3, sign_mulB3 ω h4]
  simp

/-! ## Orbits -/

theorem zc3_pow (ω : Kˣ) (n : ℕ) (i : ZMod 3) (x : K) :
    (PartEF.zc (F := 3) ω ^ n) (i, x) = (i + n, ((ω ^ ((i.val + n) / 3) : Kˣ) : K) * x) :=
  PartEF.zc_pow ω n i x

theorem reach_intra (ω : Kˣ) (hω : ∀ a : Kˣ, a ∈ Subgroup.zpowers ω) (i j : ZMod 3) {x y x' y' : K}
    (hxy : x ≠ y) (hxy' : x' ≠ y') :
    ∃ g ∈ G3 ω, g (i, x) = (j, x') ∧ g (i, y) = (j, y') := by
  set c := Fintype.card K
  have hd : y - x ≠ 0 := sub_ne_zero.mpr (Ne.symm hxy)
  set u := Units.mk0 ((y' - x') / (y - x)) (div_ne_zero (sub_ne_zero.mpr (Ne.symm hxy')) hd)
  obtain ⟨m, hm⟩ : ∃ m : ℕ, ω ^ m = u := by
    have := hω u
    rw [← mem_powers_iff_mem_zpowers] at this
    exact this
  set d := (j - i).val
  have hd3 : d < 3 := ZMod.val_lt _
  have hi3 : i.val < 3 := ZMod.val_lt _
  set e0 := (i.val + d) / 3
  have he0 : e0 ≤ 1 := by simp only [e0]; omega
  have hc1 : ω ^ (c - 1) = 1 := by
    have := pow_card_eq_one (x := ω); rwa [Fintype.card_units] at this
  set n := 3 * (m + (c - 1) - e0) + d
  have hc2 : 1 ≤ c - 1 := by have := Fintype.one_lt_card (α := K); omega
  have hexp : (i.val + n) / 3 = m + (c - 1) := by
    simp only [n, e0] at he0 ⊢; omega
  have hjn : i + (n : ZMod 3) = j := by
    simp only [n]
    push_cast
    rw [show (3 : ZMod 3) = 0 by decide, zero_mul, zero_add, ZMod.natCast_zmod_val]
    ring
  have hzc : ∀ z : K, (PartEF.zc (F := 3) ω ^ n) (i, z) = (j, (u : K) * z) := by
    intro z
    rw [zc3_pow, hexp, pow_add, hc1, mul_one, hm, hjn]
  refine ⟨PartEF.trE (fun _ => x' - u * x) * PartEF.zc ω ^ n, ⟨_, n, rfl⟩, ?_, ?_⟩
  · rw [Perm.mul_apply, hzc]; simp [PartEF.trE]
  · rw [Perm.mul_apply, hzc]
    simp only [PartEF.trE, coe_fn_mk, Prod.mk.injEq, true_and, u, Units.val_mk0]
    field_simp; ring

theorem reach_cross (ω : Kˣ) {i j : ZMod 3} (hij : i ≠ j) (k : ℕ) (x y x' y' : K) :
    ∃ g ∈ G3 ω, g (i, x) = (i + (k : ZMod 3), x') ∧ g (j, y) = (j + (k : ZMod 3), y') := by
  have hne : i + (k : ZMod 3) ≠ j + k := fun h => hij (add_right_cancel h)
  set a := ((ω ^ ((i.val + k) / 3) : Kˣ) : K) * x
  set b := ((ω ^ ((j.val + k) / 3) : Kˣ) : K) * y
  refine ⟨PartEF.trE (fun t => if t = i + (k : ZMod 3) then x' - a else y' - b) * PartEF.zc ω ^ k,
    ⟨_, k, rfl⟩, ?_, ?_⟩
  · rw [Perm.mul_apply, zc3_pow]; simp [PartEF.trE, a]
  · rw [Perm.mul_apply, zc3_pow]; simp [PartEF.trE, Ne.symm hne, b]

/-- **Every orbital of Γ has ≥ 3·C(c, 2) pairs.** -/
theorem orbit_ge (ω : Kˣ) (hω : ∀ a : Kˣ, a ∈ Subgroup.zpowers ω) {a b : X} (hab : a ≠ b) :
    3 * ArkCore.pairs (Fintype.card K) ≤ (D2.orbit2 (G3 ω) s(a, b)).card := by
  obtain ⟨i, x⟩ := a
  obtain ⟨j, y⟩ := b
  have hmem : ∀ g ∈ G3 ω, ∀ p q : X, g (i, x) = p → g (j, y) = q →
      s(p, q) ∈ D2.orbit2 (G3 ω) s((i, x), (j, y)) := by
    rintro g hg p q rfl rfl
    simp only [D2.orbit2, mem_image, mem_filter, mem_univ, true_and]
    exact ⟨g, hg, rfl⟩
  by_cases hij : i = j
  · subst hij
    have hxy : x ≠ y := fun h => hab (by rw [h])
    set B : ZMod 3 → Finset X := fun k => (univ : Finset K).image (fun z => (k, z))
    have hBinj : ∀ k : ZMod 3, Function.Injective (fun z : K => ((k, z) : X)) :=
      fun k a b h => by simpa using h
    have hB : ∀ k, (B k).card = Fintype.card K := fun k => by
      simp only [B]; rw [card_image_of_injective _ (hBinj k), card_univ]
    have hmemB : ∀ k e, e ∈ CycDef.pairsIn (B k) →
        ∃ x' y' : K, x' ≠ y' ∧ e = s((k, x'), (k, y')) := by
      intro k e hk
      obtain ⟨⟨p, q⟩, hpq, rfl⟩ := mem_image.mp hk
      rw [mem_offDiag] at hpq
      obtain ⟨hp, hq, hne⟩ := hpq
      obtain ⟨x', -, rfl⟩ := mem_image.mp hp
      obtain ⟨y', -, rfl⟩ := mem_image.mp hq
      exact ⟨x', y', fun h => hne (by rw [h]), rfl⟩
    have hsub : (univ : Finset (ZMod 3)).biUnion (fun k => CycDef.pairsIn (B k)) ⊆
        D2.orbit2 (G3 ω) s((i, x), (i, y)) := by
      intro e he
      obtain ⟨k, -, hk⟩ := mem_biUnion.mp he
      obtain ⟨x', y', hne, rfl⟩ := hmemB k e hk
      obtain ⟨g, hg, h1, h2⟩ := reach_intra ω hω i k hxy hne
      exact hmem g hg _ _ h1 h2
    have hdisj : ((univ : Finset (ZMod 3)) : Set (ZMod 3)).PairwiseDisjoint
        (fun k => CycDef.pairsIn (B k)) := by
      intro k _ k' _ hkk
      rw [Function.onFun, Finset.disjoint_left]
      intro e h0 h1
      obtain ⟨x', y', -, rfl⟩ := hmemB k e h0
      obtain ⟨x'', y'', -, heq⟩ := hmemB k' _ h1
      simp only [Sym2.eq_iff, Prod.mk.injEq] at heq
      rcases heq with ⟨⟨h, -⟩, -⟩ | ⟨⟨h, -⟩, -⟩ <;> exact hkk h
    have := card_le_card hsub
    rw [card_biUnion hdisj] at this
    simp only [CycDef.card_pairsIn, hB, sum_const, card_univ, ZMod.card, smul_eq_mul] at this
    exact this
  · let φ : ZMod 3 × K × K → Sym2 X := fun z => s((i + (z.1.val : ZMod 3), z.2.1), (j + (z.1.val : ZMod 3), z.2.2))
    have hinj : Function.Injective φ := by
      rintro ⟨k, a1, a2⟩ ⟨k', b1, b2⟩ h
      simp only [φ, ZMod.natCast_zmod_val, Sym2.eq_iff, Prod.mk.injEq, add_right_inj] at h
      rcases h with ⟨⟨hk, h1⟩, -, h2⟩ | ⟨⟨h1, -⟩, h2, -⟩
      · rw [hk, h1, h2]
      · exfalso
        have : (2 : ZMod 3) * (j - i) = 0 := by linear_combination h2 - h1
        have hji : j - i ≠ 0 := sub_ne_zero.mpr (Ne.symm hij)
        have h2ne : (2 : ZMod 3) ≠ 0 := by decide
        exact hji ((mul_eq_zero.mp this).resolve_left h2ne)
    have hsub : (univ : Finset (ZMod 3 × K × K)).image φ ⊆ D2.orbit2 (G3 ω) s((i, x), (j, y)) := by
      intro e he
      obtain ⟨⟨k, x', y'⟩, -, rfl⟩ := mem_image.mp he
      obtain ⟨g, hg, h1, h2⟩ := reach_cross ω hij k.val x y x' y'
      exact hmem g hg _ _ h1 h2
    have := card_le_card hsub
    rw [card_image_of_injective _ hinj, card_univ, Fintype.card_prod, Fintype.card_prod,
      ZMod.card] at this
    have h2 := ArkCore.two_pairs (Fintype.card K)
    have : ArkCore.pairs (Fintype.card K) ≤ Fintype.card K * Fintype.card K := by
      have := Nat.mul_le_mul_left (Fintype.card K) (Nat.sub_le (Fintype.card K) 1); omega
    omega

/-! ## The family 3·2^a -/

theorem muChi_threeQ {a : ℕ} (ha : 2 ≤ a) :
    3 * ArkCore.pairs (2 ^ a) ≤ Chiral.muChi (3 * 2 ^ a) := by
  let K := GaloisField 2 a
  let _ : Fintype K := Fintype.ofFinite K
  have : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have hK : Fintype.card K = 2 ^ a := by
    rw [← Nat.card_eq_fintype_card]; exact GaloisField.card 2 a (by omega)
  have h4 : 4 ≤ Fintype.card K := by
    rw [hK]; calc 4 = 2 ^ 2 := by norm_num
      _ ≤ 2 ^ a := Nat.pow_le_pow_right (by norm_num) ha
  obtain ⟨ω, hω⟩ := IsCyclic.exists_generator (α := Kˣ)
  have hX : Fintype.card (ZMod 3 × K) = 3 * 2 ^ a := by rw [Fintype.card_prod, ZMod.card, hK]
  have := ChiralLimsup.muChi_ge (G3 ω) ⟨2, 2, Nat.prime_two, Nat.prime_two, ⟨chain 2 ω⟩⟩
    (fun g hg => sign_G3 h4 ω hg) (by rw [hX]; omega) (fun a b hab => orbit_ge ω hω hab)
  rwa [hX, hK] at this

theorem deltaChi_ge_threeQ {a : ℕ} (ha : 2 ≤ a) :
    1 / (3 : ℝ) - 2 / (((3 * 2 ^ a : ℕ) : ℝ) - 1) ≤ LimitForms.deltaChi (3 * 2 ^ a) := by
  have hm := muChi_threeQ ha
  set Q := 2 ^ a with hQdef
  have hQ4 : 4 ≤ Q := by
    calc 4 = 2 ^ 2 := by norm_num
      _ ≤ 2 ^ a := Nat.pow_le_pow_right (by norm_num) ha
  have hQr : (4 : ℝ) ≤ Q := by exact_mod_cast hQ4
  have hpQ : 2 * (ArkCore.pairs Q : ℝ) = Q * (Q - 1) := LimsupForms.pairs_real Q
  have hpn : 2 * (ArkCore.pairs (3 * Q) : ℝ) = (3 * Q : ℝ) * (3 * Q - 1) := by
    have := LimsupForms.pairs_real (3 * Q); push_cast at this; linarith
  have hp : 0 < (ArkCore.pairs (3 * Q) : ℝ) := by nlinarith
  have hmr : 3 * (ArkCore.pairs Q : ℝ) ≤ Chiral.muChi (3 * Q) := by exact_mod_cast hm
  unfold LimitForms.deltaChi
  rw [le_div_iff₀ hp]
  push_cast
  have hd : (0 : ℝ) < 3 * Q - 1 := by linarith
  have key : (1 / (3 : ℝ) - 2 / (3 * Q - 1)) * ArkCore.pairs (3 * Q) = Q * (3 * Q - 1) / 2 - 3 * Q := by
    have : (ArkCore.pairs (3 * Q) : ℝ) = 3 * Q * (3 * Q - 1) / 2 := by linarith
    rw [this]; field_simp
  rw [key]
  nlinarith

open EssLimits in
/-- **lim sup δ_chi = 1/3 on class 0**: the lower half unconditionally (n = 3·2^a), the upper
half given `HypHuppert`. -/
theorem limsup_eq_third (HH : Part0Fr.HypHuppert) :
    LimsupForms.LimsupGe (cls 0) LimitForms.deltaChi (1 / 3) ∧
    LimsupForms.LimsupLe (cls 0) LimitForms.deltaChi (1 / 3) := by
  have hup := (LimsupForms.limsup_eq_all HH 0).2
  have hF : LimsupForms.Fcls 0 = 3 := rfl
  rw [hF] at hup
  push_cast at hup
  refine ⟨?_, fun c' hc' => ?_⟩
  · intro c' hc' N
    have hη : 0 < 1 / (3 : ℝ) - c' := by linarith
    obtain ⟨M, hM⟩ := exists_nat_gt (2 / (1 / (3 : ℝ) - c') + 1)
    set a := max N M + 2
    have hpow : a < 2 ^ a := Nat.lt_two_pow_self
    refine ⟨3 * 2 ^ a, by omega, ?_, ?_⟩
    · refine LimsupForms.mem_cls (by omega) ?_
      have h4 : 2 ^ a % 4 = 0 := by
        have : 4 ∣ 2 ^ a := by
          have := Nat.pow_dvd_pow 2 (show 2 ≤ a by omega); simpa using this
        omega
      have h3 : (3 * 2 ^ a) % 12 = 0 := by omega
      simpa using h3
    · have hge := deltaChi_ge_threeQ (show 2 ≤ a by omega)
      have hMn : (M : ℝ) ≤ ((3 * 2 ^ a : ℕ) : ℝ) := by exact_mod_cast (show M ≤ 3 * 2 ^ a by omega)
      have hd : 0 < ((3 * 2 ^ a : ℕ) : ℝ) - 1 := by
        have : (2 : ℝ) ≤ ((3 * 2 ^ a : ℕ) : ℝ) := by exact_mod_cast (show 2 ≤ 3 * 2 ^ a by omega)
        linarith
      have : 2 / (((3 * 2 ^ a : ℕ) : ℝ) - 1) ≤ 1 / (3 : ℝ) - c' := by
        rw [div_le_iff₀ hd]
        have := (div_lt_iff₀ hη).mp (by linarith : 2 / (1 / (3 : ℝ) - c') < (M : ℝ) - 1)
        nlinarith
      linarith
  · filter_upwards [hup c' hc'] with n hn hS
    exact (LimitForms.deltaChi_sandwich n).2.trans (hn hS)

end ChiralZero
