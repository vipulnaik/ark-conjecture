import EssUpper
import LadderCompleteness

/-!
# `arithmetic-of-density.md` §4.6, assembled: ess lim sup δ ≤ C_i off the escape set

`EssUpper` proves Steps 1–4 for one configuration (`config_bound`). This file
connects them to μ\*:

* `orb_le_eta`: SAFE's foreign term is at most `η(r)·r²/2` (§4.6, input (I3)).
* `core_bound`: a configuration with one class `(F, c)` and one foreign prime `r`
  has `2·SAFE ≤ C_{n mod 12}·n²`, unless `n ∈ Esc`.
* `cfg_bound`: the same for every shape Proposition 1 leaves (S1, S2, S3/S4/S5/S7,
  S6, S11).
* `mu_upper` (**Theorem 4.6, given `HypHuppert`**): for `n ≥ 30` with `n ∉ Esc`,
  `2·μ*(n) ≤ C_{n mod 12}·n²`, that is `δ(n) ≤ C_i·n/(n − 1)`.
* `ess_limsup_le`: given that `Esc` has density zero (`HypEscThin`, Step 5),
  `ess lim sup δ ≤ C_i` on every class.

`Esc` is §4.6's exceptional set, with the share conditions that its counting
lemma uses written in. `HypEscThin` is Step 5. It is proved, unconditionally, in
`EscCount` (`hypEscThin`).
-/

namespace EssUpperA
open E6 ArkCore Real Filter

/-! ## The escape set -/

/-- A block pinned to a power of 2 or 3. -/
def Pin2 (g : ℕ) : Prop := (∃ a, g = 2 ^ a) ∨ (∃ a, g = 3 ^ a)

/-- A foreign prime pinned by Step 3: `r − 1 = 2^v·u` with `u ≤ 9`, or `u` a power
of 3 and `v ≤ 4`. -/
def PinR (r : ℕ) : Prop :=
  ∃ v u, r - 1 = 2 ^ v * u ∧ (u ≤ 9 ∨ ((∃ e, u = 3 ^ e) ∧ v ≤ 4))

/-- §4.6's exceptional set. -/
def Esc (n : ℕ) : Prop :=
  IsPrimePow n ∨
  (∃ F c, 1 ≤ F ∧ F ≤ 13 ∧ IsPrimePow c ∧ n = F * c) ∨
  (∃ F c r, 1 ≤ F ∧ F ≤ 7 ∧ Pin2 c ∧ r.Prime ∧ n = F * c + r ∧ n ≤ 4 * (F * c)) ∨
  (∃ F c r, 1 ≤ F ∧ F ≤ 7 ∧ IsPrimePow c ∧ r.Prime ∧ PinR r ∧ n = F * c + r ∧ n ≤ 4 * r)

/-- **Step 5, as a hypothesis**: the escape set has density zero. §4.6 proves it
by one counting lemma, from Chebyshev's bound; proved in `EscCount.hypEscThin`. -/
def HypEscThin : Prop := ∀ᶠ n in EssLimits.densityOne, ¬ Esc n

/-! ## Arithmetic for the foreign term -/

theorem pairs_real (c : ℕ) : 2 * (pairs c : ℝ) ≤ (c : ℝ) ^ 2 := by
  have h := two_pairs c
  have : ((2 * pairs c : ℕ) : ℝ) = ((c * (c - 1) : ℕ) : ℝ) := by rw [h]
  push_cast at this
  rcases Nat.eq_zero_or_pos c with rfl | hc
  · simp [pairs]
  · rw [Nat.cast_sub hc] at this; push_cast at this; nlinarith

/-- `L` for the efficiency formula: the twist itself when odd, else 1. -/
def Lof (t : ℕ) : ℕ := if t % 2 = 0 then 1 else t

/-- A power of a prime `q` that is even is a power of 2. -/
theorem two_pow_of_even {t q f : ℕ} (hq : q.Prime) (ht : t = q ^ f) (he : t % 2 = 0) :
    t = 2 ^ f := by
  have h2 : 2 ∣ q ^ f := by rw [← ht]; omega
  have := (Nat.prime_dvd_prime_iff_eq Nat.prime_two hq).mp (Nat.prime_two.dvd_of_dvd_pow h2)
  rw [ht, ← this]

