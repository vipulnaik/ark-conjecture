import ChiralLimsup
import ExactFamilies

/-!
# `ChiralFive.lean` — chiral lim sup = 1/2 on class 5 (`chiral-graph-properties.md` §7)

* **Lower half, unconditional.** At a prime p ≡ 1 (mod 4) the square-multiplier group
  H_W = {x ↦ w²x + v} is even (`ChiralLimsup.sign_sq`) and Oliver (`chainW`), and each pair orbit
  has at least C(p,2)/2 pairs: (x, u) ↦ {x, x + u²(b − a)} lands in the orbit of {a, b} and is at
  most 4-to-1 (`orbit_half`). Primes ≡ 5 (mod 12) are infinite (`dirichlet12`), so
  lim sup δ_chi ≥ 1/2 on class 5 (`limsup_ge_half`).
* **Upper half, given two named hypotheses.** A prime power in class 5 is p^a with p ≡ 1 (mod 4);
  there δ_chi ≤ 1/2 is the classification of 2-homogeneous groups (Kantor, Huppert), which enters
  as `HypKantorChi`. Every other n in class 5 is odd and not a prime power, so its smallest prime
  factor is ≥ 3 and δ ≤ 1/2 by `ExactFamilies.safe_le_block` (`delta_le_half_odd`, given
  `HypHuppert`); δ_chi ≤ δ.
* **`limsup_eq_half`**: lim sup δ_chi = 1/2 on class 5.
-/

set_option linter.unusedSectionVars false

namespace ChiralFive

open Equiv Finset Classical Part0Mu KUnifPP ChiralLimsup

/-- **(Kantor–Huppert, chiral form)**, the named hypothesis: at a prime power p^a with
p ≡ 1 (mod 4), no Oliver group of even permutations has all its orbitals above C(p^a, 2)/2.
On paper this is Theorem 2 at primes and Theorem 2′ with Huppert's list at proper powers
(`chiral-graph-properties.md` §4); c = 25's exceptional groups are sketched there. -/
structure HypKantorChi : Prop where
  le_half : ∀ p a : ℕ, p.Prime → p % 4 = 1 → 1 ≤ a →
    2 * Chiral.muChi (p ^ a) ≤ ArkCore.pairs (p ^ a)

variable {F : Type} [Field F] [Fintype F] [DecidableEq F]

/-! ## Lower half: the squares at p ≡ 1 (mod 4) -/

theorem sq_fiber (c : Fˣ) : (univ.filter fun u : Fˣ => u ^ 2 = c).card ≤ 2 := by
  by_cases h : ∃ u₀ : Fˣ, u₀ ^ 2 = c
  · obtain ⟨u₀, hu₀⟩ := h
    calc (univ.filter fun u : Fˣ => u ^ 2 = c).card ≤ ({u₀, -u₀} : Finset Fˣ).card := by
          apply card_le_card
          intro u hu
          simp only [mem_filter, mem_univ, true_and] at hu
          have h' : (u : F) ^ 2 = (u₀ : F) ^ 2 := by
            rw [← Units.val_pow_eq_pow_val, ← Units.val_pow_eq_pow_val, hu, hu₀]
          rcases sq_eq_sq_iff_eq_or_eq_neg.mp h' with h | h
          · simp [Units.ext h]
          · have : u = -u₀ := Units.ext (by simp [h])
            simp [this]
      _ ≤ 2 := card_le_two
  · push Not at h
    have : (univ.filter fun u : Fˣ => u ^ 2 = c) = ∅ := by
      ext u; simp [h u]
    rw [this]; simp

