/-
# `ChiralFrob.lean` — chiral lim sup = 1 on classes 1 and 9 (`chiral-graph-properties.md` §4,
Theorem 2′, and §7)

K = 𝔽_q with q = s², s = p^k ≡ 3 (mod 4).  σ(x) = x^s is an involution of K.

* `fix_card` — **σ fixes exactly s elements**: they are the roots of X^s − X, which divides
  X^q − X (= (X^s − X)^s + (X^s − X) in characteristic p), and X^q − X splits with distinct roots.
* `sign_sigma` — so σ is (q − s)/2 = s(s − 1)/2 transpositions, an odd number: **σ is odd**.
  This replaces the Frobenius–Zolotarev step of Theorem 2′ at the involution σ.
* `G` — Γ = {x ↦ a·x^(s^e) + v : e ∈ {0, 1}, a a square ⇔ e = 0}: translations ⋊ ⟨ζ², ζ·σ⟩.
  Even (`sign_G`): translations have odd order; x ↦ w²·x is a square; x ↦ a·x^s with a a
  non-square is (an odd multiplier)·(odd σ).  **2-transitive** (`orbit_all`): a pair goes to a
  pair by an e = 0 map when the ratio is a square, by an e = 1 map otherwise.  **Oliver**
  (`chain`): translations ◁ the square-affine part (cyclic over them) ◁ Γ, with quotient of order 2.
* **`limsup_eq_one`**: lim sup δ_chi = 1 on classes 1 (q = p², p ≡ 7 mod 12) and 9 (q = 9^k, k odd),
  unconditionally.
-/
import ChiralFused

set_option linter.unusedSectionVars false

namespace ChiralFrob
open Equiv Finset Classical Part0Mu Polynomial

variable {K : Type} [Field K] [Fintype K] [DecidableEq K]

/-! ## The involution σ and its fixed points -/

section sigma
variable (p k : ℕ) [Fact p.Prime] [CharP K p] (hK : Fintype.card K = p ^ k * p ^ k)
  (h3 : p ^ k % 4 = 3)

include hK in
theorem pow_q (x : K) : x ^ (p ^ k * p ^ k) = x := by rw [← hK]; exact FiniteField.pow_card x

theorem frob_add (x y : K) : (x + y) ^ (p ^ k) = x ^ (p ^ k) + y ^ (p ^ k) := by
  rw [add_pow_char_pow]

theorem frob_sub (x y : K) : (x - y) ^ (p ^ k) = x ^ (p ^ k) - y ^ (p ^ k) := by
  rw [sub_pow_char_pow]

include hK in
theorem pow_mod2 (x : K) (n : ℕ) : x ^ ((p ^ k) ^ n) = x ^ ((p ^ k) ^ (n % 2)) := by
  have h : ∀ m : ℕ, ∀ y : K, y ^ (((p ^ k) ^ 2) ^ m) = y := by
    intro m; induction m with
    | zero => intro y; simp
    | succ m ih => intro y; rw [pow_succ, pow_mul, ih, sq, pow_q p k hK]
  conv_lhs => rw [← Nat.div_add_mod n 2, pow_add, pow_mul, pow_mul, h]

theorem frob_inj : Function.Injective (fun x : K => x ^ (p ^ k)) := by
  intro x y h
  have : (x - y) ^ (p ^ k) = 0 := by rw [frob_sub]; exact sub_eq_zero.mpr h
  exact sub_eq_zero.mp (pow_eq_zero_iff (pow_ne_zero _ (Fact.out : p.Prime).ne_zero) |>.mp this)

/-- σ(x) = x^s. -/
noncomputable def sigma : Perm K :=
  Equiv.ofBijective (fun x : K => x ^ (p ^ k)) (Finite.injective_iff_bijective.mp (frob_inj p k))

