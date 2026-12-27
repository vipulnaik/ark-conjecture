import NTGadgetsGen

/-!
# The gadgets at the exponent level, and the named instances

The gadget files are organised in three levels, so a result can be plugged in at whichever
precision is wanted:

1. **Exact functions** (`NTGadgetsGen`): arbitrary size functions in, the literal bound out:
   `mu_ge_gen`, `interval_mu_bound` (μ\* ≥ n·Y(n)/8), `leastprime_gadget`, `aa_general`.
2. **Exponents** (this file, and `NTGadgets` for the almost-all side): an input stated with an
   exponent gives the AL- or AA-exponent bound directly:
   * `interval_expo`: interval input with D(x) ≥ x^λ ⇒ AL-exp ≥ (1 + λ/2)/2;
   * `leastprime_expo`: least-prime input with exponent 1 ≤ L < 2 ⇒ AL-exp ≥ 3/(4L);
   * `aa_expo_gen`: shifted-prime input at strength (α, B, k) and the general gadget
     `HypShparlinskiGadgetGen` ⇒ AA-exp ≥ (1 + γ)/2 for 0 < γ ≤ α, γ < 1;
   * `aa_ess_lim_one_gen`: every α < 1 ⇒ AA-exp = 1.
   (`NTGadgets.aa_expo` and `aa_ess_lim_one` give the same from the power-form gadget.)
3. **Named instances** (short proofs from level 2):
   * `row_erh`: D(x) ≥ x^{1/2−η} for every η > 0 ⇒ AL-exp ≥ 5/8 (BBKN Thm 1.4(b));
   * `row_chowla_leastprime`: least prime ≤ C_ε·m^{1+ε} for every ε > 0 ⇒ AL-exp ≥ 3/4
     (BBKN Thm 1.4(a));
   * `row_baker_harman_li_gen`: α = 0.679 ⇒ AA-exp ≥ 0.8395.

Here AL-exp and AA-exp are the lower limits of log μ\*(n)/log C(n,2) along all n and along almost
all n, as in `ExpoRungs`; a bound μ\* ≫ n^e gives exponent ≥ e/2.

Tools: `ev_pow_le` (C·n^a ≤ n^b eventually, a < b), `floor_rpow_ge` (⌊n^β⌋ ≥ n^β/2 once
n^β ≥ 2), `expo_of_pow_bound` (μ\* ≥ c₀·n^e along L ⇒ exponent ≥ e/2 along L).
-/

open Filter Real

namespace NTGadgetsExpo

open NTGadgets NTGadgetsGen ExpoRungs EssLimits

/-! ## Asymptotic tools -/

/-- **C·n^a ≤ n^b eventually**, for a < b. -/
theorem ev_pow_le {a b : ℝ} (hab : a < b) (C : ℝ) :
    ∀ᶠ n : ℕ in atTop, C * (n : ℝ) ^ a ≤ (n : ℝ) ^ b := by
  have h := (tendsto_rpow_atTop (by linarith : 0 < b - a)).comp tendsto_natCast_atTop_atTop
  filter_upwards [h.eventually (eventually_ge_atTop (max C 0)), eventually_ge_atTop 1] with n hn hn1
  have hn0 : (0 : ℝ) < n := by exact_mod_cast hn1
  have hsplit : (n : ℝ) ^ b = (n : ℝ) ^ (b - a) * (n : ℝ) ^ a := by
    rw [← Real.rpow_add hn0]; ring_nf
  have ha : 0 ≤ (n : ℝ) ^ a := (Real.rpow_pos_of_pos hn0 a).le
  simp only [Function.comp] at hn
  rw [hsplit]
  calc C * (n : ℝ) ^ a ≤ max C 0 * (n : ℝ) ^ a := mul_le_mul_of_nonneg_right (le_max_left _ _) ha
    _ ≤ (n : ℝ) ^ (b - a) * (n : ℝ) ^ a := mul_le_mul_of_nonneg_right hn ha

/-- n^β ≥ M eventually, for β > 0. -/
theorem ev_rpow_ge {β : ℝ} (hβ : 0 < β) (M : ℝ) : ∀ᶠ n : ℕ in atTop, M ≤ (n : ℝ) ^ β :=
  ((tendsto_rpow_atTop hβ).comp tendsto_natCast_atTop_atTop).eventually (eventually_ge_atTop M)

/-- ⌊x⌋ ≥ x/2 once x ≥ 2. -/
theorem floor_ge_half {x : ℝ} (hx : 2 ≤ x) : x / 2 ≤ (⌊x⌋₊ : ℝ) := by
  have := Nat.lt_floor_add_one x
  linarith