/-- **Each pair orbit of the square-multiplier group has ≥ C(|F|,2)/2 pairs**: four times its size
is at least |F|·(|F| − 1). -/
theorem orbit_half {a b : F} (hab : a ≠ b) :
    Fintype.card F * (Fintype.card F - 1) ≤ 4 * (D2.orbit2 (KUnifPP.H (F := F) Wsq) s(a, b)).card := by
  set d := b - a
  have hd : d ≠ 0 := sub_ne_zero.mpr (Ne.symm hab)
  let φ : F × Fˣ → Sym2 F := fun xu => s(xu.1, xu.1 + ((xu.2 ^ 2 : Fˣ) : F) * d)
  have himg : (univ : Finset (F × Fˣ)).image φ ⊆ D2.orbit2 (KUnifPP.H (F := F) Wsq) s(a, b) := by
    intro e he
    simp only [mem_image, mem_univ, true_and, Prod.exists] at he
    obtain ⟨x, u, rfl⟩ := he
    simp only [D2.orbit2, mem_image, mem_filter, mem_univ, true_and]
    refine ⟨KUnifPP.aff (u ^ 2) (x - ((u ^ 2 : Fˣ) : F) * a), ⟨u ^ 2, ⟨u, rfl⟩, _, rfl⟩, ?_⟩
    rw [Sym2.map_mk]
    congr 1
    · simp [KUnifPP.aff_apply]
    · simp only [KUnifPP.aff_apply, φ, d]; ring
  have hfib : ∀ e ∈ (univ : Finset (F × Fˣ)).image φ,
      ((univ : Finset (F × Fˣ)).filter fun xu => φ xu = e).card ≤ 4 := by
    intro e _
    induction e using Sym2.ind with
    | mk x y =>
    have hsub : ((univ : Finset (F × Fˣ)).filter fun xu => φ xu = s(x, y)) ⊆
        ((univ.filter fun u : Fˣ => ((u ^ 2 : Fˣ) : F) * d = y - x).image (fun u => (x, u))) ∪
        ((univ.filter fun u : Fˣ => ((u ^ 2 : Fˣ) : F) * d = x - y).image (fun u => (y, u))) := by
      intro xu hxu
      simp only [mem_filter, mem_univ, true_and, φ, Sym2.eq_iff] at hxu
      obtain ⟨x', u⟩ := xu
      simp only [mem_union, mem_image, mem_filter, mem_univ, true_and]
      rcases hxu with ⟨h1, h2⟩ | ⟨h1, h2⟩
      · left; refine ⟨u, ?_, ?_⟩
        · simp only at h1 h2; rw [← h1]; linear_combination h2
        · simp only at h1; rw [h1]
      · right; refine ⟨u, ?_, ?_⟩
        · simp only at h1 h2; rw [← h1]; linear_combination h2
        · simp only at h1; rw [h1]
    have hone : ∀ c : F, (univ.filter fun u : Fˣ => ((u ^ 2 : Fˣ) : F) * d = c).card ≤ 2 := by
      intro c
      by_cases hc : c / d = 0
      · have : (univ.filter fun u : Fˣ => ((u ^ 2 : Fˣ) : F) * d = c) = ∅ := by
          ext u
          simp only [mem_filter, mem_univ, true_and, Finset.notMem_empty, iff_false]
          intro h
          have : ((u ^ 2 : Fˣ) : F) = c / d := by rw [← h]; field_simp
          rw [hc] at this; exact (u ^ 2).ne_zero this
        rw [this]; simp
      · calc (univ.filter fun u : Fˣ => ((u ^ 2 : Fˣ) : F) * d = c).card
            ≤ (univ.filter fun u : Fˣ => u ^ 2 = Units.mk0 (c / d) hc).card := by
              apply card_le_card
              intro u hu
              simp only [mem_filter, mem_univ, true_and] at hu ⊢
              ext; simp only [Units.val_mk0]; rw [← hu]; field_simp
          _ ≤ 2 := sq_fiber _
    calc _ ≤ _ := card_le_card hsub
      _ ≤ _ := card_union_le _ _
      _ ≤ 2 + 2 := add_le_add (card_image_le.trans (hone _)) (card_image_le.trans (hone _))
      _ = 4 := rfl
  have hcount := card_le_mul_card_image (univ : Finset (F × Fˣ)) 4 hfib
  rw [card_univ, Fintype.card_prod, Fintype.card_units] at hcount
  calc Fintype.card F * (Fintype.card F - 1) ≤ 4 * ((univ : Finset (F × Fˣ)).image φ).card := by
        linarith
    _ ≤ 4 * _ := Nat.mul_le_mul_left 4 (card_le_card himg)

