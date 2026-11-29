/-
# `ExactFamilies.lean` — `orbital-evasiveness-notes.md` Theorems 2.1 and 2.2

* `safe_le_block` — **Theorem 2.2's bound, on SAFE**: for n not a prime power with least prime
  factor p₁ and n = p₁·m, every admissible configuration at n has SAFE ≤ max(p₁·C(m,2), C(⌊n/2⌋,2)).
  Two or more parts: the smallest has size ≤ n/2, and every part has a term ≤ C(size, 2).  One
  part: a class (or D2 part) of F ≥ 2 blocks of size c = n/F, and F ∣ n forces F ≥ p₁, so its
  term F·C(c, 2) = n(c − 1)/2 ≤ n(m − 1)/2; a lone foreign part would make n prime.
* `isBsafe_exact` — at p₁ ∈ {2, 3} with m a prime power the first term dominates and is attained
  by the single class of p₁ blocks of size m at full twist: **B_safe(p₁·m) = p₁·C(m, 2)**.
* `thm21` — **Theorem 2.1**: μ\*(2m) = m(m − 1) for every odd prime power m ≥ 3, given
  `HypHuppert`.
* `thm22` — **Theorem 2.2's exact case p₁ = 3**: μ\*(3m) = 3·C(m, 2) for m a power of a prime
  p ≥ 5, given `HypHuppert`.

The upper half goes through SAFE and Part 0 (`Part0Mu.muStar_le`), the lower through Part E
(`PartEMu.e6_mu`); the notes' own route, a valency count on the group, is not formalised.
-/
import PartEMu

namespace ExactFamilies
open E6 ArkCore E5Assembly PartEMu Part0Mu

/-- **Theorem 2.2's bound, on SAFE.** -/
theorem safe_le_block (C : Config) (hC : GAdm C) {n p₁ m : ℕ} (hCn : C.n = n)
    (hpp : ∀ p b, p.Prime → p ^ b ≠ n) (hp1 : ∀ F, 2 ≤ F → F ∣ n → p₁ ≤ F) (hnm : n = p₁ * m) :
    C.safe ≤ max (p₁ * pairs m) (pairs (n / 2)) := by
  have hsum : n = (C.parts.map CPart.sizeC).sum := by rw [← hCn]; rfl
  match hP : C.parts with
  | [] =>
    have : C.safe = 0 := by simp [Config.safe, hP, minL, crossN, Config.sizes]
    omega
  | x :: y :: rest =>
    have hx : x ∈ C.parts := by rw [hP]; simp
    have hy : y ∈ C.parts := by rw [hP]; simp
    rw [hP] at hsum; simp only [List.map_cons, List.sum_cons] at hsum
    have hle : min x.sizeC y.sizeC ≤ n / 2 := by omega
    rcases le_total x.sizeC y.sizeC with h | h
    · obtain ⟨t, ht, htle⟩ := Prop1.exists_term_le x
      have := safe_le_term C hx ht
      have : pairs x.sizeC ≤ pairs (n / 2) := pairs_mono (by rw [min_eq_left h] at hle; exact hle)
      exact le_max_of_le_right (by omega)
    · obtain ⟨t, ht, htle⟩ := Prop1.exists_term_le y
      have := safe_le_term C hy ht
      have : pairs y.sizeC ≤ pairs (n / 2) := pairs_mono (by rw [min_eq_right h] at hle; exact hle)
      exact le_max_of_le_right (by omega)
  | [x] =>
    have hx : x ∈ C.parts := by rw [hP]; simp
    rw [hP] at hsum; simp only [List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
      Nat.add_zero] at hsum
    -- a class or D2 part of F ≥ 2 blocks of size c, with F·c = n
    have key : ∀ F c, 2 ≤ F → F * c = n → C.safe ≤ F * pairs c → C.safe ≤ p₁ * pairs m := by
      intro F c hF hFc hs
      have hp1F := hp1 F hF ⟨c, hFc.symm⟩
      rcases Nat.eq_zero_or_pos p₁ with h0 | hp0
      · have hc0 : c = 0 := by
          rw [h0, Nat.zero_mul] at hnm; rw [hnm] at hFc
          rcases Nat.mul_eq_zero.1 hFc with h | h <;> omega
        rw [hc0] at hs; simp [pairs] at hs; omega
      have hcm : c ≤ m := Nat.le_of_mul_le_mul_left (by
        calc p₁ * c ≤ F * c := Nat.mul_le_mul_right c hp1F
          _ = p₁ * m := by rw [hFc, hnm]) hp0
      have h1 := two_pairs c
      have h2 := two_pairs m
      have e1 : 2 * (F * pairs c) = n * (c - 1) := by
        calc 2 * (F * pairs c) = F * (2 * pairs c) := by ring
          _ = F * (c * (c - 1)) := by rw [h1]
          _ = n * (c - 1) := by rw [← hFc]; ring
      have e2 : 2 * (p₁ * pairs m) = n * (m - 1) := by
        calc 2 * (p₁ * pairs m) = p₁ * (2 * pairs m) := by ring
          _ = p₁ * (m * (m - 1)) := by rw [h2]
          _ = n * (m - 1) := by rw [hnm]; ring
      have : n * (c - 1) ≤ n * (m - 1) := Nat.mul_le_mul_left n (by omega)
      omega
    match x, hx, hsum with
    | .pc F c d, hx, hsum =>
      obtain ⟨hF1, ⟨b, hb, hcb⟩, -⟩ := hC.2.2.1 _ hx
      simp only [CPart.sizeC] at hsum
      rcases Nat.lt_or_ge F 2 with hF | hF
      · have : F = 1 := by omega
        subst this
        exact absurd (by rw [hcb] at hsum; omega) (hpp C.p b hC.1)
      · exact le_max_of_le_left (key F c hF hsum.symm
          (safe_le_term C hx (by simp [CPart.safeTerms, Part.terms])))
    | .fr r t, hx, hsum =>
      obtain ⟨hr, -⟩ := hC.2.2.1 _ hx
      simp only [CPart.sizeC] at hsum
      exact absurd (by rw [pow_one]; omega) (hpp r 1 hr)
    | .fo F r t, hx, hsum =>
      obtain ⟨hF2, -⟩ := hC.2.2.1 _ hx
      simp only [CPart.sizeC] at hsum
      exact le_max_of_le_left (key F r hF2 hsum.symm
        (safe_le_term C hx (by simp [CPart.safeTerms])))

