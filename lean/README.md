# Lean formalisation of the ARK framework

This directory machine-checks the arithmetic of the ARK framework and the finite-group arguments downstream of Oliver's chain. The deep inputs it does not formalise (Oliver's theorem, KSS, the analytic hypotheses, one classical group-theory fact, and the upper side's group-theoretic steps) enter as **named hypotheses**, always as `structure`s and never as `axiom`s, so every file rests on Lean's three standard axioms.

**What a green build establishes:** the arguments between the named hypotheses and the conclusions are correct, and the units are consistent. It does not verify the hypotheses themselves.

Companion documents:
- `file-notes.md`: per-file mathematical notes (routes taken, findings against the text, the scorer cross-check, Mathlib gaps).
- `formalisation-rationale.md`: why formalise, the lessons learned, and what formalising does not buy.
- `../notes/groupprops-lean-thread.md`: the independent Groupprops/mathcheck thread.

## Project state

Every file compiles with zero `sorry`. The named hypotheses:

| hypothesis | stands for | used by |
|---|---|---|
| `HypKSSOliver` | the KSS–Oliver congruence for non-evasive properties | `Evasive`, `Threshold`, `Upper` |
| `HypHuppert` | a primitive Oliver group whose degree p divides has p-power degree ("solvable primitive ⇒ affine") | `Part0Fr`, `Part0Main`, `Part0Mu`, `PartEMu`, `VertexTransitive` |
| `Hyp W L`, `WT` | (BCG)/(BH-SW) witness hypotheses, under (AL) or (AA) | `BCG`, `SigmaHalf`, `PartE1`, `PartEF`, `PartEMu`, `Threshold`, `Cover`, `CoverDensity`, `Part0Mu` |
| `HypBCG`, `OliverAnnihilation` | the short note's own two inputs | `Note` |
| `HypStep2`, `HypStep2Block`, `HypStep5` | §6.3 Steps 2 and 5 of the upper side | `Upper`, `UpperDensity` (the ceiling theorems use exactly these three) |
| `HypConjP` | Conjecture P, for transitive Oliver groups | `Upper` only (`Utyp_even`/`Utyp_odd`); the `_steps` versions replace it by the weaker `HypStep2Block` + `HypStep5` |

What is proved, by area:

