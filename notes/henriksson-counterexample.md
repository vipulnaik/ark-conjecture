# Henriksson's counterexample to the monotone weakly symmetric conjecture

*What it is, how it works in this project's language, how large it is, and what it does and does not say about graph properties. Source: A. Henriksson, "A counterexample to the Rivest–Vuillemin conjecture on monotone Boolean functions", preprint (Zenodo v1 12 December 2026, v2 25 December 2026), with a Lean 4.35 proof at https://github.com/ad-he-nx/rivest-vuillemin-lean. Read and analysed in session 20 (`session-log-20.md` §130).*

**Status.**

| claim | standing |
|---|---|
| a nonconstant monotone weakly symmetric f with D(f) ≤ m − 1 exists | **claimed**, with a Lean proof; **not independently reviewed** (the repo says so). The Lean statements in `Challenge.lean` were read here and are faithful. **Built and audited on Vipul's laptop** (§7): the three theorems depend only on `propext`, `Classical.choice` and `Quot.sound`, and the proof library's statements and definitions match `Challenge.lean`'s, by manual comparison (the `lake comparator` step was not run) |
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
| 4. gadget | m = 6 · \|V\| · \|I\| · \|H\| = 6 · u · (k/2 + 1)² · \|Aut P\|, with P the join of k/2 + 1 copies of K. If K is not a join, Aut P = Aut(K) ≀ Sym(I) and **m = 6 · u · (k/2 + 1)² · A^{k/2+1} · (k/2 + 1)!** | exact formula. A smaller *group* cannot replace H, since any group containing the gᵢ maps onto Sym(I) (§3.3); a smaller *label set* might (**pending**) |
| iteration (Kulkarni) | n = m^j with D ≤ (m − 1)^j | exact |

**The transfer rule.** This is `Simple.transfer` in `Cuts.lean`, the mechanism behind step 2's δ. When the known family is the larger one, a Step at the leaf of a witness appends a ghost of size 1 and a dual. Each dual already in the witness flips the direction. `Words.move_ok` uses that direction for additions and the other for removals. Hence δ is the number of direction changes, and a certificate with all expansions first (always possible by Whitehead's rearrangement lemma) has δ = 1.

**What dominates.** In step 4 the factorial does: log m ≈ (k/2) log k + (k/2) log A, so m depends on K mainly through its number of faces. Indexing the bits by all of H is what makes the bits a single orbit and forces the factorial. In step 3, k is close to 2^u whenever the last operation is a dual of a product. So, as a rule, log₂ log₂ m ≈ u/2 = u₀ · Π(cᵢ + 1)/2.

The three subsections below take the transitions of §2 one at a time: ℤ-acyclic to contractible (§3.1), contractible to collapsible (§3.2), collapsible to non-evasive (§3.3). Each covers what the step costs, how much tighter it could be made, in general and for particular seeds, and whether examples exist that reach the target rung directly, bypassing the step. §3.4 puts the scenarios side by side. Every size uses the formula of step 4; the scenario figures are from a short calculation with |X| = 13,024 for the chiral seed (solution 397, counting ∅).

### 3.1 ℤ-acyclic ⟹ contractible (suspension)

**What it costs.** In the "simple" world, suspension is not free. Un-suspension prepends two ghost/dual pairs, and its transfer adds a third when the parity calls for it. Each ghost of size 1 doubles the ground set in step 3, so the suspension multiplies u by 4 to 8. Because the final k is roughly 2^u, that is a factor of 4 to 8 in the exponent of log₂ m, not in m itself.

**Is it needed?** Only to kill π₁. A ℤ-acyclic complex with trivial π₁ is already contractible, and the step is skipped. For a ℤ-acyclic seed with π₁ ≠ 1, some step of this kind is unavoidable, because simple-homotopy moves preserve π₁. Suspension is the cheapest standard one. A cheaper alternative would be an operation inside lower families that kills π₁ while adding fewer coordinates, such as a single join with a point pair. Nothing better than one suspension is evident.

