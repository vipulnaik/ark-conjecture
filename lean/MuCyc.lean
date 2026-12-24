/-
# `MuCyc.lean` — μ\*_cyc in limit language (`threshold-beyond-mu.md` §11, the μ\*_cyc row)

δ_cyc(n) = μ\*_cyc(n)/C(n,2) (`deltaCyc`), on the parity classes n ≥ 6 even / odd (`Par 0`,
`Par 1`), with δ_cyc = 1/4 on even n and 3 − 2√2 on odd n (`capPar`).

* `delta_le_deltaCyc` — δ ≤ δ_cyc, from `CycDef.muStar_le_muCyc`.
* `ess_liminf_ge` — **ess lim inf δ_cyc ≥ δ_cyc per parity**, under the threshold witness for
  almost all n (Proposition L, via `Threshold.muCyc_ge`); `liminf_ge` under the all-large-n form.
* `limsup_eq_one` — **lim sup δ_cyc = 1 on both parities**, unconditionally (prime powers).
* Not here: the ess lim sup ≤ δ_cyc (§4's counting ceiling), which is not formalised.
-/
import Threshold
import LimsupForms

set_option linter.unusedSectionVars false

namespace MuCyc
open Filter EssLimits Threshold Real

/-- δ_cyc(n) = μ\*_cyc(n)/C(n,2). -/
noncomputable def deltaCyc (n : ℕ) : ℝ := (CycDef.muCyc n : ℝ) / (ArkCore.pairs n : ℝ)

/-- The parity classes, n ≥ 6. -/
def Par (e : ℕ) : Set ℕ := {n | 6 ≤ n ∧ n % 2 = e}

/-- The cyclic-rung constants: 1/4 on even n, 3 − 2√2 on odd n. -/
noncomputable def capPar (e : ℕ) : ℝ := if e = 0 then 1 / 4 else 3 - 2 * √2

theorem deltaCyc_nonneg (n : ℕ) : 0 ≤ deltaCyc n := by unfold deltaCyc; positivity

theorem delta_le_deltaCyc (n : ℕ) : delta n ≤ deltaCyc n := by
  unfold delta deltaCyc
  apply div_le_div_of_nonneg_right _ (by positivity)
  exact_mod_cast CycDef.muStar_le_muCyc n

theorem deltaCyc_le_one (n : ℕ) : deltaCyc n ≤ 1 := by
  unfold deltaCyc
  rcases Nat.eq_zero_or_pos (ArkCore.pairs n) with h | h
  · simp [h]
  · rw [div_le_one (by exact_mod_cast h)]
    have := CycDef.bddCyc n
    have hle : CycDef.muCyc n ≤ ArkCore.pairs n := csSup_le' (by
      rintro m ⟨Γ, -, hm⟩
      have := CycDef.cycVal_le Γ hm
      rwa [Fintype.card_fin] at this)
    exact_mod_cast hle

theorem FT_eq (a : Fin 12) : FT a = if a.val % 2 = 0 then 1 else 2 := by
  fin_cases a <;> rfl

theorem capT_cls (n : ℕ) : capT (SigmaHalf.cls n) = capPar (n % 2) := by
  have h2 : (n % 12) % 2 = n % 2 := Nat.mod_mod_of_dvd n (by norm_num)
  have hF := FT_eq (SigmaHalf.cls n)
  have hv : (SigmaHalf.cls n).val = n % 12 := rfl
  rw [hv, h2] at hF
  unfold capPar
  rcases Nat.mod_two_eq_zero_or_one n with h | h
  · rw [h] at hF ⊢; simp only [ite_true] at hF ⊢; exact capT_even _ hF
  · rw [h] at hF ⊢; simp only [one_ne_zero, ite_false] at hF ⊢; exact capT_odd _ hF

