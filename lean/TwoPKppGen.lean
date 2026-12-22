import TwoPKpp

/-!
# Sub(K_{p,p}) at every group with a 2p-cycle and a normal prime-power subgroup

burnside-ring-view §7.5, "Where it stops". Vertices ℤ/2p, with the 2p-cycle as x ↦ x + 1.
Sub(K_{p,p}) is "has a balanced proper 2-colouring". A K-orbital containing an edge of even
distance d contains the closed walk x, x + d, …, x + p·d = x of odd length p, so the fixed complex
is the full simplex on the all-odd orbitals, and χ = 1 once one exists. One exists when K is
abelian (the distance-1 orbital), or has a nontrivial normal q-subgroup N: N's orbit of 0 is
an additive subgroup of ℤ/2p of q-power order, so {0, p} or the evens, and the orbital of
{0, p} or of {0, 1} is all-odd.
-/

set_option linter.unusedSectionVars false

namespace TwoPKppGen
open Finset Equiv Classical Evasive

variable {p : ℕ} [hp : Fact p.Prime]

instance : NeZero (2 * p) := ⟨by have := hp.out.pos; omega⟩

/-- The parity of a residue mod 2p. -/
noncomputable def par : ZMod (2 * p) →+* ZMod 2 := ZMod.castHom (dvd_mul_right 2 p) (ZMod 2)

theorem par_natCast (n : ℕ) : par (n : ZMod (2 * p)) = (n : ZMod 2) := map_natCast _ n

theorem two_ne_one : (0 : ZMod 2) ≠ 1 := by decide

theorem ne_add_one (x y : ZMod 2) (h : x ≠ y) : y = x + 1 := by revert x y; decide

theorem par_zero_or_one (z : ZMod 2) : z = 0 ∨ z = 1 := by revert z; decide

/-- Half the residues are even. -/
theorem card_even : (univ.filter (fun x : ZMod (2 * p) => par x = 0)).card = p := by
  have hbij : (univ.filter (fun x : ZMod (2 * p) => par x = 0)).card =
      (univ.filter (fun x : ZMod (2 * p) => par x = 1)).card := by
    apply card_bij (fun x _ => x + 1)
    · intro a ha; simp only [mem_filter, mem_univ, true_and] at ha ⊢; rw [map_add, ha, map_one, zero_add]
    · intro a _ b _ h; exact add_right_cancel h
    · intro b hb
      refine ⟨b - 1, ?_, by ring⟩
      simp only [mem_filter, mem_univ, true_and] at hb ⊢
      rw [map_sub, hb, map_one, sub_self]
  have htot := card_filter_add_card_filter_not (s := (univ : Finset (ZMod (2 * p))))
    (fun x => par x = 0)
  have hnot : (univ.filter (fun x : ZMod (2 * p) => ¬ par x = 0)) =
      univ.filter (fun x : ZMod (2 * p) => par x = 1) := by
    ext x; simp only [mem_filter, mem_univ, true_and]
    rcases par_zero_or_one (par x) with h | h <;> simp [h]
  rw [hnot, card_univ, ZMod.card] at htot
  omega