/-- **(I3)**: SAFE's foreign term is at most η(r)·r²/2, with
η = max(1/u, 2L/(2^v·u)), `r − 1 = 2^v·u`, `u` odd, and `t` a prime power. -/
theorem orb_le_eta (r t v u q f : ℕ) (hr : 2 ≤ r) (hrv : r - 1 = 2 ^ v * u) (hu : u % 2 = 1)
    (ht : t ∣ r - 1) (hq : q.Prime) (htq : t = q ^ f) :
    2 * (orb r t false : ℝ) ≤
      max (1 / (u : ℝ)) (2 * (Lof t : ℝ) / (2 ^ v * u)) * (r : ℝ) ^ 2 := by
  have hu1 : 1 ≤ u := by omega
  have hu0 : (0 : ℝ) < u := by exact_mod_cast hu1
  have h2v : (0 : ℝ) < 2 ^ v := by positivity
  have hrr : (r : ℝ) - 1 = 2 ^ v * u := by
    have : ((r - 1 : ℕ) : ℝ) = ((2 ^ v * u : ℕ) : ℝ) := by rw [hrv]
    push_cast [Nat.cast_sub (by omega : 1 ≤ r)] at this; linarith
  have hr2 : (2 : ℝ) ≤ r := by exact_mod_cast hr
  have hcopu : ∀ k, Nat.Coprime (2 ^ k) u := fun k =>
    Nat.Coprime.pow_left _ (Nat.coprime_two_left.mpr (Nat.odd_iff.mpr hu))
  unfold Lof
  by_cases hte : t % 2 = 0
  · simp only [hte, ↓reduceIte]
    have ht2 := two_pow_of_even hq htq hte
    have hfv : f ≤ v := by
      have hd : 2 ^ f ∣ 2 ^ v * u := by rw [← hrv, ← ht2]; exact ht
      exact (Nat.pow_dvd_pow_iff_le_right (by norm_num)).mp ((hcopu f).dvd_of_dvd_mul_right hd)
    have h1 : (orb r t false : ℝ) ≤ (r : ℝ) * t / 2 := by
      have : orb r t false ≤ r * t / 2 := by
        unfold orb; simp only [Bool.false_eq_true, false_or, hte, ↓reduceIte]; exact min_le_left _ _
      calc (orb r t false : ℝ) ≤ ((r * t / 2 : ℕ) : ℝ) := by exact_mod_cast this
        _ ≤ (r : ℝ) * t / 2 := by
          have := Nat.cast_div_le (α := ℝ) (m := r * t) (n := 2); push_cast at this; exact this
    have htv : (t : ℝ) ≤ 2 ^ v := by
      rw [ht2]; push_cast; exact pow_le_pow_right₀ (by norm_num) hfv
    apply le_trans _ (mul_le_mul_of_nonneg_right (le_max_left _ _) (by positivity))
    -- 2·orb ≤ r·t ≤ r·2^v = r(r − 1)/u ≤ r²/u
    have : (r : ℝ) * 2 ^ v ≤ 1 / u * r ^ 2 := by
      rw [div_mul_eq_mul_div, one_mul, le_div_iff₀ hu0]
      have : (2 : ℝ) ^ v * u = r - 1 := hrr.symm
      nlinarith
    have hr0 : (0 : ℝ) ≤ r := by positivity
    nlinarith [mul_le_mul_of_nonneg_left htv hr0]
  · simp only [hte, ↓reduceIte]
    have h1 : (orb r t false : ℝ) ≤ (r : ℝ) * t := by
      have : orb r t false ≤ r * t := by
        unfold orb; simp only [Bool.false_eq_true, false_or, hte, ↓reduceIte]; exact min_le_left _ _
      exact_mod_cast this
    apply le_trans _ (mul_le_mul_of_nonneg_right (le_max_right _ _) (by positivity))
    -- 2·r·t ≤ 2t·r²/(r − 1)
    have ht0 : (0 : ℝ) ≤ t := by positivity
    rw [div_mul_eq_mul_div, le_div_iff₀ (by positivity), ← hrr]
    have : (r : ℝ) * (r - 1) ≤ r ^ 2 := by nlinarith
    nlinarith [mul_le_mul_of_nonneg_left this ht0]

