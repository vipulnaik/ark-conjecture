import PartEMu

/-!
# `orbital-evasiveness-notes.md` §12: the results in limit language, lower rows

§12 states the ladder per residue class i (mod 12), S_i = {n ≥ 6 : n ≡ i}, for
δ(n) = μ\*(n)/C(n,2) against the class ceiling C_i = `Sigma.capCol i`.

* `densityOne` — the filter of sets whose complement has natural density zero;
  `densityOne_le_almostAll`: (AA)'s O(x/(log x)^A) exceptional sets have density zero.
* `EssLiminfGe S f c` — "ess lim inf of f on S is ≥ c": for every c' < c, the n ∈ S
  with f(n) < c' form a density-zero set. `LiminfGe` — the same with finitely many
  exceptions (plain lim inf). (Density zero in ℕ is density zero relative to S_i,
  which has density 1/12.)
* `ess_liminf_ge` — under (BCG-AA) for every ε (`Hyp (W0 ε) almostAll`),
  **ess lim inf δ ≥ C_i on every S_i**; `liminf_ge` — under (BCG-AL), **lim inf δ ≥ C_i**.
* `ess_liminf_ge_all`, `liminf_ge_all` — across classes, ≥ min_i C_i, with
  `capCol_min` = 7 − 4√3 ≤ every C_i.

The upper rows (ess lim sup δ ≤ C_i, hence ess lim δ = C_i) are in `EssUpperAssembly`
(`ess_limsup_le`, `ess_lim`), under `HypHuppert` and `HypEscThin`.
-/

namespace EssLimits
open Filter Topology BCG

/-! ## Density one -/

/-- Sets whose complement has natural density zero. -/
noncomputable def densityOne : Filter ℕ where
  sets := {s | Tendsto (fun x : ℕ => (exc s x : ℝ) / (x + 1)) atTop (𝓝 0)}
  univ_sets := by simp [exc]
  sets_of_superset := fun {s t} hs hst => by
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds hs
      (fun x => by positivity) (fun x => ?_)
    have : (exc t x : ℝ) ≤ exc s x := by exact_mod_cast exc_mono hst x
    exact div_le_div_of_nonneg_right this (by positivity)
  inter_sets := fun {s t} hs ht => by
    have hsum := hs.add ht
    rw [add_zero] at hsum
    refine tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds hsum
      (fun x => by positivity) (fun x => ?_)
    have : (exc (s ∩ t) x : ℝ) ≤ exc s x + exc t x := by exact_mod_cast exc_inter s t x
    rw [← add_div]; exact div_le_div_of_nonneg_right this (by positivity)

theorem densityOne_le_atTop : densityOne ≤ atTop := by
  intro s hs
  rw [mem_atTop_sets] at hs
  obtain ⟨N, hN⟩ := hs
  show Tendsto _ _ _
  have hb : ∀ x : ℕ, (exc s x : ℝ) ≤ N := by
    intro x
    have : exc s x ≤ N := by
      unfold exc
      refine le_trans (Finset.card_le_card ?_) (Finset.card_range N).le
      intro y hy
      simp only [Finset.mem_filter, Finset.mem_range] at hy ⊢
      by_contra h; exact hy.2 (hN y (by omega))
    exact_mod_cast this
  have hlim : Tendsto (fun x : ℕ => (N : ℝ) / (x + 1)) atTop (𝓝 0) := by
    have := tendsto_const_div_atTop_nhds_zero_nat (N : ℝ)
    have h2 := (tendsto_add_atTop_iff_nat 1).mpr this
    refine h2.congr (fun x => ?_); push_cast; ring_nf
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le tendsto_const_nhds hlim
    (fun x => by positivity) (fun x => div_le_div_of_nonneg_right (hb x) (by positivity))