/-- The single class of F ≥ 2 blocks of size p^b at full twist. -/
def wit (p F b : ℕ) : Config := ⟨p, 2, [CPart.pc F (p ^ b) (p ^ b - 1)]⟩

theorem wit_gadm {p F b : ℕ} (hp : p.Prime) (hF : 1 ≤ F) (hb : 1 ≤ b) : GAdm (wit p F b) := by
  refine ⟨hp, Nat.prime_two, ?_, by simp [wit, Config.foreign]⟩
  intro x hx
  simp only [wit, List.mem_singleton] at hx
  rw [hx]
  exact ⟨hF, ⟨b, hb, rfl⟩, dvd_refl _⟩

theorem wit_n (p F b : ℕ) : (wit p F b).n = F * p ^ b := by
  simp [wit, Config.n, Config.sizes, CPart.sizeC]

theorem wit_safe {p F b : ℕ} (hF : 2 ≤ F) : (wit p F b).safe = F * pairs (p ^ b) := by
  have hk : F * pairs (p ^ b) ≤ (if F % 2 = 1 then F else F / 2) * p ^ b * p ^ b := by
    have h := two_pairs (p ^ b)
    have hc : pairs (p ^ b) ≤ p ^ b * p ^ b / 2 := by
      have : p ^ b * (p ^ b - 1) ≤ p ^ b * p ^ b := Nat.mul_le_mul_left _ (Nat.sub_le _ _)
      omega
    split
    · have : pairs (p ^ b) ≤ p ^ b * p ^ b := le_trans hc (Nat.div_le_self _ _)
      calc F * pairs (p ^ b) ≤ F * (p ^ b * p ^ b) := Nat.mul_le_mul_left F this
        _ = F * p ^ b * p ^ b := by ring
    · rename_i hodd
      obtain ⟨G, rfl⟩ : ∃ G, F = 2 * G := ⟨F / 2, by omega⟩
      rw [show 2 * G / 2 = G by omega]
      have : 2 * pairs (p ^ b) ≤ p ^ b * p ^ b := by omega
      calc 2 * G * pairs (p ^ b) = G * (2 * pairs (p ^ b)) := by ring
        _ ≤ G * (p ^ b * p ^ b) := Nat.mul_le_mul_left G this
        _ = G * p ^ b * p ^ b := by ring
  simp only [wit, Config.safe, Config.sizes, List.flatMap_cons, List.flatMap_nil, List.append_nil,
    CPart.safeTerms, Part.terms, hF, ite_true, List.map_cons, List.map_nil, crossN,
    List.append_nil, minL, List.foldr_cons, List.foldr_nil, List.sum_cons, List.sum_nil]
  omega

