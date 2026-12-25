import SolvableLimits
import ChiralLimsup
import EssLimits
import PartEG

/-!
# `SolvableFloors.lean` — the solvable relaxation's lim inf floors (`solvable-relaxation.md` §§3, 6)

lim inf δ_solv ≥ 1/9 on odd n and ≥ 1/16 on even n. The group is a product of affine groups
AGL(1, pᵢ) on disjoint blocks of prime sizes pᵢ near n/k: solvable, with intra orbitals C(pᵢ, 2)
and cross orbitals pᵢ·pⱼ, so δ_solv ≥ about 1/k². The supply of near-equal primes is the
circle method's ternary and four-prime theorems with almost equal summands (Matomäki–Maynard–Shao
2017 for k = 3; the even case by one further prime), which enter as the named hypotheses
`HypTernaryAE` and `HypFourAE`. Unlike most named hypotheses here, these are published theorems,
not conjectures; they are hypotheses only because the circle method is not in Mathlib.

* `sumG` — Γ₁ × Γ₂ acting on X ⊕ Y; `sumG_solvable`; `Bounds` (every point orbit ≥ s, every pair
  orbit ≥ m) and `bounds_sum` (min s, min(m₁, m₂, s₁s₂)).
* `bounds_agl` — AGL(1, p) on ℤ/p: point orbits p, pair orbits C(p, 2).
* `muSolv_ge` — a solvable group with all pair orbits ≥ m bounds μ\*_solv.
* `liminf_odd`, `liminf_even` — the two floors.
-/

set_option linter.unusedSectionVars false

namespace SolvableFloors

open Equiv Finset Classical Part0Mu Filter EssLimits

/-! ## Products on disjoint unions -/

variable {X Y : Type} [Fintype X] [DecidableEq X] [Fintype Y] [DecidableEq Y]

/-- Γ₁ × Γ₂ acting on X ⊕ Y. -/
noncomputable def sumG (Γ₁ : Subgroup (Perm X)) (Γ₂ : Subgroup (Perm Y)) : Subgroup (Perm (X ⊕ Y)) :=
  (Γ₁.prod Γ₂).map (Perm.sumCongrHom X Y)

theorem sumCongr_mem {Γ₁ : Subgroup (Perm X)} {Γ₂ : Subgroup (Perm Y)} {g₁ g₂}
    (h₁ : g₁ ∈ Γ₁) (h₂ : g₂ ∈ Γ₂) : Perm.sumCongr g₁ g₂ ∈ sumG Γ₁ Γ₂ :=
  ⟨(g₁, g₂), ⟨h₁, h₂⟩, rfl⟩

theorem sumG_solvable {Γ₁ : Subgroup (Perm X)} {Γ₂ : Subgroup (Perm Y)}
    (h₁ : Group.IsSolvable Γ₁) (h₂ : Group.IsSolvable Γ₂) : Group.IsSolvable (sumG Γ₁ Γ₂) := by
  have : Group.IsSolvable (Γ₁.prod Γ₂) :=
    Group.isSolvable_of_isSolvable_injective (f := (Subgroup.prodEquiv Γ₁ Γ₂).toMonoidHom)
      (Subgroup.prodEquiv Γ₁ Γ₂).injective
  exact Group.isSolvable_of_surjective ((Perm.sumCongrHom X Y).subgroupMap_surjective (Γ₁.prod Γ₂))

/-- The orbit of a point. -/
noncomputable def ptOrb {V : Type} [Fintype V] [DecidableEq V] (Γ : Subgroup (Perm V)) (x : V) :
    Finset V := ((univ : Finset (Perm V)).filter (· ∈ Γ)).image (fun g => g x)

/-- Every point orbit has ≥ s points and every pair orbit ≥ m pairs. -/
def Bounds {V : Type} [Fintype V] [DecidableEq V] (Γ : Subgroup (Perm V)) (s m : ℕ) : Prop :=
  (∀ x, s ≤ (ptOrb Γ x).card) ∧ ∀ e : Sym2 V, ¬ e.IsDiag → m ≤ (D2.orbit2 Γ e).card

theorem orbit2_inl {Γ₁ : Subgroup (Perm X)} (Γ₂ : Subgroup (Perm Y)) (e : Sym2 X) :
    (D2.orbit2 Γ₁ e).image (Sym2.map Sum.inl) ⊆ D2.orbit2 (sumG Γ₁ Γ₂) (e.map Sum.inl) := by
  intro f hf
  simp only [mem_image, D2.orbit2, mem_filter, mem_univ, true_and] at hf ⊢
  obtain ⟨_, ⟨g, hg, rfl⟩, rfl⟩ := hf
  refine ⟨Perm.sumCongr g 1, sumCongr_mem hg (one_mem _), ?_⟩
  rw [Sym2.map_map, Sym2.map_map]; rfl

theorem orbit2_inr (Γ₁ : Subgroup (Perm X)) {Γ₂ : Subgroup (Perm Y)} (e : Sym2 Y) :
    (D2.orbit2 Γ₂ e).image (Sym2.map Sum.inr) ⊆ D2.orbit2 (sumG Γ₁ Γ₂) (e.map Sum.inr) := by
  intro f hf
  simp only [mem_image, D2.orbit2, mem_filter, mem_univ, true_and] at hf ⊢
  obtain ⟨_, ⟨g, hg, rfl⟩, rfl⟩ := hf
  refine ⟨Perm.sumCongr 1 g, sumCongr_mem (one_mem _) hg, ?_⟩
  rw [Sym2.map_map, Sym2.map_map]; rfl

