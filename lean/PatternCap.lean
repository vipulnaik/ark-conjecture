import Mathlib

/-!
# `orbital-evasiveness-notes.md` Theorem 9.1 (pattern cap), circulant core

The theorem's proof reduces, via a block system with blocks of size q (point
stabilisers of a nilpotent group are subnormal, with index-q steps), to the
intra-block orbitals: circulants `C_q(d)` on `ZMod q`, i.e. `x ~ y ↔ y - x = ±d`.
This file proves the circulant facts:

* `no_triangle` — for q prime, q ≠ 3, d ≠ 0, `C_q(d)` has no triangle
  (clique number ≤ 2);
* `nbr_two` — every vertex has at most the two neighbours `x ± d`, so no
  clique has four vertices (`no_four_clique`): clique number ≤ 3 always;
* `triangle_three` — at q = 3 the circulant is a triangle.

The block-system reduction itself (group level) is not formalised.
-/

namespace PatternCap

/-- The circulant adjacency `C_q(d)`. -/
def Adj {q : ℕ} (d x y : ZMod q) : Prop := y - x = d ∨ y - x = -d

theorem triangle_forces {q : ℕ} {d a b c : ZMod q} (hb : b ≠ c)
    (h1 : Adj d a b) (h2 : Adj d a c) (h3 : Adj d b c) : 3 * d = 0 ∨ d = 0 := by
  unfold Adj at *
  rcases h1 with h1 | h1 <;> rcases h2 with h2 | h2
  · exact absurd (by linear_combination h1 - h2) hb
  · rcases h3 with h3 | h3
    · left; linear_combination h2 - h1 - h3
    · right; linear_combination h2 - h1 - h3
  · rcases h3 with h3 | h3
    · right; linear_combination h1 - h2 + h3
    · left; linear_combination h1 - h2 + h3
  · exact absurd (by linear_combination h1 - h2) hb

/-- **Clique number ≤ 2 for q ≠ 3**: a prime q ≠ 3 and d ≠ 0 give no triangle. -/
theorem no_triangle {q : ℕ} [Fact q.Prime] (hq : q ≠ 3) {d a b c : ZMod q} (hd : d ≠ 0)
    (hb : b ≠ c) (h1 : Adj d a b) (h2 : Adj d a c) (h3 : Adj d b c) : False := by
  rcases triangle_forces hb h1 h2 h3 with h | h
  · have h3 : (3 : ZMod q) ≠ 0 := by
      intro h0
      have : (q : ℕ) ∣ 3 := (ZMod.natCast_eq_zero_iff 3 q).mp (by exact_mod_cast h0)
      have := (Nat.prime_dvd_prime_iff_eq (Fact.out) Nat.prime_three).mp this
      exact hq this
    exact hd ((mul_eq_zero.mp h).resolve_left h3)
  · exact hd h

/-- Every neighbour of x is x + d or x − d. -/
theorem nbr_two {q : ℕ} {d x y : ZMod q} (h : Adj d x y) : y = x + d ∨ y = x - d := by
  rcases h with h | h
  · left; linear_combination h
  · right; linear_combination h

/-- **Clique number ≤ 3 always**: no four pairwise-adjacent distinct vertices. -/
theorem no_four_clique {q : ℕ} {d a b c e : ZMod q} (hbc : b ≠ c) (hbe : b ≠ e) (hce : c ≠ e)
    (hb : Adj d a b) (hc : Adj d a c) (he : Adj d a e) : False := by
  rcases nbr_two hb with rfl | rfl <;> rcases nbr_two hc with rfl | rfl <;>
    rcases nbr_two he with rfl | rfl <;> simp_all

/-- At q = 3 the circulant `C_3(1)` is a triangle. -/
theorem triangle_three : Adj (1 : ZMod 3) 0 1 ∧ Adj (1 : ZMod 3) 0 2 ∧ Adj (1 : ZMod 3) 1 2 := by
  unfold Adj; decide

end PatternCap
