import NTShparlinski

/-!
# Level of distribution: Shparlinski's Theorem 1 route, and the named E–H consequences

The all-large rows from a level of distribution, with the input in counting form, plus named
Bombieri–Vinogradov and Elliott–Halberstam hypotheses (`arithmetic-of-density.md` §3.6).

* `primes_Ioc_32` (Chebyshev, from Mathlib's `pi_ge_of_four_le`, `pi_le_log4_mul_div`): at least
  a/log a primes in (a, 32a] for a ≥ 32. `few_large_divisors`: fewer than K primes above y divide
  n < y^K.
* `BadMod`, **`LevelInput ϑ A`**: for large x and M ≤ x^ϑ, at most M/(log x)^A moduli m ≤ M have a
  coprime class with no prime in [x/4, x/2].
* **`level_gadget`, proved**: the pairs p ∈ (Y, 32Y], p ∤ n, q ∈ (32Y, 1024Y] give
  ≫ Y²/(log n)² distinct moduli pq, more than the bad ones, so some pq has all its classes, and the
  class n mod p, 1 mod q gives n = F·p + r. `level_mu_bound`: μ\* ≥ n·Y/8.
* **`level_expo`**: level ϑ ⇒ AL-exp ≥ (1 + ϑ/2)/2; `level_limit`: every ϑ < ϑ₀ suffices.
* **`HypBV`**, **`HypEH`** (fields `level` and `window`, the two consequences, by different
  arguments), `HypEH.toBV`.
* Rows: **`row_bv`** (5/8: n^{5/4−o(1)}, all large n; replaces `HypRung (1/4) atTop`),
  **`row_eh_al`** (3/4: n^{3/2−ε}, all large n, independent of the Chowla row),
  **`row_eh_aa`** (AA-exp = 1: n^{2−ε}, almost all n, with `HypBalogSarkozy`).

Not proved: the passage from Bombieri–Vinogradov or E–H as usually stated to these fields. For
`level` it is short (a bad modulus contributes ≫ x/(m log x) to the error sum); for `window` it is
Baker–Harman's method at a higher level.
-/

open Filter Real

namespace NTLevel

open NTGadgets NTGadgetsGen NTGadgetsExpo NTShparlinski ExpoRungs EssLimits

/-! ## Primes in an interval (Chebyshev) -/

theorem card_primes_Ioc (a b : ℕ) (hab : a ≤ b) :
    ((Finset.Ioc a b).filter Nat.Prime).card = Nat.primeCounting b - Nat.primeCounting a := by
  have key : ∀ n, Nat.primeCounting n = ((Finset.range (n + 1)).filter Nat.Prime).card := by
    intro n
    simp [Nat.primeCounting, Nat.primeCounting', Nat.count_eq_card_filter_range]
  rw [key, key]
  have hsplit : (Finset.range (b + 1)).filter Nat.Prime =
      (Finset.range (a + 1)).filter Nat.Prime ∪ (Finset.Ioc a b).filter Nat.Prime := by
    ext x; simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_union, Finset.mem_Ioc]
    constructor
    · rintro ⟨h1, h2⟩; by_cases h : x ≤ a
      · left; exact ⟨by omega, h2⟩
      · right; exact ⟨⟨by omega, by omega⟩, h2⟩
    · rintro (⟨h1, h2⟩ | ⟨⟨h1, h3⟩, h2⟩) <;> exact ⟨by omega, h2⟩
  have hdisj : Disjoint ((Finset.range (a + 1)).filter Nat.Prime) ((Finset.Ioc a b).filter Nat.Prime) := by
    rw [Finset.disjoint_left]; intro x h1 h2
    simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_Ioc] at h1 h2; omega
  rw [hsplit, Finset.card_union_of_disjoint hdisj]; omega

