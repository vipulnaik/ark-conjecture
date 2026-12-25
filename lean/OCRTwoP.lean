import TwoPChains
import UpperRungs

/-!
# `OCRTwoP.lean` — M\*_OCR(2p) ≥ p² through the per-n rung `UpperRungs.MOCR`

`TwoPChains` proves the KSS–Oliver conclusion on {0,1} × ℤ/p: every graph property with
e_max < p² fails χ ≡ 1 at one of three Oliver groups U₁, U₂, U₃. This file restates that as a
bound on the per-n quantity M\*_OCR(2p) (`burnside-ring-view.md` §7.5), with no hypothesis: a
property on Fin (2p) that passes every Oliver group pulls back to {0,1} × ℤ/p and passes U₁, U₂,
U₃ there, so its e_max is ≥ p².

* `pullP` — a property on W pulled back along V ≃ W; `chiFix_pull` — χ of the fixed complex is
  unchanged by transport.
* **`MOCR_two_p`**: p ≡ 3 (mod 4) ⇒ p² ≤ M\*_OCR(2p).
-/

set_option linter.unusedSectionVars false

namespace OCRTwoP

open Equiv Finset Classical Evasive

variable {V W : Type} [Fintype V] [DecidableEq V] [Fintype W] [DecidableEq W] (e : V ≃ W)

local notation "φ" => e.permCongrHom.toMonoidHom

/-- A property on W, pulled back to V. -/
def pullP (P : DownProp W) : DownProp V where
  mem G := P.mem (G.image (Sym2.map e))
  down G H hG hH := P.down _ _ hG (image_subset_image hH)
  inv σ G hG := by
    have := P.inv (e.permCongr σ) _ hG
    convert this using 1
    rw [image_image, image_image]
    congr 1; funext x; rw [Function.comp_apply, Function.comp_apply, Sym2.map_map, Sym2.map_map]
    congr 1; funext a; simp [Equiv.permCongr_apply]
  empty := by simpa using P.empty
  full := by
    have : ((univ : Finset (Sym2 V)).filter (fun x => ¬ x.IsDiag)).image (Sym2.map e) =
        (univ : Finset (Sym2 W)).filter (fun x => ¬ x.IsDiag) := by
      ext y
      simp only [mem_image, mem_filter, mem_univ, true_and]
      constructor
      · rintro ⟨x, hx, rfl⟩; exact fun hd => hx ((Sym2.isDiag_map e.injective).mp hd)
      · intro hy
        refine ⟨Sym2.map e.symm y, fun hd => hy ?_, by rw [Sym2.map_map]; simp⟩
        have : y = Sym2.map e (Sym2.map e.symm y) := by rw [Sym2.map_map]; simp
        rw [this]; exact (Sym2.isDiag_map e.injective).mpr hd
    show ¬ P.mem _
    rw [this]; exact P.full

theorem card_pull (G : Finset (Sym2 V)) : (G.image (Sym2.map e)).card = G.card :=
  card_image_of_injective _ (CycDef.map_inj e)

