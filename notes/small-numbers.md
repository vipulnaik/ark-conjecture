# Small numbers: what is known at each n

*A lookup page. For each small n it records what is known, in each setting, about monotone evasiveness and about mismatched endpoints (f(∅) ≠ f(full)). It proves nothing new: every entry points to the document that holds the argument or the computation. Where this page and its source disagree, the source is right and this page needs fixing.*

**Abbreviations.** `mtn` = `monotone-transitive-note.md`, `chi` = `chiral-graph-properties.md`, `dir` = `directed-graph-properties.md`, `3u` = `three-uniform-note.md`, `gk` = `general-k-note.md`, `oen` = `orbital-evasiveness-notes.md`, `bsr` = `burnside-ring-view.md`, `sdv` = `small-degree-verification.md`, `lit` = `literature-findings.md`.

**Status words.** *Evasive* means every nontrivial monotone property in that setting is evasive. *Open* means not settled in the literature or in these notes. *Not examined* means nothing in these notes looks at that case. That is different from open: it may well be easy.

---

## 0. The settings, and where each becomes non-degenerate

| setting | coordinates | group | first non-degenerate n |
|---|---|---|---|
| weakly symmetric on N points | N | a transitive G ≤ S_N | N = 1. One coordinate, so every nonconstant f is evasive. Content starts at N = 2. |
| graph property | C(n,2) pairs | S_n | n = 2. One coordinate. Content starts at n = 3. |
| chiral graph property | C(n,2) | A_n | n = 2, but A₂ is trivial. Same as graphs at n = 2, 3 *as a statement*: every function there is evasive. A_n ≠ S_n matters only from n = 4. |
| directed (digraph) property | n(n−1) arcs | S_n | n = 2: two arcs, swapped by S₂. |
| directed chiral | n(n−1) | A_n | n = 2, with no symmetry at all (A₂ trivial), so a nontrivial property need not be evasive. *Example: "contains arc 12" queries one arc.* Weak symmetry first holds at n = 3, where A₃ = C₃ is not transitive on the 6 arcs (two orbits, one per direction), and from n = 4 on, where A_n is 2-transitive and so arc-transitive. |
| oriented (ternary model) | C(n,2) ternary queries | S_n | n = 2 |
| k-uniform | C(n,k) | S_n | n = k (one coordinate). At n = k + 1, complementation identifies k-sets with points, and the setting is S_{k+1} on k + 1 points: evasive. |
| 3-uniform | C(n,3) | S_n | n = 3 (one coordinate). Content starts at n = 5. At n = 4 it is S₄ on 4 points. |

*Complement identities worth keeping in mind.* k-sets of [n] correspond to (n−k)-sets. So 3-uniform at n = 5 is graph properties at n = 5, and 3-uniform at n = 6 is self-complementary (C(6,3) = 20).

*The chiral cases need care at small n.* A chiral property is weakly symmetric only when A_n is transitive on the coordinates. On pairs that holds for n ≥ 3 (A₃ = C₃ is transitive on its 3 pairs), so chiral graph properties are always weakly symmetric where they have content.

---

## 1. Weakly symmetric functions on N points (`mtn`)

*Monotone.* Proposition 1 of `mtn`: a transitive Oliver subgroup forces evasiveness. Proposition 2 is the Rivest–Vuillemin Sylow argument: every prime power N is evasive. The scan in `mtn` §3 covers degrees 4–14.

*Mismatched endpoints, not monotone.* This is Rivest–Vuillemin's original question. At prime powers their counting makes every such f evasive. Elsewhere counterexamples exist (`mtn` §5b).

| N | monotone | mismatched endpoints (not monotone) |
|---|---|---|
| 1 | degenerate (evasive) | degenerate |
| 2, 3, 4, 5 | evasive (prime powers: RV) | evasive (RV counting) |
| **6** | evasive (scan: every transitive group has a transitive Oliver subgroup) | **counterexample**: A₄ acting on the 6 edges of K₄ (T(6,4)), eight non-evasive systems with D = 5 (`mtn` §5b, `rv6_a4.py`). This is the smallest. |
| 7, 8, 9 | evasive (RV) | evasive (RV) |
| **10** | evasive. A₅, A₆ and M₁₀ on 10 points lack a transitive Oliver subgroup, but an exhaustive search at A₅ finds no non-evasive property (`mtn` §3 table, §6 item 3) | not recorded in `mtn` |
| 11 | evasive (RV) | evasive (RV) |
| **12** | evasive. T(12,162) is settled by bi-resistance (`mtn` §4) | **counterexample**: Illies (1978), ℤ/12 on a 3 × 4 torus grid (`mtn` §5b, `illies12.py`). Often misquoted as monotone; it is not. |
| 13 | evasive (RV) | evasive (RV) |
| **14** | **open by these methods** at T(14,10) = PSL(3,2) and T(14,30) = PSL(2,13), which admit bi-resistant properties. `mtn` §3 records the literature's verification range as N ≤ 14; see the table there for what that covers. | not recorded |
| 16 | evasive (RV) | evasive (RV) |