/-- **μ\*_chi(p) ≥ C(p,2)/2** for a finite field of odd characteristic with |F| ≡ 1 (mod 4). -/
theorem muChi_field_half (p : ℕ) [Fact p.Prime] [CharP F p] (hp : Odd p)
    (h1 : Fintype.card F % 4 = 1) :
    ArkCore.pairs (Fintype.card F) ≤ 2 * Chiral.muChi (Fintype.card F) := by
  have hF2 : 2 ≤ Fintype.card F := by have := Fintype.one_lt_card (α := F); omega
  have hm := muChi_ge (m := ArkCore.pairs (Fintype.card F) / 2) (KUnifPP.H (F := F) Wsq)
    ⟨p, 2, Fact.out, Nat.prime_two, ⟨chainW Wsq p⟩⟩ (fun g hg => sign_sq p hp hg) hF2
    (fun a b hab => by
      have h := orbit_half (F := F) hab
      have h2 := ArkCore.two_pairs (Fintype.card F)
      omega)
  have h2 := ArkCore.two_pairs (Fintype.card F)
  have heven : 2 ∣ ArkCore.pairs (Fintype.card F) := by
    have : 4 ∣ Fintype.card F * (Fintype.card F - 1) := by
      have : 4 ∣ Fintype.card F - 1 := by omega
      exact Dvd.dvd.mul_left this _
    omega
  omega

/-- μ\*_chi(p) ≥ C(p,2)/2 at a prime p ≡ 1 (mod 4). -/
theorem muChi_prime_half {p : ℕ} (hp : p.Prime) (h1 : p % 4 = 1) :
    ArkCore.pairs p ≤ 2 * Chiral.muChi p := by
  have : Fact p.Prime := ⟨hp⟩
  have hodd : Odd p := hp.eq_two_or_odd'.resolve_left (by omega)
  have := muChi_field_half (F := ZMod p) p hodd (by rw [ZMod.card]; exact h1)
  rwa [ZMod.card] at this

/-- **lim sup δ_chi ≥ 1/2 on class 5**, unconditionally. -/
theorem limsup_ge_half : LimsupForms.LimsupGe (EssLimits.cls 5) LimitForms.deltaChi (1 / 2) := by
  intro c' hc' N
  obtain ⟨p, hNp, hp, hp5⟩ := LimsupForms.dirichlet12 5 (by norm_num) (N + 6)
  have h6 : 6 ≤ p := by omega
  refine ⟨p, by omega, LimsupForms.mem_cls h6 (by simpa using hp5), ?_⟩
  have hm := muChi_prime_half hp (by omega)
  have hpos : 0 < (ArkCore.pairs p : ℝ) := by
    have := ArkCore.pairs_mono (show 2 ≤ p by omega)
    have h2 : ArkCore.pairs 2 = 1 := by decide
    exact_mod_cast (show 0 < ArkCore.pairs p by omega)
  unfold LimitForms.deltaChi
  rw [le_div_iff₀ hpos]
  have : (ArkCore.pairs p : ℝ) ≤ 2 * Chiral.muChi p := by exact_mod_cast hm
  nlinarith

/-! ## Upper half -/

/-- The least prime factor of an odd number is ≥ 3. -/
theorem minFac_ge_three {n : ℕ} (hn : n % 2 = 1) (h1 : n ≠ 1) : 3 ≤ n.minFac := by
  have hp := Nat.minFac_prime h1
  have h2 := hp.two_le
  rcases (show n.minFac = 2 ∨ 3 ≤ n.minFac by omega) with h | h
  · have := Nat.minFac_dvd n; rw [h] at this; omega
  · exact h

