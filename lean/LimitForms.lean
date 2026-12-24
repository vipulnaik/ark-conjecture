import EscCount

/-!
# `orbital-evasiveness-notes.md` §§12.1–12.2 in Lean: the limit statements as the exposition states them

`EssLimits` and `EssUpperAssembly` give each slot as a one-sided bound (`EssLiminfGe`,
`LiminfGe`, `EssLimsupLe`).  This file adds the other sides and assembles the equalities.

* `EssLiminfLe S f c` — ess lim inf of f on S is ≤ c: no c' > c is an ess lower bound.
  `LiminfLe`, `EssLimsupGe` likewise.
* `cls_meets` — **every residue class meets every density-one set**.  The class has density
  1/12, so a density-one set cannot avoid it.  This is what turns an upper row into an upper
  bound on the lower limits.
* Per class i, given `HypHuppert` (Huppert's theorem, a hypothesis only because it is not in
  Mathlib): `ess_liminf_le`, `liminf_le` (≤ C_i), so `ess_liminf_eq` (= C_i under (BCG-AA))
  and `liminf_eq` (= C_i under (BCG-AL)).
* Across classes: `ess_liminf_all_eq` (= 7 − 4√3 under (BCG-AA)) and `no_overall_ess_lim`
  (ess lim inf = 7 − 4√3 < 1/4 ≤ ess lim sup, so there is no overall ess lim).
-/

namespace LimitForms
open Filter Topology EssLimits

/-- ess lim inf of f on S is ≤ c. -/
def EssLiminfLe (S : Set ℕ) (f : ℕ → ℝ) (c : ℝ) : Prop := ∀ c' > c, ¬ EssLiminfGe S f c'

/-- lim inf of f on S is ≤ c. -/
def LiminfLe (S : Set ℕ) (f : ℕ → ℝ) (c : ℝ) : Prop := ∀ c' > c, ¬ LiminfGe S f c'

/-- ess lim sup of f on S is ≥ c. -/
def EssLimsupGe (S : Set ℕ) (f : ℕ → ℝ) (c : ℝ) : Prop :=
  ∀ c' < c, ¬ EssUpperA.EssLimsupLe S f c'

/-! ## Every class meets every density-one set -/

open Classical in
/-- The class S_i contains at least (x − 35)/12 numbers up to x. -/
theorem cls_count (i : Fin 12) (x : ℕ) :
    x / 12 - 2 ≤ ((Finset.range (x + 1)).filter (· ∈ cls i)).card := by
  classical
  set f : ℕ → ℕ := fun k => 12 * (k + 1) + i.val
  have hinj : Function.Injective f := fun a b h => by simp only [f] at h; omega
  have hsub : (Finset.range (x / 12 - 2)).image f ⊆ (Finset.range (x + 1)).filter (· ∈ cls i) := by
    intro n hn
    obtain ⟨k, hk, rfl⟩ := Finset.mem_image.mp hn
    simp only [Finset.mem_range] at hk
    have hi := i.isLt
    refine Finset.mem_filter.mpr ⟨Finset.mem_range.mpr (by simp only [f]; omega), ?_⟩
    refine ⟨by simp only [f]; omega, Fin.ext ?_⟩
    simp only [SigmaHalf.cls, f]
    omega
  calc x / 12 - 2 = ((Finset.range (x / 12 - 2)).image f).card := by
        rw [Finset.card_image_of_injective _ hinj, Finset.card_range]
    _ ≤ _ := Finset.card_le_card hsub

