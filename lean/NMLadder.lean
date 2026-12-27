import Mathlib

/-!
# The non-monotone metaproperty ladder: structural core (`rv-mismatched-endpoints.md`)

Graphs on a finite vertex type V are finsets of edges (`Edge V`, the non-diagonal unordered pairs),
with Perm V acting pointwise. A graph property is a predicate on graphs, invariant under Perm V.

* `fixed_congr`: for a p-group H and an H-invariant property P,
  Σ_{P x} (−1)^{|x|} ≡ Σ_{P x, x H-fixed} (−1)^{|x|} (mod p). So **exact balance sits on top of
  every p-group rung** (`congr_of_balanced`).
* `HypRV`: the one input, kept abstract as for `Evasive.HypKSSOliver`: a non-evasive property is
  balanced (Rivest–Vuillemin's observation). Decision trees are not formalised.
-/

open Equiv Finset Classical

namespace NMLadder

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- Edges: unordered pairs of distinct vertices. -/
abbrev Edge (V : Type*) := {e : Sym2 V // ¬ e.IsDiag}

instance : MulAction (Perm V) (Edge V) where
  smul σ e := ⟨Sym2.map σ e.1, by rw [Sym2.isDiag_map σ.injective]; exact e.2⟩
  one_smul e := Subtype.ext (by show Sym2.map (⇑(1 : Perm V)) e.1 = e.1; simp)
  mul_smul σ τ e := Subtype.ext (by
    show Sym2.map (σ * τ) e.1 = Sym2.map σ (Sym2.map τ e.1)
    rw [Sym2.map_map]; rfl)

/-- Graphs on V. -/
abbrev Graph (V : Type*) := Finset (Edge V)

open Pointwise

theorem card_smul (σ : Perm V) (x : Graph V) : (σ • x).card = x.card :=
  Finset.card_smul_finset σ x

/-- The signed count of P over a finset of graphs. -/
noncomputable def sgnOn (S : Finset (Graph V)) (P : Graph V → Prop) : ℤ :=
  ∑ x ∈ S.filter P, (-1 : ℤ) ^ x.card

/-- The H-fixed graphs. -/
noncomputable def fixG (H : Subgroup (Perm V)) : Finset (Graph V) :=
  univ.filter (fun x => ∀ h ∈ H, h • x = x)

/-- P is H-invariant. -/
def Inv (H : Subgroup (Perm V)) (P : Graph V → Prop) : Prop := ∀ h ∈ H, ∀ x, P (h • x) ↔ P x

/-! ## The fixed-point congruence -/

/-- Card congruence for an H-stable set of graphs. -/
theorem card_stable_congr {p : ℕ} [hp : Fact p.Prime] (H : Subgroup (Perm V)) (hH : IsPGroup p H)
    (Q : Graph V → Prop) (hQ : ∀ h ∈ H, ∀ x, Q x → Q (h • x)) :
    (univ.filter Q).card ≡ ((fixG H).filter Q).card [MOD p] := by
  classical
  let S : SubMulAction H (Graph V) :=
    { carrier := {x | Q x}
      smul_mem' := fun h x hx => hQ h.1 h.2 x hx }
  have h1 := hH.card_modEq_card_fixedPoints S
  have e1 : Nat.card S = (univ.filter Q).card := by
    rw [Nat.card_eq_fintype_card]
    rw [Fintype.card_subtype]; rfl
  have e2 : Nat.card (MulAction.fixedPoints H S) = ((fixG H).filter Q).card := by
    rw [Nat.card_eq_card_toFinset]
    · apply Finset.card_bij (fun y _ => (y.1 : Graph V))
      · intro y hy
        simp only [Set.mem_toFinset, MulAction.mem_fixedPoints] at hy
        simp only [fixG, Finset.mem_filter, Finset.mem_univ, true_and]
        refine ⟨fun h hh => ?_, y.2⟩
        have := congrArg Subtype.val (hy ⟨h, hh⟩)
        exact this
      · intro a _ b _ hab; exact Subtype.ext hab
      · intro x hx
        simp only [fixG, Finset.mem_filter, Finset.mem_univ, true_and] at hx
        refine ⟨⟨x, hx.2⟩, ?_, rfl⟩
        simp only [Set.mem_toFinset, MulAction.mem_fixedPoints]
        intro h
        exact Subtype.ext (hx.1 h.1 h.2)
  rw [e1, e2] at h1
  exact h1

theorem sgnOn_split (S : Finset (Graph V)) (P : Graph V → Prop) :
    sgnOn S P = ((S.filter (fun x => P x ∧ Even x.card)).card : ℤ) -
      (S.filter (fun x => P x ∧ ¬ Even x.card)).card := by
  classical
  unfold sgnOn
  rw [← Finset.sum_filter_add_sum_filter_not (S.filter P) (fun x => Even x.card)]
  rw [Finset.filter_filter, Finset.filter_filter]
  have h1 : ∑ x ∈ S.filter (fun x => P x ∧ Even x.card), (-1 : ℤ) ^ x.card =
      (S.filter (fun x => P x ∧ Even x.card)).card := by
    rw [Finset.card_eq_sum_ones, Nat.cast_sum]
    refine Finset.sum_congr rfl fun x hx => ?_
    simp only [Finset.mem_filter] at hx
    simp [hx.2.2.neg_one_pow]
  have h2 : ∑ x ∈ S.filter (fun x => P x ∧ ¬ Even x.card), (-1 : ℤ) ^ x.card =
      -((S.filter (fun x => P x ∧ ¬ Even x.card)).card : ℤ) := by
    rw [Finset.card_eq_sum_ones, Nat.cast_sum, ← Finset.sum_neg_distrib]
    refine Finset.sum_congr rfl fun x hx => ?_
    simp only [Finset.mem_filter] at hx
    rw [Nat.not_even_iff_odd] at hx
    simp [hx.2.2.neg_one_pow]
  rw [h1, h2]; ring

/-- **The fixed-point congruence.** For a p-group H and an H-invariant P, the signed count of P
over all graphs is ≡ its signed count over the H-fixed graphs (mod p). -/
theorem fixed_congr {p : ℕ} [hp : Fact p.Prime] (H : Subgroup (Perm V)) (hH : IsPGroup p H)
    (P : Graph V → Prop) (hP : Inv H P) :
    sgnOn univ P ≡ sgnOn (fixG H) P [ZMOD p] := by
  classical
  rw [sgnOn_split, sgnOn_split]
  have hE := card_stable_congr H hH (fun x => P x ∧ Even x.card) (fun h hh x hx =>
    ⟨(hP h hh x).mpr hx.1, by rw [card_smul]; exact hx.2⟩)
  have hO := card_stable_congr H hH (fun x => P x ∧ ¬ Even x.card) (fun h hh x hx =>
    ⟨(hP h hh x).mpr hx.1, by rw [card_smul]; exact hx.2⟩)
  have h := Int.ModEq.sub (Int.natCast_modEq_iff.mpr hE) (Int.natCast_modEq_iff.mpr hO)
  convert h using 4 <;> (ext; simp)

/-! ## Balance and the abstract input -/

/-- P is invariant under all of Perm V (a graph property). -/
def InvAll (P : Graph V → Prop) : Prop := ∀ (σ : Perm V) x, P (σ • x) ↔ P x

theorem InvAll.inv {P : Graph V → Prop} (h : InvAll P) (H : Subgroup (Perm V)) : Inv H P :=
  fun σ _ x => h σ x

/-- Exact balance: the signed count over all graphs is 0. -/
def Balanced (P : Graph V → Prop) : Prop := sgnOn univ P = 0

/-- **Rivest–Vuillemin's observation, as one hypothesis**: a non-evasive graph property is
balanced. `Ev` (evasiveness) is left abstract; decision trees are not formalised. -/
structure HypRV (Ev : (Graph V → Prop) → Prop) : Prop where
  bal : ∀ P, InvAll P → ¬ Ev P → Balanced P

/-- **Exact balance sits on top of every p-group rung**: a balanced H-invariant P satisfies H's
congruence. -/
theorem congr_of_balanced {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    {P : Graph V → Prop} (hP : Inv H P) (hb : Balanced P) : sgnOn (fixG H) P ≡ 0 [ZMOD p] := by
  have := fixed_congr H hH P hP
  rw [hb] at this
  exact this.symm

/-! ## The rungs at one p-group H -/

/-- The H-orbit of an edge, as a finset. -/
noncomputable def orbE (H : Subgroup (Perm V)) (e : Edge V) : Finset (Edge V) :=
  univ.filter (fun e' => ∃ h ∈ H, h • e = e')

/-- H's least orbit on edges (0 if there are no edges). -/
noncomputable def leastOrbit (H : Subgroup (Perm V)) : ℕ := sInf (Set.range fun e => (orbE H e).card)

/-- e_max ≤ E on the H-fixed graphs. -/
def EmaxFixLe (H : Subgroup (Perm V)) (g : Graph V → Prop) (E : ℕ) : Prop :=
  ∀ x ∈ fixG H, g x → x.card ≤ E

/-- g is an admissible witness for rung (H, K) at prime p and budget E: g(∅); constant on the
K-classes of H-fixed graphs; H's congruence; e_max ≤ E on the fixed graphs. -/
def Adm (p : ℕ) (H K : Subgroup (Perm V)) (g : Graph V → Prop) (E : ℕ) : Prop :=
  g ∅ ∧ (∀ x ∈ fixG H, ∀ y ∈ fixG H, ∀ σ ∈ K, σ • x = y → (g x ↔ g y)) ∧
    sgnOn (fixG H) g ≡ 0 [ZMOD p] ∧ EmaxFixLe H g E

/-- **m_K(H)**: the least budget of an admissible witness, with fusion by K. K = ⊥ is no fusion,
K = N_G(H) the N rung, K = `nStar H` the N\* rung, K = ⊤ the iso rung. -/
noncomputable def mRung (p : ℕ) (H K : Subgroup (Perm V)) : ℕ := sInf {E | ∃ g, Adm p H K g E}

/-- Every rung has a witness: g ≡ true with E = #edges, once there is an edge. -/
theorem adm_true {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    (K : Subgroup (Perm V)) (hE : Nonempty (Edge V)) :
    Adm p H K (fun _ => True) (Fintype.card (Edge V)) := by
  refine ⟨trivial, fun _ _ _ _ _ _ _ => Iff.rfl, ?_, fun x _ _ => Finset.card_le_univ x⟩
  have h := fixed_congr H hH (fun _ => True) (fun _ _ _ => Iff.rfl)
  have h0 : sgnOn univ (fun _ : Graph V => True) = 0 := by
    unfold sgnOn
    have := Finset.sum_powerset_neg_one_pow_card (x := (univ : Finset (Edge V)))
    rw [Finset.powerset_univ] at this
    refine (Finset.sum_congr (s₂ := (univ : Finset (Graph V))) (by ext; simp)
      (fun _ _ => rfl)).trans ?_
    rw [this]
    simp only [ite_eq_right_iff, one_ne_zero, imp_false]
    intro h; obtain ⟨e⟩ := hE
    have : e ∈ (univ : Finset (Edge V)) := mem_univ e
    rw [h] at this; simp at this
  rw [h0] at h
  exact h.symm

theorem rung_nonempty {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    (K : Subgroup (Perm V)) (hE : Nonempty (Edge V)) : {E | ∃ g, Adm p H K g E}.Nonempty :=
  ⟨_, _, adm_true hH K hE⟩

/-- **More fusion, larger rung**: K ≤ K' ⇒ m_K(H) ≤ m_{K'}(H). -/
theorem mRung_mono {p : ℕ} [Fact p.Prime] {H K K' : Subgroup (Perm V)} (hH : IsPGroup p H)
    (hK : K ≤ K') (hE : Nonempty (Edge V)) : mRung p H K ≤ mRung p H K' := by
  apply csInf_le_csInf ⟨0, fun _ _ => Nat.zero_le _⟩ (rung_nonempty hH K' hE)
  rintro E ⟨g, h0, hinv, hc, hem⟩
  exact ⟨g, h0, fun x hx y hy σ hσ hxy => hinv x hx y hy σ (hK hσ) hxy, hc, hem⟩

/-! ## The N\* subgroup and the chain none ≤ N ≤ N\* ≤ iso -/

/-- H's orbit partition of the edges. -/
noncomputable def orbitPartition (H : Subgroup (Perm V)) : Finset (Finset (Edge V)) :=
  univ.image (orbE H)

/-- **N\***: the stabiliser of H's orbit partition. -/
noncomputable def nStar (H : Subgroup (Perm V)) : Subgroup (Perm V) :=
  MulAction.stabilizer (Perm V) (orbitPartition H)

theorem smul_orbE_of_normalizer {H : Subgroup (Perm V)} {σ : Perm V}
    (hσ : σ ∈ (Subgroup.normalizer (H : Set (Perm V)))) (e : Edge V) : σ • orbE H e = orbE H (σ • e) := by
  ext e'
  simp only [Finset.mem_smul_finset, orbE, Finset.mem_filter, Finset.mem_univ, true_and]
  constructor
  · rintro ⟨e'', ⟨h, hh, rfl⟩, rfl⟩
    refine ⟨σ * h * σ⁻¹, (Subgroup.mem_normalizer_iff.mp hσ h).mp hh, ?_⟩
    show (σ * h * σ⁻¹) • σ • e = σ • h • e
    rw [← mul_smul, ← mul_smul, inv_mul_cancel_right]
  · rintro ⟨h, hh, rfl⟩
    have hσ' : σ⁻¹ ∈ (Subgroup.normalizer (H : Set (Perm V))) := inv_mem hσ
    refine ⟨(σ⁻¹ * h * σ) • e, ⟨σ⁻¹ * h * σ, ?_, rfl⟩, ?_⟩
    · have := (Subgroup.mem_normalizer_iff.mp hσ' h).mp hh
      rwa [inv_inv] at this
    · show σ • (σ⁻¹ * h * σ) • e = h • σ • e
      rw [← mul_smul, ← mul_smul]
      congr 1; group

/-- **N ≤ N\***: the normaliser permutes H's orbits. -/
theorem normalizer_le_nStar (H : Subgroup (Perm V)) : (Subgroup.normalizer (H : Set (Perm V))) ≤ nStar H := by
  intro σ hσ
  rw [nStar, MulAction.mem_stabilizer_iff]
  have hσ' : σ⁻¹ ∈ (Subgroup.normalizer (H : Set (Perm V))) := inv_mem hσ
  ext O
  simp only [Finset.mem_smul_finset, orbitPartition, Finset.mem_image, Finset.mem_univ, true_and]
  constructor
  · rintro ⟨_, ⟨e, rfl⟩, rfl⟩
    exact ⟨σ • e, (smul_orbE_of_normalizer hσ e).symm⟩
  · rintro ⟨e, rfl⟩
    refine ⟨orbE H (σ⁻¹ • e), ⟨σ⁻¹ • e, rfl⟩, ?_⟩
    rw [smul_orbE_of_normalizer hσ, smul_inv_smul]

/-- **The chain at one H**: m_none ≤ m_N ≤ m_{N\*} ≤ m_iso. -/
theorem chain_at {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    (hE : Nonempty (Edge V)) :
    mRung p H ⊥ ≤ mRung p H (Subgroup.normalizer (H : Set (Perm V))) ∧ mRung p H (Subgroup.normalizer (H : Set (Perm V))) ≤ mRung p H (nStar H) ∧
      mRung p H (nStar H) ≤ mRung p H ⊤ :=
  ⟨mRung_mono hH bot_le hE, mRung_mono hH (normalizer_le_nStar H) hE, mRung_mono hH le_top hE⟩

/-! ## The first rung: μ\*_nm = μ\*_{nm,none} -/

theorem mem_orbE_self (H : Subgroup (Perm V)) (e : Edge V) : e ∈ orbE H e := by
  simp only [orbE, Finset.mem_filter, Finset.mem_univ, true_and]
  exact ⟨1, H.one_mem, one_smul _ _⟩

theorem orbE_fixed (H : Subgroup (Perm V)) (e : Edge V) : orbE H e ∈ fixG H := by
  simp only [fixG, Finset.mem_filter, Finset.mem_univ, true_and]
  intro h hh
  ext e'
  simp only [Finset.mem_smul_finset, orbE, Finset.mem_filter, Finset.mem_univ, true_and]
  constructor
  · rintro ⟨_, ⟨k, hk, rfl⟩, rfl⟩
    exact ⟨h * k, H.mul_mem hh hk, mul_smul _ _ _⟩
  · rintro ⟨k, hk, rfl⟩
    refine ⟨(h⁻¹ * k) • e, ⟨h⁻¹ * k, H.mul_mem (H.inv_mem hh) hk, rfl⟩, ?_⟩
    rw [← mul_smul, mul_inv_cancel_left]

theorem orbE_subset {H : Subgroup (Perm V)} {x : Graph V} (hx : x ∈ fixG H) {e : Edge V}
    (he : e ∈ x) : orbE H e ⊆ x := by
  simp only [fixG, Finset.mem_filter, Finset.mem_univ, true_and] at hx
  intro e' he'
  simp only [orbE, Finset.mem_filter, Finset.mem_univ, true_and] at he'
  obtain ⟨h, hh, rfl⟩ := he'
  rw [← hx h hh]
  exact Finset.smul_mem_smul_finset he

theorem card_orbE (H : Subgroup (Perm V)) (e : Edge V) :
    (orbE H e).card = Nat.card (MulAction.orbit H e) := by
  rw [Nat.card_eq_card_toFinset]
  congr 1
  ext e'
  simp only [orbE, Finset.mem_filter, Finset.mem_univ, true_and, Set.mem_toFinset,
    MulAction.mem_orbit_iff]
  constructor
  · rintro ⟨h, hh, rfl⟩; exact ⟨⟨h, hh⟩, rfl⟩
  · rintro ⟨⟨h, hh⟩, rfl⟩; exact ⟨h, hh, rfl⟩

theorem card_orbE_pow {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    (e : Edge V) : ∃ k, (orbE H e).card = p ^ k := by
  rw [card_orbE]; exact hH.card_orbit e

/-- 1 + (−1)^{p^k} ≡ 0 (mod p). -/
theorem one_add_neg_one_pow {p k : ℕ} (hp : p.Prime) : (1 : ℤ) + (-1) ^ (p ^ k) ≡ 0 [ZMOD p] := by
  rcases hp.eq_two_or_odd' with rfl | hodd
  · rcases Nat.eq_zero_or_pos k with rfl | hk
    · simp
    · have : Even (2 ^ k) := (Nat.even_pow.mpr ⟨even_two, by omega⟩)
      rw [this.neg_one_pow]
      norm_num [Int.ModEq]
  · have : Odd (p ^ k) := hodd.pow
    rw [this.neg_one_pow]; simp

/-- **m_none(H) = H's least orbit on edges**, for a p-group H, once there is an edge: so
μ\*_nm = μ\*_{nm,none}. -/
theorem mRung_bot {p : ℕ} [hp : Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    (hE : Nonempty (Edge V)) : mRung p H ⊥ = leastOrbit H := by
  have hne : (Set.range fun e => (orbE H e).card).Nonempty := ⟨_, ⟨Classical.arbitrary _, rfl⟩⟩
  apply le_antisymm
  · -- the witness {∅, O}
    obtain ⟨e, he⟩ := Nat.sInf_mem hne
    set O := orbE H e
    have hO : O ∈ fixG H := orbE_fixed H e
    have hOne : O ≠ ∅ := Finset.ne_empty_iff_nonempty.mpr ⟨e, mem_orbE_self H e⟩
    apply Nat.sInf_le
    refine ⟨fun x => x = ∅ ∨ x = O, Or.inl rfl, ?_, ?_, ?_⟩
    · intro x _ y _ σ hσ hxy
      rw [Subgroup.mem_bot] at hσ
      subst hσ; rw [one_smul] at hxy; subst hxy; exact Iff.rfl
    · have h0 : (∅ : Graph V) ∈ fixG H := by
        simp [fixG]
      unfold sgnOn
      rw [(Finset.sum_congr (s₂ := ({∅, O} : Finset (Graph V))) (by
        ext x; simp only [Finset.mem_filter, Finset.mem_insert, Finset.mem_singleton]
        constructor
        · exact fun h => h.2
        · rintro (rfl | rfl)
          · exact ⟨h0, Or.inl rfl⟩
          · exact ⟨hO, Or.inr rfl⟩) (fun _ _ => rfl)), Finset.sum_pair (Ne.symm hOne)]
      obtain ⟨k, hk⟩ := card_orbE_pow hH e
      simp only [Finset.card_empty, pow_zero]
      rw [show O.card = p ^ k from hk]
      exact one_add_neg_one_pow hp.out
    · rintro x _ (rfl | rfl)
      · simp
      · exact he.le
  · apply le_csInf (rung_nonempty hH ⊥ hE)
    rintro E ⟨g, h0, -, hc, hem⟩
    by_contra hlt
    push Not at hlt
    -- no nonempty true fixed graph
    have hall : (fixG H).filter g = {∅} := by
      ext x
      simp only [Finset.mem_filter, Finset.mem_singleton]
      constructor
      · rintro ⟨hx, hgx⟩
        by_contra hne'
        obtain ⟨e, he⟩ := Finset.ne_empty_iff_nonempty.mp hne'
        have h1 : leastOrbit H ≤ (orbE H e).card := Nat.sInf_le ⟨e, rfl⟩
        have h2 := Finset.card_le_card (orbE_subset hx he)
        have h3 := hem x hx hgx
        omega
      · rintro rfl
        exact ⟨by simp [fixG], h0⟩
    unfold sgnOn at hc
    rw [(Finset.sum_congr hall (fun _ _ => rfl))] at hc
    simp at hc
    have := Int.emod_emod_of_dvd (1 : ℤ) (dvd_refl (p : ℤ))
    have h1 : (1 : ℤ) % p = 1 := Int.emod_eq_of_lt (by norm_num)
      (by exact_mod_cast hp.out.one_lt)
    have h2 : (0 : ℤ) % p = 0 := by simp
    unfold Int.ModEq at hc
    rw [h1, h2] at hc
    exact one_ne_zero hc

/-! ## The iso rung depends only on p (the class-size lemma) -/

/-- **The class-size lemma**: a G-stable set X of graphs (e.g. one isomorphism class) has
#(X ∩ Fix H) ≡ #X (mod p) for a p-group H. -/
theorem classSize_congr {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    (X : Finset (Graph V)) (hX : ∀ (σ : Perm V) x, x ∈ X → σ • x ∈ X) :
    X.card ≡ ((fixG H).filter (· ∈ X)).card [MOD p] := by
  have h := card_stable_congr H hH (· ∈ X) (fun h _ x hx => hX h x hx)
  convert h using 2 <;> (ext; simp)

/-- **m(p)**: the least e_max of a graph property g with g(∅) and signed count ≡ 0 (mod p). -/
noncomputable def mFull (p : ℕ) : ℕ :=
  sInf {E | ∃ g : Graph V → Prop, InvAll g ∧ g ∅ ∧ sgnOn univ g ≡ 0 [ZMOD p] ∧
    ∀ x, g x → x.card ≤ E}

theorem sgnOn_true (hE : Nonempty (Edge V)) : sgnOn univ (fun _ : Graph V => True) = 0 := by
  unfold sgnOn
  have := Finset.sum_powerset_neg_one_pow_card (x := (univ : Finset (Edge V)))
  rw [Finset.powerset_univ] at this
  refine (Finset.sum_congr (s₂ := (univ : Finset (Graph V))) (by ext; simp)
    (fun _ _ => rfl)).trans ?_
  rw [this]
  simp only [ite_eq_right_iff, one_ne_zero, imp_false]
  intro h; obtain ⟨e⟩ := hE
  have : e ∈ (univ : Finset (Edge V)) := mem_univ e
  rw [h] at this; simp at this

theorem mFull_nonempty (p : ℕ) (hE : Nonempty (Edge V)) :
    {E | ∃ g : Graph V → Prop, InvAll g ∧ g ∅ ∧ sgnOn univ g ≡ 0 [ZMOD p] ∧
      ∀ x, g x → x.card ≤ E}.Nonempty :=
  ⟨Fintype.card (Edge V), fun _ => True, fun _ _ => Iff.rfl, trivial,
    by rw [sgnOn_true hE], fun x _ => Finset.card_le_univ x⟩

/-- **m_iso(H) = m(p)** for every p-group H: the iso rung sees only p. -/
theorem mRung_top {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    (hE : Nonempty (Edge V)) : mRung p H ⊤ = mFull (V := V) p := by
  apply le_antisymm
  · apply le_csInf (mFull_nonempty p hE)
    rintro E ⟨g, hinv, h0, hc, hem⟩
    apply Nat.sInf_le
    refine ⟨g, h0, fun x _ y _ σ _ hxy => by rw [← hxy]; exact (hinv σ x).symm, ?_,
      fun x _ hx => hem x hx⟩
    exact (fixed_congr H hH g (hinv.inv H)).symm.trans hc
  · apply le_csInf (rung_nonempty hH ⊤ hE)
    rintro E ⟨h, h0, hiso, hc, hem⟩
    set g : Graph V → Prop := fun x => ∃ y ∈ fixG H, h y ∧ ∃ σ : Perm V, σ • y = x
    have hinv : InvAll g := by
      intro σ x
      constructor
      · rintro ⟨y, hy, hhy, τ, hτ⟩
        exact ⟨y, hy, hhy, σ⁻¹ * τ, by rw [mul_smul, hτ, inv_smul_smul]⟩
      · rintro ⟨y, hy, hhy, τ, rfl⟩
        exact ⟨y, hy, hhy, σ * τ, mul_smul _ _ _⟩
    have hagree : ∀ x ∈ fixG H, (g x ↔ h x) := by
      intro x hx
      constructor
      · rintro ⟨y, hy, hhy, σ, hσ⟩
        exact (hiso y hy x hx σ (Subgroup.mem_top σ) hσ).mp hhy
      · intro hx'
        exact ⟨x, hx, hx', 1, one_smul _ _⟩
    apply Nat.sInf_le
    refine ⟨g, hinv, ⟨∅, by simp [fixG], h0, 1, one_smul _ _⟩, ?_, ?_⟩
    · have h1 := fixed_congr H hH g (hinv.inv H)
      have h2 : sgnOn (fixG H) g = sgnOn (fixG H) h := by
        unfold sgnOn
        refine Finset.sum_congr ?_ (fun _ _ => rfl)
        ext x
        simp only [Finset.mem_filter]
        exact ⟨fun ⟨a, b⟩ => ⟨a, (hagree x a).mp b⟩, fun ⟨a, b⟩ => ⟨a, (hagree x a).mpr b⟩⟩
      rw [h2] at h1
      exact h1.trans hc
    · rintro x ⟨y, hy, hhy, σ, rfl⟩
      rw [card_smul]; exact hem y hy hhy

/-- So the iso rung is the same for every p-group of the same prime. -/
theorem mRung_top_indep {p : ℕ} [Fact p.Prime] {H H' : Subgroup (Perm V)} (hH : IsPGroup p H)
    (hH' : IsPGroup p H') (hE : Nonempty (Edge V)) : mRung p H ⊤ = mRung p H' ⊤ := by
  rw [mRung_top hH hE, mRung_top hH' hE]

/-! ## The min–max rungs above iso -/

/-- e_max of a property. -/
noncomputable def emax (g : Graph V → Prop) : ℕ := (univ.filter g).sup Finset.card

theorem le_emax {g : Graph V → Prop} {x : Graph V} (hx : g x) : x.card ≤ emax g :=
  Finset.le_sup (f := Finset.card) (by simp [hx])

/-- **iso ≤ CR**: a property passing H's congruence bounds the iso rung at H by its e_max. -/
theorem iso_le_of_congr {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    {g : Graph V → Prop} (hinv : InvAll g) (h0 : g ∅) (hc : sgnOn (fixG H) g ≡ 0 [ZMOD p]) :
    mRung p H ⊤ ≤ emax g :=
  Nat.sInf_le ⟨g, h0, fun x _ y _ σ _ hxy => by rw [← hxy]; exact (hinv σ x).symm, hc,
    fun x _ hx => le_emax hx⟩

/-- **iso ≤ CR + bal**: a balanced property bounds every iso rung by its e_max. -/
theorem iso_le_of_balanced {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    {g : Graph V → Prop} (hinv : InvAll g) (h0 : g ∅) (hb : Balanced g) :
    mRung p H ⊤ ≤ emax g :=
  iso_le_of_congr hH hinv h0 (congr_of_balanced hH (hinv.inv H) hb)

/-- **iso ≤ NE**: under `HypRV`, a non-evasive property (normalised by g(∅)) bounds every iso
rung by its e_max. -/
theorem iso_le_of_nonevasive {Ev : (Graph V → Prop) → Prop} (RV : HypRV Ev) {p : ℕ}
    [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H) {g : Graph V → Prop}
    (hinv : InvAll g) (h0 : g ∅) (hne : ¬ Ev g) : mRung p H ⊤ ≤ emax g :=
  iso_le_of_balanced hH hinv h0 (RV.bal g hinv hne)

/-! ## Lower bounds from a single moving element (Tier 2) -/

theorem isPGroup_zpowers {p : ℕ} (hp : p.Prime) {σ : Perm V} {a : ℕ} (h : σ ^ (p ^ a) = 1) :
    IsPGroup p (Subgroup.zpowers σ) := by
  have hd : orderOf σ ∣ p ^ a := orderOf_dvd_of_pow_eq_one h
  obtain ⟨k, -, hk⟩ := (Nat.dvd_prime_pow hp).mp hd
  exact IsPGroup.of_card (n := k) (by rw [Nat.card_zpowers, hk])

/-- If some σ ∈ H moves every edge under σ^k for 0 < k < N, every H-orbit on edges has ≥ N
elements. -/
theorem leastOrbit_ge {H : Subgroup (Perm V)} {σ : Perm V} (hσ : σ ∈ H) {N : ℕ}
    (hmove : ∀ e : Edge V, ∀ k : ℕ, 0 < k → k < N → (σ ^ k) • e ≠ e)
    (hE : Nonempty (Edge V)) : N ≤ leastOrbit H := by
  haveI := hE
  apply le_csInf (Set.range_nonempty _)
  rintro _ ⟨e, rfl⟩
  have hsub : (Finset.range N).image (fun k => (σ ^ k) • e) ⊆ orbE H e := by
    intro e' he'
    simp only [Finset.mem_image, Finset.mem_range] at he'
    obtain ⟨k, -, rfl⟩ := he'
    simp only [orbE, Finset.mem_filter, Finset.mem_univ, true_and]
    exact ⟨σ ^ k, H.pow_mem hσ k, rfl⟩
  have key : ∀ i j, i < j → j < N → (σ ^ i) • e = (σ ^ j) • e → False := by
    intro i j hij hjN h
    apply hmove e (j - i) (by omega) (by omega)
    have hp : σ ^ j = σ ^ i * σ ^ (j - i) := by rw [← pow_add]; congr 1; omega
    rw [hp, mul_smul] at h
    exact (smul_left_cancel _ h).symm
  have hinj : Set.InjOn (fun k => (σ ^ k) • e) (Finset.range N : Set ℕ) := by
    intro i hi j hj hij
    simp only [Finset.coe_range, Set.mem_Iio] at hi hj
    simp only at hij
    by_contra hne
    rcases lt_or_gt_of_ne hne with h | h
    · exact key i j h hj hij
    · exact key j i h hi hij.symm
  calc N = ((Finset.range N).image (fun k => (σ ^ k) • e)).card := by
        rw [Finset.card_image_of_injOn hinj, Finset.card_range]
    _ ≤ _ := Finset.card_le_card hsub

/-- **Every rung at H is at least N** when some σ ∈ H moves every edge for 0 < k < N. -/
theorem rung_ge {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H) {σ : Perm V}
    (hσ : σ ∈ H) {N : ℕ} (hmove : ∀ e : Edge V, ∀ k : ℕ, 0 < k → k < N → (σ ^ k) • e ≠ e)
    (hE : Nonempty (Edge V)) (K : Subgroup (Perm V)) : N ≤ mRung p H K :=
  calc N ≤ leastOrbit H := leastOrbit_ge hσ hmove hE
    _ = mRung p H ⊥ := (mRung_bot hH hE).symm
    _ ≤ mRung p H K := mRung_mono hH bot_le hE

/-! ## The block construction: m(p) ≥ p^a and μ\*_nm ≥ p^a (p odd) -/

section Blocks

variable (m q : ℕ) [NeZero q]

/-- The shift (i, j) ↦ (i, j + 1) on m blocks of size q: one q-cycle per block. -/
def shift : Perm (Fin m × ZMod q) := Equiv.prodCongr (Equiv.refl _) (Equiv.addRight 1)

theorem shift_pow (k : ℕ) (u : Fin m × ZMod q) : (shift m q ^ k) u = (u.1, u.2 + k) := by
  induction k generalizing u with
  | zero => simp
  | succ k ih =>
    rw [pow_succ, Perm.mul_apply, ih]
    simp [shift]; ring

theorem shift_pow_q : shift m q ^ q = 1 := by
  ext u <;> simp [shift_pow]

theorem shift_moves (hq : Odd q) : ∀ e : Edge (Fin m × ZMod q), ∀ k : ℕ, 0 < k → k < q →
    (shift m q ^ k) • e ≠ e := by
  rintro ⟨z, hz⟩ k hk hkq h
  have hk0 : ¬ (q ∣ k) := fun hd => by have := Nat.le_of_dvd hk hd; omega
  have h' : Sym2.map (shift m q ^ k) z = z := congrArg Subtype.val h
  revert h'
  refine Sym2.ind (motive := fun z => Sym2.map (shift m q ^ k) z = z → False) ?_ z
  intro u v h'
  · rw [Sym2.map_mk, Sym2.eq_iff] at h'
    rcases h' with ⟨h1, -⟩ | ⟨h1, h2⟩
    · rw [shift_pow] at h1
      have : ((k : ℕ) : ZMod q) = 0 := by
        have := congrArg Prod.snd h1; simpa using this
      exact hk0 ((ZMod.natCast_eq_zero_iff k q).mp this)
    · rw [shift_pow] at h1 h2
      have e1 := congrArg Prod.snd h1
      have e2 := congrArg Prod.snd h2
      simp only at e1 e2
      have : ((2 * k : ℕ) : ZMod q) = 0 := by
        push_cast; linear_combination e1 + e2
      have hd := (ZMod.natCast_eq_zero_iff (2 * k) q).mp this
      have hc : Nat.Coprime q 2 := Nat.coprime_two_right.mpr hq
      exact hk0 (hc.dvd_of_dvd_mul_left hd)

theorem shift_moves_half : ∀ e : Edge (Fin m × ZMod q), ∀ k : ℕ, 0 < k → 2 * k < q →
    (shift m q ^ k) • e ≠ e := by
  rintro ⟨z, hz⟩ k hk hkq h
  have h' : Sym2.map (shift m q ^ k) z = z := congrArg Subtype.val h
  revert h'
  refine Sym2.ind (motive := fun z => Sym2.map (shift m q ^ k) z = z → False) ?_ z
  intro u v h'
  rw [Sym2.map_mk, Sym2.eq_iff] at h'
  rcases h' with ⟨h1, -⟩ | ⟨h1, h2⟩
  · rw [shift_pow] at h1
    have : ((k : ℕ) : ZMod q) = 0 := by
      have := congrArg Prod.snd h1; simpa using this
    have := Nat.le_of_dvd hk ((ZMod.natCast_eq_zero_iff k q).mp this); omega
  · rw [shift_pow] at h1 h2
    have e1 := congrArg Prod.snd h1
    have e2 := congrArg Prod.snd h2
    simp only at e1 e2
    have : ((2 * k : ℕ) : ZMod q) = 0 := by
      push_cast; linear_combination e1 + e2
    have := Nat.le_of_dvd (by omega) ((ZMod.natCast_eq_zero_iff (2 * k) q).mp this); omega

end Blocks

theorem blocks_edge {q m : ℕ} [NeZero q] (hq : 2 ≤ q) (hm : 1 ≤ m) :
    Nonempty (Edge (Fin m × ZMod q)) := by
  refine ⟨⟨s(((⟨0, by omega⟩ : Fin m), (0 : ZMod q)), ((⟨0, by omega⟩ : Fin m), 1)), ?_⟩⟩
  rw [Sym2.mk_isDiag_iff]
  intro h
  have h2 := congrArg Prod.snd h
  simp only at h2
  have h1 : ((1 : ℕ) : ZMod q) = 0 := by simpa using h2.symm
  have := (ZMod.natCast_eq_zero_iff 1 q).mp h1
  have := Nat.le_of_dvd one_pos this; omega

/-- **The block construction (p odd)**: on m ≥ 1 blocks of size p^a (a ≥ 1), the cyclic p-group
generated by one p^a-cycle per block has every rung ≥ p^a. -/
theorem blocks_rung {p a m : ℕ} [hp : Fact p.Prime] (hodd : Odd p) (ha : 1 ≤ a) (hm : 1 ≤ m)
    [NeZero (p ^ a)] (K : Subgroup (Perm (Fin m × ZMod (p ^ a)))) :
    p ^ a ≤ mRung p (Subgroup.zpowers (shift m (p ^ a))) K := by
  have hq3 : 2 ≤ p ^ a :=
    le_trans hp.out.two_le (le_trans (pow_one p).symm.le (Nat.pow_le_pow_right hp.out.pos ha))
  exact rung_ge (isPGroup_zpowers hp.out (shift_pow_q m (p ^ a))) (Subgroup.mem_zpowers _)
    (shift_moves m (p ^ a) (hodd.pow)) (blocks_edge hq3 hm) K

/-- **m(p) ≥ p^a** on m blocks of size p^a, p odd (via m_iso = m(p)); and μ\*_nm ≥ p^a there
(`leastOrbit` of the same group). -/
theorem mFull_ge_blocks {p a m : ℕ} [hp : Fact p.Prime] (hodd : Odd p) (ha : 1 ≤ a) (hm : 1 ≤ m)
    [NeZero (p ^ a)] : p ^ a ≤ mFull (V := Fin m × ZMod (p ^ a)) p := by
  have hq3 : 2 ≤ p ^ a :=
    le_trans hp.out.two_le (le_trans (pow_one p).symm.le (Nat.pow_le_pow_right hp.out.pos ha))
  rw [← mRung_top (isPGroup_zpowers hp.out (shift_pow_q m (p ^ a))) (blocks_edge hq3 hm)]
  exact blocks_rung hodd ha hm ⊤

theorem leastOrbit_blocks {p a m : ℕ} [hp : Fact p.Prime] (hodd : Odd p) (ha : 1 ≤ a)
    (hm : 1 ≤ m) [NeZero (p ^ a)] :
    p ^ a ≤ leastOrbit (Subgroup.zpowers (shift m (p ^ a))) := by
  have hq3 : 2 ≤ p ^ a :=
    le_trans hp.out.two_le (le_trans (pow_one p).symm.le (Nat.pow_le_pow_right hp.out.pos ha))
  exact leastOrbit_ge (Subgroup.mem_zpowers _) (shift_moves m (p ^ a) hodd.pow)
    (blocks_edge hq3 hm)

/-- **p = 2**: on m ≥ 1 blocks of size 2^a (a ≥ 1), every rung of the cyclic 2-group generated by
one 2^a-cycle per block is ≥ 2^{a−1} (only the antipodal pairs have the half-size orbit). So
**m(2) ≥ 2^{a−1}** there. -/
theorem blocks_rung_two {a m : ℕ} (ha : 1 ≤ a) (hm : 1 ≤ m) [NeZero (2 ^ a)]
    (K : Subgroup (Perm (Fin m × ZMod (2 ^ a)))) :
    2 ^ (a - 1) ≤ mRung 2 (Subgroup.zpowers (shift m (2 ^ a))) K := by
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have h2 : 2 ≤ 2 ^ a := le_trans (by norm_num) (Nat.pow_le_pow_right (by norm_num) ha)
  have hh : 2 ^ a = 2 * 2 ^ (a - 1) := by
    rw [← pow_succ']; congr 1; omega
  exact rung_ge (isPGroup_zpowers Nat.prime_two (shift_pow_q m (2 ^ a))) (Subgroup.mem_zpowers _)
    (fun e k hk hkN => shift_moves_half m (2 ^ a) e k hk (by omega)) (blocks_edge h2 hm) K

theorem mFull_two_ge_blocks {a m : ℕ} (ha : 1 ≤ a) (hm : 1 ≤ m) [NeZero (2 ^ a)] :
    2 ^ (a - 1) ≤ mFull (V := Fin m × ZMod (2 ^ a)) 2 := by
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have h2 : 2 ≤ 2 ^ a := le_trans (by norm_num) (Nat.pow_le_pow_right (by norm_num) ha)
  rw [← mRung_top (isPGroup_zpowers Nat.prime_two (shift_pow_q m (2 ^ a))) (blocks_edge h2 hm)]
  exact blocks_rung_two ha hm ⊤

/-! ## The same with one fixed vertex (n = m·q + 1) -/

section Cone

variable (m q : ℕ) [NeZero q]

/-- The shift on m blocks of size q, fixing one extra vertex. -/
def shiftC : Perm (Option (Fin m × ZMod q)) := Equiv.optionCongr (shift m q)

theorem shiftC_pow (k : ℕ) (u : Option (Fin m × ZMod q)) :
    (shiftC m q ^ k) u = u.map (shift m q ^ k) := by
  induction k generalizing u with
  | zero => cases u <;> simp
  | succ k ih =>
    rw [pow_succ, Perm.mul_apply, ih]
    cases u <;> simp [shiftC, pow_succ, Perm.mul_apply]

theorem shiftC_pow_q : shiftC m q ^ q = 1 := by
  ext u : 1
  rw [shiftC_pow, shift_pow_q]
  cases u <;> simp

theorem shiftC_moves (hq : Odd q ∨ True) (N : ℕ)
    (hbase : ∀ k : ℕ, 0 < k → k < N → ∀ u v : Fin m × ZMod q, u ≠ v →
      ¬ ((shift m q ^ k) u = u ∧ (shift m q ^ k) v = v) ∧
        ¬ ((shift m q ^ k) u = v ∧ (shift m q ^ k) v = u))
    (hmov : ∀ k : ℕ, 0 < k → k < N → ∀ u, (shift m q ^ k) u ≠ u) :
    ∀ e : Edge (Option (Fin m × ZMod q)), ∀ k : ℕ, 0 < k → k < N → (shiftC m q ^ k) • e ≠ e := by
  rintro ⟨z, hz⟩ k hk hkN h
  have h' : Sym2.map (shiftC m q ^ k) z = z := congrArg Subtype.val h
  clear h
  revert h' hz
  refine Sym2.ind (motive := fun z => ¬ z.IsDiag → Sym2.map (shiftC m q ^ k) z = z → False) ?_ z
  intro u v hz h'
  rw [Sym2.mk_isDiag_iff] at hz
  rw [Sym2.map_mk, Sym2.eq_iff, shiftC_pow, shiftC_pow] at h'
  rcases u with _ | u <;> rcases v with _ | v
  · exact hz rfl
  · rcases h' with ⟨-, h2⟩ | ⟨h1, -⟩
    · exact hmov k hk hkN v (Option.some_injective _ h2)
    · simp at h1
  · rcases h' with ⟨h1, -⟩ | ⟨h1, -⟩
    · exact hmov k hk hkN u (Option.some_injective _ h1)
    · simp at h1
  · have huv : u ≠ v := fun e => hz (by rw [e])
    obtain ⟨n1, n2⟩ := hbase k hk hkN u v huv
    rcases h' with ⟨h1, h2⟩ | ⟨h1, h2⟩
    · exact n1 ⟨Option.some_injective _ h1, Option.some_injective _ h2⟩
    · exact n2 ⟨Option.some_injective _ h1, Option.some_injective _ h2⟩

end Cone

theorem shift_base {m q : ℕ} [NeZero q] (k : ℕ) (hk : 0 < k) (hq : 2 * k < q ∨ (Odd q ∧ k < q))
    (u v : Fin m × ZMod q) :
    ¬ ((shift m q ^ k) u = u ∧ (shift m q ^ k) v = v) ∧
      ¬ ((shift m q ^ k) u = v ∧ (shift m q ^ k) v = u) := by
  have hk0 : ¬ q ∣ k := by
    intro hd; have := Nat.le_of_dvd hk hd; rcases hq with h | ⟨-, h⟩ <;> omega
  refine ⟨fun hh => ?_, fun hh => ?_⟩
  · have h1 := hh.1
    rw [shift_pow] at h1
    have : ((k : ℕ) : ZMod q) = 0 := by have := congrArg Prod.snd h1; simpa using this
    exact hk0 ((ZMod.natCast_eq_zero_iff k q).mp this)
  · obtain ⟨h1, h2⟩ := hh
    rw [shift_pow] at h1 h2
    have e1 := congrArg Prod.snd h1
    have e2 := congrArg Prod.snd h2
    simp only at e1 e2
    have : ((2 * k : ℕ) : ZMod q) = 0 := by push_cast; linear_combination e1 + e2
    have hd := (ZMod.natCast_eq_zero_iff (2 * k) q).mp this
    rcases hq with h | ⟨hodd, -⟩
    · have := Nat.le_of_dvd (by omega) hd; omega
    · exact hk0 ((Nat.coprime_two_right.mpr hodd).dvd_of_dvd_mul_left hd)

theorem shift_mov {m q : ℕ} [NeZero q] (k : ℕ) (hk : 0 < k) (hkq : k < q) (u : Fin m × ZMod q) :
    (shift m q ^ k) u ≠ u := by
  intro h1
  rw [shift_pow] at h1
  have : ((k : ℕ) : ZMod q) = 0 := by have := congrArg Prod.snd h1; simpa using this
  have := Nat.le_of_dvd hk ((ZMod.natCast_eq_zero_iff k q).mp this); omega

/-- **The cone version (p odd)**: on m ≥ 1 blocks of size p^a plus one fixed vertex, every rung is
≥ p^a; so m(p) ≥ p^a at n = m·p^a + 1 as well. -/
theorem cone_rung {p a m : ℕ} [hp : Fact p.Prime] (hodd : Odd p) (ha : 1 ≤ a) (hm : 1 ≤ m)
    [NeZero (p ^ a)] (K : Subgroup (Perm (Option (Fin m × ZMod (p ^ a))))) :
    p ^ a ≤ mRung p (Subgroup.zpowers (shiftC m (p ^ a))) K := by
  have hq2 : 2 ≤ p ^ a :=
    le_trans hp.out.two_le (le_trans (pow_one p).symm.le (Nat.pow_le_pow_right hp.out.pos ha))
  have hE : Nonempty (Edge (Option (Fin m × ZMod (p ^ a)))) :=
    ⟨⟨s(none, some ((⟨0, by omega⟩ : Fin m), 0)), by rw [Sym2.mk_isDiag_iff]; simp⟩⟩
  exact rung_ge (isPGroup_zpowers hp.out (shiftC_pow_q m (p ^ a))) (Subgroup.mem_zpowers _)
    (shiftC_moves m (p ^ a) (Or.inr trivial) (p ^ a)
      (fun k hk hkN u v _ => shift_base k hk (Or.inr ⟨hodd.pow, hkN⟩) u v)
      (fun k hk hkN u => shift_mov k hk hkN u)) hE K

/-- **The cone version, p = 2**: every rung is ≥ 2^{a−1}. -/
theorem cone_rung_two {a m : ℕ} (ha : 1 ≤ a) (hm : 1 ≤ m) [NeZero (2 ^ a)]
    (K : Subgroup (Perm (Option (Fin m × ZMod (2 ^ a))))) :
    2 ^ (a - 1) ≤ mRung 2 (Subgroup.zpowers (shiftC m (2 ^ a))) K := by
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have hh : 2 ^ a = 2 * 2 ^ (a - 1) := by rw [← pow_succ']; congr 1; omega
  have hE : Nonempty (Edge (Option (Fin m × ZMod (2 ^ a)))) :=
    ⟨⟨s(none, some ((⟨0, by omega⟩ : Fin m), 0)), by rw [Sym2.mk_isDiag_iff]; simp⟩⟩
  exact rung_ge (isPGroup_zpowers Nat.prime_two (shiftC_pow_q m (2 ^ a))) (Subgroup.mem_zpowers _)
    (shiftC_moves m (2 ^ a) (Or.inr trivial) (2 ^ (a - 1))
      (fun k hk hkN u v _ => shift_base k hk (Or.inl (by omega)) u v)
      (fun k hk hkN u => shift_mov k hk (by omega) u)) hE K

/-! ## The cyc rung: fusion by one normaliser element -/

/-- **m_cyc(H)**: the best rung with fusion by ⟨σ⟩ for a single σ ∈ N_G(H). -/
noncomputable def cycRung (p : ℕ) (H : Subgroup (Perm V)) : ℕ :=
  (univ.filter (fun σ : Perm V => σ ∈ Subgroup.normalizer (H : Set (Perm V)))).sup
    fun σ => mRung p H (Subgroup.zpowers σ)

/-- **none ≤ cyc ≤ N** at one p-group H. -/
theorem cyc_between {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    (hE : Nonempty (Edge V)) :
    mRung p H ⊥ ≤ cycRung p H ∧ cycRung p H ≤ mRung p H (Subgroup.normalizer (H : Set (Perm V))) := by
  constructor
  · have h1 : (1 : Perm V) ∈ univ.filter (fun σ : Perm V => σ ∈ Subgroup.normalizer (H : Set (Perm V))) := by
      rw [Finset.mem_filter]; exact ⟨mem_univ _, one_mem _⟩
    refine le_trans ?_ (Finset.le_sup (f := fun σ => mRung p H (Subgroup.zpowers σ)) h1)
    exact mRung_mono hH bot_le hE
  · refine Finset.sup_le fun σ hσ => ?_
    rw [Finset.mem_filter] at hσ
    exact mRung_mono hH ((Subgroup.zpowers_le).mpr hσ.2) hE

/-! ## The rungs as maxima over p-groups, and the chain -/

/-- The index set: primes p and nontrivial p-subgroups H. (Every such p is ≤ |Sym(V)|,
`prime_le_of_pgroup`, so the range bound loses nothing.) -/
noncomputable def pIdx : Finset (ℕ × Subgroup (Perm V)) :=
  ((Finset.range (Fintype.card (Perm V) + 1)) ×ˢ univ).filter
    (fun pH => pH.1.Prime ∧ IsPGroup pH.1 pH.2 ∧ pH.2 ≠ ⊥)

theorem prime_le_of_pgroup {p : ℕ} (hp : p.Prime) {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    (hne : H ≠ ⊥) : p ≤ Fintype.card (Perm V) := by
  haveI : Fact p.Prime := ⟨hp⟩
  obtain ⟨k, hk⟩ := (IsPGroup.iff_card).mp hH
  have hk0 : k ≠ 0 := by
    rintro rfl
    exact hne ((Subgroup.card_eq_one).mp (by simpa using hk))
  have h1 : p ≤ p ^ k := by
    calc p = p ^ 1 := (pow_one p).symm
      _ ≤ p ^ k := Nat.pow_le_pow_right hp.pos (by omega)
  have h2 : Nat.card H ≤ Nat.card (Perm V) := Subgroup.card_le_card_group H
  rw [Nat.card_eq_fintype_card (α := Perm V)] at h2
  omega

/-- **μ\*_nm(V)**: the largest least orbit of a nontrivial p-group on the edges. -/
noncomputable def muNm : ℕ := (pIdx (V := V)).sup fun pH => leastOrbit pH.2

/-- **μ\*_{nm,X}(V)**: the largest rung over nontrivial p-groups, with fusion group X(H). -/
noncomputable def muRung (X : Subgroup (Perm V) → Subgroup (Perm V)) : ℕ :=
  (pIdx (V := V)).sup fun pH => mRung pH.1 pH.2 (X pH.2)

theorem mem_pIdx {pH : ℕ × Subgroup (Perm V)} (h : pH ∈ pIdx) :
    pH.1.Prime ∧ IsPGroup pH.1 pH.2 ∧ pH.2 ≠ ⊥ := by
  simp only [pIdx, Finset.mem_filter] at h; exact h.2

/-- **μ\*_nm = μ\*_{nm,none}.** -/
theorem muNm_eq (hE : Nonempty (Edge V)) : muNm (V := V) = muRung (V := V) (fun _ => ⊥) := by
  unfold muNm muRung
  refine Finset.sup_congr rfl fun pH h => ?_
  obtain ⟨hp, hH, -⟩ := mem_pIdx h
  haveI : Fact pH.1.Prime := ⟨hp⟩
  exact (mRung_bot hH hE).symm

theorem muRung_mono {X Y : Subgroup (Perm V) → Subgroup (Perm V)} (hXY : ∀ H, X H ≤ Y H)
    (hE : Nonempty (Edge V)) : muRung (V := V) X ≤ muRung Y := by
  unfold muRung
  refine Finset.sup_mono_fun fun pH h => ?_
  obtain ⟨hp, hH, -⟩ := mem_pIdx h
  haveI : Fact pH.1.Prime := ⟨hp⟩
  exact mRung_mono hH (hXY pH.2) hE

/-- **The chain**: μ\*_nm = μ\*_{nm,none} ≤ μ\*_{nm,N} ≤ μ\*_{nm,N\*} ≤ μ\*_{nm,iso}. -/
theorem muChain (hE : Nonempty (Edge V)) :
    muNm (V := V) = muRung (V := V) (fun _ => ⊥) ∧
      muRung (V := V) (fun _ => ⊥) ≤
        muRung (V := V) (fun H => Subgroup.normalizer (H : Set (Perm V))) ∧
      muRung (V := V) (fun H => Subgroup.normalizer (H : Set (Perm V))) ≤
        muRung (V := V) nStar ∧
      muRung (V := V) nStar ≤ muRung (V := V) (fun _ => ⊤) :=
  ⟨muNm_eq hE, muRung_mono (fun _ => bot_le) hE, muRung_mono normalizer_le_nStar hE,
    muRung_mono (fun _ => le_top) hE⟩

/-- **iso ≤ CR**: a property passing every nontrivial p-group's congruence bounds μ\*_{nm,iso}. -/
theorem muIso_le_of_congr {g : Graph V → Prop} (hinv : InvAll g) (h0 : g ∅)
    (hc : ∀ p (H : Subgroup (Perm V)), p.Prime → IsPGroup p H → H ≠ ⊥ →
      sgnOn (fixG H) g ≡ 0 [ZMOD p]) :
    muRung (V := V) (fun _ => ⊤) ≤ emax g := by
  unfold muRung
  refine Finset.sup_le fun pH h => ?_
  obtain ⟨hp, hH, hne⟩ := mem_pIdx h
  haveI : Fact pH.1.Prime := ⟨hp⟩
  exact iso_le_of_congr hH hinv h0 (hc _ _ hp hH hne)

/-- **iso ≤ CR + bal**: a balanced property bounds μ\*_{nm,iso}. -/
theorem muIso_le_of_balanced {g : Graph V → Prop} (hinv : InvAll g) (h0 : g ∅)
    (hb : Balanced g) : muRung (V := V) (fun _ => ⊤) ≤ emax g :=
  muIso_le_of_congr hinv h0 fun p H hp hH _ => by
    haveI : Fact p.Prime := ⟨hp⟩
    exact congr_of_balanced hH (hinv.inv H) hb

/-- **iso ≤ NE** (under `HypRV`): a non-evasive property with g(∅) bounds μ\*_{nm,iso}. -/
theorem muIso_le_of_nonevasive {Ev : (Graph V → Prop) → Prop} (RV : HypRV Ev)
    {g : Graph V → Prop} (hinv : InvAll g) (h0 : g ∅) (hne : ¬ Ev g) :
    muRung (V := V) (fun _ => ⊤) ≤ emax g :=
  muIso_le_of_balanced hinv h0 (RV.bal g hinv hne)

/-- A moving element in a p-group puts N below every μ\*_{nm,X}. -/
theorem muRung_ge {p : ℕ} (hp : p.Prime) {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    {σ : Perm V} (hσ : σ ∈ H) {N : ℕ} (hN : 2 ≤ N)
    (hmove : ∀ e : Edge V, ∀ k : ℕ, 0 < k → k < N → (σ ^ k) • e ≠ e)
    (hE : Nonempty (Edge V)) (X : Subgroup (Perm V) → Subgroup (Perm V)) :
    N ≤ muRung (V := V) X := by
  haveI : Fact p.Prime := ⟨hp⟩
  have hne : H ≠ ⊥ := by
    intro hb
    rw [hb, Subgroup.mem_bot] at hσ
    obtain ⟨e⟩ := hE
    exact hmove e 1 one_pos (by omega) (by rw [hσ, pow_one, one_smul])
  have hle := prime_le_of_pgroup hp hH hne
  have hmem : (p, H) ∈ pIdx (V := V) := by
    unfold pIdx
    rw [Finset.mem_filter]
    exact ⟨Finset.mem_product.mpr ⟨Finset.mem_range.mpr (Nat.lt_succ_of_le hle),
      Finset.mem_univ _⟩, hp, hH, hne⟩
  have h1 : N ≤ mRung p H (X H) := rung_ge hH hσ hmove hE (X H)
  have h2 : mRung (p, H).1 (p, H).2 (X (p, H).2) ≤ muRung (V := V) X := by
    unfold muRung
    exact Finset.le_sup (f := fun pH : ℕ × Subgroup (Perm V) => mRung pH.1 pH.2 (X pH.2)) hmem
  exact le_trans h1 h2

/-- **μ\*_{nm,X} ≥ p^a on m blocks of size p^a (p odd), for every fusion level X**; in
particular μ\*_nm ≥ p^a (X = ⊥) and μ\*_{nm,iso} ≥ p^a (X = ⊤). -/
theorem muRung_ge_blocks {p a m : ℕ} [hp : Fact p.Prime] (hodd : Odd p) (ha : 1 ≤ a) (hm : 1 ≤ m)
    [NeZero (p ^ a)] (X : Subgroup (Perm (Fin m × ZMod (p ^ a))) →
      Subgroup (Perm (Fin m × ZMod (p ^ a)))) :
    p ^ a ≤ muRung (V := Fin m × ZMod (p ^ a)) X := by
  have hq2 : 2 ≤ p ^ a :=
    le_trans hp.out.two_le (le_trans (pow_one p).symm.le (Nat.pow_le_pow_right hp.out.pos ha))
  exact muRung_ge hp.out (isPGroup_zpowers hp.out (shift_pow_q m (p ^ a)))
    (Subgroup.mem_zpowers _) hq2 (shift_moves m (p ^ a) hodd.pow) (blocks_edge hq2 hm) X

/-- The same with one fixed vertex: μ\*_{nm,X} ≥ p^a at n = m·p^a + 1 (p odd). -/
theorem muRung_ge_cone {p a m : ℕ} [hp : Fact p.Prime] (hodd : Odd p) (ha : 1 ≤ a) (hm : 1 ≤ m)
    [NeZero (p ^ a)] (X : Subgroup (Perm (Option (Fin m × ZMod (p ^ a)))) →
      Subgroup (Perm (Option (Fin m × ZMod (p ^ a))))) :
    p ^ a ≤ muRung (V := Option (Fin m × ZMod (p ^ a))) X := by
  have hq2 : 2 ≤ p ^ a :=
    le_trans hp.out.two_le (le_trans (pow_one p).symm.le (Nat.pow_le_pow_right hp.out.pos ha))
  have hE : Nonempty (Edge (Option (Fin m × ZMod (p ^ a)))) :=
    ⟨⟨s(none, some ((⟨0, by omega⟩ : Fin m), 0)), by rw [Sym2.mk_isDiag_iff]; simp⟩⟩
  exact muRung_ge hp.out (isPGroup_zpowers hp.out (shiftC_pow_q m (p ^ a)))
    (Subgroup.mem_zpowers _) hq2
    (shiftC_moves m (p ^ a) (Or.inr trivial) (p ^ a)
      (fun k hk hkN u v _ => shift_base k hk (Or.inr ⟨hodd.pow, hkN⟩) u v)
      (fun k hk hkN u => shift_mov k hk hkN u)) hE X

/-- **p = 2**: μ\*_{nm,X} ≥ 2^{a−1} on m blocks of size 2^a, for a ≥ 2 (so that 2^{a−1} ≥ 2). -/
theorem muRung_ge_blocks_two {a m : ℕ} (ha : 2 ≤ a) (hm : 1 ≤ m) [NeZero (2 ^ a)]
    (X : Subgroup (Perm (Fin m × ZMod (2 ^ a))) → Subgroup (Perm (Fin m × ZMod (2 ^ a)))) :
    2 ^ (a - 1) ≤ muRung (V := Fin m × ZMod (2 ^ a)) X := by
  have h2 : 2 ≤ 2 ^ a := le_trans (by norm_num) (Nat.pow_le_pow_right (by norm_num) (by omega : 1 ≤ a))
  have hh : 2 ^ a = 2 * 2 ^ (a - 1) := by rw [← pow_succ']; congr 1; omega
  have hN : 2 ≤ 2 ^ (a - 1) :=
    le_trans (by norm_num) (Nat.pow_le_pow_right (by norm_num) (by omega : 1 ≤ a - 1))
  exact muRung_ge Nat.prime_two (isPGroup_zpowers Nat.prime_two (shift_pow_q m (2 ^ a)))
    (Subgroup.mem_zpowers _) hN (fun e k hk hkN => shift_moves_half m (2 ^ a) e k hk (by omega))
    (blocks_edge h2 hm) X

/-! ## p = 2, the upper bound: m(2) ≤ 2^{a−1} on an odd number of blocks

On m blocks of size q = 2h, the only edges with a short ⟨σ⟩-orbit are the antipodal pairs, whose
orbit in block i is the antipodal matching Aᵢ. A nonempty σ-fixed graph with at most h edges is
therefore some Aᵢ; all Aᵢ are isomorphic; so {∅} ∪ (the class of A₀) has 1 + m fixed members, an
even number when m is odd. That witness has e_max = |A₀| ≤ h. -/

/-- In a finite group every zpower is a power. -/
theorem exists_pow_of_zpow {G : Type*} [Group G] [Finite G] (x : G) (z : ℤ) :
    ∃ n : ℕ, x ^ z = x ^ n := by
  have ho : (orderOf x : ℤ) ≠ 0 := by exact_mod_cast (orderOf_pos x).ne'
  refine ⟨(z % orderOf x).toNat, ?_⟩
  rw [← zpow_mod_orderOf, ← zpow_natCast, Int.toNat_of_nonneg (Int.emod_nonneg z ho)]

/-- Each edge orbit is at least N when every σ^k, 0 < k < N, moves the edge. -/
theorem orbE_card_ge {H : Subgroup (Perm V)} {σ : Perm V} (hσ : σ ∈ H) {N : ℕ} (e : Edge V)
    (hmove : ∀ k : ℕ, 0 < k → k < N → (σ ^ k) • e ≠ e) : N ≤ (orbE H e).card := by
  have hsub : (Finset.range N).image (fun k => (σ ^ k) • e) ⊆ orbE H e := by
    intro e' he'
    simp only [Finset.mem_image, Finset.mem_range] at he'
    obtain ⟨k, -, rfl⟩ := he'
    simp only [orbE, Finset.mem_filter, Finset.mem_univ, true_and]
    exact ⟨σ ^ k, H.pow_mem hσ k, rfl⟩
  have key : ∀ i j, i < j → j < N → (σ ^ i) • e = (σ ^ j) • e → False := by
    intro i j hij hjN h
    apply hmove (j - i) (by omega) (by omega)
    have hp : σ ^ j = σ ^ i * σ ^ (j - i) := by rw [← pow_add]; congr 1; omega
    rw [hp, mul_smul] at h
    exact (smul_left_cancel _ h).symm
  have hinj : Set.InjOn (fun k => (σ ^ k) • e) (Finset.range N : Set ℕ) := by
    intro i hi j hj hij
    simp only [Finset.coe_range, Set.mem_Iio] at hi hj
    simp only at hij
    by_contra hne
    rcases lt_or_gt_of_ne hne with h | h
    · exact key i j h hj hij
    · exact key j i h hi hij.symm
  calc N = ((Finset.range N).image (fun k => (σ ^ k) • e)).card := by
        rw [Finset.card_image_of_injOn hinj, Finset.card_range]
    _ ≤ _ := Finset.card_le_card hsub

theorem orbE_eq_of_mem {H : Subgroup (Perm V)} {e e' : Edge V} (h : e ∈ orbE H e') :
    orbE H e = orbE H e' := by
  simp only [orbE, Finset.mem_filter, Finset.mem_univ, true_and] at h
  obtain ⟨g, hg, rfl⟩ := h
  ext e''
  simp only [orbE, Finset.mem_filter, Finset.mem_univ, true_and]
  constructor
  · rintro ⟨k, hk, rfl⟩; exact ⟨k * g, H.mul_mem hk hg, mul_smul _ _ _⟩
  · rintro ⟨k, hk, rfl⟩
    refine ⟨k * g⁻¹, H.mul_mem hk (H.inv_mem hg), ?_⟩
    rw [mul_smul, inv_smul_smul]

section Antipodal

variable (m h : ℕ) [NeZero (2 * h)]

/-- The antipodal pair of block i. -/
def eA (hh : 1 ≤ h) (i : Fin m) : Edge (Fin m × ZMod (2 * h)) :=
  ⟨s((i, 0), (i, (h : ZMod (2 * h)))), by
    rw [Sym2.mk_isDiag_iff]
    intro hc
    have h2 := congrArg Prod.snd hc
    simp only at h2
    have := (ZMod.natCast_eq_zero_iff h (2 * h)).mp h2.symm
    have := Nat.le_of_dvd (by omega) this; omega⟩

/-- The antipodal matching Aᵢ: the ⟨σ⟩-orbit of the antipodal pair of block i. -/
noncomputable def Aant (hh : 1 ≤ h) (i : Fin m) : Graph (Fin m × ZMod (2 * h)) :=
  orbE (Subgroup.zpowers (shift m (2 * h))) (eA m h hh i)

theorem shift_pow_fst (n : ℕ) (u : Fin m × ZMod (2 * h)) : ((shift m (2 * h) ^ n) u).1 = u.1 := by
  rw [shift_pow]

/-- σ^h fixes the antipodal pair. -/
theorem shift_h_eA (hh : 1 ≤ h) (i : Fin m) : (shift m (2 * h) ^ h) • eA m h hh i = eA m h hh i := by
  apply Subtype.ext
  show Sym2.map (shift m (2 * h) ^ h) s((i, 0), (i, (h : ZMod (2 * h)))) =
    s((i, 0), (i, (h : ZMod (2 * h))))
  rw [Sym2.map_mk, shift_pow, shift_pow]
  simp only [zero_add]
  have : ((h : ZMod (2 * h)) + h) = 0 := by
    have := ZMod.natCast_self (2 * h); push_cast at this; linear_combination this
  rw [this]
  exact Sym2.eq_swap

theorem card_Aant_le (hh : 1 ≤ h) (i : Fin m) : (Aant m h hh i).card ≤ h := by
  have hsub : Aant m h hh i ⊆ (Finset.range h).image (fun k => (shift m (2 * h) ^ k) • eA m h hh i) := by
    intro e he
    simp only [Aant, orbE, Finset.mem_filter, Finset.mem_univ, true_and] at he
    obtain ⟨g, hg, rfl⟩ := he
    obtain ⟨z, rfl⟩ := Subgroup.mem_zpowers_iff.mp hg
    obtain ⟨n, hn⟩ := exists_pow_of_zpow (shift m (2 * h)) z
    rw [hn]
    simp only [Finset.mem_image, Finset.mem_range]
    refine ⟨n % h, Nat.mod_lt _ (by omega), ?_⟩
    have hdec : shift m (2 * h) ^ n = shift m (2 * h) ^ (n % h) * (shift m (2 * h) ^ h) ^ (n / h) := by
      rw [← pow_mul, ← pow_add]; congr 1; exact (Nat.mod_add_div n h).symm
    have hfix : ∀ t : ℕ, ((shift m (2 * h) ^ h) ^ t) • eA m h hh i = eA m h hh i := by
      intro t; induction t with
      | zero => simp
      | succ t ih => rw [pow_succ, mul_smul, shift_h_eA, ih]
    rw [hdec, mul_smul, hfix]
  exact (Finset.card_le_card hsub).trans (Finset.card_image_le.trans (by simp))

theorem card_Aant_ge (hh : 1 ≤ h) (i : Fin m) : h ≤ (Aant m h hh i).card :=
  orbE_card_ge (Subgroup.mem_zpowers _) _ fun k hk hkh =>
    shift_moves_half m (2 * h) _ k hk (by omega)

/-- An edge fixed by some σ^k, 0 < k < 2h, is antipodal: it lies in some Aᵢ. -/
theorem mem_Aant_of_fixed (hh : 1 ≤ h) (e : Edge (Fin m × ZMod (2 * h))) (k : ℕ) (hk : 0 < k)
    (hkq : k < 2 * h) (hfix : (shift m (2 * h) ^ k) • e = e) : ∃ i, e ∈ Aant m h hh i := by
  obtain ⟨z, hz⟩ := e
  have h' : Sym2.map (shift m (2 * h) ^ k) z = z := congrArg Subtype.val hfix
  clear hfix
  revert h' hz
  refine Sym2.ind (motive := fun z => ∀ hz : ¬ z.IsDiag, Sym2.map (shift m (2 * h) ^ k) z = z →
    ∃ i, (⟨z, hz⟩ : Edge (Fin m × ZMod (2 * h))) ∈ Aant m h hh i) ?_ z
  intro u v hz h'
  rw [Sym2.map_mk, Sym2.eq_iff] at h'
  rcases h' with ⟨h1, -⟩ | ⟨h1, h2⟩
  · exact absurd h1 (shift_mov k hk hkq u)
  · rw [shift_pow] at h1 h2
    have e1 := congrArg Prod.snd h1
    have e2 := congrArg Prod.snd h2
    have b1 := congrArg Prod.fst h1
    simp only at e1 e2 b1
    have h2k : ((2 * k : ℕ) : ZMod (2 * h)) = 0 := by push_cast; linear_combination e1 + e2
    have hd := (ZMod.natCast_eq_zero_iff (2 * k) (2 * h)).mp h2k
    have hkh : k = h := by
      obtain ⟨c, hc⟩ := hd
      rcases c with _ | _ | c
      · omega
      · omega
      · nlinarith
    subst hkh
    refine ⟨u.1, ?_⟩
    simp only [Aant, orbE, Finset.mem_filter, Finset.mem_univ, true_and]
    refine ⟨shift m (2 * k) ^ u.2.val, Subgroup.pow_mem _ (Subgroup.mem_zpowers _) _, ?_⟩
    apply Subtype.ext
    show Sym2.map (shift m (2 * k) ^ u.2.val) s((u.1, 0), (u.1, (k : ZMod (2 * k)))) = s(u, v)
    rw [Sym2.map_mk, shift_pow, shift_pow]
    have hv : v = (u.1, u.2 + k) := (Prod.ext (by simpa using b1.symm) (by simpa using e1.symm))
    rw [hv]
    have hu : ((u.2.val : ℕ) : ZMod (2 * k)) = u.2 := ZMod.natCast_zmod_val u.2
    congr 1
    · ext <;> simp [hu]
    · ext <;> simp [hu, add_comm]

/-- **A nonempty fixed graph with at most h edges is some Aᵢ.** -/
theorem fixed_small_eq_Aant (hh : 1 ≤ h) (x : Graph (Fin m × ZMod (2 * h)))
    (hx : x ∈ fixG (Subgroup.zpowers (shift m (2 * h)))) (hne : x ≠ ∅) (hc : x.card ≤ h) :
    ∃ i, x = Aant m h hh i := by
  obtain ⟨e, he⟩ := Finset.ne_empty_iff_nonempty.mp hne
  have hsub := orbE_subset hx he
  by_cases hall : ∀ k : ℕ, 0 < k → k < 2 * h → (shift m (2 * h) ^ k) • e ≠ e
  · have := orbE_card_ge (Subgroup.mem_zpowers _) e hall
    have := Finset.card_le_card hsub
    omega
  · push Not at hall
    obtain ⟨k, hk, hkq, hfix⟩ := hall
    obtain ⟨i, hi⟩ := mem_Aant_of_fixed m h hh e k hk hkq hfix
    refine ⟨i, ?_⟩
    have heq : orbE (Subgroup.zpowers (shift m (2 * h))) e = Aant m h hh i := orbE_eq_of_mem hi
    rw [heq] at hsub
    exact (Finset.eq_of_subset_of_card_le hsub (hc.trans (card_Aant_ge m h hh i))).symm

/-- The block transposition swapping blocks i and j. -/
def blockSwap (i j : Fin m) : Perm (Fin m × ZMod (2 * h)) :=
  Equiv.prodCongr (Equiv.swap i j) (Equiv.refl _)

theorem blockSwap_comm (i j : Fin m) : blockSwap m h i j * shift m (2 * h) =
    shift m (2 * h) * blockSwap m h i j := by
  ext u <;> simp [blockSwap, shift]

theorem blockSwap_normalizer (i j : Fin m) :
    blockSwap m h i j ∈ Subgroup.normalizer
      ((Subgroup.zpowers (shift m (2 * h)) : Subgroup (Perm (Fin m × ZMod (2 * h)))) :
        Set (Perm (Fin m × ZMod (2 * h)))) := by
  rw [Subgroup.mem_normalizer_iff]
  intro g
  have hc : ∀ z : ℤ, blockSwap m h i j * shift m (2 * h) ^ z * (blockSwap m h i j)⁻¹ =
      shift m (2 * h) ^ z := by
    intro z
    have hcomm : Commute (blockSwap m h i j) (shift m (2 * h)) := blockSwap_comm m h i j
    rw [(hcomm.zpow_right z).eq, mul_assoc, mul_inv_cancel, mul_one]
  constructor
  · intro hg
    obtain ⟨z, rfl⟩ := Subgroup.mem_zpowers_iff.mp hg
    rw [hc]; exact Subgroup.zpow_mem_zpowers _ _
  · intro hg
    obtain ⟨z, hz⟩ := Subgroup.mem_zpowers_iff.mp hg
    have hcomm : Commute (blockSwap m h i j) (shift m (2 * h)) := blockSwap_comm m h i j
    have e : g = (blockSwap m h i j)⁻¹ * (blockSwap m h i j * g * (blockSwap m h i j)⁻¹) *
        blockSwap m h i j := by group
    rw [e, ← hz, ((hcomm.inv_left).zpow_right z).eq, mul_assoc, inv_mul_cancel, mul_one]
    exact Subgroup.zpow_mem_zpowers _ _

theorem blockSwap_Aant (hh : 1 ≤ h) (i : Fin m) (j : Fin m) :
    blockSwap m h i j • Aant m h hh i = Aant m h hh j := by
  unfold Aant
  rw [smul_orbE_of_normalizer (blockSwap_normalizer m h i j)]
  congr 1
  apply Subtype.ext
  show Sym2.map (blockSwap m h i j) s((i, 0), (i, (h : ZMod (2 * h)))) =
    s((j, 0), (j, (h : ZMod (2 * h))))
  rw [Sym2.map_mk]; simp [blockSwap]

theorem Aant_injective (hh : 1 ≤ h) : Function.Injective (Aant m h hh) := by
  intro i j hij
  have hi : eA m h hh i ∈ Aant m h hh j := hij ▸ mem_orbE_self _ _
  simp only [Aant, orbE, Finset.mem_filter, Finset.mem_univ, true_and] at hi
  obtain ⟨g, hg, hge⟩ := hi
  obtain ⟨z, rfl⟩ := Subgroup.mem_zpowers_iff.mp hg
  obtain ⟨n, hn⟩ := exists_pow_of_zpow (shift m (2 * h)) z
  rw [hn] at hge
  have := congrArg Subtype.val hge
  change Sym2.map (shift m (2 * h) ^ n) s((j, 0), (j, (h : ZMod (2 * h)))) =
    s((i, 0), (i, (h : ZMod (2 * h)))) at this
  rw [Sym2.map_mk, Sym2.eq_iff, shift_pow, shift_pow] at this
  rcases this with ⟨h1, -⟩ | ⟨h1, -⟩
  · exact (congrArg Prod.fst h1).symm
  · exact (congrArg Prod.fst h1).symm

theorem neg_one_pow_modEq_two (k : ℕ) : (-1 : ℤ) ^ k ≡ 1 [ZMOD 2] := by
  rcases Nat.even_or_odd k with he | ho
  · rw [he.neg_one_pow]
  · rw [ho.neg_one_pow]; decide

theorem sum_neg_one_pow_modEq_two {α : Type*} (S : Finset α) (f : α → ℕ) :
    ∑ x ∈ S, (-1 : ℤ) ^ f x ≡ S.card [ZMOD 2] := by
  induction S using Finset.induction_on with
  | empty => simp
  | insert a S ha ih =>
    rw [Finset.sum_insert ha, Finset.card_insert_of_notMem ha]
    push_cast
    exact Int.ModEq.add (neg_one_pow_modEq_two _) ih |>.trans (by rw [add_comm])

/-- **m(2) ≤ h on an odd number m of blocks of size 2h**: the iso rung of the shift group is at
most h. -/
theorem mRung_two_le (hh : 1 ≤ h) (hm : Odd m) :
    mRung 2 (Subgroup.zpowers (shift m (2 * h))) ⊤ ≤ h := by
  have hm1 : 1 ≤ m := hm.pos
  set H := Subgroup.zpowers (shift m (2 * h))
  set i0 : Fin m := ⟨0, hm1⟩
  set A0 := Aant m h hh i0
  set g : Graph (Fin m × ZMod (2 * h)) → Prop :=
    fun x => x = ∅ ∨ ∃ τ : Perm (Fin m × ZMod (2 * h)), τ • A0 = x
  have hginv : ∀ (σ : Perm (Fin m × ZMod (2 * h))) x, g (σ • x) ↔ g x := by
    intro σ x
    constructor
    · rintro (h1 | ⟨τ, hτ⟩)
      · left
        have := congrArg (fun y => σ⁻¹ • y) h1
        simpa using this
      · right; exact ⟨σ⁻¹ * τ, by rw [mul_smul, hτ, inv_smul_smul]⟩
    · rintro (rfl | ⟨τ, rfl⟩)
      · left; simp
      · right; exact ⟨σ * τ, mul_smul _ _ _⟩
  -- the true fixed graphs are ∅ and the Aᵢ
  have hS : (fixG H).filter g = insert ∅ (univ.image (Aant m h hh)) := by
    ext x
    simp only [Finset.mem_filter, Finset.mem_insert, Finset.mem_image, Finset.mem_univ, true_and]
    constructor
    · rintro ⟨hx, rfl | ⟨τ, rfl⟩⟩
      · left; rfl
      · right
        by_cases hne : τ • A0 = ∅
        · exfalso
          have hc0 : A0.card = 0 := by rw [← card_smul τ A0, hne]; rfl
          have hc1 : h ≤ A0.card := card_Aant_ge m h hh i0
          omega
        obtain ⟨i, hi⟩ := fixed_small_eq_Aant m h hh _ hx hne
          (by rw [card_smul]; exact card_Aant_le m h hh i0)
        exact ⟨i, hi.symm⟩
    · rintro (rfl | ⟨i, rfl⟩)
      · exact ⟨by simp [fixG], Or.inl rfl⟩
      · exact ⟨orbE_fixed _ _, Or.inr ⟨blockSwap m h i0 i, blockSwap_Aant m h hh i0 i⟩⟩
  have hnot : (∅ : Graph _) ∉ univ.image (Aant m h hh) := by
    simp only [Finset.mem_image, Finset.mem_univ, true_and, not_exists]
    intro i hi
    have := card_Aant_ge m h hh i
    rw [hi] at this; simp at this; omega
  apply Nat.sInf_le
  refine ⟨g, Or.inl rfl, fun x _ y _ σ _ hxy => by rw [← hxy]; exact (hginv σ x).symm, ?_, ?_⟩
  · have key : sgnOn (fixG H) g = ∑ x ∈ insert ∅ (univ.image (Aant m h hh)), (-1 : ℤ) ^ x.card := by
      unfold sgnOn
      exact Finset.sum_congr (by convert hS using 2) (fun _ _ => rfl)
    rw [key]
    have hc := sum_neg_one_pow_modEq_two (insert ∅ (univ.image (Aant m h hh))) Finset.card
    refine hc.trans ?_
    rw [Finset.card_insert_of_notMem hnot, Finset.card_image_of_injective _ (Aant_injective m h hh),
      Finset.card_univ, Fintype.card_fin]
    obtain ⟨c, hc⟩ := hm
    rw [hc]; push_cast
    rw [Int.modEq_iff_dvd]; exact ⟨-(c + 1), by ring⟩
  · rintro x _ (rfl | ⟨τ, rfl⟩)
    · simp
    · rw [card_smul]; exact card_Aant_le m h hh i0

end Antipodal

/-- **m(2) = 2^{a−1} exactly on an odd number m of blocks of size 2^a** (a ≥ 1). -/
theorem mFull_two_eq {a m : ℕ} (ha : 1 ≤ a) (hm : Odd m) [NeZero (2 * 2 ^ (a - 1))] :
    mFull (V := Fin m × ZMod (2 * 2 ^ (a - 1))) 2 = 2 ^ (a - 1) := by
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have hh : 1 ≤ 2 ^ (a - 1) := Nat.one_le_two_pow
  have hq : shift m (2 * 2 ^ (a - 1)) ^ (2 ^ a) = 1 := by
    have : 2 ^ a = 2 * 2 ^ (a - 1) := by rw [← pow_succ']; congr 1; omega
    rw [this]; exact shift_pow_q _ _
  have hP := isPGroup_zpowers Nat.prime_two hq
  have hE := blocks_edge (m := m) (q := 2 * 2 ^ (a - 1)) (by omega) hm.pos
  rw [← mRung_top hP hE]
  apply le_antisymm (mRung_two_le m (2 ^ (a - 1)) hh hm)
  exact rung_ge hP (Subgroup.mem_zpowers _)
    (fun e k hk hkN => shift_moves_half m (2 * 2 ^ (a - 1)) e k hk (by omega)) hE ⊤

/-! ## p = 2, the cone version: m(2) = 2^{a−1} at n = m·2^a + 1 (m odd)

The same argument with one fixed vertex: edges to the fixed vertex have full-length orbits, so the
short orbits are still the antipodal matchings of the blocks. -/

section ConeAntipodal

variable (m h : ℕ) [NeZero (2 * h)]

/-- The antipodal pair of block i, in the cone. -/
def eAC (hh : 1 ≤ h) (i : Fin m) : Edge (Option (Fin m × ZMod (2 * h))) :=
  ⟨s(some (i, 0), some (i, (h : ZMod (2 * h)))), by
    rw [Sym2.mk_isDiag_iff]
    intro hc
    have h1 := Option.some_injective _ hc
    have h2 := congrArg Prod.snd h1
    simp only at h2
    have := (ZMod.natCast_eq_zero_iff h (2 * h)).mp h2.symm
    have := Nat.le_of_dvd (by omega) this; omega⟩

noncomputable def AantC (hh : 1 ≤ h) (i : Fin m) : Graph (Option (Fin m × ZMod (2 * h))) :=
  orbE (Subgroup.zpowers (shiftC m (2 * h))) (eAC m h hh i)

theorem shiftC_h_eAC (hh : 1 ≤ h) (i : Fin m) :
    (shiftC m (2 * h) ^ h) • eAC m h hh i = eAC m h hh i := by
  apply Subtype.ext
  show Sym2.map (shiftC m (2 * h) ^ h) s(some (i, 0), some (i, (h : ZMod (2 * h)))) =
    s(some (i, 0), some (i, (h : ZMod (2 * h))))
  rw [Sym2.map_mk, shiftC_pow, shiftC_pow]
  simp only [Option.map_some, shift_pow, zero_add]
  have : ((h : ZMod (2 * h)) + h) = 0 := by
    have := ZMod.natCast_self (2 * h); push_cast at this; linear_combination this
  rw [this]
  exact Sym2.eq_swap

theorem card_AantC_le (hh : 1 ≤ h) (i : Fin m) : (AantC m h hh i).card ≤ h := by
  have hsub : AantC m h hh i ⊆
      (Finset.range h).image (fun k => (shiftC m (2 * h) ^ k) • eAC m h hh i) := by
    intro e he
    simp only [AantC, orbE, Finset.mem_filter, Finset.mem_univ, true_and] at he
    obtain ⟨g, hg, rfl⟩ := he
    obtain ⟨z, rfl⟩ := Subgroup.mem_zpowers_iff.mp hg
    obtain ⟨n, hn⟩ := exists_pow_of_zpow (shiftC m (2 * h)) z
    rw [hn]
    simp only [Finset.mem_image, Finset.mem_range]
    refine ⟨n % h, Nat.mod_lt _ (by omega), ?_⟩
    have hdec : shiftC m (2 * h) ^ n =
        shiftC m (2 * h) ^ (n % h) * (shiftC m (2 * h) ^ h) ^ (n / h) := by
      rw [← pow_mul, ← pow_add]; congr 1; exact (Nat.mod_add_div n h).symm
    have hfix : ∀ t : ℕ, ((shiftC m (2 * h) ^ h) ^ t) • eAC m h hh i = eAC m h hh i := by
      intro t; induction t with
      | zero => simp
      | succ t ih => rw [pow_succ, mul_smul, shiftC_h_eAC, ih]
    rw [hdec, mul_smul, hfix]
  exact (Finset.card_le_card hsub).trans (Finset.card_image_le.trans (by simp))

theorem shiftC_moves_half : ∀ e : Edge (Option (Fin m × ZMod (2 * h))), ∀ k : ℕ, 0 < k →
    k < h → (shiftC m (2 * h) ^ k) • e ≠ e :=
  shiftC_moves m (2 * h) (Or.inr trivial) h
    (fun k hk hkN u v _ => shift_base k hk (Or.inl (by omega)) u v)
    (fun k hk hkN u => shift_mov k hk (by omega) u)

theorem card_AantC_ge (hh : 1 ≤ h) (i : Fin m) : h ≤ (AantC m h hh i).card :=
  orbE_card_ge (Subgroup.mem_zpowers _) _ fun k hk hkh => shiftC_moves_half m h _ k hk hkh

theorem mem_AantC_of_fixed (hh : 1 ≤ h) (e : Edge (Option (Fin m × ZMod (2 * h)))) (k : ℕ)
    (hk : 0 < k) (hkq : k < 2 * h) (hfix : (shiftC m (2 * h) ^ k) • e = e) :
    ∃ i, e ∈ AantC m h hh i := by
  obtain ⟨z, hz⟩ := e
  have h' : Sym2.map (shiftC m (2 * h) ^ k) z = z := congrArg Subtype.val hfix
  clear hfix
  revert h' hz
  refine Sym2.ind (motive := fun z => ∀ hz : ¬ z.IsDiag, Sym2.map (shiftC m (2 * h) ^ k) z = z →
    ∃ i, (⟨z, hz⟩ : Edge (Option (Fin m × ZMod (2 * h)))) ∈ AantC m h hh i) ?_ z
  intro u v hz h'
  rw [Sym2.map_mk, Sym2.eq_iff, shiftC_pow, shiftC_pow] at h'
  rcases u with _ | u <;> rcases v with _ | v
  · exact absurd rfl (by rw [Sym2.mk_isDiag_iff] at hz; exact hz)
  · rcases h' with ⟨-, h2⟩ | ⟨h1, -⟩
    · exact absurd (Option.some_injective _ h2) (shift_mov k hk hkq v)
    · simp at h1
  · rcases h' with ⟨h1, -⟩ | ⟨h1, -⟩
    · exact absurd (Option.some_injective _ h1) (shift_mov k hk hkq u)
    · simp at h1
  · rcases h' with ⟨h1, -⟩ | ⟨h1, h2⟩
    · exact absurd (Option.some_injective _ h1) (shift_mov k hk hkq u)
    · have h1' := Option.some_injective _ h1
      have h2' := Option.some_injective _ h2
      rw [shift_pow] at h1' h2'
      have e1 := congrArg Prod.snd h1'
      have e2 := congrArg Prod.snd h2'
      have b1 := congrArg Prod.fst h1'
      simp only at e1 e2 b1
      have h2k : ((2 * k : ℕ) : ZMod (2 * h)) = 0 := by push_cast; linear_combination e1 + e2
      have hd := (ZMod.natCast_eq_zero_iff (2 * k) (2 * h)).mp h2k
      have hkh : k = h := by
        obtain ⟨c, hc⟩ := hd
        rcases c with _ | _ | c
        · omega
        · omega
        · nlinarith
      subst hkh
      refine ⟨u.1, ?_⟩
      simp only [AantC, orbE, Finset.mem_filter, Finset.mem_univ, true_and]
      refine ⟨shiftC m (2 * k) ^ u.2.val, Subgroup.pow_mem _ (Subgroup.mem_zpowers _) _, ?_⟩
      apply Subtype.ext
      show Sym2.map (shiftC m (2 * k) ^ u.2.val)
          s(some (u.1, 0), some (u.1, (k : ZMod (2 * k)))) = s(some u, some v)
      rw [Sym2.map_mk, shiftC_pow, shiftC_pow]
      simp only [Option.map_some]
      rw [shift_pow, shift_pow]
      have hv : v = (u.1, u.2 + k) := (Prod.ext (by simpa using b1.symm) (by simpa using e1.symm))
      rw [hv]
      have hu : ((u.2.val : ℕ) : ZMod (2 * k)) = u.2 := ZMod.natCast_zmod_val u.2
      congr 1
      · congr 1; ext <;> simp [hu]
      · congr 1; ext <;> simp [hu, add_comm]

theorem fixed_small_eq_AantC (hh : 1 ≤ h) (x : Graph (Option (Fin m × ZMod (2 * h))))
    (hx : x ∈ fixG (Subgroup.zpowers (shiftC m (2 * h)))) (hne : x ≠ ∅) (hc : x.card ≤ h) :
    ∃ i, x = AantC m h hh i := by
  obtain ⟨e, he⟩ := Finset.ne_empty_iff_nonempty.mp hne
  have hsub := orbE_subset hx he
  by_cases hall : ∀ k : ℕ, 0 < k → k < 2 * h → (shiftC m (2 * h) ^ k) • e ≠ e
  · have := orbE_card_ge (Subgroup.mem_zpowers _) e hall
    have := Finset.card_le_card hsub
    omega
  · push Not at hall
    obtain ⟨k, hk, hkq, hfix⟩ := hall
    obtain ⟨i, hi⟩ := mem_AantC_of_fixed m h hh e k hk hkq hfix
    refine ⟨i, ?_⟩
    have heq : orbE (Subgroup.zpowers (shiftC m (2 * h))) e = AantC m h hh i := orbE_eq_of_mem hi
    rw [heq] at hsub
    exact (Finset.eq_of_subset_of_card_le hsub (hc.trans (card_AantC_ge m h hh i))).symm

/-- The block transposition on the cone (fixing the extra vertex). -/
def blockSwapC (i j : Fin m) : Perm (Option (Fin m × ZMod (2 * h))) :=
  Equiv.optionCongr (blockSwap m h i j)

theorem blockSwapC_comm (i j : Fin m) : Commute (blockSwapC m h i j) (shiftC m (2 * h)) := by
  have hc := blockSwap_comm m h i j
  show blockSwapC m h i j * shiftC m (2 * h) = shiftC m (2 * h) * blockSwapC m h i j
  ext u : 1
  rcases u with _ | u
  · simp [blockSwapC, shiftC]
  · have := congrArg (fun f : Perm _ => f u) hc
    simp only [Perm.mul_apply] at this
    simp [blockSwapC, shiftC, Perm.mul_apply, this]

theorem blockSwapC_normalizer (i j : Fin m) :
    blockSwapC m h i j ∈ Subgroup.normalizer
      ((Subgroup.zpowers (shiftC m (2 * h)) : Subgroup (Perm (Option (Fin m × ZMod (2 * h))))) :
        Set (Perm (Option (Fin m × ZMod (2 * h))))) := by
  rw [Subgroup.mem_normalizer_iff]
  intro g
  have hcomm := blockSwapC_comm m h i j
  constructor
  · intro hg
    obtain ⟨z, rfl⟩ := Subgroup.mem_zpowers_iff.mp hg
    rw [(hcomm.zpow_right z).eq, mul_assoc, mul_inv_cancel, mul_one]
    exact Subgroup.zpow_mem_zpowers _ _
  · intro hg
    obtain ⟨z, hz⟩ := Subgroup.mem_zpowers_iff.mp hg
    have e : g = (blockSwapC m h i j)⁻¹ * (blockSwapC m h i j * g * (blockSwapC m h i j)⁻¹) *
        blockSwapC m h i j := by group
    rw [e, ← hz, ((hcomm.inv_left).zpow_right z).eq, mul_assoc, inv_mul_cancel, mul_one]
    exact Subgroup.zpow_mem_zpowers _ _

theorem blockSwapC_AantC (hh : 1 ≤ h) (i j : Fin m) :
    blockSwapC m h i j • AantC m h hh i = AantC m h hh j := by
  unfold AantC
  rw [smul_orbE_of_normalizer (blockSwapC_normalizer m h i j)]
  congr 1
  apply Subtype.ext
  show Sym2.map (blockSwapC m h i j) s(some (i, 0), some (i, (h : ZMod (2 * h)))) =
    s(some (j, 0), some (j, (h : ZMod (2 * h))))
  rw [Sym2.map_mk]; simp [blockSwapC, blockSwap]

theorem AantC_injective (hh : 1 ≤ h) : Function.Injective (AantC m h hh) := by
  intro i j hij
  have hi : eAC m h hh i ∈ AantC m h hh j := hij ▸ mem_orbE_self _ _
  simp only [AantC, orbE, Finset.mem_filter, Finset.mem_univ, true_and] at hi
  obtain ⟨g, hg, hge⟩ := hi
  obtain ⟨z, rfl⟩ := Subgroup.mem_zpowers_iff.mp hg
  obtain ⟨n, hn⟩ := exists_pow_of_zpow (shiftC m (2 * h)) z
  rw [hn] at hge
  have := congrArg Subtype.val hge
  change Sym2.map (shiftC m (2 * h) ^ n) s(some (j, 0), some (j, (h : ZMod (2 * h)))) =
    s(some (i, 0), some (i, (h : ZMod (2 * h)))) at this
  rw [Sym2.map_mk, Sym2.eq_iff, shiftC_pow, shiftC_pow] at this
  simp only [Option.map_some, Option.some.injEq] at this
  rcases this with ⟨h1, -⟩ | ⟨h1, -⟩
  · rw [shift_pow] at h1; exact (congrArg Prod.fst h1).symm
  · rw [shift_pow] at h1; exact (congrArg Prod.fst h1).symm

theorem mRungC_two_le (hh : 1 ≤ h) (hm : Odd m) :
    mRung 2 (Subgroup.zpowers (shiftC m (2 * h))) ⊤ ≤ h := by
  have hm1 : 1 ≤ m := hm.pos
  set H := Subgroup.zpowers (shiftC m (2 * h))
  set i0 : Fin m := ⟨0, hm1⟩
  set A0 := AantC m h hh i0
  set g : Graph (Option (Fin m × ZMod (2 * h))) → Prop :=
    fun x => x = ∅ ∨ ∃ τ : Perm (Option (Fin m × ZMod (2 * h))), τ • A0 = x
  have hginv : ∀ (σ : Perm (Option (Fin m × ZMod (2 * h)))) x, g (σ • x) ↔ g x := by
    intro σ x
    constructor
    · rintro (h1 | ⟨τ, hτ⟩)
      · left
        have := congrArg (fun y => σ⁻¹ • y) h1
        simpa using this
      · right; exact ⟨σ⁻¹ * τ, by rw [mul_smul, hτ, inv_smul_smul]⟩
    · rintro (rfl | ⟨τ, rfl⟩)
      · left; simp
      · right; exact ⟨σ * τ, mul_smul _ _ _⟩
  have hS : (fixG H).filter g = insert ∅ (univ.image (AantC m h hh)) := by
    ext x
    simp only [Finset.mem_filter, Finset.mem_insert, Finset.mem_image, Finset.mem_univ, true_and]
    constructor
    · rintro ⟨hx, rfl | ⟨τ, rfl⟩⟩
      · left; rfl
      · right
        by_cases hne : τ • A0 = ∅
        · exfalso
          have hc0 : A0.card = 0 := by rw [← card_smul τ A0, hne]; rfl
          have hc1 : h ≤ A0.card := card_AantC_ge m h hh i0
          omega
        obtain ⟨i, hi⟩ := fixed_small_eq_AantC m h hh _ hx hne
          (by rw [card_smul]; exact card_AantC_le m h hh i0)
        exact ⟨i, hi.symm⟩
    · rintro (rfl | ⟨i, rfl⟩)
      · exact ⟨by simp [fixG], Or.inl rfl⟩
      · exact ⟨orbE_fixed _ _, Or.inr ⟨blockSwapC m h i0 i, blockSwapC_AantC m h hh i0 i⟩⟩
  have hnot : (∅ : Graph _) ∉ univ.image (AantC m h hh) := by
    simp only [Finset.mem_image, Finset.mem_univ, true_and, not_exists]
    intro i hi
    have := card_AantC_ge m h hh i
    rw [hi] at this; simp at this; omega
  apply Nat.sInf_le
  refine ⟨g, Or.inl rfl, fun x _ y _ σ _ hxy => by rw [← hxy]; exact (hginv σ x).symm, ?_, ?_⟩
  · have key : sgnOn (fixG H) g = ∑ x ∈ insert ∅ (univ.image (AantC m h hh)), (-1 : ℤ) ^ x.card := by
      unfold sgnOn
      exact Finset.sum_congr (by convert hS using 2) (fun _ _ => rfl)
    rw [key]
    have hc := sum_neg_one_pow_modEq_two (insert ∅ (univ.image (AantC m h hh))) Finset.card
    refine hc.trans ?_
    rw [Finset.card_insert_of_notMem hnot,
      Finset.card_image_of_injective _ (AantC_injective m h hh), Finset.card_univ, Fintype.card_fin]
    obtain ⟨c, hc⟩ := hm
    rw [hc]; push_cast
    rw [Int.modEq_iff_dvd]; exact ⟨-(c + 1), by ring⟩
  · rintro x _ (rfl | ⟨τ, rfl⟩)
    · simp
    · rw [card_smul]; exact card_AantC_le m h hh i0

end ConeAntipodal

/-- **m(2) = 2^{a−1} exactly at n = m·2^a + 1, m odd** (a ≥ 1): the cone version. -/
theorem mFullC_two_eq {a m : ℕ} (ha : 1 ≤ a) (hm : Odd m) [NeZero (2 * 2 ^ (a - 1))] :
    mFull (V := Option (Fin m × ZMod (2 * 2 ^ (a - 1)))) 2 = 2 ^ (a - 1) := by
  haveI : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have hh : 1 ≤ 2 ^ (a - 1) := Nat.one_le_two_pow
  have hq : shiftC m (2 * 2 ^ (a - 1)) ^ (2 ^ a) = 1 := by
    have : 2 ^ a = 2 * 2 ^ (a - 1) := by rw [← pow_succ']; congr 1; omega
    rw [this]; exact shiftC_pow_q _ _
  have hP := isPGroup_zpowers Nat.prime_two hq
  have hE : Nonempty (Edge (Option (Fin m × ZMod (2 * 2 ^ (a - 1))))) :=
    ⟨⟨s(none, some ((⟨0, hm.pos⟩ : Fin m), 0)), by rw [Sym2.mk_isDiag_iff]; simp⟩⟩
  rw [← mRung_top hP hE]
  apply le_antisymm (mRungC_two_le m (2 ^ (a - 1)) hh hm)
  exact rung_ge hP (Subgroup.mem_zpowers _)
    (fun e k hk hkN => shiftC_moves_half m (2 ^ (a - 1)) e k hk hkN) hE ⊤

end NMLadder
