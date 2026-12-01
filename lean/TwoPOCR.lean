import Evasive

/-!
# `burnside-ring-view.md` §7.5, the Theorem M\*_OCR(2p) ≥ p², combinatorial core

The proof uses three p-by-cyclic groups U₁, U₂, U₃ on 2p points and three
labelled graphs: A = 2K_p (the two classes), O (a cross orbital of U₁) and
M = pK₂ (a perfect matching). This file proves the argument from the orbital
facts it uses, which enter as hypotheses:

* U₂'s orbitals are exactly A and a set X of ≥ p² pairs;
* every orbital of U₃ contains an isomorphic copy σ(M) of M;
* U₁'s orbitals are exactly A, O, M, pairwise distinct, with every union of two
  of them of size ≥ p².

`ocr_two_p`: then no property P with e_max < p² has χ(Δ_P^{U_i}) = 1 for all
three i. Since U₁, U₂, U₃ are p-by-cyclic (Oliver, with top q), a P passing the
three Oliver-χ conditions has e_max ≥ p². The orbital computations for the
explicit U_i (at p ≡ 3 (mod 4)) are not formalised.
-/

namespace TwoPOCR
open Finset Equiv Classical Evasive

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- If no two distinct orbitals have a union in P, χ counts the orbitals in P. -/
theorem chiFix_of_no_pairs (P : DownProp V) (Γ : Subgroup (Perm V))
    (h : ∀ a ∈ orbitals Γ, ∀ b ∈ orbitals Γ, a ≠ b → ¬ P.mem (a ∪ b)) :
    chiFix P Γ = ((orbitals Γ).filter (fun a => P.mem a)).card := by
  unfold chiFix
  have hset : (orbitals Γ).powerset.filter (fun S => S.Nonempty ∧ P.mem (S.biUnion id))
      = ((orbitals Γ).filter (fun a => P.mem a)).map ⟨fun a => {a}, singleton_injective⟩ := by
    ext S
    simp only [mem_filter, mem_powerset, mem_map, Function.Embedding.coeFn_mk]
    constructor
    · rintro ⟨hS, hne, hP⟩
      obtain ⟨a, ha⟩ := hne
      have hsub : S = {a} := by
        refine eq_singleton_iff_unique_mem.mpr ⟨ha, fun b hb => ?_⟩
        by_contra hab
        apply h b (hS hb) a (hS ha) hab
        apply P.down _ _ hP
        intro e he
        rw [mem_union] at he
        rcases he with he | he
        · exact mem_biUnion.mpr ⟨b, hb, he⟩
        · exact mem_biUnion.mpr ⟨a, ha, he⟩
      subst hsub
      exact ⟨a, ⟨hS ha, by simpa using hP⟩, rfl⟩
    · rintro ⟨a, ⟨ha, hP⟩, rfl⟩
      exact ⟨by simpa using ha, singleton_nonempty a, by simpa using hP⟩
  rw [hset, sum_map]
  simp

theorem not_mem_big (P : DownProp V) {M : ℕ} (hP : EmaxLt P M) {G : Finset (Sym2 V)}
    (hG : M ≤ G.card) : ¬ P.mem G := fun h => absurd (hP G h) (by omega)

/-- **Step 1: U₂ forces A.** -/
theorem step1 (P : DownProp V) {M : ℕ} (hP : EmaxLt P M) (Γ : Subgroup (Perm V))
    {A X : Finset (Sym2 V)} (horb : orbitals Γ = {A, X}) (hAX : A ≠ X) (hX : M ≤ X.card)
    (hchi : chiFix P Γ = 1) : P.mem A := by
  have hXn := not_mem_big P hP hX
  rw [chiFix_of_no_pairs P Γ (by
    intro a ha b hb hab hu
    rw [horb] at ha hb
    simp only [mem_insert, mem_singleton] at ha hb
    rcases ha with rfl | rfl <;> rcases hb with rfl | rfl
    · exact hab rfl
    · exact hXn (P.down _ _ hu subset_union_right)
    · exact hXn (P.down _ _ hu subset_union_left)
    · exact hab rfl)] at hchi
  by_contra hA
  simp [horb, filter_insert, filter_singleton, hA, hXn] at hchi