/-- **Sub(K_{p,p})** on ℤ/2p: graphs with a balanced proper 2-colouring. -/
noncomputable def bipP (p : ℕ) [Fact p.Prime] : DownProp (ZMod (2 * p)) where
  mem G := ∃ f : ZMod (2 * p) → ZMod 2, (univ.filter (fun x => f x = 0)).card = p ∧
    ∀ x y, s(x, y) ∈ G → f x ≠ f y
  down G H := by
    rintro ⟨f, hc, hf⟩ hHG
    exact ⟨f, hc, fun x y h => hf x y (hHG h)⟩
  inv σ G := by
    rintro ⟨f, hc, hf⟩
    refine ⟨fun x => f (σ.symm x), ?_, fun x y h => ?_⟩
    · refine Eq.trans ?_ hc
      apply card_bij (fun x _ => σ.symm x)
      · intro a ha; simpa using ha
      · intro a _ b _ h; exact σ.symm.injective h
      · intro b hb; exact ⟨σ b, by simpa using hb, by simp⟩
    · obtain ⟨e, he, hxy⟩ := mem_image.mp h
      induction e using Sym2.ind with
      | mk a b =>
        simp only [Sym2.map_mk] at hxy
        rcases Sym2.eq_iff.mp hxy with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
        · simpa using hf a b he
        · simpa using (hf a b he).symm
  empty := ⟨par, card_even, by simp⟩
  full := by
    rintro ⟨f, -, hf⟩
    have h2 : 2 < 2 * p := by have := (Fact.out : p.Prime).two_le; omega
    have hne : ∀ a b : ℕ, a < b → b < 2 * p → s((a : ZMod (2 * p)), (b : ZMod (2 * p))) ∈
        (univ : Finset (Sym2 (ZMod (2 * p)))).filter (fun e => ¬ e.IsDiag) := by
      intro a b hab hb
      simp only [mem_filter, mem_univ, true_and, Sym2.mk_isDiag_iff]
      intro h
      have := congrArg ZMod.val h
      rw [ZMod.val_natCast_of_lt (by omega), ZMod.val_natCast_of_lt hb] at this; omega
    have h01 := hf _ _ (hne 0 1 (by omega) (by omega))
    have h12 := hf _ _ (hne 1 2 (by omega) h2)
    have h02 := hf _ _ (hne 0 2 (by omega) h2)
    have e1 := ne_add_one _ _ h01; have e2 := ne_add_one _ _ h12
    apply h02; rw [e2, e1, add_assoc, show (1 : ZMod 2) + 1 = 0 from rfl, add_zero]

theorem mem_orbit2 {Γ : Subgroup (Perm (ZMod (2 * p)))} {e x : Sym2 (ZMod (2 * p))} :
    x ∈ D2.orbit2 Γ e ↔ ∃ g ∈ Γ, Sym2.map g e = x := by
  unfold D2.orbit2; simp [mem_image]

/-- Translation by t. -/
def tr (t : ZMod (2 * p)) : Perm (ZMod (2 * p)) := Equiv.addRight t

theorem tr_mem {K : Subgroup (Perm (ZMod (2 * p)))} (hc : tr 1 ∈ K) (t : ZMod (2 * p)) :
    tr t ∈ K := by
  have : ∀ n : ℕ, tr (n : ZMod (2 * p)) ∈ K := by
    intro n; induction n with
    | zero =>
      convert K.one_mem using 1; ext x; simp [tr]
    | succ n ih =>
      convert K.mul_mem hc ih using 1; ext x; simp [tr]
  simpa using this t.val

/-- Orbitals of a group containing the translations are translation-invariant. -/
theorem orb_tr {K : Subgroup (Perm (ZMod (2 * p)))} (hc : tr 1 ∈ K) {o : Finset (Sym2 (ZMod (2 * p)))}
    (ho : o ∈ orbitals K) {x y : ZMod (2 * p)} (h : s(x, y) ∈ o) (t : ZMod (2 * p)) :
    s(x + t, y + t) ∈ o := by
  obtain ⟨e, -, rfl⟩ := mem_image.mp ho
  obtain ⟨g, hg, hge⟩ := mem_orbit2.mp h
  refine mem_orbit2.mpr ⟨tr t * g, K.mul_mem (tr_mem hc t) hg, ?_⟩
  rw [Perm.coe_mul, ← Sym2.map_map, hge]; rfl

theorem p_mul_even {d : ZMod (2 * p)} (hd : par d = 0) : (p : ZMod (2 * p)) * d = 0 := by
  have hval : d = ((d.val : ℕ) : ZMod (2 * p)) := by simp
  rw [hval, par_natCast, ZMod.natCast_eq_zero_iff] at hd
  obtain ⟨j, hj⟩ := hd
  rw [hval, hj]; push_cast
  rw [show (p : ZMod (2 * p)) * (2 * j) = ((2 * p : ℕ) : ZMod (2 * p)) * j by push_cast; ring,
    ZMod.natCast_self, zero_mul]

/-- **An odd closed walk is not 2-colourable.** -/
theorem walk_not (hodd : p % 2 = 1) {G : Finset (Sym2 (ZMod (2 * p)))} {x d : ZMod (2 * p)}
    (hd : par d = 0) (hw : ∀ k : ℕ, s(x + k * d, x + (k + 1) * d) ∈ G) : ¬ (bipP p).mem G := by
  rintro ⟨f, -, hf⟩
  have hk : ∀ k : ℕ, f (x + k * d) = f x + k := by
    intro k; induction k with
    | zero => simp
    | succ k ih =>
      have := ne_add_one _ _ (hf _ _ (hw k))
      push_cast; rw [this, ih]; ring
  have := hk p
  rw [p_mul_even hd, add_zero] at this
  have h2 : ((p : ℕ) : ZMod 2) = 1 := by rw [← ZMod.natCast_mod, hodd]; rfl
  rw [h2] at this
  exact two_ne_one (by linear_combination this)

