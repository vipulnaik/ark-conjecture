import ExpoRungs

/-!
# Number-theoretic gadgets: from a parametrised arithmetic input to the μ\* bound

`arithmetic-of-density.md` §3.6 lists the rungs n^{1+θ} with the number theory behind each.
`ExpoRungs` bundles a rung as one named hypothesis, `HypRung θ L`: arithmetic and combinatorics
together. This file separates the three layers, so that a new arithmetic input can be plugged in
without touching the rest.

1. **The arithmetic inputs**, stated in number-theory language with their strength as a parameter
   (definitions, not hypotheses):
   * `ShiftedPrimeInput α B k`: #{r ≤ z prime : r − 1 has a prime factor > r^α} ≥ B·z/(log z)^k
     for all large z. Shparlinski's form is k = 1. Instances, with their status
     (`arithmetic-of-density.md` §3.6, `shparlinski-constants.md` §1): Baker–Harman α = 0.677,
     Li α = 0.679 (unconditional, B unspecified); every α < 1 from Elliott–Halberstam, from the
     claimed PD(1) law (with B = 1 − ρ(1/α), ρ Dickman's function) or from Bhargava's count, the
     last two unrefereed; k > 1 is the thinner bounded-cofactor input of `shparlinski-constants.md`
     §4 (Result A).
   * `LinnikInput L C`: every progression a mod m with gcd(a, m) = 1 contains a prime ≤ C·m^L.
     Instances: L = 1 + ε for every ε (Chowla's conjecture, in BBKN's form), L = 2 + ε (ERH).
2. **The gadgets**, named hypotheses for the combinatorial or sieve step that turns an input into
   decompositions n = F·p + r (`ExpoRungs.Decomp`):
   * `HypShparlinskiGadget`, the almost-all gadget: Shparlinski's Theorem 2 argument, with the
     Balog–Sárközy transfer (his Lemma 7) and the coherence conditions. From the input at
     (α, B, k) and any γ ≤ α, γ < 1, all but C·x^{max(0, 2γ−1)}·(log x)^{k+3} + C integers n ≤ x
     have a decomposition with p, q ≥ c·n^γ.
   * `HypLinnikGadget`, the all-large gadget, in our parametrisation of BBKN's Theorem 1.4: from
     `LinnikInput L C`, every large n has a decomposition with p, q ≥ c·n^{1/(2L)}. BBKN state
     L = 1 + ε (Chowla) and L = 2 + ε (ERH); the general-L form interpolates them and should be
     checked against their proof. Bombieri–Vinogradov is not of Linnik form: its rung, θ = 1/4
     (Shparlinski's Theorem 1), stays `ExpoRungs.row_unconditional`.
3. **The mechanism, proved here:**
   * `mu_ge_S`: a decomposition with p, q ≥ s gives μ\*(n) ≥ (n/A)·s/4 for any size s ≤ n/A, so a
     polylog loss in s, e.g. s = c·n^θ/(log n)^j, passes through unchanged;
   * `densityOne_of_pow`: an exceptional count C·x^e·(log x)^k + C with e < 1 is density zero;
   * `aa_mu_bound`, `aa_expo`, `aa_ess_lim_one`: the input and the gadget give μ\*(n) ≥ c'·n^{1+γ}
     for almost all n, AA-exp ≥ (1 + γ)/2, and AA-exp = 1 when every α < 1 is available;
   * `al_mu_bound`, `al_expo`, `al_expo_chowla`: the input and the gadget give μ\*(n) ≥
     c'·n^{1 + 1/(2L)} for all large n, AL-exp ≥ (1 + 1/(2L))/2, hence AL-exp ≥ 3/4 under Chowla.
-/

open Filter Real

namespace NTGadgets

open ExpoRungs EssLimits BCG

/-! ## The combinatorial interface, with a size function -/

/-- A decomposition of n with constant A and size s: as `ExpoRungs.Decomp`, with p, q ≥ s in place
of p, q ≥ n^θ/A. -/
def DecompS (A s : ℝ) (n : ℕ) : Prop :=
  ∃ F p q r : ℕ, 2 ≤ F ∧ p.Prime ∧ q.Prime ∧ r.Prime ∧ q % 2 = 1 ∧ q ∣ r - 1 ∧ ¬ r ∣ p - 1 ∧
    ¬ r ∣ F ∧ n = F * p + r ∧ (n : ℝ) / A ≤ F * p ∧ (n : ℝ) / A ≤ r ∧ s ≤ p ∧ s ≤ q

theorem DecompS.mono {A s t : ℝ} {n : ℕ} (hts : t ≤ s) (h : DecompS A s n) : DecompS A t n := by
  obtain ⟨F, p, q, r, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13⟩ := h
  exact ⟨F, p, q, r, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, hts.trans h12, hts.trans h13⟩

/-- **A decomposition with p, q ≥ s gives μ\*(n) ≥ (n/A)·s/4**, for any 0 ≤ s ≤ n/A. -/
theorem mu_ge_S {n : ℕ} {A s : ℝ} (hA : 1 ≤ A) (hs0 : 0 ≤ s) (hsn : s ≤ n / A)
    (h : DecompS A s n) : (n : ℝ) / A * s / 4 ≤ Part0Mu.muStar n := by
  obtain ⟨F, p, q, r, hF, hp, hq, hr, hqo, hqr, hrp, hrF, hnd, hFp, hrn, hpn, hqn⟩ := h
  have : Fact p.Prime := ⟨hp⟩
  have : Fact r.Prime := ⟨hr⟩
  have : Fact (1 < F) := ⟨by omega⟩
  obtain ⟨X, _, _, G, hX, ⟨ch⟩, horb⟩ := PartEF.partE_F_exists (F := F) (r := r) p q 1
    one_ne_zero hq hqo hqr (by rwa [pow_one]) hrF
  have hX2 : 2 ≤ Fintype.card X := by rw [hX]; have := hr.two_le; nlinarith
  have hmu := PartEMu.mu_ge G hp hq ch hX2 horb
  rw [hX, pow_one, ← hnd] at hmu
  set b : ℝ := (n : ℝ) / A * s / 4 with hb
  have hA0 : 0 < A := by linarith
  have hnA : 0 ≤ (n : ℝ) / A := by positivity
  have hb2 : b ≤ (n / A) * (n / A) / 4 := by
    rw [hb]; nlinarith [mul_le_mul_of_nonneg_left hsn hnA]
  have hp2 : (2 : ℝ) ≤ p := by exact_mod_cast hp.two_le
  have hr2 : (2 : ℝ) ≤ r := by exact_mod_cast hr.two_le
  have hF2 : (2 : ℝ) ≤ F := by exact_mod_cast hF
  have hq1 : (1 : ℝ) ≤ q := by exact_mod_cast hq.one_lt.le
  have key : ∀ y ∈ (SigmaHalf.cfg p q F p r).parts.flatMap E6.CPart.safeTerms ++
      E6.crossN (SigmaHalf.cfg p q F p r).sizes, ⌈b⌉₊ ≤ y := by
    intro y hy
    apply Nat.ceil_le.mpr
    have hF2' : 2 ≤ F := hF
    simp only [SigmaHalf.cfg, E6.Config.sizes, List.map, E6.CPart.sizeC, List.flatMap_cons,
      List.flatMap_nil, E6.CPart.safeTerms, E6.CPart.toPart, E5Assembly.Part.terms, hF2', ite_true,
      E6.crossN, List.append_nil, List.mem_append, List.mem_cons, List.mem_singleton,
      List.not_mem_nil, or_false, List.map_nil] at hy
    have e1 : (n : ℝ) / A * s ≤ F * p * p := by nlinarith [mul_le_mul hFp hpn hs0 (by positivity)]
    rcases hy with ((hy | hy) | hy) | hy
    · -- F·C(p,2)
      subst hy
      have h2 := two_pairs_real p hp.one_lt.le
      have hpp : (p : ℝ) / 2 ≤ p - 1 := by linarith
      push_cast
      have : (F : ℝ) * ArkCore.pairs p = F * p * (p - 1) / 2 := by rw [mul_assoc, h2]; ring
      rw [this, hb]
      nlinarith [mul_le_mul_of_nonneg_left hpp (by positivity : (0 : ℝ) ≤ F * p)]
    · -- the within-class cross term, F·p² or (F/2)·p²
      subst hy
      split_ifs with hodd
      · push_cast; rw [hb]; nlinarith
      · have h4 : (F : ℝ) ≤ 4 * ((F / 2 : ℕ) : ℝ) := by
          have : F ≤ 4 * (F / 2) := by omega
          exact_mod_cast this
        push_cast; rw [hb]
        have : (0 : ℝ) ≤ p * p := by positivity
        nlinarith [mul_le_mul_of_nonneg_right h4 this]
    · -- the foreign orbital orb(r, q)
      subst hy
      unfold ArkCore.orb
      have hqo' : ¬ q % 2 = 0 := by omega
      simp only [hqo', Bool.false_eq_true, false_or, if_false]
      rw [Nat.cast_min]
      apply le_min
      · push_cast; rw [hb]; nlinarith [mul_le_mul hrn hqn hs0 (by positivity)]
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

/-- **The power-size case**: p, q ≥ c·n^θ gives μ\*(n) ≥ min(c, 1/A)/(4A)·n^{1+θ}. -/
theorem mu_ge_pow {n : ℕ} {A c θ : ℝ} (hA : 1 ≤ A) (hc : 0 < c) (hθ0 : 0 ≤ θ) (hθ1 : θ ≤ 1)
    (hn : 1 ≤ n) (h : DecompS A (c * (n : ℝ) ^ θ) n) :
    min c A⁻¹ / (4 * A) * (n : ℝ) ^ (1 + θ) ≤ Part0Mu.muStar n := by
  have hn1 : (1 : ℝ) ≤ n := by exact_mod_cast hn
  have hn0 : (0 : ℝ) < n := by linarith
  have hA0 : 0 < A := by linarith
  have hθn : (n : ℝ) ^ θ ≤ n := ExpoRungs.rpow_le_self hn1 hθ1
  have hθ0' : 0 ≤ (n : ℝ) ^ θ := Real.rpow_nonneg hn0.le θ
  set m := min c A⁻¹
  have hm0 : 0 < m := lt_min hc (inv_pos.mpr hA0)
  set s := m * (n : ℝ) ^ θ
  have hs0 : 0 ≤ s := by positivity
  have hsn : s ≤ n / A := by
    have : m ≤ A⁻¹ := min_le_right _ _
    calc s ≤ A⁻¹ * n := mul_le_mul this hθn hθ0' (by positivity)
      _ = n / A := by ring
  have hsc : s ≤ c * (n : ℝ) ^ θ := mul_le_mul_of_nonneg_right (min_le_left _ _) hθ0'
  have := mu_ge_S hA hs0 hsn (h.mono hsc)
  have hsplit : (n : ℝ) ^ (1 + θ) = n * n ^ θ := by rw [Real.rpow_add hn0, Real.rpow_one]
  calc m / (4 * A) * (n : ℝ) ^ (1 + θ) = (n : ℝ) / A * s / 4 := by
        rw [hsplit]; field_simp; ring
    _ ≤ _ := this

/-- A power-size decomposition is an `ExpoRungs.Decomp`, with constant max A c⁻¹. -/
theorem decomp_of_pow {n : ℕ} {A c θ : ℝ} (hA : 1 ≤ A) (hc : 0 < c)
    (h : DecompS A (c * (n : ℝ) ^ θ) n) : Decomp θ (max A c⁻¹) n := by
  obtain ⟨F, p, q, r, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13⟩ := h
  have hA0 : 0 < A := by linarith
  have hM : 0 < max A c⁻¹ := lt_of_lt_of_le hA0 (le_max_left _ _)
  have hn0 : (0 : ℝ) ≤ n := by positivity
  have hθ0 : 0 ≤ (n : ℝ) ^ θ := Real.rpow_nonneg hn0 θ
  have hdivA : (n : ℝ) / max A c⁻¹ ≤ n / A :=
    div_le_div_of_nonneg_left hn0 hA0 (le_max_left _ _)
  have hdivc : (n : ℝ) ^ θ / max A c⁻¹ ≤ c * n ^ θ := by
    rw [div_le_iff₀ hM]
    have : 1 ≤ c * max A c⁻¹ := by
      calc (1 : ℝ) = c * c⁻¹ := (mul_inv_cancel₀ hc.ne').symm
        _ ≤ c * max A c⁻¹ := mul_le_mul_of_nonneg_left (le_max_right _ _) hc.le
    nlinarith
  exact ⟨F, p, q, r, h1, h2, h3, h4, h5, h6, h7, h8, h9, hdivA.trans h10, hdivA.trans h11,
    hdivc.trans h12, hdivc.trans h13⟩

/-- Power-size decompositions along L give the rung `HypRung θ L`. -/
theorem rung_of_pow {L : Filter ℕ} {A c θ : ℝ} (hA : 1 ≤ A) (hc : 0 < c)
    (h : ∀ᶠ n : ℕ in L, DecompS A (c * (n : ℝ) ^ θ) n) : HypRung θ L :=
  ⟨⟨max A c⁻¹, hA.trans (le_max_left _ _), h.mono fun _ hn => decomp_of_pow hA hc hn⟩⟩

/-- Rungs are monotone in θ along any filter below `atTop`. -/
theorem rung_mono {L : Filter ℕ} (hL : L ≤ atTop) {θ θ' : ℝ} (hθ : θ ≤ θ') (H : HypRung θ' L) :
    HypRung θ L := by
  obtain ⟨A, hA, hD⟩ := H.ex
  refine ⟨⟨A, hA, ?_⟩⟩
  filter_upwards [hD, hL (eventually_ge_atTop 1)] with n hn hn1
  obtain ⟨F, p, q, r, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13⟩ := hn
  have hn1' : (1 : ℝ) ≤ n := by exact_mod_cast hn1
  have hpow : (n : ℝ) ^ θ ≤ n ^ θ' := Real.rpow_le_rpow_of_exponent_le hn1' hθ
  have hA0 : 0 < A := by linarith
  have : (n : ℝ) ^ θ / A ≤ n ^ θ' / A := div_le_div_of_nonneg_right hpow hA0.le
  exact ⟨F, p, q, r, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, this.trans h12, this.trans h13⟩

/-! ## Exceptional sets of size x^e·(log x)^k, e < 1, have density zero -/

theorem tendsto_pow_log_div {e : ℝ} (he : e < 1) (k : ℕ) :
    Tendsto (fun x : ℕ => (x : ℝ) ^ e * Real.log x ^ k / ((x : ℝ) + 1)) atTop (nhds 0) := by
  have hs : 0 < 1 - e := by linarith
  have hlo := isLittleO_log_rpow_rpow_atTop (k : ℝ) hs
  have ht : Tendsto (fun x : ℝ => Real.log x ^ (k : ℝ) / x ^ (1 - e)) atTop (nhds 0) :=
    hlo.tendsto_div_nhds_zero
  have ht' := ht.comp tendsto_natCast_atTop_atTop
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds ht' ?_ ?_
  · filter_upwards [eventually_ge_atTop 1] with x hx
    have hx1 : (1 : ℝ) ≤ x := by exact_mod_cast hx
    have : 0 ≤ Real.log x := Real.log_nonneg hx1
    positivity
  · filter_upwards [eventually_ge_atTop 1] with x hx
    have hx1 : (1 : ℝ) ≤ x := by exact_mod_cast hx
    have hx0 : (0 : ℝ) < x := by linarith
    have hl : 0 ≤ Real.log x := Real.log_nonneg hx1
    simp only [Function.comp, Real.rpow_natCast]
    have hpos : 0 < (x : ℝ) ^ (1 - e) := Real.rpow_pos_of_pos hx0 _
    have hsplit : (x : ℝ) ^ e * (x : ℝ) ^ (1 - e) = x := by
      rw [← Real.rpow_add hx0]; simp
    rw [div_le_div_iff₀ (by linarith) hpos]
    have hlk : 0 ≤ Real.log x ^ k := pow_nonneg hl k
    calc (x : ℝ) ^ e * Real.log x ^ k * x ^ (1 - e)
          = Real.log x ^ k * ((x : ℝ) ^ e * (x : ℝ) ^ (1 - e)) := by ring
      _ = Real.log x ^ k * x := by rw [hsplit]
      _ ≤ Real.log x ^ k * (x + 1) := mul_le_mul_of_nonneg_left (by linarith) hlk

/-- **An exceptional count C·x^e·(log x)^k + C with e < 1 has density zero.** -/
theorem densityOne_of_pow {s : Set ℕ} {e : ℝ} (he : e < 1) {k : ℕ} {C : ℝ}
    (hC : ∀ x : ℕ, (exc s x : ℝ) ≤ C * (x : ℝ) ^ e * Real.log x ^ k + C) : s ∈ densityOne := by
  show Tendsto (fun x : ℕ => (exc s x : ℝ) / (x + 1)) atTop (nhds 0)
  have h1 := (tendsto_pow_log_div he k).const_mul C
  have h2 : Tendsto (fun x : ℕ => C / ((x : ℝ) + 1)) atTop (nhds 0) := by
    have := tendsto_const_div_atTop_nhds_zero_nat C
    have h := (tendsto_add_atTop_iff_nat 1).mpr this
    refine h.congr (fun x => ?_); push_cast; ring_nf
  have h3 := h1.add h2
  rw [mul_zero, zero_add] at h3
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds h3
    (fun x => by positivity) (fun x => ?_)
  have hx : (0 : ℝ) < x + 1 := by positivity
  calc (exc s x : ℝ) / (x + 1) ≤ (C * (x : ℝ) ^ e * Real.log x ^ k + C) / (x + 1) :=
        div_le_div_of_nonneg_right (hC x) hx.le
    _ = C * ((x : ℝ) ^ e * Real.log x ^ k / ((x : ℝ) + 1)) + C / ((x : ℝ) + 1) := by ring

/-! ## The arithmetic inputs -/

/-- r − 1 has a prime factor larger than r^α. -/
def BigShift (α : ℝ) (r : ℕ) : Prop := ∃ q : ℕ, q.Prime ∧ q ∣ r - 1 ∧ (r : ℝ) ^ α < q

open Classical in
/-- #{r ≤ z : r prime, r − 1 has a prime factor > r^α}. -/
noncomputable def shiftCount (α : ℝ) (z : ℕ) : ℕ :=
  ((Finset.range (z + 1)).filter (fun r => r.Prime ∧ BigShift α r)).card

/-- **The shifted-prime input at strength (α, B, k)**: for all large z,
#{r ≤ z prime : P(r − 1) > r^α} ≥ B·z/(log z)^k. Shparlinski's hypothesis is k = 1. -/
def ShiftedPrimeInput (α B : ℝ) (k : ℕ) : Prop :=
  ∀ᶠ z : ℕ in atTop, B * z / Real.log z ^ k ≤ shiftCount α z

/-- **The Linnik input at strength (L, C)**: every progression a mod m with gcd(a, m) = 1
contains a prime at most C·m^L. -/
def LinnikInput (L C : ℝ) : Prop :=
  ∀ m a : ℕ, 1 ≤ m → Nat.Coprime a m → ∃ r : ℕ, r.Prime ∧ r % m = a % m ∧ (r : ℝ) ≤ C * (m : ℝ) ^ L

/-! ## The gadgets (named hypotheses) -/

/-- **Shparlinski's almost-all gadget** (his Theorem 2's argument: the Balog–Sárközy transfer,
his Lemma 7, with the coherence conditions r ∤ p − 1, r ∤ F that `shparlinski-constants.md` §9
notes he does not state). From the input at (α, B, k), for every 0 < γ ≤ α with γ < 1: all but
C·x^{max(0, 2γ−1)}·(log x)^{k+3} + C integers n ≤ x have a decomposition with p, q ≥ c·n^γ.
`shparlinski-constants.md` §1 (k = 1, with (log x)⁴) and §4 (Result A, general k). -/
structure HypShparlinskiGadget : Prop where
  out : ∀ (α B γ : ℝ) (k : ℕ), 0 < B → 0 < γ → γ ≤ α → γ < 1 → ShiftedPrimeInput α B k →
    ∃ A c C : ℝ, 1 ≤ A ∧ 0 < c ∧ ∀ x : ℕ,
      (exc {n | DecompS A (c * (n : ℝ) ^ γ) n} x : ℝ) ≤
        C * (x : ℝ) ^ (max 0 (2 * γ - 1)) * Real.log x ^ (k + 3) + C

/-- **The all-large gadget**, in our parametrisation of BBKN's Theorem 1.4: from the Linnik input
at (L, C), every large n has a decomposition with p, q ≥ c·n^{1/(2L)}. BBKN prove the instances
L = 1 + ε (Chowla) and L = 2 + ε (ERH); the general-L interpolation is to be checked against their
proof. -/
structure HypLinnikGadget : Prop where
  out : ∀ L C : ℝ, 1 ≤ L → LinnikInput L C →
    ∃ A c : ℝ, 1 ≤ A ∧ 0 < c ∧ ∀ᶠ n : ℕ in atTop, DecompS A (c * (n : ℝ) ^ (1 / (2 * L))) n

/-! ## The mechanism: almost all n -/

theorem aa_eventually (G : HypShparlinskiGadget) {α B γ : ℝ} {k : ℕ} (hB : 0 < B) (hγ : 0 < γ)
    (hγα : γ ≤ α) (hγ1 : γ < 1) (hin : ShiftedPrimeInput α B k) :
    ∃ A c : ℝ, 1 ≤ A ∧ 0 < c ∧ ∀ᶠ n : ℕ in densityOne, DecompS A (c * (n : ℝ) ^ γ) n := by
  obtain ⟨A, c, C, hA, hc, hexc⟩ := G.out α B γ k hB hγ hγα hγ1 hin
  have he : max 0 (2 * γ - 1) < 1 := max_lt (by norm_num) (by linarith)
  exact ⟨A, c, hA, hc, densityOne_of_pow he hexc⟩

/-- **The almost-all bound with constants**: μ\*(n) ≥ c'·n^{1+γ} for almost all n. -/
theorem aa_mu_bound (G : HypShparlinskiGadget) {α B γ : ℝ} {k : ℕ} (hB : 0 < B) (hγ : 0 < γ)
    (hγα : γ ≤ α) (hγ1 : γ < 1) (hin : ShiftedPrimeInput α B k) :
    ∃ c' : ℝ, 0 < c' ∧ ∀ᶠ n : ℕ in densityOne, c' * (n : ℝ) ^ (1 + γ) ≤ Part0Mu.muStar n := by
  obtain ⟨A, c, hA, hc, hD⟩ := aa_eventually G hB hγ hγα hγ1 hin
  have hA0 : 0 < A := by linarith
  refine ⟨min c A⁻¹ / (4 * A), by have := lt_min hc (inv_pos.mpr hA0); positivity, ?_⟩
  filter_upwards [hD, densityOne_le_atTop (eventually_ge_atTop 1)] with n hn hn1
  exact mu_ge_pow hA hc hγ.le hγ1.le hn1 hn

/-- **AA-exp ≥ (1 + γ)/2** from the input at strength α ≥ γ and the gadget. -/
theorem aa_expo (G : HypShparlinskiGadget) {α B γ : ℝ} {k : ℕ} (hB : 0 < B) (hγ : 0 < γ)
    (hγα : γ ≤ α) (hγ1 : γ < 1) (hin : ShiftedPrimeInput α B k) :
    EssLiminfGe {n | 6 ≤ n} LimitForms.expo ((1 + γ) / 2) := by
  obtain ⟨A, c, hA, hc, hD⟩ := aa_eventually G hB hγ hγα hγ1 hin
  exact ess_liminf_ge hγ.le hγ1.le (rung_of_pow hA hc hD)

/-- **AA-exp = 1** when the input holds at every strength α < 1 (Elliott–Halberstam, or the
claimed PD(1) law or Bhargava's count), at any fixed log-power k. -/
theorem aa_ess_lim_one (G : HypShparlinskiGadget) {k : ℕ}
    (hin : ∀ α : ℝ, α < 1 → ∃ B : ℝ, 0 < B ∧ ShiftedPrimeInput α B k) :
    EssLiminfGe {n | 6 ≤ n} LimitForms.expo 1 ∧
    EssUpperA.EssLimsupLe {n | 6 ≤ n} LimitForms.expo 1 := by
  apply ExpoRungs.ess_lim_one
  intro θ hθ0 hθ1
  set γ := max θ (1 / 2) with hγdef
  have hγ0 : 0 < γ := lt_of_lt_of_le (by norm_num) (le_max_right _ _)
  have hγ1 : γ < 1 := max_lt hθ1 (by norm_num)
  obtain ⟨B, hB, h⟩ := hin γ hγ1
  obtain ⟨A, c, hA, hc, hD⟩ := aa_eventually G hB hγ0 le_rfl hγ1 h
  exact rung_mono densityOne_le_atTop (le_max_left _ _) (rung_of_pow hA hc hD)

/-- **Baker–Harman with Li's exponent**: AA-exp ≥ 0.8395 from the input at α = 0.679 (k = 1). -/
theorem row_baker_harman_li (G : HypShparlinskiGadget) {B : ℝ} (hB : 0 < B)
    (hin : ShiftedPrimeInput 0.679 B 1) :
    EssLiminfGe {n | 6 ≤ n} LimitForms.expo 0.8395 := by
  have := aa_expo G hB (by norm_num) le_rfl (by norm_num) hin
  norm_num at this ⊢; exact this

/-! ## The mechanism: all large n -/

/-- **The all-large bound with constants**: μ\*(n) ≥ c'·n^{1 + 1/(2L)} for all large n. -/
theorem al_mu_bound (G : HypLinnikGadget) {L C : ℝ} (hL : 1 ≤ L) (hin : LinnikInput L C) :
    ∃ c' : ℝ, 0 < c' ∧ ∀ᶠ n : ℕ in atTop, c' * (n : ℝ) ^ (1 + 1 / (2 * L)) ≤ Part0Mu.muStar n := by
  obtain ⟨A, c, hA, hc, hD⟩ := G.out L C hL hin
  have hA0 : 0 < A := by linarith
  have hθ0 : 0 ≤ 1 / (2 * L) := by positivity
  have hθ1 : 1 / (2 * L) ≤ 1 := by rw [div_le_one (by linarith)]; linarith
  refine ⟨min c A⁻¹ / (4 * A), by have := lt_min hc (inv_pos.mpr hA0); positivity, ?_⟩
  filter_upwards [hD, eventually_ge_atTop 1] with n hn hn1
  exact mu_ge_pow hA hc hθ0 hθ1 hn1 hn

/-- **AL-exp ≥ (1 + 1/(2L))/2** from the Linnik input at strength L and the gadget. -/
theorem al_expo (G : HypLinnikGadget) {L C : ℝ} (hL : 1 ≤ L) (hin : LinnikInput L C) :
    LiminfGe {n | 6 ≤ n} LimitForms.expo ((1 + 1 / (2 * L)) / 2) := by
  obtain ⟨A, c, hA, hc, hD⟩ := G.out L C hL hin
  have hθ0 : 0 ≤ 1 / (2 * L) := by positivity
  have hθ1 : 1 / (2 * L) ≤ 1 := by rw [div_le_one (by linarith)]; linarith
  exact liminf_ge hθ0 hθ1 (rung_of_pow hA hc hD)

/-- **AL-exp ≥ 3/4 under Chowla**: the Linnik input at every L = 1 + ε. (ERH, L = 2 + ε, gives
5/8, which Shparlinski's Theorem 1 already reaches unconditionally.) -/
theorem al_expo_chowla (G : HypLinnikGadget)
    (hin : ∀ ε : ℝ, 0 < ε → ∃ C : ℝ, LinnikInput (1 + ε) C) :
    LiminfGe {n | 6 ≤ n} LimitForms.expo (3 / 4) := by
  intro c' hc'
  set ε : ℝ := 3 / 4 - c' with hε
  have hε0 : 0 < ε := by rw [hε]; linarith
  obtain ⟨C, h⟩ := hin ε hε0
  have hL : (1 : ℝ) ≤ 1 + ε := by linarith
  have h1 : (1 : ℝ) / 2 - ε / 2 ≤ 1 / (2 * (1 + ε)) := by
    rw [le_div_iff₀ (by positivity)]
    nlinarith [sq_nonneg ε]
  have hc'' : c' < (1 + 1 / (2 * (1 + ε))) / 2 := by linarith
  exact al_expo G hL h c' hc''

end NTGadgets
