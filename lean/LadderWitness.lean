import SigmaHalf
import LadderCompleteness

/-!
# `ladder-completeness.md` Proposition 3, the (BCG-AL) witness

`SigmaHalf.sigma0_half`'s configuration is `cfg p q F c r` — one class and one
foreign part — so it is Fo-free and neither S6 nor S11 (`cfg_menu`).
`sigma0_menu` re-runs `sigma0_half` keeping that shape. At a residue class `a`
where (1 − ε)·δ₀(a) > 1/9, κ/n → 0 gives C(n,2) ≤ 9·SAFE eventually
(`witness_nine`), which is `LadderCompleteness.prop3`'s hypothesis; `prop3_al`
assembles the two.

For odd n the threshold drops to 1/16: an S6 at odd n has a foreign part of
size 2 (two odd primes sum to an even number), so its SAFE is ≤ 1 (`s6_odd`),
and only S11's 1/16 ceiling binds (`prop3_odd`, `prop3_al_odd`).
-/

namespace LadderWitness
open Real E6 ArkCore Sigma SigmaHalf Filter LadderCompleteness

theorem cfg_menu (p q F c r : ℕ) :
    (cfg p q F c r).FoFree ∧ ¬ (IsS6 (cfg p q F c r) ∨ IsS11 (cfg p q F c r)) := by
  refine ⟨by intro F' r' t'; simp [cfg], ?_⟩
  rintro (⟨r1, t1, r2, t2, hp, -⟩ | ⟨F', c', d', r1, t1, r2, t2, hp, -⟩)
  · have := hp.mem_iff.mp (show CPart.pc F c (c - 1) ∈ (cfg p q F c r).parts by simp [cfg])
    simp at this
  · have := hp.length_eq; simp [cfg] at this

theorem sigma0_menu {ε : ℝ} (hε1 : ε < 1) {L : Filter ℕ} (hL : L ≤ atTop)
    (H : BCG.Hyp (W0 ε) L) :
    ∀ᶠ n in L, ∃ C : Config, GAdm C ∧ C.FoFree ∧ ¬ (IsS6 C ∨ IsS11 C) ∧ C.n = n ∧
      ((1 - ε) * capCol (cls n) - (spec0 ε (cls n)).kap / n) * (n * (n - 1)) ≤ 2 * (C.safe : ℝ) := by
  have hlarge := hL (spec0_eventually hε1)
  filter_upwards [H, hlarge] with n hW hl
  obtain ⟨hx, hy⟩ := hl (cls n)
  have hg := specEps_good (F0 (cls n)) (d0 (cls n)) (ε := ε) (F0_pos _) (d0_ge _) hε1.le
  obtain ⟨p, b, q, r, hp, hb, hq, hqo, hr, hrp, hrd, hn, hlo, hhi, -⟩ := hW
  obtain ⟨hC, hs⟩ := cfg_half _ hg hp hb hq hqo hr hrp hrd hn hlo hhi hx hy
  obtain ⟨hf, hm⟩ := cfg_menu p q (spec0 ε (cls n)).F (p ^ b) r
  refine ⟨_, hC, hf, hm, by rw [cfg_n]; exact hn.symm, ?_⟩
  rw [← spec0_tgt ε hε1.le]; exact hs

/-- At a class with (1 − ε)·δ₀ > 1/9 the witness eventually clears C(n,2)/9. -/
theorem witness_nine {ε : ℝ} (hε1 : ε < 1) {L : Filter ℕ} (hL : L ≤ atTop)
    (H : BCG.Hyp (W0 ε) L) (a : Fin 12) (ha : 1 / 9 < (1 - ε) * capCol a) :
    ∀ᶠ n in L, cls n = a → ∃ C : Config, GAdm C ∧ C.FoFree ∧ ¬ (IsS6 C ∨ IsS11 C) ∧
      C.n = n ∧ pairs n ≤ 9 * C.safe := by
  have hk : ∀ᶠ n : ℕ in atTop, (spec0 ε a).kap / n ≤ (1 - ε) * capCol a - 1 / 9 := by
    have ht := tendsto_const_div_atTop_nhds_zero_nat (spec0 ε a).kap
    exact ht.eventually (ge_mem_nhds (by linarith))
  filter_upwards [sigma0_menu hε1 hL H, hL hk] with n hC hkn hcls
  obtain ⟨C, g, f, m, hn, hs⟩ := hC
  refine ⟨C, g, f, m, hn, ?_⟩
  rw [hcls] at hs
  have h2 : ((n : ℝ) * (n - 1)) = 2 * (pairs n : ℝ) := by
    have := two_pairs n
    rcases Nat.eq_zero_or_pos n with h0 | h0
    · subst h0; simp [pairs]
    · have : ((2 * pairs n : ℕ) : ℝ) = ((n * (n - 1) : ℕ) : ℝ) := by rw [this]
      push_cast [Nat.cast_sub (show 1 ≤ n by omega)] at this; linarith
  have hnn : (0 : ℝ) ≤ n * (n - 1) := by rw [h2]; positivity
  have : (1 / 9 : ℝ) * (n * (n - 1)) ≤ 2 * (C.safe : ℝ) :=
    le_trans (mul_le_mul_of_nonneg_right (by linarith) hnn) hs
  rw [h2] at this
  have : (pairs n : ℝ) ≤ 9 * (C.safe : ℝ) := by linarith
  exact_mod_cast this

/-- **Proposition 3 under (BCG-AL)**, at classes with (1 − ε)·δ₀ > 1/9: eventually,
every Fo-free admissible configuration above C(n,2)/25 is dominated by one that is
neither S6 nor S11. -/
theorem prop3_al {ε : ℝ} (hε1 : ε < 1) (H : BCG.Hyp (W0 ε) atTop) (a : Fin 12)
    (ha : 1 / 9 < (1 - ε) * capCol a) :
    ∀ᶠ n in atTop, cls n = a → ∀ C : Config, GAdm C → C.FoFree → C.n = n →
      pairs C.n ≤ 25 * C.safe →
      ∃ C' : Config, GAdm C' ∧ C'.FoFree ∧ C'.n = n ∧ C.safe ≤ C'.safe ∧
        ¬ (IsS6 C' ∨ IsS11 C') := by
  filter_upwards [witness_nine hε1 le_rfl H a ha] with n hw hcls C hC hfo hCn habove
  obtain ⟨M, g, f, m, hMn, h9⟩ := hw hcls
  exact prop3 n M g f hMn m h9 C hC hfo hCn habove

/-! ## Odd n: the 1/16 threshold -/

/-- At odd n an S6 has SAFE ≤ 1: one of its foreign primes is 2. -/
theorem s6_odd (C : Config) (hC : GAdm C) (h6 : IsS6 C) (hodd : C.n % 2 = 1) : C.safe ≤ 1 := by
  obtain ⟨r1, t1, r2, t2, hp, h12⟩ := h6
  have x1 : CPart.fr r1 t1 ∈ C.parts := hp.mem_iff.mpr (by simp)
  have x2 : CPart.fr r2 t2 ∈ C.parts := hp.mem_iff.mpr (by simp)
  have p1 : r1.Prime := (hC.2.2.1 _ x1).1
  have p2 : r2.Prime := (hC.2.2.1 _ x2).1
  have hn : C.n = r1 + r2 := by
    simp only [Config.n, Config.sizes]; rw [(hp.map _).sum_eq]; simp [CPart.sizeC]
  have hr1 : r1 = 2 := by
    rcases p1.eq_two_or_odd with h | h
    · exact h
    · rcases p2.eq_two_or_odd with h' | h'
      · have := p1.two_le; omega
      · omega
  have := (TwoForeign.safe_le_orb_of x1).trans (orb_le_pairs _ _ _)
  rw [hr1] at this; simpa [pairs] using this

/-- **Proposition 3 at odd n**: a menu witness with C(n,2) ≤ 16·SAFE and SAFE ≥ 2 suffices. -/
theorem prop3_odd (n : ℕ) (hodd : n % 2 = 1) (M : Config) (hM : GAdm M) (hMf : M.FoFree)
    (hMn : M.n = n) (hMmenu : ¬ (IsS6 M ∨ IsS11 M)) (hM16 : pairs n ≤ 16 * M.safe)
    (hM2 : 2 ≤ M.safe)
    (C : Config) (hC : GAdm C) (hfo : C.FoFree) (hCn : C.n = n)
    (habove : pairs C.n ≤ 25 * C.safe) :
    ∃ C' : Config, GAdm C' ∧ C'.FoFree ∧ C'.n = n ∧ C.safe ≤ C'.safe ∧
      ¬ (IsS6 C' ∨ IsS11 C') := by
  obtain ⟨C', g, f, hn, hs, -⟩ := Prop1Final.prop1 C hC hfo habove
  by_cases hoff : IsS6 C' ∨ IsS11 C'
  · refine ⟨M, hM, hMf, hMn, ?_, hMmenu⟩
    rcases hoff with h6 | ⟨F, c, d, r1, t1, r2, t2, hp, hr⟩
    · have := s6_odd C' g h6 (by rw [hn, hCn]; exact hodd); omega
    · have := TwoForeign.s11_ceiling_lt C' g hp hr
      rw [hn, hCn] at this; omega
  · exact ⟨C', g, f, hn.trans hCn, hs, hoff⟩

/-- At a class with (1 − ε)·δ₀ > 1/16 the witness eventually clears C(n,2)/16 with SAFE ≥ 2. -/
theorem witness_sixteen {ε : ℝ} (hε1 : ε < 1) {L : Filter ℕ} (hL : L ≤ atTop)
    (H : BCG.Hyp (W0 ε) L) (a : Fin 12) (ha : 1 / 16 < (1 - ε) * capCol a) :
    ∀ᶠ n in L, cls n = a → ∃ C : Config, GAdm C ∧ C.FoFree ∧ ¬ (IsS6 C ∨ IsS11 C) ∧
      C.n = n ∧ pairs n ≤ 16 * C.safe ∧ 2 ≤ C.safe := by
  have hk : ∀ᶠ n : ℕ in atTop, (spec0 ε a).kap / n ≤ (1 - ε) * capCol a - 1 / 16 := by
    have ht := tendsto_const_div_atTop_nhds_zero_nat (spec0 ε a).kap
    exact ht.eventually (ge_mem_nhds (by linarith))
  filter_upwards [sigma0_menu hε1 hL H, hL hk, hL (eventually_ge_atTop 8)] with n hC hkn h8 hcls
  obtain ⟨C, g, f, m, hn, hs⟩ := hC
  refine ⟨C, g, f, m, hn, ?_⟩
  rw [hcls] at hs
  have h2 : ((n : ℝ) * (n - 1)) = 2 * (pairs n : ℝ) := by
    have := two_pairs n
    have : ((2 * pairs n : ℕ) : ℝ) = ((n * (n - 1) : ℕ) : ℝ) := by rw [this]
    push_cast [Nat.cast_sub (show 1 ≤ n by omega)] at this; linarith
  have hnn : (0 : ℝ) ≤ n * (n - 1) := by rw [h2]; positivity
  have : (1 / 16 : ℝ) * (n * (n - 1)) ≤ 2 * (C.safe : ℝ) :=
    le_trans (mul_le_mul_of_nonneg_right (by linarith) hnn) hs
  rw [h2] at this
  have h16 : (pairs n : ℝ) ≤ 16 * (C.safe : ℝ) := by linarith
  have h16' : pairs n ≤ 16 * C.safe := by exact_mod_cast h16
  have hp8 : 28 ≤ pairs n := (show pairs 8 = 28 by decide) ▸ pairs_mono h8
  exact ⟨h16', by omega⟩

/-- **Proposition 3 under (BCG-AL) at an odd class** with (1 − ε)·δ₀ > 1/16. -/
theorem prop3_al_odd {ε : ℝ} (hε1 : ε < 1) (H : BCG.Hyp (W0 ε) atTop) (a : Fin 12)
    (hodd : a.val % 2 = 1) (ha : 1 / 16 < (1 - ε) * capCol a) :
    ∀ᶠ n in atTop, cls n = a → ∀ C : Config, GAdm C → C.FoFree → C.n = n →
      pairs C.n ≤ 25 * C.safe →
      ∃ C' : Config, GAdm C' ∧ C'.FoFree ∧ C'.n = n ∧ C.safe ≤ C'.safe ∧
        ¬ (IsS6 C' ∨ IsS11 C') := by
  filter_upwards [witness_sixteen hε1 le_rfl H a ha] with n hw hcls C hC hfo hCn habove
  obtain ⟨M, g, f, m, hMn, h16, h2⟩ := hw hcls
  have hn : n % 2 = 1 := by
    have : (cls n).val = n % 12 := rfl
    rw [hcls] at this; omega
  exact prop3_odd n hn M g f hMn m h16 h2 C hC hfo hCn habove

/-! ## The class check at ε ≤ 0.129 -/

theorem sqrt_lt {x b : ℝ} (hb : 0 < b) (h : x < b ^ 2) : √x < b := by
  rcases le_or_gt x 0 with hx | hx
  · rw [Real.sqrt_eq_zero'.mpr hx]; exact hb
  · exact (Real.sqrt_lt' hb).mpr h

/-- Even classes clear 1/9 and odd classes clear 1/16 once ε ≤ 0.129. -/
theorem class_check {ε : ℝ} (hε : ε ≤ 129 / 1000) (a : Fin 12) :
    (a.val % 2 = 0 → 1 / 9 < (1 - ε) * capCol a) ∧
    (a.val % 2 = 1 → 1 / 16 < (1 - ε) * capCol a) := by
  have s2 : √2 < 1.41422 := sqrt_lt (by norm_num) (by norm_num)
  have s3 : √3 < 1.732051 := sqrt_lt (by norm_num) (by norm_num)
  have s6 : √6 < 2.449490 := sqrt_lt (by norm_num) (by norm_num)
  have hε' : (871 / 1000 : ℝ) ≤ 1 - ε := by linarith
  fin_cases a <;> simp only [capCol] <;> norm_num <;> nlinarith

/-- **Proposition 3 under (BCG-AL), every class, ε ≤ 0.129.** -/
theorem prop3_al_all {ε : ℝ} (hε : ε ≤ 129 / 1000) (H : BCG.Hyp (W0 ε) atTop) :
    ∀ᶠ n in atTop, ∀ C : Config, GAdm C → C.FoFree → C.n = n →
      pairs C.n ≤ 25 * C.safe →
      ∃ C' : Config, GAdm C' ∧ C'.FoFree ∧ C'.n = n ∧ C.safe ≤ C'.safe ∧
        ¬ (IsS6 C' ∨ IsS11 C') := by
  have hε1 : ε < 1 := by linarith
  have hall : ∀ a : Fin 12, ∀ᶠ n in atTop, cls n = a → ∀ C : Config, GAdm C → C.FoFree →
      C.n = n → pairs C.n ≤ 25 * C.safe →
      ∃ C' : Config, GAdm C' ∧ C'.FoFree ∧ C'.n = n ∧ C.safe ≤ C'.safe ∧
        ¬ (IsS6 C' ∨ IsS11 C') := by
    intro a
    rcases Nat.mod_two_eq_zero_or_one a.val with h | h
    · exact prop3_al hε1 H a ((class_check hε a).1 h)
    · exact prop3_al_odd hε1 H a h ((class_check hε a).2 h)
  rw [← Filter.eventually_all] at hall
  filter_upwards [hall] with n hn
  exact hn (cls n) rfl

end LadderWitness
