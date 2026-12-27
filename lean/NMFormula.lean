import NMLadder

/-!
# The μ\*_nm formula, upper half (`rv-mismatched-endpoints.md`, "A closed formula for μ\*_nm")

For a p-group H on n vertices, H's least orbit on edges is at most w_p(n − f) for some f ∈ {0, 1},
where w_p(m) = p^{ν_p(m)} for odd p and w₂(m) = 2^{ν₂(m)−1} (or 1, when two vertices are fixed).

* Odd p: a point stabiliser H_x fixes some y ≠ x in x's orbit A (|A| − 1 ≢ 0 mod p), so the edge
  {x, y} has orbit at most |A|.
* p = 2: the degrees at x of the edge orbits inside A sum to |A| − 1, which is odd; each degree is a
  power of 2 (|A|·deg = 2·|orbit|), so one is 1, and that orbit has |A|/2 edges.
* The least non-trivial vertex orbit divides n − f.
-/

open Equiv Finset Classical Pointwise

namespace NMLadder

set_option linter.unusedSectionVars false

variable {V : Type*} [Fintype V] [DecidableEq V]

/-- The H-orbit of a vertex. -/
noncomputable def orbV (H : Subgroup (Perm V)) (x : V) : Finset V :=
  univ.filter (fun y => ∃ h ∈ H, h x = y)

theorem mem_orbV_self (H : Subgroup (Perm V)) (x : V) : x ∈ orbV H x := by
  simp only [orbV, Finset.mem_filter, Finset.mem_univ, true_and]; exact ⟨1, H.one_mem, rfl⟩

theorem orbV_eq_of_mem {H : Subgroup (Perm V)} {x y : V} (h : y ∈ orbV H x) :
    orbV H y = orbV H x := by
  simp only [orbV, Finset.mem_filter, Finset.mem_univ, true_and] at h
  obtain ⟨g, hg, rfl⟩ := h
  ext z
  simp only [orbV, Finset.mem_filter, Finset.mem_univ, true_and]
  constructor
  · rintro ⟨k, hk, rfl⟩; exact ⟨k * g, H.mul_mem hk hg, rfl⟩
  · rintro ⟨k, hk, rfl⟩
    exact ⟨k * g⁻¹, H.mul_mem hk (H.inv_mem hg), by simp [Perm.mul_apply]⟩

theorem card_orbV (H : Subgroup (Perm V)) (x : V) :
    (orbV H x).card = Nat.card (MulAction.orbit H x) := by
  rw [Nat.card_eq_card_toFinset]
  congr 1
  ext y
  simp only [orbV, Finset.mem_filter, Finset.mem_univ, true_and, Set.mem_toFinset,
    MulAction.mem_orbit_iff]
  constructor
  · rintro ⟨h, hh, rfl⟩; exact ⟨⟨h, hh⟩, rfl⟩
  · rintro ⟨⟨h, hh⟩, rfl⟩; exact ⟨h, hh, rfl⟩

theorem card_orbV_pow {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)} (hH : IsPGroup p H)
    (x : V) : ∃ k, (orbV H x).card = p ^ k := by
  rw [card_orbV]; exact hH.card_orbit x

theorem card_orbV_eq_one {H : Subgroup (Perm V)} {x : V} :
    (orbV H x).card = 1 ↔ ∀ h ∈ H, h x = x := by
  constructor
  · intro h1 h hh
    obtain ⟨z, hz⟩ := Finset.card_eq_one.mp h1
    have hx : x ∈ orbV H x := mem_orbV_self H x
    have hy : h x ∈ orbV H x := by
      simp only [orbV, Finset.mem_filter, Finset.mem_univ, true_and]; exact ⟨h, hh, rfl⟩
    rw [hz, Finset.mem_singleton] at hx hy
    exact hy.trans hx.symm
  · intro hfix
    rw [Finset.card_eq_one]
    refine ⟨x, ?_⟩
    ext y
    simp only [orbV, Finset.mem_filter, Finset.mem_univ, true_and, Finset.mem_singleton]
    constructor
    · rintro ⟨h, hh, rfl⟩; exact hfix h hh
    · rintro rfl; exact ⟨1, H.one_mem, rfl⟩