/-- **Every residue class meets every density-one set.** -/
theorem cls_meets (i : Fin 12) {s : Set ℕ} (hs : s ∈ densityOne) : ∃ n ∈ cls i, n ∈ s := by
  classical
  by_contra hno
  push Not at hno
  have hT : Tendsto (fun x : ℕ => (BCG.exc s x : ℝ) / (x + 1)) atTop (𝓝 0) := hs
  have hev := (hT.eventually (gt_mem_nhds (show (0 : ℝ) < 1 / 24 by norm_num)))
  obtain ⟨N, hN⟩ := eventually_atTop.mp hev
  set x := max N 100
  have h1 := hN x (le_max_left _ _)
  have hx : 100 ≤ x := le_max_right _ _
  have hsub : (Finset.range (x + 1)).filter (· ∈ cls i) ⊆ (Finset.range (x + 1)).filter (· ∉ s) :=
    fun n hn => by
      simp only [Finset.mem_filter] at hn ⊢
      exact ⟨hn.1, hno n hn.2⟩
  have hc : x / 12 - 2 ≤ BCG.exc s x := (cls_count i x).trans (Finset.card_le_card hsub)
  have hc' : ((x : ℝ) - 35) / 12 ≤ BCG.exc s x := by
    have h12 : x - 35 ≤ 12 * (x / 12 - 2) := by omega
    have : ((x - 35 : ℕ) : ℝ) ≤ 12 * ((x / 12 - 2 : ℕ) : ℝ) := by exact_mod_cast h12
    have hcr : ((x / 12 - 2 : ℕ) : ℝ) ≤ BCG.exc s x := by exact_mod_cast hc
    have hsub' : ((x - 35 : ℕ) : ℝ) = (x : ℝ) - 35 := by
      rw [Nat.cast_sub (by omega)]; norm_num
    rw [hsub'] at this; linarith
  have hxr : (100 : ℝ) ≤ x := by exact_mod_cast hx
  rw [div_lt_iff₀ (by positivity)] at h1
  nlinarith

/-! ## The per-class equalities -/

/-- **An upper row bounds the ess lim inf**: on a class, ess lim sup ≤ c gives ess lim inf ≤ c. -/
theorem essLiminfLe_of_limsup {i : Fin 12} {f : ℕ → ℝ} {c : ℝ}
    (h : EssUpperA.EssLimsupLe (cls i) f c) : EssLiminfLe (cls i) f c := by
  intro c' hc' hge
  have hm : c < (c + c') / 2 := by linarith
  have h1 := h _ hm
  have h2 := hge ((c + c') / 2 + (c' - c) / 4) (by linarith)
  obtain ⟨n, hn, hns⟩ := cls_meets i (Filter.inter_mem h1 h2)
  have a := hns.1 hn
  have b := hns.2 hn
  linarith

/-- ess lim inf ≤ c gives lim inf ≤ c. -/
theorem liminfLe_of_ess {S : Set ℕ} {f : ℕ → ℝ} {c : ℝ} (h : EssLiminfLe S f c) :
    LiminfLe S f c := fun c' hc' hge => h c' hc' hge.ess

/-- **ess lim inf δ ≤ C_i on every class**, given `HypHuppert`. -/
theorem ess_liminf_le (HH : Part0Fr.HypHuppert) (i : Fin 12) :
    EssLiminfLe (cls i) delta (Sigma.capCol i) :=
  essLiminfLe_of_limsup (EscCount.ess_limsup_le' HH i)

/-- **lim inf δ ≤ C_i on every class**, given `HypHuppert`. -/
theorem liminf_le (HH : Part0Fr.HypHuppert) (i : Fin 12) :
    LiminfLe (cls i) delta (Sigma.capCol i) :=
  liminfLe_of_ess (ess_liminf_le HH i)

/-- **ess lim inf δ = C_i on every class under (BCG-AA)**, given `HypHuppert`. -/
theorem ess_liminf_eq (HH : Part0Fr.HypHuppert)
    (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) BCG.almostAll) (i : Fin 12) :
    EssLiminfGe (cls i) delta (Sigma.capCol i) ∧ EssLiminfLe (cls i) delta (Sigma.capCol i) :=
  ⟨ess_liminf_ge H i, ess_liminf_le HH i⟩

/-- **lim inf δ = C_i on every class under (BCG-AL)**, given `HypHuppert`. -/
theorem liminf_eq (HH : Part0Fr.HypHuppert)
    (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) atTop) (i : Fin 12) :
    LiminfGe (cls i) delta (Sigma.capCol i) ∧ LiminfLe (cls i) delta (Sigma.capCol i) :=
  ⟨liminf_ge H i, liminf_le HH i⟩

/-! ## Across classes -/

theorem essLiminfGe_mono {S T : Set ℕ} {f : ℕ → ℝ} {c : ℝ} (hST : S ⊆ T)
    (h : EssLiminfGe T f c) : EssLiminfGe S f c := fun c' hc' => by
  filter_upwards [h c' hc'] with n hn hS using hn (hST hS)

theorem essLimsupLe_mono {S T : Set ℕ} {f : ℕ → ℝ} {c : ℝ} (hST : S ⊆ T)
    (h : EssUpperA.EssLimsupLe T f c) : EssUpperA.EssLimsupLe S f c := fun c' hc' => by
  filter_upwards [h c' hc'] with n hn hS using hn (hST hS)

theorem cls_sub_all (i : Fin 12) : cls i ⊆ {n | 6 ≤ n} := fun _ hn => hn.1

/-- **Over all n ≥ 6, ess lim inf δ = 7 − 4√3 under (BCG-AA)**, given `HypHuppert`. -/
theorem ess_liminf_all_eq (HH : Part0Fr.HypHuppert)
    (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) BCG.almostAll) :
    EssLiminfGe {n | 6 ≤ n} delta (7 - 4 * √3) ∧ EssLiminfLe {n | 6 ≤ n} delta (7 - 4 * √3) := by
  refine ⟨ess_liminf_ge_all H, fun c' hc' hge => ?_⟩
  have := ess_liminf_le HH 11 c' (by rw [capCol_11]; exact hc')
  exact this (essLiminfGe_mono (cls_sub_all 11) hge)