include hK in
/-- **σ fixes exactly s = p^k elements.** -/
theorem fix_card (hk : 1 ≤ k) :
    ((univ : Finset K).filter (fun x => x ^ (p ^ k) = x)).card = p ^ k := by
  set s := p ^ k
  have hs1 : 1 < s := Nat.one_lt_pow (by omega) (Fact.out : p.Prime).one_lt
  set P : K[X] := X ^ s - X
  set Q : K[X] := X ^ (Fintype.card K) - X
  have hP0 : P ≠ 0 := X_pow_sub_X_ne_zero hs1
  have hQ0 : Q ≠ 0 := X_pow_sub_X_ne_zero Fintype.one_lt_card
  have hPdeg : P.natDegree = s := natDegree_X_pow_sub_X hs1
  have hQdeg : Q.natDegree = Fintype.card K := natDegree_X_pow_sub_X Fintype.one_lt_card
  have hdvd : P ∣ Q := by
    have : Q = P ^ s + P := by
      simp only [Q, P, hK]
      rw [sub_pow_char_pow, ← pow_mul]
      ring
    rw [this]
    exact dvd_add (dvd_pow_self P (by omega)) dvd_rfl
  have hQroots : Q.roots = univ.val := FiniteField.roots_X_pow_card_sub_X K
  have hQsplit : Splits Q := by
    rw [splits_iff_card_roots, hQroots, hQdeg]; rfl
  have hPsplit : Splits P := hQsplit.of_dvd hQ0 hdvd
  have hPcard : P.roots.card = s := by rw [← hPdeg]; exact (splits_iff_card_roots.mp hPsplit)
  have hle : P.roots ≤ Q.roots := roots.le_of_dvd hQ0 hdvd
  have hnodup : P.roots.Nodup := Multiset.nodup_of_le hle (by rw [hQroots]; exact univ.nodup)
  have hset : (univ : Finset K).filter (fun x => x ^ s = x) = P.roots.toFinset := by
    ext x
    simp only [mem_filter, mem_univ, true_and, Multiset.mem_toFinset, mem_roots hP0, IsRoot.def,
      P, eval_sub, eval_pow, eval_X, sub_eq_zero]
  rw [hset, Multiset.toFinset_card_of_nodup hnodup, hPcard]

