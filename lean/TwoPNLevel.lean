import TwoPKpp
import TwoPLk
import Upper

/-!
# `burnside-ring-view.md` §7.6: the N-level Proposition at n = 2p, "if L(k)" direction

**The N-level system.** A family `F` of labelled graphs (a predicate on edge sets), read by each
group Γ through its Γ-invariant graphs. For each Γ (`NCx F Γ`):
* down-closure among Γ-invariant graphs;
* invariance under the normaliser N(Γ);
* χ = 1 for Γ's complex, whose faces are the sets S of orbitals with `F (⋃ S)` (`chiN`).

The budget B bounds every graph in `F` (`Fits F B`). Coupling is automatic, because there is
one `F`.

**L(k)** (`Lk`): no C_k-invariant complex on ℤ/k with faces of at most (k − 1)/2 points has
χ = 1.

**The Proposition, "if" direction** (`nlevel_if`): for p ≡ 3 (mod 4) and k = (p − 1)/2, if L(k)
holds, no N-level system on U₁, U₂, U₃ fits a budget below p². So the N level alone proves
M\*_OCR(2p) ≥ p². Combined with `TwoPLk.Lk_primePower`, this is unconditional when k is a prime
power (`nlevel_primePower`).

The proof has three steps:
* U₂ forces A (`step1N`).
* U₃ forces M (`k3_forces_M`). Its non-M orbitals are C_δ = orbit of {(0,0),(0,δ)}, and C_{−δ} = C_δ.
  For u a generator of (ℤ/p)ˣ, u^k = −1, so j ↦ C_{u^j} indexes them by ℤ/k (`φ`). The
  multiplier (e, x) ↦ (e, ux) normalises U₃ and acts as the shift (`img_mu_φ`). Each C_δ has at
  least 4p pairs, so a face of j of them has j ≤ (k − 1)/2. Without M, U₃'s complex transports
  to a C_k-invariant complex on ℤ/k (`transport`), and L(k) forbids χ = 1.
* U₁ is overloaded (`step3N`).
-/

namespace TwoPNLevel
open Finset Equiv Classical Evasive TwoPGroups TwoPK1 TwoPK2

/-! ## The N-level system -/

section General
variable {W : Type*} [Fintype W] [DecidableEq W]

/-- χ of Γ's complex in the system F. -/
noncomputable def chiN (F : Finset (Sym2 W) → Prop) (Γ : Subgroup (Perm W)) : ℤ :=
  ∑ S ∈ (orbitals Γ).powerset.filter (fun S => S.Nonempty ∧ F (S.biUnion id)),
    (-1 : ℤ) ^ (S.card + 1)

/-- Γ's conditions in the N-level system F. -/
structure NCx (F : Finset (Sym2 W) → Prop) (Γ : Subgroup (Perm W)) : Prop where
  down : ∀ S ⊆ orbitals Γ, ∀ T ⊆ S, T.Nonempty → F (S.biUnion id) → F (T.biUnion id)
  inv : ∀ σ ∈ Subgroup.normalizer (Γ : Set (Perm W)), ∀ S ⊆ orbitals Γ,
    F (S.biUnion id) → F ((S.biUnion id).image (Sym2.map σ))
  chi : chiN F Γ = 1

/-- Every graph in the system has at most B edges. -/
def Fits (F : Finset (Sym2 W) → Prop) (B : ℕ) : Prop := ∀ G, F G → G.card ≤ B

