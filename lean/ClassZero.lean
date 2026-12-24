import EssUpperAssembly
import LimsupForms

/-!
# Class 0's lim sup: δ(n) ≤ (1/3)·n/(n − 1) at every n ≡ 0 (mod 12), n ≥ 30

`EssUpperA.cfg_bound` bounds each shape Proposition 1 leaves by the class ceiling C_i, which
needs the escape exclusion.  At n ≡ 0 (mod 12) a cruder bound, 1/3, holds at every n,
escapes included:
* one fused class alone, n = F·c: 12 ∣ n forces F ≥ 3 (else the prime power c is divisible
  by both 2 and 3), and 2·SAFE ≤ F·c² = n²/F;
* one class beside a foreign prime: 2·SAFE ≤ min((F·c)², r²) ≤ n²/4;
* the two-foreign shapes: ≤ n²/9 and n²/16 (`TwoForeign`);
* a foreign prime alone: n would be prime.
`mu_upper0` assembles it as `mu_upper` does, given `HypHuppert`.
-/

namespace EssUpperA
open E6 ArkCore Real Filter

theorem min_sq_le {x y s : ℝ} (hx : 0 ≤ x) (hy : 0 ≤ y) (h1 : s ≤ x ^ 2) (h2 : s ≤ y ^ 2) :
    4 * s ≤ (x + y) ^ 2 := by
  rcases le_total x y with h | h <;> nlinarith

