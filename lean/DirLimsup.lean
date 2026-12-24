/-
# `DirLimsup.lean` — directed lim sup: δ_dir = 1/F_i per class (`directed-graph-properties.md` §7)

* **The group.** On X = ℤ/F × K (F blocks of a finite field K, |K| = c), the maps
  (i, x) ↦ (i + k, u·x + v(i + k)), k ∈ ℤ/F, u ∈ K^×, v : ℤ/F → K.  Abstractly the semidirect
  product (ℤ/F → K) ⋊ (ℤ/F × K^×) (`G`), acting through `ρ`.
* **The Oliver chain** (`chain`): the translations (a p-group) ◁ the k = 0 part (cyclic over the
  translations, ≅ K^×) ◁ G, whose top ℤ/F is a q-group whenever F ∣ q.  So F ∈ {1, 2, 3} all work.
* **Ordered orbits** (`orbitP_ge`): the orbit of ((i, x), (j, y)) contains every
  ((i + k, x'), (j + k, y')) with x' ≠ y': one u and v carry it there (u = (y' − x')/(y − x) within
  a block, u = 1 across blocks).  So every ordered orbit is ≥ F·c(c − 1).
* **`muDir_ge_fam`**: μ\*_dir(F·c) ≥ F·c(c − 1) for c a prime power and F ∣ q, q prime; hence
  δ_dir(F·c) ≥ (c − 1)/(F·c − 1) = δ there.
* **`limsup_ge_dir`, `limsup_eq_dir`**: lim sup δ_dir = 1/F_i on all twelve classes (the upper half
  from δ_dir ≤ δ and `LimsupForms.limsup_eq_all`, given `HypHuppert`).
-/
import ClassZero
import LimitFormsVariants

set_option linter.unusedSectionVars false

namespace DirLimsup
open Equiv Finset Chain

variable (F : ℕ) [NeZero F] (K : Type) [Field K] [Fintype K] [DecidableEq K]

abbrev Nt := Multiplicative (ZMod F → K)
abbrev Hq := Multiplicative (ZMod F) × Kˣ

/-- The action of (k, u) on translation vectors: v ↦ (j ↦ u·v(j − k)). -/
def act (h : Hq F K) : Nt F K ≃* Nt F K where
  toFun v := Multiplicative.ofAdd fun j =>
    (h.2 : K) * Multiplicative.toAdd v (j - Multiplicative.toAdd h.1)
  invFun v := Multiplicative.ofAdd fun j =>
    ((h.2⁻¹ : Kˣ) : K) * Multiplicative.toAdd v (j + Multiplicative.toAdd h.1)
  left_inv v := by
    apply Multiplicative.toAdd.injective; funext j
    simp only [toAdd_ofAdd, add_sub_cancel_right, ← mul_assoc, ← Units.val_mul, inv_mul_cancel,
      Units.val_one, one_mul]
  right_inv v := by
    apply Multiplicative.toAdd.injective; funext j
    simp only [toAdd_ofAdd, sub_add_cancel, ← mul_assoc, ← Units.val_mul, mul_inv_cancel,
      Units.val_one, one_mul]
  map_mul' a b := by
    apply Multiplicative.toAdd.injective; funext j
    simp only [toAdd_ofAdd, toAdd_mul, Pi.add_apply, mul_add]

def φ : Hq F K →* MulAut (Nt F K) where
  toFun := act F K
  map_one' := by
    ext v j
    simp [act]
  map_mul' a b := by
    ext v j
    simp only [act, MulAut.mul_apply, MulEquiv.coe_mk, Equiv.coe_fn_mk, toAdd_ofAdd,
      Prod.fst_mul, Prod.snd_mul, toAdd_mul, Units.val_mul]
    rw [mul_assoc, sub_sub]

abbrev G := SemidirectProduct (Nt F K) (Hq F K) (φ F K)

/-- The map of g = (v, (k, u)): (i, x) ↦ (i + k, u·x + v(i + k)). -/
def fn (g : G F K) (p : ZMod F × K) : ZMod F × K :=
  (p.1 + Multiplicative.toAdd g.right.1,
   (g.right.2 : K) * p.2 + Multiplicative.toAdd g.left (p.1 + Multiplicative.toAdd g.right.1))