/-- **At least a/log a primes in (a, 32a]** once a ≥ 32. -/
theorem primes_Ioc_32 {a : ℕ} (ha : 32 ≤ a) :
    (a : ℝ) / Real.log a ≤ ((Finset.Ioc a (32 * a)).filter Nat.Prime).card := by
  rw [card_primes_Ioc a (32 * a) (by omega)]
  have ha1 : (1 : ℝ) < a := by exact_mod_cast (by omega : 1 < a)
  have ha32 : (32 : ℝ) ≤ a := by exact_mod_cast ha
  have hl : 0 < Real.log a := Real.log_pos ha1
  have hl2 := Real.log_two_gt_d9
  have hup := Chebyshev.pi_le_log4_mul_div ha1
  rw [Nat.floor_natCast] at hup
  have hlow := Chebyshev.pi_ge_of_four_le (n := 32 * a) (by omega)
  have hpi : Nat.primeCounting a ≤ Nat.primeCounting (32 * a) :=
    Nat.monotone_primeCounting (by omega)
  rw [Nat.cast_sub hpi]
  have hsq : Real.log (Real.sqrt a) = Real.log a / 2 := by
    rw [Real.log_sqrt (by positivity)]
  have hl4 : Real.log 4 = 2 * Real.log 2 := by
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.log_pow]; norm_num
  rw [hsq, hl4] at hup
  have hl32 : Real.log ((32 * a : ℕ) : ℝ) ≤ 2 * Real.log a := by
    push_cast
    rw [Real.log_mul (by norm_num) (by positivity)]
    have : Real.log 32 ≤ Real.log a := Real.log_le_log (by norm_num) ha32
    linarith
  have hs0 : 0 < Real.sqrt a := Real.sqrt_pos.mpr (by positivity)
  have hss : Real.sqrt a * Real.sqrt a = a := Real.mul_self_sqrt (by positivity)
  have hlsq : Real.log a < 2 * Real.sqrt a := by
    have := Real.log_le_sub_one_of_pos hs0
    rw [hsq] at this; linarith
  -- lower: π(32a) ≥ 16 log 2 · a / log a
  have hL : 16 * Real.log 2 * a / Real.log a ≤ (Nat.primeCounting (32 * a) : ℝ) := by
    refine le_trans ?_ hlow
    push_cast
    have h32 : 0 < Real.log (32 * (a : ℝ)) := Real.log_pos (by linarith)
    rw [div_le_div_iff₀ hl h32]
    push_cast at hl32
    have : 0 ≤ Real.log 2 * a := by positivity
    nlinarith
  have hU : (Nat.primeCounting a : ℝ) ≤ 4 * Real.log 2 * a / Real.log a + Real.sqrt a := by
    have e : 2 * Real.log 2 * a / (Real.log a / 2) = 4 * Real.log 2 * a / Real.log a := by
      field_simp; ring
    rw [← e]; exact hup
  -- √a ≤ (12 log 2 − 1)·a/log a
  have hroot : Real.sqrt a ≤ (12 * Real.log 2 - 1) * a / Real.log a := by
    rw [le_div_iff₀ hl]
    have : Real.sqrt a * Real.log a ≤ Real.sqrt a * (2 * Real.sqrt a) :=
      mul_le_mul_of_nonneg_left hlsq.le hs0.le
    nlinarith
  have : (a : ℝ) / Real.log a + Real.sqrt a ≤ 12 * Real.log 2 * a / Real.log a := by
    have e : 12 * Real.log 2 * a / Real.log a =
        a / Real.log a + (12 * Real.log 2 - 1) * a / Real.log a := by field_simp; ring
    rw [e]; linarith
  have e2 : 16 * Real.log 2 * a / Real.log a =
      12 * Real.log 2 * a / Real.log a + 4 * Real.log 2 * a / Real.log a := by field_simp; ring
  linarith

/-- Fewer than K primes above y divide n when 1 ≤ n < y^K. -/
theorem few_large_divisors {n y K : ℕ} (hn : 1 ≤ n) (hy : 1 ≤ y) (hK : n < y ^ K)
    (S : Finset ℕ) (hS : ∀ p ∈ S, p.Prime ∧ y < p ∧ p ∣ n) : S.card < K := by
  have hdvd : ∏ p ∈ S, p ∣ n :=
    Finset.prod_primes_dvd n (fun p hp => (hS p hp).1.prime) (fun p hp => (hS p hp).2.2)
  have hle : ∏ p ∈ S, p ≤ n := Nat.le_of_dvd (by omega) hdvd
  have hpow : y ^ S.card ≤ ∏ p ∈ S, p :=
    Finset.pow_card_le_prod S (fun p => p) y (fun p hp => (hS p hp).2.1.le)
  by_contra h
  push Not at h
  have : y ^ K ≤ y ^ S.card := Nat.pow_le_pow_right hy h
  omega

/-! ## The level-of-distribution input -/

/-- A modulus m is *bad at x* if some coprime class mod m has no prime r with x ≤ 4r, 2r ≤ x. -/
def BadMod (x m : ℕ) : Prop :=
  ∃ a : ℕ, Nat.Coprime a m ∧ ∀ r : ℕ, r.Prime → r % m = a % m → x ≤ 4 * r → 2 * r ≤ x → False

