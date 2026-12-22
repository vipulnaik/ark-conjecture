import IsoDesign
import IsoLevel

set_option linter.unusedSectionVars false

/-!
# `threshold-beyond-mu.md` §6.3a, Lemma L: from isomorphic orbitals to the design

Let G be transitive and **imprimitive** on V, with all orbitals pairwise isomorphic. Take a
nontrivial block B₀ of least size b₀. The orbital of a pair inside B₀ has its components inside
the translates of B₀ (`comp_sub_block`), and components of an orbital are blocks
(`comp_isBlock`) of a common size (`card_comp_transport`); so every orbital's components have
exactly b₀ points (`card_comp_eq`). Two components through a point are equal or meet only in it
(minimality of b₀). So the component partitions form a `IsoDesign.Design`, preserved by G, and
`lemmaL` follows from `IsoDesign.lemmaL_design`.

Referee note: the paper's "no solvability needed" was too strong — the argument uses a nontrivial
block. Primitive G of non-prime-power degree is not covered; for solvable G (the case U_typ
uses) primitivity forces an affine group, of prime-power degree. No connectivity of orbital
graphs is needed, contrary to the paper's first draft.
-/

namespace IsoOrbitals
open Finset Equiv Classical Evasive Upper IsoLevel IsoDesign

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- Adjacency in an edge set. -/
def Adj (E : Finset (Sym2 V)) (x y : V) : Prop := s(x, y) ∈ E

/-- The component of x in the graph E. -/
noncomputable def comp (E : Finset (Sym2 V)) (x : V) : Finset V :=
  univ.filter (fun y => Relation.EqvGen (Adj E) x y)

/-- G-blocks. -/
def IsBlock (G : Subgroup (Perm V)) (B : Finset V) : Prop :=
  ∀ g ∈ G, B.image g = B ∨ Disjoint (B.image g) B

theorem eqv_map {R R' : V → V → Prop} (f : V → V) (h : ∀ a b, R a b → R' (f a) (f b)) {x y : V}
    (hxy : Relation.EqvGen R x y) : Relation.EqvGen R' (f x) (f y) := by
  induction hxy with
  | rel a b hab => exact .rel _ _ (h a b hab)
  | refl a => exact .refl _
  | symm a b _ ih => exact .symm _ _ ih
  | trans a b c _ _ ih1 ih2 => exact .trans _ _ _ ih1 ih2

theorem adj_img {σ : Perm V} {E : Finset (Sym2 V)} {a b : V} :
    Adj (img σ E) (σ a) (σ b) ↔ Adj E a b := by
  unfold Adj img
  constructor
  · intro h
    obtain ⟨e, he, hee⟩ := mem_image.mp h
    have : e = s(a, b) := Sym2.map.injective σ.injective (by rw [hee]; rfl)
    rwa [← this]
  · intro h; exact mem_image.mpr ⟨_, h, rfl⟩

/-- Components transport along σ. -/
theorem comp_img (σ : Perm V) (E : Finset (Sym2 V)) (x : V) :
    comp (img σ E) (σ x) = (comp E x).image σ := by
  ext y
  simp only [comp, mem_filter, mem_univ, true_and, mem_image]
  constructor
  · intro h
    refine ⟨σ⁻¹ y, ?_, by simp⟩
    have := eqv_map (R := Adj (img σ E)) (R' := Adj E) (fun v => σ⁻¹ v) (fun a b hab => by
      rw [← adj_img (σ := σ)]; simpa using hab) h
    simpa using this
  · rintro ⟨z, hz, rfl⟩
    exact eqv_map σ (fun a b hab => adj_img.mpr hab) hz

theorem mem_comp_self (E : Finset (Sym2 V)) (x : V) : x ∈ comp E x := by
  simp [comp, Relation.EqvGen.refl]

theorem comp_eq_of_mem {E : Finset (Sym2 V)} {x y : V} (h : y ∈ comp E x) : comp E y = comp E x := by
  simp only [comp, mem_filter, mem_univ, true_and] at h
  ext z; simp only [comp, mem_filter, mem_univ, true_and]
  exact ⟨fun hz => .trans _ _ _ h hz, fun hz => .trans _ _ _ (.symm _ _ h) hz⟩