theorem fn_mul (a b : G F K) (p : ZMod F × K) : fn F K (a * b) p = fn F K a (fn F K b p) := by
  obtain ⟨i, x⟩ := p
  simp only [fn, SemidirectProduct.mul_left, SemidirectProduct.mul_right, Prod.fst_mul,
    Prod.snd_mul, toAdd_mul, Units.val_mul, φ, MonoidHom.coe_mk, OneHom.coe_mk, act,
    MulEquiv.coe_mk, Equiv.coe_fn_mk, toAdd_ofAdd, Pi.add_apply]
  refine Prod.ext (by simp only; abel) ?_
  simp only
  have h1 : i + (Multiplicative.toAdd b.right.1 + Multiplicative.toAdd a.right.1) =
      i + Multiplicative.toAdd b.right.1 + Multiplicative.toAdd a.right.1 := by abel
  rw [add_comm (Multiplicative.toAdd a.right.1) (Multiplicative.toAdd b.right.1), h1,
    add_sub_cancel_right]
  ring

theorem fn_one (p : ZMod F × K) : fn F K 1 p = p := by
  obtain ⟨i, x⟩ := p
  simp [fn]

def ρfun (g : G F K) : Perm (ZMod F × K) where
  toFun := fn F K g
  invFun := fn F K g⁻¹
  left_inv p := by rw [← fn_mul, inv_mul_cancel, fn_one]
  right_inv p := by rw [← fn_mul, mul_inv_cancel, fn_one]

def ρ : G F K →* Perm (ZMod F × K) :=
  MonoidHom.mk' (ρfun F K) fun a b => by ext p <;> simp [ρfun, fn_mul]

/-- Γ = the image of G. -/
abbrev Γ : Subgroup (Perm (ZMod F × K)) := (ρ F K).range

/-! ## The Oliver chain on G -/

abbrev N2 : Subgroup (G F K) := (SemidirectProduct.rightHom (φ := φ F K)).ker
abbrev N1 : Subgroup (G F K) := ((⊥ : Subgroup (Multiplicative (ZMod F))).prod ⊤).comap
  (SemidirectProduct.rightHom (φ := φ F K))

instance : (N1 F K).Normal := by
  have : ((⊥ : Subgroup (Multiplicative (ZMod F))).prod (⊤ : Subgroup Kˣ)).Normal :=
    ⟨fun n hn g => by rwa [mul_comm g n, mul_inv_cancel_right]⟩
  exact Subgroup.Normal.comap inferInstance _

theorem N2_pgroup (p : ℕ) [Fact p.Prime] [CharP K p] : IsPGroup p (N2 F K) := by
  intro x
  refine ⟨1, ?_⟩
  obtain ⟨g, hg⟩ := x
  have hg' : g ∈ (SemidirectProduct.inl (φ := φ F K)).range := by
    rw [SemidirectProduct.range_inl_eq_ker_rightHom]; exact hg
  obtain ⟨v, rfl⟩ := hg'
  apply Subtype.ext
  simp only [pow_one, Subgroup.coe_pow, OneMemClass.coe_one]
  rw [← map_pow]
  have : v ^ p = 1 := by
    apply Multiplicative.toAdd.injective; funext i; simp
  rw [this, map_one]

/-- The layer map N₁ → K^×. -/
def ψ : N1 F K →* Kˣ :=
  (MonoidHom.snd _ _).comp ((SemidirectProduct.rightHom (φ := φ F K)).comp (N1 F K).subtype)

theorem ψ_surj : Function.Surjective (ψ F K) := by
  intro u
  refine ⟨⟨⟨1, (1, u)⟩, ?_⟩, rfl⟩
  simp [Subgroup.mem_prod]

theorem ψ_ker : (ψ F K).ker = (N2 F K).subgroupOf (N1 F K) := by
  ext ⟨g, hg⟩
  simp only [MonoidHom.mem_ker, Subgroup.mem_subgroupOf, ψ, MonoidHom.coe_comp,
    Function.comp_apply, Subgroup.coe_subtype, MonoidHom.coe_snd]
  have h1 : (SemidirectProduct.rightHom g).1 = 1 := by
    have := Subgroup.mem_comap.mp hg
    rw [Subgroup.mem_prod] at this; exact Subgroup.mem_bot.mp this.1
  constructor
  · intro h; exact Prod.ext h1 h
  · intro h; exact congrArg Prod.snd h

