import ArkCore

/-!
# solvable-relaxation, Proposition 2 (arithmetic core)

`notes/solvable-relaxation.md` §2. For an orbit of size `s = F·c` split into
`F` blocks of size `c`, the within-block class has `F·pairs c` pairs and the
cross class (at least `F/2` blocks against each, `≥ (F/2)·c²` pairs) is
strictly larger, so it never binds; the orbit is worth `s(c-1)/2`.
-/

namespace SolvableRelaxation

open ArkCore

/-- The orbit value: `F` blocks of size `c` give `F·pairs c`, i.e. `2·value = s(c-1)`. -/
theorem orbit_value (F c : Nat) : 2 * (F * pairs c) = (F * c) * (c - 1) := by
  rw [Nat.mul_left_comm, two_pairs, Nat.mul_assoc]

/-- Cross classes do not bind: with `2m ≥ F` and `c ≥ 1`, `F·pairs c < m·c²`. -/
theorem cross_not_binding (F m c : Nat) (hF : 1 ≤ F) (hm : F ≤ 2 * m) (hc : 1 ≤ c) :
    F * pairs c < m * (c * c) := by
  have h2 := two_pairs c
  have hlt : c * (c - 1) < c * c := Nat.mul_lt_mul_of_pos_left (by omega) (by omega)
  have : 2 * (F * pairs c) < 2 * (m * (c * c)) := by
    calc 2 * (F * pairs c) = F * (c * (c - 1)) := by rw [← h2, Nat.mul_left_comm]
      _ < F * (c * c) := Nat.mul_lt_mul_of_pos_left hlt (by omega)
      _ ≤ 2 * m * (c * c) := Nat.mul_le_mul_right _ hm
      _ = 2 * (m * (c * c)) := Nat.mul_assoc _ _ _
  omega

/-! ## Proposition 1, model form: δ_solv < 1/2 off prime powers

In the arithmetic model, a configuration's value is at most the score of its
smallest part. With two or more parts the smallest has size `a ≤ n/2`, worth
at most `pairs a`; with one part (a single orbit fused into blocks of a proper
divisor size `Q`) it is worth `(n/Q)·pairs Q`. Both are strictly below half of
`pairs n`. -/

/-- Two or more parts: `2·pairs a < pairs n` when `2a ≤ n` and `n ≥ 2`. -/
theorem multi_part_lt_half (a n : Nat) (ha : 2 * a ≤ n) (hn : 2 ≤ n) :
    2 * pairs a < pairs n := by
  have h1 := two_pairs a; have h2 := two_pairs n
  have : 2 * (2 * pairs a) < 2 * pairs n := by
    rw [h1, h2]
    rcases Nat.eq_zero_or_pos a with rfl | hpos
    · simp; exact Nat.mul_pos (by omega) (by omega)
    · calc 2 * (a * (a - 1)) = (2 * a) * (a - 1) := (Nat.mul_assoc _ _ _).symm
        _ ≤ n * (a - 1) := Nat.mul_le_mul_right _ ha
        _ < n * (n - 1) := Nat.mul_lt_mul_of_pos_left (by omega) (by omega)
  omega

/-- One part fused at a proper divisor `Q` (so `2Q ≤ n`): `2·(n/Q)·pairs Q < pairs n`. -/
theorem fused_lt_half (n Q : Nat) (hQ : Q ∣ n) (hQn : Q < n) (hQ1 : 1 ≤ Q) :
    2 * ((n / Q) * pairs Q) < pairs n := by
  obtain ⟨k, rfl⟩ := hQ
  have hk : 2 ≤ k := by
    rcases k with _ | _ | k
    · simp at hQn
    · simp at hQn
    · omega
  have hdiv : Q * k / Q = k := Nat.mul_div_cancel_left k (by omega)
  rw [hdiv]
  have h1 := two_pairs Q; have h2 := two_pairs (Q * k)
  have : 2 * (2 * (k * pairs Q)) < 2 * pairs (Q * k) := by
    rw [h2, Nat.mul_left_comm 2 k, h1]
    have hQk : Q * k - 1 ≥ 2 * (Q - 1) + 1 := by
      have : Q * k ≥ Q * 2 := Nat.mul_le_mul_left _ hk
      omega
    calc 2 * (k * (Q * (Q - 1))) = (Q * k) * (2 * (Q - 1)) := by
          rw [Nat.mul_comm Q k, Nat.mul_assoc k Q, Nat.mul_left_comm 2 k, Nat.mul_left_comm 2 Q]
      _ < (Q * k) * (Q * k - 1) := Nat.mul_lt_mul_of_pos_left (by omega) (Nat.mul_pos (by omega) (by omega))
  omega

end SolvableRelaxation
