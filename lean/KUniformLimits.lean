/-
# `KUniformLimits.lean` — m\*_k as a quantity, and its exponent's lim sup
(`general-k-note.md` §7, `three-uniform-note.md` §11)

* `orbitK Γ S`, `minOrbK k Γ` — Γ's orbits on k-subsets and the least one.  **`mK k n`** = m\*_k(n):
  the largest least k-set orbit of an Oliver group on `Fin n`.  `expoK k n` = log m\*_k / log C(n,k).
* `chainH` — the affine group AGL(1, F) = `KUnifPP.H ⊤` is an Oliver group: translations
  (a p-group) ◁ AGL(1, F), cyclic over them, with trivial top.
* `mK_ge_field` — **k²·m\*_k(q) ≥ q(q − 1)** at every prime power q, from `KUnifPP.orbit_lower`
  (each k-set orbit is ≥ q(q − 1)/(τ_k·θ_k)) and τ_k, θ_k ≤ k.
* `expo_limsup_ge` — **lim sup of the exponent ≥ 2/k**, for every k ≥ 2, along q = 2^a.  The
  matching upper bound (lim sup = 2/k) and lim δ_k = 0 rest on J0a′ and are not here.
-/
import KUniformPP
import MuCyc

set_option linter.unusedSectionVars false

namespace KUnifLimits
open Equiv Finset Part0Mu Real Filter Classical

section defs
variable {V : Type} [Fintype V] [DecidableEq V]

/-- The Γ-orbit of a set of points. -/
noncomputable def orbitK (Γ : Subgroup (Perm V)) (S : Finset V) : Finset (Finset V) :=
  ((univ : Finset (Perm V)).filter (· ∈ Γ)).image (fun g : Perm V => S.image (⇑g))

/-- The least orbit of Γ on k-subsets (0 if there is no k-subset). -/
noncomputable def minOrbK (k : ℕ) (Γ : Subgroup (Perm V)) : ℕ :=
  sInf ((fun S : Finset V => (orbitK Γ S).card) '' {S | S.card = k})

theorem orbitK_card_le (Γ : Subgroup (Perm V)) (S : Finset V) :
    (orbitK Γ S).card ≤ (Fintype.card V).choose S.card := by
  rw [← card_univ, ← card_powersetCard]
  apply card_le_card
  intro T hT
  simp only [orbitK, mem_image, mem_filter, mem_univ, true_and] at hT
  obtain ⟨g, -, rfl⟩ := hT
  simp [card_image_of_injective _ g.injective]

theorem minOrbK_le (k : ℕ) (Γ : Subgroup (Perm V)) : minOrbK k Γ ≤ (Fintype.card V).choose k := by
  by_cases hne : ((fun S : Finset V => (orbitK Γ S).card) '' {S | S.card = k}).Nonempty
  · obtain ⟨S, hS, hSc⟩ := Nat.sInf_mem hne
    show sInf _ ≤ _
    rw [← hSc, ← show S.card = k from hS]; exact orbitK_card_le Γ S
  · rw [Set.not_nonempty_iff_eq_empty] at hne
    show sInf _ ≤ _
    rw [hne, Nat.sInf_empty]; exact Nat.zero_le _

end defs

/-- **m\*_k(n)**. -/
noncomputable def mK (k n : ℕ) : ℕ :=
  sSup {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ minOrbK k Γ = m}

theorem bddK (k n : ℕ) : BddAbove {m | ∃ Γ : Subgroup (Perm (Fin n)), OliverG Γ ∧ minOrbK k Γ = m} :=
  ⟨n.choose k, by
    rintro m ⟨Γ, -, rfl⟩
    have := minOrbK_le k Γ
    rwa [Fintype.card_fin] at this⟩

theorem mK_le (k n : ℕ) : mK k n ≤ n.choose k := by
  apply csSup_le'
  rintro m ⟨Γ, -, rfl⟩
  have := minOrbK_le k Γ
  rwa [Fintype.card_fin] at this

