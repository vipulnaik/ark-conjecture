import LimitForms
import Directed

/-!
# Limit statements for the directed and chiral variants (`directed-graph-properties.md` §7,
`chiral-graph-properties.md` §7)

* `Chiral.muChi_le_muStar` — **μ\*_chi(n) ≤ μ\*(n)**: an Oliver group of even permutations is an
  Oliver group.  With `muStar_le_two_muChi`, **δ/2 ≤ δ_chi ≤ δ**.
* `Directed.minOrbDir_le_two` and `muDir_le_two_muStar` — **μ\*_dir(n) ≤ 2μ\*(n)**: an unordered
  orbit lifts to at most twice as many ordered pairs.  With `muStar_le_muDir`,
  **δ/2 ≤ δ_dir ≤ δ**, where δ_dir = μ\*_dir/(n(n − 1)) = μ\*_dir/(2·C(n,2)).
* The inherited slots, per class: ess lim sup ≤ C_i (given `HypHuppert`), and ess lim inf ≥ C_i/2
  under (BCG-AA), lim inf ≥ C_i/2 under (BCG-AL).
No hypotheses beyond those named.
-/

open Finset Equiv Part0Mu Filter

namespace Chiral

/-- **μ\*_chi(n) ≤ μ\*(n).** -/
theorem muChi_le_muStar (n : ℕ) : muChi n ≤ muStar n := by
  classical
  set S := {m | ∃ Γ : Subgroup (Perm (Fin n)), (Γ ≤ alternatingGroup (Fin n) ∧ OliverG Γ) ∧ minOrb Γ = m}
  by_cases hS : S.Nonempty
  · obtain ⟨Γ, hΓ, hm⟩ := Nat.sSup_mem hS (bdd n (fun Γ => Γ ≤ alternatingGroup (Fin n) ∧ OliverG Γ))
    show sSup S ≤ _
    rw [← hm]
    exact le_csSup (bdd n (fun Γ => OliverG Γ)) ⟨Γ, hΓ.2, rfl⟩
  · rw [Set.not_nonempty_iff_eq_empty] at hS
    show sSup S ≤ _
    rw [hS, csSup_empty]; exact Nat.zero_le _

end Chiral

namespace Directed

variable {V : Type} [Fintype V] [DecidableEq V]

/-- An ordered orbit has at most twice as many pairs as the unordered orbit below it. -/
theorem orbitP_le_two (Γ : Subgroup (Perm V)) (e : V × V) :
    (orbitP Γ e).card ≤ 2 * (D2.orbit2 Γ (s(e.1, e.2))).card := by
  classical
  have himg : D2.orbit2 Γ (s(e.1, e.2)) = (orbitP Γ e).image (fun x => s(x.1, x.2)) := by
    simp only [D2.orbit2, orbitP, image_image]; rfl
  rw [himg]
  refine card_le_mul_card_image _ _ (fun z _ => ?_)
  set F := (orbitP Γ e).filter (fun x => s(x.1, x.2) = z)
  by_cases hF : F.Nonempty
  · obtain ⟨x0, hx0⟩ := hF
    have hsub : F ⊆ {x0, x0.swap} := by
      intro y hy
      have h1 := (mem_filter.mp hy).2
      have h0 := (mem_filter.mp hx0).2
      rw [← h0] at h1
      rcases Sym2.eq_iff.mp h1 with ⟨ha, hb⟩ | ⟨ha, hb⟩
      · exact mem_insert.mpr (Or.inl (Prod.ext ha hb))
      · exact mem_insert.mpr (Or.inr (mem_singleton.mpr (Prod.ext ha hb)))
    exact (card_le_card hsub).trans (card_insert_le _ _)
  · rw [not_nonempty_iff_eq_empty.mp hF]; simp

