# Session log 20 — a sixth fresh-eyes read of the arithmetic programme, and its fixes

*One sitting, 2026-12-21. A critical read, end to end, of `orbital-evasiveness-notes.md` (oen), `enumeration-proof.md` (ep) and `arithmetic-of-density.md` (aod), compared against `pending-checks.md` and `literature-findings.md`; quoted figures recomputed from `mu_table_ladder.csv` (921,265 rows, re-scored from every witness string); the Lean project built from scratch at the pinned toolchain; then a patch. Correctness in spirit first, in letter second. `check_doc_figures.py` reported 7 findings before and 6 after — the one removed is the Lean README's missing `IsoOrbitals` root; the other six are pre-existing scope reminders, one old-checkpoint figure in `burnside-ring-view.md` and a dangling reference in `tensor-method-barrier-sketch.md`, all outside this pass. No new check was added (§5).*

---

## 1. Substantive errors

- **Theorem 3.1's exact form (DUP block, oen §3 and ep Part 0) said Part E's groups have between-orbit orbitals of exactly sᵢsⱼ.** Part E's own two-classes box shows that two fused classes share the one diagonal rotation and meet in gcd(Fᵢ, Fⱼ) orbitals of sᵢsⱼ/gcd(Fᵢ, Fⱼ) (checked at n = 24: 54 against 108). The same unqualified sᵢsⱼ stood in ep G.3, in G.3a's row (c), and in oen §9.7's orbital count ("one orbital per pair of classes"). All four qualified; ep G.3a's S12 note, which called the gcd split "unverified", now points to the n = 24 check. No score moves (`PartEG.orbit_CC`: the class is never the minimum), and no measured orbital count moves (no winner in the table has two classes).
- **oen §11 item 1 and aod §6.2: "only p = 3 can compete".** The ceiling just derived, 1/(p+1)², is 1/9 at p = 2, *above* p = 3's 1/16, so the restriction to p = 3 did not follow, and the "standing check" omitted unfused p = 2. Restated: p ≥ 5 cannot reach the floor, while p = 2 (to 1/9) and p = 3 (to 1/16) can, but only with both block sizes powers of 2 or 3 — the §4.3 escapes — and above 1/25 every unequal-size shape is dominated by the merged class (`ladder-completeness.md` Proposition 1). The standing check now names p = 2 and p = 3; aod §7's Open Problem 1 paragraph likewise. The conclusion (none wins, 0 of 921,265) stands.
- **oen §7.4's table: the nontrivial-top row at n ≡ 2 (mod 4) read "fails for n ≤ 300 — computed; open beyond".** The text below the table proves the small-global row everywhere except n ≡ 2 (mod 240), n > 300 (checked to 10⁷), and says "by fact 6 so does the nontrivial-top rung". The cell now says that.
- **The covering list at δ₀ = 1/25 (oen §6, aod §§6.4, 6.6): "13 systems per parity", with F ≤ 16.** `lean/Prop1.lean` (`fusion_cap`, at the closed line) proves F ≤ 15 — cap_16(1) = 1/25 exactly, as `file-notes.md` records — so F = 16 is vacuous and the odd-n list has **12** systems; the even-n list is 13. aod's "two derivations of the same cut-off" sentence rewritten to say both are one loose; S11's F = 9 sits on the analogous boundary √9 + 2 = 5 and is flagged as unchecked (the odd-n list would then be 11). The covering statement was valid as written, only one system wider than the proved list.

## 2. Letter errors that changed the reading

- **oen §7.14, n = 7:** "the sum is ≡ 0 (mod 7) and at most 8 in absolute value, so it is 0" — a bound of 8 does not exclude ±7. The true range is [−4, 4] (f(∅) − f(K₇) ∈ {−1, 0, 1}, 3(b − a) ∈ {−3, 0, 3}), which does. Replaced.
- **oen Overview:** Theorem 2.3's bound was described as a max–min "over partitions of n into prime powers". B₀'s partitions have arbitrary parts, each valued through its largest prime-power divisor. Replaced.
- **aod §4's roadmap put S5 under fate (iii); §4.5's table gives it fate (ii).** The roadmap now gives both labels' reasons: S5 is fate (ii), counted in §4.3 because its effective set is of escape type.
- **ep E″'s e = 1 box:** "n ≥ √(2B) + r + max(√(2B), B/r) ≥ 3.54√B" — with the max the bound is 3√(2B) ≈ 4.24√B, not 3.54√B. The 3.54 is (2√2 + 1/√2) from using r_j ≥ B/r alone with r ≥ √(2B) kept. Rewritten accordingly; δ ≤ 0.16 and the conclusion stand.
- **oen §7.11** called "is the empty graph" and "is not K_n" "the two trivial ones", against §7.1 convention (iii) (trivial means K_n ∈ P). Now "the two certificate-evasive ones".
- **aod §3.7:** "S2 wherever ω(n) = 2 with both factors prime powers, which is 57.5% of winners below n = 400". Both halves were stale: §4.1's box retires ω(n) = 2 as the condition, and the share on the current table is 54.8% (165 of 301 rows below 400). Replaced.
- **aod §4.1's box** quoted pre-10⁶ figures ([6, 159,027]: seven ω(n) = 3 S2 winners; 15,255 of 51,882). Requoted over [6, 10⁶]: seven (unchanged); 98,870 of 288,726, matching §2.1.
- **`pending-checks.md` gap inventory:** "Owed for the limit-language headlines (a), (b)" was stale. Both are now aod §4.6 Theorem 4.6 and Lean `EssUpper`/`EssUpperAssembly`/`EscCount`. The paragraph became a ledger row, per standing rule 6. **`lean/README.md`**'s `EssLimits` row said the upper rows "wait on §12's owed items 1–2"; it now points to the three files below it. The same README's Lemma L row now lists `IsoOrbitals` (the checker's one Lean finding).
- **oen:** "since mid-session" (Overview) and "v4's winner at that n" (§11 item 1) dehistoricised.

## 3. Checked clean

*Against the ladder table, re-scored from every witness by the G.3 formulas in an independent script (`mu_bound` reproduced at all 921,265 rows, orbital sizes summing to C(n,2) at every row):*

- Census winner counts S2 / S3 / S5 / S7 at F = 2, 3, 4, 5, 6, 8; the thirds trends; S7 at F = 3 even (66,905, all at n ≡ 2, 8 (mod 12), all but 64 at a safe prime, 40.1% of those classes).
- The floor 175813/3804661 at n = 2759; the runner-up 2183; exactly two rows below 0.05; the 39-row δ ≤ 1/16 tail and its first ten members; the per-third and per-decade minima; aod §5's ten block minima, eight at n ≡ 23 and two at 11 (mod 24); 2639 at 0.05051; above 2759 the minimum is 0.05516 at 3239.
- Odd n below 1/9 (109,251 of 421,284; 108,471 at classes 5 and 11, 85% of each); below 1/12 (49,183 odd, one even); δ ≥ 1/4 at 7.65%; median δ 0.1713; two-part median 0.1707 and maximum < 1/4.
- η = 1 at 511,572 of 796,763 foreign-block winners; the cofactor (r − 1)/Q at most 12, attained at 288 rows, first at n = 221; 19,665 rows above their class δ₀; class 11's 7,950 of 52,038, median ratio 0.995, maximum 2.81×; the maximum fused-plus-foreign density 0.171573 at n = 999,685.
- §9.7's single-orbital minimum at 768,400 rows, and the other 152,865 always being one foreign block's cyclotomic classes; m₁ + m₂ median 0.343 and minimum 0.092.
- The S2 F-distribution of aod §2.1 (every entry); ω(n) = 2 at 288,726 rows, 98,870 of them with n/Q(n) > 25; n/Q(n) ≤ 25 at 28.4%; c mod 8 of the F = 2 cyclic-layer winners; the class-5 escape (2,250 rows: 828 / 38 / 13 / 5 on r = 39367 / 1459 / 487 / 163, and 1,366 via c a power of 3); the odd-n routes table (58,844 / 6,187 / 307,070); the 222,249 odd values with ω(n) ≥ 3, all two-part, median 0.1248.
- Theorem 2.2's counts (177 exact values below 1000; 108,709 of 140,364 at p₁ ≥ 5); the D(h) ≥ μ\* comparison against p²/4 (37,316 rows, all n = 2q with n − 1 not a prime power).
- Bipartiteness: B(3…7) = 1, −3, 16, −105, 841; χ at n = 10 = 1,062,436 with residues 0, 1, 1, 4 mod 2, 3, 5, 7; failure of the small-global congruence at every n in [3, 300], a single failing prime only at n = 4, 6, 8, 14; parity and mod-3 laws to n = 320; residue n ≡ 2 (mod 240) the only one uncovered by the nine primes.

*By hand:*

- Theorems 2.1–2.3, the B₀ worked contrast at 1460, the ΓL(1) counterexample and Part B's under-statement table, Lemma B′'s proof, Lemma C and its three witnesses, D1, D2 and D2q, Corollaries C′ (n ≥ 371) and D2′ (n ≥ 471).
- E.1–E.5 sub-case by sub-case, including the one-foreign-leftover window and the twelve exceptions; E.3's (27, 13) group; Cap, Cap′ and the repunit values; the Cunningham-chain sharpness ratios.
- F.1–F.4 constants (4.0006 at 1775; 4.24 and 4.65; D = 26.7 / 32 / 14.9); G.4; every G.3a orbital table and its built examples (including the six-orbital decomposition at 2759).
- §3.3's ceiling table rederived by congruences at all twelve classes; the admissible-d table; the B′ u-table; the window identity; the s(n) and smallest-F tables of oen §9.7.
- The metaproperty-ladder separation counts at n = 6 and for A₅ (every difference recomputed), fact 3's two groups, the n = 5, 7 and 11 endpoint arguments, and §7.12's duality lemma and both counterexamples' logic.
- `literature-findings.md` §§25–28 against oen §7.1 (Barmak–Minian, Lutz 2001/2002, the 60-vertex 11-dimensional complex): consistent.
- `pending-checks.md` carried none of §§1–2's findings.

## 4. Lean

