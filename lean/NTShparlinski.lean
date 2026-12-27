import NTGadgetsExpo

/-!
# Shparlinski's sieve step: the Balog–Sárközy interface, and why it cannot reach a linear prime

Shparlinski's Theorem 2 (arXiv:1304.0188) consumes one external lemma, his Lemma 7, from
Balog–Sárközy Theorem 2 (modified from a + b to a − b). This file states it as a named hypothesis
in exactly the form the argument uses, and proves the structural fact behind the commentary on the
endpoint (`shparlinski-constants.md` §3(b)): **whatever the input sets, the prime factor the lemma
certifies is at most c₁·N/log N**, so it is o(N) and can never certify a prime of size δ·N. This
is a property of the lemma's conclusion, not of any particular input, so it holds for the
Baker–Harman, PD(1), Bhargava and bounded-cofactor inputs alike. That is why the (BCG) endpoint
needs a different tool.

* `HypBalogSarkozy c c₁`: for A, B ⊆ [1, N] with #A·#B ≥ c·N·(log N)², some a ∈ A, b ∈ B with
  b < a have a prime factor p of a − b with p ≥ c₁·(#A·#B)^{1/2}/log N.
* `bs_certificate_le`: that certified size is at most c₁·N/log N, for any A, B ⊆ [1, N].
* `bs_certificate_sublinear`: for any δ > 0 it is below δ·N once log N > c₁/δ.

**Shparlinski's reduction, one dyadic block at a time, is formalised from the lemma**
(`shparlinski-constants.md` §10.4), with both gaps of §10.2 repaired:

* `DecompOne`, `mu_ge_one`: the F = 1 shape n = p + r, through `PartE1`, giving the same `gbound`
  as `mu_ge_gen`; `DecompAny`, `mu_ge_any` combine the two shapes.
* `card_divisors_ge`, `card_bad_le`, `card_unusable_le`: for n ≤ X, at most (X/L)² + X/L primes
  r ≥ L are unusable for n (r ∣ p − 1 for some admissible p, or r ∣ n).
* `balanced_partition`, `part_misses`: J disjoint parts of size ≥ ⌊#W/J⌋; fewer than J unusable r
  miss some part.
* `decomp_of_usable`: a usable r with a prime p ∣ n − r, p ≥ s, gives a decomposition with A = 2.
* **`block_bound`**: for the block (X/2, X], a window W of primes r ∈ [L, X/4] with a large odd
  q ∣ r − 1, and J > (X/L)² + X/L, the exceptional set E satisfies
  #E·⌊#W/J⌋ ≤ J·max(c·X(log X)², s²(log X)²/c₁²).

**The full theorem, with Balog–Sárközy as its only hypothesis besides the arithmetic input:**

* `blk`, `exc_le_half_add`, **`density_of_blocks`**: if the block exceptions are o(X), the set has
  density one (strong induction on a(x) ≤ a(x/2) + o(x)).
* `window α K X` (primes r ∈ (X/K, X/4] with an odd prime q ∣ r − 1, q > r^α), `ShpSet`,
  `decompAny_mono`, `blk_shp_le` (the block bound specialised, with J = K² + K + 1).
* **`shparlinski_density`**: if #window ≥ ρ(X) > 0 eventually, s is monotone and
  (X + s(X)²)(log X)²/ρ(X) = o(X), then almost all n have a decomposition with A = K,
  p ≥ s(n), q ≥ (n/K)^α, r ≥ n/K; **`shparlinski_mu`**: the μ\* consequence.
* `WindowInput α K B k`, **`aa_expo_shp`** (AA-exp ≥ (1 + γ)/2 for 0 < γ ≤ α, γ < 1) and
  **`row_baker_harman_li_shp`** (0.8395): the level-2 and level-3 forms, replacing
  `HypShparlinskiGadgetGen` by `HypBalogSarkozy`.

The input is a *window* count (primes in (X/K, X/4]), as in Shparlinski's argument, rather than the
cumulative `shiftCount`; the two differ by the primes below X/K, which a cumulative count cannot
rule out. Note also that the result covers both shapes (`DecompAny`), whereas
`HypShparlinskiGadgetGen` asks for F ≥ 2 only: F = 1 (n − r prime) genuinely occurs.
-/

open Real Filter

namespace NTShparlinski

/-- **Balog–Sárközy's lemma in Shparlinski's form (his Lemma 7)**, as a named hypothesis. -/
structure HypBalogSarkozy (c c₁ : ℝ) : Prop where
  out : ∀ (N : ℕ) (A B : Finset ℕ), (∀ a ∈ A, 1 ≤ a ∧ a ≤ N) → (∀ b ∈ B, 1 ≤ b ∧ b ≤ N) →
    c * N * Real.log N ^ 2 ≤ (A.card : ℝ) * B.card →
    ∃ a ∈ A, ∃ b ∈ B, b < a ∧ ∃ p : ℕ, p.Prime ∧ p ∣ a - b ∧
      c₁ * Real.sqrt ((A.card : ℝ) * B.card) / Real.log N ≤ p

/-- A subset of [1, N] has at most N elements. -/
theorem card_le_of_sub {N : ℕ} {A : Finset ℕ} (hA : ∀ a ∈ A, 1 ≤ a ∧ a ≤ N) : A.card ≤ N := by
  have : A ⊆ Finset.Icc 1 N := fun a ha => Finset.mem_Icc.mpr (hA a ha)
  simpa using Finset.card_le_card this

/-- **The certificate is at most c₁·N/log N**, whatever the sets A, B ⊆ [1, N]. -/
theorem bs_certificate_le {c₁ : ℝ} (hc₁ : 0 ≤ c₁) {N : ℕ} (hN : 2 ≤ N) {A B : Finset ℕ}
    (hA : ∀ a ∈ A, 1 ≤ a ∧ a ≤ N) (hB : ∀ b ∈ B, 1 ≤ b ∧ b ≤ N) :
    c₁ * Real.sqrt ((A.card : ℝ) * B.card) / Real.log N ≤ c₁ * N / Real.log N := by
  have hl : 0 < Real.log N := Real.log_pos (by exact_mod_cast (by omega : 1 < N))
  have hAN : (A.card : ℝ) ≤ N := by exact_mod_cast card_le_of_sub hA
  have hBN : (B.card : ℝ) ≤ N := by exact_mod_cast card_le_of_sub hB
  have hsq : Real.sqrt ((A.card : ℝ) * B.card) ≤ N := by
    rw [Real.sqrt_le_left (by positivity)]
    calc (A.card : ℝ) * B.card ≤ (N : ℝ) * N :=
          mul_le_mul hAN hBN (by positivity) (by positivity)
      _ = (N : ℝ) ^ 2 := by ring
  exact div_le_div_of_nonneg_right (mul_le_mul_of_nonneg_left hsq hc₁) hl.le

/-- **No linear certificate**: for every δ > 0, once log N > c₁/δ the certified prime factor is
below δ·N, for all A, B ⊆ [1, N]. -/
theorem bs_certificate_sublinear {c₁ δ : ℝ} (hc₁ : 0 ≤ c₁) (hδ : 0 < δ) {N : ℕ} (hN : 2 ≤ N)
    (hlog : c₁ / δ < Real.log N) {A B : Finset ℕ}
    (hA : ∀ a ∈ A, 1 ≤ a ∧ a ≤ N) (hB : ∀ b ∈ B, 1 ≤ b ∧ b ≤ N) :
    c₁ * Real.sqrt ((A.card : ℝ) * B.card) / Real.log N < δ * N := by
  have hl : 0 < Real.log N := Real.log_pos (by exact_mod_cast (by omega : 1 < N))
  have hN0 : (0 : ℝ) < N := by exact_mod_cast (by omega : 0 < N)
  refine lt_of_le_of_lt (bs_certificate_le hc₁ hN hA hB) ?_
  rw [div_lt_iff₀ hl]
  have : c₁ < δ * Real.log N := by rwa [div_lt_iff₀ hδ, mul_comm] at hlog
  nlinarith

/-! ## The F = 1 decompositions and the combined mechanism -/

open NTGadgets NTGadgetsGen

/-- **A one-block decomposition** n = p + r (F = 1), realised by `PartE1`. -/
def DecompOne (A P Q R : ℝ) (n : ℕ) : Prop :=
  ∃ p q r : ℕ, p.Prime ∧ q.Prime ∧ r.Prime ∧ q % 2 = 1 ∧ q ∣ r - 1 ∧ ¬ r ∣ p - 1 ∧
    n = p + r ∧ (n : ℝ) / A ≤ p ∧ P ≤ p ∧ Q ≤ q ∧ R ≤ r

/-- **gbound ≤ μ\*_dec(n)** for a one-block decomposition. -/
theorem gbound_le_muStarDec_one {n : ℕ} {A P Q R : ℝ} (hA : 1 ≤ A) (hP : 0 ≤ P) (hQ : 0 ≤ Q) (hR : 0 ≤ R)
    (h : DecompOne A P Q R n) : gbound A P Q R n ≤ MuStarDec.muStarDec n := by
  obtain ⟨p, q, r, hp, hq, hr, hqo, hqr, hrp, hnd, hpA, hpP, hqQ, hrR⟩ := h
  have : Fact p.Prime := ⟨hp⟩
  have : Fact r.Prime := ⟨hr⟩
  have hmu := MuStarDec.le_muStarDec (n := n) (F := 1) (p := p) (b := 1) (q := q) (r := r)
    ⟨le_rfl, hp, le_rfl, hq, hqo, hr, hqr, by rwa [pow_one],
      fun h => by have := Nat.le_of_dvd one_pos h; have := hr.two_le; omega,
      by rw [pow_one, one_mul]; exact hnd⟩
  rw [pow_one] at hmu
  set b := gbound A P Q R n with hb
  have hA0 : 0 < A := by linarith
  have hb1 : b ≤ (n : ℝ) / A * P / 4 := (min_le_left _ _).trans (min_le_left _ _)
  have hb2 : b ≤ Q * R := (min_le_left _ _).trans (min_le_right _ _)
  have hb3 : b ≤ R * R / 4 := (min_le_right _ _).trans (min_le_left _ _)
  have hb4 : b ≤ (n : ℝ) / A * R := (min_le_right _ _).trans (min_le_right _ _)
  have hp2 : (2 : ℝ) ≤ p := by exact_mod_cast hp.two_le
  have hr2 : (2 : ℝ) ≤ r := by exact_mod_cast hr.two_le
  have hpp : (n : ℝ) / A * P / 4 ≤ p * p / 4 := by
    have := mul_le_mul hpA hpP hP (by positivity); linarith
  have key : ∀ y ∈ (SigmaHalf.cfg p q 1 p r).parts.flatMap E6.CPart.safeTerms ++
      E6.crossN (SigmaHalf.cfg p q 1 p r).sizes, ⌈b⌉₊ ≤ y := by
    intro y hy
    apply Nat.ceil_le.mpr
    simp only [SigmaHalf.cfg, E6.Config.sizes, List.map, E6.CPart.sizeC, List.flatMap_cons,
      List.flatMap_nil, E6.CPart.safeTerms, E6.CPart.toPart, E5Assembly.Part.terms,
      (by norm_num : ¬ (2 ≤ 1)), ite_false, E6.crossN, List.append_nil, List.mem_append,
      List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false, List.map_nil,
      List.nil_append] at hy
    rcases hy with (hy | hy) | hy
    · subst hy
      have h2 := EssLimits.two_pairs_real p hp.one_lt.le
      push_cast
      have : (1 : ℝ) * ArkCore.pairs p = p * (p - 1) / 2 := by rw [one_mul]; linarith
      rw [this]
      have : (p : ℝ) * p / 4 ≤ p * (p - 1) / 2 := by nlinarith
      linarith
    · subst hy
      unfold ArkCore.orb
      have hqo' : ¬ q % 2 = 0 := by omega
      simp only [hqo', Bool.false_eq_true, false_or, if_false]
      rw [Nat.cast_min]
      apply le_min
      · push_cast
        have := mul_le_mul hrR hqQ hQ (by positivity)
        nlinarith
      · have h2 := EssLimits.two_pairs_real r hr.one_lt.le
        have : (ArkCore.pairs r : ℝ) = r * (r - 1) / 2 := by linarith
        rw [this]
        have hRR : R * R ≤ (r : ℝ) * r := mul_le_mul hrR hrR hR (by positivity)
        have : (r : ℝ) * r / 4 ≤ r * (r - 1) / 2 := by nlinarith
        linarith
    · subst hy
      push_cast
      have := mul_le_mul hpA hrR hR (by positivity)
      nlinarith
  have hne : (SigmaHalf.cfg p q 1 p r).parts.flatMap E6.CPart.safeTerms ++
      E6.crossN (SigmaHalf.cfg p q 1 p r).sizes ≠ [] := by
    simp [SigmaHalf.cfg, E6.CPart.safeTerms]
  have hs : ⌈b⌉₊ ≤ (SigmaHalf.cfg p q 1 p r).safe := E6.le_minL key hne
  calc b ≤ ⌈b⌉₊ := Nat.le_ceil b
    _ ≤ (MuStarDec.muStarDec n : ℝ) := by exact_mod_cast hs.trans hmu

/-- **μ\*(n) ≥ gbound** for a one-block decomposition. -/
theorem mu_ge_one {n : ℕ} {A P Q R : ℝ} (hA : 1 ≤ A) (hP : 0 ≤ P) (hQ : 0 ≤ Q) (hR : 0 ≤ R)
    (h : DecompOne A P Q R n) : gbound A P Q R n ≤ Part0Mu.muStar n :=
  (gbound_le_muStarDec_one hA hP hQ hR h).trans (by exact_mod_cast MuStarDec.muStarDec_le n)

/-- A decomposition of either shape. -/
def DecompAny (A P Q R : ℝ) (n : ℕ) : Prop := DecompG A P Q R n ∨ DecompOne A P Q R n

theorem gbound_le_muStarDec_any {n : ℕ} {A P Q R : ℝ} (hA : 1 ≤ A) (hP : 0 ≤ P) (hQ : 0 ≤ Q)
    (hR : 0 ≤ R) (h : DecompAny A P Q R n) : gbound A P Q R n ≤ MuStarDec.muStarDec n :=
  h.elim (gbound_le_muStarDec_gen hA hP hQ hR) (gbound_le_muStarDec_one hA hP hQ hR)

theorem mu_ge_any {n : ℕ} {A P Q R : ℝ} (hA : 1 ≤ A) (hP : 0 ≤ P) (hQ : 0 ≤ Q) (hR : 0 ≤ R)
    (h : DecompAny A P Q R n) : gbound A P Q R n ≤ Part0Mu.muStar n :=
  h.elim (mu_ge_gen hA hP hQ hR) (mu_ge_one hA hP hQ hR)

/-! ## Counting: bad pairs per n, and a balanced partition -/

/-- A number m ≥ 1 has at most m/L divisors that are ≥ L. -/
theorem card_divisors_ge (S : Finset ℕ) {m L : ℕ} (hm : 1 ≤ m) (hL : 1 ≤ L) :
    (S.filter (fun d => d ∣ m ∧ L ≤ d)).card ≤ m / L := by
  classical
  have hinj : Set.InjOn (fun d => m / d) (S.filter (fun d => d ∣ m ∧ L ≤ d) : Set ℕ) := by
    intro a ha b hb hab
    simp only [Finset.coe_filter, Set.mem_setOf_eq] at ha hb
    have ha0 : 0 < a := by omega
    have hb0 : 0 < b := by omega
    have h1 := Nat.div_mul_cancel ha.2.1
    have h2 := Nat.div_mul_cancel hb.2.1
    simp only at hab
    have : m / a * a = m / a * b := by rw [h1]; rw [hab] at h1 ⊢; rw [h2]
    have hmpos : 0 < m / a := Nat.div_pos (Nat.le_of_dvd hm ha.2.1) ha0
    exact Nat.eq_of_mul_eq_mul_left hmpos this
  have hsub : (S.filter (fun d => d ∣ m ∧ L ≤ d)).image (fun d => m / d) ⊆ Finset.Icc 1 (m / L) := by
    intro y hy
    simp only [Finset.mem_image, Finset.mem_filter] at hy
    obtain ⟨d, ⟨-, hd, hLd⟩, rfl⟩ := hy
    have hd0 : 0 < d := by omega
    rw [Finset.mem_Icc]
    exact ⟨Nat.div_pos (Nat.le_of_dvd hm hd) hd0, Nat.div_le_div_left hLd (by omega)⟩
  calc (S.filter (fun d => d ∣ m ∧ L ≤ d)).card
      = ((S.filter (fun d => d ∣ m ∧ L ≤ d)).image (fun d => m / d)).card :=
        (Finset.card_image_of_injOn hinj).symm
    _ ≤ (Finset.Icc 1 (m / L)).card := Finset.card_le_card hsub
    _ = m / L := by simp

/-- The r that are bad for n: some prime p ∣ n − r with p ≥ s has r ∣ p − 1. -/
def BadFor (s : ℝ) (n r : ℕ) : Prop := ∃ p : ℕ, p.Prime ∧ p ∣ n - r ∧ s ≤ p ∧ r ∣ p - 1

open Classical in
/-- **At most (X/L)² values r ∈ R with L ≤ r < n ≤ X are bad for n.** A bad r has n − r = F·p
with r ∣ p − 1, so p > r ≥ L, F ≤ X/L and r ∣ n − F. -/
theorem card_bad_le (R : Finset ℕ) {s : ℝ} {n X L : ℕ} (hnX : n ≤ X) (hL : 1 ≤ L)
    (hR : ∀ r ∈ R, L ≤ r ∧ r < n) :
    (R.filter (fun r => BadFor s n r)).card ≤ (X / L) * (X / L) := by
  have hsub : R.filter (fun r => BadFor s n r) ⊆
      (Finset.Icc 1 (X / L)).biUnion (fun F => R.filter (fun d => d ∣ n - F ∧ L ≤ d)) := by
    intro r hr
    simp only [Finset.mem_filter] at hr
    obtain ⟨hrR, p, hp, hpd, -, hrp⟩ := hr
    obtain ⟨hLr, hrn⟩ := hR r hrR
    obtain ⟨F, hF⟩ := hpd
    have hp1 : 1 ≤ p - 1 := by have := hp.two_le; omega
    have hrp' : r ≤ p - 1 := Nat.le_of_dvd hp1 hrp
    have hF1 : 1 ≤ F := by
      rcases Nat.eq_zero_or_pos F with h | h
      · rw [h, mul_zero] at hF; omega
      · exact h
    have hFL : F ≤ X / L := by
      rw [Nat.le_div_iff_mul_le (by omega)]
      have : F * p ≤ X := by rw [mul_comm]; omega
      calc F * L ≤ F * p := Nat.mul_le_mul_left F (by omega)
        _ ≤ X := this
    simp only [Finset.mem_biUnion, Finset.mem_Icc, Finset.mem_filter]
    refine ⟨F, ⟨hF1, hFL⟩, hrR, ?_, hLr⟩
    -- n − F = F·(p − 1) + r
    obtain ⟨k, hk⟩ := hrp
    have hFp : F * p ≤ n := by rw [mul_comm]; omega
    have hnF : n - F = r * (1 + F * k) := by
      have h1 : n - r = p * F := hF
      have h2 : p = r * k + 1 := by omega
      rw [h2] at h1
      have : n = (r * k + 1) * F + r := by omega
      rw [this]; ring_nf; omega
    exact ⟨1 + F * k, hnF⟩
  calc (R.filter (fun r => BadFor s n r)).card
      ≤ ((Finset.Icc 1 (X / L)).biUnion (fun F => R.filter (fun d => d ∣ n - F ∧ L ≤ d))).card :=
        Finset.card_le_card hsub
    _ ≤ ∑ F ∈ Finset.Icc 1 (X / L), (R.filter (fun d => d ∣ n - F ∧ L ≤ d)).card :=
        Finset.card_biUnion_le
    _ ≤ ∑ _F ∈ Finset.Icc 1 (X / L), X / L := by
        apply Finset.sum_le_sum
        intro F hF
        rw [Finset.mem_Icc] at hF
        rcases Nat.eq_zero_or_pos (n - F) with h0 | h0
        · rw [h0]
          -- every d divides 0, but then n ≤ F ≤ X/L, so no r ∈ R has r < n ... bound trivially
          have : (R.filter (fun d => d ∣ 0 ∧ L ≤ d)).card ≤ X / L := by
            have hsubR : R.filter (fun d => d ∣ 0 ∧ L ≤ d) ⊆ R.filter (fun d => d < n) :=
              fun d hd => by
                simp only [Finset.mem_filter] at hd ⊢; exact ⟨hd.1, (hR d hd.1).2⟩
            refine (Finset.card_le_card hsubR).trans ?_
            have : R.filter (fun d => d < n) ⊆ Finset.range n := fun d hd => by
              simp only [Finset.mem_filter] at hd; exact Finset.mem_range.mpr hd.2
            refine (Finset.card_le_card this).trans ?_
            simp only [Finset.card_range]; omega
          exact this
        · exact (card_divisors_ge R h0 hL).trans (Nat.div_le_div_right (by omega))
    _ = (X / L) * (X / L) := by simp

/-- **A balanced partition**: J ≥ 1 pairwise disjoint parts of R, each with at least #R/J
elements. -/
theorem balanced_partition (R : Finset ℕ) {J : ℕ} (hJ : 1 ≤ J) :
    ∃ P : Fin J → Finset ℕ, (∀ j, P j ⊆ R) ∧ (∀ j, R.card / J ≤ (P j).card) ∧
      (∀ i j, i ≠ j → Disjoint (P i) (P j)) := by
  classical
  set k := R.card
  let e := R.orderIsoOfFin rfl
  let P : Fin J → Finset ℕ := fun j =>
    (Finset.univ.filter (fun i : Fin k => i.val % J = j.val)).image (fun i => (e i).val)
  have he : Function.Injective (fun i : Fin k => (e i).val) := fun a b h =>
    e.injective (Subtype.ext h)
  refine ⟨P, ?_, ?_, ?_⟩
  · intro j x hx
    simp only [P, Finset.mem_image] at hx
    obtain ⟨i, -, rfl⟩ := hx
    exact (e i).2
  · intro j
    simp only [P]
    rw [Finset.card_image_of_injective _ he]
    -- the indices j + J·t, t < k/J
    have hmap : (Finset.range (k / J)).image (fun t => j.val + J * t) ⊆
        (Finset.univ.filter (fun i : Fin k => i.val % J = j.val)).image (fun i => i.val) := by
      intro y hy
      simp only [Finset.mem_image, Finset.mem_range] at hy
      obtain ⟨t, ht, rfl⟩ := hy
      have hlt : j.val + J * t < k := by
        have h1 : J * (t + 1) ≤ J * (k / J) := Nat.mul_le_mul_left J ht
        have h2 : J * (k / J) ≤ k := Nat.mul_div_le k J
        have : j.val < J := j.2
        nlinarith
      simp only [Finset.mem_image, Finset.mem_filter, Finset.mem_univ, true_and]
      refine ⟨⟨j.val + J * t, hlt⟩, ?_, rfl⟩
      simp [Nat.add_mul_mod_self_left, Nat.mod_eq_of_lt j.2]
    have hinj2 : Function.Injective (fun t => j.val + J * t) := fun a b h => by
      simp only at h; exact Nat.eq_of_mul_eq_mul_left (by omega) (Nat.add_left_cancel h)
    calc k / J = ((Finset.range (k / J)).image (fun t => j.val + J * t)).card := by
          rw [Finset.card_image_of_injective _ hinj2, Finset.card_range]
      _ ≤ ((Finset.univ.filter (fun i : Fin k => i.val % J = j.val)).image (fun i => i.val)).card :=
          Finset.card_le_card hmap
      _ ≤ (Finset.univ.filter (fun i : Fin k => i.val % J = j.val)).card := Finset.card_image_le
  · intro i j hij
    rw [Finset.disjoint_left]
    intro x hxi hxj
    simp only [P, Finset.mem_image, Finset.mem_filter, Finset.mem_univ, true_and] at hxi hxj
    obtain ⟨a, ha, rfl⟩ := hxi
    obtain ⟨b, hb, hab⟩ := hxj
    have hba : b = a := he hab
    rw [hba] at hb
    exact hij (Fin.ext (ha.symm.trans hb))

/-- **Pigeonhole**: if B has fewer than J elements, some part of a disjoint family of J parts
misses B. -/
theorem part_misses {J : ℕ} (P : Fin J → Finset ℕ) (hdisj : ∀ i j, i ≠ j → Disjoint (P i) (P j))
    (B : Finset ℕ) (hB : B.card < J) : ∃ j, Disjoint (P j) B := by
  classical
  by_contra h
  push Not at h
  have hpick : ∀ j, ∃ x, x ∈ P j ∧ x ∈ B := fun j => by
    obtain ⟨x, hx1, hx2⟩ := Finset.not_disjoint_iff.mp (h j); exact ⟨x, hx1, hx2⟩
  choose f hf1 hf2 using hpick
  have hinj : Function.Injective f := by
    intro i j hij
    by_contra hne
    exact Finset.disjoint_left.mp (hdisj i j hne) (hf1 i) (hij ▸ hf1 j)
  have : J ≤ B.card := by
    have := Finset.card_le_card_of_injOn (s := Finset.univ) f (fun j _ => hf2 j)
      (fun a _ b _ h => hinj h)
    simpa using this
  omega

/-! ## Shparlinski's reduction, one block at a time

The block is n ∈ (X/2, X]; the window W is a set of primes r ∈ [L, X/4] each with a prime
q ∣ r − 1, q odd, q ≥ Q. An n is *exceptional* if it has no decomposition (of either shape) with
A = 2, p ≥ s, q ≥ Q, r ≥ L. For a given n, the r that cannot be used, whatever p is, are the
`BadFor` ones (r ∣ p − 1) and the divisors of n (then r ∣ F); there are fewer than J of them, so
some part of a J-part partition of W avoids them all, and Balog–Sárközy on (exceptional n served
by that part) × (that part) caps the count. -/

/-- The unusable r for n: `BadFor`, or r ∣ n. -/
def Unusable (s : ℝ) (n r : ℕ) : Prop := BadFor s n r ∨ r ∣ n

open Classical in
theorem card_unusable_le (R : Finset ℕ) {s : ℝ} {n X L : ℕ} (hn : 1 ≤ n) (hnX : n ≤ X)
    (hL : 1 ≤ L) (hR : ∀ r ∈ R, L ≤ r ∧ r < n) :
    (R.filter (fun r => Unusable s n r)).card ≤ (X / L) * (X / L) + X / L := by
  unfold Unusable
  refine le_trans (Finset.card_le_card
    (t := R.filter (fun r => BadFor s n r) ∪ R.filter (fun r => r ∣ n)) ?_) ?_
  · intro r hr
    simp only [Finset.mem_filter, Finset.mem_union] at hr ⊢; tauto
  refine (Finset.card_union_le _ _).trans (add_le_add (card_bad_le R hnX hL hR) ?_)
  have h1 : R.filter (fun r => r ∣ n) ⊆ R.filter (fun d => d ∣ n ∧ L ≤ d) := fun r hr => by
    simp only [Finset.mem_filter] at hr ⊢; exact ⟨hr.1, hr.2, (hR r hr.1).1⟩
  exact (Finset.card_le_card h1).trans ((card_divisors_ge R hn hL).trans
    (Nat.div_le_div_right hnX))

/-- A usable r with a large prime p ∣ n − r gives a decomposition. -/
theorem decomp_of_usable {s Q : ℝ} {n r p L X : ℕ} (hr : r.Prime) (hLr : L ≤ r) (h4 : 4 * r ≤ X)
    (hnX : X < 2 * n) (hq : ∃ q : ℕ, q.Prime ∧ q % 2 = 1 ∧ q ∣ r - 1 ∧ Q ≤ q)
    (hp : p.Prime) (hpd : p ∣ n - r) (hps : s ≤ p) (hu : ¬ Unusable s n r) :
    DecompAny 2 s Q L n := by
  obtain ⟨q, hqp, hqo, hqr, hqQ⟩ := hq
  have hrp : ¬ r ∣ p - 1 := fun h => hu (Or.inl ⟨p, hp, hpd, hps, h⟩)
  have hrn : ¬ r ∣ n := fun h => hu (Or.inr h)
  obtain ⟨F, hF⟩ := hpd
  have hrlt : r < n := by omega
  have hF1 : 1 ≤ F := by
    rcases Nat.eq_zero_or_pos F with h | h
    · rw [h, mul_zero] at hF; omega
    · exact h
  have hnd : n = F * p + r := by rw [mul_comm]; omega
  have hhalf : (n : ℝ) / 2 ≤ F * p := by
    have : n ≤ 2 * (F * p) := by omega
    have : (n : ℝ) ≤ 2 * (F * p) := by exact_mod_cast this
    linarith
  have hLr' : (L : ℝ) ≤ r := by exact_mod_cast hLr
  rcases Nat.lt_or_ge F 2 with hF2 | hF2
  · have hF' : F = 1 := by omega
    subst hF'
    refine Or.inr ⟨p, q, r, hp, hqp, hr, hqo, hqr, hrp, by omega, by simpa using hhalf, hps, hqQ,
      hLr'⟩
  · have hrF : ¬ r ∣ F := fun h => hrn (by
      rw [hnd]; exact dvd_add (dvd_mul_of_dvd_left h p) (dvd_refl r))
    exact Or.inl ⟨F, p, q, r, hF2, hp, hqp, hr, hqo, hqr, hrp, hrF, hnd, hhalf, hps, hqQ, hLr'⟩

/-- The certificate clears the threshold s once #A·#B ≥ s²(log N)²/c₁². -/
theorem cert_ge {c₁ s m lN : ℝ} (hc : 0 < c₁) (hl : 0 < lN) (hm : s ^ 2 * lN ^ 2 / c₁ ^ 2 ≤ m) :
    s ≤ c₁ * Real.sqrt m / lN := by
  rcases le_or_gt s 0 with hs | hs
  · have : 0 ≤ c₁ * Real.sqrt m / lN := by positivity
    linarith
  · rw [le_div_iff₀ hl]
    have h1 : s * lN / c₁ ≤ Real.sqrt m := by
      rw [show s ^ 2 * lN ^ 2 / c₁ ^ 2 = (s * lN / c₁) ^ 2 by ring] at hm
      calc s * lN / c₁ = Real.sqrt ((s * lN / c₁) ^ 2) := (Real.sqrt_sq (by positivity)).symm
        _ ≤ Real.sqrt m := Real.sqrt_le_sqrt hm
    have := mul_le_mul_of_nonneg_left h1 hc.le
    rw [mul_div_cancel₀ _ hc.ne'] at this
    linarith

open Classical in
/-- **Shparlinski's per-block bound, from Balog–Sárközy.** With M = max(c·X(log X)²,
s²(log X)²/c₁²) and J > (X/L)² + X/L parts, the exceptional set E of the block satisfies
#E·⌊#W/J⌋ ≤ J·M. -/
theorem block_bound {c c₁ : ℝ} (BS : HypBalogSarkozy c c₁) (hc₁ : 0 < c₁)
    {X L J : ℕ} (hX : 2 ≤ X) (hL : 1 ≤ L) (hJ : (X / L) * (X / L) + X / L < J) {s Q : ℝ}
    (W : Finset ℕ) (hW : ∀ r ∈ W, r.Prime ∧ L ≤ r ∧ 4 * r ≤ X ∧
      ∃ q : ℕ, q.Prime ∧ q % 2 = 1 ∧ q ∣ r - 1 ∧ Q ≤ q)
    (E : Finset ℕ) (hE : ∀ n ∈ E, X < 2 * n ∧ n ≤ X ∧ ¬ DecompAny 2 s Q L n) :
    (E.card : ℝ) * (W.card / J : ℕ) ≤
      J * max (c * X * Real.log X ^ 2) (s ^ 2 * Real.log X ^ 2 / c₁ ^ 2) := by
  have hJ1 : 1 ≤ J := Nat.one_le_of_lt hJ
  obtain ⟨P, hPW, hPc, hPd⟩ := balanced_partition W hJ1
  set M := max (c * X * Real.log X ^ 2) (s ^ 2 * Real.log X ^ 2 / c₁ ^ 2)
  have hlog : 0 < Real.log X := Real.log_pos (by exact_mod_cast (by omega : 1 < X))
  -- each exceptional n is served by some part
  have hserve : ∀ n ∈ E, ∃ j, Disjoint (P j) (W.filter (fun r => Unusable s n r)) := by
    intro n hn
    obtain ⟨h2n, hnX, -⟩ := hE n hn
    apply part_misses P hPd
    have hR : ∀ r ∈ W, L ≤ r ∧ r < n := fun r hr => by
      obtain ⟨-, hLr, h4, -⟩ := hW r hr; exact ⟨hLr, by omega⟩
    exact (card_unusable_le W (by omega) hnX hL hR).trans_lt hJ
  let Ej : Fin J → Finset ℕ := fun j =>
    E.filter (fun n => Disjoint (P j) (W.filter (fun r => Unusable s n r)))
  have hcover : E ⊆ Finset.univ.biUnion Ej := fun n hn => by
    obtain ⟨j, hj⟩ := hserve n hn
    simp only [Finset.mem_biUnion, Finset.mem_univ, true_and, Ej, Finset.mem_filter]
    exact ⟨j, hn, hj⟩
  -- per part: #E_j·#P_j < M
  have hpart : ∀ j, ((Ej j).card : ℝ) * (P j).card < M := by
    intro j
    by_contra hge
    push Not at hge
    have hA : ∀ a ∈ Ej j, 1 ≤ a ∧ a ≤ X := fun a ha => by
      simp only [Ej, Finset.mem_filter] at ha
      obtain ⟨h2, h3, -⟩ := hE a ha.1; exact ⟨by omega, h3⟩
    have hB : ∀ b ∈ P j, 1 ≤ b ∧ b ≤ X := fun b hb => by
      obtain ⟨hbp, -, h4, -⟩ := hW b (hPW j hb); exact ⟨hbp.one_lt.le, by omega⟩
    obtain ⟨n, hn, r, hr, -, p, hp, hpd, hpc⟩ :=
      BS.out X (Ej j) (P j) hA hB ((le_max_left _ _).trans hge)
    simp only [Ej, Finset.mem_filter] at hn
    obtain ⟨hnE, hdis⟩ := hn
    obtain ⟨h2n, hnX, hnot⟩ := hE n hnE
    obtain ⟨hrp, hLr, h4, hq⟩ := hW r (hPW j hr)
    have hu : ¬ Unusable s n r := fun hu => Finset.disjoint_left.mp hdis hr
      (Finset.mem_filter.mpr ⟨hPW j hr, hu⟩)
    have hps : s ≤ p := (cert_ge hc₁ hlog ((le_max_right _ _).trans hge)).trans hpc
    exact hnot (decomp_of_usable hrp hLr h4 h2n hq hp hpd hps hu)
  calc (E.card : ℝ) * (W.card / J : ℕ)
      ≤ (∑ j, ((Ej j).card : ℝ)) * (W.card / J : ℕ) := by
        apply mul_le_mul_of_nonneg_right _ (by positivity)
        exact_mod_cast (Finset.card_le_card hcover).trans Finset.card_biUnion_le
    _ = ∑ j, ((Ej j).card : ℝ) * (W.card / J : ℕ) := Finset.sum_mul _ _ _
    _ ≤ ∑ j, ((Ej j).card : ℝ) * (P j).card := by
        apply Finset.sum_le_sum; intro j _
        exact mul_le_mul_of_nonneg_left (by exact_mod_cast hPc j) (by positivity)
    _ ≤ ∑ _j : Fin J, M := Finset.sum_le_sum fun j _ => (hpart j).le
    _ = J * M := by simp

/-! ## From blocks to density one -/

open Classical in
/-- The exceptions in the block (X/2, X]. -/
noncomputable def blk (S : Set ℕ) (X : ℕ) : ℕ :=
  ((Finset.range (X + 1)).filter (fun n => X / 2 < n ∧ n ∉ S)).card

open Classical in
theorem exc_le_half_add (S : Set ℕ) (x : ℕ) : BCG.exc S x ≤ BCG.exc S (x / 2) + blk S x := by
  unfold BCG.exc blk
  refine le_trans (Finset.card_le_card (t := (Finset.range (x / 2 + 1)).filter (· ∉ S) ∪
    (Finset.range (x + 1)).filter (fun n => x / 2 < n ∧ n ∉ S)) ?_) (Finset.card_union_le _ _)
  intro n hn
  simp only [Finset.mem_filter, Finset.mem_range, Finset.mem_union] at hn ⊢
  by_cases h : n ≤ x / 2
  · left; exact ⟨by omega, hn.2⟩
  · right; exact ⟨hn.1, by omega, hn.2⟩

theorem exc_le_succ (S : Set ℕ) (x : ℕ) : BCG.exc S x ≤ x + 1 := by
  classical
  unfold BCG.exc
  exact (Finset.card_filter_le _ _).trans (by simp)

/-- **Dyadic summation**: if the block exceptions are o(X), the exceptions are o(x). -/
theorem density_of_blocks (S : Set ℕ)
    (hb : Tendsto (fun X : ℕ => (blk S X : ℝ) / ((X : ℝ) + 1)) Filter.atTop (nhds 0)) :
    S ∈ EssLimits.densityOne := by
  show Tendsto (fun x : ℕ => (BCG.exc S x : ℝ) / (x + 1)) Filter.atTop (nhds 0)
  rw [Metric.tendsto_atTop] at hb ⊢
  intro ε hε
  obtain ⟨N0, hN0⟩ := hb (ε / 8) (by positivity)
  set N1 := max N0 2
  have hblk : ∀ X, N1 ≤ X → (blk S X : ℝ) ≤ ε / 8 * (X + 1) := by
    intro X hX
    have := hN0 X (le_trans (le_max_left _ _) hX)
    rw [Real.dist_eq, sub_zero, abs_of_nonneg (by positivity)] at this
    rw [div_lt_iff₀ (by positivity)] at this
    linarith
  -- a(x) ≤ 3(ε/8)(x+1) + N1
  have claim : ∀ x, (BCG.exc S x : ℝ) ≤ 3 * (ε / 8) * (x + 1) + N1 := by
    intro x
    induction x using Nat.strong_induction_on with
    | _ x ih =>
      rcases Nat.lt_or_ge x N1 with hx | hx
      · have h1 : (BCG.exc S x : ℝ) ≤ x + 1 := by exact_mod_cast exc_le_succ S x
        have h2 : (x : ℝ) + 1 ≤ N1 := by exact_mod_cast hx
        have : 0 ≤ 3 * (ε / 8) * ((x : ℝ) + 1) := by positivity
        linarith
      · have hx2 : 2 ≤ x := le_trans (le_max_right _ _) hx
        have hlt : x / 2 < x := Nat.div_lt_self (by omega) (by norm_num)
        have h1 := ih (x / 2) hlt
        have h2 : (BCG.exc S x : ℝ) ≤ BCG.exc S (x / 2) + blk S x := by
          exact_mod_cast exc_le_half_add S x
        have h3 := hblk x hx
        have h4 : ((x / 2 : ℕ) : ℝ) ≤ (x : ℝ) / 2 := Nat.cast_div_le
        have hx2' : (2 : ℝ) ≤ x := by exact_mod_cast hx2
        nlinarith
  -- eventually N1/(x+1) < ε/2
  obtain ⟨M, hM⟩ : ∃ M : ℕ, (N1 : ℝ) * 2 / ε < M := exists_nat_gt _
  refine ⟨M, fun x hx => ?_⟩
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (by positivity), div_lt_iff₀ (by positivity)]
  have hxM : (M : ℝ) ≤ x := by exact_mod_cast hx
  have : (N1 : ℝ) < ε / 2 * (x + 1) := by
    rw [div_lt_iff₀ hε] at hM; nlinarith
  have := claim x
  nlinarith

/-! ## Assembling Shparlinski's Theorem 2 -/

/-- Monotonicity of `DecompAny` in its parameters. -/
theorem decompAny_mono {A A' P P' Q Q' R R' : ℝ} {n : ℕ} (hA : 0 < A) (hAA : A ≤ A')
    (hP : P' ≤ P) (hQ : Q' ≤ Q) (hR : R' ≤ R) (h : DecompAny A P Q R n) :
    DecompAny A' P' Q' R' n := by
  have hd : (n : ℝ) / A' ≤ n / A := div_le_div_of_nonneg_left (by positivity) hA hAA
  rcases h with ⟨F, p, q, r, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13⟩ |
    ⟨p, q, r, h2, h3, h4, h5, h6, h7, h9, h10, h11, h12, h13⟩
  · exact Or.inl ⟨F, p, q, r, h1, h2, h3, h4, h5, h6, h7, h8, h9, hd.trans h10, hP.trans h11,
      hQ.trans h12, hR.trans h13⟩
  · exact Or.inr ⟨p, q, r, h2, h3, h4, h5, h6, h7, h9, hd.trans h10, hP.trans h11, hQ.trans h12,
      hR.trans h13⟩

open Classical in
/-- **Shparlinski's window**: primes r ∈ (X/K, X/4] with an odd prime q ∣ r − 1, q > r^α. -/
noncomputable def window (α : ℝ) (K X : ℕ) : Finset ℕ :=
  (Finset.range (X + 1)).filter (fun r => r.Prime ∧ X / K < r ∧ 4 * r ≤ X ∧
    ∃ q : ℕ, q.Prime ∧ q % 2 = 1 ∧ q ∣ r - 1 ∧ (r : ℝ) ^ α < q)

/-- The target set: a decomposition with A = K, p ≥ s(n), q ≥ (n/K)^α, r ≥ n/K. -/
def ShpSet (α : ℝ) (K : ℕ) (s : ℕ → ℝ) : Set ℕ :=
  {n | DecompAny K (s n) (((n : ℝ) / K) ^ α) ((n : ℝ) / K) n}

theorem real_div_lt (X K : ℕ) (hK : 1 ≤ K) : (X : ℝ) / K < ((X / K : ℕ) : ℝ) + 1 := by
  have h : X < K * (X / K + 1) := Nat.lt_mul_div_succ X (by omega)
  have h' : (X : ℝ) < K * (((X / K : ℕ) : ℝ) + 1) := by exact_mod_cast h
  rw [div_lt_iff₀ (by exact_mod_cast (by omega : 0 < K))]
  linarith

open Classical in
/-- **The block count for Shparlinski's set** (the per-block theorem, specialised). -/
theorem blk_shp_le {c c₁ : ℝ} (BS : HypBalogSarkozy c c₁) (hc₁ : 0 < c₁) {α : ℝ} (hα : 0 < α)
    {K : ℕ} (hK : 2 ≤ K) {s : ℕ → ℝ} (hsm : Monotone s) {X : ℕ} (hX : 2 ≤ X) :
    (blk (ShpSet α K s) X : ℝ) * ((window α K X).card / (K * K + K + 1) : ℕ) ≤
      (K * K + K + 1 : ℕ) * max (c * X * Real.log X ^ 2) (s X ^ 2 * Real.log X ^ 2 / c₁ ^ 2) := by
  set L := X / K + 1
  have hL : 1 ≤ L := Nat.le_add_left 1 _
  have hXL : X / L ≤ K := by
    have h : X < K * L := Nat.lt_mul_div_succ X (by omega)
    exact Nat.le_of_lt_succ ((Nat.div_lt_iff_lt_mul (by omega)).mpr (by linarith))
  have hJ : (X / L) * (X / L) + X / L < K * K + K + 1 := by
    have := Nat.mul_le_mul hXL hXL; omega
  have hK0 : (0 : ℝ) < K := by exact_mod_cast (by omega : 0 < K)
  have hXK := real_div_lt X K (by omega)
  have key := block_bound BS hc₁ hX hL hJ (s := s X) (Q := ((X : ℝ) / K) ^ α) (window α K X)
    ?_ ((Finset.range (X + 1)).filter (fun n => X / 2 < n ∧ n ∉ ShpSet α K s)) ?_
  · simpa [blk] using key
  · intro r hr
    simp only [window, Finset.mem_filter, Finset.mem_range] at hr
    obtain ⟨-, hrp, hrK, h4, q, hq, hqo, hqr, hqα⟩ := hr
    refine ⟨hrp, by omega, h4, q, hq, hqo, hqr, ?_⟩
    have : (X : ℝ) / K ≤ r := by
      have : (((X / K : ℕ) : ℝ) + 1) ≤ r := by exact_mod_cast hrK
      linarith
    exact (Real.rpow_le_rpow (by positivity) this hα.le).trans hqα.le
  · intro n hn
    simp only [Finset.mem_filter, Finset.mem_range] at hn
    obtain ⟨hnX, h2, hnS⟩ := hn
    refine ⟨by omega, by omega, fun hd => hnS ?_⟩
    have hnX' : (n : ℝ) ≤ X := by exact_mod_cast (by omega : n ≤ X)
    have hnK : (n : ℝ) / K ≤ X / K := div_le_div_of_nonneg_right hnX' hK0.le
    exact decompAny_mono (by norm_num) (by exact_mod_cast hK) (hsm (by omega))
      (Real.rpow_le_rpow (by positivity) hnK hα.le)
      (by show (n : ℝ) / K ≤ ((X / K + 1 : ℕ) : ℝ); push_cast; linarith) hd

/-- **Shparlinski's Theorem 2, from Balog–Sárközy alone.** Let the window count be at least
ρ(X) > 0 for large X, s monotone, and (X + s(X)²)(log X)²/ρ(X) = o(X). Then almost all n have a
decomposition with A = K, p ≥ s(n), q ≥ (n/K)^α, r ≥ n/K. -/
theorem shparlinski_density {c c₁ : ℝ} (BS : HypBalogSarkozy c c₁) (hc : 0 ≤ c) (hc₁ : 0 < c₁)
    {α : ℝ} (hα : 0 < α) {K : ℕ} (hK : 2 ≤ K) (ρ s : ℕ → ℝ) (hsm : Monotone s)
    (hin : ∀ᶠ X : ℕ in atTop, ρ X ≤ (window α K X).card) (hρ : ∀ᶠ X : ℕ in atTop, 0 < ρ X)
    (hE : Tendsto (fun X : ℕ => ((X : ℝ) + s X ^ 2) * Real.log X ^ 2 / ρ X / ((X : ℝ) + 1))
      atTop (nhds 0)) :
    ShpSet α K s ∈ EssLimits.densityOne := by
  apply density_of_blocks
  set J : ℕ := K * K + K + 1
  have hJ0 : (0 : ℝ) < J := by positivity
  set C : ℝ := 2 * (J : ℝ) ^ 2 * (c + 1 / c₁ ^ 2)
  set f := fun X : ℕ => ((X : ℝ) + s X ^ 2) * Real.log X ^ 2 / ρ X / ((X : ℝ) + 1)
  have hsmall : ∀ᶠ X : ℕ in atTop, f X < 1 / (4 * J) :=
    (tendsto_order.mp hE).2 _ (by positivity)
  have hup : ∀ᶠ X : ℕ in atTop, (blk (ShpSet α K s) X : ℝ) / ((X : ℝ) + 1) ≤ C * f X := by
    filter_upwards [hin, hρ, hsmall, Filter.eventually_ge_atTop 3] with X hin hρ hsm3 hX3
    have hX1 : (3 : ℝ) ≤ X := by exact_mod_cast hX3
    have hlog : 1 ≤ Real.log X := by
      rw [Real.le_log_iff_exp_le (by linarith)]
      have := Real.exp_one_lt_d9; linarith
    have hlog2 : 1 ≤ Real.log X ^ 2 := by nlinarith
    -- ρ > 2J
    have hnum : ((X : ℝ) + 1) / 2 ≤ ((X : ℝ) + s X ^ 2) * Real.log X ^ 2 := by
      have : (X : ℝ) ≤ ((X : ℝ) + s X ^ 2) * Real.log X ^ 2 := by nlinarith [sq_nonneg (s X)]
      linarith
    have hρJ : 2 * (J : ℝ) ≤ ρ X := by
      simp only [f] at hsm3
      rw [div_div, div_lt_div_iff₀ (by positivity) (by positivity)] at hsm3
      nlinarith
    -- ⌊w/J⌋ ≥ ρ/(2J)
    set w := (window α K X).card
    have hfl : ρ X / (2 * J) ≤ ((w / J : ℕ) : ℝ) := by
      have h : w < J * (w / J + 1) := Nat.lt_mul_div_succ w (by omega)
      have h' : (w : ℝ) < J * (((w / J : ℕ) : ℝ) + 1) := by exact_mod_cast h
      rw [div_le_iff₀ (by positivity)]
      nlinarith
    have hfl0 : 0 < ((w / J : ℕ) : ℝ) := lt_of_lt_of_le (by positivity) hfl
    have hb := blk_shp_le BS hc₁ hα hK hsm (X := X) (by omega)
    have hM : max (c * X * Real.log X ^ 2) (s X ^ 2 * Real.log X ^ 2 / c₁ ^ 2) ≤
        (c + 1 / c₁ ^ 2) * (((X : ℝ) + s X ^ 2) * Real.log X ^ 2) := by
      have ha : 0 ≤ c * X * Real.log X ^ 2 := by positivity
      have hb' : 0 ≤ s X ^ 2 * Real.log X ^ 2 / c₁ ^ 2 := by positivity
      refine (max_le_add_of_nonneg ha hb').trans ?_
      have e : s X ^ 2 * Real.log X ^ 2 / c₁ ^ 2 = 1 / c₁ ^ 2 * (s X ^ 2 * Real.log X ^ 2) := by
        ring
      rw [e]
      have hl0 : 0 ≤ Real.log X ^ 2 := by positivity
      have h1 : c * X * Real.log X ^ 2 ≤ c * (((X : ℝ) + s X ^ 2) * Real.log X ^ 2) := by
        rw [mul_assoc]
        apply mul_le_mul_of_nonneg_left _ hc
        nlinarith [sq_nonneg (s X)]
      have h2 : 1 / c₁ ^ 2 * (s X ^ 2 * Real.log X ^ 2) ≤
          1 / c₁ ^ 2 * (((X : ℝ) + s X ^ 2) * Real.log X ^ 2) := by
        apply mul_le_mul_of_nonneg_left _ (by positivity)
        nlinarith
      nlinarith
    -- blk ≤ J·M/⌊w/J⌋ ≤ 2J²·M/ρ
    have hJc : ((K * K + K + 1 : ℕ) : ℝ) = J := rfl
    rw [hJc] at hb
    have hblk : (blk (ShpSet α K s) X : ℝ) ≤ C * (((X : ℝ) + s X ^ 2) * Real.log X ^ 2) / ρ X := by
      have h1 : (blk (ShpSet α K s) X : ℝ) * (ρ X / (2 * J)) ≤
          J * ((c + 1 / c₁ ^ 2) * (((X : ℝ) + s X ^ 2) * Real.log X ^ 2)) :=
        (mul_le_mul_of_nonneg_left hfl (by positivity)).trans
          (hb.trans (mul_le_mul_of_nonneg_left hM hJ0.le))
      rw [le_div_iff₀ hρ]
      have : (blk (ShpSet α K s) X : ℝ) * ρ X = 2 * J * ((blk (ShpSet α K s) X : ℝ) *
          (ρ X / (2 * J))) := by field_simp
      rw [this]
      simp only [C]
      nlinarith [h1]
    simp only [f]
    rw [div_le_iff₀ (by positivity)]
    calc (blk (ShpSet α K s) X : ℝ) ≤ C * (((X : ℝ) + s X ^ 2) * Real.log X ^ 2) / ρ X := hblk
      _ = C * (((X : ℝ) + s X ^ 2) * Real.log X ^ 2 / ρ X / ((X : ℝ) + 1)) * ((X : ℝ) + 1) := by
        field_simp
  have hC := hE.const_mul C
  rw [mul_zero] at hC
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hC
    (Filter.Eventually.of_forall fun X => by positivity) hup

/-- **The μ\* consequence**: under the hypotheses of `shparlinski_density` and s ≥ 0, almost all n
satisfy μ\*(n) ≥ min{(n/K)·s(n)/4, (n/K)^{1+α}, (n/K)²/4}, the `gbound` at these sizes. -/
theorem shparlinski_mu {c c₁ : ℝ} (BS : HypBalogSarkozy c c₁) (hc : 0 ≤ c) (hc₁ : 0 < c₁)
    {α : ℝ} (hα : 0 < α) {K : ℕ} (hK : 2 ≤ K) (ρ s : ℕ → ℝ) (hsm : Monotone s)
    (hs0 : ∀ n, 0 ≤ s n)
    (hin : ∀ᶠ X : ℕ in atTop, ρ X ≤ (window α K X).card) (hρ : ∀ᶠ X : ℕ in atTop, 0 < ρ X)
    (hE : Tendsto (fun X : ℕ => ((X : ℝ) + s X ^ 2) * Real.log X ^ 2 / ρ X / ((X : ℝ) + 1))
      atTop (nhds 0)) :
    ∀ᶠ n : ℕ in EssLimits.densityOne,
      gbound K (s n) (((n : ℝ) / K) ^ α) ((n : ℝ) / K) n ≤ Part0Mu.muStar n := by
  filter_upwards [shparlinski_density BS hc hc₁ hα hK ρ s hsm hin hρ hE] with n hn
  exact mu_ge_any (by exact_mod_cast (by omega : 1 ≤ K)) (hs0 n) (by positivity) (by positivity) hn

/-! ## Shparlinski's Theorem 2 in exponent form -/

open ExpoRungs EssLimits NTGadgetsExpo in
/-- **The window input at strength (α, B, k)**: for large X, at least B·X/(log X)^k primes
r ∈ (X/K, X/4] have an odd prime q ∣ r − 1 with q > r^α. Shparlinski's hypothesis is k = 1. -/
def WindowInput (α : ℝ) (K : ℕ) (B : ℝ) (k : ℕ) : Prop :=
  ∀ᶠ X : ℕ in atTop, B * X / Real.log X ^ k ≤ (window α K X).card

theorem exc_tendsto2 {B γ : ℝ} (hB : 0 < B) (hγ0 : 0 < γ) (hγ1 : γ < 1) (k : ℕ) :
    Tendsto (fun x : ℕ => ((x : ℝ) + ((x : ℝ) ^ γ) ^ 2) * Real.log x ^ 2 /
      (B * x / Real.log x ^ k) / ((x : ℝ) + 1)) atTop (nhds 0) := by
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds
    (NTGadgetsExpo.exc_tendsto hB hγ0 hγ1 k) ?_ ?_
  · filter_upwards [eventually_ge_atTop 2] with x hx
    have hx1 : (1 : ℝ) ≤ x := by exact_mod_cast (by omega : 1 ≤ x)
    have : (0 : ℝ) ≤ (x : ℝ) ^ γ := Real.rpow_nonneg (by positivity) γ
    have hl : 0 ≤ Real.log x := Real.log_nonneg hx1
    positivity
  · filter_upwards [eventually_ge_atTop 3] with x hx
    have hx3 : (3 : ℝ) ≤ x := by exact_mod_cast hx
    have hlog : 1 ≤ Real.log x := by
      rw [Real.le_log_iff_exp_le (by linarith)]
      have := Real.exp_one_lt_d9; linarith
    have hden : 0 < B * x / Real.log x ^ k := by positivity
    have : (0 : ℝ) ≤ (x : ℝ) ^ γ := Real.rpow_nonneg (by positivity) γ
    have hnum : ((x : ℝ) + ((x : ℝ) ^ γ) ^ 2) * Real.log x ^ 2 ≤
        Real.log x ^ 3 * ((x : ℝ) + ((x : ℝ) ^ γ) ^ 2) := by
      have h23 : Real.log x ^ 2 ≤ Real.log x ^ 3 := by
        have := pow_le_pow_right₀ hlog (show 2 ≤ 3 by norm_num); exact this
      have : 0 ≤ (x : ℝ) + ((x : ℝ) ^ γ) ^ 2 := by positivity
      nlinarith
    gcongr

open ExpoRungs EssLimits NTGadgetsExpo in
/-- **Shparlinski's Theorem 2, exponent form, from Balog–Sárközy alone**: the window input at
strength (α, B, k) gives AA-exp ≥ (1 + γ)/2 for every 0 < γ ≤ α with γ < 1. -/
theorem aa_expo_shp {c c₁ : ℝ} (BS : HypBalogSarkozy c c₁) (hc : 0 ≤ c) (hc₁ : 0 < c₁)
    {α B γ : ℝ} {K k : ℕ} (hK : 2 ≤ K) (hB : 0 < B) (hγ0 : 0 < γ) (hγα : γ ≤ α) (hγ1 : γ < 1)
    (hin : WindowInput α K B k) :
    EssLiminfGe {n | 6 ≤ n} LimitForms.expo ((1 + γ) / 2) := by
  have hα : 0 < α := by linarith
  have hsm : Monotone (fun n : ℕ => (n : ℝ) ^ γ) := fun a b hab =>
    Real.rpow_le_rpow (by positivity) (by exact_mod_cast hab) hγ0.le
  have hρ : ∀ᶠ X : ℕ in atTop, 0 < B * X / Real.log X ^ k := by
    filter_upwards [eventually_ge_atTop 2] with X hX
    have hX1 : (1 : ℝ) < X := by exact_mod_cast (by omega : 1 < X)
    have := Real.log_pos hX1
    have : (0 : ℝ) < X := by linarith
    positivity
  have hb := shparlinski_mu BS hc hc₁ hα hK (fun X : ℕ => B * X / Real.log X ^ k)
    (fun n : ℕ => (n : ℝ) ^ γ) hsm (fun n => Real.rpow_nonneg (by positivity) γ) hin hρ
    (exc_tendsto2 hB hγ0 hγ1 k)
  set A : ℝ := (K : ℝ)
  have hA : 1 ≤ A := by simp only [A]; exact_mod_cast (by omega : 1 ≤ K)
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

open ExpoRungs EssLimits NTGadgetsExpo in
/-- **Baker–Harman–Li row, from Balog–Sárközy**: the window input at α = 0.679, k = 1. -/
theorem row_baker_harman_li_shp {c c₁ : ℝ} (BS : HypBalogSarkozy c c₁) (hc : 0 ≤ c)
    (hc₁ : 0 < c₁) {K : ℕ} (hK : 2 ≤ K) {B : ℝ} (hB : 0 < B) (hin : WindowInput 0.679 K B 1) :
    EssLiminfGe {n | 6 ≤ n} LimitForms.expo 0.8395 := by
  have := aa_expo_shp BS hc hc₁ hK hB (by norm_num) le_rfl (by norm_num) hin
  norm_num at this ⊢; exact this

open ExpoRungs EssLimits NTGadgetsExpo in
/-- **AA-exp = 1, from Balog–Sárközy**, when the window input holds at every α < 1 (Elliott–
Halberstam via Baker–Harman's method, the claimed PD(1) law, or Bhargava's count). -/
theorem aa_ess_lim_one_shp {c c₁ : ℝ} (BS : HypBalogSarkozy c c₁) (hc : 0 ≤ c) (hc₁ : 0 < c₁)
    {k : ℕ} (hin : ∀ α : ℝ, α < 1 → ∃ K : ℕ, ∃ B : ℝ, 2 ≤ K ∧ 0 < B ∧ WindowInput α K B k) :
    EssLiminfGe {n | 6 ≤ n} LimitForms.expo 1 := by
  intro c' hc'
  set γ := max (1 / 2) (2 * c' - 1 + (1 - c')) with hγ
  have hγ0 : 0 < γ := lt_of_lt_of_le (by norm_num) (le_max_left _ _)
  have hγ1 : γ < 1 := max_lt (by norm_num) (by linarith)
  obtain ⟨K, B, hK, hB, h⟩ := hin γ hγ1
  have hc2 : c' < (1 + γ) / 2 := by
    have : 2 * c' - 1 + (1 - c') ≤ γ := le_max_right _ _
    linarith
  exact aa_expo_shp BS hc hc₁ hK hB hγ0 le_rfl hγ1 h c' hc2

end NTShparlinski
