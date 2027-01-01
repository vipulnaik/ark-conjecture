# Small numbers: what is known at each n

*A lookup page. For each small n it records what is known, in each setting, about monotone evasiveness and about mismatched endpoints (f(∅) ≠ f(full)). It proves nothing new: every entry points to the document that holds the argument or the computation, except two short derivations marked as such. Where this page and its source disagree, the source is right and this page needs fixing.*

**How the page is laid out.** §0 gives the settings and where each stops being degenerate. §§1–6 take one setting at a time, with one row per n and columns for the monotone question and the mismatched-endpoint question. §7 turns this around: one entry per n, summarising across all the settings, each with a table of the μ\*- and M\*-type quantities. §8 collects what is known about the rungs at and below the global χ: small global χ, group-order global χ, cyclic and nontrivial-top χ.

**Abbreviations.** `mtn` = `monotone-transitive-note.md`, `chi` = `chiral-graph-properties.md`, `dir` = `directed-graph-properties.md`, `3u` = `three-uniform-note.md`, `gk` = `general-k-note.md`, `oen` = `orbital-evasiveness-notes.md`, `bsr` = `burnside-ring-view.md`, `sdv` = `small-degree-verification.md`, `pc` = `pending-checks.md`.

**Status words.**
- *Evasive* means every nontrivial monotone property in that setting is evasive.
- *Open* means not settled in the literature or in these notes.
- *Not examined* means nothing in these notes looks at that case. That is different from open: it may well be easy.
- *Degenerate* means at most one coordinate, so every nonconstant function is evasive.

---

## 0. The settings, and where each becomes non-degenerate

| setting | coordinates | group | first non-degenerate n |
|---|---|---|---|
| weakly symmetric on N points | N | a transitive G ≤ S_N | N = 1 is degenerate. Content starts at N = 2. |
| graph property | C(n,2) pairs | S_n | n = 2 is degenerate (one coordinate). Content starts at n = 3. |
| chiral graph property | C(n,2) | A_n | n = 2 is degenerate. At n = 3, A₃ = C₃ is transitive on the 3 pairs. A_n ≠ S_n starts to matter at n = 4. |
| directed (digraph) property | n(n−1) arcs | S_n | n = 2: two arcs, swapped by S₂. |
| directed chiral | n(n−1) | A_n | At n = 2, A₂ is trivial, so a property need not be evasive (*"contains arc 12" queries one arc*). At n = 3, A₃ has two orbits on the 6 arcs (one per direction), so it is not weakly symmetric. From n = 4 on, A_n is 2-transitive and so arc-transitive. |
| oriented (ternary model) | C(n,2) ternary queries | S_n | n = 2 |
| k-uniform | C(n,k) | S_n | n = k is degenerate. At n = k + 1, complementation identifies k-sets with points, so the setting is S_{k+1} on k + 1 points. |
| 3-uniform | C(n,3) | S_n | n = 3 is degenerate. At n = 4 it is S₄ on 4 points. Content starts at n = 5. |

*Complement identities.* k-sets of [n] correspond to (n−k)-sets. So 3-uniform at n = 5 is graph properties at n = 5, and 3-uniform at n = 6 is self-complementary (C(6,3) = 20).

---

## 1. Weakly symmetric functions on N points (`mtn`)

*Monotone.* Proposition 1 of `mtn` says a transitive Oliver subgroup forces evasiveness. Proposition 2 is the Rivest–Vuillemin (RV) Sylow argument, which covers every prime power N. The scan in `mtn` §3 covers degrees 4–14.

*Mismatched endpoints, not monotone.* This is Rivest–Vuillemin's original question; the consolidated picture is `rv-mismatched-endpoints.md`. At prime powers their counting makes every such f evasive. Elsewhere counterexamples exist, including infinite families (`rv-mismatched-endpoints.md`).