/-- The exponent log m\*_k(n) / log C(n, k). -/
noncomputable def expoK (k n : ℕ) : ℝ := Real.log (mK k n) / Real.log (n.choose k)

/-! ## Transport, and a lower bound from any type -/

section transport
variable {V : Type} [Fintype V] [DecidableEq V] {W : Type} [Fintype W] [DecidableEq W] (e : V ≃ W)

theorem key_iff (h : Perm V) (S : Finset V) (w : W) :
    (∃ a ∈ S, h a = e.symm w) ↔ ∃ b, e.symm b ∈ S ∧ e (h (e.symm b)) = w := by
  constructor
  · rintro ⟨a, ha, h1⟩
    exact ⟨e a, by simpa using ha, by rw [e.symm_apply_apply, h1, e.apply_symm_apply]⟩
  · rintro ⟨b, hb, h2⟩
    exact ⟨e.symm b, hb, by rw [← h2, e.symm_apply_apply]⟩

theorem orbitK_map (Γ : Subgroup (Perm V)) (S : Finset V) :
    orbitK (Γ.map e.permCongrHom.toMonoidHom) (S.map e.toEmbedding) =
      (orbitK Γ S).image (fun T => T.map e.toEmbedding) := by
  ext T
  simp only [orbitK, mem_image, mem_filter, mem_univ, true_and, Subgroup.mem_map]
  constructor
  · rintro ⟨g, ⟨h, hh, rfl⟩, rfl⟩
    refine ⟨S.image h, ⟨h, hh, rfl⟩, ?_⟩
    ext w; simp [Equiv.permCongrHom, Equiv.permCongr_apply]; exact key_iff e h S w
  · rintro ⟨_, ⟨h, hh, rfl⟩, rfl⟩
    refine ⟨e.permCongrHom.toMonoidHom h, ⟨h, hh, rfl⟩, ?_⟩
    ext w; simp [Equiv.permCongrHom, Equiv.permCongr_apply]; exact (key_iff e h S w).symm

end transport

