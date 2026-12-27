import NTBhargava

/-!
# Bhargava's Proposition 3 (uniform marked replacement, MR) as a named hypothesis

Hexagon 2610.00228v1 §3, Proposition 3 (`prop:mr`), stated with its definitions as in the paper:
L = log x, W = exp(L^{0.24}), V(y) = ∏_{ℓ ≤ y}(1 − 1/ℓ); marked prime groups
𝒫ᵢ = {ℓ prime : e^{L^{aᵢ}} ≤ ℓ ≤ e^{2L^{aᵢ}}} for 0.1 < a₁ < ⋯ < a_K < 0.2, Vᵢ = Σ_{ℓ∈𝒫ᵢ} 1/ℓ,
ωᵢ(h) = #{ℓ ∈ 𝒫ᵢ : ℓ ∣ h}, 𝒲(h) = ∏ᵢ ωᵢ(h)·2^{1−ωᵢ(h)}/Vᵢ; R_γ(m) = 1[P⁻(m) > x^γ],
B_γ(m) = D_γ(log m/L)/(L·V(W))·1[P⁻(m) > W] with D_γ(s) = γ⁻¹·ω_B(s/γ), ω_B Buchstab's function.

Buchstab's function is not in Mathlib. `IsBuchstab ω` is its defining integral equation
(ω(u) = 1/u on [1, 2], u·ω(u) = 1 + ∫₁^{u−1} ω for u ≥ 2), which determines ω on [1, ∞) interval by
interval; MR is assumed for every such ω, which is the same as for Buchstab's.

* `HypMR`: Proposition 3, for every fixed modulus, residue, smooth Ψ supported in (1, 2), and fixed
  β > 0, 0 < γ < s₋ < s₊ < 1 and comparison constants, with Bhargava's quantifier order: K₀ first,
  then any K ≥ K₀ and band exponents, then one constant and one threshold for all dyads, intervals,
  coefficients b and invariant selectors F at once. MR rests on the OpenAI Artin paper's Lemma 10.2
  and Prop. 10.3, which rest on PD Thm 3.1 (`pd1-and-marked-type-ii.md` §4); that is not formalised.
* `HypBhargavaDeduction`: Bhargava's §§4–9, MR ⇒ (33)–(34), as a named implication (his own Lean
  development is reported to check it from stated hypotheses; it is not in the source archive).
* `row_bhargava_mr`: MR, the deduction and Balog–Sárközy give AA-exp = 1.
* Sanity: `markWeight_nonneg`, `markWeight_eq_zero` (𝒲 vanishes when a group is unmarked).
-/

open Filter Real

namespace NTMarked

/-- z-rough: no prime factor ≤ z (1 is rough, P⁻(1) = ∞). -/
def Rough (z : ℝ) (m : ℕ) : Prop := ∀ p : ℕ, p.Prime → p ∣ m → z < p

/-- Buchstab's function, by its defining integral equation on [1, ∞). -/
def IsBuchstab (ω : ℝ → ℝ) : Prop :=
  (∀ u : ℝ, 1 ≤ u → u ≤ 2 → ω u = 1 / u) ∧
    ∀ u : ℝ, 2 ≤ u → u * ω u = 1 + ∫ t in (1 : ℝ)..(u - 1), ω t

/-- W = exp(L^{0.24}), L = log x. -/
noncomputable def Wx (x : ℝ) : ℝ := Real.exp (Real.log x ^ (0.24 : ℝ))

open Classical in
/-- V(y) = ∏_{ℓ ≤ y prime} (1 − 1/ℓ). -/
noncomputable def Vprod (y : ℝ) : ℝ :=
  ∏ ℓ ∈ (Finset.range (⌊y⌋₊ + 1)).filter Nat.Prime, (1 - 1 / (ℓ : ℝ))

