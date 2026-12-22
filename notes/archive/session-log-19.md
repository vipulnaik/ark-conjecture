# Session log 19 — a fifth fresh-eyes read of the arithmetic programme, and its fixes

*One sitting, 2026-11-28. A critical read, end to end, of `orbital-evasiveness-notes.md` (oen), `enumeration-proof.md` (ep) and `arithmetic-of-density.md` (aod), compared against `pending-checks.md` and `literature-findings.md`; quoted figures recomputed from `mu_table_ladder.csv` and `mu_table_exact.csv`; the Lean project built from scratch; then a patch. Correctness in spirit first, in letter second. `check_doc_figures.py` reported 0 findings before and after; one new check was added (§4), whose negative control fires on the two pre-patch sentences it was written for.*

---

## 1. Substantive errors

- **ep G.3a, S9 rows contradicted Lemma D2.** The summary table ("within-class cross as in S2, with r for c") and the per-shape S9 table (rows Fr² and (F/2)r²) used the independent-translation formulas that Part D2's "asymmetry" paragraph says a fused foreign class cannot have. Its translations are diagonal, so the cross pairs split by offset and the same-position pairs form a union of classes of total size C(F,2)·r — the class that makes S9 dominated. Rows replaced with the offset split; the totals still sum to C(n,2); no scored figure is affected (S9 is never scored as a winner).
- **ep F.4's box: "the headline constant 12 is attained twice — at n = 221 and at n = 2759".** It is attained at **288** rows (first at 221; 1175, 1919, 1943, … ; 2759 among them), under either reading of Q (the witness's q-part or the largest prime-power divisor of r − 1).
- **ep §S7 (Part 0) and aod §3.3.5: "on the exact table 1,261 of 1,352 F = 3 winners are even n … all but three at a safe prime … ≈ 37% near n = 2×10⁴ and rising".** Not reproducible on either current table. Requoted over [6, 10⁶]: 66,905 of 68,927 even, every one at n ≡ 2, 8 (mod 12), all but 64 at a safe prime, 40% of those two classes; the other 2,022 are odd n at c = 2^a (all of them), i.e. the escape. The structural claim stands; the numbers were an older frontier's.
- **ep J item 2 contradicted E″.** It said the certificate closes the L = c shape *by the leftover twist cap* and that the global promotion of E.3(ii) remains open. The certificates run on flat caps and close the two hard n on the fused rung's lower bound (E″), and the promotion is owed only below 1/25 (E.5). Rewritten.
- **ep J item 1** still cited "the wide B₃/B₂ margins of Part I" as live evidence (Part I says that population is empty) and "whether distinct powers ever *win* is open" (S12 is dominated above 1/25 by `ladder-completeness.md` Proposition 1). Rewritten.

## 2. Letter errors that changed the reading

- **oen §§1–2, Overview, the one-paragraph summary: the 1/2 cap attributed to Zassenhaus**, and §2 calling the C(n,2) case "essentially sharply 2-transitive". The needed fact is that a solvable 2-homogeneous group has prime-power degree — Huppert (2-transitive), Kantor (2-homogeneous, not 2-transitive); `solvable-relaxation.md` already cites it that way. Zassenhaus (near-fields, sharply 2-transitive) replaced by Huppert and Kantor in the text and the reference list.
- **oen §3: "3^{1+2} inside GL(3,7) … not metacyclic".** True only of the exponent-3 group (Part B's E, which ep specifies by generators). The exponent-9 extraspecial group is metacyclic and embeds in ΓL(1, 343) as C₉ ⋊ ⟨x ↦ x⁷⟩. Specified.
- **oen §7.1: "presentation complexes of perfect groups are ℤ-acyclic".** Needs *balanced* presentations: H₂ has rank (relators − generators) once H₁ = 0.
- **ep Theorem 2.3's box asserted the two-part reduction** ("where the maximum is attained at a partition into at most two parts") without qualification, while the proof below and oen's copy say it is unproved. Qualified in the box.
- **ep E.5, one-foreign-leftover sub-case:** the second reading's fix (state r′ ≠ r) was recorded but never applied. Applied, citing Part E's admissibility bullet.
- **oen Theorem 2.3:** "the k = 1 term being Theorem 2.2's transitive bound" — the k = 1 term is cap(n) = n(L(n) − 1)/2, a sharpening of 2.2's. The proof's recursive-step sentence was also garbled; rewritten.
- **aod §3.8:** n ≡ 1 (mod 12) at D ≥ 4 was said to vanish because c would have to be even. True at D = 4, 12; at D = 6, c is odd and the cause is ℓ = 3 (3 | c).
- **aod §3.3.8:** "lifts n ≡ 5 (mod 12) to a maximum of 0.10975 — 22 of those 35 rows use r = 487" was an old-frontier count. Over [6, 10⁶]: 2,250 rows, maximum 0.17150 (n = 67,193); 884 via (r − 1)/2 a power of 3 (828 on r = 39367 = 2·3⁹ + 1), 1,366 via a 3-power block.
- **ep Part I census S5 cell and aod S5 row:** "59 of the 80 winners on the exact table at r = 12289" → 108 of 129 on the exact table [6, 10⁵], all in n ∈ [19451, 27383].
- **ep G.4:** "3,053 of 3,053 fused-form witnesses" → 547,604 of 547,604 fused classes over [6, 10⁶]; "at the median density, c ≥ 0.2n" → 0.17n.
- **oen §2.4 and aod §6.3(a): "ten shapes S1–S10"** → twelve, S1–S12 (the census runs to S12).
- **ep Part I:** "Proposition 2 caps two foreign primes … at 1/9 (even n) or 1/16 (odd n)" read as S6 at odd n; S6 lives only at even n, and the 1/16 is S11. Reworded.
- **aod §4.2:** "(0.113 at n = 12)" beside a scan ranking n = 56 first (0.11104) read as a contradiction; 0.113 is the continuous formula, the exact count is 7/66 = 0.106. Said so.
- **Smaller:** oen §7.13's 1,254 dual mismatches scoped to the 1,500 draws (fact 7's 622 is over 740 distinct properties); oen §7.4's B(n) list labelled n = 3–7; aod §3.2.5's 395 / 21 table scoped to the 2,600 prefix; aod §1 doubled dash and a redundant 10⁵ sentence; aod §5 "the next value up, n = 2303" (it is neither next by n nor by density); oen Overview's duplicated `johnson-presentations.md` sentence merged; `pending-checks.md` T5's "closed at every a" given its J0a qualifier.

## 3. Checked clean

Theorems 2.1 (both halves) and 2.2, and its 177 exact values below 1000 (recomputed); the V recursion and its closed form, the cap(127)/cap(129) and cap(1425) figures; B₀(1460) and B(1460), and B₀(1425) = μ\*(1425) = 171,991 (recomputed: B₀ is attained there); n = 308 and 3239 terms; the 343 under-statement table; Lemma B′'s proof; Lemma C, its three witnesses, and Corollary C′'s threshold 371 (and 763 at the old floor); D1, D2, D2q, the n = 85 and n = 91 groups' orbitals, and D2′'s 471 (and 1582); Part E's value formula, the witness table (all eight rows' orbitals, and μ\*(255) = 3403), the lcm cross-term box; E′'s s-ladder; E.1, E.2 (Cap(2, 3, 5, 7, 17)), E.3(i)–(iii) (Cap′(3) = 39, Cap′(7) = 14,209, Cap′(13) = 58,192,753), E.4, E.5's four sub-cases and all twelve exceptions, E.6; the Cunningham-chain sharpness instances; F.1's n = 1775 boundary, F.2, F.3, F.4 (D(δ₀) at three δ₀); G.3a's S1–S8, S11, S12 tables and every "built" sum including n = 2759; Part I's census totals and percentages, the odd-n route table, n = 12's 7,115 groups. aod: §2.1's S2-by-F counts; §3.1–3.3 local analysis, x\* and cap columns, the cap₂(1/u) table, the admissible-d table (rederived cell by cell), the uniform singular-series bound 2.858; §3.2.4's three worked n and n = 247; §3.4's window identity; §3.8's residue table keying; §4.2's S6 table and the 1/9 family; §4.3's ratio windows and counting constants; §5's decade and block minima (recomputed), 3804661's factorisation, n = 11819, n = 935; §6.1's feasibility rows, §6.4's 13 + 13 covering lists; §6.8's PD(1) Dickman values. oen §§7–9: the metaproperty diagram's separation counts, fact 3's n = 10 groups, the bipartite e.g.f., ODE, parity and mod-3 laws and the 240-covering primes, the parity lemma and the Sylow-form proofs, the A₅ counts, the collapse-dualisation lemma and dunce-hat f-vectors, the half-split criterion and 12T162's data, §9's scorpion counts, the D = 13 shape, the n = 45 and n = 58 orbitals, the t and t_eff distributions, the structured-group table at every residue, n = 83 and n = 851, Theorem 9.1. Table recounts (both tables): row counts, floor and argmin, 39 rows at or below 1/16, census winners by shape and F, S5's four Fermat/near-Fermat primes, odd n below 1/9 and 1/12, ≥ 1/4 share.

**Lean.** Built from a clean checkout (toolchain from the GitHub release per the README's sandbox recipe, Mathlib from the cache): `lake build` completes, 18,350 jobs, 0 errors, 0 `sorry` warnings; `#print axioms` on `PartEMu.e6_mu`, `E5Assembly.e5_exceptions`, `Prop1Final.prop1`, `TwoForeign.s6_ceiling` and `Part0Mu.muStar_le` gives only propext, Classical.choice, Quot.sound. Statements spot-checked against the text: E.5's six (c, r) exception pairs, Proposition 1's F ≤ 15 (file-notes records the text's 16 as one loose), `HypHuppert`'s form. No mismatch beyond those file-notes already records.

## 4. `check_doc_figures.py`

**PASS 5 now checks prose that sizes the census.** A line mentioning the census that describes it by a range S1–S*k* or a spelled-out shape count below the canon's highest S-number is reported. Control: on the pre-patch notes it reports exactly oen §2.4 and aod §6.3(a); after the patch, 0 findings overall.

## 5. Skipped for effort budget

*Flagged so they can be requested.*

- oen §10's assessment (the May–July 2026 falsifications it cites) and aod §3.6's OpenAI/Runbo Li rows were not checked against sources.
- The n = 10 search state, the GAP-side figures (§7.4's 16,712 groups, §7.9's template counts, the half-split scan) and `metaproperty_ladder_check.py` were not rerun; figures were checked for internal consistency only.
- aod §3.8's count ratios and §5's 44,091-entry worklist were not recomputed; `converse_check.py`, `validate_table_v3.py` and the certificates were not rerun (the recounts above used an independent parser).
- The Lean files were spot-checked at the headline theorems, not read statement by statement against the prose.
- Satellite notes were opened only to resolve claims (`ladder-completeness.md` Proposition 2); the satellite pass is next.

---

# Part 2 (same day, after `3d66f22`): the two skipped checks, then the satellite pass

*Requested: §5's first item (literature) and fourth item (Lean statement by statement), then satellites in the order `threshold-beyond-mu.md`, `three-uniform-note.md` + `general-k-note.md`, the rest. No script reruns (none of the results read looked suspicious); the n = 10 search deprioritised.*

## 6. Literature (oen §10, aod §3.6)

- **Confirmed against sources:** the unit-distance disproof (OpenAI, announced 2026-05-20, Golod–Shafarevich class field towers; remarks by Alon et al. arXiv:2605.20695 and Sawin arXiv:2605.20579); the Jacobian conjecture in dimension 3 (Alpöge, July 2026; Isabelle AFP verification; dimension 2 still open); R. Li arXiv:2508.18285 — the abstract claims 0.679 *for infinitely many p*, so aod's caveat (positive proportion owed) is right; OpenAI, *The Poisson–Dirichlet law for prime predecessors* (openai/math family 011, the 24 September 2026 version, proving Ford–Konyagin–Luca's Conjecture 5) — aod's "Sept 2026" and its description are right. Later papers already build on it (e.g. arXiv:2611.28392, which gives a convergence rate; arXiv:2611.12756).
- **Fixed, oen §10:** "the falsification of the Dinitz–Garg–Goemans conjecture" — what fell (Rybin, July 2026: fractional cost 58 against unsplittable 60) is Goemans' *cost-preserving strengthening*; the Dinitz–Garg–Goemans congestion theorem stands. Reworded.
- **Not verified:** whether the PD(1) paper is unformalized (aod says so). openai/math's formalisation catalogue was not reachable from here; a community probe (eigendash/openai-math-visualised) reports components 1–2 agreeing numerically and 3–8 deviating at p ≤ 3·10⁷, which at that range is not evidence against the theorem.

## 7. Lean, statement by statement

Read every *definition* that carries meaning (`OliverChain`, `OliverG`, `minOrb`, `muStar`, `muVT`, `qmax`, `muChi`, `muDir`, `orbit2`, `orbitals`, `chiFix`, `DownProp`, `HypKSSOliver`, `HypHuppert`, `GAdm`, `partAdm`, `FoFree`, `IsBsafe`/`IsBrefined`, `Floor`, `Escape`, `ShapeFr`, `Ceiling`, `FPF`, `theta`, `tau`) and the statements of the headline theorems in `file-notes.md`'s index, against the prose they cite.

- **Proposition 1's form (`ladder-completeness.md` §2).** The prose said "let W attain B; then W is one of …"; `Prop1Final.prop1` proves that *some* optimum C′ (same n, SAFE ≥) is (and assumes `FoFree`, D2 parts being handled by `E6.d2_case`). The stronger reading is false as stated: an S12 can tie B and is only *dominated*. Statement reworded to the existential, citing `prop1`. Its F ≤ 15 holds only with ≥ 2 parts, as the prose's own shapes require.
- **Checked clean:** `DownProp` is invariant under every permutation of V, so `HypKSSOliver` (quantifying over every non-evasive P) is the true KSS + Oliver statement and not vacuous; `chiFix` is the KSS orbital complex; `HypHuppert` is Galois/Huppert for soluble primitive groups (true, so `muVT_eq`'s "upper half given HypHuppert" and threshold-beyond-mu §1.2's "unconditional" agree); `Floor`, `cover_hyp`'s Fmax condition (gives F ≤ 15, 8, 3 at 1/25, 1/16, 1/9), `Escape` (F ≤ 25 times a prime power, or prime), `Ceiling` (1/4 even, 3 − 2√2 odd), `thr_realised`, `s6_ceiling`/`s11_ceiling` (and `_lt`), `no_three_foreign`, `e6_mu`, `sigma0_muStar`, `muStar_ge_qmax`, `muStar_le_two_muChi`, `muStar_le_muDir`, `orbit_law` (θ as in general-k §2.2, prime c), `free_galois`, `sylow_transitive`, `cross_orbit` — each matches its prose.

## 8. Satellites

**`threshold-beyond-mu.md`** — read §§0–4 and §6.3 critically (§§5, 6.1–6.2, 6.4–6.5, 7–10 skimmed for cross-references only).
- **Fixed:** §0 said 489 gap rows not yet modelled; §2's table, §6.4 and §10 have 2 of them (n = 1395, 3555) closed, leaving 487. §0 updated.
- **Fixed:** Proposition L's proof used k for both the Reduction Lemma's block count (k ∈ {1, 2}) and the §3 Proposition's orbital-class count (d/2) in one bullet, so "k ∈ {1, 2, 3, 6} is good" read as a claim about the wrong k. Disambiguated.
- **Fixed:** §4's hand closure argued that a cyclic-by-q group is 2-homogeneous only in prime degree because "its normal cyclic subgroup must meet the socle trivially" — not so (a nontrivial normal subgroup of a primitive affine group contains the socle). Replaced with the correct two-case argument; the conclusion stands.
- **Checked clean:** the §3 Proposition and proof; the k = 2, 3, 4 rows of the χ table (enumerated by hand); the prime-power goodness argument and |χ − 1| < 2^k; χ(Δ_{T_B}) = 1 − (−1)^B C(N − 1, B); the bi-resistance window 20–24 at n = 10; the core-passing remark; all six ceiling-table entries (μ\* and cyc columns); Proposition U's proof (all cases, the 3 − 2√2 maximisation, the n/q(n) ≤ 5 count) and the |E| ≈ 1.7·N/log N figure (against the domain, not N); the ten-row "first rows" table (every C(n,2), shape, k, q and value) and n = 63's entangled orbitals; n = 2759, 923, 1159, 15515 decompositions; U at n = 110, 154, 171 and the 294 count; §6.3's AGL(1, 16) example, Steps 3–4 thresholds, Conjecture P's induction, the Sym/Alt(k) j-set bound, the twisted-wreath inequality chain.

**`general-k-note.md`** — read in full.
- **Fixed:** §5 said κ_k = τθγ "with each factor at most k" — γ_k is at most m, unbounded in k (§5's own parenthetical says the Galois gain is unbounded). Restated as a k² loss against c·d.
- **Fixed:** §4's closing said the table's modulus is 12 at every arity, two sentences after saying the realised cells depend on the primes of k(k − 1). Scoped to the generic column.
- **Fixed (letter):** the `KUniform` parenthetical omitted that the Lean law is for prime c.
- **Checked clean:** Proposition 1 and its Lean check (c = 16, k = 4: 20); the k = 3 J0a′ proof's counts (progressions, component cosets, equilateral triples, the a = 21 order count 15.8 vs 19, Huppert's exceptional ±-transitive values 200/784/4840/93104); the near-counterexample table's AΓL column (80, 4960, 1344, 113792); τ, θ (c = 13, k = 5 at d = 3, 6), θ_k(foreign) at k = 2–5; the non-split examples (36 at c = 9; 3087 at c = 343); the §3 ledger; the β identity; §6's c = 32 partitions.

**`three-uniform-note.md`** — headline statements checked (§§2.1–2.2.3, 3.1–3.2, 5.6.1), not read in full.
- **Fixed:** §2.1 "orb_k ≤ c·d/κ ≤ c(c−1)/k" — κ can be 1, so the bound is c(c−1), not c(c−1)/k; the density conclusion is unaffected.
- **Checked clean:** the κ rule, the Galois-gain theorem's conditions (agree with general-k's L₃ = 6 criterion), the c = 2^p free-action Proposition and its a ≤ (c − 2)/6 cap, the solvable 3-homogeneous list, Livingstone–Wagner, orb₃(c, c − 1, 1) by c mod 3.

**Checker.** No new pattern: the two count errors found (489/487, and the c(c−1)/k bound) are a stale count inside one file and an inequality, neither of which a lexical pass catches without false positives. Still 0 findings.

## 9. Skipped for effort budget (Part 2)

- `three-uniform-note.md` §§4–10 (census, engine, ceiling table at k = 3, escapes, n = 133) read only where cited.
- `threshold-beyond-mu.md` §§5, 6.1–6.2, 6.4–6.5, 7–10 not read critically; `conjecture-p-proof.md` not opened.
- **The rest of the satellites** (about thirty notes) not yet started.
- Lean proofs were not read; only statements and definitions (the build already certifies the proofs).

## 10. openai/math formalisation status (after Vipul's check of `lean/docs`)

Cloned openai/math (commit `3344da599`, 2026-11-24). No `lean/docs/011.md` or `029.md`, and neither family in `lean/formalization.yaml`. So aod's and oen's "unformalized" for the Poisson–Dirichlet paper, and the Artin family's status, are confirmed. Other families `literature-findings.md` entry 24 names: 003, 007, 132, 176 and 186 have `lean/docs` pages; 284 and 314 do not. 007, 132, 176 and 186 have pages that postdate the 2026-10-07 snapshot, but entry 24 rules each out on content, so nothing changes. Added a dated recheck line to entry 24 and to `pending-checks.md` A46. The release counts in entry 24 (722 manuscripts, 372 families, 235 linked formalisations) are dated to the release and left as they are; the repository now has 730, 375 and 248 `lean/docs` pages.

---

# Part 3 (after `3e4075e`): the three skipped satellite reads, their Lean, and the short note

*Requested: §9's first three items (`three-uniform-note.md` §§4–10; `threshold-beyond-mu.md` §§5, 6.1–6.2, 6.4–6.5, 7–10; `conjecture-p-proof.md`), the Lean behind them, then the short note, its LaTeX twin and the bridge.*

## 11. `three-uniform-note.md` §§4–10

- **Fixed, §6.1's count of the Galois escape.** It read "r ≡ 1 (mod q²) … a positive proportion of primes by Dirichlet … reaches O(n/log n) values of n". But r ≡ 1 (mod q²) gives t = q², a foreign value linear in n, which only beats the class ceilings at small n (n = 133 is the instance). To beat β·n² the foreign twist needs t ≥ β·n, i.e. r − 1 = u·q^e with bounded u and q | a ≤ log n, and the Galois block needs c ≫ n/√(log n). So the escape reaches O((log x)³) values of n ≤ x, polylogarithmically many, not O(x/log x). Rewritten with the derivation; §6.5's "O(n/log n) or finite" stays true.
- **Fixed, §4.3:** "a a prime power ≥ 5" for the S1 Galois gain — gcd(a, 6) = 1 is needed too (a = 9 fails); restated.
- **Fixed, §8's Part F row:** orb₃ ≤ c(c−1)/κ₃ omitted the Galois factor m.
- **Checked clean:** the fibre-bound cases of §4.1 (c′ ≥ 2ℓ/κ₃; r ≥ 2q + 1 ≥ 2ℓ + 1; the a = 5 small-class case; the fused-pair cross bound) and the diagonal AΓL(1, 32) counterexample (9920, 1984); every census figure (S1 0.2, S2 0.0333 and 0.0171, S3 57/19, S4, S6, S7, S9 at n = 78: 506); §4.3's 2^a table (all four rows); the q = 5 foreign table; §5.3's efficiencies and 4.84; §5.4's search table (all four rows and the n²/4 ceilings); §5.6.2's cut costs and §5.6.3's mod-12/mod-24 table; §5.7's table (every β₃, share and k = 2 cap, both κ_c columns), the class-11 tie, and the obstruction box including (2 − √3)/8 = cap₂(1/6)/2 and 1/18 = cap₄(1)/2; §6.2's r-table (all seven rows) and alternatives table; §7's rows.

## 12. `threshold-beyond-mu.md`, the rest