theorem chiN_of_no_pairs (F : Finset (Sym2 W) → Prop) (Γ : Subgroup (Perm W))
    (hd : ∀ S ⊆ orbitals Γ, ∀ T ⊆ S, T.Nonempty → F (S.biUnion id) → F (T.biUnion id))
    (h : ∀ a ∈ orbitals Γ, ∀ b ∈ orbitals Γ, a ≠ b → ¬ F (a ∪ b)) :
    chiN F Γ = ((orbitals Γ).filter (fun a => F a)).card := by
  unfold chiN
  have hset : (orbitals Γ).powerset.filter (fun S => S.Nonempty ∧ F (S.biUnion id))
      = ((orbitals Γ).filter (fun a => F a)).map ⟨fun a => {a}, singleton_injective⟩ := by
    ext S
    simp only [mem_filter, mem_powerset, mem_map, Function.Embedding.coeFn_mk]
    constructor
    · rintro ⟨hS, hne, hP⟩
      obtain ⟨a, ha⟩ := hne
      have hsub : S = {a} := by
        refine eq_singleton_iff_unique_mem.mpr ⟨ha, fun b hb => ?_⟩
        by_contra hab
        apply h b (hS hb) a (hS ha) hab
        have := hd S hS {b, a} (by
          intro x hx; simp only [mem_insert, mem_singleton] at hx
          rcases hx with rfl | rfl <;> assumption) (insert_nonempty _ _) hP
        simpa [biUnion_insert] using this
      subst hsub
      exact ⟨a, ⟨hS ha, by simpa using hP⟩, rfl⟩
    · rintro ⟨a, ⟨ha, hP⟩, rfl⟩
      exact ⟨by simpa using ha, singleton_nonempty a, by simpa using hP⟩
  rw [hset, sum_map]
  simp

end General

variable {p : ℕ} [Fact p.Prime]

/-! ## Steps 1 and 3 at the N level -/

omit [Fact p.Prime] in
theorem not_big {F : Finset (Sym2 (V p)) → Prop} {B : ℕ} (hF : Fits F B) (hB : B < p ^ 2)
    {G : Finset (Sym2 (V p))} (hG : p ^ 2 ≤ G.card) : ¬ F G :=
  fun h => absurd (hF G h) (by omega)

/-- **U₂ forces A.** -/
theorem step1N {u : ZMod p} (hu : GoodMult u) {F : Finset (Sym2 (V p)) → Prop} {B : ℕ}
    (hF : Fits F B) (hB : B < p ^ 2) (h2 : NCx F (U2 p u hu.ne)) : F (Aset p) := by
  have hX := not_big hF hB (card_cross (p := p))
  have hc := h2.chi
  rw [chiN_of_no_pairs F _ h2.down (by
    intro a ha b hb hab hu'
    rw [k2_orbitals hu] at ha hb
    simp only [mem_insert, mem_singleton] at ha hb
    rcases ha with rfl | rfl <;> rcases hb with rfl | rfl
    · exact hab rfl
    · exact not_big hF hB (le_trans card_cross (card_le_card subset_union_right)) hu'
    · exact not_big hF hB (le_trans card_cross (card_le_card subset_union_left)) hu'
    · exact hab rfl)] at hc
  by_contra hA
  rw [k2_orbitals hu] at hc
  simp [filter_insert, filter_singleton, hA, hX] at hc

/-- **U₁ is overloaded** once A and M are in. -/
theorem step3N {u : ZMod p} (hu : GoodMult u) {F : Finset (Sym2 (V p)) → Prop} {B : ℕ}
    (hF : Fits F B) (hB : B < p ^ 2) (h1 : NCx F (U1 p u hu.ne)) (hA : F (Aset p))
    (hM : F (Mset p)) : False := by
  have hc := h1.chi
  rw [chiN_of_no_pairs F _ h1.down (fun a ha b hb hab => not_big hF hB (k1_big hu a ha b hb hab))]
    at hc
  have hsub : ({Aset p, Mset p} : Finset _) ⊆ (orbitals (U1 p u hu.ne)).filter (fun a => F a) := by
    intro x hx
    simp only [mem_insert, mem_singleton] at hx
    rw [mem_filter, k1_orbitals hu]
    rcases hx with rfl | rfl
    · exact ⟨by simp, hA⟩
    · exact ⟨by simp, hM⟩
  have := card_le_card hsub
  rw [card_pair A_ne_M] at this
  omega

/-! ## U₃'s difference orbitals -/

/-- The difference orbital C_δ. -/
noncomputable def C (δ : ZMod p) : Finset (Sym2 (V p)) :=
  D2.orbit2 (U3 p) s(((0 : ZMod 2), (0 : ZMod p)), (0, δ))

