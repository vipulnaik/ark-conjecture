import EssUpperAssembly

/-!
# `arithmetic-of-density.md` §4.6, Step 5: the escape set has density zero

`EssUpperAssembly.HypEscThin` proved, unconditionally: `Esc` has O(x/log x) members up
to x (`esc_thin`), so its complement has density one (`hypEscThin`). The ess lim sup
row then needs only `HypHuppert` (`ess_limsup_le'`), and ess lim δ = C_i needs only
`HypHuppert` and (BCG-AA) (`ess_lim'`).

**No Brun–Titchmarsh is needed.** In every pinned clause the free block lies in [0, R·g],
where g is the pinned block and R ≤ 21. Counting prime powers in [0, R·g] by Chebyshev
(`CoverDensity.esc_count`) gives O(g/log g) for each g. The pinned blocks form
geometric families, with P(k + 1) + 1 ≥ 2·P(k) (`fam_sum`): split at g = √x and sum.

* `Thin s`: s has O(x/log x) members up to x. It is closed under subsets, binary unions
  and finite indexed unions.
* `pp_count`: the prime powers are thin (from `CoverDensity.esc_count`).
* `famSet P R g`: the n = g(k, y) with `P k ≤ n` and y a prime power ≤ R·P k.
  `fam_thin` says it is thin whenever 2^k ≤ P k and 2·P k ≤ P (k + 1) + 1.
* `esc_sub`: `Esc` lies in `CoverDensity.Escape` together with 16·7·2 family sets.
-/

namespace EscCount
open Finset Real CoverDensity
open scoped Classical

/-! ## Thin sets -/