- **Fixed, §7.2:** "the floor, 0.0938 at n = 923, is bound on a fused matching class." It is bound by the rescored foreign block, C(283, 2) = 39,903 = 0.09378·C(923, 2), with the fused class 5·C(128, 2) = 40,640 just above. (The fused-class binding is n = 1159's, under the first goodness rule.)
- **Fixed, §7.2:** S5's index under q = 2 was called "exceptional at k = 3, 5 and 7". q = 2 is bad at *every* odd index > 1 (the vertex set alone has odd χ), which is the reason S5 gains nothing.
- **Fixed, §6.5:** "Lemma R … holds for every k ≥ 9" overstated what is proved; the *Status* lists a uniform room bound as open. Restated as holding in every construction run, with the uniform version open.
- **Checked clean:** §5's Proposition and proof, n = 21's orbitals, the s(n)/s\*_N table and the 1/26 → 1/6 statement, 155/1703/2759 decompositions, n = 15's AΓL(1, 8) orbital; §6.1's ν\* bound and corollary, the G\* table's internal consistency, the n = 10 Smith remark, χ = 9 − 36 ≡ 1 (mod 7) at n = 21, n = 30's (14, 16); §6.2's Proposition B (all cases, including p = 5, 7 by hand), the k-table entries against the seven rechecks, Proposition B′ (G(h), the congruence, k ≡ −2), the p = 3 skeleton, B″; §6.4's row bookkeeping (335 + 106 + 40 + 496 = 977; 481 + 7 + 2 = 490; 487 left), the skeleton χ formula, n = 171's Lucas step, n = 1463's χ = 695, V(4) and V(6), m = 99's construction, n = 1035's Lemma S, the 18 k's factorisations; §6.5's proofs of Lemmas F, R, G, the congruence, union, pure pieces, Theorem G and the pieces; §8.2's three block rows, AGL(1, 32) and AGL(1, 128) orbit counts; §8.3's table and the 20-point witness; §8.4's parity argument.

## 13. `conjecture-p-proof.md`

Read in full. **Checked clean:** F1–F5; Lemma 1's induction; Lemma 2 and the PSL(2, 8) remark; Lemma 3's two branches; Lemma 4's overgroup and induction; Lemma 5's transitivity and 2-closure steps; Lemma 6's maximality argument, the Borel and dihedral cases; Lemma 7's reduction to 2k(|T| − 1) < q(|T|)^k, the Lie-type bound, the k ≥ 6 step and the A_n inequality. The LX case analysis was followed, not checked against the memoir; the appendix computations were not rerun.

## 14. Lean for these notes

Read the statements and meaning-carrying definitions of `Upper` (`Nstar`, `NCx`, `OliverCond`, `Fits`, `mN`, `mtyp`, `SingleType`, `Pin`, `PB`, `HypStep2`, `HypStep2Block`, `HypConjP`, `HypStep5`, `E1`, `E2`, `Utyp_even`, `Utyp_odd`, `step4`, `Utyp_*_steps`), `UpperDensity` (`Ceiling`, `E1_count`, `E2_count`, `ceiling_density`), `Threshold` (`FT`, `kT`, `specT`, `capT`, `WT`, `goodT`, `thr_realised`), `CycGood` (`InvCx`, `Good`, `good1/2/3/6`), `KUniform`, `KUniformPP`, `Mersenne`, `CrossOrbit`. **No mismatch.** Points checked specifically:
- `OliverCond` asks χ ≡ 1 (mod q) for every chain and never χ = 1; that is the prose's exact condition, since a trivial-top group has a chain for every prime q.
- `HypStep2`'s `SingleType` is on the pairs of the whole N\*-class, not one orbit, so it is not vacuous on swapped orbits (a first worry, checked against `Pin`); it is the prose's Step 2.
- `HypConjP`'s existential prime-power divisor is equivalent to q(n); `E1`/`E2` match E's clauses; `Utyp_even` carries no evenness hypothesis, which only makes it hold at odd n too (weaker there).
- `kT` and `FT` match Proposition L's cells class by class; `WT` takes t = q odd, q > 7, which `goodT` needs.

## 15. The short note, its LaTeX twin, and the bridge

**`mu-theta-n2-note.md` and `-latex.md`** — read in full; the twins compared word by word (no content difference). **No error found.** Checked: Proposition 1's argument (including void fixed complex, χ = 0); the chain's normality (P ⊴ H suffices, and O_p(H) makes it normal in Γ, so `OliverChain`'s stronger form defines the same class); every local-analysis claim, rebuilt from the three mechanisms into the admissible-d table, cell by cell; C0 = 0.6351664 and 2.8582486 recomputed (ℓ < 10⁷); the one-coincidence-per-ℓ argument; condition 4's {r, 2r, 3r, 4r}; both constructions' chains and orbitals; the n ≥ 29 inequality, 1/300 and 1/150 corners; the n = 12 and n = 45 groups (orders, orbitals, BCG conditions); §4's family and the δ ≤ 1/2 argument; 0.0462 and its ×16; δ(6), δ(12). BBKN's abstract confirms n^{5/4−ε} under ERH, n^{3/2−ε} under Chowla, "eventually evasive". *Not verified:* that the Chowla result is BBKN's *Theorem 1.4* (the abstract gives no numbers).

**`note-to-framework-bridge.md`** — read in full.
- **Fixed, §4b:** J0a′ was "reduced to a component argument but not proved"; it is proved at k = 3 for a stand-alone block (general-k §1). Same staleness fixed in `claude-understanding-of-project-plan.md` §"bullet 5".
- **Checked clean:** η = 2/d and the served-classes row; the note-family table (all six x\* and δ₀); the framework ceilings and balance points (0.5, 0.3660, 0.2929, 0.25, 0.2247, 0.1340) and the window argument; 25× and the 1/350 < 0.0462 < 0.0718 chain; the 13 + 13 count (8 + 5 per parity); n = 17's group; §4 item 3's 1/48, 1/20, 1/30; the 2183 figure; §4b's directed constant (5 − 2√6)/2. *Remark, no edit:* with Lean's F ≤ 15 the odd-n list is 12 systems, not 13 (F = 16 is the closed boundary); a superset is still a valid covering, so nothing is wrong.

**Checker.** No new pattern; still 0 findings.

## 16. Skipped for effort budget (Part 3)

- The remaining ~30 satellite notes (next, on request).
- `conjecture-p-proof.md`'s Li–Xia case analysis against the memoir, and its appendix computations.
- All script reruns (none suspicious); `bcg15_scan.py`'s 26 failures and the covering counts 9/25/66 were not recomputed.

## 17. Follow-up on the short note: local analysis by brute force, §5 against Shparlinski

- **Admissible-d table, brute force.** For each n mod 12 (four representatives each) and d ∈ {2, 4, 6, 12}, enumerated q over residues and tested whether L1·L2·L3 covers every residue mod 2 and mod 3 (odd n with the halved L3). Output matches the note's table cell for cell. ℓ ≥ 5 cannot obstruct (at most three roots). C0 and 2.858249 were already recomputed in §15.
- **§5 against Shparlinski (arXiv:1304.0188, full text).** Confirmed: Theorem 1, n^{5/4+o(1)} for all large n via Bombieri–Vinogradov; Corollary 3, c·n^{1.677} with exceptional set O(x^{0.354}(log x)⁴) via Baker–Harman; Theorem 2's hypothesis is the positive-proportion form (so the Li caveat stands); §5: Elliott–Halberstam lifts Theorem 1 to 3/2 and allows any α < 1 in Theorem 2, and Chowla (individual progressions) is described as possibly harder than EH. BBKN's Theorem 1.4 (a) is the Chowla n^{3/2−ε} result, as the note says, and (b) is ERH n^{5/4−ε}.
- **Fixed in both twins:** the quantifier paragraph said "3/2 is conditional" without mentioning Shparlinski's Corollary 4, an **unconditional** c·n^{3/2} for all but O((log x)⁴) n ≤ x. On the all-large-n row 3/2 is indeed conditional, but omitting Cor. 4 understated the unconditional state; it and Cor. 3's exceptional set are now stated. (`aod` §3.6 and `literature-findings.md` already had both.)
- **Small mismatch, no edit:** the note says EH gives "3/2 − ε for every ε > 0"; Shparlinski states 3/2 (in the n^{·+o(1)} sense). Equivalent for the note's purpose.
- "Neither (BCG₁/₅) nor Chowla is known to imply the other" is the note's own claim, not the literature's; nothing in either paper bears on it.

---

# Part 4 (after `1722f76`): satellite pass, tiers 1–2

*Order agreed with Vipul: by relevance to live claims in the core documents. Tier 1: `ladder-completeness.md`, `bcp-to-floor.md`, `entangled-generator-finding.md`, `shape-counting.md`, `small-degree-computation.md`. Tier 2: `shparlinski-constants.md`, `monotone-transitive-note.md`, `chiral-graph-properties.md`, `directed-graph-properties.md`, `solvable-relaxation.md` (and `literature-findings.md`, below).*

## 18. Tier 1

**`ladder-completeness.md`** — read in full.
- **Fixed (letter, with a semantic edge):** Proposition 2's preamble said "S6 reaches 0.113 at n = 12"; that is the continuous ceiling for {5, 7} at q = 2. The actual orbit count is 7/66 = 0.106, below 1/9, as the Lean note further down says. Labelled.
- **Checked clean:** Proposition 1's proof (share > 1/5, ≤ 4 parts, the window, the S12 merge including p^b ≥ 5 from n ≥ 76, F ≤ 16/15, the three-foreign exclusion both by enumeration bounds and the q ≥ 37 argument: 0.028 and 0.025, k ≤ 17, 2q/17 > 3, and the k < 12.5 efficiency bound); Proposition 2's suprema (1/9 at y₁ = 1/3, 1/16 at x = y₁ = 1/4) and n = 4376's 0.11111 from orb(1459, 729) and orb(2917, 729); Proposition 3's margins 0.023 and 0.0093 and relative margins 0.171 and 0.129; 0.3·log³n/n ≈ 0.023 at n = 10⁴; the caps at F = 13, 14, 15; (2·3^e + 1, 4·3^e + 1) both prime exactly at e = 1, 2, 6 for e ≤ 12 (recomputed).

**`bcp-to-floor.md`** — read in full.
- **Fixed (cross-reference):** §2 cited the bridge's §5 for the even-twist argument; it is the bridge's §4, item 3.
- **Checked clean:** the Reduction Lemma's bound and its n²/2 normalisation; the window optimisation and δ(k, d) = cap_k(2/d); every grid cell, rebuilt from the mod-4 and mod-3 pins class by class, plus the class-11 alternatives (0.0670, 0.0670, 0.0502) and the k ↔ d/2 symmetry with the (3, 2)/(1, 6) tie; §4.1's Bessel count and §4.2's error bookkeeping (A ≥ 5B + 1); §6.1's counterexample and §9c's m/φ(m); §9b's local factor via Ramanujan sums, and Π_{ℓ≥5}(1 − 2/((ℓ−1)(ℓ−2))) = 0.72160 (recomputed); §7's 0.96² × 0.07180 = 0.06617 and 0.96² × 0.05051 = 0.04655; 1/13.9 and the 1.8 factor; 140/25,353 and 34/3,114.

**`entangled-generator-finding.md`** — read in full; its repairs are reflected in the current text.
- **Fixed (status):** §3 item 7 flagged the short note for review because of the mod-24 apparatus and attainment claims; the note now keys mod 12 and states lower bounds only. Status line updated.
- **Checked clean:** the three witness groups' orders and orbitals (n = 78: {468, 507, 1014, 1014}; n = 105: {812, 841, 1081, 2726}, with 2 of order 23 mod 47; n = 33: {21, 156, 169, 182}); the status box's current values at 207, 231, 253 and 1817's decomposition.

**`shape-counting.md`** — every count recomputed by a fresh enumerator: N(δ₀) = 24, 65, 83, 112, 164; N_foreign = 9, 25, 30, 42, 66 with the parity splits 6/3, 11/14, 14/16, 22/20, 37/29; the strict-reading counts 17, 53, 145; k ≤ and F ≤ columns; the additive partition column 7, 14, 26; the Meinardus constant 2.5317; the "4 at odd n, 5 at even n above 1/16" count. **All match.** This also discharges §16's skipped "covering counts 9/25/66".

**`small-degree-computation.md`** — read §§4–6 (the sections the core cites); §§7–10 are the n = 10 search, which is deprioritised.
- **Checked clean:** μ\*(10) = 20 and μ\*(12) = 18 against δ_S2 = (Q − 1)/(n − 1); the wreath and trivial-top orders (800, 200); [18, 48]; χ(M₁₀) = 45 − 630 + 3150 − 4725 + 945 = −1215; the 12,005,168 isomorphism-class count; the n = 10 battery tag sum (75), backbone sum (409), and n = 12 census sums (7,115; 425).

## 19. Tier 2

**`shparlinski-constants.md`** — read in full, against the paper read in §17. **Checked clean:** (BH)'s form matches Theorem 2's hypothesis; §1.5's orbital table and the n = 10 cross-check (20 vs 50 > 22); §2.1's c₀ chase; §2.2's minimum (A/8)^{1+α}/2 = 0.0153; §2.3's two branches and 2.1·10⁴; §3(b)'s cap x/(2√2 (log x)^{3/2}) at 411 and 1624, and the 933x; §5's threshold and the n/(log n)^{3/2}, n/(log n)² columns; §6's D(δ₀) = 26.67 at the floor and ≤ 630 at 1/350.

**`monotone-transitive-note.md`** — read in full.
- **Fixed (scope):** "The chiral frontier is therefore n = 13" — true among prime powers (where KSS is the Sₙ analogue); at non-prime-power n the chiral question is as open as ARK. Qualified, citing chiral Theorem 2′.
- **Checked clean:** Propositions 1 and 2 (the Sylow count), A₅'s transitive subgroups on pairs, the A₂ₚ construction (order, evenness, chain, transitivity), T(12,162)'s bi-resistance, Illies's 56 sets and zero signed count, the A₄ 32-set example, the grid parity formula in all three cases, §5's rank-3 argument, the A₅ and PSL(2,7) census totals (456,847 / 4,377 / 238; 129,758 / 121), the running total 1,647,681 / 2,630, Lutz's f-vector and nerve χ, the involution complexes' χ = −165 and 168, the Heawood χ.

**`chiral-graph-properties.md`** — read in full. **Checked clean:** Theorem 1; rules (T), (M), (F2) including the full-twist evenness; §4's index-2 split by c mod 4 and every verified orbital; 3²:Q₈; the Zolotarev argument and Theorem 2′; §5's verified orbitals at c = 5, 13, 17; cap_F(η; ε) and its values 3 − 2√2 (×0.686), 0.10102 (×0.754), 1/9; §6 item 4's B_safe argument.

**`directed-graph-properties.md`** — read in full. **Checked clean:** Theorem D1; the −1 ∈ T ⟺ d even criterion and η_dir = t/(r−1); every directed ceiling and ratio, the class-2/8 shape switch (cap₁(1/6) = 0.0840 vs cap₃(1/2) = 0.1010), class 11's 0.0420 vs 0.0505 and F = 8's 0.0359; the two cap identities; the rank sequences; 2^{45} = 3.5·10¹³; 32 of 64 tournaments with a dominant vertex; 42 oriented graphs on 4 vertices. *Remark, no edit:* D3's reflection argument is phrased via "2m ≡ x + y" with a parity case split; the reflections i ↦ m − i give m ≡ x + y directly at every n, so the case split is unnecessary (conclusion unaffected).

**`solvable-relaxation.md`** — read in full. **Checked clean:** Propositions 1–2, the n = 2q family, the odd balance 3 − 2√2 at x₂ = 0.41421, the exceptional thresholds n/4 and n/5.83, Proposition 3's 1/9 and 1/16 and all eight table rows (decompositions and densities), §4's ratios 1.373, 1.698, 1.866, 2.390, the 1.80 factor, and C₅ ≀ C₂'s 10/10/25.

**Checker.** No new pattern; still 0 findings.

## 20. Skipped for effort budget (Part 4)

- `literature-findings.md`: only the entries already checked against sources in §§6, 10, 17 (unit distance, Jacobian, Dinitz–Garg–Goemans, R. Li, PD(1), openai/math, BBKN, Shparlinski). The rest (Angel–Borja, Barmak–Minian, Lutz, Illies, Brown, Shareshian–Woodroofe, Matomäki–Maynard–Shao and others) were not checked against sources.
- `small-degree-computation.md` §§1–3, 7–10 (pipeline and the n = 10 search).
- Tier 3: `small-degree-verification.md`, `johnson-presentations.md`, `burnside-ring-view.md`, `restriction-game.md`, `approach-rate-note.md`, `fusion-count-ceilings.md`, `hardness-of-evasiveness.md`, `verification-lessons.md`, `groupprops-lean-thread.md`, and the archived `three-part-family-split.md`, `t5-resolution.md`, `a18-resolution.md`.
- No script reruns; the census totals and table figures were checked for internal arithmetic only.

---

## Part 5 — skipped-for-budget checks

### §21 Fixes
- `directed-graph-properties.md` D3: dihedral self-pairing argument now uses the reflection i ↦ m − i with m ≡ x + y; no parity case split.
- `literature-findings.md` §19a: coset-poset entry cited the later Guralnick–Shareshian–Woodroofe paper (arXiv:2312.16319) as the non-contractibility result; now cites Shareshian–Woodroofe, arXiv:1406.6067, Adv. Math. 2016 (never 𝔽₂-acyclic), with GSW as the rational-homology strengthening. Neither gives χ̃ ≠ 0.
- `hardness-of-evasiveness.md` §2 row 3: attribution and CFSG input aligned with the above.

### §22 Checked clean
- `small-degree-computation.md` §§1–3, 7–10: every §2.4 t-table row; stage totals 967, 7,115; 1,294/1,111/183; 699+577+21 = 1,297; 56%, 94.0%, 10.4%, 0.162; §8.2 projections; §8.2a cost model; §8.4 54%/29%.
- `approach-rate-note.md`: x*, slopes, 0.30 constant, 69.2%/99.4%, ln 2 argument. Not verified: the "3·C₀ vs 4·(9/8)·C₀" normalisation remark.
- `outputs/n12/groups_out_12.txt`: `verify_emission.py` passes; tag counts give 645 + 12 = 657 at q = 2, matching §6.1 and supporting the retagging explanation of the 425-vs-427 dagger.
- `literature-findings.md` sources: Scheidweiler–Triesch, Korneffel–Triesch, Black, Kulkarni–Qiao–Sun, Angel–Borja, Barmak–Minian, Bollobás 1976, Best–van Emde Boas–Lenstra, Chakrabarti–Khot–Shi, Jones–Zvonkin, Oliver 60-vertex / Lutz / Benedetti–Lutz.
- `johnson-presentations.md` §§1–5: definition, partial-linear-space axioms, Proposition 1, A₅/AGL(1,5) parity, Kantor and Livingstone–Wagner statements, order bound.
- `check_doc_figures.py`: 0 findings.

### §23 Still skipped
- 425-vs-427 dagger: `consume_gap.py --estimate-only` stalled after n-detection for >15 min; stopped. Dagger stays open.
- `literature-findings.md`: Skorobogatov–Sofos, Black spacing details, Mérai, Lichtman.
- Tier 3 not read: `small-degree-verification.md`, `burnside-ring-view.md`, `restriction-game.md`, `fusion-count-ceilings.md`, `verification-lessons.md`, `groupprops-lean-thread.md`; `johnson-presentations.md` §5 tables (F / log10 figures) and §6; archived notes (checker confirms they are banner-archived).

---

## Part 6 — literature remainder and tier-3 completion

### §24 Fixes
- `literature-findings.md` §15 (Skorobogatov–Sofos): the obstacles paragraph said their result is "for linear polynomials in several variables". It is for polynomials in **one variable** of arbitrary degree (n-tuples in Thm 1.2), 100% by coefficient height. Rewritten; the transfer to our shape families (fixed polynomials, varying n) is noted as needing construction.
- Archived `three-part-family-split.md` was cited as the current treatment at `arithmetic-of-density.md` (two sites), `orbital-evasiveness-notes.md` (two sites) and `enumeration-proof.md` (census S4 row). Each now marks it archived. `pending-checks.md` already did. `t5-resolution.md` and `a18-resolution.md` have no live citations.

### §25 Checked clean
- Sources: Skorobogatov–Sofos, Invent. Math. 231 (2023) 673–739; Black, ITCS 2015 pp. 383–391 and ACM ToCT 11(3) 2019; Sárközy–Stewart II, J. Reine Angew. Math. 365 (1986) 171–191. Mérai and Lichtman are not cited in `literature-findings.md` (the earlier skip list named them in error); Runbo Li is cited in `aod` only.
- `restriction-game.md`: 8n²/25 at p = 2n/5; (1 − 1/k)n²/2 at k = 3, 4, 5; Lemma 2 maxima; the order-320 group (orbits 5 and 40, Oliver series C₂⁴ ◁ ·C₅ ◁ ·C₄); C(n,2) − n/2 figures and the 1 − 1/(n−1) fraction; the admissible-m list (Fermat primes and (p−1)/2 odd prime power, 47 included; 13, 29, 31 excluded).
- `fusion-count-ceilings.md` §§1–3: cap formula and its x*; all nineteen closed forms in §§1–2.1 recomputed; thresholds 2 + √3 and F ≤ 4 / F ≤ 7; the identity cap₄ = cap_C; mod-8 table and §3.5's 6/4/2 residues; §4's ratios 1.295, 1.072, 1.421 and the 676 > 675 margin.
- `burnside-ring-view.md`: §7.5 Lemma and Theorem (union sizes, K₁ cyclic quotient, p/(2p − 1)); §7.6 face bound (p − 3)/4 and p(p − 3); L(k) prime-power case; coverage list of p ≡ 3 (mod 4) below 127; k = 63 residues 57 ≡ 1 (7), 7 ≡ 1 (3); §7.7 edge partition sums to C(3p,2), the 3-point χ values, 45 and 84, J = 10 at p = 61, 667 primes below 5,000.
- `small-degree-verification.md`: probe counts (409, 54 = 49 + 5, 70%); 17.9% of 3,782·3,781; the --maxt table rows and 54%/29%/195; 13.7×; both censuses by tag, P-split and stage (967 and 7,115); 44% (75/170); 93% Σ2^t; seed table shares and memo rates.
- `verification-lessons.md`: 175813/3804661 = 0.0462099; the admissibility ⟹ solvability remark.
- `groupprops-lean-thread.md`: no checkable claims beyond the Mathlib gap list (not verified against current Mathlib).
- `check_doc_figures.py`: 0 findings.

### §26 Still skipped
- `burnside-ring-view.md` §§4–6 computational results (forcing cores, CAP runs) — artefact-dependent, not rerun.
- `small-degree-verification.md` §§15–16 operating notes: commands and coverage taken as recorded.
- Mathlib gap list in `groupprops-lean-thread.md`.
- 425-vs-427 dagger (unchanged from §23).

---

## Part 7 — remaining skipped checks

### §27 Changes
- `groupprops-lean-thread.md`: archive banner (live outside this project, archived for it), per Vipul.
- `small-degree-verification.md` §15: "Files (all in outputs)" → `scripts/`, where all seven files actually are.
- `pending-checks.md` A51: GAP-blocked reruns and the 425-vs-427 dagger, with status and fixes.

### §28 Reproduced
- `forcing10.py` B = 20/21 infeasible, 22 feasible (CAP 500), counts identical; `--core` gives the same seven groups; `forcing10_core_check.py` infeasible.
- `nlevel_star.py`: n = 14 at 48/49, n = 22 at 120/121, n = 15 at 44/45, n = 30 two-block at 77/78.
- `two_p_nlevel_coverage.py`, `three_p_coverage.py`: identical to committed outputs.
- §§15–16 operating notes: all named files exist; `twosub.py` flags and `betti_f2` present; `stage4_fast.py` has `--first`, `--seed` and the ceil/done logging; `twosub.py` smoke-ran on A₅ at 10 points.

### §29 Not done (recorded in A51)
- n = 6 Burnside/khier/N-level runs, n = 12/14 forcing, the two GAP group checks: no GAP here.
- 425-vs-427 dagger.
- Long `twosub.py`/`orbitsearch.py` coverage runs: not rerun (hours each).

---

## Part 8 — the 425-vs-427 dagger

### §30 Resolution
Exact recount with a standalone copy of `consume_gap.py`'s `_orbital_canon` (pynauty). The earlier stall was the networkx fallback, pynauty being absent.
- n = 12 hand-built, current file: 305 partitions, 436 (partition, tag) conditions (320 Oliver + 116 p-group). Reading the 12 `2+3` rows as `2` gives 425 = 309 + 116 and reproduces every `--maxt` cut of the old tables exactly (36/73/125/169/230/339/425).
- `verify_emission.py`'s signature on the same file: 296 / 427. So 425 and 427 differed in both key and file vintage.
- Updated: `small-degree-computation.md` §3.2 (436, 93.9%, 235), §6.1 (436 = 320 + 116, 305 partitions), §8.4 table and drops (8 and 201; percentages unchanged), §8.5 footnote; `small-degree-verification.md` §1 table with old figures in brackets.

### §31 Recounts recorded, not acted on
Exact whole-file (partitions / conditions): n = 10 hand-built 135 / 192 (189 old-tag), n = 10 TOM 190 / 295, n = 12 TOM 454 / 728; signature 131/188, 186/291, 441/711. n = 10 hand-built by `--maxt` (current tags, old in brackets): 4: 31, 5: 56, 6: 77, 7: 106 (105), 8: 125 (123), 10: 170 (167), 12: 192 (189). §8.5's n = 10 row and verification §7's table mix cuts and vintages; logged as open in A51.

---

## Part 9 — A26 and T4 source checks

### §32 Changes
- `aod` §3.6 table: new row for Shparlinski Cor. 4 (unconditional c·n^{3/2}, all but O((log x)⁴) n ≤ x), which the "3/2 rungs carry O((log x)⁴)" sentence was describing; Chowla row cites Chowla, J. Indian Math. Soc. 1 (1934) 1–3, via BBKN Conj. 1.1; BV row cites Shparlinski's Lemma 6 / Iwaniec–Kowalski Thm 17.1. Quantifier blockquote reworded. "Source checks owed" replaced by the results.
- `pending-checks.md` A26: mismatch resolved; wording item found already done. T4: four primary-source checks closed.

### §33 Checked against primary sources
- Shparlinski arXiv:1304.0188: Thm 1 (n^{5/4+o(1)}, sufficiently large n), Thm 2 exceptional set O(x^{max(0,2γ−1)}(log x)⁴), Cor. 3 (n^{1.677}, x^{0.354}(log x)⁴), Cor. 4 (n^{3/2}, (log x)⁴); §5: E–H replaces 5/4 by 3/2; any α < 1 in Thm 2; Chowla harder than E–H.
- BBKN arXiv:1001.4829: Thm 1.4(a) n^{3/2−ε} under Chowla, (b) n^{5/4−ε} under ERH, (c) c·n log n, all "eventually evasive" with no exceptional set; Conj. 1.1 and ref. [4].

### §34 Not done
- T4's Runbo Li item (does arXiv:2508.18285's argument give a positive proportion at 0.679?) — needs reading the paper's proof.
- T4's open literature search (an endpoint-capable sumset result tolerating a 1/log²x set) and the Bunyakovsky-per-family check: not attempted this pass.

---

## Part 10 — dehistoricization of `pending-checks.md`

740 → ~700 lines. Removed: the landing checklist (all done; the solvable-table recipe moved into R1's `solvable_relaxation.py` bullet, the `wide_cert.py` non-obligation into R1b); the dated `wide_cert.py` paragraph (its two message notes moved into R1's `wide_cert.py` bullet); R0c's retired-tag rows and history; R12's first-run defect story and the long S9 account (condensed to one paragraph); T2's closed J0a reading; T3's model reading (two unread items kept); T4's answered list, dated source-check paragraphs and closed checks; T5's strip measurement; T5a's refuted 1 : 1 : 2 paragraph; T8's second-reading note; A26's two closed bullets; A38 items 1–3 condensed to what is open; A41 rewritten around current state, with the obsolete `n10_search/` instructions replaced by the working `scripts/` recipe; A43 and A49 condensed to owed/open lists; A51's rerun record and resolved dagger. Twelve ledger rows added for the closures. T4's Skorobogatov–Sofos obstacle sentence updated to the corrected reading (one variable, averaged over coefficients). The notation note moved to the companion paragraph; the owed table gains A51.

T5a: confirmed `ceiling_rederive.py --runners` covers class 11 only, so the class 1/5/9 confirmation is stated as needing a small extension.

---

## Part 11 — four small items before the Lean work

### §35 BBKN's "3/2 barrier"
Not in BBKN's text (ar5iv full text, all three segments: no barrier remark, no concluding discussion of limits). The short note attributed it to them; both versions now state it as ours ("and 3/2 is a natural barrier for their method"). The barrier analysis itself is `oen` §4.

### §36 T5a runner-ups, all odd classes
New `ceiling_rederive.py --runners-all`: sup per rung (F, η) keyed mod 12, best three per odd class. At n ≤ 20000 every row of T5a's table is confirmed **except class 1**, whose runner-up is F = 4, η = 1/2 at (3 − 2√2)/2 = 0.08579 (gap 0.0858), not F = 2, η = 1/3: at n ≡ 1 (mod 12) an F = 2 foreign prime has r ≡ 2 (mod 3), so the 3-cut rung is unavailable. Class 9 keeps F = 2, η = 1/3. Table split into rows 1 and 9.

### §37 s(15)
`biclique_table.py` gains the F = 1 entangled shape (n = c + r, c = p^a, r | c − 1, a a prime power, ord_r(p) | a; r-block 2-homogeneous iff ord_r(p) = r − 1 or (r − 1)/2 odd). Regenerated `biclique_table_1000.csv` and `_10000.csv`: the only change is n = 15, s = 5 → 7 (1x8 + 7, AΓL(1, 8)). `oen` §9.7 and `threshold-beyond-mu.md` updated.

### §38 Runbo Li's 0.679
arXiv:2508.18285 states "infinitely many", but its inequality (5), Σ_{x^{0.679} ≤ p ≤ x+a} π(x; p, −a) log p > εx, gives ≫ x/log x primes: a prime q ≤ x has at most one prime factor of q + a above x^{0.679} (two would exceed x + a), contributing at most log(x + a). `aod` §3.6's flag replaced by this argument. Read from the arXiv text; §6.11 (the final step) was cut off in the fetch, so the "> εx" is taken as the paper states (5), not re-derived.

---

## Part 12 — Lean, phase 3 begun

Pulled to `65b1b4b`, clean. Read `lean/README.md`, `file-notes.md`, `formalisation-rationale.md`. `lake build` green (all 50 roots). Of the README's open items, HypStep2/HypStep5 rest on the CFSG classification of 2-homogeneous almost-simple groups and a GAP scan, so they stay hypotheses; Vipul chose phase 3.

### §39 `Phase3.lean` — the lower half
A table row's witness is a `PartEMu.RealCfg`, so `real_le_mu` (unconditional) bounds μ\* below by its score. `mu_ge_two_part`, `mu_ge_one_class`; rows `mu_ge_2759` (175813), `mu_ge_2183` (114413), `mu_ge_10`, `mu_ge_12`, `mu_ge_15`. Builds in 26 s; axioms are Lean's three (`decide`, no `native_decide`). Root added to `lakefile.toml`; rows in `file-notes.md` and the README area table; README's phase-3 open item rewritten as the upper half with its plan.

### §40 The upper half: `Phase3Check.lean`, `Phase3Upper.lean`
`isBsafe_of_check`: at n ≥ 614, n not a prime power, a witness plus three kernel-decided checks give `IsBsafe n B`. Route: above the line no D2 part (`d2_small`); `prop1` leaves ≤ 1 class and ≤ 2 foreign parts; `part_share` puts every part at ≥ (n + 3)/5; each shape is bounded by one SAFE term. A foreign part's twist t = q^f scores ≤ r at f = 0 and ≤ `frBound r q` (q-part of r − 1) at f ≥ 1; two foreign parts share q, so q ∣ gcd(r − 1, r' − 1). The checks over-admit (class sizes need not be prime powers in `check1`; any prime q ∣ r − 1), so passing them is the stronger fact.

