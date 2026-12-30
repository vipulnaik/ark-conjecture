# Henriksson's counterexample to the monotone weakly symmetric conjecture

*What it is, how it works in this project's language, how large it is, and what it does and does not say about graph properties. Source: A. Henriksson, "A counterexample to the Rivest–Vuillemin conjecture on monotone Boolean functions", preprint (Zenodo v1 12 December 2026, v2 25 December 2026), with a Lean 4.35 proof at https://github.com/ad-he-nx/rivest-vuillemin-lean. Read and analysed in session 20 (`session-log-20.md` §130).*

**Status.**

| claim | standing |
|---|---|
| a nonconstant monotone weakly symmetric f with D(f) ≤ m − 1 exists | **claimed**, with a Lean proof; **not independently reviewed** (the repo says so). The Lean statements in `Challenge.lean` were read here and are faithful. The build was **not run here**: a safety check blocked it in the cloud session |
| D(f_n) ≤ n^{1−ε} along n = m^j | follows from the first claim by Kulkarni's iteration (ITCS 2013), as the paper says |
| the size of m | **computed here** (§3), from the Lean proof terms; the paper does not evaluate it |
| the existential ladder collapse (§2) | **an inference here**, not in the paper; two points to check are listed |

---

## 1. The construction, in four steps

1. **The seed.** Lutz's triangulation N of the 2-skeleton of the Poincaré homology sphere: 11 points, 30 triangles. N is ℤ-acyclic but not contractible (π₁ is the binary icosahedral group). Its nerve X, one vertex per triangle, is vertex-transitive under A₅ and homotopy equivalent to N. X is 11-dimensional, with face numbers 30, 330, 1150, …, 60, 5. It is *not* the 5-dimensional 30-vertex Lutz complex A of `monotone-transitive-note.md` §6 item 3a; both come from the same identified dodecahedron.
2. **"Simple" families (Lemmas 2 and 4).** A family is *simple* if some sequence of Alexander duals, ghost extensions (unused coordinates) and renamings reaches one with a cut decomposition, i.e. a collapsible one. Simplicity is unchanged by elementary expansions and collapses (Lemma 2), so it depends only on a stable simple-homotopy type. A dual of a ghost extension acts like a suspension (δδP contains ΣP), which kills π₁. The suspension ΣN is contractible, and a 475-move certificate of expansions and collapses, checked in the Lean kernel, takes it to the empty family. Two Dowker-type swaps carry simplicity from N to X.
3. **Restoring transitivity (Lemma 3).** The ghost extensions destroy transitivity. A substitution with "private coordinates" rebuilds it: each ghost extension by a set C replaces the ground set W by (C ⊔ {0}) × W and the family by a product of copies. The result is a collapsible, vertex-homogeneous family K that is not a simplex. Joswig–Lutz (2005, Remark 4.18) had listed the existence of such a K as open.
4. **From collapsible to non-evasive (Sections 4–5).** Fix a cut decomposition of K. Its k faces form k/2 pairs. Take |I| = k/2 + 1 copies of K, indexed by the upper members of the pairs plus one extra label ∗, and cover their product P by translated subfamilies weighted by the pairs' ranks (Lemma 5). The input has one bit per tuple (source block s, row v, target block t ≠ s, tag i, group element g ∈ H = Aut(P)), over three blocks. Reading block A in decreasing weight always leaves one bit immaterial (Lemma 6).

The iteration to n^{1−ε} is Kulkarni's observation (ITCS 2013, `literature-findings.md`): compose f with m copies of itself.

---

## 2. What is general: the ladder collapses existentially

> **For vertex-homogeneous complexes, the following exist together or not at all:** a ℤ-acyclic non-simplex, a contractible one, a collapsible one, and (for the monotone functions) a nonconstant non-evasive weakly symmetric function.

*This is an inference here from the paper's general lemmas, not a statement in the paper.* The "⟸" directions are classical; "non-evasive ⟹ collapsible" is Kahn–Saks–Sturtevant. The "⟹" chain, from a ℤ-acyclic vertex-homogeneous non-simplex X, runs as follows. Every step except the choice of seed is general.

