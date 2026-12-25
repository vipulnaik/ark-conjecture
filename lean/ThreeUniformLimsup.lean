/-
# `ThreeUniformLimsup.lean` — β₃'s lim sup is ∞ on class 8 (`three-uniform-note.md` §11, §2.2.3)

β₃(n) = m\*₃(n)/n² (`beta3`).  Along n = 2^p, p a prime ≥ 5, AΓL(1, 2^p) gives m\*₃(2^p) ≥ p·n(n − 1):

* `G` — AΓL(1, K), |K| = 2^p: the permutations x ↦ u·x^(2^i) + v (u ≠ 0), as a subgroup of Perm K
  (`Mersenne.SemiAt`; the inverse of an element is a power of it).
* `chain` — **AΓL(1, K) is an Oliver group**: translations (a 2-group) ◁ AGL(1, K) (cyclic over
  them, through the multiplier `ψ`) ◁ AΓL(1, K), whose quotient is a p-group (g^p is affine, since
  x^(2^(p·i)) = x).  Normality is a direct computation: conjugating x ↦ u·x + v by a semilinear map
  gives x ↦ u^(2^i)·x + (…), using that x ↦ x^(2^i) is additive in characteristic 2.
* `semi_inj` — the maps (i, u, v) ↦ (x ↦ u·x^(2^i) + v), i < p, are distinct: x = 0 and x = 1 fix
  v and u, and x^(2^i) = x^(2^j) for all x with i < j < p would make every x a fixed point of a
  Frobenius power not divisible by p, so K = 𝔽₂ (`Mersenne.fixed_F2`).
* `orbit_ge` — every 3-set orbit has ≥ p·n(n − 1) elements, since the action is free
  (`Mersenne.free`).
* **`beta3_limsup_infinite`**: on n ≡ 8 (mod 12), lim sup β₃ ≥ C for every C, unconditionally.
-/
import KUniformLimits
import Mersenne
import LimsupForms

set_option linter.unusedSectionVars false

namespace ThreeULimsup
open Equiv Finset Classical Part0Mu Mersenne

variable {K : Type} [Field K] [Fintype K] [CharP K 2] {p : ℕ}

/-! ## The group -/

theorem semi_inj_fn {i : ℕ} {g : K → K} (hg : SemiAt i g) : Function.Injective g := by
  obtain ⟨u, hu, v, hgx⟩ := hg
  intro x y hxy
  have : u * (y - x) ^ 2 ^ i = 0 := by rw [← sub_formula hgx, hxy, sub_self]
  exact (sub_eq_zero.mp (pow_eq_zero_iff (by positivity) |>.mp
    ((mul_eq_zero.mp this).resolve_left hu))).symm

theorem semiAt_coe_pow {i : ℕ} {g : Perm K} (hg : SemiAt i ⇑g) (n : ℕ) : SemiAt (n * i) ⇑(g ^ n) := by
  rw [Equiv.Perm.coe_pow]; exact hg.iterate n

/-- **AΓL(1, K)**. -/
def G : Subgroup (Perm K) where
  carrier := {g | ∃ i, SemiAt i ⇑g}
  mul_mem' := by
    rintro a b ⟨i, ha⟩ ⟨j, hb⟩
    exact ⟨i + j, by rw [Equiv.Perm.coe_mul]; exact ha.comp hb⟩
  one_mem' := ⟨0, 1, one_ne_zero, 0, fun x => by simp⟩
  inv_mem' := by
    rintro g ⟨i, hg⟩
    have h := semiAt_coe_pow hg (orderOf g - 1)
    have : g ^ (orderOf g - 1) = g⁻¹ := by
      rw [eq_inv_iff_mul_eq_one, ← pow_succ, Nat.sub_add_cancel (orderOf_pos g),
        pow_orderOf_eq_one]
    exact ⟨_, this ▸ h⟩

/-- The affine part: x ↦ u·x + v. -/
def N1 : Subgroup (G (K := K)) where
  carrier := {g | SemiAt 0 ⇑(g : Perm K)}
  mul_mem' := by
    rintro a b ha hb
    show SemiAt 0 ⇑((a : Perm K) * b)
    rw [Equiv.Perm.coe_mul]; exact ha.comp hb
  one_mem' := ⟨1, one_ne_zero, 0, fun x => by simp⟩
  inv_mem' := by
    rintro g hg
    show SemiAt 0 ⇑((g : Perm K)⁻¹)
    have h := semiAt_coe_pow hg (orderOf (g : Perm K) - 1)
    have : (g : Perm K) ^ (orderOf (g : Perm K) - 1) = (g : Perm K)⁻¹ := by
      rw [eq_inv_iff_mul_eq_one, ← pow_succ, Nat.sub_add_cancel (orderOf_pos _), pow_orderOf_eq_one]
    rw [← this]; simpa using h