/-- With `L = Lof t`: `L ∣ u`, `L ≤ u`, and when `3 ∣ u`, either `u` is a power of 3
or `3L ≤ u`. These are `EssUpper.eta_le`'s hypotheses on `L`. -/
theorem Lof_facts (r t v u q f : ℕ) (hrv : r - 1 = 2 ^ v * u) (hu : u % 2 = 1)
    (ht : t ∣ r - 1) (hq : q.Prime) (htq : t = q ^ f) :
    Lof t ∣ u ∧ (3 ∣ u → (∃ e, u = 3 ^ e) ∨ 3 * Lof t ≤ u) := by
  have hu1 : 1 ≤ u := by omega
  unfold Lof
  by_cases hte : t % 2 = 0
  · simp only [hte, ↓reduceIte, one_dvd, true_and]
    intro h3; right; exact Nat.le_of_dvd (by omega) (by simpa using h3)
  · simp only [hte, ↓reduceIte]
    have hcop : Nat.Coprime t (2 ^ v) :=
      Nat.Coprime.pow_right _ (Nat.Coprime.symm (Nat.coprime_two_left.mpr (Nat.odd_iff.mpr (by omega))))
    have htu : t ∣ u := hcop.dvd_of_dvd_mul_left (hrv ▸ ht)
    refine ⟨htu, fun h3 => ?_⟩
    by_cases h3t : 3 ∣ t
    · -- t is a power of 3
      have hq3 : q = 3 := by
        have : 3 ∣ q ^ f := htq ▸ h3t
        exact ((Nat.prime_dvd_prime_iff_eq Nat.prime_three hq).mp
          (Nat.prime_three.dvd_of_dvd_pow this)).symm
      subst hq3
      obtain ⟨k, w, hw3, hwu⟩ := Nat.exists_eq_pow_mul_and_not_dvd (by omega : u ≠ 0) 3 (by norm_num)
      by_cases hw1 : w = 1
      · left; exact ⟨k, by rw [hwu, hw1, mul_one]⟩
      · right
        have hw0 : w ≠ 0 := by rintro rfl; simp at hwu; omega
        have hwodd : w % 2 = 1 :=
          Nat.odd_iff.mp ((Nat.odd_iff.mpr hu).of_dvd_nat (Dvd.intro_left _ hwu.symm))
        have hw5 : 5 ≤ w := by omega
        have hfk : f ≤ k := by
          have hcw : Nat.Coprime (3 ^ f) w :=
            Nat.Coprime.pow_left _ ((Nat.Prime.coprime_iff_not_dvd Nat.prime_three).mpr hw3)
          have : 3 ^ f ∣ 3 ^ k * w := by rw [← hwu, ← htq]; exact htu
          exact (Nat.pow_dvd_pow_iff_le_right (by norm_num)).mp (hcw.dvd_of_dvd_mul_right this)
        rw [htq, hwu]
        calc 3 * 3 ^ f ≤ 3 * 3 ^ k := by gcongr
          _ ≤ 3 ^ k * w := by nlinarith [Nat.one_le_pow k 3 (by norm_num)]
    · right
      have hc3 : Nat.Coprime 3 t := (Nat.Prime.coprime_iff_not_dvd Nat.prime_three).mpr h3t
      exact Nat.le_of_dvd (by omega) (hc3.mul_dvd_of_dvd_of_dvd h3 htu)

/-- Step 1 scaled by n²: `min(F·c², η·r²) ≤ cap_F(η)·(F·c + r)²`. -/
theorem scaled (F c r : ℕ) (hF : 1 ≤ F) (η : ℝ) (hη0 : 0 ≤ η) (hn : 1 ≤ F * c + r) :
    min ((F : ℝ) * c ^ 2) (η * r ^ 2) ≤ Ark.capF F η * ((F * c + r : ℕ) : ℝ) ^ 2 := by
  have hnpos : (0 : ℝ) < ((F * c + r : ℕ) : ℝ) := by exact_mod_cast hn
  have hFr : (0 : ℝ) < F := by exact_mod_cast hF
  have hnr : ((F * c + r : ℕ) : ℝ) = F * c + r := by push_cast; ring
  set N := ((F * c + r : ℕ) : ℝ) with hN
  set s := (F : ℝ) * c / N with hs
  have hs0 : 0 ≤ s := by positivity
  have hs1 : s ≤ 1 := by
    rw [hs, div_le_one hnpos]; have : (0 : ℝ) ≤ r := by positivity
    linarith
  have hp := EssUpper.cap_pointwise F (by omega) η s hη0 hs0 hs1
  have e1 : s ^ 2 / F * N ^ 2 = F * c ^ 2 := by rw [hs]; field_simp
  have e2 : η * (1 - s) ^ 2 * N ^ 2 = η * r ^ 2 := by
    rw [hs]; field_simp; rw [hnr]; ring
  calc min ((F : ℝ) * c ^ 2) (η * r ^ 2) = min (s ^ 2 / F) (η * (1 - s) ^ 2) * N ^ 2 := by
        rw [min_mul_of_nonneg _ _ (by positivity), e1, e2]
    _ ≤ Ark.capF F η * N ^ 2 := by gcongr

/-- Every ceiling is at least 1/14: C_i ≥ 7 − 4√3 = 1/(2 + √3)² (`capCol_min`), and
(2 + √3)² = 7 + 4√3 ≤ 14 because 4√3 ≤ 7, i.e. 48 ≤ 49. -/
theorem capCol_ge (i : Fin 12) : (1 / 14 : ℝ) ≤ Sigma.capCol i := by
  have hs : 4 * √3 ≤ 7 := by
    have : √3 ≤ 7 / 4 := by rw [Real.sqrt_le_left (by norm_num)]; norm_num
    linarith
  have h3 := Real.sq_sqrt (show (0 : ℝ) ≤ 3 by norm_num)
  have h0 := Real.sqrt_nonneg 3
  have e : 7 - 4 * √3 = 1 / (2 + √3) ^ 2 := by
    field_simp; nlinarith
  have := EssLimits.capCol_min i
  rw [e] at this
  refine le_trans ?_ this
  apply one_div_le_one_div_of_le (by positivity)
  nlinarith