1. **ℤ-acyclic ⟹ (suspension) contractible.** ℤ-acyclic implies connected, so ΣX is simply connected and ℤ-acyclic, hence contractible. No transitivity is lost: the suspension is realised inside "simple" families, below.
2. **Contractible ⟹ simple.** A contractible finite complex is simple-homotopy equivalent to a point, since the Whitehead group of the trivial group is 0. So ΣX reduces to a point by elementary expansions and collapses, with new vertices as ghost coordinates. Lemma 2 (simplicity is unchanged by expansions and collapses) makes ΣX simple at each move, and the un-suspension step (δδP contains ΣP) makes X simple. For a contractible seed, step 1 is skipped.
3. **Simple and transitive ⟹ collapsible and transitive (Lemma 3).** Fully general: any proper, transitive, simple lower family yields a proper, transitive one with a cut decomposition, i.e. a collapsible vertex-homogeneous non-simplex K.
4. **Collapsible and transitive ⟹ non-evasive (Sections 4–5).** Fully general: the gadget needs only K finite, proper, collapsible and vertex-transitive. Transitivity is used twice: K contains every singleton, and automorphisms carry w to each pivot. Without symmetry this step is classical, since the derived subdivision of a collapsible complex is non-evasive (Welker 1999). But a derived subdivision is not vertex-transitive, because faces of different dimensions become vertices. The gadget's novelty is doing the step while keeping transitivity.

**What is specific to the paper.** The seed N; the Dowker detour, needed because A₅ is not transitive on N's 11 points, whereas the nerve X is vertex-transitive; and the explicit 475-move certificate, which makes step 2 checkable in the Lean kernel.

**Where the collapse stops.** At ℤ-acyclic: torsion survives suspension, so a ℚ-acyclic or χ = 1 seed does not make step 1 work.

**A consequence.** Oliver's ℤ-acyclic vertex-homogeneous non-simplex (1970s, cited by Kahn–Saks–Sturtevant) already implied a counterexample, once the transitivity-preserving lifts of steps 2–4 existed.

*To check before relying on the chain:* (i) step 2 for simplicial complexes, possibly after subdivision (harmless here, since only the moves matter); (ii) that Lemma 3 needs nothing beyond "proper, transitive, simple", which the Lean `Realized` / `Simple.seed` code suggests.

**For graph properties the rungs stay separate.** Steps 3 and 4 both destroy the diagonal action of S_n on pairs (§5). Whether a collapsible graph-property complex forces a non-evasive graph property is open.

---

## 3. The cost of each step, and Henriksson's instance

Notation: the seed X has u₀ vertices. K, the output of step 3, has u vertices, k faces (counting ∅; k is even) and |Aut K| = A. The final function has m coordinates.

| step of §2 | what it costs | status |
|---|---|---|
| 1. suspension | at most two ghost/dual pairs (the un-suspension step) and 1 or 2 coordinates | done, exact |
| 2. contractible ⟹ simple | one ghost of size \|E\| (the new vertices the certificate uses) plus δ ghost/dual pairs of size 1, where δ counts the alternations between runs of expansions and runs of collapses, given the Lean transfer rule below | δ is **exact** for a given certificate (`henriksson_size.py`). How small \|E\| and δ can be for a given seed is **pending** |
| 3. substitution (Lemma 3) | each ghost of size c multiplies the ground set by c + 1, and the family becomes a product of c + 1 copies; each dual complements it. So u = u₀ · Π(cᵢ + 1). After a final doubling and dual, k ≥ 2^{u/2+1} − 1, and k ≤ 2^u | **exact for u**; k is bounded, not computed |
| 4. gadget | m = 6 · \|V\| · \|I\| · \|H\| = 6 · u · (k/2 + 1)² · \|Aut P\|, with P the join of k/2 + 1 copies of K. If K is not a join, Aut P = Aut(K) ≀ Sym(I) and **m = 6 · u · (k/2 + 1)² · A^{k/2+1} · (k/2 + 1)!** | exact formula. Whether a smaller transitive subgroup of H can replace H is **pending** |
| iteration (Kulkarni) | n = m^j with D ≤ (m − 1)^j | exact |