*The general shape.* Monotone failures of Proposition 1 can occur only at composite degrees that are not prime powers, and through N = 14 only 10, 12 and 14 have any.

---

## 2. Graph properties (S_n on pairs)

| n | monotone | non-evasive with mismatched endpoints |
|---|---|---|
| 1 | no coordinates | — |
| 2 | one coordinate: evasive | — |
| 3, 4, 5 | evasive (KSS, prime powers). At n = 4 every graph property is evasive, monotone or not (`oen` §7.14). At n = 5 there is exactly one non-evasive property up to negation, Adamaszek's (11 classes; not monotone), and its endpoints are **matched** (`sdv` §13a, `oen` §7.14). | none (n = 4 exhaustively; n = 5 by Adamaszek). Counting forces matched endpoints at n = 3 and 5. |
| **6** | evasive (KSS). OCR census (`oen` §7.9): only P1 and its dual P2 are OCR. Both are ℚ-acyclic with torsion, not ℤ-acyclic. | **undecided** after about 5 h across CP-SAT, two DFS versions and counting (`oen` §7.14; session log §§119–120). All four second-level skeletons pass the counting. |
| 7, 8, 9 | evasive (KSS) | n = 7: none, by counting (`oen` §7.14) |
| **10** | **open**. The Iso frame forces a spanning member with ≥ 20 edges. The 2K₅, +K₅₅, +Petersen and small templates all fail. Small-support groups have too many invariant graphs to enumerate (`oen` §7.9; `sdv` for the CSP runs). | not examined |
| 11 | evasive (KSS) | counting forces nothing (k = ±2): open (`oen` §7.14) |
| **12** | open (`sdv` for the battery status) | not examined |
| 13 | evasive (KSS) | — |
| 14, 15 | open | not examined |
| 16, 17, 19 | evasive (KSS) | — |
| 18 | open. M\*_OCR(18) ≥ 81 has a hand proof (`bsr` §7.9 and §7.11 ledger) | — |
| 34, 50, 98 | open. The field family fails at each (`bsr` §7.11 ledger) | — |

*General.* KSS give evasiveness at every prime power, and also at n = 6 as a separate case (`pending-checks.md` A33). Large-n density results are in `aod` and `oen`; this page does not repeat them.

---

## 3. Chiral graph properties (A_n on pairs) (`chi`)

The KSS argument transfers only where A_n contains a suitable Oliver group (`chi` §4, Theorem 2):
- full density at n = 2^a (a ≥ 2) and at prime powers ≡ 3 (mod 4);
- density ½ at primes ≡ 1 (mod 4);
- at proper prime powers ≡ 1 (mod 4), it depends on n: full at 9, 49, 81, 121, and ½ at 25, 169.

| n | monotone |
|---|---|
| 2, 3 | evasive (degenerate, or C₃ = A₃ transitive at prime 3) |
| 4 | evasive. AGL(1,4) ≤ A₄ is 2-transitive (`chi` §4). |
| **5** | evasive, **closed** (`chi` §6 item 5; `mtn` §3 table: A₅ on the 10 pairs, exhaustive). This is the first case where the KSS argument fails (p ≡ 1 mod 4). |
| **6** | evasive, **closed** (`chi` §6; `oen` §7.9). 7,894 OCR properties; all 860 𝔽₂-acyclic ones are evasive. 336 are contractible (168 mirror pairs; 336 = 4·84). 12 pairs are certified non-collapsible and 156 are undecided. |
| 7, 8 | evasive (Theorem 2) |
| 9 | evasive, closed twice (`chi` §6 item 5) |
| 10, 12, 14, 15 | open. At n = 10 the chiral Iso frame needs the same ≥ 20-edge spanning member as graphs (`oen` §7.9). |
| 11 | evasive (Theorem 2) |
| **13** | **open, and the chiral frontier**: the next prime ≡ 1 (mod 4) (`chi` §4) |
| 16, 19 | evasive (Theorem 2). 17 is open (prime ≡ 1 mod 4). |

*Mismatched endpoints, not monotone.* The N = 6 counterexample in §1 *is* a chiral object. It lives under A₄ on the edges of K₄, so it is a non-evasive chiral graph property on 4 vertices with mismatched endpoints (`mtn` §5b). The chirality is essential: S₄ on the same 6 edges is a graph property at n = 4, and those are all evasive.

