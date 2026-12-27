import Mathlib

/-!
# Full rotation orbits on 2- and 3-subsets of ℤ/q (`rv-mismatched-endpoints.md`, the window argument)

`Full q j` is the set of j-subsets of ℤ/q with trivial stabiliser under translation; `Orb q j` its
orbits. Burnside gives |Orb q j| · q = |Full q j|, and a non-full j-subset (j = 2, 3) is a coset of
the unique subgroup of order j, so there are at most q of them. Hence
|Orb q j| · q + q ≥ C(q, j), which is what the window argument needs.
-/

open Finset Pointwise Classical

namespace NMLadder

set_option linter.unusedSectionVars false

variable {q : ℕ} [NeZero q]

theorem zmod_val_pos {r : ZMod q} (hr : r ≠ 0) : 0 < r.val :=
  Nat.pos_of_ne_zero fun h => hr ((ZMod.val_eq_zero r).mp h)

theorem dvd_of_mul_eq_zero (c : ℕ) {r : ZMod q} (h : (c : ZMod q) * r = 0) : q ∣ c * r.val := by
  rw [← ZMod.natCast_eq_zero_iff]; push_cast; rw [ZMod.natCast_zmod_val]; exact h

/-- The unique element of order 2. -/
theorem eq_half {r : ZMod q} (hr : r ≠ 0) (h : (2 : ZMod q) * r = 0) :
    r = ((q / 2 : ℕ) : ZMod q) := by
  have hpos := zmod_val_pos hr
  have hlt := ZMod.val_lt r
  obtain ⟨c, hc⟩ := dvd_of_mul_eq_zero 2 (by exact_mod_cast h)
  have hc2 : c < 2 := by by_contra hcon; push Not at hcon; nlinarith
  have hc1 : 1 ≤ c := by by_contra hcon; push Not at hcon; interval_cases c; omega
  have : c = 1 := by omega
  subst this
  have hv : r.val = q / 2 := by omega
  rw [← ZMod.natCast_zmod_val r, hv]

/-- The elements of order 3 are q/3 and 2(q/3). -/
theorem eq_third {r : ZMod q} (hr : r ≠ 0) (h : (3 : ZMod q) * r = 0) :
    (3 : ZMod q) * ((q / 3 : ℕ) : ZMod q) = 0 ∧
      (r = ((q / 3 : ℕ) : ZMod q) ∨ r = 2 * ((q / 3 : ℕ) : ZMod q)) := by
  have hpos := zmod_val_pos hr
  have hlt := ZMod.val_lt r
  obtain ⟨c, hc⟩ := dvd_of_mul_eq_zero 3 (by exact_mod_cast h)
  have hc3 : c < 3 := by by_contra hcon; push Not at hcon; nlinarith
  have hc1 : 1 ≤ c := by by_contra hcon; push Not at hcon; interval_cases c; omega
  have h3q : (3 : ZMod q) * ((q / 3 : ℕ) : ZMod q) = 0 := by
    have h3 : 3 * (q / 3) = q := by interval_cases c <;> omega
    have : ((3 * (q / 3) : ℕ) : ZMod q) = 0 := by rw [h3]; exact ZMod.natCast_self q
    exact_mod_cast this
  refine ⟨h3q, ?_⟩
  interval_cases c
  · left
    have hv : r.val = q / 3 := by omega
    rw [← ZMod.natCast_zmod_val r, hv]
  · right
    have hv : r.val = 2 * (q / 3) := by omega
    rw [← ZMod.natCast_zmod_val r, hv]; push_cast; ring

theorem mem_of_vadd_eq {S : Finset (ZMod q)} {r : ZMod q} (h : r +ᵥ S = S) {x : ZMod q}
    (hx : x ∈ S) : x + r ∈ S := by
  rw [← h]; exact Finset.mem_vadd_finset.mpr ⟨x, hx, by rw [vadd_eq_add, add_comm]⟩

/-- A translation-invariant 2-subset is a coset of the order-2 subgroup. -/
theorem nonfull_two {S : Finset (ZMod q)} (hS : S.card = 2) {r : ZMod q} (hr : r ≠ 0)
    (h : r +ᵥ S = S) : ∃ a, S = {a, a + ((q / 2 : ℕ) : ZMod q)} := by
  obtain ⟨a, ha⟩ := Finset.card_pos.mp (by omega : 0 < S.card)
  have h1 := mem_of_vadd_eq h ha
  have h2 := mem_of_vadd_eq h h1
  have hne : a ≠ a + r := fun h => hr (by simpa using h)
  have hSeq : ({a, a + r} : Finset (ZMod q)) = S :=
    Finset.eq_of_subset_of_card_le (by
      intro x hx; simp only [Finset.mem_insert, Finset.mem_singleton] at hx
      rcases hx with rfl | rfl <;> assumption) (by rw [hS, Finset.card_pair hne])
  rw [← hSeq] at h2
  simp only [Finset.mem_insert, Finset.mem_singleton] at h2
  have h2r : (2 : ZMod q) * r = 0 := by
    rcases h2 with h2 | h2
    · linear_combination h2
    · exact absurd (by linear_combination h2) hr
  exact ⟨a, by rw [← hSeq, eq_half hr h2r]⟩