/-- An orbital is G-invariant. -/
theorem img_orbit2_self {G : Subgroup (Perm V)} {g : Perm V} (hg : g ∈ G) (e : Sym2 V) :
    img g (D2.orbit2 G e) = D2.orbit2 G e := by
  ext f
  simp only [img, D2.orbit2, mem_image, mem_filter, mem_univ, true_and]
  constructor
  · rintro ⟨_, ⟨h, hh, rfl⟩, rfl⟩
    exact ⟨g * h, G.mul_mem hg hh, by rw [Perm.coe_mul, ← Sym2.map_map]⟩
  · rintro ⟨h, hh, rfl⟩
    refine ⟨Sym2.map (g⁻¹ * h) e, ⟨g⁻¹ * h, G.mul_mem (G.inv_mem hg) hh, rfl⟩, ?_⟩
    rw [Sym2.map_map]; congr 1; funext x; simp

theorem comp_orbital_image {G : Subgroup (Perm V)} {E : Finset (Sym2 V)} (hE : E ∈ orbitals G)
    {g : Perm V} (hg : g ∈ G) (x : V) : comp E (g x) = (comp E x).image g := by
  obtain ⟨e, -, rfl⟩ := mem_image.mp hE
  rw [← comp_img, img_orbit2_self hg]

/-- Components of an orbital are blocks. -/
theorem comp_isBlock {G : Subgroup (Perm V)} {E : Finset (Sym2 V)} (hE : E ∈ orbitals G) (x : V) :
    IsBlock G (comp E x) := by
  intro g hg
  rw [← comp_orbital_image hE hg]
  by_cases h : g x ∈ comp E x
  · left; exact comp_eq_of_mem h
  · right
    rw [disjoint_left]
    intro z hz1 hz2
    apply h
    have e1 := comp_eq_of_mem hz1; have e2 := comp_eq_of_mem hz2
    rw [← e2, e1]; exact mem_comp_self E (g x)

theorem card_comp_transport (σ : Perm V) (E : Finset (Sym2 V)) (x : V) :
    (comp (img σ E) (σ x)).card = (comp E x).card := by
  rw [comp_img, card_image_of_injective _ σ.injective]

theorem block_inter {G : Subgroup (Perm V)} {A B : Finset V} (hA : IsBlock G A) (hB : IsBlock G B) :
    IsBlock G (A ∩ B) := by
  intro g hg
  rw [image_inter _ _ g.injective]
  rcases hA g hg with h1 | h1 <;> rcases hB g hg with h2 | h2
  · left; rw [h1, h2]
  · right; rw [h1]; exact disjoint_of_subset_left inter_subset_right (h2.mono_right inter_subset_right)
  · right; exact disjoint_of_subset_left inter_subset_left (h1.mono_right inter_subset_left)
  · right; exact disjoint_of_subset_left inter_subset_left (h1.mono_right inter_subset_left)

/-! ## The setting -/

/-- Transitive, with all orbitals pairwise isomorphic, and a nontrivial block of least size b₀. -/
structure Setting (G : Subgroup (Perm V)) (B₀ : Finset V) : Prop where
  trans : ∀ x y : V, ∃ g ∈ G, g x = y
  iso : ∀ o ∈ orbitals G, ∀ o' ∈ orbitals G, IsoRel o o'
  block : IsBlock G B₀
  two : 2 ≤ B₀.card
  lt : B₀.card < Fintype.card V
  least : ∀ B, IsBlock G B → 2 ≤ B.card → B.card < Fintype.card V → B₀.card ≤ B.card

variable {G : Subgroup (Perm V)} {B₀ : Finset V}

theorem translate_eq {S : Setting G B₀} {g : Perm V} (hg : g ∈ G) {a : V} (ha : a ∈ B₀)
    (hga : a ∈ B₀.image g) : B₀.image g = B₀ := by
  rcases S.block g hg with h | h
  · exact h
  · exact absurd ha (disjoint_left.mp h hga)