theorem capPar_pos (e : ℕ) : 0 < capPar e := by
  unfold capPar
  split_ifs
  · norm_num
  · have : √2 < 3 / 2 := by
      rw [sqrt_lt' (by norm_num)]; norm_num
    linarith

/-- The step: for c' < δ_cyc(e), L-eventually on the parity class, c' ≤ δ_cyc(n). -/
theorem cyc_step {L : Filter ℕ} (hL : L ≤ atTop) (e : ℕ) {c' : ℝ} (hc0 : 0 ≤ c')
    (hc : c' < capPar e)
    (H : BCG.Hyp (WT ((capPar e - c') / (2 * capPar e))) L) :
    ∀ᶠ n in L, n ∈ Par e → c' ≤ deltaCyc n := by
  set C := capPar e
  have hC : 0 < C := capPar_pos e
  set ε := (C - c') / (2 * C)
  have hε1 : ε < 1 := by
    rw [div_lt_one (by positivity)]; linarith
  have h1ε : (1 - ε) * C = (C + c') / 2 := by
    simp only [ε]; field_simp; ring
  have hk : ∀ᶠ n : ℕ in atTop, ∀ a : Fin 12, (specT ε a).kap / n ≤ (C - c') / 2 := by
    rw [eventually_all]
    intro a
    exact (tendsto_const_div_atTop_nhds_zero_nat _).eventually (ge_mem_nhds (by linarith))
  filter_upwards [muCyc_ge hε1 hL H, hL hk, hL (eventually_ge_atTop 2)] with n hmu hkn hn2 hS
  obtain ⟨-, hpar⟩ := hS
  rw [capT_cls, hpar] at hmu
  have hp : 0 < (ArkCore.pairs n : ℝ) := by
    have := ArkCore.pairs_mono hn2
    have h2 : ArkCore.pairs 2 = 1 := by decide
    exact_mod_cast (show 0 < ArkCore.pairs n by omega)
  rw [two_pairs_real n (by omega)] at hmu
  unfold deltaCyc
  rw [le_div_iff₀ hp]
  have : c' ≤ (1 - ε) * C - (specT ε (SigmaHalf.cls n)).kap / n := by
    rw [h1ε]; have := hkn (SigmaHalf.cls n); linarith
  nlinarith

/-- **ess lim inf δ_cyc ≥ δ_cyc on each parity class**, under the threshold witness for almost
all n (`threshold-beyond-mu.md` Proposition L; the hypothesis is (BH-SW)'s). -/
theorem ess_liminf_ge (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (WT ε) BCG.almostAll) (e : ℕ) :
    EssLiminfGe (Par e) deltaCyc (capPar e) := by
  intro c' hc
  rcases lt_or_ge c' 0 with h0 | h0
  · exact Eventually.of_forall fun n _ => h0.le.trans (deltaCyc_nonneg n)
  · have hC := capPar_pos e
    have hε0 : 0 < (capPar e - c') / (2 * capPar e) := by apply div_pos <;> linarith
    have hε1 : (capPar e - c') / (2 * capPar e) < 1 := by
      rw [div_lt_one (by positivity)]; linarith
    exact densityOne_le_almostAll (cyc_step BCG.atTop_le_almostAll e h0 hc (H _ hε0 hε1))

/-- **lim inf δ_cyc ≥ δ_cyc on each parity class**, under the all-large-n threshold witness. -/
theorem liminf_ge (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (WT ε) atTop) (e : ℕ) :
    LiminfGe (Par e) deltaCyc (capPar e) := by
  intro c' hc
  rcases lt_or_ge c' 0 with h0 | h0
  · exact Eventually.of_forall fun n _ => h0.le.trans (deltaCyc_nonneg n)
  · have hC := capPar_pos e
    have hε0 : 0 < (capPar e - c') / (2 * capPar e) := by apply div_pos <;> linarith
    have hε1 : (capPar e - c') / (2 * capPar e) < 1 := by
      rw [div_lt_one (by positivity)]; linarith
    exact cyc_step le_rfl e h0 hc (H _ hε0 hε1)

/-! ## lim sup = 1 -/

theorem limsupGe_mono {S : Set ℕ} {f g : ℕ → ℝ} {c : ℝ} (hfg : ∀ n, f n ≤ g n)
    (h : LimsupForms.LimsupGe S f c) : LimsupForms.LimsupGe S g c := by
  intro c' hc' N
  obtain ⟨n, hn, hS, hf⟩ := h c' hc' N
  exact ⟨n, hn, hS, hf.trans (hfg n)⟩

theorem fam_par (e : ℕ) (he : e < 2) :
    ∀ N : ℕ, ∃ Q, IsPrimePow Q ∧ N ≤ 1 * Q ∧ 1 * Q ∈ Par e := by
  intro N
  rcases (by omega : e = 0 ∨ e = 1) with rfl | rfl
  · refine ⟨2 ^ (N + 3), (Nat.prime_two.isPrimePow).pow (by omega), ?_, ?_, ?_⟩
    · have := Nat.lt_two_pow_self (n := N); rw [one_mul]
      calc N ≤ 2 ^ N := this.le
        _ ≤ 2 ^ (N + 3) := Nat.pow_le_pow_right (by norm_num) (by omega)
    · rw [one_mul]
      calc 6 ≤ 2 ^ 3 := by norm_num
        _ ≤ 2 ^ (N + 3) := Nat.pow_le_pow_right (by norm_num) (by omega)
    · rw [one_mul, pow_succ]; simp
  · obtain ⟨p, hpN, hp⟩ := Nat.exists_infinite_primes (N + 7)
    refine ⟨p, hp.isPrimePow, by omega, by omega, ?_⟩
    rw [one_mul]
    rcases hp.eq_two_or_odd with h | h
    · omega
    · exact h

/-- **lim sup δ_cyc = 1 on each parity class**, unconditionally: δ_cyc ≥ δ, and δ → 1 along prime
powers (`LimsupForms.limsupGe_of_family`); δ_cyc ≤ 1 always. -/
theorem limsup_eq_one (e : ℕ) (he : e < 2) :
    LimsupForms.LimsupGe (Par e) deltaCyc 1 ∧ LimsupForms.LimsupLe (Par e) deltaCyc 1 := by
  refine ⟨?_, fun c' hc' => Eventually.of_forall fun n _ => (deltaCyc_le_one n).trans hc'.le⟩
  have := LimsupForms.limsupGe_of_family (S := Par e) (le_refl 1) (fam_par e he)
  rw [Nat.cast_one, div_one] at this
  exact limsupGe_mono delta_le_deltaCyc this

end MuCyc
