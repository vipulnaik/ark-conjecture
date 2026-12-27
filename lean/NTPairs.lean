import NTLevel

/-!
# The pair quantities Λ_∀, Λ_most, Λ_∃ (`decomposition-value.md` §5)

The all-large routes fix two primes first, p ∈ (y, C·y] with p ∤ n and q ∈ (C·y, C²·y], and then
look for a prime r ∈ [n/4, n/2] with r ≡ n (mod p) and r ≡ 1 (mod q): a *good pair*. The three
pair sizes record how many pairs must be good — all, all but a (log n)^{−A} fraction, or one —
and they sit in a chain, with the smallest pair size bounding μ\*_dec from below.

The box ratio C is a parameter. The chain and the bound on μ\*_dec hold for every C ≥ 2; the input
theorems use Chebyshev's bounds (`primes_Ioc_32`) and so take C ≥ 32. Any fixed C changes y only
by a constant factor, so it cannot move an exponent (`pair_modulus_gt`, `decomposition-value.md`
§5.3).
-/

open Filter Real

namespace NTPairs

open NTGadgets NTGadgetsGen NTGadgetsExpo NTShparlinski NTLevel MuStarDec

/-- (p, q) is good for n: a prime r ∈ [n/4, n/2] with r ≡ n (mod p), r ≡ 1 (mod q). -/
def GoodPair (n p q : ℕ) : Prop :=
  ∃ r : ℕ, r.Prime ∧ r ≡ n [MOD p] ∧ r ≡ 1 [MOD q] ∧ n ≤ 4 * r ∧ 2 * r ≤ n

open Classical in
/-- The p-box: primes in (y, C·y] not dividing n. -/
noncomputable def pBox (C n y : ℕ) : Finset ℕ :=
  (Finset.Ioc y (C * y)).filter (fun p => p.Prime ∧ ¬ p ∣ n)

open Classical in
/-- The q-box: primes in (C·y, C²·y]. -/
noncomputable def qBox (C y : ℕ) : Finset ℕ := (Finset.Ioc (C * y) (C * (C * y))).filter Nat.Prime

open Classical in
/-- The bad pairs. -/
noncomputable def badPairs (C n y : ℕ) : Finset (ℕ × ℕ) :=
  (pBox C n y ×ˢ qBox C y).filter (fun pq => ¬ GoodPair n pq.1 pq.2)

/-- y is in range for n: 4 ≤ y, C ≤ y and 4·C·y ≤ n. -/
def InRange (C n y : ℕ) : Prop := 4 ≤ y ∧ C ≤ y ∧ 4 * C * y ≤ n

open Classical in
/-- **Λ_∃(n)**: the largest y in range with some good pair. -/
noncomputable def lamEx (C n : ℕ) : ℕ :=
  ((Finset.range (n + 1)).filter (fun y => InRange C n y ∧
    ∃ p ∈ pBox C n y, ∃ q ∈ qBox C y, GoodPair n p q)).sup id

open Classical in
/-- **Λ_most(n; A)**: the largest y in range whose boxes are nonempty and whose bad pairs are at
most a (log n)^{−A} fraction. -/
noncomputable def lamMost (C A n : ℕ) : ℕ :=
  ((Finset.range (n + 1)).filter (fun y => InRange C n y ∧ (pBox C n y).Nonempty ∧ (qBox C y).Nonempty ∧
    ((badPairs C n y).card : ℝ) * Real.log n ^ A ≤ (pBox C n y).card * (qBox C y).card)).sup id

open Classical in
/-- **Λ_∀(n)**: the largest y in range whose boxes are nonempty and all of whose pairs are good. -/
noncomputable def lamAll (C n : ℕ) : ℕ :=
  ((Finset.range (n + 1)).filter (fun y => InRange C n y ∧ (pBox C n y).Nonempty ∧
    (qBox C y).Nonempty ∧ ∀ p ∈ pBox C n y, ∀ q ∈ qBox C y, GoodPair n p q)).sup id

variable {C : ℕ}

/-! ## The chain Λ_∀ ≤ Λ_most ≤ Λ_∃ -/

theorem lamAll_le_lamMost (A n : ℕ) : lamAll C n ≤ lamMost C A n := by
  classical
  unfold lamAll lamMost
  apply Finset.sup_mono
  intro y hy
  simp only [Finset.mem_filter] at hy ⊢
  obtain ⟨hy0, hr, hP, hQ, hall⟩ := hy
  refine ⟨hy0, hr, hP, hQ, ?_⟩
  have : badPairs C n y = ∅ := by
    rw [Finset.eq_empty_iff_forall_notMem]
    intro pq h
    simp only [badPairs, Finset.mem_filter, Finset.mem_product] at h
    exact h.2 (hall _ h.1.1 _ h.1.2)
  rw [this]; simp; positivity

theorem lamMost_le_lamEx {A n : ℕ} (hA : 1 ≤ A) (hn : 3 ≤ n) : lamMost C A n ≤ lamEx C n := by
  classical
  unfold lamMost lamEx
  apply Finset.sup_mono
  intro y hy
  simp only [Finset.mem_filter] at hy ⊢
  obtain ⟨hy0, hr, hP, hQ, hbad⟩ := hy
  refine ⟨hy0, hr, ?_⟩
  by_contra hno
  push Not at hno
  have hall : badPairs C n y = pBox C n y ×ˢ qBox C y := by
    apply Finset.filter_true_of_mem
    intro pq h
    rw [Finset.mem_product] at h
    exact hno _ h.1 _ h.2
  rw [hall, Finset.card_product] at hbad
  push_cast at hbad
  have hl : 1 < Real.log n ^ A := by
    have : 1 < Real.log n := by
      rw [Real.lt_log_iff_exp_lt (by positivity)]
      have := Real.exp_one_lt_d9
      have : (3 : ℝ) ≤ n := by exact_mod_cast hn
      linarith
    exact one_lt_pow₀ this (by omega)
  have hpos : (0 : ℝ) < (pBox C n y).card * (qBox C y).card := by
    have := hP.card_pos; have := hQ.card_pos; positivity
  nlinarith

/-! ## Λ_∃ bounds μ\*_dec -/

/-- A good pair in the boxes gives a decomposition with p, q ≥ y and r ≥ n/4. -/
theorem decomp_of_good {n y p q : ℕ} (hy : InRange C n y) (hp : p ∈ pBox C n y)
    (hq : q ∈ qBox C y) (hg : GoodPair n p q) : DecompG 2 y y ((n : ℝ) / 4) n := by
  classical
  simp only [pBox, qBox, Finset.mem_filter, Finset.mem_Ioc] at hp hq
  obtain ⟨r, hr, hrp, hrq, hr4, hr2⟩ := hg
  obtain ⟨hy4, hCy, hyn⟩ := hy
  have e : 4 * C * y = 4 * (C * y) := by ring
  exact decomp_of_pq hp.2.1 hq.2 hp.1.1 (by omega) (by omega) (by omega) hr hrp hrq hr4 hr2

/-- n·y/8 ≤ gbound 2 y y (n/4) n when 8y ≤ n. -/
theorem gbound_ge {n y : ℕ} (hy : 8 * y ≤ n) :
    (n : ℝ) * y / 8 ≤ gbound 2 y y ((n : ℝ) / 4) n := by
  have hyn : (y : ℝ) * 8 ≤ n := by exact_mod_cast (by omega : y * 8 ≤ n)
  have hy0 : (0 : ℝ) ≤ y := by positivity
  have hn0 : (0 : ℝ) ≤ n := by positivity
  unfold gbound
  refine le_min (le_min ?_ ?_) (le_min ?_ ?_)
  · apply le_of_eq; ring
  · nlinarith
  · nlinarith
  · nlinarith

/-- **μ\*_dec(n) ≥ n·Λ_∃(n)/8.** -/
theorem muStarDec_ge_lamEx (hC : 2 ≤ C) (n : ℕ) : (n : ℝ) * lamEx C n / 8 ≤ muStarDec n := by
  classical
  rcases Nat.eq_zero_or_pos (lamEx C n) with h0 | hpos
  · rw [h0]; simp
  · unfold lamEx at hpos ⊢
    set S := (Finset.range (n + 1)).filter (fun y => InRange C n y ∧
      ∃ p ∈ pBox C n y, ∃ q ∈ qBox C y, GoodPair n p q)
    have hne : S.Nonempty := by
      by_contra h
      rw [Finset.not_nonempty_iff_eq_empty] at h
      rw [h] at hpos; simp at hpos
    obtain ⟨y, hy, hyeq⟩ := Finset.exists_mem_eq_sup S hne id
    rw [hyeq]
    simp only [S, Finset.mem_filter] at hy
    obtain ⟨-, hr, p, hp, q, hq, hg⟩ := hy
    have hD := decomp_of_good hr hp hq hg
    have h1 := gbound_le_muStarDec_gen (by norm_num) (by positivity) (by positivity)
      (by positivity) hD
    obtain ⟨h1', h2', h3'⟩ := hr
    have h8 : 8 * y ≤ 4 * C * y := Nat.mul_le_mul_right y (by omega)
    exact (gbound_ge (by simp only [id]; omega)).trans h1

/-! ## The boxes are large -/

open Classical in
/-- Under the size conditions (32 ≤ C ≤ y), each box has at least y/(2 log y) primes. -/
theorem box_cards {n y K : ℕ} (hC : 32 ≤ C) (hn1 : 1 ≤ n) (hCy : C ≤ y) (hyK : n < y ^ K)
    (hKy : (K : ℝ) ≤ y / (2 * Real.log y)) :
    (y : ℝ) / (2 * Real.log y) ≤ (pBox C n y).card ∧
      (y : ℝ) / (2 * Real.log y) ≤ (qBox C y).card := by
  have hy32 : 32 ≤ y := by omega
  have hy1 : (1 : ℝ) < y := by exact_mod_cast (by omega : 1 < y)
  have hly : 0 < Real.log y := Real.log_pos hy1
  set Pall := (Finset.Ioc y (32 * y)).filter Nat.Prime
  set T := Pall.filter (fun p => p ∣ n)
  set P32 := Pall.filter (fun p => ¬ p ∣ n)
  have hPT : P32.card + T.card = Pall.card := by
    have := Finset.card_filter_add_card_filter_not (s := Pall) (fun p => ¬ p ∣ n)
    simp only [not_not] at this; exact this
  have hT : T.card < K := few_large_divisors hn1 (by omega) hyK T (fun p hp => by
    simp only [T, Pall, Finset.mem_filter, Finset.mem_Ioc] at hp
    exact ⟨hp.1.2, hp.1.1.1, hp.2⟩)
  have hPall := primes_Ioc_32 hy32
  have hsubP : P32 ⊆ pBox C n y := by
    intro p hp
    simp only [P32, Pall, pBox, Finset.mem_filter, Finset.mem_Ioc] at hp ⊢
    have : 32 * y ≤ C * y := Nat.mul_le_mul_right y hC
    exact ⟨⟨hp.1.1.1, by omega⟩, hp.1.2, hp.2⟩
  have hsubQ : (Finset.Ioc (C * y) (32 * (C * y))).filter Nat.Prime ⊆ qBox C y := by
    intro q hq
    simp only [qBox, Finset.mem_filter, Finset.mem_Ioc] at hq ⊢
    have : 32 * (C * y) ≤ C * (C * y) := Nat.mul_le_mul_right _ hC
    exact ⟨⟨hq.1.1, by omega⟩, hq.2⟩
  refine ⟨?_, ?_⟩
  · have h1 : (Pall.card : ℝ) = P32.card + T.card := by exact_mod_cast hPT.symm
    have h2 : (T.card : ℝ) ≤ K := by exact_mod_cast hT.le
    have e : (y : ℝ) / Real.log y = y / (2 * Real.log y) + y / (2 * Real.log y) := by
      field_simp; ring
    have h3 : (P32.card : ℝ) ≤ (pBox C n y).card := by exact_mod_cast Finset.card_le_card hsubP
    linarith
  · have hCy32 : 32 ≤ C * y := le_trans hC (Nat.le_mul_of_pos_right C (by omega))
    have h := primes_Ioc_32 hCy32
    have h3 : (((Finset.Ioc (C * y) (32 * (C * y))).filter Nat.Prime).card : ℝ) ≤ (qBox C y).card := by
      exact_mod_cast Finset.card_le_card hsubQ
    have hC1 : (1 : ℝ) ≤ C := by exact_mod_cast (by omega : 1 ≤ C)
    have hCyr : (C : ℝ) ≤ y := by exact_mod_cast hCy
    have hl2 : Real.log ((C * y : ℕ) : ℝ) ≤ 2 * Real.log y := by
      push_cast
      rw [Real.log_mul (by positivity) (by positivity)]
      have : Real.log C ≤ Real.log y := Real.log_le_log (by positivity) hCyr
      linarith
    have hl0 : 0 < Real.log ((C * y : ℕ) : ℝ) :=
      Real.log_pos (by exact_mod_cast (by omega : 1 < C * y))
    refine le_trans ?_ (h.trans h3)
    rw [div_le_div_iff₀ (by positivity) hl0]
    push_cast at hl2 ⊢
    have : (y : ℝ) ≤ C * y := by nlinarith
    have : (0 : ℝ) ≤ y := by positivity
    nlinarith