/-- An orbital with an edge of even distance lies in no 2-colourable union. -/
theorem even_edge_not (hodd : p % 2 = 1) {K : Subgroup (Perm (ZMod (2 * p)))} (hc : tr 1 ∈ K)
    {o G : Finset (Sym2 (ZMod (2 * p)))} (ho : o ∈ orbitals K) (hoG : o ⊆ G) {x y : ZMod (2 * p)}
    (h : s(x, y) ∈ o) (hxy : par x = par y) : ¬ (bipP p).mem G := by
  refine walk_not hodd (d := y - x) (x := x) (by rw [map_sub, hxy, sub_self]) (fun k => hoG ?_)
  have := orb_tr hc ho h (k * (y - x))
  convert this using 2; ring

/-- **The fixed complex is the simplex on the all-odd orbitals**, so χ = 1 once one exists. -/
theorem chi_one_of_odd (hodd : p % 2 = 1) {K : Subgroup (Perm (ZMod (2 * p)))} (hc : tr 1 ∈ K)
    {e : Sym2 (ZMod (2 * p))} (he : ¬ e.IsDiag)
    (hoe : ∀ x y, s(x, y) ∈ D2.orbit2 K e → par x ≠ par y) : chiFix (bipP p) K = 1 := by
  set T := (orbitals K).filter (fun o => ∀ x y, s(x, y) ∈ o → par x ≠ par y)
  have heo : D2.orbit2 K e ∈ orbitals K :=
    mem_image.mpr ⟨e, mem_filter.mpr ⟨mem_univ _, he⟩, rfl⟩
  refine TwoPKpp.chiFix_simplex _ _ (T := T) (filter_subset _ _) ⟨D2.orbit2 K e, mem_filter.mpr ⟨heo, hoe⟩⟩
    (fun S hS hSne => ⟨fun hP o ho => ?_, fun hST => ?_⟩)
  · refine mem_filter.mpr ⟨hS ho, fun x y hxy hpar => ?_⟩
    exact even_edge_not hodd hc (hS ho) (fun f hf => mem_biUnion.mpr ⟨o, ho, hf⟩) hxy hpar hP
  · refine ⟨par, card_even, fun x y hxy => ?_⟩
    obtain ⟨o, ho, hxo⟩ := mem_biUnion.mp hxy
    exact (mem_filter.mp (hST ho)).2 x y hxo

instance one_lt : Fact (1 < 2 * p) := ⟨by have := hp.out.two_le; omega⟩

theorem par_add_one (a : ZMod (2 * p)) : par (a + 1) ≠ par a := by
  rw [map_add, map_one]; intro h
  exact two_ne_one (by linear_combination -h)

theorem sym2_cases {a b x y : ZMod (2 * p)} (h : s(a, b) = s(x, y)) :
    (x = a ∧ y = b) ∨ (x = b ∧ y = a) := by
  rcases Sym2.eq_iff.mp h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ <;> simp

theorem par_ne_of {a b x y : ZMod (2 * p)} (h : s(a, b) = s(x, y)) (hab : par a ≠ par b) :
    par x ≠ par y := by
  rcases sym2_cases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩
  · exact hab
  · exact fun h => hab h.symm

/-- **Abelian case**: the distance-1 orbital is all-odd. -/
theorem chi_abelian (hodd : p % 2 = 1) {K : Subgroup (Perm (ZMod (2 * p)))} (hc : tr 1 ∈ K)
    (hab : ∀ g ∈ K, ∀ h ∈ K, g * h = h * g) : chiFix (bipP p) K = 1 := by
  refine chi_one_of_odd hodd hc (e := s(0, 1)) (by simp) (fun x y hxy => ?_)
  obtain ⟨g, hg, hge⟩ := mem_orbit2.mp hxy
  have h1 : g 1 = g 0 + 1 := by
    have := congrArg (fun σ : Perm (ZMod (2 * p)) => σ 0) (hab g hg (tr 1) hc)
    simpa [tr] using this
  rw [Sym2.map_mk, h1] at hge
  exact par_ne_of hge (fun h => par_add_one _ h.symm)