**Bypass: contractible seeds exist directly, and are common.**
- *Lutz's infinite series* of contractible vertex-homogeneous non-simplices; the smallest has 60 vertices (`literature-findings.md` §§26–27).
- *Our 336 chiral graph properties at n = 6.* They are 15-vertex contractible vertex-homogeneous non-simplices (`orbital-evasiveness-notes.md` §7.9), built directly: an isolated-vertex frame, a wedge of five 3-spheres, killed by spanning graphs. They are not suspensions of anything.

In practice this step costs nothing. Henriksson uses it only because his Lean-checkable seed, the nerve of Lutz's triangulation, is ℤ-acyclic with π₁ the binary icosahedral group. Starting from any contractible seed removes the factor of 4 to 8 in the exponent.

**For particular seeds.** Our near-miss seeds, A₅ on 15 points and the chiral n = 5 candidate, are not candidates. They are ℚ-acyclic, and acyclic mod 3, 5 and 7, but have 2-torsion, so they are not ℤ-acyclic (`monotone-transitive-note.md` §6 item 3a). Suspension shifts the homology up a degree but keeps the torsion, so step 1 does not apply. The seeds of ours that are ℤ-acyclic, the 336 chiral n = 6 complexes, are also simply connected, hence already contractible, and skip step 1.

### 3.2 Contractible ⟹ collapsible (certificate and substitution)

This is where the size explodes, and the explosion has a clean cause.

**What it costs.** Two parts:
- *The certificate.* A sequence of elementary expansions and collapses taking the seed to a point. It uses |E| new vertices (one ghost of size |E|) and costs δ ghost/dual pairs, where δ counts the changes of direction between expansions and collapses (the transfer rule above).
- *The substitution.* Lemma 3 turns each ghost of size c into a product of c + 1 copies, and each dual into a complement, so u = u₀ · (|E| + 1) · 2^δ.

**The dichotomy.** If the witness has no dual at all, the seed is already collapsible and K = X, with k = |X|. Once there is a dual, the final family is the complement of a product on u coordinates, so k = 2^u − |R| ≈ 2^u, exponential in u. Then log₂ log₂ m ≈ u/2. So the move from "collapsible seed" to "merely contractible seed" costs one exponential, unavoidably within this construction, because the dual is how the certificate's direction changes are absorbed.

**How tight it can be, in general.**
- **δ = 1 is achievable.** By Whitehead's rearrangement lemma, any formal deformation can be reordered with all expansions first. That gives one direction change, so u = 2u₀(|E| + 1). For Henriksson's seed this would cut 145 pairs to 1, and the total to about 5, i.e. u ≈ 11,500 and log₂ log₂ m ≈ 5,800, against 2^156.5. *Pending:* building the rearranged certificate and recounting with `henriksson_size.py`.
- **|E| = 0 may be achievable.** When the expansions needed to unblock a non-collapsible core can use simplices on existing vertices, as for a dunce-hat-like core where one expansion adds a simplex spanned by current vertices, no ghost of new vertices is needed. Then u = 2u₀, the least this route allows.
- **Equivariant certificates are impossible.** The obvious way to avoid Lemma 3's symmetry repair would be a certificate made of whole G-orbits of moves, so the family stays G-invariant throughout. That cannot work: the last face to survive an equivariant collapse would be a G-fixed vertex, and a transitive action has none. So the certificate must break the symmetry, and the substitution's cost of restoring it is intrinsic to the route, not an artefact.

**For particular seeds (the chiral n = 6 complexes).**
- With |E| = 0, u = 30, k = 2^30 − 13,024² ≈ 9.0 × 10⁸, so log₂ m ≈ 2.0 × 10¹⁰ (log₂ log₂ m ≈ 34.3).
- With |E| = 1, u = 60, so log₂ log₂ m ≈ 65.5.