---

## 4. Directed properties (S_n on arcs) (`dir`)

KSS covered digraphs from the start; this is Karp's own formulation, and every prime power is evasive (`dir` §1).

| n | monotone |
|---|---|
| 2, 3, 4, 5, 7, 8, 9, 11, 13 | evasive (KSS) |
| 5 (OCR) | no nontrivial OCR property: AGL(1,5) is arc-transitive (`oen` §7.9) |
| 6, 10 | not settled in these notes. The forcing system on arcs stops at μ\*_dir, 12 and 40 (provisional; `bsr` §7.10, `dir` §6 item 3). The 2p and 3p constructions fail on arcs (`dir` §5b). |
| 12, 14, 15 | not examined |

*Oriented graphs, ternary model* (`dir` §§4–5b). At n = 4, "has a dominant vertex" and "has a sink" are **non-evasive** (D = 4 against 6). That is the known directed-world counterexample. The ternary oriented conjecture for nontrivial properties implies ARK (`dir` §5a). The exhaustive n = 4 sweep has not been done (`dir` §6 item 1c).

---

## 5. Directed chiral properties (A_n on arcs)

| n | monotone |
|---|---|
| 2 | no symmetry: not weakly symmetric, and need not be evasive |
| 3 | A₃ has two orbits on the arcs. Not examined. |
| 4, 8, 16 | evasive. AGL(1,2^a) ≤ A_n (`chi` §4) is 2-transitive, so it is transitive on arcs, and it is Oliver. *A short derivation, not stated in `dir`.* |
| **5** | **OCR properties exist**, least e_max 10 (`oen` §7.9). Whether any is non-evasive has not been checked. |
| 7, 11 (p ≡ 3 mod 4) | not examined. The index-2 affine subgroup has two orbits on the arcs, so the prime-power argument does not apply directly. |
| others | not examined |

---

## 6. 3-uniform properties (S_n on triples) (`3u`, `gk`)

The KSS argument needs an Oliver group transitive on the triples. AGL(1, c) is 3-homogeneous only for c ∈ {5, 8, 32}, by Kantor's classification (`3u` §3.1). Beyond those, the notes give density and threshold results (Θ(n²) against C(n,3)), not evasiveness.

| n | monotone |
|---|---|
| 3 | one coordinate: evasive |
| 4 | S₄ on 4 complements: evasive (RV) |
| 5 | same as graph properties at 5: evasive |
| **6** | **open**. M\*_OCR = 12 exactly. 0 of 903 sampled OCR properties are 𝔽₂-acyclic (`oen` §7.9; `bsr` ledger). |
| 8 | evasive (AGL(1,8) is 3-homogeneous and Oliver) |
| 7, 9, 10, … | not settled, apart from 32 (as for 8) |

*Chiral 3-uniform at n = 6:* least e_max 8; 0 of 2,240 sampled OCR properties are 𝔽₂-acyclic (`oen` §7.9).

*k-uniform, general.* At n = k + 1 the setting is weakly symmetric on k + 1 points, so it is evasive when k + 1 is a prime power. Otherwise see `gk` §§1–2 (orbit law, twist factor).

---

## 7. One line per n

- **1:** degenerate everywhere.
- **2:** every setting is degenerate or trivially evasive, except directed chiral, which is not weakly symmetric.
- **3:** prime. Evasive in every setting with content.
- **4:** evasive everywhere monotone. Chiral 4 carries the smallest non-monotone mismatched counterexample (A₄ on K₄'s edges, as N = 6). Oriented n = 4 is non-evasive in the ternary model.
- **5:** evasive (KSS). Chiral is closed by exhaustion. Adamaszek's non-monotone non-evasive graph property has matched endpoints. Directed chiral has OCR candidates, unchecked.
- **6:** monotone graph properties evasive (KSS); chiral evasive and closed by census. 3-uniform is open. Weakly symmetric monotone is evasive. Mismatched weakly symmetric has a counterexample; mismatched graph properties are undecided.
- **7, 8, 9:** evasive for graphs, digraphs and chiral graphs. 8 is also evasive for 3-uniform.
- **10:** the first open graph case. Weakly symmetric monotone is settled (A₅ exhaustive).
- **11:** evasive for graphs and chiral graphs. The mismatched-endpoint graph question is open, since counting does not force it.
- **12:** graphs open. Weakly symmetric monotone is settled (T(12,162)). Illies's mismatched counterexample lives here.
- **13:** graphs evasive; the chiral frontier is open.
- **14:** graphs open; weakly symmetric open at PSL(3,2) and PSL(2,13).
- **15:** graphs open.
- **18, 34, 50, 98:** OCR bounds only (`bsr` §7.11).