/-- The translations x ↦ x + v. -/
def N2 : Subgroup (G (K := K)) where
  carrier := {g | ∃ v, ∀ x, (g : Perm K) x = x + v}
  mul_mem' := by
    rintro a b ⟨v, ha⟩ ⟨w, hb⟩
    exact ⟨w + v, fun x => by rw [Subgroup.coe_mul, Perm.mul_apply, hb, ha]; ring⟩
  one_mem' := ⟨0, fun x => by simp⟩
  inv_mem' := by
    rintro g ⟨v, hg⟩
    refine ⟨-v, fun x => ?_⟩
    rw [Subgroup.coe_inv, Perm.inv_eq_iff_eq, hg]; ring

/-- Conjugating an affine map by a semilinear one gives an affine map with multiplier u^(2^i). -/
theorem conj_affine {h g : Perm K} {i : ℕ} (hh : SemiAt i ⇑h) {u v : K} (_hu : u ≠ 0)
    (hg : ∀ x, g x = u * x + v) :
    ∃ V, ∀ y, (h * g * h⁻¹) y = u ^ 2 ^ i * y + V := by
  have : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  obtain ⟨a, ha, b, hhx⟩ := hh
  refine ⟨a * v ^ 2 ^ i + b - u ^ 2 ^ i * b, fun y => ?_⟩
  set z := h⁻¹ y
  have hz : a * z ^ 2 ^ i + b = y := by rw [← hhx]; simp [z]
  have hz' : z ^ 2 ^ i = a⁻¹ * (y - b) := by
    rw [← hz]; field_simp; ring
  rw [Perm.mul_apply, Perm.mul_apply, hhx, hg, add_pow_char_pow, mul_pow, hz']
  field_simp
  ring

instance N1_normal : (N1 (K := K)).Normal := by
  constructor
  rintro n hn ⟨h, i, hh⟩
  obtain ⟨u, hu, v, hgx⟩ := hn
  obtain ⟨V, hV⟩ := conj_affine hh hu (fun x => by simpa using hgx x)
  refine ⟨u ^ 2 ^ i, pow_ne_zero _ hu, V, fun y => ?_⟩
  simp only [pow_zero, pow_one]
  exact hV y

instance N2_normal : (N2 (K := K)).Normal := by
  constructor
  rintro n ⟨v, hv⟩ ⟨h, i, hh⟩
  obtain ⟨V, hV⟩ := conj_affine hh one_ne_zero (fun x => by rw [hv]; ring)
  exact ⟨V, fun y => by rw [show ((⟨h, i, hh⟩ * n * (⟨h, i, hh⟩ : G (K := K))⁻¹ : G (K := K)) :
    Perm K) = h * n * h⁻¹ from rfl, hV, one_pow, one_mul]⟩

theorem N2_le_N1 : (N2 (K := K)) ≤ N1 := by
  rintro g ⟨v, hv⟩
  exact ⟨1, one_ne_zero, v, fun x => by rw [hv]; simp⟩

theorem N2_pgroup : IsPGroup 2 (N2 (K := K)) := by
  intro x
  refine ⟨1, ?_⟩
  obtain ⟨v, hv⟩ := x.2
  have hx : ∀ y, (((x : G (K := K)) : Perm K)) y = y + v := hv
  apply Subtype.ext; apply Subtype.ext; ext y
  show (((x : G (K := K)) : Perm K) ^ (2 ^ 1)) y = y
  rw [pow_one, pow_two, Perm.mul_apply, hx, hx, add_assoc, CharTwo.add_self_eq_zero, add_zero]

/-- The multiplier of an affine element. -/
noncomputable def multV (g : N1 (K := K)) : K := (g : Perm K) 1 - (g : Perm K) 0

theorem multV_spec (g : N1 (K := K)) : ∃ v, ∀ x, (g : Perm K) x = multV g * x + v := by
  obtain ⟨u, hu, v, hgx⟩ := g.2
  refine ⟨v, fun x => ?_⟩
  have h := fun x => hgx x
  simp only [pow_zero, pow_one] at h
  simp only [multV, h]; ring

theorem multV_ne (g : N1 (K := K)) : multV g ≠ 0 := by
  intro h0
  obtain ⟨v, hv⟩ := multV_spec g
  have : (g : Perm K) 1 = (g : Perm K) 0 := by rw [hv, hv, h0]; ring
  exact one_ne_zero ((g : Perm K).injective this)

noncomputable def ψ : N1 (K := K) →* Kˣ where
  toFun g := Units.mk0 (multV g) (multV_ne g)
  map_one' := by ext; simp [multV]
  map_mul' a b := by
    ext
    obtain ⟨va, ha⟩ := multV_spec a
    obtain ⟨vb, hb⟩ := multV_spec b
    simp only [Units.val_mk0, Units.val_mul]
    show ((a : Perm K) * b) 1 - ((a : Perm K) * b) 0 = multV a * multV b
    rw [Perm.mul_apply, Perm.mul_apply, hb, hb, ha, ha]; ring

theorem ψ_ker : (ψ (K := K)).ker = (N2 (K := K)).subgroupOf N1 := by
  ext g
  rw [MonoidHom.mem_ker, Subgroup.mem_subgroupOf]
  constructor
  · intro h
    have h1 : multV g = 1 := by
      have := congrArg Units.val h; simpa [ψ] using this
    obtain ⟨v, hv⟩ := multV_spec g
    exact ⟨v, fun x => by rw [hv, h1, one_mul, add_comm]⟩
  · rintro ⟨v, hv⟩
    ext
    simp only [ψ, MonoidHom.coe_mk, OneHom.coe_mk, Units.val_mk0, Units.val_one, multV]
    have h1 := hv 1
    have h0 := hv 0
    rw [h1, h0]; ring

theorem layer_cyclic : IsCyclic ((N1 (K := K)) ⧸ (N2 (K := K)).subgroupOf N1) := by
  have e := (QuotientGroup.quotientMulEquivOfEq (ψ_ker (K := K))).symm.trans
    (QuotientGroup.quotientKerEquivRange (ψ (K := K)))
  exact isCyclic_of_surjective e.symm.toMonoidHom e.symm.surjective

theorem top_pgroup (_hp : p.Prime) (hK : Fintype.card K = 2 ^ p) :
    IsPGroup p ((G (K := K)) ⧸ (N1 (K := K))) := by
  intro x
  refine ⟨1, ?_⟩
  induction x using QuotientGroup.induction_on with
  | H g =>
    rw [pow_one, ← QuotientGroup.mk_pow, QuotientGroup.eq_one_iff]
    obtain ⟨i, hg⟩ := g.2
    have h := semiAt_coe_pow hg p
    obtain ⟨u, hu, v, hx⟩ := h
    refine ⟨u, hu, v, fun x => ?_⟩
    show ((g : Perm K) ^ p) x = _
    rw [hx, pow_two_pow_mul hK, pow_zero, pow_one]

noncomputable def chain (hp : p.Prime) (hK : Fintype.card K = 2 ^ p) :
    Chain.OliverChain (G (K := K)) 2 p where
  N₁ := N1
  N₂ := N2
  n₁ := inferInstance
  n₂ := inferInstance
  le := N2_le_N1
  bot := N2_pgroup
  layer := layer_cyclic
  top := top_pgroup hp hK

/-! ## Counting -/

/-- x ↦ u·x^(2^i) + v as a permutation. -/
noncomputable def semi (i : ℕ) (u : Kˣ) (v : K) : Perm K :=
  Equiv.ofBijective (fun x => (u : K) * x ^ 2 ^ i + v)
    (Finite.injective_iff_bijective.mp (semi_inj_fn ⟨u, u.ne_zero, v, fun _ => rfl⟩))

theorem semi_mem (i : ℕ) (u : Kˣ) (v : K) : semi i u v ∈ G (K := K) :=
  ⟨i, u, u.ne_zero, v, fun _ => rfl⟩

theorem frob_inj (i : ℕ) : Function.Injective (fun x : K => x ^ 2 ^ i) := by
  intro x y h
  have : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have : (x - y) ^ 2 ^ i = 0 := by
    rw [sub_pow_char_pow]; exact sub_eq_zero.mpr h
  exact sub_eq_zero.mp (pow_eq_zero_iff (by positivity) |>.mp this)

theorem semi_inj (hp : p.Prime) (h5 : 5 ≤ p) (hK : Fintype.card K = 2 ^ p)
    {i j : ℕ} (hi : i < p) (hj : j < p) {u u' : Kˣ} {v v' : K}
    (h : semi i u v = semi j u' v') : i = j ∧ u = u' ∧ v = v' := by
  have happ : ∀ x : K, (u : K) * x ^ 2 ^ i + v = u' * x ^ 2 ^ j + v' := fun x =>
    congrArg (fun g : Perm K => g x) h
  have hv : v = v' := by simpa using happ 0
  have hu : u = u' := Units.ext (by simpa [hv] using happ 1)
  subst hv hu
  have hfr : ∀ x : K, x ^ 2 ^ i = x ^ 2 ^ j := fun x => by
    have := happ x
    have := mul_left_cancel₀ u.ne_zero (add_right_cancel this)
    exact this
  refine ⟨?_, rfl, rfl⟩
  by_contra hne
  -- WLOG i < j; then every y is fixed by the Frobenius power 2^(j − i)
  have key : ∀ {a b : ℕ}, a < b → b < p → (∀ x : K, x ^ 2 ^ a = x ^ 2 ^ b) → False := by
    intro a b hab hbp hf
    have hfix : ∀ x : K, x ^ 2 ^ (b - a) = x := by
      intro x
      apply frob_inj a
      simp only
      rw [← pow_mul, ← pow_add, Nat.sub_add_cancel hab.le, hf]
    have hndvd : ¬ p ∣ b - a := fun hd => by
      have := Nat.le_of_dvd (by omega) hd; omega
    have hall : ∀ x : K, x = 0 ∨ x = 1 := fun x => fixed_F2 hp hK (hfix x) hndvd
    have hcard : Fintype.card K ≤ 2 := by
      have : (univ : Finset K) ⊆ {0, 1} := fun x _ => by
        rcases hall x with h | h <;> simp [h]
      exact (card_le_card this).trans (card_insert_le _ _) |>.trans (by simp)
    have : 2 ^ 5 ≤ 2 ^ p := Nat.pow_le_pow_right (by norm_num) h5
    omega
  rcases lt_or_gt_of_ne hne with hlt | hlt
  · exact key hlt hj hfr
  · exact key hlt hi (fun x => (hfr x).symm)

theorem card_G_ge (hp : p.Prime) (h5 : 5 ≤ p) (hK : Fintype.card K = 2 ^ p) :
    p * (Fintype.card K * (Fintype.card K - 1)) ≤
      ((univ : Finset (Perm K)).filter (· ∈ G (K := K))).card := by
  set D := (univ : Finset (Fin p × Kˣ × K))
  have hD : D.card = p * ((Fintype.card K - 1) * Fintype.card K) := by
    simp [D, Fintype.card_units]
  have hinj : Set.InjOn (fun t : Fin p × Kˣ × K => semi t.1.val t.2.1 t.2.2) D := by
    rintro ⟨i, u, v⟩ - ⟨j, u', v'⟩ - h
    obtain ⟨h1, h2, h3⟩ := semi_inj hp h5 hK i.2 j.2 h
    simp only [Prod.mk.injEq]
    exact ⟨Fin.ext h1, h2, h3⟩
  have hsub : D.image (fun t => semi t.1.val t.2.1 t.2.2) ⊆
      (univ : Finset (Perm K)).filter (· ∈ G (K := K)) := by
    intro g hg
    obtain ⟨t, -, rfl⟩ := mem_image.mp hg
    simpa using semi_mem _ _ _
  have := card_le_card hsub
  rw [card_image_of_injOn hinj, hD] at this
  calc p * (Fintype.card K * (Fintype.card K - 1))
      = p * ((Fintype.card K - 1) * Fintype.card K) := by ring
    _ ≤ _ := this

/-- **Every 3-set orbit of AΓL(1, 2^p) has ≥ p·n(n − 1) elements.** -/
theorem orbit_ge (hp : p.Prime) (h5 : 5 ≤ p) (hK : Fintype.card K = 2 ^ p) (S : Finset K)
    (hS : S.card = 3) :
    p * (Fintype.card K * (Fintype.card K - 1)) ≤ (KUnifLimits.orbitK (G (K := K)) S).card := by
  refine (card_G_ge hp h5 hK).trans ?_
  unfold KUnifLimits.orbitK
  rw [card_image_of_injOn]
  intro g hg h hh hgh
  simp only [coe_filter, mem_univ, true_and, Set.mem_ofPred_eq] at hg hh
  have hgh' : S.image ⇑g = S.image ⇑h := hgh
  obtain ⟨i, hi⟩ := (G (K := K)).mul_mem ((G (K := K)).inv_mem hh) hg
  have hfix := free hp h5 hK hi S hS (by
    intro x hx
    have : g x ∈ S.image ⇑h := hgh' ▸ mem_image_of_mem _ hx
    obtain ⟨y, hy, hyx⟩ := mem_image.mp this
    rw [Perm.coe_mul, Function.comp_apply, ← hyx]
    simpa using hy)
  have : h⁻¹ * g = 1 := Equiv.ext hfix
  rw [inv_mul_eq_one] at this
  exact this.symm

/-! ## β₃ -/

/-- β₃(n) = m\*₃(n)/n². -/
noncomputable def beta3 (n : ℕ) : ℝ := (KUnifLimits.mK 3 n : ℝ) / ((n : ℝ) ^ 2)

theorem mK3_ge (hp : p.Prime) (h5 : 5 ≤ p) :
    p * (2 ^ p * (2 ^ p - 1)) ≤ KUnifLimits.mK 3 (2 ^ p) := by
  let F := GaloisField 2 p
  let _ : Fintype F := Fintype.ofFinite F
  have : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have hK : Fintype.card F = 2 ^ p := by
    rw [← Nat.card_eq_fintype_card]; exact GaloisField.card 2 p hp.ne_zero
  have h3 : 3 ≤ Fintype.card F := by
    rw [hK]; have : 2 ^ 2 ≤ 2 ^ p := Nat.pow_le_pow_right (by norm_num) (by omega); omega
  have := KUnifLimits.le_mK (G (K := F)) ⟨2, p, Nat.prime_two, hp, ⟨chain hp hK⟩⟩ (A := _)
    (B := 1) h3 (fun S hS => by rw [one_mul]; exact orbit_ge hp h5 hK S hS)
  rw [one_mul, hK] at this
  exact this

theorem pow_odd_mod12 (k : ℕ) : 2 ^ (2 * k + 3) % 12 = 8 := by
  induction k with
  | zero => norm_num
  | succ k ih =>
    rw [show 2 * (k + 1) + 3 = (2 * k + 3) + 2 by ring, pow_add, Nat.mul_mod, ih]
    norm_num

theorem two_pow_mod12 {p : ℕ} (hp : p.Prime) (h5 : 5 ≤ p) : 2 ^ p % 12 = 8 := by
  rcases hp.eq_two_or_odd with h | h
  · omega
  · have : p = 2 * ((p - 3) / 2) + 3 := by omega
    rw [this]; exact pow_odd_mod12 _

/-- **lim sup β₃ = ∞ on n ≡ 8 (mod 12)**, unconditionally: for every C, β₃(n) ≥ C at infinitely
many n in the class (n = 2^p, p a prime ≥ max(5, 2C)). -/
theorem beta3_limsup_infinite (C : ℝ) : LimsupForms.LimsupGe (EssLimits.cls 8) beta3 C := by
  intro c' _ N
  obtain ⟨M, hM⟩ := exists_nat_gt (2 * C)
  obtain ⟨p, hpN, hp⟩ := Nat.exists_infinite_primes (N + M + 5)
  have h5 : 5 ≤ p := by omega
  have hpow : p < 2 ^ p := Nat.lt_two_pow_self
  refine ⟨2 ^ p, by omega, ⟨by omega, ?_⟩, ?_⟩
  · apply Fin.ext
    simp [SigmaHalf.cls, two_pow_mod12 hp h5]
  · have hm := mK3_ge hp h5
    have hn : (2 : ℝ) ≤ ((2 ^ p : ℕ) : ℝ) := by
      have : 2 ≤ 2 ^ p := by omega
      exact_mod_cast this
    set n : ℝ := ((2 ^ p : ℕ) : ℝ)
    have hmr : (p : ℝ) * (n * (n - 1)) ≤ KUnifLimits.mK 3 (2 ^ p) := by
      have h1 : ((p * (2 ^ p * (2 ^ p - 1)) : ℕ) : ℝ) ≤ (KUnifLimits.mK 3 (2 ^ p) : ℝ) := by
        exact_mod_cast hm
      push_cast [Nat.cast_sub (Nat.one_le_two_pow)] at h1
      simpa [n] using h1
    have hpM : 2 * C < p := by
      have : (M : ℝ) < p := by exact_mod_cast (show M < p by omega)
      linarith
    unfold beta3
    rw [le_div_iff₀ (by positivity)]
    have hc' : c' < C := by assumption
    -- c'·n² < C·n² ≤ (p/2)·n² ≤ p·n(n − 1)
    have hn1 : n * n ≤ 2 * (n * (n - 1)) := by nlinarith
    have hp0 : (0 : ℝ) ≤ p := Nat.cast_nonneg p
    rcases le_or_gt c' 0 with h0 | h0
    · have : 0 ≤ (KUnifLimits.mK 3 (2 ^ p) : ℝ) := Nat.cast_nonneg _
      nlinarith [sq_nonneg n]
    · nlinarith

end ThreeULimsup