| N | monotone | mismatched endpoints (not monotone) |
|---|---|---|
| 1 | degenerate | degenerate |
| 2 | evasive (RV) | evasive (RV) |
| 3 | evasive (RV) | evasive (RV) |
| 4 | evasive (RV) | evasive (RV) |
| 5 | evasive (RV) | evasive (RV) |
| **6** | evasive: the scan finds a transitive Oliver subgroup in every transitive group | **counterexample**, the smallest: A₄ on the 6 edges of K₄ (T(6,4)), eight non-evasive systems with D = 5 (`rv-mismatched-endpoints.md` §2.1, `rv6_a4.py`) |
| 7 | evasive (RV) | evasive (RV) |
| 8 | evasive (RV) | evasive (RV) |
| 9 | evasive (RV) | evasive (RV) |
| **10** | evasive. A₅, A₆ and M₁₀ on 10 points lack a transitive Oliver subgroup, but an exhaustive search at A₅ finds no non-evasive property, and A₆ and M₁₀ both contain that A₅ (`mtn` §3 table, §6 items 0 and 3) | **counterexample**, and degree 10 is now **complete**: exactly two groups carry one, A₅ (on the 10 pairs of [5]) and 2⁴:5, each with D = 9. The other 43 groups admit none, 37 by counting and 6 by exact search (`rv-mismatched-endpoints.md`). |
| 11 | evasive (RV) | evasive (RV) |
| **12** | evasive. T(12,162) is settled by bi-resistance (`mtn` §4) | **counterexample**: Illies (1978), ℤ/12 on a 3 × 4 torus grid (`mtn` §5b, `illies12.py`). Often misquoted as monotone; it is not. The composition of the N = 6 example with blocks of size 2 also works (D = 10). |
| 13 | evasive (RV) | evasive (RV) |
| **14** | **open by these methods** at T(14,10) = PSL(3,2) and T(14,30) = PSL(2,13), which admit bi-resistant properties. `mtn` §3 records the literature's verification range as N ≤ 14. | **counterexample**: under T(14,21) = 2⁶:7 and its subgroup T(14,6) = 2³:7, with D = 13, checked independently (`verify_points_depth.py`). This constructs the one Lovász–Young assert. PSL(2,13) carries none; PSL(3,2) is open: its split did not converge (`rv-mismatched-endpoints.md` §4). |
| 15 | beyond the `mtn` scan (degrees 4–14). A counterexample to the monotone conjecture is **known** at an astronomically large m: Henriksson's construction, whose Lean proof was built and audited here (`henriksson-counterexample.md` §7); only m ≥ 15 is known for the least one | **counterexample**, the first at an odd degree: under T(15,26) = 3⁴:5, an anti-self-dual f with D = 14, checked independently (`verify_points_depth.py`). Counting rules out 86 of the 104 groups, including every group with a regular C₁₅; A₅ = T(15,5) is not searched (`rv-mismatched-endpoints.md` §4) |
| 16 | evasive (RV) | evasive (RV) |
| 17 | evasive (RV) | evasive (RV) |
| 18 | beyond the scan | **counterexample**: every multiple of 6 carries one, by composing the N = 6 example with AND-blocks (`rv-mismatched-endpoints.md`) |
| 19 | evasive (RV) | evasive (RV) |

*The general shape.* Monotone failures of Proposition 1 can occur only at composite degrees that are not prime powers. Through N = 14 only 10, 12 and 14 have any.

---

## 2. Graph properties (S_n on pairs)

KSS give evasiveness at every prime power, and at n = 6 as a separate case (`pc` A33). The large-n density results are in `aod` and `oen` and are not repeated here.

The last column asks whether some non-evasive graph property, not necessarily monotone, has f(∅) ≠ f(K_n). "Counting" refers to the parity argument of `oen` §7.14. "nm rungs" are the ladder of `rv-mismatched-endpoints.md` §3a. Its values at n ≤ 13 are in the second table below.

| n | monotone | non-evasive with mismatched endpoints |
|---|---|---|
| 1 | no coordinates | — |
| 2 | degenerate | none (one coordinate) |
| 3 | evasive (KSS) | none: counting forces matched endpoints |
| 4 | evasive (KSS). Every graph property is evasive, monotone or not (`oen` §7.14). | none |
| 5 | evasive (KSS). Up to negation there is exactly one non-evasive property, Adamaszek's (11 classes; not monotone), and its endpoints are **matched** (`sdv` §13a, `oen` §7.14). | none: Adamaszek's is the only candidate, and counting forces matched |
| **6** | evasive (KSS). OCR census (`oen` §7.9): only P1 and its dual P2 are OCR. Both are ℚ-acyclic with torsion, not ℤ-acyclic. | **undecided** after about 5 h across CP-SAT, two DFS versions and counting (`oen` §7.14). All four second-level skeletons pass the counting. |
| 7 | evasive (KSS) | none: counting forces matched |
| 8 | evasive (KSS) | not known. No p-subgroup's congruence forces matched endpoints, at any fusion level (nm rungs, exhaustive) |
| 9 | evasive (KSS) | not known. No candidate p-group forces matched endpoints at the iso level (nm rungs) |
| **10** | **open**, and the first open case. The Iso frame forces a spanning member with ≥ 20 edges. The 2K₅, +K₅₅, +Petersen and small templates all fail. Small-support groups have too many invariant graphs to enumerate (`oen` §7.9; `sdv` for the CSP runs). | not known. No candidate p-group forces matched endpoints at the iso level (nm rungs) |
| 11 | evasive (KSS) | **open**: counting forces nothing (k = ±2) (`oen` §7.14) |
| 12 | open (`sdv` for the battery status) | not known. No candidate p-group forces matched endpoints at the iso level (nm rungs) |
| 13 | evasive (KSS) | not known. C₁₃ and the other candidates force nothing at the iso level (nm rungs) |
| 14 | open | not examined |
| 15 | open | not examined |
| 16 | evasive (KSS) | not examined |
| 17 | evasive (KSS) | not examined |
| 18 | open. M\*_OCR(18) ≥ 81 has a hand proof (`bsr` §7.9, §7.11 ledger) | not examined |
| 19 | evasive (KSS) | not examined |
| 34, 50, 98 | open. The field family fails at each (`bsr` §7.11 ledger) | not examined |

