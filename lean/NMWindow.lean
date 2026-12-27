import NMLadder
import NMOrbits

/-!
# m(p) ≤ 3p for large p: the window argument (`rv-mismatched-endpoints.md`, "A uniform bound")

The combinatorial core is in Lean: a family of disjoint iso-invariant classes, B + 1 of residue +u
and A of residue −u (u a unit mod p), lets {∅} plus a sub-family reach signed count 0 (mod p) once
A + B + 2 ≥ p. The classes themselves (the level-p class and the 4- and 6-regular circulant classes),
their residues (Lucas, Wilson) and their number (Turner per block, plus the rotation-orbit counts
on 2- and 3-subsets of ℤ/q) form the named hypothesis `HypCirculant`.
-/

open Equiv Finset Classical

namespace NMLadder

set_option linter.unusedSectionVars false

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- **Input for the window argument.** B + 1 classes of residue u and A of residue −u, disjoint,
iso-invariant, avoiding ∅, each with at most E edges. -/
structure HypWindow (p E A B : ℕ) (V : Type*) [Fintype V] [DecidableEq V] where
  cls : Fin (B + 1) ⊕ Fin A → Graph V → Prop
  inv : ∀ i, InvAll (cls i)
  noEmpty : ∀ i, ¬ cls i ∅
  disj : ∀ i j x, cls i x → cls j x → i = j
  small : ∀ i x, cls i x → x.card ≤ E
  u : ZMod p
  hu : u ≠ 0
  res : ∀ i, ((sgnOn univ (cls i) : ℤ) : ZMod p) = Sum.elim (fun _ => u) (fun _ => -u) i

/-- The signed count of a disjoint union of classes. -/
theorem sgnOn_union {ι : Type*} (T : Finset ι) (cls : ι → Graph V → Prop)
    (disj : ∀ i j x, cls i x → cls j x → i = j) :
    sgnOn univ (fun x => ∃ i ∈ T, cls i x) = ∑ i ∈ T, sgnOn univ (cls i) := by
  simp only [sgnOn, Finset.sum_filter]
  rw [Finset.sum_comm]
  refine Finset.sum_congr rfl fun x _ => ?_
  rw [← Finset.sum_filter, Finset.sum_const, nsmul_eq_mul]
  by_cases h : ∃ i ∈ T, cls i x
  · obtain ⟨i, hi, hx⟩ := h
    have : T.filter (fun j => cls j x) = {i} := by
      ext j; simp only [Finset.mem_filter, Finset.mem_singleton]
      exact ⟨fun ⟨_, hj⟩ => disj _ _ _ hj hx, fun h => h ▸ ⟨hi, hx⟩⟩
    rw [if_pos ⟨i, hi, hx⟩, this, Finset.card_singleton]; simp
  · rw [if_neg h]
    have : T.filter (fun j => cls j x) = ∅ := by
      rw [Finset.filter_eq_empty_iff]; exact fun j hj hx => h ⟨j, hj, hx⟩
    rw [this]; simp