open Classical in
/-- **Level ϑ, in the counting form the gadget uses**: for large x and every M ≤ x^ϑ, at most
M/(log x)^A moduli m ≤ M are bad at x. A Bombieri–Vinogradov-type bound at level ϑ with saving
(log x)^{−(A+1)} gives this, since a bad modulus m contributes ≫ x/(m log x) to the sum: so
Bombieri–Vinogradov gives every ϑ < 1/2 and Elliott–Halberstam every ϑ < 1, at every A. -/
def LevelInput (ϑ : ℝ) (A : ℕ) : Prop :=
  ∀ᶠ x : ℕ in atTop, ∀ M : ℕ, (M : ℝ) ≤ (x : ℝ) ^ ϑ →
    (((Finset.Icc 1 M).filter (fun m => BadMod x m)).card : ℝ) ≤ M / Real.log x ^ A

/-- The decomposition from a pair p < q and a prime r in the right classes. -/
theorem decomp_of_pq {n y p q r : ℕ} (hp : p.Prime) (hq : q.Prime) (hyp : y < p) (hpq : p < q)
    (hp4 : 4 < p) (h4p : 4 * p ≤ n) (hr : r.Prime) (hrp : r ≡ n [MOD p]) (hrq : r ≡ 1 [MOD q])
    (hr4 : n ≤ 4 * r) (hr2 : 2 * r ≤ n) :
    DecompG 2 y y ((n : ℝ) / 4) n := by
  have hqodd : q % 2 = 1 := by
    rcases hq.eq_two_or_odd with h | h
    · omega
    · exact h
  have hrn : r ≤ n := by omega
  have hpdvd : p ∣ n - r := (Nat.modEq_iff_dvd' hrn).mp hrp
  have hqdvd : q ∣ r - 1 := (Nat.modEq_iff_dvd' hr.one_lt.le).mp hrq.symm
  obtain ⟨F, hF⟩ := hpdvd
  have hnr : n = F * p + r := by
    have : n - r + r = n := Nat.sub_add_cancel hrn
    rw [hF] at this; linarith [this]
  have hF2 : 2 ≤ F := by
    by_contra h
    push Not at h
    have : F * p ≤ p := by nlinarith
    omega
  have hFr : F < r := by
    have : F * p ≤ n := by omega
    have : F * 4 < n := by nlinarith
    omega
  refine ⟨F, p, q, r, hF2, hp, hq, hr, hqodd, hqdvd, ?_, ?_, hnr, ?_, ?_, ?_, ?_⟩
  · intro h
    have : r ≤ p - 1 := Nat.le_of_dvd (by omega) h
    omega
  · intro h
    have : r ≤ F := Nat.le_of_dvd (by omega) h
    omega
  · have : n ≤ 2 * (F * p) := by omega
    have : (n : ℝ) ≤ 2 * ((F * p : ℕ) : ℝ) := by exact_mod_cast this
    push_cast at this ⊢; linarith
  · exact_mod_cast hyp.le
  · exact_mod_cast (show y ≤ q by omega)
  · have : (n : ℝ) ≤ 4 * r := by exact_mod_cast hr4
    linarith

/-- Products p·q with p < q primes determine (p, q). -/
theorem mul_inj_of_lt {p q p' q' : ℕ} (hp : p.Prime) (hq : q.Prime) (hp' : p'.Prime)
    (hq' : q'.Prime) (h1 : p < q) (h2 : p' < q') (h : p * q = p' * q') : p = p' ∧ q = q' := by
  have hd : p ∣ p' * q' := ⟨q, h.symm⟩
  rcases (Nat.Prime.dvd_mul hp).mp hd with h3 | h3
  · have e : p = p' := (Nat.prime_dvd_prime_iff_eq hp hp').mp h3
    subst e
    exact ⟨rfl, Nat.eq_of_mul_eq_mul_left hp.pos h⟩
  · have e : p = q' := (Nat.prime_dvd_prime_iff_eq hp hq').mp h3
    subst e
    have hd2 : q ∣ p' * p := ⟨p, by rw [← h]; ring⟩
    rcases (Nat.Prime.dvd_mul hq).mp hd2 with h4 | h4
    · have := Nat.le_of_dvd hp'.pos h4; omega
    · have := Nat.le_of_dvd hp.pos h4; omega