/-- A bad pair gives a bad modulus. -/
theorem badMod_of_bad {n p q : ℕ} (hp : p.Prime) (hq : q.Prime) (hpq : p < q) (hpn : ¬ p ∣ n)
    (hb : ¬ GoodPair n p q) : BadMod n (p * q) := by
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
    rw [Nat.mod_eq_zero_of_dvd h, Nat.one_mod_eq_one.mpr (by have := hq.two_le; omega)] at this
    exact absurd this (by norm_num)
  refine ⟨a, Nat.Coprime.mul_right hap haq, fun r hr hrm h4 h2 => hb ⟨r, hr, ?_, ?_, h4, h2⟩⟩
  · exact (Nat.ModEq.of_mul_right q hrm).trans ha1
  · exact (Nat.ModEq.of_mul_left p hrm).trans ha2

/-! ## The inputs bound the pair quantities -/

/-- The size conditions used by the input theorems, for a box ratio C and a size function Y. -/
def SizeCond (C K : ℕ) (E : ℕ → ℝ) (Y : ℕ → ℕ) (n : ℕ) : Prop :=
  C ≤ Y n ∧ n < Y n ^ K ∧ ((C ^ 3 * Y n ^ 2 : ℕ) : ℝ) ≤ E n ∧ 4 * C * Y n ≤ n ∧
    (K : ℝ) ≤ Y n / (2 * Real.log (Y n)) ∧ 4 * (C : ℝ) ^ 3 < Real.log n

/-- Every modulus pq from the boxes exceeds C·y², so it lies beyond the reach of a level-ϑ input
as soon as C·y² ≥ n^ϑ: whatever C is, the pair-first argument needs y ≤ n^{ϑ/2}. -/
theorem pair_modulus_gt {n y p q : ℕ} (hp : p ∈ pBox C n y) (hq : q ∈ qBox C y) :
    C * y ^ 2 < p * q := by
  classical
  simp only [pBox, qBox, Finset.mem_filter, Finset.mem_Ioc] at hp hq
  calc C * y ^ 2 = y * (C * y) := by ring
    _ < p * q := Nat.mul_lt_mul'' hp.1.1 hq.1.1

/-- The modulus bound pq ≤ C³·y². -/
theorem pair_modulus_le {n y p q : ℕ} (hp : p ∈ pBox C n y) (hq : q ∈ qBox C y) :
    p * q ≤ C ^ 3 * y ^ 2 := by
  classical
  simp only [pBox, qBox, Finset.mem_filter, Finset.mem_Ioc] at hp hq
  calc p * q ≤ (C * y) * (C * (C * y)) := Nat.mul_le_mul hp.1.2 hq.1.2
    _ = C ^ 3 * y ^ 2 := by ring

open Classical in
/-- **A level of distribution bounds Λ_most**: the level input at A + 3 and the size conditions
give Y(n) ≤ Λ_most(n; A) for all large n, for any box ratio C ≥ 32. -/
theorem lamMost_of_level {ϑ : ℝ} {A : ℕ} (hC : 32 ≤ C) (hin : LevelInput ϑ (A + 3))
    (Y : ℕ → ℕ) (K : ℕ) (hY : ∀ᶠ n : ℕ in atTop, SizeCond C K (fun n => (n : ℝ) ^ ϑ) Y n) :
    ∀ᶠ n : ℕ in atTop, Y n ≤ lamMost C A n := by
  filter_upwards [hin, hY] with n hI ⟨hCy, hyK, hyM, hyn, hKy, hlogn⟩
  set y := Y n
  have hyy : y ≤ 4 * C * y := Nat.le_mul_of_pos_left y (by omega)
  have hn1 : 1 ≤ n := by omega
  have hy1 : (1 : ℝ) < y := by exact_mod_cast (by omega : 1 < y)
  have hly : 0 < Real.log y := Real.log_pos hy1
  have hyle : (y : ℝ) ≤ n := by exact_mod_cast (by omega : y ≤ n)
  have hlyn : Real.log y ≤ Real.log n := Real.log_le_log (by linarith) hyle
  have hC0 : (0 : ℝ) < C := by exact_mod_cast (by omega : 0 < C)
  have hln : 0 < Real.log n := lt_of_lt_of_le (by positivity) hlogn.le
  obtain ⟨hP, hQ⟩ := box_cards hC hn1 hCy hyK hKy
  have hP0 : 0 < (pBox C n y).card := by
    have : (0 : ℝ) < (pBox C n y).card := lt_of_lt_of_le (by positivity) hP
    exact_mod_cast this
  have hQ0 : 0 < (qBox C y).card := by
    have : (0 : ℝ) < (qBox C y).card := lt_of_lt_of_le (by positivity) hQ
    exact_mod_cast this
  set M := C ^ 3 * y ^ 2
  set B := (Finset.Icc 1 M).filter (fun m => BadMod n m)
  have hinj : Set.InjOn (fun pq : ℕ × ℕ => pq.1 * pq.2)
      ((badPairs C n y : Finset (ℕ × ℕ)) : Set (ℕ × ℕ)) := by
    rintro ⟨p, q⟩ h1 ⟨p', q'⟩ h2 h
    simp only [badPairs, pBox, qBox, Finset.coe_filter, Finset.mem_product, Finset.mem_filter,
      Finset.mem_Ioc, Set.mem_setOf_eq] at h1 h2
    simp only at h
    obtain ⟨e1, e2⟩ := mul_inj_of_lt h1.1.1.2.1 h1.1.2.2 h2.1.1.2.1 h2.1.2.2 (by omega) (by omega) h
    rw [e1, e2]
  have hmaps : ∀ pq ∈ badPairs C n y, pq.1 * pq.2 ∈ B := by
    rintro ⟨p, q⟩ h
    have hpP : p ∈ pBox C n y := (Finset.mem_product.mp (Finset.mem_filter.mp h).1).1
    have hqQ : q ∈ qBox C y := (Finset.mem_product.mp (Finset.mem_filter.mp h).1).2
    have hb : ¬ GoodPair n p q := (Finset.mem_filter.mp h).2
    have hle := pair_modulus_le hpP hqQ
    simp only [pBox, qBox, Finset.mem_filter, Finset.mem_Ioc] at hpP hqQ
    simp only [B, Finset.mem_filter, Finset.mem_Icc]
    exact ⟨⟨Nat.mul_pos hpP.2.1.pos hqQ.2.pos, hle⟩,
      badMod_of_bad hpP.2.1 hqQ.2 (by omega) hpP.2.2 hb⟩
  have hbadB : (badPairs C n y).card ≤ B.card := Finset.card_le_card_of_injOn _ hmaps hinj
  have hB := hI M hyM
  have hPQ : (y : ℝ) ^ 2 / (4 * Real.log n ^ 2) ≤ (pBox C n y).card * (qBox C y).card := by
    have h2 : (y : ℝ) ^ 2 / (4 * Real.log n ^ 2) ≤
        (y / (2 * Real.log y)) * (y / (2 * Real.log y)) := by
      rw [div_mul_div_comm, div_le_div_iff₀ (by positivity) (by positivity)]
      have : Real.log y * Real.log y ≤ Real.log n ^ 2 := by nlinarith
      nlinarith [sq_nonneg (y : ℝ)]
    exact h2.trans (mul_le_mul hP hQ (by positivity) (by positivity))
  have hcount : ((badPairs C n y).card : ℝ) * Real.log n ^ A ≤
      (pBox C n y).card * (qBox C y).card := by
    have h1 : ((badPairs C n y).card : ℝ) ≤ (M : ℝ) / Real.log n ^ (A + 3) :=
      (by exact_mod_cast hbadB : ((badPairs C n y).card : ℝ) ≤ B.card).trans hB
    have hlA : 0 < Real.log n ^ A := by positivity
    have e : (M : ℝ) / Real.log n ^ (A + 3) * Real.log n ^ A = M / Real.log n ^ 3 := by
      rw [pow_add]; field_simp
    have h3 : ((M : ℕ) : ℝ) / Real.log n ^ 3 ≤ (y : ℝ) ^ 2 / (4 * Real.log n ^ 2) := by
      simp only [M]; push_cast
      rw [div_le_div_iff₀ (by positivity) (by positivity)]
      have : (C : ℝ) ^ 3 * 4 * Real.log n ^ 2 ≤ Real.log n ^ 3 := by
        have : Real.log n ^ 3 = Real.log n * Real.log n ^ 2 := by ring
        rw [this]
        have : (0 : ℝ) < Real.log n ^ 2 := by positivity
        nlinarith
      have hy2 : (0 : ℝ) ≤ y ^ 2 := by positivity
      nlinarith
    calc ((badPairs C n y).card : ℝ) * Real.log n ^ A
        ≤ (M : ℝ) / Real.log n ^ (A + 3) * Real.log n ^ A := mul_le_mul_of_nonneg_right h1 hlA.le
      _ = M / Real.log n ^ 3 := e
      _ ≤ _ := h3.trans hPQ
  unfold lamMost
  apply Finset.le_sup (f := id)
  simp only [Finset.mem_filter, Finset.mem_range]
  exact ⟨by omega, ⟨by omega, hCy, hyn⟩, Finset.card_pos.mp hP0, Finset.card_pos.mp hQ0, hcount⟩

