import TwoPLadder3

/-!
# `burnside-ring-view.md` §7.5, where it stops: Sub(K_{p,p}) passes the cyclic star at p²

`subX`: the graphs embeddable in X = K_{p,p} (the cross pairs). Its members have at most p²
edges (`subX_card`), and it meets χ = 1 at each of U₁, U₂, U₃ (`kpp_cyclic_star`). So the
cyclic-star system's value is exactly p²; the lower bound is `TwoPK1.ocr_two_p_explicit`.

The mechanism is the Proposition's, read on the three explicit groups:
* a graph containing an odd cycle is not embeddable in K_{p,p}. Here the cycle is the p-cycle
  (0, kδ) — (0, (k + 1)δ) inside one class (`cycle_not`): an embedding would 2-colour it
  through the class of the image;
* every orbital outside the cross pairs contains such a cycle: A for U₁ and U₂, and each
  difference orbital D_δ for U₃ (`k3_all`);
* so the fixed complex is the full simplex on the cross orbitals ({O, M} for U₁, {X} for U₂,
  {M} for U₃), and χ = 1 (`chiFix_simplex`).

The Proposition in full (every p-by-cyclic group containing a 2p-cycle) needs block systems of
ℤ/2p and is not here.
-/

namespace TwoPKpp
open Finset Equiv Classical TwoPGroups TwoPK2 TwoPK1 Evasive

/-! ## χ of a full simplex -/

/-- If the faces of the fixed complex are exactly the nonempty subsets of a nonempty set T of
orbitals, χ = 1. -/
theorem chiFix_simplex {W : Type*} [Fintype W] [DecidableEq W] (P : DownProp W)
    (Γ : Subgroup (Perm W)) {T : Finset (Finset (Sym2 W))} (hT : T ⊆ orbitals Γ)
    (hne : T.Nonempty)
    (h : ∀ S ⊆ orbitals Γ, S.Nonempty → (P.mem (S.biUnion id) ↔ S ⊆ T)) :
    chiFix P Γ = 1 := by
  unfold chiFix
  have hset : (orbitals Γ).powerset.filter (fun S => S.Nonempty ∧ P.mem (S.biUnion id)) =
      T.powerset.filter (fun S => S.Nonempty) := by
    ext S
    simp only [mem_filter, mem_powerset]
    constructor
    · rintro ⟨hS, hSne, hP⟩; exact ⟨(h S hS hSne).mp hP, hSne⟩
    · rintro ⟨hS, hSne⟩; exact ⟨hS.trans hT, hSne, (h S (hS.trans hT) hSne).mpr hS⟩
  rw [hset]
  have hall := Finset.sum_powerset_neg_one_pow_card_of_nonempty hne
  rw [← sum_filter_add_sum_filter_not _ (fun S => S.Nonempty)] at hall
  have hempty : T.powerset.filter (fun S => ¬ S.Nonempty) = {∅} := by
    ext S; simp only [mem_filter, mem_powerset, not_nonempty_iff_eq_empty, mem_singleton]
    constructor
    · rintro ⟨-, rfl⟩; rfl
    · rintro rfl; exact ⟨empty_subset _, rfl⟩
  rw [hempty, sum_singleton, card_empty, pow_zero] at hall
  have : ∑ S ∈ T.powerset.filter (fun S => S.Nonempty), (-1 : ℤ) ^ (S.card + 1) =
      -∑ S ∈ T.powerset.filter (fun S => S.Nonempty), (-1 : ℤ) ^ S.card := by
    rw [← sum_neg_distrib]; congr 1; funext S; ring
  rw [this]; linarith

variable {p : ℕ} [Fact p.Prime]

/-! ## Sub(K_{p,p}) -/

/-- The graphs embeddable in X = K_{p,p}. -/
noncomputable def subX (p : ℕ) [Fact p.Prime] : DownProp (V p) where
  mem G := ∃ σ : Perm (V p), G.image (Sym2.map σ) ⊆ Xset p
  down G H := by
    rintro ⟨σ, hσ⟩ hHG
    exact ⟨σ, (image_subset_image hHG).trans hσ⟩
  inv τ G := by
    rintro ⟨σ, hσ⟩
    refine ⟨σ * τ⁻¹, ?_⟩
    rw [image_image]
    convert hσ using 2
    funext e; simp only [Function.comp_apply, Sym2.map_map]
    congr 1; funext x; simp
  empty := ⟨1, by simp⟩
  full := by
    rintro ⟨σ, hσ⟩
    set e : Sym2 (V p) := s(σ.symm ((0 : ZMod 2), (0 : ZMod p)), σ.symm (0, 1))
    have he : e ∈ (univ : Finset (Sym2 (V p))).filter (fun e => ¬ e.IsDiag) := by
      simp only [mem_filter, mem_univ, true_and, e, Sym2.mk_isDiag_iff]
      intro h; have := congrArg (fun v => σ v) h; simp at this
    have := hσ (mem_image_of_mem _ he)
    simp only [e, Sym2.map_mk, Equiv.apply_symm_apply, Xset, mem_filter, mem_univ,
      true_and] at this
    obtain ⟨u, v, huv, h1⟩ := this
    rcases Sym2.eq_iff.mp huv with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> exact h1 rfl