open Classical in
/-- The marked prime group 𝒫ᵢ for band exponent a: primes in [e^{L^a}, e^{2L^a}]. -/
noncomputable def group (x a : ℝ) : Finset ℕ :=
  (Finset.range (⌊Real.exp (2 * Real.log x ^ a)⌋₊ + 1)).filter (fun ℓ => ℓ.Prime ∧
    Real.exp (Real.log x ^ a) ≤ ℓ)

/-- Vᵢ = Σ_{ℓ ∈ 𝒫ᵢ} 1/ℓ. -/
noncomputable def groupMass (x a : ℝ) : ℝ := ∑ ℓ ∈ group x a, 1 / (ℓ : ℝ)

open Classical in
/-- ωᵢ(h) = #{ℓ ∈ 𝒫ᵢ : ℓ ∣ h}. -/
noncomputable def marks (x a : ℝ) (h : ℕ) : ℕ := ((group x a).filter (· ∣ h)).card

/-- 𝒲(h) = ∏ᵢ ωᵢ(h)·2^{1−ωᵢ(h)}/Vᵢ. -/
noncomputable def markWeight {K : ℕ} (x : ℝ) (a : Fin K → ℝ) (h : ℕ) : ℝ :=
  ∏ i, (marks x (a i) h : ℝ) * (2 : ℝ) ^ ((1 : ℤ) - marks x (a i) h) / groupMass x (a i)

/-- R_γ(m) = 1[P⁻(m) > x^γ]. -/
noncomputable def Rgam (x γ : ℝ) (m : ℕ) : ℝ := by
  classical exact if Rough (x ^ γ) m then 1 else 0

/-- B_γ(m) = D_γ(log m/L)/(L·V(W))·1[P⁻(m) > W], with D_γ(s) = γ⁻¹·ω(s/γ). -/
noncomputable def Bgam (ω : ℝ → ℝ) (x γ : ℝ) (m : ℕ) : ℝ := by
  classical exact
    if Rough (Wx x) m then
      γ⁻¹ * ω (Real.log m / Real.log x / γ) / (Real.log x * Vprod (Wx x))
    else 0

/-- The selector condition: |F| ≤ 1 and F(ℓh) = F(h) for every marked prime ℓ. -/
def Invariant {K : ℕ} (x : ℝ) (a : Fin K → ℝ) (F : ℕ → ℂ) : Prop :=
  (∀ h, ‖F h‖ ≤ 1) ∧ ∀ h : ℕ, 1 ≤ h → ∀ i : Fin K, ∀ ℓ ∈ group x (a i), F (ℓ * h) = F h

open Classical in
/-- The marked sum of (MR). -/
noncomputable def mrSum {K : ℕ} (ω : ℝ → ℝ) (M u : ℕ) (Ψ : ℝ → ℝ) (γ x : ℝ) (a : Fin K → ℝ)
    (Hm Hn α₁ α₂ : ℝ) (b F : ℕ → ℂ) : ℂ :=
  ∑ m ∈ (Finset.range (⌈2 * Hm⌉₊ + 1)).filter (fun m : ℕ => α₁ ≤ (m : ℝ) ∧ (m : ℝ) < α₂),
    ∑ n ∈ (Finset.range (⌈2 * Hn⌉₊ + 1)).filter (fun n : ℕ => Hn ≤ (n : ℝ) ∧ (n : ℝ) < 2 * Hn),
      ((Rgam x γ m - Bgam ω x γ m : ℝ) : ℂ) * b n *
        (if (m * n) % M = u % M then 1 else 0) * (Ψ (((m * n : ℕ) : ℝ) / x) : ℂ) * F (m * n - 1) *
          (markWeight x a (m * n - 1) : ℂ)

