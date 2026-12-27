import NTGadgets
import MuStarDec

/-!
# The gadgets with arbitrary size functions; the all-large gadgets proved

An earlier version of `NTGadgets` stated the all-large gadget as a hypothesis with a linear foreign block r ≥ n/A. BBKN's own two routes
(arXiv:1001.4829 §§5.3–5.4) differ: under ERH r is linear (their Lemma 5.1 gives a prime in a
progression inside an interval), but under Chowla r is only about pq. This file therefore:

* `DecompG A P Q R n`: a decomposition n = F·p + r (the coherent shape of `ExpoRungs.Decomp`) with
  F·p ≥ n/A and arbitrary sizes p ≥ P, q ≥ Q, r ≥ R — no polynomial form assumed;
* `mu_ge_gen`: **μ\*(n) ≥ min{(n/A)·P/4, Q·R, R²/4, (n/A)·R}**, the general mechanism
  (BBKN's (5.1), m\* = Ω(min{p²k, pkr, qr}), with the constants written out);
* `prime_not_dvd`: if Y^K > n ≥ 1, some prime p with Y < p ≤ 2^K·Y does not divide n (K Bertrand
  intervals; distinct primes dividing n would multiply past n);
* `IntervalAPInput D`: for all large x, every coprime progression a mod m with m ≤ D(x) has a prime
  r with x/4 ≤ r ≤ x/2 — BBKN's Lemma 5.1 ("Bertrand for Dirichlet primes"), which ERH gives with
  D(x) = o(√x/log²x);
* **`interval_gadget`, proved**: for any size function Y with 4 ≤ Y(n), n < Y(n)^K,
  2^{2K+1}·Y(n)² ≤ D(n) and 2^{K+2}·Y(n) ≤ n eventually, every large n has a decomposition with
  A = 2, p, q ≥ Y(n), r ≥ n/4; hence (`interval_mu_bound`) **μ\*(n) ≥ n·Y(n)/8** for all large n.
  Under ERH, Y(n) ≍ n^{1/4}/log n gives μ\* ≫ n^{5/4}/log n, BBKN's Theorem 1.4(b) with the log
  factor explicit.
* **`leastprime_gadget`, proved**: BBKN's Chowla route. From `LinnikInput L C` and size functions
  Y, Z, T with the stated eventual inequalities, a decomposition with p ≥ Y(n), q ≥ Z(n) and
  r ≥ Y(n)·Z(n)·(T(n) − 2). Taking Y ≍ Z ≍ n^{1/(2L)−ε} (the gadget needs q > p) and T constant gives
  μ\* ≫ n^{3/(2L)−O(ε)} for 1 ≤ L < 2: n^{3/2−O(ε)} under Chowla (L = 1 + ε), BBKN's Theorem 1.4(a).
* `HypShparlinskiGadgetGen`, `aa_general`: the almost-all gadget with an arbitrary input count ρ
  and target size s; the bound holds for almost all n whenever (log x)³(x + s(x)²)/ρ(x) = o(x).
* `expo_ge_of_bound`: any eventual lower bound g(n) ≤ μ\*(n) whose log-ratio log g/log C(n,2) is
  eventually above c' gives the exponent statement — so no polynomial form is needed downstream either.
-/

open Filter Real

namespace NTGadgetsGen

open NTGadgets ExpoRungs EssLimits

/-! ## The general size mechanism -/

/-- A coherent decomposition n = F·p + r with F·p ≥ n/A and sizes p ≥ P, q ≥ Q, r ≥ R. -/
def DecompG (A P Q R : ℝ) (n : ℕ) : Prop :=
  ∃ F p q r : ℕ, 2 ≤ F ∧ p.Prime ∧ q.Prime ∧ r.Prime ∧ q % 2 = 1 ∧ q ∣ r - 1 ∧ ¬ r ∣ p - 1 ∧
    ¬ r ∣ F ∧ n = F * p + r ∧ (n : ℝ) / A ≤ F * p ∧ P ≤ p ∧ Q ≤ q ∧ R ≤ r

/-- The bound the mechanism delivers. -/
noncomputable def gbound (A P Q R : ℝ) (n : ℕ) : ℝ :=
  min (min ((n : ℝ) / A * P / 4) (Q * R)) (min (R * R / 4) ((n : ℝ) / A * R))

/-- **gbound ≤ μ\*_dec(n)** for a decomposition with these sizes (the bound passes through the
gadget value, `MuStarDec`). -/
theorem gbound_le_muStarDec_gen {n : ℕ} {A P Q R : ℝ} (hA : 1 ≤ A) (hP : 0 ≤ P) (hQ : 0 ≤ Q) (hR : 0 ≤ R)
    (h : DecompG A P Q R n) : gbound A P Q R n ≤ MuStarDec.muStarDec n := by
  obtain ⟨F, p, q, r, hF, hp, hq, hr, hqo, hqr, hrp, hrF, hnd, hFp, hpP, hqQ, hrR⟩ := h
  have : Fact p.Prime := ⟨hp⟩
  have : Fact r.Prime := ⟨hr⟩
  have hmu := MuStarDec.le_muStarDec (n := n) (F := F) (p := p) (b := 1) (q := q) (r := r)
    ⟨by omega, hp, le_rfl, hq, hqo, hr, hqr, by rwa [pow_one], hrF, by rw [pow_one]; exact hnd⟩
  rw [pow_one] at hmu
  set b := gbound A P Q R n with hb
  have hA0 : 0 < A := by linarith
  have hnA : 0 ≤ (n : ℝ) / A := by positivity
  have hb1 : b ≤ (n : ℝ) / A * P / 4 := (min_le_left _ _).trans (min_le_left _ _)
  have hb2 : b ≤ Q * R := (min_le_left _ _).trans (min_le_right _ _)
  have hb3 : b ≤ R * R / 4 := (min_le_right _ _).trans (min_le_left _ _)
  have hb4 : b ≤ (n : ℝ) / A * R := (min_le_right _ _).trans (min_le_right _ _)
  have hp2 : (2 : ℝ) ≤ p := by exact_mod_cast hp.two_le
  have hr2 : (2 : ℝ) ≤ r := by exact_mod_cast hr.two_le
  have hF2 : (2 : ℝ) ≤ F := by exact_mod_cast hF
  have hFp4 : (n : ℝ) / A * P / 4 ≤ F * p * p / 4 := by
    have := mul_le_mul hFp hpP hP (by positivity)
    linarith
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
    · -- F·C(p,2) ≥ F·p·p/4
      subst hy
      have h2 := two_pairs_real p hp.one_lt.le
      push_cast
      have : (F : ℝ) * ArkCore.pairs p = F * p * (p - 1) / 2 := by rw [mul_assoc, h2]; ring
      rw [this]
      have : (F : ℝ) * p * p / 4 ≤ F * p * (p - 1) / 2 := by
        have : (0 : ℝ) ≤ F * p := by positivity
        nlinarith
      linarith
    · -- the within-class cross term
      subst hy
      split_ifs with hodd
      · push_cast
        have : (F : ℝ) * p * p / 4 ≤ F * p ^ 2 := by
          have : (0 : ℝ) ≤ F * p * p := by positivity
          nlinarith
        linarith
      · have h4 : (F : ℝ) ≤ 4 * ((F / 2 : ℕ) : ℝ) := by
          have : F ≤ 4 * (F / 2) := by omega
          exact_mod_cast this
        push_cast
        have : (0 : ℝ) ≤ p * p := by positivity
        have : (F : ℝ) * p * p / 4 ≤ ((F / 2 : ℕ) : ℝ) * p ^ 2 := by
          nlinarith [mul_le_mul_of_nonneg_right h4 this]
        linarith
    · -- the foreign orbital orb(r, q) = min(rq, C(r,2))
      subst hy
      unfold ArkCore.orb
      have hqo' : ¬ q % 2 = 0 := by omega
      simp only [hqo', Bool.false_eq_true, false_or, if_false]
      rw [Nat.cast_min]
      apply le_min
      · push_cast
        have := mul_le_mul hrR hqQ hQ (by positivity)
        nlinarith
      · have h2 := two_pairs_real r hr.one_lt.le
        have : (ArkCore.pairs r : ℝ) = r * (r - 1) / 2 := by linarith
        rw [this]
        have hrr : (r : ℝ) / 2 ≤ r - 1 := by linarith
        have hRR : R * R ≤ (r : ℝ) * r := mul_le_mul hrR hrR hR (by positivity)
        have : (r : ℝ) * r / 4 ≤ r * (r - 1) / 2 := by nlinarith
        linarith
    · -- the cross orbital F·p·r
      subst hy
      push_cast
      have := mul_le_mul hFp hrR hR (by positivity)
      linarith
  have hne : (SigmaHalf.cfg p q F p r).parts.flatMap E6.CPart.safeTerms ++
      E6.crossN (SigmaHalf.cfg p q F p r).sizes ≠ [] := by
    simp [SigmaHalf.cfg, E6.CPart.safeTerms]
  have hs : ⌈b⌉₊ ≤ (SigmaHalf.cfg p q F p r).safe := E6.le_minL key hne
  calc b ≤ ⌈b⌉₊ := Nat.le_ceil b
    _ ≤ (MuStarDec.muStarDec n : ℝ) := by exact_mod_cast hs.trans hmu

/-- **μ\*(n) ≥ min{(n/A)·P/4, Q·R, R²/4, (n/A)·R}** for a decomposition with these sizes. -/
theorem mu_ge_gen {n : ℕ} {A P Q R : ℝ} (hA : 1 ≤ A) (hP : 0 ≤ P) (hQ : 0 ≤ Q) (hR : 0 ≤ R)
    (h : DecompG A P Q R n) : gbound A P Q R n ≤ Part0Mu.muStar n :=
  (gbound_le_muStarDec_gen hA hP hQ hR h).trans (by exact_mod_cast MuStarDec.muStarDec_le n)

/-! ## A prime in (Y, 2^K·Y] not dividing n -/

/-- Either some prime in (Y, 2^i·Y] avoids n, or a divisor d of n with d ≥ Y^i has all its prime
factors ≤ 2^i·Y. -/
theorem avoid_step (n Y : ℕ) (hY : 1 ≤ Y) (i : ℕ) :
    (∃ p, p.Prime ∧ Y < p ∧ p ≤ 2 ^ i * Y ∧ ¬ p ∣ n) ∨
    (∃ d, d ∣ n ∧ Y ^ i ≤ d ∧ ∀ p, p.Prime → 2 ^ i * Y < p → ¬ p ∣ d) := by
  induction i with
  | zero =>
    right
    refine ⟨1, one_dvd n, by simp, fun p hp _ h => hp.one_lt.ne' (Nat.dvd_one.mp h)⟩
  | succ i ih =>
    rcases ih with ⟨p, hp, h1, h2, h3⟩ | ⟨d, hd, hdY, hdp⟩
    · left
      have : 2 ^ i * Y ≤ 2 ^ (i + 1) * Y := Nat.mul_le_mul_right Y (Nat.pow_le_pow_right (by norm_num) (by omega))
      exact ⟨p, hp, h1, h2.trans this, h3⟩
    · have hz2 : 2 ^ (i + 1) * Y = 2 * (2 ^ i * Y) := by ring
      have hzY : Y ≤ 2 ^ i * Y := Nat.le_mul_of_pos_left Y (Nat.two_pow_pos i)
      obtain ⟨p, hp, hlt, hle⟩ := Nat.exists_prime_lt_and_le_two_mul (2 ^ i * Y)
        (by positivity)
      have hpY : Y < p := lt_of_le_of_lt hzY hlt
      by_cases hpn : p ∣ n
      · right
        have hcop : Nat.Coprime p d := (Nat.Prime.coprime_iff_not_dvd hp).mpr (hdp p hp hlt)
        refine ⟨p * d, hcop.mul_dvd_of_dvd_of_dvd hpn hd, ?_, ?_⟩
        · calc Y ^ (i + 1) = Y ^ i * Y := pow_succ _ _
            _ ≤ d * p := Nat.mul_le_mul hdY hpY.le
            _ = p * d := mul_comm _ _
        · intro p' hp' hlt' hdiv
          rcases (Nat.Prime.dvd_mul hp').mp hdiv with h | h
          · have := (Nat.prime_dvd_prime_iff_eq hp' hp).mp h
            rw [hz2] at hlt'; omega
          · exact hdp p' hp' (by rw [hz2] at hlt'; omega) h
      · left
        exact ⟨p, hp, hpY, by rw [hz2]; exact hle, hpn⟩

/-- **If Y^K > n ≥ 1, some prime p with Y < p ≤ 2^K·Y does not divide n.** -/
theorem prime_not_dvd {n Y K : ℕ} (hn : 1 ≤ n) (hY : 1 ≤ Y) (hK : n < Y ^ K) :
    ∃ p, p.Prime ∧ Y < p ∧ p ≤ 2 ^ K * Y ∧ ¬ p ∣ n := by
  rcases avoid_step n Y hY K with h | ⟨d, hd, hdY, -⟩
  · exact h
  · exact absurd (hdY.trans (Nat.le_of_dvd (by omega) hd)) (by omega)

/-! ## The interval gadget -/

/-- **The interval input (BBKN's Lemma 5.1 form)**: for all large x, every progression a mod m
with gcd(a, m) = 1 and m ≤ D(x) contains a prime r with x ≤ 4r and 2r ≤ x. -/
def IntervalAPInput (D : ℕ → ℝ) : Prop :=
  ∀ᶠ x : ℕ in atTop, ∀ m a : ℕ, 1 ≤ m → (m : ℝ) ≤ D x → Nat.Coprime a m →
    ∃ r : ℕ, r.Prime ∧ r % m = a % m ∧ x ≤ 4 * r ∧ 2 * r ≤ x

/-- **The interval gadget, proved.** Given the interval input for D and a size function Y with,
eventually, 4 ≤ Y(n), n < Y(n)^K, 2^{2K+1}·Y(n)² ≤ D(n) and 2^{K+2}·Y(n) ≤ n, every large n has a
decomposition with A = 2, p, q ≥ Y(n) and r ≥ n/4. -/
theorem interval_gadget {D : ℕ → ℝ} (hin : IntervalAPInput D) (Y : ℕ → ℕ) (K : ℕ)
    (hY : ∀ᶠ n : ℕ in atTop, 4 ≤ Y n ∧ n < Y n ^ K ∧
      ((2 ^ (2 * K + 1) * Y n ^ 2 : ℕ) : ℝ) ≤ D n ∧ 2 ^ (K + 2) * Y n ≤ n) :
    ∀ᶠ n : ℕ in atTop, DecompG 2 (Y n) (Y n) ((n : ℝ) / 4) n := by
  filter_upwards [hin, hY, eventually_ge_atTop 1] with n hI ⟨hY4, hYK, hYD, hYn⟩ hn1
  set y := Y n
  have hy1 : 1 ≤ y := by omega
  -- p: a prime in (y, 2^K y] not dividing n
  obtain ⟨p, hp, hpy, hpK, hpn⟩ := prime_not_dvd hn1 hy1 hYK
  -- q: a prime in (2^K y, 2^{K+1} y]
  obtain ⟨q, hq, hqlt, hqle⟩ := Nat.exists_prime_lt_and_le_two_mul (2 ^ K * y) (by positivity)
  have hpq : p < q := lt_of_le_of_lt hpK hqlt
  have hq3 : 3 ≤ q := by
    have : 2 ≤ 2 ^ K * y := le_trans (by omega) (Nat.le_mul_of_pos_left y (Nat.two_pow_pos K))
    omega
  have hqodd : q % 2 = 1 := by
    rcases hq.eq_two_or_odd with h | h
    · omega
    · exact h
  have hcop : Nat.Coprime p q := (Nat.coprime_primes hp hq).mpr hpq.ne
  -- the residue a ≡ n (mod p), a ≡ 1 (mod q)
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
  have hm1 : 1 ≤ p * q := Nat.mul_pos hp.pos hq.pos
  have hmD : ((p * q : ℕ) : ℝ) ≤ D n := by
    refine le_trans ?_ hYD
    have : p * q ≤ 2 ^ (2 * K + 1) * y ^ 2 := by
      calc p * q ≤ (2 ^ K * y) * (2 * (2 ^ K * y)) := Nat.mul_le_mul hpK hqle
        _ = 2 ^ (2 * K + 1) * y ^ 2 := by ring
    exact_mod_cast this
  obtain ⟨r, hr, hrmod, hr4, hr2⟩ := hI (p * q) a hm1 hmD (Nat.Coprime.mul_right hap haq)
  have hrp : r ≡ n [MOD p] := ((Nat.ModEq.of_mul_right q hrmod).trans ha1)
  have hrq : r ≡ 1 [MOD q] := ((Nat.ModEq.of_mul_left p hrmod).trans ha2)
  have hrn : r ≤ n := by omega
  have hpdvd : p ∣ n - r := (Nat.modEq_iff_dvd' hrn).mp hrp
  have hqdvd : q ∣ r - 1 := (Nat.modEq_iff_dvd' hr.one_lt.le).mp hrq.symm
  obtain ⟨F, hF⟩ := hpdvd
  -- sizes in ℕ
  have hp4 : 4 < p := by omega
  have hpbig : 4 * p ≤ n := by
    have : 2 ^ K * y * 4 = 2 ^ (K + 2) * y := by ring
    omega
  have hnr : n = F * p + r := by
    have : n - r + r = n := Nat.sub_add_cancel hrn
    rw [hF] at this; linarith [this]
  have hF2 : 2 ≤ F := by
    by_contra h
    push_neg at h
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
  · exact_mod_cast hpy.le
  · exact_mod_cast (show y ≤ q by omega)
  · have : (n : ℝ) ≤ 4 * r := by exact_mod_cast hr4
    linarith

/-- **μ\*(n) ≥ n·Y(n)/8 for all large n**, from the interval input and the size function. -/
theorem interval_mu_bound {D : ℕ → ℝ} (hin : IntervalAPInput D) (Y : ℕ → ℕ) (K : ℕ)
    (hY : ∀ᶠ n : ℕ in atTop, 4 ≤ Y n ∧ n < Y n ^ K ∧
      ((2 ^ (2 * K + 1) * Y n ^ 2 : ℕ) : ℝ) ≤ D n ∧ 2 ^ (K + 2) * Y n ≤ n) :
    ∀ᶠ n : ℕ in atTop, (n : ℝ) * Y n / 8 ≤ Part0Mu.muStar n := by
  filter_upwards [interval_gadget hin Y K hY, hY, eventually_ge_atTop 1] with n hD hYall hn1
  obtain ⟨hY4, hYK, hYD', hYn⟩ := hYall
  have hmu := mu_ge_gen (by norm_num) (by positivity) (by positivity) (by positivity) hD
  refine le_trans ?_ hmu
  have hK1 : 1 ≤ K := by
    rcases Nat.eq_zero_or_pos K with h | h
    · rw [h, pow_zero] at hYK; omega
    · exact h
  have h8 : 8 ≤ 2 ^ (K + 2) := by
    calc 8 = 2 ^ 3 := by norm_num
      _ ≤ 2 ^ (K + 2) := Nat.pow_le_pow_right (by norm_num) (by omega)
  have hyn : ((Y n : ℕ) : ℝ) * 8 ≤ n := by
    have : Y n * 8 ≤ n := by nlinarith
    exact_mod_cast this
  have hy0 : (0 : ℝ) ≤ Y n := by positivity
  have hn0 : (0 : ℝ) ≤ n := by positivity
  unfold gbound
  refine le_min (le_min ?_ ?_) (le_min ?_ ?_)
  · apply le_of_eq; ring
  · nlinarith
  · nlinarith
  · nlinarith

/-! ## The least-prime gadget (BBKN's Chowla route) -/

set_option maxHeartbeats 1600000 in
/-- **The least-prime gadget, proved.** From `NTGadgets.LinnikInput L C` (every coprime class
mod m has a prime ≤ C·m^L) and size functions Y, Z, T with, eventually,
1 ≤ Y(n), n < Y(n)^K, 2^K·Y(n) ≤ Z(n), 5 ≤ T(n), 2·T(n) < Y(n), 4·2^K·Y(n) ≤ n,
n < (Y(n)·Z(n)·(T(n) − 2))² and C·(2^{K+2}·Y(n)·Z(n)·T(n))^L ≤ n/2,
every large n has a decomposition with A = 2, p ≥ Y(n), q ≥ Z(n) and r ≥ Y(n)·Z(n)·(T(n) − 2).

The foreign prime r is the prime the input supplies in a class a + pq·j mod M = pqt, with
j ∈ {t − 1, t − 2, t − 3}: so r ≥ pq(t − 3), the trick of BBKN §5.4 that keeps r above pq. Of the
three classes at most one is 0 mod t (t is a small prime below p); two good ones give two distinct primes above √n, and they
cannot both divide n, so one of them gives r ∤ n, which is r ∤ F. -/
theorem leastprime_gadget {L C : ℝ} (hL : 1 ≤ L) (hin : LinnikInput L C) (Y Z T : ℕ → ℕ) (K : ℕ)
    (hY : ∀ᶠ n : ℕ in atTop, 1 ≤ Y n ∧ n < Y n ^ K ∧ 2 ^ K * Y n ≤ Z n ∧ 5 ≤ T n ∧
      2 * T n < Y n ∧ 4 * (2 ^ K * Y n) ≤ n ∧ n < (Y n * Z n * (T n - 2)) ^ 2 ∧
      C * ((2 ^ (K + 2) * Y n * Z n * T n : ℕ) : ℝ) ^ L ≤ (n : ℝ) / 2) :
    ∀ᶠ n : ℕ in atTop, DecompG 2 (Y n) (Z n) ((Y n * Z n * (T n - 2) : ℕ) : ℝ) n := by
  filter_upwards [hY, eventually_ge_atTop 1] with n hYall hn1
  obtain ⟨hy1, hYK, hYZ, hT5, hTY, hpn4, hsq, hCM⟩ := hYall
  set y := Y n; set z := Z n; set T0 := T n
  obtain ⟨p, hp, hpy, hpK, hpn⟩ := prime_not_dvd hn1 hy1 hYK
  obtain ⟨q, hq, hqlt, hqle⟩ := Nat.exists_prime_lt_and_le_two_mul z (by omega)
  obtain ⟨t, ht, htlt, htle⟩ := Nat.exists_prime_lt_and_le_two_mul T0 (by omega)
  have hpq : p < q := by omega
  have htp : t < p := by omega
  have hq3 : 3 ≤ q := by omega
  have ht6 : 6 ≤ t := by omega
  have hqodd : q % 2 = 1 := by
    rcases hq.eq_two_or_odd with h | h
    · omega
    · exact h
  have hcop : Nat.Coprime p q := (Nat.coprime_primes hp hq).mpr hpq.ne
  obtain ⟨a0, ha1, ha2⟩ := Nat.chineseRemainder hcop n 1
  set m := p * q
  have hm0 : 0 < m := Nat.mul_pos hp.pos hq.pos
  set a := a0 % m
  have ham : a < m := Nat.mod_lt _ hm0
  have hap' : a ≡ n [MOD p] := ((Nat.mod_modEq a0 m).trans (Nat.ModEq.refl a0)).of_mul_right q |>.trans ha1
  have haq' : a ≡ 1 [MOD q] := ((Nat.mod_modEq a0 m)).of_mul_left p |>.trans ha2
  -- the classes a + m·j, j ∈ {t−1, t−2, t−3}
  have hcls : ∀ j, j < t → a + m * j < m * t ∧ (a + m * j) ≡ n [MOD p] ∧ (a + m * j) ≡ 1 [MOD q] := by
    intro j hj
    refine ⟨?_, ?_, ?_⟩
    · have : m * j + m ≤ m * t := by nlinarith
      omega
    · have : (a + m * j) ≡ a [MOD p] := by
        show (a + m * j) % p = a % p
        rw [show m * j = p * (q * j) by ring, Nat.add_mul_mod_self_left]
      exact this.trans hap'
    · have : (a + m * j) ≡ a [MOD q] := by
        show (a + m * j) % q = a % q
        rw [show m * j = q * (p * j) by ring, Nat.add_mul_mod_self_left]
      exact this.trans haq'
  have htm : Nat.Coprime t m := by
    rw [Nat.Prime.coprime_iff_not_dvd ht]
    intro h
    rcases (Nat.Prime.dvd_mul ht).mp h with h | h
    · have := (Nat.prime_dvd_prime_iff_eq ht hp).mp h; omega
    · have := (Nat.prime_dvd_prime_iff_eq ht hq).mp h; omega
  -- a prime from a good class
  have hprime : ∀ j, j < t → t - 3 ≤ j → ¬ t ∣ (a + m * j) →
      ∃ r, r.Prime ∧ r % (m * t) = a + m * j ∧ (r : ℝ) ≤ C * ((m * t : ℕ) : ℝ) ^ L := by
    intro j hj _ hgood
    obtain ⟨hlt, hjp, hjq⟩ := hcls j hj
    have hcp : Nat.Coprime (a + m * j) (m * t) := by
      apply Nat.Coprime.mul_right
      · apply Nat.Coprime.mul_right
        · rw [Nat.coprime_comm, Nat.Prime.coprime_iff_not_dvd hp]
          intro h
          have : (a + m * j) % p = n % p := hjp
          rw [Nat.mod_eq_zero_of_dvd h] at this
          exact hpn (Nat.dvd_of_mod_eq_zero this.symm)
        · rw [Nat.coprime_comm, Nat.Prime.coprime_iff_not_dvd hq]
          intro h
          have : (a + m * j) % q = 1 % q := hjq
          rw [Nat.mod_eq_zero_of_dvd h, Nat.one_mod_eq_one.mpr (by omega)] at this
          exact absurd this (by norm_num)
      · rw [Nat.coprime_comm, Nat.Prime.coprime_iff_not_dvd ht]; exact hgood
    obtain ⟨r, hr, hrmod, hrle⟩ := hin (m * t) (a + m * j) (Nat.mul_pos hm0 ht.pos) hcp
    exact ⟨r, hr, by rw [hrmod, Nat.mod_eq_of_lt hlt], hrle⟩
  -- at most one of the three classes is 0 mod t
  have hbad : ∀ j j', j < t → j' < t → j' < j → t ∣ (a + m * j) → t ∣ (a + m * j') → False := by
    intro j j' hj hj' hjj h1 h2
    have : t ∣ m * (j - j') := by
      have h3 : a + m * j = (a + m * j') + m * (j - j') := by
        rw [Nat.mul_sub]; have : m * j' ≤ m * j := Nat.mul_le_mul_left _ hjj.le; omega
      rw [h3] at h1
      exact (Nat.dvd_add_right h2).mp h1
    rcases (Nat.Prime.dvd_mul ht).mp this with h | h
    · exact (Nat.Prime.coprime_iff_not_dvd ht).mp htm h
    · have := Nat.le_of_dvd (by omega) h; omega
  -- two good indices j1 > j2 among t−1, t−2, t−3
  obtain ⟨j1, j2, hj1, hj2, hj12, hj2lo, hg1, hg2⟩ : ∃ j1 j2, j1 < t ∧ j2 < t ∧ j2 < j1 ∧ t - 3 ≤ j2 ∧
      ¬ t ∣ (a + m * j1) ∧ ¬ t ∣ (a + m * j2) := by
    by_cases h1 : t ∣ (a + m * (t - 1))
    · refine ⟨t - 2, t - 3, by omega, by omega, by omega, le_rfl, ?_, ?_⟩
      · exact fun h => hbad (t - 1) (t - 2) (by omega) (by omega) (by omega) h1 h
      · exact fun h => hbad (t - 1) (t - 3) (by omega) (by omega) (by omega) h1 h
    · by_cases h2 : t ∣ (a + m * (t - 2))
      · refine ⟨t - 1, t - 3, by omega, by omega, by omega, le_rfl, h1, ?_⟩
        exact fun h => hbad (t - 2) (t - 3) (by omega) (by omega) (by omega) h2 h
      · exact ⟨t - 1, t - 2, by omega, by omega, by omega, by omega, h1, h2⟩
  obtain ⟨r1, hr1, hr1m, hr1le⟩ := hprime j1 hj1 (by omega) hg1
  obtain ⟨r2, hr2, hr2m, hr2le⟩ := hprime j2 hj2 hj2lo hg2
  -- both are at least m·(t − 3) ≥ y·z·(T − 2)
  have hlow : ∀ r j, r % (m * t) = a + m * j → t - 3 ≤ j → y * z * (T0 - 2) ≤ r := by
    intro r j hr hj
    have h1 : a + m * j ≤ r := hr ▸ Nat.mod_le r (m * t)
    have h2 : y * z ≤ m := Nat.mul_le_mul hpy.le hqlt.le
    have h3 : T0 - 2 ≤ j := by omega
    calc y * z * (T0 - 2) ≤ m * j := Nat.mul_le_mul h2 h3
      _ ≤ a + m * j := Nat.le_add_left _ _
      _ ≤ r := h1
  have hr1lo := hlow r1 j1 hr1m (by omega)
  have hr2lo := hlow r2 j2 hr2m hj2lo
  have hne : r1 ≠ r2 := by
    intro h
    have : a + m * j1 = a + m * j2 := by rw [← hr1m, ← hr2m, h]
    have : m * j1 = m * j2 := by omega
    have := Nat.eq_of_mul_eq_mul_left hm0 this
    omega
  -- one of them does not divide n
  obtain ⟨r, hr, hrlo, hrle, hrn, hrm⟩ : ∃ r, r.Prime ∧ y * z * (T0 - 2) ≤ r ∧
      (r : ℝ) ≤ C * ((m * t : ℕ) : ℝ) ^ L ∧ ¬ r ∣ n ∧ r % m = a % m := by
    have hmod : ∀ r j, r % (m * t) = a + m * j → r % m = a % m := by
      intro r j hr
      rw [← Nat.mod_mod_of_dvd r (Dvd.intro t rfl), hr, Nat.add_mul_mod_self_left]
    by_cases h1 : r1 ∣ n
    · by_cases h2 : r2 ∣ n
      · exfalso
        have hcop12 : Nat.Coprime r1 r2 := (Nat.coprime_primes hr1 hr2).mpr hne
        have := Nat.le_of_dvd (by omega) (hcop12.mul_dvd_of_dvd_of_dvd h1 h2)
        have : (y * z * (T0 - 2)) * (y * z * (T0 - 2)) ≤ r1 * r2 := Nat.mul_le_mul hr1lo hr2lo
        nlinarith
      · exact ⟨r2, hr2, hr2lo, hr2le, h2, hmod r2 j2 hr2m⟩
    · exact ⟨r1, hr1, hr1lo, hr1le, h1, hmod r1 j1 hr1m⟩
  -- the congruences
  have hrmod' : r ≡ a [MOD m] := hrm
  have hrp : r ≡ n [MOD p] := (hrmod'.of_mul_right q).trans hap'
  have hrq : r ≡ 1 [MOD q] := (hrmod'.of_mul_left p).trans haq'
  -- r ≤ n/2
  have hmt : m * t ≤ 2 ^ (K + 2) * y * z * T0 := by
    have h1 : p ≤ 2 ^ K * y := hpK
    have h2 : q ≤ 2 * z := hqle
    have h3 : t ≤ 2 * T0 := htle
    calc m * t = p * q * t := rfl
      _ ≤ (2 ^ K * y) * (2 * z) * (2 * T0) := Nat.mul_le_mul (Nat.mul_le_mul h1 h2) h3
      _ = 2 ^ (K + 2) * y * z * T0 := by ring
  have hC0 : 0 ≤ C := by
    by_contra hC
    push_neg at hC
    have : (r : ℝ) ≤ C * ((m * t : ℕ) : ℝ) ^ L := hrle
    have hpos : 0 < ((m * t : ℕ) : ℝ) ^ L := Real.rpow_pos_of_pos (by exact_mod_cast Nat.mul_pos hm0 ht.pos) L
    have : C * ((m * t : ℕ) : ℝ) ^ L < 0 := mul_neg_of_neg_of_pos hC hpos
    have : (0 : ℝ) ≤ r := by positivity
    linarith
  have hr2n : 2 * r ≤ n := by
    have hmono : ((m * t : ℕ) : ℝ) ^ L ≤ ((2 ^ (K + 2) * y * z * T0 : ℕ) : ℝ) ^ L :=
      Real.rpow_le_rpow (by positivity) (by exact_mod_cast hmt) (by linarith)
    have : (r : ℝ) ≤ (n : ℝ) / 2 := hrle.trans ((mul_le_mul_of_nonneg_left hmono hC0).trans hCM)
    have : (2 * r : ℝ) ≤ n := by linarith
    exact_mod_cast this
  have hrn' : r ≤ n := by omega
  have hpdvd : p ∣ n - r := (Nat.modEq_iff_dvd' hrn').mp hrp
  have hqdvd : q ∣ r - 1 := (Nat.modEq_iff_dvd' hr.one_lt.le).mp hrq.symm
  obtain ⟨F, hF⟩ := hpdvd
  have hnr : n = F * p + r := by
    have : n - r + r = n := Nat.sub_add_cancel hrn'
    rw [hF] at this; linarith [this]
  have hp4 : 4 * p ≤ n := by omega
  have hF2 : 2 ≤ F := by
    by_contra h
    push_neg at h
    have : F * p ≤ p := by nlinarith
    omega
  have hrp' : p < r := by
    have h1 : p ≤ z := le_trans hpK hYZ
    have hz1 : 1 ≤ z := le_trans (Nat.le_mul_of_pos_left y (Nat.two_pow_pos K) |>.trans' hy1) hYZ
    have h3 : 2 ≤ T0 - 2 := by omega
    have h4 : z * 2 ≤ y * z * (T0 - 2) := by
      calc z * 2 = 1 * z * 2 := by ring
        _ ≤ y * z * (T0 - 2) := Nat.mul_le_mul (Nat.mul_le_mul_right z hy1) h3
    have h5 : p < z * 2 := lt_of_le_of_lt h1 (by linarith)
    exact lt_of_lt_of_le h5 (h4.trans hrlo)
  refine ⟨F, p, q, r, hF2, hp, hq, hr, hqodd, hqdvd, ?_, ?_, hnr, ?_, ?_, ?_, ?_⟩
  · intro h
    have : r ≤ p - 1 := Nat.le_of_dvd (by omega) h
    omega
  · intro h
    apply hrn
    have : r ∣ F * p + r := Nat.dvd_add (Dvd.dvd.mul_right h p) (dvd_refl r)
    rwa [← hnr] at this
  · have : n ≤ 2 * (F * p) := by omega
    have : (n : ℝ) ≤ 2 * ((F * p : ℕ) : ℝ) := by exact_mod_cast this
    push_cast at this ⊢; linarith
  · exact_mod_cast hpy.le
  · exact_mod_cast hqlt.le
  · exact_mod_cast hrlo

/-! ## The almost-all gadget with arbitrary functions -/

/-- **Exceptional counts E(x) + C with E(x)/(x + 1) → 0 have density zero**, for any E. -/
theorem densityOne_of_bound {S : Set ℕ} (E : ℕ → ℝ) (C : ℝ)
    (hE : Tendsto (fun x : ℕ => E x / ((x : ℝ) + 1)) atTop (nhds 0))
    (hS : ∀ x : ℕ, (BCG.exc S x : ℝ) ≤ E x + C) : S ∈ densityOne := by
  show Tendsto (fun x : ℕ => (BCG.exc S x : ℝ) / (x + 1)) atTop (nhds 0)
  have h2 : Tendsto (fun x : ℕ => C / ((x : ℝ) + 1)) atTop (nhds 0) := by
    have := tendsto_const_div_atTop_nhds_zero_nat C
    have h := (tendsto_add_atTop_iff_nat 1).mpr this
    refine h.congr (fun x => ?_); push_cast; ring_nf
  have h3 := hE.add h2
  rw [zero_add] at h3
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds h3
    (fun x => by positivity) (fun x => ?_)
  have hx : (0 : ℝ) < x + 1 := by positivity
  calc (BCG.exc S x : ℝ) / (x + 1) ≤ (E x + C) / (x + 1) := div_le_div_of_nonneg_right (hS x) hx.le
    _ = E x / ((x : ℝ) + 1) + C / ((x : ℝ) + 1) := by ring

/-- **Shparlinski's gadget with arbitrary functions** (`shparlinski-constants.md` §§1, 4). Input:
a lower count function ρ with ρ(z) ≤ #{r ≤ z prime : P(r − 1) > r^α} eventually. Output, for a
target size function s for p: decompositions with F·p ≥ n/A, p ≥ s(n), q ≥ (n/A)^α and r ≥ n/A
for all n ≤ x outside a set of size at most C·(log x)³·(x + s(x)²)/ρ(x) + C. This is the
Balog–Sárközy bound #E·#R ≤ (x + s²)(log x)² per dyadic block, summed over O(log x) blocks; the
power form `NTGadgets.HypShparlinskiGadget` is the case ρ = B·z/(log z)^k, s = c·n^γ. -/
structure HypShparlinskiGadgetGen : Prop where
  out : ∀ (α : ℝ) (ρ s : ℕ → ℝ), 0 < α → (∀ᶠ z : ℕ in atTop, ρ z ≤ shiftCount α z) →
    ∃ A C : ℝ, 1 ≤ A ∧ ∀ x : ℕ,
      (BCG.exc {n | DecompG A (s n) (((n : ℝ) / A) ^ α) ((n : ℝ) / A) n} x : ℝ) ≤
        C * (Real.log x ^ 3 * ((x : ℝ) + s x ^ 2) / ρ x) + C

/-- **The general almost-all bound**: if the input holds with ρ and the exceptional function
(log x)³(x + s(x)²)/ρ(x) is o(x), then μ\*(n) ≥ min{(n/A)·s(n)/4, (n/A)^{1+α}, (n/A)²/4} for
almost all n (the bound of `mu_ge_gen` at these sizes). -/
theorem aa_general (G : HypShparlinskiGadgetGen) {α : ℝ} (hα : 0 < α) (ρ s : ℕ → ℝ)
    (hin : ∀ᶠ z : ℕ in atTop, ρ z ≤ shiftCount α z) (hs : ∀ n, 0 ≤ s n)
    (hE : Tendsto (fun x : ℕ => Real.log x ^ 3 * ((x : ℝ) + s x ^ 2) / ρ x / ((x : ℝ) + 1))
      atTop (nhds 0)) :
    ∃ A : ℝ, 1 ≤ A ∧ ∀ᶠ n : ℕ in densityOne,
      gbound A (s n) (((n : ℝ) / A) ^ α) ((n : ℝ) / A) n ≤ Part0Mu.muStar n := by
  obtain ⟨A, C, hA, hexc⟩ := G.out α ρ s hα hin
  have hA0 : 0 < A := by linarith
  have hd : {n | DecompG A (s n) (((n : ℝ) / A) ^ α) ((n : ℝ) / A) n} ∈ densityOne := by
    refine densityOne_of_bound (fun x => C * (Real.log x ^ 3 * ((x : ℝ) + s x ^ 2) / ρ x)) C ?_ hexc
    have := hE.const_mul C
    rw [mul_zero] at this
    exact this.congr fun x => by ring
  refine ⟨A, hA, ?_⟩
  filter_upwards [hd] with n hn
  exact mu_ge_gen hA (hs n) (Real.rpow_nonneg (by positivity) α) (by positivity) hn

/-! ## The exponent from any eventual lower bound -/

/-- **Any lower bound g(n) ≤ μ\*(n) along L with log g(n) ≥ c'·log C(n,2) eventually gives
c' ≤ exponent eventually** — no polynomial form needed. -/
theorem expo_ge_of_bound {L : Filter ℕ} (g : ℕ → ℝ) (c' : ℝ)
    (hg : ∀ᶠ n : ℕ in L, 0 < g n ∧ g n ≤ Part0Mu.muStar n ∧
      c' * Real.log (ArkCore.pairs n) ≤ Real.log (g n) ∧ 1 < Real.log (ArkCore.pairs n)) :
    ∀ᶠ n : ℕ in L, c' ≤ LimitForms.expo n := by
  filter_upwards [hg] with n ⟨hg0, hgmu, hlog, hp⟩
  unfold LimitForms.expo
  rw [le_div_iff₀ (by linarith)]
  exact hlog.trans (Real.log_le_log hg0 hgmu)

end NTGadgetsGen