theorem sub_X_in {G : Finset (Sym2 (V p))} (h : G ⊆ Xset p) : (subX p).mem G := ⟨1, by simpa⟩

/-- **e_max = p².** -/
theorem subX_card {G : Finset (Sym2 (V p))} (h : (subX p).mem G) : G.card ≤ p ^ 2 := by
  obtain ⟨σ, hσ⟩ := h
  have := card_le_card hσ
  rw [card_image_of_injective _ (Sym2.map.injective σ.injective)] at this
  have hX : (Xset p).card ≤ p ^ 2 := by
    have := (card_le_card (cross_sub (p := p))).trans (card_union_le _ _)
    have := card_O (p := p); have := card_M (p := p)
    have : p ≤ p * p := Nat.le_mul_self p
    rw [sq]; omega
  exact this.trans hX

theorem ne_add_one (x y : ZMod 2) (h : x ≠ y) : y = x + 1 := by
  revert x y; decide

/-- **An odd cycle inside one class is not embeddable in K_{p,p}.** -/
theorem cycle_not (hodd : p % 2 = 1) {δ : ZMod p} {G : Finset (Sym2 (V p))}
    (hcyc : ∀ k : ℕ, s(((0 : ZMod 2), (k : ZMod p) * δ), (0, ((k : ZMod p) + 1) * δ)) ∈ G) :
    ¬ (subX p).mem G := by
  rintro ⟨σ, hσ⟩
  set f : ℕ → ZMod 2 := fun k => (σ ((0 : ZMod 2), (k : ZMod p) * δ)).1
  have step : ∀ k, f (k + 1) = f k + 1 := by
    intro k
    have := hσ (mem_image_of_mem _ (hcyc k))
    simp only [Sym2.map_mk, Xset, mem_filter, mem_univ, true_and] at this
    obtain ⟨u, v, huv, h1⟩ := this
    have hne : f k ≠ f (k + 1) := by
      simp only [f]; push_cast
      rcases Sym2.eq_iff.mp huv with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
      · exact h1
      · exact fun h => h1 h.symm
    exact ne_add_one _ _ hne
  have hk : ∀ k, f k = f 0 + (k : ZMod 2) := by
    intro k; induction k with
    | zero => simp
    | succ k ih => rw [step, ih]; push_cast; ring
  have hp : f p = f 0 := by simp [f]
  have := hk p
  rw [hp] at this
  have h2 : ((p : ℕ) : ZMod 2) = 1 := by
    rw [← ZMod.natCast_mod, hodd]; rfl
  rw [h2] at this
  have : (0 : ZMod 2) = 1 := by linear_combination this
  exact absurd this (by decide)

/-- A contains the p-cycle at δ = 1. -/
theorem A_cycle : ∀ k : ℕ, s(((0 : ZMod 2), (k : ZMod p) * 1), (0, ((k : ZMod p) + 1) * 1)) ∈
    Aset p := by
  intro k
  simp only [Aset, mem_filter, mem_univ, true_and, mul_one]
  refine ⟨_, _, rfl, ?_, rfl⟩
  intro h
  have := congrArg Prod.snd h
  simp at this

theorem cross_in_X {e : Sym2 (V p)} (h : MPred e ∨ OPred e) : e ∈ Xset p := by
  simp only [Xset, mem_filter, mem_univ, true_and]
  rcases h with ⟨u, v, rfl, h1, -⟩ | ⟨u, v, rfl, h1, -⟩ <;> exact ⟨u, v, rfl, h1⟩

theorem M_sub_X : Mset p ⊆ Xset p := fun e he => by
  simp only [Mset, mem_filter, mem_univ, true_and] at he; exact cross_in_X (Or.inl he)

theorem O_sub_X : Oset p ⊆ Xset p := fun e he => by
  simp only [Oset, mem_filter, mem_univ, true_and] at he; exact cross_in_X (Or.inr he)