Their cores (`orbital-evasiveness-notes.md` §7.9) are pure 6- or 7-dimensional complexes of 7-edge graphs in which every codimension-one face lies in at least two facets. That is the dunce-hat pattern, which a single well-chosen expansion typically unblocks. So |E| = 0 or 1 with δ = 1 is plausible. *Pending:* searching for such a certificate for solution 397, i.e. a few expansions followed by a full greedy collapse.

**Bypass: collapsible vertex-homogeneous non-simplices directly.** Barmak–Minian assert they exist, citing Oliver through Lutz; Joswig–Lutz listed the question as open; Henriksson's K is one, but astronomically large. No small one is known.
- *Our search.* 1.68 million random collapses over the 168 chiral pairs collapsed none, and CP-SAT was inconclusive (`orbital-evasiveness-notes.md` §7.9).
- *Likelihood.* Small collapsible examples look rare: contractible vertex-homogeneous complexes seem to get stuck generically. Benedetti–Lutz's random discrete Morse runs also failed on the 60-vertex example. A direct small one would be worth a great deal, since §3.3's whole cost would then be paid on a complex of polynomial size.

### 3.3 Collapsible ⟹ non-evasive (the gadget)

**What it costs.** m = 6 · u · (k/2 + 1)² · |Aut P|, and the factorial inside |Aut P| ≥ (k/2 + 1)! dominates. So log m ≈ (k/2)(log k + log A): a factor of m that is exponential in k, on top of whatever made k large.

**Where the factorial comes from.**
- *The bits must form one orbit.* So the labels g range over a group acting on itself, and the bits are indexed by all of that group.
- *The group must contain the automorphisms gᵢ.* Each gᵢ swaps the positions ∗ and a of P and applies an automorphism of K there.
- *Those generate Sym(I).* The gᵢ include all the transpositions (∗ a), so any group containing them contains Sym(I).

So **within the gadget as written, |H| ≥ (k/2 + 1)! cannot be avoided by choosing a smaller group.** The note's earlier hope that a smaller H might do fails for this reason.

**The core: the size that is really there.** Barmak–Minian (`literature-findings.md` §25) show that removing dominated vertices preserves vertex-homogeneity and non-evasiveness. Every vertex-homogeneous complex is a multiple of its core, so the core is the honest measure of a counterexample's size. In the gadget:
- **Twins.** Two bits with the same source s, row v and target t, whose conditions are the same translate gL∗ = g′L∗, are twins: adding one to an accepted input that contains the other keeps it accepted. So all tags i, and all labels g in one coset of Stab_H(L∗), collapse to a single vertex.
- **No further domination.** Two distinct translates have the same size, so neither contains the other. And an input whose section S_t lies in one translate but not the other separates their bits. Bits with different (s, v) or t are separated by choosing which rows are present. So the core is exactly the twin quotient, with
  **m_core = 6 · |V| · |H : Stab_H(L∗)|.**
- **The factorial survives.** A translate of L∗ = {Y : some section Y_j ⊆ D_j} is fixed by an assignment of faces to positions: position σ(j) gets φ_j(D_j), for σ ∈ Sym(I) and φ_j ∈ Aut K. Let the types τ be the Aut(K)-orbits of the prescribed faces D_∗ = {w} and D_a = a, with n_τ of them in orbit τ. Then the number of translates is the multinomial |I|! / Π n_τ! times Π_τ |τ|^{n_τ}. The n_τ faces of type τ are distinct members of the orbit τ, so |τ|^{n_τ} ≥ n_τ^{n_τ} ≥ n_τ!, hence **|H : Stab_H(L∗)| ≥ |I|!** and **m_core ≥ 6 · |V| · (k/2 + 1)!**.

  *Assumption:* distinct assignments give distinct families, i.e. a union of such cylinders determines its prescribed faces. This is plausible, since no D_j is the full ground set, but not checked.