section Normal

variable {N : Subgroup (Perm (ZMod (2 * p)))}

/-- N's orbit of x. -/
noncomputable def B (N : Subgroup (Perm (ZMod (2 * p)))) (x : ZMod (2 * p)) :
    Finset (ZMod (2 * p)) := univ.filter (fun y => ∃ n ∈ N, n x = y)

theorem mem_B {x y : ZMod (2 * p)} : y ∈ B N x ↔ ∃ n ∈ N, n x = y := by simp [B]

theorem B_self (x : ZMod (2 * p)) : x ∈ B N x := mem_B.mpr ⟨1, N.one_mem, rfl⟩

theorem B_symm {x y : ZMod (2 * p)} (h : y ∈ B N x) : x ∈ B N y := by
  obtain ⟨n, hn, rfl⟩ := mem_B.mp h
  exact mem_B.mpr ⟨n⁻¹, N.inv_mem hn, by simp⟩

theorem B_trans {x y z : ZMod (2 * p)} (h1 : y ∈ B N x) (h2 : z ∈ B N y) : z ∈ B N x := by
  obtain ⟨n, hn, rfl⟩ := mem_B.mp h1
  obtain ⟨m, hm, rfl⟩ := mem_B.mp h2
  exact mem_B.mpr ⟨m * n, N.mul_mem hm hn, rfl⟩

variable {K : Subgroup (Perm (ZMod (2 * p)))}

theorem B_img (hnorm : ∀ g ∈ K, ∀ n ∈ N, g * n * g⁻¹ ∈ N) {g : Perm (ZMod (2 * p))} (hg : g ∈ K)
    {x y : ZMod (2 * p)} (h : y ∈ B N x) : g y ∈ B N (g x) := by
  obtain ⟨n, hn, rfl⟩ := mem_B.mp h
  exact mem_B.mpr ⟨g * n * g⁻¹, hnorm g hg n hn, by simp [Perm.mul_apply]⟩

theorem B_tr (hc : tr 1 ∈ K) (hnorm : ∀ g ∈ K, ∀ n ∈ N, g * n * g⁻¹ ∈ N) {x y : ZMod (2 * p)}
    (h : y ∈ B N x) (t : ZMod (2 * p)) : y + t ∈ B N (x + t) :=
  B_img hnorm (tr_mem hc t) h

theorem B0_add (hc : tr 1 ∈ K) (hnorm : ∀ g ∈ K, ∀ n ∈ N, g * n * g⁻¹ ∈ N) {a b : ZMod (2 * p)}
    (ha : a ∈ B N 0) (hb : b ∈ B N 0) : a + b ∈ B N 0 := by
  have := B_tr hc hnorm hb a
  rw [zero_add, add_comm] at this
  exact B_trans ha this

theorem B0_neg (hc : tr 1 ∈ K) (hnorm : ∀ g ∈ K, ∀ n ∈ N, g * n * g⁻¹ ∈ N) {a : ZMod (2 * p)}
    (ha : a ∈ B N 0) : -a ∈ B N 0 := by
  have := B_tr hc hnorm (B_symm ha) (-a)
  rwa [zero_add, add_neg_cancel] at this

/-- N's orbit of 0, as an additive subgroup of ℤ/2p. -/
noncomputable def H (hc : tr 1 ∈ K) (hnorm : ∀ g ∈ K, ∀ n ∈ N, g * n * g⁻¹ ∈ N) :
    AddSubgroup (ZMod (2 * p)) where
  carrier := ↑(B N 0)
  add_mem' ha hb := B0_add hc hnorm ha hb
  zero_mem' := B_self 0
  neg_mem' ha := B0_neg hc hnorm ha

theorem card_H (hc : tr 1 ∈ K) (hnorm : ∀ g ∈ K, ∀ n ∈ N, g * n * g⁻¹ ∈ N) :
    Nat.card (H hc hnorm) = (B N 0).card := by
  have : Nat.card (H hc hnorm) = Nat.card (↑(B N 0) : Set (ZMod (2 * p))) := rfl
  rw [this, Nat.card_coe_set_eq, Set.ncard_coe_finset]

theorem B0_dvd (hc : tr 1 ∈ K) (hnorm : ∀ g ∈ K, ∀ n ∈ N, g * n * g⁻¹ ∈ N) :
    (B N 0).card ∣ 2 * p := by
  have := AddSubgroup.card_addSubgroup_dvd_card (H hc hnorm)
  rwa [card_H, Nat.card_zmod] at this