/-- **Edge orbits are no larger than vertex orbits** when every element fixing x fixes e. -/
theorem card_orbE_le_orbV {H : Subgroup (Perm V)} {x : V} {e : Edge V}
    (hfix : ∀ h ∈ H, h x = x → h • e = e) : (orbE H e).card ≤ (orbV H x).card := by
  have hch : ∀ y ∈ orbV H x, ∃ h ∈ H, h x = y := fun y hy => by
    simpa [orbV] using hy
  let φ : V → Edge V := fun y =>
    if hy : y ∈ orbV H x then (Classical.choose (hch y hy)) • e else e
  have hsub : orbE H e ⊆ (orbV H x).image φ := by
    intro e' he'
    simp only [orbE, Finset.mem_filter, Finset.mem_univ, true_and] at he'
    obtain ⟨h, hh, rfl⟩ := he'
    have hy : h x ∈ orbV H x := by
      simp only [orbV, Finset.mem_filter, Finset.mem_univ, true_and]; exact ⟨h, hh, rfl⟩
    simp only [Finset.mem_image]
    refine ⟨h x, hy, ?_⟩
    simp only [φ, hy, ↓reduceDIte]
    obtain ⟨hk, hkx⟩ := Classical.choose_spec (hch (h x) hy)
    set k := Classical.choose (hch (h x) hy)
    have h1 : (h⁻¹ * k) • e = e := by
      apply hfix _ (H.mul_mem (H.inv_mem hh) hk)
      rw [Perm.mul_apply, hkx]; simp
    calc k • e = h • ((h⁻¹ * k) • e) := by rw [← mul_smul, mul_inv_cancel_left]
      _ = h • e := by rw [h1]
  exact (Finset.card_le_card hsub).trans Finset.card_image_le

/-- The point stabiliser of x inside H. -/
def stabIn (H : Subgroup (Perm V)) (x : V) : Subgroup (Perm V) :=
  H ⊓ MulAction.stabilizer (Perm V) x

theorem mem_stabIn {H : Subgroup (Perm V)} {x : V} {h : Perm V} :
    h ∈ stabIn H x ↔ h ∈ H ∧ h x = x := by
  simp [stabIn, Subgroup.mem_inf, MulAction.mem_stabilizer_iff, Perm.smul_def]

