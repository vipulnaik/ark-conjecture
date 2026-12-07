# Small numbers: what is known at each n

*A lookup page. For each small n it records what is known, in each setting, about monotone evasiveness and about mismatched endpoints (f(∅) ≠ f(full)). It proves nothing new: every entry points to the document that holds the argument or the computation, except two short derivations marked as such. Where this page and its source disagree, the source is right and this page needs fixing.*

**How the page is laid out.** §0 gives the settings and where each stops being degenerate. §§1–6 take one setting at a time, with one row per n. §7 turns this around: one entry per n, summarising across all the settings.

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

*Mismatched endpoints, not monotone.* This is Rivest–Vuillemin's original question. At prime powers their counting makes every such f evasive. Elsewhere counterexamples exist, including infinite families (`mtn` §5b).

| N | monotone | mismatched endpoints (not monotone) |
|---|---|---|
| 1 | degenerate | degenerate |
| 2 | evasive (RV) | evasive (RV) |
| 3 | evasive (RV) | evasive (RV) |
| 4 | evasive (RV) | evasive (RV) |
| 5 | evasive (RV) | evasive (RV) |
| **6** | evasive: the scan finds a transitive Oliver subgroup in every transitive group | **counterexample**, the smallest: A₄ on the 6 edges of K₄ (T(6,4)), eight non-evasive systems with D = 5 (`mtn` §5b, `rv6_a4.py`) |
| 7 | evasive (RV) | evasive (RV) |
| 8 | evasive (RV) | evasive (RV) |
| 9 | evasive (RV) | evasive (RV) |
| **10** | evasive. A₅, A₆ and M₁₀ on 10 points lack a transitive Oliver subgroup, but an exhaustive search at A₅ finds no non-evasive property, and A₆ and M₁₀ both contain that A₅ (`mtn` §3 table, §6 items 0 and 3) | not recorded in `mtn` |
| 11 | evasive (RV) | evasive (RV) |
| **12** | evasive. T(12,162) is settled by bi-resistance (`mtn` §4) | **counterexample**: Illies (1978), ℤ/12 on a 3 × 4 torus grid (`mtn` §5b, `illies12.py`). Often misquoted as monotone; it is not. |
| 13 | evasive (RV) | evasive (RV) |
| **14** | **open by these methods** at T(14,10) = PSL(3,2) and T(14,30) = PSL(2,13), which admit bi-resistant properties. `mtn` §3 records the literature's verification range as N ≤ 14. | not recorded |
| 15 | beyond the `mtn` scan (degrees 4–14) | not recorded |
| 16 | evasive (RV) | evasive (RV) |
| 17 | evasive (RV) | evasive (RV) |
| 18 | beyond the scan | not recorded |
| 19 | evasive (RV) | evasive (RV) |

*The general shape.* Monotone failures of Proposition 1 can occur only at composite degrees that are not prime powers. Through N = 14 only 10, 12 and 14 have any.

---

## 2. Graph properties (S_n on pairs)

KSS give evasiveness at every prime power, and at n = 6 as a separate case (`pc` A33). The large-n density results are in `aod` and `oen` and are not repeated here.

The last column asks whether some non-evasive graph property, not necessarily monotone, has f(∅) ≠ f(K_n). "Counting" refers to the parity argument of `oen` §7.14.