theorem B0_nsmul (hc : tr 1 ∈ K) (hnorm : ∀ g ∈ K, ∀ n ∈ N, g * n * g⁻¹ ∈ N) {b : ZMod (2 * p)}
    (hb : b ∈ B N 0) : ((B N 0).card : ZMod (2 * p)) * b = 0 := by
  have := congrArg Subtype.val
    (card_nsmul_eq_zero' (G := H hc hnorm) (x := (⟨b, hb⟩ : H hc hnorm)))
  rw [card_H] at this
  simpa [nsmul_eq_mul] using this

theorem B0_card_pow {q : ℕ} (hq : q.Prime) (hpN : IsPGroup q N) :
    ∃ k : ℕ, (B N 0).card = q ^ k := by
  have := Fact.mk hq
  have hset : MulAction.orbit N (0 : ZMod (2 * p)) = ↑(B N 0) := by
    ext y
    simp only [MulAction.mem_orbit_iff, coe_filter, mem_univ, true_and, Set.mem_ofPred_eq, B,
      Subtype.exists, exists_prop, Subgroup.mk_smul, Perm.smul_def]
  obtain ⟨k, hk⟩ := hpN.card_orbit (0 : ZMod (2 * p))
  refine ⟨k, ?_⟩
  rw [← hk, hset, Nat.card_coe_set_eq, Set.ncard_coe_finset]

theorem two_le_B0 (hc : tr 1 ∈ K) (hnorm : ∀ g ∈ K, ∀ n ∈ N, g * n * g⁻¹ ∈ N) (hN : N ≠ ⊥) :
    ∃ b ∈ B N 0, b ≠ 0 := by
  obtain ⟨⟨n, hn⟩, hn1⟩ := (Subgroup.ne_bot_iff_exists_ne_one).mp hN
  have hn1' : n ≠ 1 := fun h => hn1 (Subtype.ext h)
  obtain ⟨x, hx⟩ : ∃ x, n x ≠ x := by
    by_contra hall; push Not at hall; exact hn1' (Equiv.ext hall)
  have := B_tr hc hnorm (mem_B.mpr ⟨n, hn, rfl⟩ : n x ∈ B N x) (-x)
  rw [add_neg_cancel] at this
  exact ⟨_, this, fun h => hx (by linear_combination h)⟩

theorem two_or_p (hodd : p % 2 = 1) {q k : ℕ} (hq : q.Prime) (hdvd : q ^ k ∣ 2 * p)
    (h2 : 2 ≤ q ^ k) : q ^ k = 2 ∨ q ^ k = p := by
  have hpp := hp.out
  obtain ⟨a, b, ha, hb, hab⟩ := Nat.dvd_mul.mp hdvd
  rcases (Nat.dvd_prime Nat.prime_two).mp ha with ha' | ha' <;>
    rcases (Nat.dvd_prime hpp).mp hb with hb' | hb' <;> subst ha' <;> rw [hb'] at hab
  · omega
  · right; omega
  · left; omega
  · exfalso
    have hk : k ≠ 0 := by rintro rfl; simp at h2
    have h2q : 2 ∣ q ^ k := ⟨p, hab.symm⟩
    have hpq : p ∣ q ^ k := ⟨2, by rw [← hab]; ring⟩
    have e2 := (Nat.prime_dvd_prime_iff_eq Nat.prime_two hq).mp (Nat.prime_two.dvd_of_dvd_pow h2q)
    have ep := (Nat.prime_dvd_prime_iff_eq hpp hq).mp (hpp.dvd_of_dvd_pow hpq)
    omega

theorem p_ne_zero' : (p : ZMod (2 * p)) ≠ 0 := by
  rw [Ne, ZMod.natCast_eq_zero_iff]
  intro h; have := Nat.le_of_dvd hp.out.pos h; have := hp.out.pos; omega