theorem C_eq_of {a b : ZMod 2} {x δ : ZMod p} (hδ : δ ≠ 0) :
    D2.orbit2 (U3 p) s((a, x), (b, x + δ)) = C δ := by
  have := TwoPLadder3.k3_all (p := p) (a := a) (b := b) (x := x) hδ 0 0 0
  rw [zero_add] at this
  exact (TwoPLadder3.orbit2_eq_of_mem' this).symm

theorem C_neg {δ : ZMod p} (hδ : δ ≠ 0) : C (-δ) = C δ := by
  have := TwoPLadder3.k3_all (p := p) (a := 0) (b := 0) (x := 0) hδ 0 0 (-δ)
  simp only [neg_add_cancel, zero_add] at this
  have e : s(((0 : ZMod 2), -δ), ((0 : ZMod 2), (0 : ZMod p))) = s((0, 0), (0, -δ)) := Sym2.eq_swap
  rw [e] at this
  exact TwoPLadder3.orbit2_eq_of_mem' this

/-- Every element of U₃ shifts the second coordinate by a constant. -/
theorem k3_shift (g : Perm (V p)) (hg : g ∈ U3 p) : ∃ c : ZMod p, ∀ v, (g v).2 = v.2 + c := by
  induction hg using Subgroup.closure_induction with
  | mem x hx =>
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hx
    rcases hx with rfl | rfl
    · exact ⟨1, fun v => by simp [tr]⟩
    · refine ⟨0, fun v => ?_⟩
      simp only [sw, add_zero]
      by_cases h1 : v = ((0 : ZMod 2), (0 : ZMod p))
      · rw [h1, swap_apply_left]
      · by_cases h2 : v = ((1 : ZMod 2), (0 : ZMod p))
        · rw [h2, swap_apply_right]
        · rw [swap_apply_of_ne_of_ne h1 h2]
  | one => exact ⟨0, fun v => by simp⟩
  | mul x y _ _ hx hy =>
    obtain ⟨c, hc⟩ := hx; obtain ⟨d, hd⟩ := hy
    exact ⟨d + c, fun v => by rw [Perm.mul_apply, hc, hd, add_assoc]⟩
  | inv x _ hx =>
    obtain ⟨c, hc⟩ := hx
    refine ⟨-c, fun v => ?_⟩
    have := hc (x⁻¹ v)
    rw [show x (x⁻¹ v) = v from by simp] at this
    linear_combination -this

theorem C_inj {δ δ' : ZMod p} (h : C δ' = C δ) : δ' = δ ∨ δ' = -δ := by
  have hm : s(((0 : ZMod 2), (0 : ZMod p)), (0, δ')) ∈ C δ := by
    rw [← h]; exact Upper.self_mem_orbit2 _
  obtain ⟨g, hg, hge⟩ := Upper.mem_orbit2.mp hm
  obtain ⟨c, hc⟩ := k3_shift g hg
  rw [Sym2.map_mk] at hge
  rcases Sym2.eq_iff.mp hge with ⟨h1, h2⟩ | ⟨h1, h2⟩
  · have a1 := congrArg Prod.snd h1; have a2 := congrArg Prod.snd h2
    rw [hc] at a1 a2; simp at a1 a2
    left; rw [← a2, a1, add_zero]
  · have a1 := congrArg Prod.snd h1; have a2 := congrArg Prod.snd h2
    rw [hc] at a1 a2; simp at a1 a2
    right; linear_combination a2 - a1

theorem C_mem_orbitals {δ : ZMod p} (hδ : δ ≠ 0) : C δ ∈ orbitals (U3 p) := by
  unfold C orbitals
  refine mem_image.mpr ⟨_, ?_, rfl⟩
  simp only [mem_filter, mem_univ, true_and, Sym2.mk_isDiag_iff]
  intro h; have := congrArg Prod.snd h; exact hδ this.symm

theorem C_ne_M {δ : ZMod p} : C δ ≠ Mset p := by
  intro h
  have : s(((0 : ZMod 2), (0 : ZMod p)), (0, δ)) ∈ Mset p := h ▸ Upper.self_mem_orbit2 _
  simp only [Mset, mem_filter, mem_univ, true_and] at this
  obtain ⟨u, v, huv, h1, -⟩ := this
  rcases Sym2.eq_iff.mp huv with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> exact h1 rfl

/-- **|C_δ| ≥ 4p.** -/
theorem card_C {δ : ZMod p} (hδ : δ ≠ 0) (hp2 : p ≠ 2) : 4 * p ≤ (C δ).card := by
  have hsub : (univ : Finset (ZMod 2 × ZMod 2 × ZMod p)).image
      (fun t => s((t.1, t.2.2), (t.2.1, t.2.2 + δ))) ⊆ C δ := by
    intro e he
    obtain ⟨⟨a, b, z⟩, -, rfl⟩ := mem_image.mp he
    have := TwoPLadder3.k3_all (p := p) (a := 0) (b := 0) (x := 0) hδ a b z
    rw [zero_add] at this
    exact this
  have h2δ : δ + δ ≠ 0 := by
    intro h
    have : (2 : ZMod p) * δ = 0 := by linear_combination h
    rcases mul_eq_zero.mp this with h2 | h2
    · have : ((2 : ℕ) : ZMod p) = 0 := by exact_mod_cast h2
      rw [ZMod.natCast_eq_zero_iff] at this
      exact hp2 ((Nat.prime_dvd_prime_iff_eq Fact.out Nat.prime_two).mp this)
    · exact hδ h2
  have hinj : Function.Injective (fun t : ZMod 2 × ZMod 2 × ZMod p =>
      s((t.1, t.2.2), (t.2.1, t.2.2 + δ))) := by
    rintro ⟨a, b, z⟩ ⟨a', b', z'⟩ h
    simp only at h
    rcases Sym2.eq_iff.mp h with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · simp only [Prod.mk.injEq] at h1 h2
      obtain ⟨rfl, rfl⟩ := h1; obtain ⟨rfl, -⟩ := h2; rfl
    · simp only [Prod.mk.injEq] at h1 h2
      exfalso; apply h2δ; linear_combination h2.2 - h1.2
  have := card_le_card hsub
  rw [card_image_of_injective _ hinj] at this
  simp only [card_univ, Fintype.card_prod, ZMod.card] at this
  linarith

/-- The non-M orbitals of U₃ are the C_δ. -/
theorem k3_nonM {o : Finset (Sym2 (V p))} (ho : o ∈ orbitals (U3 p)) (hM : o ≠ Mset p) :
    ∃ δ : ZMod p, δ ≠ 0 ∧ o = C δ := by
  rcases TwoPLadder3.k3_orbital_cases ho with rfl | ⟨a, b, x, δ, hδ, rfl⟩
  · exact absurd rfl hM
  · exact ⟨δ, hδ, C_eq_of hδ⟩

/-! ## The multiplier -/

/-- (e, x) ↦ (e, w·x). -/
noncomputable def mu (w : (ZMod p)ˣ) : Perm (V p) :=
  Equiv.prodCongr (Equiv.refl _) (Units.mulLeft w)

theorem mu_apply (w : (ZMod p)ˣ) (v : V p) : mu w v = (v.1, (w : ZMod p) * v.2) := rfl

theorem mu_inv (w : (ZMod p)ˣ) : (mu w)⁻¹ = mu w⁻¹ := by
  apply Equiv.ext; intro v
  apply (mu w).injective
  rw [Perm.inv_def, Equiv.apply_symm_apply, mu_apply, mu_apply]
  exact Prod.ext rfl (by simp only; rw [Units.mul_inv_cancel_left])

theorem tr_apply' (j : ZMod p) (v : V p) : tr j v = (v.1, v.2 + j) := rfl

theorem mu_conj_mem (w : (ZMod p)ˣ) {g : Perm (V p)} (hg : g ∈ U3 p) :
    mu w * g * (mu w)⁻¹ ∈ U3 p := by
  induction hg using Subgroup.closure_induction with
  | mem x hx =>
    simp only [Set.mem_insert_iff, Set.mem_singleton_iff] at hx
    rcases hx with rfl | rfl
    · have : mu w * tr 1 * (mu w)⁻¹ = tr (w : ZMod p) := by
        apply Equiv.ext; intro v
        rw [Perm.mul_apply, Perm.mul_apply, mu_inv, mu_apply, tr_apply', mu_apply, tr_apply']
        refine Prod.ext rfl ?_
        simp only
        rw [mul_add, Units.mul_inv_cancel_left, mul_one]
      rw [this]; exact tr_mem _
    · have : mu w * sw 0 * (mu w)⁻¹ = sw 0 := by
        unfold sw
        rw [← Equiv.swap_apply_apply, mu_apply, mu_apply, mul_zero]
      rw [this]; exact Subgroup.subset_closure (by simp)
  | one => simp
  | mul x y _ _ hx hy =>
    have : mu w * (x * y) * (mu w)⁻¹ = (mu w * x * (mu w)⁻¹) * (mu w * y * (mu w)⁻¹) := by group
    rw [this]; exact Subgroup.mul_mem _ hx hy
  | inv x _ hx =>
    have : mu w * x⁻¹ * (mu w)⁻¹ = (mu w * x * (mu w)⁻¹)⁻¹ := by group
    rw [this]; exact Subgroup.inv_mem _ hx

/-- **The multiplier normalises U₃.** -/
theorem mu_normalizes (w : (ZMod p)ˣ) : mu w ∈ Subgroup.normalizer ((U3 p : Set (Perm (V p)))) := by
  rw [Subgroup.mem_normalizer_iff]
  intro g
  constructor
  · exact mu_conj_mem w
  · intro h
    have := mu_conj_mem w⁻¹ h
    rw [← mu_inv, inv_inv] at this
    simpa [mul_assoc] using this

/-- **The multiplier carries C_δ to C_{wδ}.** -/
theorem img_mu_C (w : (ZMod p)ˣ) (δ : ZMod p) :
    Upper.img (mu w) (C δ) = C ((w : ZMod p) * δ) := by
  unfold C
  rw [Upper.img_orbit2 (mu_normalizes w), Sym2.map_mk, mu_apply, mu_apply]
  simp

/-! ## Indexing the C_δ by ℤ/k -/

section Index
variable (g : (ZMod p)ˣ) (k : ℕ)

/-- C at g^m. -/
noncomputable def Cpow (m : ℕ) : Finset (Sym2 (V p)) := C (((g ^ m : (ZMod p)ˣ)) : ZMod p)

theorem unit_ne_zero (x : (ZMod p)ˣ) : (x : ZMod p) ≠ 0 := x.ne_zero

theorem Cpow_mod (hk : g ^ k = -1) (m : ℕ) : Cpow g m = Cpow g (m % k) := by
  unfold Cpow
  conv_lhs => rw [← Nat.div_add_mod m k, pow_add, pow_mul, hk]
  rcases neg_one_pow_eq_or (ZMod p)ˣ (m / k) with h | h
  · rw [h, one_mul]
  · rw [h, neg_one_mul, Units.val_neg, C_neg (unit_ne_zero _)]

end Index

section Index2
variable {g : (ZMod p)ˣ} {k : ℕ} [NeZero k]

/-- The index map ℤ/k → U₃'s non-M orbitals. -/
noncomputable def φ (g : (ZMod p)ˣ) (k : ℕ) [NeZero k] (j : ZMod k) : Finset (Sym2 (V p)) :=
  Cpow g j.val

theorem φ_natCast (hk : g ^ k = -1) (m : ℕ) : φ g k (m : ZMod k) = Cpow g m := by
  unfold φ; rw [ZMod.val_natCast, ← Cpow_mod g k hk]

/-- **The multiplier acts as the shift.** -/
theorem img_mu_φ (hk : g ^ k = -1) (j : ZMod k) :
    Upper.img (mu g) (φ g k j) = φ g k (j + 1) := by
  unfold φ Cpow
  rw [img_mu_C, ← Units.val_mul, ← pow_succ']
  have : (j + 1).val = (j.val + 1) % k := by
    rw [ZMod.val_add, ZMod.val_one_eq_one_mod, Nat.add_mod_mod]
  rw [this]
  exact Cpow_mod g k hk _

theorem φ_mem (j : ZMod k) : φ g k j ∈ orbitals (U3 p) := C_mem_orbitals (unit_ne_zero _)

theorem φ_ne_M (j : ZMod k) : φ g k j ≠ Mset p := C_ne_M

theorem φ_inj (hk : g ^ k = -1) (hord : orderOf g = 2 * k) : Function.Injective (φ g k) := by
  intro i j h
  unfold φ Cpow at h
  have hi := ZMod.val_lt i
  have hj := ZMod.val_lt j
  apply ZMod.val_injective
  rcases C_inj h.symm with h1 | h1
  · -- g^j = g^i
    have : g ^ j.val = g ^ i.val := Units.ext h1
    rw [pow_eq_pow_iff_modEq, hord] at this
    have := Nat.ModEq.eq_of_lt_of_lt this (by omega) (by omega)
    exact this.symm
  · -- g^j = −g^i = g^(k + i)
    have : g ^ j.val = g ^ (k + i.val) := by
      apply Units.ext
      rw [pow_add, hk, Units.val_mul, Units.val_neg, Units.val_one, neg_one_mul]
      exact h1
    rw [pow_eq_pow_iff_modEq, hord] at this
    have := Nat.ModEq.eq_of_lt_of_lt this (by omega) (by omega)
    omega

theorem φ_surj (hk : g ^ k = -1) (hgen : ∀ x : (ZMod p)ˣ, x ∈ Subgroup.zpowers g)
    {o : Finset (Sym2 (V p))} (ho : o ∈ orbitals (U3 p)) (hM : o ≠ Mset p) :
    ∃ j : ZMod k, o = φ g k j := by
  obtain ⟨δ, hδ, rfl⟩ := k3_nonM ho hM
  obtain ⟨m, hm⟩ := (mem_powers_iff_mem_zpowers.mpr (hgen (Units.mk0 δ hδ)))
  refine ⟨(m : ZMod k), ?_⟩
  rw [φ_natCast hk]
  unfold Cpow; simp only at hm; rw [hm, Units.val_mk0]

end Index2

/-! ## The generator -/

theorem generator (hp4 : p % 4 = 3) :
    ∃ g : (ZMod p)ˣ, (∀ x, x ∈ Subgroup.zpowers g) ∧ orderOf g = 2 * ((p - 1) / 2) ∧
      g ^ ((p - 1) / 2) = -1 := by
  obtain ⟨g, hg⟩ := IsCyclic.exists_generator (α := (ZMod p)ˣ)
  have hord : orderOf g = p - 1 := by
    rw [orderOf_eq_card_of_forall_mem_zpowers hg, Nat.card_eq_fintype_card, ZMod.card_units]
  have h2k : 2 * ((p - 1) / 2) = p - 1 := by omega
  refine ⟨g, hg, by rw [hord, h2k], ?_⟩
  set k := (p - 1) / 2
  have hsq : (g ^ k) * (g ^ k) = 1 := by
    rw [← pow_add, show k + k = p - 1 by omega, ← hord, pow_orderOf_eq_one]
  have hne : g ^ k ≠ 1 := pow_ne_one_of_lt_orderOf (by omega) (by rw [hord]; omega)
  have hv : ((g ^ k : (ZMod p)ˣ) : ZMod p) * (g ^ k : (ZMod p)ˣ) = 1 := by
    rw [← Units.val_mul, hsq, Units.val_one]
  rcases mul_self_eq_one_iff.mp hv with h | h
  · exact absurd (Units.ext h) hne
  · exact Units.ext (by rw [h, Units.val_neg, Units.val_one])

/-! ## U₃ forces M, given L(k) -/

/-- **L(k).** No C_k-invariant complex on ℤ/k with faces of at most (k − 1)/2 points has χ = 1. -/
def Lk (k : ℕ) [NeZero k] : Prop :=
  ∀ 𝓕 : Finset (Finset (ZMod k)), CycGood.InvCx 𝓕 → (∀ S ∈ 𝓕, 2 * S.card + 1 ≤ k) →
    CycGood.chi 𝓕 ≠ 1

theorem biUnion_image_φ {g : (ZMod p)ˣ} {k : ℕ} [NeZero k] (T : Finset (ZMod k)) :
    (T.image (φ g k)).biUnion id = T.biUnion (φ g k) := by
  rw [image_biUnion]; rfl

/-- **U₃ forces M.** -/
theorem k3_forces_M (hp4 : p % 4 = 3) [NeZero ((p - 1) / 2)] (hL : Lk ((p - 1) / 2))
    {F : Finset (Sym2 (V p)) → Prop} {B : ℕ} (hF : Fits F B) (hB : B < p ^ 2)
    (h3 : NCx F (U3 p)) : F (Mset p) := by
  set k := (p - 1) / 2 with hkdef
  obtain ⟨g, hgen, hord, hk⟩ := generator (p := p) hp4
  have hp2 : p ≠ 2 := by omega
  by_contra hM
  have hinj := φ_inj (k := k) hk hord
  set 𝓕 : Finset (Finset (ZMod k)) :=
    (univ : Finset (Finset (ZMod k))).filter (fun T => T.Nonempty ∧ F (T.biUnion (φ g k)))
  have hsubO : ∀ T : Finset (ZMod k), T.image (φ g k) ⊆ orbitals (U3 p) := by
    intro T o ho; obtain ⟨j, -, rfl⟩ := mem_image.mp ho; exact φ_mem j
  -- face bound
  have hcard : ∀ T : Finset (ZMod k), 4 * p * T.card ≤ (T.biUnion (φ g k)).card := by
    intro T
    rw [card_biUnion]
    · rw [mul_comm, ← smul_eq_mul, ← sum_const]
      exact sum_le_sum (fun j _ => card_C (unit_ne_zero _) hp2)
    · intro i _ j _ hij
      exact Upper.orbitals_disj (φ_mem i) (φ_mem j) (fun h => hij (hinj h))
  have hbound : ∀ T ∈ 𝓕, 2 * T.card + 1 ≤ k := by
    intro T hT
    obtain ⟨-, hFT⟩ := (mem_filter.mp hT).2
    have h1 := hF _ hFT
    have h2 := hcard T
    have hlt : 4 * p * T.card < p * p := by rw [← sq]; omega
    have : 4 * T.card < p := by
      by_contra hc; push Not at hc
      have : p * p ≤ 4 * p * T.card := by nlinarith
      omega
    omega
  have hInv : CycGood.InvCx 𝓕 := by
    refine ⟨fun T hT => (mem_filter.mp hT).2.1, ?_, ?_, ?_⟩
    · intro T hT T' hT' hne
      obtain ⟨hTne, hFT⟩ := (mem_filter.mp hT).2
      refine mem_filter.mpr ⟨mem_univ _, hne, ?_⟩
      have := h3.down (T.image (φ g k)) (hsubO T) (T'.image (φ g k)) (image_subset_image hT')
        (hne.image _) (by rw [biUnion_image_φ]; exact hFT)
      rwa [biUnion_image_φ] at this
    · intro T hT
      obtain ⟨hTne, hFT⟩ := (mem_filter.mp hT).2
      refine mem_filter.mpr ⟨mem_univ _, hTne.image _, ?_⟩
      have := h3.inv (mu g) (mu_normalizes g) (T.image (φ g k)) (hsubO T)
        (by rw [biUnion_image_φ]; exact hFT)
      rw [biUnion_image_φ] at this
      have e : (T.biUnion (φ g k)).image (Sym2.map (mu g)) = (CycGood.sh 1 T).biUnion (φ g k) := by
        rw [biUnion_image, CycGood.sh, image_biUnion]
        refine biUnion_congr rfl (fun j _ => ?_)
        exact img_mu_φ hk j
      rwa [e] at this
    · intro hu
      have := hbound _ hu
      rw [card_univ, ZMod.card] at this
      omega
  -- χ transports
  have hchi : chiN F (U3 p) = CycGood.chi 𝓕 := by
    unfold chiN CycGood.chi
    have hset : (orbitals (U3 p)).powerset.filter (fun S => S.Nonempty ∧ F (S.biUnion id)) =
        𝓕.image (fun T => T.image (φ g k)) := by
      ext S
      simp only [mem_filter, mem_powerset, mem_image, mem_univ, true_and, 𝓕]
      constructor
      · rintro ⟨hS, hSne, hFS⟩
        have hnoM : Mset p ∉ S := by
          intro hMS
          apply hM
          have := h3.down S hS {Mset p} (singleton_subset_iff.mpr hMS) (singleton_nonempty _) hFS
          simpa using this
        refine ⟨univ.filter (fun j => φ g k j ∈ S), ⟨?_, ?_⟩, ?_⟩
        · obtain ⟨o, ho⟩ := hSne
          obtain ⟨j, rfl⟩ := φ_surj hk hgen (hS ho) (fun h => hnoM (h ▸ ho))
          exact ⟨j, by simpa using ho⟩
        · have e : (univ.filter (fun j => φ g k j ∈ S)).image (φ g k) = S := by
            ext o; simp only [mem_image, mem_filter, mem_univ, true_and]
            constructor
            · rintro ⟨j, hj, rfl⟩; exact hj
            · intro ho
              obtain ⟨j, rfl⟩ := φ_surj hk hgen (hS ho) (fun h => hnoM (h ▸ ho))
              exact ⟨j, ho, rfl⟩
          rw [← biUnion_image_φ, e]; exact hFS
        · ext o; simp only [mem_image, mem_filter, mem_univ, true_and]
          constructor
          · rintro ⟨j, hj, rfl⟩; exact hj
          · intro ho
            obtain ⟨j, rfl⟩ := φ_surj hk hgen (hS ho) (fun h => hnoM (h ▸ ho))
            exact ⟨j, ho, rfl⟩
      · rintro ⟨T, ⟨hTne, hFT⟩, rfl⟩
        exact ⟨hsubO T, hTne.image _, by rw [biUnion_image_φ]; exact hFT⟩
    rw [hset, sum_image (fun T _ T' _ h => image_injective hinj h)]
    refine sum_congr rfl (fun T _ => ?_)
    rw [card_image_of_injective _ hinj]
  have := hL 𝓕 hInv hbound
  rw [← hchi, h3.chi] at this
  exact this rfl

/-! ## The Proposition -/

/-- **The N-level Proposition at 2p, "if" direction.** For p ≡ 3 (mod 4) and k = (p − 1)/2, if
L(k) holds then no N-level system on U₁, U₂, U₃ fits a budget below p². -/
theorem nlevel_if (hp4 : p % 4 = 3) [NeZero ((p - 1) / 2)] (hL : Lk ((p - 1) / 2))
    {u : ZMod p} (hu : GoodMult u) {F : Finset (Sym2 (V p)) → Prop} {B : ℕ} (hF : Fits F B)
    (hB : B < p ^ 2) (h1 : NCx F (U1 p u hu.ne)) (h2 : NCx F (U2 p u hu.ne))
    (h3 : NCx F (U3 p)) : False :=
  step3N hu hF hB h1 (step1N hu hF hB h2) (k3_forces_M hp4 hL hF hB h3)

/-- **Unconditional at prime-power k**, by `TwoPLk.Lk_primePower`. -/
theorem nlevel_primePower (hp4 : p % 4 = 3) [NeZero ((p - 1) / 2)] {ℓ a : ℕ} [Fact ℓ.Prime]
    (hk : (p - 1) / 2 = ℓ ^ a) {u : ZMod p} (hu : GoodMult u) {F : Finset (Sym2 (V p)) → Prop}
    {B : ℕ} (hF : Fits F B) (hB : B < p ^ 2) (h1 : NCx F (U1 p u hu.ne))
    (h2 : NCx F (U2 p u hu.ne)) (h3 : NCx F (U3 p)) : False :=
  nlevel_if hp4 (fun _ hI _ => TwoPLk.Lk_primePower hk hI) hu hF hB h1 h2 h3

end TwoPNLevel