theorem layer_cyclic : IsCyclic ((N1 F K) ⧸ (N2 F K).subgroupOf (N1 F K)) := by
  have e := (QuotientGroup.quotientMulEquivOfEq (ψ_ker F K)).symm.trans
    (QuotientGroup.quotientKerEquivOfSurjective (ψ F K) (ψ_surj F K))
  exact isCyclic_of_surjective e.symm.toMonoidHom e.symm.surjective

theorem top_pgroup {q : ℕ} (hFq : F ∣ q) : IsPGroup q ((G F K) ⧸ (N1 F K)) := by
  intro x
  refine ⟨1, ?_⟩
  induction x using QuotientGroup.induction_on with
  | H g =>
    rw [pow_one, ← QuotientGroup.mk_pow, QuotientGroup.eq_one_iff]
    simp only [Subgroup.mem_comap, map_pow, Subgroup.mem_prod, Prod.pow_fst, Prod.pow_snd,
      Subgroup.mem_top, and_true, Subgroup.mem_bot]
    apply Multiplicative.toAdd.injective
    rw [toAdd_pow, toAdd_one]
    obtain ⟨m, rfl⟩ := hFq
    rw [nsmul_eq_mul]; push_cast; simp

def chainG (p q : ℕ) [Fact p.Prime] [CharP K p] (hFq : F ∣ q) : OliverChain (G F K) p q where
  N₁ := N1 F K
  N₂ := N2 F K
  n₁ := inferInstance
  n₂ := inferInstance
  le := fun g hg => by
    simp only [Subgroup.mem_comap, (MonoidHom.mem_ker).mp hg, Subgroup.one_mem]
  bot := N2_pgroup F K p
  layer := layer_cyclic F K
  top := top_pgroup F K hFq

def chain (p q : ℕ) [Fact p.Prime] [CharP K p] (hFq : F ∣ q) : OliverChain (Γ F K) p q :=
  (chainG F K p q hFq).map (ρ F K).rangeRestrict (ρ F K).rangeRestrict_surjective

/-! ## Ordered orbits -/

theorem fn_mk (v : ZMod F → K) (k : ZMod F) (u : Kˣ) (i : ZMod F) (x : K) :
    ρ F K ⟨Multiplicative.ofAdd v, (Multiplicative.ofAdd k, u)⟩ (i, x) = (i + k, (u : K) * x + v (i + k)) :=
  rfl