open Classical in
/-- **The level gadget (Shparlinski's Theorem 1 route), proved.** With the level-ϑ input at
A = 3 and a size function Y with, eventually, 32 ≤ Y(n), n < Y(n)^K, 2^15·Y(n)² ≤ n^ϑ,
2^12·Y(n) ≤ n, K ≤ Y(n)/(2 log Y(n)) and log n > 2^17, every large n has a decomposition with
A = 2, p, q ≥ Y(n) and r ≥ n/4. The pairs p ∈ (Y, 32Y] (p ∤ n), q ∈ (32Y, 1024Y] give
≫ Y²/(log n)² distinct moduli pq ≤ 2^15·Y², more than the ≤ 2^15·Y²/(log n)³ bad ones. -/
theorem level_gadget {ϑ : ℝ} (hin : LevelInput ϑ 3) (Y : ℕ → ℕ) (K : ℕ)
    (hY : ∀ᶠ n : ℕ in atTop, 32 ≤ Y n ∧ n < Y n ^ K ∧ ((2 ^ 15 * Y n ^ 2 : ℕ) : ℝ) ≤ (n : ℝ) ^ ϑ ∧
      2 ^ 12 * Y n ≤ n ∧ (K : ℝ) ≤ Y n / (2 * Real.log (Y n)) ∧ (2 : ℝ) ^ 17 < Real.log n) :
    ∀ᶠ n : ℕ in atTop, DecompG 2 (Y n) (Y n) ((n : ℝ) / 4) n := by
  filter_upwards [hin, hY] with n hI ⟨hy32, hyK, hyM, hyn, hKy, hlogn⟩
  set y := Y n
  have hn1 : 1 ≤ n := by omega
  have hy1 : (1 : ℝ) < y := by exact_mod_cast (by omega : 1 < y)
  have hly : 0 < Real.log y := Real.log_pos hy1
  have hyle : (y : ℝ) ≤ n := by exact_mod_cast (by omega : y ≤ n)
  have hlyn : Real.log y ≤ Real.log n := Real.log_le_log (by linarith) hyle
  have hln : 0 < Real.log n := by linarith
  -- the p's
  set Pall := (Finset.Ioc y (32 * y)).filter Nat.Prime
  set P := Pall.filter (fun p => ¬ p ∣ n)
  set T := Pall.filter (fun p => p ∣ n)
  have hT : T.card < K := few_large_divisors hn1 (by omega) hyK T (fun p hp => by
    simp only [T, Pall, Finset.mem_filter, Finset.mem_Ioc] at hp
    exact ⟨hp.1.2, hp.1.1.1, hp.2⟩)
  have hPT : P.card + T.card = Pall.card := by
    have := Finset.card_filter_add_card_filter_not (s := Pall) (fun p => ¬ p ∣ n)
    simp only [not_not] at this; exact this
  have hPall := primes_Ioc_32 hy32
  have hP : (y : ℝ) / (2 * Real.log y) ≤ P.card := by
    have h1 : (Pall.card : ℝ) = P.card + T.card := by exact_mod_cast hPT.symm
    have h2 : (T.card : ℝ) ≤ K := by exact_mod_cast hT.le
    have e : (y : ℝ) / Real.log y = y / (2 * Real.log y) + y / (2 * Real.log y) := by
      field_simp; ring
    linarith
  -- the q's
  set Q := (Finset.Ioc (32 * y) (32 * (32 * y))).filter Nat.Prime
  have hQ : (y : ℝ) / (2 * Real.log y) ≤ Q.card := by
    have h := primes_Ioc_32 (a := 32 * y) (by omega)
    have hl32 : Real.log ((32 * y : ℕ) : ℝ) ≤ 2 * Real.log y := by
      push_cast
      rw [Real.log_mul (by norm_num) (by positivity)]
      have : Real.log 32 ≤ Real.log y := Real.log_le_log (by norm_num) (by exact_mod_cast hy32)
      linarith
    have hl0 : 0 < Real.log ((32 * y : ℕ) : ℝ) := Real.log_pos (by exact_mod_cast (by omega : 1 < 32 * y))
    refine le_trans ?_ h
    rw [div_le_div_iff₀ (by positivity) hl0]
    push_cast at hl32 ⊢
    have : (0 : ℝ) ≤ y := by positivity
    nlinarith
  -- distinct moduli
  set img := (P ×ˢ Q).image (fun pq : ℕ × ℕ => pq.1 * pq.2)
  have hinj : Set.InjOn (fun pq : ℕ × ℕ => pq.1 * pq.2) ((P ×ˢ Q : Finset (ℕ × ℕ)) : Set (ℕ × ℕ)) := by
    rintro ⟨p, q⟩ h1 ⟨p', q'⟩ h2 h
    simp only [Finset.coe_product, Set.mem_prod, Finset.mem_coe, Finset.mem_product, P, Pall, Q, Finset.mem_filter,
      Finset.mem_Ioc] at h1 h2
    simp only at h
    obtain ⟨e1, e2⟩ := mul_inj_of_lt h1.1.1.2 h1.2.2 h2.1.1.2 h2.2.2 (by omega) (by omega) h
    rw [e1, e2]
  have himg : (img.card : ℝ) = P.card * Q.card := by
    rw [Finset.card_image_of_injOn hinj, Finset.card_product]; push_cast; ring
  set M := 2 ^ 15 * y ^ 2
  set B := (Finset.Icc 1 M).filter (fun m => BadMod n m)
  have hB := hI M hyM
  have hlt : B.card < img.card := by
    have h1 : (y : ℝ) ^ 2 / (4 * Real.log n ^ 2) ≤ img.card := by
      rw [himg]
      have h2 : (y : ℝ) ^ 2 / (4 * Real.log n ^ 2) ≤ (y / (2 * Real.log y)) * (y / (2 * Real.log y)) := by
        rw [div_mul_div_comm, div_le_div_iff₀ (by positivity) (by positivity)]
        have : Real.log y * Real.log y ≤ Real.log n ^ 2 := by nlinarith
        nlinarith [sq_nonneg (y : ℝ)]
      exact h2.trans (mul_le_mul hP hQ (by positivity) (by positivity))
    have h3 : ((M : ℕ) : ℝ) / Real.log n ^ 3 < (y : ℝ) ^ 2 / (4 * Real.log n ^ 2) := by
      simp only [M]; push_cast
      rw [div_lt_div_iff₀ (by positivity) (by positivity)]
      have hy2 : (0 : ℝ) < y ^ 2 := by positivity
      have : (2 : ℝ) ^ 15 * 4 * Real.log n ^ 2 < Real.log n ^ 3 := by
        have : Real.log n ^ 3 = Real.log n * Real.log n ^ 2 := by ring
        rw [this]
        have : (0 : ℝ) < Real.log n ^ 2 := by positivity
        nlinarith
      nlinarith
    exact_mod_cast hB.trans_lt (h3.trans_le h1)
  obtain ⟨m, hm, hmB⟩ := Finset.exists_mem_notMem_of_card_lt_card hlt
  simp only [img, Finset.mem_image, Finset.mem_product] at hm
  obtain ⟨⟨p, q⟩, ⟨hpP, hqQ⟩, rfl⟩ := hm
  simp only [P, Pall, Q, Finset.mem_filter, Finset.mem_Ioc] at hpP hqQ
  obtain ⟨⟨⟨hyp, hp32⟩, hp⟩, hpn⟩ := hpP
  obtain ⟨⟨hq1, hq2⟩, hq⟩ := hqQ
  have hpq : p < q := by omega
  have hmM : p * q ∈ Finset.Icc 1 M := by
    rw [Finset.mem_Icc]
    refine ⟨Nat.mul_pos hp.pos hq.pos, ?_⟩
    calc p * q ≤ (32 * y) * (32 * (32 * y)) := Nat.mul_le_mul hp32 hq2
      _ = M := by simp only [M]; ring
  have hgood : ¬ BadMod n (p * q) := fun h => hmB (Finset.mem_filter.mpr ⟨hmM, h⟩)
  have hcop : Nat.Coprime p q := (Nat.coprime_primes hp hq).mpr hpq.ne
  obtain ⟨a, ha1, ha2⟩ := Nat.chineseRemainder hcop n 1
  have hap : Nat.Coprime a p := by
    rw [Nat.coprime_comm, Nat.Prime.coprime_iff_not_dvd hp]
    intro h
    have h0 : n % p = 0 := by
      have : a % p = n % p := ha1
      rw [← this]; exact Nat.mod_eq_zero_of_dvd h
    exact hpn (Nat.dvd_of_mod_eq_zero h0)
  have haq : Nat.Coprime a q := by
    rw [Nat.coprime_comm, Nat.Prime.coprime_iff_not_dvd hq]
    intro h
    have : a % q = 1 % q := ha2
    rw [Nat.mod_eq_zero_of_dvd h, Nat.one_mod_eq_one.mpr (by omega)] at this
    exact absurd this (by norm_num)
  have hex : ∃ r : ℕ, r.Prime ∧ r % (p * q) = a % (p * q) ∧ n ≤ 4 * r ∧ 2 * r ≤ n := by
    by_contra h
    push Not at h
    exact hgood ⟨a, Nat.Coprime.mul_right hap haq, fun r hr h1 h2 h3 => absurd h3 (h r hr h1 h2).not_ge⟩
  obtain ⟨r, hr, hrmod, hr4, hr2⟩ := hex
  have hrp : r ≡ n [MOD p] := ((Nat.ModEq.of_mul_right q hrmod).trans ha1)
  have hrq : r ≡ 1 [MOD q] := ((Nat.ModEq.of_mul_left p hrmod).trans ha2)
  exact decomp_of_pq hp hq hyp hpq (by omega) (by omega) hr hrp hrq hr4 hr2

/-- μ\*(n) ≥ n·Y(n)/8 for all large n, from the level gadget. -/
theorem level_mu_bound {ϑ : ℝ} (hin : LevelInput ϑ 3) (Y : ℕ → ℕ) (K : ℕ)
    (hY : ∀ᶠ n : ℕ in atTop, 32 ≤ Y n ∧ n < Y n ^ K ∧ ((2 ^ 15 * Y n ^ 2 : ℕ) : ℝ) ≤ (n : ℝ) ^ ϑ ∧
      2 ^ 12 * Y n ≤ n ∧ (K : ℝ) ≤ Y n / (2 * Real.log (Y n)) ∧ (2 : ℝ) ^ 17 < Real.log n) :
    ∀ᶠ n : ℕ in atTop, (n : ℝ) * Y n / 8 ≤ Part0Mu.muStar n := by
  filter_upwards [level_gadget hin Y K hY, hY] with n hD hYall
  obtain ⟨-, -, -, hYn, -, -⟩ := hYall
  have hmu := mu_ge_gen (by norm_num) (by positivity) (by positivity) (by positivity) hD
  refine le_trans ?_ hmu
  have hyn : ((Y n : ℕ) : ℝ) * 8 ≤ n := by
    have : Y n * 8 ≤ n := by omega
    exact_mod_cast this
  have hy0 : (0 : ℝ) ≤ Y n := by positivity
  have hn0 : (0 : ℝ) ≤ n := by positivity
  unfold gbound
  refine le_min (le_min ?_ ?_) (le_min ?_ ?_)
  · apply le_of_eq; ring
  · nlinarith
  · nlinarith
  · nlinarith

/-- **The size conditions for Y = ⌊n^β⌋**, whenever 0 < β, 2β < ϑ and β < 1. -/
theorem level_sizes {ϑ β : ℝ} (hβ0 : 0 < β) (hβl : β < ϑ / 2) (hβ1 : β < 1) :
    ∃ K : ℕ, ∀ᶠ n : ℕ in atTop, 32 ≤ ⌊(n : ℝ) ^ β⌋₊ ∧ n < ⌊(n : ℝ) ^ β⌋₊ ^ K ∧
      ((2 ^ 15 * ⌊(n : ℝ) ^ β⌋₊ ^ 2 : ℕ) : ℝ) ≤ (n : ℝ) ^ ϑ ∧ 2 ^ 12 * ⌊(n : ℝ) ^ β⌋₊ ≤ n ∧
      (K : ℝ) ≤ ⌊(n : ℝ) ^ β⌋₊ / (2 * Real.log ⌊(n : ℝ) ^ β⌋₊) ∧ (2 : ℝ) ^ 17 < Real.log n := by
  set lam := ϑ
  set K : ℕ := ⌈1 / β⌉₊ + 1
  have hKβ : 1 < (K : ℝ) * β := by
    have h1 : 1 / β ≤ ⌈1 / β⌉₊ := Nat.le_ceil _
    have h2 : (K : ℝ) = ⌈1 / β⌉₊ + 1 := by simp [K]
    rw [h2]
    have : 1 / β * β = 1 := by field_simp
    nlinarith
  set Y : ℕ → ℕ := fun n => ⌊(n : ℝ) ^ β⌋₊
  have hlogo : ∀ᶠ n : ℕ in atTop, Real.log n ≤ 1 / (4 * K) * (n : ℝ) ^ β := by
    have h := (isLittleO_log_rpow_atTop hβ0).bound (c := 1 / (4 * K)) (by positivity)
    have h' := tendsto_natCast_atTop_atTop.eventually h
    filter_upwards [h', eventually_ge_atTop 1] with n hn hn1
    have hn1' : (1 : ℝ) ≤ n := by exact_mod_cast hn1
    rw [Real.norm_of_nonneg (Real.log_nonneg hn1'),
      Real.norm_of_nonneg (Real.rpow_nonneg (by positivity) _)] at hn
    exact hn
  have hlogbig : ∀ᶠ n : ℕ in atTop, (2 : ℝ) ^ 17 < Real.log n :=
    (Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop).eventually (eventually_gt_atTop _)
  have hY : ∀ᶠ n : ℕ in atTop, 32 ≤ Y n ∧ n < Y n ^ K ∧
      ((2 ^ 15 * Y n ^ 2 : ℕ) : ℝ) ≤ (n : ℝ) ^ lam ∧ 2 ^ 12 * Y n ≤ n ∧
      (K : ℝ) ≤ Y n / (2 * Real.log (Y n)) ∧ (2 : ℝ) ^ 17 < Real.log n := by
    filter_upwards [ev_rpow_ge hβ0 32, ev_pow_le (by linarith : (1 : ℝ) < K * β) (2 ^ (K + 1)),
      ev_pow_le (by linarith : 2 * β < lam) (2 ^ 15),
      ev_pow_le hβ1 (2 ^ 12), hlogo, hlogbig, eventually_ge_atTop 1] with n h4 hK hDl hn hlo hlb hn1
    have hn0 : (0 : ℝ) < n := by exact_mod_cast hn1
    have hx0 : 0 ≤ (n : ℝ) ^ β := (Real.rpow_pos_of_pos hn0 β).le
    have hYle : (Y n : ℝ) ≤ (n : ℝ) ^ β := Nat.floor_le hx0
    have hYge : (n : ℝ) ^ β / 2 ≤ Y n := floor_ge_half (by linarith)
    have hY32 : 32 ≤ Y n := Nat.le_floor (by exact_mod_cast h4)
    refine ⟨hY32, ?_, ?_, ?_, ?_, hlb⟩
    · have hpow : ((n : ℝ) ^ β / 2) ^ K ≤ (Y n : ℝ) ^ K := pow_le_pow_left₀ (by positivity) hYge K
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
          nlinarith [mul_pos hn0 h2K]
        linarith
      exact_mod_cast this
    · rw [show ((2 ^ 15 * Y n ^ 2 : ℕ) : ℝ) = (2 : ℝ) ^ 15 * (Y n : ℝ) ^ 2 by push_cast; ring]
      have hY2 : (Y n : ℝ) ^ 2 ≤ (n : ℝ) ^ (2 * β) := by
        rw [show (2 : ℝ) * β = β * (2 : ℕ) by push_cast; ring, Real.rpow_mul_natCast hn0.le]
        exact pow_le_pow_left₀ (by positivity) hYle 2
      calc (2 : ℝ) ^ 15 * (Y n : ℝ) ^ 2 ≤ 2 ^ 15 * (n : ℝ) ^ (2 * β) :=
            mul_le_mul_of_nonneg_left hY2 (by positivity)
        _ ≤ (n : ℝ) ^ lam := hDl
    · have : (2 : ℝ) ^ 12 * (Y n : ℝ) ≤ n := by
        calc (2 : ℝ) ^ 12 * (Y n : ℝ) ≤ 2 ^ 12 * (n : ℝ) ^ β :=
              mul_le_mul_of_nonneg_left hYle (by positivity)
          _ ≤ (n : ℝ) ^ (1 : ℝ) := hn
          _ = n := Real.rpow_one _
      exact_mod_cast this
    · have hY1 : (1 : ℝ) < Y n := by exact_mod_cast (by omega : 1 < Y n)
      have hlY : 0 < Real.log (Y n) := Real.log_pos hY1
      have hYn : (Y n : ℝ) ≤ n := hYle.trans (by
        calc (n : ℝ) ^ β ≤ 2 ^ 12 * (n : ℝ) ^ β := by nlinarith
          _ ≤ (n : ℝ) ^ (1 : ℝ) := hn
          _ = n := Real.rpow_one _)
      have hll : Real.log (Y n) ≤ Real.log n := Real.log_le_log (by linarith) hYn
      have hK0 : (0 : ℝ) < K := by positivity
      rw [le_div_iff₀ (by positivity)]
      have : (K : ℝ) * (2 * Real.log n) ≤ (n : ℝ) ^ β / 2 := by
        have := mul_le_mul_of_nonneg_left hlo (by positivity : (0 : ℝ) ≤ 2 * K)
        have e : 2 * (K : ℝ) * (1 / (4 * K) * (n : ℝ) ^ β) = (n : ℝ) ^ β / 2 := by
          field_simp; ring
        nlinarith
      nlinarith
  exact ⟨K, hY⟩

/-- **Level ϑ ⇒ AL-exp ≥ (1 + ϑ/2)/2**, i.e. μ\* ≥ n^{1+ϑ/2−o(1)} for all large n. -/
theorem level_expo {ϑ : ℝ} (hin : LevelInput ϑ 3) (hl0 : 0 < ϑ) (hl1 : ϑ ≤ 1) :
    LiminfGe {n | 6 ≤ n} LimitForms.expo ((1 + ϑ / 2) / 2) := by
  intro c' hc'
  set lam := ϑ
  set β := (max (2 * c' - 1) 0 + lam / 2) / 2 with hβdef
  have hmx : max (2 * c' - 1) 0 < lam / 2 := max_lt (by linarith) (by linarith)
  have hβ0 : 0 < β := by have := le_max_right (2 * c' - 1) 0; rw [hβdef]; linarith
  have hβl : β < lam / 2 := by rw [hβdef]; linarith
  have hβc : 2 * c' - 1 < β := by have := le_max_left (2 * c' - 1) 0; rw [hβdef]; linarith
  have hβ1 : β < 1 := by linarith
  obtain ⟨K, hY⟩ := level_sizes (ϑ := lam) hβ0 hβl hβ1
  set Y : ℕ → ℕ := fun n => ⌊(n : ℝ) ^ β⌋₊
  have hmu := level_mu_bound hin Y K hY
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

/-- **Level below ϑ₀ ⇒ AL-exp ≥ (1 + ϑ₀/2)/2.** -/
theorem level_limit {ϑ₀ : ℝ} (h0 : 0 < ϑ₀) (h1 : ϑ₀ ≤ 1)
    (hin : ∀ ϑ : ℝ, 0 < ϑ → ϑ < ϑ₀ → LevelInput ϑ 3) :
    LiminfGe {n | 6 ≤ n} LimitForms.expo ((1 + ϑ₀ / 2) / 2) := by
  intro c' hc'
  set m := max (4 * c' - 2) 0
  have hm : m < ϑ₀ := max_lt (by linarith) h0
  set ϑ := (ϑ₀ + m) / 2
  have hϑ0 : 0 < ϑ := by have := le_max_right (4 * c' - 2) 0; simp only [ϑ]; linarith
  have hϑ1 : ϑ < ϑ₀ := by simp only [ϑ]; linarith
  have hϑc : c' < (1 + ϑ / 2) / 2 := by
    have := le_max_left (4 * c' - 2) 0; simp only [ϑ]; linarith
  exact level_expo (hin ϑ hϑ0 hϑ1) hϑ0 (by linarith) c' hϑc

/-! ## The named inputs -/

/-- **Bombieri–Vinogradov, in the form the gadget consumes**: the level input at every ϑ < 1/2
and every A. -/
structure HypBV : Prop where
  level : ∀ ϑ : ℝ, 0 < ϑ → ϑ < 1 / 2 → ∀ A : ℕ, LevelInput ϑ A

/-- **The two consequences of Elliott–Halberstam the project uses**, kept as separate fields
because they come by different arguments: `level` is the level input at every ϑ < 1 (as for
`HypBV`); `window` is the shifted-prime window count at every α < 1, which is Baker–Harman's sieve
method run at level 1 − ε (Shparlinski's §5 remark). Neither is a consequence of the other here. -/
structure HypEH : Prop where
  level : ∀ ϑ : ℝ, 0 < ϑ → ϑ < 1 → ∀ A : ℕ, LevelInput ϑ A
  window : ∀ α : ℝ, α < 1 → ∃ K : ℕ, ∃ B : ℝ, 2 ≤ K ∧ 0 < B ∧ WindowInput α K B 1

/-- E–H contains Bombieri–Vinogradov. -/
theorem HypEH.toBV (H : HypEH) : HypBV := ⟨fun ϑ h0 h1 A => H.level ϑ h0 (by linarith) A⟩

/-- **Shparlinski's Theorem 1 row, from Bombieri–Vinogradov**: AL-exp ≥ 5/8, i.e.
μ\* ≥ n^{5/4−o(1)} for all large n. Replaces the bare `HypRung (1/4) atTop` of `ExpoRungs`. -/
theorem row_bv (H : HypBV) : LiminfGe {n | 6 ≤ n} LimitForms.expo (5 / 8) := by
  have := level_limit (ϑ₀ := 1 / 2) (by norm_num) (by norm_num)
    (fun ϑ h0 h1 => H.level ϑ h0 h1 3)
  norm_num at this ⊢; exact this

/-- **E–H, all large n**: AL-exp ≥ 3/4, i.e. μ\* ≥ n^{3/2−ε} for all large n, every ε > 0 —
the same rung as Chowla (`row_chowla_leastprime`), by an independent route. -/
theorem row_eh_al (H : HypEH) : LiminfGe {n | 6 ≤ n} LimitForms.expo (3 / 4) := by
  have := level_limit (ϑ₀ := 1) (by norm_num) le_rfl (fun ϑ h0 h1 => H.level ϑ h0 h1 3)
  norm_num at this ⊢; exact this

/-- **E–H, almost all n**: AA-exp = 1, i.e. μ\* ≥ n^{2−ε} for almost all n, every ε > 0, with
Balog–Sárközy as the only other hypothesis. -/
theorem row_eh_aa (H : HypEH) {c c₁ : ℝ} (BS : HypBalogSarkozy c c₁) (hc : 0 ≤ c)
    (hc₁ : 0 < c₁) : EssLiminfGe {n | 6 ≤ n} LimitForms.expo 1 :=
  aa_ess_lim_one_shp BS hc hc₁ H.window

end NTLevel
