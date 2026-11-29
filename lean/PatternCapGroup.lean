import Mathlib

/-!
# `orbital-evasiveness-notes.md` Theorem 9.1, group step

A transitive q-group's point stabiliser `T_v` lies in a subgroup `H` with
`[H : T_v] = q` (`exists_block`); the `H`-orbit of `v` — a block of the block
system `{h·(H·v)}` — has exactly `q` points (`block_card`). The image of `H` on
that block is a q-group of degree q, hence of order q and regular
(`block_regular`: the image has order q). Identifying the block with `ZMod q`
via the regular action is what turns the intra-block orbitals into the
circulants `C_q(d)` of `PatternCap`; that identification is not written out.
-/

namespace PatternCapGroup
open MulAction Subgroup

variable {G V : Type*} [Group G] [Finite G] [MulAction G V] {q : ℕ} [hq : Fact q.Prime]

/-- The step above the stabiliser: some `H ≥ T_v` has `[H : T_v] = q`. -/
theorem exists_block (hG : IsPGroup q G) (v : V) (hne : stabilizer G v ≠ ⊤) :
    ∃ H : Subgroup G, stabilizer G v ≤ H ∧ (stabilizer G v).relIndex H = q := by
  obtain ⟨N, hN⟩ := hG.exists_card_eq
  obtain ⟨n, hn⟩ := (hG.to_subgroup (stabilizer G v)).exists_card_eq
  have hlt : n < N := by
    by_contra h
    have hle : Nat.card G ≤ Nat.card (stabilizer G v) := by
      rw [hN, hn]; exact Nat.pow_le_pow_right hq.out.pos (by omega)
    exact hne (Subgroup.eq_top_of_card_eq _ (le_antisymm (Subgroup.card_le_card_group _) hle))
  have hdvd : q ^ (n + 1) ∣ Nat.card G := hN ▸ Nat.pow_dvd_pow q (by omega)
  obtain ⟨K, hK, hle⟩ := Sylow.exists_subgroup_card_pow_succ hdvd hn
  refine ⟨K, hle, ?_⟩
  have e := relIndex_mul_card (stabilizer G v) K
  rw [inf_of_le_left hle, hK, hn, pow_succ] at e
  exact Nat.eq_of_mul_eq_mul_right (pow_pos hq.out.pos n) (by rw [e, mul_comm])

omit [Finite G] hq in
theorem stab_sub (H : Subgroup G) (v : V) :
    stabilizer H v = (stabilizer G v).subgroupOf H := by
  ext g; simp [mem_stabilizer_iff, Subgroup.smul_def]

/-- **The block has q points.** -/
theorem block_card (hG : IsPGroup q G) (v : V) (hne : stabilizer G v ≠ ⊤) :
    ∃ H : Subgroup G, stabilizer G v ≤ H ∧ (orbit H v).ncard = q := by
  obtain ⟨H, hle, hi⟩ := exists_block hG v hne
  exact ⟨H, hle, by rw [← index_stabilizer, stab_sub]; exact hi⟩

/-- **The block group is regular**: a q-group acting faithfully and transitively on
q points (`Q ≤ Perm B`, `|B| = q`) has order q. -/
theorem block_regular {B : Type*} [Fintype B] [DecidableEq B] (hB : Fintype.card B = q)
    (Q : Subgroup (Equiv.Perm B)) (hQ : IsPGroup q Q)
    (htr : ∀ a b : B, ∃ g ∈ Q, g a = b) : Nat.card Q = q := by
  obtain ⟨a, ha⟩ := hQ.exists_card_eq
  -- |Q| divides q! and is a power of q, so a ≤ 1; transitivity forces a ≥ 1.
  have hdvd : Nat.card Q ∣ q.factorial := by
    rw [← hB, ← Fintype.card_perm, ← Nat.card_eq_fintype_card]; exact Subgroup.card_subgroup_dvd_card Q
  have ha1 : a ≤ 1 := by
    by_contra h
    have : q ^ 2 ∣ q.factorial := (Nat.pow_dvd_pow q (by omega)).trans (ha ▸ hdvd)
    have hq1 : 1 ≤ q := hq.out.pos
    obtain ⟨r, hr⟩ : ∃ r, q = r + 1 := ⟨q - 1, by omega⟩
    rw [hr, Nat.factorial_succ, pow_two, ← hr] at this
    have h2 : q ∣ r.factorial := Nat.dvd_of_mul_dvd_mul_left hq.out.pos this
    have := (Nat.Prime.dvd_factorial hq.out).mp h2
    omega
  have hB0 : Nonempty B := Fintype.card_pos_iff.mp (hB ▸ hq.out.pos)
  obtain ⟨x⟩ := hB0
  have hne : Nat.card Q ≠ 1 := by
    intro h1
    have hq2 := hq.out.two_le
    have : ∃ y : B, y ≠ x := by
      by_contra hc; simp only [not_exists, not_not] at hc
      have : Fintype.card B ≤ 1 := Fintype.card_le_one_iff.mpr (fun a b => (hc a).trans (hc b).symm)
      omega
    obtain ⟨y, hy⟩ := this
    obtain ⟨g, hg, hgy⟩ := htr x y
    have : (⟨g, hg⟩ : Q) = 1 := (Nat.card_eq_one_iff_unique.mp h1).1.elim _ _
    have : g = 1 := congrArg Subtype.val this
    subst this; exact hy hgy.symm
  rcases Nat.lt_or_ge a 1 with h | h
  · exact absurd (by rw [ha]; simp [show a = 0 by omega]) hne
  · rw [ha, show a = 1 by omega, pow_one]

end PatternCapGroup