theorem eq_p_of_two_mul {b : ZMod (2 * p)} (h : 2 * b = 0) (hb : b ≠ 0) : b = p := by
  have hval : b = ((b.val : ℕ) : ZMod (2 * p)) := by simp
  rw [hval] at h hb ⊢
  have h' : ((2 * b.val : ℕ) : ZMod (2 * p)) = 0 := by push_cast; exact h
  rw [ZMod.natCast_eq_zero_iff] at h'
  have hlt := ZMod.val_lt b
  have hne : b.val ≠ 0 := fun h0 => hb (by rw [h0]; simp)
  obtain ⟨j, hj⟩ := h'
  have hbj : b.val = p * j := by
    have : 2 * b.val = 2 * (p * j) := by rw [hj]; ring
    omega
  have hj1 : j = 1 := by
    rcases j with _ | _ | j
    · rw [mul_zero] at hbj; exact absurd hbj hne
    · rfl
    · exfalso; rw [hbj] at hlt; nlinarith
  rw [hbj, hj1, mul_one]

theorem par_of_p_mul {b : ZMod (2 * p)} (h : (p : ZMod (2 * p)) * b = 0) : par b = 0 := by
  have hval : b = ((b.val : ℕ) : ZMod (2 * p)) := by simp
  rw [hval] at h ⊢
  have h' : ((p * b.val : ℕ) : ZMod (2 * p)) = 0 := by push_cast; exact h
  rw [ZMod.natCast_eq_zero_iff] at h'
  rw [par_natCast, ZMod.natCast_eq_zero_iff]
  exact (Nat.mul_dvd_mul_iff_right hp.out.pos).mp (by rw [mul_comm p] at h'; exact h')