/-- **The least ordered orbit is at most twice the least unordered one.** -/
theorem minOrbDir_le_two (Γ : Subgroup (Perm V)) : minOrbDir Γ ≤ 2 * minOrb Γ := by
  classical
  set SU := (fun o : Finset (Sym2 V) => o.card) '' (Evasive.orbitals Γ : Set (Finset (Sym2 V)))
  by_cases hne : SU.Nonempty
  · obtain ⟨o, ho, hoc⟩ := Nat.sInf_mem hne
    simp only [Evasive.orbitals, coe_image, coe_filter, mem_univ, true_and, Set.mem_image,
      Set.mem_ofPred_eq] at ho
    obtain ⟨e, he, rfl⟩ := ho
    induction e using Sym2.ind with
    | mk a b =>
      have hab : a ≠ b := by simpa using he
      have h1 : minOrbDir Γ ≤ (orbitP Γ (a, b)).card := Nat.sInf_le ⟨(a, b), hab, rfl⟩
      have h2 := orbitP_le_two Γ (a, b)
      show minOrbDir Γ ≤ 2 * sInf SU
      rw [← hoc]; exact h1.trans h2
  · have hD : ((fun e : V × V => (orbitP Γ e).card) '' {e | e.1 ≠ e.2}) = ∅ := by
      rw [Set.eq_empty_iff_forall_notMem]
      rintro _ ⟨⟨a, b⟩, hab, rfl⟩
      apply hne
      refine ⟨_, D2.orbit2 Γ (s(a, b)), ?_, rfl⟩
      simp only [Evasive.orbitals, coe_image, coe_filter, mem_univ, true_and]
      exact ⟨s(a, b), by simpa using hab, rfl⟩
    show sInf _ ≤ _
    rw [hD, Nat.sInf_empty]; exact Nat.zero_le _

/-- **μ\*_dir(n) ≤ 2·μ\*(n).** -/
theorem muDir_le_two_muStar (n : ℕ) : muDir n ≤ 2 * muStar n := by
  classical
  set S := {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ minOrbDir Γ = m}
  by_cases hS : S.Nonempty
  · obtain ⟨Γ, hΓ, hm⟩ := Nat.sSup_mem hS (bddDir n)
    show sSup S ≤ _
    rw [← hm]
    have := le_csSup (Chiral.bdd n (fun Γ => OliverG Γ)) ⟨Γ, hΓ, rfl⟩
    exact (minOrbDir_le_two Γ).trans (Nat.mul_le_mul_left 2 this)
  · rw [Set.not_nonempty_iff_eq_empty] at hS
    show sSup S ≤ _
    rw [hS, csSup_empty]; exact Nat.zero_le _

end Directed

namespace LimitForms
open EssLimits

/-- δ_dir(n) = μ\*_dir(n)/(n(n − 1)), written as μ\*_dir/(2·C(n,2)). -/
noncomputable def deltaDir (n : ℕ) : ℝ := (Directed.muDir n : ℝ) / (2 * (ArkCore.pairs n : ℝ))

/-- δ_chi(n) = μ\*_chi(n)/C(n,2). -/
noncomputable def deltaChi (n : ℕ) : ℝ := (Chiral.muChi n : ℝ) / (ArkCore.pairs n : ℝ)

/-- **δ/2 ≤ δ_dir ≤ δ.** -/
theorem deltaDir_sandwich (n : ℕ) : delta n / 2 ≤ deltaDir n ∧ deltaDir n ≤ delta n := by
  have h1 : (Part0Mu.muStar n : ℝ) ≤ Directed.muDir n := by exact_mod_cast Directed.muStar_le_muDir n
  have h2 : (Directed.muDir n : ℝ) ≤ 2 * Part0Mu.muStar n := by
    exact_mod_cast Directed.muDir_le_two_muStar n
  unfold delta deltaDir
  rcases Nat.eq_zero_or_pos (ArkCore.pairs n) with h0 | h0
  · simp [h0]
  · have hp : (0 : ℝ) < ArkCore.pairs n := by exact_mod_cast h0
    constructor
    · rw [div_div, mul_comm, div_le_div_iff_of_pos_right (by positivity)]; exact h1
    · rw [div_le_div_iff₀ (by positivity) hp]; nlinarith