/-- **Every shape Proposition 1 leaves, at n ≡ 0 (mod 12): 2·SAFE ≤ n²/3.** -/
theorem cfg_bound0 (C : Config) (hC : GAdm C) (hfo : C.FoFree)
    (hpc : (C.parts.filter Prop1Final.isPc).length ≤ 1)
    (hfr : (C.parts.filter Prop1Final.isFr).length ≤ 2)
    (hn : 30 ≤ C.n) (h12 : C.n % 12 = 0) :
    3 * (2 * (C.safe : ℝ)) ≤ (C.n : ℝ) ^ 2 := by
  obtain ⟨P, Q, hP, hQ, hperm⟩ := PartEMu.split_parts C.parts hfo
  have hn2 : (0 : ℝ) ≤ (C.n : ℝ) ^ 2 := by positivity
  obtain ⟨hpP, hqQ, hall, hnd⟩ := hC
  have hpairs : ∀ m, 2 * (pairs m : ℝ) ≤ (m : ℝ) ^ 2 := pairs_real
  match P, Q, hP, hQ, hperm with
  | [], [], _, _, hperm =>
    have := n_of_perm hperm; simp at this; omega
  | [], [(r, t)], _, _, hperm =>
    exfalso
    have hx : CPart.fr r t ∈ C.parts := hperm.mem_iff.mpr (by simp)
    have hr := (hall _ hx).1
    have : C.n = r := by rw [n_of_perm hperm]; simp [CPart.sizeC]
    have h2 : 2 ∣ r := ⟨C.n / 2, by omega⟩
    rcases hr.eq_one_or_self_of_dvd 2 h2 with h | h <;> omega
  | [(F, c, d)], [], _, _, hperm =>
    have hx : CPart.pc F c d ∈ C.parts := hperm.mem_iff.mpr (by simp)
    obtain ⟨hF1, ⟨b, hb, hcb⟩, -⟩ := hall _ hx
    have hnF : C.n = F * c := by rw [n_of_perm hperm]; simp [CPart.sizeC]
    have hs : C.safe ≤ F * pairs c :=
      safe_le_term C hx (by simp [CPart.safeTerms, E5Assembly.Part.terms])
    -- F ≥ 3
    have hF3 : 3 ≤ F := by
      by_contra hF; push Not at hF
      have hp := hpP
      have h3 : 3 ∣ C.p ^ b := by
        rw [← hcb]
        have : 3 ∣ F * c := ⟨C.n / 3, by omega⟩
        rcases (Nat.Prime.dvd_mul Nat.prime_three).mp this with h | h
        · exact absurd (Nat.le_of_dvd (by omega) h) (by omega)
        · exact h
      have h2 : 2 ∣ C.p ^ b := by
        rw [← hcb]
        interval_cases F
        · exact ⟨C.n / 2, by omega⟩
        · have : 4 ∣ 2 * c := ⟨C.n / 4, by omega⟩
          exact ⟨c / 2, by omega⟩
      have e3 := (Nat.prime_dvd_prime_iff_eq Nat.prime_three hp).mp
        (Nat.prime_three.dvd_of_dvd_pow h3)
      have e2 := (Nat.prime_dvd_prime_iff_eq Nat.prime_two hp).mp
        (Nat.prime_two.dvd_of_dvd_pow h2)
      omega
    have hsr : (C.safe : ℝ) ≤ F * pairs c := by exact_mod_cast hs
    have hFr : (3 : ℝ) ≤ F := by exact_mod_cast hF3
    have hnr' : (C.n : ℝ) = F * c := by rw [hnF]; push_cast; ring
    have h1 : 2 * (C.safe : ℝ) ≤ F * c ^ 2 := by nlinarith [hpairs c]
    have h2 : 3 * ((F : ℝ) * c ^ 2) ≤ (C.n : ℝ) ^ 2 := by
      rw [hnr']; have : (0 : ℝ) ≤ c ^ 2 := by positivity
      nlinarith
    nlinarith
  | [(F, c, d)], [(r, t)], _, _, hperm =>
    have hx : CPart.pc F c d ∈ C.parts := hperm.mem_iff.mpr (by simp)
    have hy : CPart.fr r t ∈ C.parts := hperm.mem_iff.mpr (by simp)
    obtain ⟨hF1, -, -⟩ := hall _ hx
    have hnF : C.n = F * c + r := by rw [n_of_perm hperm]; simp [CPart.sizeC]
    have hB1 : C.safe ≤ F * pairs c :=
      safe_le_term C hx (by simp [CPart.safeTerms, E5Assembly.Part.terms])
    have hB2 : C.safe ≤ orb r t false := safe_le_term C hy (by simp [CPart.safeTerms])
    have hFr : (1 : ℝ) ≤ F := by exact_mod_cast hF1
    have hb1 : 2 * (C.safe : ℝ) ≤ ((F : ℝ) * c) ^ 2 := by
      have h0 : (C.safe : ℝ) ≤ F * pairs c := by exact_mod_cast hB1
      have hc : (0 : ℝ) ≤ c ^ 2 := by positivity
      have hpc := hpairs c
      have hF0 : (0 : ℝ) ≤ F := by linarith
      have s1 : 2 * (C.safe : ℝ) ≤ F * c ^ 2 := by
        calc 2 * (C.safe : ℝ) ≤ F * (2 * pairs c) := by linarith
          _ ≤ F * c ^ 2 := mul_le_mul_of_nonneg_left hpc hF0
      have s2 : (F : ℝ) * c ^ 2 ≤ ((F : ℝ) * c) ^ 2 := by
        rw [mul_pow]; exact mul_le_mul_of_nonneg_right (by nlinarith) hc
      linarith
    have hb2 : 2 * (C.safe : ℝ) ≤ (r : ℝ) ^ 2 := by
      have : C.safe ≤ pairs r := hB2.trans (orb_le_pairs r t false)
      have : (C.safe : ℝ) ≤ pairs r := by exact_mod_cast this
      nlinarith [hpairs r]
    have hm := min_sq_le (by positivity) (by positivity) hb1 hb2
    have hnr' : (C.n : ℝ) = F * c + r := by rw [hnF]; push_cast; ring
    rw [hnr']
    nlinarith
  | [], [(r1, t1), (r2, t2)], _, _, hperm =>
    have hne : r1 ≠ r2 := by
      have hnd' := hnd
      unfold Config.foreign at hnd'
      have := (hperm.filterMap _).nodup_iff.mp hnd'
      simpa using this
    have h9 : 9 * C.safe ≤ pairs C.n := by
      rcases Nat.lt_or_gt_of_ne hne with h | h
      · exact TwoForeign.s6_ceiling ⟨C.p, C.q, C.parts⟩ ⟨hpP, hqQ, hall, hnd⟩ hperm h
      · exact TwoForeign.s6_ceiling ⟨C.p, C.q, C.parts⟩ ⟨hpP, hqQ, hall, hnd⟩
          (hperm.trans (List.Perm.swap _ _ _)) h
    have h9r : 9 * (C.safe : ℝ) ≤ pairs C.n := by exact_mod_cast h9
    nlinarith [hpairs C.n]
  | [(F, c, d)], [(r1, t1), (r2, t2)], _, _, hperm =>
    have hne : r1 ≠ r2 := by
      have hnd' := hnd
      unfold Config.foreign at hnd'
      have := (hperm.filterMap _).nodup_iff.mp hnd'
      simpa using this
    have h16 : 16 * C.safe ≤ pairs C.n := by
      rcases Nat.lt_or_gt_of_ne hne with h | h
      · exact TwoForeign.s11_ceiling ⟨C.p, C.q, C.parts⟩ ⟨hpP, hqQ, hall, hnd⟩ hperm h
      · exact TwoForeign.s11_ceiling ⟨C.p, C.q, C.parts⟩ ⟨hpP, hqQ, hall, hnd⟩
          (hperm.trans (List.Perm.cons _ (List.Perm.swap _ _ _))) h
    have : 16 * (C.safe : ℝ) ≤ pairs C.n := by exact_mod_cast h16
    nlinarith [hpairs C.n]
  | _ :: _ :: _, _, hP, _, _ => simp at hP; omega
  | _, _ :: _ :: _ :: _, _, hQ, _ => simp at hQ; omega

/-- **At every n ≡ 0 (mod 12), n ≥ 30: 6·μ\*(n) ≤ n²**, given `HypHuppert`, escapes included. -/
theorem mu_upper0 (HH : Part0Fr.HypHuppert) (n : ℕ) (hn : 30 ≤ n) (h12 : n % 12 = 0) :
    3 * (2 * (Part0Mu.muStar n : ℝ)) ≤ (n : ℝ) ^ 2 := by
  set S : Set ℕ := {s | ∃ C, GAdm C ∧ C.n = n ∧ C.safe = s}
  have hne : S.Nonempty := by
    obtain ⟨Cf, hCf, hCn, -⟩ := Part0Mu.Bsafe_ge n (by omega)
    exact ⟨_, Cf, hCf, hCn, rfl⟩
  have hbdd : BddAbove S := ⟨pairs n, by
    rintro s ⟨C, -, hCn, rfl⟩
    have : C.parts ≠ [] := by
      intro h; simp [Config.n, Config.sizes, h] at hCn; omega
    rw [← hCn]; exact safe_le_pairs_n C this⟩
  set B := sSup S
  obtain ⟨C, hC, hCn, hCs⟩ := Nat.sSup_mem hne hbdd
  have hopt : ∀ C', GAdm C' → C'.n = C.n → C'.safe ≤ C.safe := fun C' h1 h2 => by
    rw [hCs]; exact le_csSup hbdd ⟨C', h1, h2.trans hCn, rfl⟩
  have hB : IsBsafe n B := ⟨⟨C, hC, hCn, hCs⟩, fun C' h1 h2 => le_csSup hbdd ⟨C', h1, h2, rfl⟩⟩
  have hmu : Part0Mu.muStar n ≤ B := Part0Mu.muStar_le HH (by omega) hB
  have hmur : (Part0Mu.muStar n : ℝ) ≤ B := by exact_mod_cast hmu
  have hn2 : (0 : ℝ) ≤ (n : ℝ) ^ 2 := by positivity
  suffices h : 3 * (2 * (B : ℝ)) ≤ (n : ℝ) ^ 2 by linarith
  by_cases hhi : pairs n < 25 * B
  · have hhi' : pairs C.n < 25 * C.safe := by rw [hCn, hCs]; exact hhi
    obtain ⟨C0, hC0, hn0, hs0, hfo0⟩ : ∃ C0, GAdm C0 ∧ C0.n = C.n ∧ C0.safe = C.safe ∧ C0.FoFree := by
      by_cases hfo : C.FoFree
      · exact ⟨C, hC, rfl, rfl, hfo⟩
      · simp only [Config.FoFree, not_forall, not_not] at hfo
        obtain ⟨F, r, t, hx⟩ := hfo
        obtain ⟨C', h1, h2, -, -, h5, h6⟩ := d2_case C hC hopt hhi' hx
        exact ⟨C', h1, h2, h5, h6⟩
    obtain ⟨C1, hC1, hfo1, hn1, hs1, hpc1, hfr1, -, -⟩ :=
      Prop1Final.prop1 C0 hC0 hfo0 (by rw [hn0, hs0]; exact hhi'.le)
    have hn1' : C1.n = n := by rw [hn1, hn0, hCn]
    have := cfg_bound0 C1 hC1 hfo1 hpc1 hfr1 (by omega) (by rw [hn1']; exact h12)
    rw [hn1'] at this
    have : (B : ℝ) ≤ C1.safe := by
      have : B ≤ C1.safe := by
        have h := hs1; rw [hs0, hCs] at h; exact h
      exact_mod_cast this
    linarith
  · push Not at hhi
    have h25 : 25 * (B : ℝ) ≤ pairs n := by exact_mod_cast hhi
    nlinarith [pairs_real n]

end EssUpperA

namespace LimsupForms
open Filter EssLimits ArkCore

/-- **lim sup δ ≤ 1/3 on class 0**, given `HypHuppert`. -/
theorem limsup_le_cls0_third (HH : Part0Fr.HypHuppert) : LimsupLe (cls 0) delta (1 / 3) := by
  intro c' hc'
  have hk : 0 < 3 * c' - 1 := by linarith
  obtain ⟨N, hN⟩ := exists_nat_gt (3 * c' / (3 * c' - 1))
  filter_upwards [eventually_ge_atTop (max N 30)] with n hn hS
  have h30 : 30 ≤ n := le_trans (le_max_right _ _) hn
  have hNn : (N : ℝ) ≤ n := by exact_mod_cast le_trans (le_max_left _ _) hn
  have hm := cls_mod hS
  have h12 : n % 12 = 0 := by simpa using hm
  have hmu := EssUpperA.mu_upper0 HH n h30 h12
  have hnr : (30 : ℝ) ≤ n := by exact_mod_cast h30
  have hp := pairs_real n
  have hpos : (0 : ℝ) < pairs n := by nlinarith
  unfold delta
  rw [div_le_iff₀ hpos]
  -- μ\* ≤ n²/6 and c'·n(n − 1)/2 ≥ n²/6 once n ≥ 3c'/(3c' − 1)
  have h1 : 3 * c' / (3 * c' - 1) < n := lt_of_lt_of_le hN hNn
  rw [div_lt_iff₀ hk] at h1
  nlinarith

/-- **lim sup δ = 1/F_i on all twelve classes**, given `HypHuppert`: 1 at
i ∈ {1, 3, 4, 5, 7, 8, 9, 11}, 1/2 at i ∈ {2, 6, 10}, 1/3 at i = 0. -/
theorem limsup_eq_all (HH : Part0Fr.HypHuppert) (i : Fin 12) :
    LimsupGe (cls i) delta (1 / (Fcls i : ℝ)) ∧ LimsupLe (cls i) delta (1 / (Fcls i : ℝ)) := by
  by_cases hi : i = 0
  · subst hi
    have h3 : (Fcls 0 : ℝ) = 3 := by simp [Fcls]
    rw [h3]
    exact ⟨by simpa [Fcls] using limsup_ge 0, limsup_le_cls0_third HH⟩
  · exact limsup_eq HH i hi

end LimsupForms