/-- **μ\* ≥ c₀·n^e along L gives exponent ≥ c' along L for every c' < e/2.** -/
theorem expo_of_pow_bound {L : Filter ℕ} (hL : L ≤ atTop) {c0 e : ℝ} (hc0 : 0 < c0) (he : 0 < e)
    (h : ∀ᶠ n : ℕ in L, c0 * (n : ℝ) ^ e ≤ Part0Mu.muStar n) :
    ∀ c' < e / 2, ∀ᶠ n : ℕ in L, c' ≤ LimitForms.expo n := by
  intro c' hc'
  set m := max c' 0
  have hgap : 0 < e - 2 * m := by
    rcases le_total c' 0 with h | h
    · rw [show m = 0 from max_eq_right h]; linarith
    · rw [show m = c' from max_eq_left h]; linarith
  have hlog := Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop
  have hbig : ∀ᶠ n : ℕ in atTop, -Real.log c0 / (e - 2 * m) ≤ Real.log n ∧ 0 < Real.log n ∧
      1 < Real.log (ArkCore.pairs n) := by
    have h1 := hlog.eventually (eventually_ge_atTop (-Real.log c0 / (e - 2 * m)))
    have h2 := hlog.eventually (eventually_gt_atTop 0)
    have h3 := (Real.tendsto_log_atTop.comp LimitForms.pairs_tendsto).eventually
      (eventually_gt_atTop 1)
    filter_upwards [h1, h2, h3] with n a b c using ⟨a, b, c⟩
  refine NTGadgetsGen.expo_ge_of_bound (L := L) (fun n => c0 * (n : ℝ) ^ e) c' ?_
  filter_upwards [h, hL hbig, hL (eventually_ge_atTop 1)] with n hmu hb hn1
  obtain ⟨hK, hl0, hlp⟩ := hb
  have hn0 : (0 : ℝ) < n := by exact_mod_cast hn1
  have hg0 : 0 < c0 * (n : ℝ) ^ e := by positivity
  refine ⟨hg0, hmu, ?_, hlp⟩
  have hlg : Real.log (c0 * (n : ℝ) ^ e) = Real.log c0 + e * Real.log n := by
    rw [Real.log_mul hc0.ne' (Real.rpow_pos_of_pos hn0 e).ne', Real.log_rpow hn0]
  rw [hlg]
  have hlp2 := ExpoRungs.log_pairs_le n hn1
  have hKle : -Real.log c0 ≤ (e - 2 * m) * Real.log n := by
    rwa [div_le_iff₀ hgap, mul_comm] at hK
  have hm0 : 0 ≤ m := le_max_right _ _
  have : c' * Real.log (ArkCore.pairs n) ≤ m * Real.log (ArkCore.pairs n) :=
    mul_le_mul_of_nonneg_right (le_max_left _ _) (by linarith)
  nlinarith [mul_le_mul_of_nonneg_left hlp2 hm0]

/-! ## Level 2: the interval gadget in exponent form -/

/-- **Interval input with D(x) ≥ x^λ ⇒ AL-exp ≥ (1 + λ/2)/2.** -/
theorem interval_expo {D : ℕ → ℝ} (hin : IntervalAPInput D) {lam : ℝ} (hl0 : 0 < lam)
    (hl1 : lam ≤ 1) (hD : ∀ᶠ x : ℕ in atTop, (x : ℝ) ^ lam ≤ D x) :
    LiminfGe {n | 6 ≤ n} LimitForms.expo ((1 + lam / 2) / 2) := by
  intro c' hc'
  set β := (max (2 * c' - 1) 0 + lam / 2) / 2 with hβdef
  have hmx : max (2 * c' - 1) 0 < lam / 2 := max_lt (by linarith) (by linarith)
  have hβ0 : 0 < β := by have := le_max_right (2 * c' - 1) 0; rw [hβdef]; linarith
  have hβl : β < lam / 2 := by rw [hβdef]; linarith
  have hβc : 2 * c' - 1 < β := by have := le_max_left (2 * c' - 1) 0; rw [hβdef]; linarith
  have hβ1 : β < 1 := by linarith
  set K : ℕ := ⌈1 / β⌉₊ + 1
  have hKβ : 1 < (K : ℝ) * β := by
    have h1 : 1 / β ≤ ⌈1 / β⌉₊ := Nat.le_ceil _
    have h2 : (K : ℝ) = ⌈1 / β⌉₊ + 1 := by simp [K]
    rw [h2]
    have : 1 / β * β = 1 := by field_simp
    nlinarith
  set Y : ℕ → ℕ := fun n => ⌊(n : ℝ) ^ β⌋₊
  have hY : ∀ᶠ n : ℕ in atTop, 4 ≤ Y n ∧ n < Y n ^ K ∧
      ((2 ^ (2 * K + 1) * Y n ^ 2 : ℕ) : ℝ) ≤ D n ∧ 2 ^ (K + 2) * Y n ≤ n := by
    filter_upwards [ev_rpow_ge hβ0 4, ev_pow_le (by linarith : (1 : ℝ) < K * β) (2 ^ (K + 1)),
      ev_pow_le (by linarith : 2 * β < lam) (2 ^ (2 * K + 1)),
      ev_pow_le hβ1 (2 ^ (K + 2)), hD, eventually_ge_atTop 1] with n h4 hK hDl hn hDn hn1
    have hn0 : (0 : ℝ) < n := by exact_mod_cast hn1
    have hx0 : 0 ≤ (n : ℝ) ^ β := (Real.rpow_pos_of_pos hn0 β).le
    have hYle : (Y n : ℝ) ≤ (n : ℝ) ^ β := Nat.floor_le hx0
    have hYge : (n : ℝ) ^ β / 2 ≤ Y n := floor_ge_half (by linarith)
    refine ⟨Nat.le_floor (by exact_mod_cast h4), ?_, ?_, ?_⟩
    · -- n < Y^K
      have hpow : ((n : ℝ) ^ β / 2) ^ K ≤ (Y n : ℝ) ^ K := pow_le_pow_left₀ (by positivity) hYge K
      have heq : ((n : ℝ) ^ β / 2) ^ K = (n : ℝ) ^ ((K : ℝ) * β) / 2 ^ K := by
        rw [div_pow, ← Real.rpow_mul_natCast hn0.le, mul_comm]
      have : (n : ℝ) < (Y n : ℝ) ^ K := by
        rw [heq] at hpow
        have h2K : (0 : ℝ) < 2 ^ K := by positivity
        have : (n : ℝ) ^ (1 : ℝ) = n := Real.rpow_one _
        rw [this] at hK
        have : (n : ℝ) < (n : ℝ) ^ ((K : ℝ) * β) / 2 ^ K := by
          rw [lt_div_iff₀ h2K]
          have : (2 : ℝ) ^ (K + 1) = 2 * 2 ^ K := by ring
          nlinarith
        linarith
      exact_mod_cast this
    · -- 2^{2K+1} Y² ≤ D n
      push_cast
      have hY2 : (Y n : ℝ) ^ 2 ≤ (n : ℝ) ^ (2 * β) := by
        rw [show (2 : ℝ) * β = β * (2 : ℕ) by push_cast; ring, Real.rpow_mul_natCast hn0.le]
        exact pow_le_pow_left₀ (by positivity) hYle 2
      calc (2 : ℝ) ^ (2 * K + 1) * (Y n : ℝ) ^ 2 ≤ 2 ^ (2 * K + 1) * (n : ℝ) ^ (2 * β) :=
            mul_le_mul_of_nonneg_left hY2 (by positivity)
        _ ≤ (n : ℝ) ^ lam := hDl
        _ ≤ D n := hDn
    · -- 2^{K+2} Y ≤ n
      have : (2 : ℝ) ^ (K + 2) * (Y n : ℝ) ≤ n := by
        calc (2 : ℝ) ^ (K + 2) * (Y n : ℝ) ≤ 2 ^ (K + 2) * (n : ℝ) ^ β :=
              mul_le_mul_of_nonneg_left hYle (by positivity)
          _ ≤ (n : ℝ) ^ (1 : ℝ) := hn
          _ = n := Real.rpow_one _
      exact_mod_cast this
  have hmu := interval_mu_bound hin Y K hY
  have hbound : ∀ᶠ n : ℕ in atTop, (1 / 16) * (n : ℝ) ^ (1 + β) ≤ Part0Mu.muStar n := by
    filter_upwards [hmu, ev_rpow_ge hβ0 2, eventually_ge_atTop 1] with n hm h2 hn1
    have hn0 : (0 : ℝ) < n := by exact_mod_cast hn1
    have hYge : (n : ℝ) ^ β / 2 ≤ Y n := floor_ge_half h2
    have hsplit : (n : ℝ) ^ (1 + β) = n * n ^ β := by rw [Real.rpow_add hn0, Real.rpow_one]
    calc (1 / 16) * (n : ℝ) ^ (1 + β) = (n : ℝ) * ((n : ℝ) ^ β / 2) / 8 := by rw [hsplit]; ring
      _ ≤ (n : ℝ) * Y n / 8 := by gcongr
      _ ≤ _ := hm
  exact (expo_of_pow_bound le_rfl (by norm_num) (by linarith) hbound c' (by linarith)).mono
    fun _ h _ => h

/-! ## Level 2: the least-prime gadget in exponent form -/

set_option maxHeartbeats 1600000 in
/-- **Least-prime input with exponent 1 ≤ L < 2 ⇒ AL-exp ≥ 3/(4L).** -/
theorem leastprime_expo {L C : ℝ} (hL1 : 1 ≤ L) (hL2 : L < 2) (hin : LinnikInput L C) :
    LiminfGe {n | 6 ≤ n} LimitForms.expo (3 / (4 * L)) := by
  intro c' hc'
  set u := 1 / (2 * L) with hu
  have hu4 : 1 / 4 < u := by rw [hu, lt_div_iff₀ (by linarith)]; linarith
  have hu2 : u ≤ 1 / 2 := by rw [hu, div_le_iff₀ (by linarith)]; linarith
  have hcu : 2 * c' / 3 < u := by
    have : 3 / (4 * L) = 3 / 2 * u := by rw [hu]; field_simp; ring
    rw [this] at hc'; linarith
  set β := (max (2 * c' / 3) (1 / 4) + u) / 2 with hβdef
  have hmx : max (2 * c' / 3) (1 / 4) < u := max_lt hcu hu4
  have hβu : β < u := by rw [hβdef]; linarith
  have hβ4 : 1 / 4 < β := by have := le_max_right (2 * c' / 3) (1 / 4); rw [hβdef]; linarith
  have hβc : 2 * c' / 3 < β := by have := le_max_left (2 * c' / 3) (1 / 4); rw [hβdef]; linarith
  have hβ0 : 0 < β := by linarith
  have h2βL : 2 * β * L < 1 := by
    have : u * (2 * L) = 1 := by rw [hu]; field_simp
    nlinarith
  set Y : ℕ → ℕ := fun n => ⌊(n : ℝ) ^ β⌋₊
  set Z : ℕ → ℕ := fun n => 2 ^ 5 * Y n
  set T : ℕ → ℕ := fun _ => 5
  have hY : ∀ᶠ n : ℕ in atTop, 1 ≤ Y n ∧ n < Y n ^ 5 ∧ 2 ^ 5 * Y n ≤ Z n ∧ 5 ≤ T n ∧
      2 * T n < Y n ∧ 4 * (2 ^ 5 * Y n) ≤ n ∧ n < (Y n * Z n * (T n - 2)) ^ 2 ∧
      C * ((2 ^ (5 + 2) * Y n * Z n * T n : ℕ) : ℝ) ^ L ≤ (n : ℝ) / 2 := by
    filter_upwards [ev_rpow_ge hβ0 11, ev_pow_le (by linarith : (1 : ℝ) < 5 * β) 64,
      ev_pow_le (by linarith : β < 1) 128,
      ev_pow_le h2βL (2 * max C 0 * (20480 : ℝ) ^ L), eventually_ge_atTop 1]
      with n h11 h5 h1 hC hn1
    have hn0 : (0 : ℝ) < n := by exact_mod_cast hn1
    have hx0 : 0 ≤ (n : ℝ) ^ β := (Real.rpow_pos_of_pos hn0 β).le
    have hYle : (Y n : ℝ) ≤ (n : ℝ) ^ β := Nat.floor_le hx0
    have hYge : (n : ℝ) ^ β / 2 ≤ Y n := floor_ge_half (by linarith)
    have hY11 : 11 ≤ Y n := Nat.le_floor (by exact_mod_cast h11)
    have hYpow : ∀ k : ℕ, (n : ℝ) ^ (β * k) / 2 ^ k ≤ (Y n : ℝ) ^ k := by
      intro k
      rw [Real.rpow_mul_natCast hn0.le, ← div_pow]
      exact pow_le_pow_left₀ (by positivity) hYge k
    refine ⟨by omega, ?_, le_rfl, le_rfl, by simp only [T]; omega, ?_, ?_, ?_⟩
    · -- n < Y^5
      have h := hYpow 5
      have : (n : ℝ) < (Y n : ℝ) ^ 5 := by
        have e1 : (n : ℝ) ^ (1 : ℝ) = n := Real.rpow_one _
        rw [e1] at h5
        push_cast at h
        rw [show β * 5 = 5 * β by ring] at h
        have h32 : (n : ℝ) ^ (5 * β) / 32 ≤ (Y n : ℝ) ^ 5 := by norm_num at h ⊢; linarith
        have : 2 * (n : ℝ) ≤ (n : ℝ) ^ (5 * β) / 32 := by linarith
        have hnp : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn1
        have h2n : (n : ℝ) < 2 * (n : ℝ) := lt_two_mul_self hnp
        exact lt_of_lt_of_le h2n (this.trans h32)
      exact_mod_cast this
    · -- 4·2^5·Y ≤ n
      have : (4 * (2 ^ 5 * Y n) : ℝ) ≤ n := by
        calc (4 * (2 ^ 5 * Y n) : ℝ) = 128 * (Y n : ℝ) := by ring
          _ ≤ 128 * (n : ℝ) ^ β := by gcongr
          _ ≤ (n : ℝ) ^ (1 : ℝ) := h1
          _ = n := Real.rpow_one _
      exact_mod_cast this
    · -- n < (Y·Z·3)² = (96 Y²)²
      have h := hYpow 4
      have hval : ((Y n * Z n * (T n - 2) : ℕ) : ℝ) = 96 * (Y n : ℝ) ^ 2 := by
        simp only [Z, T]; push_cast; ring
      have h4β : (n : ℝ) ^ (1 : ℝ) ≤ (n : ℝ) ^ (β * 4) :=
        Real.rpow_le_rpow_of_exponent_le (by exact_mod_cast hn1) (by push_cast; linarith)
      rw [Real.rpow_one] at h4β
      have : (n : ℝ) < (((Y n * Z n * (T n - 2) : ℕ) : ℝ)) ^ 2 := by
        rw [hval]
        push_cast at h
        have h16 : (n : ℝ) ^ (β * 4) / 16 ≤ (Y n : ℝ) ^ 4 := by norm_num at h ⊢; linarith
        have hnp : (0 : ℝ) < (n : ℝ) := by exact_mod_cast hn1
        calc (n : ℝ) < 576 * n := lt_mul_of_one_lt_left hnp (by norm_num)
          _ ≤ 576 * (n : ℝ) ^ (β * 4) := by linarith
          _ = 9216 * ((n : ℝ) ^ (β * 4) / 16) := by ring
          _ ≤ 9216 * (Y n : ℝ) ^ 4 := by linarith
          _ = (96 * (Y n : ℝ) ^ 2) ^ 2 := by ring
      exact_mod_cast this
    · -- C·(2^7·Y·Z·5)^L ≤ n/2
      have hval : ((2 ^ (5 + 2) * Y n * Z n * T n : ℕ) : ℝ) = 20480 * (Y n : ℝ) ^ 2 := by
        simp only [Z, T]; push_cast; ring
      rw [hval]
      have hY2 : (Y n : ℝ) ^ 2 ≤ (n : ℝ) ^ (2 * β) := by
        rw [show (2 : ℝ) * β = β * (2 : ℕ) by push_cast; ring, Real.rpow_mul_natCast hn0.le]
        exact pow_le_pow_left₀ (by positivity) hYle 2
      have hpowL : (20480 * (Y n : ℝ) ^ 2) ^ L ≤ (20480 : ℝ) ^ L * (n : ℝ) ^ (2 * β * L) := by
        calc (20480 * (Y n : ℝ) ^ 2) ^ L ≤ (20480 * (n : ℝ) ^ (2 * β)) ^ L :=
              Real.rpow_le_rpow (by positivity) (by gcongr) (by linarith)
          _ = (20480 : ℝ) ^ L * (n : ℝ) ^ (2 * β * L) := by
              rw [Real.mul_rpow (by norm_num) (by positivity), ← Real.rpow_mul hn0.le]
      have hA0 : 0 ≤ (20480 * (Y n : ℝ) ^ 2) ^ L := Real.rpow_nonneg (by positivity) L
      have e1 : (n : ℝ) ^ (1 : ℝ) = n := Real.rpow_one _
      rw [e1] at hC
      calc C * (20480 * (Y n : ℝ) ^ 2) ^ L ≤ max C 0 * (20480 * (Y n : ℝ) ^ 2) ^ L :=
            mul_le_mul_of_nonneg_right (le_max_left _ _) hA0
        _ ≤ max C 0 * ((20480 : ℝ) ^ L * (n : ℝ) ^ (2 * β * L)) :=
            mul_le_mul_of_nonneg_left hpowL (le_max_right _ _)
        _ ≤ (n : ℝ) / 2 := by nlinarith
  have hD := leastprime_gadget hL1 hin Y Z T 5 hY
  have hbound : ∀ᶠ n : ℕ in atTop, (1 / 16) * (n : ℝ) ^ (3 * β) ≤ Part0Mu.muStar n := by
    filter_upwards [hD, ev_rpow_ge hβ0 2, eventually_ge_atTop 1] with n hd h2 hn1
    have hn0 : (0 : ℝ) < n := by exact_mod_cast hn1
    have hn1' : (1 : ℝ) ≤ n := by exact_mod_cast hn1
    have hYge : (n : ℝ) ^ β / 2 ≤ Y n := floor_ge_half h2
    have hY0 : (0 : ℝ) ≤ Y n := by positivity
    set R : ℝ := ((Y n * Z n * (T n - 2) : ℕ) : ℝ)
    have hR : R = 96 * (Y n : ℝ) ^ 2 := by simp only [R, Z, T]; push_cast; ring
    have hmu := mu_ge_gen (by norm_num) hY0 (by positivity) (by positivity) hd
    refine le_trans ?_ hmu
    have hZ : ((Z n : ℕ) : ℝ) = 32 * (Y n : ℝ) := by simp only [Z]; push_cast; ring
    set x := (n : ℝ) ^ β
    have hx2 : 2 ≤ x := h2
    have hxx : (n : ℝ) ^ (3 * β) = x ^ 3 := by
      rw [show (3 : ℝ) * β = β * (3 : ℕ) by push_cast; ring, Real.rpow_mul_natCast hn0.le]
    have hx3n : x ^ 3 ≤ (n : ℝ) * x := by
      have : (n : ℝ) ^ (3 * β) ≤ (n : ℝ) ^ (1 + β) :=
        Real.rpow_le_rpow_of_exponent_le hn1' (by linarith)
      rw [hxx, Real.rpow_add hn0, Real.rpow_one] at this; exact this
    have hx1 : 1 ≤ x := by linarith
    unfold gbound
    rw [hxx, hZ, hR]
    have hYx : x / 2 ≤ (Y n : ℝ) := hYge
    refine le_min (le_min ?_ ?_) (le_min ?_ ?_)
    · nlinarith [mul_le_mul_of_nonneg_left hYx (by positivity : (0 : ℝ) ≤ n)]
    · have : (x / 2) ^ 3 ≤ (Y n : ℝ) ^ 3 := pow_le_pow_left₀ (by positivity) hYx 3
      nlinarith
    · have : (x / 2) ^ 4 ≤ (Y n : ℝ) ^ 4 := pow_le_pow_left₀ (by positivity) hYx 4
      have : x ^ 3 ≤ x ^ 4 := pow_le_pow_right₀ hx1 (by norm_num)
      nlinarith
    · have hY2 : (x / 2) ^ 2 ≤ (Y n : ℝ) ^ 2 := pow_le_pow_left₀ (by positivity) hYx 2
      have hxx2 : x ≤ x ^ 2 := by nlinarith
      have h3 : x ^ 3 ≤ (n : ℝ) * x ^ 2 :=
        hx3n.trans (mul_le_mul_of_nonneg_left hxx2 (by positivity))
      have hn0' : (0 : ℝ) ≤ n := by positivity
      have : (n : ℝ) * (x / 2) ^ 2 ≤ (n : ℝ) * (Y n : ℝ) ^ 2 := mul_le_mul_of_nonneg_left hY2 hn0'
      have : (n : ℝ) * x ^ 2 = 4 * ((n : ℝ) * (x / 2) ^ 2) := by ring
      nlinarith
  exact (expo_of_pow_bound le_rfl (by norm_num) (by linarith) hbound c' (by linarith)).mono
    fun _ h _ => h

/-! ## Level 2: the almost-all gadget in exponent form, from the general gadget -/

/-- The exceptional function for ρ = B·z/(log z)^k and s = n^γ is o(x) when γ < 1. -/
theorem exc_tendsto {B γ : ℝ} (hB : 0 < B) (hγ0 : 0 < γ) (hγ1 : γ < 1) (k : ℕ) :
    Tendsto (fun x : ℕ => Real.log x ^ 3 * ((x : ℝ) + ((x : ℝ) ^ γ) ^ 2) /
      (B * x / Real.log x ^ k) / ((x : ℝ) + 1)) atTop (nhds 0) := by
  set e := max 1 (2 * γ)
  have he : e - 1 < 1 := by
    have : e < 2 := max_lt (by norm_num) (by linarith)
    linarith
  have hlim := (NTGadgets.tendsto_pow_log_div he (k + 3)).const_mul (2 / B)
  rw [mul_zero] at hlim
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hlim ?_ ?_
  · filter_upwards [eventually_ge_atTop 2] with x hx
    have hx1 : (1 : ℝ) ≤ x := by exact_mod_cast (by omega : 1 ≤ x)
    have hl : 0 ≤ Real.log x := Real.log_nonneg hx1
    have : (0 : ℝ) ≤ (x : ℝ) ^ γ := Real.rpow_nonneg (by positivity) γ
    positivity
  · filter_upwards [eventually_ge_atTop 3] with x hx
    have hx1 : (1 : ℝ) < x := by exact_mod_cast (by omega : 1 < x)
    have hx0 : (0 : ℝ) < x := by linarith
    have hl : 0 < Real.log x := Real.log_pos hx1
    have hlk : 0 < Real.log x ^ k := pow_pos hl k
    have hxe : (x : ℝ) + ((x : ℝ) ^ γ) ^ 2 ≤ 2 * (x : ℝ) ^ e := by
      have h1 : (x : ℝ) = (x : ℝ) ^ (1 : ℝ) := (Real.rpow_one _).symm
      have h2 : ((x : ℝ) ^ γ) ^ 2 = (x : ℝ) ^ (2 * γ) := by
        rw [← Real.rpow_natCast, ← Real.rpow_mul hx0.le]; ring_nf
      have h3 : (x : ℝ) ^ (1 : ℝ) ≤ (x : ℝ) ^ e :=
        Real.rpow_le_rpow_of_exponent_le hx1.le (le_max_left _ _)
      have h4 : (x : ℝ) ^ (2 * γ) ≤ (x : ℝ) ^ e :=
        Real.rpow_le_rpow_of_exponent_le hx1.le (le_max_right _ _)
      rw [h2]; nth_rewrite 1 [h1]; linarith
    have hsplit : (x : ℝ) ^ e = (x : ℝ) ^ (e - 1) * x := by
      rw [← Real.rpow_add_one hx0.ne']; ring_nf
    have hden : 0 < B * x / Real.log x ^ k := by positivity
    rw [div_div, div_le_iff₀ (by positivity)]
    have hpos3 : 0 ≤ Real.log x ^ 3 := by positivity
    calc Real.log x ^ 3 * ((x : ℝ) + ((x : ℝ) ^ γ) ^ 2)
        ≤ Real.log x ^ 3 * (2 * (x : ℝ) ^ e) := mul_le_mul_of_nonneg_left hxe hpos3
      _ = 2 / B * ((x : ℝ) ^ (e - 1) * Real.log x ^ (k + 3) / ((x : ℝ) + 1)) *
            (B * x / Real.log x ^ k * ((x : ℝ) + 1)) := by
          rw [hsplit]; field_simp; ring

/-- **Level 2, almost all n**: the shifted-prime input at strength (α, B, k) and the general
gadget give AA-exp ≥ (1 + γ)/2 for every 0 < γ ≤ α with γ < 1. -/
theorem aa_expo_gen (G : HypShparlinskiGadgetGen) {α B γ : ℝ} {k : ℕ} (hB : 0 < B)
    (hγ0 : 0 < γ) (hγα : γ ≤ α) (hγ1 : γ < 1) (hin : ShiftedPrimeInput α B k) :
    EssLiminfGe {n | 6 ≤ n} LimitForms.expo ((1 + γ) / 2) := by
  have hα : 0 < α := by linarith
  have hin' : ∀ᶠ z : ℕ in atTop, (fun z : ℕ => B * z / Real.log z ^ k) z ≤ shiftCount α z := hin
  obtain ⟨A, hA, hb⟩ := aa_general G hα (fun z : ℕ => B * z / Real.log z ^ k)
    (fun n : ℕ => (n : ℝ) ^ γ) hin' (fun n => Real.rpow_nonneg (by positivity) γ)
    (exc_tendsto hB hγ0 hγ1 k)
  have hA0 : 0 < A := by linarith
  set c0 : ℝ := min (1 / (4 * A)) (min ((1 / A) ^ (1 + α)) (1 / (4 * A ^ 2)))
  have hc0 : 0 < c0 := by
    refine lt_min (by positivity) (lt_min (Real.rpow_pos_of_pos (by positivity) _) (by positivity))
  have hbound : ∀ᶠ n : ℕ in densityOne, c0 * (n : ℝ) ^ (1 + γ) ≤ Part0Mu.muStar n := by
    filter_upwards [hb, densityOne_le_atTop (eventually_ge_atTop 1)] with n hn hn1
    refine le_trans ?_ hn
    have hn0 : (0 : ℝ) < n := by exact_mod_cast hn1
    have hn1' : (1 : ℝ) ≤ n := by exact_mod_cast hn1
    have hsp : (n : ℝ) ^ (1 + γ) = n * n ^ γ := by rw [Real.rpow_add hn0, Real.rpow_one]
    have hγn : (n : ℝ) ^ γ ≤ n := ExpoRungs.rpow_le_self hn1' hγ1.le
    have hγ0' : 0 ≤ (n : ℝ) ^ γ := Real.rpow_nonneg hn0.le γ
    unfold gbound
    refine le_min (le_min ?_ ?_) (le_min ?_ ?_)
    · -- (n/A)·n^γ/4
      have : c0 ≤ 1 / (4 * A) := min_le_left _ _
      calc c0 * (n : ℝ) ^ (1 + γ) ≤ 1 / (4 * A) * (n : ℝ) ^ (1 + γ) :=
            mul_le_mul_of_nonneg_right this (by positivity)
        _ = (n : ℝ) / A * (n : ℝ) ^ γ / 4 := by rw [hsp]; field_simp
    · -- (n/A)^α · (n/A) = (n/A)^{1+α} ≥ (1/A)^{1+α} n^{1+γ}
      have h1 : c0 ≤ (1 / A) ^ (1 + α) := (min_le_right _ _).trans (min_le_left _ _)
      have h2 : (n : ℝ) ^ (1 + γ) ≤ (n : ℝ) ^ (1 + α) :=
        Real.rpow_le_rpow_of_exponent_le hn1' (by linarith)
      have h3 : ((n : ℝ) / A) ^ α * ((n : ℝ) / A) = (1 / A) ^ (1 + α) * (n : ℝ) ^ (1 + α) := by
        have hpos : (0 : ℝ) < 1 / A := by positivity
        rw [show (n : ℝ) / A = (1 / A) * n by ring, Real.mul_rpow hpos.le hn0.le,
          Real.rpow_add hpos, Real.rpow_add hn0, Real.rpow_one, Real.rpow_one]; ring
      rw [h3]
      calc c0 * (n : ℝ) ^ (1 + γ) ≤ (1 / A) ^ (1 + α) * (n : ℝ) ^ (1 + γ) :=
            mul_le_mul_of_nonneg_right h1 (by positivity)
        _ ≤ (1 / A) ^ (1 + α) * (n : ℝ) ^ (1 + α) :=
            mul_le_mul_of_nonneg_left h2 (Real.rpow_nonneg (by positivity) _)
    · -- (n/A)²/4 ≥ n²/(4A²) ≥ c0·n^{1+γ}
      have h1 : c0 ≤ 1 / (4 * A ^ 2) := (min_le_right _ _).trans (min_le_right _ _)
      have h2 : (n : ℝ) ^ (1 + γ) ≤ (n : ℝ) * n := by rw [hsp]; exact mul_le_mul_of_nonneg_left hγn hn0.le
      calc c0 * (n : ℝ) ^ (1 + γ) ≤ 1 / (4 * A ^ 2) * ((n : ℝ) * n) :=
            mul_le_mul h1 h2 (by positivity) (by positivity)
        _ = (n : ℝ) / A * ((n : ℝ) / A) / 4 := by field_simp
    · -- (n/A)·(n/A) ≥ (n/A)²/4
      have h1 : c0 ≤ 1 / (4 * A ^ 2) := (min_le_right _ _).trans (min_le_right _ _)
      have h2 : (n : ℝ) ^ (1 + γ) ≤ (n : ℝ) * n := by rw [hsp]; exact mul_le_mul_of_nonneg_left hγn hn0.le
      have : 0 ≤ (n : ℝ) / A * ((n : ℝ) / A) := by positivity
      calc c0 * (n : ℝ) ^ (1 + γ) ≤ 1 / (4 * A ^ 2) * ((n : ℝ) * n) :=
            mul_le_mul h1 h2 (by positivity) (by positivity)
        _ = (n : ℝ) / A * ((n : ℝ) / A) / 4 := by field_simp
        _ ≤ (n : ℝ) / A * ((n : ℝ) / A) := by linarith
  intro c' hc'
  exact (expo_of_pow_bound densityOne_le_atTop hc0 (by linarith) hbound c' (by linarith)).mono
    fun _ h _ => h

/-- **Level 2, almost all n: AA-exp = 1** when the input holds at every α < 1 (Elliott–Halberstam,
the claimed PD(1) law, Bhargava's count), from the general gadget. -/
theorem aa_ess_lim_one_gen (G : HypShparlinskiGadgetGen) {k : ℕ}
    (hin : ∀ α : ℝ, α < 1 → ∃ B : ℝ, 0 < B ∧ ShiftedPrimeInput α B k) :
    EssLiminfGe {n | 6 ≤ n} LimitForms.expo 1 := by
  intro c' hc'
  set γ := max (1 / 2) (2 * c' - 1 + (1 - c')) with hγ
  have hγ0 : 0 < γ := lt_of_lt_of_le (by norm_num) (le_max_left _ _)
  have hγ1 : γ < 1 := max_lt (by norm_num) (by linarith)
  obtain ⟨B, hB, h⟩ := hin γ hγ1
  have hc : c' < (1 + γ) / 2 := by
    have : 2 * c' - 1 + (1 - c') ≤ γ := le_max_right _ _
    linarith
  exact aa_expo_gen G hB hγ0 le_rfl hγ1 h c' hc

/-! ## Level 3: the named instances -/

/-- **ERH row (BBKN Thm 1.4(b))**: if the interval input holds with D(x) ≥ x^{1/2−η} for every
η > 0 (ERH gives D = o(√x/log²x)), then AL-exp ≥ 5/8. -/
theorem row_erh {D : ℕ → ℝ} (hin : IntervalAPInput D)
    (hD : ∀ η : ℝ, 0 < η → ∀ᶠ x : ℕ in atTop, (x : ℝ) ^ (1 / 2 - η) ≤ D x) :
    LiminfGe {n | 6 ≤ n} LimitForms.expo (5 / 8) := by
  intro c' hc'
  set η := min (1 / 4) (2 * (5 / 8 - c')) with hη
  have hη0 : 0 < η := lt_min (by norm_num) (by linarith)
  have hη1 : η ≤ 1 / 4 := min_le_left _ _
  have hη2 : η ≤ 2 * (5 / 8 - c') := min_le_right _ _
  have := interval_expo hin (lam := 1 / 2 - η) (by linarith) (by linarith) (hD η hη0)
  exact this c' (by linarith)

/-- **Baker–Harman–Li row**: the shifted-prime input at α = 0.679 (k = 1) and the general gadget
give AA-exp ≥ 0.8395. -/
theorem row_baker_harman_li_gen (G : HypShparlinskiGadgetGen) {B : ℝ} (hB : 0 < B)
    (hin : ShiftedPrimeInput 0.679 B 1) :
    EssLiminfGe {n | 6 ≤ n} LimitForms.expo 0.8395 := by
  have := aa_expo_gen G hB (by norm_num) le_rfl (by norm_num) hin
  norm_num at this ⊢; exact this

/-- **Chowla row (BBKN Thm 1.4(a))**: if every coprime class mod m has a prime ≤ C_ε·m^{1+ε},
for every ε > 0, then AL-exp ≥ 3/4. -/
theorem row_chowla_leastprime (hin : ∀ ε : ℝ, 0 < ε → ∃ C : ℝ, LinnikInput (1 + ε) C) :
    LiminfGe {n | 6 ≤ n} LimitForms.expo (3 / 4) := by
  intro c' hc'
  set ε := min (1 / 2) ((3 / 4 - c') / 2) with hε
  have hε0 : 0 < ε := lt_min (by norm_num) (by linarith)
  have hε1 : ε ≤ 1 / 2 := min_le_left _ _
  have hε2 : ε ≤ (3 / 4 - c') / 2 := min_le_right _ _
  obtain ⟨C, h⟩ := hin ε hε0
  have hlt : c' < 3 / (4 * (1 + ε)) := by
    rw [lt_div_iff₀ (by linarith)]
    nlinarith
  exact leastprime_expo (by linarith) (by linarith) h c' hlt

end NTGadgetsExpo