- **What the core removes.** The tags, giving a factor |I|, and the Aut(K)^{|I|} part of H. **What it keeps:** the factorial. So the triple-exponential size of Henriksson's instance stands: its estimate used only |H| ≥ |I|!. For a collapsible 15-vertex seed (§3.4) the core bound is log₂ m_core ≥ 73,100, against the as-built lower bound of about 128,000.
- **So the factorial belongs to the function, not to its labelling.** It counts the distinct conditions the function imposes. The tightening below would therefore have to change the function, not just relabel it.

**How tight it can be, in general.** The factorial is a property of this gadget's family of conditions, not of the problem. Two tightenings look plausible, neither checked:
- *Labels from cosets, not the whole group.* The bits need only a label set that is a union of orbits of some group Γ acting transitively on V, together with the needed gᵢ. If the conditions St ∈ Lᵢ could be encoded with labels in Γ·{gᵢ} for a group Γ of order about |V| (a regular action on the rows), rather than all of ⟨gᵢ⟩, then m ≈ 6 · u² · (k/2 + 1)³, polynomial in k. *Pending:* whether Lemmas 5–6 survive this. The delicate point is that Lᵢ = gᵢ L∗ has to be expressible by the available labels.
- *Fewer copies.* The (k/2 + 1)² comes from one copy of K per matched pair. A matching with few distinct pivot ranks might let pairs of equal weight share a label, cutting |I|. *Pending:* whether Lemma 5's weight argument allows it.

**For particular seeds.** The polynomial tightening would matter enormously. For a collapsible 15-vertex seed (k = 13,024), the gadget as written gives log₂ m ≈ 1.3 × 10⁵. With labels from a small transitive group, m ≈ 6 · 15² · 6513³ ≈ 3.7 × 10¹⁴, an ordinary-sized number of coordinates. For the |E| = 0 chiral route (k ≈ 9 × 10⁸) the same tightening gives m ≈ 5 × 10²⁹.

**Bypass: non-evasive directly.** That would be a small counterexample found by search. None is known. The literature verifies m ≤ 14 and Henriksson notes m ≥ 15. At m = 15, A₅ on 15 points has been searched at the acyclicity rungs only (`monotone-transitive-note.md` §6 item 3a). Exhaustive search over the invariant monotone functions at any other small degree with a non-Oliver group would test this directly, but the candidate spaces grow quickly (2⁴³⁴ at A₅ on 15).

### 3.4 Henriksson's instance and the alternatives

**Henriksson's instance, as built** (`scripts/henriksson_size.py`, output `outputs/henriksson_size.txt`, which replays the certificate against the cloned repo):

| quantity | value |
|---|---|
| seed | X, the nerve: u₀ = 30 |
| step 2 | 475 moves (176 additions, 299 removals) give δ = 145. Un-suspension adds 2 + 1 and the final Dowker transfer 1, for **149** ghost/dual pairs, plus one ghost of the 11 points |
| step 3 | u = 30 · 12 · 2¹⁴⁹ ≈ 2^157.5 ≈ 2.6 × 10⁴⁷; k ≥ 2^{u/2+1} − 1 |
| step 4 | \|H\| ≥ (k/2 + 1)!, so log₂ log₂ m ≈ u/2, i.e. **log₂ log₂ log₂ m ≈ 156.5** |

The paper notes that m is a multiple of 6 and that only m ≥ 15 is known for the least one.