| area | files | headline |
|---|---|---|
| inequality core and the short note | `ArkCore`, `Basic`, `Note` | the note's arithmetic half; caps, ladders, ceiling constants |
| Theorem E.5, Corollary E.6 | `E5Core`, `Bridge`, `E5Assembly`, `E6`, `D1` | E.5 in full with its 12 exceptional n; B_refined = B_safe above 1/25 |
| Part E (realisability) | `PartE1`, `PartEF`, `PartEG`, `PartEMu` | Oliver groups realising any classes beside any foreign blocks (coherent, full twist); **μ\*(n) = B_safe(n) above 1/25, given only `HypHuppert`** (the ≥ half unconditional); Σ₀'s floor on μ\* |
| k-uniform orbit law, prime blocks | `KUniform` | for 1 ≤ k < c, the least k-set orbit of x ↦ ux + v (u in a twist of order d) is exactly c·d/θ_k(d) |
| AΓL(1, 2^p) free on 3-sets | `Mersenne` | for p prime ≥ 5, only the identity of AΓL(1, 2^p) stabilises a 3-set; the Mersenne condition is not needed |
| k-set stabilisers, prime-power blocks | `KUniformPP` | over any finite field, a k-set stabiliser in the split affine group has order ≤ τ_k·θ_k(d), so orbits are ≥ q·d/(τ_k·θ_k(d)) |
| cross orbits at k = 3 | `CrossOrbit` | the fibre bound #(G·S) ≥ #(G·(S ∩ A))·#(N·S) behind "only intra terms bind" |
| exact families (`orbital-evasiveness-notes.md` §2) | `ExactFamilies` | **μ\*(2m) = m(m − 1)** for every odd prime power m (Theorem 2.1) and **μ\*(3m) = 3·C(m,2)** for m a power of a prime ≥ 5 (Theorem 2.2's exact case), given `HypHuppert`; Theorem 2.2's bound on SAFE for every non-prime-power n |
| pattern cap (`orbital-evasiveness-notes.md` Theorem 9.1), circulant core | `PatternCap` | the intra-block orbitals C_q(d) on ZMod q: no triangle for q prime ≠ 3, d ≠ 0 (`no_triangle`); never a 4-clique (`no_four_clique`); a triangle at q = 3 (`triangle_three`). The reduction to blocks of size q (subnormal stabiliser chain of a q-group) is not formalised. |
| pattern cap, group step | `PatternCapGroup` | a transitive q-group's stabiliser T_v sits in some H with [H : T_v] = q (`exists_block`, via `Sylow.exists_subgroup_card_pow_succ`), so the block H·v has q points (`block_card`); a q-group acting faithfully and transitively on q points has order q, i.e. is regular (`block_regular`). |
| orbit fusion (`three-uniform-note.md` Lemma (fusion)), general form | `FusionLemma` | `orbit_card`: for N ⊴ G acting on X, \|G·x\| = \|N·x\|·[G : N ⊔ G_x] (via `relIndex_sup_eq`: [N ⊔ H : H] = [N : N ⊓ H]). The note's case is G = Γ(d,m), N = Γ(d,1), where [G : N ⊔ G_x] = m/t. |
| Johnson presentations (`johnson-presentations.md` Proposition 1) | `JohnsonPresentation` | `prop1`: along a G-equivariant bijection Ω ≃ X^{(k)}, G has an Oliver subgroup transitive on Ω iff it has one transitive on X^{(k)} (`transOn_iff`). Oliver is an arbitrary predicate; the content is the transfer, as in the note. |
| solvable relaxation (`solvable-relaxation.md` §§1–2), arithmetic | `SolvableRelaxation` | Proposition 2's core: an orbit of F blocks of size c is worth F·C(c,2), i.e. s(c − 1)/2 (`orbit_value`), and the cross class never binds — F·C(c,2) < m·c² whenever 2m ≥ F (`cross_not_binding`). Proposition 1 in model form: with two or more parts the smallest is worth < C(n,2)/2 (`multi_part_lt_half`), and one orbit fused at a proper divisor is too (`fused_lt_half`). The group-level step "solvable 2-homogeneous ⇒ prime-power degree" (Kantor + Huppert) is not formalised. |
| transitive Oliver subgroups force evasiveness | `MonotoneTransitive` | `monotone-transitive-note.md` Propositions 1–2 on a general coordinate set: a transitive Oliver subgroup of P's symmetry group makes P evasive, so every transitively symmetric property on p^a coordinates is (Rivest–Vuillemin), given the coordinate form of KSS–Oliver |
| Sylow transitivity at prime-power degree | `SylowTransitive` | a Sylow p-subgroup of a transitive group of degree p^a is transitive (Rivest–Vuillemin) |
| chiral and directed thresholds | `Chiral`, `Directed` | μ\*(n) ≤ 2·μ\*_chi(n) and μ\*(n) ≤ μ\*_dir(n) |
| vertex-transitive Oliver-resistance | `VertexTransitive` | its threshold μ\*_vt(n) = n(q(n) − 1)/2 (lower half unconditional), and μ\*(n) ≥ it |
| Lemmas B, B′, D2 from Oliver's chain | `Chain`, `Step2`, `Glue`, `Rescale`, `LemmaB`, `LemmaBprime`, `D2`, `D2Full`, `D2q`, `FoBridge` | all three D2 classes, no Lemma B hypothesis |
| `ladder-completeness.md` Propositions 1–2 | `Prop1`, `ThreeForeign`, `Prop1Final`, `TwoForeign` | ≤ 1 class + ≤ 2 foreign parts, F ≤ 15; strict S6/S11 ceilings |
| `ladder-completeness.md` Proposition 3, assembly | `LadderCompleteness` | `prop3`: given a menu witness M at n (admissible, Fo-free, neither S6 nor S11) with C(n,2) ≤ 9·SAFE(M), every Fo-free admissible configuration above C(n,2)/25 is dominated by one that is neither S6 nor S11 (from `prop1` and the strict S6/S11 ceilings, via `offmenu_lt`). The witness itself — the (BCG-AL), ε ≤ 0.129 step — is a hypothesis. |
| `ladder-completeness.md` Proposition 3 under (BCG-AL) | `LadderWitness` | `sigma0_menu`: `sigma0_half`'s witness is `cfg` (one class, one foreign part), hence Fo-free and neither S6 nor S11 (`cfg_menu`). `witness_nine`: at a class a with (1 − ε)·δ₀(a) > 1/9 it eventually clears C(n,2)/9. `prop3_al`: under `BCG.Hyp (W0 ε) atTop`, eventually at such classes every configuration above 1/25 is dominated off S6/S11. At odd n the threshold is 1/16: an S6 at odd n has a foreign part of size 2, so SAFE ≤ 1 (`s6_odd`), giving `prop3_odd` and `prop3_al_odd`. `class_check` (surd bounds) shows ε ≤ 0.129 clears 1/9 at every even class and 1/16 at every odd class, so **`prop3_al_all`**: under (BCG-AL) with ε ≤ 0.129, eventually every Fo-free admissible configuration above C(n,2)/25 is dominated by one that is neither S6 nor S11. |
| the conditional floor | `BCG`, `Sigma`, `SigmaHalf` | Σ₀'s floor at every class, Part E proved for its shapes |
| limit language (`orbital-evasiveness-notes.md` §12), lower rows | `EssLimits` | `densityOne` (complement of natural density zero) with `densityOne_le_almostAll` ((AA)'s exceptional sets have density zero); `EssLiminfGe`, `LiminfGe`; on each class S_i: **ess lim inf δ ≥ C_i under (BCG-AA)** (`ess_liminf_ge`) and **lim inf δ ≥ C_i under (BCG-AL)** (`liminf_ge`), from `PartEMu.sigma0_muStar`; across classes ≥ 7 − 4√3 (`ess_liminf_ge_all`, `liminf_ge_all`, `capCol_min`). The upper rows (ess lim sup δ ≤ C_i, so ess lim δ = C_i) are `EssUpper`, `EssUpperAssembly` and `EscCount`, below. |
| ess lim sup δ ≤ C_i, Steps 1–4 (aod §4.6) | `EssUpper` | `cap_pointwise` (every configuration bounded by its cap), `capF_mono`, `capF_ge8` (F ≥ 8 below every ceiling), `eta_le` (foreign efficiency outside u ≤ 9 / 3-power u with v ≤ 4), `table` (the mod-48 congruence table: cap ≤ C_{n mod 12}), `config_bound` (all four steps applied to one configuration n = F·c + r). Not here: Step 5's Brun–Titchmarsh count, and the assembly with Prop1/Prop2 |
| ess lim sup δ ≤ C_i, assembled (aod §4.6) | `EssUpperAssembly` | `Esc` (§4.6's exceptional set, with the share conditions written in), `HypEscThin` (Step 5: `Esc` has density zero), `orb_le_eta` (input (I3)), `core_bound` (one class plus one foreign prime), `cfg_bound` (every shape of Prop. 1), `mu_upper` (2μ\*(n) ≤ C_{n mod 12}·n² for n ≥ 30 off `Esc`, under `HypHuppert`), `delta_upper`, `ess_limsup_le`, `ess_lim` (with the lower row under (BCG-AA)) |
| ess lim sup δ ≤ C_i, Step 5 (aod §4.6) | `EscCount` | `Thin` (O(x/log x) members), `pp_count`, `fam_thin` (a geometric family of pinned blocks with a prime-power free block ≤ 21·g is thin, by Chebyshev and a split at √x), `esc_sub`, `esc_thin`, `hypEscThin`, `ess_limsup_le'` (under `HypHuppert` only), `ess_lim'` (adds (BCG-AA)) |
| threshold beyond μ\* | `CycGood`, `Evasive`, `RGlue`, `Threshold` | evasiveness below (1 − ε)·δ_cyc·C(n,2) |
| M\*_OCR(2p) ≥ p² (`burnside-ring-view.md` §7.5), combinatorial core | `TwoPOCR` | `ocr_two_p`: from the three groups' orbital facts (U₂'s orbitals are A and ≥ p² cross pairs; each U₃-orbital contains a copy of M; U₁'s are A, O, M with every pairwise union ≥ p²), no P with e_max < p² has χ(Δ_P^{U_i}) = 1 at all three. Steps `step1`–`step3` on `Evasive.chiFix`, via `chiFix_of_no_pairs`. The orbital facts for the explicit U_i are hypotheses. |
| L(k) at prime-power k (`burnside-ring-view.md` §7.6) | `TwoPLk` | `Lk_primePower`: a C_{ℓ^a}-invariant complex (`CycGood.InvCx`) has χ ≡ 0 (mod ℓ) (`chi_dvd`), so χ ≠ 1, with no face-size bound. |
| M\*_OCR(2p) ≥ p², the explicit groups (`burnside-ring-view.md` §7.5 Lemma) | `TwoPGroups`, `TwoPK2`, `TwoPK1` | on {0,1} × ℤ/p with u a primitive root (`goodMult_exists`, p ≡ 3 (mod 4)): U₁'s orbitals are exactly A, O, M (`k1_orbitals`), any two of them together have ≥ p² pairs (`k1_big`); U₂'s are A and the p² cross pairs (`k2_orbitals`, `card_cross`); every U₃-orbital contains a copy of M (`k3_copy`). **`ocr_two_p_explicit`**: no graph property with e_max < p² has χ(Δ_P^{U_i}) = 1 for all three. |
| **M\*_OCR(2p) ≥ p²** (`burnside-ring-view.md` §7.5 Theorem) | `TwoPChains` | U₁, U₂, U₃ are p-by-cyclic with trivial top: each has a homomorphism to a cyclic group with p-group kernel (`chain_of_hom`; U₃ by the shift of the second coordinate, kernel an elementary 2-group of block swaps; U₁ by ±(square multiplier), kernel the translations, using that −1 is a non-square; U₂ by the multiplier, kernel the class translations, via the invariant "w is a square iff s = 0"). So KSS–Oliver gives χ ≡ 1 modulo every prime, i.e. χ = 1 (`eq_one_of_modEq_all`), and **`ocr_two_p_evasive`**: under `HypKSSOliver`, for p ≡ 3 (mod 4) every graph property on 2p points with e_max < p² is evasive. |
| the ladder below three, {U₁, U₂} (`burnside-ring-view.md` §7.5) | `TwoPLadder` | `subA` = Sub(2K_p) as a `DownProp`; e_max ≤ p(p − 1) (`subA_emax`, `card_A_le`); O and M are not in it (`O_not`: O links every point to (0, 0), so its image cannot lie in one class; `M_not`: a perfect matching inside the classes would be a fixed-point-free involution on the p points of a class, p odd); **`pair12`**: χ(Δ^{U₁}) = χ(Δ^{U₂}) = 1 at budget p(p − 1). |
| the ladder below three, pairs with U₃ | `TwoPLadder3` | U₃'s orbitals: M (`k3_orbit_M`) and, for a pair at position difference δ ≠ 0, an orbital containing every pair {(a, z), (b, z + δ)} (`k3_all`), hence neither embeddable in 2K_p (`k3_other_notA`) nor in pK₂ (`k3_other_notM`); `k3_chi`: χ = 1 at U₃ for any property containing M and no other U₃-orbital. **`pair13`**: Sub(pK₂) passes U₁ and U₃; **`pair23`**: Sub(2K_p) ∪ Sub(pK₂) passes U₂ and U₃. With `TwoPLadder.pair12`, every pair of the three groups is passed at budget p(p − 1). |
| the cyclic star's value is p² | `TwoPKpp` | `subX` (graphs embeddable in K_{p,p}), `subX_card` (e_max = p²), `cycle_not` (an odd cycle inside one class is not embeddable), `chiFix_simplex` (χ = 1 on a full simplex), `chi_one`, `chi_K1`, `chi_K2`, `chi_K3`, **`kpp_cyclic_star`**: Sub(K_{p,p}) passes U₁, U₂, U₃, so with `TwoPK1.ocr_two_p_explicit` the value is exactly p² |
| the N-level Proposition at 2p, "if" | `TwoPNLevel` | `chiN`, `NCx` (a group's conditions in an N-level system: down-closure, N(Γ)-invariance, χ = 1), `Fits`, `step1N`, `step3N`, `C` (U₃'s difference orbitals), `C_neg`, `C_inj`, `card_C` (≥ 4p), `mu` and `mu_normalizes` (the multiplier), `img_mu_C`, `φ` (indexing by ℤ/k through a generator, u^k = −1), `img_mu_φ` (the multiplier is the shift), `generator`, `Lk`, `k3_forces_M`, **`nlevel_if`** (L(k) ⇒ no N-level system on U₁, U₂, U₃ below p²), **`nlevel_primePower`** (unconditional when (p − 1)/2 is a prime power) |
| the N-level Proposition at 2p, "only if", and the iff | `TwoPNLevelOnly` | `card_C_le` (\|C_δ\| ≤ 4p), `norm_M`, `norm_block`, `norm_affine`, **`norm_C`** (N(U₃) acts on the C_δ by multipliers), `img_A_not_sub_X`, `face_A`, `ncx_A`, `face_K3`, `ncx_K3`, `fits` (budget p(p − 1)), `Fsys` (the system built from a counterexample to L(k)), `nlevel_only_if`, **`nlevel_iff`**: the N-level system on U₁, U₂, U₃ is infeasible below p² iff L(k) |
| L(k) by Smith reduction | `TwoPLkSmith` | `data5`, `good5` (V(5) = {−5, 0, 5}, so 5 is good for every prime ℓ ∉ {2, 3}), `card_par_modEq`, `chi_modEq_fixed` (χ(𝓕) ≡ χ(𝓕^P) mod ℓ), `down`, `down_inj`, `card_down` (\|S\| = ℓ^a·\|down S\|), `down_sh`, `descend` (𝓕^P descends to an `InvCx` on ℤ/m with the same χ), `chi_ne_one_smith`, **`Lk_smith`** (k = ℓ^a·m, ℓ odd, Good m ℓ ⇒ L(k)), `Lk_smith3`, `Lk_smith5`, **`nlevel_smith`** |
| Sub(K_{p,p}) at every group with a 2p-cycle | `TwoPKppGen` | `bipP` (balanced 2-colourable graphs on ℤ/2p), `card_even`, `bipP_card` (e_max = p²), `walk_not` (an odd closed walk is not 2-colourable), `even_edge_not`, `chi_one_of_odd` (the fixed complex is the simplex on the all-odd orbitals), `chi_abelian`, N's orbit `B`, `H` (it is an additive subgroup), `B0_card_pow`, `two_or_p`, `chi_normal`, **`kpp_general`**: K ∋ x ↦ x + 1, normalising a q-group N with K/N abelian ⇒ χ = 1 |
| covering statement (§6 ⇒) | `Cover`, `CoverDensity` | a floor δ ≥ 1/25 — the line itself included — forces Proposition 1's systems, O(x/log x) exceptions |
| upper side | `Upper`, `UpperDensity` | the ceiling on μ\*_{N\*}^fpf, outside O(x/log x) exceptions; it bounds the normaliser level μ\*_N^fpf too (`mN_le_mNstar`) |
| level 1⁺ (`threshold-beyond-mu.md` §6.3a) | `IsoLevel` | `IsoCx`, `mIso` (complexes N\*-invariant with vertex set closed under isomorphism of single orbitals); sound (`evasive_below_mIso`), m\*_{N\*} ≤ m\*_iso (`mNstar_le_mIso`); **the cone bound** `mIso_le_cone`: for an isomorphism-closed N\*-invariant set I of orbitals of size ≤ s and a nonempty N\*-invariant T ⊆ I, m\*_iso ≤ total(T) + s (`chi_coneB`: the cone part has χ = 0). |
| level 1⁺, toward Step 3 | `IsoStep3` | `mIso_le_total` (full simplex on a closed set), `mIso_half` (splitting into two closed parts halves it), `PinSz` and `isoClosed_PinSz` (pairs inside the orbits of the least size are closed under isomorphism), **`mIso_le_least`**: m\*_iso ≤ F·C(a, 2) for the least orbit size a; `least_bookkeeping`: 16·F·C(a, 2) ≤ (n − 2)² when an orbit of size ≥ 2a remains.; `NInv_of_isoClosed` (isomorphism-closed ⇒ N\*-invariant); **`caseB`**: an orbit of size ≥ 2a beside the least size a gives 16·m\*_iso ≤ (n − 2)² |
| level 1⁺, Step 3 assembled | `IsoStep3A` | `isoClosed_PinSz_gen` (a size class is closed when no two orbits fit inside it), `mIso_le_size`, `W_iso`, `iso_lt_intrans` (the Σ√F count on size classes), `iso_quarter`, `iso_silver`, `pp_or_half`, `HypIsoStep2` (the named group input), **`iso_intrans_even`**, **`iso_intrans_odd`**: the level-1 intransitive ceilings hold at level 1⁺ |
| Lemma L, design half (§6.3a) | `IsoDesign`, `IsoOrbitals` | `Design` (a resolvable 2-(n, b, 1) design as partitions); `rigid`: a class-preserving permutation fixing two points is the identity; `blockSub` and `card_blockSub`, `blockSub_inf`, `blockSub_cover`: a regular class-preserving subgroup is equally partitioned by the classes; **`lemmaL_design`**: a transitive class-preserving group, with two different blocks through each point and blocks of size b ≥ 2, acts on a prime-power number of points — given `HypRegular` (Frobenius's theorem: trivial two-point stabilisers give a regular subgroup) and `HypIsaacs` (equal partitions force prime-power order). With `IsoOrbitals`, **Lemma L in full** (`IsoOrbitals.lemmaL`, imprimitive form): components of an orbital as `EqvGen` classes are blocks of size exactly that of a least nontrivial block (`card_comp_eq`), and distinct components through a point meet only there (`comp_ortho`). |
| Part 0 | `Part0`, `Part0Fr`, `Part0Fo`, `Part0Main`, `Part0Mu` | μ\*(n) ≤ B_safe(n); the covering statement restated on μ\* |
| table rows (phase 3) | `Phase3`, `Phase3Check`, `Phase3Upper` | a row's witness bounds μ\* below unconditionally; a kernel-checked family check bounds B_safe above. **μ\*(2759) = 175813** and μ\*(2183) = 114413, given `HypHuppert` |

The per-file index, with the main theorem names, is the first section of `file-notes.md`.

## What is open

- **Part E outside the realisable shapes**: configurations with a reduced twist (REFINED below SAFE), or with a foreign prime dividing some Fᵢ·(cᵢ − 1). No computed n needs them (every one is above 1/25, where `PartEMu.e6_real` applies); a statement below 1/25 would.
- **The upper side's hypotheses** `HypStep2`, `HypStep2Block`, `HypStep5`.
- **Phase 3 at more rows**: `Phase3Upper.isBsafe_of_check` applies at any n ≥ 614 that is not a prime power; each row costs a `decide +kernel` run of `Phase3Check`'s three checks (about 40 s at n ≈ 2759). Rows below 614 would also need D2 parts handled (`E6.d2_case`). Optional; the table's validators already cover the rows.
- **`solvable-relaxation.md` Proposition 1, group level**: that a solvable 2-homogeneous group has prime-power degree (Kantor + Huppert), which turns the model bound in `SolvableRelaxation` into δ_solv(n) < 1/2. Would enter as a named hypothesis, like `HypHuppert`. Peripheral.
- **`orbital-evasiveness-notes.md` Theorem 9.1, last link**: identifying a block with ZMod q through the regular block group, so that the intra-block orbital is a union of circulants C_q(d) (`PatternCap`). `PatternCapGroup` has the block and its regularity. Bookkeeping.
- **`orbital-evasiveness-notes.md` §7's bipartite congruences** (B(n) mod p has period p − 1, so p ∣ B(n) when (p − 1) ∣ (n − 2)), which pending item A38(3) rests on. Power series and Stirling numbers; moderate.
- **Level 1⁺ (§6.3a), remaining**: Step 3 is assembled (`IsoStep3A.iso_intrans_even`, `iso_intrans_odd`) given `HypIsoStep2`. Discharging that hypothesis from Lemma L (`IsoOrbitals.lemmaL`) and Huppert needs the orbit's constituent group as a permutation group on the orbit. Step 4 is open on paper.
- **M\*_OCR at 2p, remaining** (`burnside-ring-view.md` §§7.5–7.6): Sub(K_{p,p}) at every p-by-cyclic group with a 2p-cycle (`TwoPKpp` has it at U₁, U₂, U₃; the general case needs the block systems of ℤ/2p); L(k) by Smith reduction beyond prime powers. Also `threshold-beyond-mu.md` Proposition B (s_Q = 2p, p ≥ 11).
- **`restriction-game.md` Theorem 1 and Lemma 2** (descent criterion; single-orbit escape bound): needs a model of the restriction game / decision trees on interval families. Possibly infeasible at reasonable cost.
- **Optionally, `HypHuppert`**: Mathlib has no "solvable primitive ⇒ affine", so this is a sizeable project.
- **Out of scope:** deriving the chain from Oliver's theorem, KSS, and the analytic inputs ((BH-SW)/(BCG), the circle-method reduction in `bcp-to-floor.md`). They stay named hypotheses.

## Building

This directory is a lake project. `lean-toolchain` pins `leanprover/lean4:v4.37.0`, `lakefile.toml` pins Mathlib to the tag `v4.37.0`, and `lake-manifest.json` records the exact dependency commits. The `.lean` files sit at the top level and import each other by bare module name (`import ArkCore`); the lakefile lists them as roots of one library with `srcDir = "."`.

```bash
cd lean
lake exe cache get        # prebuilt Mathlib; needs cache.mathlib.org
lake build                # ~20 minutes cold (the kernel checks in TwoForeign, ThreeForeign, E5Assembly dominate)
bash leancheck.sh         # per-file errors / warnings / sorry counts; or name files to check a few
```

**Memory.** On an 8 GB machine, a cold `lake build` can lose a Lean worker to the out-of-memory killer ("Lean exited with code 137") when `Phase3Check` is compiled alongside another heavy file. That is not a proof failure: `lake build Phase3Check` on its own (about 1.5 minutes) followed by `lake build` completes. At v4.37.0 a successful build reports 18,615 jobs.

`leancheck.sh` must run from this directory; it finds `lake` on `PATH` or in `~/.elan/bin`, and marks a file FAIL if the compiler exits nonzero even with no parsed error. The only expected warning is Mathlib's suggestion to adopt the module system, which it does not count.

**Network, for a sandboxed container.** `lake exe cache get` needs `cache.mathlib.org`; cloning Mathlib needs GitHub. elan downloads toolchains from `releases.lean-lang.org`. If that host is blocked, fetch the tarball from GitHub releases and register it by hand:

```bash
curl -sSfL https://github.com/leanprover/lean4/releases/download/v4.37.0/lean-4.37.0-linux.tar.zst -o lean.tar.zst
python3 -c "import zstandard,tarfile; tarfile.open(fileobj=zstandard.ZstdDecompressor().stream_reader(open('lean.tar.zst','rb')),mode='r|').extractall('.')"   # no zstd binary in the image
elan toolchain link leanprover/lean4:v4.37.0 $PWD/lean-4.37.0-linux
```

## Conventions

- The three groups of `burnside-ring-view.md` §7.5 are U₁, U₂, U₃ (`U1`, `U2`, `U3` in code), named apart from the cliques K_m. Lemma names keep their lowercase prefixes `k1_`, `k2_`, `k3_`.

- **Named hypotheses are `structure`s, never `axiom`s.**
- **Lean follows the text, not the reverse.** Names and statement order track the vetted documents; a formalisation that wants to rename something files a note instead.
- **Keep the pin; don't bump in the middle of a piece of work.** Most Lean failures here have been name drift, not wrong mathematics. Where a goal is routine, prefer a tactic or old, stable lemmas over a named iff-lemma or convenience lemma. Known deprecations at this pin: `if_pos`/`if_neg` (use `simp only [h, ite_true]`, `↓reduceIte` or `split_ifs`), `Set.mem_setOf_eq` (use `Set.mem_ofPred_eq`), `push_neg` (use `push Not`); at v4.37, also `Equiv.Perm.mem_support` (use `mem_supportFinset_iff`). The build at v4.37.0 still prints deprecation warnings, not errors, for `csSup_empty` (use `sSup_empty`; `Chiral`, `Directed`), `Finset.nonempty_iff_ne_empty` / `Set.nonempty_iff_ne_empty` (use the `ne_empty_iff_nonempty` forms; `Chiral`, `TwoPNLevelOnly`, `Upper`, `Mersenne`) and `Finsupp.add_apply` (use `add_apply`; `SylowTransitive`). They are left alone, because each becomes an error only when Mathlib removes the old name.
- **On a Mathlib bump, recheck the gaps** listed in `file-notes.md` ("Mathlib coverage"): several results here are hand-proved only because Mathlib lacked them.
- **Home-made notions** in `E5Core`/`ArkCore` (`IsPrimeN`, `pairs`, …) have their Mathlib bridges tabled in `file-notes.md`; add any new one there in the same edit.
- **A new file** gets a root in `lakefile.toml` and a row in `file-notes.md`'s index; `check_doc_figures.py --pass lean` checks both against this README's area table.
- **No dates or commit hashes here.** Status changes go through git history; `check_doc_figures.py --pass lean` enforces it.