| n | monotone | non-evasive with mismatched endpoints |
|---|---|---|
| 1 | no coordinates | — |
| 2 | degenerate | none (one coordinate) |
| 3 | evasive (KSS) | none: counting forces matched endpoints |
| 4 | evasive (KSS). Every graph property is evasive, monotone or not (`oen` §7.14). | none |
| 5 | evasive (KSS). Up to negation there is exactly one non-evasive property, Adamaszek's (11 classes; not monotone), and its endpoints are **matched** (`sdv` §13a, `oen` §7.14). | none: Adamaszek's is the only candidate, and counting forces matched |
| **6** | evasive (KSS). OCR census (`oen` §7.9): only P1 and its dual P2 are OCR. Both are ℚ-acyclic with torsion, not ℤ-acyclic. | **undecided** after about 5 h across CP-SAT, two DFS versions and counting (`oen` §7.14; session log §§119–120). All four second-level skeletons pass the counting. |
| 7 | evasive (KSS) | none: counting forces matched |
| 8 | evasive (KSS) | not examined |
| 9 | evasive (KSS) | not examined |
| **10** | **open**, and the first open case. The Iso frame forces a spanning member with ≥ 20 edges. The 2K₅, +K₅₅, +Petersen and small templates all fail. Small-support groups have too many invariant graphs to enumerate (`oen` §7.9; `sdv` for the CSP runs). | not examined |
| 11 | evasive (KSS) | **open**: counting forces nothing (k = ±2) (`oen` §7.14) |
| 12 | open (`sdv` for the battery status) | not examined |
| 13 | evasive (KSS) | not examined |
| 14 | open | not examined |
| 15 | open | not examined |
| 16 | evasive (KSS) | not examined |
| 17 | evasive (KSS) | not examined |
| 18 | open. M\*_OCR(18) ≥ 81 has a hand proof (`bsr` §7.9, §7.11 ledger) | not examined |
| 19 | evasive (KSS) | not examined |
| 34, 50, 98 | open. The field family fails at each (`bsr` §7.11 ledger) | not examined |

---

## 3. Chiral graph properties (A_n on pairs) (`chi`)

The KSS argument transfers only where A_n contains a suitable Oliver group (`chi` §4, Theorem 2):
- full density at n = 2^a (a ≥ 2) and at prime powers ≡ 3 (mod 4);
- density ½ at primes ≡ 1 (mod 4), where the argument gives no contradiction;
- at proper prime powers ≡ 1 (mod 4), it depends on n: full at 9, 49, 81, 121, and ½ at 25, 169.

| n | monotone |
|---|---|
| 1 | no coordinates |
| 2 | degenerate |
| 3 | evasive: A₃ = C₃ is transitive on 3 coordinates (RV) |
| 4 | evasive: AGL(1,4) ≤ A₄ is 2-transitive and Oliver (`chi` §4) |
| **5** | evasive, **closed** by exhaustion: A₅ on the 10 pairs (`chi` §6 item 5; `mtn` §3 table). The first case where the KSS argument fails (5 ≡ 1 mod 4). |
| **6** | evasive, **closed** by census (`chi` §6; `oen` §7.9). 7,894 OCR properties; all 860 𝔽₂-acyclic ones are evasive. 336 are contractible (168 mirror pairs; 336 = 4·84). 12 of the pairs are certified non-collapsible and 156 are undecided. |
| 7 | evasive (Theorem 2; 7 ≡ 3 mod 4) |
| 8 | evasive (Theorem 2; 2³) |
| 9 | evasive, closed twice (`chi` §4 box and §6 item 5) |
| 10 | open. The chiral Iso frame needs the same ≥ 20-edge spanning member as graphs (`oen` §7.9). |
| 11 | evasive (Theorem 2) |
| 12 | open |
| **13** | **open, and the chiral frontier**: the next prime ≡ 1 (mod 4) (`chi` §4) |
| 14 | open |
| 15 | open |
| 16 | evasive (Theorem 2) |
| 17 | open (prime ≡ 1 mod 4) |
| 18 | open |
| 19 | evasive (Theorem 2) |

*Mismatched endpoints, not monotone.* The N = 6 counterexample of §1 *is* a chiral object. It lives under A₄ on the edges of K₄, so it is a non-evasive chiral graph property on 4 vertices with mismatched endpoints (`mtn` §5b). The chirality is essential: S₄ on the same 6 edges gives graph properties at n = 4, and those are all evasive. *(Observation made on this page.)*

---

## 4. Directed properties (S_n on arcs) (`dir`)

KSS covered digraphs from the start; this is Karp's own formulation, and every prime power is evasive (`dir` §1).