/-- **δ/2 ≤ δ_chi ≤ δ.** -/
theorem deltaChi_sandwich (n : ℕ) : delta n / 2 ≤ deltaChi n ∧ deltaChi n ≤ delta n := by
  have h1 : (Part0Mu.muStar n : ℝ) ≤ 2 * Chiral.muChi n := by
    exact_mod_cast Chiral.muStar_le_two_muChi n
  have h2 : (Chiral.muChi n : ℝ) ≤ Part0Mu.muStar n := by exact_mod_cast Chiral.muChi_le_muStar n
  unfold delta deltaChi
  rcases Nat.eq_zero_or_pos (ArkCore.pairs n) with h0 | h0
  · simp [h0]
  · have hp : (0 : ℝ) < ArkCore.pairs n := by exact_mod_cast h0
    constructor
    · rw [div_div, div_le_div_iff₀ (by positivity) hp]; nlinarith
    · exact div_le_div_of_nonneg_right h2 hp.le

/-- Transfer of an ess lim sup bound to a smaller function. -/
theorem limsup_of_le {S : Set ℕ} {f g : ℕ → ℝ} {c : ℝ} (hfg : ∀ n, g n ≤ f n)
    (h : EssUpperA.EssLimsupLe S f c) : EssUpperA.EssLimsupLe S g c := fun c' hc' => by
  filter_upwards [h c' hc'] with n hn hS using (hfg n).trans (hn hS)

/-- Transfer of a lim inf bound to a function at least half as large. -/
theorem half_of_le {L : Filter ℕ} {S : Set ℕ} {f g : ℕ → ℝ} {c : ℝ} (hfg : ∀ n, f n / 2 ≤ g n)
    (h : ∀ c' < c, ∀ᶠ n in L, n ∈ S → c' ≤ f n) : ∀ c' < c / 2, ∀ᶠ n in L, n ∈ S → c' ≤ g n := by
  intro c' hc'
  filter_upwards [h (2 * c') (by linarith)] with n hn hS
  have := hn hS; have := hfg n; linarith

/-- **Directed, per class: ess lim sup δ_dir ≤ C_i** (given `HypHuppert`), **ess lim inf ≥ C_i/2**
under (BCG-AA), **lim inf ≥ C_i/2** under (BCG-AL). -/
theorem dir_slots (HH : Part0Fr.HypHuppert) (i : Fin 12) :
    EssUpperA.EssLimsupLe (cls i) deltaDir (Sigma.capCol i) ∧
    ((∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) BCG.almostAll) →
      EssLiminfGe (cls i) deltaDir (Sigma.capCol i / 2)) ∧
    ((∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) atTop) →
      LiminfGe (cls i) deltaDir (Sigma.capCol i / 2)) :=
  ⟨limsup_of_le (fun n => (deltaDir_sandwich n).2) (EscCount.ess_limsup_le' HH i),
   fun H => half_of_le (fun n => (deltaDir_sandwich n).1) (ess_liminf_ge H i),
   fun H => half_of_le (fun n => (deltaDir_sandwich n).1) (liminf_ge H i)⟩

/-- **Chiral, per class: ess lim sup δ_chi ≤ C_i** (given `HypHuppert`), **ess lim inf ≥ C_i/2**
under (BCG-AA), **lim inf ≥ C_i/2** under (BCG-AL). -/
theorem chi_slots (HH : Part0Fr.HypHuppert) (i : Fin 12) :
    EssUpperA.EssLimsupLe (cls i) deltaChi (Sigma.capCol i) ∧
    ((∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) BCG.almostAll) →
      EssLiminfGe (cls i) deltaChi (Sigma.capCol i / 2)) ∧
    ((∀ ε : ℝ, 0 < ε → ε < 1 → BCG.Hyp (SigmaHalf.W0 ε) atTop) →
      LiminfGe (cls i) deltaChi (Sigma.capCol i / 2)) :=
  ⟨limsup_of_le (fun n => (deltaChi_sandwich n).2) (EscCount.ess_limsup_le' HH i),
   fun H => half_of_le (fun n => (deltaChi_sandwich n).1) (ess_liminf_ge H i),
   fun H => half_of_le (fun n => (deltaChi_sandwich n).1) (liminf_ge H i)⟩

end LimitForms