**The transfer rule.** This is `Simple.transfer` in `Cuts.lean`, the mechanism behind step 2's δ. When the known family is the larger one, a Step at the leaf of a witness appends a ghost of size 1 and a dual. Each dual already in the witness flips the direction. `Words.move_ok` uses that direction for additions and the other for removals. Hence δ is the number of direction changes, and a certificate with all expansions first (always possible by Whitehead's rearrangement lemma) has δ = 1.

**What dominates.** In step 4 the factorial does: log m ≈ (k/2) log k + (k/2) log A, so m depends on K mainly through its number of faces. Indexing the bits by all of H is what makes the bits a single orbit and forces the factorial. In step 3, k is close to 2^u whenever the last operation is a dual of a product. So, as a rule, log₂ log₂ m ≈ u/2 = u₀ · Π(cᵢ + 1)/2.

**Henriksson's instance, put together** (`scripts/henriksson_size.py`, output `outputs/henriksson_size.txt`, which replays the certificate against the cloned repo):

| quantity | value |
|---|---|
| seed | X, the nerve: u₀ = 30 |
| step 2 | 475 moves (176 additions, 299 removals) give δ = 145. Un-suspension adds 2 + 1 and the final Dowker transfer 1, for **149** ghost/dual pairs, plus one ghost of the 11 points |
| step 3 | u = 30 · 12 · 2¹⁴⁹ ≈ 2^157.5 ≈ 2.6 × 10⁴⁷; k ≥ 2^{u/2+1} − 1 |
| step 4 | \|H\| ≥ (k/2 + 1)!, so log₂ log₂ m ≈ u/2, i.e. **log₂ log₂ log₂ m ≈ 156.5** |

The paper notes that m is a multiple of 6 and that only m ≥ 15 is known for the least one.

**Most of this is avoidable.**
- *Rearranging the certificate* (step 2). With δ = 1, the total is about 5 ghost/dual pairs, u ≈ 11,500 and log₂ log₂ m ≈ 5,800. **Pending:** constructing the rearranged certificate and rerunning the count.
- *A smaller group in place of H* (step 4). **Pending:** check whether Lemma 5 survives.
- *A better seed.* A contractible seed skips step 1, and a collapsible one skips steps 1–3. Our 336 contractible chiral complexes at n = 6 are 15-vertex vertex-homogeneous non-simplices (`orbital-evasiveness-notes.md` §7.9). If one is collapsible, K = X with u = 15 and k = 13,024 (solution 397), and with A ≥ 360, **log₂ m ≈ 128,000**. If none is, a rearranged certificate with e new vertices gives log₂ log₂ m ≈ 60(e + 1). **Pending:** the collapsibility tests. So far 10,000 random restarts per pair collapsed none of the 168 pairs, and CP-SAT was inconclusive (`orbital-evasiveness-notes.md` §7.9). That makes the contractible route, a rearranged certificate for one seed, the more promising of the two.

---

## 4. Its arithmetic and its μ\*

- **Far from a prime power, in both senses.** n₀! with n₀ = k/2 + 1 divides m. So every prime up to n₀ divides m, and the largest prime-power divisor satisfies q(m) ≈ m^{1/log₂ n₀}, here about m^(10⁻⁴⁷). Most of this is a construction artefact: tagging by all of H forces the factorial. The factor 6 guarantees m is never a prime power, as Rivest–Vuillemin require.
- **μ\* of its group is tiny.** The best Oliver subgroups found combine a Sylow subgroup of H, a cyclic group on the tags and a q-group on the rows. They give least orbits of order (|H|_p/|H|) · m, so μ\* ≈ m^{o(1)}, while the largest accepted set has between m/u and m(d + 1)/u bits (d + 1 the largest face size of K). So orbital annihilation never comes near. The construction lives where its group is "Oliver-poor" relative to its size, the opposite of graphs, where μ\* ≥ c · C(n, 2).
- **Consistency with Proposition 1.** A transitive Oliver subgroup forces evasiveness (`monotone-transitive-note.md` §1), so the full symmetry group of f cannot contain one. The counterexample lives exactly in the gap the transitive-Oliver criterion identifies, with A₅ (non-solvable, Floyd–Richardson) doing the work.

---