/-- **One class and one foreign prime.** -/
theorem core_bound (F c r t B p b q f : ℕ) (hF1 : 1 ≤ F) (hF15 : F ≤ 15) (hp : p.Prime)
    (hb : 1 ≤ b) (hc : c = p ^ b) (hr : r.Prime) (ht : t ∣ r - 1) (hq : q.Prime)
    (htq : t = q ^ f) (hB1 : B ≤ F * pairs c) (hB2 : B ≤ orb r t false)
    (hn : 30 ≤ F * c + r) (hE : ¬ Esc (F * c + r)) :
    2 * (B : ℝ) ≤ Sigma.capCol ⟨(F * c + r) % 12, Nat.mod_lt _ (by norm_num)⟩ *
      ((F * c + r : ℕ) : ℝ) ^ 2 := by
  set n := F * c + r with hndef
  set i : Fin 12 := ⟨n % 12, Nat.mod_lt _ (by norm_num)⟩
  have hcap := capCol_ge i
  have hnr : (n : ℝ) = F * c + r := by rw [hndef]; push_cast; ring
  have hFr : (1 : ℝ) ≤ F := by exact_mod_cast hF1
  have hB1r : 2 * (B : ℝ) ≤ F * c ^ 2 := by
    have : (B : ℝ) ≤ F * pairs c := by exact_mod_cast hB1
    nlinarith [pairs_real c]
  have hB2r : 2 * (B : ℝ) ≤ r ^ 2 := by
    have : B ≤ pairs r := hB2.trans (orb_le_pairs r t false)
    have : (B : ℝ) ≤ pairs r := by exact_mod_cast this
    nlinarith [pairs_real r]
  have hn2 : (0 : ℝ) ≤ (n : ℝ) ^ 2 := by positivity
  -- a small foreign block
  by_cases h4r : 4 * r < n
  · have : 16 * (r : ℝ) ^ 2 ≤ (n : ℝ) ^ 2 := by
      have h' : (4 * r : ℝ) ≤ n := by exact_mod_cast h4r.le
      have : (0 : ℝ) ≤ 4 * r := by positivity
      nlinarith
    nlinarith
  -- a small class
  by_cases h4c : 4 * (F * c) < n
  · have : 16 * ((F : ℝ) * c) ^ 2 ≤ (n : ℝ) ^ 2 := by
      have h' : (4 * (F * c) : ℝ) ≤ n := by exact_mod_cast h4c.le
      have : (0 : ℝ) ≤ 4 * (F * c) := by positivity
      nlinarith
    have : (F : ℝ) * c ^ 2 ≤ ((F : ℝ) * c) ^ 2 := by
      have : (0 : ℝ) ≤ c ^ 2 := by positivity
      nlinarith
    nlinarith
  push Not at h4r h4c
  -- r is a prime ≥ 8, so coprime to 6
  have hr8 : 8 ≤ r := by omega
  have hr2 : r % 2 = 1 := by
    by_contra h0
    have := hr.eq_one_or_self_of_dvd 2 (Nat.dvd_of_mod_eq_zero (by omega))
    omega
  have hr3 : r % 3 ≠ 0 := by
    intro h0
    rcases hr.eq_one_or_self_of_dvd 3 (Nat.dvd_of_mod_eq_zero h0) with h | h <;> omega
  -- r − 1 = 2^v·u
  obtain ⟨v, u, hu, hrv⟩ := Nat.exists_eq_two_pow_mul_odd (n := r - 1) (by omega)
  have hu2 : u % 2 = 1 := Nat.odd_iff.mp hu
  have hu1 : 1 ≤ u := by omega
  have hv1 : 1 ≤ v := by
    rcases Nat.eq_zero_or_pos v with rfl | h
    · simp at hrv; omega
    · exact h
  set η := max (1 / (u : ℝ)) (2 * (Lof t : ℝ) / (2 ^ v * u)) with hηdef
  have hη0 : 0 ≤ η := le_max_of_le_left (by positivity)
  have hBη : 2 * (B : ℝ) ≤ η * r ^ 2 := by
    have := orb_le_eta r t v u q f (by omega) hrv hu2 ht hq htq
    have : (B : ℝ) ≤ orb r t false := by exact_mod_cast hB2
    linarith
  obtain ⟨hLu, h3⟩ := Lof_facts r t v u q f hrv hu2 ht hq htq
  have hL : Lof t ≤ u := Nat.le_of_dvd (by omega) hLu
  have hmin : 2 * (B : ℝ) ≤ min ((F : ℝ) * c ^ 2) (η * r ^ 2) := le_min hB1r hBη
  -- F ≥ 8: Step 2
  by_cases hF8 : 8 ≤ F
  · have hη1 : η ≤ 1 := by
      apply max_le
      · rw [div_le_one (by exact_mod_cast hu1)]; exact_mod_cast hu1
      · have h2v : (2 : ℝ) ≤ 2 ^ v := by
          calc (2 : ℝ) = 2 ^ 1 := by norm_num
            _ ≤ 2 ^ v := pow_le_pow_right₀ (by norm_num) hv1
        have hLr : (Lof t : ℝ) ≤ u := by exact_mod_cast hL
        have hu0 : (0 : ℝ) < u := by exact_mod_cast hu1
        rw [div_le_one (by positivity)]; nlinarith
    have hs := scaled F c r hF1 η hη0 (by omega)
    have h8 := EssUpper.capF_ge8 F hF8 η hη0 hη1 i
    calc 2 * (B : ℝ) ≤ _ := hmin
      _ ≤ Ark.capF F η * ((F * c + r : ℕ) : ℝ) ^ 2 := hs
      _ ≤ Sigma.capCol i * ((F * c + r : ℕ) : ℝ) ^ 2 := by gcongr
  push Not at hF8
  have hF7 : F ≤ 7 := by omega
  -- c a power of 2 or 3: escape
  have hp5 : p ≠ 2 ∧ p ≠ 3 := by
    constructor <;> rintro rfl <;> exact hE (Or.inr (Or.inr (Or.inl
      ⟨F, c, r, hF1, hF7, by (first | exact Or.inl ⟨b, hc⟩ | exact Or.inr ⟨b, hc⟩), hr, rfl,
        by omega⟩)))
  have hc2 : c % 2 = 1 := by
    rw [hc]; apply Nat.odd_iff.mp; apply Odd.pow
    exact hp.odd_of_ne_two hp5.1
  have hc3 : c % 3 ≠ 0 := by
    intro h0
    have : 3 ∣ p ^ b := hc ▸ Nat.dvd_of_mod_eq_zero h0
    have := (Nat.prime_dvd_prime_iff_eq Nat.prime_three hp).mp (Nat.prime_three.dvd_of_dvd_pow this)
    exact hp5.2 this.symm
  -- pinned foreign prime: escape
  have hnotpin : ¬ (u ≤ 9 ∨ ((∃ e, u = 3 ^ e) ∧ v ≤ 4)) := by
    intro hpin
    exact hE (Or.inr (Or.inr (Or.inr ⟨F, c, r, hF1, hF7, ⟨p, b, hp.prime, by omega, hc.symm⟩, hr,
      ⟨v, u, hrv, hpin⟩, rfl, by omega⟩)))
  push Not at hnotpin
  have hu11 : 11 ≤ u := by omega
  have hpow3 : ∀ e, u = 3 ^ e → 5 ≤ v := by
    intro e he; by_contra hv; exact absurd (hnotpin.2 ⟨e, he⟩) (by omega)
  have hcb := EssUpper.config_bound n F c r v u (Lof t) hF1 hF7 rfl hc2 hc3 hr2 hr3 hrv hu2 hu11 hL
    h3 hpow3
  exact hmin.trans hcb