theorem reach {i j : ZMod F} {x y : K} (hne : (i, x) ≠ (j, y)) (k : ZMod F) {x' y' : K}
    (hxy' : x' ≠ y') :
    ∃ g ∈ Γ F K, g (i, x) = (i + k, x') ∧ g (j, y) = (j + k, y') := by
  by_cases hij : i = j
  · subst hij
    have hxy : x ≠ y := fun h => hne (by rw [h])
    have hd : y - x ≠ 0 := sub_ne_zero.mpr (Ne.symm hxy)
    have hd' : (y' - x') / (y - x) ≠ 0 := div_ne_zero (sub_ne_zero.mpr (Ne.symm hxy')) hd
    set u := Units.mk0 _ hd'
    refine ⟨ρ F K ⟨Multiplicative.ofAdd (fun _ => x' - (u : K) * x), (Multiplicative.ofAdd k, u)⟩,
      ⟨_, rfl⟩, ?_, ?_⟩
    · rw [fn_mk]; simp
    · rw [fn_mk]; congr 1
      simp only [u, Units.val_mk0]
      field_simp; ring
  · refine ⟨ρ F K ⟨Multiplicative.ofAdd (fun t => if t = i + k then x' - x else y' - y),
      (Multiplicative.ofAdd k, 1)⟩, ⟨_, rfl⟩, ?_, ?_⟩
    · rw [fn_mk]; simp
    · rw [fn_mk]
      have : j + k ≠ i + k := fun h => hij (add_right_cancel h).symm
      simp [this]

theorem orbitP_ge {i j : ZMod F} {x y : K} (hne : (i, x) ≠ (j, y)) :
    F * (Fintype.card K * Fintype.card K - Fintype.card K) ≤
      (Directed.orbitP (Γ F K) ((i, x), (j, y))).card := by
  classical
  let Φ : ZMod F × (K × K) → (ZMod F × K) × (ZMod F × K) :=
    fun t => ((i + t.1, t.2.1), (j + t.1, t.2.2))
  have hinj : Function.Injective Φ := by
    rintro ⟨k, a, b⟩ ⟨k', a', b'⟩ h
    simp only [Φ, Prod.mk.injEq, add_right_inj] at h
    obtain ⟨⟨h1, h2⟩, -, h3⟩ := h
    rw [h1, h2, h3]
  have hsub : ((univ : Finset (ZMod F)) ×ˢ (univ : Finset K).offDiag).image Φ ⊆
      Directed.orbitP (Γ F K) ((i, x), (j, y)) := by
    intro z hz
    obtain ⟨⟨k, a, b⟩, ht, rfl⟩ := mem_image.mp hz
    simp only [mem_product, mem_univ, mem_offDiag, true_and] at ht
    obtain ⟨g, hg, h1, h2⟩ := reach F K hne k ht
    simp only [Directed.orbitP, mem_image, mem_filter, mem_univ, true_and]
    exact ⟨g, hg, by rw [h1, h2]⟩
  have := card_le_card hsub
  rw [card_image_of_injective _ hinj, card_product, offDiag_card, card_univ, ZMod.card] at this
  exact this

/-! ## Transport to `Fin n` and μ\*_dir -/

theorem orbitP_transport {X Y : Type} [Fintype X] [DecidableEq X] [Fintype Y] [DecidableEq Y]
    (e : X ≃ Y) (H : Subgroup (Perm X)) (a : X × X) :
    (Directed.orbitP (H.map e.permCongrHom.toMonoidHom) (e a.1, e a.2)).card =
      (Directed.orbitP H a).card := by
  classical
  have hset : Directed.orbitP (H.map e.permCongrHom.toMonoidHom) (e a.1, e a.2) =
      (Directed.orbitP H a).image (Prod.map e e) := by
    ext z
    simp only [Directed.orbitP, mem_image, mem_filter, mem_univ, true_and, Subgroup.mem_map]
    constructor
    · rintro ⟨g, ⟨h, hh, rfl⟩, rfl⟩
      exact ⟨(h a.1, h a.2), ⟨h, hh, rfl⟩, by simp [Equiv.permCongrHom, Equiv.permCongr_apply]⟩
    · rintro ⟨_, ⟨h, hh, rfl⟩, rfl⟩
      exact ⟨e.permCongrHom.toMonoidHom h, ⟨h, hh, rfl⟩,
        by simp [Equiv.permCongrHom, Equiv.permCongr_apply]⟩
  rw [hset, card_image_of_injective _ (by intro a b h; simpa [Prod.ext_iff] using h)]

theorem muDir_ge {X : Type} [Fintype X] [DecidableEq X] (H : Subgroup (Perm X))
    (hO : Part0Mu.OliverG H) {m : ℕ} (hX : 2 ≤ Fintype.card X)
    (horb : ∀ a : X × X, a.1 ≠ a.2 → m ≤ (Directed.orbitP H a).card) :
    m ≤ Directed.muDir (Fintype.card X) := by
  classical
  set n := Fintype.card X
  let e : X ≃ Fin n := Fintype.equivFin X
  set Γ' : Subgroup (Perm (Fin n)) := H.map e.permCongrHom.toMonoidHom
  have hΓ : Part0Mu.OliverG Γ' := by
    obtain ⟨p, q, hp, hq, ⟨C⟩⟩ := hO
    exact ⟨p, q, hp, hq, ⟨C.map (e.permCongrHom.toMonoidHom.subgroupMap H)
      (MonoidHom.subgroupMap_surjective _ _)⟩⟩
  have hmin : m ≤ Directed.minOrbDir Γ' := by
    unfold Directed.minOrbDir
    apply le_csInf
    · exact ⟨_, (⟨0, by omega⟩, ⟨1, by omega⟩), by simp, rfl⟩
    · rintro _ ⟨b, hb, rfl⟩
      have hb' : b = (e (e.symm b.1), e (e.symm b.2)) := by simp
      show m ≤ (Directed.orbitP Γ' b).card
      rw [hb', orbitP_transport e H (e.symm b.1, e.symm b.2)]
      exact horb _ (fun h => hb (by simpa using congrArg e h))
  exact hmin.trans (le_csSup (Directed.bddDir n) ⟨Γ', hΓ, rfl⟩)

/-- **μ\*_dir(F·c) ≥ F·c(c − 1)** for c = |K| a power of p and F ∣ q, q prime. -/
theorem muDir_ge_field (p q : ℕ) [Fact p.Prime] [CharP K p] (hq : q.Prime) (hFq : F ∣ q)
    (hc : 2 ≤ Fintype.card K) :
    F * (Fintype.card K * Fintype.card K - Fintype.card K) ≤
      Directed.muDir (F * Fintype.card K) := by
  have hX : Fintype.card (ZMod F × K) = F * Fintype.card K := by
    rw [Fintype.card_prod, ZMod.card]
  rw [← hX]
  refine muDir_ge (Γ F K) ⟨p, q, Fact.out, hq, ⟨chain F K p q hFq⟩⟩ ?_ ?_
  · rw [hX]; have : 1 ≤ F := Nat.pos_of_ne_zero (NeZero.ne F); nlinarith
  · rintro ⟨⟨i, x⟩, ⟨j, y⟩⟩ hne
    exact orbitP_ge F K hne

open EssLimits in
theorem Fcls_dvd (i : Fin 12) : ∃ q, q.Prime ∧ LimsupForms.Fcls i ∣ q := by
  unfold LimsupForms.Fcls
  split_ifs
  · exact ⟨3, Nat.prime_three, dvd_rfl⟩
  · exact ⟨2, Nat.prime_two, dvd_rfl⟩
  · exact ⟨2, Nat.prime_two, one_dvd _⟩

/-- **δ_dir(F·Q) ≥ 1/F − 2/(n − 1)** at every prime power Q, for F dividing a prime. -/
theorem deltaDir_ge_family {F Q n q : ℕ} (hF : 1 ≤ F) (hq : q.Prime) (hFq : F ∣ q)
    (hQ : IsPrimePow Q) (hn : n = F * Q) :
    1 / (F : ℝ) - 2 / ((n : ℝ) - 1) ≤ LimitForms.deltaDir n := by
  classical
  obtain ⟨p, b, hp', hb, hpb⟩ := hQ
  have hp : p.Prime := Nat.prime_iff.mpr hp'
  have : Fact p.Prime := ⟨hp⟩
  have : NeZero F := ⟨by omega⟩
  let _ : Fintype (GaloisField p b) := Fintype.ofFinite _
  have hK : Fintype.card (GaloisField p b) = Q := by
    rw [← Nat.card_eq_fintype_card, GaloisField.card p b (by omega), hpb]
  have hQ2 : 2 ≤ Q := hpb ▸ le_trans hp.two_le (Nat.le_self_pow (by omega) _)
  have hmu := muDir_ge_field F (GaloisField p b) p q hq hFq (by rw [hK]; exact hQ2)
  rw [hK, ← hn] at hmu
  have hn2 : (2 : ℝ) ≤ n := by
    have : 2 ≤ n := by rw [hn]; nlinarith
    exact_mod_cast this
  have hFr : (1 : ℝ) ≤ F := by exact_mod_cast hF
  have hQr : (2 : ℝ) ≤ Q := by exact_mod_cast hQ2
  have hnr : (n : ℝ) = F * Q := by rw [hn]; push_cast; ring
  have hmur : (F : ℝ) * (Q * Q - Q) ≤ Directed.muDir n := by
    have h := (Nat.cast_le (α := ℝ)).mpr hmu
    rw [Nat.cast_mul, Nat.cast_sub (Nat.le_mul_self Q), Nat.cast_mul] at h
    exact h
  unfold LimitForms.deltaDir
  have hp2 : 2 * (ArkCore.pairs n : ℝ) = n * ((n : ℝ) - 1) := LimsupForms.pairs_real n
  have hd : 0 < (n : ℝ) - 1 := by linarith
  have hpos : 0 < 2 * (ArkCore.pairs n : ℝ) := by rw [hp2]; positivity
  rw [le_div_iff₀ hpos, hp2]
  have key : (1 / (F : ℝ) - 2 / ((n : ℝ) - 1)) * (n * ((n : ℝ) - 1)) =
      Q * ((n : ℝ) - 1) - 2 * n := by
    have h1 : (F : ℝ) * Q - 1 ≠ 0 := by rw [← hnr]; linarith
    have h2 : (F : ℝ) ≠ 0 := by linarith
    rw [hnr]; field_simp
  rw [key]
  have : (F : ℝ) * (Q * Q - Q) = n * (Q - 1) := by rw [hnr]; ring
  nlinarith

theorem limsupGe_dir {S : Set ℕ} {F q : ℕ} (hF : 1 ≤ F) (hq : q.Prime) (hFq : F ∣ q)
    (hfam : ∀ N : ℕ, ∃ Q, IsPrimePow Q ∧ N ≤ F * Q ∧ F * Q ∈ S) :
    LimsupForms.LimsupGe S LimitForms.deltaDir (1 / F) := by
  intro c' hc' N
  have hη : 0 < 1 / (F : ℝ) - c' := by linarith
  obtain ⟨M, hM⟩ := exists_nat_gt (2 / (1 / (F : ℝ) - c') + 1)
  obtain ⟨Q, hQ, hNQ, hS⟩ := hfam (max N (max M 2))
  refine ⟨F * Q, le_trans (le_max_left _ _) hNQ, hS, ?_⟩
  have h2 : 2 ≤ F * Q := le_trans (le_trans (le_max_right _ _) (le_max_right _ _)) hNQ
  have hge := deltaDir_ge_family hF hq hFq hQ rfl
  have hMQ : M ≤ F * Q := le_trans (le_trans (le_max_left _ _) (le_max_right _ _)) hNQ
  have hMn : (M : ℝ) ≤ (F * Q : ℕ) := by exact_mod_cast hMQ
  have hd : 0 < ((F * Q : ℕ) : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (F * Q : ℕ) := by exact_mod_cast h2
    linarith
  have : 2 / (((F * Q : ℕ) : ℝ) - 1) ≤ 1 / (F : ℝ) - c' := by
    rw [div_le_iff₀ hd]
    have := (div_lt_iff₀ hη).mp (by linarith : 2 / (1 / (F : ℝ) - c') < (M : ℝ) - 1)
    nlinarith
  linarith

open EssLimits

/-- **lim sup δ_dir ≥ 1/F_i on every class**, unconditionally. -/
theorem limsup_ge_dir (i : Fin 12) :
    LimsupForms.LimsupGe (cls i) LimitForms.deltaDir (1 / (LimsupForms.Fcls i : ℝ)) := by
  obtain ⟨q, hq, hFq⟩ := Fcls_dvd i
  exact limsupGe_dir (LimsupForms.hF1 i) hq hFq (LimsupForms.fam i)

/-- **lim sup δ_dir = 1/F_i on all twelve classes**: 1 at {1, 3, 4, 5, 7, 8, 9, 11}, 1/2 at
{2, 6, 10}, 1/3 at {0}.  The lower half is unconditional; the upper half is δ_dir ≤ δ with
`LimsupForms.limsup_eq_all`, given `HypHuppert`. -/
theorem limsup_eq_dir (HH : Part0Fr.HypHuppert) (i : Fin 12) :
    LimsupForms.LimsupGe (cls i) LimitForms.deltaDir (1 / (LimsupForms.Fcls i : ℝ)) ∧
    LimsupForms.LimsupLe (cls i) LimitForms.deltaDir (1 / (LimsupForms.Fcls i : ℝ)) := by
  refine ⟨limsup_ge_dir i, fun c' hc' => ?_⟩
  filter_upwards [(LimsupForms.limsup_eq_all HH i).2 c' hc'] with n hn hS
  exact (LimitForms.deltaDir_sandwich n).2.trans (hn hS)

end DirLimsup