| route | u | k | log₂ m | log₂ log₂ m |
|---|---|---|---|---|
| Henriksson as built (149 pairs) | 360 · 2¹⁴⁹ | ≈ 2^(u/2) or more | ≈ 2^(1.3 × 10⁴⁷) | ≈ 1.3 × 10⁴⁷ |
| Henriksson, rearranged certificate (about 5 pairs) | ≈ 11,500 | ≈ 2^5,760 | ≈ 2^5,773 | ≈ 5,773 |
| chiral seed, rearranged, \|E\| = 1 | 60 | ≈ 1.1 × 10¹⁸ | ≈ 5.2 × 10¹⁹ | ≈ 65.5 |
| chiral seed, rearranged, \|E\| = 0 | 30 | ≈ 9.0 × 10⁸ | ≈ 2.0 × 10¹⁰ | ≈ 34.3 |
| chiral seed, if collapsible (K = X) | 15 | 13,024 | ≈ 1.3 × 10⁵ | ≈ 17.0 |
| same, core of the as-built function (§3.3) | 15 | 13,024 | ≥ 73,100 | ≥ 16.2 |
| same, with a small set of conditions (§3.3, unchecked, a modified gadget) | 15 | 13,024 | ≈ 48 (m ≈ 3.7 × 10¹⁴) | ≈ 5.6 |

**Reading the table.**
- *The seed matters most.* Each rung the seed starts higher on removes an exponential. A collapsible seed saves one compared with a contractible one, because there is no dual in step 3. A small-label gadget would save another, by removing the factorial in step 4.
- *The certificate's ordering is the cheapest saving.* Rearranging needs no new idea.
- *The smallest open question it points to.* Is there a small collapsible vertex-homogeneous non-simplex, and does the gadget work with labels from a small group? Together these would give a counterexample with m in the hundreds of trillions or less.

---

## 4. Its arithmetic and its μ\*

- **Far from a prime power, in both senses.** n₀! with n₀ = k/2 + 1 divides m. So every prime up to n₀ divides m, and the largest prime-power divisor satisfies q(m) ≈ m^{1/log₂ n₀}, here about m^(10⁻⁴⁷). Most of this is a construction artefact: tagging by all of H forces the factorial. The factor 6 guarantees m is never a prime power, as Rivest–Vuillemin require.
- **μ\* of its group is tiny.** The best Oliver subgroups found combine a Sylow subgroup of H, a cyclic group on the tags and a q-group on the rows. They give least orbits of order (|H|_p/|H|) · m, so μ\* ≈ m^{o(1)}, while the largest accepted set has between m/u and m(d + 1)/u bits (d + 1 the largest face size of K). So orbital annihilation never comes near. The construction lives where its group is "Oliver-poor" relative to its size, the opposite of graphs, where μ\* ≥ c · C(n, 2).
- **Consistency with Proposition 1.** A transitive Oliver subgroup forces evasiveness (`monotone-transitive-note.md` §1), so the full symmetry group of f cannot contain one. The counterexample lives exactly in the gap the transitive-Oliver criterion identifies, with A₅ (non-solvable, Floyd–Richardson) doing the work.

---

## 5. Why it does not reach graphs or k-uniform hypergraphs

**Graph properties have no seed on the relevant rungs, and the moves leave their world.** Three facts, side by side with the settings where counterexamples exist:

| | weakly symmetric (any transitive group) | chiral graph properties (A_n on pairs) | graph properties (S_n on pairs) |
|---|---|---|---|
| ℤ-acyclic or contractible non-trivial example | yes: Oliver; Lutz's series (60 vertices up); the nerve X (30) | **yes**: 336 contractible at n = 6, all evasive (`orbital-evasiveness-notes.md` §7.9) | **none known.** The highest rung reached is ℚ-acyclic: P1 and P2 at n = 6, with torsion (least e_max at ℤ-acyclic is 15 = C(6,2), i.e. only the trivial property). The open question is in `orbital-evasiveness-notes.md` §7.2 |
| non-evasive with mismatched endpoints | yes: degrees 6, 10, 12, 15 and their multiples (`rv-mismatched-endpoints.md`) | yes: n = 4 (A₄) and n = 5 (254 of them) | **none known**: none for n ≤ 5 or n = 7; n = 6 and 11 open (`small-numbers.md` §2) |
| monotone non-evasive | claimed (this note) | not known | not known (ARK) |