/-- **(MR) for fixed data**, in Bhargava's quantifier order. -/
def MRStatement (ω : ℝ → ℝ) (M u : ℕ) (Ψ : ℝ → ℝ) (β γ sm sp κ₁ κ₂ : ℝ) : Prop :=
  ∃ K₀ : ℕ, ∀ K : ℕ, K₀ ≤ K → ∀ a : Fin K → ℝ, StrictMono a → (∀ i, 0.1 < a i ∧ a i < 0.2) →
    ∃ C X₀ : ℝ, ∀ x : ℝ, X₀ ≤ x →
      ∀ Hm Hn : ℝ, x ^ β ≤ Hm → x ^ β ≤ Hn → κ₁ * x ≤ Hm * Hn → Hm * Hn ≤ κ₂ * x →
        x ^ sm ≤ Hm → 2 * Hm ≤ x ^ sp →
        ∀ α₁ α₂ : ℝ, Hm ≤ α₁ → α₂ ≤ 2 * Hm →
        ∀ b : ℕ → ℂ, (∀ n, ‖b n‖ ≤ 1) → (∀ n, b n ≠ 0 → Rough (Wx x) n) →
        ∀ F : ℕ → ℂ, Invariant x a F →
          ‖mrSum ω M u Ψ γ x a Hm Hn α₁ α₂ b F‖ ≤ C * x / Real.log x ^ 6

/-- **Bhargava's Proposition 3 (uniform marked replacement)**, as a named hypothesis. -/
def HypMR : Prop :=
  ∀ (M u : ℕ) (Ψ : ℝ → ℝ) (β γ sm sp κ₁ κ₂ : ℝ), 1 ≤ M → Nat.Coprime u M →
    ContDiff ℝ (⊤ : ℕ∞) Ψ → tsupport Ψ ⊆ Set.Ioo 1 2 →
    0 < β → 0 < γ → γ < sm → sm < sp → sp < 1 → 0 < κ₁ → κ₁ ≤ κ₂ →
    ∀ ω : ℝ → ℝ, IsBuchstab ω → MRStatement ω M u Ψ β γ sm sp κ₁ κ₂

/-- **Bhargava's §§4–9**: MR gives his candidate count (33)–(34). -/
structure HypBhargavaDeduction : Prop where
  out : HypMR → NTBhargava.HypBhargava33

open ExpoRungs EssLimits in
/-- **The Bhargava row from MR**: MR, Bhargava's deduction and Balog–Sárközy give AA-exp = 1. -/
theorem row_bhargava_mr (hMR : HypMR) (D : HypBhargavaDeduction) {c c₁ : ℝ}
    (BS : NTShparlinski.HypBalogSarkozy c c₁) (hc : 0 ≤ c) (hc₁ : 0 < c₁) :
    EssLiminfGe {n | 6 ≤ n} LimitForms.expo 1 :=
  NTBhargava.row_bhargava_aa (D.out hMR) BS hc hc₁

/-! ## Sanity checks on the definitions -/

/-- 𝒲 ≥ 0. -/
theorem markWeight_nonneg {K : ℕ} (x : ℝ) (a : Fin K → ℝ) (h : ℕ) : 0 ≤ markWeight x a h := by
  unfold markWeight
  refine Finset.prod_nonneg fun i _ => ?_
  have hV : 0 ≤ groupMass x (a i) := Finset.sum_nonneg fun ℓ _ => by positivity
  have : (0 : ℝ) ≤ (2 : ℝ) ^ ((1 : ℤ) - marks x (a i) h) := by positivity
  positivity

/-- 𝒲(h) = 0 as soon as one group has no marked prime dividing h ("a factor with ωᵢ = 0 is
zero"). -/
theorem markWeight_eq_zero {K : ℕ} (x : ℝ) (a : Fin K → ℝ) (h : ℕ) (i : Fin K)
    (hi : marks x (a i) h = 0) : markWeight x a h = 0 := by
  unfold markWeight
  exact Finset.prod_eq_zero (Finset.mem_univ i) (by rw [hi]; simp)

/-- Buchstab's function is 1/u on [1, 2]: the base case is consistent (u·(1/u) = 1 at u = 2,
where the integral over [1, 1] vanishes). -/
theorem isBuchstab_two {ω : ℝ → ℝ} (h : IsBuchstab ω) : ω 2 = 1 / 2 :=
  h.1 2 (by norm_num) le_rfl

end NTMarked