theorem bounds_sum {Γ₁ : Subgroup (Perm X)} {Γ₂ : Subgroup (Perm Y)} {s₁ m₁ s₂ m₂ : ℕ}
    (h₁ : Bounds Γ₁ s₁ m₁) (h₂ : Bounds Γ₂ s₂ m₂) :
    Bounds (sumG Γ₁ Γ₂) (min s₁ s₂) (min m₁ (min m₂ (s₁ * s₂))) := by
  refine ⟨fun x => ?_, fun e he => ?_⟩
  · rcases x with a | b
    · refine (min_le_left _ _).trans ((h₁.1 a).trans ?_)
      calc (ptOrb Γ₁ a).card = ((ptOrb Γ₁ a).image Sum.inl).card :=
            (card_image_of_injective _ Sum.inl_injective).symm
        _ ≤ _ := by
          apply card_le_card
          intro y hy
          simp only [ptOrb, mem_image, mem_filter, mem_univ, true_and] at hy ⊢
          obtain ⟨_, ⟨g, hg, rfl⟩, rfl⟩ := hy
          exact ⟨_, sumCongr_mem hg (one_mem Γ₂), rfl⟩
    · refine (min_le_right _ _).trans ((h₂.1 b).trans ?_)
      calc (ptOrb Γ₂ b).card = ((ptOrb Γ₂ b).image Sum.inr).card :=
            (card_image_of_injective _ Sum.inr_injective).symm
        _ ≤ _ := by
          apply card_le_card
          intro y hy
          simp only [ptOrb, mem_image, mem_filter, mem_univ, true_and] at hy ⊢
          obtain ⟨_, ⟨g, hg, rfl⟩, rfl⟩ := hy
          exact ⟨_, sumCongr_mem (one_mem Γ₁) hg, rfl⟩
  · induction e using Sym2.ind with
    | mk x y =>
    rcases x with a | b <;> rcases y with a' | b'
    · have hne : ¬ (s(a, a') : Sym2 X).IsDiag := by
        intro h; exact he (by simp only [Sym2.mk_isDiag_iff] at h ⊢; rw [h])
      refine (min_le_left _ _).trans ((h₁.2 _ hne).trans ?_)
      have := card_le_card (orbit2_inl (Γ₁ := Γ₁) Γ₂ s(a, a'))
      rw [card_image_of_injective _ (Sym2.map.injective Sum.inl_injective)] at this
      simpa [Sym2.map_mk] using this
    · -- a cross pair
      refine (min_le_right _ _).trans ((min_le_right _ _).trans ?_)
      refine (Nat.mul_le_mul (h₁.1 a) (h₂.1 b')).trans ?_
      rw [← card_product]
      calc ((ptOrb Γ₁ a) ×ˢ (ptOrb Γ₂ b')).card
          = (((ptOrb Γ₁ a) ×ˢ (ptOrb Γ₂ b')).image
              (fun xy : X × Y => (s(Sum.inl xy.1, Sum.inr xy.2) : Sym2 (X ⊕ Y)))).card := by
            refine (card_image_of_injective _ ?_).symm
            rintro ⟨x₁, y₁⟩ ⟨x₂, y₂⟩ h
            simp only [Sym2.eq_iff, Sum.inl.injEq, Sum.inr.injEq, reduceCtorEq, false_and,
              or_false] at h
            rw [h.1, h.2]
        _ ≤ _ := by
          apply card_le_card
          intro f hf
          simp only [mem_image, mem_product, ptOrb, mem_filter, mem_univ, true_and, Prod.exists]
            at hf
          obtain ⟨x', y', ⟨⟨g₁, hg₁, rfl⟩, ⟨g₂, hg₂, rfl⟩⟩, rfl⟩ := hf
          simp only [D2.orbit2, mem_image, mem_filter, mem_univ, true_and]
          exact ⟨_, sumCongr_mem hg₁ hg₂, by simp [Sym2.map_mk]⟩
    · refine (min_le_right _ _).trans ((min_le_right _ _).trans ?_)
      refine (Nat.mul_le_mul (h₁.1 a') (h₂.1 b)).trans ?_
      rw [← card_product]
      calc ((ptOrb Γ₁ a') ×ˢ (ptOrb Γ₂ b)).card
          = (((ptOrb Γ₁ a') ×ˢ (ptOrb Γ₂ b)).image
              (fun xy : X × Y => (s(Sum.inl xy.1, Sum.inr xy.2) : Sym2 (X ⊕ Y)))).card := by
            refine (card_image_of_injective _ ?_).symm
            rintro ⟨x₁, y₁⟩ ⟨x₂, y₂⟩ h
            simp only [Sym2.eq_iff, Sum.inl.injEq, Sum.inr.injEq, reduceCtorEq, false_and,
              or_false] at h
            rw [h.1, h.2]
        _ ≤ _ := by
          apply card_le_card
          intro f hf
          simp only [mem_image, mem_product, ptOrb, mem_filter, mem_univ, true_and, Prod.exists]
            at hf
          obtain ⟨x', y', ⟨⟨g₁, hg₁, rfl⟩, ⟨g₂, hg₂, rfl⟩⟩, rfl⟩ := hf
          simp only [D2.orbit2, mem_image, mem_filter, mem_univ, true_and]
          exact ⟨_, sumCongr_mem hg₁ hg₂, by simp [Sym2.map_mk, Sym2.eq_swap]⟩
    · have hne : ¬ (s(b, b') : Sym2 Y).IsDiag := by
        intro h; exact he (by simp only [Sym2.mk_isDiag_iff] at h ⊢; rw [h])
      refine (min_le_right _ _).trans ((min_le_left _ _).trans ((h₂.2 _ hne).trans ?_))
      have := card_le_card (orbit2_inr Γ₁ (Γ₂ := Γ₂) s(b, b'))
      rw [card_image_of_injective _ (Sym2.map.injective Sum.inr_injective)] at this
      simpa [Sym2.map_mk] using this

/-! ## The affine block -/

theorem bounds_agl (p : ℕ) [Fact p.Prime] :
    Bounds (KUnifPP.H (F := ZMod p) ⊤) p (ArkCore.pairs p) := by
  refine ⟨fun x => ?_, fun e he => ?_⟩
  · calc p = (univ : Finset (ZMod p)).card := by rw [card_univ, ZMod.card]
      _ ≤ _ := by
        apply card_le_card
        intro y _
        simp only [ptOrb, mem_image, mem_filter, mem_univ, true_and]
        exact ⟨KUnifPP.aff 1 (y - x), ⟨1, Subgroup.mem_top _, _, rfl⟩, by simp⟩
  · induction e using Sym2.ind with
    | mk a b =>
    have hab : a ≠ b := fun h => he (by rw [h]; exact Sym2.mk_isDiag_iff.mpr rfl)
    have := ChiralLimsup.orbit_card (F := ZMod p) ⊤ (fun _ => Or.inl (Subgroup.mem_top _)) hab
    rwa [ZMod.card] at this

theorem agl_solvable (p : ℕ) [Fact p.Prime] : Group.IsSolvable (KUnifPP.H (F := ZMod p) ⊤) :=
  SolvableLimits.chain_solvable Fact.out Nat.prime_two (ChiralLimsup.chainW ⊤ p)

/-- **A solvable group with every pair orbit ≥ m bounds μ\*_solv** (≥ 2 points). -/
theorem muSolv_ge {V : Type} [Fintype V] [DecidableEq V] (Γ : Subgroup (Perm V))
    (hΓ : Group.IsSolvable Γ) {m : ℕ} (hV : 2 ≤ Fintype.card V)
    (horb : ∀ e : Sym2 V, ¬ e.IsDiag → m ≤ (D2.orbit2 Γ e).card) :
    m ≤ SolvableLimits.muSolv (Fintype.card V) := by
  let e : V ≃ Fin (Fintype.card V) := Fintype.equivFin V
  set Γ' := Γ.map e.permCongrHom.toMonoidHom
  have hmin : m ≤ minOrb Γ := by
    unfold minOrb
    obtain ⟨a, b, hab⟩ := Fintype.exists_pair_of_one_lt_card (by omega : 1 < Fintype.card V)
    have hne : ((fun o : Finset (Sym2 V) => o.card) '' (Evasive.orbitals Γ : Set _)).Nonempty :=
      ⟨_, D2.orbit2 Γ s(a, b), mem_coe.mpr (mem_image.mpr ⟨s(a, b), by simpa using hab, rfl⟩), rfl⟩
    apply le_csInf hne
    rintro _ ⟨o, ho, rfl⟩
    obtain ⟨x, hx, rfl⟩ := mem_image.mp ho
    simp only [mem_filter, mem_univ, true_and] at hx
    exact horb x hx
  have hm' : minOrb Γ' = minOrb Γ := CycDef.minOrb_transport e Γ
  have hs : Group.IsSolvable Γ' :=
    Group.isSolvable_of_surjective (e.permCongrHom.toMonoidHom.subgroupMap_surjective Γ)
  have := le_csSup (Chiral.bdd _ (fun Γ => Group.IsSolvable Γ)) ⟨Γ', hs, rfl⟩
  exact hmin.trans (hm' ▸ this)

/-! ## μ\*_solv at sums of primes -/

theorem pairs_le_mul {a b : ℕ} (h : a ≤ b) : ArkCore.pairs a ≤ a * b := by
  unfold ArkCore.pairs
  calc a * (a - 1) / 2 ≤ a * (a - 1) := Nat.div_le_self _ _
    _ ≤ a * b := Nat.mul_le_mul_left a (by omega)

theorem pairs_mono' {a b : ℕ} (h : a ≤ b) : ArkCore.pairs a ≤ ArkCore.pairs b := by
  unfold ArkCore.pairs
  exact Nat.div_le_div_right (Nat.mul_le_mul h (by omega))

/-- Bounds with point orbits ≥ s and pair orbits ≥ C(s, 2), from blocks of prime size ≥ s. -/
theorem bounds_mono {V : Type} [Fintype V] [DecidableEq V] {Γ : Subgroup (Perm V)} {s m s' m' : ℕ}
    (h : Bounds Γ s m) (hs : s' ≤ s) (hm : m' ≤ m) : Bounds Γ s' m' :=
  ⟨fun x => hs.trans (h.1 x), fun e he => hm.trans (h.2 e he)⟩

theorem bounds_sum_pairs {Γ₁ : Subgroup (Perm X)} {Γ₂ : Subgroup (Perm Y)} {s : ℕ}
    (h₁ : Bounds Γ₁ s (ArkCore.pairs s)) (h₂ : Bounds Γ₂ s (ArkCore.pairs s)) :
    Bounds (sumG Γ₁ Γ₂) s (ArkCore.pairs s) := by
  have := bounds_sum h₁ h₂
  refine bounds_mono this (by simp) ?_
  simp only [le_min_iff, le_refl, true_and]
  exact pairs_le_mul le_rfl

theorem bounds_prime {p s : ℕ} [Fact p.Prime] (hs : s ≤ p) :
    Bounds (KUnifPP.H (F := ZMod p) ⊤) s (ArkCore.pairs s) :=
  bounds_mono (bounds_agl p) hs (pairs_mono' hs)

/-- **Three primes ≥ s summing to n give μ\*_solv(n) ≥ C(s, 2).** -/
theorem muSolv_three {p₁ p₂ p₃ s : ℕ} (h₁ : p₁.Prime) (h₂ : p₂.Prime) (h₃ : p₃.Prime)
    (hs₁ : s ≤ p₁) (hs₂ : s ≤ p₂) (hs₃ : s ≤ p₃) :
    ArkCore.pairs s ≤ SolvableLimits.muSolv (p₁ + p₂ + p₃) := by
  have := Fact.mk h₁; have := Fact.mk h₂; have := Fact.mk h₃
  set Γ := sumG (sumG (KUnifPP.H (F := ZMod p₁) ⊤) (KUnifPP.H (F := ZMod p₂) ⊤))
    (KUnifPP.H (F := ZMod p₃) ⊤)
  have hB : Bounds Γ s (ArkCore.pairs s) :=
    bounds_sum_pairs (bounds_sum_pairs (bounds_prime hs₁) (bounds_prime hs₂)) (bounds_prime hs₃)
  have hS : Group.IsSolvable Γ :=
    sumG_solvable (sumG_solvable (agl_solvable p₁) (agl_solvable p₂)) (agl_solvable p₃)
  have hcard : Fintype.card ((ZMod p₁ ⊕ ZMod p₂) ⊕ ZMod p₃) = p₁ + p₂ + p₃ := by
    simp [Fintype.card_sum, ZMod.card]
  have h2 := h₁.two_le
  have := muSolv_ge Γ hS (by rw [hcard]; omega) hB.2
  rwa [hcard] at this

/-- **Four primes ≥ s summing to n give μ\*_solv(n) ≥ C(s, 2).** -/
theorem muSolv_four {p₁ p₂ p₃ p₄ s : ℕ} (h₁ : p₁.Prime) (h₂ : p₂.Prime) (h₃ : p₃.Prime)
    (h₄ : p₄.Prime) (hs₁ : s ≤ p₁) (hs₂ : s ≤ p₂) (hs₃ : s ≤ p₃) (hs₄ : s ≤ p₄) :
    ArkCore.pairs s ≤ SolvableLimits.muSolv (p₁ + p₂ + p₃ + p₄) := by
  have := Fact.mk h₁; have := Fact.mk h₂; have := Fact.mk h₃; have := Fact.mk h₄
  set Γ := sumG (sumG (sumG (KUnifPP.H (F := ZMod p₁) ⊤) (KUnifPP.H (F := ZMod p₂) ⊤))
    (KUnifPP.H (F := ZMod p₃) ⊤)) (KUnifPP.H (F := ZMod p₄) ⊤)
  have hB : Bounds Γ s (ArkCore.pairs s) :=
    bounds_sum_pairs (bounds_sum_pairs (bounds_sum_pairs (bounds_prime hs₁) (bounds_prime hs₂))
      (bounds_prime hs₃)) (bounds_prime hs₄)
  have hS : Group.IsSolvable Γ :=
    sumG_solvable (sumG_solvable (sumG_solvable (agl_solvable p₁) (agl_solvable p₂))
      (agl_solvable p₃)) (agl_solvable p₄)
  have hcard : Fintype.card (((ZMod p₁ ⊕ ZMod p₂) ⊕ ZMod p₃) ⊕ ZMod p₄) = p₁ + p₂ + p₃ + p₄ := by
    simp [Fintype.card_sum, ZMod.card]
  have h2 := h₁.two_le
  have := muSolv_ge Γ hS (by rw [hcard]; omega) hB.2
  rwa [hcard] at this

/-! ## The named hypotheses and the floors -/

/-- **Ternary Goldbach with almost equal summands** (Matomäki–Maynard–Shao 2017, in the weak form
used here): for every ε > 0, every large odd n is p₁ + p₂ + p₃ with each pᵢ ≥ (1/3 − ε)·n. -/
structure HypTernaryAE : Prop where
  rep : ∀ ε : ℝ, 0 < ε → ∀ᶠ n : ℕ in atTop, n % 2 = 1 →
    ∃ p₁ p₂ p₃ : ℕ, p₁.Prime ∧ p₂.Prime ∧ p₃.Prime ∧ n = p₁ + p₂ + p₃ ∧
      (1 / 3 - ε) * n ≤ p₁ ∧ (1 / 3 - ε) * n ≤ p₂ ∧ (1 / 3 - ε) * n ≤ p₃

/-- **Four primes with almost equal summands**, the even-n form (from `HypTernaryAE` and one
further prime near n/4, `solvable-relaxation.md` §3). -/
structure HypFourAE : Prop where
  rep : ∀ ε : ℝ, 0 < ε → ∀ᶠ n : ℕ in atTop, n % 2 = 0 →
    ∃ p₁ p₂ p₃ p₄ : ℕ, p₁.Prime ∧ p₂.Prime ∧ p₃.Prime ∧ p₄.Prime ∧ n = p₁ + p₂ + p₃ + p₄ ∧
      (1 / 4 - ε) * n ≤ p₁ ∧ (1 / 4 - ε) * n ≤ p₂ ∧ (1 / 4 - ε) * n ≤ p₃ ∧
      (1 / 4 - ε) * n ≤ p₄

/-- From μ\*_solv(n) ≥ C(s, 2) with s ≥ a·n to δ_solv(n) ≥ c' eventually, for c' < a². -/
theorem floor_step {a c' : ℝ} (ha : 0 < a) (hc : c' < a ^ 2) :
    ∀ᶠ n : ℕ in atTop, ∀ s : ℕ, a * n ≤ s → ArkCore.pairs s ≤ SolvableLimits.muSolv n →
      c' ≤ SolvableLimits.deltaSolv n := by
  -- a·(a·n − 1)/(n − 1) ≥ c' once n ≥ N
  have hlim : ∀ᶠ n : ℕ in atTop, c' * ((n : ℝ) * (n - 1)) ≤ a * n * (a * n - 1) := by
    have hgap : 0 < a ^ 2 - c' := by linarith
    filter_upwards [eventually_ge_atTop (⌈(a + |c'|) / (a ^ 2 - c')⌉₊ + 2)] with n hn
    have hn' : ((⌈(a + |c'|) / (a ^ 2 - c')⌉₊ : ℕ) : ℝ) + 2 ≤ n := by exact_mod_cast hn
    have hceil := Nat.le_ceil ((a + |c'|) / (a ^ 2 - c'))
    have hN : (a + |c'|) / (a ^ 2 - c') ≤ n := by linarith
    rw [div_le_iff₀ hgap] at hN
    have hn0 : (0 : ℝ) ≤ n := by positivity
    have habs : -|c'| ≤ c' := neg_abs_le c'
    nlinarith [abs_nonneg c']
  filter_upwards [hlim, eventually_ge_atTop 2] with n hn hn2 s hs hmu
  have hn2r : (2 : ℝ) ≤ n := by exact_mod_cast hn2
  have hpos : (0 : ℝ) < ArkCore.pairs n := by
    have := two_pairs_real n (by omega); nlinarith
  unfold SolvableLimits.deltaSolv
  rw [le_div_iff₀ hpos]
  have hps := two_pairs_real n (by omega)
  have hmu' : (ArkCore.pairs s : ℝ) ≤ SolvableLimits.muSolv n := by exact_mod_cast hmu
  rcases Nat.eq_zero_or_pos s with h0 | h0
  · -- s = 0 forces a·n ≤ 0
    rw [h0] at hs; simp at hs
    have : (0 : ℝ) < a * n := by positivity
    linarith
  · have hss := two_pairs_real s h0
    have hs0 : (0 : ℝ) ≤ a * n := by positivity
    have : a * n * (a * n - 1) ≤ (s : ℝ) * (s - 1) := by
      have : (1 : ℝ) ≤ s := by exact_mod_cast h0
      nlinarith
    nlinarith

/-- **lim inf δ_solv ≥ 1/9 on odd n**, given `HypTernaryAE`. -/
theorem liminf_odd (H : HypTernaryAE) :
    LiminfGe {n | n % 2 = 1} SolvableLimits.deltaSolv (1 / 9) := by
  intro c' hc'
  -- pick ε with (1/3 − ε)² > c'
  set ε : ℝ := min (1 / 6) ((1 / 9 - c') / 2) with hε
  have hε0 : 0 < ε := lt_min (by norm_num) (by linarith)
  have hε6 : ε ≤ 1 / 6 := min_le_left _ _
  have hεc : ε ≤ (1 / 9 - c') / 2 := min_le_right _ _
  have ha : 0 < 1 / 3 - ε := by linarith
  have hca : c' < (1 / 3 - ε) ^ 2 := by nlinarith
  filter_upwards [H.rep ε hε0, floor_step ha hca] with n hrep hstep hodd
  obtain ⟨p₁, p₂, p₃, h₁, h₂, h₃, hn, hp₁, hp₂, hp₃⟩ := hrep hodd
  set s := min p₁ (min p₂ p₃)
  have hs : (1 / 3 - ε) * n ≤ s := by
    simp only [s, Nat.cast_min, le_min_iff]; exact ⟨hp₁, hp₂, hp₃⟩
  have hmu := muSolv_three h₁ h₂ h₃ (min_le_left _ _) ((min_le_right _ _).trans (min_le_left _ _))
    ((min_le_right _ _).trans (min_le_right _ _))
  rw [← hn] at hmu
  exact hstep s hs hmu

/-- **lim inf δ_solv ≥ 1/16 on even n**, given `HypFourAE`. -/
theorem liminf_even (H : HypFourAE) :
    LiminfGe {n | n % 2 = 0} SolvableLimits.deltaSolv (1 / 16) := by
  intro c' hc'
  set ε : ℝ := min (1 / 8) ((1 / 16 - c') / 2) with hε
  have hε0 : 0 < ε := lt_min (by norm_num) (by linarith)
  have hε8 : ε ≤ 1 / 8 := min_le_left _ _
  have hεc : ε ≤ (1 / 16 - c') / 2 := min_le_right _ _
  have ha : 0 < 1 / 4 - ε := by linarith
  have hca : c' < (1 / 4 - ε) ^ 2 := by nlinarith
  filter_upwards [H.rep ε hε0, floor_step ha hca] with n hrep hstep hev
  obtain ⟨p₁, p₂, p₃, p₄, h₁, h₂, h₃, h₄, hn, hp₁, hp₂, hp₃, hp₄⟩ := hrep hev
  set s := min p₁ (min p₂ (min p₃ p₄))
  have hs : (1 / 4 - ε) * n ≤ s := by
    simp only [s, Nat.cast_min, le_min_iff]; exact ⟨hp₁, hp₂, hp₃, hp₄⟩
  have hmu := muSolv_four h₁ h₂ h₃ h₄ (min_le_left _ _)
    ((min_le_right _ _).trans (min_le_left _ _))
    ((min_le_right _ _).trans ((min_le_right _ _).trans (min_le_left _ _)))
    ((min_le_right _ _).trans ((min_le_right _ _).trans (min_le_right _ _)))
  rw [← hn] at hmu
  exact hstep s hs hmu

/-! ## The conditional even value 1/4 (lower half) -/

/-- **Two primes ≥ s summing to n give μ\*_solv(n) ≥ C(s, 2).** -/
theorem muSolv_two {p₁ p₂ s : ℕ} (h₁ : p₁.Prime) (h₂ : p₂.Prime) (hs₁ : s ≤ p₁) (hs₂ : s ≤ p₂) :
    ArkCore.pairs s ≤ SolvableLimits.muSolv (p₁ + p₂) := by
  have := Fact.mk h₁; have := Fact.mk h₂
  set Γ := sumG (KUnifPP.H (F := ZMod p₁) ⊤) (KUnifPP.H (F := ZMod p₂) ⊤)
  have hB : Bounds Γ s (ArkCore.pairs s) := bounds_sum_pairs (bounds_prime hs₁) (bounds_prime hs₂)
  have hS : Group.IsSolvable Γ := sumG_solvable (agl_solvable p₁) (agl_solvable p₂)
  have hcard : Fintype.card (ZMod p₁ ⊕ ZMod p₂) = p₁ + p₂ := by simp [Fintype.card_sum, ZMod.card]
  have h2 := h₁.two_le
  have := muSolv_ge Γ hS (by rw [hcard]; omega) hB.2
  rwa [hcard] at this

/-- **Binary Goldbach with almost equal summands along L**: for every ε > 0, along L every even n
is p₁ + p₂ with each pᵢ ≥ (1/2 − ε)·n. Along `atTop` this is a conjecture (`solvable-relaxation.md`
§3's all-large-n binary input); along `densityOne` it is the almost-all form. -/
structure HypBinaryAE (L : Filter ℕ) : Prop where
  rep : ∀ ε : ℝ, 0 < ε → ∀ᶠ n : ℕ in L, n % 2 = 0 →
    ∃ p₁ p₂ : ℕ, p₁.Prime ∧ p₂.Prime ∧ n = p₁ + p₂ ∧ (1 / 2 - ε) * n ≤ p₁ ∧ (1 / 2 - ε) * n ≤ p₂

theorem even_step {L : Filter ℕ} (hL : L ≤ atTop) (H : HypBinaryAE L) (c' : ℝ) (hc' : c' < 1 / 4) :
    ∀ᶠ n in L, n ∈ {n | n % 2 = 0} → c' ≤ SolvableLimits.deltaSolv n := by
  set ε : ℝ := min (1 / 4) ((1 / 4 - c') / 2) with hε
  have hε0 : 0 < ε := lt_min (by norm_num) (by linarith)
  have hε4 : ε ≤ 1 / 4 := min_le_left _ _
  have hεc : ε ≤ (1 / 4 - c') / 2 := min_le_right _ _
  have ha : 0 < 1 / 2 - ε := by linarith
  have hca : c' < (1 / 2 - ε) ^ 2 := by nlinarith
  filter_upwards [H.rep ε hε0, hL (floor_step ha hca)] with n hrep hstep hev
  obtain ⟨p₁, p₂, h₁, h₂, hn, hp₁, hp₂⟩ := hrep hev
  set s := min p₁ p₂
  have hs : (1 / 2 - ε) * n ≤ s := by
    simp only [s, Nat.cast_min, le_min_iff]; exact ⟨hp₁, hp₂⟩
  have hmu := muSolv_two h₁ h₂ (min_le_left _ _) (min_le_right _ _)
  rw [← hn] at hmu
  exact hstep s hs hmu

/-- **lim inf δ_solv ≥ 1/4 on even n** under the all-large-n binary input. -/
theorem liminf_even_binary (H : HypBinaryAE atTop) :
    LiminfGe {n | n % 2 = 0} SolvableLimits.deltaSolv (1 / 4) :=
  fun c' hc' => even_step le_rfl H c' hc'

/-- **ess lim inf δ_solv ≥ 1/4 on even n** under the almost-all binary input. -/
theorem ess_liminf_even_binary (H : HypBinaryAE densityOne) :
    EssLiminfGe {n | n % 2 = 0} SolvableLimits.deltaSolv (1 / 4) :=
  fun c' hc' => even_step densityOne_le_atTop H c' hc'

/-! ## The conditional odd value 3 − 2√2 (lower half): a fused pair beside a prime -/

/-- **A fused pair of blocks of size c = p^b**: a transitive solvable group on 2c points with
every pair orbit ≥ c(c − 1). It is `PartEG`'s Oliver realisation of one fused class (F = 2, no
foreign block), and Oliver groups are solvable. -/
theorem fused_pair (p b : ℕ) [Fact p.Prime] (hb : b ≠ 0) :
    ∃ (X : Type) (_ : Fintype X) (_ : DecidableEq X) (G : Subgroup (Perm X)),
      Fintype.card X = 2 * p ^ b ∧ Group.IsSolvable G ∧
      Bounds G (2 * p ^ b) (p ^ b * (p ^ b - 1)) := by
  classical
  let F : Fin 1 → ℕ := ![2]
  have : ∀ i, NeZero (F i) := fun i => ⟨by fin_cases i; simp [F]⟩
  let r : Fin 0 → ℕ := Fin.elim0
  have : ∀ j, Fact (r j).Prime := fun j => j.elim0
  obtain ⟨X, i1, i2, G, hX, ⟨ch⟩, htr, horb⟩ := PartEG.partE_M_exists (F := F) (r := r) p 2
    (fun _ => b) (fun _ => hb) (Fin.elim0) (fun j => j.elim0) (fun j => j.elim0) (fun j => j.elim0)
  have hn : (PartEG.cfgM p 2 F (fun _ => b) r Fin.elim0).n = 2 * p ^ b := by
    rw [PartEG.cfgM_n]; simp [F]
  have href : (PartEG.cfgM p 2 F (fun _ => b) r Fin.elim0).refined = p ^ b * (p ^ b - 1) := by
    have h2 := ArkCore.two_pairs (p ^ b)
    simp [PartEG.cfgM, E6.Config.refined, E6.Config.sizes, E6.CPart.refinedTerms, E6.CPart.sizeC,
      E6.crossN, E6.minL, F, ArkCore.orb_full]
    rw [min_eq_left (by rw [h2]; exact Nat.mul_le_mul_left _ (Nat.sub_le _ _)), h2]
  rw [hn] at hX
  rw [href] at horb
  have hp := (Fact.out : p.Prime).two_le
  have hc : 1 ≤ p ^ b := Nat.one_le_pow _ _ (by omega)
  refine ⟨X, i1, i2, G, hX, SolvableLimits.chain_solvable Fact.out Nat.prime_two ch, ?_, horb⟩
  intro x
  rw [← hX]
  calc Fintype.card X = (univ : Finset X).card := card_univ.symm
    _ ≤ _ := by
      apply card_le_card
      intro y _
      obtain ⟨g, hg, hgy⟩ := htr rfl rfl x y
      simp only [ptOrb, mem_image, mem_filter, mem_univ, true_and]
      exact ⟨g, hg, hgy⟩

/-- **A fused pair beside a prime**: n = 2c + r with c = p^b, r prime gives
μ\*_solv(n) ≥ min(c(c − 1), C(r, 2), 2c·r). -/
theorem muSolv_fused {p b r : ℕ} (hp : p.Prime) (hb : b ≠ 0) (hr : r.Prime) :
    min (p ^ b * (p ^ b - 1)) (min (ArkCore.pairs r) (2 * p ^ b * r)) ≤
      SolvableLimits.muSolv (2 * p ^ b + r) := by
  have := Fact.mk hp; have := Fact.mk hr
  obtain ⟨X, _, _, G, hX, hS, hB⟩ := fused_pair p b hb
  have hB2 := bounds_sum hB (bounds_agl r)
  have hS2 := sumG_solvable hS (agl_solvable r)
  have hcard : Fintype.card (X ⊕ ZMod r) = 2 * p ^ b + r := by
    rw [Fintype.card_sum, hX, ZMod.card]
  have h2 := hr.two_le
  have := muSolv_ge (sumG G (KUnifPP.H (F := ZMod r) ⊤)) hS2 (by rw [hcard]; omega) hB2.2
  rwa [hcard] at this

/-- **The odd near-balanced split** along L: for every ε > 0, along L every odd n is 2c + r with
c a prime power, r prime, c ≥ (α − ε)·n and r ≥ (β − ε)·n, where α = (2 − √2)/2 and β = √2 − 1
are the balance shares (`solvable-relaxation.md` §3). Along `atTop` this is §3's all-large-n
binary input; along `densityOne`, the almost-all one. -/
structure HypOddFusedAE (L : Filter ℕ) : Prop where
  rep : ∀ ε : ℝ, 0 < ε → ∀ᶠ n : ℕ in L, n % 2 = 1 →
    ∃ p b r : ℕ, p.Prime ∧ b ≠ 0 ∧ r.Prime ∧ n = 2 * p ^ b + r ∧
      ((2 - √2) / 2 - ε) * n ≤ (p ^ b : ℕ) ∧ (√2 - 1 - ε) * n ≤ r

/-- s ≥ κ·n forces k·s(s − 1) ≥ c'·n(n − 1) eventually, for c' < k·κ². -/
theorem quad_step {κ k c' : ℝ} (hκ : 0 < κ) (hk : 0 ≤ k) (hc : c' < k * κ ^ 2) :
    ∀ᶠ n : ℕ in atTop, ∀ s : ℝ, κ * n ≤ s → c' * ((n : ℝ) * (n - 1)) ≤ k * (s * (s - 1)) := by
  have hgap : 0 < k * κ ^ 2 - c' := by linarith
  filter_upwards [eventually_ge_atTop ⌈1 / κ⌉₊,
    eventually_ge_atTop ⌈(k * κ + |c'|) / (k * κ ^ 2 - c')⌉₊] with n hn1 hn2 s hs
  have h1 : 1 / κ ≤ n := (Nat.le_ceil _).trans (by exact_mod_cast hn1)
  have h2 : (k * κ + |c'|) / (k * κ ^ 2 - c') ≤ n := (Nat.le_ceil _).trans (by exact_mod_cast hn2)
  rw [div_le_iff₀ hκ] at h1
  rw [div_le_iff₀ hgap] at h2
  have hκn : 1 ≤ κ * n := by linarith
  have hn0 : (0 : ℝ) ≤ n := Nat.cast_nonneg _
  have hs1 : κ * n * (κ * n - 1) ≤ s * (s - 1) := by nlinarith
  have hkey : k * κ - c' ≤ (k * κ ^ 2 - c') * n := by
    have := le_abs_self c'; have := neg_abs_le c'; nlinarith
  have hmain : c' * ((n : ℝ) * (n - 1)) ≤ k * (κ * n * (κ * n - 1)) := by
    have : k * (κ * n * (κ * n - 1)) - c' * ((n : ℝ) * (n - 1)) =
        n * ((k * κ ^ 2 - c') * n - (k * κ - c')) := by ring
    have : 0 ≤ (n : ℝ) * ((k * κ ^ 2 - c') * n - (k * κ - c')) :=
      mul_nonneg hn0 (by linarith)
    linarith
  nlinarith [mul_le_mul_of_nonneg_left hs1 hk]

theorem sqrt2_bounds : (1.414 : ℝ) < √2 ∧ √2 < 1.4143 := by
  constructor
  · rw [show (1.414 : ℝ) = √(1.414 ^ 2) by rw [Real.sqrt_sq (by norm_num)]]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)
  · rw [show (1.4143 : ℝ) = √(1.4143 ^ 2) by rw [Real.sqrt_sq (by norm_num)]]
    exact Real.sqrt_lt_sqrt (by norm_num) (by norm_num)

/-- The cross term: c ≥ a·n and r ≥ b'·n give c'·n(n − 1) ≤ 2·(2·c·r) when c' < 4ab'. -/
theorem cross_term {a b' c' : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b') (hc : c' < 4 * (a * b'))
    {n c r : ℝ} (hn1 : 1 ≤ n) (hcn : a * n ≤ c) (hrn : b' * n ≤ r) :
    c' * (n * (n - 1)) ≤ 2 * (2 * c * r) := by
  have hn : 0 ≤ n := by linarith
  have h1 : a * n * (b' * n) ≤ c * r :=
    mul_le_mul hcn hrn (mul_nonneg hb hn) ((mul_nonneg ha hn).trans hcn)
  have h2 : c' * (n * (n - 1)) ≤ 4 * (a * b') * (n * n) := by
    rcases le_total c' 0 with h0 | h0
    · have : 0 ≤ 4 * (a * b') * (n * n) := by positivity
      have : c' * (n * (n - 1)) ≤ 0 :=
        mul_nonpos_of_nonpos_of_nonneg h0 (mul_nonneg hn (by linarith))
      linarith
    · have : n * (n - 1) ≤ n * n := by nlinarith
      have : c' * (n * (n - 1)) ≤ c' * (n * n) := mul_le_mul_of_nonneg_left this h0
      have : c' * (n * n) ≤ 4 * (a * b') * (n * n) := mul_le_mul_of_nonneg_right hc.le (by positivity)
      linarith
  have : 4 * (a * b') * (n * n) = 4 * (a * n * (b' * n)) := by ring
  linarith

theorem odd_step {L : Filter ℕ} (hL : L ≤ atTop) (H : HypOddFusedAE L) (c' : ℝ)
    (hc' : c' < 3 - 2 * √2) :
    ∀ᶠ n in L, n ∈ {n | n % 2 = 1} → c' ≤ SolvableLimits.deltaSolv n := by
  obtain ⟨hs1, hs2⟩ := sqrt2_bounds
  have hs : √2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  set α : ℝ := (2 - √2) / 2
  set β : ℝ := √2 - 1
  have hαv : α = (2 - √2) / 2 := rfl
  have hβv : β = √2 - 1 := rfl
  have hα : 2 * α ^ 2 = 3 - 2 * √2 := by rw [hαv]; nlinarith
  have hβ : β ^ 2 = 3 - 2 * √2 := by rw [hβv]; nlinarith
  set g := 3 - 2 * √2 - c'
  have hg : 0 < g := by simp only [g]; linarith
  set ε : ℝ := min (g / 8) (1 / 20) with hε
  have hε0 : 0 < ε := lt_min (by linarith) (by norm_num)
  have hεg : ε ≤ g / 8 := min_le_left _ _
  have hε20 : ε ≤ 1 / 20 := min_le_right _ _
  have hαε : 0 < α - ε := by rw [hαv]; linarith
  have hβε : 0 < β - ε := by rw [hβv]; linarith
  -- the three terms, as multiples of n(n − 1)
  have hcA : c' < 2 * (α - ε) ^ 2 := by nlinarith
  have hcB : c' < (β - ε) ^ 2 := by nlinarith
  have hcC : c' < 4 * ((α - ε) * (β - ε)) := by
    have : 0.2 < 4 * ((α - ε) * (β - ε)) := by rw [hαv, hβv]; nlinarith
    have : 3 - 2 * √2 < 0.2 := by linarith
    linarith
  filter_upwards [H.rep ε hε0, hL (quad_step hαε (by norm_num : (0 : ℝ) ≤ 2) hcA),
    hL (quad_step hβε (by norm_num : (0 : ℝ) ≤ 1) (by linarith : c' < 1 * (β - ε) ^ 2)), hL (eventually_ge_atTop 2)]
    with n hrep hA hB hn2 hodd
  obtain ⟨p, b, r, hp, hb, hr, hn, hpc, hpr⟩ := hrep hodd
  have hmu := muSolv_fused hp hb hr
  rw [← hn] at hmu
  have hn2r : (2 : ℝ) ≤ n := by exact_mod_cast hn2
  have hpos : (0 : ℝ) < ArkCore.pairs n := by
    have := two_pairs_real n (by omega); nlinarith
  unfold SolvableLimits.deltaSolv
  rw [le_div_iff₀ hpos]
  have hps := two_pairs_real n (by omega)
  set c := p ^ b with hcdef
  have hc1 : 1 ≤ c := Nat.one_le_pow _ _ hp.pos
  have hr1 : 1 ≤ r := hr.one_lt.le
  have hmu' : (min (c * (c - 1)) (min (ArkCore.pairs r) (2 * c * r)) : ℝ) ≤ SolvableLimits.muSolv n := by
    exact_mod_cast hmu
  have hcc : ((c * (c - 1) : ℕ) : ℝ) = (c : ℝ) * ((c : ℝ) - 1) := by
    rw [Nat.cast_mul, Nat.cast_sub hc1, Nat.cast_one]
  have hrr := two_pairs_real r hr1
  have tA : c' * ((n : ℝ) * (n - 1)) ≤ 2 * ((c * (c - 1) : ℕ) : ℝ) := by
    rw [hcc]; exact hA c hpc
  have tB : c' * ((n : ℝ) * (n - 1)) ≤ 2 * (ArkCore.pairs r : ℝ) := by
    rw [← hrr]; simpa using hB r hpr
  have tC : c' * ((n : ℝ) * (n - 1)) ≤ 2 * ((2 * c * r : ℕ) : ℝ) := by
    push_cast
    exact cross_term hαε.le hβε.le hcC (by linarith) hpc hpr
  have tmin : c' * ((n : ℝ) * (n - 1)) ≤
      2 * (min (c * (c - 1)) (min (ArkCore.pairs r) (2 * c * r)) : ℝ) := by
    rw [mul_min_of_nonneg _ _ (by norm_num), mul_min_of_nonneg _ _ (by norm_num)]
    refine le_min ?_ (le_min tB ?_)
    · rw [hcc] at tA; exact tA
    · push_cast at tC; exact tC
  nlinarith

/-- **lim inf δ_solv ≥ 3 − 2√2 on odd n** under the all-large-n odd input. -/
theorem liminf_odd_fused (H : HypOddFusedAE atTop) :
    LiminfGe {n | n % 2 = 1} SolvableLimits.deltaSolv (3 - 2 * √2) :=
  fun c' hc' => odd_step le_rfl H c' hc'

/-- **ess lim inf δ_solv ≥ 3 − 2√2 on odd n** under the almost-all odd input. -/
theorem ess_liminf_odd_fused (H : HypOddFusedAE densityOne) :
    EssLiminfGe {n | n % 2 = 1} SolvableLimits.deltaSolv (3 - 2 * √2) :=
  fun c' hc' => odd_step densityOne_le_atTop H c' hc'

end SolvableFloors