/-- **Step 2: U₃ forces M.** -/
theorem step2 (P : DownProp V) (Γ : Subgroup (Perm V)) {M : Finset (Sym2 V)}
    (hcopy : ∀ O ∈ orbitals Γ, ∃ σ : Perm V, M.image (Sym2.map σ) ⊆ O)
    (hchi : chiFix P Γ = 1) : P.mem M := by
  have hne : ((orbitals Γ).powerset.filter
      (fun S => S.Nonempty ∧ P.mem (S.biUnion id))).Nonempty := by
    by_contra h
    rw [not_nonempty_iff_eq_empty] at h
    unfold chiFix at hchi; rw [h] at hchi; simp at hchi
  obtain ⟨S, hS⟩ := hne
  simp only [mem_filter, mem_powerset] at hS
  obtain ⟨hSsub, ⟨O, hO⟩, hP⟩ := hS
  obtain ⟨σ, hσ⟩ := hcopy O (hSsub hO)
  have h1 : P.mem (M.image (Sym2.map σ)) :=
    P.down _ _ hP (hσ.trans (fun e he => mem_biUnion.mpr ⟨O, hO, he⟩))
  have h2 := P.inv σ⁻¹ _ h1
  rwa [image_image, show (Sym2.map ⇑σ⁻¹ ∘ Sym2.map ⇑σ) = id by
    funext e; simp [Sym2.map_map], image_id] at h2

/-- **Step 3: U₁ is overloaded.** -/
theorem step3 (P : DownProp V) {N : ℕ} (hP : EmaxLt P N) (Γ : Subgroup (Perm V))
    {A O M : Finset (Sym2 V)} (horb : orbitals Γ = {A, O, M})
    (hAO : A ≠ O) (hAM : A ≠ M) (hOM : O ≠ M)
    (hbig : ∀ a ∈ orbitals Γ, ∀ b ∈ orbitals Γ, a ≠ b → N ≤ (a ∪ b).card)
    (hA : P.mem A) (hM : P.mem M) : chiFix P Γ ≠ 1 := by
  rw [chiFix_of_no_pairs P Γ (fun a ha b hb hab => not_mem_big P hP (hbig a ha b hb hab))]
  have hsub : ({A, M} : Finset _) ⊆ (orbitals Γ).filter (fun a => P.mem a) := by
    intro x hx
    simp only [mem_insert, mem_singleton] at hx
    rw [mem_filter, horb]
    rcases hx with rfl | rfl
    · exact ⟨by simp, hA⟩
    · exact ⟨by simp, hM⟩
  have := card_le_card hsub
  rw [card_pair hAM] at this
  omega

/-- **The Theorem's core.** Under the three groups' orbital facts, no P with
e_max < N has χ = 1 at all three. With N = p² this is M\*_OCR(2p) ≥ p². -/
theorem ocr_two_p (P : DownProp V) {N : ℕ} (hP : EmaxLt P N) (U₁ U₂ U₃ : Subgroup (Perm V))
    {A O M X : Finset (Sym2 V)}
    (h₂ : orbitals U₂ = {A, X}) (hAX : A ≠ X) (hX : N ≤ X.card)
    (h₃ : ∀ Q ∈ orbitals U₃, ∃ σ : Perm V, M.image (Sym2.map σ) ⊆ Q)
    (h₁ : orbitals U₁ = {A, O, M}) (hAO : A ≠ O) (hAM : A ≠ M) (hOM : O ≠ M)
    (hbig : ∀ a ∈ orbitals U₁, ∀ b ∈ orbitals U₁, a ≠ b → N ≤ (a ∪ b).card) :
    ¬ (chiFix P U₁ = 1 ∧ chiFix P U₂ = 1 ∧ chiFix P U₃ = 1) := by
  rintro ⟨c₁, c₂, c₃⟩
  exact step3 P hP U₁ h₁ hAO hAM hOM hbig (step1 P hP U₂ h₂ hAX hX c₂) (step2 P U₃ h₃ c₃) c₁

end TwoPOCR