/-- **χ of the fixed complex is invariant under transport.** -/
theorem chiFix_pull (P : DownProp W) (Γ : Subgroup (Perm V)) :
    chiFix (pullP e P) Γ = chiFix P (Γ.map φ) := by
  unfold chiFix
  rw [CycDef.orbitals_map e Γ]
  set f : Finset (Sym2 V) → Finset (Sym2 W) := fun o => o.image (Sym2.map e)
  have hf : Function.Injective f := fun a b h => by
    have := congrArg (fun s => s.image (Sym2.map e.symm)) h
    simp only [f, image_image] at this
    have hid : (Sym2.map e.symm ∘ Sym2.map e) = id := by
      funext x; simp [Sym2.map_map]
    rwa [hid, image_id, image_id] at this
  have hpow : ((orbitals Γ).image f).powerset = (orbitals Γ).powerset.image (fun S => S.image f) := by
    ext T
    simp only [mem_powerset, mem_image]
    constructor
    · intro hT
      refine ⟨(orbitals Γ).filter (fun o => f o ∈ T), filter_subset _ _, ?_⟩
      ext o
      simp only [mem_image, mem_filter]
      constructor
      · rintro ⟨x, ⟨-, hx⟩, rfl⟩; exact hx
      · intro ho
        obtain ⟨x, hx, rfl⟩ := mem_image.mp (hT ho)
        exact ⟨x, ⟨hx, ho⟩, rfl⟩
    · rintro ⟨S, hS, rfl⟩
      exact image_subset_image hS
  rw [hpow, filter_image, sum_image (fun S _ S' _ h => image_injective hf h)]
  have hU : ∀ S : Finset (Finset (Sym2 V)),
      (S.image f).biUnion id = (S.biUnion id).image (Sym2.map e) := by
    intro S; rw [biUnion_image, image_biUnion]; rfl
  apply sum_congr
  · congr 1
    ext S
    simp only [image_nonempty, hU]
    rfl
  · intro S _
    rw [card_image_of_injective _ hf]

/-- An Oliver chain on Γ gives one on its transport. -/
noncomputable def chain_map {Γ : Subgroup (Perm V)} {p q : ℕ} (C : Chain.OliverChain Γ p q) :
    Chain.OliverChain (Γ.map φ) p q :=
  C.map ((e.permCongrHom.toMonoidHom).subgroupMap Γ)
    ((e.permCongrHom.toMonoidHom).subgroupMap_surjective Γ)

/-- **M\*_OCR(2p) ≥ p² at p ≡ 3 (mod 4)**, unconditionally. -/
theorem MOCR_two_p {p : ℕ} [Fact p.Prime] (hp4 : p % 4 = 3) :
    p ^ 2 ≤ UpperRungs.MOCR (2 * p) := by
  obtain ⟨u, hu, hthm⟩ := TwoPK1.ocr_two_p_explicit (p := p) hp4
  have hcard : Fintype.card (TwoPGroups.V p) = 2 * p := by simp [ZMod.card]
  let e : TwoPGroups.V p ≃ Fin (2 * p) := (Fintype.equivFin _).trans (finCongr hcard)
  apply le_csInf
  · exact ⟨_, Or.inr rfl⟩
  rintro B (⟨P, hP, hB⟩ | hB)
  · -- the three χ conditions on the pulled-back property
    have hall : ∀ Γ : Subgroup (Perm (TwoPGroups.V p)), (∀ q : ℕ, q.Prime →
        ∃ p' : ℕ, p'.Prime ∧ Nonempty (Chain.OliverChain Γ p' q)) → chiFix (pullP e P) Γ = 1 := by
      intro Γ hΓ
      rw [chiFix_pull]
      apply TwoPChains.eq_one_of_modEq_all
      intro q hq
      obtain ⟨p', hp', ⟨C⟩⟩ := hΓ q hq
      exact hP (Γ.map e.permCongrHom.toMonoidHom) ⟨p', q, hp', hq, ⟨chain_map e C⟩⟩ p' q hp' hq
        ⟨chain_map e C⟩
    have hp : p.Prime := Fact.out
    have c1 := hall _ fun q _ => ⟨p, hp, TwoPChains.k1_chain hu.ne hp4 q⟩
    have c2 := hall _ fun q _ => ⟨p, hp, TwoPChains.k2_chain hu hp4 q⟩
    have c3 := hall _ fun q _ => ⟨2, Nat.prime_two, TwoPChains.k3_chain q⟩
    by_contra hlt; push Not at hlt
    apply hthm (pullP e P) _ ⟨c1, c2, c3⟩
    intro G hG
    have := hB _ hG
    rw [card_pull] at this
    omega
  · rw [Set.mem_singleton_iff] at hB
    rw [hB, ArkCore.pairs]
    have h2 : p * (2 * p - 1) = 2 * p * (2 * p - 1) / 2 := by
      rw [show 2 * p * (2 * p - 1) = 2 * (p * (2 * p - 1)) by ring, Nat.mul_div_cancel_left _ (by norm_num)]
    rw [← h2, sq]
    exact Nat.mul_le_mul_left _ (by have := (Fact.out : p.Prime).two_le; omega)

end OCRTwoP