## 5. Why it does not reach graphs or k-uniform hypergraphs

- **No additive structure.** For graphs, the coordinates are pairs from an n-set with S_n acting diagonally. An additive split n = a + b then gives edge orbits of quadratic size, which is where μ\*'s number theory enters. Here every component of a bit (s, v, t, i, g) carries its own independent symmetry, so orbits are products of component orbits, and additive decompositions have nothing to act on. *Near miss:* the row v = (j, u) and the tag i both range over I, but two independent copies of Sym(I) act on j and on i, not one diagonal copy.
- **Primitivity.** S_n acting on k-subsets is primitive for n > 2k. Every step of the construction produces an imprimitive group (ghost coordinates, products of copies, rows of bits), and subgroups of an imprimitive group are imprimitive. So, unless f has more symmetry than the construction builds in, f has no Johnson presentation (`johnson-presentations.md`) of any arity, and arity cannot be tuned to fit it.
- **Which operations survive for hypergraphs.** Alexander duality preserves S_n-invariant k-uniform families. Ghosting has no analogue: adding a vertex adds the k-sets that contain it, which are not inert. Products and the three-block gadget have no diagonal analogue.
- **Large k is the interesting regime.** m\*_k(n) = Ω(n²) and O(n² log n) at every k (`general-k-note.md` §5), against C(n, k) ~ n^k. Relative to the ambient, the orbital obstruction weakens as k grows, while primitivity stays rigid. If a counterexample with a single symmetric-group action exists, large-k hypergraphs are the place to look, and it would need a construction that respects primitivity.

**Open question this raises.** For graph properties, which rung's obstruction can be removed by a size-increasing operation compatible with S_n acting on pairs?

---

## 6. Why this project did not find it

- **The searches fixed N and the group.** Every tool here asks how high a candidate climbs the ladder at a given degree. The paper changes the degree enormously while keeping transitivity.
- **The building-up operations we had remove no obstruction.** The inflation to the regular action (`monotone-transitive-note.md` §6 item 0) preserves every rung. Joins preserve evasiveness (Welker), which was the lesson of the 60-vertex Lutz join. The missing move was Alexander duality with dummy coordinates, a suspension that kills π₁. The dual of a join is not a join.
- **There was no lift between rungs.** The ladder had rungs and no way of carrying a complex from one to the next. The paper has two lifts: ℤ-acyclic to stably collapsible, and collapsible plus transitive to non-evasive. Neither improves a quantity; each removes one obstruction, paid for in size.
- **Two leads went unchased.** Barmak–Minian's remark that collapsible vertex-homogeneous non-simplices exist was treated as an unverified citation (`literature-findings.md` §25). And the Adiprasito–Benedetti–Menara announcement (§7) was never found, though Benedetti was already in the notes (`literature-findings.md` §27).

---

## 7. Provenance, and the parallel claim

- **Disclosed AI assistance.** `formalization.yaml` and the paper's "Use of AI tools" section credit GPT-6.3 Astra (OpenAI) with assistance in "the research, programs and draft", and GPT-6 via OpenAI Codex with the Lean 4.35 port, the standalone statements and the submission material. The paper states that the author is responsible for the content.
- **The author works at scale.** The GitHub account ad-he-nx holds dozens of further Lean repositories from December 2026 alone, most on named open problems or known results across unrelated fields: the Moore bound, Gilbert–Pollak, Brocard–Ramanujan, Erdős #462, Shelah's universality spectrum, halving lines, and others. It also has many "roadmap" pull requests to TauCetiProject. The project's internal name, `UP0693`, looks like an identifier from a problem catalogue.
- **The parallel claim.** Adiprasito, Benedetti and Menara announced a counterexample in talks at Miami (April 2026) and at Combinatorial Algebraic Topology & Applications IV in Pisa (23 June 2026; abstract at https://indico.sns.it/event/134/contributions/1080/). Their paper, "On the Topological Evasiveness Conjecture", is listed as in preparation on Benedetti's publications page (https://www.math.miami.edu/~bruno/publications.html), and no slides are posted. Henriksson cites it, describes it only as "a complex of very high dimension", and says his proof is "independent of their announced result". That is a claim about provenance, not that the construction differs.