include hK h3 in
/-- **σ is odd** when s ≡ 3 (mod 4). -/
theorem sign_sigma (hk : 1 ≤ k) : Perm.sign (sigma (K := K) p k) = -1 := by
  set s := p ^ k
  have hs1 : 1 < s := Nat.one_lt_pow (by omega) (Fact.out : p.Prime).one_lt
  have hσ2 : sigma (K := K) p k ^ 2 = 1 := by
    ext x
    simp only [sigma, Perm.coe_pow, Function.iterate_succ, Function.iterate_zero,
      Function.comp_apply, id, Equiv.ofBijective_apply, Perm.one_apply]
    rw [← pow_mul, pow_q p k hK]
  have hσ1 : sigma (K := K) p k ≠ 1 := by
    intro h
    have hall : ∀ x : K, x ^ s = x := fun x => by
      have := congrArg (fun g : Perm K => g x) h; simpa [sigma] using this
    have := fix_card p k hK hk
    rw [filter_true_of_mem (fun x _ => hall x), card_univ, hK] at this
    have : s * s ≤ s := le_of_eq this
    nlinarith
  have hord : orderOf (sigma (K := K) p k) = 2 :=
    orderOf_eq_prime hσ2 hσ1
  obtain ⟨m, hm⟩ := Perm.cycleType_prime_order (σ := sigma (K := K) p k) (by rw [hord]; exact Nat.prime_two)
  rw [hord] at hm
  have hfix := Perm.card_fixedPoints (sigma (K := K) p k)
  rw [hm, Multiset.sum_replicate, smul_eq_mul] at hfix
  have hfix' : Fintype.card (Function.fixedPoints (sigma (K := K) p k)) = s := by
    have hfc := fix_card p k hK hk
    rw [Fintype.card_subtype]
    convert hfc using 2
    ext x
    simp [Function.mem_fixedPoints, Function.IsFixedPt, sigma]
  rw [hfix', hK] at hfix
  rw [Perm.sign_of_cycleType, hm, Multiset.sum_replicate, Multiset.card_replicate, smul_eq_mul]
  -- (m + 1)·2 = s·s − s = s(s − 1), and s(s − 1)/2 is odd
  have hm2 : (m + 1) * 2 = s * s - s := by
    have : (m + 1) * 2 ≤ s * s := by
      have := Perm.sum_cycleType_le (sigma (K := K) p k)
      rw [hm, Multiset.sum_replicate, smul_eq_mul, Fintype.card_eq_nat_card, Nat.card_eq_fintype_card,
        hK] at this
      linarith
    omega
  have hodd : Odd (m + 1) := by
    have hs : s * s - s = s * (s - 1) := by rw [Nat.mul_sub_one]
    rw [hs] at hm2
    -- s ≡ 3 (mod 4): s − 1 ≡ 2 (mod 4), so s(s − 1)/2 is odd
    obtain ⟨t, ht⟩ : ∃ t, s = 4 * t + 3 := ⟨s / 4, by omega⟩
    have : m + 1 = (4 * t + 3) * (2 * t + 1) := by
      have : s * (s - 1) = (4 * t + 3) * (2 * t + 1) * 2 := by
        rw [ht]; rw [show 4 * t + 3 - 1 = 2 * (2 * t + 1) by omega]; ring
      omega
    rw [this]
    exact Nat.odd_mul.mpr ⟨⟨2 * t + 1, by ring⟩, ⟨t, by ring⟩⟩
  rw [show (m + 1) * 2 + (m + 1) = 3 * (m + 1) by ring, pow_mul]
  rw [show ((-1 : ℤˣ) ^ 3) = -1 by decide, hodd.neg_one_pow]

/-! ## Squares -/

theorem quad_dich {a : K} (ha : a ≠ 0) : quadraticChar K a = 1 ∨ quadraticChar K a = -1 :=
  quadraticChar_dichotomy ha

theorem sq_iff {a : K} (ha : a ≠ 0) : IsSquare a ↔ quadraticChar K a = 1 :=
  (quadraticChar_one_iff_isSquare ha).symm

theorem sq_mul {a b : K} (ha : a ≠ 0) (hb : b ≠ 0) :
    IsSquare (a * b) ↔ (IsSquare a ↔ IsSquare b) := by
  rw [sq_iff (mul_ne_zero ha hb), sq_iff ha, sq_iff hb, map_mul]
  rcases quad_dich ha with h | h <;> rcases quad_dich hb with h' | h' <;> rw [h, h'] <;> norm_num

theorem sq_pow_odd {a : K} (ha : a ≠ 0) {n : ℕ} (hn : Odd n) : IsSquare (a ^ n) ↔ IsSquare a := by
  rw [sq_iff (pow_ne_zero _ ha), sq_iff ha, map_pow]
  rcases quad_dich ha with h | h <;> rw [h]
  · simp
  · rw [hn.neg_one_pow]

/-! ## The group -/

/-- g is x ↦ a·x^(s^e) + v with e < 2 and a a square iff e = 0. -/
def IsG (g : Perm K) : Prop :=
  ∃ e, e < 2 ∧ ∃ a : Kˣ, (IsSquare (a : K) ↔ e = 0) ∧ ∃ v : K, ∀ x, g x = a * x ^ ((p ^ k) ^ e) + v

include h3 in
theorem s_odd : Odd (p ^ k) := ⟨p ^ k / 2, by omega⟩

include h3 in
theorem spow_odd (e : ℕ) : Odd ((p ^ k) ^ e) := (s_odd p k h3).pow

theorem frob_add_e (e : ℕ) (x y : K) : (x + y) ^ ((p ^ k) ^ e) = x ^ ((p ^ k) ^ e) + y ^ ((p ^ k) ^ e) := by
  rw [← pow_mul, add_pow_char_pow]

include hK in
theorem comp_formula {e f : ℕ} {a b : Kˣ} {v w : K} {g h : Perm K}
    (hg : ∀ x, g x = a * x ^ ((p ^ k) ^ e) + v) (hh : ∀ x, h x = b * x ^ ((p ^ k) ^ f) + w) (x : K) :
    (g * h) x = ((a * b ^ ((p ^ k) ^ e) : Kˣ) : K) * x ^ ((p ^ k) ^ ((e + f) % 2)) +
      (a * w ^ ((p ^ k) ^ e) + v) := by
  have hx : (x ^ ((p ^ k) ^ f)) ^ ((p ^ k) ^ e) = x ^ ((p ^ k) ^ ((e + f) % 2)) := by
    rw [← pow_mul, ← pow_add, add_comm f e, pow_mod2 p k hK]
  rw [Perm.mul_apply, hh, hg, frob_add_e, mul_pow, hx]
  push_cast; ring

include hK h3 in
theorem isG_mul {g h : Perm K} (hg : IsG p k g) (hh : IsG p k h) : IsG p k (g * h) := by
  obtain ⟨e, he, a, ha, v, hgx⟩ := hg
  obtain ⟨f, hf, b, hb, w, hhx⟩ := hh
  refine ⟨(e + f) % 2, Nat.mod_lt _ (by norm_num), a * b ^ ((p ^ k) ^ e), ?_, _, comp_formula p k hK hgx hhx⟩
  push_cast
  rw [sq_mul a.ne_zero (pow_ne_zero _ b.ne_zero), sq_pow_odd b.ne_zero (spow_odd p k h3 e), ha, hb]
  interval_cases e <;> interval_cases f <;> simp

include hK h3 in
theorem isG_inv {g : Perm K} (hg : IsG p k g) : IsG p k g⁻¹ := by
  obtain ⟨e, he, a, ha, v, hgx⟩ := hg
  interval_cases e
  · refine ⟨0, by norm_num, a⁻¹, ?_, -((a⁻¹ : Kˣ) : K) * v, fun y => ?_⟩
    · obtain ⟨r, hr⟩ := ha.mpr rfl
      have hr0 : r ≠ 0 := by rintro rfl; simp at hr
      exact ⟨fun _ => rfl, fun _ => ⟨r⁻¹, by rw [Units.val_inv_eq_inv_val, hr]; field_simp⟩⟩
    · rw [Perm.inv_eq_iff_eq, hgx]
      simp only [pow_zero, pow_one, Units.val_inv_eq_inv_val]
      field_simp; ring
  · refine ⟨1, by norm_num, a⁻¹ ^ (p ^ k), ?_, -(((a⁻¹ : Kˣ) : K) * v) ^ (p ^ k), fun y => ?_⟩
    · have hns : ¬ IsSquare (a : K) := fun h => by simpa using ha.mp h
      refine ⟨fun hi => absurd ?_ hns, fun h => absurd h one_ne_zero⟩
      push_cast at hi
      rw [sq_pow_odd (inv_ne_zero a.ne_zero) (s_odd p k h3)] at hi
      obtain ⟨r, hr⟩ := hi
      have hr0 : r ≠ 0 := by rintro rfl; simp at hr
      exact ⟨r⁻¹, by rw [← inv_inv (a : K), hr]; field_simp⟩
    · rw [Perm.inv_eq_iff_eq, hgx]
      simp only [pow_one]
      push_cast
      have e1 : ((a : K)⁻¹) ^ (p ^ k) * y ^ (p ^ k) + -((a : K)⁻¹ * v) ^ (p ^ k) =
          ((a : K)⁻¹ * (y - v)) ^ (p ^ k) := by
        rw [mul_sub, frob_sub, mul_pow, mul_pow]; ring
      rw [e1, ← pow_mul, pow_q p k hK]
      field_simp
      ring

include hK h3 in
/-- **Γ**. -/
def G : Subgroup (Perm K) where
  carrier := {g | IsG p k g}
  mul_mem' := isG_mul p k hK h3
  one_mem' := ⟨0, by norm_num, 1, by simp, 0, fun x => by simp⟩
  inv_mem' := isG_inv p k hK h3

/-! ## The chain -/

local notation "Γ" => G (K := K) p k hK h3

/-- The square-affine part: x ↦ a·x + v with a a square. -/
def N1 : Subgroup Γ where
  carrier := {g | ∃ a : Kˣ, IsSquare (a : K) ∧ ∃ v : K, ∀ x, (g : Perm K) x = a * x + v}
  mul_mem' := by
    rintro g h ⟨a, ha, v, hg⟩ ⟨b, hb, w, hh⟩
    refine ⟨a * b, ?_, a * w + v, fun x => ?_⟩
    · obtain ⟨r, hr⟩ := ha; obtain ⟨r', hr'⟩ := hb
      exact ⟨r * r', by push_cast; rw [hr, hr']; ring⟩
    · rw [Subgroup.coe_mul, Perm.mul_apply, hh, hg]; push_cast; ring
  one_mem' := ⟨1, ⟨1, by simp⟩, 0, fun x => by simp⟩
  inv_mem' := by
    rintro g ⟨a, ha, v, hg⟩
    refine ⟨a⁻¹, ?_, -((a⁻¹ : Kˣ) : K) * v, fun y => ?_⟩
    · obtain ⟨r, hr⟩ := ha
      have hr0 : r ≠ 0 := by rintro rfl; simp at hr
      exact ⟨r⁻¹, by rw [Units.val_inv_eq_inv_val, hr]; field_simp⟩
    · rw [Subgroup.coe_inv, Perm.inv_eq_iff_eq, hg]
      simp only [Units.val_inv_eq_inv_val]; field_simp; ring

/-- The translations. -/
def N2 : Subgroup Γ where
  carrier := {g | ∃ v : K, ∀ x, (g : Perm K) x = x + v}
  mul_mem' := by
    rintro g h ⟨v, hg⟩ ⟨w, hh⟩
    exact ⟨w + v, fun x => by rw [Subgroup.coe_mul, Perm.mul_apply, hh, hg]; ring⟩
  one_mem' := ⟨0, fun x => by simp⟩
  inv_mem' := by
    rintro g ⟨v, hg⟩
    exact ⟨-v, fun x => by rw [Subgroup.coe_inv, Perm.inv_eq_iff_eq, hg]; ring⟩

/-- Conjugating x ↦ u·x + w by an element of Γ gives x ↦ u^(s^e)·x + (…). -/
theorem conj_aff {h g : Perm K} (hh : IsG p k h) {u w : K} (hg : ∀ x, g x = u * x + w) :
    ∃ e, e < 2 ∧ ∃ V, ∀ y, (h * g * h⁻¹) y = u ^ ((p ^ k) ^ e) * y + V := by
  obtain ⟨e, he, a, -, b, hhx⟩ := hh
  refine ⟨e, he, a * w ^ ((p ^ k) ^ e) + b - u ^ ((p ^ k) ^ e) * b, fun y => ?_⟩
  set z := h⁻¹ y
  have hz : (a : K) * z ^ ((p ^ k) ^ e) + b = y := by rw [← hhx]; simp [z]
  have hz' : z ^ ((p ^ k) ^ e) = (a : K)⁻¹ * (y - b) := by rw [← hz]; field_simp; ring
  rw [Perm.mul_apply, Perm.mul_apply, hhx, hg, frob_add_e, mul_pow, hz']
  field_simp; ring

instance N1_normal : (N1 p k hK h3).Normal := by
  constructor
  rintro n ⟨u, hu, w, hn⟩ ⟨h, hh⟩
  obtain ⟨e, -, V, hV⟩ := conj_aff p k hh hn
  have hu0 : (u : K) ^ ((p ^ k) ^ e) ≠ 0 := pow_ne_zero _ u.ne_zero
  refine ⟨Units.mk0 _ hu0, ?_, V, fun y => hV y⟩
  obtain ⟨r, hr⟩ := hu
  exact ⟨r ^ ((p ^ k) ^ e), by simp [hr, mul_pow]⟩

instance N2_normal : (N2 p k hK h3).Normal := by
  constructor
  rintro n ⟨w, hn⟩ ⟨h, hh⟩
  obtain ⟨e, -, V, hV⟩ := conj_aff p k hh (u := 1) (fun x => by rw [hn]; ring)
  exact ⟨V, fun y => by rw [show ((⟨h, hh⟩ * n * (⟨h, hh⟩ : Γ)⁻¹ : Γ) : Perm K) = h * n * h⁻¹ from rfl,
    hV, one_pow, one_mul]⟩

theorem N2_le_N1 : N2 p k hK h3 ≤ N1 p k hK h3 := by
  rintro g ⟨v, hv⟩
  exact ⟨1, ⟨1, by simp⟩, v, fun x => by rw [hv]; simp⟩

theorem N2_pgroup : IsPGroup p (N2 p k hK h3) := by
  intro x
  refine ⟨1, ?_⟩
  obtain ⟨v, hv⟩ := x.2
  have hx : ∀ y, ((x : Γ) : Perm K) y = y + v := hv
  have hpow : ∀ n : ℕ, ∀ y, (((x : Γ) : Perm K) ^ n) y = y + n * v := by
    intro n; induction n with
    | zero => intro y; simp
    | succ n ih => intro y; rw [pow_succ, Perm.mul_apply, hx, ih]; push_cast; ring
  apply Subtype.ext; apply Subtype.ext; ext y
  show (((x : Γ) : Perm K) ^ (p ^ 1)) y = y
  rw [pow_one, hpow, CharP.cast_eq_zero, zero_mul, add_zero]

noncomputable def multV (g : N1 p k hK h3) : K := ((g : Γ) : Perm K) 1 - ((g : Γ) : Perm K) 0

theorem multV_spec (g : N1 p k hK h3) : ∃ v, ∀ x, ((g : Γ) : Perm K) x = multV p k hK h3 g * x + v := by
  obtain ⟨u, -, v, hg⟩ := g.2
  exact ⟨v, fun x => by simp only [multV, hg]; ring⟩

theorem multV_ne (g : N1 p k hK h3) : multV p k hK h3 g ≠ 0 := by
  intro h0
  obtain ⟨v, hv⟩ := multV_spec p k hK h3 g
  have : ((g : Γ) : Perm K) 1 = ((g : Γ) : Perm K) 0 := by rw [hv, hv, h0]; ring
  exact one_ne_zero (((g : Γ) : Perm K).injective this)

noncomputable def ψ : N1 p k hK h3 →* Kˣ where
  toFun g := Units.mk0 (multV p k hK h3 g) (multV_ne p k hK h3 g)
  map_one' := by ext; simp [multV]
  map_mul' a b := by
    ext
    obtain ⟨va, ha⟩ := multV_spec p k hK h3 a
    obtain ⟨vb, hb⟩ := multV_spec p k hK h3 b
    simp only [Units.val_mk0, Units.val_mul]
    show (((a : Γ) : Perm K) * b) 1 - (((a : Γ) : Perm K) * b) 0 = multV p k hK h3 a * multV p k hK h3 b
    rw [Perm.mul_apply, Perm.mul_apply, hb, hb, ha, ha]; ring

theorem ψ_ker : (ψ p k hK h3).ker = (N2 p k hK h3).subgroupOf (N1 p k hK h3) := by
  ext g
  rw [MonoidHom.mem_ker, Subgroup.mem_subgroupOf]
  constructor
  · intro h
    have h1 : multV p k hK h3 g = 1 := by
      have := congrArg Units.val h; simpa [ψ] using this
    obtain ⟨v, hv⟩ := multV_spec p k hK h3 g
    exact ⟨v, fun x => by rw [hv, h1, one_mul]⟩
  · rintro ⟨v, hv⟩
    ext
    simp only [ψ, MonoidHom.coe_mk, OneHom.coe_mk, Units.val_mk0, Units.val_one, multV]
    rw [hv 1, hv 0]; ring

theorem layer_cyclic : IsCyclic ((N1 p k hK h3) ⧸ (N2 p k hK h3).subgroupOf (N1 p k hK h3)) := by
  have e := (QuotientGroup.quotientMulEquivOfEq (ψ_ker p k hK h3)).symm.trans
    (QuotientGroup.quotientKerEquivRange (ψ p k hK h3))
  exact isCyclic_of_surjective e.symm.toMonoidHom e.symm.surjective

theorem top_pgroup : IsPGroup 2 (Γ ⧸ N1 p k hK h3) := by
  intro x
  refine ⟨1, ?_⟩
  induction x using QuotientGroup.induction_on with
  | H g =>
    rw [pow_one, ← QuotientGroup.mk_pow, QuotientGroup.eq_one_iff]
    obtain ⟨e, he, a, ha, v, hgx⟩ := g.2
    have hsq := comp_formula p k hK hgx hgx
    refine ⟨a * a ^ ((p ^ k) ^ e), ?_, a * v ^ ((p ^ k) ^ e) + v, fun x => ?_⟩
    · push_cast
      rw [sq_mul a.ne_zero (pow_ne_zero _ a.ne_zero), sq_pow_odd a.ne_zero (spow_odd p k h3 e)]
    · show (((g : Perm K)) ^ 2) x = _
      rw [sq, hsq x]
      have : (e + e) % 2 = 0 := by omega
      rw [this, pow_zero, pow_one]

noncomputable def chain : Chain.OliverChain Γ p 2 where
  N₁ := N1 p k hK h3
  N₂ := N2 p k hK h3
  n₁ := inferInstance
  n₂ := inferInstance
  le := N2_le_N1 p k hK h3
  bot := N2_pgroup p k hK h3
  layer := layer_cyclic p k hK h3
  top := top_pgroup p k hK h3

/-! ## Parity -/

include h3 in
theorem p_odd (hk : 1 ≤ k) : Odd p := by
  rcases (Fact.out : p.Prime).eq_two_or_odd' with h | h
  · subst h
    have : 2 ∣ 2 ^ k := dvd_pow_self 2 (by omega)
    omega
  · exact h

theorem aff_toPerm (a : Kˣ) : KUnifPP.aff a 0 = (MulAction.toPerm a : Perm K) := by
  ext x; simp [Units.smul_def]

include h3 in
theorem sign_nonsq (hk : 1 ≤ k) (hK3 : 3 ≤ Fintype.card K) {a : Kˣ} (ha : ¬ IsSquare (a : K)) :
    Perm.sign (KUnifPP.aff a 0) = -1 := by
  obtain ⟨ζ, hζ⟩ := IsCyclic.exists_generator (α := Kˣ)
  obtain ⟨i, hi⟩ := Subgroup.mem_zpowers_iff.mp (hζ a)
  have hiodd : Odd i := by
    by_contra hev
    rw [Int.not_odd_iff_even] at hev
    obtain ⟨j, hj⟩ := hev
    apply ha
    refine ⟨((ζ ^ j : Kˣ) : K), ?_⟩
    rw [← hi, hj, zpow_add]; push_cast; ring
  have hoddK : Odd (Fintype.card K) := by
    obtain ⟨n, hn⟩ := FiniteField.card K p
    rw [hn.2]; exact (p_odd p k h3 hk).pow
  rw [aff_toPerm, ← hi, ← MulAction.toPermHom_apply, map_zpow, MulAction.toPermHom_apply,
    map_zpow, ChiralFused.sign_mul_gen ζ hζ hoddK hK3, hiodd.neg_one_zpow]

include hK h3 in
theorem sign_G (hk : 1 ≤ k) {g : Perm K} (hg : g ∈ Γ) : Perm.sign g = 1 := by
  obtain ⟨e, he, a, ha, v, hgx⟩ := hg
  have hpodd := p_odd p k h3 hk
  have hK3 : 3 ≤ Fintype.card K := by
    have : 3 ≤ p ^ k := by omega
    rw [hK]; nlinarith
  have htr := ChiralLimsup.sign_tr_odd (F := K) p hpodd v
  interval_cases e
  · -- x ↦ a·x + v with a a square
    have heq : g = KUnifPP.aff 1 v * KUnifPP.aff a 0 := by
      ext x; rw [hgx]; simp [KUnifPP.aff_mul]
    obtain ⟨r, hr⟩ := ha.mpr rfl
    have hr0 : r ≠ 0 := by rintro rfl; simp at hr
    set w := Units.mk0 r hr0
    have haw : a = w * w := Units.ext (by simp [w, hr])
    have hsplit : KUnifPP.aff a 0 = KUnifPP.aff w 0 * KUnifPP.aff w 0 := by
      rw [haw, KUnifPP.aff_mul]; simp
    rw [heq, map_mul, htr, one_mul, hsplit, map_mul, Int.units_mul_self]
  · -- x ↦ a·x^s + v with a a non-square
    have heq : g = KUnifPP.aff 1 v * KUnifPP.aff a 0 * sigma p k := by
      ext x; rw [hgx]; simp [sigma, Perm.mul_apply]
    have hns : ¬ IsSquare (a : K) := fun h => by simpa using ha.mp h
    rw [heq, map_mul, map_mul, htr, sign_nonsq p k h3 hk hK3 hns, sign_sigma p k hK h3 hk]
    decide

/-! ## 2-transitivity -/

include hK h3 in
theorem orbit_all {a b : K} (hab : a ≠ b) {x y : K} (hxy : x ≠ y) :
    s(x, y) ∈ D2.orbit2 Γ s(a, b) := by
  have hd : b - a ≠ 0 := sub_ne_zero.mpr (Ne.symm hab)
  have hyx : y - x ≠ 0 := sub_ne_zero.mpr (Ne.symm hxy)
  set t := (y - x) / (b - a)
  have ht : t ≠ 0 := div_ne_zero hyx hd
  simp only [D2.orbit2, mem_image, mem_filter, mem_univ, true_and]
  by_cases hsq : IsSquare t
  · set u := Units.mk0 t ht
    refine ⟨KUnifPP.aff u (x - t * a), ⟨0, by norm_num, u, by simpa [u] using hsq, x - t * a,
      fun z => by simp [u]⟩, ?_⟩
    rw [Sym2.map_mk]; congr 1
    · simp [u]
    · simp only [KUnifPP.aff_apply, u, Units.val_mk0, t]; field_simp; ring
  · have hds : (b - a) ^ (p ^ k) ≠ 0 := pow_ne_zero _ hd
    set c := (y - x) / (b - a) ^ (p ^ k)
    have hc : c ≠ 0 := div_ne_zero hyx hds
    set u := Units.mk0 c hc
    -- t = c·(b − a)^(s − 1), and (b − a)^(s − 1) is a square
    have hsq' : ¬ IsSquare c := by
      intro hcs
      apply hsq
      have hs1 : 1 ≤ p ^ k := Nat.one_le_pow _ _ (Fact.out : p.Prime).pos
      obtain ⟨m, hm⟩ : Even (p ^ k - 1) := by
        obtain ⟨j, hj⟩ := s_odd p k h3; exact ⟨j, by omega⟩
      have hpow : (b - a) ^ (p ^ k) = (b - a) * ((b - a) ^ m) ^ 2 := by
        rw [← pow_mul, mul_comm, ← pow_succ, show m * 2 + 1 = p ^ k by omega]
      have htc : t = c * ((b - a) ^ m) ^ 2 := by
        simp only [t, c]
        rw [hpow]
        have : (b - a) ^ m ≠ 0 := pow_ne_zero _ hd
        field_simp
      rw [htc]
      obtain ⟨r, hr⟩ := hcs
      exact ⟨r * (b - a) ^ m, by rw [hr]; ring⟩
    refine ⟨KUnifPP.aff u (x - c * a ^ (p ^ k)) * sigma p k,
      ⟨1, by norm_num, u, by simpa [u] using hsq', x - c * a ^ (p ^ k),
        fun z => by simp [u, sigma, Perm.mul_apply]⟩, ?_⟩
    rw [Sym2.map_mk]; congr 1
    · simp [u, sigma, Perm.mul_apply]
    · simp only [Perm.mul_apply, sigma, Equiv.ofBijective_apply, KUnifPP.aff_apply, u,
        Units.val_mk0, c]
      have : b ^ (p ^ k) = (b - a) ^ (p ^ k) + a ^ (p ^ k) := by rw [frob_sub]; ring
      rw [this]; field_simp; ring

include hK h3 in
theorem muChi_q (hk : 1 ≤ k) : ArkCore.pairs (Fintype.card K) ≤ Chiral.muChi (Fintype.card K) := by
  have hs1 : 1 < p ^ k := Nat.one_lt_pow (by omega) (Fact.out : p.Prime).one_lt
  have hV : 2 ≤ Fintype.card K := by rw [hK]; nlinarith
  refine ChiralLimsup.muChi_ge Γ ⟨p, 2, Fact.out, Nat.prime_two, ⟨chain p k hK h3⟩⟩
    (fun g hg => sign_G p k hK h3 hk hg) hV (fun a b hab => ?_)
  rw [Ark.pairs_eq_choose, ← card_univ, ← Sym2.card_image_offDiag]
  apply card_le_card
  intro e he
  simp only [mem_image, mem_offDiag, mem_univ, true_and, Prod.exists] at he
  obtain ⟨x, y, hxy, rfl⟩ := he
  exact orbit_all p k hK h3 hab hxy

end sigma

/-! ## The families and the lim sup -/

/-- **μ\*_chi(p^(2k)) ≥ C(p^(2k), 2)** whenever p^k ≡ 3 (mod 4). -/
theorem muChi_pp {p k : ℕ} (hp : p.Prime) (hk : 1 ≤ k) (h3 : p ^ k % 4 = 3) :
    ArkCore.pairs (p ^ k * p ^ k) ≤ Chiral.muChi (p ^ k * p ^ k) := by
  have : Fact p.Prime := ⟨hp⟩
  let F := GaloisField p (2 * k)
  let _ : Fintype F := Fintype.ofFinite F
  have hF : Fintype.card F = p ^ k * p ^ k := by
    rw [← Nat.card_eq_fintype_card, GaloisField.card p (2 * k) (by omega), ← pow_add]; ring_nf
  have := muChi_q (K := F) p k hF h3 hk
  rwa [hF] at this

open EssLimits in
/-- **lim sup δ_chi = 1 on classes 1 and 9**, unconditionally: along q = p², p ≡ 7 (mod 12), and
q = 9^k, k odd. -/
theorem limsup_eq_one (i : Fin 12) (hi : i = 1 ∨ i = 9) :
    LimsupForms.LimsupGe (cls i) LimitForms.deltaChi 1 ∧
    LimsupForms.LimsupLe (cls i) LimitForms.deltaChi 1 := by
  refine ⟨?_, fun c' hc' => Filter.Eventually.of_forall fun n _ =>
    (ChiralLimsup.deltaChi_le_one n).trans hc'.le⟩
  intro c' hc' N
  -- a prime power q = s·s with s ≡ 3 (mod 4), q ≥ N, q ∈ cls i
  obtain ⟨p, k, hp, hk, h3, hN, hq⟩ : ∃ p k : ℕ, p.Prime ∧ 1 ≤ k ∧ p ^ k % 4 = 3 ∧
      N ≤ p ^ k * p ^ k ∧ p ^ k * p ^ k ∈ cls i := by
    rcases hi with rfl | rfl
    · obtain ⟨p, hpN, hp, hpm⟩ := LimsupForms.dirichlet12 7 (by norm_num) (N + 6)
      refine ⟨p, 1, hp, le_rfl, by rw [pow_one]; omega, by rw [pow_one]; nlinarith, ?_⟩
      refine LimsupForms.mem_cls (by rw [pow_one]; nlinarith) ?_
      rw [pow_one, Nat.mul_mod, hpm]; rfl
    · refine ⟨3, 2 * N + 1, Nat.prime_three, by omega, ?_, ?_, ?_⟩
      · rw [pow_succ, pow_mul, Nat.mul_mod, Nat.pow_mod]; norm_num
      · have h1 : N < 3 ^ (2 * N + 1) := by
          calc N < 2 * N + 1 := by omega
            _ < 3 ^ (2 * N + 1) := Nat.lt_pow_self (by norm_num)
        nlinarith [Nat.one_le_pow (2 * N + 1) 3 (by norm_num)]
      · refine LimsupForms.mem_cls ?_ ?_
        · have : 3 ≤ 3 ^ (2 * N + 1) := Nat.le_self_pow (by omega) 3
          nlinarith
        · rw [← pow_add, show 2 * N + 1 + (2 * N + 1) = 2 * (2 * N + 1) by ring, pow_mul]
          show 9 ^ (2 * N + 1) % 12 = 9
          induction N with
          | zero => norm_num
          | succ N ih =>
            rw [show 2 * (N + 1) + 1 = (2 * N + 1) + 2 by ring, pow_add, Nat.mul_mod, ih]; norm_num
  refine ⟨p ^ k * p ^ k, hN, hq, ?_⟩
  have hm := muChi_pp hp hk h3
  have hq2 : 2 ≤ p ^ k * p ^ k := by
    have := Nat.one_lt_pow (by omega : k ≠ 0) hp.one_lt; nlinarith
  have hpos : 0 < (ArkCore.pairs (p ^ k * p ^ k) : ℝ) := by
    have := ArkCore.pairs_mono hq2
    have h2 : ArkCore.pairs 2 = 1 := by decide
    exact_mod_cast (show 0 < ArkCore.pairs (p ^ k * p ^ k) by omega)
  unfold LimitForms.deltaChi
  rw [le_div_iff₀ hpos]
  have : (ArkCore.pairs (p ^ k * p ^ k) : ℝ) ≤ Chiral.muChi (p ^ k * p ^ k) := by exact_mod_cast hm
  nlinarith

end ChiralFrob