**Which of the construction's moves stay inside graph properties.** Only the Alexander dual: {G : Ḡ ∉ P} is again S_n-invariant on the same pairs. None of the others does:
- suspension and ghost coordinates add coordinates outside the pairs of [n];
- the substitution of Lemma 3 and the gadget of §3.3 build products of copies with independent symmetries;
- the composition used for mismatched endpoints (`rv-mismatched-endpoints.md` §2.4) builds blocks of coordinates.

The same holds for chiral graph properties. So applying the chain to our chiral seeds would give a weakly symmetric counterexample, not a chiral one.

So for graphs the gap is double. There is no seed above ℚ-acyclic, and even with one, no known size-increasing move preserves the setting.

- **No additive structure.** For graphs, the coordinates are pairs from an n-set with S_n acting diagonally. An additive split n = a + b then gives edge orbits of quadratic size, which is where μ\*'s number theory enters. Here every component of a bit (s, v, t, i, g) carries its own independent symmetry, so orbits are products of component orbits, and additive decompositions have nothing to act on. *Near miss:* the row v = (j, u) and the tag i both range over I, but two independent copies of Sym(I) act on j and on i, not one diagonal copy.
- **Primitivity.** S_n acting on k-subsets is primitive for n > 2k. Every step of the construction produces an imprimitive group (ghost coordinates, products of copies, rows of bits), and subgroups of an imprimitive group are imprimitive. So, unless f has more symmetry than the construction builds in, f has no Johnson presentation (`johnson-presentations.md`) of any arity, and arity cannot be tuned to fit it.
- **Which operations survive for hypergraphs.** Alexander duality preserves S_n-invariant k-uniform families. Ghosting has no analogue: adding a vertex adds the k-sets that contain it, which are not inert. Products and the three-block gadget have no diagonal analogue.
- **Large k is the interesting regime.** m\*_k(n) = Ω(n²) and O(n² log n) at every k (`general-k-note.md` §5), against C(n, k) ~ n^k. Relative to the ambient, the orbital obstruction weakens as k grows, while primitivity stays rigid. If a counterexample with a single symmetric-group action exists, large-k hypergraphs are the place to look, and it would need a construction that respects primitivity.

**Open question this raises.** For graph properties, which rung's obstruction can be removed by a size-increasing operation compatible with S_n acting on pairs?

### 5.1 Forced configurations, and where the counterexample hides them

**The biclique result, recalled.** `orbital-evasiveness-notes.md` §9.7 defines s(n) as the largest smallest-minimal-block over Oliver groups whose minimal blocks are all 2-homogeneous. Every non-evasive monotone graph property contains K_{a,b} whenever a + b ≤ s(n), and s(n) = Θ(n) under the BCG hypotheses. It comes from Oliver resistance alone. For each Oliver group Γ, P contains at least one nonempty Γ-orbital, and this already follows from ℤ-acyclicity by Oliver's theorem. So what is forced is any shape contained in **every** orbital of a single Γ, not every orbital's shape. A shape present in only some orbitals is not forced, since P may hold just one of the others. The bicliques are such a common shape. Under the arithmetic supply hypotheses (BCG), there is a single Oliver group, one maximising β, every orbital of which contains K_{a,b} for every a + b ≤ s(n). This is uniform in (a, b): `orbital-evasiveness-notes.md` §9.7 (c) shows each such group's biclique region is the whole triangle a + b ≤ β(Γ), and s(n) is the largest β. So the result is a **lower-rung** necessity: any ℤ-acyclic graph property would have to contain those bicliques.

**The general version.** For any transitive G and every Oliver Γ ≤ G, a ℤ-acyclic (a fortiori non-evasive) G-invariant family contains at least one whole Γ-orbit. Hence it contains every configuration common to all Γ-orbits. What makes graphs special is that orbits of S_n-subgroups on pairs have recognisable shapes (cliques on blocks, complete bipartite graphs between blocks), so a small shape common to every orbit of one group can be identified, and the number theory supplies groups for which it is large. Elsewhere the natural shape depends on how the coordinates are built:
- complete k-partite pieces for Johnson presentations (`johnson-presentations.md`);
- **boxes** A_s × A_v × A_t × A_i × A_g for product-structured actions like this one.