/-- The orbital of a pair inside B₀ has its components inside B₀. -/
theorem comp_sub_block (S : Setting G B₀) {x y : V} (hx : x ∈ B₀) (hy : y ∈ B₀) :
    comp (D2.orbit2 G s(x, y)) x ⊆ B₀ := by
  intro z hz
  simp only [comp, mem_filter, mem_univ, true_and] at hz
  suffices H : ∀ a b, Relation.EqvGen (Adj (D2.orbit2 G s(x, y))) a b → (a ∈ B₀ ↔ b ∈ B₀) from
    (H _ _ hz).mp hx
  intro a b hab
  induction hab with
  | rel a b h =>
    simp only [Adj, D2.orbit2, mem_image, mem_filter, mem_univ, true_and] at h
    obtain ⟨g, hg, he⟩ := h
    rw [Sym2.map_mk, Sym2.eq_iff] at he
    have hxg : g x ∈ B₀.image g := mem_image_of_mem _ hx
    have hyg : g y ∈ B₀.image g := mem_image_of_mem _ hy
    constructor
    · intro ha
      rcases he with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
      · rw [← translate_eq (S := S) hg ha hxg]; exact hyg
      · rw [← translate_eq (S := S) hg ha hyg]; exact hxg
    · intro hb
      rcases he with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
      · rw [← translate_eq (S := S) hg hb hyg]; exact hxg
      · rw [← translate_eq (S := S) hg hb hxg]; exact hyg
  | refl a => exact Iff.rfl
  | symm a b _ ih => exact ih.symm
  | trans a b c _ _ ih1 ih2 => exact ih1.trans ih2

theorem two_le_card_comp (S : Setting G B₀) {E : Finset (Sym2 V)} (hE : E ∈ orbitals G) (x : V) :
    2 ≤ (comp E x).card := by
  obtain ⟨e, hnd, rfl⟩ := mem_image.mp hE
  simp only [mem_filter, mem_univ, true_and] at hnd
  induction e using Sym2.ind with
  | mk u v =>
    have huv : u ≠ v := fun h => hnd (Sym2.mk_isDiag_iff.mpr h)
    obtain ⟨g, hg, hgx⟩ := S.trans u x
    have h1 : g u ∈ comp (D2.orbit2 G s(u, v)) x := by rw [hgx]; exact mem_comp_self _ _
    have h2 : g v ∈ comp (D2.orbit2 G s(u, v)) x := by
      simp only [comp, mem_filter, mem_univ, true_and]
      rw [← hgx]
      refine .rel _ _ ?_
      simp only [Adj, D2.orbit2, mem_image, mem_filter, mem_univ, true_and]
      exact ⟨g, hg, rfl⟩
    calc 2 = ({g u, g v} : Finset V).card := (card_pair (g.injective.ne huv)).symm
      _ ≤ _ := card_le_card (by
        intro w hw; simp only [mem_insert, mem_singleton] at hw
        rcases hw with rfl | rfl <;> assumption)

/-- **Every orbital's components have exactly b₀ points.** -/
theorem card_comp_eq (S : Setting G B₀) {E : Finset (Sym2 V)} (hE : E ∈ orbitals G) (x : V) :
    (comp E x).card = B₀.card := by
  obtain ⟨x₀, hx₀⟩ : B₀.Nonempty := card_pos.mp (by have := S.two; omega)
  obtain ⟨y₀, hy₀, hne⟩ : ∃ y ∈ B₀, y ≠ x₀ := by
    by_contra h; simp only [not_exists, not_and, ne_eq, not_not] at h
    have : B₀.card ≤ 1 := card_le_one.mpr fun a ha b hb => (h a ha).trans (h b hb).symm
    have := S.two; omega
  set E₀ := D2.orbit2 G s(x₀, y₀)
  have hE₀ : E₀ ∈ orbitals G := mem_image.mpr ⟨_, by simpa using hne.symm, rfl⟩
  -- E₀'s component at x₀ has at most b₀ points
  have hle : (comp E₀ x₀).card ≤ B₀.card := card_le_card (comp_sub_block S hx₀ hy₀)
  -- transport to E and x
  obtain ⟨σ, hσ⟩ := S.iso E₀ hE₀ E hE
  obtain ⟨g, hg, hgx⟩ := S.trans (σ x₀) x
  have hEx : (comp E x).card = (comp E₀ x₀).card := by
    rw [← hgx, comp_orbital_image hE hg, card_image_of_injective _ g.injective, ← hσ,
      card_comp_transport]
  rw [hEx]
  refine le_antisymm hle (S.least _ (comp_isBlock hE₀ x₀) (two_le_card_comp S hE₀ x₀) ?_)
  exact lt_of_le_of_lt hle S.lt

