# Henriksson's counterexample to the monotone weakly symmetric conjecture

*What it is, how it works in this project's language, how large it is, and what it does and does not say about graph properties. Source: A. Henriksson, "A counterexample to the Rivest–Vuillemin conjecture on monotone Boolean functions", preprint (Zenodo v1 12 December 2026, v2 25 December 2026), with a Lean 4.35 proof at https://github.com/ad-he-nx/rivest-vuillemin-lean. Read and analysed in session 20 (`session-log-20.md` §130).*

**Status.**

| claim | standing |
|---|---|
| a nonconstant monotone weakly symmetric f with D(f) ≤ m − 1 exists | **claimed**, with a Lean proof; **not independently reviewed** (the repo says so). The Lean statements in `Challenge.lean` were read here and are faithful. The build was **not run here**: a safety check blocked it in the cloud session |
| D(f_n) ≤ n^{1−ε} along n = m^j | follows from the first claim by Kulkarni's iteration (ITCS 2013), as the paper says |
| the size of m | **computed here** (§5), from the Lean proof terms; the paper does not evaluate it |
| the existential ladder collapse (§4) | **an inference here**, not in the paper; two points to check are listed |

---

## 1. The construction, in four steps

1. **The seed.** Lutz's triangulation N of the 2-skeleton of the Poincaré homology sphere: 11 points, 30 triangles. N is ℤ-acyclic but not contractible (π₁ is the binary icosahedral group). Its nerve X, one vertex per triangle, is vertex-transitive under A₅ and homotopy equivalent to N. X is 11-dimensional, with face numbers 30, 330, 1150, …, 60, 5. It is *not* the 5-dimensional 30-vertex Lutz complex A of `monotone-transitive-note.md` §6 item 3a; both come from the same identified dodecahedron.
2. **"Simple" families (Lemmas 2 and 4).** A family is *simple* if some sequence of Alexander duals, ghost extensions (unused coordinates) and renamings reaches one with a cut decomposition, i.e. a collapsible one. Simplicity is unchanged by elementary expansions and collapses (Lemma 2), so it depends only on a stable simple-homotopy type. A dual of a ghost extension acts like a suspension (δδP contains ΣP), which kills π₁. The suspension ΣN is contractible, and a 475-move certificate of expansions and collapses, checked in the Lean kernel, takes it to the empty family. Two Dowker-type swaps carry simplicity from N to X.
3. **Restoring transitivity (Lemma 3).** The ghost extensions destroy transitivity. A substitution with "private coordinates" rebuilds it: each ghost extension by a set C replaces the ground set W by (C ⊔ {0}) × W and the family by a product of copies. The result is a collapsible, vertex-homogeneous family K that is not a simplex. Joswig–Lutz (2005, Remark 4.18) had listed the existence of such a K as open.
4. **From collapsible to non-evasive (Sections 4–5).** Fix a cut decomposition of K. Its k faces form k/2 pairs. Take |I| = k/2 + 1 copies of K, indexed by the upper members of the pairs plus one extra label ∗, and cover their product P by translated subfamilies weighted by the pairs' ranks (Lemma 5). The input has one bit per tuple (source block s, row v, target block t ≠ s, tag i, group element g ∈ H = Aut(P)), over three blocks. Reading block A in decreasing weight always leaves one bit immaterial (Lemma 6).

The iteration to n^{1−ε} is Kulkarni's observation (ITCS 2013, `literature-findings.md`): compose f with m copies of itself.

---

## 2. Which parts are general