*The nm ladder for graph properties* (`rv-mismatched-endpoints.md` §3a, with the definitions and footnotes). Value N = C(n,2) means that rung forces matched endpoints.

| n | N | μ\*_nm | μ\*_{nm,N} = μ\*_{nm,N\*} = μ\*_{nm,iso} | M\*_{nm,CR} (with balance) | M\*_{nm,NE} |
|---|---|---|---|---|---|
| 4 | 6 | 3 | 3 | 3 | 6 |
| 5 | 10 | 5 | **10** | 10 | 10 |
| 6 | 15 | 5 | 6 | 6 | open |
| 7 | 21 | 7 | **21** | 21 | 21 |
| 8 | 28 | 7 | 7 | 7 | not known |
| 9 | 36 | 9 | 9 | 9 | not known |
| 10–13 | 45–78 | 9, 11, 11, 13 (closed formula, §3a) | iso ≥ 10, 22, 11, 26 (candidates; 2p at prime p from C_p) | not computed | 11: open; others not known |

---

## 3. Chiral graph properties (A_n on pairs) (`chi`)

The KSS argument transfers only where A_n contains a suitable Oliver group (`chi` §4, Theorem 2):
- full density at n = 2^a (a ≥ 2) and at prime powers ≡ 3 (mod 4);
- density ½ at primes ≡ 1 (mod 4), where the argument gives no contradiction;
- at proper prime powers ≡ 1 (mod 4), it depends on n: full at 9, 49, 81, 121, and ½ at 25, 169.