Design found by prototyping in Python first: with exact twists the two-foreign shape is killed by the twist bound alone, independent of the class; the one-foreign shape needs the prime-power test on c; r = r' had to be excluded via the foreign primes' distinctness (with r ≤ r' the check fails at both rows).

**Results:** `mu_eq_2759`: μ\*(2759) = 175813 and `mu_eq_2183`: μ\*(2183) = 114413, given `HypHuppert`; axioms Lean's three. Kernel time ≈ 40 s per row; `Phase3Upper` builds in 35 s. Full `lake build` green; `leancheck.sh` clean on all three files. README area row and open item, `file-notes.md` rows, and the phase-3 paragraph of `formalisation-rationale.md` updated.

---

## Part 13 — the closed 1/25 boundary

Pulled to `41a62fe`, clean. Vipul chose option (c): prove the covering statement at δ ≥ 1/25, falling back to restating the conjecture if blocked. No blocker.

### §41 Where strictness was used, and why each survives at the line
- **Fusion cap, F = 16** (`Prop1.fusion_cap`): `cap16` was ≤; both branches are in fact strict for c ≥ 1 (25·C(s,2) < C(5s,2) for s ≥ 1; (F + 4)²c − (F + 4) − 25Fc + 25F = (F − 1)(F − 16)c + 24F − 4 > 0). New `pairs_five_lt`, `pairs_F4_lt`, `cap16_lt`; `fusion_cap` now takes 25·SAFE ≥ C(n,2) and 1 ≤ c.
- **Share** (`Prop1.part_share_le`): `n_add3_le` already took ≤; only the size-0 case needed n ≥ 2.
- **Three foreign primes** (`ThreeForeign`): the pattern bounds had +6 from n ≥ A·T + 3; at the closed line they hold with +5, and `kill_sound`/`A_le` need no change of argument. `PartH`, `E_arith`, `P_arith`, `part_of`, `no_three_foreign` generalised.
- **D2 parts** (`E6.d2_small`): the bounds have slack (X ≤ 51 still gives F, r ≤ 25; 25·25·300 = 187500 < C(614,2)).
- **`Prop1Final.prop1`, `fr_le_two`, `Cover.shape_of_small`, `cover_floor`, `cover_hyp`, `cover_hyp_closed`, `CoverDensity.cover_foreign`, `Part0Mu.cover_mu`, `cover_foreign_mu`**: hypotheses relaxed from < to ≤; strict callers pass `.le`.

### §42 Result
`Cover.cover_25_closed`: a SAFE floor δ ≥ 1/25 holding L-eventually forces Proposition 1's systems (`ShapeD δ 15`), via `cover_hyp_closed` at s = 4. `Part0Mu.cover_mu` now takes δ ≥ 1/25 with the floor on μ\* itself, so the floor conjecture's closed form δ(n) ≥ 1/25 feeds the covering statement directly. Full `lake build` green; axioms Lean's three. Docs: `Cover.lean` and `ThreeForeign.lean` headers, README (area row; the "δ₀ = 1/25 itself" open item removed), `file-notes.md` rows and the Cover paragraph, `aod`'s Lean pointer.

### §43 `leancheck.sh` false pass
My §42 run of `leancheck.sh` was from a shell without `~/.elan/bin` on PATH. The script then printed "ok, 0 errors" for every file, with only a trailing "compiler exited 127" note, and a total of 0. That was my error of invocation, but the script also made it read as a pass. Fixed: it now finds `lake` on PATH or in `~/.elan/bin`, exits 2 with a message if neither, and marks a file FAIL when the compiler exits nonzero with no parsed error. README's Building paragraph says so. Tested both ways (clean env with elan present: runs; HOME without elan: exits 2). Rerun on the ten files changed in patches m–n: 0 errors, 0 other warnings, 0 sorry.

---

## Part 14 — formalisation review, and two new files

### §44 Review of the notes against the Lean README
Core three, then satellites: each labelled result checked against the README area table and the notes' "Lean:" pointers. Already formalised: ep's B, B′, C-adjacent D-lemmas, E.1–E.6, F.1–F.3, Part E, Theorem 3.1's chain core; oen 5.2′ and Theorem 2.3's upper half; aod §3.3 constants, (BCG), §4.3, §6; ladder-completeness 1–2; chiral 1; directed D1; monotone-transitive 2's Sylow step; the k-uniform laws. Not formalised and worth it, now in the README's open list: ladder-completeness Proposition 3; solvable-relaxation Propositions 1–2; oen Theorem 9.1; oen §7's bipartite congruences; smaller items. Not recommended: oen Theorems A/B, §7.12, Corollary 3.2; burnside-ring-view; conjecture-p-proof Theorem P (O'Nan–Scott); shparlinski-constants; threshold-beyond-mu (staging, A50). Skipped: aod §§3.3.1 and 3.3.4 proofs read by heading only; archived notes.

### §45 `ExactFamilies.lean` — oen Theorems 2.1–2.2
`safe_le_block`: SAFE ≤ max(p₁·C(m,2), C(⌊n/2⌋,2)) at every non-prime-power n = p₁·m — two or more parts give a part of size ≤ n/2; one part is a class (or D2 part) of F ≥ p₁ blocks of size ≤ m. `isBsafe_exact` at p₁ ∈ {2,3}; `thm21` μ\*(2m) = m(m − 1) (m an odd prime power), `thm22` μ\*(3m) = 3·C(m,2) (m a power of a prime ≥ 5), given `HypHuppert`, through `e6_mu`. The notes' valency-count route is not the one formalised (oen §2.2 now says so).

### §46 `MonotoneTransitive.lean` — Rivest–Vuillemin
`Evasive.lean`'s KSS hypothesis is for graph properties (coordinates = pairs of V), which does not fit Propositions 1–2's general coordinates; so a coordinate form `HypKSSOliverX` with `DownSetX`. `prop1`: a transitive Oliver subgroup leaves one orbit, the fixed complex is empty, χ = 0. `prop2`: Sylow transitivity plus `chain_of_pgroup`. Both files: `leancheck.sh` 0 errors, 0 warnings, 0 sorry; axioms Lean's three. README area rows and open list, `file-notes.md` rows, pointers in oen §2.2 and the monotone-transitive note.

## Part 15

### §47 `SolvableRelaxation.lean` — solvable-relaxation Propositions 1–2, arithmetic
`orbit_value` (F blocks of size c give F·C(c,2) = s(c − 1)/2), `cross_not_binding` (F·C(c,2) < m·c² for 2m ≥ F, c ≥ 1), `multi_part_lt_half` (2·C(a,2) < C(n,2) for 2a ≤ n), `fused_lt_half` (2·(n/Q)·C(Q,2) < C(n,2) for a proper divisor Q). Mathlib-free, on `ArkCore.two_pairs`. The group-level step of Proposition 1 (solvable 2-homogeneous ⇒ prime-power degree) stays on the README open list. oen Theorem 9.1, oen §7 congruences and the smaller items were not started in §47.