/-- **δ ≤ 1/2 at an odd n ≥ 6 that is not a prime power**, given `HypHuppert`. -/
theorem delta_le_half_odd (HH : Part0Fr.HypHuppert) {n : ℕ} (h6 : 6 ≤ n) (ho : n % 2 = 1)
    (hpp : ∀ p b, p.Prime → p ^ b ≠ n) : EssLimits.delta n ≤ 1 / 2 := by
  set p₁ := n.minFac
  have hp3 : 3 ≤ p₁ := minFac_ge_three ho (by omega)
  set m := n / p₁
  have hnm : n = p₁ * m := (Nat.mul_div_cancel' (Nat.minFac_dvd n)).symm
  have hmu : Part0Mu.muStar n ≤ max (p₁ * ArkCore.pairs m) (ArkCore.pairs (n / 2)) := by
    apply LimsupForms.muStar_le_of_safe HH (by omega)
    intro C hC hCn
    exact ExactFamilies.safe_le_block C hC hCn hpp
      (fun F hF hFn => Nat.minFac_le_of_dvd hF hFn) hnm
  have hpn := LimsupForms.pairs_real n
  have hpos : (0 : ℝ) < ArkCore.pairs n := by
    have : (6 : ℝ) ≤ n := by exact_mod_cast h6
    nlinarith
  unfold EssLimits.delta
  rw [div_le_iff₀ hpos]
  have hn : (n : ℝ) = p₁ * m := by exact_mod_cast hnm
  have hm1 : (1 : ℝ) ≤ m := by
    have : 1 ≤ m := by
      rcases Nat.eq_zero_or_pos m with h | h
      · rw [h] at hnm; omega
      · exact h
    exact_mod_cast this
  have hp3r : (3 : ℝ) ≤ p₁ := by exact_mod_cast hp3
  rcases le_total (p₁ * ArkCore.pairs m) (ArkCore.pairs (n / 2)) with h | h
  · rw [max_eq_right h] at hmu
    have hmu' : (Part0Mu.muStar n : ℝ) ≤ ArkCore.pairs (n / 2) := by exact_mod_cast hmu
    have hh := LimsupForms.pairs_real (n / 2)
    have h2 : ((n / 2 : ℕ) : ℝ) ≤ n / 2 := by
      rw [le_div_iff₀ (by norm_num)]; exact_mod_cast (Nat.div_mul_le_self n 2)
    have h0 : (0 : ℝ) ≤ ((n / 2 : ℕ) : ℝ) := by positivity
    have hn6 : (6 : ℝ) ≤ n := by exact_mod_cast h6
    have e1 : ((n / 2 : ℕ) : ℝ) * (((n / 2 : ℕ) : ℝ) - 1) ≤ (n / 2) * (n / 2) := by nlinarith
    have e2 : ((n : ℝ) / 2) * (n / 2) ≤ n * (n - 1) / 2 := by nlinarith
    linarith
  · rw [max_eq_left h] at hmu
    have hmu' : (Part0Mu.muStar n : ℝ) ≤ p₁ * ArkCore.pairs m := by exact_mod_cast hmu
    have hh := LimsupForms.pairs_real m
    have e1 : (p₁ : ℝ) * (m * (m - 1)) ≤ n * (n - 1) / 2 := by
      rw [hn]
      have : (0 : ℝ) ≤ (p₁ - 2) * m := by nlinarith
      nlinarith
    have e2 : 2 * ((p₁ : ℝ) * ArkCore.pairs m) = p₁ * (m * (m - 1)) := by rw [← hh]; ring
    linarith

/-- **lim sup δ_chi ≤ 1/2 on class 5**, given `HypHuppert` and `HypKantorChi`. -/
theorem limsup_le_half (HH : Part0Fr.HypHuppert) (HK : HypKantorChi) :
    LimsupForms.LimsupLe (EssLimits.cls 5) LimitForms.deltaChi (1 / 2) := by
  apply LimsupForms.limsupLe_of_all
  intro n hn
  have hm := LimsupForms.cls_mod hn
  have h6 := hn.1
  simp at hm
  by_cases hpp : ∃ p b, p.Prime ∧ p ^ b = n
  · obtain ⟨p, b, hp, rfl⟩ := hpp
    have hb : 1 ≤ b := by
      rcases Nat.eq_zero_or_pos b with h | h
      · subst h; simp at h6
      · exact h
    have hp4 : p % 4 = 1 := by
      -- p^b ≡ 5 (mod 12): p is odd and not 3, and p ≡ 3 (mod 4) would give p^b ≡ 3 or 1 (mod 4)
      have hodd : p % 2 = 1 := by
        rcases hp.eq_two_or_odd with h | h
        · subst h
          have : 2 ∣ 2 ^ b := dvd_pow_self 2 (by omega)
          omega
        · exact h
      rcases (show p % 4 = 1 ∨ p % 4 = 3 by omega) with h | h
      · exact h
      · exfalso
        have h3 : 3 ∣ p ^ b ∨ ¬ 3 ∣ p := by
          by_cases h3 : 3 ∣ p
          · exact Or.inl (dvd_pow h3 (by omega))
          · exact Or.inr h3
        -- p^b mod 4 is 3^b mod 4 ∈ {1, 3}; p^b ≡ 1 (mod 4) forces b even, then p^b ≡ 1 (mod 3)
        have hmod4 : p ^ b % 4 = 3 ^ b % 4 := by rw [Nat.pow_mod, h]
        have : p ^ b % 4 = 1 := by omega
        rw [hmod4] at this
        have hbe : b % 2 = 0 := by
          by_contra hbo
          have : 3 ^ b % 4 = 3 := by
            obtain ⟨k, hk⟩ : ∃ k, b = 2 * k + 1 := ⟨b / 2, by omega⟩
            rw [hk, pow_succ, pow_mul, Nat.mul_mod, Nat.pow_mod]; norm_num
          omega
        obtain ⟨k, hk⟩ : ∃ k, b = 2 * k := ⟨b / 2, by omega⟩
        rcases h3 with h3 | h3
        · omega
        · have hp3 : p % 3 = 1 ∨ p % 3 = 2 := by omega
          have : p ^ b % 3 = 1 := by
            rw [hk, pow_mul, Nat.pow_mod, sq, Nat.mul_mod]
            rcases hp3 with h | h <;> rw [h] <;> norm_num
          omega
    have hk := HK.le_half p b hp hp4 hb
    unfold LimitForms.deltaChi
    rcases Nat.eq_zero_or_pos (ArkCore.pairs (p ^ b)) with h0 | h0
    · simp [h0]
    · rw [div_le_iff₀ (by exact_mod_cast h0)]
      have : (2 * Chiral.muChi (p ^ b) : ℝ) ≤ ArkCore.pairs (p ^ b) := by exact_mod_cast hk
      linarith
  · push Not at hpp
    have := delta_le_half_odd HH h6 (by omega) hpp
    exact (LimitForms.deltaChi_sandwich n).2.trans this

/-- **lim sup δ_chi = 1/2 on class 5**: the lower half unconditionally, the upper half given
`HypHuppert` and `HypKantorChi`. -/
theorem limsup_eq_half (HH : Part0Fr.HypHuppert) (HK : HypKantorChi) :
    LimsupForms.LimsupGe (EssLimits.cls 5) LimitForms.deltaChi (1 / 2) ∧
    LimsupForms.LimsupLe (EssLimits.cls 5) LimitForms.deltaChi (1 / 2) :=
  ⟨limsup_ge_half, limsup_le_half HH HK⟩

end ChiralFive
