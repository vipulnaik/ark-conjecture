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
