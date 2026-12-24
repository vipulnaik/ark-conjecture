import LimitForms
import ExactFamilies
import VertexTransitive

/-!
# The lim sup column of `orbital-evasiveness-notes.md` §12.2 in Lean

`LimsupGe S f c` (lim sup ≥ c: values above every c' < c occur infinitely often on S) and
`LimsupLe S f c` (lim sup ≤ c: eventually below every c' > c on S).

* **Lower bounds, all twelve classes, unconditional.** `delta_ge_family`: if n = F·Q with Q a
  prime power, then δ(n) ≥ 1/F − 2/(n − 1), from `VT.muStar_ge_qmax`.  The families:
  primes ≡ 1, 5, 7, 11 (mod 12) (Dirichlet, Mathlib's `Nat.forall_exists_prime_gt_and_eq_mod`);
  3^(2k+1), 3^(2k+2), 2^(2k+2), 2^(2k+3) (classes 3, 9, 4, 8); 2p with p ≡ 7 or 5 (mod 12)
  (classes 2, 10); 2·3^(k+1) (class 6); 3·2^(k+2) (class 0).  So `limsup_ge`: lim sup δ ≥ 1/F_i.
* **Upper bounds.** `delta_le_one` (every n); `delta_le_half` (non-prime-power even n, given
  `HypHuppert`, from `ExactFamilies.safe_le_block` with p₁ = 2), which covers classes 2, 6, 10.
  So `limsup_eq`: **lim sup δ = 1/F_i on the eleven classes other than 0**, and on class 0,
  `limsup_cls0`: 1/3 ≤ lim sup ≤ 1/2.  The sharp class-0 upper bound 1/3, and with it equality on
  all twelve classes (`limsup_eq_all`), is in `ClassZero`.
-/

namespace LimsupForms
open Filter EssLimits ArkCore

/-- lim sup of f on S is ≥ c. -/
def LimsupGe (S : Set ℕ) (f : ℕ → ℝ) (c : ℝ) : Prop :=
  ∀ c' < c, ∀ N : ℕ, ∃ n, N ≤ n ∧ n ∈ S ∧ c' ≤ f n

/-- lim sup of f on S is ≤ c. -/
def LimsupLe (S : Set ℕ) (f : ℕ → ℝ) (c : ℝ) : Prop :=
  ∀ c' > c, ∀ᶠ n in atTop, n ∈ S → f n ≤ c'

/-! ## The fused-class lower bound -/

theorem pairs_real (n : ℕ) : 2 * (pairs n : ℝ) = n * ((n : ℝ) - 1) := by
  rcases Nat.eq_zero_or_pos n with rfl | hn
  · simp [pairs]
  · have h := two_pairs n
    have : ((n - 1 : ℕ) : ℝ) = (n : ℝ) - 1 := by rw [Nat.cast_sub hn]; norm_num
    rw [← this]; exact_mod_cast h

/-- **The fused-class bound**: if n = F·Q with Q a prime power and n ≥ 2, then
δ(n) ≥ 1/F − 2/(n − 1). -/
theorem delta_ge_family {F Q n : ℕ} (hF : 1 ≤ F) (hQ : IsPrimePow Q) (hn : n = F * Q)
    (hn2 : 2 ≤ n) : 1 / (F : ℝ) - 2 / ((n : ℝ) - 1) ≤ delta n := by
  have hQle : Q ≤ VT.qmax n :=
    Nat.le_findGreatest (by rw [hn]; exact Nat.le_mul_of_pos_left Q (by omega))
      ⟨hQ, ⟨F, by rw [hn, mul_comm]⟩⟩
  have hmu := VT.muStar_ge_qmax hn2
  have hQ1 : 1 ≤ Q := hQ.one_lt.le
  -- 2μ* ≥ n(Q − 1) − 1
  have h2 : (n : ℝ) * ((Q : ℝ) - 1) - 1 ≤ 2 * Part0Mu.muStar n := by
    have h3 : n * (Q - 1) ≤ 2 * Part0Mu.muStar n + 1 := by
      have := Nat.div_add_mod (n * (VT.qmax n - 1)) 2
      have hm2 := Nat.mod_lt (n * (VT.qmax n - 1)) (show 0 < 2 by norm_num)
      have : n * (Q - 1) ≤ n * (VT.qmax n - 1) := Nat.mul_le_mul_left _ (by omega)
      omega
    have h4 : ((n * (Q - 1) : ℕ) : ℝ) ≤ 2 * Part0Mu.muStar n + 1 := by exact_mod_cast h3
    have h5 : ((n * (Q - 1) : ℕ) : ℝ) = n * ((Q : ℝ) - 1) := by
      rw [Nat.cast_mul, Nat.cast_sub hQ1]; norm_num
    linarith
  have hnr : (2 : ℝ) ≤ n := by exact_mod_cast hn2
  have hp := pairs_real n
  have hpos : (0 : ℝ) < pairs n := by nlinarith
  unfold delta
  rw [le_div_iff₀ hpos]
  have hFr : (1 : ℝ) ≤ F := by exact_mod_cast hF
  have hnQ : (n : ℝ) = F * Q := by exact_mod_cast hn
  have hd : (0 : ℝ) < (n : ℝ) - 1 := by linarith
  -- (1/F − 2/(n−1))·n(n−1)/2 ≤ (n(Q−1) − 1)/2
  have key : (1 / (F : ℝ) - 2 / ((n : ℝ) - 1)) * (n * ((n : ℝ) - 1)) ≤ n * ((Q : ℝ) - 1) - 1 := by
    have e1 : 1 / (F : ℝ) * (n * ((n : ℝ) - 1)) = Q * ((n : ℝ) - 1) := by
      rw [hnQ]; field_simp
    have e2 : 2 / ((n : ℝ) - 1) * (n * ((n : ℝ) - 1)) = 2 * n := by field_simp
    rw [sub_mul, e1, e2]
    have : (Q : ℝ) ≤ n := by rw [hnQ]; nlinarith
    nlinarith
  nlinarith

/-- From a family supplying arbitrarily large n = F·Q in S with Q a prime power,
**lim sup δ ≥ 1/F on S**. -/
theorem limsupGe_of_family {S : Set ℕ} {F : ℕ} (hF : 1 ≤ F)
    (hfam : ∀ N : ℕ, ∃ Q, IsPrimePow Q ∧ N ≤ F * Q ∧ F * Q ∈ S) :
    LimsupGe S delta (1 / F) := by
  intro c' hc' N
  have hη : 0 < 1 / (F : ℝ) - c' := by linarith
  obtain ⟨M, hM⟩ := exists_nat_gt (2 / (1 / (F : ℝ) - c') + 1)
  obtain ⟨Q, hQ, hNQ, hS⟩ := hfam (max N (max M 2))
  refine ⟨F * Q, le_trans (le_max_left _ _) hNQ, hS, ?_⟩
  have h2 : 2 ≤ F * Q := le_trans (le_trans (le_max_right _ _) (le_max_right _ _)) hNQ
  have hge := delta_ge_family hF hQ rfl h2
  have hMQ : M ≤ F * Q := le_trans (le_trans (le_max_left _ _) (le_max_right _ _)) hNQ
  have hMn : (M : ℝ) ≤ (F * Q : ℕ) := by exact_mod_cast hMQ
  have hd : 0 < ((F * Q : ℕ) : ℝ) - 1 := by
    have : (2 : ℝ) ≤ (F * Q : ℕ) := by exact_mod_cast h2
    linarith
  have : 2 / (((F * Q : ℕ) : ℝ) - 1) ≤ 1 / (F : ℝ) - c' := by
    rw [div_le_iff₀ hd]
    have := (div_lt_iff₀ hη).mp (by linarith : 2 / (1 / (F : ℝ) - c') < (M : ℝ) - 1)
    nlinarith
  linarith

/-! ## The families -/

theorem dirichlet12 (a : ℕ) (ha : Nat.Coprime a 12) (N : ℕ) :
    ∃ p, N ≤ p ∧ p.Prime ∧ p % 12 = a % 12 := by
  have hu : IsUnit (a : ZMod 12) := (ZMod.unitOfCoprime a ha).isUnit
  obtain ⟨p, hpN, hp, heq⟩ := Nat.forall_exists_prime_gt_and_eq_mod hu N
  refine ⟨p, hpN.le, hp, ?_⟩
  exact (ZMod.natCast_eq_natCast_iff' p a 12).mp heq

theorem pow3_odd (k : ℕ) : 3 ^ (2 * k + 1) % 12 = 3 := by
  induction k with
  | zero => norm_num
  | succ k ih => rw [show 2 * (k + 1) + 1 = 2 * k + 1 + 2 by ring, pow_add, Nat.mul_mod, ih]; norm_num

theorem pow3_even (k : ℕ) : 3 ^ (2 * k + 2) % 12 = 9 := by
  rw [show 2 * k + 2 = 2 * k + 1 + 1 by ring, pow_succ, Nat.mul_mod, pow3_odd]

theorem pow2_even (k : ℕ) : 2 ^ (2 * k + 2) % 12 = 4 := by
  induction k with
  | zero => norm_num
  | succ k ih => rw [show 2 * (k + 1) + 2 = 2 * k + 2 + 2 by ring, pow_add, Nat.mul_mod, ih]; norm_num

theorem pow2_odd (k : ℕ) : 2 ^ (2 * k + 3) % 12 = 8 := by
  rw [show 2 * k + 3 = 2 * k + 2 + 1 by ring, pow_succ, Nat.mul_mod, pow2_even]

theorem ppow {p k : ℕ} (hp : p.Prime) (hk : k ≠ 0) : IsPrimePow (p ^ k) :=
  (Nat.Prime.isPrimePow hp).pow hk

theorem mem_cls {n : ℕ} {i : Fin 12} (h6 : 6 ≤ n) (h : n % 12 = i.val) : n ∈ cls i :=
  ⟨h6, Fin.ext (by simp [SigmaHalf.cls, h])⟩

theorem le_pow_of {b e N : ℕ} (hb : 2 ≤ b) (he : N ≤ e) : N ≤ b ^ e :=
  le_trans (Nat.lt_pow_self (by omega)).le (Nat.pow_le_pow_right (by omega) he)

/-- The cofactor F_i of each class: the least n/Q(n) taken infinitely often. -/
def Fcls (i : Fin 12) : ℕ :=
  if i.val = 0 then 3 else if i.val = 2 ∨ i.val = 6 ∨ i.val = 10 then 2 else 1

abbrev Fam (F : ℕ) (i : Fin 12) : Prop := ∀ N : ℕ, ∃ Q, IsPrimePow Q ∧ N ≤ F * Q ∧ F * Q ∈ cls i

theorem fam_prime (a : ℕ) (hc : Nat.Coprime a 12) (i : Fin 12) (hai : a % 12 = i.val) : Fam 1 i := by
  intro N
  obtain ⟨p, hpN, hp, hpm⟩ := dirichlet12 a hc (N + 6)
  exact ⟨p, hp.isPrimePow, by omega, mem_cls (by omega) (by rw [one_mul, hpm, hai])⟩

theorem fam_twop (a : ℕ) (hc : Nat.Coprime a 12) (i : Fin 12) (h2a : (2 * a) % 12 = i.val) :
    Fam 2 i := by
  intro N
  obtain ⟨p, hpN, hp, hpm⟩ := dirichlet12 a hc (N + 6)
  refine ⟨p, hp.isPrimePow, by omega, mem_cls (by omega) ?_⟩
  rw [Nat.mul_mod, hpm, ← Nat.mul_mod, h2a]

theorem fam3 : Fam 1 3 := by
  intro N
  refine ⟨3 ^ (2 * (N + 1) + 1), ppow Nat.prime_three (by omega), ?_, mem_cls ?_ ?_⟩
  · have := le_pow_of (b := 3) (by norm_num) (show N ≤ 2 * (N + 1) + 1 by omega); omega
  · have := Nat.pow_le_pow_right (show 0 < 3 by norm_num) (show 2 ≤ 2 * (N + 1) + 1 by omega)
    simp only [one_mul]; omega
  · simp only [one_mul]; rw [pow3_odd]; rfl

theorem fam9 : Fam 1 9 := by
  intro N
  refine ⟨3 ^ (2 * N + 2), ppow Nat.prime_three (by omega), ?_, mem_cls ?_ ?_⟩
  · have := le_pow_of (b := 3) (by norm_num) (show N ≤ 2 * N + 2 by omega); omega
  · have := Nat.pow_le_pow_right (show 0 < 3 by norm_num) (show 2 ≤ 2 * N + 2 by omega)
    simp only [one_mul]; omega
  · simp only [one_mul]; rw [pow3_even]; rfl

theorem fam4 : Fam 1 4 := by
  intro N
  refine ⟨2 ^ (2 * (N + 1) + 2), ppow Nat.prime_two (by omega), ?_, mem_cls ?_ ?_⟩
  · have := le_pow_of (b := 2) (le_refl 2) (show N ≤ 2 * (N + 1) + 2 by omega); omega
  · have := Nat.pow_le_pow_right (show 0 < 2 by norm_num) (show 3 ≤ 2 * (N + 1) + 2 by omega)
    simp only [one_mul]; omega
  · simp only [one_mul]; rw [pow2_even]; rfl

theorem fam8 : Fam 1 8 := by
  intro N
  refine ⟨2 ^ (2 * N + 3), ppow Nat.prime_two (by omega), ?_, mem_cls ?_ ?_⟩
  · have := le_pow_of (b := 2) (le_refl 2) (show N ≤ 2 * N + 3 by omega); omega
  · have := Nat.pow_le_pow_right (show 0 < 2 by norm_num) (show 3 ≤ 2 * N + 3 by omega)
    simp only [one_mul]; omega
  · simp only [one_mul]; rw [pow2_odd]; rfl

theorem fam6 : Fam 2 6 := by
  intro N
  refine ⟨3 ^ (N + 1), ppow Nat.prime_three (by omega), ?_, mem_cls ?_ ?_⟩
  · have := le_pow_of (b := 3) (by norm_num) (show N ≤ N + 1 by omega); omega
  · have := Nat.pow_le_pow_right (show 0 < 3 by norm_num) (show 1 ≤ N + 1 by omega)
    omega
  · have h2 : 3 ^ (N + 1) % 2 = 1 := by rw [Nat.pow_mod]; norm_num
    have h3 : 3 ^ (N + 1) % 3 = 0 := Nat.mod_eq_zero_of_dvd (dvd_pow_self 3 (by omega))
    show (2 * 3 ^ (N + 1)) % 12 = 6
    omega

theorem fam0 : Fam 3 0 := by
  intro N
  refine ⟨2 ^ (N + 2), ppow Nat.prime_two (by omega), ?_, mem_cls ?_ ?_⟩
  · have := le_pow_of (b := 2) (le_refl 2) (show N ≤ N + 2 by omega); omega
  · have := Nat.pow_le_pow_right (show 0 < 2 by norm_num) (show 2 ≤ N + 2 by omega)
    omega
  · have h4 : 2 ^ (N + 2) % 4 = 0 := by
      rw [pow_add]; simp [Nat.mul_mod_left]
    show (3 * 2 ^ (N + 2)) % 12 = 0
    omega

theorem hF1 (j : Fin 12) : 1 ≤ Fcls j := by unfold Fcls; split_ifs <;> norm_num

theorem fam (i : Fin 12) : Fam (Fcls i) i := by
  fin_cases i <;> simp only [Fcls] <;> norm_num
  · exact fam0
  · exact fam_prime 1 (by norm_num) _ (by norm_num)
  · exact fam_twop 7 (by norm_num) _ (by norm_num)
  · exact fam3
  · exact fam4
  · exact fam_prime 5 (by norm_num) _ (by norm_num)
  · exact fam6
  · exact fam_prime 7 (by norm_num) _ (by norm_num)
  · exact fam8
  · exact fam9
  · exact fam_twop 5 (by norm_num) _ (by norm_num)
  · exact fam_prime 11 (by norm_num) _ (by norm_num)

/-- **lim sup δ ≥ 1/F_i on every class, unconditionally.** -/
theorem limsup_ge (i : Fin 12) : LimsupGe (cls i) delta (1 / (Fcls i : ℝ)) :=
  limsupGe_of_family (hF1 i) (fam i)


/-! ## Upper bounds -/

open E6 in
/-- μ\*(n) ≤ K whenever every admissible configuration on n points scores at most K, given
`HypHuppert` (the SAFE optimum exists, and `Part0Mu.muStar_le` bounds μ\* by it). -/
theorem muStar_le_of_safe (HH : Part0Fr.HypHuppert) {n K : ℕ} (hn : 2 ≤ n)
    (h : ∀ C, GAdm C → C.n = n → C.safe ≤ K) : Part0Mu.muStar n ≤ K := by
  classical
  set S : Set ℕ := {s | ∃ C, GAdm C ∧ C.n = n ∧ C.safe = s}
  have hne : S.Nonempty := by
    obtain ⟨Cf, hCf, hCn, -⟩ := Part0Mu.Bsafe_ge n hn
    exact ⟨_, Cf, hCf, hCn, rfl⟩
  have hbdd : BddAbove S := ⟨K, by rintro s ⟨C, hC, hCn, rfl⟩; exact h C hC hCn⟩
  obtain ⟨C, hC, hCn, hCs⟩ := Nat.sSup_mem hne hbdd
  have hB : IsBsafe n (sSup S) :=
    ⟨⟨C, hC, hCn, hCs⟩, fun C' h1 h2 => le_csSup hbdd ⟨C', h1, h2, rfl⟩⟩
  exact (Part0Mu.muStar_le HH hn hB).trans
    (csSup_le hne (by rintro s ⟨C, hC, hCn, rfl⟩; exact h C hC hCn))

/-- μ\*(n) ≤ C(n,2). -/
theorem muStar_le_pairs (n : ℕ) : Part0Mu.muStar n ≤ pairs n := by
  apply csSup_le'
  rintro m ⟨Γ, -, rfl⟩
  have := Part0Mu.minOrb_le_pairs Γ
  simpa [Fintype.card_fin] using this

/-- **δ ≤ 1.** -/
theorem delta_le_one (n : ℕ) : delta n ≤ 1 := by
  unfold delta
  rcases Nat.eq_zero_or_pos (pairs n) with h0 | h0
  · simp [h0]
  · rw [div_le_one (by exact_mod_cast h0)]; exact_mod_cast muStar_le_pairs n

/-- An even n ≥ 6 with n ≡ 2 (mod 4) or 3 ∣ n is not a prime power. -/
theorem not_pp {n : ℕ} (h6 : 6 ≤ n) (he : n % 2 = 0) (h : n % 4 = 2 ∨ n % 3 = 0) :
    ∀ p b, p.Prime → p ^ b ≠ n := by
  intro p b hp hpb
  have h2 : 2 ∣ p ^ b := hpb ▸ Nat.dvd_of_mod_eq_zero he
  have hp2 : p = 2 :=
    ((Nat.prime_dvd_prime_iff_eq Nat.prime_two hp).1 (Nat.prime_two.dvd_of_dvd_pow h2)).symm
  subst hp2
  rcases h with h4 | h3
  · have hb : 2 ≤ b := by
      by_contra hb; push Not at hb
      interval_cases b <;> omega
    have : 4 ∣ 2 ^ b := by
      calc 4 = 2 ^ 2 := by norm_num
        _ ∣ 2 ^ b := pow_dvd_pow 2 hb
    omega
  · have h3' : 3 ∣ 2 ^ b := hpb ▸ Nat.dvd_of_mod_eq_zero h3
    have := (Nat.Prime.dvd_of_dvd_pow Nat.prime_three h3')
    omega

/-- **δ ≤ 1/2 at even n ≥ 6 with n ≡ 2 (mod 4) or 3 ∣ n**, given `HypHuppert`: the 1/2 ceiling
for non-prime-powers, via `ExactFamilies.safe_le_block` with p₁ = 2. -/
theorem delta_le_half (HH : Part0Fr.HypHuppert) {n : ℕ} (h6 : 6 ≤ n) (he : n % 2 = 0)
    (h : n % 4 = 2 ∨ n % 3 = 0) : delta n ≤ 1 / 2 := by
  set m := n / 2
  have hnm : n = 2 * m := by omega
  have hmu : Part0Mu.muStar n ≤ 2 * pairs m := by
    apply muStar_le_of_safe HH (by omega)
    intro C hC hCn
    have := ExactFamilies.safe_le_block C hC hCn (not_pp h6 he h)
      (fun F hF _ => hF) hnm
    rw [show n / 2 = m from rfl] at this
    exact this.trans (max_le le_rfl (by omega))
  have hm3 : (3 : ℝ) ≤ m := by exact_mod_cast (show 3 ≤ m by omega)
  have hpm := pairs_real m
  have hpn := pairs_real n
  have hnr : (n : ℝ) = 2 * m := by exact_mod_cast hnm
  have hmur : (Part0Mu.muStar n : ℝ) ≤ 2 * pairs m := by exact_mod_cast hmu
  have hpos : (0 : ℝ) < pairs n := by nlinarith
  unfold delta
  rw [div_le_iff₀ hpos]
  nlinarith

/-! ## lim sup per class -/

theorem limsupLe_of_all {S : Set ℕ} {f : ℕ → ℝ} {c : ℝ} (h : ∀ n ∈ S, f n ≤ c) :
    LimsupLe S f c := fun c' hc' => Eventually.of_forall fun n hn => (h n hn).trans hc'.le

theorem cls_mod {n : ℕ} {i : Fin 12} (h : n ∈ cls i) : n % 12 = i.val := by
  have := congrArg Fin.val h.2; simpa [SigmaHalf.cls] using this

/-- **lim sup δ ≤ 1/F_i on every class except 0**, given `HypHuppert`; on class 0, ≤ 1/2. -/
theorem limsup_le (HH : Part0Fr.HypHuppert) (i : Fin 12) (hi : i ≠ 0) :
    LimsupLe (cls i) delta (1 / (Fcls i : ℝ)) := by
  apply limsupLe_of_all
  intro n hn
  have hm := cls_mod hn
  have h6 := hn.1
  unfold Fcls
  split_ifs with h0 h2
  · exact absurd (Fin.ext h0) hi
  · have he : n % 2 = 0 := by omega
    have h4 : n % 4 = 2 := by omega
    have := delta_le_half HH h6 he (Or.inl h4)
    simpa using this
  · simpa using delta_le_one n

theorem limsup_le_cls0 (HH : Part0Fr.HypHuppert) : LimsupLe (cls 0) delta (1 / 2) := by
  apply limsupLe_of_all
  intro n hn
  have hm := cls_mod hn
  exact delta_le_half HH hn.1 (by simp at hm; omega) (Or.inr (by simp at hm; omega))

/-- **lim sup δ = 1/F_i on the eleven classes other than 0**, given `HypHuppert`: 1 at
i ∈ {1, 3, 4, 5, 7, 8, 9, 11}, 1/2 at i ∈ {2, 6, 10}. -/
theorem limsup_eq (HH : Part0Fr.HypHuppert) (i : Fin 12) (hi : i ≠ 0) :
    LimsupGe (cls i) delta (1 / (Fcls i : ℝ)) ∧ LimsupLe (cls i) delta (1 / (Fcls i : ℝ)) :=
  ⟨limsup_ge i, limsup_le HH i hi⟩

/-- **On class 0, 1/3 ≤ lim sup δ ≤ 1/2**, given `HypHuppert`.  §12.2's value is 1/3; the upper
bound 1/3 is not yet formalised. -/
theorem limsup_cls0 (HH : Part0Fr.HypHuppert) :
    LimsupGe (cls 0) delta (1 / 3) ∧ LimsupLe (cls 0) delta (1 / 2) := by
  have := limsup_ge 0
  simp only [Fcls] at this
  exact ⟨by simpa using this, limsup_le_cls0 HH⟩

end LimsupForms