| n | monotone |
|---|---|
| 1 | no coordinates |
| 2 | evasive: S₂ is transitive on 2 arcs (RV) |
| 3 | evasive (KSS) |
| 4 | evasive (KSS) |
| 5 | evasive (KSS). There is no nontrivial OCR property at all: AGL(1,5) is arc-transitive (`oen` §7.9). |
| 6 | not settled in these notes. The forcing system on arcs stops at μ\*_dir = 12 (provisional; `bsr` §7.10, `dir` §6 item 3). |
| 7 | evasive (KSS) |
| 8 | evasive (KSS) |
| 9 | evasive (KSS) |
| 10 | not settled in these notes. Forcing stops at μ\*_dir = 40 (provisional). The 2p and 3p constructions fail on arcs (`dir` §5b). |
| 11 | evasive (KSS) |
| 12 | not examined |
| 13 | evasive (KSS) |
| 14 | not examined |
| 15 | not examined |
| 16 | evasive (KSS) |
| 17 | evasive (KSS) |
| 18 | not examined |
| 19 | evasive (KSS) |

*Oriented graphs, ternary model* (`dir` §§4–5b). At n = 4, "has a dominant vertex" and "has a sink" are **non-evasive** (D = 4 against 6); that is the known directed-world counterexample. The ternary oriented conjecture for nontrivial properties implies ARK (`dir` §5a). The exhaustive n = 4 sweep has not been done (`dir` §6 item 1c).

---

## 5. Directed chiral properties (A_n on arcs)

*Short derivation, not stated in `dir`.* If A_n contains a 2-transitive Oliver group, that group is transitive on the arcs, so every nontrivial monotone directed chiral property is evasive. This applies at n = 2^a (a ≥ 2), via AGL(1, 2^a), and at n = 9, via the group in `chi` §4's box. At prime powers ≡ 3 (mod 4) the chiral group is only 2-homogeneous: it has two orbits on the arcs, so the argument does not apply directly.

| n | monotone |
|---|---|
| 1 | no coordinates |
| 2 | not weakly symmetric (A₂ trivial); need not be evasive |
| 3 | not weakly symmetric (two arc orbits); not examined |
| 4 | evasive (derivation above) |
| **5** | **OCR properties exist**, least e_max 10 (`oen` §7.9). Whether any is non-evasive has not been checked. |
| 6 | not examined |
| 7 | not examined (two arc orbits under the index-2 affine group) |
| 8 | evasive (derivation above) |
| 9 | evasive (derivation above) |
| 10 | not examined |
| 11 | not examined (as for 7) |
| 12 | not examined |
| 13 | not examined |
| 14 | not examined |
| 15 | not examined |
| 16 | evasive (derivation above) |
| 17 | not examined |
| 18 | not examined |
| 19 | not examined (as for 7) |

---

## 6. 3-uniform properties (S_n on triples) (`3u`, `gk`)

The KSS argument needs an Oliver group transitive on the triples. AGL(1, c) is 3-homogeneous only for c ∈ {5, 8, 32}, by Kantor's classification (`3u` §3.1). Beyond those, the notes give density and threshold results (Θ(n²) against C(n,3)), not evasiveness.

| n | monotone |
|---|---|
| 1, 2 | no coordinates |
| 3 | degenerate |
| 4 | evasive: S₄ on 4 complements (RV) |
| 5 | evasive: the same as graph properties at 5 |
| **6** | **open**. M\*_OCR = 12 exactly; 0 of 903 sampled OCR properties are 𝔽₂-acyclic (`oen` §7.9; `bsr` ledger). Chiral 3-uniform: least e_max 8; 0 of 2,240 sampled are 𝔽₂-acyclic. |
| 7 | not settled |
| 8 | evasive: AGL(1,8) is 3-homogeneous and Oliver |
| 9 | not settled |
| 10 | not settled |
| 11 | not settled |
| 12 | not settled |
| 13 | not settled |
| 14 | not settled |
| 15 | not settled |
| 16 | not settled |
| 17 | not settled |
| 18 | not settled |
| 19 | not settled |

*Beyond the table.* n = 32 is evasive, as for 8.

*k-uniform in general.* At n = k + 1 the setting is weakly symmetric on k + 1 points, so it is evasive when k + 1 is a prime power. Otherwise see `gk` §§1–2 (the orbit law and the twist factor).

