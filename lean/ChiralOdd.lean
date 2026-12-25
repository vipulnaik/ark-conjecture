/-
# `ChiralOdd.lean` — chiral ess lim inf = C_i on the odd classes (`chiral-graph-properties.md` §7)

The odd classes fuse at F = 2 (F = 4 at class 11), and (BCG-AA)'s configurations there are already
chiral: **`PartEF`'s group is even at F ∈ {2, 4}** (`G_even`).

* translations: odd order p, or, at p = 2, even by `ChiralLimsup.sign_agl_two` (needs c ≥ 4);
* γ = (zc ω) ⊕ (z ↦ z + 1): zc = (block rotation)·(ω on the wrap block) (`zc_eq`), signs (−1)^c
  and (−1)^c, and the r-cycle has odd length r;
* μ(u): odd order q.

So Σ₀'s realisation bounds μ\*_chi from below (`chi_sigma0`), and per odd class **ess lim inf
δ_chi ≥ C_i** under (BCG-AA), lim inf ≥ C_i under (BCG-AL) (`ess_liminf_ge`, `liminf_ge`); with
`LimitForms.chi_slots`' upper half (given `HypHuppert`), **ess lim δ_chi = C_i** (`ess_lim`).
-/
import ChiralLimsup
import ChiralFused
import PartEMu

set_option linter.unusedSectionVars false

namespace ChiralOdd
open Equiv Finset Classical Part0Mu Filter EssLimits

variable {F : ℕ} [Fact (1 < F)] {K : Type} [Field K] [Fintype K] [DecidableEq K] {r : ℕ} [Fact r.Prime]

/-! ## Parity of the generators -/

theorem sign_trE (p : ℕ) [Fact p.Prime] [CharP K p] (hp : Odd p ∨ (p = 2 ∧ 4 ≤ Fintype.card K))
    (t : ZMod F → K) : Perm.sign (PartEF.trE t) = 1 := by
  have heq : PartEF.trE t = Equiv.prodCongrRight (fun i => KUnifPP.aff (1 : Kˣ) (t i)) := by
    ext ⟨i, x⟩ <;> simp [PartEF.trE]
  rw [heq, Equiv.Perm.sign_prodCongrRight]
  apply Finset.prod_eq_one
  intro i _
  rcases hp with hp | ⟨rfl, h4⟩
  · exact ChiralLimsup.sign_tr_odd p hp (t i)
  · exact ChiralLimsup.sign_agl_two h4 _ ⟨1, Subgroup.mem_top _, t i, rfl⟩

theorem sign_trHom (p : ℕ) [Fact p.Prime] [CharP K p] (hp : Odd p ∨ (p = 2 ∧ 4 ≤ Fintype.card K))
    (t : Multiplicative (ZMod F → K)) : Perm.sign (PartEF.trHom (r := r) t) = 1 := by
  show Perm.sign (Perm.sumCongr (PartEF.trE (Multiplicative.toAdd t)) 1) = 1
  rw [Perm.sign_sumCongr, sign_trE p hp, map_one, one_mul]

/-- The block rotation and the multiplier on the wrap block. -/
def rot : Perm (ZMod F × K) := Equiv.prodCongrLeft (fun _ : K => Equiv.addRight (1 : ZMod F))
def mwrap (ω : Kˣ) : Perm (ZMod F × K) :=
  Equiv.prodCongrRight (fun i : ZMod F => if i.val + 1 = F then MulAction.toPerm ω else 1)

theorem zc_eq (ω : Kˣ) : PartEF.zc (F := F) ω = rot * mwrap ω := by
  ext ⟨i, x⟩
  · rfl
  · show (if i.val + 1 = F then (ω : K) * x else x) = _
    simp only [rot, mwrap, Perm.mul_apply, Equiv.prodCongrLeft_apply, Equiv.prodCongrRight_apply]
    split_ifs <;> simp [Units.smul_def]

theorem sign_mwrap (ω : Kˣ) : Perm.sign (mwrap (F := F) ω) = Perm.sign (MulAction.toPerm ω : Perm K) := by
  rw [mwrap, Equiv.Perm.sign_prodCongrRight]
  have hF : 0 < F := by have := (Fact.out : 1 < F); omega
  set j : ZMod F := ((F - 1 : ℕ) : ZMod F)
  have hj : j.val + 1 = F := by
    simp only [j]; rw [ZMod.val_natCast, Nat.mod_eq_of_lt (by omega)]; omega
  rw [Finset.prod_eq_single j]
  · simp only [hj, ite_true]
  · intro i _ hij
    rw [ite_eq_right_iff.mpr (fun h => absurd h ?_), map_one]
    intro h
    apply hij
    have : i.val = F - 1 := by omega
    rw [← ZMod.natCast_zmod_val i, this]
  · intro h; exact absurd (mem_univ j) h