open Classical in
/-- **The interval input (ERH, BBKN's Lemma 5.1) bounds Λ_∀**: if every progression mod m ≤ D(n)
has a prime in [n/4, n/2], then Y(n) ≤ Λ_∀(n) for all large n, for any box ratio C ≥ 32. -/
theorem lamAll_of_interval {D : ℕ → ℝ} (hC : 32 ≤ C) (hin : IntervalAPInput D) (Y : ℕ → ℕ)
    (K : ℕ) (hY : ∀ᶠ n : ℕ in atTop, SizeCond C K D Y n) :
    ∀ᶠ n : ℕ in atTop, Y n ≤ lamAll C n := by
  filter_upwards [hin, hY] with n hI ⟨hCy, hyK, hyD, hyn, hKy, _hlg⟩
  set y := Y n
  have hyy : y ≤ 4 * C * y := Nat.le_mul_of_pos_left y (by omega)
  have hn1 : 1 ≤ n := by omega
  have hy1 : (1 : ℝ) < y := by exact_mod_cast (by omega : 1 < y)
  obtain ⟨hP, hQ⟩ := box_cards hC hn1 hCy hyK hKy
  have hly : 0 < Real.log y := Real.log_pos hy1
  have hP0 : 0 < (pBox C n y).card := by
    have : (0 : ℝ) < (pBox C n y).card := lt_of_lt_of_le (by positivity) hP
    exact_mod_cast this
  have hQ0 : 0 < (qBox C y).card := by
    have : (0 : ℝ) < (qBox C y).card := lt_of_lt_of_le (by positivity) hQ
    exact_mod_cast this
  have hall : ∀ p ∈ pBox C n y, ∀ q ∈ qBox C y, GoodPair n p q := by
    intro p hp q hq
    have hle := pair_modulus_le hp hq
    simp only [pBox, qBox, Finset.mem_filter, Finset.mem_Ioc] at hp hq
    by_contra hb
    obtain ⟨a, hacop, hno⟩ := badMod_of_bad hp.2.1 hq.2 (by omega) hp.2.2 hb
    have hmD : ((p * q : ℕ) : ℝ) ≤ D n := le_trans (by exact_mod_cast hle) hyD
    obtain ⟨r, hr, hrm, h4, h2⟩ := hI (p * q) a (Nat.mul_pos hp.2.1.pos hq.2.pos) hmD hacop
    exact hno r hr hrm h4 h2
  unfold lamAll
  apply Finset.le_sup (f := id)
  simp only [Finset.mem_filter, Finset.mem_range]
  exact ⟨by omega, ⟨by omega, hCy, hyn⟩, Finset.card_pos.mp hP0, Finset.card_pos.mp hQ0, hall⟩

/-! ## Exponent forms -/

/-- **The size conditions for Y = ⌊n^β⌋**, for any fixed C ≥ 2, whenever 0 < β < 1 and
2β < ϑ. The constant C enters only through thresholds on n. -/
theorem pair_sizes {ϑ β : ℝ} (hC : 2 ≤ C) (hβ0 : 0 < β) (hβl : β < ϑ / 2) (hβ1 : β < 1) :
    ∃ K : ℕ, ∀ᶠ n : ℕ in atTop,
      SizeCond C K (fun n => (n : ℝ) ^ ϑ) (fun n => ⌊(n : ℝ) ^ β⌋₊) n := by
  set lam := ϑ
  set K : ℕ := ⌈1 / β⌉₊ + 1
  have hKβ : 1 < (K : ℝ) * β := by
    have h1 : 1 / β ≤ ⌈1 / β⌉₊ := Nat.le_ceil _
    have h2 : (K : ℝ) = ⌈1 / β⌉₊ + 1 := by simp [K]
    rw [h2]
    have : 1 / β * β = 1 := by field_simp
    nlinarith
  set Y : ℕ → ℕ := fun n => ⌊(n : ℝ) ^ β⌋₊
  have hC2 : (2 : ℝ) ≤ C := by exact_mod_cast hC
  have hlogo : ∀ᶠ n : ℕ in atTop, Real.log n ≤ 1 / (4 * K) * (n : ℝ) ^ β := by
    have h := (isLittleO_log_rpow_atTop hβ0).bound (c := 1 / (4 * K)) (by positivity)
    have h' := tendsto_natCast_atTop_atTop.eventually h
    filter_upwards [h', eventually_ge_atTop 1] with n hn hn1
    have hn1' : (1 : ℝ) ≤ n := by exact_mod_cast hn1
    rw [Real.norm_of_nonneg (Real.log_nonneg hn1'),
      Real.norm_of_nonneg (Real.rpow_nonneg (by positivity) _)] at hn
    exact hn
  have hlogbig : ∀ᶠ n : ℕ in atTop, 4 * (C : ℝ) ^ 3 < Real.log n :=
    (Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop).eventually (eventually_gt_atTop _)
  refine ⟨K, ?_⟩
  filter_upwards [ev_rpow_ge hβ0 C, ev_pow_le (by linarith : (1 : ℝ) < K * β) (2 ^ (K + 1)),
    ev_pow_le (by linarith : 2 * β < lam) ((C : ℝ) ^ 3),
    ev_pow_le hβ1 (4 * C), hlogo, hlogbig, eventually_ge_atTop 1] with n h4 hK hDl hn hlo hlb hn1
  have hn0 : (0 : ℝ) < n := by exact_mod_cast hn1
  have hx0 : 0 ≤ (n : ℝ) ^ β := (Real.rpow_pos_of_pos hn0 β).le
  have hYle : (Y n : ℝ) ≤ (n : ℝ) ^ β := Nat.floor_le hx0
  have hYge : (n : ℝ) ^ β / 2 ≤ Y n := floor_ge_half (by linarith)
  have hYC : C ≤ Y n := Nat.le_floor (by exact_mod_cast h4)
  refine ⟨hYC, ?_, ?_, ?_, ?_, hlb⟩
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
  · rw [show ((C ^ 3 * Y n ^ 2 : ℕ) : ℝ) = (C : ℝ) ^ 3 * (Y n : ℝ) ^ 2 by push_cast; ring]
    have hY2 : (Y n : ℝ) ^ 2 ≤ (n : ℝ) ^ (2 * β) := by
      rw [show (2 : ℝ) * β = β * (2 : ℕ) by push_cast; ring, Real.rpow_mul_natCast hn0.le]
      exact pow_le_pow_left₀ (by positivity) hYle 2
    calc (C : ℝ) ^ 3 * (Y n : ℝ) ^ 2 ≤ (C : ℝ) ^ 3 * (n : ℝ) ^ (2 * β) :=
          mul_le_mul_of_nonneg_left hY2 (by positivity)
      _ ≤ (n : ℝ) ^ lam := hDl
  · have : (4 * C : ℝ) * (Y n : ℝ) ≤ n := by
      calc (4 * C : ℝ) * (Y n : ℝ) ≤ (4 * C) * (n : ℝ) ^ β :=
            mul_le_mul_of_nonneg_left hYle (by positivity)
        _ ≤ (n : ℝ) ^ (1 : ℝ) := hn
        _ = n := Real.rpow_one _
    exact_mod_cast this
  · have hY1 : (1 : ℝ) < Y n := by exact_mod_cast (by omega : 1 < Y n)
    have hlY : 0 < Real.log (Y n) := Real.log_pos hY1
    have hYn : (Y n : ℝ) ≤ n := hYle.trans (by
      calc (n : ℝ) ^ β ≤ (4 * C) * (n : ℝ) ^ β := by nlinarith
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

/-- **Level ϑ ⇒ Λ_most(n; A) ≥ ⌊n^β⌋ for all large n, for every β < ϑ/2** (β < 1), for any
box ratio C ≥ 32. -/
theorem lamMost_pow {ϑ β : ℝ} {A : ℕ} (hC : 32 ≤ C) (hin : LevelInput ϑ (A + 3)) (hβ0 : 0 < β)
    (hβl : β < ϑ / 2) (hβ1 : β < 1) :
    ∀ᶠ n : ℕ in atTop, ⌊(n : ℝ) ^ β⌋₊ ≤ lamMost C A n := by
  obtain ⟨K, hY⟩ := pair_sizes (C := C) (by omega) hβ0 hβl hβ1
  exact lamMost_of_level hC hin (fun n => ⌊(n : ℝ) ^ β⌋₊) K hY

/-- **Bombieri–Vinogradov: Λ_most ≥ ⌊n^β⌋ eventually, every β < 1/4.** -/
theorem lamMost_bv (H : HypBV) {β : ℝ} (hC : 32 ≤ C) (A : ℕ) (hβ0 : 0 < β) (hβ : β < 1 / 4) :
    ∀ᶠ n : ℕ in atTop, ⌊(n : ℝ) ^ β⌋₊ ≤ lamMost C A n :=
  lamMost_pow (ϑ := 2 * β + (1 / 4 - β)) hC (H.level _ (by linarith) (by linarith) (A + 3)) hβ0
    (by linarith) (by linarith)

/-- **E–H: Λ_most ≥ ⌊n^β⌋ eventually, every β < 1/2.** -/
theorem lamMost_eh (H : HypEH) {β : ℝ} (hC : 32 ≤ C) (A : ℕ) (hβ0 : 0 < β) (hβ : β < 1 / 2) :
    ∀ᶠ n : ℕ in atTop, ⌊(n : ℝ) ^ β⌋₊ ≤ lamMost C A n :=
  lamMost_pow (ϑ := 2 * β + (1 / 2 - β)) hC (H.level _ (by linarith) (by linarith) (A + 3)) hβ0
    (by linarith) (by linarith)

/-! ## The r-first dual -/

open Classical in
/-- **The r-first quantity**: the largest p ≤ n such that n has a decomposition (either shape)
with A = K, a prime ≥ p in the F-part, q ≥ (n/K)^α and r ≥ n/K. This is what the almost-all
routes control: choose r with a large q ∣ r − 1 first, then a large prime p ∣ n − r. -/
noncomputable def rFirst (α : ℝ) (K n : ℕ) : ℕ :=
  ((Finset.range (n + 1)).filter (fun s : ℕ =>
    DecompAny K (s : ℝ) (((n : ℝ) / K) ^ α) ((n : ℝ) / K) n)).sup id

theorem decompAny_p_le {A P Q R : ℝ} {n : ℕ} (h : DecompAny A P Q R n) :
    ∃ p : ℕ, p ≤ n ∧ P ≤ p ∧ DecompAny A p Q R n := by
  rcases h with ⟨F, p, q, r, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13⟩ |
    ⟨p, q, r, h2, h3, h4, h5, h6, h7, h9, h10, h11, h12, h13⟩
  · have : p ≤ F * p := Nat.le_mul_of_pos_left p (by omega)
    exact ⟨p, by omega, h11, Or.inl ⟨F, p, q, r, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, le_rfl,
      h12, h13⟩⟩
  · exact ⟨p, by omega, h11, Or.inr ⟨p, q, r, h2, h3, h4, h5, h6, h7, h9, h10, le_rfl, h12, h13⟩⟩

/-- **μ\*_dec(n) ≥ gbound at P = rFirst(n)**, i.e. ≥ min{(n/K)·rFirst/4, (n/K)^{1+α}, (n/K)²/4}. -/
theorem muStarDec_ge_rFirst {α : ℝ} {K : ℕ} (hK : 1 ≤ K) (n : ℕ) :
    gbound K (rFirst α K n) (((n : ℝ) / K) ^ α) ((n : ℝ) / K) n ≤ muStarDec n := by
  classical
  have hK' : (1 : ℝ) ≤ K := by exact_mod_cast hK
  have hK0 : (0 : ℝ) < K := by linarith
  rcases Nat.eq_zero_or_pos (rFirst α K n) with h0 | hpos
  · -- gbound with P = 0 is ≤ 0
    rw [h0]
    have : gbound K ((0 : ℕ) : ℝ) (((n : ℝ) / K) ^ α) ((n : ℝ) / K) n ≤ 0 := by
      unfold gbound; simp
    exact this.trans (by positivity)
  · unfold rFirst at hpos ⊢
    set S := (Finset.range (n + 1)).filter (fun s : ℕ =>
      DecompAny K (s : ℝ) (((n : ℝ) / K) ^ α) ((n : ℝ) / K) n)
    have hne : S.Nonempty := by
      by_contra h
      rw [Finset.not_nonempty_iff_eq_empty] at h
      rw [h] at hpos; simp at hpos
    obtain ⟨s, hs, hseq⟩ := Finset.exists_mem_eq_sup S hne id
    rw [hseq]
    simp only [S, Finset.mem_filter] at hs
    exact gbound_le_muStarDec_any hK' (by positivity) (by positivity) (by positivity) hs.2

/-- Membership in Shparlinski's set puts rFirst above s(n). -/
theorem rFirst_ge {α : ℝ} {K : ℕ} {s : ℕ → ℝ} {n : ℕ} (h : n ∈ ShpSet α K s) :
    s n ≤ rFirst α K n := by
  classical
  obtain ⟨p, hpn, hsp, hd⟩ := decompAny_p_le h
  refine hsp.trans ?_
  have : p ≤ rFirst α K n := by
    unfold rFirst
    apply Finset.le_sup (f := id)
    simp only [Finset.mem_filter, Finset.mem_range]
    exact ⟨by omega, hd⟩
  exact_mod_cast this

open ExpoRungs EssLimits in
/-- **The window input bounds rFirst for almost all n**: with Balog–Sárközy and the window input
at (α, K, B, k), rFirst(n) ≥ n^γ for almost all n, for every 0 < γ < 1. -/
theorem rFirst_of_window {c c₁ : ℝ} (BS : HypBalogSarkozy c c₁) (hc : 0 ≤ c) (hc₁ : 0 < c₁)
    {α B γ : ℝ} {K k : ℕ} (hK : 2 ≤ K) (hα : 0 < α) (hB : 0 < B) (hγ0 : 0 < γ) (hγ1 : γ < 1)
    (hin : WindowInput α K B k) :
    ∀ᶠ n : ℕ in densityOne, (n : ℝ) ^ γ ≤ rFirst α K n := by
  have hsm : Monotone (fun n : ℕ => (n : ℝ) ^ γ) := fun a b hab =>
    Real.rpow_le_rpow (by positivity) (by exact_mod_cast hab) hγ0.le
  have hρ : ∀ᶠ X : ℕ in atTop, 0 < B * X / Real.log X ^ k := by
    filter_upwards [eventually_ge_atTop 2] with X hX
    have hX1 : (1 : ℝ) < X := by exact_mod_cast (by omega : 1 < X)
    have := Real.log_pos hX1
    have : (0 : ℝ) < X := by linarith
    positivity
  have hd := shparlinski_density BS hc hc₁ hα hK (fun X : ℕ => B * X / Real.log X ^ k)
    (fun n : ℕ => (n : ℝ) ^ γ) hsm hin hρ (exc_tendsto2 hB hγ0 hγ1 k)
  filter_upwards [hd] with n hn
  exact rFirst_ge hn

/-! ## Why the box ratio cannot move an exponent -/

/-- **Out of scope**: once C·y² ≥ M, every modulus from the boxes exceeds M. A level-ϑ input
(moduli up to x^ϑ) or an interval input (moduli up to D) then says nothing about any pair, so no
choice of C lets these inputs certify y beyond (M/C)^{1/2}. -/
theorem pairs_out_of_scope {n y M p q : ℕ} (hM : M ≤ C * y ^ 2) (hp : p ∈ pBox C n y)
    (hq : q ∈ qBox C y) : M < p * q :=
  lt_of_le_of_lt hM (pair_modulus_gt hp hq)

/-- **The size conditions cap y at (E(n)/C³)^{1/2}**: whatever C, the input theorems certify
only y ≤ n^{ϑ/2} from a level-ϑ input (E = n^ϑ), or y ≤ (D(n)/C³)^{1/2} from an interval input. -/
theorem sizeCond_sq_le {K : ℕ} {E : ℕ → ℝ} {Y : ℕ → ℕ} {n : ℕ} (hC : 1 ≤ C)
    (h : SizeCond C K E Y n) : (Y n : ℝ) ^ 2 ≤ E n / (C : ℝ) ^ 3 := by
  obtain ⟨-, -, hE, -⟩ := h
  have hC0 : (0 : ℝ) < (C : ℝ) ^ 3 := by positivity
  rw [le_div_iff₀ hC0]
  push_cast at hE
  linarith

/-! ## The availability cap: Λ_most and Λ_∀ are at most n^{1/2+o(1)}, by counting alone

For a fixed p, the integers r ∈ [n/4, n/2] with r ≡ n (mod p) number at most n/(2p) + 1, and
each r − 1 has at most log n/log y prime factors above y. So at most (n/(2y) + 1)·log n/log y
primes q can be good with p — whether or not r is prime. Once y ≥ n^{1/2+δ} that is less than
half the q-box, so most pairs are bad and y is not admissible for Λ_most. No arithmetic input
is used: this is the Chinese remainder theorem plus counting. -/

open Classical in
/-- At most (n/2)/p + 1 integers r with 2r ≤ n lie in one class mod p. -/
theorem card_class_le (n p a : ℕ) (hp : 1 ≤ p) :
    ((Finset.range (n + 1)).filter (fun r => r % p = a ∧ 2 * r ≤ n)).card ≤ (n / 2) / p + 1 := by
  set S := (Finset.range (n + 1)).filter (fun r => r % p = a ∧ 2 * r ≤ n)
  have hinj : Set.InjOn (fun r => r / p) (S : Set ℕ) := by
    intro r1 h1 r2 h2 h
    simp only [S, Finset.coe_filter, Set.mem_setOf_eq, Finset.mem_range] at h1 h2
    simp only at h
    have e1 := Nat.div_add_mod r1 p
    have e2 := Nat.div_add_mod r2 p
    rw [h1.2.1] at e1; rw [h2.2.1] at e2
    rw [h] at e1; omega
  have hsub : S.image (fun r => r / p) ⊆ Finset.range ((n / 2) / p + 1) := by
    intro x hx
    simp only [S, Finset.mem_image, Finset.mem_filter, Finset.mem_range] at hx ⊢
    obtain ⟨r, ⟨-, -, hr⟩, rfl⟩ := hx
    have : r ≤ n / 2 := by omega
    have := Nat.div_le_div_right (c := p) this
    omega
  calc S.card = (S.image (fun r => r / p)).card := (Finset.card_image_of_injOn hinj).symm
    _ ≤ _ := (Finset.card_le_card hsub).trans (by simp)

/-- A number m ≥ 1 has at most log m / log y prime factors above y (y ≥ 2). -/
theorem card_large_factors_le {m y : ℕ} (hm : 1 ≤ m) (hy : 2 ≤ y) (S : Finset ℕ)
    (hS : ∀ p ∈ S, p.Prime ∧ y < p ∧ p ∣ m) :
    (S.card : ℝ) * Real.log y ≤ Real.log m := by
  have hdvd : ∏ p ∈ S, p ∣ m :=
    Finset.prod_primes_dvd m (fun p hp => (hS p hp).1.prime) (fun p hp => (hS p hp).2.2)
  have hle : ∏ p ∈ S, p ≤ m := Nat.le_of_dvd (by omega) hdvd
  have hpow : y ^ S.card ≤ ∏ p ∈ S, p :=
    Finset.pow_card_le_prod S (fun p => p) y (fun p hp => (hS p hp).2.1.le)
  have h : ((y ^ S.card : ℕ) : ℝ) ≤ m := by exact_mod_cast hpow.trans hle
  have hy0 : (0 : ℝ) < y := by exact_mod_cast (by omega : 0 < y)
  have := Real.log_le_log (by positivity) h
  push_cast at this
  rwa [Real.log_pow] at this

open Classical in
/-- **For a fixed p, few q are good**: at most ((n/2)/p + 1)·log n / log y of them. -/
theorem card_good_q_le {n y p : ℕ} (hC : 1 ≤ C) (hy : 2 ≤ y) (hp : y < p) (hn : 8 ≤ n) :
    (((qBox C y).filter (fun q => GoodPair n p q)).card : ℝ) * Real.log y ≤
      (((n / 2) / p + 1 : ℕ) : ℝ) * Real.log n := by
  set W := (Finset.range (n + 1)).filter (fun r => r % p = n % p ∧ 2 * r ≤ n ∧ n ≤ 4 * r)
  have hW : W.card ≤ (n / 2) / p + 1 := by
    refine le_trans (Finset.card_le_card ?_) (card_class_le n p (n % p) (by omega))
    intro r hr
    simp only [W, Finset.mem_filter] at hr ⊢
    exact ⟨hr.1, hr.2.1, hr.2.2.1⟩
  have hsub : (qBox C y).filter (fun q => GoodPair n p q) ⊆
      W.biUnion (fun r => (qBox C y).filter (fun q => q ∣ r - 1)) := by
    intro q hq
    simp only [Finset.mem_filter] at hq
    obtain ⟨hqQ, r, hr, hrp, hrq, h4, h2⟩ := hq
    simp only [Finset.mem_biUnion, Finset.mem_filter, W, Finset.mem_range]
    refine ⟨r, ⟨by omega, hrp, h2, h4⟩, hqQ, ?_⟩
    exact (Nat.modEq_iff_dvd' hr.one_lt.le).mp hrq.symm
  have hlY : 0 < Real.log y := Real.log_pos (by exact_mod_cast (by omega : 1 < y))
  have hn1 : (1 : ℝ) ≤ n := by exact_mod_cast (by omega : 1 ≤ n)
  have hlog0 : 0 ≤ Real.log n := Real.log_nonneg hn1
  have hper : ∀ r ∈ W, (((qBox C y).filter (fun q => q ∣ r - 1)).card : ℝ) * Real.log y ≤
      Real.log n := by
    intro r hr
    simp only [W, Finset.mem_filter, Finset.mem_range] at hr
    have hr2 : 2 ≤ r := by omega
    have h := card_large_factors_le (m := r - 1) (by omega) hy
      ((qBox C y).filter (fun q => q ∣ r - 1)) (fun q hq => by
        simp only [qBox, Finset.mem_filter, Finset.mem_Ioc] at hq
        have : y ≤ C * y := Nat.le_mul_of_pos_left y (by omega)
        exact ⟨hq.1.2, by omega, hq.2⟩)
    refine h.trans (Real.log_le_log (by exact_mod_cast (by omega : 0 < r - 1)) ?_)
    exact_mod_cast (by omega : r - 1 ≤ n)
  calc (((qBox C y).filter (fun q => GoodPair n p q)).card : ℝ) * Real.log y
      ≤ ((W.biUnion (fun r => (qBox C y).filter (fun q => q ∣ r - 1))).card : ℝ) * Real.log y := by
        exact mul_le_mul_of_nonneg_right (by exact_mod_cast Finset.card_le_card hsub) hlY.le
    _ ≤ (∑ r ∈ W, ((qBox C y).filter (fun q => q ∣ r - 1)).card : ℕ) * Real.log y := by
        exact mul_le_mul_of_nonneg_right (by exact_mod_cast Finset.card_biUnion_le) hlY.le
    _ = ∑ r ∈ W, (((qBox C y).filter (fun q => q ∣ r - 1)).card : ℝ) * Real.log y := by
        push_cast; rw [Finset.sum_mul]
    _ ≤ ∑ _r ∈ W, Real.log n := Finset.sum_le_sum hper
    _ = W.card * Real.log n := by simp
    _ ≤ _ := mul_le_mul_of_nonneg_right (by exact_mod_cast hW) hlog0

open Classical in
/-- The q-box alone has at least y/(2 log y) primes when 32 ≤ C ≤ y. -/
theorem qbox_card {y : ℕ} (hC : 32 ≤ C) (hCy : C ≤ y) :
    (y : ℝ) / (2 * Real.log y) ≤ (qBox C y).card := by
  have hy32 : 32 ≤ y := by omega
  have hsubQ : (Finset.Ioc (C * y) (32 * (C * y))).filter Nat.Prime ⊆ qBox C y := by
    intro q hq
    simp only [qBox, Finset.mem_filter, Finset.mem_Ioc] at hq ⊢
    have : 32 * (C * y) ≤ C * (C * y) := Nat.mul_le_mul_right _ hC
    exact ⟨⟨hq.1.1, by omega⟩, hq.2⟩
  have hCy32 : 32 ≤ C * y := le_trans hC (Nat.le_mul_of_pos_right C (by omega))
  have h := primes_Ioc_32 hCy32
  have h3 : (((Finset.Ioc (C * y) (32 * (C * y))).filter Nat.Prime).card : ℝ) ≤ (qBox C y).card := by
    exact_mod_cast Finset.card_le_card hsubQ
  have hy1 : (1 : ℝ) < y := by exact_mod_cast (by omega : 1 < y)
  have hly : 0 < Real.log y := Real.log_pos hy1
  have hC1 : (1 : ℝ) ≤ C := by exact_mod_cast (by omega : 1 ≤ C)
  have hCyr : (C : ℝ) ≤ y := by exact_mod_cast hCy
  have hl2 : Real.log ((C * y : ℕ) : ℝ) ≤ 2 * Real.log y := by
    push_cast
    rw [Real.log_mul (by positivity) (by positivity)]
    have : Real.log C ≤ Real.log y := Real.log_le_log (by positivity) hCyr
    linarith
  have hl0 : 0 < Real.log ((C * y : ℕ) : ℝ) :=
    Real.log_pos (by exact_mod_cast (by omega : 1 < C * y))
  refine le_trans ?_ (h.trans h3)
  rw [div_le_div_iff₀ (by positivity) hl0]
  push_cast at hl2 ⊢
  have : (y : ℝ) ≤ C * y := by nlinarith
  have : (0 : ℝ) ≤ y := by positivity
  nlinarith

open Classical in
/-- **The availability cap**: for every δ > 0, Λ_most(C, A; n) ≤ n^{1/2+δ} for all large n
(C ≥ 32, A ≥ 1). No arithmetic input is assumed. -/
theorem lamMost_cap {δ : ℝ} (hδ : 0 < δ) {A : ℕ} (hA : 1 ≤ A) (hC : 32 ≤ C) :
    ∀ᶠ n : ℕ in atTop, (lamMost C A n : ℝ) ≤ (n : ℝ) ^ ((1 : ℝ) / 2 + δ) := by
  have hlogo : ∀ᶠ n : ℕ in atTop, Real.log n ≤ 1 / 8 * (n : ℝ) ^ (2 * δ) := by
    have h := (isLittleO_log_rpow_atTop (by linarith : 0 < 2 * δ)).bound (c := 1 / 8)
      (by norm_num)
    have h' := tendsto_natCast_atTop_atTop.eventually h
    filter_upwards [h', eventually_ge_atTop 1] with n hn hn1
    have hn1' : (1 : ℝ) ≤ n := by exact_mod_cast hn1
    rw [Real.norm_of_nonneg (Real.log_nonneg hn1'),
      Real.norm_of_nonneg (Real.rpow_nonneg (by positivity) _)] at hn
    exact hn
  have hlogbig : ∀ᶠ n : ℕ in atTop, (2 : ℝ) < Real.log n :=
    (Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop).eventually (eventually_gt_atTop _)
  have hlogo2 : ∀ᶠ n : ℕ in atTop, Real.log n ≤ 1 / 8 * (n : ℝ) ^ ((1 : ℝ) / 2) := by
    have h := (isLittleO_log_rpow_atTop (by norm_num : (0 : ℝ) < 1 / 2)).bound (c := 1 / 8)
      (by norm_num)
    have h' := tendsto_natCast_atTop_atTop.eventually h
    filter_upwards [h', eventually_ge_atTop 1] with n hn hn1
    have hn1' : (1 : ℝ) ≤ n := by exact_mod_cast hn1
    rw [Real.norm_of_nonneg (Real.log_nonneg hn1'),
      Real.norm_of_nonneg (Real.rpow_nonneg (by positivity) _)] at hn
    exact hn
  filter_upwards [hlogo, hlogo2, hlogbig, eventually_ge_atTop 8] with n hlo hlo2 hlb hn8
  by_contra hbig
  push Not at hbig
  set y := lamMost C A n
  have hn0 : (0 : ℝ) < n := by exact_mod_cast (by omega : 0 < n)
  have hy0 : 0 < y := by
    by_contra h0; push Not at h0
    have : y = 0 := by omega
    rw [this] at hbig; push_cast at hbig
    have := Real.rpow_pos_of_pos hn0 ((1 : ℝ) / 2 + δ); linarith
  -- y is attained
  set S := (Finset.range (n + 1)).filter (fun y => InRange C n y ∧ (pBox C n y).Nonempty ∧
    (qBox C y).Nonempty ∧ ((badPairs C n y).card : ℝ) * Real.log n ^ A ≤
      (pBox C n y).card * (qBox C y).card)
  have hyS : y = S.sup id := rfl
  have hne : S.Nonempty := by
    by_contra h
    rw [Finset.not_nonempty_iff_eq_empty] at h
    rw [h] at hyS; simp at hyS; omega
  obtain ⟨z, hz, hzeq⟩ := Finset.exists_mem_eq_sup S hne id
  have hyz : y = z := hzeq
  simp only [S, Finset.mem_filter, Finset.mem_range] at hz
  obtain ⟨-, ⟨hz4, hCz, hzn⟩, hPn, hQn, hbad⟩ := hz
  rw [← hyz] at hz4 hCz hzn hPn hQn hbad
  have hyn : (y : ℝ) ≤ n := by
    have : y ≤ 4 * C * y := Nat.le_mul_of_pos_left y (by omega)
    exact_mod_cast (by omega : y ≤ n)
  have hy1 : (1 : ℝ) < y := by exact_mod_cast (by omega : 1 < y)
  have hly : 0 < Real.log y := Real.log_pos hy1
  have hQ := qbox_card hC hCz
  -- G := ((n/2)/p + 1)·log n / log y ≤ #Q/2 for every p in the p-box
  have hgood : ∀ p ∈ pBox C n y,
      (((qBox C y).filter (fun q => GoodPair n p q)).card : ℝ) ≤ (qBox C y).card / 2 := by
    intro p hp
    have hyp : y < p := by
      simp only [pBox, Finset.mem_filter, Finset.mem_Ioc] at hp; exact hp.1.1
    have h := card_good_q_le (C := C) (by omega) (by omega) hyp hn8
    have hpy : (((n / 2) / p + 1 : ℕ) : ℝ) ≤ n / (2 * y) + 1 := by
      have h1 : ((n / 2) / p : ℕ) ≤ (n / 2) / y := Nat.div_le_div_left hyp.le (by omega)
      have h2 : (((n / 2) / y : ℕ) : ℝ) ≤ (n : ℝ) / (2 * y) := by
        rw [Nat.div_div_eq_div_mul]
        exact (Nat.cast_div_le).trans (by push_cast; rfl)
      push_cast
      have : ((n / 2 / p : ℕ) : ℝ) ≤ ((n / 2 / y : ℕ) : ℝ) := by exact_mod_cast h1
      linarith
    -- (n/(2y) + 1)·log n ≤ y/4
    have hyb : (n : ℝ) ^ ((1 : ℝ) / 2 + δ) < y := hbig
    have hkey : ((n : ℝ) / (2 * y) + 1) * Real.log n ≤ (y : ℝ) / 4 := by
      have hsq : (n : ℝ) ^ ((1 : ℝ) / 2 + δ) * (n : ℝ) ^ ((1 : ℝ) / 2 + δ) =
          (n : ℝ) * (n : ℝ) ^ (2 * δ) := by
        rw [← Real.rpow_add hn0, ← Real.rpow_one_add' hn0.le (by positivity)]; ring_nf
      have hy2 : (n : ℝ) * (n : ℝ) ^ (2 * δ) < (y : ℝ) * y := by
        rw [← hsq]
        have := Real.rpow_pos_of_pos hn0 ((1 : ℝ) / 2 + δ)
        nlinarith
      have hlogn : Real.log n ≤ 1 / 8 * (n : ℝ) ^ (2 * δ) := hlo
      have hl0 : 0 ≤ Real.log n := Real.log_nonneg (by linarith)
      -- n/(2y)·log n ≤ y/8 and log n ≤ y/8
      have h1 : (n : ℝ) / (2 * y) * Real.log n ≤ (y : ℝ) / 8 := by
        rw [div_mul_eq_mul_div, div_le_div_iff₀ (by positivity) (by norm_num)]
        have := mul_le_mul_of_nonneg_left hlogn (by positivity : (0 : ℝ) ≤ n)
        nlinarith
      have h2 : Real.log n ≤ (y : ℝ) / 8 := by
        have h12 : (n : ℝ) ^ ((1 : ℝ) / 2) ≤ (n : ℝ) ^ ((1 : ℝ) / 2 + δ) :=
          Real.rpow_le_rpow_of_exponent_le (by linarith) (by linarith)
        linarith
      nlinarith
    have hQ0 : (0 : ℝ) < (qBox C y).card := lt_of_lt_of_le (by positivity) hQ
    rw [← mul_le_mul_iff_of_pos_right hly]
    calc (((qBox C y).filter (fun q => GoodPair n p q)).card : ℝ) * Real.log y
        ≤ (((n / 2) / p + 1 : ℕ) : ℝ) * Real.log n := h
      _ ≤ ((n : ℝ) / (2 * y) + 1) * Real.log n := by
          gcongr
      _ ≤ (y : ℝ) / 4 := hkey
      _ = (y : ℝ) / (2 * Real.log y) / 2 * Real.log y := by field_simp; ring
      _ ≤ (qBox C y).card / 2 * Real.log y := by gcongr
  -- so at least half the pairs are bad
  have hbadge : ((pBox C n y).card : ℝ) * (qBox C y).card / 2 ≤ (badPairs C n y).card := by
    have hsplit : ∀ p ∈ pBox C n y, ((qBox C y).card : ℝ) / 2 ≤
        ((qBox C y).filter (fun q => ¬ GoodPair n p q)).card := by
      intro p hp
      have h := Finset.card_filter_add_card_filter_not (s := qBox C y) (fun q => GoodPair n p q)
      have h' : ((((qBox C y).filter (fun q => GoodPair n p q)).card : ℕ) : ℝ) +
          (((qBox C y).filter (fun q => ¬ GoodPair n p q)).card : ℝ) = (qBox C y).card := by
        exact_mod_cast h
      linarith [hgood p hp]
    have heq : ((badPairs C n y).card : ℝ) = ∑ p ∈ pBox C n y,
        (((qBox C y).filter (fun q => ¬ GoodPair n p q)).card : ℝ) := by
      have : (badPairs C n y).card = ∑ p ∈ pBox C n y,
          ((qBox C y).filter (fun q => ¬ GoodPair n p q)).card := by
        unfold badPairs
        rw [Finset.card_filter, Finset.sum_product]
        refine Finset.sum_congr rfl fun p _ => ?_
        rw [Finset.card_filter]
      exact_mod_cast this
    rw [heq]
    calc ((pBox C n y).card : ℝ) * (qBox C y).card / 2
        = ∑ _p ∈ pBox C n y, ((qBox C y).card : ℝ) / 2 := by
          rw [Finset.sum_const, nsmul_eq_mul]; ring
      _ ≤ _ := Finset.sum_le_sum hsplit
  have hPQ : (0 : ℝ) < (pBox C n y).card * (qBox C y).card := by
    have := hPn.card_pos; have := hQn.card_pos; positivity
  have hlA : (2 : ℝ) < Real.log n ^ A := by
    calc (2 : ℝ) < Real.log n := hlb
      _ = Real.log n ^ 1 := (pow_one _).symm
      _ ≤ Real.log n ^ A := pow_le_pow_right₀ (by linarith) hA
  nlinarith

/-- **The cap passes down the chain**: Λ_∀(C; n) ≤ n^{1/2+δ} for all large n. -/
theorem lamAll_cap {δ : ℝ} (hδ : 0 < δ) (hC : 32 ≤ C) :
    ∀ᶠ n : ℕ in atTop, (lamAll C n : ℝ) ≤ (n : ℝ) ^ ((1 : ℝ) / 2 + δ) := by
  filter_upwards [lamMost_cap hδ (le_refl 1) hC] with n hn
  exact le_trans (by exact_mod_cast lamAll_le_lamMost 1 n : (lamAll C n : ℝ) ≤ lamMost C 1 n) hn

/-! ## The least-prime (Chowla) variant

BBKN's Chowla route does not put r in the window [n/4, n/2]: it takes the least prime of a class
mod p·q·t, which lies just above p·q. The matching pair notion asks for a prime r with
p·q ≤ r ≤ n/2 (and r ∤ n, for coherence). Its value is ≈ min(n·y, y³), the same exponent 3/2 at
y ≈ n^{1/2}, and its availability cap is immediate: p·q ≤ r ≤ n/2 forces C·y² < n/2. -/

/-- (p, q) is *least-prime good* for n: a prime r with r ≡ n (mod p), r ≡ 1 (mod q),
p·q ≤ r, 2r ≤ n and r ∤ n. -/
def GoodPairLP (n p q : ℕ) : Prop :=
  ∃ r : ℕ, r.Prime ∧ r ≡ n [MOD p] ∧ r ≡ 1 [MOD q] ∧ p * q ≤ r ∧ 2 * r ≤ n ∧ ¬ r ∣ n

open Classical in
/-- **Λ_LP,∀(C; n)**: the largest y in range with nonempty boxes all of whose pairs are
least-prime good. -/
noncomputable def lamLP (C n : ℕ) : ℕ :=
  ((Finset.range (n + 1)).filter (fun y => InRange C n y ∧ (pBox C n y).Nonempty ∧
    (qBox C y).Nonempty ∧ ∀ p ∈ pBox C n y, ∀ q ∈ qBox C y, GoodPairLP n p q)).sup id

/-- A least-prime good pair in the boxes is a decomposition with p ≥ y, q ≥ C·y, r ≥ C·y². -/
theorem decomp_of_goodLP {n y p q : ℕ} (hy : InRange C n y) (hp : p ∈ pBox C n y)
    (hq : q ∈ qBox C y) (hg : GoodPairLP n p q) :
    DecompG 2 y (C * y) (C * y ^ 2) n := by
  classical
  simp only [pBox, qBox, Finset.mem_filter, Finset.mem_Ioc] at hp hq
  obtain ⟨⟨hyp, hpC⟩, hpp, hpn⟩ := hp
  obtain ⟨⟨hq1, hq2⟩, hqp⟩ := hq
  obtain ⟨r, hr, hrp, hrq, hpqr, hr2, hrn⟩ := hg
  obtain ⟨hy4, hCy, hyn⟩ := hy
  have e : 4 * C * y = 4 * (C * y) := by ring
  have hqodd : q % 2 = 1 := by
    rcases hqp.eq_two_or_odd with h | h
    · omega
    · exact h
  have hrn' : r ≤ n := by omega
  have hpdvd : p ∣ n - r := (Nat.modEq_iff_dvd' hrn').mp hrp
  have hqdvd : q ∣ r - 1 := (Nat.modEq_iff_dvd' hr.one_lt.le).mp hrq.symm
  obtain ⟨F, hF⟩ := hpdvd
  have hnr : n = F * p + r := by
    have : n - r + r = n := Nat.sub_add_cancel hrn'
    rw [hF] at this; linarith [this]
  have h4p : 4 * p ≤ n := by omega
  have hF2 : 2 ≤ F := by
    by_contra h
    push Not at h
    have : F * p ≤ p := by nlinarith
    omega
  have hq0 : 1 ≤ q := hqp.one_lt.le
  have hpr : p < r := by
    have : p * 2 ≤ p * q := Nat.mul_le_mul_left p hqp.two_le
    omega
  have hcyq : C * y ≤ q := by omega
  have hyq : y * (C * y) ≤ p * q := Nat.mul_le_mul hyp.le hcyq
  refine ⟨F, p, q, r, hF2, hpp, hqp, hr, hqodd, hqdvd, ?_, ?_, hnr, ?_, ?_, ?_, ?_⟩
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
  · exact_mod_cast hyp.le
  · exact_mod_cast hcyq
  · have : C * y ^ 2 ≤ r := by
      calc C * y ^ 2 = y * (C * y) := by ring
        _ ≤ p * q := hyq
        _ ≤ r := hpqr
    exact_mod_cast this

/-- **μ\*_dec(n) ≥ min(n·Λ_LP/8, Λ_LP³)** (C ≥ 2). -/
theorem muStarDec_ge_lamLP (hC : 2 ≤ C) (n : ℕ) :
    min ((n : ℝ) * lamLP C n / 8) ((lamLP C n : ℝ) ^ 3) ≤ muStarDec n := by
  classical
  rcases Nat.eq_zero_or_pos (lamLP C n) with h0 | hpos
  · rw [h0]; simp
  · unfold lamLP at hpos ⊢
    set S := (Finset.range (n + 1)).filter (fun y => InRange C n y ∧ (pBox C n y).Nonempty ∧
      (qBox C y).Nonempty ∧ ∀ p ∈ pBox C n y, ∀ q ∈ qBox C y, GoodPairLP n p q)
    have hne : S.Nonempty := by
      by_contra h
      rw [Finset.not_nonempty_iff_eq_empty] at h
      rw [h] at hpos; simp at hpos
    obtain ⟨y, hy, hyeq⟩ := Finset.exists_mem_eq_sup S hne id
    rw [hyeq]
    simp only [S, Finset.mem_filter] at hy
    obtain ⟨-, hr, ⟨p, hp⟩, ⟨q, hq⟩, hall⟩ := hy
    have hD := decomp_of_goodLP hr hp hq (hall p hp q hq)
    have h1 := gbound_le_muStarDec_gen (by norm_num) (by positivity) (by positivity)
      (by positivity) hD
    refine le_trans ?_ h1
    obtain ⟨hy4, hCy, hyn⟩ := hr
    simp only [id]
    have hC1 : (1 : ℝ) ≤ C := by exact_mod_cast (by omega : 1 ≤ C)
    have hy0 : (0 : ℝ) ≤ y := by positivity
    have hn0 : (0 : ℝ) ≤ n := by positivity
    have hyn' : (8 : ℝ) * y ≤ n := by
      have : 8 * y ≤ 4 * C * y := Nat.mul_le_mul_right y (by omega)
      exact_mod_cast (le_trans this hyn)
    unfold gbound
    refine le_min (le_min ?_ ?_) (le_min ?_ ?_)
    · exact (min_le_left _ _).trans (le_of_eq (by ring))
    · refine (min_le_right _ _).trans ?_
      have hy3 : (0 : ℝ) ≤ (y : ℝ) ^ 3 := by positivity
      have hC2 : (1 : ℝ) ≤ (C : ℝ) ^ 2 := one_le_pow₀ hC1
      calc (y : ℝ) ^ 3 ≤ (C : ℝ) ^ 2 * (y : ℝ) ^ 3 := by nlinarith
        _ = ((C : ℝ) * y) * ((C : ℝ) * (y : ℝ) ^ 2) := by ring
    · refine (min_le_right _ _).trans ?_
      have h1 : (y : ℝ) ^ 2 ≤ (C : ℝ) * (y : ℝ) ^ 2 := by
        have := mul_le_mul_of_nonneg_right hC1 (sq_nonneg (y : ℝ)); linarith
      have h2 : (y : ℝ) ^ 3 ≤ (y : ℝ) ^ 4 / 4 := by
        have hy4' : (4 : ℝ) ≤ y := by exact_mod_cast hy4
        nlinarith [sq_nonneg (y : ℝ), pow_pos (show (0 : ℝ) < y by linarith) 3]
      have h3 : (y : ℝ) ^ 4 / 4 ≤ (C * y ^ 2) * (C * y ^ 2) / 4 := by
        have : (y : ℝ) ^ 4 = y ^ 2 * y ^ 2 := by ring
        rw [this]; gcongr
      linarith
    · refine (min_le_left _ _).trans ?_
      have h1 : (y : ℝ) ≤ C * y ^ 2 := by
        have hy1 : (1 : ℝ) ≤ y := by exact_mod_cast (by omega : 1 ≤ y)
        nlinarith
      calc (n : ℝ) * y / 8 ≤ n / 2 * y := by nlinarith
        _ ≤ (n : ℝ) / 2 * (C * y ^ 2) := by gcongr

/-- **The least-prime availability cap, trivially**: Λ_LP(C; n)² < n/2 (C ≥ 1), since a good pair
has C·y² < p·q ≤ r ≤ n/2. -/
theorem lamLP_sq_lt (hC : 1 ≤ C) (n : ℕ) : C * lamLP C n ^ 2 ≤ n / 2 := by
  classical
  rcases Nat.eq_zero_or_pos (lamLP C n) with h0 | hpos
  · rw [h0]; simp
  · unfold lamLP at hpos ⊢
    set S := (Finset.range (n + 1)).filter (fun y => InRange C n y ∧ (pBox C n y).Nonempty ∧
      (qBox C y).Nonempty ∧ ∀ p ∈ pBox C n y, ∀ q ∈ qBox C y, GoodPairLP n p q)
    have hne : S.Nonempty := by
      by_contra h
      rw [Finset.not_nonempty_iff_eq_empty] at h
      rw [h] at hpos; simp at hpos
    obtain ⟨y, hy, hyeq⟩ := Finset.exists_mem_eq_sup S hne id
    rw [hyeq]
    simp only [S, Finset.mem_filter] at hy
    obtain ⟨-, -, ⟨p, hp⟩, ⟨q, hq⟩, hall⟩ := hy
    obtain ⟨r, -, -, -, hpqr, hr2, -⟩ := hall p hp q hq
    have := pair_modulus_gt hp hq
    simp only [id]
    omega

set_option maxHeartbeats 1600000 in
/-- **Chowla-type input ⇒ a pair is least-prime good** (BBKN §5.4's trick with t = 7): the
classes a + pq·j mod 7pq, j ∈ {6, 5, 4}, give primes r ≥ 4pq; two of the classes are coprime to 7,
and two distinct primes ≥ 4pq cannot both divide n < (4pq)². -/
theorem lp_good_of_linnik {L C0 : ℝ} (hL : 1 ≤ L) (hin : LinnikInput L C0) {n p q : ℕ}
    (hp : p.Prime) (hq : q.Prime) (h7p : 7 < p) (hpq : p < q) (hpn : ¬ p ∣ n)
    (hsq : n < (4 * (p * q)) ^ 2) (hCM : C0 * ((7 * (p * q) : ℕ) : ℝ) ^ L ≤ (n : ℝ) / 2) :
    GoodPairLP n p q := by
  set t := 7 with htdef
  have ht : t.Prime := by norm_num [htdef]
  have htp : t < p := h7p
  have hcop : Nat.Coprime p q := (Nat.coprime_primes hp hq).mpr hpq.ne
  obtain ⟨a0, ha1, ha2⟩ := Nat.chineseRemainder hcop n 1
  set m := p * q
  have hm0 : 0 < m := Nat.mul_pos hp.pos hq.pos
  set a := a0 % m
  have ham : a < m := Nat.mod_lt _ hm0
  have hap' : a ≡ n [MOD p] :=
    ((Nat.mod_modEq a0 m).trans (Nat.ModEq.refl a0)).of_mul_right q |>.trans ha1
  have haq' : a ≡ 1 [MOD q] := ((Nat.mod_modEq a0 m)).of_mul_left p |>.trans ha2
  have hcls : ∀ j, j < t → a + m * j < m * t ∧ (a + m * j) ≡ n [MOD p] ∧
      (a + m * j) ≡ 1 [MOD q] := by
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
  have hprime : ∀ j, j < t → ¬ t ∣ (a + m * j) →
      ∃ r, r.Prime ∧ r % (m * t) = a + m * j ∧ (r : ℝ) ≤ C0 * ((m * t : ℕ) : ℝ) ^ L := by
    intro j hj hgood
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
  obtain ⟨j1, j2, hj1, hj2, hj12, hj2lo, hg1, hg2⟩ : ∃ j1 j2, j1 < t ∧ j2 < t ∧ j2 < j1 ∧
      4 ≤ j2 ∧ ¬ t ∣ (a + m * j1) ∧ ¬ t ∣ (a + m * j2) := by
    by_cases h1 : t ∣ (a + m * 6)
    · refine ⟨5, 4, by omega, by omega, by omega, le_rfl, ?_, ?_⟩
      · exact fun h => hbad 6 5 (by omega) (by omega) (by omega) h1 h
      · exact fun h => hbad 6 4 (by omega) (by omega) (by omega) h1 h
    · by_cases h2 : t ∣ (a + m * 5)
      · refine ⟨6, 4, by omega, by omega, by omega, le_rfl, h1, ?_⟩
        exact fun h => hbad 5 4 (by omega) (by omega) (by omega) h2 h
      · exact ⟨6, 5, by omega, by omega, by omega, by omega, h1, h2⟩
  obtain ⟨r1, hr1, hr1m, hr1le⟩ := hprime j1 hj1 hg1
  obtain ⟨r2, hr2, hr2m, hr2le⟩ := hprime j2 hj2 hg2
  have hlow : ∀ r j, r % (m * t) = a + m * j → 4 ≤ j → 4 * m ≤ r := by
    intro r j hr hj
    have h1 : a + m * j ≤ r := hr ▸ Nat.mod_le r (m * t)
    have : m * 4 ≤ m * j := Nat.mul_le_mul_left m hj
    omega
  have hr1lo := hlow r1 j1 hr1m (by omega)
  have hr2lo := hlow r2 j2 hr2m hj2lo
  have hne : r1 ≠ r2 := by
    intro h
    have : a + m * j1 = a + m * j2 := by rw [← hr1m, ← hr2m, h]
    have : m * j1 = m * j2 := by omega
    have := Nat.eq_of_mul_eq_mul_left hm0 this
    omega
  have hmod : ∀ r j, r % (m * t) = a + m * j → r % m = a % m := by
    intro r j hr
    rw [← Nat.mod_mod_of_dvd r (Dvd.intro t rfl), hr, Nat.add_mul_mod_self_left]
  obtain ⟨r, hr, hrlo, hrle, hrn, hrm⟩ : ∃ r, r.Prime ∧ 4 * m ≤ r ∧
      (r : ℝ) ≤ C0 * ((m * t : ℕ) : ℝ) ^ L ∧ ¬ r ∣ n ∧ r % m = a % m := by
    by_cases h1 : r1 ∣ n
    · by_cases h2 : r2 ∣ n
      · exfalso
        have hcop12 : Nat.Coprime r1 r2 := (Nat.coprime_primes hr1 hr2).mpr hne
        have hn0 : 0 < n := by
          rcases Nat.eq_zero_or_pos n with h | h
          · exfalso; rw [h] at hCM
            have : (r1 : ℝ) ≤ 0 := by
              have e : ((m * t : ℕ) : ℝ) = ((7 * (p * q) : ℕ) : ℝ) := by
                simp only [m, htdef]; push_cast; ring
              rw [e] at hr1le; simp only [CharP.cast_eq_zero, zero_div] at hCM; linarith
            have := hr1.two_le; have : (2 : ℝ) ≤ r1 := by exact_mod_cast this
            linarith
          · exact h
        have := Nat.le_of_dvd hn0 (hcop12.mul_dvd_of_dvd_of_dvd h1 h2)
        have : (4 * m) * (4 * m) ≤ r1 * r2 := Nat.mul_le_mul hr1lo hr2lo
        nlinarith
      · exact ⟨r2, hr2, hr2lo, hr2le, h2, hmod r2 j2 hr2m⟩
    · exact ⟨r1, hr1, hr1lo, hr1le, h1, hmod r1 j1 hr1m⟩
  have hrmod' : r ≡ a [MOD m] := hrm
  have hrp : r ≡ n [MOD p] := (hrmod'.of_mul_right q).trans hap'
  have hrq : r ≡ 1 [MOD q] := (hrmod'.of_mul_left p).trans haq'
  have hmt : ((m * t : ℕ) : ℝ) = ((7 * (p * q) : ℕ) : ℝ) := by
    simp only [m, htdef]; push_cast; ring
  have hr2n : 2 * r ≤ n := by
    have : (r : ℝ) ≤ (n : ℝ) / 2 := by rw [hmt] at hrle; linarith
    have : (2 * r : ℝ) ≤ n := by linarith
    exact_mod_cast this
  exact ⟨r, hr, hrp, hrq, by omega, hr2n, hrn⟩

/-- The size conditions for the least-prime pair quantity. -/
def SizeCondLP (C K : ℕ) (L C0 : ℝ) (Y : ℕ → ℕ) (n : ℕ) : Prop :=
  C ≤ Y n ∧ 8 ≤ Y n ∧ n < Y n ^ K ∧ (K : ℝ) ≤ Y n / (2 * Real.log (Y n)) ∧ 4 * C * Y n ≤ n ∧
    n < 16 * (C * Y n ^ 2) ^ 2 ∧ C0 * ((7 * (C ^ 3 * Y n ^ 2) : ℕ) : ℝ) ^ L ≤ (n : ℝ) / 2

open Classical in
/-- **A Chowla-type input bounds Λ_LP**: Y(n) ≤ Λ_LP(C; n) for all large n under the size
conditions, for any box ratio C ≥ 32. -/
theorem lamLP_of_linnik {L C0 : ℝ} (hL : 1 ≤ L) (hin : LinnikInput L C0) (hC : 32 ≤ C)
    (Y : ℕ → ℕ) (K : ℕ) (hY : ∀ᶠ n : ℕ in atTop, SizeCondLP C K L C0 Y n) :
    ∀ᶠ n : ℕ in atTop, Y n ≤ lamLP C n := by
  have hC0 : 0 ≤ C0 := by
    obtain ⟨r, hr, -, hrle⟩ := hin 1 0 le_rfl (by simp)
    have : (2 : ℝ) ≤ r := by exact_mod_cast hr.two_le
    simp at hrle; linarith
  filter_upwards [hY] with n ⟨hCy, hy8, hyK, hKy, hyn, hsq, hCM⟩
  set y := Y n
  have hyy : y ≤ 4 * C * y := Nat.le_mul_of_pos_left y (by omega)
  have hn1 : 1 ≤ n := by omega
  have hy1 : (1 : ℝ) < y := by exact_mod_cast (by omega : 1 < y)
  obtain ⟨hP, hQ⟩ := box_cards hC hn1 hCy hyK hKy
  have hly : 0 < Real.log y := Real.log_pos hy1
  have hP0 : 0 < (pBox C n y).card := by
    have : (0 : ℝ) < (pBox C n y).card := lt_of_lt_of_le (by positivity) hP
    exact_mod_cast this
  have hQ0 : 0 < (qBox C y).card := by
    have : (0 : ℝ) < (qBox C y).card := lt_of_lt_of_le (by positivity) hQ
    exact_mod_cast this
  have hall : ∀ p ∈ pBox C n y, ∀ q ∈ qBox C y, GoodPairLP n p q := by
    intro p hp q hq
    have hle := pair_modulus_le hp hq
    have hgt := pair_modulus_gt hp hq
    simp only [pBox, qBox, Finset.mem_filter, Finset.mem_Ioc] at hp hq
    refine lp_good_of_linnik hL hin hp.2.1 hq.2 (by omega) (by omega) hp.2.2 ?_ ?_
    · have : 4 * (C * y ^ 2) ≤ 4 * (p * q) := by omega
      have := Nat.pow_le_pow_left this 2
      have : 16 * (C * y ^ 2) ^ 2 = (4 * (C * y ^ 2)) ^ 2 := by ring
      omega
    · have hmono : ((7 * (p * q) : ℕ) : ℝ) ^ L ≤ ((7 * (C ^ 3 * y ^ 2) : ℕ) : ℝ) ^ L :=
        Real.rpow_le_rpow (by positivity) (by exact_mod_cast (by omega : 7 * (p * q) ≤ 7 * (C ^ 3 * y ^ 2)))
          (by linarith)
      exact (mul_le_mul_of_nonneg_left hmono hC0).trans hCM
  unfold lamLP
  apply Finset.le_sup (f := id)
  simp only [Finset.mem_filter, Finset.mem_range]
  exact ⟨by omega, ⟨by omega, hCy, hyn⟩, Finset.card_pos.mp hP0, Finset.card_pos.mp hQ0, hall⟩

/-- **Chowla (BBKN's form) ⇒ Λ_LP(C; n) ≥ ⌊n^β⌋ for all large n, every β < 1/2**: the
least-prime pair quantity reaches the availability cap, up to n^{o(1)}. -/
theorem lamLP_chowla (hin : ∀ ε : ℝ, 0 < ε → ∃ C0 : ℝ, LinnikInput (1 + ε) C0) (hC : 32 ≤ C)
    {β : ℝ} (hβ0 : 0 < β) (hβ : β < 1 / 2) :
    ∀ᶠ n : ℕ in atTop, ⌊(n : ℝ) ^ β⌋₊ ≤ lamLP C n := by
  set b := max β (3 / 8)
  have hb1 : b < 1 / 2 := max_lt hβ (by norm_num)
  have hb4 : 1 / 4 < b := lt_of_lt_of_le (by norm_num) (le_max_right _ _)
  have hbβ : β ≤ b := le_max_left _ _
  set ε := (1 / (2 * b) - 1) / 2
  have hε : 0 < ε := by
    have : 1 < 1 / (2 * b) := by rw [lt_div_iff₀ (by linarith)]; linarith
    simp only [ε]; linarith
  set L := 1 + ε
  have hbL : 2 * b * L < 1 := by
    have h2b : 0 < 2 * b := by linarith
    have : 2 * b * (1 / (2 * b)) = 1 := by field_simp
    simp only [L, ε]
    nlinarith
  obtain ⟨C0, hC0in⟩ := hin ε hε
  have hC0 : 0 ≤ C0 := by
    obtain ⟨r, hr, -, hrle⟩ := hC0in 1 0 le_rfl (by simp)
    have : (2 : ℝ) ≤ r := by exact_mod_cast hr.two_le
    simp at hrle; linarith
  obtain ⟨K, hSz⟩ := pair_sizes (C := C) (ϑ := 1) (β := b) (by omega) (by linarith) (by linarith)
    (by linarith)
  set Y : ℕ → ℕ := fun n => ⌊(n : ℝ) ^ b⌋₊
  have hCpos : (0 : ℝ) < C := by exact_mod_cast (by omega : 0 < C)
  have hC3 : (0 : ℝ) < 7 * (C : ℝ) ^ 3 := by positivity
  have hY : ∀ᶠ n : ℕ in atTop, SizeCondLP C K L C0 Y n := by
    filter_upwards [hSz, ev_pow_le (show (1 : ℝ) < 4 * b by linarith) 1,
      ev_pow_le hbL (2 * (C0 * (7 * (C : ℝ) ^ 3) ^ L + 1)), ev_rpow_ge (show 0 < b by linarith) 2,
      eventually_ge_atTop 2] with n hs h4 hCM h2 hn2
    obtain ⟨hCy, hyK, -, hyn, hKy, -⟩ := hs
    have hn0 : (0 : ℝ) < n := by exact_mod_cast (by omega : 0 < n)
    have hx0 : 0 ≤ (n : ℝ) ^ b := (Real.rpow_pos_of_pos hn0 b).le
    have hYle : (Y n : ℝ) ≤ (n : ℝ) ^ b := Nat.floor_le hx0
    have hYge : (n : ℝ) ^ b / 2 ≤ Y n := floor_ge_half h2
    refine ⟨hCy, by omega, hyK, hKy, hyn, ?_, ?_⟩
    · -- n < 16 (C Y²)²
      have hCr : (1 : ℝ) ≤ C := by exact_mod_cast (by omega : 1 ≤ C)
      have hY4 : ((n : ℝ) ^ b / 2) ^ 4 ≤ (Y n : ℝ) ^ 4 := pow_le_pow_left₀ (by positivity) hYge 4
      have he : ((n : ℝ) ^ b) ^ 4 = (n : ℝ) ^ (4 * b) := by
        rw [← Real.rpow_natCast, ← Real.rpow_mul hn0.le]; ring_nf
      have h1 : (n : ℝ) ^ (1 : ℝ) = n := Real.rpow_one _
      rw [h1, one_mul] at h4
      have hlt : (n : ℝ) < (n : ℝ) ^ (4 * b) := by
        have := Real.rpow_lt_rpow_of_exponent_lt (show (1 : ℝ) < n by exact_mod_cast (by omega : 1 < n))
          (show (1 : ℝ) < 4 * b by linarith)
        rwa [Real.rpow_one] at this
      have : (n : ℝ) < 16 * ((C : ℝ) * (Y n : ℝ) ^ 2) ^ 2 := by
        have e2 : 16 * ((C : ℝ) * (Y n : ℝ) ^ 2) ^ 2 = 16 * (C : ℝ) ^ 2 * (Y n : ℝ) ^ 4 := by ring
        rw [e2]
        have : ((n : ℝ) ^ b / 2) ^ 4 = ((n : ℝ) ^ b) ^ 4 / 16 := by ring
        have hC2 : (1 : ℝ) ≤ (C : ℝ) ^ 2 := one_le_pow₀ hCr
        nlinarith [pow_nonneg (show (0 : ℝ) ≤ (Y n : ℝ) by positivity) 4]
      exact_mod_cast this
    · -- C0·(7C³Y²)^L ≤ n/2
      have hY2 : (Y n : ℝ) ^ 2 ≤ (n : ℝ) ^ (2 * b) := by
        rw [show (2 : ℝ) * b = b * (2 : ℕ) by push_cast; ring, Real.rpow_mul_natCast hn0.le]
        exact pow_le_pow_left₀ (by positivity) hYle 2
      have hbase : ((7 * (C ^ 3 * Y n ^ 2) : ℕ) : ℝ) ≤ 7 * (C : ℝ) ^ 3 * (n : ℝ) ^ (2 * b) := by
        push_cast
        have : (0 : ℝ) ≤ 7 * (C : ℝ) ^ 3 := by positivity
        nlinarith
      have hmono : ((7 * (C ^ 3 * Y n ^ 2) : ℕ) : ℝ) ^ L ≤ (7 * (C : ℝ) ^ 3 * (n : ℝ) ^ (2 * b)) ^ L :=
        Real.rpow_le_rpow (by positivity) hbase (by linarith)
      have hsplit : (7 * (C : ℝ) ^ 3 * (n : ℝ) ^ (2 * b)) ^ L =
          (7 * (C : ℝ) ^ 3) ^ L * (n : ℝ) ^ (2 * b * L) := by
        rw [Real.mul_rpow hC3.le (by positivity), ← Real.rpow_mul hn0.le]
      have h1 : (n : ℝ) ^ (1 : ℝ) = n := Real.rpow_one _
      rw [h1] at hCM
      have hD : 0 ≤ (7 * (C : ℝ) ^ 3) ^ L := by positivity
      have hnp : 0 ≤ (n : ℝ) ^ (2 * b * L) := by positivity
      calc C0 * ((7 * (C ^ 3 * Y n ^ 2) : ℕ) : ℝ) ^ L
          ≤ C0 * ((7 * (C : ℝ) ^ 3) ^ L * (n : ℝ) ^ (2 * b * L)) := by
            rw [← hsplit]; exact mul_le_mul_of_nonneg_left hmono hC0
        _ ≤ (n : ℝ) / 2 := by nlinarith
  filter_upwards [lamLP_of_linnik (by linarith) hC0in hC Y K hY, eventually_ge_atTop 1] with n hn hn1
  refine le_trans (Nat.floor_le_floor ?_) hn
  exact Real.rpow_le_rpow_of_exponent_le (by exact_mod_cast hn1) hbβ

/-! ## The interval-input rows for Λ_∀: ERH and the Montgomery-type input -/

theorem sizeCond_mono {K : ℕ} {E E' : ℕ → ℝ} {Y : ℕ → ℕ} {n : ℕ} (h : SizeCond C K E Y n)
    (hE : E n ≤ E' n) : SizeCond C K E' Y n := by
  obtain ⟨h1, h2, h3, h4, h5, h6⟩ := h
  exact ⟨h1, h2, h3.trans hE, h4, h5, h6⟩

/-- An interval input whose range eventually contains x^ϑ gives Λ_∀ ≥ ⌊n^β⌋ for β < ϑ/2. -/
theorem lamAll_pow {D : ℕ → ℝ} (hin : IntervalAPInput D) (hC : 32 ≤ C) {ϑ β : ℝ}
    (hD : ∀ᶠ x : ℕ in atTop, (x : ℝ) ^ ϑ ≤ D x) (hβ0 : 0 < β) (hβl : β < ϑ / 2) (hβ1 : β < 1) :
    ∀ᶠ n : ℕ in atTop, ⌊(n : ℝ) ^ β⌋₊ ≤ lamAll C n := by
  obtain ⟨K, hY⟩ := pair_sizes (C := C) (by omega) hβ0 hβl hβ1
  refine lamAll_of_interval hC hin (fun n => ⌊(n : ℝ) ^ β⌋₊) K ?_
  filter_upwards [hY, hD] with n h hd
  exact sizeCond_mono h hd

/-- **ERH (BBKN's Lemma 5.1 range D(x) ≥ x^{1/2−η}) ⇒ Λ_∀ ≥ ⌊n^β⌋ eventually, every β < 1/4.** -/
theorem lamAll_erh {D : ℕ → ℝ} (hin : IntervalAPInput D) (hC : 32 ≤ C)
    (hD : ∀ η : ℝ, 0 < η → ∀ᶠ x : ℕ in atTop, (x : ℝ) ^ (1 / 2 - η) ≤ D x)
    {β : ℝ} (hβ0 : 0 < β) (hβ : β < 1 / 4) :
    ∀ᶠ n : ℕ in atTop, ⌊(n : ℝ) ^ β⌋₊ ≤ lamAll C n :=
  lamAll_pow hin hC (hD (1 / 4 - β) (by linarith)) hβ0 (by linarith) (by linarith)

/-- **The Montgomery-type input**: for every ε > 0 and all large x, every coprime class mod m with
m ≤ x^{1−ε} contains a prime r with x/4 ≤ r ≤ x/2. This is what Montgomery's conjecture on primes
in progressions, |ψ(x; m, a) − x/φ(m)| ≪ x^{1/2+o(1)}m^{−1/2} for m ≤ x, gives by the usual
deduction (not formalised here). -/
def HypMontgomeryAP : Prop :=
  ∀ ε : ℝ, 0 < ε → IntervalAPInput (fun x : ℕ => (x : ℝ) ^ (1 - ε))

/-- **The Montgomery-type input ⇒ Λ_∀ ≥ ⌊n^β⌋ eventually, every β < 1/2**: "all pairs, r in
the window" reaches the availability cap (`lamAll_cap`), up to n^{o(1)}. -/
theorem lamAll_montgomery (H : HypMontgomeryAP) (hC : 32 ≤ C) {β : ℝ} (hβ0 : 0 < β)
    (hβ : β < 1 / 2) : ∀ᶠ n : ℕ in atTop, ⌊(n : ℝ) ^ β⌋₊ ≤ lamAll C n := by
  have hin := H (1 / 2 - β) (by linarith)
  refine lamAll_pow hin hC (ϑ := 1 - (1 / 2 - β)) (Eventually.of_forall fun _ => le_rfl) hβ0
    (by linarith) (by linarith)

/-! ## rFirst for all large n: the quantifier gap on one object

The all-large decompositions of `NTLevel` also bound rFirst, at small α: so on the same object,
"all large n" is known (from Bombieri–Vinogradov) at exponent 1/4 and "almost all n" (from
Balog–Sárközy and Baker–Harman–Li) at every exponent below 1. -/

/-- A decomposition with p, q ≥ y and r ≥ n/4 bounds rFirst when (n/K)^α ≤ y, K ≥ 4. -/
theorem rFirst_ge_of_decompG {α : ℝ} {K n y : ℕ} (hK : 4 ≤ K) (hy : y ≤ n)
    (hQ : ((n : ℝ) / K) ^ α ≤ y) (h : DecompG 2 y y ((n : ℝ) / 4) n) : y ≤ rFirst α K n := by
  classical
  have hK0 : (0 : ℝ) < K := by exact_mod_cast (by omega : 0 < K)
  have hR : (n : ℝ) / K ≤ (n : ℝ) / 4 :=
    div_le_div_of_nonneg_left (by positivity) (by norm_num) (by exact_mod_cast hK)
  have hd : DecompAny K (y : ℝ) (((n : ℝ) / K) ^ α) ((n : ℝ) / K) n :=
    decompAny_mono (by norm_num) (by exact_mod_cast (by omega : 2 ≤ K)) le_rfl hQ hR (Or.inl h)
  unfold rFirst
  apply Finset.le_sup (f := id)
  simp only [Finset.mem_filter, Finset.mem_range]
  exact ⟨by omega, hd⟩

/-- **A level of distribution bounds rFirst for all large n**: level ϑ gives
rFirst(α, K; n) ≥ ⌊n^β⌋ eventually, for 0 < α < β < ϑ/2 (β < 1) and K ≥ 4. -/
theorem rFirst_level {ϑ α β : ℝ} {K : ℕ} (hin : LevelInput ϑ 3) (hK : 4 ≤ K) (hα : 0 < α)
    (hαβ : α < β) (hβl : β < ϑ / 2) (hβ1 : β < 1) :
    ∀ᶠ n : ℕ in atTop, ⌊(n : ℝ) ^ β⌋₊ ≤ rFirst α K n := by
  have hβ0 : 0 < β := by linarith
  obtain ⟨K', hY⟩ := level_sizes hβ0 hβl hβ1
  filter_upwards [level_gadget hin (fun n => ⌊(n : ℝ) ^ β⌋₊) K' hY, hY, ev_pow_le hαβ 2,
    ev_rpow_ge hβ0 2, eventually_ge_atTop 1] with n hD hs h2 hb2 hn1
  obtain ⟨-, -, -, hyn, -, -⟩ := hs
  have hn0 : (0 : ℝ) < n := by exact_mod_cast hn1
  have hK0 : (0 : ℝ) < K := by exact_mod_cast (by omega : 0 < K)
  refine rFirst_ge_of_decompG hK (by omega) ?_ hD
  have hYge : (n : ℝ) ^ β / 2 ≤ (⌊(n : ℝ) ^ β⌋₊ : ℝ) := floor_ge_half hb2
  have h1 : ((n : ℝ) / K) ^ α ≤ (n : ℝ) ^ α :=
    Real.rpow_le_rpow (by positivity) (div_le_self hn0.le (by exact_mod_cast (by omega : 1 ≤ K)))
      hα.le
  have : (n : ℝ) ^ α ≤ (n : ℝ) ^ β / 2 := by linarith
  linarith

/-- **Bombieri–Vinogradov: rFirst ≥ ⌊n^β⌋ for all large n, 0 < α < β < 1/4.** -/
theorem rFirst_bv (H : HypBV) {α β : ℝ} {K : ℕ} (hK : 4 ≤ K) (hα : 0 < α) (hαβ : α < β)
    (hβ : β < 1 / 4) : ∀ᶠ n : ℕ in atTop, ⌊(n : ℝ) ^ β⌋₊ ≤ rFirst α K n :=
  rFirst_level (ϑ := β + 1 / 4) (H.level _ (by linarith) (by linarith) 3) hK hα hαβ
    (by linarith) (by linarith)

/-- **E–H: rFirst ≥ ⌊n^β⌋ for all large n, 0 < α < β < 1/2.** -/
theorem rFirst_eh (H : HypEH) {α β : ℝ} {K : ℕ} (hK : 4 ≤ K) (hα : 0 < α) (hαβ : α < β)
    (hβ : β < 1 / 2) : ∀ᶠ n : ℕ in atTop, ⌊(n : ℝ) ^ β⌋₊ ≤ rFirst α K n :=
  rFirst_level (ϑ := β + 1 / 2) (H.level _ (by linarith) (by linarith) 3) hK hα hαβ
    (by linarith) (by linarith)

/-- **The trivial cap for rFirst**: rFirst(α, K; n) ≤ n. So unlike the pair quantities it has no
availability cap below the trivial one, matching the n² scale of the almost-all rows. -/
theorem rFirst_le (α : ℝ) (K n : ℕ) : rFirst α K n ≤ n := by
  classical
  unfold rFirst
  refine Finset.sup_le fun s hs => ?_
  simp only [Finset.mem_filter, Finset.mem_range] at hs
  simp only [id]; omega

/-! ## The rows on μ\*_dec

Every decomposition-based row bounds μ\*_dec before μ\*. Stated here directly, through the pair
quantities (all large n) and rFirst (almost all n). -/

theorem lamMost_le_lamEx_ev {A : ℕ} (hA : 1 ≤ A) :
    ∀ᶠ n : ℕ in atTop, lamMost C A n ≤ lamEx C n := by
  filter_upwards [eventually_ge_atTop 3] with n hn using lamMost_le_lamEx hA hn

/-- From Λ_most ≥ ⌊n^β⌋ to μ\*_dec ≥ n·⌊n^β⌋/8. -/
theorem dec_of_lamMost {β : ℝ} {A : ℕ} (hA : 1 ≤ A) (hC : 2 ≤ C)
    (h : ∀ᶠ n : ℕ in atTop, ⌊(n : ℝ) ^ β⌋₊ ≤ lamMost C A n) :
    ∀ᶠ n : ℕ in atTop, (n : ℝ) * ⌊(n : ℝ) ^ β⌋₊ / 8 ≤ muStarDec n := by
  filter_upwards [h, lamMost_le_lamEx_ev (C := C) hA] with n h1 h2
  refine le_trans ?_ (muStarDec_ge_lamEx hC n)
  have : (⌊(n : ℝ) ^ β⌋₊ : ℝ) ≤ lamEx C n := by exact_mod_cast h1.trans h2
  gcongr

/-- **Bombieri–Vinogradov: μ\*_dec(n) ≥ n·⌊n^β⌋/8 for all large n, every β < 1/4.** -/
theorem dec_bv (H : HypBV) {β : ℝ} (hβ0 : 0 < β) (hβ : β < 1 / 4) :
    ∀ᶠ n : ℕ in atTop, (n : ℝ) * ⌊(n : ℝ) ^ β⌋₊ / 8 ≤ muStarDec n :=
  dec_of_lamMost (C := 32) le_rfl (by norm_num) (lamMost_bv H (by norm_num) 1 hβ0 hβ)

/-- **E–H: μ\*_dec(n) ≥ n·⌊n^β⌋/8 for all large n, every β < 1/2.** -/
theorem dec_eh (H : HypEH) {β : ℝ} (hβ0 : 0 < β) (hβ : β < 1 / 2) :
    ∀ᶠ n : ℕ in atTop, (n : ℝ) * ⌊(n : ℝ) ^ β⌋₊ / 8 ≤ muStarDec n :=
  dec_of_lamMost (C := 32) le_rfl (by norm_num) (lamMost_eh H (by norm_num) 1 hβ0 hβ)

/-- **ERH (BBKN's Lemma 5.1 range): μ\*_dec(n) ≥ n·⌊n^β⌋/8 for all large n, every β < 1/4.** -/
theorem dec_erh {D : ℕ → ℝ} (hin : IntervalAPInput D)
    (hD : ∀ η : ℝ, 0 < η → ∀ᶠ x : ℕ in atTop, (x : ℝ) ^ (1 / 2 - η) ≤ D x)
    {β : ℝ} (hβ0 : 0 < β) (hβ : β < 1 / 4) :
    ∀ᶠ n : ℕ in atTop, (n : ℝ) * ⌊(n : ℝ) ^ β⌋₊ / 8 ≤ muStarDec n := by
  refine dec_of_lamMost (C := 32) (A := 1) le_rfl (by norm_num) ?_
  filter_upwards [lamAll_erh hin (C := 32) (by norm_num) hD hβ0 hβ] with n h
  exact h.trans (lamAll_le_lamMost 1 n)

/-- **The Montgomery-type input: μ\*_dec(n) ≥ n·⌊n^β⌋/8 for all large n, every β < 1/2.** -/
theorem dec_montgomery (H : HypMontgomeryAP) {β : ℝ} (hβ0 : 0 < β) (hβ : β < 1 / 2) :
    ∀ᶠ n : ℕ in atTop, (n : ℝ) * ⌊(n : ℝ) ^ β⌋₊ / 8 ≤ muStarDec n := by
  refine dec_of_lamMost (C := 32) (A := 1) le_rfl (by norm_num) ?_
  filter_upwards [lamAll_montgomery H (C := 32) (by norm_num) hβ0 hβ] with n h
  exact h.trans (lamAll_le_lamMost 1 n)

/-- **Chowla: μ\*_dec(n) ≥ min(n·⌊n^β⌋/8, ⌊n^β⌋³) for all large n, every β < 1/2.** -/
theorem dec_chowla (hin : ∀ ε : ℝ, 0 < ε → ∃ C0 : ℝ, LinnikInput (1 + ε) C0) {β : ℝ}
    (hβ0 : 0 < β) (hβ : β < 1 / 2) :
    ∀ᶠ n : ℕ in atTop, min ((n : ℝ) * ⌊(n : ℝ) ^ β⌋₊ / 8) ((⌊(n : ℝ) ^ β⌋₊ : ℝ) ^ 3) ≤
      muStarDec n := by
  filter_upwards [lamLP_chowla hin (C := 32) (by norm_num) hβ0 hβ] with n h
  refine le_trans ?_ (muStarDec_ge_lamLP (C := 32) (by norm_num) n)
  have h' : (⌊(n : ℝ) ^ β⌋₊ : ℝ) ≤ lamLP 32 n := by exact_mod_cast h
  apply min_le_min
  · gcongr
  · gcongr

/-- gbound is monotone in P. -/
theorem gbound_mono_P {A P P' Q R : ℝ} {n : ℕ} (hA : 0 < A) (h : P ≤ P') :
    gbound A P Q R n ≤ gbound A P' Q R n := by
  unfold gbound
  have : (n : ℝ) / A * P / 4 ≤ (n : ℝ) / A * P' / 4 := by
    have : (0 : ℝ) ≤ (n : ℝ) / A := by positivity
    have := mul_le_mul_of_nonneg_left h this; linarith
  exact min_le_min (min_le_min this le_rfl) le_rfl

open ExpoRungs EssLimits in
/-- **Almost all n, from Balog–Sárközy and the window input: μ\*_dec(n) ≥ gbound at P = n^γ,
q ≥ (n/K)^α, r ≥ n/K, i.e. ≥ min{(n/K)·n^γ/4, (n/K)^{1+α}, (n/K)²/4}, every γ < 1.** -/
theorem dec_window {c c₁ : ℝ} (BS : HypBalogSarkozy c c₁) (hc : 0 ≤ c) (hc₁ : 0 < c₁)
    {α B γ : ℝ} {K k : ℕ} (hK : 2 ≤ K) (hα : 0 < α) (hB : 0 < B) (hγ0 : 0 < γ) (hγ1 : γ < 1)
    (hin : WindowInput α K B k) :
    ∀ᶠ n : ℕ in densityOne,
      gbound K ((n : ℝ) ^ γ) (((n : ℝ) / K) ^ α) ((n : ℝ) / K) n ≤ muStarDec n := by
  filter_upwards [rFirst_of_window BS hc hc₁ hK hα hB hγ0 hγ1 hin] with n h
  exact (gbound_mono_P (by exact_mod_cast (by omega : 0 < K)) h).trans
    (muStarDec_ge_rFirst (by omega) n)

/-! ## The Montgomery-type input implies Chowla -/

/-- **`HypMontgomeryAP` implies Chowla's least-prime bound in BBKN's form**: for every ε′ > 0 there
is C with every coprime class mod m containing a prime ≤ C·m^{1+ε′}. Take x = max(X₀, ⌈m^{1+ε′}⌉)
and ε = ε′/(1 + ε′), so that m ≤ x^{1−ε}; the window prime is ≤ x/2. The converse fails: a
first-occurrence bound says nothing about primes in [x/4, x/2]. So the Montgomery-type row (Λ_∀)
subsumes the Chowla row (Λ_LP). -/
theorem montgomery_linnik (H : HypMontgomeryAP) :
    ∀ ε' : ℝ, 0 < ε' → ∃ C0 : ℝ, LinnikInput (1 + ε') C0 := by
  intro ε' hε'
  set ε := ε' / (1 + ε')
  have hε : 0 < ε := by positivity
  have hinv : 1 - ε = (1 + ε')⁻¹ := by simp only [ε]; field_simp; ring
  obtain ⟨X0, hX0⟩ := Filter.eventually_atTop.mp (H ε hε)
  refine ⟨X0 + 2, fun m a hm hcop => ?_⟩
  have hm1 : (1 : ℝ) ≤ m := by exact_mod_cast hm
  have hmL : (1 : ℝ) ≤ (m : ℝ) ^ (1 + ε') := Real.one_le_rpow hm1 (by linarith)
  set x := max X0 ⌈(m : ℝ) ^ (1 + ε')⌉₊
  have hxm : (m : ℝ) ^ (1 + ε') ≤ x := by
    have := Nat.le_ceil ((m : ℝ) ^ (1 + ε'))
    have h2 : (⌈(m : ℝ) ^ (1 + ε')⌉₊ : ℝ) ≤ x := by exact_mod_cast le_max_right _ _
    linarith
  have hmx : (m : ℝ) ≤ (x : ℝ) ^ (1 - ε) := by
    rw [hinv]
    calc (m : ℝ) = ((m : ℝ) ^ (1 + ε')) ^ (1 + ε')⁻¹ :=
          (Real.rpow_rpow_inv (by positivity) (by linarith)).symm
      _ ≤ (x : ℝ) ^ (1 + ε')⁻¹ :=
          Real.rpow_le_rpow (by positivity) hxm (by positivity)
  obtain ⟨r, hr, hrm, -, h2⟩ := hX0 x (le_max_left _ _) m a hm hmx hcop
  refine ⟨r, hr, hrm, ?_⟩
  have hrx : (r : ℝ) ≤ x := by exact_mod_cast (by omega : r ≤ x)
  have hxle : (x : ℝ) ≤ X0 + ((m : ℝ) ^ (1 + ε') + 1) := by
    have h1 : (⌈(m : ℝ) ^ (1 + ε')⌉₊ : ℝ) < (m : ℝ) ^ (1 + ε') + 1 :=
      Nat.ceil_lt_add_one (by positivity)
    rcases le_total X0 ⌈(m : ℝ) ^ (1 + ε')⌉₊ with h | h
    · have : x = ⌈(m : ℝ) ^ (1 + ε')⌉₊ := max_eq_right h
      rw [this]; have : (0 : ℝ) ≤ X0 := by positivity
      linarith
    · have : x = X0 := max_eq_left h
      rw [this]; linarith
  have hX0r : (0 : ℝ) ≤ X0 := by positivity
  nlinarith

end NTPairs