/-- An Oliver group on any type of size n whose k-set orbits all satisfy A ≤ B·|orbit| gives
A ≤ B·m\*_k(n), provided n ≥ k. -/
theorem le_mK {V : Type} [Fintype V] [DecidableEq V] (Γ : Subgroup (Perm V)) (hΓ : OliverG Γ)
    {k A B : ℕ} (hk : k ≤ Fintype.card V)
    (h : ∀ S : Finset V, S.card = k → A ≤ B * (orbitK Γ S).card) :
    A ≤ B * mK k (Fintype.card V) := by
  classical
  set n := Fintype.card V
  let e : V ≃ Fin n := Fintype.equivFin V
  set Γ' := Γ.map e.permCongrHom.toMonoidHom
  have hΓ' : OliverG Γ' := by
    obtain ⟨p, q, hp, hq, ⟨C⟩⟩ := hΓ
    exact ⟨p, q, hp, hq, ⟨C.map (e.permCongrHom.toMonoidHom.subgroupMap Γ)
      (MonoidHom.subgroupMap_surjective _ _)⟩⟩
  have hne : ((fun S : Finset (Fin n) => (orbitK Γ' S).card) '' {S | S.card = k}).Nonempty := by
    obtain ⟨S, hS⟩ := (Finset.powersetCard_nonempty (n := k) (s := (univ : Finset (Fin n)))).mpr
      (by rw [card_univ, Fintype.card_fin]; exact hk)
    exact ⟨_, S, (mem_powersetCard.mp hS).2, rfl⟩
  obtain ⟨S, hS, hSc⟩ := Nat.sInf_mem hne
  have hmin : minOrbK k Γ' ≤ mK k n := le_csSup (bddK k n) ⟨Γ', hΓ', rfl⟩
  have hS' : S = (S.map e.symm.toEmbedding).map e.toEmbedding := by
    ext x; simp
  have hc : (orbitK Γ' S).card = (orbitK Γ (S.map e.symm.toEmbedding)).card := by
    nth_rewrite 1 [hS']
    rw [orbitK_map, card_image_of_injective _ (Finset.map_injective _)]
  have := h (S.map e.symm.toEmbedding) (by rw [card_map]; exact hS)
  rw [← hc] at this
  calc A ≤ B * (orbitK Γ' S).card := this
    _ = B * minOrbK k Γ' := by rw [show minOrbK k Γ' = (orbitK Γ' S).card from hSc.symm]
    _ ≤ B * mK k n := Nat.mul_le_mul_left B hmin

/-! ## AGL(1, F) is Oliver -/

section agl
variable {F : Type} [Field F] [Fintype F] [DecidableEq F]

local notation "AGL" => KUnifPP.H (F := F) (⊤ : Subgroup Fˣ)

theorem ker_pgroup (p : ℕ) [Fact p.Prime] [CharP F p] : IsPGroup p (KUnifPP.ψ (F := F) ⊤).ker := by
  intro x
  refine ⟨1, ?_⟩
  obtain ⟨h, hk⟩ := x
  obtain ⟨v, hv⟩ := KUnifPP.eq_aff (⊤ : Subgroup Fˣ) h
  rw [MonoidHom.mem_ker.mp hk] at hv
  apply Subtype.ext; apply Subtype.ext
  simp only [pow_one, Subgroup.coe_pow, OneMemClass.coe_one]
  rw [hv, KUnifPP.aff_one_pow]
  have : ((p : ℕ) : F) * v = 0 := by rw [CharP.cast_eq_zero, zero_mul]
  rw [this, KUnifPP.aff_one]

theorem layer_cyclic :
    IsCyclic (↥(⊤ : Subgroup AGL) ⧸ ((KUnifPP.ψ (F := F) ⊤).ker).subgroupOf ⊤) := by
  set f := (KUnifPP.ψ (F := F) ⊤).comp (⊤ : Subgroup AGL).subtype
  have hker : f.ker = ((KUnifPP.ψ (F := F) ⊤).ker).subgroupOf ⊤ := by
    ext x; simp [f, MonoidHom.mem_ker, Subgroup.mem_subgroupOf]
  have e := (QuotientGroup.quotientMulEquivOfEq hker).symm.trans (QuotientGroup.quotientKerEquivRange f)
  exact isCyclic_of_surjective e.symm.toMonoidHom e.symm.surjective

theorem top_pgroup (q : ℕ) : IsPGroup q (AGL ⧸ (⊤ : Subgroup AGL)) := by
  intro x
  refine ⟨0, ?_⟩
  induction x using QuotientGroup.induction_on with
  | H g => rw [pow_zero, pow_one]; exact (QuotientGroup.eq_one_iff _).mpr (Subgroup.mem_top _)

noncomputable def chainH (p : ℕ) [Fact p.Prime] [CharP F p] : Chain.OliverChain AGL p 2 where
  N₁ := ⊤
  N₂ := (KUnifPP.ψ (F := F) ⊤).ker
  n₁ := inferInstance
  n₂ := inferInstance
  le := le_top
  bot := ker_pgroup p
  layer := layer_cyclic
  top := top_pgroup 2

open Pointwise in
theorem orbit_eq (S : Finset F) :
    (MulAction.orbit AGL S).ncard = (orbitK AGL S).card := by
  rw [← Set.ncard_coe_finset]
  congr 1
  apply Set.ext; intro T
  simp only [MulAction.mem_orbit_iff, orbitK, coe_image, coe_filter, mem_univ, true_and,
    Set.mem_image]
  constructor
  · rintro ⟨h, rfl⟩
    exact ⟨h, h.2, (KUnifPP.smul_eq_image _ h S).symm⟩
  · rintro ⟨g, hg, rfl⟩
    exact ⟨⟨g, hg⟩, KUnifPP.smul_eq_image _ ⟨g, hg⟩ S⟩

theorem tau_le (p k : ℕ) [Fact p.Prime] (hk : k ≠ 0) : KUnifPP.tau p k ≤ k :=
  Nat.ordProj_le p hk

theorem theta_le {k d : ℕ} (hk : 2 ≤ k) (hd : 0 < d) : KUnif.theta k d ≤ k := by
  rcases (KUnif.theta_spec hd).2 with h | h
  · exact Nat.le_of_dvd (by omega) h
  · exact (Nat.le_of_dvd (by omega) h).trans (Nat.sub_le k 1)

/-- **k²·m\*_k(|F|) ≥ |F|(|F| − 1)** for a finite field F and 2 ≤ k ≤ |F|. -/
theorem mK_ge_field (p : ℕ) [Fact p.Prime] [CharP F p] {k : ℕ} (hk : 2 ≤ k)
    (hkF : k ≤ Fintype.card F) :
    Fintype.card F * (Fintype.card F - 1) ≤ k * k * mK k (Fintype.card F) := by
  refine le_mK AGL ⟨p, 2, Fact.out, Nat.prime_two, ⟨chainH p⟩⟩ hkF ?_
  intro S hS
  have hlow := KUnifPP.orbit_lower (⊤ : Subgroup Fˣ) p S (by omega)
  have hW : Nat.card (⊤ : Subgroup Fˣ) = Fintype.card F - 1 := by
    rw [Subgroup.card_top, Nat.card_eq_fintype_card, Fintype.card_units]
  rw [hW, orbit_eq, hS] at hlow
  have hF1 : 0 < Fintype.card F - 1 := by have := Fintype.one_lt_card (α := F); omega
  have h1 := tau_le p k (by omega)
  have h2 := theta_le (d := Fintype.card F - 1) hk hF1
  calc Fintype.card F * (Fintype.card F - 1)
      ≤ KUnifPP.tau p k * KUnif.theta k (Fintype.card F - 1) * (orbitK AGL S).card := hlow
    _ ≤ k * k * (orbitK AGL S).card := by gcongr

end agl

/-! ## The exponent's lim sup -/

theorem mK_ge_two_pow {k a : ℕ} (hk : 2 ≤ k) (ha : 1 ≤ a) (hka : k ≤ 2 ^ a) :
    2 ^ a * (2 ^ a - 1) ≤ k * k * mK k (2 ^ a) := by
  classical
  let K := GaloisField 2 a
  let _ : Fintype K := Fintype.ofFinite K
  have : Fact (Nat.Prime 2) := ⟨Nat.prime_two⟩
  have hK : Fintype.card K = 2 ^ a := by
    rw [← Nat.card_eq_fintype_card]; exact GaloisField.card 2 a (by omega)
  have := mK_ge_field (F := K) 2 hk (by rw [hK]; exact hka)
  rwa [hK] at this

/-- **lim sup of log m\*_k(n)/log C(n,k) is ≥ 2/k**, for every k ≥ 2, unconditionally (along
n = 2^a). -/
theorem expo_limsup_ge (k : ℕ) (hk : 2 ≤ k) :
    LimsupForms.LimsupGe {n | k < n} (expoK k) (2 / k) := by
  intro c' hc' N
  have hkr : (2 : ℝ) ≤ k := by exact_mod_cast hk
  have hgap : 0 < 2 / (k : ℝ) - c' := by linarith
  set L := Real.log (2 * (k : ℝ) * k)
  have hL : 0 < L := Real.log_pos (by nlinarith)
  have hl2 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  obtain ⟨a, ha⟩ := exists_nat_gt (L / ((k : ℝ) * Real.log 2 * (2 / k - c')) + N + 2 * k + 2)
  have haN : N ≤ a := by
    have : (N : ℝ) < a := by
      have : 0 ≤ L / ((k : ℝ) * Real.log 2 * (2 / k - c')) := by positivity
      linarith
    exact_mod_cast this.le
  have ha1 : 1 ≤ a := by
    have : (1 : ℝ) < a := by
      have : 0 ≤ L / ((k : ℝ) * Real.log 2 * (2 / k - c')) := by positivity
      linarith
    exact_mod_cast this.le
  have hka : 2 * k < a := by
    have : (2 * k : ℝ) < a := by
      have : 0 ≤ L / ((k : ℝ) * Real.log 2 * (2 / k - c')) := by positivity
      have : (0 : ℝ) ≤ N := Nat.cast_nonneg N
      linarith
    exact_mod_cast this
  have hapow : a < 2 ^ a := Nat.lt_two_pow_self
  set q := 2 ^ a with hq
  have hkq : k < q := by omega
  refine ⟨q, by omega, hkq, ?_⟩
  -- the lower bound on m*_k(q)
  have hm := mK_ge_two_pow hk ha1 hkq.le
  have hqr : (2 * k : ℝ) < q := by
    have : 2 * k < q := by omega
    exact_mod_cast this
  have hq2 : (2 : ℝ) ≤ q := by linarith
  have hmr : (q : ℝ) * q / (2 * k * k) ≤ mK k q := by
    have h1 : ((q * (q - 1) : ℕ) : ℝ) ≤ ((k * k * mK k q : ℕ) : ℝ) := by exact_mod_cast hm
    push_cast [Nat.cast_sub (by omega : 1 ≤ q)] at h1
    rw [div_le_iff₀ (by positivity)]
    nlinarith
  have hpos : 1 < (q : ℝ) * q / (2 * k * k) := by
    rw [lt_div_iff₀ (by positivity)]; nlinarith
  have hmpos : 1 < (mK k q : ℝ) := lt_of_lt_of_le hpos hmr
  have hC : (mK k q : ℝ) ≤ (q.choose k : ℝ) := by exact_mod_cast mK_le k q
  have hCq : (q.choose k : ℝ) ≤ (q : ℝ) ^ k := by exact_mod_cast Nat.choose_le_pow q k
  have hlogm : 2 * Real.log q - L ≤ Real.log (mK k q) := by
    have := Real.log_le_log (by positivity) hmr
    rw [Real.log_div (by positivity) (by positivity), Real.log_mul (by positivity) (by positivity)] at this
    linarith
  have hlogC : Real.log (q.choose k) ≤ k * Real.log q := by
    rw [← Real.log_pow]; exact Real.log_le_log (by linarith) hCq
  have hlogCpos : 0 < Real.log (q.choose k) := Real.log_pos (by linarith)
  have hlogq : Real.log q = a * Real.log 2 := by
    rw [hq]; push_cast; rw [Real.log_pow]
  have hlogm0 : 0 ≤ Real.log (mK k q) := (Real.log_pos hmpos).le
  unfold expoK
  rw [le_div_iff₀ hlogCpos]
  -- c'·log C ≤ c'·k·log q ≤ 2 log q − L ≤ log m*
  have hcq : c' * (k * Real.log q) ≤ 2 * Real.log q - L := by
    rw [hlogq]
    have hbig : L / ((k : ℝ) * Real.log 2 * (2 / k - c')) < a := by
      have : (0 : ℝ) ≤ N := Nat.cast_nonneg N
      have : (0 : ℝ) ≤ 2 * k + 2 := by positivity
      linarith
    rw [div_lt_iff₀ (by positivity)] at hbig
    have hk0 : (k : ℝ) ≠ 0 := by positivity
    have : (k : ℝ) * (2 / k) = 2 := by field_simp
    nlinarith
  rcases le_or_gt 0 c' with hc0 | hc0
  · calc c' * Real.log (q.choose k) ≤ c' * (k * Real.log q) := by gcongr
      _ ≤ 2 * Real.log q - L := hcq
      _ ≤ Real.log (mK k q) := hlogm
  · have : c' * Real.log (q.choose k) < 0 := mul_neg_of_neg_of_pos hc0 hlogCpos
    linarith

end KUnifLimits