/-- **B_safe(p₁·m) = p₁·C(m, 2)** at p₁ ∈ {2, 3}, m = p^b a prime power, n not a prime power. -/
theorem isBsafe_exact {p₁ p b : ℕ} (hp : p.Prime) (hb : 1 ≤ b) (h23 : p₁ = 2 ∨ p₁ = 3)
    (hpp : ∀ r e, r.Prime → r ^ e ≠ p₁ * p ^ b)
    (hp1 : ∀ F, 2 ≤ F → F ∣ p₁ * p ^ b → p₁ ≤ F) :
    IsBsafe (p₁ * p ^ b) (p₁ * pairs (p ^ b)) := by
  have hp1' : 2 ≤ p₁ := by omega
  refine ⟨⟨wit p p₁ b, wit_gadm hp (by omega) hb, wit_n p p₁ b, wit_safe hp1'⟩, ?_⟩
  intro C hC hCn
  have h := safe_le_block C hC hCn hpp hp1 rfl
  have hm2 : 2 ≤ p ^ b := le_trans hp.two_le (by simpa using Nat.pow_le_pow_right hp.pos hb)
  have hdom : pairs (p₁ * p ^ b / 2) ≤ p₁ * pairs (p ^ b) := by
    generalize hmdef : p ^ b = m at hm2 ⊢
    have hm := two_pairs m
    rcases h23 with rfl | rfl
    · rw [show 2 * m / 2 = m by omega]; omega
    · have hk := two_pairs (3 * m / 2)
      have h2k : 2 * (3 * m / 2) ≤ 3 * m := Nat.mul_div_le _ _
      generalize hkdef : 3 * m / 2 = k at hk h2k ⊢
      have hkk : k * (k - 1) ≤ 3 * (m * (m - 1)) := by
        rcases Nat.eq_zero_or_pos k with h0 | h0
        · simp [h0]
        · obtain ⟨j, rfl⟩ : ∃ j, k = j + 1 := ⟨k - 1, by omega⟩
          obtain ⟨i, rfl⟩ : ∃ i, m = i + 2 := ⟨m - 2, by omega⟩
          rw [show j + 1 - 1 = j by omega, show i + 2 - 1 = i + 1 by omega]
          nlinarith
      omega
  exact le_trans h (max_le le_rfl hdom)