/-- A translation-invariant 3-subset is a coset of the order-3 subgroup. -/
theorem nonfull_three {S : Finset (ZMod q)} (hS : S.card = 3) {r : ZMod q} (hr : r ≠ 0)
    (h : r +ᵥ S = S) :
    ∃ a, S = {a, a + ((q / 3 : ℕ) : ZMod q), a + 2 * ((q / 3 : ℕ) : ZMod q)} := by
  obtain ⟨a, ha⟩ := Finset.card_pos.mp (by omega : 0 < S.card)
  have h1 := mem_of_vadd_eq h ha
  have h2 := mem_of_vadd_eq h h1
  have h3 := mem_of_vadd_eq h h2
  have hr2 : (2 : ZMod q) * r ≠ 0 := by
    intro h2r
    have hrr : -r = r := by linear_combination -h2r
    obtain ⟨b, hb, hbn⟩ : ∃ b ∈ S, b ∉ ({a, a + r} : Finset (ZMod q)) := by
      by_contra hcon; push Not at hcon
      have := Finset.card_le_card (show S ⊆ {a, a + r} from hcon)
      have := Finset.card_le_two (a := a) (b := a + r)
      omega
    have hb1 := mem_of_vadd_eq h hb
    simp only [Finset.mem_insert, Finset.mem_singleton, not_or] at hbn
    have hsub : ({a, a + r, b, b + r} : Finset (ZMod q)) ⊆ S := by
      intro x hx; simp only [Finset.mem_insert, Finset.mem_singleton] at hx
      rcases hx with rfl | rfl | rfl | rfl <;> assumption
    have hcard : ({a, a + r, b, b + r} : Finset (ZMod q)).card = 4 := by
      have e1 : a ≠ a + r := fun h => hr (by simpa using h)
      have e2 : b ≠ b + r := fun h => hr (by simpa using h)
      have e3 : b + r ≠ a := fun h => hbn.2 (by linear_combination h + hrr)
      have e4 : b + r ≠ a + r := fun h => hbn.1 (by simpa using h)
      rw [Finset.card_insert_of_notMem, Finset.card_insert_of_notMem, Finset.card_pair e2]
      · simp only [Finset.mem_insert, Finset.mem_singleton, not_or]
        exact ⟨fun h => hbn.2 h.symm, fun h => e4 h.symm⟩
      · simp only [Finset.mem_insert, Finset.mem_singleton, not_or]
        exact ⟨e1, fun h => hbn.1 h.symm, fun h => e3 h.symm⟩
    have := Finset.card_le_card hsub
    omega
  have e1 : a ≠ a + r := fun h => hr (by simpa using h)
  have e2 : a ≠ a + r + r := fun h => hr2 (by linear_combination -h)
  have e3 : a + r ≠ a + r + r := fun h => hr (by simpa using h)
  have hSeq : ({a, a + r, a + r + r} : Finset (ZMod q)) = S :=
    Finset.eq_of_subset_of_card_le (by
      intro x hx; simp only [Finset.mem_insert, Finset.mem_singleton] at hx
      rcases hx with rfl | rfl | rfl <;> assumption)
      (by rw [hS, Finset.card_insert_of_notMem (by simp [e1, e2]), Finset.card_pair e3])
  rw [← hSeq] at h3
  simp only [Finset.mem_insert, Finset.mem_singleton] at h3
  have h3r : (3 : ZMod q) * r = 0 := by
    rcases h3 with h3 | h3 | h3
    · linear_combination h3
    · exact absurd (by linear_combination h3) hr2
    · exact absurd (by linear_combination h3) hr
  obtain ⟨h3s, hrs | hrs⟩ := eq_third hr h3r
  · refine ⟨a, ?_⟩
    rw [← hSeq, hrs]; congr 2; ring
  · refine ⟨a, ?_⟩
    rw [← hSeq, hrs]
    ext x
    simp only [Finset.mem_insert, Finset.mem_singleton]
    constructor
    · rintro (h | h | h)
      · exact Or.inl h
      · exact Or.inr (Or.inr (by rw [h]))
      · exact Or.inr (Or.inl (by rw [h]; linear_combination h3s))
    · rintro (h | h | h)
      · exact Or.inl h
      · exact Or.inr (Or.inr (by rw [h]; linear_combination -h3s))
      · exact Or.inr (Or.inl (by rw [h]))

