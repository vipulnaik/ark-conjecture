import TwoPOCR

/-!
# `burnside-ring-view.md` §7.5 Lemma, the explicit groups on {0,1} × ℤ/p

Vertices `V p = ZMod 2 × ZMod p`. Translations `tr j`, block swaps `sw x`.

* **U₃** = ⟨tr 1, sw 0⟩ ≅ C₂ ≀ C_p. `k3_copy`: every U₃-orbital contains a copy
  σ(M) of the perfect matching M — the hypothesis `h₃` of `TwoPOCR.ocr_two_p`.
-/

namespace TwoPGroups
open Finset Equiv Classical

variable (p : ℕ) [Fact p.Prime]

abbrev V := ZMod 2 × ZMod p

variable {p}

/-- Translation of both classes by j. -/
def tr (j : ZMod p) : Perm (V p) := Equiv.prodCongr (Equiv.refl _) (Equiv.addRight j)

/-- The swap of the block {0,1} × {x}. -/
def sw (x : ZMod p) : Perm (V p) := Equiv.swap ((0 : ZMod 2), x) (1, x)

variable (p) in
/-- U₃ = C₂ ≀ C_p. -/
def U3 : Subgroup (Perm (V p)) := Subgroup.closure {tr 1, sw 0}

variable (p) in
/-- The perfect matching M = {(0,z)(1,z)}. -/
def Mm : Finset (Sym2 (V p)) := univ.image (fun z : ZMod p => s((0, z), (1, z)))

theorem tr_pow (n : ℕ) : (tr (1 : ZMod p)) ^ n = tr (n : ZMod p) := by
  induction n with
  | zero => ext ⟨a, x⟩ <;> simp [tr]
  | succ n ih => rw [pow_succ, ih]; ext ⟨a, x⟩ <;> simp [tr]; ring

theorem tr_mem (j : ZMod p) : tr j ∈ U3 p := by
  have : tr j = (tr (1 : ZMod p)) ^ j.val := by rw [tr_pow, ZMod.natCast_zmod_val]
  rw [this]
  exact Subgroup.pow_mem _ (Subgroup.subset_closure (by simp)) _

theorem sw_mem (x : ZMod p) : sw x ∈ U3 p := by
  have h : sw x = tr x * sw 0 * (tr x)⁻¹ := by
    unfold sw; rw [← swap_apply_apply]; simp [tr]
  rw [h]
  exact Subgroup.mul_mem _ (Subgroup.mul_mem _ (tr_mem x) (Subgroup.subset_closure (by simp)))
    (Subgroup.inv_mem _ (tr_mem x))

theorem mem_orbit2 {G : Subgroup (Perm (V p))} {e f : Sym2 (V p)} :
    f ∈ D2.orbit2 G e ↔ ∃ g ∈ G, Sym2.map g e = f := by
  simp [D2.orbit2]

/-- The shear fixing class 0 and translating class 1 by δ. -/
def shear (δ : ZMod p) : Perm (V p) :=
  Equiv.prodShear (Equiv.refl _) (fun e => Equiv.addRight (if e = 0 then 0 else δ))

/-- If U₃'s orbit of e contains a cross pair (0,x)(1,x+δ), it contains shear δ (M). -/
theorem copy_of_cross {e : Sym2 (V p)} {x δ : ZMod p}
    (h : s(((0 : ZMod 2), x), (1, x + δ)) ∈ D2.orbit2 (U3 p) e) :
    (Mm p).image (Sym2.map (shear δ)) ⊆ D2.orbit2 (U3 p) e := by
  intro f hf
  simp only [Mm, mem_image, mem_univ, true_and] at hf
  obtain ⟨_, ⟨z, rfl⟩, rfl⟩ := hf
  obtain ⟨g, hg, hge⟩ := mem_orbit2.mp h
  refine mem_orbit2.mpr ⟨tr (z - x) * g, Subgroup.mul_mem _ (tr_mem _) hg, ?_⟩
  rw [Perm.coe_mul, ← Sym2.map_map, hge]
  simp only [Sym2.map_mk]
  congr 1 <;> simp [tr, shear]; ring

/-- **Every U₃-orbital contains a copy of M.** -/
theorem k3_copy : ∀ Q ∈ Evasive.orbitals (U3 p), ∃ σ : Perm (V p),
    (Mm p).image (Sym2.map σ) ⊆ Q := by
  intro Q hQ
  simp only [Evasive.orbitals, mem_image, mem_filter, mem_univ, true_and] at hQ
  obtain ⟨e, hnd, rfl⟩ := hQ
  induction e using Sym2.ind with
  | mk u v =>
    obtain ⟨a, x⟩ := u
    obtain ⟨b, y⟩ := v
    have hne : (a, x) ≠ (b, y) := fun h => hnd (Sym2.mk_isDiag_iff.mpr h)
    have h01 : ∀ c : ZMod 2, c = 0 ∨ c = 1 := by decide
    rcases h01 a with rfl | rfl <;> rcases h01 b with rfl | rfl
    · -- both in class 0: swap block x
      have hxy : x ≠ y := fun h => hne (by simp [h])
      refine ⟨shear (x - y), copy_of_cross (x := y) ?_⟩
      refine mem_orbit2.mpr ⟨sw x, sw_mem x, ?_⟩
      have h1 : sw x ((0 : ZMod 2), x) = (1, x) := swap_apply_left _ _
      have h2 : sw x ((0 : ZMod 2), y) = (0, y) :=
        swap_apply_of_ne_of_ne (by simp [Ne.symm hxy]) (by simp)
      rw [Sym2.map_mk, h1, h2, Sym2.eq_swap, add_sub_cancel]
    · refine ⟨shear (y - x), copy_of_cross (x := x) (mem_orbit2.mpr ⟨1, Subgroup.one_mem _, ?_⟩)⟩
      rw [add_sub_cancel]; rfl
    · refine ⟨shear (x - y), copy_of_cross (x := y) (mem_orbit2.mpr ⟨1, Subgroup.one_mem _, ?_⟩)⟩
      rw [add_sub_cancel, Sym2.eq_swap]; rfl
    · have hxy : x ≠ y := fun h => hne (by simp [h])
      refine ⟨shear (y - x), copy_of_cross (x := x) ?_⟩
      refine mem_orbit2.mpr ⟨sw x, sw_mem x, ?_⟩
      have h1 : sw x ((1 : ZMod 2), x) = (0, x) := swap_apply_right _ _
      have h2 : sw x ((1 : ZMod 2), y) = (1, y) :=
        swap_apply_of_ne_of_ne (by simp) (by simp [Ne.symm hxy])
      rw [Sym2.map_mk, h1, h2, add_sub_cancel]

end TwoPGroups