**How the counterexample meets it.** Its best Oliver subgroups (§4) combine a cyclic group on the tags, a Sylow subgroup acting on labels and a q-group on rows. Every orbit of such a subgroup is a box, and what all of them have in common is a box whose long sides run along the tags and a coset of labels: exactly the directions of the **twin classes** of the core calculation (§3.3). So the forced common configuration lies along redundant coordinates and costs nothing. In the core the twins are gone, and the Oliver orbits shrink to sizes of order m^{o(1)}. Either way the obstruction is absorbed: by redundancy before the core, by Oliver-poverty after it.

**Primitivity forbids the redundancy.** In a vertex-homogeneous complex the twin classes (vertices with the same closed star) form a block system for the automorphism group. So under a **primitive** group a complex either has no twins or is a simplex. S_n acting on pairs is primitive for n ≥ 5, so graph-property complexes have no twins: every forced orbital is a genuine part of the complex, and for the best groups it contains a linear biclique. The construction's slack is unavailable to graphs, not just its moves.

### 5.2 Primitive actions: a barrier to recipes, not necessarily to counterexamples

**Why transitivity was a weaker barrier than it looked.** Every step of the recipe is an operation under which transitivity is preserved:
- products of copies with independent symmetries (Lemma 3, the joins of copies of K);
- wreath-type stacking (Sym(I) on the copies, the tags);
- inert padding (tags and labels making the bits one orbit);
- iteration (f composed with copies of itself, giving G ≀ G).

So a counterexample can be built hierarchically, with whatever internal structure helps the decision tree, wrapped in enough symmetry to make the top level transitive. Transitivity constrains only the outermost layer. The old intuition that it was a barrier reflected the lack of construction technology, not a real constraint.

**Why primitivity is different in kind.** Each of those operations creates a block system: the fibres of a product, the copies in a wreath product, the twin classes of padding, the copies in an iteration. A primitive group has none. So **any recipe that assembles a large example from smaller pieces this way produces an imprimitive action**, and a primitive counterexample would have to be atomic.

**The loophole.** Product action, H ≀ S_k on Δ^k with H primitive and not regular on Δ, is a primitive composition, but only of k interchangeable copies with all of S_k permuting them. The gadget uses components with distinct roles (source versus target block, the special position ∗) and independent symmetry per component, and product action allows neither. A principled primitive recipe would have to compose identical pieces symmetrically and still break the symmetry inside the decision tree. No such construction is known.