/-- **The criterion**: T's members lie in X, and every other orbital contains a p-cycle inside
one class. Then Sub(K_{p,p})'s fixed complex is the full simplex on T. -/
theorem chi_one (hodd : p % 2 = 1) (Γ : Subgroup (Perm (V p))) {T : Finset (Finset (Sym2 (V p)))}
    (hT : T ⊆ orbitals Γ) (hne : T.Nonempty) (hTX : ∀ o ∈ T, o ⊆ Xset p)
    (hcyc : ∀ o ∈ orbitals Γ, o ∉ T → ∃ δ : ZMod p, δ ≠ 0 ∧
      ∀ k : ℕ, s(((0 : ZMod 2), (k : ZMod p) * δ), (0, ((k : ZMod p) + 1) * δ)) ∈ o) :
    chiFix (subX p) Γ = 1 := by
  refine chiFix_simplex _ _ hT hne (fun S hS hSne => ⟨fun hP => ?_, fun hST => ?_⟩)
  · intro o ho
    by_contra hoT
    obtain ⟨δ, -, hc⟩ := hcyc o (hS ho) hoT
    exact cycle_not hodd (fun k => mem_biUnion.mpr ⟨o, ho, hc k⟩) hP
  · apply sub_X_in
    intro e he
    obtain ⟨o, ho, he⟩ := mem_biUnion.mp he
    exact hTX o (hST ho) he

/-! ## The three groups -/

theorem chi_K2 (hp4 : p % 4 = 3) {u : ZMod p} (hu : GoodMult u) :
    chiFix (subX p) (U2 p u hu.ne) = 1 := by
  refine chi_one (by omega) _ (T := {Xset p}) ?_ (singleton_nonempty _) ?_ ?_
  · rw [k2_orbitals hu]; intro o ho; simp at ho; simp [ho]
  · intro o ho; rw [mem_singleton.mp ho]
  · intro o ho hoT
    rw [k2_orbitals hu] at ho
    simp only [mem_insert, mem_singleton] at ho hoT
    rcases ho with rfl | rfl
    · exact ⟨1, one_ne_zero, A_cycle⟩
    · exact absurd rfl hoT

theorem chi_K1 (hp4 : p % 4 = 3) {u : ZMod p} (hu : GoodMult u) :
    chiFix (subX p) (U1 p u hu.ne) = 1 := by
  refine chi_one (by omega) _ (T := {Oset p, Mset p}) ?_ (insert_nonempty _ _) ?_ ?_
  · rw [k1_orbitals hu]; intro o ho; simp only [mem_insert, mem_singleton] at ho ⊢; tauto
  · intro o ho
    simp only [mem_insert, mem_singleton] at ho
    rcases ho with rfl | rfl
    · exact O_sub_X
    · exact M_sub_X
  · intro o ho hoT
    rw [k1_orbitals hu] at ho
    simp only [mem_insert, mem_singleton] at ho hoT
    rcases ho with rfl | rfl | rfl
    · exact ⟨1, one_ne_zero, A_cycle⟩
    · exact absurd (Or.inl rfl) hoT
    · exact absurd (Or.inr rfl) hoT

theorem chi_K3 (hp4 : p % 4 = 3) : chiFix (subX p) (U3 p) = 1 := by
  have hMorb : Mset p ∈ orbitals (U3 p) := by
    rw [← TwoPLadder3.k3_orbit_M]
    simp only [orbitals, mem_image, mem_filter, mem_univ, true_and]
    refine ⟨_, ?_, rfl⟩
    rw [Sym2.mk_isDiag_iff]; intro h; have := congrArg Prod.fst h; simp at this
  refine chi_one (by omega) _ (T := {Mset p}) (singleton_subset_iff.mpr hMorb)
    (singleton_nonempty _) ?_ ?_
  · intro o ho; rw [mem_singleton.mp ho]; exact M_sub_X
  · intro o ho hoT
    rcases TwoPLadder3.k3_orbital_cases ho with rfl | ⟨a, b, x, δ, hδ, rfl⟩
    · exact absurd (mem_singleton_self _) hoT
    · refine ⟨δ, hδ, fun k => ?_⟩
      have := TwoPLadder3.k3_all (p := p) (a := a) (b := b) (x := x) hδ 0 0 ((k : ZMod p) * δ)
      convert this using 3; ring

/-- **Sub(K_{p,p}) passes the cyclic star at p².** With `TwoPK1.ocr_two_p_explicit`
(nothing with e_max < p² passes all three), the cyclic-star value at n = 2p,
p ≡ 3 (mod 4), is exactly p². -/
theorem kpp_cyclic_star (hp4 : p % 4 = 3) {u : ZMod p} (hu : GoodMult u) :
    (∀ G, (subX p).mem G → G.card ≤ p ^ 2) ∧ chiFix (subX p) (U1 p u hu.ne) = 1 ∧
      chiFix (subX p) (U2 p u hu.ne) = 1 ∧ chiFix (subX p) (U3 p) = 1 :=
  ⟨fun _ h => subX_card h, chi_K1 hp4 hu, chi_K2 hp4 hu, chi_K3 hp4⟩

end TwoPKpp