/-- **Over all n ≥ 6, lim inf δ = 7 − 4√3 under (BCG-AL)**, given `HypHuppert`. -/
theorem liminf_all_eq (HH : Part0Fr.HypHuppert)
    (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) atTop) :
    LiminfGe {n | 6 ≤ n} delta (7 - 4 * √3) ∧ LiminfLe {n | 6 ≤ n} delta (7 - 4 * √3) := by
  refine ⟨liminf_ge_all H, fun c' hc' hge => ?_⟩
  have := ess_liminf_le HH 11 c' (by rw [capCol_11]; exact hc')
  exact this (essLiminfGe_mono (cls_sub_all 11) hge.ess)

/-- **No overall ess lim**, under (BCG-AA) and `HypHuppert`: the ess lim sup over all n ≥ 6 is
at least C_0 = 1/4, above the ess lim inf 7 − 4√3. -/
theorem no_overall_ess_lim (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) BCG.almostAll) :
    EssLimsupGe {n | 6 ≤ n} delta (1 / 4) ∧ 7 - 4 * √3 < (1 / 4 : ℝ) := by
  refine ⟨fun c' hc' hle => ?_, ?_⟩
  · have hlo := ess_liminf_ge H 0
    have hC0 : Sigma.capCol 0 = 1 / 4 := by simp [Sigma.capCol]
    rw [hC0] at hlo
    have h1 := essLimsupLe_mono (cls_sub_all 0) hle
    exact essLiminfLe_of_limsup h1 (1 / 4) hc' hlo
  · have h3 : (1.7 : ℝ) < √3 := by
      rw [show (1.7 : ℝ) = √(1.7 ^ 2) by rw [Real.sqrt_sq (by norm_num)]]
      exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
    linarith

/-! ## Exponent constants from coefficient constants -/

/-- The exponent statistic log μ\*(n) / log C(n,2). -/
noncomputable def expo (n : ℕ) : ℝ := Real.log (Part0Mu.muStar n) / Real.log (ArkCore.pairs n)

theorem pairs_tendsto : Tendsto (fun n : ℕ => (ArkCore.pairs n : ℝ)) atTop atTop := by
  have hnat : Tendsto ArkCore.pairs atTop atTop := by
    refine tendsto_atTop_mono (fun n => ?_) (tendsto_sub_atTop_nat 1)
    show n - 1 ≤ ArkCore.pairs n
    unfold ArkCore.pairs
    rcases Nat.lt_or_ge n 2 with h | h
    · omega
    · rw [Nat.le_div_iff_mul_le (by norm_num)]
      have : 1 ≤ n - 1 := by omega
      calc (n - 1) * 2 ≤ (n - 1) * n := Nat.mul_le_mul_left _ h
        _ = n * (n - 1) := by ring
  exact tendsto_natCast_atTop_atTop.comp hnat