Built from scratch at `leanprover/lean4:v4.36.0` with the pinned Mathlib (cache from `cache.mathlib.org`; toolchain from GitHub releases, as README's sandbox recipe says). **`lake build` completed successfully, 18,418 jobs, exit 0, no errors** (49 minutes wall-clock on two cores, in a scratch copy of the directory with the project's sources unchanged); the only warnings are Mathlib's module-system suggestion, which README says to expect. No `sorry`, `admit` or `axiom` in any source file. Statements read against the notes: `HypHuppert` (a faithful, slightly weaker form of "solvable primitive ⇒ prime-power degree", keyed on the chain's bottom prime), `OliverChain`, `muStar`, `muStar_le`, `Bsafe_le_mu`, `e6_mu`, `e5`/`e5_exceptions`, `thm21`/`thm22`, `muVT_eq`, `mu_ge_2759`, `prop1` (F ≤ 15, §1's fourth bullet), `cover_25_closed`, `ess_liminf_ge`, `ess_limsup_le'`. Each matches its prose, apart from the F ≤ 15 sharpening, which `file-notes.md` already records and the notes now quote.

## 5. `check_doc_figures.py`

Unchanged. Two of this pass's defects form a pattern the script could plausibly catch, and are recorded here rather than coded:

- a shape's **fate label** in aod §4 ((i) / (ii) / (iii)) disagreeing between the roadmap and §4.5's table;
- a **status cell** in a table ("computed; open beyond") weaker than a "proved" claim in the paragraph beneath it.

Both are prose-level and would need care to avoid false positives.

## 6. Skipped for effort budget

- `literature-findings.md` was read for §§25–29 and skimmed by heading elsewhere, not end to end.
- Script-level reruns were not repeated. Everything in §3 is recomputed from the table, not by rerunning the producing scripts (`converse_check.py`, `validate_table_v3.py`, `orbital_counts.py`, `count_check.py`, `ceiling_rederive.py`).
- In Lean, the headline statements were read, not every lemma.
- The k = 3, chiral, directed and monotone-transitive cross-references were followed only where a main-document claim depended on them.
- The satellite notes are next (Vipul's order: `threshold-beyond-mu.md`, then `three-uniform-note.md` and `general-k-note.md`, then the rest).

## Part II — satellite pass

### 7. Fixes

**`threshold-beyond-mu.md`**
- Opening: a stray paragraph break had left a fragment ("with ARK at n being …"). Rejoined it as one sentence.
- Map diagram, §6 prose and §7.2's §6 item: G\* < μ\* is listed at 12, 15, 18, 21, not only 12 and 18 (G\*(15) = 7 < 30, G\*(21) = 14 < 63). The list of n where G\* ≤ μ\* now includes 15 and 21 as well.
- §7.2 on `ladder-completeness.md` Prop 1: "13 and 13" changed to "12 (odd n) and 13 (even n)", matching session Part I's aod §6.4 fix.
- §6.5 Lemma R corollary: the room condition now states χ(L) ≡ 1 (mod k), which the move-by-k argument needs.
- §8.4: the odd-permutation claim for Γ̂ now names its hypothesis: the 2-homogeneous block meets every other block only in complete bipartite cross classes. As first written, it claimed this for any 2-homogeneous constituent.

**`three-uniform-note.md`**
- **Substantive (it changes the reading).** Three places said that F = 4 sets the class-11 ceiling "at both arities" (S7 row of §4.2, §5.6's head note, §5.7's F = 4 paragraph). §5.7's own obstruction box shows something different at k = 3: F = 2 at d = 12 sets class 11, and F = 4 at d = 2 sets class 7. All three places now say this.
- §5.7: the mod-3 penalty "costs between 12% and 19%" was recomputed from the table as 15%–22% (e.g. 0.06699/0.08579 is a 22% loss).
- §10 item 5: a stale sentence presented class 0 as "not obviously an obstruction". It is now framed as the original question, with the mod-3 answer added.

**`general-k-note.md`**
- Status row: removed a duplicated "At k ≥ 4 it is open".
- §1 Lean parenthetical: the orbit bound used the symbol "q" for the field size, which clashes with the top prime. Changed it to c.

### 8. Checked clean (satellite pass)
- threshold-beyond-mu §§6.5–10. Checked: Lemma G/Theorem G statements and proofs; the factorisations of the 18 open k; the cell table of §8.3 (k = d) and the 1/9 cell; the witness orbit sizes 21/39/42/156/91; the §9.1 cost-table cross-references (2,433/3,410, 2,385, 488, 977); §10's arithmetic (G\*(22) gcd remark not recomputed).
- three-uniform-note, recomputed:
  - the 104-triple formula statements;
  - the S1 Galois table (2048, 8192 rows and δ₃);
  - §5.4's four two-part rows and the n²/4 ceilings;
  - §5.7's table, all twelve β₃ and share entries, and the tie pairs;
  - the box's 1/18 and (2 − √3)/8;
  - §6.2's seven r-rows and the n = 133 alternatives (1081, 888, 798, 202);
  - the census δ₃ figures (S2–S7);
  - the §10 small-n lower bounds at prime n;
  - the order-bound degrees (16: 960 vs 560; 64 fails).
- general-k-note, recomputed:
  - the J0a′ comparator ties (200, 784, 4840, 93104);
  - the p = 2 counterexample table (all eight entries);
  - the a = 21 order count (log₂ 15.8 vs 19);
  - the component-count inequalities;
  - c = 16, k = 4 (4 and 20) and c = 13, k = 5 (39, 39);
  - the k = 4, c = 32 partitions (5×248 + 35×992 = 1240 + 7×4960 = 35,960);
  - the foreign θ_k values at k = 4, 5;
  - the obstructed classes listed in §4, against three-uniform's box.
- check_doc_figures: still 6 findings, all pre-existing. No new mechanical pattern was found; the "at both arities" contradiction is cross-section prose and not checkable by regex.

### 9. Skipped for effort budget (satellite pass)
- All remaining satellite notes (directed/chiral, burnside-ring-view, ladder-completeness, bcp-to-floor, solvable-relaxation, monotone-transitive, small-*, tensor-method, etc.): not read this session.
- three-uniform-note: no rerun of `mu3_menu.py` or `ceiling_rederive3.py`; the 0.1% attainment figures are taken as recorded.
- threshold-beyond-mu: scripts not rerun (core_gluing_check, room_check, dir_chiral_witness, the gap-row closures).
- general-k-note: the J0a′ enumeration scripts not rerun; the Suprunenko structure citations not checked against source.

## Part III — satellite pass, continued

### 10. Fixes
**`bcp-to-floor.md`**
- §4.2 bookkeeping: "below the threshold x/(log x)³ once A ≥ 5B + 1" is now "A > 5B + 1". At equality the error is exactly x(log x)^{−3}, which does not clear a threshold of that size.
- §10: two cross-references to "the dilation lemma (§9c)" and "Vinogradov's estimate (§9c)" now point to §9a. §9c is the sieve claim.

### 11. Checked clean
- **`ladder-completeness.md`, in full:**
  - Proposition 1's arithmetic: share > 1/5, η > 9/25, the q ≥ 37 argument (0.028, 0.025), η > 4/25;
  - Proposition 2's suprema (1/9 at y₁ = 1/3, 1/16 at x = y₁ = 1/4, 7/66);
  - the pair (1459, 2917) at n = 4376, and the three-part table margins (0.023, 0.0093, 0.171, 0.129);
  - the 10⁴ crossover;
  - the chain-pair exponents e = 1, 2, 6 (recomputed to e ≤ 12);
  - the F = 13–15 caps, and 163841 = 5·2¹⁵ + 1.
- **`bcp-to-floor.md`:**
  - all nine δ(k, d) values and the k ↔ d/2 symmetry with the (3,2)/(1,6) tie;
  - the cross-term check √(2dk) ≥ 1;
  - the minor-arc and major-arc exponent bookkeeping;
  - §7's 0.96² figures (0.04655/0.05051, 0.06617, 0.06794/0.07180);
  - the ℓ ≥ 5 product 0.7216 (recomputed);
  - the 2-adic support j ≤ 3 and the m/φ(m) ≍ log log log x step.
- **`directed-graph-properties.md`:**
  - every cell of the §3 table and its ratios;
  - cap₁(1/6) = (7 − 2√6)/25 and cap₂(1/12) = 0.0420;
  - the mod-4 pins;
  - the rank sequences at n = 3, 4, and 2⁴⁵ ≈ 3.5 × 10¹³;
  - the 27 oriented sets at n = 3, and 42 oriented graphs on 4 vertices;
  - μ\*_dir = 2μ\* at 6, 10, 12, 14, 15.
- **`chiral-graph-properties.md`:**
  - the sign rules (M), (F2) and the full-twist simplification;
  - the half-orbital lists at c = 5, 13, 17, 29 and the single orbitals at 7–31;
  - ζ·Frob at c = 25 (order 8, three 8-cycles, odd);
  - the Zolotarev deduction and the rescued/not-rescued lists;
  - the fused-class orbital lists;
  - cap_F(η; ε) re-derived; the 0.686/0.754 factors; cap₂(1; ½) = 1/9;
  - the pentagon congruence and the 512 = 2⁹ count.
- **`solvable-relaxation.md`:**
  - the §4 ratio table; 5.83 = 1/(3 − 2√2);
  - all eight best-balanced prime rows of §3½ (sums and δ);
  - 1296/2593 = 0.49981;
  - the 700 = 18,048 − 17,348 difference; the 2.39 and 1.80 factors.
- **`mu-theta-n2-note.md`:**
  - the admissible-d table, all twelve classes re-derived from the mod-4 and mod-3 rules;
  - S ≥ 2.858249 with C₀ = 0.635166 (recomputed);
  - the 1/300 corner minimum and 1/150;
  - both verification groups (|Γ| = 420, 306,130, and the orbital lists);
  - 175813/3804661 = 0.0462 and the factor 16;
  - every key figure matches in `mu-theta-n2-note-latex.md`.

### 12. Skipped for effort budget, or left open
- **`chiral-graph-properties.md` §5, not resolved.** At n ≡ 2, 8 the undirected ceiling is also attained by the F = 3 fused shape. By (F2) an odd-F entangled generator at full twist and odd c is an *odd* permutation. So the claim that only the F = 1 rows are exposed may not hold for the F = 3 row; another generator choice might repair it. I didn't settle this and left the text unchanged.
- **Not read:**
  - burnside-ring-view, small-numbers, small-degree-computation and small-degree-verification;
  - monotone-transitive-note, shparlinski-constants, parametric-hardy-littlewood;
  - fusion-count-ceilings, three-part-family-split, johnson-presentations, restriction-game;
  - note-to-framework-bridge, rv-mismatched-endpoints, claude-understanding-of-project-plan;
  - hardness-of-evasiveness, conjecture-p-proof, approach-rate-note, verification-lessons;
  - a18-resolution, shape-counting, tensor-method-barrier-sketch, t5-resolution;
  - entangled-generator-finding, groupprops-lean-thread.
- **Not rerun:** the scripts behind the notes read in this part (offmenu_scan, bcp_floor_e2e, solvable_relaxation, the directed and chiral enumerations). Their figures are taken as recorded.

## Part IV — satellite pass, continued

### 13. Fixes
- **`note-to-framework-bridge.md` §2:** "13 systems per parity … F ≤ 16 (eight systems)" is now 12 at odd n and 13 at even n, with F ≤ 15. That is seven F-systems at odd n and eight at even n, as in Part I's aod §6.4 and oen §6 fixes.
- **`shape-counting.md` §§1, 2:** the same "13 systems per parity" changed to 12 and 13, twice.
- **`hardness-of-evasiveness.md` §2a, the n = 30 row:** "the rest exceed 3n − 6 = 84" was false for the antipodal orbital of 75 < 84. It now says that orbital is three K₅,₅ and contains K₃,₃; the two 150s exceed 84.
- **`conjecture-p-proof.md` §3:** the exceptions to "socle of a 2-homogeneous non-affine group is 2-transitive" now list both of Kantor's non-affine cases, PSL(2,8) on 28 and PSL(2,32) on 496 (the latter was missing). Both socles are primitive, so the lemma is unaffected.
- **`approach-rate-note.md` §4b:** the Exp(1) spread between the 10th and 90th percentiles is a factor of about 22 (0.105 against 2.303), not 10. The conclusion (log³ untestable) is unchanged.
- **`t5-resolution.md` summary:** the domination threshold "n ≥ 763" was stale (older floor 0.02516). At the ladder floor it is n ≥ 371, which §3 of the same note already says.
- **`a18-resolution.md` §5 item 3:** the stale "n ≥ 1582" is now 471, matching the banner and §3.
- **`parametric-hardy-littlewood.md` §5:** the same §9c → §9a dilation-lemma cross-reference fix as in `bcp-to-floor.md` §10, twice.

### 14. Checked clean
- **`shape-counting.md`:** the §1 enumeration recomputed from the stated criterion. N = 24, 65, 83, 112, 164; N_foreign = 9, 25, 30, 42, 66; strict counts 17, 53, 145. All match.
- **`fusion-count-ceilings.md`** (archived): the cap_F(1) table F = 1–16 in closed form; cap₂(1/12) = (7 − 2√6)/50; the 676 > 675 comparison.
- **`three-part-family-split.md`** (archived): the banner's cap_B/cap_C table.
- **`note-to-framework-bridge.md`:**
  - both balance-point tables (note's family and framework);
  - the n = 17 group (|Γ| = 2100, orbitals);
  - the 1/300, 1/48, ≈1/20 and ≈1/30 corner/equal/optimum values;
  - "only n = 2759 and 2183 below 0.05", confirmed against `mu_table_ladder.csv`.
- **`rv-mismatched-endpoints.md`:** the 32-set A₄ family and its signed count; the C_{3p} congruence argument; the transitive-group counts per degree.
- **`hardness-of-evasiveness.md`:** the six n with μ\* ≤ 3n − 6 (checked against the table); every orbital list sums to C(n, 2).
- **`conjecture-p-proof.md`:** Lemma 1's arithmetic; the TW bound's k ≥ 6, rank-1 orders and 4^{k−3} ≥ 2k step. The O'Nan–Scott and Li–Xia steps were read, not checked against the sources.
- **`approach-rate-note.md`:**
  - the slopes 1.0718 and 1.2376 and the constant 1.7410;
  - the decade counts summing to 40,752;
  - 44,089/63,672 and 40,488/40,752;
  - ln N = 10.39;
  - the log³ ratios 1.44 and 3.4.
- **`a18-resolution.md`:** |Γ| = 5440, the 170/680/2720 orbitals, 471 recomputed.
- **`t5-resolution.md`:** 371 and 763 recomputed.
- **`entangled-generator-finding.md`:** all three orbital lists sum to C(n, 2); ord₄₇(4) = 23.
- **`monotone-transitive-note.md`:**
  - Illies's 56 sets and their parity;
  - the a × b parity equation;
  - the |G| = 12 design equation;
  - the hypertree inequality;
  - Lutz's f-vector χ = 1 and nerve sum 21 − 110 + 120 − 30;
  - the PSL(2,7) involution complex (f-vector, edge multiplicity 2, Betti numbers);
  - the per-vertex formula at A₅ (−165);
  - the Heawood nerve;
  - every search-table total and percentage.
- **`parametric-hardy-littlewood.md`:** the §3 table against aod's ceiling cells.
- **Read, no numeric content:** `verification-lessons.md`, `tensor-method-barrier-sketch.md`, `groupprops-lean-thread.md`.

### 15. The chirality question from Part III, analysed (no edit made)
At n ≡ 2, 8 (mod 12) the F = 3 fused shape co-attains the ceiling.
- **The generator is odd.** With F = 3 and full twist, the entangled generator has one 3-cycle and one cycle of length 3(c − 1), which is even. So z is odd.
- **The best even replacement.** It is z², which still rotates the blocks transitively, but z⁶ is only the square twist. The fused class is then whole at c ≡ 3 (mod 4) and split in two at c ≡ 1 (mod 4).
- **Nothing in the configuration compensates.** The foreign twist at η = 1 has odd order (q odd) and so is even.
- **Effect on the note's conclusion.** The F = 3 row pays ε = ½ exactly where the F = 1 row does (c = p^a, p ≡ 1 mod 4), and the same supply condition c ≡ 3 (mod 4) avoids it. So the chiral ceiling table is unchanged. But `chiral-graph-properties.md` §5's "that applies only to the F = 1 rows" should also name the F = 3 co-winner at classes 2, 8.
- **Left for Vipul to decide.** The note's text is unchanged.

### 16. Skipped for effort budget
- **Not read:** burnside-ring-view, small-numbers, small-degree-computation, small-degree-verification, shparlinski-constants, restriction-game, johnson-presentations, claude-understanding-of-project-plan. `mu-theta-n2-note-latex.md` was checked by key figures only.
- **check_doc_figures:** not extended. The new patterns (a stale threshold after a floor change; a stale cross-reference) are not regex-checkable without false positives.

## Part V — the notes skipped in Part IV

### 17. Fixes
- **`burnside-ring-view.md`, §7.10 table and §7.11 ledger:** "AGL(1, 8) is 3-transitive and Oliver" is false. |AGL(1, 8)| = 56 < 8·7·6, and `three-uniform-note.md` §3.1 makes exactly this point. Changed to "3-homogeneous (not 3-transitive)" in both places. The conclusion, a single orbit on triples, is unchanged.
- **`small-numbers.md` §4, n = 10:** the 2p and 3p arc failures are in `dir` §6a, not §5b.
- **`small-degree-computation.md` §10 item 2 and `small-degree-verification.md` §11:** "a `--maxt 6` cut is 125 conditions" is the pre-retagging count. On the current file it is 128, as both notes' own `--maxt` tables say.

### 18. Checked clean
- **`shparlinski-constants.md`:**
  - (A/8)^{1+α}/2 = 0.0153;
  - the sub-linear cap x/(2√2(log x)^{3/2}): x/411 at 10¹², x/1624 at 10³⁰;
  - the 933·x requirement;
  - (log x)³ ≈ 2.1 × 10⁴;
  - D(δ₀) = 26.7 against the crude 43; 627 ≈ 630 against 700;
  - the n = 10 cross-check (50 > 22).
- **`small-numbers.md`:** every per-n table cross-checked against its source notes. This covers the graph μ\* and M\*_OCR values, the chiral and directed values and their ᵘ upper bounds, 3U μ\* at 6–19, the 34/50/98 field-family μ\*, the degree-15 counting (86 of 104 ruled out) and the higher-rung table at n = 6.
- **`burnside-ring-view.md`:**
  - every orbital list in §§4–5 sums to C(n, 2);
  - the 2p Theorem's union sizes and the p = 7, 11 core orders;
  - the c = 27 orbitals and μ\*(54) = 702;
  - the face bound j ≤ (p − 3)/4;
  - the list of p ≡ 3 (mod 4) below 127, and 339 such primes below 5000 (recomputed);
  - the 3p excess and J at p = 61;
  - 667 primes;
  - μ\*(33) = 165;
  - χ − 1 = 2³·3²·5·7·31·587, with gcd 2520 and quotient 1440;
  - the n = 18 hand proof's orbital arithmetic;
  - the ⌊n²/4⌋ odd-n figures.
- **`small-degree-computation.md`:**
  - χ = 1 − S;
  - the census sums (7,115 and its p-group split; 967 by stage);
  - 9,238 dropped;
  - 436 = 320 + 116;
  - the stage-3 throughput and both projections (22 days, ~39 h);
  - the §8.2a cost model, every cell recomputed (14.9/7.5/3.7 h VF2, 1.3 and 4.4 h closure, 207 h single-threaded, 21 h and 70 h at batch 128);
  - the `--maxt` percentages;
  - −1,215 = −5·3⁵;
  - χ = 15,183,001.
- **`small-degree-verification.md`:**
  - the n = 10 and n = 12 `--maxt` tables (row sums);
  - the n = 10 census 967 = 95 + 159 + 14 + 699 and the 268 Oliver groups;
  - 16,128/17,356 = 93%;
  - the seed table's depth shares, the 28-step spread and the 119–147 offset.
- **`restriction-game.md`:**
  - Lemma 2's brute-force maxima;
  - 8n²/25 at p = 2n/5;
  - the equal-parts escape values and the k = 4 class count (6);
  - the order-320 group's orbits;
  - the matching-descent m-list against the C_d condition (m = 7, 11, 19, 23, 47 admissible; 13, 29, 31 not);
  - 1 − 1/(n − 1).
- **`johnson-presentations.md`:**
  - the Reed–Solomon orders against the witnesses (294/6,174; 1,210/8,052,550; 2,028/79,092);
  - the F-and-layer table at n = 510,510 (30,030, 19,098 and 714; log₁₀ 36,950, 27,253 and 2,038);
  - the BBKN orbital ratios 3.10 and 4.00;
  - 4 − log 32/log 10⁵ ≈ 3.7.
- **`claude-understanding-of-project-plan.md`:** the Q(n) ≥ log n worst ratio 1.016 at 360,360. The note is a dated planning record, so its status claims were read as history, not rechecked.
- **`mu-theta-n2-note-latex.md`:** key figures only (Part III).

### 19. Satellite pass complete
Every note in `notes/` outside `archive/` has now had at least one critical read this session, except that the LaTeX twin got a key-figure check only. Still not done:
- the scripts behind the satellite notes were not rerun;
- citations were not checked against their sources;
- the chirality question of §15 is left for Vipul.

## Part VI — investigation items from `pending-checks.md`

*Only items that need thought, a short computation or a literature check. The long runs and the GAP-only reruns were left alone.*

### 20. Done, recorded in `pending-checks.md`
- **A49 item 1 (second reading of §3's Proposition): done.**
  - The proof holds as written. Faces of Δ_P^Γ below M are unions of block orbitals only, so the multiplier extended by the identity needs to preserve only those; no normality of Γ is used.
  - The k-table for k = 2–7 was recomputed with fresh code (`/tmp/cyc.py`: orbit-closed down-sets of proper nonempty faces). Complex counts 2/3/6/9/42/99, every χ set and every q column match.
  - Still owed: reading `cyclic_chi_values.py` itself, and the k = 8–13 solver verdicts.
- **T4, Jones–Zvonkin:** recorded that the per-family local check is already done for the ceiling-setting systems (`bcp-to-floor.md` §3, §9b; `mu-theta-n2-note.md` §2). The remainder is the prime-power-block families, which set no ceiling.
- **T6 sub-bullet: closed.** The framework's own class-11 optimum is already strict: the transpose (6, 4) is F = 6 at η = 1/2, which caps at (2 − √3)/4 < 7 − 4√3. The tie is among the runners-up only.
- **A45 (1), one literature search:** the hereditary/monotone-property literature counts graphs inside a property, not properties as down-sets. Still open.
- **New item A52:** the chiral F = 3 question from §15, filed with the analysis and what is owed.

### 21. Looked at and not doable here
- **A51's n = 10 condition-table requote:** needs `groups_out_10*.txt` (not committed) and pynauty (not installed).
- **T1, T3:** need a human reader by design.
- **T4, Skorobogatov–Sofos and the endpoint sumset search:** research-scale, not a quick check.
- **T5a, T8 (1), A21, A24, A25, A34–A48:** either already answered as far as thought alone takes them, or they need runs or new code.

### 22. A46 rechecked by clone (2026-12-22)
Sparse clone of github.com/openai/math at `25d68c071` (2026-12-19): there is no `lean/docs/011.md` or `029.md` among its 64 family pages, and nothing on p − 1 or shifted primes in `lean/formalization.yaml`. So the PD(1) row stays conditional and unformalized. A46's last-checked line is updated.

## Part VII — tooling

### 23. `check_doc_figures.py` pass 14, DERIVED CONSTANTS
Recomputes four kinds of constant from first principles and checks every quotation of them:
- **D1:** domination thresholds from the table floor (fused-outside n^{3/2}/2 → 471; sharing n·log₂n → 371).
- **D2:** system counts above 1/25 from the strict fusion bound (F ≤ 15 → 12 at odd n, 13 at even n).
- **D3:** decimals beside ten closed forms.
- **D4:** a tripwire for "AGL(1, 8) is 3-transitive".

It reads live notes and archived ones; session logs stay out by charter. On the current tree it is clean, and the total stays at 6 findings, all pre-existing. Two controls:
- Run on the HEAD versions of the affected notes, it reports exactly the 8 drifts fixed by hand this session: 1582, 763, four system-count sites and two 3-transitive sites.
- A planted wrong decimal (7 − 4√3 ≈ 0.0745) is caught.

### 24. `scripts/independent_checks.py`
68 assertions, standard library only, under a second. They cover the recomputations made during this audit that previously lived only in scratch files. Added to R1 as step 9, and both tools are described under R1's "what to read off each".

## Part VIII — Lean toolchain bump, v4.36.0 → v4.37.0 (second patch, on top of Parts I–VII)

### 25. The bump
`lean-toolchain` and the lakefile `rev` were moved to `v4.37.0`. `lake update mathlib` re-pinned the manifest: Mathlib is at `b19a33d` (tag `v4.37.0`), with its dependencies re-resolved, and the prebuilt cache downloaded in full (9,211 files). The core toolchain came from GitHub releases, as in the README's sandbox recipe.

### 26. What broke, and the fixes
Eleven errors in the first build, then more in files that build had not reached. All of it is name drift, in three kinds:
- **`Sym2.ind`'s case label changed from `h` to `mk`:** 25 sites in 16 files. Each is the line straight after `induction … using Sym2.ind with`; I changed only those lines, not other `| h` alternatives.
- **Mathlib's Finset-valued `Equiv.Perm.support` is now `supportFinset`,** and `mem_support` is deprecated in favour of `mem_supportFinset_iff`. Two lines in `LemmaB.lean`.
- **`List.filterMap_congr` gained a leading `l = l'` argument,** now passed as `apply List.filterMap_congr rfl`. Two sites in `E6.lean`.

The diff to `.lean` files is 29 lines in 18 files. Every changed line is a case label, a lemma name or an added `rfl`. No `theorem`, `def`, `structure` or hypothesis line changed, so no statement checked against the text in Part I has moved.

### 27. Checked clean
- The full build succeeds: "Build completed successfully (18,615 jobs)". The count was 18,418 at v4.36.0; the difference is Mathlib's own growth.
- No `declaration uses 'sorry'` anywhere in the build logs, and no `sorry`, `admit` or `axiom` outside comments.
- `check_doc_figures.py` PASS 13 (Lean): ok, with 84 lakefile roots matching. The full checker run is unchanged at 6 pre-existing findings.
- The remaining warnings are deprecations, not errors: `csSup_empty`, `Finset/Set.nonempty_iff_ne_empty` and `Finsupp.add_apply`, in 7 files. They are listed in `lean/README.md` and left alone, since each becomes an error only when Mathlib removes the old name. Beyond those, only the module-system suggestion appears.
- **Mathlib-coverage recheck** (`file-notes.md`, required on a bump). Socle and minimal-normal-subgroup theory, "solvable primitive ⇒ affine" and normalisers of `zpowers` are still absent. Uniqueness of subgroups of a given order in a cyclic group **is** available, as `IsCyclic.subgroup_eq_iff_card_eq`, and was already present at v4.36.0. That is recorded as a candidate swap and deliberately not done here.

### 28. Operational note
In the cold build, `Phase3Check` was killed by the out-of-memory killer (exit 137) twice while running alongside another heavy file on this 8 GB container. Built alone, it takes about 1.5 minutes; `lake build` then completes. This is now in the README. Also: `leancheck.sh` did not finish within the 10-minute tool limit here, so the per-file pass rests on the `lake build` logs instead.

### 29. Docs touched
`lean/README.md`: the pins, the sandbox recipe, a memory note, the job count and the deprecation list. `lean/file-notes.md`: the coverage recheck. `lean/formalisation-rationale.md`: the lemma-name lesson, now earned four times.

## Part IX — `scripts/LONG_RUNS.md` reviewed against the ledgers (third patch, on top of Parts I–VIII)

### 30. Fixed
- **Pass B would reproduce UNKNOWN.** All 480 open sub-cubes (120 per hard cube) are in the 620014 = 0 branch, and 184 earlier rows timed out at exactly 600 s. So the documented `--cube-seconds 600` rerun would most likely waste about 80 CPU-hours. I added a decision box offering two options, Pass C (fix `620014:0` and split further) or a long limit; the choice is left to the user.
- **The ledger state is now stated.** The open sub-cubes' latest rows stopped at 73–104 s (a run cut short on 2026-12-11), not at the limit. The "rerun cube 707 first" instruction is retired: the STOP fix is in, and 707 matches the other three.
- **Degree 14's status was overstated.** The ledger reaches cube 163, with 28 open and the remainder of 136–255 not yet tried. The `fix1093-1` ledger is now documented, from session log 19 §138.
- **The digraph n = 4 split ledger** (`split_grp_arcs4_S4.txt_k8.ledger`, 6 open) is now documented, with a **reconstructed** resume command and a warning that it is reconstructed.
- **Added:** a scope line, laptop notes (`caffeinate -i`; /tmp caches; how to read an append-only ledger; cut-short versus timed-out), a suggested order, and an "Other long runs" section pointing to the n = 10 CSP, the 10⁶ table runs, A51's GAP reruns and R1.

### 31. Checked clean
- Every script and group file named exists.
- The 15/26 K = 10 ledger: 1,020/1,024, with exactly cubes 707, 711, 739 and 743 open.
- The self-dual ledger: 254/256, with exactly 199 and 227 open.
- Pass A: 127/128, with the exception being cube 707's #43.
- The ledger and log names match `outputs/`.
- The stale-STOP fix is present.
- The flags used exist in the argument parsers: `--extra-fix`, `--ends`, `--order`, `--k`, `--jobs`, `--cube-seconds`, `--ledger`, `--parity`, `--arcs`, `--chiral`, `SELFDUAL`, and `circ` mode in `global_chi_forced.py`.

### 32. Not checked
- No command was run.
- The G\*(22) section's claims (E ≤ 11 infeasible; UNKNOWN at 420 s).
- Whether the 14/21 runs used `--parity`; the ledger names do not record it.

## Part X — the PD(1) paper, its reception and Bhargava (fourth patch, on top of HEAD `7c431fd`)

### 33. Read
- **The OpenAI PD(1) paper** (clone of openai/math):
  - §1, the proof map, and the statements of Thms 3.1, 6.1 and 7.1.
  - §7 in full, checked against the hypotheses of 3.1 and 6.1: consistent everywhere, with the error terms recomputed.
  - §8's factorial-measure part.
  - §3's Cauchy reduction.
  - The structure of the minor and major arcs: the minor arcs need only |α| ≤ 1, the major arcs only Siegel–Walfisz.
  - §6's imported graph inputs (from S).
  - **Not read:** §§4–5 (the memory identity and the moment bound), the rest of §6, S, Appendix 9, and §8's size-biased sampling.
- **Reception:** Lichtman (arXiv:2611.28392) and Hughes (arXiv:2612.15815), via fetched summaries. Both build on the determinant framework, neither referees the paper, and neither touches Thm 6.1 or S.
- **Bhargava, Hexagon 2610.00228v1** (PDF and TeX supplied by the user; the site is not reachable from the sandbox), read in full. Eq. (33)–(34) give positive relative density for p − 1 = crQ with r ≤ x^ε and Q > x^{0.9}, in a fixed class. Its only non-classical input is Prop. 3, from the OpenAI Artin paper's §10. That paper's citation list was checked: its Type II input is PD Thm 3.1; S is cited only for elementary lemmas, with proofs included.
- **Lean landscape:** Mathlib v4.37 has no Siegel–Walfisz, Bombieri–Vinogradov, large sieve, Brun–Titchmarsh or Dickman function. OpenAI's tree has large analytic infrastructure of its own.

### 34. Edits
- `arithmetic-of-density.md` §3.6:
  - a new conditional row (Bhargava's count; every θ < 1 at positive density, on PD Thm 3.1 only);
  - the "superseded footnote" rewritten as the Artin-route paragraph, with its dependency chain;
  - a 2026-12-22 status line on the PD paragraph.
- `literature-findings.md` entry 24:
  - the family 029 line is marked as superseded in strength;
  - a new bullet records our reading, the reception, and the inference about Lean;
  - the entry-2 and entry-21 cross-references now mention the narrower route.
- `pending-checks.md`: new item A53, with a row in the owed table.
- `scripts/check_doc_figures.py`: OpenAI, Bhargava, Hughes, Cureton and Thorner added to `EXTERNAL_ATTR`, so that their numbering (for example OpenAI's Lemma 10.2) is not reported as dangling.

### 34a. The barrier to (BCP), recorded
In answer to whether the method reaches (BCP) or (BH-SW): it does not, for structural reasons. The marks must divide the cofactor (cofactor ≳ exp(K·L^{0.1})), so the marking weight vanishes on the bounded-cofactor set; moving the marks to Q − 1 breaks the selector's band-invariance; positivity needs the summed cofactor family; and (BH-SW) needs exact densities, not a lower bound. Added to `arithmetic-of-density.md` §3.6 (after the Artin-route paragraph) and as `literature-findings.md` entry 21, item 3, scoped to the method as it stands.

### 34b. Weight of the Bhargava preprint (from the user)
Hexagon's metadata marks it "Human understanding: some parts", with mixed human and AI text. Both notes now say it is not evidence that the author checked or endorses the method: it is a Lean-checked deduction from Thm 3.1, and a modest update, not an independent confirmation.

### 35. Not checked
- Whether Shparlinski's Thm 2 consumes Bhargava's form exactly (A53.1).
- The OpenAI Artin paper's proofs.
- Bhargava's Lean development (not in the archive).
- The full texts of Lichtman and Hughes; only fetched summaries were read.

## Part XI — `tensor-method-barrier-sketch.md` audited against the December tensor papers (fifth patch, on top of HEAD `c5a5dde`)

### 36. Read
- OpenAI's ERH paper (introduction and outline).
- *Arithmetic tensor geometry*: its two-error theorem and its "correlation with shared labels" theorem.
- Keyword scans of the ERH, ATG and abc papers.
- The list of manuscript titles in the clone at `25d68c0`.
- Web sources on the status of the ATG results, Alpöge's November and December proofs, and Sutherland's Lean verifications.
- O. Saha's public post comparing the ACU December proofs with ATG (text supplied by the user), together with the user's pointer to session log 19's analysis.

### 37. Findings and edits
- **(L) was the wrong model.** In the ERH paper primes are places in the product formula, not an input weight, and the method's prime content is an upper bound on Σ(log p)/p over interval unions, used to contradict an excess. A new §4a states this as **Hypothesis (X), excess detection**, under which the §3 lemma blocks every correlation lower bound we need: a deficit produces no excess.
- **The announced ACU Artin-holomorphy mechanism has the same shape** (an explicit-formula excess against a geometric upper bound), but on heights rather than primes.
- **Alpöge's November theta-lift proof is now separated** from the spectral lemma. The ACU December proofs are recorded as tensor-comparison methods close to ATG, per the post and session log 19.
- **Status lines updated**: ERH via ATG is Lean-formalized; Tate–Shafarevich's Lean verified by Sutherland; ACU's Lean verified by Sutherland, with statement fidelity pending.
- **The μ(p − 1) = 1 paper** is now dated to September (family 011), not to the December release.
- **Inventory**: no ATG manuscript claims a prime-correlation lower bound; no Type II or bilinear prime sums were found.
- **The bottom line** is restated in terms of (X).
- **The note's pointer** to `literature-findings` §24 for the December results was dangling, since entry 24 had no such record. A bullet listing the ATG batch, the ACU December proofs and the November GRH was added there.

### 38. Not checked
- The ATG proofs beyond the outline.
- How the abc, BSD and Tate papers take in primes.
- ACU's method, beyond the public commentary.
- Manuscripts newer than the clone.

## Part XII — A53.1 and A52 (sixth patch, on top of HEAD `3fc6ec4`)

### 39. A53.1: Bhargava's count fits Shparlinski's Thm 2
Thm 2 uses its input only through cardinality. Its shift is r − 1, and a fixed class is a subset. A cofactor r ≤ x^ε gives P(p − 1) ≥ x^{1−ε}/4, so any α < 1 − ε. The dyadic count at x/8 gives the window (x/8, x/4] with c₀ = 1/8, and Q is prime, the safe direction. So almost all n reach n^{2−ε} on PD Thm 3.1 alone, still unrefereed. Recorded in `aod` §3.6, replacing the "to check" sentence, and in A53.1.

### 40. A52: the chiral F = 3 co-winner
- **The penalty is confirmed.** At F = 3, full twist and odd c, rule (F2) makes z odd. The replacement z² has only the square twist, so the class is whole iff c ≡ 3 (mod 4).
- **The sub-question is answered for p ≡ 1 (mod 4).** Wholeness needs a block-1 linear part ζ^k with k odd. The top quotient is a 3-group, so that element lies in the cyclic layer, and its foreign part is a translation, since H/P is abelian and contains T_r. Conjugation by the 3-cycle acts on its exponents by a unit m, which forces all three exponents to have the same parity, hence odd, so the element is odd. This was checked exhaustively over the units at c = 5, 13, 17, 29, 37, 41.
- **Not covered:** p ≡ 3 (mod 4) with a even (Frobenius is odd there), and p = 3.
- **The table is unchanged.** The penalised F = 3 row is 0.084041, below the penalised F = 1 row's 0.101021.
- **Edits:** a new box in `chiral-graph-properties.md` §5; the summary sentence and the governing-modulus paragraph now mention the odd-F case; A52 is marked resolved, and the owed-table row is narrowed to A53.2–3.

### 41. `pending-checks.md` housekeeping (at the user's request)
Resolved checks are removed from the item sections and recorded as rows in the closed-items ledger: T4 (Jones–Zvonkin, ceiling cells), T6 (strict optimum at class 11), A49 item 1 (the parts done), A52, and A53 item 1. Partly resolved items keep only what is still owed, with a pointer to the ledger. A53's remaining items are renumbered.

## Part XIII — the "not examined" markers in `threshold-beyond-mu.md` (seventh patch, on top of HEAD `2fc7316`)

### 42. The six markers, sorted
- **Scope statements, left as they are:** oriented graphs (§8.3), and the budget set aside in the unbudgeted pp+pp closure (§6.4), whose budgeted version follows.
- **Stale:** §6.4's "496 rows … are not examined". 977 − 481 = 496 was right when written, but the next subsections examine them: 7 are settled by merged witnesses (488 settled in all, as §10 says) and 489 remain (§10's 487 plus n = 1395 and 3555). Reworded.
- **Unfinished scan:** §4's (10⁵, 10⁶] decade, previously only "at least 0.11". R14 was run (36 min, against an estimate of 20–30): the decade's least lower bound for μ\*_cyc/C(n,2) is **0.13955 at n = 130067**, exact for that bound, and the self-check passes. §4's table gains a row; the passage and §10's "partly to 10⁶" are updated. R14 moves to the ledger and leaves the owed table. Summary in `outputs/cyc_floor_1000000.txt`; the 17 MB CSV is not kept.
- **Level 2 at k = 3 (§8.2), settled for the isolated block.** New `scripts/k3_level2_blocks.py`. Across types, an exhaustive isomorphism search (positive control on same-type pairs) finds no isomorphisms, so the iso-classes are the normaliser types. At the smallest-orbit budget, whole classes with count ≡ 1 (mod q) exist at all three blocks. With χ(∅) = 0 as the lower bound, level 2 equals the smallest orbit. Added: why the question has no block-local answer in a configuration, since embeddings from other blocks enter Γ's complex.
- **The biclique questions (§10, §5).** "Two good types or a good type on a fused class": **no**. The limits 1/2 (even) and 1/3 (odd) are the largest s\*_N can reach, because K_{a,b} must sit in one block, Oliver groups are soluble so 2-homogeneous constituents are prime-power, and odd n with two parts needs a power of 2, which is density zero near balance. "Is s\*_N all the χ rung requires": this is a global construction, the same barrier as an upper bound on M\*_OCR, and vacuous at prime powers. "Non-bipartite graphs": the proof is bipartite by necessity, since the cross orbitals are bipartite.

## Part XIV — a local–global reading of the OCR gap (eighth patch, on top of HEAD `ad517d5`)

### 43. The test
The question: whether M\*_OCR has a Bateman–Horn-style local–global principle. One group at a time fails, which is already measured by the k-ladder (Helly 3 at n = 6, 7 at n = 10). Lattice membership is local–global per prime, so the linear relaxations test the other notion of locality. New `scripts/ocr_relaxations.py`; output in `outputs/ocr_relaxations.txt`. At n = 6 the data are rebuilt without GAP: 1,455 subgroups, 56 classes, 39 p-by-cyclic, with M\*_OCR = 9 and the per-group maximum 6 reproduced. OR-Tools and pynauty were reinstalled after the worker restart.

### 44. Findings
- **n = 6.** 0/1 without closure, the integer lattice, and the rationals all give 9. For B ≤ 8 the obstruction is rank over ℚ. Four-group linear certificates exist (four at B = 8, one shown and checked on all 101 small classes); none with at most 3 groups exists, while the 0/1 cores are triples.
- **n = 10**, on forcing10's CAP-500 system. The rational and mod-ℓ relaxations are feasible at B = 20 and 21. 0/1 without closure is infeasible at 20 and feasible at 21, so closure carries the B = 21 cores.
- **Recorded** in `burnside-ring-view.md` §7.1a, with a three-row table of obstruction types. Cross-referenced from the Smith-tightness observation in `threshold-beyond-mu.md` §6.

### 45. The linear layer, explored further (same patch, at the user's request)
- **A correction made before the patch was applied.** The columns of the linear system are marks of the virtual sets λ_C (chains of the barycentric subdivision ending at a copy of C), not of [S_n/Aut(C)]. The edge-sign system fails the Lefschetz identity (3,825 mismatches on random closed properties at n = 6), so the orbit sign is forced. The Gluck–Yoshida suggestion rested on the wrong columns and is withdrawn.
- **The mechanism is a pigeonhole:** the four certificate groups see three small classes. Two general statements are recorded, the support bound M_lin ≥ the trivial-top μ\* and the pigeonhole lemma.
- **The family test.** New `scripts/ocr_linear_2p.py`: the four groups at n = 2p give linear threshold 3p (9, 15, 21, 33), above μ\* only at n = 6. No generic linear improvement was found.
- **A grid of intermediate quantities** M_k^τ, by constraint type τ and group coupling k, with μ\*_χ and M\*_OCR as opposite corners. At n = 6: the linear ladder is 6, 6, 6, 9, so the linear Helly number is 4 against 3 for the full constraints. §7.1b.

### 46. Where the 2p and 3p theorems sit (same patch)
New `scripts/ocr_theorem_layers.py`; output in `outputs/ocr_theorem_layers.txt`. The theorems' triples are tested at bound − 1 in each layer, with exact Hermite-normal-form lattice tests and the obstructing primes.
- **2p (p = 3–23):** linear and lattice feasible, since x_O = −1 meets step 3; 0/1 infeasible; subgraph closure not needed. *This corrects a claim made in chat that step 2 needs closure:* isomorphism-class counting suffices.
- **3p:** at p = 5 rationally infeasible. At p = 7–19 linearly feasible but lattice-infeasible at one prime: 3 when 3 | p − 1 (U₁'s Smith step), otherwise a prime of k exceeding J (5 at p = 11, 2 at p = 17; L₃'s case (b)).
- **n = 6:** the linear certificate is the 2p triple plus the regular S₃, a p = 3 coincidence (K₃,₃ − M = C₆). Recorded in `burnside-ring-view.md` §7.1b.

### 47. The n = 12 core across the layers (same patch)
New `scripts/ocr_core12_layers.py`; output in `outputs/ocr_core12_layers.txt`. It converts the committed `outputs/n12/groups_out_12_tom.txt` to `check_core.py`'s input format; tag P<p> or 0 means an exact reading. The conversion reproduces `check_core12.txt` exactly (10 lines, 75 classes, 977 containments, infeasible at 35). Then it tests the 9 exact-reading core groups in each layer at B = 6–35.
- **Least feasible budgets:** linear 12; lattice 18 (fails mod 3 at 12–17); 0/1 18; 0/1 + closure 36.
- So on this core, the doubling 18 → 36 is entirely subgraph closure, the column that neither theorem uses.
- These are lower bounds for the full list only: the core was chosen for the closure layer.
- Recorded in `burnside-ring-view.md` §7.1b.

## Part XV. While the long runs wait (2026-12-23)

### 48. The closure certificate at n = 12, the family B(m), and A₅ orbit complexes
- **Closure, linearised** (`ocr_core12_cert.py`, `outputs/ocr_core12_cert.txt`):
  - the box LP, with or without containment rows, is feasible from 12;
  - Sherali–Adams level 2 is infeasible through 29 and feasible from 30;
  - the Farkas ray at 29 has 139 nonzero rows and uses 6 of the 9 groups.
  - Level 3 is in `LONG_RUNS.md`.
- **B(m)**, "forcing reaches m² at n = 2m", is tabulated by m in `burnside-ring-view.md` §7.9. The method fails at m = 5. The testable version B′ (m not a prime power) has its smallest new case at m = 10. The test list needs p-subgroups and three-part products (the n = 12 core contains 3-groups and two groups outside every hand-built category); it is in `LONG_RUNS.md`.
- **A₅ orbit complexes, exhausted on 15 points:** all 8,191 unions of the 13 face-orbit types on A₅/V. 36 reach χ = 1, and none passes the link test. Recorded in `monotone-transitive-note.md` §6 item 3a.
- **Unfinished, moved to `LONG_RUNS.md`:** the 20-point exhaust (stopped after 43 min) and the 30-point k ≤ 6 run (stopped after 26 min), plus SA level 3, the full-list lower layers at n = 12, and B′(10) at n = 20.

### 49. The SA2 certificate read class by class (same patch)
New `scripts/ocr_core12_ray.py`; output in `outputs/ocr_core12_ray.txt`. It labels each nonzero row of the B = 29 Farkas ray by its multiplier class.
- **Hypothesis tested: SA rows are link recursions. Not confirmed.** A level-2 product x_c x_d is joint membership, not c ∪ d.
- **What it is instead:** a case split on nine regular or near-regular seeds (6K₂, K₃, 3K₃, 4K₃, 3C₄, a cubic graph, three 4-regular graphs, 2 × octahedron). Three seeds are used on both branches, so it is a shallow decision tree over membership queries. Recorded in `burnside-ring-view.md` §7.1b.
- Also removed a trailing space from `ocr_core12_cert.py`. From here on, patches are checked with `git diff --check`.

### 50. A linear ARK conjecture, (4, 2) partly tested (same patch)
New `notes/linear-ark.md`, `scripts/linear_ark_42.py`, `outputs/linear_ark_42.txt`.
- **Formulation:** lines of PG(n − 1, q) under GL(n, q). The point level is free via Singer cycles; A₇ on PG(3, 2) is the exception to test.
- **At (4, 2),** with 44 χ-conditions from structured p-by-cyclic subgroups of GL(4, 2) ≅ A₈ with at most 13 line orbits, plus lazily added exact closure, a down-closed family survives: 121 classes. It is not a candidate until checked against every H; that check timed out and is in `LONG_RUNS.md`.
- **Relation:** linear ARK is a special case of the monotone transitive conjecture (subspaces as coordinates, GL transitive), a sibling of graph ARK. So (4, 2) lines is a degree-35 test case and A₇ on PG(3, 2) a degree-15 one. Laid out in `linear-ark.md`.
- Also removed the blank line at the end of this file. Patches are now checked with `git apply --check --whitespace=error`.

### 51. Linear ARK (4, 2, 2): round-1 family refuted, round 2 undecided (same patch)
- **Notation fix:** `linear-ark.md` now fixes the projective convention: points are k = 1, lines are k = 2, and at (4, 2) there are 15 points and 35 lines. Every case is labelled with k.
- **New `scripts/linear_ark_42_verify.py`.** It counts χ(P^H) by GL-class (members of each class filtered for H-invariance), which is fast even for H = 1.
  - Round 1's family: 138 of 7,299 tested partitions violate χ = 1, all with at least 14 orbits; χ(P) = −52,919. So it is not a candidate.
- **Round 2:** 5 violator classes were added as conditions. After 7 exact-closure rounds, the solve was UNKNOWN at 300 s.
- **Loop instructions** in `LONG_RUNS.md`. `linear_ark_42.py` now writes its family to a file, reads verifier-found conditions, and caches canonical forms in /tmp.

### 52. A μ\* analogue for linear ARK; (5, 2, 2) proved (new patch on 74a5f58)
New `scripts/linear_mu.py`; output in `outputs/linear_mu.txt`.
- **(4, 2, 2), exact** over every subgroup with a normal p-subgroup and cyclic quotient (all subgroups of a Sylow 2 and a Sylow 3, plus cyclic 5 and 7): μ\*_lin = 7 of 35, exponent 0.547.
- **(5, 2, 2) proved:** 31:5 is transitive on the 155 lines. Since |ΓL(1, 2ⁿ)| = N only at n = 5, this is a coincidence of size.
- **ΓL(1, 2ⁿ), n = 3–9:** transitive at n = 3, 5; density 1/3 at n = 7; exponent 0.45–0.58 otherwise. Density goes to 0 exponentially in this family. This supports the heuristic exponent of about 1/2, against the graph case's constant density.
- Recorded in `linear-ark.md`.

### 53. The ladder for linear ARK (same patch)
- `linear-ark.md` gains a section laying out the `threshold-beyond-mu.md` ladder for GL(n, q) on k-subspaces. The general-(N, G) rungs transfer, and the vertex-set rungs do not.
- **Duality** k ↔ n − k.
- **Collapse cases:** k = 1 or n − 1; (3, k = 2); (5, 2, 2 or 3).
- **The (4, 2, 2) column:** μ\* = 7 exact; M\*_OCR undecided; nothing computed in between.
- `linear_mu.py` part C, k = 3 in the ΓL(1) family: (6, 2, 3) ≥ 9 of 1,395; (7, 2, 3) ≥ 127 of 11,811.

### 54. G\* and μ\*_χ for linear ARK at (4, 2, 2) (new patch on 103ee1d)
New `scripts/linear_ark_42_ladder.py`; output in `outputs/linear_ark_42_ladder.txt`. GL-classes up to 9 lines, with exact closure.
- **G\* = 7.**
- **μ\*_χ = 7** over the 56 tested subgroup types, all decided exactly. Subgroups with more than 16 orbits are counted class by class, since enumerating their unions of orbits hung.
- So the lower ladder is flat at μ\* = 7, and any gap opens at M\*_OCR, matching graphs at n = 6 and 10.
- Recorded in `linear-ark.md`.

### 55. Linear ARK: a conditional separation argument for the cyclic rung (new patch on 1e00588)
New `scripts/linear_device.py`; output in `outputs/linear_device.txt`. Recorded in `linear-ark.md`.
- **Device:** Frobenius cycles the Singer orbits on lines. At prime n ≥ 5 there are no fixed orbits and every cycle has length n, so the Singer group is credited at n(2ⁿ − 1).
- **Computed for n = 5–11:** clean at the primes 5, 7, 11; fixed orbits at 6, 8, 9, 10.
- **n = 11 within ΓL(1):** μ\* bound exactly 2047, device 22,517.
- **Ingredients:**
  - infinitely many good n follows from Dickson's conjecture for (4t + 3, 8t + 7), via Sophie Germain factors;
  - the 2-subgroup lemma is proved (P fixes a line, so an orbit is at most the largest element order, 2ⁿ − 1);
  - the cross-characteristic lemma is open.
- **Conditional statement:** separation at infinitely many prime n, first at 11.

### 56. Exponent and coefficient constants (new patch on d3e3653)
- **`orbital-evasiveness-notes.md` §12.1, new.**
  - Definitions of the four constants: AL/AA × exponent/coefficient, for any weakly symmetric family, with N the coordinate count.
  - The upgrade principle: the proved upper row plus a lower bound gives equality.
  - Graph values: AL-exp ≥ 5/8 and AA-exp ≥ 0.8395 unconditionally; = 1 under (BCG); the coefficient constants as in §12.
  - A table of families, and the three regimes: collapse, graph-like, sub-dense.
- **`arithmetic-of-density.md` §3.6** gains a framing paragraph: its rungs are exponent-constant bounds, (1 + θ)/2, and (BCG) is where the coefficient constants become positive.
- **`linear-ark.md`:** AL-exp ≥ 1/k unconditionally at q = 2, via Singer stabilisers being subfield groups; = 1/2 at k = 2 given the open lemma.
- **AA-exp = 1 on the claimed PD(1) law, or on Bhargava's route**, added to both the §12.1 table and the §3.6 framing (both claims unrefereed); the coefficient constants stay at 0. The date was dropped from the framing paragraph.
- **AL-coef ≤ 7 − 4√3 unconditionally**, via AL ≤ AA, added to the §12.1 table. Both coefficient upper bounds are noted as resting on `HypHuppert`.

### 57. §12.2: the four-slot record (new patch on c2d17c7)
- `orbital-evasiveness-notes.md` §12.2, appended; §§12 and 12.1 are unchanged.
- **The canonical record:** per class × hypothesis × statistic → [lim inf, ess lim inf, ess lim sup, lim sup].
- **Derived from it:** the limits, overall vs per class (min/max), exponent vs coefficient, and the hypothesis ordering.
- **Tables:** graph coefficient slots per class, graph exponent slots by hypothesis, and a linear-family line.

### 58. threshold-beyond-mu §11: the rungs in limit language (same patch)
- **New §11**, collecting the scattered density-1 statements into four-slot form for μ\*_cyc up to M\*_OCR, keyed by parity:
  - ess lim δ_cyc for μ\*_cyc and the fixed-point-free N\* rungs, conditionally;
  - only lower slots above the N\* level.
- **New observation:** B′ would give ess lim inf ≥ 1/2 for M\*_OCR on even n, double δ_cyc.
- Kept in TBM, not OEN, since the TBM framework sits outside OEN.
- **Correction:** `HypHuppert` is Huppert's classical theorem (soluble primitive groups have prime-power degree), a hypothesis only in Lean because it is not in Mathlib. §12.1, §12.2 and TBM §11 now treat the upper row as mathematically unconditional and the hypothesis as Lean-only, not as a hypothesis level.
- **lim sup δ per class, unconditional (§12.2).** δ(n) ≤ max((Q(n) − 1)/(n − 1), (1/4)·n/(n − 1)), with the first term attained:
  - the upper bound comes from Proposition 1, Theorem 4.6's Step 1 (which caps two-part shapes, escapes included, at 1/4) and Proposition 2;
  - so lim sup_S δ = 1/F_S whenever F_S ≤ 4, F_S being the least cofactor n/Q(n) occurring infinitely often in S;
  - mod 12: 1 on eight classes, 1/2 on {2, 6, 10}, 1/3 on {0}.
  - This corrects the earlier table entry, which had class 2 at 1.

### 59. Limit-language sections in the satellite notes (same patch)
Each section is appended at the end of its note, so nothing is renumbered.
- **`directed-graph-properties.md` §7:**
  - new unconditional δ_dir ≤ δ, alongside D1's ≥ δ/2;
  - ess lim sup ≤ C_i, ess lim inf ≥ C_i/2 under (BCG-AA), ≥ D_i under a directed supply hypothesis;
  - per-class ess lim not known to exist;
  - lim sup = 1/F_i, as undirected.
- **`chiral-graph-properties.md` §7:**
  - δ/2 ≤ δ_chi ≤ δ;
  - ess lim C_i on the odd classes under (BCG-AA) alone; the even classes need c ≡ 3 (mod 4) added;
  - lim sup as S_n except **class 5 = 1/2**.
- **`three-uniform-note.md` §11:**
  - lim δ₃ = 0;
  - exponent ess lim 2/3, conditionally (lower values 5/12 and 0.560, transferred);
  - β₃: ess lim inf by the realisable table, conditionally; ess lim sup unknown; lim sup ∞ on class 8 (2^p).
- **`general-k-note.md` §7:** the same at general k, with exponent 2/k; lim sup δ_k = 0 for k ≥ 5.
- **`solvable-relaxation.md` §6:**
  - unconditional lim inf ≥ 1/16 even, ≥ 1/9 odd;
  - ess lim 1/4 on even n unconditionally (given the argued upper row);
  - odd 3 − 2√2 conditionally;
  - exponent 1 unconditionally.

### 60. Lean coverage of the limit statements, cheap tier (new patch on 7617b16)
- **`lean/LimitForms.lean`:**
  - the other sides (`EssLiminfLe`, `LiminfLe`, `EssLimsupGe`);
  - `cls_meets`: every residue class meets every density-one set;
  - per-class equalities `ess_liminf_eq` and `liminf_eq` (given `HypHuppert`, under (BCG-AA) and (BCG-AL));
  - across classes: `ess_liminf_all_eq`, `liminf_all_eq` and `no_overall_ess_lim`;
  - exponent lower slots `ess_expo_ge` and `expo_ge`.
- **`lean/LimitFormsVariants.lean`:**
  - `Chiral.muChi_le_muStar` and `Directed.muDir_le_two_muStar`;
  - the sandwiches δ/2 ≤ δ_var ≤ δ;
  - `dir_slots` and `chi_slots`.
- Both files compile with zero `sorry` and use only propext, Classical.choice and Quot.sound beyond the named hypotheses. They are added to `lakefile.toml` and `lean/README.md`.
- The Lean toolchain had to be reinstalled from the GitHub release, since releases.lean-lang.org is blocked here.
- **Not yet:** the lim sup column, which is the second Lean patch.

### 61. Lean: the lim sup column (same patch)
**`lean/LimsupForms.lean`.**
- **Lower bound, no hypotheses:** `delta_ge_family` (n = F·Q, Q a prime power ⇒ δ ≥ 1/F − 2/(n − 1)). With per-class families (Dirichlet from Mathlib; powers of 2 and 3; 2p; 2·3^a; 3·2^a), `limsup_ge` gives lim sup ≥ 1/F_i on all twelve classes.
- **Upper bound, given `HypHuppert`:** `muStar_le_of_safe` and `delta_le_half` (via `safe_le_block` at p₁ = 2). So `limsup_eq`: = 1/F_i on the eleven classes other than 0; on class 0 only [1/3, 1/2] (`limsup_cls0`).
- **Class 0's upper bound 1/3:** `lean/ClassZero.lean`, `cfg_bound0` and `mu_upper0`. Every shape Proposition 1 leaves is ≤ n²/3 at 12 ∣ n, escapes included, by elementary bounds (F ≥ 3 for a lone fused class; min((Fc)², r²) ≤ n²/4 for class plus foreign). So `limsup_eq_all`: lim sup δ = 1/F_i on all twelve classes, given `HypHuppert`. That's about 230 lines.
- Zero `sorry`; axioms propext, Classical.choice and Quot.sound only.

### 62. Lean: directed lim sup, and an audit of the arity variants (new patch on dae0ee5)
- **Audit.** The arity variants have little that's cheap to formalise. The k-uniform limit slots rest on J0a′ or on k-uniform enumerations that don't exist; the solvable relaxation's rest on μ\*_solv = B₀ (Huppert, Kantor) and short-interval ternary Goldbach. They join the named-hypothesis tier.
- **Directed lim sup:** `lean/DirLimsup.lean`, about 370 lines. An explicit group (ℤ/F → 𝔽_c) ⋊ (ℤ/F × 𝔽_c^×) on F blocks, Oliver for F ∈ {1, 2, 3}, with every ordered orbit ≥ F·c(c − 1). So δ_dir ≥ (c − 1)/(Fc − 1) at n = F·c, and `limsup_eq_dir`: lim sup δ_dir = 1/F_i on all twelve classes (lower half unconditional; upper half from δ_dir ≤ δ, given `HypHuppert`). Axioms: propext, Classical.choice, Quot.sound.

### 63. Lean: μ\*_cyc as a quantity, and the cheap arity tier (new patch on 5e5dc39)
- **Correction to §62:** the rungs were not undefined. The per-group thresholds (`Upper.mNstar`, `mN`, `mtyp`, `IsoLevel.mIso`) and the evasiveness-form results (`Threshold`, `TwoPChains`) existed; what was missing was a per-n quantity to attach limit statements to. The arity audit likewise missed `Mersenne`, `FusionLemma` and `CrossOrbit`.
- **`lean/CycDef.lean`:** μ\*_cyc(n) defined per §1.5 (`CycAt`, `CycVal`, `muCyc`); μ\* ≤ μ\*_cyc; the §3 Proposition at the group level and per n (`evasive_below_muCyc`); transport. Finding: the Proposition doesn't use the normaliser clause; kept, following the text.
- **`Threshold` refactored** through it: `cycAt_shape`, `cyc_1`, `cyc_F`. `thr_1`, `thr_F` and `thr_realised` keep their statements; new `muCyc_ge`.
- **`lean/MuCyc.lean`:** ess lim inf and lim inf ≥ δ_cyc per parity (threshold witness); lim sup = 1, unconditionally.
- **`lean/SolvableLimits.lean`:** Oliver ⇒ solvable; lim sup δ_solv = 1 per parity.
- **`lean/KUniformLimits.lean`:** m\*_k(n) defined; AGL(1, q) Oliver; exponent lim sup ≥ 2/k for every k ≥ 2.
- **Deferred from the cheap tier:** β₃ lim sup = ∞ on class 8. It needs AΓL(1, 2^p) as an Oliver group with |AΓL| counted (Frobenius powers distinct): a few hundred lines rather than a wrapper.
- All new files: zero `sorry`; axioms propext, Classical.choice, Quot.sound.

### 64. Lean: the fixed-point-free N- and N\*-rungs, and ess lim = δ_cyc (new patch on 87cab7b)
- **`lean/NstarRung.lean`.** `mN_ge_cycVal`: a good foreign type raises m\*_N(Γ); this is where §1.5's normaliser clause does real work. Then `muNfpf`, `muNstarfpf`, and `muCyc_le_muNfpf`: μ\*_cyc ≤ μ\*_N^fpf ≤ μ\*_{N\*}^fpf for n ≥ 3. A non-fixed-point-free maximiser of μ\*_cyc is worth ≤ n − 1, below the vertex-transitive group's n(q(n) − 1)/2.
- **Limits:** ess lim = δ_cyc per parity for μ\*_cyc, μ\*_N^fpf and μ\*_{N\*}^fpf (`ess_lim`), under the almost-all threshold witness and `HypStep2`, `HypStep2Block`, `HypStep5`, the upper half through `UpperDensity.ceiling_density`. Also lim inf ≥ δ_cyc (all-large-n witness) and lim sup = 1 (unconditional).
- **Text/Lean check:** no discrepancy on U_typ's quantity. `Upper.mN_le_mNstar`'s side condition (some fitting complex exists) is discharged by `nstar_nonempty` whenever there is an orbital.
- Zero `sorry`; axioms propext, Classical.choice, Quot.sound.

### 65. Lean: β₃'s lim sup on class 8 (same patch)
- **`lean/ThreeUniformLimsup.lean`:** AΓL(1, 2^p) as an Oliver group (translations ◁ AGL ◁ AΓL, top C_p), at least p·n(n − 1) elements, free on 3-sets. So m\*₃(2^p) ≥ p·n(n − 1), and `beta3_limsup_infinite`: lim sup β₃ = ∞ on n ≡ 8 (mod 12), unconditionally. That completes the cheap arity tier. About 340 lines; axioms propext, Classical.choice, Quot.sound.

### 66. Lean: chiral lim sup on five classes, and a build fix (same patch)
- **`lean/ChiralLimsup.lean`:** lim sup δ_chi = 1 on classes 3, 4, 7, 8, 11, unconditionally. The groups: the square-multiplier subgroup of AGL(1, q) at q ≡ 3 (mod 4), and AGL(1, 2^a), a ≥ 2. Both are even, 2-homogeneous and Oliver. Parity is proved generator by generator, with no group orders. Still owed: classes 1, 9 (Theorem 2′), the fused classes 0, 2, 6, 10, and class 5's 1/2.
- **Build fix:** `lakefile.toml` now sets `allowNonModules = true`. Lake was logging Mathlib's module-system warning once per import path and replaying dependency logs into each `.trace`, so traces grew exponentially with import depth (763 MB for `ThreeUniformLimsup`), and `lake build` was killed for memory. With the setting and the traces deleted, every trace is about 3 KB. **On your checkout, delete `lean/.lake/build/lib/lean/*.trace` once after applying**, or the old traces are replayed as before.

### 67. Lean: chiral lim sup on the fused classes 2, 6, 10 (new patch on b180827)
- **`lean/ChiralFused.lean`:** lim sup δ_chi = 1/2 on classes 2, 6, 10. The lower half is unconditional, from n = 2Q, Q an odd prime power; the upper half is given `HypHuppert`. The group is ⟨translations, γ⟩ on two blocks of 𝔽_Q, which is Oliver with trivial top. γ is even: it is a block swap (Q transpositions) times a (Q − 1)-cycle on one block. Every orbital has ≥ Q(Q − 1) pairs. About 470 lines; axioms propext, Classical.choice, Quot.sound.
- **`lean/ChiralZero.lean`:** class 0, lim sup δ_chi = 1/3, via the same construction on three blocks of 𝔽_{2^a}. γ is a block 3-cycle (even) times an odd-order multiplier (even). Translations are even block by block, and γ^k rotates the block pairs. About 390 lines.
- **`lean/ChiralFrob.lean`:** classes 1 and 9, lim sup δ_chi = 1, unconditional, about 600 lines. It is Theorem 2′'s construction at q = s², s ≡ 3 (mod 4), with the involution x ↦ x^s, whose sign is counted directly (it fixes exactly s elements, so it is s(s − 1)/2 transpositions, an odd number), so Frobenius–Zolotarev is not needed.
- **Chiral lim sup now in Lean on eleven classes.** Class 5's 1/2 is left for the named-hypothesis patch: its upper half needs the classification of 2-homogeneous groups (Kantor, Huppert).

### 68. Lean: the rest of the ladder as quantities (same patch)
- **`lean/UpperRungs.lean`:** per-n μ\*_N, μ\*_{N\*}, μ\*_iso, μ\*_χ, M\*_OCR, M\*_NE (M\*_OCR and M\*_NE are C(n,2) when no property qualifies). `ladder`: μ\*_N^fpf ≤ μ\*_N ≤ μ\*_{N\*} ≤ μ\*_iso ≤ μ\*_χ ≤ M\*_OCR ≤ C(n,2), with μ\*_{N\*}^fpf ≤ μ\*_{N\*}; M\*_OCR ≤ M\*_NE given `HypKSSOliver`. So every row of TBM §11's table has its lower slots (ess lim inf and lim inf ≥ δ_cyc per parity, under the threshold witness) and lim sup = 1 in Lean. About 280 lines.

### 69. Lean: chiral ess lim = C_i on the odd classes (same patch)
- **`lean/ChiralOdd.lean`:** Σ₀'s fused realisation (`PartEF`) is even at F ∈ {2, 4}, so per odd class ess lim inf δ_chi ≥ C_i under (BCG-AA) and lim inf ≥ C_i under (BCG-AL). With `chi_slots`' upper half (given `HypHuppert`), ess lim δ_chi = C_i. `PartEF.partE_F` now also exposes that ω generates and that U has exponent q. About 330 lines.
- **This patch now holds everything planned except the named-hypothesis items.** Those go to a separate patch: the exponent values, chiral class 5, the chiral even-class strengthening c ≡ 3 (mod 4), μ\*_solv = B₀, the k-uniform upper rows (J0a′), and the solvable floors. The directed D_i rows still need paper first.

### 70. A standalone note on PD(1), the marked Type II method and Bhargava
- **New `notes/pd1-and-marked-type-ii.md`.** It gathers what was spread across `aod` §3.6, `literature-findings.md` entry 24 and A46/A53: the three papers' claims, the marked Type II definitions, what we read of PD, Bhargava's construction step by step (his paper was read in full this session), the (BCP) obstruction, the Shparlinski fit, the p − a₀ question, reception and Lean status.
- **New in it, §7: the rate.** Bhargava fixes ε; letting ε → 0 with x, the marks force the cofactor to be at least exp(Θ(K·L^{a_K})), so ε ≳ L^{a_K−1}. Through Shparlinski's Thm 2 that plausibly gives n²·exp(−O((log n)^{0.1+η})) for almost all n. The companion's polylog loss doesn't bind at this scale. Not n²/polylog, and the uniformity in ε is unverified (A53.3). The PD(1) law with Lichtman's rate gives only about exp(−(log n)^{1/2}).
- **Shortened, with pointers:** `aod` §3.6's PD(1)/Bhargava paragraph keeps what justifies the two table rows; entry 24's reading bullet and A46's shift remark move to the new note. A53 gains item 3.

### 71. Doc-checker findings cleared (6 → 0)
- **Old checkpoint:** `burnside-ring-view.md` §7's "300 to 2,000 steps" read as an old range bound on n. It is an embedding-search step cap, so it is reworded as "2,000 steps instead of 300".
- **Dangling reference:** `tensor-method-barrier-sketch.md`'s "Theorem 1.1" is OpenAI's, in *Arithmetic tensor geometry*. It is now attributed, so the checker reads it as external.
- **History wording (four lines):** in `bcp-to-floor.md` and `parametric-hardy-littlewood.md`, "neither has been rewritten" becomes "worked through". In `parametric-hardy-littlewood.md`, "did not originally mean linear" (a remark about Hardy and Littlewood's usage, not our text) is reworded. In `threshold-beyond-mu.md`, Lemma L's note on an earlier draft becomes a plain statement: the argument does not cover the primitive non-solvable case, so the hypothesis can't be dropped.
- **Checked and clean, not findings:** the five scope lines (`aod` L1029, L1200, L1210, L1405 at 1/16; `enumeration-proof.md` L675 at 1/9) are theorems with thresholds, which the checker only reports for information. `aod` L1405 names the same 39-row tail the checker computes (527, 1175, 2075, …).

### 72. Lean, named-hypothesis tier, part 1: exponent slots and chiral class 5
- **`lean/ExpoRungs.lean`:** the exponent slots. `HypRung θ L` is the named analytic input: a decomposition n = F·p + r, with p, q, r prime, q ∣ r − 1 and the coherence conditions, F·p, r ≥ n/A, and p, q ≥ n^θ/A, along L. `mu_ge` realises it as μ\* ≥ n^{1+θ}/(4A²) through `PartEF.partE_F_exists`, and `expo_ge_rung` gives exponent lower limit ≥ (1 + θ)/2. The table's rows are instances: AL-exp ≥ 5/8 (θ = 1/4), ≥ 3/4 (Chowla, θ = 1/2), AA-exp ≥ 0.8395 (θ = 0.679), and ess lim 1 given every θ < 1 (`ess_lim_one`, with `expo_le_one`).
- **`lean/ChiralFive.lean`:** chiral lim sup 1/2 on class 5. The lower half is unconditional: at p ≡ 1 (mod 4) the square-multiplier group is even and each orbit has ≥ C(p,2)/2 pairs, by a 4-to-1 fibre count. The upper half needs `HypKantorChi` (the classification, as δ_chi ≤ 1/2 at p^a with p ≡ 1 mod 4) and `HypHuppert` (δ ≤ 1/2 at odd non-prime-powers, via `safe_le_block`). Chiral lim sup is now in Lean on all twelve classes.
- **`lean/SolvableFloors.lean`:** the solvable relaxation's lim inf floors, ≥ 1/9 on odd n and ≥ 1/16 on even n. A product of AGL(1, pᵢ)'s on three or four prime blocks near n/k is solvable, with orbits C(pᵢ, 2) and pᵢpⱼ. The near-equal primes come from Matomäki–Maynard–Shao, as `HypTernaryAE` and `HypFourAE`. These are published theorems, so the row's "unconditional" standing on paper is matched: the hypotheses stand in for the circle method, not for a conjecture. The same construction with two blocks gives lim inf and ess lim inf ≥ 1/4 on even n under the binary near-equal inputs (`HypBinaryAE`), the lower half of the conditional value.
- **`lean/ChiralEven.lean`:** chiral ess lim = C_i on the even classes, under (BCG-AA) strengthened by c ≡ 3 (mod 4) or c = 2^a at the F = 1 rows (`W0chi`). `PartE1`'s group with the block multipliers cut to the squares is even, keeps every pair inside the block in one orbit, and keeps its Oliver chain (the layer is generated by (ω²·, +1)). With this, every chiral slot of `chiral-graph-properties.md` §7 is in Lean.
- **The odd solvable value 3 − 2√2, lower half (`SolvableFloors`):** the fused pair is `PartEG`'s Oliver fused class with no foreign block, which is solvable and transitive; beside AGL(1, r), n = 2c + r at the balance shares gives lim inf δ_solv ≥ 3 − 2√2 on odd n, under `HypOddFusedAE` (all large n, or almost all for the ess form).
- **Left out of this tier, deliberately:** μ\*_solv ≤ B₀ (the solvable upper rows) and the k-uniform J0a′ rows. Both would enter as hypotheses that nearly state their conclusions.

### 73. Three follow-ups: the ternary citation, M\*_OCR(2p) through `MOCR`, and the PD(1) rate
- **`HypTernaryAE`'s citation checked.** Matomäki–Maynard–Shao, Proc. LMS 115 (2017) 323–347: every large odd n is p₁ + p₂ + p₃ with |pᵢ − n/3| ≤ n^θ, any θ > 11/20. The weak form pᵢ ≥ (1/3 − ε)n follows. `solvable-relaxation.md` §3½'s "candidate reference" is now a checked one; the README's hypothesis row cites it. The four-prime form is the note's one-prime-near-n/4 reduction, not checked separately.
- **`lean/OCRTwoP.lean`:** M\*_OCR(2p) ≥ p² at p ≡ 3 (mod 4), as a bound on `UpperRungs.MOCR`, unconditionally. The bridge is a transport of properties and of χ of the fixed complex along {0,1} × ℤ/p ≃ Fin (2p). The README's remaining-list clause about `TwoPChains` is removed.
- **The PD(1) rate's uniformity (`pd1-and-marked-type-ii.md` §7).** Bhargava's §§4–9 read step by step for where ε enters. Every step tolerates ε shrinking with x except the marked tail, which needs ε·L^{1−a_K} ≥ C·log L. So the rate stays n²·exp(−(log n)^{a_K+o(1)}), now with that condition stated. A careful read, not a re-proof. The source archive has only the TeX, so the Lean development's quantification of ε is unchecked. A53.3 updated.

### 74. Parity decision trees, checked and recorded
- Raghav's parity-query example (minority on 3 is parity-non-evasive) checked against the literature and recorded in `literature-findings.md` beside his ITCS 2013 entry. The framework does not transfer, since there is no collapsibility for parity trees. The one surviving link: χ̃(Δ_P) odd ⇒ F₂-degree N ⇒ parity-evasive, and with mod-2 Smith theory, orbital annihilation for 2-groups reaches only O(n) edges. The coefficient identity was checked numerically; the combination is our sketch, not found stated.

### 75. The three senses of "random", and randomized query complexity
- **`literature-findings.md` §19b:** a new entry naming the three senses (random graphs, random properties, randomized algorithms) and pointing to each one's home. It records why the framework is silent on randomized complexity. First, R(f) = Ω(√D(f)) is the best general bound (OSSS 2005), so exact evasiveness gives only R = Ω(n). Second, the AND–OR tree is monotone, transitive and evasive with R₀ = Θ(N^{0.753…}) (Saks–Wigderson 1986; Santha 1995), so the randomized analogue of evasiveness is false; the graph question is Karp–Yao's Ω(n²).
- **Backlinks:** `oen` §7.10 and A45 now say that their "random" is on the property side, and point to the new entry.

### 76. The nm ladder: μ\*-type quantities without monotonicity
- **`rv-mismatched-endpoints.md` §3a:** a new section. With f(∅) = 1 normalised, it defines μ\*_nm, μ\*_{nm,N}, μ\*_{nm,N\*}, μ\*_{nm,iso}, M\*_{nm,OCR} and M\*_{nm,NE}; Rivest–Vuillemin at n is M\*_{nm,NE} = N. Exact balance implies every p-congruence, so unlike the monotone ladder the rungs form a chain; χ = iso; at prime n, N = N\* = iso by Turner (1967). The collapse target is matched endpoints, a rich class, so the question is the weakest rung that forces it. A counting race (k fused classes against modulus p) explains why only p = n helps.
- **Computed** (`nm_ladder.py`, `nm_exhaustive.py`, `nm_values.py`, `nm_skipped8.py`): graph values at n ≤ 8 over every p-subgroup, and at n ≤ 13 over candidate groups. The single-group rungs force matched endpoints only at n = 5 and 7. At n = 6 every congruence together with exact balance still admits a mismatched solution, and the value stops at 6 of 15.
- **`small-numbers.md` §2:** the mismatched-endpoint cells for n = 8, 9, 10, 12, 13 now say what the nm rungs show, and a second table gives the nm values. **`pending-checks.md` A54** records what is open.

### 77. A closed formula for μ\*_nm
- **`rv-mismatched-endpoints.md` §3a:** μ\*_nm(n) is the largest odd prime-power divisor of n or n − 1, or half the largest power of 2 dividing either. Proof: two fixed points give an orbit of size 1; the smallest vertex orbit a divides n − f; for odd p, H_x fixes a second point of the orbit; for p = 2, a central involution halves the bound. Cyclic groups give the matching lower bound. `nm_mu_formula.py` checks it by brute force through n = 22.
- This corrects the earlier pattern "the largest prime power q with n − q ≤ 1", which fails at n = 15 (value 7) and at n = 16 (value 8, from p = 2). The n = 9–13 cells of the values tables are now exact.
- Lean: deferred until the ladder's results are settled. The orbit-counting lemmas fit better once the structure is decided.

### 78. The nm ladder in the other settings
- **`nm_settings.py`:** cyclic p-group candidates, iso-level forcing by G-orbits (A_n-orbits for the chiral settings), for chiral graphs, directed, directed chiral and 3-uniform at n = 3–7.
- **New:** C₇ forces for chiral graphs, so chiral n = 7 has no non-evasive property with mismatched endpoints. The fusion is by the square multipliers {1, 2, 4}, which are the even ones. Elsewhere, beyond RV-on-few-coordinates and 3-uniform n = 5 (the graph case), nothing forces. Every known counterexample (chiral 4 and 5, directed chiral 3) and the exhaustive directed n = 3 agree.
- **Directed μ\*_nm** is the largest prime-power divisor of n or n − 1, including p = 2; the computation matches at n ≤ 7.
- A bug in a first run (the directed setting was filtered to even permutations because its name starts with "a") was caught by the μ\*_dir formula failing at n = 4, and fixed before recording.
- **`small-numbers.md` §§3–6:** the cells for chiral 7, directed 5–7, directed chiral 5–7 and 3-uniform 6–7 are filled.

### 79. How sharp the ladder is where counterexamples exist
- **`rv-mismatched-endpoints.md` §3a:** the counting filter is M\*_{nm,CR+bal} plus first-query halves. Group by group it is exact at the minimal level at N = 6 and 10 (minimal survivors = carriers), and weak at 12 (13 of 301 groups ruled out).
- **Function by function** (`rv_rung_census.py`), A₄ on 6 points: 1,024 → 256 (CR) → 56 (balance) → 12 (first query) → 4 non-evasive. S₄: 512 → 128 → 24 → 4 → 0.
- The A₄ count of 4 is with f(∅) = 1, f(X) = 0. It matches §2.1's eight systems once both endpoint orders are counted.
- A first version also required balance on every subcube. That is not a necessary condition, since only subcubes along the tree must balance, and it wrongly gave 0 at A₄; that rung was dropped.

### 80. The ladder at Illies's group
- **ℤ/12 regular** (`nm_z12.py`): μ\*_nm = 4 (from C₄), and every rung through CR, balance and the first-query halves has value 4, with or without mismatched endpoints. Illies's family has e_max 4, so M\*_{nm,NE}(ℤ/12) = 4: flat and tight. Its rows are the C₄ orbits that give μ\*_nm.

### 81. OCR renamed to CR in the nm ladder
- The nm min–max rung is now **M\*_{nm,CR}**, for *congruence-resistant*, with M\*_{nm,CR+bal} above it. "Oliver-χ-resistant" does not apply: the groups are p-groups and the condition is a congruence. §3a has a line at the definition saying this. The scripts and outputs were relabelled to match (`global_and_cr`, `cr=`). §76 above keeps the old name as written.

### 82. Two proofs for the nm ladder
- **C_p does not force at prime p ≥ 11** (graphs, at n = p and p + 1): with Turner's classes, f true on ∅ and on two orbits of 2-difference circulants gives signed count 1 + 2q = p. The same count settles directed at p ≥ 5 (the orbit of {1, 2}) and, by finer fusion, chiral at p ≥ 11. This explains why the forcing primes are exactly 5 and 7.
- **Chiral and directed-chiral μ\*_nm equal the graph and directed values** for n ≥ 4, using regular non-cyclic 2-groups (even permutations) for the p = 2 lower bound. Checked at n = 16: C₈ × C₂ acting regularly is even, with least pair orbit 8.

### 83. The graph ladder at n = 8 and 9 is pinned at μ\*_nm
- **`nm_minmax8.py`:** only graphs with at most E edges can be true, so each subgroup's congruence runs over its fixed graphs with at most E edges. This makes the simultaneous check cheap. At n = 8, over all 582 subgroups of Sylow subgroups, E = 7 is feasible (with balance too) and E = 6 is not, so M\*_{nm,CR}(8) = M\*_{nm,CR+bal}(8) = 7. At n = 9, over 626 subgroups, E = 9 = μ\*_nm is feasible, so every rung through CR + bal is 9.
- **n = 10:** the subgroup enumeration did not finish in 25 minutes and was stopped. It goes on the long-run list.

### 84. The fusion rungs do not follow μ\*_nm
- **`nm_iso_small.py`:** per-group iso values with a growing edge budget. Checked against the earlier values at n = 4–8. Candidates at n = 9–14; n = 15 and 16 timed out at 250 s.
- **The guess iso = μ\*_nm away from forcing is false.** Largest per-group values: 10 at n = 10 (C₅+5), 22 at 11 and 26 at 13 (C_p, against μ\*_nm = p), and 14 at n = 14 (C₇+7). The n = 6 exception (6 against 5) is the same effect at p = 3.
- **Mechanism:** when every edge orbit has size divisible by p, edge counts of fixed graphs are multiples of p, and the value is the least multiple at which the classes cancel ∅'s 1. Proved: m_iso(C_p) = 2p at prime p ≥ 11.
- **Effect on other entries:** the n = 10 long run now starts at E = 10.

### 85. Where the fusion ladder separates
- **`nm_fusion_levels.py`:** none, N, N\* and iso values for one cyclic group.
- **Proved:** μ\*_{nm,none} = μ\*_nm for all n. f true on ∅ and on one least edge orbit already passes the congruence.
- **The jump is at the first fusion, N:** C₃+3 gives 3 → 6, C₅+5 gives 5 → 10, C₇+7 gives 7 → 14, and C₁₁ and C₁₃ give p → 2p. After the jump, N = N\* = iso for every maximiser.
- **One non-maximiser moves again at iso:** C₃ with three fixed points on 6 goes 1 → 3 → 3 → 6.

### 86. A cyc rung for the nm ladder
- **`nm_fusion_levels.py` now also gives cyc:** the value with fusion by one element of N, maximised over the element.
- **Every maximiser has cyc = N:** C₃+3, C₅+5, C₇+7, C₁₁, C₁₃. A primitive-root multiplier merges the first-level classes cyclically.
- **One shortfall:** C₅ with 5 fixed points on 10 gives cyc 5 against N 10. It needs the multiplier and the fixed-point permutations together. This parallels μ\*_cyc = μ\*_{N\*}^fpf on the monotone side, where fixed points are also where the gap sits.

### 87. Exposition: the cyc rung and the monotone parallel come first
- **`rv-mismatched-endpoints.md` §3a** now opens with a correspondence table against `threshold-beyond-mu.md` (μ\* ↔ μ\*_nm, μ\*_cyc ↔ μ\*_{nm,cyc}, N/N\*/χ ↔ N/N\*/iso, OCR ↔ CR, collapsibility ↔ hereditary balance). It states the shared empirical picture there: the fusion rungs coincide on maximisers, the fixed-point exception, and proofs only for families.
- μ\*_{nm,cyc} is defined with the other rungs, and the chain reads μ\*_nm = μ\*_{nm,none} ≤ μ\*_{nm,cyc} ≤ μ\*_{nm,N} ≤ ….
- The later paragraphs were reworded to refer back to this rather than introduce it. No results changed.

### 88. The iso rung depends only on p
- **Lemma:** the number of H-fixed graphs in an iso class X is ≡ |X| (mod p), so every p-group's congruence at the iso level is Σ_X (−1)^e |X| f(X) ≡ 0 (mod p). Hence m_iso(H) = m(p). CR is the same sum modulo the primes ≤ n, and CR + bal is the sum exactly 0. This explains every same-value coincidence in the earlier per-group runs.
- **First level** (n = kp, k < p): m(p) = p iff k ≡ −2 (mod p), by Lucas and Wilson. It matches all cases in the data.
- **`nm_mp.py`:** m(p) from the Sylow subgroup, for n = 4–40 (`outputs/nm_mp_4_40.txt`). It agrees with all earlier values at n ≤ 16. The iso rung is at most 2n throughout (2n at primes ≥ 11 and at 25).
- **The factor-2 sandwich against μ\*_nm, suggested in chat, fails at n = 33:** iso 33 against μ\*_nm 16.
- `nm_iso_by_p.py` checks the reduction directly from class sizes at n ≤ 8.

### 89. The second level of m(p)
- **n = kp, k < p:** the 2p-edge P-fixed classes are 2C_p and the 4-regular circulants on one block. By Turner and Lucas, their residues are k(k − 1)/8, −k/2 (⌊q/2⌋ orbits) and −k/4 (half orbit, q even).
- m(p) = 2p iff 0 is in an explicit sumset, which is a window condition on 2/k (mod p). It agrees with all 23 cases to n = 40 (`nm_level2p.py`). It fails for a positive proportion of (k, p), so third levels occur: n = 28 and 33.
- The degenerate case p = 5, k = 1 (circulant = K₅) is noted.
- **n = kp + 1, first level:** the p-cycle class (k/2) and the star K_{1,p} (−k), so m(p) = p iff k ≡ 1, 2 or −2 (mod p). It matches all 25 cases to n = 40 (p = 3 included), and explains why n − 1 prime gives exactly p.

### 90. m(p) ≤ 3p for large p
- **Window argument:** level-p, 4-regular and 6-regular circulant classes give the sums 1 + t·k/2 for t in [−A, B + 1]. A + B + 2 ≥ p once q ≥ 12, so m(p) ≤ 3p for primes p ≥ 29 with n = kp or kp + 1, k < p.
- **Below 29:** 29 pairs (p, k) miss the window (`nm_level3p_bound.py`). No value above 3p occurs in the data to n = 40.
- **Not covered:** p ≤ √n with p² ∣ n(n − 1), p < 29, and p ∤ n(n − 1).

### 91. Primes not dividing n(n − 1)
- **Reduction:** with r = n mod p, only graphs on the r fixed points of a Sylow subgroup count (Lucas), so m(p) depends only on (r, p) and is at most M_bal(r).
- **M_bal(r)** = 1, 3, 3, 10, 6, 21, 7, 9 for r = 2–9 (`nm_fixedpts.py`), matching the CR + bal row of the graph table.
- **Data:** m(p) ≤ 3 for every such p to n = 40.
- **Not proved:** a uniform O(1) bound. A first attempt looked for exact integer identities among graphs with at most 4 edges, and there are none for r ≥ 5, so the bound has to use the modulus.

### 92. The block rule
- **`nm_blockrule.py`:** exact m(p) for n = kp + r (r ∈ {0, 1}, k < p) from per-block circulant and star types, with residues counted as P-fixed members. It agrees with nm_mp on all 40 cases to n = 40.
- **Scan:** every p ≤ 23, k < p, r ∈ {0, 1} gives m(p) ≤ 3p, except the forcing n = 5, 7. Together with the window argument for p ≥ 29, m(p) ∈ {p, 2p, 3p} in this whole regime.
- **What remains for μ\*_{nm,iso}:** primes with p² ∣ n(n − 1), and a uniform bound for primes not dividing n(n − 1).

### 93. A constant-factor conjecture for the iso rung
- **Primes not dividing n(n − 1):** m(p) ≤ 3 does not persist (it fails at (p, r) = (41, 5) first). But m(p) ≤ 10 for all p < 600: the least E is ≤ 5 except at r = 5, which is capped by M_bal(5) = 10 (`nm_fixedpts_scan.py`).
- **Per prime:** m(p) ≤ 3·p^{ν_p(n(n−1))} throughout the data. This gives the conjecture μ\*_nm ≤ μ\*_{nm,iso} ≤ 3·Q(n) + O(1), a factor-6 sandwich. It is proved for primes with p ∥ n(n − 1) and p² > n. It is open for p ≤ √n.

### 94. The min–max rungs equal the iso rung so far
- **`nm_crbal.py`:** M\*_{nm,CR} and M\*_{nm,CR+bal} in the class-size form. Values 7, 10, 11, 7, 8 at n = 8, 10, 12, 15, 16, equal to μ\*_{nm,iso}. This settles the n = 10 long run (10). n = 11, 13 and 14 go on the long-run list.
- **Bug caught:** a first run gave "CR infeasible up to E = 12" at n = 15. A per-prime check showed p = 13 failing even for the single-edge class, which traced to pynauty returning group orders as mantissa × 10^exponent once they pass about 10^10. Fixed in the nm scripts. The older scripts were audited and their recorded uses are unaffected (pending-checks A55).
- **Balanced solutions with fewest classes** (n = 8, 10) are arithmetic coincidences among symmetric classes (stars, cliques, matchings, 2C₅), with no visible family. A general construction looks existential: a subset-sum density argument, not attempted. `nm_crbal.py` gains SHOW=1.

### 95. The bound for every odd prime dividing n(n − 1)
- **Since m(p) is independent of the p-group,** use H = C_{p^a}^m (p^a ∥ n − r, p ∤ m) in place of the Sylow subgroup. The valuation-(a − 1) circulants reproduce the prime-case block types with k → m and edges × p^{a−1}.
- **Result:** p^a ≤ m(p) ≤ 3p^a for every odd p dividing n(n − 1), n ∉ {3, 5, 7}. It is exact for a = 1. For p ≤ 23 it rests on a finite scan over m mod p (`nm_blockrule_general.py`).
- **Checks:** all 78 data cases to n = 40 agree, and the bound is attained at every a ≥ 2 case.
- **Left for the conjecture μ\*_{nm,iso} ≤ 3Q(n) + O(1):** p = 2, and the primes not dividing n(n − 1).

### 96. The primes not dividing n(n − 1): no O(1) bound
- **For fixed r, m_F(r, p) rises to M_bal(r) as p grows** (r = 5: 3, 4, 10 at p = 11, 101, 1009). No subset of small classes balances identically in r, since the polynomial sum is 1 at r = 0 and 1. So for large p only exact balance on the r fixed points works (`nm_fixedpts_r.py`).
- **The conjecture becomes μ\*_{nm,iso} ≤ (3 + o(1))Q(n).** The extra term is heuristically O(log p / log log p) = o(Q(n)), since Q(n) ≳ (log n)/2.
- **Not proved:** a proof would need an Erdős–Heilbronn / Olson-type covering theorem for the class residues.

### 97. The counting term, proved via asymmetric graphs
- **Classes of asymmetric graphs on s ≤ r points all have the same residue** (−1)^e s!·C(r, s) mod p. So p − 1 of them with the same e reach −1: m(p) ≤ e. This is the multiplicity trick of the window argument, with no Olson or Erdős–Heilbronn input.
- **With Wright (1971):** e = O(log p / log log p) once n mod p ≳ log p/(log log p)²; otherwise the cap M_bal(r) ≤ C(r, 2) applies.
- **Consequence:** these primes contribute O((log n)²/(log log n)⁴) unconditionally, and o(Q(n)) given M_bal(r) = O(r).
- **Remaining for the (3 + o(1))Q(n) conjecture:** p = 2, and M_bal(r) = O(r).

### 98. p = 2, and the theorem for the iso rung
- **m(2) = 2^{a−1} exactly** (2^a ∥ n(n − 1)). The bound comes from H = C_{2^a}^m: the antipodal matchings form one class with an odd number of fixed members.
- **Theorem:** μ\*_nm ≤ μ\*_{nm,iso} ≤ max(3μ\*_nm, O((log n)²/(log log n)⁴)) for n ∉ {3, 5, 7}. So the iso rung has the same AL and AA exponents as μ\*_nm, unconditionally. Given M_bal(r) = O(r), the bound is (3 + o(1))μ\*_nm.

### 99. M_bal(r) = O(r) is the exact-balance problem
- **M_bal(r) = M\*_{nm,CR+bal}(r)** whenever it is below C(r, 2), so the remaining condition is the CR + bal construction, one level down.
- **M_bal(10) = 10** (`nm_fixedpts.py`, now with a start budget). All values to r = 10 are at most r except the forcing r = 5, 7; at primes r ≥ 11 they are at least 2r. So Θ(r) is the order, and the construction is open.
- **Only small r** (≲ log n/(log log n)²) matters, so M_bal(r) = O(r(log r)^c) for any c < 2 would already suffice.
- **End of this patch's nm work.** Proved: the class-size reduction; μ\*_{nm,none} = μ\*_nm; the m(p) bounds for every prime; μ\*_nm ≤ μ\*_{nm,iso} ≤ max(3μ\*_nm, polylog), hence the same AL and AA exponents. Computed: min–max = iso at n ≤ 16 where run. Open: the CR + bal construction (equivalently M_bal(r) = O(r)), and everything above hereditary balance.

### 100. Correction: the monotone comparison
- §3a compared the nm iso rung with "the monotone rungs, near n·q(n), and C(n, 2) at prime powers". That conflated μ\* with its vertex-transitive restriction μ\*_VT = n(q(n) − 1)/2. μ\* itself is Θ(n²) for all large n under (BCG-AL), and outside a density-zero set under (BCG-AA). The nm iso rung is a factor of about n below μ\*_VT and a factor of about n²/Q(n) below μ\*. Reworded, and the stale "none is proved yet" clause was replaced by a pointer to the theorem.
- The parallel paragraph's "proofs cover particular families only" now excepts the iso rung, which has an all-n theorem.
- No nm result is affected: the comparison was the only place the monotone quantities entered.
- Added the unconditional and claimed rungs (`arithmetic-of-density.md` §3.6) to the same sentence, so the comparison does not read as resting on (BCG).

### 101. Digraphs, and Wright's hypotheses
- **`nm_mp_dir.py`:** the directed iso rung for n = 3–16 satisfies Q_dir ≤ value ≤ 2Q_dir, with 2Q_dir at primes ≥ 5 and at n = 9, as predicted. Only n = 3 forces. m(2) = 2^a with no halving.
- **Proved:** the directed first level is m(p) = p iff k ≡ −1 (mod p) for n = kp, because all p − 1 arc orbits of C_p give one class, the directed p-cycle. Not proved: the directed block rule.
- **Wright:** the counting term's citation is split into its three inputs (asymmetry, unlabelled ~ labelled/s!, no isolated vertices), with the ranges read from the papers. The Glasgow paper's volume and pages are still to be confirmed.

### 102. The historical results for the human draft: μ\*_VT and the number-theory gadgets
- **μ\*_VT(n) = n(q(n) − 1)/2 was already in the repo:** prose in `oen` §7.2 fact 8, Lean in `VertexTransitive.muVT_eq`. The lower bound is unconditional; the upper bound needs `HypHuppert` (solvable primitive ⇒ affine). Nothing was added.
- **New `lean/NTGadgets.lean`** separates arithmetic input, gadget and mechanism:
  - inputs as parametrised definitions (`ShiftedPrimeInput α B k`, `LinnikInput L C`);
  - gadgets as named hypotheses (`HypShparlinskiGadget`, `HypLinnikGadget`);
  - mechanism proved: `mu_ge_S` with a general size, so polylogs pass through; `densityOne_of_pow`; the constant-carrying AA and AL bounds; the exponent rows; AA-exp = 1.
  - It builds with no `sorry` (two warnings, copied with the proof from `ExpoRungs`).
- **Prose:** a paragraph "The ladder as gadgets" in `aod` §3.6.
- **Lookup lists** in `claude-understanding-of-project-plan.md` §10.
- **Flagged:** the general-L Linnik gadget interpolates BBKN's two instances and is still to be checked against their proof.
- **Not touched:** the short note, as asked.

### 103. The all-large gadgets proved, and the gadgets with arbitrary functions
- **`HypLinnikGadget` is removed.** It assumed a linear foreign block r ≥ n/A with p, q ≥ c·n^{1/(2L)}. BBKN's Chowla route (arXiv:1001.4829 §5.4) gives r ≈ pq instead, so the map 1/(2L) was not what the least-prime input supports for L > 1. Its theorems (`al_*`) went with it.
- **New `lean/NTGadgetsGen.lean`, no `sorry`, standard axioms only:**
  - `mu_ge_gen`: the general mechanism μ\* ≥ min{(n/A)P/4, QR, R²/4, (n/A)R}, with any size functions;
  - `prime_not_dvd`: Bertrand intervals give a prime avoiding n;
  - `interval_gadget` and `interval_mu_bound`: BBKN's ERH route, μ\* ≥ n·Y(n)/8;
  - `leastprime_gadget`: BBKN's Chowla route, r ≥ pq(t − 3) via classes near t, and r ∤ n from two primes above √n;
  - `HypShparlinskiGadgetGen` and `aa_general`: the almost-all gadget with any count ρ and size s;
  - `expo_ge_of_bound`.
- **The least-prime gadget optimises to n^{3/(2L)−ε}** for 1 ≤ L < 2 (with p ≍ q, since it takes q > p), which is 3/2 at Chowla. A least-prime bound with L ≈ 2 would give less than n, so BBKN's 5/4 under ERH comes from the interval route. A first draft of this entry claimed 1/2 + 1/L, which needs q < p and is not proved.
- **Docs updated:** `aod` §3.6, `lean/README.md`, `lean/file-notes.md`, and the lookup table in project-plan §10.2.

### 104. The gadgets in three levels; the exponent corollaries proved
- **Least-prime gadget fixed.** It had forced the auxiliary prime t above q, so pqt ≍ n^{3β} and the exponent dropped to 4/3 at Chowla. t is now a small prime below p (5 ≤ T, 2T < Y), so pqt ≍ n^{2β} and 3/(2L) is attained.
- **New `lean/NTGadgetsExpo.lean`, no `sorry`, standard axioms only:**
  - level 2: `interval_expo`, `leastprime_expo`, and `aa_expo_gen` / `aa_ess_lim_one_gen` (from the general Shparlinski gadget, via `exc_tendsto`);
  - level 3: `row_erh` (5/8), `row_chowla_leastprime` (3/4), `row_baker_harman_li_gen` (0.8395);
  - tools: `ev_pow_le`, `ev_rpow_ge`, `floor_ge_half`, `expo_of_pow_bound`.
- **Docs:** the three levels are listed in `aod` §3.6, `lean/README.md`, `lean/file-notes.md` and project-plan §10.2.

### 105. Shparlinski's sieve step: the barrier, the cap, and two gaps
- **New `lean/NTShparlinski.lean`:**
  - `HypBalogSarkozy` (his Lemma 7, pure cardinality) as a named hypothesis;
  - `bs_certificate_le` and `bs_certificate_sublinear`, proved: the certified prime is ≤ c₁·N/log N for any sets, so it is never linear. This is the formal basis for the (BCG)-endpoint commentary.
- **`shparlinski-constants.md` §10 records three things:**
  - Balog–Sárközy (large sieve) is the only real barrier;
  - Shparlinski's reduction has two gaps relative to our groups. F = 1 is covered by `PartE1`. r | p − 1 is fixed by a bounded partition of R into ⌈1/c₀⌉² + 1 parts, costing only constants;
  - what a full formalisation of the reduction would take.

## 106. Shparlinski's reduction per block, formalised from Balog–Sárközy

- **`NTShparlinski.lean` additions:**
  - `DecompOne` and `mu_ge_one` (F = 1 via `PartE1`); `DecompAny` and `mu_ge_any`;
  - the counting lemmas `card_divisors_ge`, `card_bad_le` and `card_unusable_le`;
  - `balanced_partition` and `part_misses`;
  - `cert_ge` and `decomp_of_usable`;
  - **`block_bound`**: the exceptional set of a dyadic block satisfies #E·⌊#W/J⌋ ≤ J·max(cX log²X, s² log²X/c₁²).
- **Correction to §10.2 of `shparlinski-constants.md`:** r ∤ F is not automatic. It is handled by adding the divisors of n to the unusable set.
- **Recorded in §10.4:** what is left, all elementary. That is the dyadic summation, the window count, and size matching to `HypShparlinskiGadgetGen`.

## 107. Shparlinski's Theorem 2 with Balog–Sárközy as the only hypothesis

- **`NTShparlinski.lean` additions:**
  - `density_of_blocks`: block exceptions o(X) give density one;
  - `window` and `blk_shp_le`;
  - **`shparlinski_density`** and `shparlinski_mu`;
  - `WindowInput`, **`aa_expo_shp`** and **`row_baker_harman_li_shp`** (0.8395).
- **Status of `HypShparlinskiGadgetGen`:** it is no longer needed for the almost-all rows. The input is stated as a window count. The conclusion covers F = 1, and the exceptional function is (log X)² rather than (log X)³.
- **Axioms:** `#print axioms row_baker_harman_li_shp` gives propext, Classical.choice and Quot.sound only.
- **Theorem 1** (the Bombieri–Vinogradov route, θ = 1/4 for all large n) has not been done yet.

## 108. The E–H nuances in Lean: level route, named inputs, AA-exp = 1 from Balog–Sárközy

- **New `NTLevel.lean`:**
  - `primes_Ioc_32` (Chebyshev, via Mathlib);
  - `LevelInput ϑ A` (counting form);
  - **`level_gadget`** (proved): many prime pairs pq beat the bad moduli;
  - `level_expo` (level ϑ ⇒ AL-exp ≥ (1 + ϑ/2)/2) and `level_limit`;
  - `HypBV` and `HypEH`, the latter with fields `level` and `window`, kept separate because they come by different arguments;
  - `row_bv` (5/8), `row_eh_al` (3/4) and `row_eh_aa` (AA-exp = 1).
- **`NTShparlinski`:** added `aa_ess_lim_one_shp`.
- **What this settles:**
  - The 5/4 row no longer needs the bare `HypRung (1/4) atTop`.
  - The 3/2 rung for all large n has two independent formal routes: Chowla, and E–H's `level` field.
  - The almost-all 2 − ε needs only `window` plus Balog–Sárközy. PD(1) and Bhargava feed the same theorem without E–H.
- **Not proved:** the passage from E–H or Bombieri–Vinogradov as usually stated to these fields.
- **Axioms:** propext, Classical.choice and Quot.sound only, for all three rows.

## 109. Bhargava's (33)–(34) as a named hypothesis, and the window lemma

- **New `NTBhargava.lean`:**
  - `cand M u c ε Y x` is his 𝒞(x; Y): primes p ∈ (x, 2x), the support of Ψ(·/x), with the (34) structure.
  - `HypBhargava33` states (33) with his quantifier order. M, u, c ∈ {2, 4}, A, ε_a and Y_a are fixed first (for one a), then any ε < ε_a and Y ≥ Y_a, then all large x.
  - **`bhargava_window`** (ours) proves `WindowInput α 8 B 1` at every α < 1.
  - **`row_bhargava_aa`** gives AA-exp = 1 with `HypBalogSarkozy`.
- **Checked against the TeX:** `eq:candidates` and `eq:candidatestructure`, and the Ψ support (1, 2).
- **Axioms:** propext, Classical.choice and Quot.sound only.
- **Next, if wanted:** state PD Thm 3.1 or the Artin paper's Prop. 10.3 (Bhargava's Prop. 3, MR), and take his §§4–9 as a further named implication.

## 110. μ\*_dec, the value of the decomposition gadget (new note `decomposition-value.md`)

- **New `MuStarDec.lean`:**
  - `muStarDec n` is the best SAFE score over coherent decompositions n = F·p^b + r;
  - `muStarDec_le` proves μ\*_dec ≤ μ\*;
  - `le_muStarDec`.
- **Refactor:** `mu_ge_gen` and `mu_ge_one` now factor through it, via `gbound_le_muStarDec_gen`, `_one` and `_any`. Their statements are unchanged.
- **Computation:** `scripts/mu_dec.c`, for 6 ≤ n ≤ 2·10⁵.
  - μ\*_dec is 0 only at n = 6, 7, 8.
  - μ\*_dec/C(n, 2) has smallest value 0.0432 (n = 1019) and rises to 0.0615 on [10⁵, 2·10⁵).
  - It never exceeds the certified bound, and equals it at most n ≥ 1000.
  - Reading: the intermediate exponents lose in what can be proved, not in the gadget.
- **Planned:** the Λ_∀, Λ_most and Λ_∃ pair quantities and the r-first dual (note §5).
- **Kept out of the main documents for now, at the user's request.**

## 111. The pair quantities and the r-first dual (`NTPairs`)

- **Definitions:** `GoodPair` and the boxes, then Λ_∀, Λ_most(·; A) and Λ_∃.
- **The chain and the link:** Λ_∀ ≤ Λ_most ≤ Λ_∃, and μ\*_dec ≥ n·Λ_∃/8.
- **Input theorems:**
  - ERH-type interval input ⇒ Λ_∀ ≥ Y;
  - level input at A + 3 ⇒ Λ_most(·; A) ≥ Y;
  - exponent forms: Bombieri–Vinogradov gives Λ_most ≥ n^β for β < 1/4, and E–H for β < 1/2.
- **The r-first dual:** `rFirst`, with μ\*_dec ≥ gbound at P = rFirst. Balog–Sárközy plus the window input give rFirst ≥ n^γ for almost all n, every γ < 1.
- **Refactor in `NTLevel`:** `level_sizes` and `box_cards` were extracted from `level_expo` and `level_gadget`.
- **The two routes bound different quantities:**
  - pair-first bounds Λ, for all large n, capped near n^{1/2} (heuristic);
  - r-first bounds rFirst, for almost all n, reaching exponent 1.
- **Computing Λ** needs dyadic, constant-free boxes (note §7).
- **Axioms:** propext, Classical.choice and Quot.sound only.
- **Main documents not updated, as agreed.**

## 112. The box ratio as a parameter

- **Definitions:** `pBox`, `qBox`, `badPairs`, `lamAll`, `lamMost` and `lamEx` now take a box ratio C, with p ∈ (y, C·y] and q ∈ (C·y, C²·y]. The range condition is 4 ≤ y, C ≤ y, 4C·y ≤ n.
- **Where C is needed:** the chain and μ\*_dec ≥ n·Λ_∃/8 need only C ≥ 2. The input theorems need C ≥ 32 for Chebyshev, with the size conditions in `SizeCond` (`pair_sizes` gives them for ⌊n^β⌋ at any C).
- **New:** `pair_modulus_gt`, `pairs_out_of_scope` and `sizeCond_sq_le`. Every box modulus exceeds C·y², and the certified y is at most (E(n)/C³)^{1/2}, so no choice of C moves an exponent.
- **The argument is recorded in the note:** improving the exponents needs a larger level ϑ (note §5.3), not a better constant.
- **The computation can use C = 2** (note §7).

## 113. The availability cap

- **`lamMost_cap` and `lamAll_cap`:** for every δ > 0, Λ_most(C, A; n) and Λ_∀(C; n) are at most n^{1/2+δ} for all large n. No arithmetic input is used.
- **The proof** ignores whether r is prime. For fixed p there are at most n/(2p) + 1 candidate r in the class, and each r − 1 has at most log n/log y prime factors above y. So for y ≥ n^{1/2+δ} at most half the q-box can be good.
- **Consequence:** the pair-first route can never certify more than n^{3/2+o(1)}, i.e. AL-exponent 3/4, whatever the input. Λ_∃ is not capped.
- **Next:** the Chowla (least-prime) variant, then the Montgomery-type row.

## 114. Chowla and Montgomery-type rows for the pair quantities

- **The least-prime variant:**
  - `GoodPairLP`: a prime r with p·q ≤ r ≤ n/2, r ∤ n, in the CRT class;
  - `lamLP`, with μ\*_dec ≥ min(n·Λ_LP/8, Λ_LP³) and the trivial cap C·Λ_LP² ≤ n/2;
  - `lp_good_of_linnik`: BBKN's t-trick with t = 7, for one pair;
  - **`lamLP_chowla`**: Chowla (every ε) gives Λ_LP ≥ n^β for every β < 1/2.
- **Λ_∀ rows:**
  - **`lamAll_erh`**: β < 1/4;
  - `HypMontgomeryAP` (every class mod m ≤ x^{1−ε} has a prime in [x/4, x/2]), with **`lamAll_montgomery`**: β < 1/2.
- **The pair-first route is now complete:**
  - each quantity has its availability cap n^{1/2+o(1)};
  - each quantity has the conjecture that reaches the cap: Montgomery-type for Λ_∀, E–H for Λ_most, Chowla for Λ_LP;
  - ERH and Bombieri–Vinogradov reach n^{1/4}.

  The summary table is in note §5.5.
- **Axioms:** propext, Classical.choice and Quot.sound only.
- **Main documents not yet updated.**

## 115. The two tests: computing the pair quantities, and the r-first side

- **Computation** (`scripts/pair_quantities.c`, C = 2, five n up to 10⁷):
  - Λ_{1/2} matches the a priori Poisson prediction (n/(12.5·log n))^{1/2} to within the grid.
  - Exponents are 0.23–0.34, approaching 1/2 only logarithmically.
  - Λ_∀ sits a factor of 2.5–3 below Λ_{1/2}.
  - rFirst sits at its trivial ceiling of 7n/16 for odd n and 7n/8 for even n.
- **Lean:**
  - `rFirst_ge_of_decompG` and `rFirst_level`;
  - `rFirst_bv` (all large n, β < 1/4) and `rFirst_eh` (β < 1/2);
  - `rFirst_le` (the trivial cap).
- **The quantifier gap on rFirst:** all large n is known at 1/4 unconditionally, almost all n at every exponent below 1. The objects match the numbers, and the r-first side loses nothing numerically.
- **Note:** results in `decomposition-value.md` §7 and §5.2.

## 116. μ\*_dec versus μ\*, the μ\*_dec rows, and main-document pointers

- **`decomposition-value.md` §1 now states what μ\*_dec is for.**
  - It is a convenience through which proofs factor, graspable with only Part E's two constructions and none of `enumeration-proof.md`.
  - It is not a quantity of computational interest, since μ\* = B is known exactly on n ≤ 10⁶.
- **New §4.1 on the gap:**
  - where it comes from: multi-part, fused and fallback configurations;
  - how large it is: equality at 70–82% of n ≥ 1000, worst ratio 0.144 rising to 0.25, floors 0.0432 against 0.0462;
  - what it could affect: only coefficient values, never exponents.
- **Correction in §4:** the `mu_bound` column is μ\* itself on this range, not just a certified bound.
- **Lean (`NTPairs`):** the rows on μ\*_dec, namely `dec_bv`, `dec_erh`, `dec_eh`, `dec_montgomery`, `dec_chowla` and `dec_window`.
- **Pointers added:** `arithmetic-of-density.md` §3.6 and the project plan now point to `decomposition-value.md`.
- **Deferred:** Bhargava's Prop. 3. A faithful statement needs Buchstab's function and smooth weights, neither of which is in Mathlib.

## 117. Montgomery-type implies Chowla; a markdown fix

- **`montgomery_linnik`:** `HypMontgomeryAP` gives `LinnikInput (1 + ε′) C` for every ε′ > 0, with C = X₀ + 2.
- **So the Λ_∀ row subsumes the Λ_LP row.** The converse fails as stated: Chowla is a first-occurrence bound. The note has the explanation in §5.5.
- **Markdown fix:** two doubled backslashes before μ's star in note §5.5 are now single.
- **Axioms:** propext, Classical.choice and Quot.sound only.

## 118. Bhargava's Proposition 3 (MR) as a named hypothesis

- **New `NTMarked.lean`:** MR stated with Bhargava's §3 definitions:
  - the marked groups, Vᵢ, ωᵢ and 𝒲;
  - R_γ and B_γ, with Buchstab's function given by its integral equation;
  - Ψ smooth with tsupport ⊆ (1, 2);
  - ℂ-valued b and F.

  The quantifier order follows the paper: K₀, then K and the band exponents, then one C and one X₀ for all dyads, intervals, coefficients and invariant selectors.
- **Further hypotheses and theorems:**
  - `HypBhargavaDeduction` (his §§4–9, MR ⇒ (33)–(34));
  - `row_bhargava_mr` (MR + deduction + Balog–Sárközy ⇒ AA-exp = 1);
  - sanity lemmas on 𝒲 and Buchstab.
- **Checked against the TeX:** `prop:mr`, `eq:marks`, `eq:rough` and `eq:invariance`.
- **Remaining layers back to PD Thm 3.1, not formalised:** the Artin paper's Lemma 10.2 and Prop. 10.3, and Bhargava's deduction of MR from them.

## 119. The non-monotone ladder in Lean: Tiers 1–2 (`NMLadder`)

- **Input:** evasiveness is abstract, with the one hypothesis `HypRV` (non-evasive ⇒ balanced).
- **Tier 1:**
  - `fixed_congr` and `congr_of_balanced`;
  - the rungs `mRung p H K` and the subgroup N\*, with N ≤ N\*;
  - the per-H chain and the global chain `muChain`: μ\*_nm = none ≤ N ≤ N\* ≤ iso, with the cyc rung between none and N (`cyc_between`);
  - the upper rungs CR, CR + bal and NE (the last under `HypRV`);
  - `mRung_bot` (first rung = least edge orbit);
  - `classSize_congr` and `mRung_top` (m_iso(H) = m(p), any p-group).
- **Tier 2:**
  - block groups (one p^a-cycle per block, with or without a fixed vertex) give every rung ≥ p^a for odd p, and ≥ 2^{a−1} for p = 2;
  - hence m(p) ≥ p^a, m(2) ≥ 2^{a−1}, μ\*_nm ≥ p^a and μ\*_{nm,iso} ≥ p^a.
- **Not yet:** the upper halves (m(2) ≤ 2^{a−1}, m(p) ≤ 3p^a, the μ\*_nm formula's upper bound) and hereditary balance.
- **Note:** `rv-mismatched-endpoints.md` has a Lean-status paragraph.
- **Axioms:** propext, Classical.choice and Quot.sound only.

## 120. m(2) = 2^{a−1} exactly (upper half)

- **`mFull_two_eq`:** on an odd number m of blocks of size 2^a, m(2) = 2^{a−1}.
- **The upper half (`mRung_two_le`):**
  - the only short ⟨σ⟩-orbits on edges are the antipodal matchings Aᵢ;
  - a nonempty fixed graph with at most 2^{a−1} edges is some Aᵢ;
  - block swaps carry A₀ to every Aᵢ;
  - so {∅} ∪ the class of A₀ has 1 + m fixed members, an even number.
- **Not yet:** the cone version (n = m·2^a + 1), m(p) ≤ 3p^a, and the μ\*_nm formula's upper bound.
- **Axioms:** propext, Classical.choice and Quot.sound only.

## 121. The cone version, and the μ\*_nm formula's upper half

- **`mFullC_two_eq`:** m(2) = 2^{a−1} at n = m·2^a + 1 (odd m, a ≥ 1). It is the §120 argument with a fixed cone vertex (`optionCongr`).
- **`NMFormula`, `leastOrbit_le_formula`:** for a nontrivial p-group H, either
  - two vertices are fixed, so the least edge orbit is 1; or
  - f ≤ 1 vertices are fixed, the smallest nontrivial vertex orbit has size p^k ∣ n − f, and the least edge orbit is ≤ p^k (odd p) or ≤ p^k/2 (p = 2).
- **Odd p:** the point stabiliser fixes a second point of the orbit.
- **p = 2:** a degree count replaces the note's central involution:
  - the edge-orbit degrees at x inside its orbit A sum to |A| − 1, which is odd;
  - |A|·deg = 2|orbit|, so an odd degree is 1, giving an orbit of |A|/2 edges.
- **`muNm_le`:** μ\*_nm ≤ B for any B ≥ 1 bounding those values. With the §119 lower bounds, both halves of the formula are now in Lean.
- **Not yet:** m(p) ≤ 3p^a (it needs a Turner-type circulant input and the small-p scan).
- **Axioms:** propext, Classical.choice and Quot.sound only.

## 122. m(p) ≤ 3p for p ≥ 29, from a named circulant input (`NMWindow`)

- **`mFull_le_of_window`:** with disjoint iso-invariant classes avoiding ∅, each with at most E edges, B + 1 of them of residue +u and A of residue −u (u a unit mod p), and A + B + 2 ≥ p, {∅} plus t classes of one sign reaches signed count 0, so m(p) ≤ E.
- **`HypCirculant`:** names the input. It covers the level-p class and the 4- and 6-regular circulant classes, their residues ±k/2 (Lucas, Wilson), and their numbers (Turner per block; the rotation-orbit counts on 2- and 3-subsets of ℤ/q).
- **`mFull_le_three_mul`:** m(p) ≤ 3p for p ≥ 29, via `window_count`.
- **Not yet:** discharging `HypCirculant`; the p ≤ 23 scan; the prime-power case.
- **Axioms:** propext, Classical.choice and Quot.sound only.

## 123. The rotation-orbit counts, proved (`NMOrbits`)

- **`card_orb_mul` (Burnside):** translation acts freely on the full j-subsets of ℤ/q, so the number of orbits times q equals the number of full j-subsets.
- **`card_full_ge`:** for j = 2, 3 there are at most q non-full j-subsets, each a coset of the unique subgroup of order j (`eq_half`, `eq_third`, `nonfull_two`, `nonfull_three`). Hence C(q, j) ≤ |Orb| · q + q.
- **`HypCirculantOrb` and `mFull_le_three_mul_orb`:** the classes are indexed by the orbits, and m(p) ≤ 3p for p ≥ 29. The hypothesis now holds only Turner per block and the Lucas and Wilson residues.
- **Bound used:** the cruder bound q (not q/2 or q/3) on non-full subsets is enough: the window inequality reduces to q² > 12q + 1, true for q ≥ 14.
- **Axioms:** propext, Classical.choice and Quot.sound only.

## 124. The residues, and the prime-power form (`NMWindow`)

- **`res_of_fixed`:** a class whose members all have e edges has residue (−1)^e times its number of members fixed by a p-group H.
- **`HypCirculantCounts`:** keeps only structure. It has orbit-indexed classes with p·s, 3p·s or 2p·s edges (s odd), each with k·q members fixed by H (k prime to p).
- **Uniform counting:** the level-p class is counted through its fixed members too. So the p-cycle count, Lucas and Wilson all drop out. `choose_lucas` (C(kp + r, p) ≡ k) is proved but no longer needed.
- **`toOrb`:** derives the residues, u = −kq (≡ k/2) and −u.
- **`mFull_le_three_mul_counts`:** m(p) ≤ 3p·s for p ≥ 29.
- **`mFull_le_three_pow`:** with s = p^{a−1}, m(p) ≤ 3p^a for p ≥ 29.
- **Left in the hypothesis:** Turner per block, i.e. which H-fixed graphs lie in which class.
- **Axioms:** propext, Classical.choice and Quot.sound only.

## 125. Lean tidy-up

- **`LemmaB.mem_zpowers_of_orderOf_eq`:** now proved from Mathlib's `IsCyclic.subgroup_eq_iff_card_eq`: ⟨y⟩ = ⟨z⟩ since both have order r. This replaces the hand count of r-th roots of unity. The `0 < r` argument is kept (as `_hr`) so callers are unchanged.
- **`NMLadder.leastOrbit_ge`:** now a one-line corollary of `orbE_card_ge`, which was a verbatim copy of its body. `orbE_card_ge` moved up to sit before it.
- **Left as is:** `orbV` (in `NMFormula`) stays a `Finset` filter like `orbE`, with `card_orbV` linking it to `MulAction.orbit`. Rewriting both on `MulAction.orbit` would touch every orbit proof for no change in results.
- **Axioms:** unchanged (propext, Classical.choice and Quot.sound).

## 126. A counterexample at degree 15 (3⁴:5)

- **The run.** On the laptop (6 jobs, 150 s per sub-cube), the anti-self-dual sub-split of cubes 199 and 227 was carried out with 265720 = 0 fixed and 8 more classes split. Sub-cube 113 of cube 227 came back OPTIMAL after 157 s, a counterexample; cube 199 stood at 226 of 256 INFEASIBLE when the run stopped.
- **Independent check** (`verify_points_depth.py`, `depth_points.c`, new; output `outputs/rv15_26_counterexample_verify.txt`):
  - the group is closed, transitive and of order 405;
  - f is G-invariant with 2¹⁴ members, f(∅) = 1, f(X) = 0, and it is anti-self-dual;
  - the exact decision-tree depth over all 3¹⁵ subcubes is **D = 14**;
  - controls: OR gives 15, a dictator 1.
- **Shape:** 112 of 224 orbits; every set of size ≤ 2, none of size ≥ 13; not monotone. It is nearly a function of the block pattern (8 of 208 rotation classes split).
- **Consequences:**
  - degree 15 is settled, the first odd degree with a counterexample;
  - so is every multiple of 15, by composition (D ≤ 14m);
  - the minimal-survivor pattern holds at 15 for 3⁴:5, and the nilpotent-number guess is refuted;
  - A₅ at 15 is not searched;
  - the monotone question at 15 is untouched.
- **Docs:** `rv-mismatched-endpoints.md` §§1, 2.4 and 4; `monotone-transitive-note.md` §5b; `small-numbers.md`; `LONG_RUNS.md` cleaned up, with the laptop calibration recorded and a new suggested order.
- **Literature:** a quick search found no earlier odd-degree counterexample. Illies's (1978) is at 12, and the others recorded here are at 6 and 10.

## 127. `LONG_RUNS.md`: explicit commands for what remains

- **New section, "Remaining runs, in suggested order"**, with a full command for each step:
  1. resume the 2⁶:7 split with the WLOG fix;
  2. the anti-self-dual 2⁶:7 split;
  3. the S₄-on-arcs split, with a check on its first log lines;
  4. the other degree-14 minimal survivors;
  5. A₅ at degree 15 (optional).

  The other runs are pointed to their sections, and verification and the verdict lines are described.
- **Checked while writing:**
  - an anti-self-dual f is possible at degree 14 under T(14,21), T(14,6) and T(14,30), since no 7-set is equivalent to its complement there;
  - it is impossible under T(14,10) = PSL(3,2), where 336 of the 3,432 7-sets are equivalent to their complements;
  - T(14,6) is literally a subgroup of T(14,21) in the committed group files.

## 128. The OR-Tools deprecation flood

- **The problem.** On the laptop, the degree-15 run filled `/tmp/nonevasive_split` with about 222 GB, mostly one repeated line: OR-Tools' "NewBoolVar is a deprecated function" warning.
- **The cause** (read in `cp_model.py`). When its `enable_warnings` switch is on, the deprecation wrapper warns and then calls `warnings.simplefilter("default", DeprecationWarning)`. That resets Python's once-per-location registry, so the warning prints on every call, about 94 bytes a time, and a filter set by the script is undone by the next call.
- **The fix.**
  - `ortools_quiet.py` replaces `cp_model`'s reference to the `warnings` module with a no-op, and turns `enable_warnings` off if the switch exists. All 61 scripts that import OR-Tools now import it right after.
  - Test with warnings forced on: 1,000 deprecated calls write 94,000 bytes without it and 0 with it.
- **Splitter.** `nonevasive_split.py` now deletes an INFEASIBLE cube's scratch log and OUT file as soon as the ledger has the row, and cuts any other per-cube log over 5 MB to its last 1 MB. Smoke-tested on the degree-6 A₄ group: the INFEASIBLE cubes' files are gone, and the OPTIMAL cube's are kept.
- **`LONG_RUNS.md`** says `/tmp/nonevasive_split` is safe to delete whenever no split is running.

## 129. The OR-Tools API migration

- **What changed.** Every script that uses OR-Tools (61 files) now calls the snake_case API, with 569 renames:
  - plain renames: `Add` → `add`, `NewBoolVar` → `new_bool_var`, `NewIntVar`, `AddImplication`, `AddBoolOr`/`AddBoolAnd`, `OnlyEnforceIf`, `Solve`, `StatusName`, `Value`, `Minimize`/`Maximize`, the assumption calls and `StopSearch`;
  - properties: `.Index()` → `.index`, `.Proto()` → `.proto`, `.ObjectiveValue()` → `.objective_value`;
  - negation: `.Not()` → `.negated()`.
- **How the mapping was built.** The table came from `cp_model.py` itself: the pre-PEP 8 names it generates, its `@deprecated` methods, and the CamelCase methods of IntVar, Constraint and CpSolver that have a snake_case twin. Every CamelCase call left in these files is now a non-OR-Tools name (CpModel, Counter, Graph and so on).
- **`ortools_quiet.py`** stays as the safety net. With `ORTOOLS_STRICT=1`, a deprecated call raises instead; positive control: `NewBoolVar` raises.
- **Checks.**
  - Before/after on a battery, the new code run with `ORTOOLS_STRICT=1`, gave the same outputs: `nonevasive_search.py` at n = 4, the degree-6 A₄ split (counterexample found), `cyclic_chi_small.py 30 5`, `rv_element_congruences.py` on A₄, `lemma_c_check.py 3 4` and `crt_pure_check.py 3 4`.
  - **Byte-identical models.** The CP-SAT models built by the old and new `nonevasive_search.py` were exported (via `export_to_file`, hooked in front of the solve) and compared: identical at n = 4 (17,826 bytes) and on the degree-15 counterexample cube with `SELFDUAL=plain` and its full FIX string (33,636,744 bytes), the latter also under `ORTOOLS_STRICT=1`. So the solver sees exactly the same problem. A re-solve of that cube on the cloud's 2 cores did not finish in 1,800 s; on the laptop it took 157 s.
- **A bug found on the way.** `cyclic_chi_small.py` never imported `sys` or `itertools`, so it could not have run as committed. Fixed; `30 5` gives FEASIBLE (reported OPTIMAL) again.

## 130. Henriksson's counterexample to the monotone weakly symmetric conjecture

- **What was read.** Henriksson's preprint and Lean repo (github.com/ad-he-nx/rivest-vuillemin-lean), cloned and analysed. The write-up is the new `henriksson-counterexample.md`. Updates went to:
  - `monotone-transitive-note.md` §6, a status box;
  - `hardness-of-evasiveness.md` §4 item 2;
  - `orbital-evasiveness-notes.md`, the ladder paragraph and §7.9;
  - `small-numbers.md`, n = 15;
  - `literature-findings.md` §§30–33.
- **The size, computed here.** The paper does not state m. Replaying the 475-move certificate and simulating the Lean transfer lemma gives 149 ghost/dual pairs, u = 360 · 2¹⁴⁹ and log₂ log₂ log₂ m ≈ 156.5 (`henriksson_size.py`, `outputs/henriksson_size.txt`). Reordering the certificate would cut this to about 5 pairs.
- **Two consequences drawn here.**
  - The step from collapsible to non-evasive, and Lemmas 2–3, are general.
  - So, for vertex-homogeneous complexes, the ladder collapses existentially down to ℤ-acyclic. This is an inference, with the two checks listed in the note.
- **Our 336 contractible chiral complexes at n = 6** are 15-vertex vertex-homogeneous non-simplices, against the literature's smallest known 60. 156 of the 168 pairs are undecided for collapsibility. If one is collapsible, the gadget gives a counterexample with log₂ m ≈ 128,000. `collapse_exact.py` (new) decides collapsibility exactly. The run is §131.
- **Vipul's prior, recorded.** Checked against the chat transcripts, since the session logs never held it:
  - in part 13 (September 2026) Vipul said the weakly symmetric conjecture felt much less likely than the graph version, and suspected a counterexample;
  - in part 15 (October) I put it near even odds, and predicted that a first counterexample would be large and come from a non-solvable regular action.

  The notes' "may simply be true" (`hardness-of-evasiveness.md`) was a grudging concession, not a prior.
- **Framing points from the discussion:**
  - the counterexample means any proof for graphs must use structure specific to S_n acting on pairs, so the arithmetic here may be capturing what matters rather than being overkill;
  - progress came from removing one obstruction after another at the price of size, not from improving a quantity, which answers the "binary feel" of the rungs;
  - nothing in the construction transfers to graphs or k-uniform hypergraphs: the symmetries act independently on the pieces of a coordinate, and the groups are imprimitive.
- **Provenance** is recorded factually in the note's §7 (disclosed AI assistance; many Lean repositories from the same author; the parallel Adiprasito–Benedetti–Menara announcement). Speculation about the author's process is deliberately left out.

## 131. `henriksson-counterexample.md` restructured

- **§2 now leads with the full existential ladder collapse** (old §§2 and 4 merged). The old §2 stated only the top-rung equivalence, which read as if that were all the general lemmas give. The chain ℤ-acyclic → contractible → simple → collapsible → non-evasive is laid out step by step, each step marked general or specific.
- **§3 is the cost of each step** (old §§3 and 5 merged). A table gives what each step of §2 costs and how exact the figure is; Henriksson's instance is worked through it; and what is pending is marked: a rearranged certificate, a smaller group in place of H, and the collapsibility of our chiral seeds.
- **Renumbering.** The later sections move up (arithmetic §4, graphs §5, why missed §6, provenance §7), and the cross-references in `orbital-evasiveness-notes.md`, `monotone-transitive-note.md` and §130 here are updated.
- **Collapsibility run so far.** `collapse_exact.py` (CP-SAT, acyclic matching with one critical vertex) returned UNKNOWN at 1,500 s on 2 cores for both solution 395 (certified non-collapsible, the control) and solution 393 (undecided). So this encoding cannot yet refute collapsibility at about 13,000 faces. The random-restart search (`collapse_random.c`, new and not yet run) is next.

## 132. Random-restart collapses of the 168 contractible chiral pairs

- **`collapse_random.c`** ran 10,000 uniform random greedy collapses per pair, on all 168 (12 certified non-collapsible, 156 undecided), in two parallel halves of about 25 minutes. Controls: a cone collapses in all 1,000 runs, a circle in none.
- **Result: 0 collapses.** The best run on each pair still left 77–98% of its faces, and the certified and undecided pairs look the same (best left 10,021 and 10,365 faces respectively). Output in `outputs/ocr_chiral_pairs6_collapse_random.txt`.
- **Reading.** This is strong evidence, not proof, that none is collapsible. The 15-vertex collapsible seed is unlikely among these. The cheaper route to a much smaller counterexample is now a rearranged expansion-then-collapse certificate for one contractible seed (`henriksson-counterexample.md` §3, "a better seed"). Docs updated: `orbital-evasiveness-notes.md` §7.9 and the note's §3.

## 133. `henriksson-counterexample.md` §3 expanded into §§3.1–3.4

- **Structure.** One subsection per transition of §2: ℤ-acyclic to contractible, contractible to collapsible, collapsible to non-evasive. Each covers the cost, the room for tightening (in general and for particular seeds), and examples that bypass the step. §3.4 compares six routes in one table.
- **Points worked out for this.**
  - *Suspension costs a factor of 4–8 in u*, so in the exponent of log₂ m. It is unnecessary in practice, since contractible seeds are common (Lutz's series, our 336 chiral ones).
  - *Collapsible versus merely contractible.* For a collapsible seed K = X. For a merely contractible one the witness contains a dual, so k ≈ 2^u: one extra exponential, intrinsic to this route.
  - *No equivariant certificate.* An equivariant certificate would end at a G-fixed vertex, which a transitive action does not have. So the symmetry repair of Lemma 3 is unavoidable.
  - *A smaller group cannot replace H.* The gᵢ include the transpositions (∗ a) of positions, so any group containing them maps onto Sym(I). The earlier "smaller H" pending item is withdrawn. A smaller *label set* (cosets of a group of order about |V|) might make m polynomial in k; that is unchecked.
- **Scenario figures.** A chiral seed with a rearranged certificate gives log₂ log₂ m ≈ 34.3 (|E| = 0) or 65.5 (|E| = 1). If the seed were collapsible, log₂ m ≈ 1.3 × 10⁵. With the unchecked small-label gadget, m ≈ 3.7 × 10¹⁴.

## 134. Wording fix, and where graph properties stand

- **`henriksson-counterexample.md` §3.1.** The phrase "ℤ-acyclic seeds" for A₅ on 15 points and the chiral n = 5 candidate was wrong. They are ℚ-acyclic with 2-torsion, so they are not ℤ-acyclic, and suspension keeps the torsion. Reworded; the 336 chiral n = 6 complexes are noted as the ℤ-acyclic (indeed contractible) seeds.
- **New opening for §5.** A table compares weakly symmetric functions, chiral graph properties and graph properties on three counts: ℤ-acyclic or contractible examples, non-evasive properties with mismatched endpoints, and monotone non-evasive ones. Graph properties have none of the first two: their highest rung is ℚ-acyclic (P1/P2 at n = 6), and there is no mismatched example for n ≤ 5 or n = 7, with 6 and 11 open. Of the construction's moves, only the Alexander dual stays inside graph properties. So for graphs the gap is double: no seed, and no setting-preserving move. Both points as Vipul summarised them, checked against `small-numbers.md` §2 and `orbital-evasiveness-notes.md` §7.9.

## 135. Long-run additions

- **`LONG_RUNS.md`** has two new items. 0: build Henriksson's Lean project on the laptop and record the axiom audit. 1c: exact collapsibility, with the control 395 first and then 393, at 4 hours and 8 workers each.
- **`collapse_exact.py`** takes an optional worker count as its fifth argument.
- **Not added yet:** the certificate search for solution 397 (a short expansion-then-collapse sequence). It needs a script first, and is listed as pending in `henriksson-counterexample.md` §3.2.

## 136. The core of Henriksson's function

- **Motivation.** Vipul asked whether a converse holds: does a large non-evasive example contain a much smaller one at the same or a lower tier, as a subquotient? The one known symmetry-preserving reduction is Barmak–Minian's core, the quotient by dominated vertices. Links of queried vertices are smaller and non-evasive, but keep only a point stabiliser's symmetry.
- **The core of the gadget, worked out** (`henriksson-counterexample.md` §3.3).
  - Twins are the bits with the same (s, v, t) and the same translate of L∗; there is no further domination. So m_core = 6 · |V| · |H : Stab_H(L∗)|.
  - The number of translates is a multinomial over Aut(K)-orbit types times Π|τ|^{n_τ}, which is at least |I|!.
  - So the core removes the tags and the Aut(K)^{|I|} factor, but keeps the factorial. The triple-exponential estimate for Henriksson's instance stands.
  - For a collapsible 15-vertex seed, log₂ m_core ≥ 73,100.
  - One assumption: distinct assignments give distinct families.
- **Consequence for the "small labels" idea.** The factorial counts the distinct conditions the function imposes, so it is intrinsic to this gadget's function, not to how the bits are labelled. A smaller version needs a modified gadget with a smaller, still transitive, set of conditions. The §3.3 text and the §3.4 table now say so.
- **Tier by tier.** Contractible ⟹ a much smaller ℤ-acyclic example fails on our data: no ℤ-acyclic examples at the small degrees searched, and contractible arrives together with ℤ-acyclic at 15. Collapsible ⟹ a much smaller contractible example is unknown. Non-evasive ⟹ a much smaller collapsible example holds only up to the core reduction.

## 137. Forced configurations and primitivity (`henriksson-counterexample.md` §§5.1–5.2)

- **§5.1, forced configurations.**
  - The biclique result (s(n), §9.7 of `orbital-evasiveness-notes.md`) is a lower-rung necessity: it follows from ℤ-acyclicity.
  - Its general form: for each Oliver subgroup, at least one of its orbits lies in the property, so any configuration common to **all** of that subgroup's orbits is forced. Shapes in only some orbits are not (Vipul's correction of a looser first wording). The common shape is a biclique for graphs, supplied under the BCG hypotheses by one Oliver group for all (a, b) with a + b ≤ s(n) at once, since each group's region is a full triangle (§9.7 (c)), and a box for product-structured actions.
  - Henriksson's function meets it on its twin classes (tags, label cosets). So the obstruction is absorbed by redundancy, or by Oliver-poverty after passing to the core.
  - Twin classes form a block system, so a primitive group's complexes have no twins. Graph-property complexes (S_n on pairs is primitive for n ≥ 5) have no room to hide forced configurations.
- **§5.2, primitivity as a barrier.**
  - Transitivity is closed under products, wreath stacking, padding and iteration, which is why it was only a barrier for lack of construction technology.
  - Each of those operations creates blocks, so primitivity forbids construction by composition. The one loophole is product action, which needs interchangeable factors.
  - O'Nan–Scott shows "primitive" is far broader than hypergraphs.
- **Primitivity checked by computation.**
  - Primitive: A₆ on 15 pairs (our contractible seeds), A₅ on 10 pairs (the chiral mismatched examples), and PSL(2,13) = T(14,30).
  - Imprimitive: T(15,26), T(15,5), T(14,10), T(14,21) and T(14,6).
- **Vipul's prior is recorded:** for primitive actions, no recipe, and any counterexamples are arithmetic coincidences. So is the assessment: probably true for Johnson actions; for primitive actions in general uncertain, somewhat more likely true.

## 138. Linear ARK revisited: lines as bisections, round 2 settled
- **Lines ↔ bisections** (`scripts/linear_bisections.py`). The 35 lines of PG(3, 2) are the 35 bisections of 8 points, with GL(4, 2):2 = S₈ and GL(4, 2) = A₈ (graph isomorphism plus nauty automorphism orders). So linear ARK at (4, 2, 2) is ARK for A₈-invariant bisection properties of 8 points; the S₈ case is a weaker, undecided sub-case. Recorded in `linear-ark.md`.
- **Round 2 at (4, 2, 2): feasible, then refuted.** `linear_ark_42.py` now reads `SOLVER_SECONDS` and `WORKERS`. At 2,400 s on 4 workers, the system was OPTIMAL after 8 closure rounds, giving 20 maximal classes. The verifier passes every H with at most 17 orbits and fails 316 partitions at 21, 23 and 35 orbits.
- **Round 3 prepared.** The verifier takes `VERIFY_CUT`. At 23 it appended 315 violators (51 conditions after dedupe). The class enumeration was stopped after about 20 cloud minutes; the loop is moved to the laptop in `LONG_RUNS.md`.
- **Commentary, unrecorded in notes beyond this:** Grassmann actions are primitive, so §5.2 of `henriksson-counterexample.md` applies; with μ\*_lin capped near N^{1/2}, linear ARK isolates the primitivity barrier from the arithmetic one.
- **s′(n), a property-side variant of s(n)** (`orbital-evasiveness-notes.md` §9.7). It is the largest t such that every K_{a,b} with a + b ≤ t lies in every Oliver-resistant graph property, with the group allowed to depend on (a, b). s ≤ s′ always. Vipul observed that groups cannot combine: the K_{a,b}-free property is monotone decreasing, so K_{a,b} is forced iff a single Oliver group forces it (unlike OCR's non-monotone χ conditions). The only gap is single groups with non-2-homogeneous blocks, at most about 2√n, so s′ = s whenever s(n) > 2√n + 1, given §9.7 (d). This came up because Vipul had read s(n) this way.
- **When s′ = s is immediate.** Under (BCG), at once (s linear). No tier in the arithmetic table supplies structured groups. The all-large (Chowla, E–H level) and almost-all rows all take r ≡ 1 (mod q) or q^e ≥ r^α at unbounded cofactor, so η → 0, the foreign block is pseudorandom, and the group does not count for s. The all-large tier reaches at most about √n toward s′, by (d) (an upper bound; supply unchecked). This corrects two earlier drafts in this turn that assumed those groups were structured; the error was caught by checking §9.7's η criterion.

## 139. Pending: lower bounds on s′(n) outside (BCG)
- Added `pending-checks.md` A56. No tier in the arithmetic table supplies structured (η = 1) groups, so s(n) has no proved lower bound short of (BCG).
- Vipul pointed out that density and Weil still bound **s′**. KST and Weil give balanced bicliques of size about log n / log k in a foreign class of index k. That is constant under every tier except Elliott–Halberstam almost-all, where it grows past every constant. Logarithmic s′ needs index n^{o(1)}; linear needs (BCG).
- The open gap is log n versus n^δ. The item records three routes. Summary line added to §9.7.

## 140. Henriksson's Lean proof built and audited
- Vipul ran the build on the M5 Air: SSH clone, then `lake exe cache get`, `lake build Challenge Solution` and `python3 scripts/audit.py`, each separately. The build completed (2,092 jobs). The three theorems depend only on `propext`, `Classical.choice` and `Quot.sound`, and the warnings are deprecations and style lints. The checkout is 7.2 GB, almost all of it `.lake/`.
- `lake comparator` (Linux only) was not run. In its place, the proof library's definitions and statements were compared with `Challenge.lean` by hand (identical), and the proof files were searched for escape hatches (none).
- Recorded in `henriksson-counterexample.md` (status row and §7). Item 0 removed from `LONG_RUNS.md`.

## 141. Degree 14 settled: a counterexample under 2⁶:7
- **The run.** Vipul resumed the WLOG-fixed K = 8 split under T(14,21) on the M5 Air (600 s per cube, 6 jobs). Cube 151 came back OPTIMAL after 212 s (`outputs/split_grp_14_21.txt_k8_fix1093-1_cube151.out`, 152 class representatives).
- **Checked independently** (`verify_points_depth.py`; `outputs/rv14_21_counterexample_verify.txt`). Order 448, closed and transitive; 8,416 members; f(∅) = 1, f(X) = 0; not anti-self-dual; D = 13. The controls behave.
- **Also under 2³:7 = T(14,6), a minimal survivor.** Its group file is contained in T(14,21)'s, and the check with all members listed gives D = 13. A first run that closed only the representatives under the smaller group built a different function (5,048 members, D = 14). Noted in §4, so that check is not misread.
- **Consequences.** Every degree up to 19 is settled. The 2^{q−1}:q guess holds at q = 7. The Lovász–Young counterexample is now constructed. Recorded in `rv-mismatched-endpoints.md` (status line, table, §4) and `small-numbers.md`. `LONG_RUNS.md` items 1 and 1b are replaced by an optional run on PSL(2,13) and PSL(3,2).

## 142. Degree 14: PSL(2,13) carries no counterexample; PSL(3,2) partly searched
- **PSL(2,13) = T(14,30)** (Vipul's laptop run). K = 8 split, 52 complete classes, all 256 cubes INFEASIBLE in 91 s. No counterexample under it.
- **PSL(3,2) = T(14,10)** (cloud, 2 jobs, 300 s). 156 complete classes. 172 of 256 cubes are INFEASIBLE at about 10 s each; cubes 162 and 163 are UNKNOWN at 300 s, and 82 have not run. Each restart re-attempts the UNKNOWN cubes first, so the rest moved to the laptop (`LONG_RUNS.md` item 1, at 1,800 s).
- Recorded in `rv-mismatched-endpoints.md` (table and §4) and `small-numbers.md`.

## 143. PSL(3,2) at degree 14: 12 hard cubes, two sub-split regions
- Vipul's laptop run at 1,800 s left 244 of 256 cubes INFEASIBLE and 12 UNKNOWN. These all share singleton = 1, co-singleton = 0, class 4 = 1 and class 265720 = 0. They split into two regions: 2188 = 1 (cubes 176–183) and 2188 = 0, 13 = 1 (cubes 162, 163, 166, 167). Two `--extra-fix` sub-splits therefore cover exactly the open cubes.
- Cloud calibration of region B (`--ends`, 120 s per sub-cube, 2 jobs): 16 of the first 23 sub-cubes INFEASIBLE, 7 UNKNOWN. The commands for both regions are in `LONG_RUNS.md` item 1, at 600 s per sub-cube.

## 144. PSL(3,2) at degree 14 parked: splitting does not converge
- **Region B, all 256 sub-cubes** (Vipul's laptop, final pass at 30 s): 208 INFEASIBLE. The 48 UNKNOWN are exactly C1 (2191 = 264991 = 796432 = 0; 32) and C2 (2191 = 0, 264991 = 796432 = 1, 88573 = 0; 16).
- **A correction.** The rule I first gave, "2191 = 0 and 264991 = 0", fitted only the first 91 sub-cubes, which all had 796432 = 0. Its proposed core command would have rerun 32 settled sub-cubes and missed C2. The lesson: check a pattern against the whole ledger before calling it a rule.
- **C1 sub-split at 600 s**, stopped by Vipul after 76 of 256: 16 INFEASIBLE (about 5 s each; in this sample exactly 85 = 0, 88573 = 1, 265639 = 1), 60 UNKNOWN at the limit. Bimodal, and the open fraction grows with depth (12/256, then 48/256, then 60/76), so further splitting would multiply work.
- **Decision.** PSL(3,2) is recorded as open, and `LONG_RUNS.md` item 1 now says not to resume. Revisit only with a different method. Recorded in `rv-mismatched-endpoints.md` §4 and `small-numbers.md`.

## 145. LONG_RUNS reordered
- At Vipul's request, the suggested order now matches the recommendation: 1 linear ARK round 3 at (4, 2, 2), the one run whose outcome changes a note's status; 2 exact collapsibility (formerly 1c); 3 digraphs at n = 4; 4 A₅ at degree 15; 5 the rest. PSL(3,2) moved to a "Parked" entry at the end.
- The stale item "other minimal survivors at degree 14" is removed: 2³:7 carries a counterexample, PSL(2,13) none, and PSL(3,2) is parked.

## 146. Linear ARK round 3: first attempt stopped; script made resumable
- Vipul's laptop run (8 workers, unlimited solve time) found 125,127 classes and 51 conditions. The closure loop ran 14 rounds in about 7 hours. Families alternated between about 300 and about 124,800 classes, with violation counts from 2 to 34,287, so there was no convergence. Rounds 8–10 looked like settling into the near-full basin, but round 13 broke that. Stopped.
- `linear_ark_42.py` now appends each round's added containments to `outputs/linear_ark_42_learned.txt` (as canonical-mask pairs) and reloads them at startup. These are exact containments, valid whatever the conditions, so reloading is sound. It also takes `OBJECTIVE=min|max`, which needs a finite `SOLVER_SECONDS`.
- `LONG_RUNS.md` item 1 now runs with `OBJECTIVE=max SOLVER_SECONDS=1800`. Recorded in `linear-ark.md`.

## 147. Linear ARK round 3: FEASIBLE near-full family; a complement verifier
- **Round 3, second attempt** (Vipul's laptop, `OBJECTIVE=max SOLVER_SECONDS=1800`): it converged in 2 rounds (3 learned containments, then 0 violations), OPTIMAL. The surviving family has 124,863 of 125,127 classes and 29 maximal classes (largest 30 lines; smallest excluded class 21 lines).
- **The old verifier cannot handle it.** It enumerates every member, here most of the 2³⁵ configurations, and it ran 18 minutes in the cloud without finishing the down-closure. New `scripts/linear_ark_42_verify_co.py` computes χ(P^H) = 1 − Σ over non-members, enumerated top-down. Membership is an exact test against GL-images of the 29 maximal classes, memoised by canonical form. It takes `JOBS`, `MAX_ORBITS` and `MAX_NONMEMBERS`, and prints violations as found.
- **Checks.** It matches the old verifier on the round-2 family up to 13 orbits (all χ = 1). Direct and complement sums agree on round-3 13-orbit partitions. On round 2's known 21-orbit violator both give χ = −95, the old verifier's value, so the membership test is right where χ ≠ 1.
- **No result yet.** In the cloud it processed all 6,983 partitions with at most 17 orbits and 68 of the 210 with 21 orbits in about 2 hours, but the first version printed χ only at the end, so nothing is known from that run. The rest moved to the laptop (`LONG_RUNS.md` item 1).

## 148. Linear ARK round 3 refuted at H = 1; the free-orbit blind spot
- **Complement verification** (Vipul's laptop, 6 jobs): χ(P^H) = 1 for all 7,298 partitions with 2 to 23 orbits, but χ(P) = −20,159 = 1 − |GL(4,2)| at H = 1. So the round-3 family is refuted.
- **Reading.** The miss is one free GL-orbit's worth. Free orbits have no member fixed by any nontrivial subgroup, so every χ(P^H) with H ≠ 1 is blind to them. The H = 1 condition has to be imposed separately.
- **Repair search.** No maximal class is free (smallest stabiliser 2). Of the 45 classes one line above the maximal ones, 2 have all facets in P, and neither is free and odd. So there is no one-step repair; broader repairs were not searched.
- **Script guard.** `linear_ark_42.py` skips verifier conditions with more than `MAX_EXTRA_ORBITS` (default 23) orbits. The appended H = 1 partition would otherwise mean a loop over 2³⁵ subsets. Three options for imposing χ(P) = 1 are in `linear-ark.md`; `LONG_RUNS.md` item 1 is on hold.

## 149. The round-3 family on §7.2's rungs; χ ≡ 1 modulo the group order
- Vipul's observation: the round-3 family has χ(P) ≡ 1 modulo \|GL(4,2)\|, stronger than small global-χ-resistance. The two rungs are now defined for weakly symmetric functions in `orbital-evasiveness-notes.md` §7.2: **group-order global-χ-resistant** means χ ≡ 1 (mod \|G\|), and **small global-χ-resistant** means χ ≡ 1 modulo each prime dividing \|G\|, which for S_n is the old "every p ≤ n".
- **New fact 9** (§7.2): χ = 1 on every nontrivial cyclic subgroup ⇒ χ(Δ_P) ≡ 1 (mod \|G\|), by Burnside's lemma applied to Lefschetz numbers after subdivision. It consumes only ℚ-acyclicity, and it explains the round-3 family: the trivial group is in `P_list`, so every cyclic ⟨g⟩ was tested.
- **Open, recorded in `linear-ark.md`:** whether the family is nontrivial-top Oliver-χ-resistant. Its tested subgroups are all p-by-cyclic and all pass. The full p-by-cyclic list would settle it through fact 5. Vipul guesses it is.

## 150. The round-3 family on every p-by-cyclic subgroup
- **`scripts/linear_ark_42_pcyclic.py`** enumerates every p-by-cyclic subgroup of GL(4,2): all 225 subgroups of the unitriangular Sylow 2, the Sylow 3's 6 subgroups, C₅ and C₇, each extended by every normalising element. That gives 8,511 orbit partitions, reduced by an exact canonical form to 67 conjugacy classes. 56 were already tested (matching the note) and 11 are new.
- **`linear_ark_42_verify_co.py`** now takes `PARTITIONS=FILE`. On the 11 new classes, 10 give χ = 1, and one gives **χ = 17** at H ≅ 2³ (order 8, N(H) of order 64), confirmed by a direct sum.
- **Verdict.** Not Oliver-χ-resistant, and not 𝔽₂-acyclic (Smith at a 2-group), even setting the global χ aside. But nontrivial-top Oliver-χ-resistant: the only failing cores are 1 (χ − 1 = −20,160) and 2³ (χ − 1 = 16, only 2-tops over it). Vipul's guess holds for the nontrivial-top rung. Cyclic χ-resistance was already settled (every g tested).
- Recorded in `linear-ark.md` and as a separation in `orbital-evasiveness-notes.md` §7.2 fact 9.

## 151. The lower rungs in the Burnside-ring language
- Vipul noticed that the §7.2 rungs below Oliver-χ (small global, nontrivial-top) were set aside when `threshold-beyond-mu.md` went upward, and asked whether they are worth extending.
- **`burnside-ring-view.md` §2.1** (new) places them as projections of the mark vector:
  - the cyclic marks fix the global residue mod |G| (a Dress congruence; §7.2 fact 9), so the global condition's extra content is one integer, the count of free orbits;
  - nontrivial-top sees each p-by-cyclic mark φ_K only modulo m(K), the product of the primes with q-tops over K.

  Round 3's family sits in both gaps (φ_1 = 1 − |G|; φ at 2³ = 17 with m = 2).
- **Assessment.** Structurally saturated. Numerically open whether these rungs ever give a smaller min–max than M\*_OCR: `pending-checks.md` A57, cheapest on the chiral n = 6 enumeration.

## 152. The lower rungs, computed at n = 6
- **`ocr_small.py`** gets `MODE=ntop|cyc`. Top primes are computed from generators, as the primes q with O^q(K) a proper p-by-cyclic subgroup. **`forcing_exact.py`** gets the same modes, with primes and cyclicity for `tom6_arcs.txt` rows from `scripts/tom6_arcs_match_rows.py`, which matches rows by canonical arc-orbit partition.
- **The full mode reproduces** M\*_OCR = 9 (graphs) and 6 (chiral).
- **Results** (`outputs/lower_rungs_n6.txt`): M\*_ntop = M\*_OCR in all three settings (9, 6, 12); M\*_cyc = 6 in all three. So the nontrivial-top congruences carry the whole min–max at n = 6, and the cyclic and group-order rungs lose a lot.
- **A side finding:** the GAP exports' top-prime field is incomplete at orders 18 and 24. For example, it omits q = 2 for C₂ × A₄.
- **A correction:** the first draft of A57 called the chiral check a filter over the 7,894 OCR properties. Vipul pointed out that the weaker rungs have larger solution sets, so it is not. Recorded in `burnside-ring-view.md` §2.1 and A57.

## 153. `small-numbers.md` brought up to date on the χ rungs
- Henriksson's counterexample is now "known, Lean-verified" rather than "claimed", in both places.
- The n = 6 entry gets a lower-rungs table (M\*_cyc, M\*_ntop, M\*_OCR for graphs, chiral and digraphs).
- New §8 collects the global-χ rungs: their definitions, what each rung can see (the cyclic marks fix the residue mod |G|; free orbits; nontrivial-top's blind cores), a table of where a rung caught or missed something (n = 10 battery, linear round 3, n = 6), and four lessons.

## 154. The lower rungs on the max–min side
- Vipul asked why only the M\* side was covered. Answer, recorded in `threshold-beyond-mu.md` §1 item 1 and `small-numbers.md` §8: μ\* ≤ μ\*_ntop ≤ μ\*_χ. The lower bound holds because a void fixed complex fails every congruence; the upper because congruences are weaker than the exact condition. The same holds for the per-group cyclic rung. So wherever μ\*_χ = μ\* (n = 6, 10, 12), the per-group lower rungs equal μ\*. The global rung's per-group value is already G\*; its relaxations (mod |G|, mod small primes) are not computed.

## 155. Why Maynard-type sieves cannot supply bounded-cofactor pairs, sharpened
- Vipul's point: the bounded-cofactor relation is not transitive, unlike differences of translates, so "at least two of many forms prime" does not help; what the reduction needs is a disjunction over designated pairs.
- Made precise in `arithmetic-of-density.md` §6, after the existing Zhang-style remark. For any polynomial forms, the graph of pairs with f_j − 1 = d·f_i^a is triangle-free: it is acyclically oriented, and a transitive triangle would need f_j^b to divide c·f_i^s although f_j ≡ 1 (mod f_i). So it has independent sets of size ≫ √(k log k), far above Maynard–Tao's m ≍ log k. The guaranteed primes can therefore always avoid every good pair, whatever the forms. The scope (pairwise only; designated-form sieves excluded) is stated there.

## 156. Naming: Dickson, parametric Dickson, and what the coefficients change
- Vipul asked whether non-unit leading coefficients, not only the parametric aspect, take (PHL) outside classical Hardy–Littlewood, and whether "parametric Bateman–Horn, existence only, linear" is the right description.
- `parametric-hardy-littlewood.md` already follows the Green–Tao usage (arbitrary coefficients). Added there:
  - the fixed-linear cell now names Dickson's conjecture (qualitative) and Bateman–Horn in degree 1 (quantitative), with the k-tuples conjecture as its translate case;
  - the project's positivity form is parametric Dickson;
  - coefficients ≠ 1 do not change difficulty (Sophie Germain ≈ twin primes); the target n and designated pairs do.
- On Maynard–Tao with general forms: equal leading coefficients give bounded gaps (differences compose). Unequal ones give "some relation α p′ − β p = γ from a finite list", which does not compress. Ours (p′ = dp + 1) is not closed under composition: the triangle-free argument of §155.

## 157. Exact collapsibility parked: the control stays UNKNOWN at 4 hours
- Vipul's laptop run of `collapse_exact.py` on solution 395, the certified non-collapsible control (13,023 faces, 74,505 candidate pairs), returned UNKNOWN at 14,400 s on 8 workers, as at 1,500 s in the cloud. 393 was stopped before it ran.
- `LONG_RUNS.md` item 2 is parked, pending a stronger encoding (symmetry-breaking, or a discrete-Morse certificate formulation). Recorded in `orbital-evasiveness-notes.md` §7.9.

## 158. Digraphs at n = 4 parked
- Vipul's laptop run of the K = 8 split under S₄ on the 12 arcs: first at 3,600 s per cube, stopped after six cubes timed out, then at Vipul's suggestion resumed at 60 s to map the rest quickly.
- Final: 204 INFEASIBLE, 52 UNKNOWN. Only 64 cubes are live (singleton in, co-singleton out). 52 of them are hard: all 32 with class 30 = 1 and 20 of 32 with 30 = 0, checked on the whole ledger, with no smaller isolating conjunction. The timing is bimodal.
- Same shape as PSL(3,2), so parked without a sub-split. Recorded in `rv-mismatched-endpoints.md` and `LONG_RUNS.md` item 3; the directed chiral variant (A₄) remains untried.

## 159. A₅ at degree 15 first pass; a root-refutation probe; Sherali–Adams at any level
- **A₅ (T(15,5)), anti-self-dual split, 60 s per cube** (Vipul's laptop): 688 complete classes, 242 of 256 INFEASIBLE, 14 UNKNOWN. *Unimodal*: every INFEASIBLE cube took 28–40 s, near the limit, and no conjunction of split values contains the 14. A rerun at 600 s is suggested.
- **`nonevasive_split.py --probe [--only i,…]`** (with `PROBE=1` in `nonevasive_search.py`) tests each cube for refutation at the root only.
  - *Digraphs at n = 4:* 44 of 44 live cubes probed matched the ledger (12 root-refuted = INFEASIBLE, 32 need search = UNKNOWN), and 98 dead cubes matched too.
  - *A₅:* the 4 INFEASIBLE cubes probed were root-refuted, and UNKNOWN cube 54 needs search. Five probes were killed for memory in the cloud.
  - *Reading.* Easy cubes are root-refutable, a level-1 (LP plus propagation) phenomenon, as suggested when Vipul asked whether the split connects to Sherali–Adams. But the probe costs 45–80 s per cube, as much as or more than a pilot pass, so `LONG_RUNS.md` now recommends a pilot pass for planning. Probe outputs: `outputs/split_grp_arcs4_S4.txt_k8.ledger.probe` (172 of 256, run stopped), `outputs/split_grp_15_5.txt_k8_ends_selfdual.ledger.probe.only`.
- **`ocr_core12_cert.py --level=L`:** a generic Sherali–Adams builder. It reproduces box + closure at L = 1 and SA2 at L = 2, after fixing an aliasing bug that first made it too strong. The mixed level 3 (`--cl-level=2`) is infeasible at B = 30, so at least 31. Full SA3 at B = 35 (11.6M rows) ran out of memory at 7 GB, and the mixed B = 35 run was lost. Both are in `LONG_RUNS.md` (OCR item 1); recorded in `burnside-ring-view.md` §7.1b.

## 160. A₅ at degree 15 parked
- Second pass at 600 s (Vipul's laptop): none of the 14 UNKNOWN cubes settled, each stopped at the limit. So the run is bimodal after all, with settled cubes at 28–40 s and the rest beyond 600 s. This agrees with the probe's verdict on cube 54.
- Twelve of the 14 pair up with indices summing to 255, possibly through the anti-self-duality; unchecked.
- Recorded in `rv-mismatched-endpoints.md` (table and §4); `LONG_RUNS.md` item 4 is parked.

## 161. LONG_RUNS.md reorganised
- At Vipul's request, *Remaining runs, in suggested order* now lists only runnable items, each with its command:
  1. mixed Sherali–Adams level 3 at n = 12;
  2. full level 3 (only if item 1 is feasible below 35);
  3. G\*(22);
  4. graphs at n = 6, mismatched (bounded first try);
  5. the nm rungs (confirmation).
- The parked and on-hold items (linear ARK; exact collapsibility; digraphs at n = 4; A₅ at degree 15; PSL(3,2) at degree 14) moved to a new *Parked and on hold* section. The stale digraph split line in the graph section now points there, and the scope line covers the OCR and linear-ARK sections.

## 162. Full Sherali–Adams level 3 at n = 12: feasible at 35
- Vipul's laptop run of the full level-3 relaxation (11.6M rows, about an hour) is **feasible at B = 35** (`outputs/ocr_core12_sa3.txt`). So degree-3 products do not capture the whole closure gain to 36 on the 9-group core; the forcing needs degree ≥ 4.
- With the mixed relaxation infeasible at 30 (and full SA3 containing it), full SA3's value lies in 31–35. `LONG_RUNS.md` items 1–2 now pin it: the mixed relaxation at 31–34 upward first, then full SA3 from the mixed value up. Recorded in `burnside-ring-view.md` §7.1b.

## 163. The mixed level-3 relaxation reaches 33
- Vipul's laptop run: the mixed relaxation (level 3 on equations, level 2 on containments) is infeasible at 31 and 32 and feasible at 33 (`outputs/ocr_core12_sa3_mixed.txt`). So full SA3 is 33, 34 or 35. The class count jumps from 69 to 75 between 32 and 33.
- `burnside-ring-view.md` §7.1b gets a ladder table (box 12, SA2 30, mixed 33, full SA3 33–35, closure 36). `LONG_RUNS.md` item 1 is now full SA3 at 33 and 34, and the later items are renumbered.

## 164. Full Sherali–Adams level 3 at n = 12 is 33
- Vipul's laptop run: full SA3 is feasible at B = 33. With the mixed relaxation infeasible at 32, **full SA3 = 33 = mixed**. So degree-2 products on the containments add nothing; level 3's gain (30 → 33) comes from degree-3 products on the mark equations.
- B = 33, 34 and 35 build the same model (75 classes; none with 34 or 35 edges), so 36 is the next class step. Level 3 misses the closure value by exactly one step, and degree ≥ 4 is needed.
- `burnside-ring-view.md` §7.1b ladder table completed. `LONG_RUNS.md`: the SA item is removed and recorded as done; the others are renumbered (G\*(22) is now item 1).

## 165. G\*(22): the base form is infeasible at E = 12
- Vipul's laptop run (about 2 minutes; the cloud had stopped at 420 s): forced C₁₁(1,2) and C₁₁(1,3) plus a family D of at most 12 edges has no χ = 1 solution (58,211 free classes). So E = 9–12 are all infeasible, and G\*(22) ≥ 22 is still all that is known.
- `LONG_RUNS.md` item 1 now lists three next tries: the optional 22-cycle at E = 12; the optional C₁₁ plus cross matching at E = 12; and the base form at E = 13. Recorded in `threshold-beyond-mu.md` §10; output in `outputs/global_chi_circ_22_E12.txt`.
- Try (a), the base form plus the optional 22-cycle at E = 12, is also infeasible (57,997 free classes; `outputs/global_chi_circ_22_E12_a.txt`). Tries (b) and (c) remain in `LONG_RUNS.md` item 1.
- Try (b), the base form plus C₁₁ and a cross matching at E = 12, is infeasible too (56,684 free classes; `outputs/global_chi_circ_22_E12_b.txt`). So every choice of forced part fails at E = 12; (c), the base form at E = 13, is running.
- `global_chi_forced.py` gets `GCDCHECK=1`, a divisibility test without solving: if the gcd of the free classes' signed counts does not divide 1 − χ(forced), no family exists. It reproduces gcd 209 at E = 11 and gives 209 again at E = 13 (240,059 free classes), so the test is inconclusive there; (c) has to be settled by the solve.

## 166. Memory and swap
- The G\*(22) solve at E = 13 with 8 workers thrashed: about 14 GB of RAM and 34 GB of swap, with swapins and swapouts at about 200–280 MB/s each way. Restarted by Vipul with `WORKERS=4`, the swap traffic fell to under 100 pages per interval, the stored swap being idle leftovers.
- Recorded in two places, at Vipul's suggestion:
  - `LONG_RUNS.md` *Monitoring* gains a *Memory and swap* paragraph: how to read `vm_stat`, the thrashing signature, fewer workers as the remedy, and the memory limits met so far. Item 1's E = 13 command now has `WORKERS=4`.
  - `threshold-beyond-mu.md` §9.1 gains *Space as well as time*: what dominates memory (enumerated objects, lifted relaxations, the solver's workers), and how a space shortfall becomes a time cost on a real machine. The table's complexity classes are unchanged; its measured column assumes the working set fits.

## 167. A draft plan for cloud runs
- New `scripts/CLOUD_RUNS.md`, a draft, untried. It covers:
  - the principles: no credentials on the instance, with code in by anonymous clone at a pinned commit and results out by `rsync` pulled from the laptop; every job rehearsed small first; one run directory;
  - the candidate jobs ranked. The n = 10 CSP on the full TOM battery is first: parallel and checkpointed, about 7.6 h on 32 cores by §8.2a's model, and an UNSAT would mean ARK at n = 10. Then linear ARK with χ(P) = 1, and SA level 4, both needing code first;
  - instance choice, a bootstrap that runs the independent checks, `tmux`, monitoring, retrieval and a teardown checklist;
  - the CSP's rehearsal and real commands.
- Vipul's request: a draft to review now, with the actual execution deferred. `LONG_RUNS.md`'s scope line points to it.

## 168. Ternary oriented model: exhaustive n = 4, a mod-p proof at n = 5 and 7
- New `scripts/oriented_sweep.py`: every S_n-invariant, deletion-closed oriented property as a down-set of the isomorphism-class poset, with exact ternary decision-tree depth and a lift test. `WEAK=1` uses the weak nontriviality condition as a control. Results:
  - n = 3: 9 strictly nontrivial properties (3 lifts), 0 non-evasive, matching `directed-graph-properties.md`;
  - **n = 4: 37,378 strictly nontrivial properties (22 lifts), 0 non-evasive**, about 20 s;
  - control (weak condition): 40,186 properties at n = 4, 4 non-evasive, each containing tournaments.
- The weighted count W(P) = Σ_{D∈P} (−2)^{(number of absent pairs)}: non-evasive implies W = 0, since at every leaf one free pair sums to zero. At n = 4:
  - W ≠ 0 for all but 302 of the 37,378;
  - the full top-degree coefficient (64 products of the weights (−2, 1, 1) and (0, 1, −1)) certifies all but 60;
  - the 4 non-evasive weak-condition properties all have W = 0.
- New `scripts/oriented_circulant_modp.py`: at n = p, Z_p-orbit counting gives W(P) ≡ W(circulant part of P) (mod p). The circulant part is a multiplier-invariant down-set in the three-state poset over the (p − 1)/2 classes. Admissible fixed sets, and those with W ≡ 0:
  - p = 3: 1, none;
  - p = 5: 2, none;
  - p = 7: 5, none;
  - p = 11: 990, 37;
  - p = 13: 3,961,956, 417,263.
  So **the ternary oriented conjecture holds at n = 5 and 7** (and 3) by this argument; at 11 and 13 the method does not close. `EMBED=1` adds subgraph-embedding relations between circulants and leaves the counts unchanged.
- Cross-check at n = 5: exact depth for max out-degree ≤ 1, no directed path of length 2, and no directed path of length 3. All three are evasive, with W mod 5 = 1, 4, 4.
- Literature not yet checked for the n = 5, 7 result. Note updates are deferred until the computations settle.
- The rung ladder at n = 4, over the 37,378 strictly nontrivial properties (all evasive). Surviving each rung:
  - plain (a nonempty Z₃-fixed member): 36,463;
  - W ≡ 0 (mod 3): 6,036;
  - W = 0: 302;
  - full top-degree coefficient zero: 60.
  For any p-subgroup Γ, W(P^Γ) ≡ W(P) (mod p), so all p-groups give the same congruence: the Boolean OCR, nontrivial-top and cyclic rungs collapse to one condition per odd prime. The fixed set of a Sylow p-subgroup is only the cheapest way to evaluate it.
- New `scripts/oriented_mu_plain.py`: the oriented plain rung μ\*_or(n), the largest least pair-orbit size over odd p-groups. An odd-order group has no self-paired orbitals, so every arc orbit is itself an oriented graph, and the Sylow subgroup maximises the least orbit. **μ\*_or(n) = the largest odd prime power dividing n or n − 1**, checked for 3 ≤ n ≤ 20. This is the odd-p half of the μ\*_nm formula (§77), whose odd-p argument applies verbatim; p = 2 is absent because the congruence is dead there.
- New `scripts/oriented_capped.py`: for an arc cap E, the least largest-member size at which some invariant down-set passes each rung (plain, congruence for every odd p ≤ n, global W = 0). At n = 4, all three rungs are first met at 3 arcs, equal to μ\*_or(4) = 3, though all 37,378 properties are evasive. At n = 5, caps 2 and 3 give none, as μ\*_or(5) = 5 forces; cap 4 was stopped after 10 minutes, and cap 5 is beyond this brute force.
- New `scripts/oriented_sylow_modp.py`: the congruence test for any n and odd p, via the Sylow p-subgroup and its normaliser. `EMBED=1` also closes the fixed sets under subgraph embedding. It reproduces the n = 5 and 7 proofs. Each prime alone fails:
  - n = 6: mod 3 (5 of 12 fixed sets give W ≡ 0) and mod 5 (5 of 22);
  - n = 8: mod 7 (24 of 205);
  - n = 9: mod 3 (2 of 4).
  The counts are unchanged under `EMBED=1`. The joint test, one property across all odd primes, has not been run.
- New `scripts/oriented_revpair.py`: the down-closure of a least orbit (with or without its reverse, which is isomorphic to it) has W ≢ 0 modulo the prime p = n at n = 5 and 7. So the capped congruence rung does not sit at μ\*_or, unlike the non-monotone rungs, which sit at μ\*_nm.
- New note `notes/evasiveness-variants-dictionary.md`, at Vipul's request. It compares the monotone Boolean, non-monotone Boolean and ternary worlds:
  - the one cause behind both collapses;
  - the ternary results and the n = 4 ladder;
  - the plain-rung formula;
  - a theory-only sketch of higher arity (for the k-state star, the dead primes are those dividing k − 1);
  - open questions.

## 169. Pointers from `directed-graph-properties.md` to the ternary results
- Status table: a new §5c row.
- §5a: "at least as hard" glossed as logical strength, which also makes the conjecture more likely to be false, with no consequence for ARK. §5a0 says "stronger" rather than "harder".
- §5b: a paragraph saying the strict condition removes the one known counterexample but does not show it was the only obstruction.
- New §5c: a summary of §168, pointing to `evasiveness-variants-dictionary.md` §3.
- Open questions 1a to 1c annotated; 1c is done.

## 170. Literature for the ternary model
- New `literature-findings.md` §34:
  - the certificate W is Rivest–Vuillemin's weight enumerator, with a factor (1 + 2t) per free pair; the top-degree check is Best–van Emde Boas–Lenstra;
  - the dominant-vertex knock-out is BRS97 (rediscovered by Procaccia), with Maiti–Dey for tournament solutions;
  - Ben-David's 2012 report sets up the same complex for non-Boolean alphabets, but its Theorem 4.5 (non-evasive implies collapsible) fails at M ≥ 2, by a two-coordinate example. Its group action fixes the labels, so it does not cover orientation;
  - nothing found covers the n = 4 sweep, the proofs at n = 5 and 7, μ\*_or or the ladder.
- Pointers added in `directed-graph-properties.md` §5b and §5c, and in `evasiveness-variants-dictionary.md` §3 and §5 (open question 4 marked done).
