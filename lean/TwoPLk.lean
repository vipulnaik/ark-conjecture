import CycGood

/-!
# `burnside-ring-view.md` §7.6, L(k) at prime-power k

**L(k)**: no C_k-invariant complex on k points (C_k acting regularly) with χ = 1
and faces of at most (k − 1)/2 points. At k = ℓ^a no proper face is fixed by the
shift, so faces of each parity come in shift-orbits of size divisible by ℓ, and
χ ≡ 0 (mod ℓ) (`chi_dvd`); no face-size bound is needed (`Lk_primePower`).
Complexes are `CycGood.InvCx` on `ZMod k`.
-/

namespace TwoPLk
open Finset CycGood

variable {k : ℕ} [NeZero k]

omit [NeZero k] in
theorem card_sh (j : ZMod k) (S : Finset (ZMod k)) : (sh j S).card = S.card :=
  card_image_of_injective _ (add_left_injective j)

/-- A nonempty set fixed by the unit shift is everything. -/
theorem eq_univ_of_sh {S : Finset (ZMod k)} (hne : S.Nonempty) (h : sh 1 S = S) :
    S = univ := by
  obtain ⟨x, hx⟩ := hne
  have step : ∀ y ∈ S, y + 1 ∈ S := fun y hy => h ▸ mem_image_of_mem _ hy
  have hall : ∀ n : ℕ, x + n ∈ S := by
    intro n; induction n with
    | zero => simpa using hx
    | succ n ih => simpa [Nat.cast_succ, add_assoc] using step _ ih
  refine eq_univ_of_forall fun y => ?_
  have := hall (y - x).val
  rwa [ZMod.natCast_zmod_val, add_sub_cancel] at this

/-- The faces of a given parity are a multiple of ℓ in number. -/
theorem card_par_dvd {ℓ a : ℕ} [hℓ : Fact ℓ.Prime] (hk : k = ℓ ^ a) {𝓕 : Finset (Finset (ZMod k))}
    (h : InvCx 𝓕) (b : Bool) :
    ℓ ∣ (𝓕.filter (fun S => (S.card % 2 == 0) = b)).card := by
  classical
  set A := 𝓕.filter (fun S => (S.card % 2 == 0) = b)
  have hA : ∀ S ∈ A, sh 1 S ∈ A := by
    intro S hS
    rw [mem_filter] at hS ⊢
    exact ⟨h.inv _ hS.1, by rw [card_sh]; exact hS.2⟩
  let f : A → A := fun S => ⟨sh 1 S.1, hA _ S.2⟩
  have hit : ∀ n (S : A), (f^[n] S).1 = sh (n : ZMod k) S.1 := by
    intro n; induction n with
    | zero => intro S; simp [sh_zero]
    | succ n ih =>
      intro S
      rw [Function.iterate_succ_apply', show (f (f^[n] S)).1 = sh 1 (f^[n] S).1 from rfl, ih,
        sh_sh, Nat.cast_succ]
  have hid : f^[ℓ ^ a] = id := by
    funext S; apply Subtype.ext
    rw [hit, show ((ℓ ^ a : ℕ) : ZMod k) = 0 by rw [← hk]; exact ZMod.natCast_self k, sh_zero]
    rfl
  have hfix : Fintype.card f.fixedPoints = 0 := by
    rw [Fintype.card_eq_zero_iff]
    refine ⟨fun ⟨S, hS⟩ => ?_⟩
    have hS' : sh 1 S.1 = S.1 := congrArg Subtype.val hS
    have hmem := (mem_filter.mp S.2).1
    exact h.proper (eq_univ_of_sh (h.ne _ hmem) hS' ▸ hmem)
  have := Equiv.Perm.card_fixedPoints_modEq (p := ℓ) (n := a) hid
  rw [hfix, Fintype.card_coe] at this
  exact Nat.dvd_of_mod_eq_zero this

/-- **χ ≡ 0 (mod ℓ)** for a C_{ℓ^a}-invariant complex. -/
theorem chi_dvd {ℓ a : ℕ} [Fact ℓ.Prime] (hk : k = ℓ ^ a) {𝓕 : Finset (Finset (ZMod k))}
    (h : InvCx 𝓕) : (ℓ : ℤ) ∣ chi 𝓕 := by
  classical
  have hsplit : chi 𝓕 = ((𝓕.filter (fun S => (S.card % 2 == 0) = false)).card : ℤ)
      - ((𝓕.filter (fun S => (S.card % 2 == 0) = true)).card : ℤ) := by
    unfold chi
    rw [← sum_filter_add_sum_filter_not 𝓕 (fun S => (S.card % 2 == 0) = false)]
    have e1 : ∀ S ∈ 𝓕.filter (fun S => (S.card % 2 == 0) = false), (-1 : ℤ) ^ (S.card + 1) = 1 := by
      intro S hS; rw [mem_filter] at hS
      have : S.card % 2 = 1 := by have := hS.2; simp at this; omega
      rw [pow_succ, Odd.neg_one_pow (Nat.odd_iff.mpr this)]; norm_num
    have e2 : ∀ S ∈ 𝓕.filter (fun S => ¬ (S.card % 2 == 0) = false), (-1 : ℤ) ^ (S.card + 1) = -1 := by
      intro S hS; rw [mem_filter] at hS
      have : S.card % 2 = 0 := by have := hS.2; simpa using this
      rw [pow_succ, Even.neg_one_pow (Nat.even_iff.mpr this)]; norm_num
    rw [sum_congr rfl e1, sum_congr rfl e2]
    simp only [sum_const, nsmul_eq_mul, mul_one, mul_neg]
    congr 2
    simp
  rw [hsplit]
  exact dvd_sub (Int.natCast_dvd_natCast.mpr (card_par_dvd hk h false))
    (Int.natCast_dvd_natCast.mpr (card_par_dvd hk h true))

/-- **L(k) at prime-power k**: χ ≠ 1, whatever the face sizes. -/
theorem Lk_primePower {ℓ a : ℕ} [hℓ : Fact ℓ.Prime] (hk : k = ℓ ^ a) {𝓕 : Finset (Finset (ZMod k))}
    (h : InvCx 𝓕) : chi 𝓕 ≠ 1 := by
  intro h1
  have := chi_dvd hk h
  rw [h1] at this
  have h2 := hℓ.out.two_le
  have := Int.le_of_dvd one_pos this
  omega

end TwoPLk