/-- **A positive coefficient lower limit forces exponent lower limit 1.** If δ ≥ c > 0 on a
filter finer than `atTop`, then log μ\*/log C(n,2) ≥ c' eventually, for every c' < 1. -/
theorem expo_ge_of_delta {L : Filter ℕ} (hL : L ≤ atTop) {S : Set ℕ} {c : ℝ} (hc : 0 < c)
    (h : ∀ᶠ n in L, n ∈ S → c ≤ delta n) (c' : ℝ) (hc' : c' < 1) :
    ∀ᶠ n in L, n ∈ S → c' ≤ expo n := by
  have hP := pairs_tendsto
  have hlog := Real.tendsto_log_atTop.comp hP
  have hbig : ∀ᶠ n in atTop, (1 - c') * Real.log (ArkCore.pairs n) ≥ -Real.log c ∧
      1 < Real.log (ArkCore.pairs n) := by
    have h1 := hlog.eventually (eventually_ge_atTop ((-Real.log c) / (1 - c')))
    have h2 := hlog.eventually (eventually_gt_atTop 1)
    filter_upwards [h1, h2] with n hn hn2
    simp only [Function.comp_apply] at hn hn2
    refine ⟨?_, hn2⟩
    have h1c : 0 < 1 - c' := by linarith
    have := (div_le_iff₀ h1c).mp hn
    linarith
  filter_upwards [h, hL hbig] with n hn hb hS
  obtain ⟨hb1, hb2⟩ := hb
  have hd := hn hS
  have hp : (0 : ℝ) < ArkCore.pairs n := by
    rcases Nat.eq_zero_or_pos (ArkCore.pairs n) with h0 | h0
    · rw [h0] at hb2; simp at hb2; linarith
    · exact_mod_cast h0
  have hmu : c * ArkCore.pairs n ≤ Part0Mu.muStar n := by
    unfold delta at hd; rwa [le_div_iff₀ hp] at hd
  have hmu0 : 0 < (Part0Mu.muStar n : ℝ) := lt_of_lt_of_le (by positivity) hmu
  have hl : Real.log c + Real.log (ArkCore.pairs n) ≤ Real.log (Part0Mu.muStar n) := by
    rw [← Real.log_mul hc.ne' hp.ne']; exact Real.log_le_log (by positivity) hmu
  unfold expo
  rw [le_div_iff₀ (by linarith)]
  nlinarith

/-- **AA-exp = 1 in its lower slot under (BCG-AA)**: ess lim inf of log μ\*/log C(n,2) ≥ 1. -/
theorem ess_expo_ge (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) BCG.almostAll) :
    EssLiminfGe {n | 6 ≤ n} expo 1 := by
  intro c' hc'
  have hpos : (0 : ℝ) < (7 - 4 * √3) / 2 := by
    have : √3 < 7 / 4 := by
      rw [show (7 / 4 : ℝ) = √((7 / 4) ^ 2) by rw [Real.sqrt_sq (by norm_num)]]
      exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
    linarith
  have h := ess_liminf_ge_all H ((7 - 4 * √3) / 2) (by linarith)
  exact expo_ge_of_delta densityOne_le_atTop hpos h c' hc'

/-- **AL-exp = 1 in its lower slot under (BCG-AL)**: lim inf of log μ\*/log C(n,2) ≥ 1. -/
theorem expo_ge (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) atTop) :
    LiminfGe {n | 6 ≤ n} expo 1 := by
  intro c' hc'
  have hpos : (0 : ℝ) < (7 - 4 * √3) / 2 := by
    have : √3 < 7 / 4 := by
      rw [show (7 / 4 : ℝ) = √((7 / 4) ^ 2) by rw [Real.sqrt_sq (by norm_num)]]
      exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
    linarith
  have h := liminf_ge_all H ((7 - 4 * √3) / 2) (by linarith)
  exact expo_ge_of_delta le_rfl hpos h c' hc'

end LimitForms