/-- At even n every ceiling is at least 1/9 = cap_4(1/1) = 1/(1 + 2)²: the even classes'
(d0/2, F0) are (1, 1) and (3, 1), with sum at most 1 + 4 and product at most 1·4. -/
theorem capCol_even (k : ℕ) (hk : k < 12) (h : k % 2 = 0) :
    (1 / 9 : ℝ) ≤ Sigma.capCol ⟨k, hk⟩ := by
  have e9 : Ark.capF 4 (1 / 1) = 1 / 9 := by
    rw [EssLimits.capF_inv 4 1 one_pos]; push_cast
    rw [show (4 : ℝ) = 2 ^ 2 by norm_num, Real.sqrt_sq (by norm_num), Real.sqrt_one]; norm_num
  rw [← e9, EssLimits.capCol_eq]
  have hs : 0 < (Sigma.d0 ⟨k, hk⟩ : ℝ) / 2 ∧ (Sigma.d0 ⟨k, hk⟩ : ℝ) / 2 + Sigma.F0 ⟨k, hk⟩ ≤ 1 + 4 ∧
      (Sigma.d0 ⟨k, hk⟩ : ℝ) / 2 * Sigma.F0 ⟨k, hk⟩ ≤ 1 * 4 := by
    interval_cases k <;> simp_all [Sigma.F0, Sigma.d0] <;> norm_num
  exact EssLimits.capF_le_capF 4 _ 1 _ one_pos hs.1 (by push_cast; linarith)
    (by push_cast; linarith)

theorem n_of_perm {C : Config} {l : List CPart} (h : C.parts.Perm l) :
    C.n = (l.map CPart.sizeC).sum := (h.map _).sum_eq

