import NTShparlinski

/-!
# Bhargava's candidate count, as stated in his paper, and the window input it gives

`HypBhargava33` is the conjunction of Bhargava's (33) (`eq:candidates`) and (34)
(`eq:candidatestructure`) in Hexagon 2610.00228v1 §9, for one fixed integer a (his parameters M, c,
u are fixed in terms of a alone, before ε, Y and x). The candidate primes lie in (x, 2x), the
support of his weight Ψ(·/x) ⊂ (1, 2). It rests on PD Thm 3.1 through the Artin paper's
Prop. 10.3 (`pd1-and-marked-type-ii.md` §4); that deduction is his and is not formalised here.

* `cand M u c ε Y x`: primes p ∈ (x, 2x) with p ≡ u (mod M), p − 1 = c·r·Q, r ≤ x^ε,
  Q > x^{0.9} prime, every odd prime divisor of r above Y.
* **`bhargava_window`** (ours, proved): (33)–(34) give `WindowInput α 8 B 1` at every α < 1,
  taking x = X/8, ε = min(ε_a, 1 − max α 0)/2 and Y fixed.
* **`row_bhargava_aa`**: with `HypBalogSarkozy`, AA-exp = 1, i.e. μ\* ≥ n^{2−ε} for almost all n.
-/

open Filter Real

namespace NTBhargava

open NTShparlinski NTGadgetsExpo

open Classical in
/-- Bhargava's candidate primes 𝒞(x; Y), with his (34) as the defining structure. -/
noncomputable def cand (M u c : ℕ) (ε : ℝ) (Y x : ℕ) : Finset ℕ :=
  (Finset.Ioo x (2 * x)).filter (fun p => p.Prime ∧ p % M = u % M ∧
    ∃ r Q : ℕ, p - 1 = c * r * Q ∧ (r : ℝ) ≤ (x : ℝ) ^ ε ∧ Q.Prime ∧ (x : ℝ) ^ (0.9 : ℝ) < Q ∧
      ∀ q : ℕ, q.Prime → q ∣ r → q ≠ 2 → Y < q)

/-- **Bhargava's (33)–(34)**, for one fixed a: there are M, u, c ∈ {2, 4}, A > 0, ε_a > 0 and
Y_a such that for every fixed 0 < ε < ε_a and Y ≥ Y_a, for all large x,
#𝒞(x; Y) ≥ A·(ε/log Y)·x/log x. -/
structure HypBhargava33 : Prop where
  out : ∃ M u c : ℕ, 1 ≤ M ∧ Nat.Coprime u M ∧ (c = 2 ∨ c = 4) ∧
    ∃ A εa Ya : ℝ, 0 < A ∧ 0 < εa ∧ ∀ ε : ℝ, 0 < ε → ε < εa → ∀ Y : ℕ, Ya ≤ Y →
      ∀ᶠ x : ℕ in atTop, A * (ε / Real.log Y) * ((x : ℝ) / Real.log x) ≤ (cand M u c ε Y x).card

theorem tendsto_div8 : Tendsto (fun X : ℕ => X / 8) atTop atTop :=
  Filter.tendsto_atTop_atTop.mpr fun b => ⟨8 * b, fun X hX => by
    rw [Nat.le_div_iff_mul_le (by norm_num)]; omega⟩

