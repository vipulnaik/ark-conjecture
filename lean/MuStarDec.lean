import PartEF
import PartE1
import PartEMu

/-!
# μ\*_dec: the value of the coherent decomposition gadget

`muStarDec n` is the best SAFE score over the coherent decompositions n = F·p^b + r that
`PartEF` (F ≥ 2) and `PartE1` (F = 1) realise: p, q, r prime, q odd, q ∣ r − 1, r ∤ p^b − 1,
r ∤ F, F ≥ 1, b ≥ 1. It is computable (a finite search; `scripts/mu_dec.c`) and
**μ\*_dec(n) ≤ μ\*(n)** (`muStarDec_le`), the way μ\*_VT ≤ μ\*. Every number-theoretic lower
bound in `NTGadgetsGen`, `NTShparlinski`, `NTLevel` and `NTBhargava` passes through it
(`gbound_le_muStarDec_gen`, `gbound_le_muStarDec_one`). See `decomposition-value.md`.
-/

namespace MuStarDec

open Part0Mu

/-- An admissible decomposition (F, p, b, q, r) of n. -/
def Adm (n F p b q r : ℕ) : Prop :=
  1 ≤ F ∧ p.Prime ∧ 1 ≤ b ∧ q.Prime ∧ q % 2 = 1 ∧ r.Prime ∧ q ∣ r - 1 ∧ ¬ r ∣ p ^ b - 1 ∧
    ¬ r ∣ F ∧ n = F * p ^ b + r

/-- The score of a tuple. -/
def score (t : ℕ × ℕ × ℕ × ℕ × ℕ) : ℕ :=
  (SigmaHalf.cfg t.2.1 t.2.2.2.1 t.1 (t.2.1 ^ t.2.2.1) t.2.2.2.2).safe

open Classical in
/-- The admissible tuples (F, p, b, q, r) of n. -/
noncomputable def tuples (n : ℕ) : Finset (ℕ × ℕ × ℕ × ℕ × ℕ) :=
  (Finset.range (n + 1) ×ˢ Finset.range (n + 1) ×ˢ Finset.range (n + 1) ×ˢ Finset.range (n + 1) ×ˢ
    Finset.range (n + 1)).filter (fun t => Adm n t.1 t.2.1 t.2.2.1 t.2.2.2.1 t.2.2.2.2)

/-- **μ\*_dec(n)**: the best score of an admissible decomposition (0 if there is none). -/
noncomputable def muStarDec (n : ℕ) : ℕ := (tuples n).sup score

/-- Each admissible decomposition's score is realised: score ≤ μ\*(n). -/
theorem score_le_muStar {n F p b q r : ℕ} (h : Adm n F p b q r) :
    (SigmaHalf.cfg p q F (p ^ b) r).safe ≤ muStar n := by
  obtain ⟨hF, hp, hb, hq, hqo, hr, hqr, hco, hrF, hn⟩ := h
  have : Fact p.Prime := ⟨hp⟩
  have : Fact r.Prime := ⟨hr⟩
  rcases Nat.lt_or_ge F 2 with hF2 | hF2
  · have hF1 : F = 1 := by omega
    subst hF1
    obtain ⟨X, _, _, G, hX, ⟨ch⟩, horb⟩ :=
      PartE1.partE_F1_exists p q r b (by omega) hq hqo hqr hco
    have hX2 : 2 ≤ Fintype.card X := by rw [hX]; have := hr.two_le; omega
    have hmu := PartEMu.mu_ge G hp hq ch hX2 horb
    rw [hX] at hmu; rw [hn, one_mul]; exact hmu
  · have : Fact (1 < F) := ⟨by omega⟩
    obtain ⟨X, _, _, G, hX, ⟨ch⟩, horb⟩ :=
      PartEF.partE_F_exists (F := F) (r := r) p q b (by omega) hq hqo hqr hco hrF
    have hX2 : 2 ≤ Fintype.card X := by rw [hX]; have := hr.two_le; omega
    have hmu := PartEMu.mu_ge G hp hq ch hX2 horb
    rw [hX] at hmu; rw [hn]; exact hmu

/-- **μ\*_dec ≤ μ\***. -/
theorem muStarDec_le (n : ℕ) : muStarDec n ≤ muStar n := by
  unfold muStarDec
  refine Finset.sup_le fun t ht => ?_
  classical
  simp only [tuples, Finset.mem_filter] at ht
  exact score_le_muStar ht.2

/-- Every admissible decomposition's score is at most μ\*_dec. -/
theorem le_muStarDec {n F p b q r : ℕ} (h : Adm n F p b q r) :
    (SigmaHalf.cfg p q F (p ^ b) r).safe ≤ muStarDec n := by
  classical
  obtain ⟨hF, hp, hb, hq, hqo, hr, hqr, hco, hrF, hn⟩ := h
  have hpb : p ≤ p ^ b := Nat.le_self_pow (by omega) p
  have hbp : b < p ^ b := Nat.lt_pow_self hp.one_lt
  have hFc : F ≤ F * p ^ b := Nat.le_mul_of_pos_right F (pow_pos hp.pos b)
  have hcF : p ^ b ≤ F * p ^ b := Nat.le_mul_of_pos_left _ (by omega)
  have hqr' : q ≤ r := by
    have := Nat.le_of_dvd (by have := hr.two_le; omega) hqr; omega
  have hmem : (F, p, b, q, r) ∈ tuples n := by
    simp only [tuples, Finset.mem_filter, Finset.mem_product, Finset.mem_range]
    exact ⟨⟨by omega, by omega, by omega, by omega, by omega⟩,
      hF, hp, hb, hq, hqo, hr, hqr, hco, hrF, hn⟩
  exact Finset.le_sup (f := score) hmem

end MuStarDec