| n | monotone | non-evasive with mismatched endpoints |
|---|---|---|
| 1 | no coordinates | — |
| 2 | degenerate | none (degenerate) |
| 3 | evasive: A₃ = C₃ is transitive on 3 coordinates (RV) | none: RV on 3 coordinates |
| 4 | evasive: AGL(1,4) ≤ A₄ is 2-transitive and Oliver (`chi` §4) | **counterexample**: A₄ on the 6 edges of K₄, eight systems with D = 5 (`rv-mismatched-endpoints.md` §2.1; this is §1's N = 6 example) |
| **5** | evasive, **closed** by exhaustion: A₅ on the 10 pairs (`chi` §6 item 5; `mtn` §3 table). The first case where the KSS argument fails (5 ≡ 1 mod 4). | **counterexample**: 23 of the 40 A₅-classes, D = 9 of 10 (`chi` §6; `nonevasive_search.py --chiral`, checked by `depth_verify.py`). No S₅-invariant one exists. |
| **6** | evasive, **closed** by census (`chi` §6; `oen` §7.9). 7,894 OCR properties; all 860 𝔽₂-acyclic ones are evasive. 336 are contractible (168 mirror pairs; 336 = 4·84). 12 of the pairs are certified non-collapsible and 156 are undecided. | undecided: CP-SAT UNKNOWN after about 9 minutes, also when restricted to anti-self-dual f (`oen` §7.14) |
| 7 | evasive (Theorem 2; 7 ≡ 3 mod 4) | **none**: the C₇ congruence, with A₇-fusion, forces matched endpoints (nm rungs, `rv-mismatched-endpoints.md` §3a) |
| 8 | evasive (Theorem 2; 2³) | not examined |
| 9 | evasive, closed twice (`chi` §4 box and §6 item 5) | not examined |
| 10 | open. The chiral Iso frame needs the same ≥ 20-edge spanning member as graphs (`oen` §7.9). | not examined |
| 11 | evasive (Theorem 2) | not examined |
| 12 | open | not examined |
| **13** | **open, and the chiral frontier**: the next prime ≡ 1 (mod 4) (`chi` §4) | not examined |
| 14 | open | not examined |
| 15 | open | not examined |
| 16 | evasive (Theorem 2) | not examined |
| 17 | open (prime ≡ 1 mod 4) | not examined |
| 18 | open | not examined |
| 19 | evasive (Theorem 2) | not examined |

*Mismatched endpoints, not monotone.* The N = 6 counterexample of §1 *is* a chiral object. It lives under A₄ on the edges of K₄, so it is a non-evasive chiral graph property on 4 vertices with mismatched endpoints (`rv-mismatched-endpoints.md`). The chirality is essential: S₄ on the same 6 edges gives graph properties at n = 4, and those are all evasive. `rv-mismatched-endpoints.md` §2.1 already says this in graph language.

---

## 4. Directed properties (S_n on arcs) (`dir`)

KSS covered digraphs from the start; this is Karp's own formulation, and every prime power is evasive (`dir` §1).

| n | monotone | non-evasive with mismatched endpoints |
|---|---|---|
| 1 | no coordinates | — |
| 2 | evasive: S₂ is transitive on 2 arcs (RV) | none: RV on 2 coordinates |
| 3 | evasive (KSS) | none (`nonevasive_search.py --arcs`, exhaustive) |
| 4 | evasive (KSS) | undecided (solver UNKNOWN after 250 s) |
| 5 | evasive (KSS). There is no nontrivial OCR property at all: AGL(1,5) is arc-transitive (`oen` §7.9). | not known. No cyclic p-group's congruence forces matched endpoints (nm rungs, `rv-mismatched-endpoints.md` §3a) |
| 6 | not settled in these notes (whether KSS's n = 6 argument covers digraphs is not recorded). **M\*_OCR = 12 = μ\*_dir exactly**: an OCR digraph property with e_max 12 exists, and it is not 𝔽₂-acyclic (`bsr` §7.10). | not known. No cyclic p-group's congruence forces matched endpoints (nm rungs, `rv-mismatched-endpoints.md` §3a) |
| 7 | evasive (KSS) | not known. No cyclic p-group's congruence forces matched endpoints (nm rungs, `rv-mismatched-endpoints.md` §3a) |
| 8 | evasive (KSS) | not examined |
| 9 | evasive (KSS) | not examined |
| 10 | not settled in these notes. Forcing stops at μ\*_dir = 40 (provisional). The 2p and 3p constructions fail on arcs (`dir` §6a). | not examined |
| 11 | evasive (KSS) | not examined |
| 12 | not examined | not examined |
| 13 | evasive (KSS) | not examined |
| 14 | not examined | not examined |
| 15 | not examined | not examined |
| 16 | evasive (KSS) | not examined |
| 17 | evasive (KSS) | not examined |
| 18 | not examined | not examined |
| 19 | evasive (KSS) | not examined |

*Oriented graphs, ternary model* (`dir` §§4–5b). At n = 4, "has a dominant vertex" and "has a sink" are **non-evasive** (D = 4 against 6); that is the known directed-world counterexample. The ternary oriented conjecture for nontrivial properties implies ARK (`dir` §5a). The exhaustive n = 4 sweep has not been done (`dir` §6 item 1c).

---

## 5. Directed chiral properties (A_n on arcs)

*Short derivation, not stated in `dir`.* If A_n contains a 2-transitive Oliver group, that group is transitive on the arcs, so every nontrivial monotone directed chiral property is evasive. This applies at n = 2^a (a ≥ 2), via AGL(1, 2^a), and at n = 9, via the group in `chi` §4's box. At prime powers ≡ 3 (mod 4) the chiral group is only 2-homogeneous: it has two orbits on the arcs, so the argument does not apply directly.

| n | monotone | non-evasive with mismatched endpoints |
|---|---|---|
| 1 | no coordinates | — |
| 2 | not weakly symmetric (A₂ trivial); need not be evasive | **yes, trivially**: "contains arc 12" has f(∅) = 0, f(full) = 1 and D = 1 (no symmetry) |
| 3 | not weakly symmetric (two arc orbits); not examined | **yes**, D = 3 of 6 (`outputs/rv_dirchiral3_mismatched.txt`). Unsurprising without weak symmetry. |
| 4 | evasive (derivation above) | undecided (solver UNKNOWN after 250 s) |
| **5** | **OCR properties exist**, least e_max 10 (`oen` §7.9). Whether any is non-evasive has not been checked. | not known. No cyclic p-group's congruence forces matched endpoints (nm rungs, `rv-mismatched-endpoints.md` §3a) |
| 6 | not examined | not known. No cyclic p-group's congruence forces matched endpoints (nm rungs, `rv-mismatched-endpoints.md` §3a) |
| 7 | not examined (two arc orbits under the index-2 affine group) | not known. No cyclic p-group's congruence forces matched endpoints (nm rungs, `rv-mismatched-endpoints.md` §3a) |
| 8 | evasive (derivation above) | not examined |
| 9 | evasive (derivation above) | not examined |
| 10 | not examined | not examined |
| 11 | not examined (as for 7) | not examined |
| 12 | not examined | not examined |
| 13 | not examined | not examined |
| 14 | not examined | not examined |
| 15 | not examined | not examined |
| 16 | evasive (derivation above) | not examined |
| 17 | not examined | not examined |
| 18 | not examined | not examined |
| 19 | not examined (as for 7) | not examined |

---

## 6. 3-uniform properties (S_n on triples) (`3u`, `gk`)

The KSS argument needs an Oliver group transitive on the triples. AGL(1, c) is 3-homogeneous only for c ∈ {5, 8, 32}, by Kantor's classification (`3u` §3.1). Beyond those, the notes give density and threshold results (Θ(n²) against C(n,3)), not evasiveness.

| n | monotone | non-evasive with mismatched endpoints |
|---|---|---|
| 1, 2 | no coordinates | — |
| 3 | degenerate | none (degenerate) |
| 4 | evasive: S₄ on 4 complements (RV) | none: RV on 4 coordinates |
| 5 | evasive: the same as graph properties at 5 | none: the same as graphs at 5 (Adamaszek, matched) |
| **6** | **open**. M\*_OCR = 12 exactly; 0 of 903 sampled OCR properties are 𝔽₂-acyclic (`oen` §7.9; `bsr` ledger). Chiral 3-uniform: least e_max 8; 0 of 2,240 sampled are 𝔽₂-acyclic. | not known. No cyclic p-group's congruence forces matched endpoints (nm rungs, `rv-mismatched-endpoints.md` §3a) |
| 7 | not settled | not known. No cyclic p-group's congruence forces matched endpoints (nm rungs, `rv-mismatched-endpoints.md` §3a) |
| 8 | evasive: AGL(1,8) is 3-homogeneous and Oliver | not examined |
| 9 | not settled | not examined |
| 10 | not settled | not examined |
| 11 | not settled | not examined |
| 12 | not settled | not examined |
| 13 | not settled | not examined |
| 14 | not settled | not examined |
| 15 | not settled | not examined |
| 16 | not settled | not examined |
| 17 | not settled | not examined |
| 18 | not settled | not examined |
| 19 | not settled | not examined |

*Beyond the table.* n = 32 is evasive, as for 8.

*k-uniform in general.* At n = k + 1 the setting is weakly symmetric on k + 1 points, so it is evasive when k + 1 is a prime power. Otherwise see `gk` §§1–2 (the orbit law and the twist factor).

---

## 7. Number by number

**The per-number tables.** Columns, all from `bsr` §§1–2 and the §7.11 ledger:
- **N** is the number of coordinates: C(n,2), n(n−1) or C(n,3).
- **μ\*** is the max–min: the largest, over Oliver groups in the setting's group, of the smallest orbit on coordinates.
- **μ\*_χ** is the per-group χ rung, maximised over one group at a time.
- **M\*_OCR** is the min–max: the least e_max of an Oliver-χ-resistant property.
- The chain is μ\* ≤ μ\*_χ ≤ M\*_OCR.
- **Full density.** Where a transitive Oliver group is available, μ\* = μ\*_χ = M\*_OCR = N. The convention of `oen` §7 counts the trivial (full) property, so there the min–max is N rather than undefined: the implications collapse instead of producing a contradiction.
- **Bold** M\*_OCR values are exact. "≥" values are the best lower bounds; "(provisional)" means the run was capped.
- **Where the μ\* values come from.**
  - For n ≤ 10 they are exact, maximised over every Oliver subgroup class of S_n or A_n (`outputs/mu_small_settings.txt`).
  - For n ≥ 11, a value marked **ᴸ** is a lower bound from a restricted list: soluble transitive groups and two-part products (`outputs/mu_products_lb.txt`). Oliver groups are soluble, so nothing is lost by the solubility filter.
  - A value marked **ᵘ** reached that lower bound and also meets an upper bound, so it is exact. The upper bounds used are: chiral ≤ graph μ\*; on arcs, μ\* ≤ 2 × the same group's μ\* on pairs, since each pair carries two arcs; and directed chiral ≤ both directed and 2 × chiral.
  - Unmarked values at n ≥ 11 were already in the notes (the graph column, and chiral 13 and 17 from `chi` Theorem 2), or equal N.
- **μ\*_χ** is filled in only where it is squeezed: μ\* = M\*_OCR forces μ\*_χ to the same value. No μ\*_χ was computed directly here.
- **"not recorded"** means no document gives the value. It is not the same as unknown in principle.

Each entry runs through the settings in the order of §§1–6: weakly symmetric (W), graph (G), chiral (C), directed (D), directed chiral (DC), 3-uniform (3U). "Mismatched" means a non-evasive function with f(∅) ≠ f(full), not necessarily monotone.

**n = 1.** Degenerate in every setting: W has one coordinate, and the others have none.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 0 | — | — | — |
| chiral | 0 | — | — | — |
| directed | 0 | — | — | — |
| directed chiral | 0 | — | — | — |
| 3-uniform | 0 | — | — | — |

**n = 2.**
- W, G, C: degenerate.
- D: evasive (two arcs, swapped).
- DC: not weakly symmetric.
- 3U: no coordinates.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 1 | 1 | 1 | 1 |
| chiral | 1 | 1 | 1 | 1 |
| directed | 2 | 2 | 2 | 2 |
| directed chiral | 2 | 1 (A₂ trivial) | — | degenerate |
| 3-uniform | 0 | — | — | — |

**n = 3 (prime).**
- W, G, C, D: evasive. G has no mismatched example (counting).
- DC: not weakly symmetric.
- 3U: degenerate.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 3 | 3 | 3 | 3 |
| chiral | 3 | 3 | 3 | 3 |
| directed | 6 | 6 | 6 | 6 |
| directed chiral | 6 | 3 (not weakly symmetric) | — | — |
| 3-uniform | 1 | 1 | 1 | 1 |

**n = 4 (2²).**
- W, G, C, D, DC, 3U: all evasive in the monotone sense.
- G: every property is evasive, monotone or not.
- C: the smallest mismatched counterexample lives here (A₄ on K₄'s edges, which is W at N = 6).
- Oriented: non-evasive properties exist in the ternary model.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 6 | 6 | 6 | 6 |
| chiral | 6 | 6 | 6 | 6 |
| directed | 12 | 12 | 12 | 12 |
| directed chiral | 12 | 12 | 12 | 12 |
| 3-uniform | 4 | 4 | 4 | 4 |

**n = 5 (prime, ≡ 1 mod 4).**
- W, G, D: evasive.
- G: Adamaszek's non-evasive property is unique and has matched endpoints, so there is no mismatched example.
- C: closed by exhaustion, although the KSS argument fails. Mismatched: **254 non-evasive chiral properties with f(∅) = 1 ≠ f(K₅) exist** (D = 9). Each splits the pentagon class by hand, which is exactly what defeats the counting obstruction for graph properties (`chi` §6). It is also the first weakly symmetric counterexample at a degree not divisible by 6 (N = 10).
- D: no nontrivial OCR property.
- DC: OCR candidates exist, unchecked.
- 3U: the same as G, so evasive.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 10 | 10 | 10 | 10 |
| chiral | 10 | 5 | 5 | **5** (exact; 44 OCR properties, 26 at e_max 5) |
| directed | 20 | 20 | 20 | 20 (census: no nontrivial OCR property) |
| directed chiral | 20 | 10 | 10 | **10** (exact) |
| 3-uniform | 10 | 10 | 10 | 10 |

**n = 6.**
- W: monotone evasive. A mismatched counterexample exists (A₄, D = 5).
- G: monotone evasive (KSS); only P1/P2 are OCR. Mismatched: **undecided**.
- C: closed by census. 336 contractible properties, all evasive.
- D: not settled in these notes. M\*_OCR = 12 = μ\*_dir exactly, with no forcing gain (unlike graphs). The OCR property found is not 𝔽₂-acyclic.
- DC: not examined.
- 3U: **open**. No 𝔽₂-acyclic OCR property in a sample of 903, nor in 1,032 of the first 2,206 found at e_max 12 = M\*_OCR (that enumeration was cut off at 560 s).

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 15 | 6 | 6 | **9** (exact) |
| chiral | 15 | 6 | 6 | **6** (exact; 7,894 OCR properties) |
| directed | 30 | 12 | 12 | **12** (exact; one solution found, not 𝔽₂-acyclic) |
| directed chiral | 30 | 12 | not recorded | not computed |
| 3-uniform | 20 | 10 | not recorded | **12** (exact) |
| chiral 3-uniform | 20 | 5 | not recorded | **8** (exact) |

*Higher rungs, where a full census exists.* M\*_R is the least e_max of an OCR property whose complex is acyclic over R, or contractible. As for M\*_OCR, the full property counts, so the value is N when nothing smaller qualifies. These are defined only where every OCR property is in hand, which at present means graphs and chiral graphs at n = 6.

| setting | N (coordinates) | M\*_OCR | M\*_𝔽₂ | M\*_ℚ | M\*_ℤ | M\*_contractible |
|---|---|---|---|---|---|---|
| graph | 15 | 9 | 15 | 9 | 15 | 15 |
| chiral | 15 | 6 | 6 | 6 | 10 | 10 |

- **Graphs.** P1 (e_max 9) and P2 (e_max 12) are ℚ-acyclic, but each has 𝔽₂-Betti numbers 16, 16, so neither is 𝔽₂- or ℤ-acyclic (`oen` §7.9). Only the full property is left.
- **Chiral, 𝔽₂.** 10 of the 860 𝔽₂-acyclic properties have e_max 6.
- **Chiral, ℚ.** Rational Betti numbers were computed, as ranks mod 1,000,003, for the 2,031 properties with e_max ≤ 9 that are not 𝔽₂-acyclic (`outputs/ocr_chiral_pairs6_qbetti_nonf2.jsonl.gz`). A zero rank mod p implies ℚ-acyclic, and 345 of them are, 38 of those at e_max 6.
- **Chiral, ℤ and contractible.** Every property acyclic over all of 𝔽₂, 𝔽₃, 𝔽₅, 𝔽₇ and ℚ (456), every ℤ-acyclic one and every contractible one (336) sits at e_max exactly 10.
- **The separation.** M\*_ℤ exceeds M\*_OCR by 4 at chiral 6, and the jump comes from odd torsion.

*Lower rungs* (`bsr` §2.1; `outputs/lower_rungs_n6.txt`). M\*_ntop and M\*_cyc are the least e_max under the nontrivial-top congruences alone, or under χ = 1 on the nontrivial cyclic classes alone. Both drop the global χ.

| setting | M\*_cyc | M\*_ntop | M\*_OCR |
|---|---|---|---|
| graph | 6 | 9 | 9 |
| chiral | 6 | 6 | 6 |
| directed | 6 | 12 | 12 |

The nontrivial-top congruences already give M\*_OCR in all three settings. The cyclic rung (and with it group-order global χ, §8) falls to 6 in all three.

**n = 7 (prime, ≡ 3 mod 4).**
- W, G, C, D: evasive. G has no mismatched example (counting).
- DC: not examined.
- 3U: not settled.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 21 | 21 | 21 | 21 |
| chiral | 21 | 21 | 21 | 21 |
| directed | 42 | 42 | 42 | 42 |
| directed chiral | 42 | 21 | not recorded | not computed |
| 3-uniform | 35 | 14 | not recorded | ≥ 14 |

**n = 8 (2³).**
- W, G, C, D, DC: evasive.
- 3U: evasive (AGL(1,8)).

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 28 | 28 | 28 | 28 |
| chiral | 28 | 28 | 28 | 28 |
| directed | 56 | 56 | 56 | 56 |
| directed chiral | 56 | 56 | 56 | 56 |
| 3-uniform | 56 | 56 | 56 | 56 |

**n = 9 (3²).**
- W, G, C, D, DC: evasive. C is closed twice.
- 3U: not settled.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 36 | 36 | 36 | 36 |
| chiral | 36 | 36 | 36 | 36 |
| directed | 72 | 72 | 72 | 72 |
| directed chiral | 72 | 72 | 72 | 72 |
| 3-uniform | 84 | 28 | not recorded | not computed |

**n = 10.**
- W: monotone evasive (A₅ exhaustive). Mismatched: **counterexample**, A₅ on 10 pairs (chiral n = 5), D = 9.
- G: **the first open case**. Spanning member with ≥ 20 edges required; the templates fail.
- C: open.
- D: not settled.
- DC: not examined.
- 3U: not settled.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 45 | 20 | 20 | ≥ 22 |
| chiral | 45 | 20 | not recorded | ≥ 20 (provisional) |
| directed | 90 | 40 | not recorded | ≥ 40 (provisional) |
| directed chiral | 90 | 40 | not recorded | not computed |
| 3-uniform | 120 | 40 | not recorded | not computed |

**n = 11 (prime, ≡ 3 mod 4).**
- W, G, C, D: evasive.
- G mismatched: **open**, since counting forces nothing.
- DC: not examined.
- 3U: not settled.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 55 | 55 | 55 | 55 |
| chiral | 55 | 55 | 55 | 55 |
| directed | 110 | 110 | 110 | 110 |
| directed chiral | 110 | ≥ 55 ᴸ | not recorded | not computed |
| 3-uniform | 165 | ≥ 55 ᴸ | not recorded | not computed |

**n = 12.**
- W: monotone evasive (T(12,162)). Mismatched counterexamples: Illies, and the composed N = 6 example.
- G, C: open.
- D, DC: not examined.
- 3U: not settled.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 66 | 18 | 18 | ≥ 36 |
| chiral | 66 | 18 | not recorded | ≥ 30 |
| directed | 132 | 36 ᵘ | not recorded | not computed |
| directed chiral | 132 | 36 ᵘ | not recorded | not computed |
| 3-uniform | 220 | ≥ 12 ᴸ | not recorded | not computed |

**n = 13 (prime, ≡ 1 mod 4).**
- W, G, D: evasive.
- C: **open, the chiral frontier**.
- DC: not examined.
- 3U: not settled.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 78 | 78 | 78 | 78 |
| chiral | 78 | 39 | not recorded | not computed |
| directed | 156 | 156 | 156 | 156 |
| directed chiral | 156 | 78 ᵘ | not recorded | not computed |
| 3-uniform | 286 | ≥ 52 ᴸ | not recorded | not computed |

**n = 14.**
- W: monotone **open by these methods** (PSL(3,2), PSL(2,13)). Mismatched: **counterexample** under 2⁶:7 and 2³:7 (D = 13).
- G, C: open.
- D, DC: not examined.
- 3U: not settled.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 91 | 42 | not recorded | ≥ 49 |
| chiral | 91 | 42 ᵘ | not recorded | not computed |
| directed | 182 | 84 ᵘ | not recorded | not computed |
| directed chiral | 182 | 84 ᵘ | not recorded | not computed |
| 3-uniform | 364 | ≥ 42 ᴸ | not recorded | not computed |

**n = 15.**
- W: monotone beyond the `mtn` scan (a counterexample is known at a huge m, Lean-verified, `henriksson-counterexample.md` §7). Mismatched: **counterexample** under 3⁴:5 (`rv-mismatched-endpoints.md` §4).
- G, C: open.
- D, DC: not examined.
- 3U: not settled.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 105 | 30 | not recorded | ≥ 45 |
| chiral | 105 | 30 ᵘ | not recorded | not computed |
| directed | 210 | 60 ᵘ | not recorded | not computed |
| directed chiral | 210 | 60 ᵘ | not recorded | not computed |
| 3-uniform | 455 | ≥ 30 ᴸ | not recorded | not computed |

**n = 16 (2⁴).**
- W, G, C, D, DC: evasive.
- 3U: not settled.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 120 | 120 | 120 | 120 |
| chiral | 120 | 120 | 120 | 120 |
| directed | 240 | 240 | 240 | 240 |
| directed chiral | 240 | 240 | 240 | 240 |
| 3-uniform | 560 | ≥ 80 ᴸ | not recorded | not computed |

**n = 17 (prime, ≡ 1 mod 4).**
- W, G, D: evasive.
- C: open.
- DC: not examined.
- 3U: not settled.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 136 | 136 | 136 | 136 |
| chiral | 136 | 68 | not recorded | not computed |
| directed | 272 | 272 | 272 | 272 |
| directed chiral | 272 | 136 ᵘ | not recorded | not computed |
| 3-uniform | 680 | ≥ 136 ᴸ | not recorded | not computed |

**n = 18.**
- W: monotone beyond the scan. Mismatched: counterexample (a multiple of 6).
- G: open, with M\*_OCR(18) ≥ 81 by hand proof.
- C: open.
- D, DC: not examined.
- 3U: not settled.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 153 | 72 | not recorded | ≥ 81 |
| chiral | 153 | 72 ᵘ | not recorded | not computed |
| directed | 306 | 144 ᵘ | not recorded | not computed |
| directed chiral | 306 | 144 ᵘ | not recorded | not computed |
| 3-uniform | 816 | ≥ 24 ᴸ | not recorded | not computed |

**n = 19 (prime, ≡ 3 mod 4).**
- W, G, C, D: evasive.
- DC: not examined.
- 3U: not settled.

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph | 171 | 171 | 171 | 171 |
| chiral | 171 | 171 | 171 | 171 |
| directed | 342 | 342 | 342 | 342 |
| directed chiral | 342 | ≥ 171 ᴸ | not recorded | not computed |
| 3-uniform | 969 | ≥ 114 ᴸ | not recorded | not computed |

**n = 34, 50, 98.** G: open. The field family fails at each (`bsr` §7.11).

| setting | N (coordinates) | μ\* (max–min) | μ\*_χ | M\*_OCR |
|---|---|---|---|---|
| graph, n = 34 | 561 | 272 | not recorded | ≥ 272 (field family only) |
| graph, n = 50 | 1225 | 600 | not recorded | ≥ 600 (field family only) |
| graph, n = 98 | 4753 | 2352 | not recorded | ≥ 2352 (field family only) |

---

## 8. The global-χ rungs and what they have shown

*Definitions* (`oen` §7.2, for S_n and for any transitive G). **Global χ:** χ(Δ_P) = 1, the trivial group's exact condition. **Group-order global χ:** χ(Δ_P) ≡ 1 (mod \|G\|). **Small global χ:** χ(Δ_P) ≡ 1 modulo each prime dividing \|G\|, which for S_n means every p ≤ n. **Nontrivial-top:** the congruence χ(Δ_P^K) ≡ 1 (mod q) for every nontrivial Oliver K and each top prime q of its readings. Each implies the next: Oliver-χ ⇒ global ⇒ group-order ⇒ small.

*What each rung can see* (`bsr` §2.1, `oen` §7.2 fact 9).
- **The cyclic marks fix the global residue.** χ = 1 on every nontrivial cyclic subgroup forces χ(Δ_P) ≡ 1 (mod \|G\|), by Burnside's lemma on Lefschetz numbers. What the global condition adds beyond that is one integer: the number of free G-orbits in the reduced Euler characteristic. No nontrivial subgroup's condition can see free orbits.
- **Nontrivial-top sees each core mark only modulo its top primes.** It is blind at a p-by-cyclic K whose normaliser adds no new prime.

*Where a rung has caught or missed something.*

| case | passes | fails | source |
|---|---|---|---|
| graphs, n = 10: battery solutions at e_max 22–24 | the restricted battery (every group with few orbitals) | the global χ (45,856,441 rather than 1); small groups were missing from the battery | `bsr` §5, §7.9 |
| linear ARK (4, 2, 2): round 3's near-full family (N = 35 lines, GL(4,2)) | every nontrivial cyclic subgroup; every nontrivial-top congruence; so group-order and small global χ | the global χ by exactly one free orbit (χ = 1 − 20,160), and the exact Smith condition at H ≅ 2³ (χ = 17), whose normaliser is a 2-group | `linear-ark.md`, round 3 |
| n = 6, graphs and digraphs | M\*_ntop = M\*_OCR (9 and 12) | M\*_cyc = 6, far below | §7, n = 6 |

*Lessons.*
- **A battery that omits the trivial group, or the small p-groups, can be satisfied by families that are nowhere near acyclic.** This happened at n = 10 for graphs and again in linear ARK. Include the global χ and every p-by-cyclic class before reading anything into a feasible solution.
- **Free orbits are a blind spot that no subgroup test removes.** In a near-full family, a failure can hide there.
- **Small global χ is weak, and often automatic.** It follows from the Sylow subgroups' conditions (`oen` §7.2 fact 6), and from the cyclic ones in the group-order form (fact 9). It is not a useful filter on its own.
- **On the max–min side the lower rungs are squeezed flat.** μ\* ≤ μ\*_ntop ≤ μ\*_χ (`threshold-beyond-mu.md` §1, item 1), so at n = 6, 10 and 12 they equal μ\*. Only the min–max quantities (M\*_cyc, M\*_ntop) can separate; the global rung's per-group value is G\*.
- **Nontrivial-top is where the strength sits at n = 6.** The exact conditions and the global χ did not move the min–max there. Whether that persists at larger n is open (`pc` A57).