/-- **O(x/log x) exceptions ⇒ density one.** -/
theorem densityOne_of_excBound1 {s : Set ℕ} (hs : ExcBound s 1) : s ∈ densityOne := by
  obtain ⟨C, hC⟩ := hs
  set K := max C 0
  have hK : 0 ≤ K := le_max_right _ _
  have hbound : ∀ x : ℕ, 2 ≤ x → (exc s x : ℝ) / (x + 1) ≤ K / Real.log x + K / (x + 1) := by
    intro x hx
    have hlog : 0 < Real.log x := Real.log_pos (by exact_mod_cast hx)
    have h1 := hC x
    rw [pow_one] at h1
    have hxl : (0 : ℝ) ≤ x / Real.log x := div_nonneg (by positivity) hlog.le
    have h2 : (exc s x : ℝ) ≤ K * (x / Real.log x) + K :=
      h1.trans (add_le_add (mul_le_mul_of_nonneg_right (le_max_left _ _) hxl) (le_max_left _ _))
    rw [div_le_iff₀ (by positivity)]
    calc (exc s x : ℝ) ≤ K * (x / Real.log x) + K := h2
      _ ≤ (K / Real.log x + K / (x + 1)) * (x + 1) := by
        rw [add_mul, div_mul_cancel₀ _ (by positivity)]
        have : K * (x / Real.log x) ≤ K / Real.log x * (x + 1) := by
          rw [mul_div_assoc', div_mul_eq_mul_div]
          exact div_le_div_of_nonneg_right (by nlinarith) hlog.le
        linarith
  have hlog : Tendsto (fun x : ℕ => K / Real.log x) atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (Real.tendsto_log_atTop.comp tendsto_natCast_atTop_atTop)
  have hinv : Tendsto (fun x : ℕ => K / ((x : ℝ) + 1)) atTop (𝓝 0) := by
    have := tendsto_const_div_atTop_nhds_zero_nat K
    have h2 := (tendsto_add_atTop_iff_nat 1).mpr this
    refine h2.congr (fun x => ?_); push_cast; ring_nf
  have hsum := hlog.add hinv
  rw [add_zero] at hsum
  show Tendsto _ _ _
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' tendsto_const_nhds hsum
    (Eventually.of_forall fun x => by positivity) ?_
  filter_upwards [eventually_ge_atTop 2] with x hx using hbound x hx

/-- **(AA) ⇒ density one.** -/
theorem densityOne_le_almostAll : densityOne ≤ almostAll := fun _ hs =>
  densityOne_of_excBound1 (hs 1)

/-! ## The limit predicates -/

/-- ess lim inf of f on S is ≥ c. -/
def EssLiminfGe (S : Set ℕ) (f : ℕ → ℝ) (c : ℝ) : Prop :=
  ∀ c' < c, ∀ᶠ n in densityOne, n ∈ S → c' ≤ f n

/-- lim inf of f on S is ≥ c. -/
def LiminfGe (S : Set ℕ) (f : ℕ → ℝ) (c : ℝ) : Prop :=
  ∀ c' < c, ∀ᶠ n in atTop, n ∈ S → c' ≤ f n

theorem LiminfGe.ess {S : Set ℕ} {f : ℕ → ℝ} {c : ℝ} (h : LiminfGe S f c) :
    EssLiminfGe S f c := fun c' hc' => densityOne_le_atTop (h c' hc')

/-- δ(n) = μ\*(n)/C(n,2). -/
noncomputable def delta (n : ℕ) : ℝ := (Part0Mu.muStar n : ℝ) / (ArkCore.pairs n : ℝ)

/-- The residue class S_i (n ≥ 6, n ≡ i mod 12). -/
def cls (i : Fin 12) : Set ℕ := {n | 6 ≤ n ∧ SigmaHalf.cls n = i}

/-! ## The lower rows -/

theorem two_pairs_real (n : ℕ) (hn : 1 ≤ n) :
    ((n : ℝ) * (n - 1)) = 2 * (ArkCore.pairs n : ℝ) := by
  have := ArkCore.two_pairs n
  have : ((2 * ArkCore.pairs n : ℕ) : ℝ) = ((n * (n - 1) : ℕ) : ℝ) := by rw [this]
  push_cast [Nat.cast_sub hn] at this; linarith

/-- One ε at a time: from `sigma0_muStar`, eventually δ ≥ c' on S_i once (1 − ε)C_i > c'. -/
theorem lower_step {L : Filter ℕ} (hL : L ≤ atTop) (i : Fin 12) {c' : ℝ} (hc0 : 0 ≤ c')
    (hc : c' < Sigma.capCol i)
    (H : BCG.Hyp (SigmaHalf.W0 ((Sigma.capCol i - c') / (2 * Sigma.capCol i))) L) :
    ∀ᶠ n in L, n ∈ cls i → c' ≤ delta n := by
  set C := Sigma.capCol i
  have hC : 0 < C := lt_of_le_of_lt hc0 hc
  set ε := (C - c') / (2 * C)
  have hε1 : ε < 1 := by
    rw [div_lt_one (by positivity)]; linarith
  have h1ε : (1 - ε) * C = (C + c') / 2 := by
    simp only [ε]; field_simp; ring
  have hk : ∀ᶠ n : ℕ in atTop, (SigmaHalf.spec0 ε i).kap / n ≤ (C - c') / 2 := by
    exact (tendsto_const_div_atTop_nhds_zero_nat _).eventually (ge_mem_nhds (by linarith))
  filter_upwards [PartEMu.sigma0_muStar hε1 hL H, hL hk, hL (eventually_ge_atTop 2)]
    with n hmu hkn hn2 hS
  obtain ⟨-, hcls⟩ := hS
  rw [hcls] at hmu
  have hp : 0 < (ArkCore.pairs n : ℝ) := by
    have := ArkCore.pairs_mono hn2
    have h2 : ArkCore.pairs 2 = 1 := by decide
    exact_mod_cast (show 0 < ArkCore.pairs n by omega)
  rw [two_pairs_real n (by omega)] at hmu
  unfold delta
  rw [le_div_iff₀ hp]
  have : c' ≤ (1 - ε) * C - (SigmaHalf.spec0 ε i).kap / n := by rw [h1ε]; linarith
  nlinarith

/-- **ess lim inf δ ≥ C_i on S_i, under (BCG-AA).** -/
theorem ess_liminf_ge (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) almostAll)
    (i : Fin 12) : EssLiminfGe (cls i) delta (Sigma.capCol i) := by
  intro c' hc
  rcases lt_or_ge c' 0 with h0 | h0
  · exact Eventually.of_forall fun n _ => h0.le.trans (by unfold delta; positivity)
  · have hC : 0 < Sigma.capCol i := lt_of_le_of_lt h0 hc
    have hε0 : 0 < (Sigma.capCol i - c') / (2 * Sigma.capCol i) := by
      apply div_pos <;> linarith
    have hε1 : (Sigma.capCol i - c') / (2 * Sigma.capCol i) < 1 := by
      rw [div_lt_one (by positivity)]; linarith
    exact densityOne_le_almostAll
      (lower_step BCG.atTop_le_almostAll i h0 hc (H _ hε0 hε1))

/-- **lim inf δ ≥ C_i on S_i, under (BCG-AL).** -/
theorem liminf_ge (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) atTop)
    (i : Fin 12) : LiminfGe (cls i) delta (Sigma.capCol i) := by
  intro c' hc
  rcases lt_or_ge c' 0 with h0 | h0
  · exact Eventually.of_forall fun n _ => h0.le.trans (by unfold delta; positivity)
  · have hC : 0 < Sigma.capCol i := lt_of_le_of_lt h0 hc
    have hε0 : 0 < (Sigma.capCol i - c') / (2 * Sigma.capCol i) := by
      apply div_pos <;> linarith
    have hε1 : (Sigma.capCol i - c') / (2 * Sigma.capCol i) < 1 := by
      rw [div_lt_one (by positivity)]; linarith
    exact lower_step le_rfl i h0 hc (H _ hε0 hε1)

/-! ## Across classes -/

/-! ## Caps as 1/(√d + √F)², and exact comparisons

At efficiency 1/d the cap is cap_F(1/d) = 1/(√d + √F)². So comparing two caps
amounts to comparing two sums of square roots, and `sqrt_add_le` does that
exactly: √a + √b ≤ √c + √e whenever a + b ≤ c + e and a·b ≤ c·e (compare the
squares). Every ceiling comparison below goes this way, with no decimals. -/

theorem capF_inv (F : ℕ) (d : ℝ) (hd : 0 < d) :
    Ark.capF F (1 / d) = 1 / (√d + √(F : ℝ)) ^ 2 := by
  have hsd : 0 < √d := Real.sqrt_pos.mpr hd
  have h2 : (√(F : ℝ) / √d) ^ 2 = F * (1 / d) := by
    rw [div_pow, Real.sq_sqrt (by positivity), Real.sq_sqrt hd.le]; ring
  rw [Ark.capF_of_sqrt F (1 / d) (√(F : ℝ) / √d) (by positivity) h2]
  have e : 1 + √(F : ℝ) / √d = (√d + √(F : ℝ)) / √d := by field_simp
  rw [e, div_pow, Real.sq_sqrt hd.le]
  field_simp

/-- √a + √b ≤ √c + √e when a + b ≤ c + e and a·b ≤ c·e. -/
theorem sqrt_add_le {a b c e : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b) (hc : 0 ≤ c) (he : 0 ≤ e)
    (h1 : a + b ≤ c + e) (h2 : a * b ≤ c * e) : √a + √b ≤ √c + √e := by
  have k1 : (√a + √b) ^ 2 = a + b + 2 * √(a * b) := by
    rw [Real.sqrt_mul ha]; nlinarith [Real.sq_sqrt ha, Real.sq_sqrt hb]
  have k2 : (√c + √e) ^ 2 = c + e + 2 * √(c * e) := by
    rw [Real.sqrt_mul hc]; nlinarith [Real.sq_sqrt hc, Real.sq_sqrt he]
  have k3 : √(a * b) ≤ √(c * e) := Real.sqrt_le_sqrt h2
  have : (√a + √b) ^ 2 ≤ (√c + √e) ^ 2 := by rw [k1, k2]; linarith
  exact (pow_le_pow_iff_left₀ (by positivity) (by positivity) two_ne_zero).mp this

/-- 1/x² ≤ 1/y² when 0 < y ≤ x. -/
theorem inv_sq_le {x y : ℝ} (hy : 0 < y) (h : y ≤ x) : 1 / x ^ 2 ≤ 1 / y ^ 2 := by
  gcongr

/-- **Comparing caps exactly**: cap_F(1/d) ≤ cap_{F'}(1/d') whenever d' + F' ≤ d + F
and d'·F' ≤ d·F. -/
theorem capF_le_capF (F F' : ℕ) (d d' : ℝ) (hd : 0 < d) (hd' : 0 < d')
    (h1 : d' + F' ≤ d + F) (h2 : d' * F' ≤ d * F) :
    Ark.capF F (1 / d) ≤ Ark.capF F' (1 / d') := by
  rw [capF_inv F d hd, capF_inv F' d' hd']
  exact inv_sq_le (by positivity)
    (sqrt_add_le hd'.le (by positivity) hd.le (by positivity) h1 h2)

/-- Each ceiling is a cap at efficiency 1/(d0/2): C_i = 1/(√(d0/2) + √F0)². -/
theorem capCol_eq (a : Fin 12) :
    Sigma.capCol a = Ark.capF (Sigma.F0 a) (1 / ((Sigma.d0 a : ℝ) / 2)) := by
  rw [← Sigma.cap_table]; congr 1; unfold Sigma.eta0; field_simp

/-- 7 − 4√3 = C_11 = 1/(√3 + 2)². -/
theorem capCol_11 : Sigma.capCol 11 = 7 - 4 * √3 := by simp [Sigma.capCol]

/-- Each class's (d0/2, F0): positive, with sum at most 3 + 4 and product at most 3·4. -/
theorem class_sumprod (i : Fin 12) : 0 < (Sigma.d0 i : ℝ) / 2 ∧
    (Sigma.d0 i : ℝ) / 2 + Sigma.F0 i ≤ 3 + 4 ∧ (Sigma.d0 i : ℝ) / 2 * Sigma.F0 i ≤ 3 * 4 := by
  fin_cases i <;> simp [Sigma.F0, Sigma.d0] <;> norm_num

/-- **7 − 4√3 is the least ceiling.** C_11 = cap_4(1/3) = 1/(√3 + √4)², and every
class's (d0/2, F0) has sum at most 3 + 4 and product at most 3·4, so its root sum is
at most √3 + √4. -/
theorem capCol_min (i : Fin 12) : 7 - 4 * √3 ≤ Sigma.capCol i := by
  have h11 : Sigma.capCol 11 = Ark.capF 4 (1 / 3) := by
    rw [capCol_eq]; simp [Sigma.F0, Sigma.d0]; norm_num
  obtain ⟨h0, h1, h2⟩ := class_sumprod i
  rw [← capCol_11, h11, capCol_eq]
  exact capF_le_capF 4 _ 3 _ (by norm_num) h0 (by push_cast; linarith) (by push_cast; linarith)

theorem classes_cover (n : ℕ) (hn : 6 ≤ n) : n ∈ cls (SigmaHalf.cls n) := ⟨hn, rfl⟩

/-- **ess lim inf δ ≥ 7 − 4√3 over all n ≥ 6, under (BCG-AA).** -/
theorem ess_liminf_ge_all (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) almostAll) :
    EssLiminfGe {n | 6 ≤ n} delta (7 - 4 * √3) := by
  intro c' hc
  have hall : ∀ i : Fin 12, ∀ᶠ n in densityOne, n ∈ cls i → c' ≤ delta n :=
    fun i => ess_liminf_ge H i c' (lt_of_lt_of_le hc (capCol_min i))
  rw [← eventually_all] at hall
  filter_upwards [hall] with n hn h6 using hn _ (classes_cover n h6)

/-- **lim inf δ ≥ 7 − 4√3 over all n ≥ 6, under (BCG-AL).** -/
theorem liminf_ge_all (H : ∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) atTop) :
    LiminfGe {n | 6 ≤ n} delta (7 - 4 * √3) := by
  intro c' hc
  have hall : ∀ i : Fin 12, ∀ᶠ n in atTop, n ∈ cls i → c' ≤ delta n :=
    fun i => liminf_ge H i c' (lt_of_lt_of_le hc (capCol_min i))
  rw [← eventually_all] at hall
  filter_upwards [hall] with n hn h6 using hn _ (classes_cover n h6)

end EssLimits