/-- `s` has O(x/log x) members up to x. -/
def Thin (s : Set ℕ) : Prop :=
  ∃ C : ℝ, ∀ x : ℕ, (#((range (x + 1)).filter (· ∈ s)) : ℝ) ≤ C * ((x : ℝ) / log x) + C

theorem xlog_nonneg (x : ℕ) : 0 ≤ (x : ℝ) / log x :=
  div_nonneg (by positivity) (Real.log_natCast_nonneg x)

theorem Thin.mono {s t : Set ℕ} (h : Thin t) (hst : s ⊆ t) : Thin s := by
  obtain ⟨C, hC⟩ := h
  refine ⟨C, fun x => le_trans ?_ (hC x)⟩
  exact_mod_cast card_le_card (fun n hn => by
    simp only [mem_filter] at hn ⊢; exact ⟨hn.1, hst hn.2⟩)

theorem Thin.union {s t : Set ℕ} (hs : Thin s) (ht : Thin t) : Thin (s ∪ t) := by
  obtain ⟨C1, h1⟩ := hs
  obtain ⟨C2, h2⟩ := ht
  refine ⟨C1 + C2, fun x => le_trans (b := (#((range (x + 1)).filter (· ∈ s)) : ℝ) +
    #((range (x + 1)).filter (· ∈ t))) ?_ ?_⟩
  · exact_mod_cast le_trans (card_le_card (fun n hn => by
      simp only [mem_filter, mem_union, Set.mem_union] at hn ⊢; tauto)) (card_union_le _ _)
  · have := h1 x; have := h2 x
    rw [add_mul]; linarith

theorem Thin.biUnion (I : Finset ℕ) (s : ℕ → Set ℕ) (h : ∀ i ∈ I, Thin (s i)) :
    Thin (⋃ i ∈ I, s i) := by
  induction I using Finset.induction_on with
  | empty => exact ⟨0, fun x => by simp⟩
  | insert a I ha ih =>
    have e : (⋃ i ∈ insert a I, s i) = s a ∪ ⋃ i ∈ I, s i := by
      ext n; simp
    rw [e]
    exact (h a (mem_insert_self _ _)).union (ih (fun i hi => h i (mem_insert_of_mem hi)))

/-! ## Prime powers -/

theorem pp_sub_escape (y : ℕ) : ppSet y ⊆ (range (y + 1)).filter Escape := by
  intro m hm
  simp only [ppSet, mem_filter, mem_range] at hm ⊢
  obtain ⟨hmy, p, b, hp, hb, rfl⟩ := hm
  exact ⟨hmy, Or.inr ⟨1, p, b, le_rfl, by norm_num, hp, hb, by ring⟩⟩

/-- **Prime powers up to y: O(y/log y)** (Chebyshev, through `esc_count`). -/
theorem pp_count : ∃ K : ℝ, 0 ≤ K ∧ ∀ y : ℕ, (#(ppSet y) : ℝ) ≤ K * ((y : ℝ) / log y) + K := by
  obtain ⟨C, hC⟩ := esc_count
  refine ⟨max C 0, le_max_right _ _, fun y => ?_⟩
  have h1 : (#(ppSet y) : ℝ) ≤ #((range (y + 1)).filter Escape) := by
    exact_mod_cast card_le_card (pp_sub_escape y)
  have h2 := hC y
  have : C * ((y : ℝ) / log y) ≤ max C 0 * ((y : ℝ) / log y) :=
    mul_le_mul_of_nonneg_right (le_max_left _ _) (xlog_nonneg y)
  linarith [le_max_left C 0]

theorem pp_card_le (y : ℕ) : #(ppSet y) ≤ y + 1 :=
  le_trans (card_filter_le _ _) (by simp)

theorem ppSet_mono {y z : ℕ} (h : y ≤ z) : ppSet y ⊆ ppSet z := by
  intro m hm
  simp only [ppSet, mem_filter, mem_range] at hm ⊢
  exact ⟨by omega, hm.2⟩

/-! ## Geometric families -/

section Fam
variable (P : ℕ → ℕ) (hge : ∀ k, 2 ^ k ≤ P k) (hgeo : ∀ k, 2 * P k ≤ P (k + 1) + 1)
include hge hgeo

theorem fam_mono (k : ℕ) : P k ≤ P (k + 1) := by
  have := hge k; have := hgeo k
  have : 1 ≤ 2 ^ k := Nat.one_le_two_pow
  omega

omit hge in
/-- Σ_{k < m} P k ≤ P m + m. -/
theorem fam_prefix (m : ℕ) : ∑ k ∈ range m, P k ≤ P m + m := by
  induction m with
  | zero => simp
  | succ m ih =>
    rw [sum_range_succ]
    have := hgeo m
    omega

omit hge in
/-- Σ over k ≤ L with P k ≤ x of P k is at most 2x + L + 1. -/
theorem fam_sum (x L : ℕ) :
    ∑ k ∈ (range (L + 1)).filter (fun k => P k ≤ x), P k ≤ 2 * x + L + 1 := by
  induction L with
  | zero =>
    rw [show (0 : ℕ) + 1 = 1 from rfl, range_one]
    by_cases h : P 0 ≤ x
    · simp only [filter_singleton, h, ↓reduceIte, sum_singleton]; omega
    · simp only [filter_singleton, h, ↓reduceIte, sum_empty]; omega
  | succ L ih =>
    rw [Finset.range_add_one, filter_insert]
    by_cases h : P (L + 1) ≤ x
    · simp only [h, ↓reduceIte]
      rw [sum_insert (by simp)]
      -- all earlier terms are at most the full prefix
      have hpre : ∑ k ∈ (range (L + 1)).filter (fun k => P k ≤ x), P k ≤
          ∑ k ∈ range (L + 1), P k := sum_le_sum_of_subset (filter_subset _ _)
      have := fam_prefix P hgeo (L + 1)
      omega
    · simp only [h, ↓reduceIte]; omega

omit hgeo in
/-- P k ≤ x forces k ≤ log₂ x. -/
theorem fam_index (x k : ℕ) (h : P k ≤ x) : k ≤ Nat.log 2 x :=
  Nat.le_log_of_pow_le (by norm_num) ((hge k).trans h)

end Fam

/-- The n = g(k, y) with `P k ≤ n` and `y` a prime power ≤ R·P k. -/
def famSet (P : ℕ → ℕ) (R : ℕ) (g : ℕ → ℕ → ℕ) : Set ℕ :=
  {n | ∃ k y, P k ≤ n ∧ y ∈ ppSet (R * P k) ∧ n = g k y}

theorem small_terms' {x : ℝ} (hx : 2 ≤ x) :
    (√x + 1) * (log x / log 2 + 1) ≤ 72 * (x / log x) := small_terms hx

/-- **A geometric family is thin.** -/
theorem fam_thin (P : ℕ → ℕ) (hge : ∀ k, 2 ^ k ≤ P k) (hgeo : ∀ k, 2 * P k ≤ P (k + 1) + 1)
    (R : ℕ) (hR : 1 ≤ R) (g : ℕ → ℕ → ℕ) : Thin (famSet P R g) := by
  obtain ⟨K, hK0, hK⟩ := pp_count
  -- the constant
  refine ⟨72 * (R + 1 + K) + 4 * K * R + 2 * K * R * 72 + 3 * (R + 2 + K) + 3, fun x => ?_⟩
  have hR1 : (1 : ℝ) ≤ R := by exact_mod_cast hR
  have hxl := xlog_nonneg x
  rcases Nat.lt_or_ge x 3 with hx3 | hx3
  · -- tiny x: at most x + 1 ≤ 3 members
    have : #((range (x + 1)).filter (· ∈ famSet P R g)) ≤ 3 :=
      le_trans (card_filter_le _ _) (by simp; omega)
    have h3 : (#((range (x + 1)).filter (· ∈ famSet P R g)) : ℝ) ≤ 3 := by exact_mod_cast this
    have : 0 ≤ (72 * (R + 1 + K) + 4 * K * R + 2 * K * R * 72 + 3 * (R + 2 + K) : ℝ) := by
      positivity
    nlinarith [mul_nonneg this hxl]
  set L := Nat.log 2 x
  set I := (range (L + 1)).filter (fun k => P k ≤ x)
  -- the count is at most the sum over k ∈ I of #ppSet(R·P k)
  have hsub : (range (x + 1)).filter (· ∈ famSet P R g) ⊆
      I.biUnion (fun k => (ppSet (R * P k)).image (g k)) := by
    intro n hn
    obtain ⟨hnx, hn2⟩ := mem_filter.mp hn
    have hnx := mem_range.mp hnx
    obtain ⟨k, y, hkn, hy, hn⟩ := hn2
    simp only [mem_biUnion, mem_image, I, mem_filter, mem_range]
    exact ⟨k, ⟨Nat.lt_succ_of_le (fam_index P hge x k (by omega)), by omega⟩,
      y, hy, hn.symm⟩
  have hcnt : (#((range (x + 1)).filter (· ∈ famSet P R g)) : ℝ) ≤
      ∑ k ∈ I, (#(ppSet (R * P k)) : ℝ) := by
    have := (card_le_card hsub).trans (card_biUnion_le.trans
      (sum_le_sum (fun k _ => card_image_le)))
    exact_mod_cast this
  have xR : (3 : ℝ) ≤ x := by exact_mod_cast hx3
  have hlx : 1 ≤ log (x : ℝ) := by
    rw [Real.le_log_iff_exp_le (by positivity)]
    exact le_trans (Real.exp_one_lt_d9.le.trans (by norm_num)) xR
  have hlx0 : 0 < log (x : ℝ) := by linarith
  have hsx : (0 : ℝ) ≤ √x := sqrt_nonneg _
  -- each term: small P k (P k ≤ √x) or large (log(R·P k) ≥ log x / 2)
  have hterm : ∀ k ∈ I, (#(ppSet (R * P k)) : ℝ) ≤
      (R * √x + 1) + K + 2 * K * R * (P k / log x) := by
    intro k hk
    simp only [I, mem_filter] at hk
    have hPx : (P k : ℝ) ≤ x := by exact_mod_cast hk.2
    have hP1 : (1 : ℝ) ≤ P k := by
      have : 1 ≤ P k := le_trans Nat.one_le_two_pow (hge k)
      exact_mod_cast this
    have hKy := hK (R * P k)
    have hpos : 0 ≤ 2 * K * R * (P k / log x) := by positivity
    by_cases hs : (P k : ℝ) ≤ √x
    · have : (#(ppSet (R * P k)) : ℝ) ≤ R * P k + 1 := by
        have := pp_card_le (R * P k); exact_mod_cast this
      have : (R : ℝ) * P k ≤ R * √x := by gcongr
      linarith
    · push Not at hs
      -- log(R·P k) ≥ log P k ≥ log √x = log x / 2
      have hl : log (x : ℝ) / 2 ≤ log ((R * P k : ℕ) : ℝ) := by
        rw [← Real.log_sqrt (by positivity)]
        apply Real.log_le_log (by positivity)
        push_cast; nlinarith
      have hlRP : 0 < log ((R * P k : ℕ) : ℝ) := by linarith
      have : ((R * P k : ℕ) : ℝ) / log ((R * P k : ℕ) : ℝ) ≤ 2 * R * (P k / log x) := by
        rw [div_le_iff₀ hlRP]
        push_cast
        have : (R : ℝ) * P k * (log x / 2) ≤ R * P k * log ((R * P k : ℕ) : ℝ) := by
          have : (0 : ℝ) ≤ R * P k := by positivity
          exact mul_le_mul_of_nonneg_left hl this
        push_cast at this
        have e : 2 * R * ((P k : ℝ) / log x) * log ((R : ℝ) * P k) =
            (R * P k * log ((R : ℝ) * P k)) * 2 / log x := by ring
        rw [e, le_div_iff₀ hlx0]; nlinarith
      have : K * (((R * P k : ℕ) : ℝ) / log ((R * P k : ℕ) : ℝ)) ≤ 2 * K * R * (P k / log x) := by
        have := mul_le_mul_of_nonneg_left this hK0; linarith
      have : (0 : ℝ) ≤ R * √x := by positivity
      linarith
  have hsum := sum_le_sum hterm
  rw [sum_add_distrib, sum_add_distrib, sum_const, sum_const, ← mul_sum] at hsum
  -- |I| ≤ L + 1, Σ_I P k ≤ 2x + L + 1
  have hI : (#I : ℝ) ≤ L + 1 := by
    have : #I ≤ L + 1 := le_trans (card_filter_le _ _) (by simp)
    exact_mod_cast this
  have hPs : ∑ k ∈ I, ((P k : ℝ) / log x) ≤ (2 * x + L + 1) / log x := by
    rw [← sum_div]
    apply div_le_div_of_nonneg_right _ hlx0.le
    have := fam_sum P hgeo x L
    exact_mod_cast this
  -- L + 1 ≤ log x / log 2 + 1, and the small-terms bound
  have hL : (L : ℝ) ≤ log x / log 2 := by
    have := Real.natLog_le_logb x 2
    simpa [Real.logb] using this
  have hst := small_terms' (show (2 : ℝ) ≤ x by linarith)
  have hl2 : 0 < log (2 : ℝ) := Real.log_pos (by norm_num)
  have hL0 : (0 : ℝ) ≤ L := by positivity
  -- (L + 1)·(R√x + 1 + K) ≤ (R + 1 + K)·72·x/log x
  have hA : ((L : ℝ) + 1) * (R * √x + 1 + K) ≤ (R + 1 + K) * (72 * (x / log x)) := by
    have h1 : ((L : ℝ) + 1) * (√x + 1) ≤ 72 * (x / log x) := by
      have : ((L : ℝ) + 1) * (√x + 1) ≤ (√x + 1) * (log x / log 2 + 1) := by nlinarith
      linarith
    have h2 : (R : ℝ) * √x + 1 + K ≤ (R + 1 + K) * (√x + 1) := by nlinarith
    calc ((L : ℝ) + 1) * (R * √x + 1 + K) ≤ ((L : ℝ) + 1) * ((R + 1 + K) * (√x + 1)) := by
          gcongr
      _ = (R + 1 + K) * (((L : ℝ) + 1) * (√x + 1)) := by ring
      _ ≤ (R + 1 + K) * (72 * (x / log x)) := by gcongr
  -- (2x + L + 1)/log x ≤ 2·x/log x + (L + 1) ≤ 2·x/log x + 72·x/log x
  have hB : (2 * (x : ℝ) + L + 1) / log x ≤ 2 * (x / log x) + 72 * (x / log x) := by
    have h1 : ((L : ℝ) + 1) / log x ≤ L + 1 := by
      rw [div_le_iff₀ hlx0]; nlinarith
    have h2 : (L : ℝ) + 1 ≤ 72 * (x / log x) := by
      have : (L : ℝ) + 1 ≤ (√x + 1) * (log x / log 2 + 1) := by nlinarith
      linarith
    have : (2 * (x : ℝ) + L + 1) / log x = 2 * (x / log x) + ((L : ℝ) + 1) / log x := by ring
    linarith
  have hKR : (0 : ℝ) ≤ 2 * K * R := by positivity
  have hfin : ∑ k ∈ I, (#(ppSet (R * P k)) : ℝ) ≤
      (R + 1 + K) * (72 * (x / log x)) + 2 * K * R * (2 * (x / log x) + 72 * (x / log x)) := by
    have e1 : (#I : ℝ) * ((R : ℝ) * √x + 1) + (#I : ℝ) * K ≤ ((L : ℝ) + 1) * (R * √x + 1 + K) := by
      have : (0 : ℝ) ≤ R * √x + 1 + K := by positivity
      nlinarith
    have e2 : 2 * K * R * ∑ k ∈ I, ((P k : ℝ) / log x) ≤
        2 * K * R * (2 * (x / log x) + 72 * (x / log x)) :=
      mul_le_mul_of_nonneg_left (hPs.trans hB) hKR
    simp only [nsmul_eq_mul] at hsum
    linarith
  have hfin' : (R + 1 + K) * (72 * (x / log x)) + 2 * K * R * (2 * (x / log x) + 72 * (x / log x))
      ≤ (72 * (R + 1 + K) + 4 * K * R + 2 * K * R * 72 + 3 * (R + 2 + K) + 3) * (x / log x) := by
    have : (0 : ℝ) ≤ 3 * (R + 2 + K) + 3 := by positivity
    nlinarith [mul_nonneg this hxl]
  have : (0 : ℝ) ≤ 72 * (R + 1 + K) + 4 * K * R + 2 * K * R * 72 + 3 * (R + 2 + K) + 3 := by
    positivity
  linarith

/-! ## The four families of pinned blocks -/

theorem geo2 : (∀ k, 2 ^ k ≤ 2 ^ k) ∧ ∀ k, 2 * 2 ^ k ≤ 2 ^ (k + 1) + 1 :=
  ⟨fun _ => le_rfl, fun k => by rw [pow_succ]; omega⟩

theorem geo3 : (∀ k, 2 ^ k ≤ 3 ^ k) ∧ ∀ k, 2 * 3 ^ k ≤ 3 ^ (k + 1) + 1 :=
  ⟨fun k => Nat.pow_le_pow_left (by norm_num) k, fun k => by rw [pow_succ]; omega⟩

theorem geoU (u : ℕ) (hu : 1 ≤ u) :
    (∀ k, 2 ^ k ≤ 2 ^ k * u + 1) ∧ ∀ k, 2 * (2 ^ k * u + 1) ≤ 2 ^ (k + 1) * u + 1 + 1 :=
  ⟨fun k => by nlinarith [Nat.one_le_two_pow (n := k)], fun k => by rw [pow_succ]; nlinarith⟩

theorem geoV (v : ℕ) :
    (∀ k, 2 ^ k ≤ 2 ^ v * 3 ^ k + 1) ∧ ∀ k, 2 * (2 ^ v * 3 ^ k + 1) ≤ 2 ^ v * 3 ^ (k + 1) + 1 + 1 :=
  ⟨fun k => by
    have h1 := Nat.pow_le_pow_left (show 2 ≤ 3 by norm_num) k
    have h2 : 3 ^ k ≤ 2 ^ v * 3 ^ k := Nat.le_mul_of_pos_left _ (by positivity)
    omega,
   fun k => by
    have : 2 ^ v * 3 ^ (k + 1) = 3 * (2 ^ v * 3 ^ k) := by ring
    omega⟩

/-- The sets that cover `Esc`, for one F. -/
def famF (F : ℕ) : Set ℕ :=
  famSet (fun k => 2 ^ k) 21 (fun k y => F * 2 ^ k + y) ∪
  famSet (fun k => 3 ^ k) 21 (fun k y => F * 3 ^ k + y) ∪
  (⋃ u ∈ Icc 1 9, famSet (fun k => 2 ^ k * u + 1) 21 (fun k y => F * y + (2 ^ k * u + 1))) ∪
  (⋃ v ∈ range 5, famSet (fun k => 2 ^ v * 3 ^ k + 1) 21 (fun k y => F * y + (2 ^ v * 3 ^ k + 1)))

theorem famF_thin (F : ℕ) : Thin (famF F) := by
  refine ((((fam_thin _ geo2.1 geo2.2 21 (by norm_num) _).union
    (fam_thin _ geo3.1 geo3.2 21 (by norm_num) _)).union ?_).union ?_)
  · exact Thin.biUnion _ _ (fun u hu => by
      have hu1 : 1 ≤ u := (mem_Icc.mp hu).1
      exact fam_thin _ (geoU u hu1).1 (geoU u hu1).2 21 (by norm_num) _)
  · exact Thin.biUnion _ _ (fun v _ => fam_thin _ (geoV v).1 (geoV v).2 21 (by norm_num) _)

theorem escape_thin : Thin {n | Escape n} := by
  obtain ⟨C, hC⟩ := esc_count
  exact ⟨C, fun x => le_trans (le_of_eq (by congr 2)) (hC x)⟩

theorem prime_mem_pp {r y : ℕ} (hr : r.Prime) (h : r ≤ y) : r ∈ ppSet y := by
  simp only [ppSet, mem_filter, mem_range]
  exact ⟨by omega, r, 1, hr, le_rfl, by ring⟩

theorem pp_mem_pp {c y : ℕ} (hc : IsPrimePow c) (h : c ≤ y) : c ∈ ppSet y := by
  simp only [ppSet, mem_filter, mem_range]
  obtain ⟨p, b, hp, hb, rfl⟩ := hc
  exact ⟨by omega, p, b, Nat.prime_iff.mpr hp, hb, rfl⟩

/-- **`Esc` is covered** by `Escape` and the family sets. -/
theorem esc_sub : {n | EssUpperA.Esc n} ⊆ {n | Escape n} ∪ ⋃ F ∈ Icc 1 7, famF F := by
  intro n hn
  simp only [Set.mem_ofPred_eq] at hn
  rcases hn with h1 | ⟨F, c, hF1, hF13, hc, rfl⟩ | ⟨F, c, r, hF1, hF7, hpin, hr, rfl, hle⟩ |
      ⟨F, c, r, hF1, hF7, hc, hr, ⟨v, u, hrv, hpin⟩, rfl, hle⟩
  · left
    obtain ⟨p, b, hp, hb, rfl⟩ := h1
    exact Or.inr ⟨1, p, b, le_rfl, by norm_num, Nat.prime_iff.mpr hp, hb, by ring⟩
  · left
    obtain ⟨p, b, hp, hb, rfl⟩ := hc
    exact Or.inr ⟨F, p, b, hF1, by omega, Nat.prime_iff.mpr hp, hb, rfl⟩
  · right
    simp only [Set.mem_iUnion]
    refine ⟨F, mem_Icc.mpr ⟨hF1, hF7⟩, ?_⟩
    have hrc : r ≤ 21 * c := by nlinarith
    rcases hpin with ⟨a, rfl⟩ | ⟨a, rfl⟩
    · exact Or.inl (Or.inl (Or.inl ⟨a, r, by nlinarith, prime_mem_pp hr hrc, rfl⟩))
    · exact Or.inl (Or.inl (Or.inr ⟨a, r, by nlinarith, prime_mem_pp hr hrc, rfl⟩))
  · right
    simp only [Set.mem_iUnion]
    refine ⟨F, mem_Icc.mpr ⟨hF1, hF7⟩, ?_⟩
    have hr2 := hr.two_le
    have hcr : c ≤ 21 * r := by nlinarith
    have hrr : r = 2 ^ v * u + 1 := by
      rw [← hrv]; exact (Nat.sub_add_cancel (by omega : 1 ≤ r)).symm
    rcases hpin with hu9 | ⟨⟨e, rfl⟩, hv4⟩
    · have hu1 : 1 ≤ u := by
        rcases Nat.eq_zero_or_pos u with rfl | h
        · simp at hrr; omega
        · exact h
      refine Or.inl (Or.inr ?_)
      simp only [Set.mem_iUnion]
      refine ⟨u, mem_Icc.mpr ⟨hu1, hu9⟩, v, c, ?_, ?_, ?_⟩
      · show 2 ^ v * u + 1 ≤ F * c + r; omega
      · show c ∈ ppSet (21 * (2 ^ v * u + 1)); rw [← hrr]; exact pp_mem_pp hc hcr
      · show F * c + r = F * c + (2 ^ v * u + 1); rw [← hrr]
    · refine Or.inr ?_
      simp only [Set.mem_iUnion]
      refine ⟨v, mem_range.mpr (by omega), e, c, ?_, ?_, ?_⟩
      · show 2 ^ v * 3 ^ e + 1 ≤ F * c + r; omega
      · show c ∈ ppSet (21 * (2 ^ v * 3 ^ e + 1)); rw [← hrr]; exact pp_mem_pp hc hcr
      · show F * c + r = F * c + (2 ^ v * 3 ^ e + 1); rw [← hrr]

/-- **Step 5: `Esc` has O(x/log x) members up to x.** -/
theorem esc_thin : Thin {n | EssUpperA.Esc n} :=
  (escape_thin.union (Thin.biUnion _ _ (fun F _ => famF_thin F))).mono esc_sub

/-- **`HypEscThin` holds.** -/
theorem hypEscThin : EssUpperA.HypEscThin := by
  obtain ⟨C, hC⟩ := esc_thin
  apply EssLimits.densityOne_of_excBound1
  refine ⟨C, fun x => ?_⟩
  rw [pow_one]
  refine le_trans (le_of_eq ?_) (hC x)
  unfold BCG.exc
  congr 2
  ext n; simp

/-- **The upper row, given only `HypHuppert`: ess lim sup δ ≤ C_i on S_i.** -/
theorem ess_limsup_le' (HH : Part0Fr.HypHuppert) (i : Fin 12) :
    EssUpperA.EssLimsupLe (EssLimits.cls i) EssLimits.delta (Sigma.capCol i) :=
  EssUpperA.ess_limsup_le HH hypEscThin i

/-- **ess lim δ = C_i on every class**, given `HypHuppert` and (BCG-AA). -/
theorem ess_lim' (HH : Part0Fr.HypHuppert)
    (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) BCG.almostAll) (i : Fin 12) :
    EssLimits.EssLiminfGe (EssLimits.cls i) EssLimits.delta (Sigma.capCol i) ∧
      EssUpperA.EssLimsupLe (EssLimits.cls i) EssLimits.delta (Sigma.capCol i) :=
  EssUpperA.ess_lim HH hypEscThin H i

end EscCount