- **General:** Lemma 2, Lemma 3, the un-suspension step, and the Section 5 gadget. The gadget needs only K finite, proper (not a simplex), collapsible and vertex-transitive. Transitivity is used twice: K contains every singleton, and automorphisms carry w to each pivot.
- **Specific:** the seed N, the Dowker detour (needed because A₅ is not transitive on N's 11 points), and the 475-move certificate.
- **What is new in step 4.** Without symmetry, the step from collapsible to non-evasive is classical: the derived subdivision of a collapsible complex is non-evasive (Welker 1999). But a derived subdivision is not vertex-transitive, since faces of different dimensions become vertices. The gadget's novelty is doing this step while keeping transitivity.

So, for monotone weakly symmetric functions:

> **some nonconstant non-evasive f exists ⟺ some collapsible vertex-homogeneous non-simplex exists.**

"⟹" is Kahn–Saks–Sturtevant; "⟸" is the gadget, at a very large cost in size.

---

## 3. The formula for m from K

Let K have u vertices, k faces (counting ∅; k is even) and |Aut K| = A. Then |I| = k/2 + 1, |V| = |I| · u, and

  **m = 6 · |V| · |I| · |H| = 6 · u · (k/2 + 1)² · |Aut P|.**

Here P is the join of |I| copies of K. A transitive non-simplex has no cone vertex, and such joins factor uniquely, so if K is not itself a join, Aut P = Aut(K) ≀ Sym(I) and

  **m = 6 · u · (k/2 + 1)² · A^{k/2+1} · (k/2 + 1)!.**

The factorial dominates: log m ≈ (k/2) log k + (k/2) log A. So m depends on K mainly through its number of faces. Indexing the bits by all of H is what keeps the bits a single orbit. Any subgroup of H that is transitive on V and contains the needed automorphisms gᵢ might do instead, which would remove most of the size; this is not checked here.

---

## 4. The existential ladder collapse (an inference)

Combining the general pieces of §2: take any ℤ-acyclic vertex-homogeneous non-simplex X.
1. ℤ-acyclic implies connected, so ΣX is simply connected and ℤ-acyclic, hence contractible.
2. A contractible finite complex is simple-homotopy equivalent to a point, since the Whitehead group of the trivial group is 0. So ΣX reduces to a point by expansions and collapses, with new vertices as ghost coordinates.
3. Lemma 2 at each move makes ΣX simple; un-suspension makes X simple.
4. Lemma 3 gives a collapsible vertex-homogeneous non-simplex; §2 gives a counterexample.

So, for vertex-homogeneous complexes, **ℤ-acyclic, contractible, collapsible and non-evasive non-simplices exist together or not at all**. The collapse stops at ℤ-acyclic: torsion survives suspension, so ℚ-acyclic or χ = 1 is not enough for step 1. Oliver's ℤ-acyclic vertex-homogeneous example (cited by Kahn–Saks–Sturtevant) therefore already implied a counterexample, once the two transitivity-preserving lifts existed.

*To check before relying on it:* (i) that step 2 holds for simplicial complexes, possibly after subdivision (harmless here, since only the moves matter); (ii) that Lemma 3 needs nothing beyond "proper, transitive, simple", which the Lean `Realized` / `Simple.seed` code suggests.

**For graph properties the rungs stay separate.** Lemma 3's substitution and the gadget both destroy the diagonal action of S_n on pairs (§7). Whether a collapsible graph-property complex forces a non-evasive graph property is open.

---

## 5. How large the counterexample is

`scripts/henriksson_size.py` (output `outputs/henriksson_size.txt`) replays the certificate against the cloned repo and simulates the Lean transfer lemma, `Simple.transfer`. At the leaf of a witness, a Step in which the known family is the larger one appends a ghost of size 1 and a dual. Each dual already present flips the direction.

- **The certificate.** 475 moves, 176 additions and 299 removals, ending at the empty family. It yields **145** ghost/dual pairs.
- **The rest of the chain.** Un-suspension adds 2 + 1, and the final Dowker transfer adds 1, for **149** in all, plus one ghost of the 11 points.
- **Ground set of K.** u = 30 · 12 · 2¹⁴⁹ ≈ 2^157.5 ≈ 2.6 × 10⁴⁷.
- **Faces.** K is the dual of a doubled family, so k ≥ 2^{u/2+1} − 1.
- **m.** From |H| ≥ (k/2 + 1)!, log₂ log₂ m ≈ u/2, so **log₂ log₂ log₂ m ≈ 156.5**: m ≈ 2^(2^(2^156.5)).

**Most of this is avoidable.** The δ count is essentially the number of alternations between runs of additions and runs of removals in the certificate. By Whitehead's rearrangement lemma, a formal deformation can be reordered with all expansions first. A reordered certificate would give one ghost/dual pair instead of 145, so about 5 in all, u ≈ 11,500 and log₂ log₂ m ≈ 5,800. A smaller group in place of H (§3) would cut further. The paper notes that m is a multiple of 6 and that only m ≥ 15 is known.

---

## 6. Its arithmetic and its μ\*

- **Far from a prime power, in both senses.** n₀! with n₀ = k/2 + 1 divides m. So every prime up to n₀ divides m, and the largest prime-power divisor satisfies q(m) ≈ m^{1/log₂ n₀}, here about m^(10⁻⁴⁷). Most of this is a construction artefact: tagging by all of H forces the factorial. The factor 6 guarantees m is never a prime power, as Rivest–Vuillemin require.
- **μ\* of its group is tiny.** The best Oliver subgroups found combine a Sylow subgroup of H, a cyclic group on the tags and a q-group on the rows. They give least orbits of order (|H|_p/|H|) · m, so μ\* ≈ m^{o(1)}, while the largest accepted set has between m/u and m(d + 1)/u bits (d + 1 the largest face size of K). So orbital annihilation never comes near. The construction lives where its group is "Oliver-poor" relative to its size, the opposite of graphs, where μ\* ≥ c · C(n, 2).
- **Consistency with Proposition 1.** A transitive Oliver subgroup forces evasiveness (`monotone-transitive-note.md` §1), so the full symmetry group of f cannot contain one. The counterexample lives exactly in the gap the transitive-Oliver criterion identifies, with A₅ (non-solvable, Floyd–Richardson) doing the work.

---

## 7. Why it does not reach graphs or k-uniform hypergraphs

- **No additive structure.** For graphs, the coordinates are pairs from an n-set with S_n acting diagonally. An additive split n = a + b then gives edge orbits of quadratic size, which is where μ\*'s number theory enters. Here every component of a bit (s, v, t, i, g) carries its own independent symmetry, so orbits are products of component orbits, and additive decompositions have nothing to act on. *Near miss:* the row v = (j, u) and the tag i both range over I, but two independent copies of Sym(I) act on j and on i, not one diagonal copy.
- **Primitivity.** S_n acting on k-subsets is primitive for n > 2k. Every step of the construction produces an imprimitive group (ghost coordinates, products of copies, rows of bits), and subgroups of an imprimitive group are imprimitive. So, unless f has more symmetry than the construction builds in, f has no Johnson presentation (`johnson-presentations.md`) of any arity, and arity cannot be tuned to fit it.
- **Which operations survive for hypergraphs.** Alexander duality preserves S_n-invariant k-uniform families. Ghosting has no analogue: adding a vertex adds the k-sets that contain it, which are not inert. Products and the three-block gadget have no diagonal analogue.
- **Large k is the interesting regime.** m\*_k(n) = Ω(n²) and O(n² log n) at every k (`general-k-note.md` §5), against C(n, k) ~ n^k. Relative to the ambient, the orbital obstruction weakens as k grows, while primitivity stays rigid. If a counterexample with a single symmetric-group action exists, large-k hypergraphs are the place to look, and it would need a construction that respects primitivity.

**Open question this raises.** For graph properties, which rung's obstruction can be removed by a size-increasing operation compatible with S_n acting on pairs?

---

## 8. Why this project did not find it

- **The searches fixed N and the group.** Every tool here asks how high a candidate climbs the ladder at a given degree. The paper changes the degree enormously while keeping transitivity.
- **The building-up operations we had remove no obstruction.** The inflation to the regular action (`monotone-transitive-note.md` §6 item 0) preserves every rung. Joins preserve evasiveness (Welker), which was the lesson of the 60-vertex Lutz join. The missing move was Alexander duality with dummy coordinates, a suspension that kills π₁. The dual of a join is not a join.
- **There was no lift between rungs.** The ladder had rungs and no way of carrying a complex from one to the next. The paper has two lifts: ℤ-acyclic to stably collapsible, and collapsible plus transitive to non-evasive. Neither improves a quantity; each removes one obstruction, paid for in size.
- **Two leads went unchased.** Barmak–Minian's remark that collapsible vertex-homogeneous non-simplices exist was treated as an unverified citation (`literature-findings.md` §25). And the Adiprasito–Benedetti–Menara announcement (§9) was never found, though Benedetti was already in the notes (`literature-findings.md` §27).

---

## 9. Provenance, and the parallel claim

- **Disclosed AI assistance.** `formalization.yaml` and the paper's "Use of AI tools" section credit GPT-6.3 Astra (OpenAI) with assistance in "the research, programs and draft", and GPT-6 via OpenAI Codex with the Lean 4.35 port, the standalone statements and the submission material. The paper states that the author is responsible for the content.
- **The author works at scale.** The GitHub account ad-he-nx holds dozens of further Lean repositories from December 2026 alone, most on named open problems or known results across unrelated fields: the Moore bound, Gilbert–Pollak, Brocard–Ramanujan, Erdős #462, Shelah's universality spectrum, halving lines, and others. It also has many "roadmap" pull requests to TauCetiProject. The project's internal name, `UP0693`, looks like an identifier from a problem catalogue.
- **The parallel claim.** Adiprasito, Benedetti and Menara announced a counterexample in talks at Miami (April 2026) and at Combinatorial Algebraic Topology & Applications IV in Pisa (23 June 2026; abstract at https://indico.sns.it/event/134/contributions/1080/). Their paper, "On the Topological Evasiveness Conjecture", is listed as in preparation on Benedetti's publications page (https://www.math.miami.edu/~bruno/publications.html), and no slides are posted. Henriksson cites it, describes it only as "a complex of very high dimension", and says his proof is "independent of their announced result". That is a claim about provenance, not that the construction differs.
