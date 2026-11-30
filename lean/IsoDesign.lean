import Mathlib

/-!
# `threshold-beyond-mu.md` §6.3a, Lemma L: the design half

Lemma L (a transitive group of non-prime-power degree has no two or more pairwise-isomorphic
orbitals) goes in three steps on paper: (1) the orbitals' components give a resolvable
2-(n, b, 1) design whose parallel classes are block systems; (2) a permutation preserving every
class and fixing two points is the identity, so the group is regular or Frobenius and has a
regular subgroup R; (3) the classes cut R into an equal partition, and Isaacs's theorem makes
|R| = n a prime power.

This file proves (2)'s combinatorial core (`rigid`, `two_point_trivial`) and (3)'s reduction
(`blockSub`, `card_blockSub`, `blockSub_inf`, `blockSub_cover`), and assembles **Lemma L in
design form** (`lemmaL_design`) from two named hypotheses: `HypRegular` (a transitive group whose
two-point stabilisers are trivial has a regular subgroup — Frobenius's theorem) and `HypIsaacs`
(an equal partition forces a prime-power order). Step (1) is not formalised.
-/

namespace IsoDesign
open Finset Equiv Classical

variable {V ι : Type*} [Fintype V] [DecidableEq V]

/-- A resolvable 2-(n, b, 1) design as a family of partitions: `blk i x` is the class-i block
through x. -/
structure Design (blk : ι → V → Finset V) : Prop where
  self : ∀ i x, x ∈ blk i x
  part : ∀ i x y, y ∈ blk i x → blk i y = blk i x
  ortho : ∀ i j x, blk i x ≠ blk j x → blk i x ∩ blk j x = {x}
  cover : ∀ x y, x ≠ y → ∃ i, y ∈ blk i x
  proper : ∀ i x, blk i x ≠ univ

/-- σ preserves every parallel class. -/
def Pres (blk : ι → V → Finset V) (σ : Perm V) : Prop :=
  ∀ i x, blk i (σ x) = (blk i x).image σ

omit [Fintype V] in
theorem fixes_block {blk : ι → V → Finset V} {σ : Perm V} (hσ : Pres blk σ) {i x}
    (hx : σ x = x) {z} (hz : z ∈ blk i x) : σ z ∈ blk i x := by
  have := hσ i x; rw [hx] at this; rw [this]; exact mem_image_of_mem _ hz

/-- Off the line through two fixed points, every point is fixed. -/
theorem fixed_off_line {blk : ι → V → Finset V} (D : Design blk) {σ : Perm V} (hσ : Pres blk σ)
    {x y z : V} (hxy : x ≠ y) (hx : σ x = x) (hy : σ y = y) {i : ι} (hi : y ∈ blk i x)
    (hz : z ∉ blk i x) : σ z = z := by
  have hzx : z ≠ x := fun h => hz (h ▸ D.self i x)
  have hzy : z ≠ y := fun h => hz (h ▸ hi)
  obtain ⟨j, hj⟩ := D.cover x z (Ne.symm hzx)
  obtain ⟨k, hk⟩ := D.cover y z (Ne.symm hzy)
  have hji : blk i x ≠ blk j x := fun h => hz (h ▸ hj)
  have hjk : blk j z ≠ blk k z := by
    intro hjk
    have hyj : y ∈ blk j x := by
      rw [← D.part j x z hj, hjk, D.part k y z hk]; exact D.self k y
    have := D.ortho i j x hji
    have hy' : y ∈ blk i x ∩ blk j x := mem_inter.mpr ⟨hi, hyj⟩
    rw [this, mem_singleton] at hy'; exact hxy hy'.symm
  have h1 : σ z ∈ blk j z := by rw [D.part j x z hj]; exact fixes_block hσ hx hj
  have h2 : σ z ∈ blk k z := by rw [D.part k y z hk]; exact fixes_block hσ hy hk
  have := D.ortho j k z hjk
  have h3 : σ z ∈ blk j z ∩ blk k z := mem_inter.mpr ⟨h1, h2⟩
  rwa [this, mem_singleton] at h3

/-- **A class-preserving permutation fixing two points is the identity.** -/
theorem rigid {blk : ι → V → Finset V} (D : Design blk) {σ : Perm V} (hσ : Pres blk σ)
    {x y : V} (hxy : x ≠ y) (hx : σ x = x) (hy : σ y = y) : σ = 1 := by
  obtain ⟨i, hi⟩ := D.cover x y hxy
  obtain ⟨w, hw⟩ : ∃ w, w ∉ blk i x := by
    by_contra h; simp only [not_exists, not_not] at h; exact D.proper i x (eq_univ_of_forall h)
  have hxw : x ≠ w := fun h => hw (h ▸ D.self i x)
  have hwfix := fixed_off_line D hσ hxy hx hy hi hw
  ext z
  simp only [Perm.coe_one, id]
  by_cases hz : z ∈ blk i x
  · obtain ⟨i', hi'⟩ := D.cover x w hxw
    have hii' : blk i x ≠ blk i' x := fun h => hw (h ▸ hi')
    by_cases hzx : z = x
    · rw [hzx, hx]
    · have hz' : z ∉ blk i' x := by
        intro h
        have := D.ortho i i' x hii'
        have hz2 : z ∈ blk i x ∩ blk i' x := mem_inter.mpr ⟨hz, h⟩
        rw [this, mem_singleton] at hz2; exact hzx hz2
      exact fixed_off_line D hσ hxw hx hwfix hi' hz'
  · exact fixed_off_line D hσ hxy hx hy hi hz

/-- So in a class-preserving group, two-point stabilisers are trivial. -/
theorem two_point_trivial {blk : ι → V → Finset V} (D : Design blk) (G : Subgroup (Perm V))
    (hG : ∀ g ∈ G, Pres blk g) {x y : V} (hxy : x ≠ y) :
    ∀ g ∈ G, g x = x → g y = y → g = 1 :=
  fun g hg hx hy => rigid D (hG g hg) hxy hx hy

/-! ## From a regular subgroup to an equal partition -/

/-- The elements of R moving x₀ into the class-i block through x₀. -/
def blockSub {blk : ι → V → Finset V} (D : Design blk) (R : Subgroup (Perm V))
    (hR : ∀ g ∈ R, Pres blk g) (i : ι) (x₀ : V) : Subgroup (Perm V) where
  carrier := {r | r ∈ R ∧ r x₀ ∈ blk i x₀}
  one_mem' := ⟨R.one_mem, D.self i x₀⟩
  mul_mem' := by
    rintro a b ⟨ha, hax⟩ ⟨hb, hbx⟩
    refine ⟨R.mul_mem ha hb, ?_⟩
    have e : blk i (a x₀) = blk i x₀ := D.part i x₀ _ hax
    have : blk i (a x₀) = (blk i x₀).image a := hR a ha i x₀
    rw [Perm.coe_mul, Function.comp_apply]
    rw [e] at this; rw [this]; exact mem_image_of_mem _ hbx
  inv_mem' := by
    rintro a ⟨ha, hax⟩
    refine ⟨R.inv_mem ha, ?_⟩
    have e : blk i (a x₀) = blk i x₀ := D.part i x₀ _ hax
    have : blk i (a x₀) = (blk i x₀).image a := hR a ha i x₀
    rw [e] at this
    have hx0 : x₀ ∈ (blk i x₀).image a := this ▸ D.self i x₀
    obtain ⟨z, hz, hza⟩ := mem_image.mp hx0
    have : a⁻¹ x₀ = z := by rw [← hza]; simp
    rw [this]; exact hz

/-- Regularity: every point is r x₀ for exactly one r ∈ R. -/
def Regular (R : Subgroup (Perm V)) : Prop := ∀ x₀ y : V, ∃! r, r ∈ R ∧ r x₀ = y

theorem blockSub_inf {blk : ι → V → Finset V} (D : Design blk) {R : Subgroup (Perm V)}
    (hR : ∀ g ∈ R, Pres blk g) (hreg : Regular R) {i j : ι} {x₀ : V}
    (hij : blk i x₀ ≠ blk j x₀) :
    blockSub D R hR i x₀ ⊓ blockSub D R hR j x₀ = ⊥ := by
  rw [eq_bot_iff]
  rintro r ⟨⟨hr, hi⟩, ⟨-, hj⟩⟩
  have : r x₀ ∈ blk i x₀ ∩ blk j x₀ := mem_inter.mpr ⟨hi, hj⟩
  rw [D.ortho i j x₀ hij, mem_singleton] at this
  obtain ⟨u, -, hu⟩ := hreg x₀ x₀
  rw [Subgroup.mem_bot, hu r ⟨hr, this⟩, ← hu 1 ⟨R.one_mem, rfl⟩]

theorem blockSub_cover {blk : ι → V → Finset V} (D : Design blk) {R : Subgroup (Perm V)}
    (hR : ∀ g ∈ R, Pres blk g) (_hreg : Regular R) [Nonempty ι] (x₀ : V) :
    ∀ r ∈ R, ∃ i, r ∈ blockSub D R hR i x₀ := by
  intro r hr
  by_cases h : r x₀ = x₀
  · exact ⟨Classical.arbitrary ι, hr, by rw [h]; exact D.self _ x₀⟩
  · obtain ⟨i, hi⟩ := D.cover x₀ (r x₀) (Ne.symm h)
    exact ⟨i, hr, hi⟩

theorem card_blockSub {blk : ι → V → Finset V} (D : Design blk) {R : Subgroup (Perm V)}
    (hR : ∀ g ∈ R, Pres blk g) (hreg : Regular R) (i : ι) (x₀ : V) :
    Nat.card (blockSub D R hR i x₀) = (blk i x₀).card := by
  rw [← Nat.card_eq_finsetCard]
  apply Nat.card_congr
  refine Equiv.ofBijective (fun r => ⟨r.1 x₀, r.2.2⟩) ⟨?_, ?_⟩
  · intro a c hac
    have h' : a.1 x₀ = c.1 x₀ := congrArg Subtype.val hac
    obtain ⟨u, -, hu⟩ := hreg x₀ (a.1 x₀)
    exact Subtype.ext ((hu a.1 ⟨a.2.1, rfl⟩).trans (hu c.1 ⟨c.2.1, h'.symm⟩).symm)
  · rintro ⟨y, hy⟩
    obtain ⟨r, ⟨hr, hry⟩, -⟩ := hreg x₀ y
    exact ⟨⟨r, hr, hry ▸ hy⟩, Subtype.ext hry⟩

/-! ## Lemma L in design form -/

/-- Frobenius's theorem, in the form used: a transitive group with trivial two-point stabilisers
has a regular subgroup (itself if regular, else the Frobenius kernel). -/
def HypRegular (V : Type*) [Fintype V] [DecidableEq V] : Prop :=
  ∀ G : Subgroup (Perm V), (∀ x y : V, ∃ g ∈ G, g x = y) →
    (∀ x y : V, x ≠ y → ∀ g ∈ G, g x = x → g y = y → g = 1) →
    ∃ R ≤ G, Regular R

/-- Isaacs (1973): a finite group with an equal partition — at least two subgroups of a common
order ≥ 2, pairwise meeting trivially and covering it — has prime-power order. -/
def HypIsaacs (V : Type*) [Fintype V] [DecidableEq V] : Prop :=
  ∀ (R : Subgroup (Perm V)) (Us : Finset (Subgroup (Perm V))) (b : ℕ), 2 ≤ b → 2 ≤ Us.card →
    (∀ U ∈ Us, U ≤ R ∧ Nat.card U = b) →
    (∀ U ∈ Us, ∀ U' ∈ Us, U ≠ U' → U ⊓ U' = ⊥) → (∀ r ∈ R, ∃ U ∈ Us, r ∈ U) →
    ∃ p k : ℕ, p.Prime ∧ Nat.card R = p ^ k

theorem blockSub_determines {blk : ι → V → Finset V} (D : Design blk) {R : Subgroup (Perm V)}
    (hR : ∀ g ∈ R, Pres blk g) (hreg : Regular R) {i j : ι} {x₀ : V}
    (h : blockSub D R hR i x₀ = blockSub D R hR j x₀) : blk i x₀ = blk j x₀ := by
  have key : ∀ k, ∀ y, y ∈ blk k x₀ ↔ ∃ r ∈ blockSub D R hR k x₀, r x₀ = y := by
    intro k y; constructor
    · intro hy
      obtain ⟨r, ⟨hr, hry⟩, -⟩ := hreg x₀ y
      exact ⟨r, ⟨hr, hry ▸ hy⟩, hry⟩
    · rintro ⟨r, ⟨-, hr⟩, rfl⟩; exact hr
  ext y; rw [key i, key j, h]

/-- **Lemma L, design form.** A transitive group preserving every parallel class of a resolvable
design in which two classes differ at every point, with blocks of a common size b ≥ 2, acts on a
prime-power number of points. -/
theorem lemmaL_design [Fintype ι] [Nonempty V] {blk : ι → V → Finset V} (D : Design blk) {b : ℕ}
    (hb : 2 ≤ b) (hsize : ∀ i x, (blk i x).card = b) (h12 : ∀ x, ∃ i j, blk i x ≠ blk j x)
    (G : Subgroup (Perm V)) (htr : ∀ x y : V, ∃ g ∈ G, g x = y) (hG : ∀ g ∈ G, Pres blk g)
    (HR : HypRegular V) (HI : HypIsaacs V) :
    ∃ p k : ℕ, p.Prime ∧ Fintype.card V = p ^ k := by
  obtain ⟨R, hRG, hreg⟩ := HR G htr (fun x y hxy => two_point_trivial D G hG hxy)
  have hR : ∀ g ∈ R, Pres blk g := fun g hg => hG g (hRG hg)
  let x₀ : V := Classical.arbitrary V
  obtain ⟨i₁, i₂, h12'⟩ := h12 x₀
  have : Nonempty ι := ⟨i₁⟩
  let U := fun i => blockSub D R hR i x₀
  have hU : ∀ i, Nat.card (U i) = b := fun i => (card_blockSub D hR hreg i x₀).trans (hsize i x₀)
  have hcard : 2 ≤ (univ.image U).card := by
    have hne : U i₁ ≠ U i₂ := fun h => h12' (blockSub_determines D hR hreg h)
    calc 2 = ({U i₁, U i₂} : Finset _).card := (card_pair hne).symm
      _ ≤ _ := card_le_card (by
        intro W hW; simp only [mem_insert, mem_singleton] at hW
        rcases hW with rfl | rfl <;> exact mem_image_of_mem _ (mem_univ _))
  obtain ⟨p, k, hp, hk⟩ := HI R (univ.image U) b hb hcard
    (fun V' hV' => by
      obtain ⟨i, -, rfl⟩ := mem_image.mp hV'
      exact ⟨fun r hr => hr.1, hU i⟩)
    (fun V' hV' W hW hne => by
      obtain ⟨i, -, rfl⟩ := mem_image.mp hV'
      obtain ⟨j, -, rfl⟩ := mem_image.mp hW
      exact blockSub_inf D hR hreg (fun h => hne (by
        have hi : U i = U j := by
          ext r; show (r ∈ R ∧ r x₀ ∈ blk i x₀) ↔ (r ∈ R ∧ r x₀ ∈ blk j x₀); rw [h]
        exact hi)))
    (fun r hr => by
      obtain ⟨i, hi⟩ := blockSub_cover D hR hreg x₀ r hr
      exact ⟨U i, mem_image_of_mem _ (mem_univ _), hi⟩)
  refine ⟨p, k, hp, ?_⟩
  rw [← hk, ← Nat.card_eq_fintype_card]
  apply Nat.card_congr
  refine (Equiv.ofBijective (fun r : R => r.1 x₀) ⟨?_, ?_⟩).symm
  · rintro ⟨r, hr⟩ ⟨s, hs⟩ h
    obtain ⟨u, -, hu⟩ := hreg x₀ (r x₀)
    exact Subtype.ext ((hu r ⟨hr, rfl⟩).trans (hu s ⟨hs, h.symm⟩).symm)
  · intro y
    obtain ⟨r, ⟨hr, hry⟩, -⟩ := hreg x₀ y
    exact ⟨⟨r, hr⟩, hry⟩

end IsoDesign