---

## 7. Number by number

Each entry runs through the settings in the order of §§1–6: weakly symmetric (W), graph (G), chiral (C), directed (D), directed chiral (DC), 3-uniform (3U). "Mismatched" means a non-evasive function with f(∅) ≠ f(full), not necessarily monotone.

**n = 1.** Degenerate in every setting: W has one coordinate, and the others have none.

**n = 2.**
- W, G, C: degenerate.
- D: evasive (two arcs, swapped).
- DC: not weakly symmetric.
- 3U: no coordinates.

**n = 3 (prime).**
- W, G, C, D: evasive. G has no mismatched example (counting).
- DC: not weakly symmetric.
- 3U: degenerate.

**n = 4 (2²).**
- W, G, C, D, DC, 3U: all evasive in the monotone sense.
- G: every property is evasive, monotone or not.
- C: the smallest mismatched counterexample lives here (A₄ on K₄'s edges, which is W at N = 6).
- Oriented: non-evasive properties exist in the ternary model.

**n = 5 (prime, ≡ 1 mod 4).**
- W, G, D: evasive.
- G: Adamaszek's non-evasive property is unique and has matched endpoints, so there is no mismatched example.
- C: closed by exhaustion, although the KSS argument fails.
- D: no nontrivial OCR property.
- DC: OCR candidates exist, unchecked.
- 3U: the same as G, so evasive.

**n = 6.**
- W: monotone evasive. A mismatched counterexample exists (A₄, D = 5).
- G: monotone evasive (KSS); only P1/P2 are OCR. Mismatched: **undecided**.
- C: closed by census. 336 contractible properties, all evasive.
- D: not settled in these notes.
- DC: not examined.
- 3U: **open**. No 𝔽₂-acyclic OCR property in a sample of 903.

**n = 7 (prime, ≡ 3 mod 4).**
- W, G, C, D: evasive. G has no mismatched example (counting).
- DC: not examined.
- 3U: not settled.

**n = 8 (2³).**
- W, G, C, D, DC: evasive.
- 3U: evasive (AGL(1,8)).

**n = 9 (3²).**
- W, G, C, D, DC: evasive. C is closed twice.
- 3U: not settled.

**n = 10.**
- W: monotone evasive (A₅ exhaustive). Mismatched not recorded.
- G: **the first open case**. Spanning member with ≥ 20 edges required; the templates fail.
- C: open.
- D: not settled.
- DC: not examined.
- 3U: not settled.

**n = 11 (prime, ≡ 3 mod 4).**
- W, G, C, D: evasive.
- G mismatched: **open**, since counting forces nothing.
- DC: not examined.
- 3U: not settled.

**n = 12.**
- W: monotone evasive (T(12,162)). Mismatched counterexample: Illies.
- G, C: open.
- D, DC: not examined.
- 3U: not settled.

**n = 13 (prime, ≡ 1 mod 4).**
- W, G, D: evasive.
- C: **open, the chiral frontier**.
- DC: not examined.
- 3U: not settled.

**n = 14.**
- W: monotone **open by these methods** (PSL(3,2), PSL(2,13)).
- G, C: open.
- D, DC: not examined.
- 3U: not settled.

**n = 15.**
- W: beyond the `mtn` scan.
- G, C: open.
- D, DC: not examined.
- 3U: not settled.

**n = 16 (2⁴).**
- W, G, C, D, DC: evasive.
- 3U: not settled.

**n = 17 (prime, ≡ 1 mod 4).**
- W, G, D: evasive.
- C: open.
- DC: not examined.
- 3U: not settled.

**n = 18.**
- W: beyond the scan.
- G: open, with M\*_OCR(18) ≥ 81 by hand proof.
- C: open.
- D, DC: not examined.
- 3U: not settled.

**n = 19 (prime, ≡ 3 mod 4).**
- W, G, C, D: evasive.
- DC: not examined.
- 3U: not settled.

**n = 34, 50, 98.** G: open. The field family fails at each (`bsr` §7.11).
