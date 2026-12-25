/-
# `ChiralLimsup.lean` — chiral lim sup = 1 on classes 3, 4, 7, 8, 11
(`chiral-graph-properties.md` §7)

δ_chi = μ\*_chi/C(n,2) (`LimitForms.deltaChi`).  At these classes the prime powers carry an
Oliver group of **even** permutations that is 2-homogeneous, so δ_chi = 1 there:

* q ≡ 3 (mod 4) (classes 3, 7, 11): H_W = {x ↦ u·x + v : u a square} (`Wsq`).  −1 is not a square
  (`FiniteField.isSquare_neg_one_iff`), so for t ≠ 0 one of t, −t is a square and every pair goes
  to every pair (`orbit_all`).  Even: a translation has odd order p; a multiplier w² is a square.
* q = 2^a, a ≥ 2 (classes 4, 8): AGL(1, q).  Even: the nonzero translations are conjugate, and
  t_v·t_w = t_{v+w} with v, w, v + w ≠ 0 forces their common sign to be 1; a multiplier has odd
  order dividing q − 1.
* `muChi_ge` — an even Oliver group on any q-point type with every orbital ≥ m bounds μ\*_chi(q).
* **`limsup_eq_one`**: lim sup δ_chi = 1 on classes 3, 4, 7, 8, 11, unconditionally.  The other
  classes (1, 9 via Theorem 2′; the fused classes 0, 2, 6, 10; class 5's 1/2) are not here.
-/
import KUniformLimits
import LimitFormsVariants

set_option linter.unusedSectionVars false

namespace ChiralLimsup
open Equiv Finset Classical Part0Mu KUnifPP

variable {F : Type} [Field F] [Fintype F] [DecidableEq F]

/-! ## An Oliver chain on H_W, for any W -/

theorem ker_pgroup (W : Subgroup Fˣ) (p : ℕ) [Fact p.Prime] [CharP F p] :
    IsPGroup p (KUnifPP.ψ (F := F) W).ker := by
  intro x
  refine ⟨1, ?_⟩
  obtain ⟨h, hk⟩ := x
  obtain ⟨v, hv⟩ := KUnifPP.eq_aff W h
  rw [MonoidHom.mem_ker.mp hk] at hv
  apply Subtype.ext; apply Subtype.ext
  simp only [pow_one, Subgroup.coe_pow, OneMemClass.coe_one]
  rw [hv, KUnifPP.aff_one_pow]
  have : ((p : ℕ) : F) * v = 0 := by rw [CharP.cast_eq_zero, zero_mul]
  rw [this, KUnifPP.aff_one]

theorem layer_cyclic (W : Subgroup Fˣ) :
    IsCyclic (↥(⊤ : Subgroup (KUnifPP.H (F := F) W)) ⧸ ((KUnifPP.ψ (F := F) W).ker).subgroupOf ⊤) := by
  set f := (KUnifPP.ψ (F := F) W).comp (⊤ : Subgroup (KUnifPP.H (F := F) W)).subtype
  have hker : f.ker = ((KUnifPP.ψ (F := F) W).ker).subgroupOf ⊤ := by
    ext x; simp [f, MonoidHom.mem_ker, Subgroup.mem_subgroupOf]
  have e := (QuotientGroup.quotientMulEquivOfEq hker).symm.trans (QuotientGroup.quotientKerEquivRange f)
  exact isCyclic_of_surjective e.symm.toMonoidHom e.symm.surjective

noncomputable def chainW (W : Subgroup Fˣ) (p : ℕ) [Fact p.Prime] [CharP F p] :
    Chain.OliverChain (KUnifPP.H (F := F) W) p 2 where
  N₁ := ⊤
  N₂ := (KUnifPP.ψ (F := F) W).ker
  n₁ := inferInstance
  n₂ := inferInstance
  le := le_top
  bot := ker_pgroup W p
  layer := layer_cyclic W
  top := by
    intro x
    refine ⟨0, ?_⟩
    induction x using QuotientGroup.induction_on with
    | H g => rw [pow_zero, pow_one]; exact (QuotientGroup.eq_one_iff _).mpr (Subgroup.mem_top _)

/-! ## Orbits on pairs -/

/-- If W meets {t, −t} for every t ≠ 0, every pair orbit of H_W is everything. -/
theorem orbit_all (W : Subgroup Fˣ) (hW : ∀ t : Fˣ, t ∈ W ∨ -t ∈ W) {a b : F} (hab : a ≠ b)
    {x y : F} (hxy : x ≠ y) :
    s(x, y) ∈ D2.orbit2 (KUnifPP.H (F := F) W) s(a, b) := by
  have hd : b - a ≠ 0 := sub_ne_zero.mpr (Ne.symm hab)
  have ht : (y - x) / (b - a) ≠ 0 := div_ne_zero (sub_ne_zero.mpr (Ne.symm hxy)) hd
  set t := Units.mk0 _ ht
  simp only [D2.orbit2, mem_image, mem_filter, mem_univ, true_and]
  rcases hW t with h | h
  · refine ⟨KUnifPP.aff t (x - t * a), ⟨t, h, _, rfl⟩, ?_⟩
    rw [Sym2.map_mk]
    congr 1
    · simp
    · simp only [KUnifPP.aff_apply, t, Units.val_mk0]; field_simp; ring
  · refine ⟨KUnifPP.aff (-t) (y - (-t : Fˣ) * a), ⟨-t, h, _, rfl⟩, ?_⟩
    rw [Sym2.map_mk, Sym2.eq_swap]
    congr 1
    · simp only [KUnifPP.aff_apply, Units.val_neg, t, Units.val_mk0]; field_simp; ring
    · simp

theorem orbit_card (W : Subgroup Fˣ) (hW : ∀ t : Fˣ, t ∈ W ∨ -t ∈ W) {a b : F} (hab : a ≠ b) :
    ArkCore.pairs (Fintype.card F) ≤ (D2.orbit2 (KUnifPP.H (F := F) W) s(a, b)).card := by
  rw [Ark.pairs_eq_choose, ← card_univ, ← Sym2.card_image_offDiag]
  apply card_le_card
  intro e he
  simp only [mem_image, mem_offDiag, mem_univ, true_and, Prod.exists] at he
  obtain ⟨x, y, hxy, rfl⟩ := he
  exact orbit_all W hW hab hxy

/-! ## Parity -/

theorem sign_of_pow_odd {α : Type} [Fintype α] [DecidableEq α] {g : Perm α} {n : ℕ}
    (hn : Odd n) (h : g ^ n = 1) : Perm.sign g = 1 := by
  rcases Int.units_eq_one_or (Perm.sign g) with hs | hs
  · exact hs
  · have := congrArg Perm.sign h
    rw [map_pow, hs, hn.neg_one_pow, map_one] at this
    exact absurd this (by decide)

theorem aff_split (u : Fˣ) (v : F) : KUnifPP.aff u v = KUnifPP.aff 1 v * KUnifPP.aff u 0 := by
  rw [KUnifPP.aff_mul]; simp

theorem aff_pow_mul (u : Fˣ) (n : ℕ) : KUnifPP.aff u 0 ^ n = KUnifPP.aff (u ^ n) 0 := by
  induction n with
  | zero => simp [KUnifPP.aff_one]
  | succ n ih => rw [pow_succ, ih, KUnifPP.aff_mul, pow_succ]; simp

/-- Odd characteristic: translations are even. -/
theorem sign_tr_odd (p : ℕ) [Fact p.Prime] [CharP F p] (hp : Odd p) (v : F) :
    Perm.sign (KUnifPP.aff 1 v) = 1 := by
  apply sign_of_pow_odd hp
  rw [KUnifPP.aff_one_pow]
  have : ((p : ℕ) : F) * v = 0 := by rw [CharP.cast_eq_zero, zero_mul]
  rw [this, KUnifPP.aff_one]

/-- The squares in F^×. -/
def Wsq : Subgroup Fˣ := (powMonoidHom 2 : Fˣ →* Fˣ).range

theorem sign_sq (p : ℕ) [Fact p.Prime] [CharP F p] (hp : Odd p) {g : Perm F}
    (hg : g ∈ KUnifPP.H (F := F) Wsq) : Perm.sign g = 1 := by
  obtain ⟨u, ⟨w, rfl⟩, v, rfl⟩ := hg
  rw [aff_split, map_mul, sign_tr_odd p hp, one_mul]
  have : KUnifPP.aff ((powMonoidHom 2) w) 0 = KUnifPP.aff w 0 * KUnifPP.aff w 0 := by
    rw [KUnifPP.aff_mul]; simp [pow_two]
  rw [this, map_mul, Int.units_mul_self]

/-- Characteristic 2, |F| ≥ 4: AGL(1, F) is even. -/
theorem sign_agl_two [CharP F 2] (h4 : 4 ≤ Fintype.card F) (g : Perm F)
    (hg : g ∈ KUnifPP.H (F := F) ⊤) : Perm.sign g = 1 := by
  obtain ⟨u, -, v, rfl⟩ := hg
  rw [aff_split, map_mul]
  -- multipliers: odd order dividing |F| − 1
  have hmul : ∀ w : Fˣ, Perm.sign (KUnifPP.aff w 0) = 1 := by
    intro w
    have hodd : Odd (Fintype.card F - 1) := by
      obtain ⟨n, hn⟩ := FiniteField.card F 2
      have hn' : Fintype.card F = 2 ^ (n : ℕ) := hn.2
      have : 2 ≤ (n : ℕ) := by
        by_contra h; push Not at h
        interval_cases (n : ℕ) <;> simp_all
      rw [hn']
      exact Nat.Even.sub_odd (Nat.one_le_two_pow) (Nat.even_pow.mpr ⟨even_two, by omega⟩) odd_one
    apply sign_of_pow_odd hodd
    rw [aff_pow_mul]
    have : w ^ (Fintype.card F - 1) = 1 := by
      ext; simp [FiniteField.pow_card_sub_one_eq_one (w : F) w.ne_zero]
    rw [this, KUnifPP.aff_one]
  -- translations: all nonzero ones are conjugate, and t_a·t_b = t_{a+b}
  have hconj : ∀ a b : F, a ≠ 0 → b ≠ 0 → Perm.sign (KUnifPP.aff 1 a) = Perm.sign (KUnifPP.aff 1 b) := by
    intro a b ha hb
    set c := Units.mk0 (b / a) (div_ne_zero hb ha)
    have : KUnifPP.aff c 0 * KUnifPP.aff 1 a * (KUnifPP.aff c 0)⁻¹ = KUnifPP.aff 1 b := by
      rw [KUnifPP.aff_inv, KUnifPP.aff_mul, KUnifPP.aff_mul]
      congr 1
      · simp
      · simp only [c, Units.val_mk0, Units.val_inv_eq_inv_val]; field_simp; ring
    rw [← this, map_mul, map_mul, mul_comm, ← mul_assoc, ← map_mul, inv_mul_cancel, map_one, one_mul]
  have htr : ∀ v : F, Perm.sign (KUnifPP.aff 1 v) = 1 := by
    intro v
    by_cases hv0 : v = 0
    · rw [hv0, KUnifPP.aff_one, map_one]
    · obtain ⟨w, hw0, hwv⟩ : ∃ w : F, w ≠ 0 ∧ w ≠ v := by
        have : 2 < ((univ : Finset F).erase 0).card := by rw [card_erase_of_mem (mem_univ _), card_univ]; omega
        obtain ⟨w, hw, hwv⟩ := Finset.exists_mem_ne (by omega : 1 < ((univ : Finset F).erase 0).card) v
        exact ⟨w, (mem_erase.mp hw).1, hwv⟩
      have hvw : v + w ≠ 0 := by
        intro h
        have : w = v := by
          have := congrArg (· + v) h
          simp only [zero_add] at this
          rw [add_comm, ← add_assoc, CharTwo.add_self_eq_zero, zero_add] at this
          exact this
        exact hwv this
      have hprod : KUnifPP.aff 1 v * KUnifPP.aff 1 w = KUnifPP.aff 1 (v + w) := by
        rw [KUnifPP.aff_mul]; congr 1 <;> simp [add_comm]
      have h1 := hconj v w hv0 hw0
      have h2 := hconj v (v + w) hv0 hvw
      have := congrArg Perm.sign hprod
      rw [map_mul, ← h1, ← h2] at this
      have : Perm.sign (KUnifPP.aff 1 v) * Perm.sign (KUnifPP.aff 1 v) =
          Perm.sign (KUnifPP.aff 1 v) * 1 := by rw [mul_one]; exact this
      exact (mul_left_cancel this)
  rw [htr, hmul, one_mul]

/-! ## μ\*_chi from any type -/

theorem muChi_ge {V : Type} [Fintype V] [DecidableEq V] (Γ : Subgroup (Perm V))
    (hΓ : OliverG Γ) (halt : ∀ g ∈ Γ, Perm.sign g = 1) {m : ℕ} (hV : 2 ≤ Fintype.card V)
    (horb : ∀ a b : V, a ≠ b → m ≤ (D2.orbit2 Γ s(a, b)).card) :
    m ≤ Chiral.muChi (Fintype.card V) := by
  let e : V ≃ Fin (Fintype.card V) := Fintype.equivFin V
  set Γ' := Γ.map e.permCongrHom.toMonoidHom
  have hmin : m ≤ minOrb Γ := by
    unfold minOrb
    obtain ⟨a, b, hab⟩ := Fintype.exists_pair_of_one_lt_card (by omega : 1 < Fintype.card V)
    have hne : ((fun o : Finset (Sym2 V) => o.card) '' (Evasive.orbitals Γ : Set _)).Nonempty :=
      ⟨_, D2.orbit2 Γ s(a, b), mem_coe.mpr (mem_image.mpr ⟨s(a, b), by simpa using hab, rfl⟩), rfl⟩
    apply le_csInf hne
    rintro _ ⟨o, ho, rfl⟩
    obtain ⟨x, hx, rfl⟩ := mem_image.mp ho
    simp only [mem_filter, mem_univ, true_and] at hx
    induction x using Sym2.ind with
    | mk a b => exact horb a b (fun h => hx (by rw [h]; simp))
  have hm' : minOrb Γ' = minOrb Γ := CycDef.minOrb_transport e Γ
  have halt' : Γ' ≤ alternatingGroup (Fin (Fintype.card V)) := by
    rintro _ ⟨g, hg, rfl⟩
    rw [Equiv.Perm.mem_alternatingGroup]
    show Perm.sign (e.permCongr g) = 1
    rw [Equiv.Perm.sign_permCongr]; exact halt g hg
  have := le_csSup (Chiral.bdd _ (fun Γ => Γ ≤ alternatingGroup _ ∧ OliverG Γ))
    ⟨Γ', ⟨halt', CycDef.oliver_transport e hΓ⟩, rfl⟩
  exact hmin.trans (hm' ▸ this)

/-- **δ_chi(q) = 1-level: μ\*_chi(q) ≥ C(q,2)** for a finite field F with |F| ≡ 3 (mod 4), or of
characteristic 2 with |F| ≥ 4. -/
theorem muChi_field (p : ℕ) [Fact p.Prime] [CharP F p]
    (h : Fintype.card F % 4 = 3 ∨ (p = 2 ∧ 4 ≤ Fintype.card F)) :
    ArkCore.pairs (Fintype.card F) ≤ Chiral.muChi (Fintype.card F) := by
  have hF2 : 2 ≤ Fintype.card F := by rcases h with h | h <;> omega
  rcases h with h3 | ⟨rfl, h4⟩
  · -- odd q ≡ 3 (mod 4): the squares
    have hp : Odd p := by
      rcases (Fact.out : p.Prime).eq_two_or_odd' with h2 | h2
      · subst h2
        obtain ⟨n, hn⟩ := FiniteField.card F 2
        have hn' : Fintype.card F = 2 ^ (n : ℕ) := hn.2
        have hpos : 0 < (n : ℕ) := n.pos
        rcases Nat.lt_or_ge (n : ℕ) 2 with h | h
        · have h1 : (n : ℕ) = 1 := by omega
          rw [hn', h1] at h3; norm_num at h3
        · have : 4 ∣ Fintype.card F := by
            rw [hn']; exact (Nat.pow_dvd_pow 2 h)
          omega
      · exact h2
    have hneg : ¬ IsSquare (-1 : F) := by rw [FiniteField.isSquare_neg_one_iff]; omega
    have hW : ∀ t : Fˣ, t ∈ Wsq ∨ -t ∈ Wsq := by
      intro t
      have hsq : ∀ s : Fˣ, s ∈ Wsq ↔ IsSquare (s : F) := by
        intro s
        constructor
        · rintro ⟨w, rfl⟩; exact ⟨w, by simp [pow_two]⟩
        · rintro ⟨r, hr⟩
          have hr0 : r ≠ 0 := by rintro rfl; simp at hr
          exact ⟨Units.mk0 r hr0, by ext; simp [hr, pow_two]⟩
      rw [hsq, hsq]
      by_contra hc; push Not at hc
      have hF : ringChar F ≠ 2 := by
        rw [ringChar.eq F p]; intro h2; rw [h2] at hp; exact absurd hp (by decide)
      have h1 := (quadraticChar_neg_one_iff_not_isSquare).mpr hc.1
      have h2 := (quadraticChar_neg_one_iff_not_isSquare).mpr hc.2
      have h3 := (quadraticChar_neg_one_iff_not_isSquare).mpr hneg
      have : quadraticChar F ((t : F) * -1) = quadraticChar F t * quadraticChar F (-1) :=
        map_mul _ _ _
      rw [mul_neg_one] at this
      rw [Units.val_neg] at h2
      rw [h1, h2, h3] at this
      norm_num at this
    refine muChi_ge (KUnifPP.H (F := F) Wsq) ⟨p, 2, Fact.out, Nat.prime_two, ⟨chainW Wsq p⟩⟩
      (fun g hg => sign_sq p hp hg) hF2 (fun a b hab => orbit_card Wsq hW hab)
  · -- characteristic 2: AGL(1, F)
    refine muChi_ge (KUnifPP.H (F := F) ⊤) ⟨2, 2, Nat.prime_two, Nat.prime_two, ⟨chainW ⊤ 2⟩⟩
      (fun g hg => sign_agl_two h4 g hg) hF2
      (fun a b hab => orbit_card ⊤ (fun _ => Or.inl (Subgroup.mem_top _)) hab)

/-- μ\*_chi(Q) ≥ C(Q,2) at a prime power Q ≡ 3 (mod 4), or Q = 2^a ≥ 4. -/
theorem muChi_pp {Q : ℕ} (hQ : IsPrimePow Q) (h : Q % 4 = 3 ∨ (2 ∣ Q ∧ 4 ≤ Q)) :
    ArkCore.pairs Q ≤ Chiral.muChi Q := by
  obtain ⟨p, b, hp', hb, rfl⟩ := hQ
  have hp : p.Prime := Nat.prime_iff.mpr hp'
  have : Fact p.Prime := ⟨hp⟩
  let K := GaloisField p b
  let _ : Fintype K := Fintype.ofFinite K
  have hK : Fintype.card K = p ^ b := by
    rw [← Nat.card_eq_fintype_card]; exact GaloisField.card p b (by omega)
  have := muChi_field (F := K) p (by
    rw [hK]
    rcases h with h | ⟨h2, h4⟩
    · exact Or.inl h
    · refine Or.inr ⟨?_, h4⟩
      exact ((Nat.prime_dvd_prime_iff_eq Nat.prime_two hp).mp (Nat.Prime.dvd_of_dvd_pow Nat.prime_two h2)).symm)
  rwa [hK] at this

theorem muChi_le_pairs (n : ℕ) : Chiral.muChi n ≤ ArkCore.pairs n := by
  apply csSup_le'
  rintro m ⟨Γ, -, rfl⟩
  have := minOrb_le_pairs Γ
  rwa [Fintype.card_fin] at this

theorem deltaChi_le_one (n : ℕ) : LimitForms.deltaChi n ≤ 1 := by
  unfold LimitForms.deltaChi
  rcases Nat.eq_zero_or_pos (ArkCore.pairs n) with h | h
  · simp [h]
  · rw [div_le_one (by exact_mod_cast h)]
    exact_mod_cast muChi_le_pairs n

/-- **lim sup δ_chi = 1 on classes 3, 4, 7, 8, 11**, unconditionally. -/
theorem limsup_eq_one (i : Fin 12) (hi : i = 3 ∨ i = 4 ∨ i = 7 ∨ i = 8 ∨ i = 11) :
    LimsupForms.LimsupGe (EssLimits.cls i) LimitForms.deltaChi 1 ∧
    LimsupForms.LimsupLe (EssLimits.cls i) LimitForms.deltaChi 1 := by
  refine ⟨?_, fun c' hc' => Filter.Eventually.of_forall fun n _ => (deltaChi_le_one n).trans hc'.le⟩
  have hfam : LimsupForms.Fam 1 i := by
    have := LimsupForms.fam i
    have h1 : LimsupForms.Fcls i = 1 := by
      rcases hi with rfl | rfl | rfl | rfl | rfl <;> rfl
    rwa [h1] at this
  intro c' hc' N
  obtain ⟨Q, hQ, hNQ, hS⟩ := hfam N
  rw [one_mul] at hNQ hS
  refine ⟨Q, hNQ, hS, ?_⟩
  obtain ⟨h6, hcls⟩ := hS
  have hmod : Q % 12 = i.val := by
    have := congrArg Fin.val hcls; simpa [SigmaHalf.cls] using this
  have hcond : Q % 4 = 3 ∨ (2 ∣ Q ∧ 4 ≤ Q) := by
    rcases hi with rfl | rfl | rfl | rfl | rfl <;> simp at hmod <;> omega
  have hm := muChi_pp hQ hcond
  have hp : 0 < (ArkCore.pairs Q : ℝ) := by
    have := ArkCore.pairs_mono (show 2 ≤ Q by omega)
    have h2 : ArkCore.pairs 2 = 1 := by decide
    exact_mod_cast (show 0 < ArkCore.pairs Q by omega)
  unfold LimitForms.deltaChi
  rw [le_div_iff₀ hp]
  have : (ArkCore.pairs Q : ℝ) ≤ Chiral.muChi Q := by exact_mod_cast hm
  nlinarith

end ChiralLimsup