variable (q)

/-- Translation-invariant (non-full) j-subsets. -/
def IsFull (j : ℕ) (S : Finset (ZMod q)) : Prop :=
  S.card = j ∧ ∀ r : ZMod q, r ≠ 0 → r +ᵥ S ≠ S

/-- j-subsets of ℤ/q with trivial translation stabiliser. -/
abbrev Full (j : ℕ) := {S : Finset (ZMod q) // IsFull q j S}

variable {q}

theorem isFull_vadd {j : ℕ} {S : Finset (ZMod q)} (hS : IsFull q j S) (r : ZMod q) :
    IsFull q j (r +ᵥ S) := by
  refine ⟨by rw [Finset.card_vadd_finset]; exact hS.1, fun r' hr' h => hS.2 r' hr' ?_⟩
  have := congrArg (fun T => -r +ᵥ T) h
  simp only [vadd_vadd] at this
  rw [show -r + (r' + r) = r' by abel, neg_add_cancel, zero_vadd] at this
  exact this

instance (j : ℕ) : AddAction (ZMod q) (Full q j) where
  vadd r S := ⟨r +ᵥ S.1, isFull_vadd S.2 r⟩
  zero_vadd S := Subtype.ext (zero_vadd _ S.1)
  add_vadd r s S := Subtype.ext (add_vadd r s S.1)

variable (q)

/-- Rotation orbits of full j-subsets. -/
abbrev Orb (j : ℕ) := Quotient (AddAction.orbitRel (ZMod q) (Full q j))

variable {q}

/-- **Burnside**: the action on full subsets is free, so |Orb| · q = |Full|. -/
theorem card_orb_mul (j : ℕ) : Fintype.card (Orb q j) * q = Fintype.card (Full q j) := by
  have hB := AddAction.sum_card_fixedBy_eq_card_orbits_mul_card_addGroup (ZMod q) (Full q j)
  rw [ZMod.card] at hB
  rw [← hB, Finset.sum_eq_single (0 : ZMod q)]
  · rw [Fintype.card_congr (Equiv.subtypeUnivEquiv (fun S => by simp [AddAction.mem_fixedBy]))]
  · intro r _ hr
    rw [Fintype.card_eq_zero_iff]
    refine ⟨fun ⟨S, hS⟩ => S.2.2 r hr ?_⟩
    exact congrArg Subtype.val ((AddAction.mem_fixedBy).mp hS)
  · simp

/-- At most q non-full j-subsets, for j = 2, 3. -/
theorem card_full_ge {j : ℕ} (hj : j = 2 ∨ j = 3) :
    q.choose j ≤ Fintype.card (Full q j) + q := by
  rw [Fintype.card_subtype]
  have hsplit := Finset.card_filter_add_card_filter_not
    (s := Finset.powersetCard j (univ : Finset (ZMod q)))
    (fun S => ∀ r : ZMod q, r ≠ 0 → r +ᵥ S ≠ S)
  rw [Finset.card_powersetCard, Finset.card_univ, ZMod.card] at hsplit
  have hfull : (univ.filter (IsFull q j)) =
      (Finset.powersetCard j univ).filter (fun S => ∀ r : ZMod q, r ≠ 0 → r +ᵥ S ≠ S) := by
    ext S; simp [IsFull, Finset.mem_powersetCard]
  have hnon : ((Finset.powersetCard j univ).filter
      (fun S : Finset (ZMod q) => ¬ ∀ r : ZMod q, r ≠ 0 → r +ᵥ S ≠ S)).card ≤ q := by
    let f : ZMod q → Finset (ZMod q) := if j = 2 then fun a => {a, a + ((q / 2 : ℕ) : ZMod q)}
      else fun a => {a, a + ((q / 3 : ℕ) : ZMod q), a + 2 * ((q / 3 : ℕ) : ZMod q)}
    refine (Finset.card_le_card (t := univ.image f) ?_).trans
      (Finset.card_image_le.trans (by rw [Finset.card_univ, ZMod.card]))
    intro S hS
    simp only [Finset.mem_filter, Finset.mem_powersetCard, not_forall, not_not] at hS
    obtain ⟨⟨-, hc⟩, r, hr, h⟩ := hS
    simp only [Finset.mem_image, Finset.mem_univ, true_and]
    rcases hj with rfl | rfl
    · obtain ⟨a, ha⟩ := nonfull_two hc hr h
      exact ⟨a, by simp [f, ha]⟩
    · obtain ⟨a, ha⟩ := nonfull_three hc hr h
      exact ⟨a, by simp [f, ha]⟩
  rw [hfull]; omega

end NMLadder