/-- **Every shape Proposition 1 leaves.** -/
theorem cfg_bound (C : Config) (hC : GAdm C) (hfo : C.FoFree)
    (hpc : (C.parts.filter Prop1Final.isPc).length ≤ 1)
    (hfr : (C.parts.filter Prop1Final.isFr).length ≤ 2)
    (hF15 : ∀ F c d, CPart.pc F c d ∈ C.parts → 2 ≤ C.parts.length → F ≤ 15)
    (hn : 30 ≤ C.n) (hE : ¬ Esc C.n) :
    2 * (C.safe : ℝ) ≤ Sigma.capCol ⟨C.n % 12, Nat.mod_lt _ (by norm_num)⟩ * (C.n : ℝ) ^ 2 := by
  obtain ⟨P, Q, hP, hQ, hperm⟩ := PartEMu.split_parts C.parts hfo
  have hcap := capCol_ge ⟨C.n % 12, Nat.mod_lt _ (by norm_num)⟩
  have hn2 : (0 : ℝ) ≤ (C.n : ℝ) ^ 2 := by positivity
  have hnr : (30 : ℝ) ≤ C.n := by exact_mod_cast hn
  obtain ⟨hpP, hqQ, hall, hnd⟩ := hC
  have hpairs : ∀ m, 2 * (pairs m : ℝ) ≤ (m : ℝ) ^ 2 := pairs_real
  match P, Q, hP, hQ, hperm with
  | [], [], _, _, hperm =>
    have := n_of_perm hperm; simp at this; omega
  | [], [(r, t)], _, _, hperm =>
    exfalso
    have hx : CPart.fr r t ∈ C.parts := hperm.mem_iff.mpr (by simp)
    have hr := (hall _ hx).1
    have : C.n = r := by rw [n_of_perm hperm]; simp [CPart.sizeC]
    exact hE (Or.inl (this ▸ hr.isPrimePow))
  | [(F, c, d)], [], _, _, hperm =>
    have hx : CPart.pc F c d ∈ C.parts := hperm.mem_iff.mpr (by simp)
    obtain ⟨hF1, ⟨b, hb, hcb⟩, -⟩ := hall _ hx
    have hnF : C.n = F * c := by rw [n_of_perm hperm]; simp [CPart.sizeC]
    have hs : C.safe ≤ F * pairs c := safe_le_term C hx (by simp [CPart.safeTerms, E5Assembly.Part.terms])
    by_cases hF13 : F ≤ 13
    · exact absurd (Or.inr (Or.inl ⟨F, c, hF1, hF13, ⟨C.p, b, hpP.prime, by omega, hcb.symm⟩, hnF⟩))
        hE
    · push Not at hF13
      have hsr : (C.safe : ℝ) ≤ F * pairs c := by exact_mod_cast hs
      have hFr : (14 : ℝ) ≤ F := by exact_mod_cast hF13
      have hnr' : (C.n : ℝ) = F * c := by rw [hnF]; push_cast; ring
      -- 2·SAFE ≤ F·c² = n²/F ≤ n²/14
      have h1 : 2 * (C.safe : ℝ) ≤ F * c ^ 2 := by nlinarith [hpairs c]
      have h2 : 14 * ((F : ℝ) * c ^ 2) ≤ (C.n : ℝ) ^ 2 := by
        rw [hnr']; have : (0 : ℝ) ≤ c ^ 2 := by positivity
        nlinarith
      nlinarith
  | [(F, c, d)], [(r, t)], _, _, hperm =>
    have hx : CPart.pc F c d ∈ C.parts := hperm.mem_iff.mpr (by simp)
    have hy : CPart.fr r t ∈ C.parts := hperm.mem_iff.mpr (by simp)
    obtain ⟨hF1, ⟨b, hb, hcb⟩, -⟩ := hall _ hx
    obtain ⟨hr, -, ht, f, htq⟩ := hall _ hy
    have hnF : C.n = F * c + r := by rw [n_of_perm hperm]; simp [CPart.sizeC]
    have hlen : 2 ≤ C.parts.length := by rw [hperm.length_eq]; simp
    have hB1 : C.safe ≤ F * pairs c := safe_le_term C hx (by simp [CPart.safeTerms, E5Assembly.Part.terms])
    have hB2 : C.safe ≤ orb r t false := safe_le_term C hy (by simp [CPart.safeTerms])
    have := core_bound F c r t C.safe C.p b C.q f hF1 (hF15 F c d hx hlen) hpP hb hcb hr ht hqQ htq
      hB1 hB2 (hnF ▸ hn) (hnF ▸ hE)
    have e : (⟨C.n % 12, Nat.mod_lt _ (by norm_num)⟩ : Fin 12) =
        ⟨(F * c + r) % 12, Nat.mod_lt _ (by norm_num)⟩ := Fin.ext (by simp [hnF])
    rw [e, hnF]; exact this
  | [], [(r1, t1), (r2, t2)], _, _, hperm =>
    have hx1 : CPart.fr r1 t1 ∈ C.parts := hperm.mem_iff.mpr (by simp)
    have hx2 : CPart.fr r2 t2 ∈ C.parts := hperm.mem_iff.mpr (by simp)
    have hnF : C.n = r1 + r2 := by rw [n_of_perm hperm]; simp [CPart.sizeC]
    have hne : r1 ≠ r2 := by
      have hnd' := hnd
      unfold Config.foreign at hnd'
      have := (hperm.filterMap _).nodup_iff.mp hnd'
      simpa using this
    have h9 : 9 * C.safe ≤ pairs C.n := by
      rcases Nat.lt_or_gt_of_ne hne with h | h
      · exact TwoForeign.s6_ceiling ⟨C.p, C.q, C.parts⟩ ⟨hpP, hqQ, hall, hnd⟩ hperm h
      · exact TwoForeign.s6_ceiling ⟨C.p, C.q, C.parts⟩ ⟨hpP, hqQ, hall, hnd⟩
          (hperm.trans (List.Perm.swap _ _ _)) h
    have h9r : 9 * (C.safe : ℝ) ≤ pairs C.n := by exact_mod_cast h9
    by_cases hev : C.n % 2 = 0
    · have := capCol_even (C.n % 12) (Nat.mod_lt _ (by norm_num)) (by omega)
      nlinarith [hpairs C.n]
    · -- one of the two primes is 2, whose orbital has at most one pair
      have hr1 := (hall _ hx1).1
      have hr2 := (hall _ hx2).1
      have h2 : r1 = 2 ∨ r2 = 2 := by
        by_contra hh; push Not at hh
        have o1 := hr1.odd_of_ne_two hh.1; have o2 := hr2.odd_of_ne_two hh.2
        rw [Nat.odd_iff] at o1 o2; omega
      have hs1 : C.safe ≤ 1 := by
        rcases h2 with rfl | rfl
        · exact (safe_le_term C hx1 (by simp [CPart.safeTerms])).trans
            ((orb_le_pairs 2 t1 false).trans (by decide))
        · exact (safe_le_term C hx2 (by simp [CPart.safeTerms])).trans
            ((orb_le_pairs 2 t2 false).trans (by decide))
      have : (C.safe : ℝ) ≤ 1 := by exact_mod_cast hs1
      nlinarith
  | [(F, c, d)], [(r1, t1), (r2, t2)], _, _, hperm =>
    have hx1 : CPart.fr r1 t1 ∈ C.parts := hperm.mem_iff.mpr (by simp)
    have hx2 : CPart.fr r2 t2 ∈ C.parts := hperm.mem_iff.mpr (by simp)
    have hne : r1 ≠ r2 := by
      have hnd' := hnd
      unfold Config.foreign at hnd'
      have := (hperm.filterMap _).nodup_iff.mp hnd'
      simpa using this
    have h16 : 16 * C.safe ≤ pairs C.n := by
      rcases Nat.lt_or_gt_of_ne hne with h | h
      · exact TwoForeign.s11_ceiling ⟨C.p, C.q, C.parts⟩ ⟨hpP, hqQ, hall, hnd⟩ hperm h
      · exact TwoForeign.s11_ceiling ⟨C.p, C.q, C.parts⟩ ⟨hpP, hqQ, hall, hnd⟩
          (hperm.trans (List.Perm.cons _ (List.Perm.swap _ _ _))) h
    have : 16 * (C.safe : ℝ) ≤ pairs C.n := by exact_mod_cast h16
    nlinarith [hpairs C.n]
  | _ :: _ :: _, _, hP, _, _ => simp at hP; omega
  | _, _ :: _ :: _ :: _, _, hQ, _ => simp at hQ; omega

/-! ## μ\* and δ -/

/-- **Theorem 4.6, given `HypHuppert`.** For `n ≥ 30` outside `Esc`,
`2·μ*(n) ≤ C_{n mod 12}·n²`. -/
theorem mu_upper (HH : Part0Fr.HypHuppert) (n : ℕ) (hn : 30 ≤ n) (hE : ¬ Esc n) :
    2 * (Part0Mu.muStar n : ℝ) ≤ Sigma.capCol ⟨n % 12, Nat.mod_lt _ (by norm_num)⟩ * (n : ℝ) ^ 2 := by
  set S : Set ℕ := {s | ∃ C, GAdm C ∧ C.n = n ∧ C.safe = s}
  have hne : S.Nonempty := by
    obtain ⟨Cf, hCf, hCn, -⟩ := Part0Mu.Bsafe_ge n (by omega)
    exact ⟨_, Cf, hCf, hCn, rfl⟩
  have hbdd : BddAbove S := ⟨pairs n, by
    rintro s ⟨C, -, hCn, rfl⟩
    have : C.parts ≠ [] := by
      intro h; simp [Config.n, Config.sizes, h] at hCn; omega
    rw [← hCn]; exact safe_le_pairs_n C this⟩
  set B := sSup S
  obtain ⟨C, hC, hCn, hCs⟩ := Nat.sSup_mem hne hbdd
  have hopt : ∀ C', GAdm C' → C'.n = C.n → C'.safe ≤ C.safe := fun C' h1 h2 => by
    rw [hCs]; exact le_csSup hbdd ⟨C', h1, h2.trans hCn, rfl⟩
  have hB : IsBsafe n B := ⟨⟨C, hC, hCn, hCs⟩, fun C' h1 h2 => le_csSup hbdd ⟨C', h1, h2, rfl⟩⟩
  have hmu : Part0Mu.muStar n ≤ B := Part0Mu.muStar_le HH (by omega) hB
  have hmur : (Part0Mu.muStar n : ℝ) ≤ B := by exact_mod_cast hmu
  have hcap := capCol_ge ⟨n % 12, Nat.mod_lt _ (by norm_num)⟩
  have hn2 : (0 : ℝ) ≤ (n : ℝ) ^ 2 := by positivity
  suffices h : 2 * (B : ℝ) ≤ Sigma.capCol ⟨n % 12, Nat.mod_lt _ (by norm_num)⟩ * (n : ℝ) ^ 2 by
    linarith
  by_cases hhi : pairs n < 25 * B
  · have hhi' : pairs C.n < 25 * C.safe := by rw [hCn, hCs]; exact hhi
    -- a D2-free optimum
    obtain ⟨C0, hC0, hn0, hs0, hfo0⟩ : ∃ C0, GAdm C0 ∧ C0.n = C.n ∧ C0.safe = C.safe ∧ C0.FoFree := by
      by_cases hfo : C.FoFree
      · exact ⟨C, hC, rfl, rfl, hfo⟩
      · simp only [Config.FoFree, not_forall, not_not] at hfo
        obtain ⟨F, r, t, hx⟩ := hfo
        obtain ⟨C', h1, h2, -, -, h5, h6⟩ := d2_case C hC hopt hhi' hx
        exact ⟨C', h1, h2, h5, h6⟩
    obtain ⟨C1, hC1, hfo1, hn1, hs1, hpc1, hfr1, -, hF15⟩ :=
      Prop1Final.prop1 C0 hC0 hfo0 (by rw [hn0, hs0]; exact hhi'.le)
    have hn1' : C1.n = n := by rw [hn1, hn0, hCn]
    have := cfg_bound C1 hC1 hfo1 hpc1 hfr1 hF15 (by omega) (by rw [hn1']; exact hE)
    rw [hn1'] at this
    have : (B : ℝ) ≤ C1.safe := by
      have : B ≤ C1.safe := by
        have h := hs1; rw [hs0, hCs] at h; exact h
      exact_mod_cast this
    linarith
  · push Not at hhi
    have h25 : 25 * (B : ℝ) ≤ pairs n := by exact_mod_cast hhi
    nlinarith [pairs_real n]

/-- δ(n) ≤ C_{n mod 12}·n/(n − 1) for `n ≥ 30` outside `Esc`. -/
theorem delta_upper (HH : Part0Fr.HypHuppert) (n : ℕ) (hn : 30 ≤ n) (hE : ¬ Esc n) :
    EssLimits.delta n ≤ Sigma.capCol ⟨n % 12, Nat.mod_lt _ (by norm_num)⟩ * n / (n - 1) := by
  have hm := mu_upper HH n hn hE
  have hp := EssLimits.two_pairs_real n (by omega)
  have hnr : (30 : ℝ) ≤ n := by exact_mod_cast hn
  have hpos : (0 : ℝ) < pairs n := by nlinarith
  unfold EssLimits.delta
  rw [div_le_div_iff₀ hpos (by linarith)]
  nlinarith

/-! ## ess lim sup -/

/-- ess lim sup of f on S is ≤ c. -/
def EssLimsupLe (S : Set ℕ) (f : ℕ → ℝ) (c : ℝ) : Prop :=
  ∀ c' > c, ∀ᶠ n in EssLimits.densityOne, n ∈ S → f n ≤ c'

/-- **The upper row: ess lim sup δ ≤ C_i on S_i**, given `HypHuppert` and Step 5's
`HypEscThin`. -/
theorem ess_limsup_le (HH : Part0Fr.HypHuppert) (HE : HypEscThin) (i : Fin 12) :
    EssLimsupLe (EssLimits.cls i) EssLimits.delta (Sigma.capCol i) := by
  intro c' hc'
  set C := Sigma.capCol i
  have hC0 : (0 : ℝ) < C := lt_of_lt_of_le (by norm_num) (capCol_ge i)
  obtain ⟨N, hN⟩ := exists_nat_gt (c' / (c' - C))
  filter_upwards [HE, EssLimits.densityOne_le_atTop (eventually_ge_atTop (N + 30))]
    with n hE hn hS
  have hi : (⟨n % 12, Nat.mod_lt _ (by norm_num)⟩ : Fin 12) = i := hS.2
  have hd := delta_upper HH n (by omega) hE
  rw [hi] at hd
  have hnr : ((N + 30 : ℕ) : ℝ) ≤ n := by exact_mod_cast hn
  push_cast at hnr
  have hpos : (0 : ℝ) < n - 1 := by linarith
  refine hd.trans ?_
  rw [div_le_iff₀ hpos]
  -- C·n ≤ c'(n − 1)  ⟸  n(c' − C) ≥ c'
  have hgap : 0 < c' - C := by linarith
  have : c' ≤ (n : ℝ) * (c' - C) := by
    have h1 : c' / (c' - C) < n := by linarith
    rw [div_lt_iff₀ hgap] at h1; linarith
  nlinarith

/-- **ess lim δ = C_i on every class**: the lower row (`EssLimits.ess_liminf_ge`, under
(BCG-AA)) together with the upper row. -/
theorem ess_lim (HH : Part0Fr.HypHuppert) (HE : HypEscThin)
    (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) BCG.almostAll) (i : Fin 12) :
    EssLimits.EssLiminfGe (EssLimits.cls i) EssLimits.delta (Sigma.capCol i) ∧
      EssLimsupLe (EssLimits.cls i) EssLimits.delta (Sigma.capCol i) :=
  ⟨EssLimits.ess_liminf_ge H i, ess_limsup_le HH HE i⟩

end EssUpperA
