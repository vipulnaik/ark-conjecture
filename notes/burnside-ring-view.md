# The χ rungs in the Burnside ring

A reformulation of the rungs above the N level (`threshold-beyond-mu.md` §§1.2–1.4) for the min–max quantity M\*_OCR and the per-group μ\*_χ. It is meant as a frame for theory, and it is checked at n = 6.

## 1. The equivariant Euler characteristic

Let P be a graph property on [n], with complex Δ_P. Its vertices are the edges of K_n, and its faces are the edge sets of graphs in P. S_n acts on Δ_P.

- **The element.** The equivariant Euler characteristic is χ_{S_n}(Δ_P) = Σ_k (−1)^k [Ch_k(P)] ∈ B(S_n), where Ch_k(P) is the S_n-set of chains G₀ ⊊ … ⊊ G_k of nonempty graphs in P.
- **Its marks.** For H ≤ S_n, the mark of χ_{S_n}(Δ_P) at H is the number of H-fixed points counted in this alternating sum, i.e. χ of the fixed complex: φ_H(χ_{S_n}(Δ_P)) = χ(Δ_P^H). The fixed points of the barycentric subdivision are the chains of H-invariant graphs.
- **In terms of graph classes.** χ(Δ_P^H) = Σ over nonempty isomorphism classes C ⊆ P of s_H(C), where s_H(C) = Σ over H-invariant graphs G ∈ C of (−1)^{o_H(G) − 1}, and o_H(G) is the number of H-orbits of edges in G. The sign comes from the orbit count, not the edge count: the fixed complex has the H-orbits of edges as its vertices. So χ(Δ_P^H) is *not* the mark of Σ_C (−1)^{e(C)−1}[C].

## 2. The rungs as conditions on marks

- **Oliver-χ-resistance:** φ_H(χ_{S_n}(Δ_P)) = 1 for every trivial-top Oliver H, i.e. every p-by-cyclic subgroup, the trivial group included. By fact 5 this is the whole condition.
- **M\*_OCR(n)** is the least e_max of a nontrivial down-closed family P whose equivariant Euler characteristic has mark 1 at every p-by-cyclic subgroup.
- **μ\*_χ(n)** is the same with one subgroup at a time, maximised over the subgroup.
- **The lower rungs read the same marks with less information:**
  - level 0 (μ\*) only uses that the mark is 0 when every H-orbit of edges exceeds e_max, since then Δ_P^H is empty;
  - level 1 uses the invariance of the fixed complex: under the normaliser N(H) for μ\*_N, under the larger N\*(H) of orbital-preserving permutations for μ\*_{N\*};
  - level 2 (μ\*_χ) uses the full fixed complex of one H.
- **Dress's congruences** describe which mark vectors come from B(G). For H ⊴ K with K/H cyclic of order p, they give φ_H ≡ φ_K (mod p), the Smith–Oliver relations. So "orbit-local" methods (§9.2 of `threshold-beyond-mu.md`) are, in this language, methods that read one mark at a time, with congruences along chains of subgroups.

### 2.1 The rungs below Oliver-χ, in the same language

`orbital-evasiveness-notes.md` §7.2 also defines rungs *below* Oliver-χ-resistance: nontrivial-top Oliver-χ, global χ, group-order global χ and small global χ. This note began above the N level, but these rungs are coarser readings of the same mark vector, and two facts place them exactly. Write G for the acting group (S_n for graphs, a transitive group in the weakly symmetric case) and φ_K for the mark at K.

- **The global residue is set by the cyclic marks.** Burnside's lemma applied to Lefschetz numbers gives Σ_{g∈G} φ_{⟨g⟩} ≡ 0 (mod \|G\|), which is a Dress congruence. So the cyclic marks fix φ_1 modulo \|G\| (§7.2 fact 9). If every nontrivial mark of the reduced element χ_G(Δ_P) − 1 were 0, that element would be m·[G/1] for an integer m, since an element of B(G) is determined by its marks. So **beyond the residue, the global condition carries one integer: how many free orbits the reduced Euler characteristic contains.** No mark at a nontrivial subgroup can see free orbits.
- **Nontrivial-top sees each core mark only modulo its tops.** For a p-by-cyclic K, a q-top over K (a q-subgroup of N(K) extending it) gives φ_G ≡ φ_K (mod q). So the nontrivial-top rung sees φ_K only modulo the product m(K) of the primes q for which such tops exist, and it is blind to φ_K when m(K) = 1. **The gap to Oliver-χ is the vector of residues φ_K modulo m(K)**, over the p-by-cyclic classes K ≠ 1.
- **Both gaps, in one example.** Linear ARK's round-3 family at (4, 2, 2) (`linear-ark.md`) has marks 1 at every p-by-cyclic class except two:
  - φ_1 = 1 − \|GL(4,2)\|, one free orbit's worth (m = −1 if the other nontrivial marks vanish);
  - φ at 2³ equal to 17, where N(2³) is a 2-group, so m(2³) = 2 and 17 ≡ 1.

  So it sits exactly in both gaps: nontrivial-top resistant, group-order global resistant, and neither Oliver-χ nor global-χ resistant.
- **Is this side saturated?** Structurally, these two facts are the whole story: each lower rung is a projection of the mark vector, and the projections are now explicit.
- **Numerically, at n = 6** (`outputs/lower_rungs_n6.txt`). M\*_ntop and M\*_cyc are the least e_max of a nontrivial down-closed family meeting every nontrivial-top congruence, or χ = 1 on every nontrivial cyclic class. Computed exactly with `ocr_small.py` and `forcing_exact.py`, now with `MODE=ntop|cyc`:

  | setting | M\*_OCR | M\*_ntop | M\*_cyc |
  |---|---|---|---|
  | graphs (S₆ on 15 pairs) | 9 | 9 | 6 |
  | chiral (A₆ on 15 pairs) | 6 | 6 | 6 |
  | digraphs (S₆ on 30 arcs) | 12 | 12 | 6 |

  - **The nontrivial-top congruences carry all the strength here.** The exact p-by-cyclic marks and the global χ add nothing to the min–max in any of the three settings.
  - **The cyclic rung, and with it group-order global χ (§7.2 fact 9), is much weaker:** 6 against 9 for graphs, and 6 against 12 for digraphs.
  - So the numbers bear out the round-3 picture: nontrivial-top is where the force is, and the gap to Oliver-χ, though real (round 3 sits in it), did not move the min–max at n = 6.
  - *Top primes.* For `MODE=ntop` they are computed from generators: q is a top prime of K iff O^q(K), generated by K's q′-elements, is a proper p-by-cyclic subgroup. The top-prime field of the GAP exports (`tom6*.txt`, field 5) is incomplete at orders 18 and 24, as §7.2's remark on the export's readings leads one to expect. It omits 2 for C₂ × A₄, for instance. For digraphs, the computed primes are matched to the export's rows by canonical arc-orbit partition (`scripts/tom6_arcs_match_rows.py`).

## 3. Where the min–max can see more

The min–max asks for a *single* element χ_{S_n}(Δ_P), realisable by a down-closed family of small e_max, with prescribed marks on a large set of subgroups at once. Two kinds of coupling are invisible to orbit-local methods:

- **Realisability coupling.** The marks at different subgroups are sums over the *same* classes C ⊆ P. Excluding a class (because e(C) > e_max) removes it from every mark at once. A small e_max forces many marks to be computed from few classes, and the resulting linear system can be infeasible even when each equation alone is not. This is what separates M\*_OCR(6) = 9 from μ\*_χ(6) = 6.
- **Integrality.** χ_{S_n}(Δ_P) lies in B(S_n), not just in the ghost ring ∏ℤ, so its marks satisfy all of Dress's congruences, including those for non-Oliver subgroups whose marks are unconstrained by resistance.

**Questions this frames.**
1. Describe the set of mark vectors (φ_H) of χ_{S_n}(Δ_P) as P ranges over properties with e_max ≤ B. Where in this set is the all-ones vector on p-by-cyclic subgroups first reached? That is M\*_OCR(n).
2. The barrier at δ_cyc·C(n, 2) should be a statement that, below that budget, each single equation φ_H = 1 is satisfiable by some P (orbit-locality). The min–max can only exceed it through the coupling of §3.
3. Which small sets of subgroups already force the n = 6 jump from 6 to 9? A minimal infeasible subsystem would show the mechanism, and suggest which families of subgroups to couple at larger n.

## 4. Computation at n = 6

`burnside_marks.g` computes s_H(C) for every subgroup class of S₆ (56 classes, 39 trivial-top) and every graph class (156). `burnside_ocr.py` solves the integer program: 0/1 class variables, down-closure under one-edge deletion, K₆ excluded, and Σ_C s_H(C)·x_C = 1 for the chosen subgroups. Output: `outputs/burnside_ocr_6.txt`.

- **M\*_OCR(6) = 9**, with all 39 trivial-top classes imposed together.
- **The largest single-class value is 6 = μ\*_χ(6)**, attained by ten classes, including the trivial group, and transitive groups of orders 6, 18 and 36.

Both agree with `threshold-beyond-mu.md` §1.3.

**What forces the jump from 6 to 9 (question 3 at n = 6).** Dropping subgroups while the system at B = 8 stays infeasible leaves three transitive groups.
- **C₂ × A₄** (edge-orbits 3K₂ and K₂,₂,₂, of 3 and 12 edges): below 12 its fixed complex can use only 3K₂, so χ = 1 forces 3K₂ ∈ P.
- **(C₃ × C₃):C₄** (2K₃ and K₃,₃, of 6 and 9 edges): below 9 it forces 2K₃ ∈ P.
- **C₆** (C₆, 2K₃ and 3K₂, of 6, 6 and 3 edges): with 2K₃ and 3K₂ both in P, and no union of two of its orbits below 9 edges, its fixed complex is two or three points, so χ ≠ 1.

So the min–max gap at n = 6 is a **forcing chain**. Groups with one or two small orbitals force specific classes into P, and those classes then overload the fixed complex of a group with more orbitals. The mechanism to look for at larger n is many few-orbital Oliver groups whose forced classes are jointly incompatible with a third group's condition. At n = 10 there are about 1.2·10⁷ graph classes, so this direct program does not reach M\*_OCR(10). There the frame must be used structurally, for example through question 3, or with classes restricted to a template.

## 5. Forcing at n = 10: M\*_OCR(10) ≥ 22

`forcing10.py` builds the coupled system for many groups at once. For a budget B it takes every Oliver class of S₁₀ (`outputs/tom10.txt`) with at most CAP invariant graphs of at most B edges.
- One variable per isomorphism class of those graphs (nauty certificates).
- Embedding closure among them.
- Each group's condition on its fixed complex: χ = 1 for an exact reading, ≡ 1 mod each top prime otherwise.

These are necessary conditions on any property with e_max ≤ B, so infeasibility at B proves M\*_OCR(10) > B. The same code at n = 6 gives infeasible at B = 8 and feasible at B = 9, matching M\*_OCR(6) = 9.

Results (`outputs/forcing10.txt`):
- **B = 20 and 21: infeasible.** At 21 this holds with 961 groups (CAP 500) and with 1,154 groups and 5,080 classes (CAP 5000).
- **B = 22, 25, 28, 30: feasible** (856 groups at CAP 500, 1,154 at CAP 5000 for B = 22).

So **M\*_OCR(10) ≥ 22 > 20 = μ\*_χ(10)**: the min–max separates from the max–min at n = 10 as well as at n = 6. This method gives nothing higher with these groups.

**The forcing chain at n = 10** (`forcing10.py 21 500 --core`): a minimal infeasible set of seven groups, all with exact readings. Their edge-orbit sizes are:
- three groups of order 12: (2, 2, 2, 3, 6, 6, 12, 12), (2, 3, 4, 6, 6, 12, 12) and (2, 3, 3, 3, 4, 6, 12, 12);
- order 20: (5, 10, 10, 20);
- order 25, ℤ/5² on two blocks of 5: (5, 5, 5, 5, 25);
- order 36: (2, 4, 6, 9, 12, 12);
- order 192: (1, 12, 16, 16).

Each is satisfiable alone at 20, and together they force e_max ≥ 22.

**Independent check** (`forcing10_core_check.py`; `outputs/forcing10_core_check.txt`). The core is rebuilt using networkx monomorphism instead of `emb.c`, and decided with SciPy's HiGHS MILP instead of CP-SAT. Matching groups by order and orbit sizes picks up 14 classes; extra conditions only strengthen an infeasibility verdict, and only the ten exact-reading conditions are imposed. The result is infeasible at B = 21.

## 6. Forcing at n = 12 and n = 14

The same program runs on group lists for S₁₂ and S₁₄ built by `oliver_tom_1214.g`. At n = 12 that is all 8,572 Oliver classes. At n = 14 it is the 29 soluble transitive groups and 1,607 direct products of soluble transitive groups on disjoint supports, with fixed points, so it is a partial list. Both lists are too large to commit; the script regenerates them. Embedding tests are capped (`FORCING_EMBLIMIT` = 200,000 steps), and an undecided test drops the relation, which is sound.

Results (`outputs/forcing12.txt`, `outputs/forcing14.txt`):
- **n = 12: infeasible at B = 18, 20, 22, 24 and 28** (CAP 500), and at **29 through 35** (CAP 500, `FORCING_EMBLIMIT` = 200,000). So **M\*_OCR(12) ≥ 36 = 12²/4**, against μ\*(12) = 18. At B = 36 the same system is feasible, so this method stops exactly at 36 (§7.9). **Independently checked** (`check_core.py`, `outputs/check_core12.txt`). The minimal core at B = 35 has six group signatures. The 9 S₁₂ classes with those signatures and exact readings are infeasible at 35 under code sharing nothing with the forcing program: networkx isomorphism classes, exact containment by SAT, a HiGHS MILP, and readings re-derived in GAP as "H/O_p(H) cyclic for some p".
- **n = 14: infeasible at B = 42, 46 and 48** (CAP 100) and at 47 (CAP 300); **feasible at 49 and 50** (CAP 100) and at 49 (CAP 300 and CAP 1000, the latter with 1,148 groups). A CAP-3000 run at 49 did not finish in 50 minutes. So **M\*_OCR(14) ≥ 49**, against μ\*(14) = 42.

