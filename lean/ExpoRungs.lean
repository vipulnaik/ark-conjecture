import PartEF
import PartEMu
import LimitForms
import LimsupForms
import EssUpperAssembly

/-!
# The exponent slots under named analytic hypotheses

`orbital-evasiveness-notes.md` §12's exponent table: AL-exp ≥ 5/8 unconditionally, ≥ 3/4 under
Chowla, AA-exp ≥ 0.8395 (Baker–Harman with Li's 0.679), and = 1 given the claimed PD(1) law or
Bhargava's count. Each comes from a rung of `arithmetic-of-density.md` §3.6: a decomposition
n = F·p + r with p, q, r prime, q ∣ r − 1, the matching part of size about n and the foreign
block about n, with p ≥ n^θ and q ≥ n^θ up to constants. The number theory that supplies such a
decomposition (Bombieri–Vinogradov, Chowla, Baker–Harman, Shparlinski's Theorem 2 with
Balog–Sárközy, PD Thm 3.1) is outside Mathlib, so it enters as the named hypothesis `HypRung θ L`.

What is proved here: a decomposition realises μ\*(n) ≥ n^{1+θ}/(4A²) (`mu_ge`, through
`PartEF.partE_F_exists`, the fused class F·𝔽_p beside the foreign block r); hence the exponent's
lower limit along L is ≥ (1 + θ)/2 (`expo_ge_rung`); the exponent is ≤ 1 always (`expo_le_one`);
so "every θ < 1 almost everywhere" gives ess lim exponent = 1 (`ess_lim_one`).

The coherence conditions r ∤ p − 1 and r ∤ F are part of the hypothesis: the group needs them
(`shparlinski-constants.md` §9 notes that Shparlinski's §2.2 does not state them).
-/

open Filter Real

namespace ExpoRungs

open EssLimits

/-- A **θ-rung decomposition** of n with constant A: n = F·p + r, F ≥ 2, p, q, r prime, q odd,
q ∣ r − 1, coherence r ∤ p − 1 and r ∤ F, and the sizes F·p ≥ n/A, r ≥ n/A, p ≥ n^θ/A,
q ≥ n^θ/A. -/
def Decomp (θ A : ℝ) (n : ℕ) : Prop :=
  ∃ F p q r : ℕ, 2 ≤ F ∧ p.Prime ∧ q.Prime ∧ r.Prime ∧ q % 2 = 1 ∧ q ∣ r - 1 ∧ ¬ r ∣ p - 1 ∧
    ¬ r ∣ F ∧ n = F * p + r ∧ (n : ℝ) / A ≤ F * p ∧ (n : ℝ) / A ≤ r ∧ (n : ℝ) ^ θ / A ≤ p ∧
    (n : ℝ) ^ θ / A ≤ q

/-- **(Rung θ along L)**, the named analytic hypothesis: along L, n has a θ-rung decomposition
with one constant A. Instances (`arithmetic-of-density.md` §3.6): θ = 1/4 along `atTop`
(Shparlinski's Thm 1 from Bombieri–Vinogradov); θ = 1/2 along `atTop` (Chowla, BBKN); θ = 0.679
along `densityOne` (Baker–Harman with Li, through Shparlinski's Thm 2); every θ < 1 along
`densityOne` (Elliott–Halberstam, the claimed PD(1) law, or Bhargava's count — unrefereed). -/
structure HypRung (θ : ℝ) (L : Filter ℕ) : Prop where
  ex : ∃ A : ℝ, 1 ≤ A ∧ ∀ᶠ n in L, Decomp θ A n

/-! ## A decomposition realises μ\* ≥ n^{1+θ}/(4A²) -/

theorem rpow_le_self {n : ℝ} (hn : 1 ≤ n) {θ : ℝ} (hθ : θ ≤ 1) : n ^ θ ≤ n := by
  calc n ^ θ ≤ n ^ (1 : ℝ) := Real.rpow_le_rpow_of_exponent_le hn hθ
    _ = n := Real.rpow_one n

theorem mu_ge {θ A : ℝ} (hθ1 : θ ≤ 1) (hA : 1 ≤ A) {n : ℕ} (hn : 1 ≤ n) (h : Decomp θ A n) :
    (n : ℝ) ^ (1 + θ) / (4 * A ^ 2) ≤ Part0Mu.muStar n := by
  obtain ⟨F, p, q, r, hF, hp, hq, hr, hqo, hqr, hrp, hrF, hnd, hFp, hrn, hpn, hqn⟩ := h
  have : Fact p.Prime := ⟨hp⟩
  have : Fact r.Prime := ⟨hr⟩
  have : Fact (1 < F) := ⟨by omega⟩
  obtain ⟨X, _, _, G, hX, ⟨ch⟩, horb⟩ := PartEF.partE_F_exists (F := F) (r := r) p q 1
    one_ne_zero hq hqo hqr (by rwa [pow_one]) hrF
  have hX2 : 2 ≤ Fintype.card X := by rw [hX]; have := hr.two_le; nlinarith
  have hmu := PartEMu.mu_ge G hp hq ch hX2 horb
  rw [hX, pow_one, ← hnd] at hmu
  set b : ℝ := (n : ℝ) ^ (1 + θ) / (4 * A ^ 2) with hb
  have hn1 : (1 : ℝ) ≤ n := by exact_mod_cast hn
  have hn0 : (0 : ℝ) < n := by linarith
  have hA0 : 0 < A := by linarith
  have hsplit : (n : ℝ) ^ (1 + θ) = n * n ^ θ := by
    rw [Real.rpow_add hn0, Real.rpow_one]
  have hθn : (n : ℝ) ^ θ ≤ n := rpow_le_self hn1 hθ1
  have hθ0 : 0 ≤ (n : ℝ) ^ θ := Real.rpow_nonneg hn0.le θ
  -- b ≤ (n/A)·(n^θ/A)/4 and b ≤ (n/A)²/4
  have hb1 : b = (n / A) * (n ^ θ / A) / 4 := by rw [hb, hsplit]; field_simp
  have hb2 : b ≤ (n / A) * (n / A) / 4 := by
    rw [hb1]; have : 0 ≤ n / A := by positivity
    have : n ^ θ / A ≤ n / A := div_le_div_of_nonneg_right hθn hA0.le
    nlinarith
  have hnA : 0 ≤ (n : ℝ) / A := by positivity
  have hnθA : 0 ≤ (n : ℝ) ^ θ / A := by positivity
  have hp2 : (2 : ℝ) ≤ p := by exact_mod_cast hp.two_le
  have hr2 : (2 : ℝ) ≤ r := by exact_mod_cast hr.two_le
  have hF2 : (2 : ℝ) ≤ F := by exact_mod_cast hF
  have hq1 : (1 : ℝ) ≤ q := by exact_mod_cast hq.one_lt.le
  -- every orbital term is ≥ b
  have key : ∀ y ∈ (SigmaHalf.cfg p q F p r).parts.flatMap E6.CPart.safeTerms ++
      E6.crossN (SigmaHalf.cfg p q F p r).sizes, ⌈b⌉₊ ≤ y := by
    intro y hy
    apply Nat.ceil_le.mpr
    have hF2' : 2 ≤ F := hF
    simp only [SigmaHalf.cfg, E6.Config.sizes, List.map, E6.CPart.sizeC, List.flatMap_cons,
      List.flatMap_nil, E6.CPart.safeTerms, E6.CPart.toPart, E5Assembly.Part.terms, hF2', ite_true,
      E6.crossN, List.append_nil, List.mem_append, List.mem_cons, List.mem_singleton,
      List.not_mem_nil, or_false, List.map_nil] at hy
    rcases hy with ((hy | hy) | hy) | hy
    · -- F·C(p,2)
      subst hy
      have h2 := two_pairs_real p hp.one_lt.le
      have hpp : (p : ℝ) / 2 ≤ p - 1 := by linarith
      push_cast
      have : (F : ℝ) * ArkCore.pairs p = F * p * (p - 1) / 2 := by rw [mul_assoc, h2]; ring
      rw [this, hb1]
      have e1 : (n : ℝ) / A * (n ^ θ / A) ≤ F * p * p := by
        have := mul_le_mul hFp hpn hnθA (by positivity)
        calc (n : ℝ) / A * (n ^ θ / A) ≤ F * p * p := by nlinarith
          _ = F * p * p := rfl
      nlinarith [mul_le_mul_of_nonneg_left hpp (by positivity : (0 : ℝ) ≤ F * p)]
    · -- the within-class cross term, F·p² or (F/2)·p²
      subst hy
      have e1 : (n : ℝ) / A * (n ^ θ / A) ≤ F * p * p := by nlinarith [mul_le_mul hFp hpn hnθA (by positivity)]
      split_ifs with hodd
      · push_cast; rw [hb1]; nlinarith
      · have h4 : (F : ℝ) ≤ 4 * ((F / 2 : ℕ) : ℝ) := by
          have : F ≤ 4 * (F / 2) := by omega
          exact_mod_cast this
        push_cast; rw [hb1]
        have : (0 : ℝ) ≤ p * p := by positivity
        nlinarith [mul_le_mul_of_nonneg_right h4 this]
    · -- the foreign orbital orb(r, q)
      subst hy
      unfold ArkCore.orb
      have hqo' : ¬ q % 2 = 0 := by omega
      simp only [hqo', Bool.false_eq_true, false_or, if_false]
      rw [Nat.cast_min]
      apply le_min
      · push_cast; rw [hb1]; nlinarith [mul_le_mul hrn hqn hnθA (by positivity), hθn]
      · have h2 := two_pairs_real r hr.one_lt.le
        have : (ArkCore.pairs r : ℝ) = r * (r - 1) / 2 := by linarith
        rw [this]
        have hrr : (r : ℝ) / 2 ≤ r - 1 := by linarith
        calc b ≤ (n / A) * (n / A) / 4 := hb2
          _ ≤ r * (r / 2) / 2 := by nlinarith
          _ ≤ r * (r - 1) / 2 := by nlinarith
    · -- the cross orbital F·p·r
      subst hy
      push_cast
      calc b ≤ (n / A) * (n / A) / 4 := hb2
        _ ≤ F * p * r := by nlinarith [mul_le_mul hFp hrn hnA (by positivity)]
  have hne : (SigmaHalf.cfg p q F p r).parts.flatMap E6.CPart.safeTerms ++
      E6.crossN (SigmaHalf.cfg p q F p r).sizes ≠ [] := by
    simp [SigmaHalf.cfg, E6.CPart.safeTerms]
  have hs : ⌈b⌉₊ ≤ (SigmaHalf.cfg p q F p r).safe := E6.le_minL key hne
  calc b ≤ ⌈b⌉₊ := Nat.le_ceil b
    _ ≤ (Part0Mu.muStar n : ℝ) := by exact_mod_cast hs.trans hmu

/-! ## The exponent -/

theorem log_pairs_le (n : ℕ) (hn : 1 ≤ n) : Real.log (ArkCore.pairs n) ≤ 2 * Real.log n := by
  rcases Nat.eq_zero_or_pos (ArkCore.pairs n) with h0 | h0
  · rw [h0, Nat.cast_zero, Real.log_zero]
    exact mul_nonneg (by norm_num) (Real.log_nonneg (by exact_mod_cast hn))
  · have : (ArkCore.pairs n : ℝ) ≤ (n : ℝ) ^ 2 := by
      have h2 := two_pairs_real n hn
      have : (0 : ℝ) ≤ n := by positivity
      nlinarith
    calc Real.log (ArkCore.pairs n) ≤ Real.log ((n : ℝ) ^ 2) :=
          Real.log_le_log (by exact_mod_cast h0) this
      _ = 2 * Real.log n := by rw [Real.log_pow]; push_cast; ring

/-- **A rung along L gives exponent lower limit ≥ (1 + θ)/2 along L.** -/
theorem expo_ge_rung {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ ≤ 1) {L : Filter ℕ} (hL : L ≤ atTop)
    (H : HypRung θ L) (c' : ℝ) (hc' : c' < (1 + θ) / 2) :
    ∀ᶠ n in L, c' ≤ LimitForms.expo n := by
  obtain ⟨A, hA, hD⟩ := H.ex
  set K : ℝ := Real.log (4 * A ^ 2)
  have hgap : 0 < 1 + θ - 2 * max c' 0 := by
    rcases le_total c' 0 with h | h
    · rw [max_eq_right h]; linarith
    · rw [max_eq_left h]; linarith
  have hlog := Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop
  have hbig : ∀ᶠ n : ℕ in atTop, K / (1 + θ - 2 * max c' 0) ≤ Real.log n ∧ 0 < Real.log n ∧
      1 < Real.log (ArkCore.pairs n) := by
    have h1 := hlog.eventually (eventually_ge_atTop (K / (1 + θ - 2 * max c' 0)))
    have h2 := hlog.eventually (eventually_gt_atTop 0)
    have h3 := (Real.tendsto_log_atTop.comp LimitForms.pairs_tendsto).eventually (eventually_gt_atTop 1)
    filter_upwards [h1, h2, h3] with n a b c using ⟨a, b, c⟩
  filter_upwards [hD, hL hbig, hL (eventually_ge_atTop 1)] with n hdn hb hn1
  obtain ⟨hK, hl0, hlp⟩ := hb
  have hmu := mu_ge hθ1 hA hn1 hdn
  have hn0 : (0 : ℝ) < n := by exact_mod_cast hn1
  have hA0 : 0 < 4 * A ^ 2 := by positivity
  have hbpos : 0 < (n : ℝ) ^ (1 + θ) / (4 * A ^ 2) := by positivity
  have hlmu : (1 + θ) * Real.log n - K ≤ Real.log (Part0Mu.muStar n) := by
    have := Real.log_le_log hbpos hmu
    rw [Real.log_div (by positivity) hA0.ne', Real.log_rpow hn0] at this
    linarith
  have hlp2 := log_pairs_le n hn1
  have hKle : K ≤ (1 + θ - 2 * max c' 0) * Real.log n := by rwa [div_le_iff₀ hgap, mul_comm] at hK
  unfold LimitForms.expo
  rw [le_div_iff₀ (by linarith)]
  have hm0 : 0 ≤ max c' 0 := le_max_right _ _
  have : c' * Real.log (ArkCore.pairs n) ≤ max c' 0 * Real.log (ArkCore.pairs n) :=
    mul_le_mul_of_nonneg_right (le_max_left _ _) (by linarith)
  nlinarith [mul_le_mul_of_nonneg_left hlp2 hm0]

/-- **The exponent never exceeds 1**: μ\*(n) ≤ C(n,2). -/
theorem expo_le_one (n : ℕ) : LimitForms.expo n ≤ 1 := by
  unfold LimitForms.expo
  have hp0 : 0 ≤ Real.log (ArkCore.pairs n) := Real.log_natCast_nonneg _
  rcases hp0.eq_or_lt with h | h
  · rw [← h, div_zero]; norm_num
  · rw [div_le_one h]
    rcases Nat.eq_zero_or_pos (Part0Mu.muStar n) with h0 | h0
    · rw [h0]; simpa using hp0
    · exact Real.log_le_log (by exact_mod_cast h0) (by exact_mod_cast LimsupForms.muStar_le_pairs n)

/-- **AL-exp ≥ (1 + θ)/2** from a rung along `atTop`. -/
theorem liminf_ge {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ ≤ 1) (H : HypRung θ atTop) :
    LiminfGe {n | 6 ≤ n} LimitForms.expo ((1 + θ) / 2) := fun c' hc' =>
  (expo_ge_rung hθ0 hθ1 le_rfl H c' hc').mono fun _ h _ => h

/-- **AA-exp ≥ (1 + θ)/2** from a rung along `densityOne`. -/
theorem ess_liminf_ge {θ : ℝ} (hθ0 : 0 ≤ θ) (hθ1 : θ ≤ 1) (H : HypRung θ densityOne) :
    EssLiminfGe {n | 6 ≤ n} LimitForms.expo ((1 + θ) / 2) := fun c' hc' =>
  (expo_ge_rung hθ0 hθ1 densityOne_le_atTop H c' hc').mono fun _ h _ => h

/-- **ess lim of the exponent = 1** given every rung θ < 1 along `densityOne` (E–H, the claimed
PD(1) law, or Bhargava's count). -/
theorem ess_lim_one (H : ∀ θ : ℝ, 0 ≤ θ → θ < 1 → HypRung θ densityOne) :
    EssLiminfGe {n | 6 ≤ n} LimitForms.expo 1 ∧
    EssUpperA.EssLimsupLe {n | 6 ≤ n} LimitForms.expo 1 := by
  refine ⟨fun c' hc' => ?_, fun c' hc' => Eventually.of_forall fun n _ => (expo_le_one n).trans hc'.le⟩
  set θ := max 0 (2 * c' - 1 + (1 - c')) with hθ
  have hθ0 : 0 ≤ θ := le_max_left _ _
  have hθ1 : θ < 1 := by rw [hθ]; apply max_lt <;> linarith
  have hc : c' < (1 + θ) / 2 := by
    have : 2 * c' - 1 + (1 - c') ≤ θ := le_max_right _ _
    linarith
  exact (expo_ge_rung hθ0 hθ1.le densityOne_le_atTop (H θ hθ0 hθ1) c' hc).mono fun _ h _ => h

/-! ## The table's rows, as instances -/

/-- AL-exp ≥ 5/8 given Shparlinski's Thm 1 rung (θ = 1/4, from Bombieri–Vinogradov). -/
theorem row_unconditional (H : HypRung (1 / 4) atTop) :
    LiminfGe {n | 6 ≤ n} LimitForms.expo (5 / 8) := by
  have := liminf_ge (by norm_num) (by norm_num) H; norm_num at this ⊢; exact this

/-- AL-exp ≥ 3/4 given the Chowla rung (θ = 1/2). -/
theorem row_chowla (H : HypRung (1 / 2) atTop) :
    LiminfGe {n | 6 ≤ n} LimitForms.expo (3 / 4) := by
  have := liminf_ge (by norm_num) (by norm_num) H; norm_num at this ⊢; exact this

/-- AA-exp ≥ 0.8395 given the Baker–Harman–Li rung (θ = 0.679). -/
theorem row_baker_harman (H : HypRung 0.679 densityOne) :
    EssLiminfGe {n | 6 ≤ n} LimitForms.expo 0.8395 := by
  have := ess_liminf_ge (by norm_num) (by norm_num) H; norm_num at this ⊢; exact this

end ExpoRungs