/-- The sign of multiplication by a generator: (−1)^c. -/
theorem sign_gen (ω : Kˣ) (hω : ∀ a : Kˣ, a ∈ Subgroup.zpowers ω) (h3 : 3 ≤ Fintype.card K) :
    Perm.sign (MulAction.toPerm ω : Perm K) = (-1) ^ Fintype.card K := by
  rcases Nat.even_or_odd (Fintype.card K) with he | ho
  · rw [he.neg_one_pow]
    have hodd : Odd (Fintype.card K - 1) := by obtain ⟨m, hm⟩ := he; exact ⟨m - 1, by omega⟩
    apply ChiralLimsup.sign_of_pow_odd hodd
    have : ω ^ (Fintype.card K - 1) = 1 := by
      have := pow_card_eq_one (x := ω); rwa [Fintype.card_units] at this
    rw [← MulAction.toPermHom_apply, ← map_pow, this, map_one]
  · rw [ho.neg_one_pow]; exact ChiralFused.sign_mul_gen ω hω ho h3

theorem sign_add2 : Perm.sign (Equiv.addRight (1 : ZMod 2)) = -1 := by decide
theorem sign_add4 : Perm.sign (Equiv.addRight (1 : ZMod 4)) = -1 := by decide

theorem sign_rot (hF : F = 2 ∨ F = 4) : Perm.sign (rot (F := F) (K := K)) = (-1) ^ Fintype.card K := by
  rw [rot, Equiv.Perm.sign_prodCongrLeft, Finset.prod_const, card_univ]
  congr 1
  rcases hF with rfl | rfl
  · exact sign_add2
  · exact sign_add4

theorem sign_zc (hF : F = 2 ∨ F = 4) (ω : Kˣ) (hω : ∀ a : Kˣ, a ∈ Subgroup.zpowers ω)
    (h3 : 3 ≤ Fintype.card K) : Perm.sign (PartEF.zc (F := F) ω) = 1 := by
  rw [zc_eq, map_mul, sign_rot hF, sign_mwrap, sign_gen ω hω h3, ← pow_add, ← two_mul, pow_mul]
  simp

theorem sign_γ (hF : F = 2 ∨ F = 4) (hr : Odd r) (ω : Kˣ) (hω : ∀ a : Kˣ, a ∈ Subgroup.zpowers ω)
    (h3 : 3 ≤ Fintype.card K) : Perm.sign (PartEF.γ (F := F) (K := K) (r := r) ω) = 1 := by
  show Perm.sign (Perm.sumCongr (PartEF.zc ω) (Equiv.addRight (1 : ZMod r))) = 1
  rw [Perm.sign_sumCongr, sign_zc hF ω hω h3, one_mul]
  apply ChiralLimsup.sign_of_pow_odd hr
  ext z
  rw [PartEF.addRight_pow]
  simp

theorem sign_μ {q : ℕ} (hq : Odd q) {u : (ZMod r)ˣ} (hu : u ^ q = 1) :
    Perm.sign (PartEF.μ (F := F) (K := K) u) = 1 := by
  apply ChiralLimsup.sign_of_pow_odd hq
  rw [← PartEF.μ_pow, hu, PartEF.μ_one]

/-- **`PartEF`'s group is even at F ∈ {2, 4}.** -/
theorem G_even (p : ℕ) [Fact p.Prime] [CharP K p] (hp : Odd p ∨ (p = 2 ∧ 4 ≤ Fintype.card K))
    (hF : F = 2 ∨ F = 4) (hr : Odd r) (ω : Kˣ) (hω : ∀ a : Kˣ, a ∈ Subgroup.zpowers ω)
    (h3 : 3 ≤ Fintype.card K) {U : Subgroup (ZMod r)ˣ} {q : ℕ} (hq : Odd q) (hU : ∀ u ∈ U, u ^ q = 1)
    {g : Perm (PartEF.Pt F K r)} (hg : g ∈ PartEF.G (F := F) (K := K) ω U) : Perm.sign g = 1 := by
  have hle : PartEF.G (F := F) (K := K) ω U ≤ alternatingGroup _ := by
    apply Subgroup.closure_le _ |>.mpr
    rintro x ((⟨t, rfl⟩ | rfl) | ⟨u, hu, rfl⟩)
    · exact sign_trHom p hp t
    · exact sign_γ hF hr ω hω h3
    · exact sign_μ hq (hU u hu)
  exact hle hg

/-! ## Σ₀ for μ\*_chi on the odd classes -/

theorem F0_odd {n : ℕ} (hn : n % 2 = 1) : Sigma.F0 (SigmaHalf.cls n) = 2 ∨ Sigma.F0 (SigmaHalf.cls n) = 4 := by
  have h : (SigmaHalf.cls n).val % 2 = 1 := by
    show (n % 12) % 2 = 1; rw [Nat.mod_mod_of_dvd n (by norm_num)]; exact hn
  have : ∀ a : Fin 12, a.val % 2 = 1 → Sigma.F0 a = 2 ∨ Sigma.F0 a = 4 := by decide
  exact this _ h