μ\*_χ(12) = 18 (`threshold-beyond-mu.md` §1.4), so at n = 12 the min–max exceeds the max–min by at least 18. μ\*_χ(14) is not known, so at n = 14 the bound separates M\*_OCR from μ\* only. The n = 12 core at B = 28 has five groups (§7.8, "Anatomy of the cores"). - **n = 15** (`oliver_tom_1214.g`'s `RunTrans(15)` and `RunPairs(15)`: 40 soluble transitive Oliver groups and 2,186 two-part direct products; S₁₅ has no table of marks in tomlib): **infeasible at 44, feasible at 45** (CAP 100), and feasible at 45 with CAP 300 (1,265 groups) and at 50 and 56 with CAP 100. This reproduces the 3p bound M\*_OCR(15) ≥ 45 (§7.7) and goes no further.

- **n = 20** (`outputs/forcing20.txt`). S₂₀ has no table of marks, so the list is `RunTrans(20)` (611 soluble transitive Oliver groups) plus `RunBisect(20)` (141 direct products on the two 10-point halves). It is **infeasible at 40 through 49 and feasible from 50** (CAP 100), and still feasible at 50, 55 and 60 with CAP 1000–3000, which keeps almost the whole list. So **M\*_OCR(20) ≥ 50**, against μ\*(20) = 40 and n²/4 = 100.
- **Calibration of restricted lists at n = 12** (`outputs/forcing12_restricted.txt`). Transitive groups plus bisection products are feasible already at 28. Transitive groups plus all two-part products give infeasible at 29 and feasible from 30. The full S₁₂ list gives 36. So restricted lists undershoot badly, and the n = 20 value is a lower bound from a thin list, not a test of the n²/4 picture. A RunPairs(20) list, all two-part products, was started; it had passed 18,000 groups without finishing, and a forcing run on that partial list did not finish in 10 minutes.

No core has been extracted at n = 14. The n = 12 bound has been independently checked; the n = 14 bound needs no check, since it follows from the 2p theorem (§7.5).

## 7. Hierarchies between the rungs and M\*_OCR

### 7.1 The k-ladder above μ\*_χ

**M_k(n)** is the maximum, over sets of at most k Oliver classes, of the least e_max of a graph property meeting the χ condition at every class in the set.
- M_1 = μ\*_χ, since one group's condition sees only the classes of its invariant graphs, and an embedding-closed family of those extends to a property by down-closure.
- M_k is nondecreasing and reaches M\*_OCR at k = the number of classes.
- The **Helly number h(n)** is the least k with M_k(n) = M\*_OCR(n).

At n = 6 (`khier6.py`; `outputs/khier6.txt`), over the 39 p-by-cyclic classes:
- **M_1 = M_2 = 6 and M_3 = 9, so h(6) = 3.** At no budget from 5 to 8 is any pair infeasible.
- **Minimal infeasible triples:** 190 at B = 6, 170 at 7 and 169 at 8.
- **Pivots at B = 7 and 8:** every minimal triple contains exactly one of two classes, an order-2 class (GAP index 3) and the transitive C₆ (index 17).
- **At B = 6 only:** a few triples contain neither pivot; each contains the order-4 class of index 13.

**At n = 10, B = 21** (`min_core.py`; `outputs/min_core10.txt`): **every core found has 7 groups, and none smaller exists among the groups they use.**
- **Search.** 26 minimal infeasible cores of the CAP-500 system (961 groups), each from an assumption core and deletion in a random order. All have exactly 7 groups.
- **Exhaustion.** Their union is a pool of 27 groups. Every subset of the pool of size 2 to 6 was tested (397,566 subsets) and none is infeasible.
- **So, relative to that pool, the Helly-type number at n = 10, B = 21 is 7**, against 3 at n = 6. It is a minimum within the pool, not over all 961 groups. A 3-group core outside the pool is not excluded, but 26 random descents never found one.
- **The cores share a skeleton.** Three groups are in all 26:
  - order 12, orbit sizes 2, 2, 2, 3, 6, 6, 12, 12;
  - order 12, orbit sizes 2, 3, 3, 3, 4, 6, 12, 12;
  - order 20, orbit sizes 5, 10, 10, 20.

  The other four places are filled by interchangeable groups. One place goes to a group with a 25-edge orbital (orders 25 to 800, orbits such as 20 + 25 or 5 + 5 + 10 + 25), the others to groups of orders 24, 36, 192 and so on.
- **Reading.** The minimum grew from 3 at n = 6 to 7 at n = 10. That is one data point for a growing h(n), but it is a structured core, a fixed skeleton with interchangeable roles, not a long chain.

### 7.1a A local–global reading, and which constraint carries the jump (added 2026-12-22)

*The question.* On the number-theory side, Bateman–Horn turns local data (one density per prime) into a global prediction. Does the χ side have a local–global principle?
- **At the bottom it seems to.** G\* equals the largest Smith bound over p-subgroups at all seven n where it is known (`threshold-beyond-mu.md` §6, *Smith-tightness*). The Smith bounds are local conditions, one p-subgroup at a time, and they predict what one property needs against the trivial group.
- **For the simultaneous problem, "one group at a time" fails.** The k-ladder above measures it: M₁ = μ\*_χ is the one-group prediction, and the Helly number is 3 at n = 6 and 7 at n = 10 (within the pool). M₁ < M\*_OCR at n = 6, 10 and 12 (6 against 9; 20 against ≥ 22; 18 against ≥ 36).

*A different notion of local.* The OCR system at budget B is linear in the class variables: Σ_C s_H(C)·x_C = 1 at each p-by-cyclic H, with x_C ∈ {0, 1} and closure under subgraphs. Drop 0/1 and closure, and what is left is lattice membership, which **is** local–global: an integer vector lies in a lattice iff it does mod every prime power. So the natural locality is *one prime at a time, across all groups jointly*, not one group at a time. The relaxations below test whether that locality, or the rational relaxation beneath it, already decides the jump (`ocr_relaxations.py`; `outputs/ocr_relaxations.txt`).

**n = 6: the jump from 6 to 9 is a rank obstruction over ℚ.** The data are rebuilt independently, without GAP: 1,455 subgroups in 56 classes, 39 p-by-cyclic, and M\*_OCR(6) = 9 and the per-group maximum 6 reproduced.
- **Three relaxations, all giving 9:** 0/1 without closure; integer x (lattice); and rational x. For B ≤ 8, rank [A | 1] = rank A + 1, so **no rational combination of graph classes with at most 8 edges has χ = 1 at every p-by-cyclic group**. Positivity, integrality and closure play no part.
- **The certificate is a linear identity.** Weights λ_H with Σ_H λ_H·s_H(C) = 0 on every small class and Σ λ_H = 1. One of the four at B = 8, all four groups transitive on 6 points:

  −½·χ(Δ_P^{C₆}) + ⅔·χ(Δ_P^{G₁₈}) − ⅙·χ(Δ_P^{S₃ reg}) + χ(Δ_P^{C₂×A₄}) = 0

  for every property P with e_max ≤ 8, so the four χ's cannot all be 1. Here C₆ has edge orbits 3K₂, C₆ and 2K₃; G₁₈ has 2K₃ and K₃,₃; the regular S₃ has three orbits of 3 edges and one of 6; C₂ × A₄ has 3K₂ and K₂,₂,₂. Two of them, C₆ and C₂ × A₄, are from the forcing chain of §4.
- **Rational certificates need more groups than 0/1 cores.** No subsystem of at most 3 groups is rationally infeasible at any B ≤ 8, while the 0/1 system has 190 minimal infeasible triples at B = 6. Minimal rational certificates found by random descent have 4 to 10 groups.

**n = 10: the obstruction is not linear** (on `forcing10.py`'s CAP-500 system, which omits the trivial group and the groups with many invariant graphs, so these statements are relative to that system).
- At B = 20 and 21 the rational relaxation of the exact-reading equations is feasible, and so are the mod-ℓ relaxations at ℓ = 2, 3, 5, 7, 11, 13. (Mod ℓ is a necessary condition for ℓ-adic feasibility; obstructions at higher powers of ℓ are not tested.)
- **At B = 20, 0/1 alone decides:** the system is infeasible with no closure relations.
- **At B = 21, closure is essential:** without it the 0/1 system is feasible. That is where the 7-group cores of §7.1 live.

**The emerging picture: a hierarchy of obstruction types.**

| type | uses | decides (see the grid in §7.1b) |
|---|---|---|
| linear | mark equations, rational multiplicities | n = 6, every B ≤ 8 |
| 0/1 | each class in or out | n = 10, B = 20 |
| closure | subgraph-closure of the property | n = 10, B = 21 |

The growth of the Helly number from 3 to 7 coincides with the move from the first type to the third. Two data points, so this is a description, not a trend.

**Where the columns live.** s_H(C) is the mark at H of a virtual S_n-set λ_C. Λ(sd Δ_P), the equivariant Euler characteristic of the barycentric subdivision, has marks χ(Δ_P^H), and it splits over classes as Σ_{C∈P} λ_C, where λ_C collects the chains of faces whose top face is a copy of C. So the linear relaxation asks whether 1 on the p-by-cyclic coordinates lies in the span of {λ_C : e(C) ≤ B} in the ghost ring. *The columns are not the transitive sets [S_n/Aut(C)].* Counting H-invariant copies with sign (−1)^{e(C)−1} gives a different system, and that one fails the Lefschetz identity on closed properties: 3,825 mismatches over 300 random closed properties at n = 6. The orbit sign (−1)^{#H-orbits − 1} is forced, because a simplicial action needs the subdivision.

### 7.1b The linear layer: what it proves, and a grid of intermediate quantities (added 2026-12-22)

**The mechanism at n = 6 is a pigeonhole.** The four certificate groups see only three classes with at most 8 edges between them: 3K₂, the hexagon C₆, and 2K₃. That makes four equations in three unknowns. The left kernel is nonzero, and the certificate is a kernel vector with Σλ ≠ 0. Their entries:

| class | C₆ | G₁₈ | S₃ reg | C₂ × A₄ |
|---|---|---|---|---|
| 3K₂ | 1 | 0 | 3 | 1 |
| C₆ | 1 | 0 | −3 | 0 |
| 2K₃ | 1 | 1 | 1 | 0 |

The entries differ because the groups contain different numbers of invariant copies of a class (the regular S₃ has three invariant perfect matchings; C₆ has one), and because a copy can split into one H-orbit or several.

**Two general statements, both elementary.**
- *Support bound.* A p-by-cyclic group whose orbitals all exceed B has a zero row, so the system contains 0 = 1. Hence **M_lin(n) ≥ max over p-by-cyclic H of the smallest orbital of H**, the trivial-top part of μ\*.
- *Pigeonhole lemma.* If k p-by-cyclic groups jointly see fewer than k classes with at most B edges, and the all-ones vector is not in the span of their rows' columns, then no property with e_max ≤ B passes all k. Any subset of groups may be used, since dropping groups only relaxes the system.

**The natural family does not beat μ\*.** The four certificate groups generalise to n = 2p (`ocr_linear_2p.py`; `outputs/ocr_linear_2p.txt`): ℤ/2p, C₂ ≀ C_p on p pairs, C_p ≀ C₂ on two blocks, and the regular D_{2p}. Their linear threshold is **3p**: 9, 15, 21 and 33 at n = 6, 10, 14 and 22. That is above μ\*(2p) only at n = 6 (μ\* = 20, 42, 110 at the others). The reason is in the orbits: the regular D_{2p} alone has p matching orbits, so a fixed set of four groups sees more classes as p grows, and the pigeonhole stops biting. At n = 10, `forcing10.py`'s CAP-500 system is linearly feasible at B = 20 and 21 (§7.1a), which is consistent with the linear layer adding nothing above μ\* there. *No generic linear improvement over μ\* has been found; so far the linear layer is a small-n phenomenon.*

**A grid of intermediate quantities.** The relaxations vary along two independent axes.
- *Constraint strength:* linear (x rational) ≤ lattice (x integer) ≤ 0/1 (each class in or out) ≤ 0/1 with closure under subgraphs.
- *Group coupling:* one group ≤ any k groups ≤ all p-by-cyclic groups.

Write M_k^τ(n) for the least budget that meets constraint type τ simultaneously at every set of at most k groups; with k = all, write M^τ(n). Both axes are monotone. **μ\*_χ is the corner M₁^{0/1+cl}** (§7.1), and **M\*_OCR is the opposite corner M^{0/1+cl}**. The k-ladder of §7.1 is the right-hand column. The new quantities are the rest of the grid. At n = 6 everything is computed:

| k | linear | lattice | 0/1 | 0/1 + closure |
|---|---|---|---|---|
| 1 | 6 | — | — | 6 = μ\*_χ |
| 2 | 6 | — | — | 6 |
| 3 | 6 | — | — | 9 |
| 4 | 9 | — | — | 9 |
| all | 9 | 9 | 9 | 9 = M\*_OCR |

So the **linear Helly number at n = 6 is 4**, against 3 for the full constraints. Linear certificates need more groups, but no positivity. At n = 10, on the CAP-500 system: linear and mod-ℓ feasible at B = 20 and 21; 0/1 infeasible at 20 and feasible at 21; 0/1 with closure infeasible at 21 (the 7-group cores). The blank cells are not computed.

**Where the 2p and 3p theorems sit** (`ocr_theorem_layers.py`; `outputs/ocr_theorem_layers.txt`). Each theorem's three groups (§7.5, §7.7) are tested at the theorem's bound minus 1, in every layer. The class variables are isomorphism classes, so isomorphism-closure, the "χ level" that §7.5 says step 2 needs, is always present. The closure column adds *subgraph* closure, through labelled containment between the groups' invariant graphs: that is a subset of true embedding, so an infeasible verdict remains a proof.

| triple | linear | lattice | 0/1 | 0/1 + subgraph closure |
|---|---|---|---|---|
| 2p, p = 3, 7, 11, 19, 23 | feasible | **feasible** | infeasible | infeasible |
| 3p, p = 5 | infeasible | infeasible | infeasible | infeasible |
| 3p, p = 7, 11, 13, 17, 19 | feasible | **infeasible, at one prime** | infeasible | infeasible |

- **The 2p theorem is a positivity obstruction.** Its triple has an integer solution: step 3 is met by x_O = −1. Only x ∈ {0, 1} rules it out. Subgraph closure is *not* needed: isomorphism-class counting gives U₃'s forcing of M, as it does in §7.6. So the theorem lives in cell (k = 3, 0/1). It cannot move left: the triple is linearly feasible at every p tested.
- **The 3p theorem is an arithmetic obstruction, local at a single prime**, the "Hasse per prime" type of §7.1a. The prime is 3 when 3 | p − 1, which is U₁'s mod-3 Smith step (p = 7, 13, 19). Otherwise it is a prime ℓ dividing k = (p − 1)/2 whose power in k exceeds J, which is L₃(p)'s case (b), carried by U₃: 5 at p = 11, 2 at p = 17. At p = 5 (J = 0) the obstruction is already rational. So the theorem lives in cell (k = 3, lattice). Its proof is a congruence argument, and the layer test says that is all it uses.
- **The n = 6 linear certificate is the 2p triple plus the regular S₃.** At p = 3, U₁, U₂, U₃ are the certificate's C₆, G₁₈ and C₂ × A₄. Adding the regular S₃ makes the system linearly infeasible at 8, so the fourth group replaces positivity. This is a p = 3 coincidence: U₁'s orbital O = K₃,₃ − M is the hexagon, which the regular S₃ also sees, with weight −3. For p ≥ 5, K_{p,p} − M is not a cycle, and adding the regular D_{2p} leaves the triple linearly feasible at μ\* (42 at n = 14, 110 at n = 22).

**The n = 12 core sits in the closure column, alone** (`ocr_core12_layers.py`; `outputs/ocr_core12_layers.txt`). These are the 9 exact-reading groups of the B = 35 core (§6, `check_core12.txt`). They are rebuilt from the committed emission `outputs/n12/groups_out_12_tom.txt`, and the conversion reproduces `check_core12.txt` exactly: 75 classes, 977 containments, infeasible at 35. Then each layer is tested at every B ≤ 35:

| layer | least feasible B on this core |
|---|---|
| linear | 12 |
| lattice | 18; at 12–17 it fails mod 3 only |
| 0/1 | 18 = μ\*(12) |
| 0/1 + exact subgraph closure | 36 |

So on this core, positivity and arithmetic add nothing beyond μ\*, and **the whole gain from 18 to 36 is subgraph closure**. At n = 6 every layer gives 9, and the 2p and 3p theorems need no closure at all. So n = 12 is the first place where closure is the mechanism. Its gain also runs past what the theorems reach, which is the step from μ\* to μ\* + O(p). *Caveat:* the core was selected for the closure layer, so 12, 18 and 18 bound the lower layers on the full S₁₂ list from below only. Running them on all 6,211 lines was not attempted.

**Linearising the closure layer** (`ocr_core12_cert.py`; `outputs/ocr_core12_cert.txt`). Same core, solved by HiGHS.
- The box LP (0 ≤ x ≤ 1) and the box LP with x_c ≤ x_d for each containment are both feasible from 12. So **closure contributes nothing linearly**, and a certificate for the gain has to be at least quadratic.
- **Sherali–Adams level 2** of 0/1 + closure is infeasible through 29 and feasible from 30. So degree-2 products recover 18 → 30 of the gap to 36.
- **Its Farkas certificate at 29 is sparse:** 139 of 66,282 rows. They are 42 equations × x_d, 27 equations × (1 − x_d), 56 containments × x_d and 14 product bounds, with no plain containment rows. The equations used belong to 6 of the 9 groups: orders 12, 12, 24, 24, 27 and 48. That is small enough to try reading as a human lemma: "if class d is in P, then these groups' conditions restricted to the classes above d are overloaded".
- **Read in terms of the classes it uses** (`ocr_core12_ray.py`; `outputs/ocr_core12_ray.txt`), the certificate is a *case split on nine seed classes*, not a link recursion. A level-2 product x_c x_d means "c and d are both in P", not "c ∪ d is in P", so the rows are not about links. The seeds are all regular or near-regular: 6K₂, K₃, 3K₃, 4K₃, 3C₄, a connected cubic graph, three connected 4-regular graphs and 2 × octahedron. Three of them, 6K₂, 3C₄ and K₃, are used on both branches, d ∈ P and d ∉ P. So the certificate is a shallow decision tree over membership queries, and each leaf is closed by a few groups' conditions plus containments. The heaviest branch is "the connected 4-regular class #4 is in P". It pushes down through the cubic class to 6K₂ and 4K₃, and closes using the order-12, 24 and 48 groups' conditions on the complementary branch. A hand proof would follow that tree; its weights here are floating-point, not yet rationalised.
- **Level 3, partly.** `ocr_core12_cert.py --level=L` now builds Sherali–Adams at any level generically. Each mark equation and containment is multiplied by every product of at most L − 1 factors x_d or (1 − x_d), plus nonnegativity of every product of at most L factors.
  - *Checks.* Level 1 reproduces box + closure (12), and level 2 reproduces the hand-coded SA2 exactly: infeasible at 28 and 29, feasible at 30 and 31. A first version was stronger than SA2 at 30 and 31. That came from an aliasing bug, with the right-hand side subtracted twice in products; it was found by evaluating SA2's own solution against the generic rows.
  - *Full level 3* at B = 35 has 75 classes, 70,375 monomial variables and 11.6 million rows. It ran out of memory in a 7 GB cloud session, but on the laptop it is **feasible at B = 35** (`outputs/ocr_core12_sa3.txt`). **So degree 3 does not capture the whole closure gain to 36 on this core:** the forcing needs degree 4 or more.
  - *A mixed relaxation*, level 3 on the equations and nonnegativity but level 2 on the containments (`--cl-level=2`; 628,222 rows at B = 30), is **infeasible at B = 30**, where SA2 is feasible. It contains SA2, so **degree-3 products on the mark equations alone push past 30.** At B = 35 (800,236 rows) it had not finished after about 30 minutes and was lost; it too is in `LONG_RUNS.md`. Full level 3 contains the mixed relaxation, so it is infeasible at 30 too. **Its least feasible budget is therefore between 31 and 35:** level 3 adds at least one step beyond SA2's 30, but not the last one to 36.
  - *The mixed relaxation's exact value is 33* (`outputs/ocr_core12_sa3_mixed.txt`): infeasible at 31 and 32, feasible at 33. And **full level 3 is exactly 33**: feasible at 33 (`outputs/ocr_core12_sa3.txt`), and infeasible at 32 because the mixed relaxation is.
  - *The containment products add nothing.* Multiplying the containments by degree-2 products, the difference between the mixed and the full relaxation, does not move the value. All of level 3's gain comes from degree-3 products on the mark equations.
  - *The budget steps.* The class count jumps from 69 to 75 between budgets 32 and 33, and no class has 34 or 35 edges, so B = 33, 34 and 35 give the same model. The closure value 36 is therefore the *next* step after 33. So level 3 fails by exactly one class step, and degree 4 or more is needed for it.

  | relaxation | least feasible B |
  |---|---|
  | box; box + closure | 12 |
  | Sherali–Adams level 2 | 30 |
  | level 3 on equations, level 2 on containments | 33 |
  | full Sherali–Adams level 3 | 33 |
  | closure (exact) | 36 |

So the two infinite families sit in different columns: **3p is number-theoretic and prime-local, 2p genuinely needs positivity.** Both use k = 3 groups, and in both the cone lemma (§7.8) caps the gain for the template. The n = 12 doubling uses the third mechanism, closure. No proof yet works in that column.

*What would count as progress here.* A family of n with growing M^lin(n) − μ\*(n) would be a linear, human-readable lower-bound theorem for M\*_OCR: a pigeonhole on few shared small classes. The 2p family shows the obvious candidates are too small. A better source would be many groups whose small invariant graphs are all of one or two isomorphism types, seen with different multiplicities. Until such a family is found, the many-group problem's real content sits in the 0/1 and closure layers, which have no theory. The precise sense in which a framework is missing is now: **the linear layer has one (spans of the virtual sets λ_C in the ghost ring) but it decides only at n = 6, and the layers that decide at n = 10 have none.**

### 7.2 The same hierarchy at the N level

At level 1 each group has its own complex on the Γ-orbits of edges, invariant under the normaliser N(Γ) (level 1₀, μ\*_N) or under N\*(Γ) (level 1, μ\*_{N\*}). N\*(Γ) is the group of permutations carrying every orbital of Γ onto an orbital (`threshold-beyond-mu.md` §1.4), which is N_{S_n}(Γ̂) for Γ̂ the permutations fixing every orbital. It contains N(Γ) and can be much larger: AGL(1, q) on q points, q a prime power, is 2-transitive, so it has one orbital and N\* = S_q, while its normaliser is AΓL(1, q). **The coupled system here is set at the normaliser level**, which is what `nlevel_star.py` and `nlevel_coupled6*.py` impose. Imposing N\*(H) instead adds constraints and can only raise the values; every infeasibility below is a valid lower bound on M\*_OCR either way. Coupling can be done without any isomorphism-closure. Take a variable per **labelled** graph, so that a graph invariant under several chosen groups is one variable for all of them. Then impose, for each chosen group H:
- down-closure inside H's complex;
- invariance under N(H);
- H's χ condition.

Two facts make this a hierarchy from μ\*_N to M\*_OCR that bypasses μ\*_χ:
- **With one group it is μ\*_N.** The value is m\*_N(Γ) by definition.
- **With the trivial group included it is the min–max.** The trivial group's complex is a whole graph property, so every other complex becomes its true fixed complex, and the system is M\*_OCR.

**Restriction is the coupling.** If H ≤ K, the K-invariant graphs are H-invariant, and Δ^K is Δ^H restricted to K-invariant faces. So a system made of H and any overgroups of H (a *star* on H) lives on the 2^t(H) H-invariant labelled graphs, however large n is (`nlevel_star.py`). Infeasibility at B uses only necessary conditions, so it proves M\*_OCR(n) > B. Dropping overgroups, or normaliser elements, keeps that sound.

### 7.3 What the N level reaches

- **n = 6.** Over all 38 nontrivial p-by-cyclic classes, coupled at the N level, the least budget is **9 = M\*_OCR(6)**. This holds with one representative per class and with all conjugates (`nlevel_coupled6.py`). A minimal infeasible set at 8 has three classes, of orders 3, 6 and 24; no pair is infeasible.
  - The star on H = ⟨(1 2 3)(4 5 6)⟩ alone, a system on 32 graphs, also gives 9. Its core is a transitive group of order 6, together with the transitive groups of orders 24 and 36.
  - These are the C₆, C₂ × A₄ and (C₃ × C₃):C₄ of the forcing chain in §4. That chain is therefore an N-level phenomenon: the forced graphs 3K₂ and 2K₃ reach the third group as shared labelled graphs, not through isomorphism-closure.
- **n = 2p with p ≡ 3 (mod 4).** Take the star on the cyclic group ℤ/2p. Its overgroups are the p-by-cyclic groups inside its normaliser, and every conjugate of a transitive p-by-cyclic group that contains the 2p-cycle (`star_export.g`). The star is **infeasible at p² − 1** at p = 3, 7 and 11:
  - **M\*_OCR(14) ≥ 49 and M\*_OCR(22) ≥ 121**, against μ\* = 42 and 110.
  - At n = 14 this reproduces the bound of §6, from 3 groups on 128 graphs instead of 1,041 groups.
  - Each core has three transitive groups, of orders p(p − 1), p²(p − 1) and 2^p · p, except that at p = 3 the core found uses (C₃ × C₃):C₄ of order 36 in place of U₂'s 18: 6, 36, 24 at p = 3; 42, 294, 896 at p = 7; 110, 1,210, 22,528 at p = 11.
  - The star becomes feasible at p², so this method gives exactly p².
- **Where the cyclic star gives nothing.** At p ≡ 1 (mod 4) (n = 10 and 26) the ℤ/2p star is feasible at μ\*, as it is at n = 12 and 18. At n = 10, stars on six further cyclic subgroups, of cycle types 9·1, 7·1³, 8·2, 6·3·1, 4²·2 and 3³·1, are also feasible at 20 (`outputs/nlevel_star.txt`).
  - The χ-level core at n = 10 (§5) contains groups of coprime orders, 25 and 192, so it cannot lie in one star.
  - Whether a chain of stars, with different subgroups linked through shared overgroups, reaches 22 at the N level is open.

### 7.4 What the N level cannot see

The N-level system differs from the true one in two ways only:
1. **Isomorphisms outside normalisers.** A graph invariant under H may be isomorphic, by a permutation outside N(H), to one invariant under K. The N level does not identify the two unless both are invariant under one chosen group.
2. **Embedding through graphs with no symmetry.** If G ⊂ G′ only through graphs invariant under no chosen group, the N level does not link them.

Coupling therefore needs **coherent forcing**: one labelled copy of a forced graph that is invariant under the next group in the chain. Through a common subgroup H this is automatic, which is why stars work. Groups whose only common subgroup is trivial need either a chain of stars or the trivial group, and the trivial group is the whole χ level.

**For the asymptotics,** the bound at n = 2p, p ≡ 3 (mod 4), is p² = μ\* + p (§7.5).
- **It crosses one half.** As a fraction of C(2p, 2) it is p/(2p − 1) > 1/2, while μ\*(2p) = p(p − 1) gives (p − 1)/(2p − 1) < 1/2.
- **What is new is the family.** μ\*(n)/C(n,2) < 1/2 at every non-prime-power n. Reaching 1/2 would need an Oliver group with exactly two orbitals of equal size, and `monotone-transitive-note.md` §5 rules that out: its argument against two isomorphic orbitals uses only their sizes. M\*_OCR was already above 1/2 at n = 6 and 14 individually, but this is a principled break above 1/2 on an infinite family of non-prime-power n: every n = 2p with p ≡ 3 (mod 4), by the Theorem of §7.5.
- **The limit is still 1/2.** The excess p is 1/(2p − 1), about 1/n, of C(n,2). A gain in the limit would need forcing chains whose lengths or forced graphs grow with n.

### 7.5 The n = 2p family: proof, and where it stops

Write the vertex set as [2p] = {0, 1} × ℤ/p, p an odd prime. Three graphs on it:
- the two **classes** {0} × ℤ/p and {1} × ℤ/p, and **A** = the two cliques on them, a 2K_p with p(p − 1) edges;
- **M** = the perfect matching (0, x)(1, x), a pK₂ with p edges;
- **O** = the remaining cross edges (0, x)(1, y) with x ≠ y, a K_{p,p} minus M with p(p − 1) edges.

So A, O and M partition the C(2p, 2) = p(2p − 1) pairs. Fix λ, a primitive root mod p. The three groups:
- **U₁** = ⟨(e, x) ↦ (e, x + 1), (e, x) ↦ (e + 1, x), (e, x) ↦ (e, λ²x)⟩ ≅ ℤ/2 × (ℤ/p ⋊ C_{(p−1)/2}), of order p(p − 1).
- **U₂** = ⟨translation of one class only, translation of the other class only, g⟩ with g(e, x) = (e + 1, λx). This is (ℤ/p)² ⋊ C_{p−1}, of order p²(p − 1).
- **U₃** = ⟨(e, x) ↦ (e, x + 1), the swap of (0, 0) and (1, 0)⟩ ≅ C₂ ≀ C_p, of order 2^p · p.

The groups are named U to keep them apart from the cliques K_m; in Lean they are `U1`, `U2` and `U3`.

> **Lemma.** Let p ≡ 3 (mod 4). Then U₁, U₂ and U₃ are p-by-cyclic. Their orbitals on pairs are:
> - U₁: **A, O and M**;
> - U₂: **A and K_{p,p} = O ∪ M**;
> - U₃: **M** and the (p − 1)/2 graphs C_δ, δ ∈ (ℤ/p)^×/±1. Here C_δ has all four edges between {0,1} × {x} and {0,1} × {x + δ}, for every x; it has 4p edges.

*Proof.*
- **p-by-cyclic.** For U₁ and U₂, O_p is the translation subgroup, ℤ/p or (ℤ/p)². The quotient is ℤ/2 × C_{(p−1)/2} for U₁, which is cyclic because (p − 1)/2 is odd, and C_{p−1} for U₂. For U₃, O₂ = (C₂)^p with quotient C_p.
- **U₁'s orbitals.** Every generator preserves the classes. Within a class, the pair {x, x + δ} can be carried to {x, x + ε} when ε = ±λ^{2k}δ. The ± comes from the pair being unordered, the squares from U₁. Since −1 is a non-square for p ≡ 3 (mod 4), ± the squares is all of (ℤ/p)^×, so A is one orbital. Between the classes, the class swap identifies the difference δ with −δ, so the same reasoning makes O one orbital, and M = {δ = 0} is the third.
- **U₂'s orbitals.** The two class translations are independent, so U₂ is transitive on the p² cross pairs. Within a class, g² multiplies by λ², and the same ± argument makes A one orbital.
- **U₃'s orbitals.** The swaps fix each block {0,1} × {x} and act independently on the blocks. So U₃ is transitive on the pairs inside blocks, which form M, and on the four pairs between any two blocks. The translations then identify block pairs at the same distance ±δ. ∎

`two_p_groups.g` checks the orders, the p-by-cyclic property and the orbital sizes at p = 3, 7, 11, 19 and 23 (`outputs/two_p_groups.txt`).

> **Theorem.** Let n = 2p with p ≡ 3 (mod 4) prime. Every graph property P on [n] that is Oliver-χ-resistant has e_max(P) ≥ p². So **M\*_OCR(2p) ≥ p² = μ\*(2p) + p**.

*Proof.* Suppose e_max(P) ≤ p² − 1. All three groups are p-by-cyclic, so χ(Δ_P^{U_i}) = 1 for each i. The vertices of Δ_P^{U_i} are U_i's orbitals that lie in P, and its faces are the sets of them whose union lies in P.
1. **U₂ forces A.** U₂'s invariant graphs are A, K_{p,p} and K_n. K_{p,p} has p² edges, so only A can be a face. χ = 1 then forces A ∈ P.
2. **U₃ forces M.** Δ_P^{U₃} is nonempty, so P contains a nonempty U₃-invariant graph G. G is a union of U₃-orbitals, and each of them contains a perfect matching: M is one, and C_δ contains (0, x)(1, x + δ). So G contains a copy of pK₂. P is closed under isomorphism and subgraphs, so M ∈ P.
3. **U₁ is overloaded.** A, O and M lie in P or not; A and M do. Every union of two of them has p², p² or 2p(p − 1) ≥ p² edges, so Δ_P^{U₁} has no edges. Its vertices include A and M, so χ(Δ_P^{U₁}) is 2 or 3. That contradicts χ = 1. ∎ *(Lean: the argument is `TwoPOCR.ocr_two_p`; with the Lemma's orbital computations for the explicit U₁, U₂, U₃ it is `TwoPK1.ocr_two_p_explicit`. With the Lemma's p-by-cyclic structure it is `TwoPChains.ocr_two_p_evasive`: under the KSS–Oliver hypothesis, every graph property on 2p points with e_max < p² is evasive.)*

This holds at every n = 2p with p ≡ 3 (mod 4): 6, 14, 22, 38, 46, 62, … Step 2 uses closure under isomorphism, so this proof is at the χ level. §7.6 gives the N-level version. **Where p ≡ 3 (mod 4) is used:** in U₁ being p-by-cyclic, and in A (and O) being single orbitals of U₁ and U₂. At p ≡ 1 (mod 4) the analogue of U₁ is not p-by-cyclic, and A splits into two orbitals in both U₁ and U₂. The checks at p = 5 and 13 show this (`outputs/two_p_groups.txt`), and the cyclic stars at n = 10 and 26 give nothing above μ\*.

**The prime-power version.** Replace ℤ/p by the field F_c, with c = p^a.

> **Theorem (2c).** Let c be a prime power with c ≡ 3 (mod 4), that is, p ≡ 3 (mod 4) and a odd. Then **M\*_OCR(2c) ≥ c² = μ\*(2c) + c**.

*Proof.* The groups, on {0, 1} × F_c, with λ a generator of F_c^×:
- **U₁** = ℤ/2 × (F_c ⋊ (F_c^×)²): translations of both classes by the same element, the class swap, and multiplication by λ² on both classes.
- **U₂** = (F_c)² ⋊ ⟨g⟩: independent translations of the two classes, and g(e, x) = (e + 1, ν_e·x) with ν₀ν₁ = λ.
- **U₃** = C₂ ≀ C_c, on fibres {0, 1} × {x} indexed cyclically by ℤ/c (a labelling, not the field).

Each is p-by-cyclic:
- U₁ has O_p = F_c and quotient ℤ/2 × C_{(c−1)/2}, which is cyclic because (c − 1)/2 is odd.
- U₂ has O_p = F_c² and quotient ⟨g⟩, which is cyclic.
- U₃ has O₂ = C₂^c and quotient C_c.

The orbitals are those of the Lemma of §7.5, with F_c^× in place of (ℤ/p)^×:
- **U₁:** A, O and M. Both A and O are single orbitals because ±(F_c^×)² = F_c^×, which is exactly −1 being a non-square, that is, c ≡ 3 (mod 4).
- **U₂:** A and K_{c,c}. Within a class g² multiplies by ν₀ν₁ = λ, so A is one orbital.
- **U₃:** M, and the C_δ, each of which contains a perfect matching between the classes.

Steps 1–3 of the Theorem's proof then go through word for word. ∎

*Computed* (`two_c_groups.g`; `outputs/two_c_groups.txt`):
- **c = 3, 7, 11 and 27:** all three groups are p-by-cyclic, with orbitals A, O and M for U₁, A and K_{c,c} for U₂, and M plus the 4c-edge C_δ for U₃. At c = 27 that is U₁ [27, 702, 702], U₂ [702, 729], U₃ [27, 108 × 13].
- **So M\*_OCR(54) ≥ 729**, against μ\*(54) = 702. The same holds at 2·3⁵ = 486, 2·7³ = 686, and so on.
- **c ≡ 1 (mod 4) with p ≡ 3 (mod 4)** (c = 9, 49): U₁ is not p-by-cyclic, and A splits into four orbitals, [9, 36 × 4] and [49, 1176 × 4]. So this proof does not reach n = 18 or 98. At n = 18 the bound 81 is nonetheless computed (§7.9) through other groups, among them one with both half-cliques as single orbitals. **n = 98 is open.**

**Where it stops: the cyclic-star rung is exactly p².**

> **Proposition.** For every odd prime p, the property **Sub(K_{p,p})**, the graphs embeddable in K_{p,p}, has e_max = p². It meets χ = 1 at every p-by-cyclic group K ≤ S_{2p} that contains a 2p-cycle.

*Proof.* Label the vertices ℤ/2p, with the 2p-cycle as x ↦ x + 1. Then K's invariant graphs are circulants.
- **Which circulants lie in Sub(K_{p,p}).** A circulant with only odd distances is bipartite between the even and odd residues, which are balanced. An even distance d gives, on the even residues, a cycle of odd length p. So a circulant lies in Sub(K_{p,p}) exactly when all its distances are odd.
- **The fixed complex is a simplex.** Δ^K is therefore the full simplex on the K-orbitals made of odd distances, and χ = 1 provided there is one.
- **There is one.** Let K/O_q(K) be cyclic. If O_q(K) = 1, then K is cyclic and transitive, so K = ℤ/2p, whose distance-1 orbital is odd. Otherwise the orbits of O_q(K) form a block system with blocks of size a power of q dividing 2p, and greater than 1. So the blocks have size p or 2. Blocks of size p are the parity classes, the only such block system of ℤ/2p. Then every orbital is all-odd or all-even, and the cross pairs are all-odd. Blocks of size 2 are the antipodal pairs {x, x + p}. Then the within-block pairs, all at distance p, are a union of K-orbitals. ∎

So no set of groups containing a 2p-cycle forces more than p², at any p. With the Theorem, the value of the cyclic-star system at p ≡ 3 (mod 4) is exactly p². *(Lean, for the cyclic star itself: `TwoPKpp.kpp_cyclic_star`. There the fixed complexes are the simplices on {O, M}, {X} and {M}, and every other orbital contains a p-cycle inside one class. The Proposition in general: `TwoPKppGen.kpp_general`, on ℤ/2p with x ↦ x + 1 in K. It assumes only that K normalises a q-group N with K/N abelian, so N need not lie in K. If N = 1, K is abelian, and the distance-1 orbital is all-odd. Otherwise N's orbit of 0 is an additive subgroup of q-power order, so {0, p} or the evens.)*

**The ladder below three.** Each pair of U₁, U₂, U₃ is passed at the budget μ\*(2p) = p(p − 1):
- {U₁, U₂} by Sub(2K_p). U₂'s complex is {A}, and U₁'s is {A}, since 2K_p, with p odd, contains neither M nor O. *(Lean: `TwoPLadder.pair12`.)*
- {U₁, U₃} by Sub(pK₂). Both complexes are {M}. *(Lean: `TwoPLadder3.pair13`.)*
- {U₂, U₃} by Sub(2K_p) ∪ Sub(pK₂). U₂'s complex is {A}. U₃'s is {M}, since C_δ is connected on 2p vertices and so lies in neither family. *(Lean: `TwoPLadder3.pair23`.)*

So the obstruction needs all three groups, as at n = 6. At the N level, no pair of groups in the cyclic star is infeasible, either at p(p − 1) or at p² − 1, for p = 3, 5, 7, 11, 13 (`outputs/two_p_pairs.txt`).

### 7.6 The N-level version

At the N level (§7.2) the three groups are coupled only through the labelled graphs A and M. Each group keeps its own complex, closed downward, invariant under N(U_i) (§7.2), with χ = 1 and faces of at most B ≤ p² − 1 edges. Steps 1 and 3 of the proof never used isomorphism-closure, so only step 2 needs replacing.

**U₃'s complex at the N level.** For u ∈ (ℤ/p)^×, the multiplier (e, x) ↦ (e, ux) normalises U₃ and carries C_δ to C_{uδ}. So (ℤ/p)^×/±1, which is cyclic of order k = (p − 1)/2, acts regularly on the k graphs C_δ, and k is odd. Suppose M is not in U₃'s complex. Then that complex lives on the C_δ's and is invariant under this C_k. A face of j of them has 4pj edges, so 4pj ≤ p² − 1, that is j ≤ (p − 3)/4 = (k − 1)/2. Define

> **L(k):** no complex on k points that is invariant under C_k acting regularly, and has every face of at most (k − 1)/2 points, has χ = 1.

> **Proposition.** Let p ≡ 3 (mod 4) and k = (p − 1)/2. The N-level system of U₁, U₂, U₃ is infeasible at every budget below p² **if and only if L(k) holds**. If L(k) holds, the N level alone proves M\*_OCR(2p) ≥ p².

*Proof.* If L(k) holds, U₃'s complex must contain M, and steps 1 and 3 of §7.5 finish as before. Conversely, let X be a counterexample to L(k). Then the following is a feasible N-level system at budget p(p − 1) < p² (X's faces have at most (p − 3)/4 · 4p = p(p − 3) edges, and A has p(p − 1)):
- U₃'s complex is X on the C_δ's, invariant under N(U₃), which acts on the C_δ's through (ℤ/p)^×/±1 alone. *Both directions hold at the normaliser level of §7.2. At the N\* level the "if" direction still holds, since N\*-invariance only adds constraints; "only if" there needs X to be N\*(U₃)-invariant, and whether N\*(U₃) acts on the C_δ's only through the multipliers has not been checked.*
- U₂'s complex is {A}, and U₁'s is {A}.

No labelled graph is shared inconsistently: M and O lie in no complex. ∎

*(Lean: both directions, `TwoPNLevel.nlevel_iff`, with the system modelled as one family of labelled graphs read by each group. `nlevel_primePower` makes the "if" direction unconditional when k is a prime power. The "only if" construction needs N(U₃) to act on the C_δ only through multipliers, and that is proved: `TwoPNLevel.norm_C`. σ ∈ N(U₃) fixes M, the only orbital of size p, so σ permutes the blocks. Conjugating the translation by σ gives an element of U₃, which shifts blocks by a constant, so the block map is affine. The N\*-level question in the note's caveat remains unchecked.)*

**Where L(k) is proved.**
1. **k a prime power ℓ^a.** No face is C_k-invariant, since that would need all k points. So every orbit of faces has size divisible by ℓ, and χ ≡ 0 (mod ℓ). This needs no bound on face size. *(Lean: `TwoPLk.Lk_primePower`.)*
2. **By Smith reduction.** Let ℓ^a be the exact power of a prime ℓ dividing k, P the Sylow ℓ-subgroup and m = k/ℓ^a.
   - Faces not invariant under P come in orbits of size divisible by ℓ, so χ(X) ≡ χ(X^P) (mod ℓ).
   - X^P is the complex on the m cosets of P whose faces are the P-invariant faces of X. Its signs agree with those of X, since ℓ is odd. It is invariant under C_m acting regularly, and its faces have fewer than m/2 cosets.
   - So χ(X^P) lies in **V(m)**, the set of χ values of such complexes on m points.
   - If no element of V(m) is ≡ 1 (mod ℓ), then L(k) holds.
   - *(Lean: `TwoPLkSmith.Lk_smith`, without the face bound, so with V(m) taken over all invariant proper complexes on ℤ/m. That set is {0, 3} at m = 3 and {−5, 0, 5} at m = 5, giving `Lk_smith3` (k = 3ℓ^a) and `Lk_smith5` (k = 5ℓ^a, ℓ ≠ 3); `nlevel_smith` feeds these into the N-level Proposition. Larger m use the face bound and stay unformalised.)*
   - `cyclic_small_face_chis.py` computes V(3) = {0, 3}, V(5) = {0, ±5}, V(7) = {−14, −7, 0, 7, 14, 21}, and V(9) (28 values). V(11) consists of multiples of 11, and is taken as all of them in its range, which only makes the test more conservative.
3. **Directly.** `cyclic_chi_one_small_faces.py` gives L(k) for k = 3, 5, 9, 15 and 21. At k = 15 it holds even with faces of up to 14 points.

**Coverage** (`two_p_nlevel_coverage.py`; `outputs/two_p_nlevel_coverage.txt`):
- L((p − 1)/2) is proved for **every p ≡ 3 (mod 4) below 127**: p = 3, 7, 11, 19, 23, 31, 43, 47, 59, 67, 71, 79, 83, 103, 107.
- Below 5,000 it is proved for 189 of the 339 such primes.
- The first open case is p = 127, with k = 63 = 3² · 7. There V(9) contains 57 ≡ 1 (mod 7), and V(7) contains 7 ≡ 1 (mod 3), so neither reduction applies.
- Whether L(k) holds for every odd k is open. If it fails at some k, the three-group system has an N-level solution there, and an N-level proof would need further groups.

### 7.7 Beyond n = 2p: the family n = 3p

The cyclic star of `star_cyclic_export.g` (all p-by-cyclic transitive groups containing an n-cycle, with every conjugate that contains it) goes above μ\* at n = 15 and n = 21. In both cases the excess is exactly n: 45 = 30 + 15 and 84 = 63 + 21. It stays at μ\* at n = 20 (`outputs/star_cyclic_scan.txt`). μ\*(3p) = 3·C(p,2), the witness being three blocks of p (the table, at every 3p checked). The mechanism is the n = 2p one with three blocks in place of two, and it works for every prime p ≥ 5.

Write [3p] = ℤ/3 × ℤ/p, with **blocks** {i} × ℤ/p and **fibres** ℤ/3 × {x}. Three graphs partition the pairs:
- **A** = 3K_p, inside the blocks, with 3p(p − 1)/2 = μ\*(3p) edges;
- **T** = pK₃, inside the fibres, with 3p edges;
- **O**, everything else, with 3p(p − 1) = 2μ\* edges.

Let λ be a primitive root mod p, and let 3^v be the exact power of 3 dividing p − 1, so v = 0 exactly when p ≡ 2 (mod 3). Put r = (p − 1)/3^v. The groups:
- **U₁** = ℤ/3 × (ℤ/p ⋊ ⟨λ^{3^v}⟩), acting by (i, x) ↦ (i + s, ux + c) with u ranging over the subgroup C_r of order r. When v = 0 this is ℤ/3 × AGL(1, p).
- **U₂** = (ℤ/p)³ ⋊ ⟨g⟩: independent translations of the three blocks, and g(i, x) = (i + 1, λx).
- **U₃** = ℤ/3 ≀ ℤ/p: independent rotations of the fibres, and the translation x ↦ x + 1.
- The **multipliers** w_u : (i, x) ↦ (i, ux) normalise all three.

> **Lemma.** Let p ≥ 5. Then U₁, U₂ and U₃ are p-by-cyclic, and:
> - **U₁**: T is an orbital. A splits into 3^v orbitals and O into 3^v orbitals, and the multipliers permute each of these two families regularly, through (ℤ/p)^×/C_r ≅ C_{3^v}.
> - **U₂**: the cross pairs form one orbital K_{p,p,p} (3p² edges). A is one orbital if v = 0, and otherwise three orbitals of μ\*/3 edges each, which the multiplier w_λ permutes cyclically.
> - **U₃**: T, and the (p − 1)/2 graphs C_δ, δ ∈ (ℤ/p)^×/±1. Here C_δ has all nine edges between fibres x and x + δ, for every x; it has 9p edges. The multipliers permute the C_δ's regularly through (ℤ/p)^×/±1.

*Proof.*
- **p-by-cyclic.** U₁ has O_p = ℤ/p and quotient ℤ/3 × C_r, which is cyclic because 3 ∤ r. U₂ has O_p = (ℤ/p)³ and cyclic quotient ⟨g⟩. U₃ has O₃ = (ℤ/3)^p and quotient ℤ/p.
- **U₁.** T is one orbital because ℤ/3 is transitive on the three pairs of ℤ/3. In a block, a pair's orbit is its difference up to ±C_r, and −1 ∈ C_r because r is even and 3^v divides (p − 1)/2. So the A-orbitals are the cosets of C_r. For a cross pair, swapping the endpoints normalises the block difference to 1, so the O-orbitals are again the fibre differences modulo C_r. In both families the multipliers act by multiplication on (ℤ/p)^×/C_r.
- **U₂.** The independent translations and g make the cross pairs one orbital. Inside a block the multipliers that return to the same block are ⟨λ³⟩. Together with ±1 these are everything if v = 0, and otherwise a subgroup of index 3, since −1 ∈ ⟨λ³⟩ when 3 | (p − 1)/2. The multiplier w_λ commutes with g and moves each coset of ⟨λ³⟩ to the next.
- **U₃.** As in §7.5, with ℤ/3 on a fibre transitive on its 3 pairs and (ℤ/3)² regular on the 9 pairs between two fibres. ∎

`three_p_groups.g` checks the orders, the p-by-cyclic property and the orbital sizes at p = 5, 7, 13, 19, 31, 37, 43; earlier runs did p = 11, 17, 23, 29. At p = 19, where 9 | p − 1, A and O each split into nine orbitals, as the Lemma says.

> **Theorem.** Let p ≥ 5 be prime, k = (p − 1)/2 and J = ⌊(3p(p + 1)/2 − 1)/(9p)⌋. Suppose **L₃(p)** holds: no complex on k points, invariant under C_k acting regularly, with every face of at most J points, has χ = 1. Then **M\*_OCR(3p) ≥ 3p(p + 1)/2 = μ\*(3p) + 3p**, already at the N level.

*Proof.* Let B = e_max(P) < 3p(p + 1)/2 = |A| + |T|. Every complex below is invariant under the multipliers, as the N level requires.
1. **U₂ forces A.** K_{p,p,p} has 3p² > B edges, so U₂'s complex lives on the A-orbitals. If v = 0 that is the single vertex A. Otherwise it is a complex on three points invariant under their 3-cycle. Such a complex is empty, three points, a triangle's boundary or the full triangle, with χ = 0, 3, 0, 1. So χ = 1 forces the full triangle, that is, A ∈ P.
2. **U₃ forces T,** by L₃(p), exactly as in the n = 2p case: a face of j of the C_δ's has 9pj ≤ B edges, so j ≤ J.
3. **U₁ fails, by Smith at 3.** Let Q be the Sylow 3-subgroup of the multiplier group; Q acts on U₁'s complex Δ₁ through C_{3^v}. Faces of Δ₁ not invariant under Q come in orbits of size divisible by 3. So χ(Δ₁) ≡ Σ ± (Q-invariant faces) (mod 3). The signs agree, since every Q-orbit on orbitals has odd size.
   - A Q-invariant face uses all of A or none of it, and all of O or none of it, since Q is transitive on each family. It may also contain T.
   - O alone has 2μ\* > B edges, and A ∪ T has |A| + |T| > B. So the Q-invariant faces are exactly the vertices A and T, and both are present by steps 1 and 2.
   - Hence χ(Δ₁) ≡ 2 (mod 3), not 1.

   When v = 0, Q is trivial and this is the direct count of §7.5's step 3. ∎

**L₃(p) is easier than L(k) of §7.6,** because the faces are smaller: J is about k/3. It holds:
- **(a)** when J = 0, or k is a prime power;
- **(b)** when some ℓ^a exactly dividing k exceeds J. Then no face is invariant under the Sylow ℓ-subgroup P, so χ ≡ 0 (mod ℓ);
- **(c)** when 2ℓ^a > J and m = k/ℓ^a ≢ 1 (mod ℓ). Then X^P has vertices only, so χ(X^P) ∈ {0, m};
- **(d)** when, for some ℓ^a ∥ k with m = k/ℓ^a ≤ 21, CP-SAT finds no complex on m points, invariant under C_m acting regularly, with faces of at most ⌊J/ℓ^a⌋ points and χ ≡ 1 (mod ℓ) (`cyclic_face_residue.py`).

**Coverage** (`three_p_coverage.py`; `outputs/three_p_coverage.txt`): every prime p from 5 to 59, and 316 of the 667 primes below 5,000. The first open case is p = 61 (k = 30, J = 10). At n = 15 the three groups alone are infeasible at 44 and feasible at 45 (`outputs/three_p_star.txt`). For p ≡ 1 (mod 3) the groups do not share a 3p-cycle (U₂ does not contain one), so they cannot be checked as a star; the n = 21 cyclic star's 84, from other groups, is consistent with the Theorem.

**Not covered:**
- **c blocks with c ≥ 4.** T then splits into ⌊c/2⌋ orbitals under any cyclic fibre action, and for even c the U₂-type cross orbital at block distance c/2 has only (c/2)p² edges, under the budget. n = 20 gives nothing.
- **Two-part witnesses, which carry positive density.** These are a block plus a foreign block, e.g. n = 30 = 13 + 17 with μ\* = C(13,2) = 78.
  - The natural star is the hub ℤ/13 × ℤ/17 with every subgroup of AGL(1,13) × AGL(1,17) containing it: 58 groups, each with its Oliver readings, mod-q included (`two_block_star.g`; `nlevel_star.py` now takes readings).
  - That star is **infeasible at 77 and feasible at 78** (`outputs/two_block_star_30.txt`). It recovers μ\* exactly and gives nothing above it.
  - In these block-preserving groups the cross orbital K_{a,b} has ab > μ\* edges and stays out of every face. So the two blocks' complexes never interact and no forcing chain forms.
  - Going above μ\* for two-part n needs groups that are not block-preserving products. Since the blocks have different sizes, such groups are not transitive on the two blocks together, so the coupling would have to come through other subgroups. None has been found.

**What stays open:**
- **M\*_OCR(2p) ≤ p² over all groups.** Sub(K_{p,p}) is not Oliver-χ-resistant in general: at n = 6 the resistant property also needs the odd-sided bipartitions (1 + 5) and a star residue (`orbital-evasiveness-notes.md` §7.9). "Bipartite with two odd sides", which also has e_max p² at n = 2p, is the natural candidate to try.
- **Other non-prime-power n.**

### 7.8 The limits of forcing and overload

Every lower bound on M\*_OCR above μ\* in this note has one shape: *forcing* groups put graphs into P, and an *overload* group K then has a fixed complex that cannot have χ = 1 (§§4–5, §7.5, §7.7). This section bounds what that shape can give, and says exactly why additive witnesses give nothing.

**Setting.** Fix K and a budget B. Call a K-invariant graph *forced* if it is isomorphic to a subgraph of a graph that the forcing groups put into P. The forced faces Φ of Δ_P^K form a subcomplex that every admissible P contains. Every other K-invariant graph of at most B edges is *optional*: as far as K's own condition goes, P may take it or leave it.

> **Cone lemma.** Suppose some K-orbital Z, of at most B edges, satisfies |Z| + |F| ≤ B for every F ∈ Φ. Then Δ = Φ ∪ {Z ∪ F : F ∈ Φ ∪ {∅}} is down-closed and is a cone with apex Z, so χ(Δ) = 1. So K alone certifies nothing at B.

At the N level (§7.2), where graphs are labelled, this is exact. At the χ level, P is closed under isomorphism, so the cone must also be closed under isomorphism among K's invariant graphs. Taking Z ∪ F may force in other K-invariant graphs isomorphic to it, and those need not be cone faces. Small overload groups, with many isomorphic invariant graphs, can escape the cone lemma this way. At n = 6, one reading of the minimal core has its order-2 group overloaded by forced-in classes alone, at B = 8, above the cap (see "Anatomy of the cores" below).

So a one-step N-level certificate needs **|Z| + f(K) > B for every K-orbital Z of at most B edges**, where f(K) is the largest forced face. That gives

> B < f(K) + s(K), where s(K) is the least size of a K-orbital,

and f(K) is at most the largest forced graph. A graph forced by a single group Γ lies in every Γ-orbital of at most B edges, so it has at most s(Γ) ≤ μ\* edges. **The excess over μ\* is at most the smallest orbital of the overload group.** Both families meet this cap:
- at 2p, f = |A| = p(p − 1) and s(U₁) = |M| = p, so B < p² (§7.5);
- at 3p, f = |A| and s(U₁) = |T| = 3p, so B < μ\* + 3p (§7.7).

**Block witnesses are exhausted at c ≤ 3** (argument, not a proof). Let A = cK_p. The overload group K must have A as a union of orbitals, so K ≤ S_p ≀ S_c.
- Its block action lies in the cyclic quotient.
- On a pair of blocks, O_p acts either diagonally or independently.
  - Independently: the cross orbitals have at least p² > B edges, so they contribute no vertices.
  - Diagonally: the identity fibre matching between the two blocks is a separate orbital. Its orbit under the block action has at most p·C(c, 2) = n(c − 1)/2 edges, so s(K) ≤ n(c − 1)/2.
- For that small orbital to be forced it must be the fibre graph pK_c. For c ≥ 4 a cyclic block action splits pK_c into ⌊c/2⌋ orbitals, and at even c it adds a cross orbital at block distance c/2 that is under the budget (§7.7, "Not covered").

So the template gives an excess of order n at best, and 2p and 3p realise it.

**Why p ≡ 1 (mod 4) fails at 2p.** No p-by-cyclic group on 2p points has both A and a matching as single orbitals:
- For A to be one orbital, the within-class multipliers C must satisfy ±C = (ℤ/p)^×.
- With diagonal translations, a class-swapping element must multiply both classes by the same ν. So the within-class multipliers lie in ⟨ν²⟩, which is inside the squares. For p ≡ 1 (mod 4) the squares contain −1, so ±C is still only the squares.
- With independent translations, the matching is not an orbital.

The natural candidate g(e, x) = (e + 1, λx) splits A into two Paley halves A₊ and A₋, of p(p − 1)/2 edges each. Since |A₊ ∪ M| = p(p + 1)/2 ≤ B, χ = 1 is reachable: take A₊, A₋, M and O, with edges A₊A₋, A₊M and A₋M and no triangle. That gives χ = 4 − 3 = 1.

**Additive witnesses.** Let n = a + r, with forced A = K_a plus r isolated points (the two-part witness, μ\* = C(a, 2); for example n = 30 = 13 + 17). Two things go wrong, and they are the precise form of the q-layer intuition.

1. **The foreign block is coarse only in the q-layer.** The foreign block's large orbitals come from its twist, which Lemma B′ places in the top q-layer. A q-top group can still *force*: a single-vertex complex has χ ∈ {0, 1}, so even a mod-q reading forces the vertex. But by fact 5 (`threshold-beyond-mu.md` §1.3) it adds no condition beyond its p-by-cyclic core. As an overload group it reads χ only mod q, and χ = 3 already satisfies a mod-2 reading. Exact overload needs a p-by-cyclic group.
   - If such a group is transitive on both parts, O_p has p-power orbits, so it moves only the part of p-power size. The other part, coprime to p, is moved transitively only through the cyclic quotient, hence by a regular cyclic group.
   - That part's pairs then fall into ⌊size/2⌋ distance classes of linear size. These are optional orbitals with small unions: knobs.
2. **The leftover points are knobs.** The strongest overload shape for a clique witness is two disjoint copies K_X and K_Y of K_a as separate orbitals, under AGL(1, a) acting diagonally on X ⊔ Y.
   - Both copies are forced, and their union, 2C(a, 2), exceeds B. So they are isolated vertices, and χ = 2 + χ(R), where R is the complex on the remaining orbitals of at most B edges. The certificate works iff no admissible R has χ(R) = −1.
   - **|W| = n − 2a ≤ 1.** At B = C(a, 2) + a − 1, the remaining orbitals of at most B edges are the matching T between X and Y and the two stars to the extra point, a edges each. The rest of X × Y has a(a − 1) > B edges. A complex on three vertices has χ ≥ 0, so χ(Δ^K) ≥ 2 and the certificate works: **M\*_OCR(n) ≥ C(a + 1, 2) whenever K_a is forced at budget C(a + 1, 2) − 1.**
   - **|W| ≥ 2.** Then K has orbitals made of edges inside W. Every graph on W is a subgraph of K_a, so all of them are forced in: they form a full simplex Σ_W. Taking K_X ∪ σ and K_Y ∪ σ for every σ ∈ Σ_W stays within budget once the gain is at least C(|W|, 2), and it respects isomorphism, since K_X ∪ σ ≅ K_Y ∪ σ′ when σ ≅ σ′. The complex is then two cones over Σ_W glued along Σ_W, which is contractible, so χ = 1.
   - In a balanced two-part witness |W| = r − a, which is at least 2 unless a and r are adjacent prime powers.

**The adjacent case, worked.** At n = 33 = 16 + 17:
- **The forcing group** is AGL(1, 16) × AGL(1, 17). It is Oliver: P = 2⁴, G₁/P = C₁₅ × ℤ/17 is cyclic, and the top is C₁₆, so q = 2. Its orbitals have 120, 136 and 272 edges, so it forces K₁₆ at B ≤ 135.
- **The overload group** is AGL(1, 16) acting diagonally on two 16-sets and fixing the last point.
- **Result.** M\*_OCR(33) ≥ 136. But μ\*(33) = 3·C(11, 2) = 165, so this gives nothing new.

The other adjacent pairs (31, 32) and (127, 128) fail the Oliver condition for the forcing group, since (ℤ/31)² or (ℤ/127)² would sit in G₁/P.

**What could go further.** The cone lemma binds any certificate whose contradiction uses only forced-in faces. Going past it needs **exclusion forcing**: a group whose condition fails when a small orbital is in P, so that a knob is forced out rather than left optional. At 2p, going past p² needs groups with no 2p-cycle, since Sub(K_{p,p}) passes every group that has one at exactly p² (§7.5, `TwoPKppGen.kpp_general`). 
**Anatomy of the cores** (`core_anatomy.py`; `outputs/core_anatomy6.txt`, `outputs/core_anatomy10.txt`). The script takes the minimal infeasible core at B and reads it with each group in turn as the last group. For each of that group's classes, it asks whether the other core groups force the class in, force it out, or leave it free, testing x = 1 and x = 0 separately. It then reports what that group's own condition needs before it fails.
- **n = 6, B = 8** (core of orders 2, 9, 12):
  - With the order-2 group last, the forced-in classes alone make its condition infeasible. That is overload with no exclusion, above the N-level cap, through isomorphism-closure.
  - With the order-9 or order-12 group last, the contradiction needs an exclusion. For the order-12 group, its only small class, 3K₂, is forced *out* by the other two groups.
- **n = 10, B = 21** (the seven groups of §5):
  - **No reading is overload by forced-in classes alone.**
  - With the groups of orders 20, 25, 36 or 192 last, the contradiction needs exclusions, and is reached once the forced-out classes are imposed. With the order-25 group, nothing is forced in at all: one 20-edge class is forced out, and its condition then fails.
  - With each of the three order-12 groups last, per-class entailments do not suffice; the contradiction is joint.

- **n = 12, B = 28** (`outputs/core_anatomy12.txt`). The minimal core has five groups, of orders 12, 24, 27, 48 and 72.
  - With the order-48 or order-72 group last, the forced-in classes alone overload it. The order-72 group has orbitals of 12, 18 and 36 edges. The 12-edge and 18-edge classes are forced in, and 12 + 18 = 30 > B, so its complex is two isolated points and χ = 2. This is the one-step template, with f = 18 and s = 12.
  - With the groups of orders 12, 24 or 27 last, the contradiction needs exclusions.

So the gains past the template at n = 6 and 10 come from **exclusion forcing and joint reasoning**, which the cone lemma does not cover. At n = 12 the template itself carries the core, through the order-72 group.

### 7.9 The bisection threshold n²/4

**The pattern.** At even n, every forcing lower bound so far stops at n²/4 = (n/2)², the size of K_{n/2,n/2}. That is the largest bipartite graph on n vertices, and it is C(n, 2)/2 + n/4: just above half the pairs.

| n | n²/4 | where the forcing method stops |
|---|---|---|
| 6 | 9 | M\*_OCR(6) = 9 exactly (§4) |
| 2p, p ≡ 3 (mod 4) | p² | ≥ p², and the cyclic star's value is exactly p² (§7.5, `TwoPKppGen`) |
| 12 | 36 | infeasible through B = 35, feasible at 36 (§6) |
| 14 | 49 | infeasible at 48, feasible at 49 (§6, §7.3) |
| 10 | 25 | infeasible at 21, feasible at 22 (§5) |
| 18 | 81 | infeasible at 80, feasible at 81 (transitive groups and two-part products; see below) |
| 26 | 169 | transitive groups and bisection products only: feasible already at μ\* = 156 |

n = 10 is the exception: there the method stops below n²/4. It is also the one even case here with p ≡ 1 (mod 4), where §7.8 shows the 2p mechanism breaks.

**What lets n = 10 escape** (`solution_named.py`; `outputs/solution_named10.txt`). At B = 22 the system's solution contains 2K₅, K₅,₅ minus a matching, 5K₂ and the **Petersen graph**. The Petersen graph is exactly a Paley half of 2K₅ (a 5-cycle in one class and a pentagram in the other) plus the perfect matching between the classes: the A₊ ∪ M of §7.8, with 15 edges. Forbidding the Petersen graph makes the system infeasible at 22. So every solution uses it, and it is the knob that rescues the would-be overload group of §7.8. Pushing n = 10 to 25 would need groups whose conditions force the Petersen graph out below 25. None in the CAP-500 battery do.
- **The targeted search** (`petersen_groups.py`). 17 Oliver classes of S₁₀ have a labelled Petersen graph as a union of orbitals. The battery holds 7 of them. Adding the 6 others with at most 25,000 small invariant graphs leaves the system **feasible at 23 and 24**, and the solution still contains the Petersen graph. The Petersen-invariant classes not tested are the trivial group, the two order-2 classes and one order-4 class, whose small invariant graphs number 8·10⁴ to 10⁸.
- **So a Petersen exclusion,** if there is one, has to come from the global χ (the trivial group), from the order-2 or order-4 classes left out, or from a chain through groups that do not fix any Petersen graph.
- **The solver's solution fails as a property** (`verify_property.py`; `outputs/verify_candidate10.txt`). Take the down-closure of its 49 maximal classes (at most 22 edges, Petersen graph included): 56,174 isomorphism classes.
  - Its global χ is 45,856,441, not 1.
  - Of the other 1,293 Oliver classes, 226 fail and 7 were too large to test. The failures run from order 2 to order 96; most have many small orbitals, which is what the CAP filter keeps out of the battery.
  - **How far each failure is from 1.** Let W = [N(H) : H]. If every subgroup strictly above H has mark 1, Burnside-ring integrality forces χ(Δ^H) ≡ 1 (mod W). For the trivial group W = 10!, since the element with marks (χ − 1, 0, …, 0) is (χ − 1)/n! times the free orbit. So gcd(χ − 1, W) measures how much of the forced residue is already in place, and W/gcd measures what is left.
    - **Globally**, χ − 1 = 2³·3²·5·7·31·587. That gives gcd = 2,520 = lcm(1, …, 10): χ ≡ 1 modulo every prime power up to 10, and W/gcd = 1,440.
    - **At the 226 failures**, W/gcd is 1 in 49 cases (χ ≡ 1 mod W, wrong only in the exact value), 2 in 63, 4 in 58, and at most 48 everywhere.
    - **By order:** the 2-groups of orders 16 and 32 are mostly at W/gcd = 1, and order 8 has a median of 2. Orders 12 and 24 are the farthest: none at W/gcd = 1, medians 8 and 4.
  - So the candidate is close residue-wise almost everywhere, and wrong mostly in exact values.
  - So the battery's solutions are far from resistant properties. Feasibility at 22–24 says nothing about M\*_OCR(10), and the question of whether the Petersen graph can sit in a resistant property with e_max < 25 is still open. The verifier's global χ matches brute force at n = 6 on Sub(K₃,₃) (−35).

**n = 18 and n = 26: is n = 10 a p ≡ 1 (mod 4) phenomenon?** (`outputs/forcing18.txt`, `outputs/forcing26.txt`.) Both are 2m with m ≡ 1 (mod 4).
- **n = 18 (m = 9) reaches n²/4.** With the 391 soluble transitive Oliver groups and 8,978 two-part products (3,278 within CAP 100), the system is infeasible at 72 (= μ\*), 73, 76, 78 and 80, and feasible at 81. Transitive groups plus bisection products alone (640 groups) already give infeasible at 80.
- **The n = 18 core at 80 has five groups.**
  - order 162 with orbitals 18, 18, 18, 18 and 81 (a bisection group: K₉,₉, and each half-clique split in two);
  - order 576 with orbitals 9, 36, 36, 36 and 36 (both half-cliques K₉ as single orbitals, the 9-edge matching, and the rest of the cross pairs in two halves);
  - and groups of orders 54, 72 and 162.

  So the bisection mechanism of n = 12 carries over.
- **The order-576 group shows what is available at 9 = 3² and not at 5.** It is 2-transitive on each half, which at 9 = 3² the semilinear group allows even though 9 ≡ 1 (mod 4) (compare `chiral-graph-properties.md` Theorem 2′). It does not by itself explain the bound. The 2p proof needs the two half-cliques as *one* orbital of an overload group, and at c = 9 no group of the U₁ type has that: A splits into four (`two_c_groups.g`).
- **The anatomy of the n = 18 core** (`core_anatomy.py` on transitive groups plus bisection products; `outputs/core_anatomy18.txt`). The core at 80 has five groups, all transitive. Their orbitals use the 3 × 3 structure of each half.
  - **Order 54** has orbitals: the matching M (9 edges), 3C₆ (18), 6K₃ (18), 2K₃,₃,₃ (54), and a bipartite 54-edge graph. **Its forced-in classes alone overload it**, with no exclusion needed.
  - **Order 72** has M, two Paley halves of 2K₉ (36 each, each the 3 × 3 rook graph on both halves), and K₉,₉ − M (72). This is the U₁-type group at c = 9, with A split as at p ≡ 1 (mod 4). Read last, it needs one 72-edge class forced out.
  - **The two groups of order 162** have orbitals 6K₃, 27, 54, 54, and 6K₃ with three 2C₉ and K₉,₉ (a bisection group). Both need exclusions.
  - **Order 1728, read mod 3,** has orbitals M, 3·K₂,₂,₂ (36) and 108. Read last, it needs M, the 36-edge class and the 45-edge class all forced out.
  - With the full list (transitive groups and all two-part products), the order-1728 group is replaced by one of order 576 with orbitals 9, 36, 36, 36, 36.
- **Reading.** At n = 18 the mechanism is not the 2p one. It is a pure overload of the order-54 group by the triangle and 6-cycle classes inside the 3 × 3 halves, together with exclusions from the Paley-split group and the bisection groups. Whether the same roles exist at c = 49 is tested in the next item, with groups built by hand.
- **The field family reproduces n = 18 and fails at n = 98** (`field_family.g`, `forcing_big.py`, `outputs/forcing_field.txt`). The family acts on {0, 1} × F_q with q = p². From H among C_p², the Heisenberg group (translations and one shear), AGL(1, q), AΓL(1, q) and their 2-part versions C_p² : (Sylow 2 of F_q^×) [· Frobenius], it takes H × C₂ (diagonal, with the half swap), H ≀ C₂ on the two halves, and 2^k : H for the H-submodules of F₂^q, with and without the half swap.
  - *n = 18 (p = 3), 84 groups:* infeasible at 80, feasible at 81, so the family alone gives M\*_OCR(18) ≥ 81. `forcing10.py` on the same list agrees. The earlier affine-cyclic family over ℤ/2c and ℤ/c (30 groups) was feasible at 80.
  - *Minimal core at 80:* five groups (within a 6-group pool). They are Heis × C₂ (order 54), 2² : Heis (108, read mod 3), 2⁶ : Heis (1728, which is T(18,334), read mod 3), AGL(1, 9) ≀ C₂ (10,368, read mod 2) and AΓL(1, 9) × C₂ (288, read mod 2). So the n = 18 core groups are field-and-Heisenberg groups, not ℤ/9 groups.
  - *n = 98 (p = 7), 72 groups:* feasible at 2400 and at 2401, with CAP 100,000 (two groups over), 595 classes at 2400. Embedding search was capped at 0, 300 and 2,000 steps (`embw.c`); 2,000 steps instead of 300 added only 23 relations. At n = 18, 50 steps already suffice. Feasible proves nothing, so 98 stays open, but the direct analogue of the 18 core does not certify 2401.
  - *What changes from p = 3 to p = 7.* AGL(1, 49) ≀ C₂ and AΓL(1, 49) ≀ C₂ are not Oliver groups, since F₄₉^× = C₄₈ is not a 2-group, while F₉^× = C₈ is. Their 2-part replacements are smaller. Also, 2 has order 2 mod 3 but order 3 mod 7, so F₂^{p²} as a Heisenberg module has irreducible pieces of dimension 2 at p = 3 and 3 at p = 7, and the 2² : Heis role has no exact analogue. Both are arithmetic coincidences of 9 = 3²: p² − 1 = (p − 1)(p + 1) is a power of 2 only for p = 3. **So the n = 18 result may be special to 9, and no theorem for c = p^{2b} is claimed.**
- **Controls at 34, 50 and 98** (`outputs/forcing_field.txt`; μ\* from `outputs/mu_table_exact.csv`: 272, 600 and 2352). None of the lists gets above μ\*, whereas at 18 even the 84-group field family alone reaches n²/4.
  - *n = 98:* the field family is feasible already at μ\* = 2352.
  - *n = 50 (25 = 5², 5 ≡ 1 (mod 4)):* the field family (24 groups) is feasible at 600, 624 and 625; adding 1,924 bisection products (a partial `RunBisect(50)`) is still feasible at 600.
  - *n = 34 (17 a Fermat prime, so AGL(1, 17) ≀ C₂ is Oliver, read mod 2):* transitive groups plus bisection products (92 groups, the list that gives 80 at n = 18) are feasible at 272 with CAP 1,100 and 20,000, and at 288. So "q − 1 a power of 2" is not enough by itself: 34 behaves like 26 and 10, not like 18.
  - These are restricted lists, and feasible proves nothing. But the contrast is with lists of the same kind that succeed at 18.
- **Both half-cliques as one orbital is not the gate** (`swap_2hom_survey.g`, `outputs/swap_2hom_survey.txt`). Count the Oliver groups that swap the halves and whose half-stabiliser is 2-homogeneous on a half, so that 2K_m is a single orbital. Inside H ≀ C₂, for H a 2-homogeneous subgroup of AGL(2, p), there are 160 such classes at p = 3 and 123 at p = 5 (the p = 5 run reached 6 of 9 H; p = 7 was stopped for time). So at n = 50 the 2K₂₅-pivot groups exist, and the bound still stalls on the lists tried.
- **The n = 18 field core, read** (`core_anatomy.py`, `outputs/core_anatomy18_field.txt`, B = 80).
  - AGL(1, 9) ≀ C₂ has orbitals 2K₉ (72) and K₉,₉ (81). Below 81 its only class is 2K₉, so the mod-2 reading forces 2K₉ into the property by itself.
  - Heis × C₂ (order 54, exact) is then overloaded by forced-in classes alone, as the order-54 group was in the transitive core (§7.9 above).
  - The other three groups need exclusions; the hand proof below derives them.
- **Hand proof that M\*_OCR(18) ≥ 81** from the five-group field core. Every graph fact used is checked by `check_proof18.py` (`outputs/check_proof18.txt`).
  - *Setup.* Let P be an OCR property of graphs on 18 vertices all of whose minimal members have at least 81 edges, so every graph with at most 80 edges lies in P or not according to the five Oliver conditions below (χ summed over invariant graphs with at most 80 edges, each up to isomorphism; write [Γ] for 1 if Γ ∈ P, else 0). The halves are the two 9-sets; M is the vertical perfect matching (9 edges); T = 6K₃ (triangles inside the halves, 18 edges); Z = 3C₆ (crossing, 18 edges); Y = the crossing 6-regular orbital (54 edges); and K = 2K₃,₃,₃ (54 edges, inside the halves). Then K + T = 2K₉, T + Z = 3K₂,₂,₂ (octahedra), T + M + Z = 3K₆, and Y + Z = K₉,₉ minus a perfect matching.
  - *Step 1 (2⁶ : Heis, order 1728, read mod 3).* Its classes below 81 are 3K₂,₂,₂ (sign +), M (+) and 3K₆ (−), so [3K₂,₂,₂] + [M] − [3K₆] ≡ 1 (mod 3). Both 3K₂,₂,₂ and 3K₆ contain a perfect matching, so if M ∉ P all three terms vanish. Hence **M ∈ P**, and then [3K₂,₂,₂] = [3K₆].
  - *Step 2 (AGL(1, 9) ≀ C₂, read mod 2).* Its only class below 81 is 2K₉, so **2K₉ ∈ P**, and so are its subgraphs K and T.
  - *Step 3 (AΓL(1, 9) × C₂, read mod 2).* Its classes are 2K₉, M and K₉,₉ − M, each with sign +, so the sum is odd only if **K₉,₉ − M ∈ P**. Its subgraphs are then in P: Y and Z (literally), and Y + M and M + Z (each is a regular bipartite graph across the halves whose complement in K₉,₉ has a perfect matching, which can be moved onto the removed one).
  - *Step 4 (2² : Heis, order 108, read mod 3).* Its classes are T, M, Z (+), T + M, T + Z, M + Z (−) and T + M + Z (+). With T, M, Z, M + Z ∈ P and [T + Z] = [T + M + Z] from Step 1, the sum is 2 − [T + M] ≡ 1, so **T + M ∈ P**.
  - *Step 5 (Heis × C₂, order 54, exact).* Its 15 classes below 81 are the five orbitals K, T, M, Y, Z (+), the nine unions of two with at most 80 edges (−) and T + M + Z (+). Steps 1–4 put all five orbitals in P, and five of the pairs: K + T, T + M, Y + M, M + Z and Y + Z. With [T + Z] = [T + M + Z], χ = 5 − 5 − [K + M] − [K + Z] − [T + Y] ≤ 0, but the exact reading needs χ = 1. **Contradiction.**
  - *The readings, by hand.* A group has an exact reading when G/P is cyclic for a normal p-subgroup P, and a reading mod q when G/P is a q-group (then O^q(G/O_p) is trivial, hence cyclic). Each of the five has an evident normal p-subgroup with that quotient. In Heis × C₂, P = Heis (order 27) with G/P = C₂, so the reading is exact. In 2² : Heis and 2⁶ : Heis, P is the module 2² or 2⁶ with G/P = Heis, of order 27, so mod 3. In AGL(1, 9) ≀ C₂, P = C₃⁴ (the translations of both halves) with G/P = C₈ ≀ C₂, of order 128, so mod 2. In AΓL(1, 9) × C₂, P = C₃² with G/P = ΓL(1, 9) × C₂, of order 32, so mod 2. `check_readings18.g` (`outputs/check_readings18.txt`) rebuilds the groups and confirms that these P are the full cores O₃, O₂, O₂, O₃, O₃ with the stated quotients. It also confirms that no other core gives a stronger reading the proof would have missed: the other cores give quotients of orders 27, 12 and 144, which are not cyclic. The 27 is Heis × C₂'s O₂ = C₂ with quotient Heis, a further mod-3 reading the proof does not use.
  - The proof uses only the five groups' readings, the class lists, and the embeddings above. Notably, it never needs AGL(1, 9) ≀ C₂ for anything except 2K₉, and Step 1 is where 9 = 3² enters: 3K₆ and the octahedra are the 6-vertex blocks of the mod-3 group 2⁶ : Heis.
- **n = 26 (m = 13, prime ≡ 1 (mod 4)) shows no gain with the thin list:** feasible at μ\* = 156 with transitive groups and bisection products (56 groups). The same thin list gives nothing at n = 10 either (`outputs/forcing10_transbisect.txt`), where the full S₁₀ table reaches 22. So n = 26 is undecided. Testing it needs the two-part products, a list of several hundred thousand groups.
- **The 2c theorem of §7.5** now proves the m = p^a case with a odd (m ≡ 3 (mod 4)). The open cases with p ≡ 3 (mod 4) are a even (m = 9, 49, …), where 18 is computed and 98 is not.
- **Conjecture, from 10, 18 and the 2p theorem.** At n = 2m the forcing bound reaches m² when the halves carry a 2-homogeneous Oliver group compatible with swapping the halves: m a prime ≡ 3 (mod 4), m composite (n = 12), or m = p^a with the semilinear rescue (n = 18). It stalls below m² when m is a prime ≡ 1 (mod 4) (n = 10; n = 26 untested).
- **The n = 10 skeleton is not a transferable template.** Its fixed groups act on point orbits 6 + 4 and 3 + 3 + 4, and its interchangeable ones on 8 + 2 and 5 + 5: additive splits particular to 10. Whatever drives 10 from 20 to 22 is tied to those splits.

**The mechanism at n = 12** (`outputs/core_anatomy12.txt`, B = 33). The minimal core has six groups, of orders 12, 18, 24, 27, 36 and 48, and every reading needs exclusions or joint reasoning.
- **The pivot is 2K₆.** This is the two disjoint 6-cliques: everything inside a bisection {X, Y} into halves of 6, with 30 edges. It appears as a 30-edge class *forced out* of P in the readings of the order-36, order-48 and order-27 groups.
- **The groups that fail are bisection groups.** The order-36 group has orbitals three matchings (6 edges each, inside the halves), 4K₃ (12) and K_{6,6} (36). So everything except K_{6,6} lies inside the halves, and together it makes up 2K₆. The order-72 group of the B = 28 core has orbitals 4K₃, 2K₃,₃ and K_{6,6}, and the same holds.
- **The contradiction.** Below 36, such a group's complex lives on its inside-the-halves orbitals. With 2K₆ forced out, it cannot contain the full simplex on them, and χ = 1 then fails. For the order-72 group this is immediate: two vertices, 4K₃ and 2K₃,₃, whose union 2K₆ is excluded, give χ = 2.
- **At B = 35 the core shifts.** Its order-36 group has orbitals 6, 6, 9, 9, 18 and 18, with no K₆,₆, so the last steps below 36 are not carried by bisection groups alone. That core has not been read group by group.
- **Why it stops at 36.** At B = 36, K_{6,6} becomes a vertex. It is isolated, since any union with it has more than 36 edges, so P gains a free ±1 and every bisection group can reach χ = 1.

**The principle (heuristic).** Let n = 2m, and call an Oliver group a *bisection group* if it preserves a bisection {X, Y} and K_{X,Y} is one of its orbitals.
- Below m², each bisection group's condition is a condition on graphs inside the two halves only. Those graphs are at most 2K_m, with m(m − 1) edges, which is under budget.
- So the forcing method can climb to m² exactly when the inside-the-halves conditions, coupled across groups, are infeasible.
- At m², every bisection group gets the free vertex K_{m,m}. Past it, the method would need groups with no bisection, whose orbitals all cross every bisection.

This predicts the method's value, not M\*_OCR itself: **the forcing lower bound at even n is at most about n²/4, and equals it when the inside-the-halves system is infeasible.**

**Stated as a family (recorded 2026-12-23).** Write **B(m)** for: *at n = 2m, the forcing system on the S_n Oliver classes is infeasible at m² − 1*, so M\*_OCR(2m) ≥ m². The data, by m:

| m | status | source |
|---|---|---|
| 3, 7, 11, 19, 23 (primes ≡ 3 mod 4) | **true**, a theorem | the 2p theorem, §7.5 |
| 6 | **true**, on the full S₁₂ list | §6; closure only, §7.1b |
| 9 | **true**, by hand proof | §7.9, `check_proof18.py` |
| 5 | **not reached by the method**: stops at 22 on the n = 10 list | §5 |
| 10 | open: 50 on a thin list | §6 |
| 13, 17, 25, 49 | open: restricted lists stay at μ\* | §7.9 controls |

So B(m) is not true for every m, as far as the method goes: m = 5 is the exception, and m = 13, 17 behave like it on restricted lists. The cases that work are prime m ≡ 3 (mod 4), m = 6 and m = 9. **The sharpest testable version is B′:** *B(m) holds whenever m is not a prime power.* The n = 12 mechanism, 2K₆ forced out because 6 is not a prime power, is the one that should transfer. The smallest new cases are m = 10, 12, 14, at n = 20, 24, 28.
- **What a test needs.** The n = 12 calibration shows that transitive groups plus all two-part products stop at 30, not 36. The B = 35 core uses transitive groups (orders 12, 24, 48), intransitive 3-groups of order 27, and two groups (orders 18 and 36) that are in the table-of-marks list but in none of the hand-built categories. So an m = 10 test needs p-subgroups and more than two-part products. S₂₀ has no table of marks, so the list would have to be built in GAP, by Sylow subgroups and three-part products. That is in `LONG_RUNS.md`.
- B′ is a statement about the method. Even if true, it gives M\*_OCR(2m) ≥ m² only for non-prime-power m, and it says nothing about the mechanism's proof, which §7.1b places in the closure column.
- At 2p with p ≡ 3 (mod 4), infeasibility comes from 2K_p being forced *in* by U₂ and then U₁ being overloaded (§7.5).
- At n = 12 it comes from 2K₆ being forced *out*, since 6 is not a prime power and no p-by-cyclic group has 2K₆ as a single orbital.

**On the upper side,** n²/4 is also where bipartite-type properties live. Sub(K_{m,m}) passes every group that has a 2p-cycle at exactly p² (§7.5). At n ≡ 2 (mod 4) every transitive group has a bipartite orbital (`orbital-evasiveness-notes.md` §7.4). So a repaired bipartite property is the natural candidate for M\*_OCR(n) ≤ n²/4 + O(n) at even n. At n ≡ 0 (mod 4) the fused groups on 2^a-blocks have no bipartite orbital, so the repair must go further there. That bipartite-type candidates would give a matching upper bound is not shown.

**Relation to the random picture** (`orbital-evasiveness-notes.md` §7.10). The density-½ there describes a *typical* monotone property, which sits on the middle layer by a Korshunov-type count. The threshold here is *extremal*: it is the max-cut value n²/4, which is ½ + O(1/n) of the pairs. The two coincide in the limit but come from different places. So the data supports "density ½, slightly above" at even n for structural reasons, max-cut, rather than probabilistic ones. Going well above ½ would need a forcing chain that defeats every bisection group, and nothing in hand points that way.

**Odd n.** The known lower bounds stay well below n²/4: 45 against 56 at n = 15, and 84 against 110 at n = 21, both from the 3p family at density about 1/3 (§7.7). Bisection groups at odd n are intransitive, with halves m and m + 1. At n = 15 the forcing system with transitive groups and two-part products stops at 45, the 3p value (§6), not at ⌊15²/4⌋ = 56. Whether the threshold ⌊n²/4⌋ is reachable at odd n is open.

### 7.10 Other ground sets: digraphs and 3-graphs

*The forcing system of §§5–6 for a general ground set (`forcing_gen.py`, `oliver_tom_action.g`).*
- **The ground set.** Pairs, **arcs** (ordered pairs of distinct points), or **triples**. The groups are the same Oliver classes of S_n, taken from the table of marks; only the action changes.
- **Isomorphism classes** are pynauty certificates: of the digraph, or of the coloured vertex–triple incidence graph.
- **Down-closure is imposed exactly.** Every isomorphism class of a subgraph of a class representative, reached by one-element deletions, gets a variable, with "in P implies child in P" per deletion.
- **Optional MAXNODES budget.** With it, links to new classes past the budget are dropped. That only weakens the system, so INFEASIBLE stays sound.
- **Validated on pairs.** At n = 6 it reproduces `forcing10.py` exactly: 49 groups and 94 or 114 classes, infeasible at 8, feasible at 9.

**Results** (`outputs/forcing_{pairs,triples,arcs}<n>.txt`). μ\* is the max–min level for that ground set: the largest least orbit over Oliver classes, computed from the same tables.

| ground set, n | coordinates | μ\* | forcing stops | groups |
|---|---|---|---|---|
| pairs, 6 | 15 | 6 | **9** (infeasible 8) | 49 of 50 |
| triples, 6 | 20 | 10 | **12** (infeasible 11) | 49 of 50 |
| triples, 7 | 35 | 14 | 14 (feasible at μ\*) | 76 of 80 |
| triples, 8 | 56 | 56 | — (AGL(1, 8) is 3-homogeneous (not 3-transitive) and Oliver) | — |
| arcs, 6 | 30 | 12 | 12 (feasible at μ\*, CAP 3000) | 44 of 50 |
| arcs, 10 | 90 | 40 | 40 (feasible at μ\*; CAP 200, MAXNODES hit) | 330 of 1,294 |
| chiral pairs, 6 | 15 | 6 | 6 (feasible at μ\*) | 19 of 19 |
| chiral pairs, 10 | 45 | 20 | 20 (feasible at μ\*; CAP 3000, MAXNODES hit) | 276 of 328 |
| chiral pairs, 12 | 66 | 18 | **30** (infeasible 29; CAP 500, MAXNODES hit) | 1,081 of 1,892 |

**What this shows.**
- **3-graphs at n = 6.** The min–max exceeds the max–min, 12 against 10, at density 0.6. The core at 11 is three small groups with exact readings, orders 8, 8 and 12, with orbits on triples of 4, 4, 4, 4, 4; 4, 4, 4, 8; and 4, 4, 6, 6. The μ\* group, of order 20 with orbits 10 and 10, is not in it. This is the first k = 3 lower bound on the min–max that exceeds μ\*_k. It is not G\*_3 of threshold-beyond-mu §8.2, which needs the global χ; the trivial group is not in these runs.
- **3-graphs at n = 7.** Forcing gives nothing above μ\* = 14, with 76 of the 80 Oliver classes present and exact down-closure. The run at 17 ran out of memory.
- **Digraphs.** At n = 6 and n = 10 the forcing stops at μ\*_dir, where undirected forcing gains 3 at n = 6 and 2 at n = 10. The n = 6 run with nearly all groups (CAP 100,000) did not finish in an hour, and the n = 10 run had its closure truncated, so "no gain" is provisional at both.
- **Chiral** (A_n-invariant; groups are the Oliver subgroups of A_n from its table of marks, and classes are A_n-classes; `CHIRAL=1`). The class key splits an S_n-class by the parity of pynauty's canonical relabelling unless some automorphism is odd. It gives 184 classes on all graphs at n = 6, equal to the Burnside count of A₆-orbits.
  - At n = 6 and 10 forcing stops at μ\*_chi.
  - At **n = 12 it reaches 30 against μ\*_chi = 18**. Since every graph property is chiral, M\*_OCR,chi ≤ M\*_OCR, and 30 ≤ 36 is consistent.
  - So the chiral min–max at n = 12 stays well above the chiral max–min, and the gain survives the loss of the odd groups.
  - **The chiral mechanism at n = 12.**
    - The core at 29 is three groups, of orders 12, 24 and 27, all of which also appear in the graph core at B = 35.
    - Forbidding 2K₆ at B = 30 makes the chiral system infeasible (`FORBID=2Km`). So every solution at 30 uses the two half-cliques, and **the chiral forcing stops at |2K₆| = 30**, where 2K₆ becomes affordable. In the graph case 2K₆ is forced *out* and the bound climbs to |K₆,₆| = 36 (§7.9).
    - The groups lost in A₁₂ fit this. Of the graph-core signatures, the order-36 bisection group (three matchings, 4K₃, K₆,₆) and the order-48 group (6, 12, 24, 24) have no Oliver class of the same signature in A₁₂. The order-72 bisection group (4K₃, 2K₃,₃, K₆,₆) and the order-18 and other order-36 groups do.
    - So, on a signature-level check, the chiral world loses two of the groups that exclude 2K₆, and with them the climb from 30 to 36. Which of them did the excluding in the graph case was not traced exactly.
- **So the forcing gain over μ\* is not uniform across ground sets.** At n = 6 it is 3 for pairs, 2 for triples and 0 for arcs (so far). Whether the bisection picture of §7.9 has an analogue here, a free vertex for groups preserving a split, has not been looked at.

**The exact system at n = 6** (`forcing_exact.py`). One variable per isomorphism class of subsets of the ground set with at most B elements, generated upward with no CAP and no closure budget. Every Oliver class is included, the trivial group as the global χ weighted by n!/|Aut|.
- **On pairs** it gives infeasible at 8 and feasible at 9, the known M\*_OCR(6) = 9, with all 50 classes (`outputs/forcing_exact_pairs6.txt`).
- **On arcs at B = 12** it has 281,624 classes and 3.1 million deletion links. CP-SAT returned UNKNOWN after 6,000 s.
- **Settled by splitting off the rigid classes** (`forcing_exact.py` with GLOBAL=mod, then FIX). A rigid class enters no fixed complex but the trivial group's, with weight ±720. So the system with the global equation weakened to "≡ 1 mod 720 over the non-rigid classes" is a relaxation, and it is feasible in about a minute. Fixing the non-rigid part of that solution and freeing the 258,705 rigid classes, the full system is feasible in seconds. **M\*_OCR on arcs at n = 6 is 12 = μ\*_dir**: the forcing gain on arcs at n = 6 is exactly 0.
  - The solution has 1,482 classes and 896,139 labelled members (`outputs/ocr_dir6_e12_solution.jsonl.gz`).
  - It was checked independently against the 50 Oliver classes of `oliver_classes_S6.txt`, with 0 failures, and its down-closure was checked on labelled sets (`ocr_verify_classes.py`, `outputs/ocr_dir6_e12_check.txt`).
  - Its complex has 𝔽₂-Betti numbers 11,612 in dimensions 5 and 6. So it is not acyclic, hence not collapsible, hence evasive.
- A CAP-20,000 probe at B = 12 was stopped for memory while the exact run was going.

**Not done.** A core analysis beyond n = 6 triples, and the chiral n = 12 core; and n = 7 triples above 14, which needs memory or a MAXNODES budget.

### 7.11 Ledger of M\*_OCR computations

*Every case computed so far, with the tier that produced it (threshold-beyond-mu §9.1). Stopped runs are kept, with what stopped them. "Restricted" is a restricted threshold certificate: infeasible proves the bound, and feasible proves nothing. "Exact" is the full system with every class and every Oliver class.*

| setting, n | coordinates | max–min (μ\* or analogue) | best lower bound on M\*_OCR | tier and group list | where it stops / upper side | cost, or what stopped it |
|---|---|---|---|---|---|---|
| graphs, 6 | 15 | 6 | **9 = M\*_OCR** | exact (`forcing_exact.py`, all 50 classes, global χ) | exact | under a second |
| graphs, 10 | 45 | 20 | 22 | restricted, S₁₀ table (CAP 500–5000) | feasible at 22–24, held by the Petersen graph (§7.9); an upper bound needs the small groups and the global χ, whose absence the failed candidate showed | seconds per budget; CAP 25,000 ran out of memory |
| graphs, 12 | 66 | 18 | **36** | restricted, S₁₂ table (CAP 500); core independently checked (`check_core.py`) | feasible at 36 | about 40 min per budget, mostly the embedding step |
| graphs, 14 | 91 | 42 | **49** | 2p theorem; restricted runs (transitive groups and two-part products) agree | feasible at 49 with CAP up to 1000; CAP 3000 did not finish in 50 min | — |
| graphs, 15 | 105 | 30 | **45** | 3p theorem; restricted runs (40 transitive groups, 2,186 products) agree | feasible at 45 (CAP 300) | CAP 1000 did not finish in 10 min |
| graphs, 20 | 190 | 40 | 50 | restricted, transitive groups and bisection products (752) | feasible at 50; thin list (the n = 12 calibration undershoots by 6–8) | seconds; a list of all two-part products was not finished |
| graphs, 18 | 153 | 72 | **81** | restricted: transitive groups and two-part products (CAP 100, EMBLIMIT 5000) | feasible at 81 = n²/4 | minutes per budget; embedding tests capped at 5,000 steps (200,000 was too slow) |
| graphs, 34 | 561 | 272 | 272 (trivial) | restricted: transitive groups and bisection products (92 groups, CAP 1,100 and 20,000) | feasible at 272; undecided | 1–2 minutes (`forcing_big.py`) |
| graphs, 50 | 1225 | 600 | 600 (trivial) | restricted: field family on {0,1} × F₂₅, plus a partial bisection list | feasible at 600; undecided | seconds; about 7 minutes with the bisection products |
| graphs, 98 | 4753 | 2352 | 2352 (trivial) | restricted: field family on {0,1} × F₄₉ (72 groups, CAP 100,000) | feasible at 2352, 2400 and 2401; undecided | 2–18 minutes per budget; embedding search capped at 2,000 steps |
| graphs, 26 | 325 | 156 | 156 (trivial) | restricted: transitive groups and bisection products only | feasible at 156; thin list, undecided | seconds |
| graphs, 2p (p ≡ 3 mod 4), 2c (c ≡ 3 mod 4 a prime power), 3p (p ≤ 59) | — | p(p − 1); c(c − 1); 3·C(p, 2) | p²; c²; μ\* + 3p | structural theorems (§7.5, including the 2c version; §7.7) | the cyclic star's value is exactly p² | — |
| digraphs, 6 | 30 | 12 | **12 = M\*_OCR** | **exact**, all 50 classes and the global χ (`forcing_exact.py` GLOBAL=mod, then FIX; §7.10) | exact; the solution is not 𝔽₂-acyclic | the direct run was UNKNOWN after 6,000 s; the split run takes about 3 minutes |
| digraphs, 10 | 90 | 40 | 40 (trivial) | restricted (CAP 200, MAXNODES hit) | feasible at 40, provisional | 74 s |
| chiral, 6 | 15 | 6 | 6 (trivial) | **exact**, all 19 A₆ classes and the global χ (`ocr_small.py`) | **M\*_OCR = 6**; all 7,894 OCR properties enumerated (`oen` §7.9) | under a minute |
| chiral, 10 | 45 | 20 | 20 (trivial) | restricted, A₁₀ table (CAP 3000, MAXNODES hit) | feasible at 20, provisional | about 3 min per budget |
| chiral, 12 | 66 | 18 | **30** | restricted, A₁₂ table (CAP 500, MAXNODES 150,000) | feasible at 30; every solution there contains 2K₆ | about 90 s per budget |
| 3-uniform, 6 | 20 | 10 | **12** | **exact**, all 50 classes and the global χ (`ocr_small.py`) | **M\*_OCR = 12** (infeasible at 11, feasible at 12) | seconds |
| chiral 3-uniform, 6 | 20 | 5 (`mu_small_settings.g`) | **8** | **exact**, all 19 A₆ classes and the global χ (`ocr_small.py`) | **M\*_OCR = 8** (infeasible at 7) | seconds |
| chiral, 5 | 10 | 5 | 5 (trivial) | **exact**, all 8 A₅ classes and the global χ (`ocr_small.py`) | **M\*_OCR = 5** (infeasible at 4; 26 OCR properties at e_max 5, 44 in all) | under a second |
| directed chiral, 5 | 20 | 10 (`mu_small_settings.g`) | 10 (trivial) | **exact**, all 8 A₅ classes and the global χ (`ocr_small.py`) | **M\*_OCR = 10** (infeasible at 6–9) | minutes |
| 3-uniform, 7 | 35 | 14 | 14 (trivial) | restricted, 76 of 80 classes, exact closure | feasible at 14 | 90 s; the run at 17 ran out of memory |
| 3-uniform, 8 | 56 | 56 | 56 = C(8, 3) | free: AGL(1, 8) is 3-homogeneous (not 3-transitive) and Oliver | — | — |

**Reading the ledger.**
- **Bold entries** are lower bounds above the max–min level.
- **"Trivial" means the bound is the max–min level itself.** Below μ\* some group's fixed complex is empty, so infeasibility there is automatic.
- **Exact values** are graphs, chiral graphs, digraphs and 3-uniform at n = 6, plus chiral and directed chiral at n = 5. Every other entry is a lower bound, plus an upper side that is either unknown or only "feasible for this restricted list".