/-- **Theorem 2.1**: μ\*(2m) = m(m − 1) for m = p^b an odd prime power (p odd), given `HypHuppert`. -/
theorem thm21 (HH : Part0Fr.HypHuppert) {p b : ℕ} (hp : p.Prime) (hp2 : p ≠ 2) (hb : 1 ≤ b) :
    muStar (2 * p ^ b) = 2 * pairs (p ^ b) := by
  have hodd : p % 2 = 1 := (hp.eq_two_or_odd).resolve_left hp2
  have hmodd : p ^ b % 2 = 1 := by rw [Nat.pow_mod, hodd]; simp
  have hm3 : 3 ≤ p ^ b := le_trans (by have := hp.two_le; omega : 3 ≤ p)
    (by simpa using Nat.pow_le_pow_right hp.pos hb)
  have hpp : ∀ r e, r.Prime → r ^ e ≠ 2 * p ^ b := by
    intro r e hr h
    have h2 : 2 ∣ r ^ e := ⟨p ^ b, h⟩
    have hr2 : r = 2 := ((Nat.prime_dvd_prime_iff_eq Nat.prime_two hr).1 (Nat.prime_two.dvd_of_dvd_pow h2)).symm
    subst hr2
    have hp' : p ∣ 2 ^ e := by
      rw [h]; exact Dvd.dvd.mul_left (dvd_pow_self p (by omega)) 2
    have := (Nat.prime_dvd_prime_iff_eq hp Nat.prime_two).1 (hp.dvd_of_dvd_pow hp')
    exact hp2 this
  have hp1 : ∀ F, 2 ≤ F → F ∣ 2 * p ^ b → 2 ≤ F := fun F h _ => h
  have hB := isBsafe_exact hp hb (Or.inl rfl) hpp hp1
  have hm := two_pairs (p ^ b)
  have habove : pairs (2 * p ^ b) < 25 * (2 * pairs (p ^ b)) := by
    have h2 := two_pairs (2 * p ^ b)
    generalize p ^ b = m at hm h2 hm3 ⊢
    obtain ⟨i, rfl⟩ : ∃ i, m = i + 3 := ⟨m - 3, by omega⟩
    rw [show 2 * (i + 3) - 1 = 2 * i + 5 by omega] at h2
    rw [show i + 3 - 1 = i + 2 by omega] at hm
    nlinarith
  exact (e6_mu HH _ _ (by omega) hB habove).2

/-- **Theorem 2.2, the case p₁ = 3**: μ\*(3m) = 3·C(m, 2) for m = p^b with p ≥ 5 prime, given
`HypHuppert`. -/
theorem thm22 (HH : Part0Fr.HypHuppert) {p b : ℕ} (hp : p.Prime) (hp5 : 5 ≤ p) (hb : 1 ≤ b) :
    muStar (3 * p ^ b) = 3 * pairs (p ^ b) := by
  have hm5 : 5 ≤ p ^ b := le_trans hp5 (by simpa using Nat.pow_le_pow_right hp.pos hb)
  have hpp : ∀ r e, r.Prime → r ^ e ≠ 3 * p ^ b := by
    intro r e hr h
    have h3 : 3 ∣ r ^ e := ⟨p ^ b, h⟩
    have hr3 : r = 3 := ((Nat.prime_dvd_prime_iff_eq Nat.prime_three hr).1 (Nat.prime_three.dvd_of_dvd_pow h3)).symm
    subst hr3
    have hp' : p ∣ 3 ^ e := by
      rw [h]; exact Dvd.dvd.mul_left (dvd_pow_self p (by omega)) 3
    have := (Nat.prime_dvd_prime_iff_eq hp Nat.prime_three).1 (hp.dvd_of_dvd_pow hp')
    omega
  have hp1 : ∀ F, 2 ≤ F → F ∣ 3 * p ^ b → 3 ≤ F := by
    intro F hF hdv
    by_contra hlt
    have : F = 2 := by omega
    subst this
    have h2 : 2 ∣ p ^ b := (Nat.Coprime.dvd_of_dvd_mul_left (by norm_num) hdv)
    have := (Nat.prime_dvd_prime_iff_eq Nat.prime_two hp).1 (Nat.prime_two.dvd_of_dvd_pow h2)
    omega
  have hB := isBsafe_exact hp hb (Or.inr rfl) hpp hp1
  have hm := two_pairs (p ^ b)
  have habove : pairs (3 * p ^ b) < 25 * (3 * pairs (p ^ b)) := by
    have h2 := two_pairs (3 * p ^ b)
    generalize p ^ b = m at hm h2 hm5 ⊢
    obtain ⟨i, rfl⟩ : ∃ i, m = i + 5 := ⟨m - 5, by omega⟩
    rw [show 3 * (i + 5) - 1 = 3 * i + 14 by omega] at h2
    rw [show i + 5 - 1 = i + 4 by omega] at hm
    nlinarith
  exact (e6_mu HH _ _ (by omega) hB habove).2

end ExactFamilies