/-- The rest of x's orbit. -/
abbrev Rest (H : Subgroup (Perm V)) (x : V) := {y : V // y ∈ orbV H x ∧ y ≠ x}

instance restAction (H : Subgroup (Perm V)) (x : V) : MulAction (stabIn H x) (Rest H x) where
  smul k y := ⟨(k : Perm V) y.1, by
    obtain ⟨hk, hkx⟩ := mem_stabIn.mp k.2
    obtain ⟨hy, hne⟩ := y.2
    refine ⟨?_, ?_⟩
    · simp only [orbV, Finset.mem_filter, Finset.mem_univ, true_and] at hy ⊢
      obtain ⟨g, hg, hgy⟩ := hy
      exact ⟨(k : Perm V) * g, H.mul_mem hk hg, by rw [Perm.mul_apply, hgy]⟩
    · intro h; apply hne; exact (k : Perm V).injective (h.trans hkx.symm)⟩
  one_smul y := Subtype.ext rfl
  mul_smul _ _ _ := Subtype.ext rfl

/-- **Odd p**: the point stabiliser fixes a second point of the orbit. -/
theorem exists_fixed_in_orbit {p : ℕ} [hp : Fact p.Prime] {H : Subgroup (Perm V)}
    (hH : IsPGroup p H) {x : V} (hx : 1 < (orbV H x).card) :
    ∃ y ∈ orbV H x, y ≠ x ∧ ∀ h ∈ H, h x = x → h y = y := by
  have hK : IsPGroup p (stabIn H x) := hH.to_le inf_le_left
  have hcard : Nat.card (Rest H x) = (orbV H x).card - 1 := by
    rw [Nat.card_eq_fintype_card, Fintype.card_subtype]
    rw [show (univ.filter fun y => y ∈ orbV H x ∧ y ≠ x) = (orbV H x).erase x by
      ext; simp [and_comm]]
    rw [Finset.card_erase_of_mem (mem_orbV_self H x)]
  obtain ⟨k, hk⟩ := card_orbV_pow hH x
  have hk0 : k ≠ 0 := by rintro rfl; simp [hk] at hx
  have hnd : ¬ p ∣ Nat.card (Rest H x) := by
    rw [hcard, hk]; intro hd
    have h1 : p ∣ p ^ k := dvd_pow_self p hk0
    have hpos : 1 ≤ p ^ k := Nat.one_le_pow _ _ hp.out.pos
    have := Nat.dvd_sub h1 hd
    rw [Nat.sub_sub_self hpos] at this
    exact hp.out.one_lt.ne' (Nat.dvd_one.mp this)
  obtain ⟨⟨y, hy, hne⟩, hfix⟩ := hK.nonempty_fixed_point_of_prime_not_dvd_card _ hnd
  refine ⟨y, hy, hne, fun h hh hhx => ?_⟩
  have := congrArg Subtype.val (hfix ⟨h, mem_stabIn.mpr ⟨hh, hhx⟩⟩)
  exact this

/-- **Odd p**: some edge orbit has at most |orbit of x| edges. -/
theorem exists_edge_le_orbV {p : ℕ} [Fact p.Prime] {H : Subgroup (Perm V)}
    (hH : IsPGroup p H) {x : V} (hx : 1 < (orbV H x).card) :
    ∃ e : Edge V, (orbE H e).card ≤ (orbV H x).card := by
  obtain ⟨y, -, hne, hfix⟩ := exists_fixed_in_orbit hH hx
  refine ⟨⟨s(x, y), by simpa using hne.symm⟩, card_orbE_le_orbV fun h hh hhx => ?_⟩
  apply Subtype.ext
  show Sym2.map h s(x, y) = s(x, y)
  rw [Sym2.map_mk, hhx, hfix h hh hhx]

/-! ## p = 2: a degree count -/

theorem mem_smul_edge {h : Perm V} {e : Edge V} {z : V} :
    z ∈ (h • e : Edge V).1 ↔ ∃ w ∈ e.1, h w = z := by
  show z ∈ Sym2.map h e.1 ↔ _
  rw [Sym2.mem_map]

/-- All endpoints of e lie in A. -/
def InA (A : Finset V) (e : Edge V) : Prop := ∀ z ∈ e.1, z ∈ A

theorem inA_smul {H : Subgroup (Perm V)} {x : V} {e : Edge V} (he : InA (orbV H x) e)
    {h : Perm V} (hh : h ∈ H) : InA (orbV H x) (h • e) := by
  intro z hz
  obtain ⟨w, hw, rfl⟩ := mem_smul_edge.mp hz
  have := he w hw
  simp only [orbV, Finset.mem_filter, Finset.mem_univ, true_and] at this ⊢
  obtain ⟨g, hg, rfl⟩ := this
  exact ⟨h * g, H.mul_mem hh hg, rfl⟩

theorem inA_of_mem_orbE {H : Subgroup (Perm V)} {x : V} {e0 e : Edge V}
    (he0 : InA (orbV H x) e0) (he : e ∈ orbE H e0) : InA (orbV H x) e := by
  simp only [orbE, Finset.mem_filter, Finset.mem_univ, true_and] at he
  obtain ⟨h, hh, rfl⟩ := he
  exact inA_smul he0 hh

theorem smul_mem_orbE {H : Subgroup (Perm V)} {e0 e : Edge V} (he : e ∈ orbE H e0)
    {h : Perm V} (hh : h ∈ H) : h • e ∈ orbE H e0 := by
  simp only [orbE, Finset.mem_filter, Finset.mem_univ, true_and] at he ⊢
  obtain ⟨g, hg, rfl⟩ := he
  exact ⟨h * g, H.mul_mem hh hg, (mul_smul _ _ _)⟩

/-- Degree of z in an edge set. -/
noncomputable def dg (O : Finset (Edge V)) (z : V) : ℕ :=
  (O.filter (fun e : Edge V => z ∈ e.1)).card

theorem card_mem_edge (e : Edge V) : (univ.filter (fun z => z ∈ e.1)).card = 2 := by
  obtain ⟨e, he⟩ := e
  induction e using Sym2.ind with
  | _ a b =>
    have hab : a ≠ b := by simpa using he
    rw [show (univ.filter fun z => z ∈ (s(a, b) : Sym2 V)) = {a, b} by ext; simp]
    exact Finset.card_pair hab

/-- Handshake: degrees sum to twice the number of edges. -/
theorem sum_dg (O : Finset (Edge V)) : ∑ z, dg O z = 2 * O.card := by
  simp only [dg, Finset.card_filter]
  rw [Finset.sum_comm]
  have : ∀ e ∈ O, (∑ z, if z ∈ e.1 then 1 else 0) = 2 := fun e _ => by
    rw [← Finset.card_filter]; exact card_mem_edge e
  rw [Finset.sum_congr rfl this, Finset.sum_const, smul_eq_mul, mul_comm]

/-- Degrees are constant along an orbit. -/
theorem dg_smul {H : Subgroup (Perm V)} (e0 : Edge V) {h : Perm V} (hh : h ∈ H) (z : V) :
    dg (orbE H e0) (h z) = dg (orbE H e0) z := by
  unfold dg
  rw [show (orbE H e0).filter (fun e : Edge V => h z ∈ e.1) =
      ((orbE H e0).filter (fun e : Edge V => z ∈ e.1)).image (h • ·) by
    ext e
    simp only [Finset.mem_filter, Finset.mem_image]
    constructor
    · rintro ⟨he, hz⟩
      refine ⟨h⁻¹ • e, ⟨smul_mem_orbE he (H.inv_mem hh), ?_⟩, by simp⟩
      exact mem_smul_edge.mpr ⟨h z, hz, by simp⟩
    · rintro ⟨e', ⟨he', hz⟩, rfl⟩
      exact ⟨smul_mem_orbE he' hh, mem_smul_edge.mpr ⟨z, hz, rfl⟩⟩]
  exact Finset.card_image_of_injective _ (MulAction.injective h)

/-- |A| · deg = 2 |O| for an edge orbit inside a vertex orbit A. -/
theorem orbV_mul_dg {H : Subgroup (Perm V)} {x : V} {e0 : Edge V}
    (he0 : InA (orbV H x) e0) :
    (orbV H x).card * dg (orbE H e0) x = 2 * (orbE H e0).card := by
  rw [← sum_dg, ← Finset.sum_subset (Finset.subset_univ (orbV H x)) ?_]
  · rw [← smul_eq_mul, ← Finset.sum_const]
    refine Finset.sum_congr rfl fun z hz => ?_
    simp only [orbV, Finset.mem_filter, Finset.mem_univ, true_and] at hz
    obtain ⟨h, hh, rfl⟩ := hz
    exact (dg_smul e0 hh x).symm
  · intro z _ hz
    unfold dg
    rw [Finset.card_eq_zero, Finset.filter_eq_empty_iff]
    intro e he hze
    exact hz (inA_of_mem_orbE he0 he z hze)

/-- The edges at x inside A. -/
noncomputable def Ex (H : Subgroup (Perm V)) (x : V) : Finset (Edge V) :=
  univ.filter (fun e : Edge V => x ∈ e.1 ∧ InA (orbV H x) e)

theorem card_Ex (H : Subgroup (Perm V)) (x : V) : (Ex H x).card = (orbV H x).card - 1 := by
  rw [← Finset.card_erase_of_mem (mem_orbV_self H x)]
  symm
  apply Finset.card_bij (fun y hy => (⟨s(x, y), by
    simpa using Ne.symm (Finset.ne_of_mem_erase hy)⟩ : Edge V))
  · intro y hy
    simp only [Ex, Finset.mem_filter, Finset.mem_univ, true_and]
    refine ⟨Sym2.mem_mk_left _ _, fun z hz => ?_⟩
    rcases Sym2.mem_iff.mp hz with rfl | rfl
    · exact mem_orbV_self H _
    · exact Finset.mem_of_mem_erase hy
  · intro y1 h1 y2 h2 h
    have := congrArg Subtype.val h
    simp only [Sym2.eq_iff] at this
    rcases this with ⟨-, h⟩ | ⟨h1', h2'⟩
    · exact h
    · exact h2'.trans h1'
  · intro e he
    simp only [Ex, Finset.mem_filter, Finset.mem_univ, true_and] at he
    obtain ⟨hx, hA⟩ := he
    obtain ⟨y, hy⟩ := Sym2.mem_iff_exists.mp hx
    have hne : y ≠ x := by
      intro h; subst h; exact e.2 (by rw [hy]; exact Sym2.mk_isDiag_iff.mpr rfl)
    have hyA : y ∈ (orbV H x).erase x :=
      Finset.mem_erase.mpr ⟨hne, hA y (by rw [hy]; exact Sym2.mem_mk_right _ _)⟩
    exact ⟨y, hyA, Subtype.ext hy.symm⟩

/-- **p = 2**: some edge orbit has exactly |A|/2 edges. -/
theorem exists_edge_half {H : Subgroup (Perm V)} (hH : IsPGroup 2 H) {x : V}
    (hx : 1 < (orbV H x).card) : ∃ e : Edge V, 2 * (orbE H e).card = (orbV H x).card := by
  have : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  obtain ⟨k, hk⟩ := card_orbV_pow hH x
  have hk0 : k ≠ 0 := by rintro rfl; simp [hk] at hx
  -- some e at x has odd degree
  have hodd : ∃ e0 ∈ Ex H x, Odd (dg (orbE H e0) x) := by
    by_contra hcon
    simp only [not_exists, not_and, Nat.not_odd_iff_even] at hcon
    have heven : Even (Ex H x).card := by
      rw [Finset.card_eq_sum_card_fiberwise (f := orbE H) (t := (Ex H x).image (orbE H))
        (fun e he => Finset.mem_coe.mpr (Finset.mem_image_of_mem _ he))]
      apply Finset.even_sum
      intro O hO
      obtain ⟨e0, he0, rfl⟩ := Finset.mem_image.mp hO
      have hfib : (Ex H x).filter (fun e => orbE H e = orbE H e0) =
          (orbE H e0).filter (fun e : Edge V => x ∈ e.1) := by
        have hA0 : InA (orbV H x) e0 := by
          simp only [Ex, Finset.mem_filter, Finset.mem_univ, true_and] at he0; exact he0.2
        ext e
        simp only [Ex, Finset.mem_filter, Finset.mem_univ, true_and]
        constructor
        · rintro ⟨⟨hxe, -⟩, heq⟩
          exact ⟨heq ▸ mem_orbE_self H e, hxe⟩
        · rintro ⟨he, hxe⟩
          exact ⟨⟨hxe, inA_of_mem_orbE hA0 he⟩, orbE_eq_of_mem he⟩
      rw [hfib]
      exact hcon e0 he0
    rw [card_Ex, hk] at heven
    have : Odd (2 ^ k - 1) := Nat.Even.sub_odd (Nat.one_le_two_pow) (even_two.pow_of_ne_zero hk0) odd_one
    exact (Nat.not_even_iff_odd.mpr this) heven
  obtain ⟨e0, he0, hd⟩ := hodd
  have hA0 : InA (orbV H x) e0 := by
    simp only [Ex, Finset.mem_filter, Finset.mem_univ, true_and] at he0; exact he0.2
  have hmul := orbV_mul_dg hA0
  obtain ⟨j, hj⟩ := card_orbE_pow hH e0
  have hdvd : dg (orbE H e0) x ∣ 2 ^ (j + 1) := ⟨(orbV H x).card, by
    rw [pow_succ, ← hj, mul_comm _ 2, ← hmul, mul_comm]⟩
  have h1 : dg (orbE H e0) x = 1 :=
    Nat.Coprime.eq_one_of_dvd (Nat.Coprime.pow_right _ (Nat.coprime_two_right.mpr hd)) hdvd
  exact ⟨e0, by rw [← hmul, h1, mul_one]⟩

/-! ## Assembly -/

theorem leastOrbit_le (H : Subgroup (Perm V)) (e : Edge V) : leastOrbit H ≤ (orbE H e).card :=
  Nat.sInf_le ⟨e, rfl⟩

/-- **The upper half of the μ\*_nm formula, at one p-group.** For a nontrivial p-group H on V,
either two vertices are fixed (least edge orbit ≤ 1), or with f ≤ 1 fixed vertices there is
p^k ∣ |V| − f (≠ 0) with least edge orbit ≤ p^k for odd p and ≤ p^k/2 for p = 2. -/
theorem leastOrbit_le_formula {p : ℕ} [hp : Fact p.Prime] {H : Subgroup (Perm V)}
    (hH : IsPGroup p H) (hne : H ≠ ⊥) :
    leastOrbit H ≤ 1 ∨ ∃ f ≤ 1, ∃ k, p ^ k ∣ Fintype.card V - f ∧ Fintype.card V - f ≠ 0 ∧
      leastOrbit H ≤ (if p = 2 then p ^ k / 2 else p ^ k) := by
  set F := univ.filter (fun z => (orbV H z).card = 1) with hF
  by_cases h2 : 2 ≤ F.card
  · left
    obtain ⟨a, ha, b, hb, hab⟩ := Finset.one_lt_card.mp h2
    simp only [hF, Finset.mem_filter, Finset.mem_univ, true_and] at ha hb
    have hfa := card_orbV_eq_one.mp ha
    have hfb := card_orbV_eq_one.mp hb
    let e : Edge V := ⟨s(a, b), by simpa using hab⟩
    refine (leastOrbit_le H e).trans ?_
    rw [← ha]
    refine card_orbE_le_orbV fun h hh _ => Subtype.ext ?_
    show Sym2.map h s(a, b) = s(a, b)
    rw [Sym2.map_mk, hfa h hh, hfb h hh]
  · right
    push Not at h2
    set M := univ.filter (fun z => 1 < (orbV H z).card) with hM
    have hMne : M.Nonempty := by
      obtain ⟨g, hg⟩ := Subgroup.ne_bot_iff_exists_ne_one.mp hne
      have hh : (g : Perm V) ∈ H := g.2
      have h1 : (g : Perm V) ≠ 1 := fun h => hg (Subtype.ext h)
      set h := (g : Perm V)
      obtain ⟨z, hz⟩ := not_forall.mp fun hall => h1 (Equiv.ext hall)
      refine ⟨z, ?_⟩
      simp only [hM, Finset.mem_filter, Finset.mem_univ, true_and]
      refine Finset.one_lt_card.mpr ⟨z, mem_orbV_self H z, h z, ?_, Ne.symm hz⟩
      simp only [orbV, Finset.mem_filter, Finset.mem_univ, true_and]; exact ⟨h, hh, rfl⟩
    obtain ⟨x, hxM, hmin⟩ := Finset.exists_min_image M (fun z => (orbV H z).card) hMne
    have hx : 1 < (orbV H x).card := by simpa [hM] using hxM
    obtain ⟨k, hk⟩ := card_orbV_pow hH x
    have hcardM : Fintype.card V - F.card = M.card := by
      have hpos : ∀ z, 0 < (orbV H z).card := fun z => Finset.card_pos.mpr ⟨z, mem_orbV_self H z⟩
      have := Finset.card_filter_add_card_filter_not (s := (univ : Finset V))
        (fun z => (orbV H z).card = 1)
      rw [Finset.card_univ] at this
      have hMeq : M = univ.filter (fun z => ¬ (orbV H z).card = 1) := by
        ext z; simp only [hM, Finset.mem_filter, Finset.mem_univ, true_and]
        have := hpos z; omega
      rw [hMeq, ← this, hF]
      rw [Nat.add_sub_cancel_left]
    refine ⟨F.card, by omega, k, ?_, ?_, ?_⟩
    · rw [hcardM, Finset.card_eq_sum_card_fiberwise (f := orbV H) (t := M.image (orbV H))
        (fun z hz => Finset.mem_coe.mpr (Finset.mem_image_of_mem _ hz))]
      apply Finset.dvd_sum
      intro O hO
      obtain ⟨z, hzM, rfl⟩ := Finset.mem_image.mp hO
      have hfib : M.filter (fun w => orbV H w = orbV H z) = orbV H z := by
        ext w
        simp only [hM, Finset.mem_filter, Finset.mem_univ, true_and]
        constructor
        · rintro ⟨-, hw⟩; rw [← hw]; exact mem_orbV_self H w
        · intro hw
          have := orbV_eq_of_mem hw
          refine ⟨?_, this⟩
          rw [this]; simpa [hM] using hzM
      rw [hfib]
      obtain ⟨j, hj⟩ := card_orbV_pow hH z
      rw [hj]
      have hle : p ^ k ≤ p ^ j := by rw [← hk, ← hj]; exact hmin z hzM
      exact pow_dvd_pow p ((Nat.pow_le_pow_iff_right hp.out.one_lt).mp hle)
    · rw [hcardM]; exact Finset.card_ne_zero.mpr hMne
    · split_ifs with hp2
      · subst hp2
        obtain ⟨e, he⟩ := exists_edge_half hH hx
        refine (leastOrbit_le H e).trans ?_
        rw [← hk, ← he]; omega
      · obtain ⟨e, he⟩ := exists_edge_le_orbV hH hx
        exact (leastOrbit_le H e).trans (hk ▸ he)

/-- **The upper half of the μ\*_nm formula.** Any B ≥ 1 that bounds w_p(|V| − f) for every
prime p, f ≤ 1 and prime power p^k ∣ |V| − f (with w_p = p^k, or p^k/2 for p = 2) bounds
μ\*_nm(V). -/
theorem muNm_le {B : ℕ} (hB1 : 1 ≤ B)
    (hB : ∀ p, p.Prime → ∀ f ≤ 1, ∀ k, p ^ k ∣ Fintype.card V - f → Fintype.card V - f ≠ 0 →
      (if p = 2 then p ^ k / 2 else p ^ k) ≤ B) :
    muNm (V := V) ≤ B := by
  unfold muNm
  refine Finset.sup_le fun pH hpH => ?_
  obtain ⟨hp, hH, hne⟩ := mem_pIdx hpH
  have : Fact pH.1.Prime := ⟨hp⟩
  rcases leastOrbit_le_formula hH hne with h | ⟨f, hf, k, hk, hn, h⟩
  · exact h.trans hB1
  · exact h.trans (hB _ hp f hf k hk hn)

end NMLadder