**What primitivity still allows (O'Nan–Scott).**
- *Affine:* prime-power degree, settled by Rivest–Vuillemin.
- *Almost simple:* including, but far beyond, the Johnson actions (hypergraphs). For example PSL(2, q) on the projective line, and actions on cosets of maximal subgroups.
- *Diagonal, product action and twisted wreath.*

So "primitive" is far from "acting on hypergraphs". The non-large primitive groups are also small, of order at most n^{O(log n)}, so their Oliver constraints are weak. Being atomic forbids a recipe, but does not make coincidences unlikely.

**The evidence.** Primitivity checked by computing block systems on the committed group files and the pair actions:

| group | primitive? | relevance |
|---|---|---|
| A₆ on the 15 pairs of a 6-set | **yes** (Johnson J(6,2)) | home of our 336 contractible chiral seeds, all evasive |
| A₅ on the 10 pairs of a 5-set | **yes** (J(5,2)) | 254 non-evasive *mismatched* examples (not monotone); monotone exhaustively evasive (`monotone-transitive-note.md` §6 item 3) |
| PSL(2,13) = T(14,30) | **yes** | a minimal survivor at degree 14 (no transitive Oliver subgroup); monotone evasive per the literature (m ≤ 14) |
| 3⁴:5 = T(15,26), A₅ = T(15,5), PSL(3,2) = T(14,10), 2⁶:7, 2³:7 | no | the degree-15 mismatched counterexample lives in an imprimitive group |

So primitive groups admit contractible seeds and non-monotone mismatched counterexamples, and the mismatched ones come from the congruence coincidences of `rv-mismatched-endpoints.md` ("one congruence mechanism explains every known example"), not from a construction. Many primitive groups are settled outright because they contain a transitive Oliver subgroup, for instance PGL(2, q) on q + 1 points, which contains a regular cyclic group.

**Vipul's prior, recorded.** For primitive actions there is probably no recipe of Henriksson's kind. Any counterexamples would come down to arithmetic coincidences, and would be sporadic in degree and group, best found by fixed-group searches over the minimal survivors. The assessment here: for Johnson (hypergraph-like) actions, probably true, as for graphs; for primitive actions in general, genuinely uncertain, somewhat more likely true than not. Two tests would move it:
1. whether a product-action primitive group can carry a gadget like this one;
2. whether small almost-simple actions not of Johnson type admit ℤ-acyclic or contractible seeds with no transitive Oliver subgroup.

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
- **Our verification run.** Run on Vipul's M5 Air (macOS), since a safety check blocked the build in the cloud session. Each command was run separately:
  ```
  git clone git@github.com:ad-he-nx/rivest-vuillemin-lean.git
  cd rivest-vuillemin-lean
  lake exe cache get
  lake build Challenge Solution
  python3 scripts/audit.py
  ```
  - **`lake exe cache get`** installed the pinned toolchain (Lean 4.35.0), fetched the pinned Mathlib and its dependencies, and downloaded 9,031 cache files. The checkout then took 7.2 GB, almost all of it in `.lake/`; the repository itself is about 0.4 MB.
  - **`lake build Challenge Solution`** completed (2,092 jobs, no errors). The warnings were the three expected `sorry` placeholders in `Challenge.lean`, deprecated Mathlib names and imports, a `let`/`letI` style lint and one unused `simp` argument; none affects correctness. `Solution.lean` reported that `UP.theorem_one`, `UP.UP0693_counterexample` and `UP.not_UP0693` each depend only on `propext`, `Classical.choice` and `Quot.sound`. No `sorryAx` and no `Lean.ofReduceBool` (`native_decide`) appear.
  - **`scripts/audit.py`** checked 18 Lean files and 3 comparison targets. It reruns `lean --trust=0` on `Solution.lean` and confirms the same axiom report: "All selected proofs use only permitted axioms."
- **What the run does and does not establish.** `Solution.lean` imports the proof library `UP0693`, not `Challenge`, and `scripts/check.py` enforces that. So the axiom audit certifies the library's own copies of the three theorems. Matching them to `Challenge.lean` is the job of `lake comparator`, the last step of `scripts/verify-comparator.sh`. It needs `bwrap` (Linux only) and was not run. In its place, the definitions (`Tree`, `Tree.eval`, `Tree.depth`, `Boolean`, `Nonconstant`, `WeaklySymmetric`, `Tree.run`, `Computes`, `depths`, `D`, `Required`) and the three statements in `UP0693/Tree.lean` and `UP0693/Boolean.lean` were compared with `Challenge.lean` here and are textually identical apart from docstrings.
  - The library adds only `Fintype` and `Decidable` instances on internal types, so `Monotone` keeps Mathlib's pointwise order on `Bool`.
  - Beyond `check.py`'s ban on `sorry`, `admit`, `sorryAx` and `native_decide`, a search of the proof files found no `axiom`, `implemented_by`, `extern`, `unsafe`, `opaque`, `csimp`, `macro`, `elab`, `#eval` or `run_cmd`.
  - `check.py`'s source hashes sit in the same repository, so they detect later changes but are not independent evidence.
  - What remains trusted: Lean's kernel and Mathlib. The 15 proof files were not read; the kernel check covers them.