### §48 `LadderCompleteness.lean` — ladder-completeness Proposition 3, assembly
`IsS6`/`IsS11` as `Perm` shapes with r₁ < r₂ (matching the ceiling theorems' hypotheses); `offmenu_lt` gives 9·SAFE < C(n,2) for both (S11 via 16·SAFE < C(n,2)). `prop3`: a menu witness M (GAdm, Fo-free, not S6/S11, C(n,2) ≤ 9·SAFE(M)) dominates; else `prop1`'s C' is itself off S6/S11. Uniform 1/9 threshold, not the note's odd-n 1/16 refinement. The (BCG-AL) witness stays on the open list.

### §49 `PatternCap.lean` — oen Theorem 9.1, circulant core
`Adj d x y := y − x = d ∨ y − x = −d` on `ZMod q`. `triangle_forces` (four sign cases, `linear_combination`), `no_triangle` (q prime ≠ 3, d ≠ 0), `nbr_two` and `no_four_clique` (any q), `triangle_three` (by `decide`). The group step (block system of block size q, block stabiliser C_q) stays on the open list, rewritten to say so. oen §7 bipartite congruences and the smaller items (three-uniform fusion lemma, johnson-presentations Prop 1, restriction-game Thm 1 / Lemma 2) not started.

## Part 16

### §50 `FusionLemma.lean` — three-uniform-note fusion lemma
General form: N ⊴ G (G finite) acting on X gives |G·x| = |N·x|·[G : N ⊔ G_x]. `relIndex_sup_eq` ([N ⊔ H : H] = [N : N ⊓ H]) by four `relIndex_mul_card` identities and `relIndex_sup_left`, then `relIndex_mul_index` on G_x ≤ N ⊔ G_x. The note's m/t is [G : N ⊔ G_x] read through G/N = C_m; that identification is not separately stated.

### §51 `JohnsonPresentation.lean` — johnson-presentations Proposition 1
Transitivity transfers along a G-equivariant bijection (`transOn_iff`); `prop1` with Oliver an arbitrary predicate on subgroups. Thin, as the note's proof is. restriction-game Theorem 1 / Lemma 2 and oen §7 bipartite congruences not started; both remain open.

## Part 17

### §52 `PatternCapGroup.lean` — oen Theorem 9.1, group step
`exists_block`: T_v is a q-group of order qⁿ with n < N (T_v ≠ T), so `Sylow.exists_subgroup_card_pow_succ` gives H ≥ T_v of order qⁿ⁺¹ and `relIndex_mul_card` gives [H : T_v] = q. `block_card`: |H·v| = q. `block_regular`: Q ≤ Perm B, |B| = q, Q a transitive q-group ⇒ |Q| = q (|Q| divides q!, which q² does not; transitivity rules out |Q| = 1). Remaining: identifying the block with ZMod q. oen §7 congruences, the (BCG-AL) witness, Kantor + Huppert and restriction-game not started this part.

## Part 18

### §53 `LadderWitness.lean` — Proposition 3 under (BCG-AL)
`sigma0_menu` re-runs `sigma0_half` keeping the witness's shape (`cfg`, two parts: pc and fr), so `cfg_menu` gives Fo-free and not S6/S11 (S6 by membership of the pc part, S11 by length). `witness_nine`: κ/n → 0 (`tendsto_const_div_atTop_nhds_zero_nat`) and (1 − ε)·δ₀(a) > 1/9 give C(n,2) ≤ 9·SAFE eventually at class a. `prop3_al` feeds that to `LadderCompleteness.prop3`. Classes at or below 1/9 after the (1 − ε) factor stay open (odd-n refinement). Not started: oen §7 congruences (needs Stirling/double-factorial machinery), Kantor + Huppert (no group-level δ_solv to attach it to), restriction-game (needs a game model).

### §54 `LadderWitness.lean` — the odd-n refinement
In the E6 model an S6 can occur at odd n, but only with foreign part 2 (fr 2 1 is admissible): two odd primes sum to an even number. Then SAFE ≤ orb(2, ·) ≤ C(2,2) = 1 (`s6_odd`). So `prop3_odd` needs a witness with C(n,2) ≤ 16·SAFE and SAFE ≥ 2; `witness_sixteen` supplies both (n ≥ 8 gives C(n,2) ≥ 28); `prop3_al_odd` assembles. The class-by-class check that ε ≤ 0.129 clears 1/9 (even) and 1/16 (odd) is not done and replaces the earlier open item.

### §55 `LadderWitness.lean` — the class check
`class_check`: with √2 < 1.41422, √3 < 1.732051, √6 < 2.449490 and 1 − ε ≥ 0.871, `nlinarith` clears 1/9 at the six even classes and 1/16 at the six odd ones. The tightest is class 11: 0.871·(7 − 4√3) ≈ 0.06253 against 0.0625. `prop3_al_all` combines the twelve classes through `Filter.eventually_all`. This is Proposition 3 in full, read as "the optimum is off S6/S11"; the step from there to "ladder scores it" is E.5 and outside this file. The open-list item is removed.

## Part 19

### §56 `TwoPLk.lean` — L(k) at prime-power k
On `CycGood.InvCx`. Faces of each parity form a shift-invariant set; the unit shift iterated ℓ^a times is the identity and fixes no face (a nonempty shift-fixed set is everything, `eq_univ_of_sh`, and the full set is excluded), so `Equiv.Perm.card_fixedPoints_modEq` gives ℓ | count (`card_par_dvd`). χ = (#odd) − (#even), so ℓ | χ and χ ≠ 1. The file takes about five minutes to elaborate; I did not profile which step.

### §57 `TwoPOCR.lean` — the §7.5 Theorem's argument
`chiFix_of_no_pairs`: if no union of two distinct orbitals is in P, χ(Δ_P^Γ) counts the orbitals in P. Steps 1–3 follow the note; `ocr_two_p` combines them with N = p² left general. The orbital facts of K₁, K₂, K₃ enter as hypotheses (exact orbital sets for K₁ and K₂, a copy of M in each K₃-orbital). Discharging them for the explicit groups at p ≡ 3 (mod 4), Sub(K_{p,p}), the ladder below three, the N-level Proposition, Smith-reduction L(k) and Proposition B are on the open list.

### §58 `TwoPGroups`, `TwoPK2`, `TwoPK1` — the §7.5 Lemma's orbitals, and the Theorem for the explicit groups
Vertices `ZMod 2 × ZMod p`. K₃ = ⟨tr 1, sw 0⟩: each orbital of a pair contains a cross pair (0,x)(1,x+δ) (a block swap moves a within-class pair across), and translations then give the sheared matching (`k3_copy`). K₂ and K₁ follow one pattern: `pres_closure` shows the closure preserves "same class" (and, for K₁, "same position"), and `orbit2_eq` identifies each orbit with a predicate set once transitivity is shown by explicit elements. K₂ and K₁ take a multiplier u with `GoodMult u` (generates the units; an odd power is −1). In the note, K₁ uses λ², λ a primitive root; with u a primitive root this is the same group. `goodMult_exists` supplies u at p ≡ 3 (mod 4). The ± argument: either (u²)^i or −(u²)^i equals any given unit (`even_pow`), and an unordered pair absorbs the sign. Sizes: |M| ≤ p, |O| ≤ p² − p, and the nondiagonal pairs number p(2p − 1), so |A ∪ M| ≥ p² and |A ∪ O| ≥ p²; |O ∪ M| ⊇ the cross pairs, p² of them. `ocr_two_p_explicit` feeds all of it to `TwoPOCR.ocr_two_p`. Not done: that the K_i are p-by-cyclic, so the statement is "no P with e_max < p² has χ = 1 at these three groups" rather than literally about M*_OCR.

### §59 N\* versus the normaliser at the N level
Vipul's observation: a permutation carrying orbitals to orbitals need not normalise Γ (AGL(1, q), q a prime power: one orbital, N\* = S_q, normaliser AΓL(1, q)). `threshold-beyond-mu.md` §1.4 already defines m\*_N with N\*; the AGL example is added there. `burnside-ring-view.md` §7.2 defined the coupled system with N(H) while claiming its one-group value is m\*_N; now N\*(H), with N(H) named as a sound relaxation for lower bounds; §7.4 item 1 and §7.6 updated. §7.6's "only if" (a counterexample to L(k) gives a feasible system) is flagged as proved for the normaliser-relaxed system only, pending whether N\*(K₃) acts on the C_δ's beyond the multipliers. Not checked: whether `nlevel_*.py` impose N(H) or N\*(H) (lower bounds unaffected either way).

### §60 `EssLimits.lean` — oen §12, the lower rows in limit language
A `densityOne` filter (complement has natural density zero), with `densityOne_le_atTop` and `densityOne_le_almostAll` (from A = 1 of `ExcBound`: exc ≤ C·x/log x + C, so exc/(x+1) ≤ C/log x + C/(x+1) → 0). Predicates `EssLiminfGe S f c` / `LiminfGe S f c` (for every c' < c, f ≥ c' eventually in the filter on S). `lower_step` picks ε = (C_i − c')/(2C_i), so (1 − ε)C_i = (C_i + c')/2, and absorbs κ/n; `ess_liminf_ge`/`liminf_ge` per class; `capCol_min` (surd bounds) and `Filter.eventually_all` over the twelve classes give the across-class forms. Hypotheses: `Hyp (W0 ε) L` for every ε ∈ (0, 1), which is how §12's "(BCG-AA)" reads when ε is free. Upper rows not formalised (owed items 1–2).

## Part 20

### §61 μ\*_N (normaliser) and μ\*_{N\*} (orbital-preserving): the rename
Decision (Vipul): the N\*-level quantities become μ\*_{N\*}, m\*_{N\*}, μ\*_{N\*}^fpf; μ\*_N, m\*_N, μ\*_N^fpf now name invariance under the normaliser N(Γ) only. Types, m\*_typ and ν\* stay N\*-quantities under their names, as proof devices. Relations: μ\*_N ≤ μ\*_{N\*}, the fpf parts below each, μ\*_N and μ\*_{N\*}^fpf not comparable (the diamond of §1.8).
- `threshold-beyond-mu.md`: mechanical rename (100 lines), then by hand: §0's chain, the §1.4 levels table (row 1₀) and a "two versions of level 1" paragraph with the AGL(1, q) example, §1.5's μ\*_cyc definition (a foreign block counts only if some element of N(Γ) cycles its orbitals) with a status paragraph, §1.8's diagram, §2's table and collapsed picture, §3's remark, §6.1's corollary (holds for μ\*_N too). The "N level" wording is now "N\* level" there.
- `burnside-ring-view.md` §7: the coupled system is stated at the normaliser level, which is what `nlevel_star.py`/`nlevel_coupled6*.py` impose (`nlevel_star.py`: "invariance under the elements of N(H) that normalise K"); so "with one group it is μ\*_N" is now literally right, §7.6's "iff L(k)" holds at that level, and its N\*-level "only if" stays pending the N\*(K₃) question. Reverses §59's choice of N\* there.
- `pending-checks.md`: two renames.
- Scripts: docstrings, printed labels and two outputs (`fpf_upper.txt`, `dir_chiral_witness.txt`, label-only; `fpf_upper.py` rerun reproduces the first 13 rows identically) renamed to N\* for the N\*-computing scripts; `nlevel_*` untouched (already normaliser). `cyc_witness_check.g` and `entangled_check.g` now print whether the foreign multiplier normalises G — not run here (no GAP).
- Found while doing it: in the entangled shape the bare multiplier on R plausibly does not normalise Γ (conjugating g = (x·w, y + 1) gives (x·w, y + k), and G's F-only multipliers are w^{r·m}); whether another element of N(Γ) cycles R's orbitals is open. Hence the definition asks for *some* element of N(Γ), and entangled-best rows are flagged.
- Lean: `Upper.mN` → `mNstar`, `NCx` → `NstarCx`, `mN_*` → `mNstar_*`, `evasive_below_mN` → `evasive_below_mNstar`; new `NormCx`, `mN`, `img_orbit2`, `normalizer_sub_Nstar`, `NstarCx.toNorm`, `mN_le_mNstar` (needs the N\*-level problem solvable), `evasive_below_mN`. Full `lake build` green.
- `check_doc_figures.py mu_table_exact.csv *.md`: identical output before and after.

### §62 Where N and N\* act differently, and μ\*_N placed through `threshold-beyond-mu.md`
`n_vs_nstar_search.py` (`outputs/n_vs_nstar_search.txt`): S₃ × C₃ on 3 + 3 (orbitals 3, 3, 9) and on ℤ/3 × ℤ/3 (transitive; 9, 9, 18) — N\* induces a transposition of the two equal orbitals, N the identity, verified over all of S_n; m\*_N = 3 < 6 = m\*_{N\*} and m\*_N = 9 < 18 = m\*_{N\*} = m\*_χ. Sampled search (all of S₄'s subgroups, 153 of S₅'s, 1,194 of S₆'s) finds no other separating class at n ≤ 6. Added to §1.4 with the mechanism (isomorphic orbitals from non-conjugate constituents or block systems).
Read-through for μ\*_N's position: squeezes added at §1.4's n = 6/10/12 statements, §6.1's "μ\*_{N\*} = μ\* at 6, 10, 12, 14, 18", and §6.4's "no n ≤ 46 separates" (there without §1.5's proviso, since μ\*_cyc = μ\* below 56); §8.3's directed witness merges through the normaliser (m\*_N = m\*_{N\*} = 39); per-group diagram and level heading updated; cost table notes μ\*_N's computation; open questions: a new "does μ\*_N ever fall below μ\*_{N\*}?" entry, a sentence on the μ\*_{N\*} asymptotics entry, and a note on the C_k-action entry. Not re-read for this: §§4–5 (μ\*_cyc arithmetic and bicliques, which don't mention level 1 beyond what is above) and §9.

### §63 `TwoPChains.lean` — the K_i are p-by-cyclic; M\*_OCR(2p) ≥ p² in Lean
`chain_of_hom`: a hom to a cyclic group with p-group kernel gives `Chain.OliverChain` with N₁ = ⊤, N₂ the kernel, trivial top, for every q (the layer via `quotientKerEquivRange` and `quotientMulEquivOfEq`). K₃: every element shifts the second coordinate by a constant (`k3_shift`, closure induction); the shift is a hom to Multiplicative (ZMod p); a kernel element fixes second coordinates, hence is an involution (`involution_of_shift0`), so the kernel is a 2-group. K₁: every element is (e, x) ↦ (e + s, w·x + t) with w a nonzero square (`k1_aff`); g ↦ ±w (sign by s) is a hom to (ZMod p)ˣ; in the kernel, s = 1 would make −1 a square, so s = 0, w = 1 and g is a translation of order p. K₂: (e, x) ↦ (e + s, w·x + t(e)) with "w square ⇔ s = 0" (`k2_aff`, through the quadratic character, `sq_mul_iff`; the generator u is a non-square because an odd power of it is −1); g ↦ w; kernel: w = 1 ⇒ s = 0 ⇒ class translations, order p. The Oliver chains exist for every top prime q, so χ ≡ 1 mod every prime, hence χ = 1 (`eq_one_of_modEq_all`), and `ocr_two_p_evasive` follows from `TwoPK1.ocr_two_p_explicit`. The §7.5 Theorem is now formalised in full, given `HypKSSOliver`. ess-lim upper rows still wait on the mathematics (oen §12 owed items 1–2); remaining 2p items: Sub(K_{p,p}), the ladder below three, the N-level Proposition, Smith-reduction L(k), Proposition B.

### §64 Level 1⁺ (isomorphism of single orbitals): exploration and partial transfer of U_typ
Vipul's proposal: an intermediate level using only that isomorphic single orbitals enter Δ_P^Γ together. New §6.3a in `threshold-beyond-mu.md` (marked exploratory; §§1.4, 1.8 not yet updated): definition and soundness; the 2 + 2 + 2 and 3 + 3 + 3 examples (Vipul's), and 4 + 4 + 4; the cone bound m\*_iso ≤ total(T) + one orbital; **Lemma L** (a transitive group of non-prime-power degree has no ≥ 2 pairwise-isomorphic orbitals), proved via the component block systems forming a resolvable 2-(n, b, 1) design, two-point stabilisers trivial (so a regular normal subgroup, the Frobenius kernel or the group), and Isaacs's equal-partition theorem; Step 3 of U_typ transferred (size classes, Lemma L, the closure bookkeeping); Step 4 transferred except when an intra-block orbital is isomorphic to a cross-block one at non-prime-power block size, left open with a reduction and n = 20 numerics. Scripts `iso1plus_*.py` (sampled runs; outputs not committed, figures quoted in §6.3a). Stopped there: the Step 4 case did not close in this sitting.

### §65 Level 1⁺ and Lemma L in Lean (formalisation and referee pass)
`IsoLevel.lean`: `IsoCx` extends `Upper.NstarCx` with closure of the vertex set under isomorphism of single orbitals; `mIso`, soundness (`evasive_below_mIso`), `mNstar_le_mIso`, and the cone bound `mIso_le_cone` (the complex is the simplex on T plus the simplices on T ∪ {O}; `chi_coneB` shows the second part has χ = 0 by `sum_powerset_neg_one_pow_card_of_nonempty`). `IsoDesign.lean`: the design half of Lemma L — `rigid` (two fixed points force the identity: the off-line case through two lines of different classes, the on-line case through an off-line point), the equal partition from a regular subgroup (`blockSub`: {r : r x₀ ∈ the class-i block through x₀} is a subgroup because blocks are preserved; its order is the block size by regularity; classes meet trivially and cover), and `lemmaL_design`, with Frobenius's theorem (`HypRegular`) and Isaacs's (`HypIsaacs`) as named hypotheses — Mathlib has neither. Referee outcome: the design half checks as written; the formal statement needs blocks proper (automatic with two classes) and a common block size b ≥ 2, both available on paper. Not formalised: Lemma L's first step (orbitals → design) and the Step 3 transfer.

### §66 Lemma L's first step in Lean; two corrections to the paper proof
`IsoOrbitals.lean`: components of an edge set as `Relation.EqvGen` classes (`comp`), transported by permutations (`comp_img`), blocks for orbitals (`comp_isBlock`); for a transitive group with all orbitals pairwise isomorphic and a least nontrivial block B₀ (`Setting`), every orbital's components have exactly |B₀| points (`card_comp_eq`) and two components through a point are equal or meet only there (`comp_ortho`); so the component partitions form an `IsoDesign.Design` (`design`), and `lemmaL` follows from `lemmaL_design`. `IsoDesign.Design.ortho` was weakened to "distinct blocks through x meet in {x}", so classes may repeat (several orbitals can share a component partition); `lemmaL_design` now asks for two different blocks at each point. Referee outcome, two corrections to §6.3a: (i) "no solvability needed" was wrong — the argument needs a nontrivial block, so it covers imprimitive groups, and solvable ones because primitive solvable groups are affine; the primitive non-solvable case is open (U_typ does not need it). (ii) Connectivity of orbital graphs is not needed: the orbital of a pair inside a least block has components inside its translates, so component size ≤ b₀, and ≥ b₀ by minimality. §6.3a's statement and proof rewritten accordingly.

## Part 21

### §67 `IsoStep3.lean` — Step 3 pieces at level 1⁺
`mIso_le_total`, `mIso_half` (the complement of a closed part is closed, by symmetry of isomorphism), `PinSz` (pairs inside the orbits of one size) with N\*-invariance, its closure under isomorphism for the least size (`isoClosed_PinSz`: an orbital isomorphic to one inside an a-orbit lies inside σ(O), contains the whole Γ-orbit of an endpoint, and that orbit has size ≥ a, so it is σ(O)), `mIso_le_least`, and the bookkeeping inequality `least_bookkeeping`. These check the paper's Step 3 ingredients; the final assembly (the Σ√F count over size classes and the Lemma L step on an orbit's constituent) is not yet done — the constituent needs Γ restricted to an orbit as a permutation group there, which `Upper` does not set up.

### §68 ess lim (still blocked) and the 2p ladder: `TwoPLadder.lean`
ess lim: the upper rows still need oen §12's owed items 1–2 as mathematics (a uniform B(n) ≤ (C_i + o(1))·C(n,2) off density-zero families); the Lean upper side (`Cover`, `CoverDensity`, `Part0Mu`) gives floors and 1/25-type covers, not class ceilings, so there is nothing to bridge yet. M\*_OCR at 2p: `TwoPLadder.pair12` formalises the first rung of "the ladder below three" — Sub(2K_p) has e_max ≤ p(p − 1) and passes K₁ and K₂. O ∉ Sub(2K_p) by a connectivity argument through (0, 0) (needs p ≥ 3), M ∉ by parity (σ·cs·σ⁻¹ is a fixed-point-free involution of a class of p points, p odd, via `Equiv.Perm.card_fixedPoints_modEq`). The pairs with K₃ need K₃'s full orbital list (only "each orbital contains a copy of M" is formalised); open.

### §69 `TwoPLadder3.lean` — the ladder below three, complete
K₃'s orbitals without listing them: M is one (`k3_orbit_M`, by `orbit2_eq` with "same position" preserved by the shift); any other is the orbit of a pair at difference δ ≠ 0 and contains every {(a, z), (b, z + δ)} (`k3_all`: block swaps fix the two classes, a translation moves the position), so it forces one class under an embedding into 2K_p (`k3_other_notA`, δ generates ℤ/p) and has ≥ 2p edges (`k3_other_notM`). `pair13` (Sub(pK₂)) and `pair23` (Sub(2K_p) ∪ Sub(pK₂)) join `pair12`: each pair of K₁, K₂, K₃ is passed at budget p(p − 1), as §7.5 says.


### §70 ess lim upper row: the mathematics (`arithmetic-of-density.md` §4.6)
Split agreed: the heavy lifting goes in aod, and oen §12 keeps the statement and its interpretation. New aod §4.6, Theorem 4.6: off an explicit E with #E ∩ [1, N] = O(N/log N), δ(n) ≤ C_i·n/(n − 1). The proof has five steps:
- Prop1/Prop2 reduce the problem to one class plus one foreign part.
- The pointwise bound value ≤ cap_F(η(r))·n²/2 holds at every configuration.
- F ≥ 8 is excluded by cap_8(1) < 7 − 4√3.
- η(r) ≤ max(η̄(r), 1/11), except when u ≤ 9, or u is a 3-power with v ≤ 4.
- A congruence table over n, c mod 48 (`scripts/ceiling_upper_check.py`). Its maximum equals C_i exactly at all twelve classes.

The escapes are counted by one Brun–Titchmarsh lemma. oen §12's owed items 1–2 are marked discharged. One input is flagged: whether the foreign term is at most η·r²/2 exactly in SAFE. Not formalised.

### §71 §4.6's flagged input closed
orb(r, t) = min(r·t/2 [t even] or r·t, C(r,2)), with t a q-power dividing r − 1. This gives orb ≤ η(r)·C(r,2) exactly: r·L at odd q, and r·2^{v−1} = C(r,2)/u at q = 2. aod §4.6's standing table and oen §12 item 2 are updated to match.

### §72 `EssUpper.lean` — aod §4.6 Steps 1–4
- `cap_pointwise`: the cap bounds min(s²/F, η(1 − s)²) at every s, by a case split at s(1 + k) = k with k = √(Fη).
- `capF_mono`: cap_F(η) = (u/(1 + u))²/F with u = √(Fη).
- `capF_ge8`: by s = 14/5.
- `eta_le`: Step 3 in abstract form.
- `table`: a `decide` over n, c < 48 and F ≤ 7 tags every case. Three tags are dominations: by (F0, η0), by (3, 1) at classes 2 and 8, and by 1/F at the 1/4 classes. The other seven tags are exceptions, each closed by a rational root bound.

The first version of `tag` omitted the second attainer (3, 1) at classes 2 and 8; `decide` caught it. Axioms are the standard three, and leancheck reports 0/0/0. Not formalised: the link from v₂(r − 1) to r mod 16, the Brun–Titchmarsh count, and the assembly with Prop1/Prop2.

### §73 `EssUpper`: from v₂ to one configuration
- `vlb_dvd`: 2^vlb(r) ∣ r − 1, by `decide` on r − 1 mod 16.
- `ηbar_le_dOf`: since η̄ decreases in v, the table's 1/dOf bounds the true v's efficiency.
- `config_bound`: for n = F·c + r with c, r coprime to 6, F ≤ 7, and r − 1 = 2^v·u with u outside the escape families, min(F·c², η·r²) ≤ C_{n mod 12}·n². It chains `eta_le`, `ηbar_le_dOf`, `table` at the residues mod 48, `capF_mono` and `cap_pointwise`.

A side note: `omega` produced an ill-typed proof term in a large context (one containing `Exists.choose`). Moving those goals into small helper lemmas fixed it.

Remaining: Step 5 (Brun–Titchmarsh) and the assembly with `Prop1Final.prop1` and `TwoForeign`.

### §74 μ\*_iso carried into threshold-beyond-mu §§1.4, 1.8, 9.1
- §9.1: a cost row. The search is the μ\*_{N\*} search with iso-closed vertex sets, and it is doubly exponential over all groups.
- §1.4: a level-1⁺ row, the chain m\*_{N\*} ≤ m\*_iso ≤ m\*_χ, the separating examples, and the cone bound replacing the type ceiling at 1⁺.
- §1.8: μ\*_iso placed between μ\*_χ and μ\*_{N\*} in both diagrams, with 2·m\*_typ ≥ m\*_iso in the per-group one.
- §6.3a's "not yet carried into §§1.4 or 1.8" line is replaced by pointers to those sections.

### §75 `EssUpperAssembly.lean`: the ess lim sup row in Lean
`mu_upper` proves 2μ\*(n) ≤ C_{n mod 12}·n² for n ≥ 30 off `Esc`, under `HypHuppert`. The route:
- take the SAFE optimum as an `sSup`, which gives `IsBsafe`;
- reach a D2-free optimum through `E6.d2_case`;
- apply `Prop1Final.prop1`;
- apply `cfg_bound`, a case split on `PartEMu.split_parts`.

The cases of `cfg_bound`:
- S1 and S2 escape, or have F ≥ 14, giving 1/14 < 0.0717.
- One class with one foreign prime goes through `core_bound`, which uses `orb_le_eta` and `Lof_facts`, then `capF_ge8` or `EssUpper.config_bound`.
- S6 uses `s6_ceiling`. At even n, 1/9 is below the even ceilings; at odd n one prime is 2, so SAFE ≤ 1.
- S11 uses `s11_ceiling`.

From there `delta_upper` gives δ ≤ C_i·n/(n − 1), `ess_limsup_le` holds under `HypEscThin`, and `ess_lim` pairs it with `EssLimits.ess_liminf_ge`.

Checks: axioms are the standard three, and leancheck reports 0/0/0.

Open: `HypEscThin` (Step 5's Brun–Titchmarsh count). Lean's `Esc` puts its share conditions at 1/4.

One correction was made along the way. `capCol_ge` was first stated with 0.0718, which is false: 7 − 4√3 = 0.07180 is only just above it, and the bound actually used, 7 − 4·1.732051, is below it. It is now 0.0717. The S2 case with F ≥ 14 uses 1/14 ≈ 0.0714, so it sits below that bound with a margin of only 0.0003.

### §76 `capCol_ge` without decimals
`EssUpperAssembly.capCol_ge` now states 1/14 ≤ C_i. It is proved from `capCol_min` (7 − 4√3 ≤ C_i) together with √3 ≤ 97/56, which holds exactly because 97² = 9409 ≥ 3·56² = 9408. This replaces the decimal 0.0717. 1/14 is the threshold the S2 case actually needs, and the 1/16 and 1/25 cases follow from it. Elsewhere, decimals still appear only as rational bounds on √2, √3 and √6 inside `EssUpper` (`capF_ge8`, `tagged`), each checked by `norm_num`.

### §77 Decimal-free ceiling comparisons
The identity cap_F(1/d) = 1/(√d + √F)² (`EssLimits.capF_inv`) turns every comparison of caps into a comparison of sums of square roots. `sqrt_add_le` settles those exactly: √a + √b ≤ √c + √e whenever a + b ≤ c + e and ab ≤ ce. `capF_le_capF` packages the two.

Rewritten with it:
- `capCol_min`: every class's (d0/2, F0) has sum ≤ 3 + 4 and product ≤ 3·4.
- `EssUpper.tagged`: the 1/4 classes go by sum ≥ 2 and product ≥ 1, and the seven exceptions by the sum and product test against their class.
- `capF_ge8`: 2 + √3 < 1 + √8, because (1 + √3)² = 4 + 2√3 < 8, because √3 < 2.
- `capCol_ge`: (2 + √3)² = 7 + 4√3 ≤ 14, because 48 ≤ 49.
- `capCol_even`: 1/9 = cap_4(1) and the even classes have sum ≤ 5 and product ≤ 4.

`capF_le_of` and `capF_le_inv`, the decimal tools, are removed. A side observation: cap_F(1/d) is symmetric in F and d, which is why (3, 1) attains the ceiling of classes 2 and 8 alongside (1, 3).

Checks: the full `lake build` passes, leancheck reports 0/0/0 on all three files, and the axioms are the standard three.

### §78 `EscCount.lean`: Step 5 proved, so the ess lim row is complete in Lean
`HypEscThin` is now a theorem (`EscCount.hypEscThin`), and Brun–Titchmarsh was never needed. In every pinned clause the free block lies in [0, 21·g], so Chebyshev's count of prime powers up to 21·g (`CoverDensity.esc_count`) already gives O(g/log g).

The proof:
- `fam_thin`: a pinned family P with 2^k ≤ P(k) and 2·P(k) ≤ P(k + 1) + 1 is thin. Split at P(k) = √x. The small members contribute (log₂x + 1)(21√x + 1); for the large ones, log(21·P(k)) ≥ (log x)/2, and `fam_sum` gives Σ P(k) ≤ 2x + log₂x + 1.
- The families: 2^k and 3^k (pinned matching block); 2^k·u + 1 with 1 ≤ u ≤ 9, and 2^v·3^k + 1 with v ≤ 4 (pinned foreign prime).
- `esc_sub` covers `Esc` by `CoverDensity.Escape` together with these families, for F ≤ 7.
- `EssLimits.densityOne_of_excBound1` is factored out of `densityOne_le_almostAll`, so that O(x/log x) suffices for density one.

Headlines:
- `EscCount.ess_limsup_le'`: ess lim sup δ ≤ C_i under `HypHuppert` alone.
- `EscCount.ess_lim'`: ess lim δ = C_i under `HypHuppert` and (BCG-AA).

aod §4.6's counting lemma is rewritten to use Chebyshev, not Brun–Titchmarsh. Checks: the full build passes, leancheck reports 0/0/0, and the axioms are the standard three.

### §79 threshold-beyond-mu §6.3a: Step 3 at level 1⁺ written out
The Step 3 bullet now points to a full argument, **Step 3 at level 1⁺, in full**, which has four parts:
1. A set of orbitals closed under isomorphism is automatically N\*-invariant, since σ(o) ≅ o.
2. cl(S_a) = S_a ∪ C_a, where C_a consists of cross orbitals between two orbits of size a/2. The reason: an intra-orbit orbital is regular on its whole orbit, and a regular cross orbital must have equal sides.
3. Case A, every S_a closed: the level-1 counting runs on size classes, and the survivors split into a prime power, Huppert's case (a 2-homogeneous constituent), or a halving by Lemma L.
4. Case B, some S_a not closed: the least class alone gives m\*_iso ≤ (n − 2)²/16 < C(n,2)/8.

The inputs are named: Lemma L (solvable case) and Huppert (solvable 2-homogeneous ⇒ prime-power degree). The remaining Lean pieces are listed.

### §80 `TwoPKpp.lean`, and Case B of level-1⁺ Step 3
- **`TwoPKpp.kpp_cyclic_star`**: Sub(K_{p,p}) has e_max = p² and χ = 1 at K₁, K₂ and K₃, so the cyclic star's value at 2p is exactly p², with `ocr_two_p_explicit`.
  - The one mechanism is `cycle_not`: the p-cycle (0, kδ) — (0, (k + 1)δ) is not embeddable in K_{p,p}, because an embedding 2-colours it through the class of the image and p is odd. It needs no δ ≠ 0.
  - The orbitals A and D_δ contain that cycle, and the cross orbitals lie in X.
  - `chiFix_simplex` (χ = 1 on a full simplex) is general and reusable.
  - The general Proposition (every p-by-cyclic group with a 2p-cycle) is not formalised.
- **`IsoStep3.caseB`**: an orbit of size ≥ 2a₁ beside the least size a₁ gives 16·m\*_iso ≤ (n − 2)². This is stronger than the note's Case B, since it needs no regularity lemma.
- **`NInv_of_isoClosed`** (Step 3, part 1) and **`card_sizeClass`**.
- Checks: the full build passes, leancheck reports 0/0/0, and the axioms are the standard three. Case A remains.

### §81 `IsoStep3A.lean`: Step 3 at level 1⁺ in Lean
- `iso_intrans_even` and `iso_intrans_odd` are the level-1⁺ versions of `Upper.intrans_even` and `intrans_odd`, given `HypIsoStep2`.
- The split is by orbit size, not by closure:
  - if some orbit has size ≥ 2a₁, `caseB` gives 16·m ≤ (n − 2)², which contradicts the ceiling because 8δ > 1;
  - otherwise every size class is closed (`isoClosed_PinSz_gen`). An isomorphic orbital covers the image of the a-orbit, and that image lies inside one orbit. So the regularity lemma (part 2) is never needed.
- The Σ√F count (`iso_lt_intrans`), quarter and silver are re-proved on size classes.
- `pp_or_half`: a closed size class has prime-power size (by `HypIsoStep2`) or halves the bound (`mIso_half`, applied to an isomorphism class).
- The odd-n comparisons are exact, with no decimals: 8δ > 1 (529 > 512), 6δ > 1 (289 > 288), and 1 + √2 < √6 (8 < 9).
- Checks: the full build passes, leancheck reports 0/0/0, and the axioms are the standard three.
- Remaining at level 1⁺: `HypIsoStep2` from Lemma L and Huppert, via Γ^O; and Step 4 on paper.

### §82 threshold-beyond-mu: min–max at the intermediate levels
- §1.4 ends with two new paragraphs.
  - **Min–max at the intermediate levels**: M\*_L(𝒢), the coupled system of burnside §7.2 for a family 𝒢 at level L. It is monotone in the level and in 𝒢, and it is at least the per-group maximum. It collapses to M\*_OCR when the trivial group is in 𝒢. Open: whether excluding the trivial group stops the collapse.
  - **What separates, and what does not**: every known separation between intermediate levels is per group. No separation of the maxima is known, for graphs (§2, §6.4) or for general (N, G) (§8.1). The separations of global quantities are all max–min against min–max: 6 < 9 at n = 6, PSL(2,13), and 12T162. The N-level Proposition at 2p is the example of a min–max gap between levels at a fixed family.
- §1.8 gets a matching note: the min–max column, which is constant at M\*_OCR for the full family and not drawn, and the per-group status of the drawn separations.

### §83 `TwoPNLevel.lean`: the N-level Proposition at 2p, "if" direction
- **The model.** An N-level system is one predicate F on edge sets. Each group reads it through unions of its orbitals (`NCx`: down-closure, normaliser invariance, χ = 1), and `Fits F B` bounds every graph.
- **The headline.** `nlevel_if`: L(k) ⇒ no system on K₁, K₂, K₃ fits a budget below p². `nlevel_primePower` makes this unconditional at prime-power k = (p − 1)/2, through `TwoPLk.Lk_primePower`.
- **The proof.**
  - `step1N` and `step3N` are the N-level Steps 1 and 3.
  - `k3_forces_M` covers K₃: its non-M orbitals C_δ, with C_{−δ} = C_δ, are indexed by ℤ/k through a generator g with g^k = −1.
  - The multiplier (e, x) ↦ (e, gx) normalises K₃ and acts as the shift.
  - |C_δ| ≥ 4p bounds the faces by (k − 1)/2.
  - Without M, the complex transports to an `InvCx` on ℤ/k with the same χ.
- **Checks.** The full build passes, leancheck reports 0/0/0, and the axioms are the standard three.
- **Not formalised.** The "only if" direction, and Smith-reduction L(k).

### §84 `TwoPNLevelOnly.lean`: the "only if" direction, and the iff
- **The construction.** A counterexample 𝓧 to L(k) gives the system F = {A} ∪ {⋃_{j∈T} C_{g^j} : T ∈ 𝓧} at budget p(p − 1). K₁ and K₂ see only {A}, and K₃ sees 𝓧.
- **The group-theoretic input**, `norm_C`: N(K₃) acts on the C_δ by multipliers. σ fixes M, the only orbital of size p. The block map τ satisfies τ(z + 1) = τ(z) + c, by `k3_shift` applied to σ·tr 1·σ⁻¹, so it is affine, and σ(C_δ) = C_{cδ}. This settles the normaliser half of §7.6's caveat; the N\* half is unchecked.
- **Why the faces are right:**
  - A union of C's is a union of K₁- or K₂-orbitals only if it contains A, which forces T = univ, excluded by properness.
  - A is not a union of K₃-orbitals, since each contains a cross pair.
  - The normaliser fixes A, since no σ carries A into X (odd cycle).
- **Headline.** `nlevel_iff`: L(k) ⟺ no N-level system on K₁, K₂, K₃ below p².
- **Checks.** The full build passes, leancheck reports 0/0/0, and the axioms are the standard three.

### §85 `TwoPLkSmith.lean`: L(k) by Smith reduction
- **Setup.** k = ℓ^a·m with ℓ an odd prime, and P = ⟨m⟩ ≤ ℤ/k of order ℓ^a.
- **Congruence.** Faces not fixed by P fall into P-orbits of size divisible by ℓ, separately for each parity of |S|, so χ(𝓕) ≡ χ(𝓕^P) (mod ℓ).
- **Descent.** A P-fixed face is the preimage of its image `down S` ⊆ ℤ/m, with |S| = ℓ^a·|down S|. Since ℓ^a is odd, the signs agree. The images form an invariant proper complex on ℤ/m with the same χ.
- **Headline.** `Lk_smith`: Good m ℓ ⇒ L(k). No face bound is used, so V(m) is taken over all invariant proper complexes. V(3) = {0, 3} and V(5) = {−5, 0, 5} give `Lk_smith3` (k = 3ℓ^a) and `Lk_smith5` (k = 5ℓ^a, ℓ ≠ 3). `nlevel_smith` gives the N-level Proposition at those k.
- **Checks.** The full build passes and the axioms are the standard three. leancheck on the new file reports 0/0/0.
- **Not formalised.** Smith reduction at m ≥ 7, which needs the face bound; V(7), V(9), V(11) are out of reach of `decide`.

### §86 `TwoPKppGen.lean`: Sub(K_{p,p}) at every group with a 2p-cycle
- **Setting.** Vertices ℤ/2p, with the 2p-cycle x ↦ x + 1 in K. Sub(K_{p,p}) is "has a balanced proper 2-colouring", with e_max = p² (`bipP_card`).
- **Simplex.** An orbital with an even-distance edge contains a closed walk of odd length p, since p·d = 0 for d even. So the fixed complex is the full simplex on the all-odd orbitals (`chi_one_of_odd`).
- **An all-odd orbital exists** when K normalises a q-group N with K/N abelian:
  - N = 1: K is abelian, so g(x) = g(0) + x, and the distance-1 orbital is all-odd.
  - N ≠ 1: N's orbit of 0 is closed under addition, so it is an additive subgroup. Its order is a power of q dividing 2p and at least 2, so it is 2 or p. Order 2 gives {0, p}, and the orbital of {0, p} is all-odd. Order p gives the evens, and the orbital of {0, 1} is all-odd.
- **Headline.** `kpp_general`. This is slightly more general than the note: N need not lie in K, and K/N need only be abelian.
- **Checks.** The full build passes, leancheck on the new file reports 0/0/0, and the axioms are the standard three.

### §87 Limits of forcing and overload (burnside §7.8)
- **Cone lemma.** If some orbital Z of the overload group K can be added to every forced face within budget, the forced faces together with Z form a cone, and χ = 1 is reachable. A one-step certificate therefore needs B < f(K) + s(K), the largest forced face plus the smallest orbital. The 2p and 3p families meet this cap.
- **Block witnesses.** For cK_p, the template is exhausted at c ≤ 3 (argued). At 2p with p ≡ 1 (mod 4), no p-by-cyclic group has both A and a matching as single orbitals. The Paley-half split gives a χ = 1 configuration.
- **Additive witnesses.** Two obstructions:
  - The foreign block's large orbitals come from its twist, in the q-layer. A q-top group adds no exact condition beyond its core (fact 5), and a p-by-cyclic group sees the part of size coprime to p only through a regular cyclic action, which gives linear-size knobs.
  - In a two-clique overload, the r − a leftover points are knobs. When |r − a| ≤ 1 the certificate works: n = 33 = 16 + 17 gives M\*_OCR(33) ≥ 136, which is below μ\*(33) = 165.
- **Going further** needs exclusion forcing. Whether the forcing cores at n = 10 and 12 use it is unchecked.
- **Not computed.** The knob claims (n = 30, and p ≡ 1 (mod 4)) and the n = 33 certificate are hand arguments; no solver was run on them.

### §88 Anatomy of the forcing cores (burnside §7.8)
- **Correction to §7.8.** The cone lemma is exact at the N level. At the χ level the cone must be closed under isomorphism, and small overload groups escape it that way. For two-clique overload with |W| ≥ 2, the knob argument now uses the forced edges inside W: two cones over Σ_W, glued along Σ_W.
- **`core_anatomy.py`** takes the minimal core, reads it with each group in turn as the last group, and classifies that group's classes as forced in, forced out or free.
  - **n = 6, B = 8:** one reading is pure forced-in overload (the order-2 group); two need exclusions.
  - **n = 10, B = 21:** none is pure overload; four need exclusions (orders 20, 25, 36 and 192); three need joint reasoning.
- **Upshot.** Every gain past the forcing-and-overload template comes from exclusion forcing or joint reasoning.
- **n = 12, B = 28.** The S₁₂ list was regenerated with `oliver_tom_1214.g` (8,572 Oliver classes), run with `FORCING_EMBLIMIT` = 200,000. The core has five groups, of orders 12, 24, 27, 48 and 72. With the order-48 or order-72 group last, the core is pure forced-in overload: the order-72 group has orbitals 12, 18 and 36, the 12- and 18-edge classes are forced in, and 12 + 18 = 30 > 28. The other three readings need exclusions.
- **n = 12, B = 29–33.** The same list, CAP 500, EMBLIMIT 200,000, is infeasible at 29, 30, 31, 32 and 33 (at 33 only 3,908 groups pass CAP), so **M\*_OCR(12) ≥ 34**. The order-72 template core stops at 29, since 12 + 18 = 30 fits from B = 30 on. From 30 the contradiction comes from other groups; no core has been extracted there.


### §89 Notation: the §7.5 groups are U₁, U₂, U₃
- **The rename.** The three groups of `burnside-ring-view.md` §7.5 and §7.7, and their uses in §§7.3, 7.6 and 7.8, are now U₁, U₂, U₃, to keep them apart from the cliques K_m. H and L were ruled out: H is the generic subgroup and star hub, and L(k), L₃(p) are the cyclic-complex conditions. Earlier entries of this log keep K₁, K₂, K₃.
- **Where it was propagated:**
  - Lean: the definitions `K1`, `K2`, `K3` are now `U1`, `U2`, `U3`, and every use is updated. So are comments, docstrings and the bound variables of `TwoPOCR.ocr_two_p`. Lemma names keep their `k1_`, `k2_`, `k3_` prefixes.
  - README and file-notes.
  - Comments and variables in `two_p_groups.g` and `three_p_groups.g`, now `U1`–`U3`.
- **Checks.** The full build passes. Both GAP scripts give output identical to before the rename (`two_p_groups.g` at all its p; `three_p_groups.g` at p = 7).

### §90 n = 12 reaches 36; the bisection threshold (burnside §7.9)
- **Bound.** The S₁₂ system (CAP 500, EMBLIMIT 200,000) is infeasible at B = 34 and 35 and feasible at 36, so **M\*_OCR(12) ≥ 36 = 12²/4**, and the forcing method stops there.
- **Core at B = 33.** Six groups, of orders 12, 18, 24, 27, 36 and 48; no reading is pure overload. The pivot is 2K₆, which is forced out, and the groups that fail are those with K_{6,6} as an orbital, whose other orbitals make up 2K₆. Orbital types are from `tom12` (signature match).
- **Principle.** At even n = 2m the forcing method gets past bisection groups only up to m², where K_{m,m} becomes an isolated free vertex. The data at n = 6, 12, 14 and 2p (p ≡ 3 (mod 4)) stops exactly at n²/4; n = 10 stops below it.
- **Random picture.** This threshold is max-cut, not the middle-layer heuristic; it is ½ + O(1/n) of the pairs.
- **Not done.** The 30-edge forced-out class was identified with 2K₆ from the orbital unions (6 + 6 + 6 + 12 and 12 + 18), not printed by the script. No independent check of the n = 12 runs.

### §91 Why n = 10 stops at 22 (burnside §7.9)
- **`solution_named.py`** solves the forcing system and reports named graphs in the solution. It takes an option `FORBID=` to exclude named graphs.
- **At n = 10, B = 22** (CAP 500), the solution contains 2K₅, K₅,₅ − M, 5K₂ and the Petersen graph, which is A₊ ∪ M of §7.8.
- **With the Petersen graph forbidden, the system is infeasible.** So every solution at 22 contains it. The knob that blocks the 2p mechanism at p ≡ 1 (mod 4) is exactly the Petersen graph.
- **Open.** Whether some group, outside the battery or added by hand, forces the Petersen graph out below 25.
- **Targeted search.** `petersen_groups.py` finds 17 Oliver classes of S₁₀ fixing a labelled Petersen graph. With the 6 that are not in the battery and have at most 25,000 small invariant graphs added, the system is feasible at 23 and 24, and the Petersen graph is still in the solution. Untested: the trivial group, two order-2 classes and one order-4 class (82,349 small invariant graphs). The full CAP-25000 battery ran out of memory. The solution's down-closure, with e_max 22 and containing the Petersen graph, is a candidate for M\*_OCR(10) < 25; it has not been checked against all Oliver classes.

### §92 The n = 10 candidate fails
- **`verify_property.py`** tests the down-closure of generator graphs against every Oliver class of S_n. It enumerates isomorphism classes by edge deletion and computes the global χ from automorphism orders; each other class's χ comes from unions of orbitals. Its global χ matches brute force at n = 6 on Sub(K₃,₃) (−35).
- **The candidate** is the 49 maximal classes of the B = 24 solution (`outputs/candidate10_b24.json`), 56,174 classes in all. Global χ = 45,856,441, and 226 Oliver classes fail (orders 2–8); 7 were not tested (more than 3·10⁶ unions).
- **Reading.** The battery leaves out exactly the small groups that fail here, so its feasible solutions say nothing about M\*_OCR(10). n = 10 against n²/4 stays open.
- **Residues** (`normalizer_index.g`, and `verify_property.py` with `NORM=`). With W = [N(H) : H], the modulus of the Burnside congruence at H:
  - Global: gcd(χ − 1, 10!) = 2,520 = lcm(1, …, 10).
  - The 226 failures: W/gcd(χ − 1, W) is 1 in 49 cases, 2 in 63, 4 in 58, and at most 48. Orders 16 and 32 are mostly exact mod W; orders 12 and 24 are the farthest.
  - The earlier description of the failures as orders 2–8 came from a truncated listing; they run to order 96.
- **`solution_named.py`** gained `DUMP=` to write the maximal classes.

### §93 n = 14 past 49
- **Run.** Regenerated the n = 14 list (29 transitive, 1,607 direct products; `oliver_tom_1214.g`). At B = 49 with CAP 1000 (1,148 groups) the system is **feasible**. CAP 3000 did not finish in 50 minutes.
- **Reading.** The groups beyond the 2p proof's reach are already in the list: every soluble transitive group (most have no 14-cycle) and the two-part direct products. They do not lift the bound past n²/4. The list still lacks subdirect products and products of three or more parts.

### §94 Independent check of M\*_OCR(12) ≥ 36
- **The core at B = 35** (`forcing10.py --core`, CAP 500, 3,908 groups) has six signatures: 12:[6,6,6,12,12,12,12], 18:[3,3,6,6,6,6,18,18], 24:[6,6,6,24,24], 27:[3,9,27,27], 36:[6,6,9,9,18,18] and 48:[6,12,24,24]. It differs from the B = 33 core: its order-36 group has no K₆,₆ orbital.
- **`check_core.py`** shares no code with the forcing programs. It takes every S₁₂ class matching the signatures (10 lines; 9 with exact readings) and:
  - enumerates orbital unions with at most B edges;
  - forms classes with networkx (WL hash, then is_isomorphic);
  - computes exact containment by SAT (Glucose);
  - solves the system as a HiGHS MILP.
- **Results.** With the 9 exact lines only, it is infeasible at 35. With all 10 lines it is infeasible at 35 and feasible at 36.
- **Readings.** Re-derived in GAP as "H/O_p(H) cyclic for some prime p" on the table-of-marks representative whose orbitals match: all 9 exact lines are p-by-cyclic.
- **Sanity at n = 6.** Infeasible at 8, feasible at 9; the SAT containment counts equal the VF2 counts.
- **Remaining shared dependencies.** GAP and the S₁₂ table of marks, for the group list and orbitals.

### §95 n = 15
- **Group list.** S₁₅ has no table of marks in tomlib, so the list is `RunTrans(15)` + `RunPairs(15)`: 40 transitive Oliver groups and 2,186 two-part direct products, 2,226 lines.
- **Runs** (`forcing10.py`, `outputs/forcing15.txt`):

  | B | CAP | groups | result |
  |---|---|---|---|
  | 44 | 100 | 839 | infeasible |
  | 45 | 100 | 788 | feasible |
  | 45 | 300 | 1,265 | feasible |
  | 50, 56 | 100 | 770, 768 | feasible |

- **Reading.** The 3p bound M\*_OCR(15) ≥ 45 is reproduced and not exceeded; the odd-n barrier at density about 1/3 holds for this list. Missing from the list: subdirect and three-part products, and the CAP-excluded small groups.

### §96 n = 20, and how much restricted group lists undershoot
- **`emb.c` and `chi_level10.py`** now handle n up to 31: 32-bit rows, built with `-DN=31 -DROW="unsigned int"`. On 3,000 random pairs at n = 12 the 31-row build agrees with the 16-row build. `oliver_tom_1214.g` gained `RunBisect(n, file)`, products over the two halves.
- **n = 20, transitive + bisection products (752 groups):** infeasible at 40–49 and feasible at 50, 55, 60, 80, 99 and 100 (CAP 100), and at 50–60 with CAP 1000–3000. So **M\*_OCR(20) ≥ 50** (μ\* = 40).
- **Calibration at n = 12:**
  - transitive + bisection products: feasible at 28;
  - transitive + all two-part products: infeasible at 29, feasible at 30;
  - full S₁₂ list: 36.

  So the thin n = 20 list says nothing about n²/4 = 100.
- **Not finished.** `RunPairs(20)` (more than 18,000 Oliver products so far), and a forcing run on the partial list.

### §97 Forcing on other ground sets (burnside §7.10)
- **`oliver_tom_action.g`** writes the Oliver classes of S_n with their orbits on pairs, arcs or triples. Its pairs output at n = 6 is byte-identical to `tom6.txt`.
- **`forcing_gen.py`** runs the forcing system on any of the three ground sets, with exact down-closure from one-element deletions and an optional MAXNODES budget, which only drops constraints. On pairs at n = 6 it reproduces `forcing10.py`'s counts and verdicts.
- **3-graphs.** n = 6: infeasible at 11, feasible at 12 (μ\* = 10). The core is groups of orders 8, 8 and 12. n = 7: feasible at μ\* = 14. n = 8 is trivial (AGL(1, 8) is 3-transitive).
- **Digraphs.** n = 6: feasible at μ\*_dir = 12 with CAP 3000; the CAP-100,000 run did not finish in an hour. n = 10: feasible at μ\*_dir = 40 with CAP 200 and MAXNODES hit.
- **An earlier SAT-embedding version** tested containment pairwise and was abandoned: at n = 7 triples it had 8,242 classes and 34M pairs. Its outputs were removed.

### §98 Chiral forcing (burnside §7.10)
- **Tooling.** `oliver_tom_action.g` takes `SYM := "A"` for the A_n table of marks: 19, 328 and 1,892 Oliver classes at n = 6, 10 and 12. `forcing_gen.py` takes `CHIRAL=1` for A_n-classes. The key is checked against Burnside at n = 6: 184 A₆-orbits on graphs.
- **Results.**

  | n | μ\*_chi | forcing |
  |---|---|---|
  | 6 | 6 | feasible at 6 |
  | 10 | 20 | feasible at 20 (CAP 3000, MAXNODES hit) |
  | 12 | 18 | infeasible at 18, 24 and 27–29, feasible at 30 (CAP 500, MAXNODES 150,000) |

  So **M\*_OCR,chi(12) ≥ 30**.
- **Not done.** The n = 12 chiral core; checks of the truncated-closure feasibility at n = 10.

### §99 The chiral n = 12 mechanism
- **Core at B = 29** (`forcing_gen.py --core`, CAP 500, MAXNODES 150,000): orders 12, 24 and 27, all of them also in the graph B = 35 core.
- **`FORBID=2Km`** (new option, pairs only) at B = 30: infeasible. The chiral solutions at 30 all contain 2K₆, so the chiral stop is at |2K₆| = 30, against |K₆,₆| = 36 for graphs.
- **Signature check against the A₁₂ list.** Two signatures have no Oliver class with that signature in A₁₂: 36:[6,6,6,12,36] and 48:[6,12,24,24]. Three do: 36:[6,6,9,9,18,18], 72:[12,18,36] and 18:[3,3,6,6,6,6,18,18]. This is a check on signatures, not on conjugacy classes.
- **Output.** The FORBID run's line now records the option, and `forcing_gen.py` writes it from now on.

### §100 Directed 2p and 3p (directed-graph-properties §6a)
- **`directed_2p_orbitals.py`** computes the arc orbits of U₁, U₂, U₃ at p = 3, 5 and 7. Within classes, U₁ and U₂ have two halves of p(p − 1) arcs at every p. U₃ has the two-way M (2p arcs) and p − 1 one-way orbits of 4p arcs.
- **What breaks.** U₂ still forces the full intra-class digraph. U₃ only forces a one-way perfect matching. U₁'s forced part is then a contractible edge, so the 2p theorem fails on arcs at every p. At 3p, the fibre triangles split by orientation, with a cheap union, and the same happens.
- **Cause.** No ±1 identification on arcs. The p ≡ 1 (mod 4) knob of §7.8 is present at every p. This matches the forcing runs, which stop at μ\*_dir.

### §101 The exact n = 6 system
- **`forcing_exact.py`.** All classes with at most B elements as variables, exact down-closure, every Oliver class, and the trivial group as the global χ (Σ (−1)^{|c|−1}·n!/|Aut(c)|).
- **Pairs, n = 6:** infeasible at 8, feasible at 9, matching M\*_OCR(6) = 9.
- **Arcs, n = 6, B = 12:** 281,624 classes and 3,088,210 links. CP-SAT returned UNKNOWN after 6,060 s, with 5.4 GB resident. A CAP-20,000 `forcing_gen.py` probe at B = 12 did not finish in 9 minutes and was stopped for memory.
- **Next options:** a MILP solver; or splitting off the global χ, since rigid classes enter only the global sum, with weight ±720.


### §102 Cost tiers and the ledger
- **threshold-beyond-mu §9.1.** The single M\*_OCR row is now five rows:
  - the restricted threshold certificate;
  - the exact threshold decision (feasible ⇒ an upper bound, valid when the table lists every Oliver class);
  - the exact value;
  - the structural theorems;
  - the independent check.

  A new sub-table gives the cost drivers by setting (graphs, digraphs, chiral, 3-uniform): coordinates, symmetry divisor, group tables, cases settled for free, and the first n that needs computing.
- **burnside-ring-view §7.11** is a ledger of every M\*_OCR computation, stopped runs included.
- **Notation and complexity.** The coordinate count is |X| (the ground set), not m, which already means n/2 in §7.9. The model has exp(Θ(|X|)) classes; the solve is over down-sets of them, 2^{2^{Θ(|X|)}} in the worst case. That is the "doubly exponential", now stated explicitly.

### §103 Minimum cores at n = 10 (burnside §7.1)
- **`min_core.py`** extracts R minimal cores by random deletion, writes their union as a pool file, then tests every subset of the pool by size, on the small system of the pool's groups.
- **n = 10, B = 21, CAP 500.**
  - Run 1: R = 6, pool 14, minimum 7.
  - Run 2: R = 20, pool 27, no infeasible subset of size 2 to 6 (397,566 tested, 95 minutes), minimum 7.
- **Structure.** All 26 cores have 7 groups. Three groups are in every core (two of order 12 and one of order 20); the other four places are taken by interchangeable groups. So the Helly-type number at n = 10 is 7 relative to the pool, against 3 at n = 6.

### §104 n = 18 and n = 26 (burnside §7.9)
- **n = 18, transitive groups and two-part products** (CAP 100, EMBLIMIT 5000; EMBLIMIT 200,000 was too slow): infeasible at 72, 73, 76, 78 and 80, feasible at 81, so **M\*_OCR(18) ≥ 81 = n²/4**. Transitive groups plus bisection products alone also give infeasible at 80.
- **The core at 80** has five groups, including the bisection group 162:[18,18,18,18,81] and 576:[9,36,36,36,36], which has both half-cliques as single orbitals. The latter is the semilinear rescue at 9 = 3².
- **n = 26, transitive groups and bisection products:** feasible at μ\* = 156. Undecided, since the same thin list gives nothing at n = 10.
- **Conjecture recorded.** At 2m the forcing bound reaches m² unless m is a prime ≡ 1 (mod 4). The n = 10 skeleton uses splits 6+4, 3+3+4, 8+2 and 5+5, particular to 10, so it is not a template.

### §105 The 2c theorem (burnside §7.5)
- **Statement.** For every prime power c ≡ 3 (mod 4), M\*_OCR(2c) ≥ c². The proof is §7.5's with F_c in place of ℤ/p. U₂'s generator is g(e, x) = (e + 1, ν_e x) with ν₀ν₁ = λ, and U₃ indexes the fibres by ℤ/c.
- **`two_c_groups.g`** checks orders, the p-by-cyclic property and orbitals at c = 3, 7, 11, 27, 9 and 49. At c = 27, M\*_OCR(54) ≥ 729, against μ\*(54) = 702.
- **Where it stops.** At c = 9 and 49 (p ≡ 3, a even) U₁ fails: it is not p-by-cyclic, and A splits in four. 18 is covered by computation; 98 is open.
- **Not done.** Lean: the existing `TwoPK1`/`TwoPK2`/`TwoPGroups` are over ZMod p; the F_c version would need GaloisField.

### §106 The n = 18 core, read
- **`core_anatomy.py`, n = 18, B = 80**, on transitive groups and bisection products: the core is five transitive groups, of orders 54, 72, 162, 162 and 1728 (the last read mod 3).
  - The order-54 group (M, 3C₆, 6K₃, 2K₃,₃,₃, and a bipartite 54) is overloaded by forced-in classes alone.
  - The order-72 group is the U₁-type group at c = 9, with Paley-split halves (rook graphs).
  - The others need exclusions.
- **Correction.** The semilinear group is what exists at 9 and not at 5; it is not the mechanism. No theorem for c = p^{2b} is claimed, and n = 98 is open.


### §107 n = 98: the field family (burnside §7.9)
- **Calibration at n = 18.** An affine-cyclic family over ℤ/2c and ℤ/c (30 groups) was feasible at 80, so it misses the mechanism. The five n = 18 core groups are T(18,14), T(18,28), T(18,74), T(18,79) and T(18,334); most are F₉ / Heisenberg groups, not ℤ/9 groups.
- **`field_family.g`** builds Oliver groups on {0, 1} × F_{p²} from C_p², Heis, AGL(1, q), AΓL(1, q) and 2-part versions: H × C₂, H ≀ C₂, and 2^k : H for H-submodules of F₂^q. At p = 3 (84 groups) it is infeasible at 80 and feasible at 81 (`forcing_big.py`, and `forcing10.py` agrees). The minimal core is Heis × C₂, 2² : Heis, 2⁶ : Heis (= T(18,334)), AGL(1, 9) ≀ C₂ and AΓL(1, 9) × C₂.
- **`forcing_big.py` and `embw.c`** run the forcing system for n beyond 31. Embeddings come from literal containment of labelled copies, or from a step-capped search with multiword bitsets, whose maps are checked in Python. It matches `forcing10.py` exactly at n = 18 (34/229 and 43/378 classes/relations, same verdicts). A first version enumerated the empty graph as a class, which made B = 81 look infeasible at n = 18; fixed before any result was recorded.
- **n = 98 (p = 7), 72 groups:** feasible at 2400 and 2401 (595 classes at 2400; embedding search capped at 0, 300 and 2,000 steps). Undecided. AGL(1, 49) ≀ C₂ is not Oliver (C₄₈ is not a 2-group), and the Heisenberg module pieces have dimension 3 rather than 2. Both differences come from 9 being special: p² − 1 is a power of 2 only at p = 3.
- **Not done:** larger embedding budgets at 98 (2,000 steps took 18 minutes and added 23 relations over 300); other subgroups of AGL(2, 7) and of C₂ ≀ AGL(2, 7); two-part products at 98.

### §108 Controls at 34, 50 and 98; the 2K_m-pivot survey (burnside §7.9)
- **μ\* values** (from `mu_table_exact.csv`): μ\*(34) = 272, μ\*(50) = 600 and μ\*(98) = 2352. The §107 ledger row for 98 said "not computed"; corrected.
- **No list gets above μ\*** at 34 (transitive groups plus bisection products, CAP up to 20,000), 50 (field family, also plus 1,924 bisection products) or 98 (field family at 2352). At 18 the lists of the same kind give n²/4. The n = 34 test is the Fermat-prime case, so "q − 1 a power of 2" is not sufficient.
- **`swap_2hom_survey.g`:** Oliver groups in H ≀ C₂ that swap the halves and have 2K_m as one orbital exist at p = 3 (160 classes) and p = 5 (123 classes, partial run). So their existence does not separate 18 from 50.
- **Field core at 18, read:** AGL(1, 9) ≀ C₂ alone forces 2K₉ in (its only class below 81, read mod 2), and Heis × C₂ is then overloaded by forced-in classes. The other three groups need exclusions, and the hand proof is not written.
- **Not done, for effort:** the survey at p = 7; the full `RunBisect(50)` (it passed 1,924 groups); two-part products at 34; the hand proof at 18.

### §109 Hand proof of M\*_OCR(18) ≥ 81 (burnside §7.9)
- The five-group field core at B = 80 gives a five-step proof. 2⁶ : Heis (mod 3) forces M. AGL(1, 9) ≀ C₂ (mod 2) forces 2K₉. AΓL(1, 9) × C₂ (mod 2) then forces K₉,₉ − M. 2² : Heis (mod 3) forces 6K₃ + M. Heis × C₂ (exact) then has χ ≤ 0.
- `check_proof18.py` checks every graph fact used: isomorphism types of the orbitals and unions, perfect matchings, the two bipartite embeddings, and the literal containments. All 13 lines are True (`outputs/check_proof18.txt`). The group data are `outputs/core18_field_pool.txt`, copied from `min_core.py`'s pool.
- **Readings checked by hand:** each core group has an evident normal p-subgroup with cyclic or q-group quotient. Heis in Heis × C₂ gives exact. The module in 2^k : Heis gives mod 3. The translations in AGL(1, 9) ≀ C₂ and in AΓL(1, 9) × C₂ give mod 2. `check_readings18.g` confirms these are the O_p cores, with quotient orders 2, 27, 27, 128 and 32 (`outputs/check_readings18.txt`). So the proof of M\*_OCR(18) ≥ 81 is now hand-checked except for the graph facts, which `check_proof18.py` verifies mechanically.

### §110 OCR properties beyond the n = 6 pair: an exact census in other settings (oen §7.9)
- **Reread first:** oen §7.9 (the pair P₁, P₂, the failed n = 10 analogues, the CEGAR search), tbm §1.3, brv §§7.9–7.11, and the directed, chiral and 3-uniform notes. Graphs at n = 6 have exactly the pair, and prime powers have none, so new examples had to come from other settings.
- **`ocr_small.py`** solves the full Oliver-χ system exactly on small ground sets: one variable per S_n- or A_n-class of subsets, down-closure, every Oliver class with the trivial group as the global χ, and all solutions enumerated. **`ocr_check.py`** tests one named property, written independently of the solver; it reproduces P₁ (4,321 members, all 50 classes pass). **`oliver_class_list.g`** writes the class lists. Both tools reproduce the graph pair, oen §7.6's 44 for A₅, and none for digraphs at 5.
- **Chiral graphs, n = 6:** 7,894 OCR properties, least e_max 6. 860 are 𝔽₂-acyclic, and **all 860 are evasive** by exact decision-tree depth (`evasive_exact.c`, a DP over the 3¹⁵ restrictions, checked on a dictator and on "at most one edge"). So chiral ARK holds at n = 6. **At least two are contractible** (solutions 397 and 1174: integral homology zero and π₁ = 1 in simpcomp), yet evasive. Only these two were checked that far, so the count is a lower bound.
- **Chiral digraphs at 5, 3-graphs at 6 and chiral 3-graphs at 6** all have OCR properties, with least e_max 10, 12 and 8. That gives M\*_OCR = 12 exactly for 3-graphs at 6. Sampled ones have large 𝔽₂ homology. Natural 3-uniform candidates all fail (intersecting families fail every class).
- **Mistakes caught:** `ocr_homology.py`'s first version closed the maximal members under nothing, giving a 12-vertex complex for P₁; fixed by closing under the group, after which it reproduces P₁'s Betti numbers (16, 16 over 𝔽₂; 5, 5 over 𝔽₃). A saved output had been cut to 400 characters per line and was regenerated.
- **Not done, for effort:** complete enumeration for chiral digraphs at 5 and both 3-uniform settings; odd-prime homology for 778 of the 860; contractibility of the other 10 rationally acyclic ones; evasiveness in the 3-uniform and chiral-digraph settings (3²⁰ restrictions, beyond `evasive_exact.c`); digraphs at n = 6.

### §111 The two contractible chiral properties are not collapsible (oen §7.9)
- **Shape.** Both are generated by K₅ + K₁ and 7-edge connected graphs on six vertices, several of them chiral and kept in one hand; 397 also has an 8-edge generator.
- **Not collapsible, certified** (`ocr_noncollapsible.py`). U over-approximates every face any collapse sequence can remove. A non-facet face whose cofaces outside U number at most one may become free, so it and that coface join U; iterate to a fixpoint. Faces outside U are never removed. For 397, 7,401 of 13,023 faces stay; for 1174, 9,537 of 11,343. Self-test: a simplex and a cone over a circle give no certificate; a circle and a 2-sphere are certified.
- **The obstruction:** the untouchable core is a pure complex of 7-edge graphs whose every 6-edge face lies in at least two of them. That is the dunce-hat pattern: contractible with no free face. Non-evasive ⇒ collapsible, so this core is what makes both evasive.
- **Not done:** whether either is shellable or vertex-decomposable (both would imply collapsible, so presumably neither); the same certificate for the other 10 rationally acyclic ones.

### §112 Contractible census for chiral graph properties at n = 6, and collapsibility (oen §7.9)
- **Odd primes for all 860 𝔽₂-acyclic ones**, with sparse elimination (`ocr_homology.py` now defaults to it; it matches the dense ranks on P₁). The first prime to fail is 3 for 212, 5 for 4 and 7 for 188. **456 are acyclic over 𝔽₂, 𝔽₃, 𝔽₅, 𝔽₇ and ℚ.** The earlier sample (12 of 82) had come from the low indices and understated this.
- **Mirror pairs** (`ocr_mirror_pairs.py`): (0 1) pairs the 7,894 into 3,946 pairs, plus P₁ and P₂. The 456 form 228 pairs.
- **Integral homology and π₁** for one of each pair (`ocr_integral_batch.sh`, simpcomp): **168 pairs ℤ-acyclic, all simply connected, so 336 contractible chiral properties.** 60 pairs have torsion invisible at 2, 3, 5 and 7: (ℤ/17)⁵ in 56, and orders 143 and 100,243 or 179 and 3,401 in two each. The 17- and 179-torsion were confirmed by sparse ranks over 𝔽₁₇, 𝔽₁₇₉ and 𝔽₁₉. Solution 1176, listed in §110 among the 12 "acyclic over 𝔽₂, 𝔽₃ and ℚ", is one of the 17-torsion ones. So the field filter alone was never evidence of ℤ-acyclicity.
- **All 336 contractible ones have e_max = 10 and contain K₅ + K₁**, with 69 to 115 A₆-classes.
- **Collapsibility** (`ocr_collapse_explore.py`): five greedy strategies on each of the 168 pairs (three random orders, largest-first, smallest-first). **None collapses**; every run stops with at least 9,675 faces, on a pure core of 7- or 8-edge graphs whose codimension-one faces each lie in at least two facets. The sound certificate proves non-collapsibility for 12 pairs, and is too weak for the other 156 (its over-approximation reaches every face). Fixed: `ocr_noncollapsible.py` crashed on an empty core.
- **Not done:** a stronger non-collapsibility argument for the 156 (for instance a matching or discrete-Morse obstruction, or an exact search on the stuck cores); the same census for 3-graphs and chiral digraphs.

### §113 3-uniform OCR properties at n = 6: homology sample (oen §7.9)
- **Question:** does full S₆, transpositions included, block acyclicity even with plenty of room? Chiral n = 6 had 860 𝔽₂-acyclic properties among 7,894; graphs at n = 6 have only the pair.
- **Tools:**
  - `ocr_small.py` gained `STREAM` (write solutions as found), `SAMPLE` (random-objective sampling) and `MINIMIZE` (smallest properties). Its enumeration output is unchanged (checked against the stored graph pair).
  - `ocr_homology_fast.py` builds the member set on the whole 2²⁰ cube in numpy and ranks over 𝔽₂ in `f2rank.c` (sparse column reduction, text or binary input).
  - `ocr_homology.py --f2c` uses `f2rank.c` too.
  - Both reproduce P₁'s and P₂'s 𝔽₂ Betti numbers and the earlier 3-uniform values.
- **Count:** at least 2,974 OCR 3-uniform properties (enumeration stopped after 15 minutes). The smallest has 167,223 labelled members.
- **Homology:** 0 of 299 computed are 𝔽₂-acyclic (later 903: see below). Total 𝔽₂ Betti numbers run from 370 to 8,132, with medians in the thousands. The two smallest properties both have 155, 185, 30.
- **Reading:** evidence that the odd-permutation groups, not lack of room, keep graph-type properties off the acyclic rungs at small n. It is a biased sample, so not a census.
- **Not done:** an unbiased or complete census (the enumeration runs for hours; random-objective complexes have up to 700,000 faces, about a minute each); odd primes (moot with nothing 𝔽₂-acyclic); chiral 3-uniform homology beyond the five earlier samples.
- **Chiral 3-uniform control** (same tools, A₆): at least 2,110 OCR properties (enumeration stopped at 15 minutes); the smallest has 10,431 members. **0 of 337 computed are 𝔽₂-acyclic** (later 2,240: see below): every seventh of the enumeration, 32 random-objective draws and the three smallest. Total Betti numbers run from 68 to 4,410. So removing the odd permutations does not unlock acyclicity for triples, unlike graphs. The "full Sₙ is the obstacle" reading of the S₆ result is withdrawn; whatever made chiral graphs at n = 6 special is something else (ground set, dimension, or n = 6's arithmetic on pairs), untested.
- **Wider coverage** (asked for because a small per-item rate can still leave some examples in a large population):
  - *Chiral:* all 2,110 enumerated plus 127 random-objective draws plus the three smallest: **0 of 2,240 𝔽₂-acyclic**, with the least total Betti number 40.
  - *S₆:* 884 of the 2,974 enumerated plus 17 random draws plus the two smallest: **0 of 903 𝔽₂-acyclic**, least 370. The S₆ random draws were too slow to finish (complexes near half the cube, about 10 minutes each).
  - *Correction:* the earlier "18 random draws" for S₆ double-counted overlapping runs; it is 13 (plus the 4 with e_max ≤ 12).
  - *Speed-up:* `ocr_homology_fast.py` now computes a property with more than half of all subsets through its Alexander dual, which is 𝔽₂-acyclic exactly when the property is. Checked: P₂ goes to its dual P₁ with the same Betti numbers. It also takes `SKIP` (indices already done).
  - The picture holds: neither 3-uniform setting has produced anything near acyclic.

### §114 Structure of the 336 contractible chiral properties (oen §7.9)
- **Common frame:** all 336 contain Iso, the graphs with an isolated vertex. Iso ≃ ∨⁵ S³: it is six K₅-simplices whose nerve is the 3-skeleton of Δ⁵, and simpcomp gives H₃ = ℤ⁵ and nothing else. Everything else in each property is spanning: 23 spanning classes are shared by all 336, and the rest is a choice among 60 variable spanning classes in 30 complementary pairs.
- **Symmetry:** the family is closed under the mirror and under Alexander duality, acting freely, so 336 = 4 · 84. No further product structure: one pairwise-dependence block, and uneven fibres over the achiral pattern. The factors of 84 look coincidental.
- **Frame not sufficient:** 3,672 chiral OCR properties contain K₅ + K₁, 700 of them are 𝔽₂-acyclic, and 336 are contractible.
- **Lead for n = 10:** Iso_n (graphs with an isolated vertex) is, by the same nerve argument, a wedge of n − 1 spheres S^{n−3}. A structured candidate is Iso_n plus spanning graphs chosen to kill those spheres while meeting the Oliver conditions. Checking a candidate of that shape is a verification, not a search. Not tried.
- **Not done:** a description of which 84 spanning choices work, for instance as the solutions of a smaller relative Oliver system on the spanning classes alone.
- **Spanning part, described** (`ocr_contractible_forbidden.py`, appended to the structure output): all 336 contain every spanning graph with at most 4 edges and every 5-edge spanning graph except the star K₁,₅ (forbidden in all 336) and the spider (4, 2, 1, 1, 1, 1) (in 330); C₆ is in exactly 168. Minimal forbidden graphs per property: 5 to 11. "Iso plus all spanning graphs with at most k edges" fails for k = 3, …, 7 against both A₆ and S₆.
- **Deficits** (`iso_frame_deficits.py`): with Iso fixed, group H's condition becomes "the spanning H-invariant members contribute d_H = 1 − χ(Iso^H)", and χ(Iso^H) has a nerve formula over vertex orbits. Checked against direct counts (19 of 19 A₆ classes) and against five contractible examples (every deficit met). At n = 10 (S₁₀'s 1,294 Oliver classes, generated by `oliver_class_list.g` in about 10 minutes) the deficits run from −7 to 9, with the trivial group at 9 and most classes at −1, 0 or 1.
- **Next step for n = 10:** a relative forcing system with Iso₁₀ fixed: variables only for spanning classes up to a budget, targets d_H, down-closure among spanning classes. The aim is to find the least spanning budget for an Iso-containing OCR property, and then candidates to test for acyclicity. Not started.

### §115 n = 10 with the isolated-vertex frame fixed (oen §7.9)
- **Tool:** `relative_forcing.py` fixes Iso_n. Its variables are the S_n-classes of spanning graphs with at most B edges; the constraints are the deficits d_H from `iso_frame_deficits.py` and down-closure among spanning classes, found by literal containment or `embw.c` search with checked maps. K_n is excluded, and `--core` prints the groups responsible for infeasibility. Control at n = 6 with S₆: infeasible at B = 9, 10, 12, 14 and 15, matching the census (no S₆ OCR property contains Iso). A positive control would need the chiral case, which this tool cannot do: it counts S_n-isomorphism classes.
- **n = 10, all 1,294 S₁₀ Oliver classes:** infeasible for B = 5, …, 14 (B = 14: 5,634 classes and 346,336 relations, 385 s). B = 16 was stopped after 30 minutes. The core is one group at B = 8 (order 4 with orbits 4 + 1⁶, deficit −5) and one group at B = 12 and 14: C₅ with orbits 5 + 1⁵, deficit 4.
- **Single-group bounds:** for the 49 groups with |deficit| ≥ 3, the least B each needs alone is 6, 8, 10 or 12, except 20 for the three groups with orbits 5 + 1⁵ (C₅, D₁₀, F₂₀). The C₅ group alone is infeasible at 18 and 19 and feasible at 20. Two order-6 groups (orbits 3 + 2 + 1⁵) timed out at B = 14. **So an Iso-containing OCR graph property at n = 10 needs a spanning member with at least 20 edges.**
- **Not done:** the full system at B ≥ 20, which is beyond this tool (class counts grow from 5,634 at B = 14); a chiral (A₁₀) version, which needs parity-aware certificates; a structured spanning part built around the 5 + 1⁵ groups.

### §116 Structured candidates at n = 10: Iso plus template subgraphs (oen §7.9)
- **Lead:** the C₅ group's own B = 20 solution has 2K₅ as its largest spanning member, so try "Iso₁₀ plus a down-closed choice of spanning subgraphs of templates".
- **`template_forcing.py`:** variables are the classes of spanning template subgraphs (optionally plus all spanning graphs with at most B₀ edges, `--small`). For each group, the H-invariant members are the spanning orbital unions inside the H-cores of the template images; the targets are the deficits. `--core` reports the blocking groups. Control at n = 6 (S₆; templates 2K₃, K₃,₃, both): infeasible, as required.
- **n = 10, all infeasible:**
  - 2K₅ (core: order 2, orbits 2 + 2 + 1⁶, deficit 5);
  - 2K₅ + K₅,₅ (core: 3-cycle, deficit 6);
  - 2K₅ + Petersen;
  - 2K₅ plus all spanning graphs with at most 10 edges (core: 4-cycle, deficit −5).
  
  The K₅ prism run was stopped after 25 minutes.
- **Reading:** every blocking group moves few points, so its frame fixed complex is far from contractible. The frame's problem at n = 10 sits in the small-support groups, only some of which (transpositions, 4-cycles) are odd; double transpositions and 3- and 5-cycles remain in A₁₀.
- **Not done:** a chiral n = 10 version (parity-aware certificates); designing the spanning part around the small-support groups first, for example by solving their conditions jointly as a small system and then extending; the K₅ prism template.

### §117 Chiral n = 10 with the frame; why the small-support groups block enumeration (oen §7.9)
- **`relative_forcing.py --chiral`:**
  - *Classes:* A_n-classes, keyed by the nauty certificate together with the parity of the canonical labelling when every automorphism is even.
  - *Embeddings:* a searched embedding counts only if an even permutation realises it, meaning the map itself is even or either graph has an odd automorphism. Literal containments are the identity, which is even.
  - *Positive control at n = 6 (A₆):* infeasible at B = 6, feasible from B = 7. The B = 7 solution with Iso added is exactly census property 1168, checked by truth table.
- **A₁₀ Oliver classes:** 328, generated by `oliver_class_list.g` (A₁₀ entry added) in about 20 minutes and saved as `outputs/oliver_classes_A10.txt`.
- **Chiral n = 10:** infeasible at B = 8, 10 and 12, with the same blocking groups as S₁₀ (an order-4 group at 8; then the 5-cycle with five fixed points, which is even). That 5-cycle alone: infeasible at 18 and 19, feasible at 20. So the 20-edge bound holds for chiral properties too.
- **The real obstacle at B ≈ 20:** counts of invariant graphs with at most 20 edges are 4.2 · 10¹⁰ (transposition), 6.9 · 10⁸ (double transposition), 1.8 · 10⁸ (3-cycle), 6.1 · 10⁶ (4-cycle) and 5.2 · 10⁴ (C₅). The enumerating tools skip the first three, so at B ≈ 20 they test none of the groups that matter most.
- **Next idea:** for H with fixed set F and support S, an H-invariant graph is a graph on F, an invariant graph on S, and an invariant bipartite part. For a property described by its maximal members, χ(Δ_P^H) could then come from a recursion over F instead of enumeration. Not done.

### §118 The polynomial reading; mismatched endpoints (oen §7.14)
- **oen §7.14 (new):**
  - the top-coefficient identity: χ(Δ_P^H) − 1 is ± the top coefficient of the orbital-restricted indicator, so exact and mod-q readings say "not of full degree" over ℤ and over 𝔽_q;
  - Oliver-χ-resistance read as the limit of the symmetry-reduced polynomial method;
  - the combinatorial p-group congruences for any f, monotone or not;
  - mismatched-endpoint properties as a strict generalisation of ARK.
- **Counting forces matched endpoints** for non-evasive graph properties at n = 3, 5 and 7: C₅ with the 5-cycle and pentagram isomorphic, and C₇ with its multipliers. At n = 11 the C₁₁ count admits mismatched solutions. Noted beside Adamaszek's property in `small-degree-verification.md` §13a.
- **`nonevasive_search.py`:** an exact SAT model over the S_n-orbits of partial graphs, with variables for f, "constant on this subcube" and "evasive on this subcube", and an optional balanced-subcube constraint.
  - *Controls:* n = 4 has no non-evasive property; n = 5 has none mismatched, and a matched one with 11 classes (Adamaszek's size).
  - *n = 6:* the 25,506 orbits were built in 14 minutes. Counting constraints alone (22 p-group congruences plus global parity) admit mismatched solutions. The full model, with 25,350 parity constraints, ended **UNKNOWN after 3,000 s**. A first run without them was killed at the 30-minute background limit.
- **Not done:** n = 6 to a verdict (more time, or a better encoding: symmetry-breaking on the first query, or an explicit adversary-strategy search); n = 11, beyond exhaustive methods.

### §119 n = 6 mismatched endpoints: three attempts, undecided (oen §7.14)
- **CP-SAT** (`nonevasive_search.py --parity`, endpoints fixed WLOG to f(∅) = 1, f(K₆) = 0, `SOLVER_SECONDS` = 6000): UNKNOWN after 6,006 s. (Note: the first attempt set the time limit through `SECONDS`, which is a bash built-in; renamed.)
- **Direct search** (`nonevasive_dfs.c`, data from `nonevasive_dfs_export.py`):
  - *Method:* branches on class values, largest parity weights first. It prunes with a three-valued "can still be non-evasive" pass over the 25,506 orbits, and with interval bounds on the signed sums of the root and both halves along the first query; any complete assignment found is checked exactly.
  - *Controls:* n = 4, no properties at all; n = 5, no mismatched ones, and exactly one matched one with f(∅) = f(K₅) = 1 (23 classes, the negation of Adamaszek's 11). The weight order cuts the n = 5 search from 170,000 to 31,000 nodes.
  - *n = 6:* 9 · 10⁶ nodes in about 2.5 hours (sharing the machine with CP-SAT), not finished; stopped.
- **Counting** (`nonevasive_counting6.py`): exact balance plus all cyclic p-subgroup congruences on the root, both halves, and each guess of the second query (adjacent or disjoint, on each side, so four combinations). All four are feasible. So no counting proof at n = 6 along these lines.
- **Not done:** an incremental evaluation in the direct search (it recomputes all 25,506 orbits per node, about 1 ms); deeper required-subtree skeletons with their balance constraints; symmetry-breaking of the remaining duality f ↦ ¬f∘complement.


### §120 n = 6 mismatched endpoints: second attempt, still undecided (oen §7.14)
- **`nonevasive_dfs.c`, second version:** incremental summaries (a changed class value updates its leaf orbit and propagates to parents only while the summaries change), and any number of required subcubes read from FILE.parity, each with a balance bound and a "can be non-evasive" requirement.
- **`nonevasive_dfs_export.py --second A B`:** adds the four required subcubes for a guessed second level, where the second query in the absent and present halves is adjacent (a) or disjoint (d) to the first edge. Every non-evasive tree has one of the four shapes, so the four runs together are exhaustive.
- **Controls:** n = 4 has none at all, under every shape. At n = 5 there is none mismatched, and the matched property (23 classes, the negation of Adamaszek's) appears under shape aa only.
- **n = 6:** the aa and ad runs did not reach 10⁷ nodes in 40 minutes each, and a 2-minute probe did not reach 10⁵. The incremental update does not pay off, because a changed leaf touches many ancestors. Stopped.
- **Necessary condition noted (oen §7.14):** the endpoint leaves give Q₀ (absent, f ≡ 1 below it) and Q₁ (present, f ≡ 0 above it), and Q₁ must not embed in the complement of Q₀. Not yet used as a filter.
- **Verdict:** n = 6 is undecided after about five hours of solver time across three methods. Parked unless a better idea comes up. Candidates: search over pairs (Q₀, Q₁) of endpoint certificates first, then extend; or a decision-tree-first search that grows the querier's strategy with f determined lazily.

### §121 New lookup page: `small-numbers.md`

- **What:** one page listing, for each small n, what is known about monotone evasiveness and mismatched endpoints in each setting: weakly symmetric, graph, chiral, directed, directed chiral, oriented, 3-uniform and k-uniform. It also gives the thresholds at which each setting stops being degenerate.
- **Sources:** every entry cites `mtn`, `chi`, `dir`, `3u`, `gk`, `oen` §§7.9/7.14, `bsr` or `sdv`; nothing new is proved.
- **Two short derivations, marked as such:** directed chiral is evasive at n = 2^a (a ≥ 2), because AGL(1,2^a) ≤ A_n is 2-transitive; and the N = 6 RV counterexample (A₄ on K₄'s edges) is noted as a chiral graph property on 4 vertices.

### §122 `small-numbers.md` restructured

- Every n now has its own row in each per-setting table (n = 1–19, plus 34, 50, 98 for graphs).
- New §7 runs number by number, summarising across all settings for each n.
- Directed chiral at n = 9 added under the same short derivation as for 2^a: the 2-transitive Oliver group in A₉ from `chi` §4 is arc-transitive.

### §123 `small-numbers.md`: mismatched-endpoint columns and per-number quantity tables

- §§3–6 (chiral, directed, directed chiral, 3-uniform) now have a mismatched-endpoint column. It is filled where something is known: RV at a prime-power number of coordinates, the A₄ example at chiral n = 4, the trivial arc example at directed chiral n = 2, and Adamaszek at 3-uniform n = 5. Every other cell reads "not examined".
- Every §7 entry now has a table with one row per setting and columns N, μ\*, μ\*_χ and M\*_OCR, from the `bsr` §7.11 ledger, `ocr_small_census.txt` and `chi` Theorem 2. The tables are generated by a throwaway script, so the values are uniform across entries.
- **Full density now reads M\*_OCR = N**, not "none exists". This follows the `oen` §7 convention that the full property counts.
- **New sub-table at n = 6** with M\*_𝔽₂, M\*_ℚ, M\*_ℤ and M\*_contractible, for graphs and chiral graphs, the two exact censuses: graph 9 / 15 / 9 / 15 / 15; chiral 6 / 6 / 6 / 10 / 10.
- **Chiral M\*_ℚ = 6** comes from a new `--qonly` flag on `ocr_homology.py` (one rank mod 1,000,003). It was run over the 2,031 non-𝔽₂-acyclic properties with e_max ≤ 9: 345 are ℚ-acyclic, 38 of them at e_max 6. The output is in `outputs/ocr_chiral_pairs6_qbetti_nonf2.jsonl.gz`.

### §124 Filling the "not recorded" cells of `small-numbers.md`, and propagating to the source notes

- **Exact max–min on pairs, arcs and triples, under S_n and A_n, n ≤ 10.** `mu_small_settings.g` runs over every Oliver subgroup class, n = 3..9. `mu_from_class_list.py` reads the saved S10/A10 class lists. Output: `outputs/mu_small_settings.txt`.
  - It reproduces every known value: μ\*(6) = 6, μ\*(10) = 20, chiral 6, directed 12 and 40, 3-uniform 10, 14 and 56.
- **Lower bounds, 11 ≤ n ≤ 19.** `mu_products_lb.g` uses soluble transitive groups and two-part products, plus intersections with A_n; Oliver groups are soluble, so the filter loses nothing. The lists were trimmed at 16–19 to fit ten-minute runs. Output: `outputs/mu_products_lb.txt`.
  - The bounds are exact wherever they meet μ\*_chi ≤ μ\*, μ\*_on-arcs ≤ 2 μ\*_on-pairs, or μ\*_dc ≤ min(μ\*_dir, 2 μ\*_chi).
  - **μ\*_chi = μ\*** at 6, 10, 12, 14, 15 and 18.
  - **μ\*_dir = 2μ\*** at every composite non-prime-power n ≤ 18.
  - μ\*_dc is exact except at 11 and 19.
  - 3-uniform values at n ≥ 11 are lower bounds only.
- **Chiral M\*_OCR(5) = 5, exact** (`ocr_small.py`, EMAX 4 infeasible; 26 OCR properties at e_max 5). μ\*_χ is filled in wherever μ\* = M\*_OCR squeezes it: chiral 5, directed chiral 5.
- **Propagated to the source notes.**
  - `oen` §7.9: the rung table above OCR at n = 6, and the ℚ computation of §123.
  - `bsr` §7.11 ledger: rows for chiral 5, directed chiral 5 and chiral 3-uniform 6.
  - `chi` §6, `dir` §6 and `3u` §10: small-n values, plus the directed chiral evasiveness argument at 2^a and 9.
- **Corrections to §§121–122.**
  - The A₄-on-K₄ example was already identified as a chiral graph property in `mtn` §5b; it is not new here.
  - `mtn` §5b also gives counterexamples at every multiple of 6 by composition, the Lovász–Young claim at 14, and a partial negative search at 10. `small-numbers.md` §1 now reflects these.

### §125 Directed n = 6: M\*_OCR = 12 = μ\*_dir, exact (bsr §7.10)

- **The split.** A rigid class (trivial automorphism group) appears in no fixed complex except the trivial group's, with weight ±720. New options on `forcing_exact.py`:
  - `GLOBAL=mod` keeps the global equation only mod 720, over the non-rigid classes. This is implied by the full system, so it is a sound relaxation. `GLOBAL=none` drops it.
  - `FIX=FILE` fixes the non-rigid classes to a previous solution and leaves the 258,705 rigid ones free.
  - `SOLUTION=FILE` writes the solution's classes.
- **Runs at B = 12.** All 50 table-of-marks classes, from `outputs/tom6_arcs.txt`, written by `oliver_tom_action.g`.
  - none: feasible in 109 s.
  - mod: feasible in 122 s.
  - full with FIX: feasible in 85 s.
  - The direct full run had been UNKNOWN after 6,060 s.
- **Independent check.** `ocr_verify_classes.py` expands the solution to its 896,139 labelled members (1,482 classes, e_max 12). Down-closure holds on labelled sets, and all 50 ConjugacyClassesSubgroups classes of `oliver_classes_S6.txt` pass, with 0 failures (`outputs/ocr_dir6_e12_check.txt`).
- **Homology.** `ocr_dir6_homology.py` (f2rank, 216 s) gives 𝔽₂-Betti numbers 11,612 and 11,612 in dimensions 5 and 6. So this solution is not acyclic, hence not collapsible, hence evasive.
- **Consequences.**
  - The forcing gain on arcs at n = 6 is exactly 0, against 3 for pairs and 2 for triples.
  - This is the second ground set at n = 6 where the min–max equals the max–min, after chiral graphs.
  - Whether any OCR digraph property at n = 6 is acyclic is not examined. A census looks out of reach, since the class count is 281,624 at B = 12 alone.
- **Updated:** `bsr` §7.10 and the ledger row; `dir` §6 item 3; `small-numbers.md` (directed table and the n = 6 entry).

### §126 Mismatched endpoints in the chiral and directed settings; 3-uniform n = 6 homology

- **New options and tools.**
  - `nonevasive_search.py --chiral` (A_n) and `--arcs` (ordered pairs), plus `OUT=FILE`, which writes the 1-set.
  - `depth_verify.py` is an independent check: it closes the 1-set under the group and computes the exact decision-tree depth by DP over all 3^m subcubes.
- **Controls, all as expected.**
  - Graphs n = 4: infeasible.
  - Chiral n = 4: found, D = 5 of 6 (the A₄ example).
  - Graphs n = 5 --matched: found, D = 9.
- **NEW: chiral n = 5 has a non-evasive property with mismatched endpoints.** It uses 23 of 40 A₅-classes (592 labelled graphs), with f(∅) = 1, f(K₅) = 0, D = 9 of 10. It is not S₅-invariant. File: `outputs/rv_chiral5_mismatched.txt`.
  - As a function on 10 points it is a **Rivest–Vuillemin counterexample at degree 10**, the first at a degree not divisible by 6. The earlier degree-10 search covered only groups with at most 26 subset orbits; A₅ on pairs has 40.
  - Composition gives one at every multiple of 10.
  - `mtn` §5b, `chi` §6 and `oen` §7.14 are updated.
- **Directed.**
  - Digraphs n = 3: none.
  - Directed chiral n = 3: found, D = 3 of 6. A₃ is not transitive on the arcs, so this is unremarkable.
  - n = 4, both settings: UNKNOWN after about 250 s, with or without --parity.
  - Summary in `outputs/nonevasive_small_runs.txt`.
- **3-uniform n = 6.**
  - `ocr_small.py` EMAX=12 found 2,206 OCR properties at the minimum e_max before its 560 s limit. The enumeration is incomplete (`outputs/ocr_triples6_e12_partial.jsonl.gz`).
  - `ocr_homology_fast.py` checked 1,032 of them, and none is 𝔽₂-acyclic (`outputs/ocr_triples6_e12_f2.jsonl.gz`).
  - Not completed: the rest of the 2,206, and the full enumeration.

### §127 Session-log references removed from the main documents

- **Removed:** citations of the form "session log §N" or "session-log-K §N", in `small-numbers.md`, `burnside-ring-view.md`, `chiral-graph-properties.md`, `directed-graph-properties.md`, `monotone-transitive-note.md`, `orbital-evasiveness-notes.md`, `three-uniform-note.md`, `enumeration-proof.md`, `entangled-generator-finding.md`, `bcp-to-floor.md` and `threshold-beyond-mu.md`.
- **Replacements:** each was checked for content that lived only in the log. Where a pointer was needed, it now goes to a script, an output file, or a section of the same or another note. Examples:
  - `bcp-to-floor.md` §7 now points to the §9 scripts.
  - The C₁₂ witness in `threshold-beyond-mu.md` now points to §3 of that note.
- **Left in place, deliberately:**
  - `orbital-evasiveness-notes.md` lines 32 and 44 describe what the session logs are for.
  - `threshold-beyond-mu.md`'s header maps old section numbers for readers of older logs.
  - `pending-checks.md` is a tracking file whose history table points to logs by design.
  - `shparlinski-constants.md` §6 says its numerical checks exist only as snippets in a session log. Removing that would lose the only record of where they are, and the real fix is to wrap them in a script.

### §128 The chiral n = 5 mismatched examples, understood

- **New options on `nonevasive_search.py`:**
  - SELFDUAL=plain|twist: f(complement) = 1 − f, with or without an odd twist;
  - MINONES and MINVIOL: minimise the number of members, or of down-closure violations;
  - COUNT=k with OUTALL=FILE: enumerate the solutions.
- **Complete enumeration.** There are 254 solutions with f(∅) = 1, f(K₅) = 0 (status OPTIMAL). They form 127 mirror pairs, and none is mirror-invariant. All 254 were rechecked with `depth_verify.py`: D = 9 each. Saved in `outputs/rv_chiral5_all.txt`.
- **Invariant across all 254:** exactly one hand of the pentagon class.
  - The reason is the 5-cycle congruence f(∅) − f(P) − f(P′) + f(K₅) = 0. It needs f(P) ≠ f(P′), and that is possible only because x ↦ 2x is odd, which puts P and P′ in different A₅-classes.
- **Anti-self-dual solutions.** SELFDUAL=plain gives 18 solutions, all with 512 members; SELFDUAL=twist gives none.
  - In 4 of the 18, f contains every disconnected graph: f is "disconnected", except on pairs where G and Ḡ are both connected, where it makes a chiral choice.
  - MINVIOL finds one of these (120 labelled down-closure violations). MINONES finds a solution with 232 members.
- **Written up** in `chi` §6 (new sub-bullets), `oen` §7.14 and `small-numbers.md` n = 5.
- **Speculative remark recorded in `chi` §6.** The mechanism (non-residue multipliers are odd) exists at every prime ≡ 1 (mod 4). It is untested beyond 5.

### §129 n = 6 mismatched endpoints under the anti-self-dual restriction: still undecided

- **The idea, from §128.** Anti-self-dual f (f(Ḡ) = 1 − f(G)) has mismatched endpoints automatically, and at n = 6 no graph is self-complementary, so the restriction pairs up all 156 classes.
- **New options.** `nonevasive_dfs_export.py` writes `OUT.comp`, the complement class of each class. `nonevasive_dfs.c --selfdual` sets each class and its complement together. `nonevasive_counting6.py` takes SELFDUAL=1.
- **Controls at n = 5 (graphs):** none with `--selfdual` (2,044 nodes) and none unrestricted (169,643 nodes), as Adamaszek implies.
- **n = 6 runs:**
  - graphs with SELFDUAL: CP-SAT UNKNOWN after 526 s, and after 405 s with --parity;
  - `nonevasive_dfs --selfdual`: no result in 500 s;
  - SELFDUAL counting is feasible at all five levels tried;
  - chiral, unrestricted and SELFDUAL: UNKNOWN after about 527 s each.
- **Verdict:** undecided. The restriction does not make n = 6 tractable for these methods. Recorded in `oen` §7.14, `small-numbers.md` and `outputs/nonevasive_small_runs.txt`.

### §130 Rivest–Vuillemin at degree 15: reduced to two groups

- **Motivation.** The user's analogy: RV's prime-power proof is the class-equation argument, so expecting mismatched endpoints to force evasiveness everywhere is like expecting every group to be nilpotent. Nilpotent numbers, such as 15, suggest some composite degrees might carry no counterexample for arithmetic reasons. The RV 1976 abstract states the general statement as a conjecture "for which we present evidence"; the paper's body was not reachable.
- **New scripts.**
  - `rv_counting_degree.g` lists every transitive group of degree n with its prime-power element classes.
  - `rv_counting_degree.py` checks necessary counting conditions per group: balance on the cube and on both halves; cyclic p-subgroup congruences on the cube and halves.
- **Results.**
  - Degree 6: 3 survivors of 16, including A₄.
  - Degree 10: 8 of 45, including A₅ on pairs.
  - Degree 12: 289 of 301.
  - **Degree 15: 18 of 104.** Every group with a regular C₁₅ is excluded (hand argument recorded in `mtn` §5b).
- **Minimal survivors at 15.** GAP lists the transitive subgroups of each survivor (`outputs/rv_degree15_survivors.txt`). Only **T(15,5) = A₅** and **T(15,26) = 3⁴:5** are minimal.
- **Exact search.** `nonevasive_search.py --group FILE` takes any permutation group given by all its elements. The default S_N element list is now built only without --group; it had run out of memory at N = 15. The A₄ control at degree 6 finds a counterexample at once.
  - T(15,26), 45,339 orbits: UNKNOWN after 486 s, and after 461 s with --parity.
  - T(15,5): not attempted (about 240,000 orbits).
- **Status.** Degree 15 is open and comes down to these two groups. Written up in `mtn` §5b and `small-numbers.md`.

### §131 Rivest–Vuillemin by degree: degree 10 complete, 14 and 21 filtered, a p^k:q pattern

- **Deeper counting.** `rv_counting_level2.py` (element-file input) imposes counting conditions through LEVEL queries, with selectors over stabiliser-orbit representatives. Both degree-15 minimal survivors stay feasible at levels 2, 3 and 4; level 5 timed out. The A₄ control is feasible at every level.
- **Exact search for any group.**
  - `nonevasive_dfs_export.py --points` makes the depth-first search work for any group. It finds the A₄ control at once, but T(15,26) and T(14,21) gave no result in about 8 minutes each.
  - `nonevasive_buildlab.py` is a memory-lean label builder; the original loop ran out of memory at 15 coordinates.
  - `depth_verify.py` gains a points mode.
  - `group_elements.g` writes element files.
- **Degree 10, complete.** All 8 counting survivors were searched exactly. Counterexamples exist under T(10,7) = A₅ and T(10,8) = 2⁴:5 (632 sets, D = 9). The other six are INFEASIBLE. Recorded in `outputs/rv_degree10_exact.txt`.
- **Counting filter at more degrees.**
  - Degree 14: 13 of 63 survive.
  - Degree 21: 19 of 164 survive. Groups 161–164 were not listed, as GAP was too slow; they contain a 21-cycle and are excluded by the C₂₁ argument.
- **Minimal survivors** (GAP descent through transitive maximal subgroups; `outputs/rv_minimal_survivors.txt`):
  - degree 14: 2³:7, PSL(3,2), PSL(2,13);
  - degree 21: 3⁶:7, PSL(3,4).
  - Together with 6 (A₄), 10 (A₅, 2⁴:5) and 15 (A₅, 3⁴:5), every minimal survivor is almost simple or of the form p^k:q.
  - Speculation recorded in `mtn` §5b: 2^{q−1}:q carries a counterexample for every odd prime q. True at q = 3 and 5; q = 7 is undecided.
- **`scripts/LONG_RUNS.md`** collects the runs to do on a laptop: degree 15 (two groups), degree 14, graphs and chiral n = 6, digraphs n = 4.
- **Docs updated:** `mtn` §5b and `small-numbers.md` (the N = 10 and 14 rows).

### §132 Group element files committed under `outputs/groups/`

- **`group_elements.g`** now writes `../outputs/groups/grp_N_I.txt` by default; FILE still overrides.
- **Committed:** 17 files, 2.2 MB, written by GAP in 26 s.
  - Degree 6: A₄.
  - Degree 10: all eight counting survivors.
  - Degree 14: T(14,6), 10, 21, 30.
  - Degree 15: T(15,5), 26.
  - Degree 21: T(21,39), 67.
  - The five that had been used from /tmp are identical as sets to the committed ones.
- **Orbit labels** are a derived cache (115 MB at 15 coordinates). They stay in /tmp, not the repo.
  - `nonevasive_search.py` now builds them with the lean int32 method itself; the int64 build had run out of memory at 15 coordinates.
  - `nonevasive_buildlab.py` takes an optional output path.
  - Rechecked from scratch on A₄: a counterexample with D = 5.
- **`LONG_RUNS.md`** now uses the committed paths.

### §133 Progress, stopping and resuming for the long searches

- **`nonevasive_search.py` (CP-SAT).**
  - Progress: timestamped stderr logging (setup phases with ETAs, CP-SAT's search log forwarded, a 60 s heartbeat).
  - `WORKERS` (default: all cores) and `QUIET`.
  - Stopping: Ctrl-C, which CP-SAT catches itself, or a STOPFILE polled every 5 s. Python signal handlers cannot run during the C++ solve, so a STOPFILE is the way to stop a run that isn't in your terminal.
  - Tested: the STOPFILE stopped a degree-15 run during presolve within about 25 s, with a clean UNKNOWN.
  - Not resumable, since CP-SAT keeps no search state; restarting costs only seconds of setup.
- **`nonevasive_dfs.c` (exhaustive).**
  - Progress: 30 s timestamped heartbeat (nodes, rate, depth, a binary "explored" fraction).
  - Resuming: `--ckpt CK` writes the branch path every 60 s and on SIGINT/SIGTERM, atomically; rerunning resumes at that node. `--stopat N` simulates an interrupt, for testing.
  - Tested on graphs n = 5 --matched --all:
    - interrupted at 20,000 and at 90,000 nodes, then resumed: same single FOUND, 166,866 nodes in total against 166,809 uninterrupted (the difference is subtrees redone);
    - interrupted once at each of 1,000, 5,000, 100,000 and 150,000 nodes: the found count on resuming is 1, 1, 1 and 0. The 0 is because the solution had already been printed before node 150,000.
- **`LONG_RUNS.md`** gains a monitoring section and parallel CP-SAT and depth-first commands for degree 15.

### §134 Cube-and-conquer for the degree-15 search; 3⁴:5 three-quarters done

- **The user's monolithic run.** CP-SAT on T(15,26) with --parity and 8 workers was stopped cleanly with Ctrl-C after 2 h 22 min (`outputs/ce15_26.log`, committed by the user). Presolve took 2 minutes. About 9,800 of 269,737 variables were fixed within 23 minutes; then the count was flat for over an hour.
- **`nonevasive_split.py`.**
  - It splits the search into 2^K cubes by fixing f on the K complete-set classes of most extreme size, and runs each cube as a single-worker `nonevasive_search.py` job, in parallel.
  - The ledger in outputs/ is appended and flushed per cube, and is the resume point. Never-attempted cubes run before UNKNOWN retries. Per-cube logs go to /tmp, and a counterexample is copied next to the ledger.
  - Supporting options on `nonevasive_search.py`: `FIX=code:v,...` and `BUILDONLY=1`.
- **Controls.**
  - A₄ (degree 6, K = 3): counterexample found.
  - 2⁴:5 (degree 10, K = 6): counterexample found, rechecked by `depth_verify.py` (D = 9).
  - 2⁴:D10 (degree 10, K = 6): all 64 cubes INFEASIBLE, as the monolithic search had found.
  - Resume: after truncating the ledger to 40 lines, the rerun did only the other 24 cubes.
- **T(15,26) = 3⁴:5, K = 10, --parity, 240 s per cube, 2 jobs, about 85 minutes in the cloud.** 751 of 1,024 cubes INFEASIBLE, most in 12–14 s; 6 UNKNOWN; 267 not attempted. Ledger: `outputs/split_grp_15_26.txt_k10.ledger`.
  - The cubes take seconds each where the monolithic search made no progress in hours, but the later cubes are slower.
- **Updated:** `mtn` §5b and `LONG_RUNS.md`.

### §135 3⁴:5 at degree 15: 1,020 of 1,024 cubes INFEASIBLE

- **Resumed `nonevasive_split.py`** (K = 10, --parity, 2 jobs, cube limit 600 s) from the committed ledger for about 30 minutes. All 267 unattempted cubes came out INFEASIBLE, 11–14 s each. Now 1,020 of 1,024.
- **Open: cubes 707, 711, 739 and 743**, two pairs that differ in one fixed class.
  - Each hit its limit (about 250 s) once or twice in earlier passes. The 600 s retry did not finish inside the 10-minute cloud window.
  - Sub-splitting each by 4 more classes (64 sub-cubes) was tried: the first four sub-cubes, all inside cube 707, also hit a 280 s limit. These four cubes are genuinely hard rather than merely large.
- **If 3⁴:5 has a counterexample, it is in one of these four cubes.**
- **Updated:** `mtn` §5b and `LONG_RUNS.md`. The latter now has the exact command for finishing the four cubes on a laptop: 4 jobs, a 4-hour limit each.

### §136 The 2^{q−1}:q family at q = 7 (T(14,21) = 2⁶:7): half the cubes settled

- **Run:** `nonevasive_split.py 14 --group grp_14_21.txt --k 8 --parity`, 256 cubes, split on classes of sizes 1, 13, 2, 2, 2, 2, 12, 12, about 40 minutes in 10-minute chunks.
- **Cubes 0–135: INFEASIBLE.**
- **Cubes 136–163:** every one tried hit its limit (200 s for 136–143, 45 s for the rest).
- **Cubes 164–255:** not run.
- **The hard region** is f = 1 on singletons with the fifth split class set to 1. Any counterexample under 2⁶:7 lies in cubes 136–255.
- **Ledger** `outputs/split_grp_14_21.txt_k8.ledger`. `mtn` §5b and `LONG_RUNS.md` updated with the continuation command.

### §137 Structure of the 2^{q−1}:q counterexamples (q = 3, 5): transversals and chirality

- **Enumeration.**
  - q = 3 (A₄): 4 counterexamples with f(∅) = 1. Enumeration complete.
  - q = 5 (2⁴:5): at least 54,816, from COUNT stopped at 500 s with status FEASIBLE.
- **Transversal mechanism.** The q-cycle congruence forces f to take exactly one of the two transversal classes (side parity 0 or 1), as with the pentagon under A₅. Confirmed on all 4 examples at q = 3 and 300 at q = 5. Consequence: the full C₂ ≀ C_q never carries a counterexample.
- **Ansatz tests,** via the new `nonevasive_search.py TIE=FILE` option and `rv_wreath_ties.py`:
  - f depending only on block counts: INFEASIBLE at q = 3 and 5.
  - f invariant under reversing the cyclic order: INFEASIBLE at q = 3 and 5, consistent with 2⁴:D₁₀ admitting none.
- **No closed-form construction for q = 7 yet.** Written up in `mtn` §5b.

### §138 Sensitivity explains the easy half of every split; more inconclusive runs

- **Lemma (trivial, but it explains the data).** D ≥ s, so a non-evasive f has no point sensitive to every coordinate. At ∅ and X, under a transitive group, this gives f(singleton) = f(∅) and f(co-singleton) = f(X).
  - Every split so far took the singleton and co-singleton classes as its first two split classes. The cubes violating this die in seconds; the real search is the quarter with f = 1 on singletons and 0 on co-singletons.
  - Degree 15, K = 10: cubes 512–767, which contain the four open ones. The K = 8 splits: cubes 128–191.
- **`SENS=1`** (new option on `nonevasive_search.py`): explicit no-fully-sensitive-point clauses for every class. No speed-up on digraphs at n = 4 (UNKNOWN at 244 s with and without).
- **`nonevasive_split.py --extra-fix`** adds fixed values to every cube (they are part of the ledger name).
  - Used for the WLOG transversal choice at q = 7, `--extra-fix 1093:1` (T₀ = {0..6}; an odd block flip normalises 2⁶:7 and swaps T₀, T₁).
  - Result: 136 cubes INFEASIBLE, and cubes 136–145 timed out at 60 s, the same hard region as without the fix. Ledger `outputs/split_grp_14_21.txt_k8_fix1093-1.ledger`.
- **Digraphs at n = 4 as groups on 12 arcs** (`outputs/groups/grp_arcs4_S4.txt`, `grp_arcs4_A4.txt`):
  - monolithic search UNKNOWN at 255 s (S₄) and 258 s (A₄);
  - S₄ split with K = 8: 134 INFEASIBLE, 134–139 UNKNOWN at 60 s. Ledger `outputs/split_grp_arcs4_S4.txt_k8.ledger`.
- **Written up** in `mtn` §5b.

### §139 `rv-mismatched-endpoints.md`, a consolidated note; splitter `--ends` and `--order`

- **New note `notes/rv-mismatched-endpoints.md`.** It collects the Rivest–Vuillemin material:
  - a status table by degree, plus the graph-shaped variants;
  - the known counterexamples (6, 10 complete, 12, composition);
  - the single congruence mechanism, with chirality, balance and sensitivity;
  - the open degrees 14, 15 and 21, with the 2^{q−1}:q guess;
  - the tools.
  - It states the regular-C_{3p} exclusion precisely (three orbits, p ≥ 5); the general many-orbit case is noted as not analysed.
- **`monotone-transitive-note.md` §5b.** The material after Illies's construction (A₄ at 6 through the higher-level counting) is replaced by a short summary pointing to the new note; the Illies analysis ("Why 3 and 4") stays. `small-numbers.md` and `chiral-graph-properties.md` now point to the new note for the moved material.
- **`nonevasive_split.py` options:**
  - `--ends` fixes f(singleton) = 1 and f(co-singleton) = 0, which the sensitivity bound forces under a transitive group, and leaves those classes out of the split.
  - `--order middle` splits on half-size classes instead of extreme ones.
  - Both are part of the ledger name.
- **Controls with `--ends`, K = 4:** A₄ found; 2⁴:5 found, with both orders; 2⁴:D₁₀ all INFEASIBLE.
- **Comparison on 2⁶:7, K = 6, --ends, --parity, 60 s cubes, about 4.5 min each:** extreme order gave 8 INFEASIBLE and 6 UNKNOWN; middle order gave 8 UNKNOWN and nothing settled. Extreme stays the default. `LONG_RUNS.md` recommends `--ends` for fresh runs.

### §140 G\*(22) and G\*(26): what the Smith congruence forces; the upper-bound search at 22 fails

- **`gstar_forced_faces.py p`** works on the translations Z_p × Z_p on two blocks of p (n = 2p), at budget 2p:
  - single forced 2-orbital faces;
  - all minimal feasible choices of 2-orbital face orbits;
  - **graph-closed** choices: faces whose orbital unions are isomorphic graphs must come together, since a property contains a face iff it contains its graph.
- **Results:**
  - p = 7: no graph-closed choice is feasible, consistent with the known Smith bound of 42.
  - p = 11: every feasible graph-closed choice contains C₁₁(1,2) and C₁₁(1,3), and none contains 2C₁₁.
  - p = 13: every one contains C₁₃(1,2) and C₁₃(1,3), and none contains C₁₃(1,5) or 2C₁₃.
- **`global_chi_forced.py circ` with the forced part C₁₁(1,2) ∪ C₁₁(1,3) at n = 22:**
  - infeasible at E = 9, 10, 11;
  - infeasible at E = 10 also with the optional C₁₁ + cross matching, or with the 22-cycle (new: explicit edge lists in CIRC, `E0-1,...`);
  - not a gcd obstruction: the gcd is 209 = 11·19, and it divides c₀ − 1;
  - E = 12 not tried.
- **Single-face Smith tests** at Z₁₉, Z₁₇, Z₁₃, Z₇ on 22 points force no face of 12 or more edges.
- **Conclusion:** G\*(22) ≥ 22 only. Recorded in `threshold-beyond-mu.md` §10; no change to the main documents, as requested.

### §141 G\*(22) at E = 12: undecided

- **`CIRC="11:1,2:1;11:1,3:1" global_chi_forced.py circ 22 12`:** the solver stopped without an answer after 420 s; the whole run took 8 min 19 s.
- **`global_chi_forced.py`** now takes SOLVER_SECONDS and WORKERS.
- **`LONG_RUNS.md`** has the continuation command.
- **`threshold-beyond-mu.md` §10** updated.

### §142 The four degree-15 cubes survive four hours; sub-splitting

- **User's laptop run.** Cubes 707, 711, 739 and 743 (K = 10, --parity, 4 jobs, 14,400 s limit) all ended UNKNOWN after 14,413 s. Ledger and log pushed in e729270.
- **`nonevasive_split.py --extra-fix`** now never splits on a class that is already fixed, so a cube's FIX string from a ledger can be passed to sub-split that cube. Long fix strings are hashed in the ledger name.
- **Cloud run on cube 707,** K = 6 (classes of sizes 3, 3, 3, 3, 3, 12), 120 s per sub-cube, 9 minutes: 7 INFEASIBLE, 7 UNKNOWN, 50 not run. Ledger `outputs/split_grp_15_26.txt_k10_cube707_k6.ledger`.
- **`LONG_RUNS.md`** has the loop for sub-splitting all four cubes. `rv-mismatched-endpoints.md` §4 updated.

### §143 Pass B on the degree-15 cubes: one more class separates fast from hard; a stale-STOP bug

- **Pass B:** inside each hard cube, fix the size-12 class 265720 to 0 and split on 8 more classes, with a 600 s cube limit. User's laptop runs, ledgers `outputs/split_grp_15_26.txt_k10_cube{707,711}_hard_k8.ledger`.
- **The deciding class.** Again a single class decides speed. With **size-12 class 620014 = 1**, every genuinely run sub-cube is INFEASIBLE in 20–30 s. With **620014 = 0**, sub-cubes time out at 600 s. None of the other seven split classes matters.
  - Cube 711, 196 of 256 sub-cubes run: 100 INFEASIBLE, all with 620014 = 1; 96 UNKNOWN, all with 620014 = 0.
  - Cube 707: the first pass (64 sub-cubes) shows the same pattern.
- **Bug in `nonevasive_split.py`, fixed.** An interrupted run touches `STOP` in its scratch directory so that running jobs end. If the driver is killed before removing it, the next run's jobs all see it and stop within 5 s.
  - That is what happened to cube 707's restart at 15:12. Its 132 UNKNOWN entries from then on took 22–38 s each and mean "stopped", not "hard". Among them are 12 sub-cubes with 620014 = 1 that would presumably have been INFEASIBLE.
  - The driver now removes a stale STOP at startup. Rerunning cube 707's Pass B retries all its UNKNOWNs.
- **So far, in every cube examined,** the sub-cubes left hard have f = 0 on both 265720 and 620014: two of the size-12 classes.

### §144 Degree 15, Pass B quick branch done: the four hard cubes behave identically

- **User's laptop run of Pass B** with 60 s limits (pushed in 471a188). All four cubes now look the same:
  - **Pass A** (K = 6): the 265720 = 1 branch is all 32 INFEASIBLE, except cube 707's #43, which was cut short and is still to retry. The 265720 = 0 branch has 2 INFEASIBLE and 30 UNKNOWN.
  - **Pass B** (K = 8 inside 265720 = 0): the 620014 = 1 branch is all **128 INFEASIBLE in every cube**. The 620014 = 0 branch has 8 INFEASIBLE and 120 UNKNOWN in every cube; in cube 707 the 8 are the sub-cubes with the size-3 classes 247, 253, 271 and 325 all equal to 1.
  - No OPTIMAL anywhere.
- **What remains of 3⁴:5** is the branch where both 265720 and 620014 are 0: 120 sub-cubes per cube, 480 in all, plus cube 707's Pass A #43.
- **Are the four cubes equivalent by symmetry? No.** N_{S₁₅}(T(15,26)) has order 9,720, index 24 (GAP; coset representatives in `outputs/groups/norm_15_26_mod_G.txt`). Every coset fixes each cube's assignment on the 10 split classes, so the normaliser does not relate them. Complement-and-negate (S ↦ X∖S, f ↦ 1 − f) does not either. Their identical behaviour is therefore not explained by symmetry. The cubes differ only on classes 244 and 2371801, which seem not to matter to hardness. Script: `split_cube_symmetry.py`.

### §145 Degree 15: the hard core is anti-self-duality; anti-self-dual f nearly excluded

- **Structure.** T(15,26) = 3⁴:5 is the sum-zero part of C₃ ≀ C₅ on 5 blocks of 3 (`describe_classes_15_26.py`).
  - The hard core's two size-12 classes are 265720 (3,3,2,2,2) and 620014 (3,2,3,2,2). Their complements lie in classes 13 and 31, which every open cube fixes to 1.
  - So the quick branches are where f agrees on a complementary pair, and the hard core is where f(Ā) = 1 − f(A) on both pairs.
- **A direct test of the anti-self-dual shape:** `SELFDUAL=plain` on 3⁴:5.
  - Monolithic: UNKNOWN at 534 s.
  - Split with --k 8 --ends, cubes at 60 s and then 240 s: **254 of 256 INFEASIBLE**. Cubes 199 and 227 time out at 240 s. Their K = 6 sub-splits at 60 s, partly run: 7 INFEASIBLE / 6 UNKNOWN and 9 / 4.
  - Ledgers `outputs/split_grp_15_26.txt_k8_ends_selfdual*.ledger`; `LONG_RUNS.md` has the continuation.
- **Caveat.** Anti-self-dual f is a special case. Excluding it does not settle 3⁴:5; it only removes the most natural shape.
- **Written up** in `rv-mismatched-endpoints.md` §4.

### §146 Testing a "fusion" criterion: it does not separate; minimal survivors carry examples at 6 and 10

- **The question (user).** Could a hidden theory, as Smith and Oliver theory does for the monotone problem, decide RV counterexamples without search?
- **Candidate criterion.** Some element of prime order has its fixed-set classes paired, the pair unfused by G.
- **Test** (`rv_element_congruences.py`). Each prime-order element's congruence alone, with f(∅) = 1 and f(X) = 0, for all 9 counting survivors at degrees 6 and 10. **Every one is satisfiable in every group**, including the 6 degree-10 groups shown by exact search to have no counterexample. So the criterion, taken element by element, has no separating power. What kills those groups is the interaction of several congruences with balance, beyond what the level-1 to level-4 counting captures.
- **Pattern recorded in `rv-mismatched-endpoints.md` §3.** At 6 and 10 the counterexample groups are exactly the minimal survivors. If that persists, degree 15 would have one, against the nilpotent-number analogy. The open 15 runs decide between the two guesses.

### §147 Parametric Hardy–Littlewood (PHL)

- **The question (user).** What is the natural "parametric Bateman–Horn" that subsumes every (BCG) variant without being overly generic?
- **Answer.** (PHL) is a Hardy–Littlewood representation hypothesis for affine-linear forms in one free variable and a target n. It has fixed coefficients and a fixed linear-length window, and comes in AL, AA and positivity-only forms. The new note is `parametric-hardy-littlewood.md`.
- **Literature, web-checked.**
  - Green–Tao, *Linear equations in primes*: (PHL) is their setting minus one free variable.
  - Friedlander–Granville I and III: uniformity failures need growing moduli or short intervals. (PHL) has neither, so these results do not refute it, though they do not support it either.
  - Goldbach exceptional-set results: Estermann, Montgomery–Vaughan, Pintz.
  - Xi, arXiv:1206.2148, and arXiv:2405.18576: almost-all Goldbach for well-distributed subsets of the primes, the closest published analogue of `bcp-to-floor.md`.
- **Moves.**
  - `arithmetic-of-density.md` §§3.5.1–3.5.2 are condensed, and their long form moved to the new note's §4.0.
  - §3.5.3 has a pointer to the new note.
  - The Friedlander–Granville sentence before (BH-SW) ⟹ (BCG-AA) is corrected: Friedlander–Granville does not refute the uniformity that (BCG-AL) needs.
  - A pre-existing dangling "§3.5.1's counts" is repointed to §§3.7–3.8.
- **`bcp-to-floor.md` §10.** The transfer principle, argued from §§4 and 9, with its two unrewritten steps named (§9b completion, §9c dilation).

### §148 PHL primitivity; LaTeX note synced

- **Primitivity.** `parametric-hardy-littlewood.md` §1 now declares gcd(a_i, b_i, c_i) = 1 explicitly.
  - It is implied in effect by the singular series: a non-primitive form makes 𝔖 vanish identically, and admits at most one prime value per n.
  - It is declared anyway, for clarity and to match Green–Tao.
  - It is distinguished from the joint mod-2/mod-3 obstructions, which primitivity does not exclude.
- **LaTeX note.** `mu-theta-n2-note-latex.md` gets the same (PHL) pointer as `mu-theta-n2-note.md`.

### §149 PHL: why higher degree is excluded

- `parametric-hardy-littlewood.md` §2 now explains the exclusion of higher degree.
  - The reason is scope and distance from proved results, not doubt about truth.
  - Friedlander–Granville concerns uniformity, not degree.
- §2 also adds the two-axis table: fixed vs parametric, linear vs higher degree.
- Two attributions are flagged as unchecked: Partitio III's polynomial conjectures, and the almost-all result for n = p + m².

### §150 PHL: what a parametric Bateman–Horn would need

`parametric-hardy-littlewood.md` §2 now sketches the degree ≥ 2 extension, "parametric Bateman–Horn". It keeps the same skeleton, with three changes:
- no fixed prime divisor, in place of primitivity;
- the window scales as a power of n;
- an irreducibility-at-n clause for global obstructions, which the singular series cannot detect (the square exception for n = p + m²).

The third change is the second reason linear is the natural stopping point.

### §151 Topological Tverberg comparison

`literature-findings.md` §29 is new. It covers:
- **The Tverberg facts, web-checked:** Frick, Blagojević–Frick–Ziegler, Avvakumov–Karasev–Skopenkov, and the Özaydin mechanism.
- **A three-way comparison:** RV mismatched endpoints (small counterexamples), topological Tverberg (large ones), and ARK (none known; RV-mismatched plus monotone).
- **Why ARK has more room:** Borsuk–Ulam-type theorems are essentially p-group-only, while Oliver's forced-fixed-point theorem covers a wider class. Choice of group plus additive orbit decomposition is where (BCG)/(PHL) number theory enters.

### §152 Four OpenAI papers checked

Added to `literature-findings.md` §24:
- **μ(p − 1) = 1 infinitely often** (Möbius μ, not μ\*) (family 011, unformalized). A parity result for shifted primes; not usable for (BCP), which needs Sophie Germain strength.
- **Ostmann's inverse Goldbach** (013, formalized). No bearing.
- **Positive density of gaps > C log p** (026). A one-line pointer added in `approach-rate-note.md`.
- **Friedgut–Kalai sharp thresholds** (186). Rechecked, not applicable.

### §153 Barrier sketch for tensor methods

`tensor-method-barrier-sketch.md` is new, disclaimed as non-expert.
- **Rigorous part:** a trivial indistinguishability lemma under the locality hypothesis (L).
- **The parity pair:** with GRH proved, λ-cancellation makes the pair indistinguishable at square-root precision for long intervals and small moduli.
- **What it blocks:** correlation lower bounds — twin primes, Goldbach, (BH-SW)/(BCG)/(PHL).
- **What it doesn't block:** RH/GRH, upper bounds, and Diophantine/height results.
- **Failure modes:** (L) unverified; Type II input would defeat it; tolerances; non-spectral steps.
- **Pointer** added in literature-findings §24.
