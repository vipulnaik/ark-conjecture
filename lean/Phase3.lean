/-
# Phase 3, first step: table rows as Lean facts — the lower half

`formalisation-rationale.md`'s phase 3 asks for B(n) as a checkable function so that individual
table rows can be verified.  This file does the half that needs no enumeration: a table row's
**witness** is a realisable configuration (`PartEMu.RealCfg`), so Part E (`PartEMu.real_le_mu`,
unconditional — no `HypHuppert`) turns its score into a lower bound on μ\*(n).

* `mu_ge_two_part` — one class of F blocks of 𝔽_{p^b} at full twist beside one foreign block ℤ/r
  with a q-power twist t ∣ r − 1, coherent (r ∤ F·(p^b − 1)): REFINED ≤ μ\*(F·p^b + r).
* `mu_ge_one_class` — one class alone: REFINED ≤ μ\*(F·p^b).
* Rows: **μ\*(2759) ≥ 175813** and **μ\*(2183) ≥ 114413** (the table's two values below 0.05,
  2759 the range minimiser), μ\*(10) ≥ 20, μ\*(12) ≥ 18, μ\*(15) ≥ 30.

The upper half (μ\*(n) ≤ B(n) at a given n) needs Part 0 (`Part0Mu.muStar_le`, given
`HypHuppert`) and a check that no admissible configuration at n scores above B — Proposition 1
(`Prop1Final.prop1`) reduces that to a finite family, which is the next step.
-/
import PartEMu

namespace Phase3
open E6 ArkCore PartEMu Part0Mu

/-- One class beside one foreign block, as a realisable configuration. -/
def cfg2 (p q F b r t : ℕ) : Config :=
  PartEG.cfgM p q (m := 1) ![F] ![b] (k := 1) ![r] ![t]

/-- One class alone. -/
def cfg1 (p q F b : ℕ) : Config :=
  PartEG.cfgM p q (m := 1) ![F] ![b] (k := 0) ![] ![]

theorem cfg2_real {p q F b r t f : ℕ} (hF : 1 ≤ F) (hb : 1 ≤ b) (hr : r.Prime) (ht : t ∣ r - 1)
    (htq : t = q ^ f) (hcoh : ¬ r ∣ F * (p ^ b - 1)) : RealCfg (cfg2 p q F b r t) := by
  refine ⟨1, ![F], ![b], 1, ![r], ![t], ?_, rfl, ?_, ?_, ?_, ?_⟩
  · intro i; fin_cases i; exact ⟨hF, hb⟩
  · intro i j _; exact Subsingleton.elim i j
  · intro j; fin_cases j; exact hr
  · intro j; fin_cases j; exact ⟨ht, f, htq⟩
  · intro j i; fin_cases j; fin_cases i; exact hcoh

theorem cfg1_real {p q F b : ℕ} (hF : 1 ≤ F) (hb : 1 ≤ b) : RealCfg (cfg1 p q F b) := by
  refine ⟨1, ![F], ![b], 0, ![], ![], ?_, rfl, ?_, ?_, ?_, ?_⟩
  · intro i; fin_cases i; exact ⟨hF, hb⟩
  · intro i; exact i.elim0
  · intro j; exact j.elim0
  · intro j; exact j.elim0
  · intro j; exact j.elim0

theorem cfg2_n (p q F b r t : ℕ) : (cfg2 p q F b r t).n = F * p ^ b + r := by
  simp [cfg2, PartEG.cfgM_n]

theorem cfg1_n (p q F b : ℕ) : (cfg1 p q F b).n = F * p ^ b := by
  simp [cfg1, PartEG.cfgM_n]

/-- **A two-part witness bounds μ\* below**, unconditionally. -/
theorem mu_ge_two_part {p q F b r t f : ℕ} (hp : p.Prime) (hq : q.Prime) (hF : 1 ≤ F)
    (hb : 1 ≤ b) (hr : r.Prime) (ht : t ∣ r - 1) (htq : t = q ^ f)
    (hcoh : ¬ r ∣ F * (p ^ b - 1)) :
    (cfg2 p q F b r t).refined ≤ muStar (F * p ^ b + r) := by
  have h := real_le_mu (C := cfg2 p q F b r t) hp hq (cfg2_real hF hb hr ht htq hcoh)
    (by rw [cfg2_n]; have := hr.two_le; omega)
  rwa [cfg2_n] at h

/-- **A one-class witness bounds μ\* below**, unconditionally. -/
theorem mu_ge_one_class {p q F b : ℕ} (hp : p.Prime) (hq : q.Prime) (hF : 1 ≤ F) (hb : 1 ≤ b) :
    (cfg1 p q F b).refined ≤ muStar (F * p ^ b) := by
  have h2 : 2 ≤ F * p ^ b := by
    have : 2 ≤ p ^ b := le_trans hp.two_le (Nat.le_self_pow (by omega) p)
    calc 2 ≤ p ^ b := this
      _ ≤ F * p ^ b := Nat.le_mul_of_pos_left _ hF
  have h := real_le_mu (C := cfg1 p q F b) hp hq (cfg1_real hF hb) (by rw [cfg1_n]; exact h2)
  rwa [cfg1_n] at h

/-! ## Rows of `outputs/mu_table_ladder.csv` -/

/-- n = 2759, the range minimiser: `p=653 q=11: 2x653 + 1x1453*`, B = 175813. -/
theorem mu_ge_2759 : 175813 ≤ muStar 2759 := by
  have h := mu_ge_two_part (p := 653) (q := 11) (F := 2) (b := 1) (r := 1453) (t := 121) (f := 2)
    (by norm_num) (by norm_num) (by norm_num) le_rfl (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)
  have e : (cfg2 653 11 2 1 1453 121).refined = 175813 := by decide
  rw [e] at h; simpa using h

/-- n = 2183: `p=251 q=13: 6x251 + 1x677*`, B = 114413. -/
theorem mu_ge_2183 : 114413 ≤ muStar 2183 := by
  have h := mu_ge_two_part (p := 251) (q := 13) (F := 6) (b := 1) (r := 677) (t := 169) (f := 2)
    (by norm_num) (by norm_num) (by norm_num) le_rfl (by norm_num) (by norm_num) (by norm_num)
    (by norm_num)
  have e : (cfg2 251 13 6 1 677 169).refined = 114413 := by decide
  rw [e] at h; simpa using h

/-- n = 10: `p=5 q=2: 2x5`, B = 20. -/
theorem mu_ge_10 : 20 ≤ muStar 10 := by
  have h := mu_ge_one_class (p := 5) (q := 2) (F := 2) (b := 1) (by norm_num) (by norm_num)
    (by norm_num) le_rfl
  have e : (cfg1 5 2 2 1).refined = 20 := by decide
  rw [e] at h; simpa using h

/-- n = 12: `p=2 q=2: 3x4`, B = 18. -/
theorem mu_ge_12 : 18 ≤ muStar 12 := by
  have h := mu_ge_one_class (p := 2) (q := 2) (F := 3) (b := 2) (by norm_num) (by norm_num)
    (by norm_num) (by norm_num)
  have e : (cfg1 2 2 3 2).refined = 18 := by decide
  rw [e] at h; simpa using h

/-- n = 15: `p=5 q=2: 3x5`, B = 30. -/
theorem mu_ge_15 : 30 ≤ muStar 15 := by
  have h := mu_ge_one_class (p := 5) (q := 2) (F := 3) (b := 1) (by norm_num) (by norm_num)
    (by norm_num) le_rfl
  have e : (cfg1 5 2 3 1).refined = 30 := by decide
  rw [e] at h; simpa using h

end Phase3