/-- **Normal prime-power case.** If some nontrivial q-group N is normalised by K, an all-odd
orbital exists: N's orbit of 0 is {0, p} or the evens. -/
theorem chi_normal (hodd : p % 2 = 1) {K : Subgroup (Perm (ZMod (2 * p)))} (hc : tr 1 ∈ K)
    {N : Subgroup (Perm (ZMod (2 * p)))} (hnorm : ∀ g ∈ K, ∀ n ∈ N, g * n * g⁻¹ ∈ N)
    (hN : N ≠ ⊥) {q : ℕ} (hq : q.Prime) (hpN : IsPGroup q N) : chiFix (bipP p) K = 1 := by
  obtain ⟨k, hk⟩ := B0_card_pow hq hpN
  obtain ⟨b, hb, hb0⟩ := two_le_B0 hc hnorm hN
  have h2 : 2 ≤ (B N 0).card := by
    have := card_le_card (insert_subset (B_self 0) (singleton_subset_iff.mpr hb))
    rwa [card_pair hb0.symm] at this
  have hdvd := B0_dvd hc hnorm
  rw [hk] at h2 hdvd
  rcases two_or_p hodd hq hdvd h2 with hs | hs <;> rw [← hk] at hs
  · -- blocks {x, x + p}
    have hall : ∀ c ∈ B N 0, c ≠ 0 → c = p := fun c hc' hc0 =>
      eq_p_of_two_mul (by have := B0_nsmul hc hnorm hc'; rw [hs] at this; exact_mod_cast this) hc0
    have hpB : (p : ZMod (2 * p)) ∈ B N 0 := hall b hb hb0 ▸ hb
    refine chi_one_of_odd hodd hc (e := s(0, (p : ZMod (2 * p))))
      (by simpa using p_ne_zero'.symm) (fun x y hxy => ?_)
    obtain ⟨g, hg, hge⟩ := mem_orbit2.mp hxy
    rw [Sym2.map_mk] at hge
    refine par_ne_of hge ?_
    have hm := B_tr hc hnorm (B_img hnorm hg hpB) (-(g 0))
    rw [add_neg_cancel] at hm
    have hne : g p + -g 0 ≠ 0 := by
      intro h0
      have : g p = g 0 := by linear_combination h0
      exact p_ne_zero' (g.injective this)
    have hgp : g p = g 0 + p := by linear_combination hall _ hm hne
    rw [hgp, map_add, par_natCast]
    have h2' : ((p : ℕ) : ZMod 2) = 1 := by rw [← ZMod.natCast_mod, hodd]; rfl
    rw [h2']; intro h; exact two_ne_one (by linear_combination h)
  · -- blocks: the parity classes
    have hsub : B N 0 ⊆ univ.filter (fun x : ZMod (2 * p) => par x = 0) := by
      intro c hc'
      have := B0_nsmul hc hnorm hc'
      rw [hs] at this
      exact mem_filter.mpr ⟨mem_univ _, par_of_p_mul this⟩
    have heq : B N 0 = univ.filter (fun x : ZMod (2 * p) => par x = 0) :=
      eq_of_subset_of_card_le hsub (by rw [card_even, hs])
    refine chi_one_of_odd hodd hc (e := s(0, 1)) (by simp) (fun x y hxy => ?_)
    obtain ⟨g, hg, hge⟩ := mem_orbit2.mp hxy
    rw [Sym2.map_mk] at hge
    refine par_ne_of hge (fun hpar => ?_)
    have hd : g 1 - g 0 ∈ B N 0 := by
      rw [heq]; exact mem_filter.mpr ⟨mem_univ _, by rw [map_sub, hpar, sub_self]⟩
    have h1 := B_tr hc hnorm hd (g 0)
    rw [zero_add, sub_add_cancel] at h1
    have h1' := B_img hnorm (K.inv_mem hg) h1
    rw [show g⁻¹ (g 1) = 1 by simp, show g⁻¹ (g 0) = 0 by simp] at h1'
    rw [heq] at h1'
    have := (mem_filter.mp h1').2
    rw [map_one] at this
    exact two_ne_one this.symm

end Normal

/-- **e_max = p².** -/
theorem bipP_card {G : Finset (Sym2 (ZMod (2 * p)))} (h : (bipP p).mem G) : G.card ≤ p ^ 2 := by
  obtain ⟨f, hc, hf⟩ := h
  set E0 := univ.filter (fun x : ZMod (2 * p) => f x = 0)
  set E1 := univ.filter (fun x : ZMod (2 * p) => ¬ f x = 0)
  have hE1 : E1.card = p := by
    have := card_filter_add_card_filter_not (s := (univ : Finset (ZMod (2 * p))))
      (fun x => f x = 0)
    rw [card_univ, ZMod.card] at this
    change E0.card + E1.card = 2 * p at this; omega
  have hsub : G ⊆ (E0 ×ˢ E1).image (fun ab => s(ab.1, ab.2)) := by
    intro e he
    induction e using Sym2.ind with
    | mk x y =>
      have hxy := hf x y he
      rcases par_zero_or_one (f x) with h0 | h0
      · refine mem_image.mpr ⟨(x, y), mem_product.mpr ⟨by simp [E0, h0], ?_⟩, rfl⟩
        simp only [E1, mem_filter, mem_univ, true_and]; rw [← h0]; exact fun h => hxy h.symm
      · have hy : f y = 0 := by
          have := ne_add_one _ _ hxy; rw [this, h0]; rfl
        refine mem_image.mpr ⟨(y, x), mem_product.mpr ⟨by simp [E0, hy], ?_⟩, Sym2.eq_swap⟩
        simp only [E1, mem_filter, mem_univ, true_and]; rw [h0]; decide
  calc G.card ≤ _ := card_le_card hsub
    _ ≤ (E0 ×ˢ E1).card := card_image_le
    _ = p ^ 2 := by rw [card_product, hc, hE1, sq]

/-- **The Proposition** (burnside-ring-view §7.5). Let K ≤ Sym(ℤ/2p) contain the 2p-cycle
x ↦ x + 1 and normalise a q-group N with K/N abelian (commutators of K lie in N); in
particular any K with a normal q-subgroup and cyclic quotient. Then Sub(K_{p,p}), with
e_max = p², meets χ = 1 at K. -/
theorem kpp_general (hodd : p % 2 = 1) {K N : Subgroup (Perm (ZMod (2 * p)))} (hc : tr 1 ∈ K)
    (hnorm : ∀ g ∈ K, ∀ n ∈ N, g * n * g⁻¹ ∈ N)
    (hcomm : ∀ g ∈ K, ∀ h ∈ K, g * h * g⁻¹ * h⁻¹ ∈ N) {q : ℕ} (hq : q.Prime)
    (hpN : IsPGroup q N) :
    (∀ G, (bipP p).mem G → G.card ≤ p ^ 2) ∧ chiFix (bipP p) K = 1 := by
  refine ⟨fun _ h => bipP_card h, ?_⟩
  by_cases hN : N = ⊥
  · refine chi_abelian hodd hc (fun g hg h hh => ?_)
    have := hcomm g hg h hh
    rw [hN, Subgroup.mem_bot] at this
    calc g * h = g * h * g⁻¹ * h⁻¹ * (h * g) := by group
      _ = h * g := by rw [this, one_mul]
  · exact chi_normal hodd hc hnorm hN hq hpN

end TwoPKppGen