/-- **Σ₀'s floor for μ\*_chi on odd n.**  Under the witness hypothesis (either quantifier),
L-eventually odd n have 2·μ\*_chi(n) ≥ ((1 − ε)·C(n mod 12) − κ/n)·n(n − 1). -/
theorem chi_sigma0 {ε : ℝ} (hε1 : ε < 1) {L : Filter ℕ} (hL : L ≤ atTop)
    (H : BCG.Hyp (SigmaHalf.W0 ε) L) :
    ∀ᶠ n in L, n % 2 = 1 → ((1 - ε) * Sigma.capCol (SigmaHalf.cls n) -
      (SigmaHalf.spec0 ε (SigmaHalf.cls n)).kap / n) * (n * (n - 1)) ≤ 2 * (Chiral.muChi n : ℝ) := by
  -- c ≥ 4 eventually: the class block is ≥ xlo·n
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
  filter_upwards [H, hL (SigmaHalf.spec0_eventually hε1), hL hx4] with n hW hl h4 hodd
  obtain ⟨hx, hy⟩ := hl (SigmaHalf.cls n)
  have hg := SigmaHalf.specEps_good (Sigma.F0 (SigmaHalf.cls n)) (Sigma.d0 (SigmaHalf.cls n))
    (ε := ε) (SigmaHalf.F0_pos _) (SigmaHalf.d0_ge _) hε1.le
  obtain ⟨p, b, q, r, hp, hb, hq, hqo, hr, hrp, hrd, hn, hlo, hhi, hco⟩ := hW
  obtain ⟨-, hs⟩ := SigmaHalf.cfg_half (SigmaHalf.spec0 ε (SigmaHalf.cls n)) hg hp hb hq hqo hr hrp
    hrd hn hlo hhi hx hy
  have : Fact p.Prime := ⟨hp⟩
  have : Fact r.Prime := ⟨hr⟩
  have hqr : q ∣ r - 1 := ⟨(SigmaHalf.spec0 ε (SigmaHalf.cls n)).d, by rw [hrd]; simp [Nat.mul_comm]⟩
  have hF : (SigmaHalf.spec0 ε (SigmaHalf.cls n)).F = Sigma.F0 (SigmaHalf.cls n) := rfl
  rw [← SigmaHalf.spec0_tgt ε hε1.le] at *
  have hF24 := F0_odd hodd
  have hF2 : 1 < Sigma.F0 (SigmaHalf.cls n) := by rcases hF24 with h | h <;> omega
  have : Fact (1 < Sigma.F0 (SigmaHalf.cls n)) := ⟨hF2⟩
  have hrF : ¬ r ∣ Sigma.F0 (SigmaHalf.cls n) := by
    intro h
    have := Nat.le_of_dvd (by omega) h
    have hq3 : 3 ≤ q := by
      rcases hq.eq_two_or_odd with h | h
      · omega
      · have := hq.two_le; omega
    have hd2 := SigmaHalf.d0_ge (SigmaHalf.cls n)
    have hrd' : r = Sigma.d0 (SigmaHalf.cls n) * q + 1 := hrd
    rcases hF24 with h' | h' <;> nlinarith
  rw [hF] at hs hn
  set Fv := Sigma.F0 (SigmaHalf.cls n)
  let K := GaloisField p b
  let _ : Fintype K := Fintype.ofFinite K
  have hK : Fintype.card K = p ^ b := by
    rw [← Nat.card_eq_fintype_card]; exact GaloisField.card p b (by omega)
  obtain ⟨ω, U, hω, hU, hch, horb⟩ :=
    PartEF.partE_F (F := Fv) (K := K) (r := r) p q b hK hq hqo hqr hco hrF
  -- parity inputs
  have hc4 : 4 ≤ p ^ b := by
    have := h4 (SigmaHalf.cls n)
    have : (4 : ℝ) ≤ (p ^ b : ℕ) := le_trans this hlo
    exact_mod_cast this
  have hrodd : Odd r := by
    rcases (Fact.out : r.Prime).eq_two_or_odd' with h | h
    · exfalso
      have : n % 2 = (Fv * p ^ b + r) % 2 := by rw [hn]
      rcases hF24 with h' | h' <;> rw [h', h] at this <;> omega
    · exact h
  have hpK : Odd p ∨ (p = 2 ∧ 4 ≤ Fintype.card K) := by
    rcases hp.eq_two_or_odd' with h | h
    · exact Or.inr ⟨h, by rw [hK]; exact hc4⟩
    · exact Or.inl h
  have hqodd : Odd q := Nat.odd_iff.mpr hqo
  have heven := fun g (hg : g ∈ PartEF.G (F := Fv) (K := K) (r := r) ω U) =>
    G_even (F := Fv) p hpK hF24 hrodd ω hω (by rw [hK]; omega) hqodd hU hg
  have hX : Fintype.card (PartEF.Pt Fv K r) = n := by
    rw [Fintype.card_sum, Fintype.card_prod, ZMod.card, ZMod.card, hK]; exact hn.symm
  have hm := ChiralLimsup.muChi_ge (PartEF.G (F := Fv) (K := K) (r := r) ω U)
    ⟨p, q, hp, hq, hch⟩ heven (by rw [hX, hn]; rcases hF24 with h | h <;> rw [h] <;> omega)
    (fun a b hab => horb _ (by simpa using hab))
  rw [hX] at hm
  have : ((SigmaHalf.cfg p q Fv (p ^ b) r).safe : ℝ) ≤ Chiral.muChi n := by exact_mod_cast hm
  linarith

/-! ## The limit statements -/

theorem odd_of_cls {i : Fin 12} (hi : i.val % 2 = 1) {n : ℕ} (hn : n ∈ cls i) : n % 2 = 1 := by
  obtain ⟨-, hc⟩ := hn
  have := congrArg Fin.val hc
  simp only [SigmaHalf.cls] at this
  rw [← this] at hi
  rwa [Nat.mod_mod_of_dvd n (by norm_num)] at hi

theorem lower_step_chi {L : Filter ℕ} (hL : L ≤ atTop) (i : Fin 12) (hi : i.val % 2 = 1) {c' : ℝ}
    (hc0 : 0 ≤ c') (hc : c' < Sigma.capCol i)
    (H : BCG.Hyp (SigmaHalf.W0 ((Sigma.capCol i - c') / (2 * Sigma.capCol i))) L) :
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
  filter_upwards [chi_sigma0 hε1 hL H, hL hk, hL (eventually_ge_atTop 2)] with n hmu hkn hn2 hS
  have hodd := odd_of_cls hi hS
  have hmu := hmu hodd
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

/-- **ess lim inf δ_chi ≥ C_i on each odd class**, under (BCG-AA). -/
theorem ess_liminf_ge (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) BCG.almostAll)
    (i : Fin 12) (hi : i.val % 2 = 1) : EssLiminfGe (cls i) LimitForms.deltaChi (Sigma.capCol i) := by
  intro c' hc
  rcases lt_or_ge c' 0 with h0 | h0
  · exact Eventually.of_forall fun n _ => h0.le.trans (by unfold LimitForms.deltaChi; positivity)
  · have hC : 0 < Sigma.capCol i := lt_of_le_of_lt h0 hc
    have hε0 : 0 < (Sigma.capCol i - c') / (2 * Sigma.capCol i) := by apply div_pos <;> linarith
    have hε1 : (Sigma.capCol i - c') / (2 * Sigma.capCol i) < 1 := by
      rw [div_lt_one (by positivity)]; linarith
    exact densityOne_le_almostAll (lower_step_chi BCG.atTop_le_almostAll i hi h0 hc (H _ hε0 hε1))

/-- **lim inf δ_chi ≥ C_i on each odd class**, under (BCG-AL). -/
theorem liminf_ge (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) atTop)
    (i : Fin 12) (hi : i.val % 2 = 1) : LiminfGe (cls i) LimitForms.deltaChi (Sigma.capCol i) := by
  intro c' hc
  rcases lt_or_ge c' 0 with h0 | h0
  · exact Eventually.of_forall fun n _ => h0.le.trans (by unfold LimitForms.deltaChi; positivity)
  · have hC : 0 < Sigma.capCol i := lt_of_le_of_lt h0 hc
    have hε0 : 0 < (Sigma.capCol i - c') / (2 * Sigma.capCol i) := by apply div_pos <;> linarith
    have hε1 : (Sigma.capCol i - c') / (2 * Sigma.capCol i) < 1 := by
      rw [div_lt_one (by positivity)]; linarith
    exact lower_step_chi le_rfl i hi h0 hc (H _ hε0 hε1)

/-- **ess lim δ_chi = C_i on each odd class**, under (BCG-AA), the upper half given `HypHuppert`. -/
theorem ess_lim (HH : Part0Fr.HypHuppert)
    (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) BCG.almostAll)
    (i : Fin 12) (hi : i.val % 2 = 1) :
    EssLiminfGe (cls i) LimitForms.deltaChi (Sigma.capCol i) ∧
    EssUpperA.EssLimsupLe (cls i) LimitForms.deltaChi (Sigma.capCol i) :=
  ⟨ess_liminf_ge H i hi, (LimitForms.chi_slots HH i).1⟩

end ChiralOdd