open Classical in
/-- **(33)–(34) give the window input at every α < 1** (our step; `aod` §3.6, A53.1). -/
theorem bhargava_window (H : HypBhargava33) :
    ∀ α : ℝ, α < 1 → ∃ K : ℕ, ∃ B : ℝ, 2 ≤ K ∧ 0 < B ∧ WindowInput α K B 1 := by
  intro α hα
  obtain ⟨M, u, c, hM, hu, hc, A, εa, Ya, hA, hεa, hcount⟩ := H.out
  set ap := max α 0
  have ha1 : ap < 1 := max_lt hα (by norm_num)
  have ha0 : 0 ≤ ap := le_max_right _ _
  set ε := min εa (1 - ap) / 2
  have hε0 : 0 < ε := by simp only [ε]; exact half_pos (lt_min hεa (by linarith))
  have hεa' : ε < εa := by
    have := min_le_left εa (1 - ap); simp only [ε]; linarith
  have hεα : ε ≤ (1 - ap) / 2 := by
    have := min_le_right εa (1 - ap); simp only [ε]; linarith
  set Y : ℕ := max ⌈Ya⌉₊ 3
  have hY : Ya ≤ Y := (Nat.le_ceil Ya).trans (by exact_mod_cast le_max_left _ _)
  have hY3 : (3 : ℝ) ≤ Y := by exact_mod_cast le_max_right _ _
  have hlY : 0 < Real.log Y := Real.log_pos (by linarith)
  set B := A * (ε / Real.log Y) / 16
  refine ⟨8, B, by norm_num, by positivity, ?_⟩
  set g := (1 - ap) / 2
  have hg : 0 < g := by simp only [g]; linarith
  have hev := tendsto_div8.eventually ((hcount ε hε0 hεa' Y hY).and
    ((ev_rpow_ge hg (4 * 2 ^ ap + 1)).and ((ev_rpow_ge (by norm_num : (0 : ℝ) < 0.9) 3).and
      (eventually_ge_atTop 2))))
  filter_upwards [hev, eventually_ge_atTop 32] with X ⟨hcnt, hbig, h09, hx2⟩ hX
  set x := X / 8
  have hx0 : (0 : ℝ) < x := by exact_mod_cast (by omega : 0 < x)
  have hx1 : (1 : ℝ) < x := by exact_mod_cast (by omega : 1 < x)
  -- the candidates lie in the window
  have hsub : cand M u c ε Y x ⊆ window α 8 X := by
    intro p hp
    simp only [cand, Finset.mem_filter, Finset.mem_Ioo] at hp
    obtain ⟨⟨hxp, hp2x⟩, hpp, -, r, Q, hpr, hrx, hQ, hQx, -⟩ := hp
    have hX8 : 8 * x ≤ X := Nat.mul_div_le X 8
    simp only [window, Finset.mem_filter, Finset.mem_range]
    refine ⟨by omega, hpp, hxp, by omega, Q, hQ, ?_, ⟨c * r, by rw [hpr]; ring⟩, ?_⟩
    · rcases hQ.eq_two_or_odd with h | h
      · exfalso; rw [h] at hQx; push_cast at hQx; linarith
      · exact h
    · -- p^α ≤ (2x)^{ap} < x^{1−ε}/4 ≤ Q
      have hp1 : (1 : ℝ) ≤ p := by exact_mod_cast hpp.one_lt.le
      have hp2 : (p : ℝ) ≤ 2 * x := by exact_mod_cast hp2x.le
      have h1 : (p : ℝ) ^ α ≤ (p : ℝ) ^ ap := Real.rpow_le_rpow_of_exponent_le hp1 (le_max_left _ _)
      have h2 : (p : ℝ) ^ ap ≤ (2 * x : ℝ) ^ ap := Real.rpow_le_rpow (by linarith) hp2 ha0
      have h3 : (2 * x : ℝ) ^ ap = 2 ^ ap * (x : ℝ) ^ ap := Real.mul_rpow (by norm_num) hx0.le
      have hr1 : 1 ≤ r := by
        rcases Nat.eq_zero_or_pos r with h | h
        · rw [h] at hpr; simp at hpr; have := hpp.two_le; omega
        · exact h
      have hc4 : c ≤ 4 := by rcases hc with h | h <;> omega
      -- x ≤ p − 1 = c r Q ≤ 4 x^ε Q
      have hpx : (x : ℝ) ≤ ((p - 1 : ℕ) : ℝ) := by exact_mod_cast (by omega : x ≤ p - 1)
      have hcrQ : ((p - 1 : ℕ) : ℝ) ≤ 4 * (x : ℝ) ^ ε * Q := by
        rw [hpr]; push_cast
        have : (c : ℝ) ≤ 4 := by exact_mod_cast hc4
        have hQ0 : (0 : ℝ) ≤ Q := by positivity
        have hr0 : (0 : ℝ) ≤ r := by positivity
        calc (c : ℝ) * r * Q ≤ 4 * r * Q := by gcongr
          _ ≤ 4 * (x : ℝ) ^ ε * Q := by gcongr
      -- x = x^{g} · x^{ap} · x^{ε'} with x^{1-ε} ≥ x^{g + ap}
      have hxe : (x : ℝ) ^ ε * ((x : ℝ) ^ g * (x : ℝ) ^ ap) ≤ x := by
        rw [← Real.rpow_add hx0, ← Real.rpow_add hx0]
        calc (x : ℝ) ^ (ε + (g + ap)) ≤ (x : ℝ) ^ (1 : ℝ) :=
              Real.rpow_le_rpow_of_exponent_le hx1.le (by have hgd : g = (1 - ap) / 2 := rfl; linarith [hεα])
          _ = x := Real.rpow_one _
      have hxa : 0 < (x : ℝ) ^ ap := Real.rpow_pos_of_pos hx0 _
      have hxε : 0 < (x : ℝ) ^ ε := Real.rpow_pos_of_pos hx0 _
      -- so (4·2^{ap} + 1)·x^{ap}·x^ε ≤ x ≤ 4 x^ε Q, giving 2^{ap} x^{ap} < Q
      have key : (4 * 2 ^ ap + 1) * (x : ℝ) ^ ap * (x : ℝ) ^ ε ≤ 4 * (x : ℝ) ^ ε * Q := by
        have := mul_le_mul_of_nonneg_left hbig (by positivity : (0 : ℝ) ≤ (x : ℝ) ^ ε * (x : ℝ) ^ ap)
        nlinarith
      have hQ' : 2 ^ ap * (x : ℝ) ^ ap < Q := by
        have h2a : (0 : ℝ) < 2 ^ ap := by positivity
        by_contra hcon
        push Not at hcon
        have : 4 * (x : ℝ) ^ ε * Q ≤ 4 * (x : ℝ) ^ ε * (2 ^ ap * (x : ℝ) ^ ap) := by gcongr
        nlinarith [mul_pos hxa hxε]
      linarith
  -- the count
  have hcard : ((cand M u c ε Y x).card : ℝ) ≤ (window α 8 X).card := by
    exact_mod_cast Finset.card_le_card hsub
  have hlx : 0 < Real.log x := Real.log_pos hx1
  have hXr : (16 : ℝ) * x ≥ X := by
    have : X < 8 * (X / 8 + 1) := Nat.lt_mul_div_succ X (by norm_num)
    have : X ≤ 16 * x := by omega
    exact_mod_cast this
  have hXpos : (0 : ℝ) < X := by exact_mod_cast (by omega : 0 < X)
  have hlXx : Real.log x ≤ Real.log X :=
    Real.log_le_log hx0 (by exact_mod_cast Nat.div_le_self X 8)
  refine le_trans ?_ (hcnt.trans hcard)
  simp only [B, pow_one]
  have hC : 0 ≤ A * (ε / Real.log Y) := by positivity
  have : (X : ℝ) / 16 / Real.log X ≤ (x : ℝ) / Real.log x := by
    have hlX : 0 < Real.log X := lt_of_lt_of_le hlx hlXx
    rw [div_div, div_le_div_iff₀ (by positivity) hlx]
    nlinarith
  calc A * (ε / Real.log Y) / 16 * X / Real.log X
      = A * (ε / Real.log Y) * ((X : ℝ) / 16 / Real.log X) := by ring
    _ ≤ A * (ε / Real.log Y) * ((x : ℝ) / Real.log x) := mul_le_mul_of_nonneg_left this hC

open ExpoRungs EssLimits in
/-- **The Bhargava row**: Bhargava's (33)–(34) and Balog–Sárközy give AA-exp = 1, i.e.
μ\* ≥ n^{2−ε} for almost all n, every ε > 0. -/
theorem row_bhargava_aa (H : HypBhargava33) {c c₁ : ℝ} (BS : HypBalogSarkozy c c₁)
    (hc : 0 ≤ c) (hc₁ : 0 < c₁) : EssLiminfGe {n | 6 ≤ n} LimitForms.expo 1 :=
  aa_ess_lim_one_shp BS hc hc₁ (bhargava_window H)

end NTBhargava