/-- **The window argument.** If A + B + 2 ≥ p, then m(p) ≤ E. -/
theorem mFull_le_of_window {p E A B : ℕ} [hp : Fact p.Prime] (W : HypWindow p E A B V)
    (hAB : p ≤ A + B + 2) : mFull (V := V) p ≤ E := by
  -- the sub-family T, with 1 + (its signed count) = 0 in ZMod p
  have hT : ∃ T : Finset (Fin (B + 1) ⊕ Fin A),
      (1 : ZMod p) + ∑ i ∈ T, Sum.elim (fun _ => W.u) (fun _ => -W.u) i = 0 := by
    set t := (-W.u⁻¹).val with ht
    have htp : t < p := ZMod.val_lt _
    have hkey : (1 : ZMod p) + (t : ZMod p) * W.u = 0 := by
      rw [ht, ZMod.natCast_zmod_val, neg_mul, inv_mul_cancel₀ W.hu]; ring
    by_cases hle : t ≤ B + 1
    · refine ⟨(univ : Finset (Fin t)).map ((Fin.castLEEmb hle).trans Function.Embedding.inl), ?_⟩
      rw [Finset.sum_map]
      simpa using hkey
    · have hs : p - t ≤ A := by omega
      refine ⟨(univ : Finset (Fin (p - t))).map ((Fin.castLEEmb hs).trans Function.Embedding.inr), ?_⟩
      rw [Finset.sum_map]
      simp only [Function.Embedding.trans_apply, Function.Embedding.inr_apply, Sum.elim_inr,
        Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
      rw [Nat.cast_sub htp.le, ZMod.natCast_self]
      linear_combination hkey
  obtain ⟨T, hT⟩ := hT
  let g : Graph V → Prop := fun x => x = ∅ ∨ ∃ i ∈ T, W.cls i x
  have hsplit : sgnOn univ g = 1 + sgnOn univ (fun x => ∃ i ∈ T, W.cls i x) := by
    simp only [sgnOn, Finset.sum_filter, g]
    rw [show (1 : ℤ) = ∑ a : Graph V, if a = ∅ then (-1) ^ a.card else 0 by simp,
      ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl fun x _ => ?_
    by_cases h0 : x = ∅
    · subst h0
      have : ¬ ∃ i ∈ T, W.cls i ∅ := fun ⟨i, _, h⟩ => W.noEmpty i h
      simp [this]
    · simp only [h0, false_or, if_false, Finset.mem_univ, if_true]
      split_ifs <;> simp_all
  refine Nat.sInf_le ⟨g, ?_, Or.inl rfl, ?_, ?_⟩
  · intro σ x
    simp only [g]
    refine or_congr ?_ (exists_congr fun i => and_congr_right fun _ => W.inv i σ x)
    constructor
    · intro h; have := congrArg Finset.card h; rw [card_smul] at this; simpa using this
    · rintro rfl; simp
  · rw [hsplit, sgnOn_union T W.cls W.disj, Int.modEq_zero_iff_dvd,
      ← ZMod.intCast_zmod_eq_zero_iff_dvd]
    push_cast
    rw [← hT]
    congr 1
    exact Finset.sum_congr rfl fun i _ => W.res i
  · rintro x (rfl | ⟨i, -, hx⟩)
    · simp
    · exact W.small i x hx

/-- **The circulant input** at an odd prime p, n = kp + r (r ∈ {0, 1}, 1 ≤ k < p), q = (p − 1)/2:
the level-p class and the 6-regular circulant classes (B + 1 in all, residue u = k/2), and the
4-regular circulant classes (A of them, residue −k/2), with A ≥ ⌊q/2⌋ − 1 and
B ≥ ((q − 1)(q − 2) − 2)/6 full rotation orbits. This bundles Turner per block, the Lucas and
Wilson residues, and the rotation-orbit counts on 2- and 3-subsets of ℤ/q. -/
abbrev HypCirculant (p : ℕ) (V : Type*) [Fintype V] [DecidableEq V] :=
  HypWindow p (3 * p) (((p - 1) / 2 - 2) / 2)
    ((((p - 1) / 2 - 1) * ((p - 1) / 2 - 2) - 2) / 6) V

theorem window_count {p : ℕ} (hp : 29 ≤ p) :
    p ≤ ((p - 1) / 2 - 2) / 2 + (((p - 1) / 2 - 1) * ((p - 1) / 2 - 2) - 2) / 6 + 2 := by
  set q := (p - 1) / 2 with hq
  have hq12 : 14 ≤ q := by omega
  have hX : 13 * (q - 2) ≤ (q - 1) * (q - 2) := Nat.mul_le_mul_right _ (by omega)
  have hp' : p ≤ 2 * q + 2 := by omega
  omega

/-- **m(p) ≤ 3p for p ≥ 29**, given the circulant input. -/
theorem mFull_le_three_mul {p : ℕ} [Fact p.Prime] (hp : 29 ≤ p) (W : HypCirculant p V) :
    mFull (V := V) p ≤ 3 * p :=
  mFull_le_of_window W (window_count hp)

/-! ## The circulant input, with the orbit counts proved -/

/-- **The circulant input, orbit-indexed.** At p = 2q + 1: one class per full rotation orbit of
3-subsets of ℤ/q, plus the level-p class (residue u = k/2), and one per full rotation orbit of
2-subsets (residue −u). It bundles Turner per block and the Lucas and Wilson residues; the orbit
counts are proved (`card_orb_mul`, `card_full_ge`). -/
structure HypCirculantOrb (p q E : ℕ) [NeZero q] (V : Type*) [Fintype V] [DecidableEq V] where
  hpq : p = 2 * q + 1
  cls : Option (Orb q 3) ⊕ Orb q 2 → Graph V → Prop
  inv : ∀ i, InvAll (cls i)
  noEmpty : ∀ i, ¬ cls i ∅
  disj : ∀ i j x, cls i x → cls j x → i = j
  small : ∀ i x, cls i x → x.card ≤ E
  u : ZMod p
  hu : u ≠ 0
  res : ∀ i, ((sgnOn univ (cls i) : ℤ) : ZMod p) = Sum.elim (fun _ => u) (fun _ => -u) i

/-- Reindex to the `Fin` form of the window input. -/
noncomputable def HypCirculantOrb.toWindow {p q E : ℕ} [NeZero q] (W : HypCirculantOrb p q E V) :
    HypWindow p E (Fintype.card (Orb q 2)) (Fintype.card (Orb q 3)) V :=
  let e : Fin (Fintype.card (Orb q 3) + 1) ⊕ Fin (Fintype.card (Orb q 2)) ≃
      Option (Orb q 3) ⊕ Orb q 2 :=
    Equiv.sumCongr ((finSuccEquiv _).trans (Fintype.equivFin _).symm.optionCongr)
      (Fintype.equivFin _).symm
  { cls := fun i => W.cls (e i)
    inv := fun i => W.inv (e i)
    noEmpty := fun i => W.noEmpty (e i)
    disj := fun i j x hi hj => e.injective (W.disj _ _ x hi hj)
    small := fun i => W.small (e i)
    u := W.u
    hu := W.hu
    res := fun i => by rw [W.res (e i)]; rcases i with i | i <;> rfl }

theorem window_count_orb {q A B : ℕ} (hq : 14 ≤ q) (hA : q.choose 2 ≤ A * q + q)
    (hB : q.choose 3 ≤ B * q + q) : 2 * q + 1 ≤ A + B + 2 := by
  have h2 := Nat.descFactorial_eq_factorial_mul_choose q 2
  have h3 := Nat.descFactorial_eq_factorial_mul_choose q 3
  obtain ⟨m, rfl⟩ : ∃ m, q = m + 14 := ⟨q - 14, by omega⟩
  simp only [Nat.descFactorial, Nat.factorial] at h2 h3
  simp only [show m + 14 - 0 = m + 14 by omega, show m + 14 - 1 = m + 13 by omega,
    show m + 14 - 2 = m + 12 by omega] at h2 h3
  by_contra hcon
  push Not at hcon
  nlinarith

/-- **m(p) ≤ E for p ≥ 29** (E = 3p in the prime case), with the rotation-orbit counts proved. -/
theorem mFull_le_three_mul_orb {p q E : ℕ} [Fact p.Prime] [NeZero q] (hp : 29 ≤ p)
    (W : HypCirculantOrb p q E V) : mFull (V := V) p ≤ E := by
  refine mFull_le_of_window W.toWindow ?_
  have hq : 14 ≤ q := by have := W.hpq; omega
  have hA : q.choose 2 ≤ Fintype.card (Orb q 2) * q + q := by
    rw [card_orb_mul]; exact card_full_ge (Or.inl rfl)
  have hB : q.choose 3 ≤ Fintype.card (Orb q 3) * q + q := by
    rw [card_orb_mul]; exact card_full_ge (Or.inr rfl)
  have := window_count_orb hq hA hB
  rw [W.hpq]; omega

/-! ## The residues, from Lucas and Wilson -/

/-- **Lucas**: C(kp + r, p) ≡ k (mod p) for r < p. -/
theorem choose_lucas {p k r : ℕ} [hp : Fact p.Prime] (hr : r < p) :
    (((k * p + r).choose p : ℕ) : ZMod p) = k := by
  have h := @Choose.choose_modEq_choose_mod_mul_choose_div_nat (k * p + r) p p _
  have hpos := hp.out.pos
  rw [show (k * p + r) % p = r by rw [Nat.add_comm, Nat.add_mul_mod_self_right, Nat.mod_eq_of_lt hr],
    Nat.mod_self, show (k * p + r) / p = k by
      rw [Nat.add_comm, Nat.add_mul_div_right _ _ hpos, Nat.div_eq_of_lt hr, zero_add],
    Nat.div_self hpos, Nat.choose_zero_right, Nat.choose_one_right, one_mul] at h
  exact (ZMod.natCast_eq_natCast_iff _ _ _).mpr h

/-- A signed count over a set of graphs that all have e edges. -/
theorem sgnOn_const {S : Finset (Graph V)} {P : Graph V → Prop} {e : ℕ}
    (he : ∀ x, P x → x.card = e) : sgnOn S P = (-1) ^ e * (S.filter P).card := by
  unfold sgnOn
  rw [Finset.sum_congr rfl fun x hx => by rw [he x (Finset.mem_filter.mp hx).2], Finset.sum_const,
    nsmul_eq_mul, mul_comm]

/-- **Residue through a p-group**: if all members of an H-invariant P have e edges, its signed
count is (−1)^e times its number of H-fixed members (mod p). -/
theorem res_of_fixed {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    {P : Graph V → Prop} (hP : InvAll P) {e : ℕ} (he : ∀ x, P x → x.card = e) :
    ((sgnOn univ P : ℤ) : ZMod p) = (-1) ^ e * ((fixG H).filter P).card := by
  have := fixed_congr H hH P (hP.inv H)
  rw [(ZMod.intCast_eq_intCast_iff _ _ _).mpr this, sgnOn_const he]
  push_cast; ring

/-- **The circulant input, as fixed-member counts.** At p = 2q + 1, with a cofactor k prime to p
and an odd scale s (s = p^{a−1} for n − r = k·p^a): orbit-indexed disjoint iso-invariant classes
whose members have p·s edges (the level class), 3p·s (3-subset orbits) or 2p·s (2-subset orbits),
each with exactly k·q members fixed by a p-group H. This is the structural content of Turner per
block (which H-fixed graphs lie in which class); the residues then follow from the fixed-point
congruence, with no cycle count, Lucas or Wilson needed. -/
structure HypCirculantCounts (p q k s : ℕ) [NeZero q] (V : Type*) [Fintype V] [DecidableEq V] where
  hpq : p = 2 * q + 1
  hk : ¬ p ∣ k
  hs : Odd s
  cls : Option (Orb q 3) ⊕ Orb q 2 → Graph V → Prop
  inv : ∀ i, InvAll (cls i)
  noEmpty : ∀ i, ¬ cls i ∅
  disj : ∀ i j x, cls i x → cls j x → i = j
  H : Subgroup (Perm V)
  hH : IsPGroup p H
  edges : ∀ i x, cls i x →
    x.card = Sum.elim (Option.elim · (p * s) (fun _ => 3 * p * s)) (fun _ => 2 * p * s) i
  fixCount : ∀ i, ((fixG H).filter (cls i)).card = k * q

/-- **The counts give the residues**: u = −kq (≡ k/2) for the level and 3-subset classes, −u
for the 2-subset classes. -/
noncomputable def HypCirculantCounts.toOrb {p q k s : ℕ} [hp : Fact p.Prime] [NeZero q]
    (W : HypCirculantCounts p q k s V) : HypCirculantOrb p q (3 * p * s) V where
  hpq := W.hpq
  cls := W.cls
  inv := W.inv
  noEmpty := W.noEmpty
  disj := W.disj
  small := fun i x hx => by
    rw [W.edges i x hx]
    rcases i with (_ | _) | _
    · simp only [Sum.elim_inl, Option.elim_none]; nlinarith
    · simp only [Sum.elim_inl, Option.elim_some]; omega
    · simp only [Sum.elim_inr]; nlinarith
  u := -(k : ZMod p) * (q : ZMod p)
  hu := by
    have h2q : (2 : ZMod p) * q = -1 := by
      have : ((2 * q + 1 : ℕ) : ZMod p) = 0 := by rw [← W.hpq]; exact ZMod.natCast_self p
      push_cast at this; linear_combination this
    have hk : (k : ZMod p) ≠ 0 := by rw [Ne, ZMod.natCast_eq_zero_iff]; exact W.hk
    intro h
    have : (k : ZMod p) * (2 * q) = 0 := by linear_combination -2 * h
    rw [h2q, mul_neg_one, neg_eq_zero] at this
    exact hk this
  res := fun i => by
    rw [res_of_fixed W.hH (W.inv _) (W.edges _), W.fixCount]
    have hodd : ∀ c, Odd c → (-1 : ZMod p) ^ (c * p * s) = -1 := fun c hc =>
      Odd.neg_one_pow ((hc.mul ⟨q, W.hpq⟩).mul W.hs)
    rcases i with (_ | o) | o
    · simp only [Sum.elim_inl, Option.elim_none]
      rw [show p * s = 1 * p * s by ring, hodd 1 odd_one]; push_cast; ring
    · simp only [Sum.elim_inl, Option.elim_some]
      rw [hodd 3 ⟨1, rfl⟩]; push_cast; ring
    · simp only [Sum.elim_inr]
      rw [show 2 * p * s = 2 * (p * s) by ring, pow_mul]
      simp only [even_two, Even.neg_pow, one_pow, one_mul]
      push_cast; ring

/-- **m(p) ≤ 3p·s for p ≥ 29**, from the fixed-member counts; s = p^{a−1} gives m(p) ≤ 3p^a. -/
theorem mFull_le_three_mul_counts {p q k s : ℕ} [Fact p.Prime] [NeZero q] (hp : 29 ≤ p)
    (W : HypCirculantCounts p q k s V) : mFull (V := V) p ≤ 3 * p * s :=
  mFull_le_three_mul_orb hp W.toOrb

/-- **The prime-power form**: m(p) ≤ 3p^a for p ≥ 29 at scale s = p^{a−1}. -/
theorem mFull_le_three_pow {p q k a : ℕ} [hp : Fact p.Prime] [NeZero q] (hp29 : 29 ≤ p)
    (ha : 1 ≤ a) (W : HypCirculantCounts p q k (p ^ (a - 1)) V) :
    mFull (V := V) p ≤ 3 * p ^ a := by
  have := mFull_le_three_mul_counts hp29 W
  rwa [mul_assoc, ← pow_succ', Nat.sub_add_cancel ha] at this

end NMLadder