theorem comp_ortho (S : Setting G B₀) {E E' : Finset (Sym2 V)} (hE : E ∈ orbitals G)
    (hE' : E' ∈ orbitals G) (x : V) (hne : comp E x ≠ comp E' x) :
    comp E x ∩ comp E' x = {x} := by
  have hI := block_inter (comp_isBlock hE x) (comp_isBlock hE' x)
  have hxI : x ∈ comp E x ∩ comp E' x := mem_inter.mpr ⟨mem_comp_self _ _, mem_comp_self _ _⟩
  by_contra hns
  have h2 : 2 ≤ (comp E x ∩ comp E' x).card := by
    by_contra h; rw [not_le] at h
    exact hns (eq_singleton_iff_unique_mem.mpr ⟨hxI, fun y hy =>
      card_le_one.mp (by omega) y hy x hxI⟩)
  have hle : (comp E x ∩ comp E' x).card ≤ (comp E x).card := card_le_card inter_subset_left
  have hle' : (comp E x ∩ comp E' x).card ≤ (comp E' x).card := card_le_card inter_subset_right
  have hc := card_comp_eq S hE x; have hc' := card_comp_eq S hE' x
  have hge := S.least _ hI h2 (by have := S.lt; omega)
  have e1 : comp E x ∩ comp E' x = comp E x := eq_of_subset_of_card_le inter_subset_left (by omega)
  have e2 : comp E x ∩ comp E' x = comp E' x := eq_of_subset_of_card_le inter_subset_right (by omega)
  exact hne (e1.symm.trans e2)

/-- The design: classes indexed by the orbitals. -/
noncomputable def blkOf (G : Subgroup (Perm V)) : (orbitals G) → V → Finset V :=
  fun o x => comp o.1 x

theorem design (S : Setting G B₀) : Design (blkOf G) where
  self o x := mem_comp_self _ _
  part o x y h := comp_eq_of_mem h
  ortho o o' x hne := comp_ortho S o.2 o'.2 x hne
  cover x y hxy := by
    refine ⟨⟨D2.orbit2 G s(x, y), mem_image.mpr ⟨_, by simpa using hxy, rfl⟩⟩, ?_⟩
    simp only [blkOf, comp, mem_filter, mem_univ, true_and]
    refine .rel _ _ ?_
    simp only [Adj, D2.orbit2, mem_image, mem_filter, mem_univ, true_and]
    exact ⟨1, G.one_mem, by simp⟩
  proper o x h := by
    have := card_comp_eq S o.2 x
    simp only [blkOf] at h; rw [h, card_univ] at this
    have := S.lt; omega

/-- **Lemma L** (imprimitive form): a transitive, imprimitive group whose orbitals are pairwise
isomorphic acts on a prime-power number of points (given Frobenius and Isaacs). -/
theorem lemmaL [Nonempty V] (S : Setting G B₀) (HR : HypRegular V) (HI : HypIsaacs V) :
    ∃ p k : ℕ, p.Prime ∧ Fintype.card V = p ^ k := by
  have D := design S
  refine lemmaL_design D S.two (fun o x => card_comp_eq S o.2 x) ?_ G S.trans
    (fun g hg o x => comp_orbital_image o.2 hg x) HR HI
  intro x
  by_contra h
  simp only [not_exists, ne_eq, not_not] at h
  -- all components through x coincide; then by cover every point lies in it
  obtain ⟨y, hy⟩ : ∃ y, y ≠ x := by
    by_contra h'; simp only [not_exists, ne_eq, not_not] at h'
    have := S.lt; have := S.two
    have : Fintype.card V ≤ 1 := Fintype.card_le_one_iff.mpr fun a b => (h' a).trans (h' b).symm
    omega
  obtain ⟨o, ho⟩ := D.cover x y (Ne.symm hy)
  have hall : comp o.1 x = univ := by
    apply eq_univ_of_forall
    intro z
    by_cases hz : z = x
    · rw [hz]; exact mem_comp_self _ _
    · obtain ⟨o', ho'⟩ := D.cover x z (Ne.symm hz)
      have := h o' o
      simp only [blkOf] at ho' this
      rwa [this] at ho'
  exact D.proper o x hall

end IsoOrbitals
