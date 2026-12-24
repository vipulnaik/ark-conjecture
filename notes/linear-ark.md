# A linear (q-analogue) ARK conjecture

Exploratory, opened 2026-12-23. Status: **formulated; smallest open case (n, q) = (4, 2) partly tested, not settled.**

## Formulation
Let V = F_q^n. The analogue of a graph on n vertices is a set of lines of PG(n − 1, q), that is, 2-dimensional subspaces of V. Queries ask "is this line in the configuration?", and properties are invariant under GL(n, q). There are [n choose 2]_q lines, and their orbitals are "meet in a point" and "skew": the Grassmann graph takes the place of the Johnson graph J(n, 2). The analogue of the monotone-transitive question takes a group G ≤ PΓL(n, q) transitive on the points of PG(n − 1, q), and properties of point sets.

## Relation to the weakly symmetric conjecture
Linear ARK is a **special case of the monotone transitive (weakly symmetric) conjecture**. Take the k-dimensional subspaces of V as coordinates. GL(n, q) acts transitively on them, so a GL-invariant monotone property is a monotone function invariant under a transitive group. Graph ARK is a special case in the same way, with S_n transitive on the edges of K_n.

```
            monotone transitive (weakly symmetric) conjecture
               /                                    \
   graph ARK (S_n on C(n,2) edges)    linear ARK (GL(n,q) on [n choose k]_q subspaces)
```

- **Neither child obviously implies the other.** The q → 1 remark below links them only loosely.
- **The weakly symmetric conjecture implies linear ARK at every (n, q, k).** For points (k = 1), the step is already free via the Singer cycle. For the other transitive point groups G, it implies the case left open below: A₇ on PG(3, 2).
- **Conversely, a counterexample to linear ARK is a counterexample to the weakly symmetric conjecture.**
- **The open cases here are explicit test cases for that conjecture:**
  - **(4, 2), lines:** degree 35, group A₈. 35 = 5 · 7 is not a prime power, so Rivest–Vuillemin does not apply.
  - **A₇ on PG(3, 2):** degree 15, in the open range of the repo's degree-15 work (`monotone-transitive-note.md` §6).

## What is free
- **Points level.** A Singer cycle is cyclic and regular on points. So for the full group, a nontrivial monotone invariant property has empty fixed-point set, χ = 0 ≠ 1, and is evasive. For other transitive G, the generic cases plausibly contain a transitive cyclic subgroup. This rests on the Cameron–Kantor classification, recalled from memory and not checked here. The exception worth testing is **A₇ on the 15 points of PG(3, 2)**, which has no Oliver-type subgroup transitive on the 15 points. It is not mentioned elsewhere in the repo.
- **Lines level, n = 3.** By duality, the lines of PG(2, q) correspond to points, and the Singer cycle is transitive on them.

## What is not free
For n ≥ 4 no obvious Oliver-type subgroup is transitive on lines. In PG(3, q), the Singer group has one short orbit (a spread) and q full orbits. At (4, 2), GL(4, 2) ≅ A₈ has no element of order 35. A remark: for Γ = U ⋊ C (unitriangular Sylow p-subgroup times a cyclic torus subgroup), Γ's fixed complex lives on Schubert cells, which are indexed by the edges of K_n. So the q → 1 picture is graph ARK, but the fixed complex carries no S_n symmetry, so this is not a reduction.

## The (4, 2) test (`scripts/linear_ark_42.py`; `outputs/linear_ark_42.txt`)
This is the χ-forcing system of the OCR work, for the 35 lines with GL(4, 2) built directly, with no GAP.
- **Subgroups.** The conditions are χ = 1 for H = P⟨g⟩, with g normalising P. P runs over the unipotent radicals of the 8 standard parabolics, a Sylow 3-subgroup and its order-3 subgroups, cyclic groups of order 5 and 7, and one cyclic 2-subgroup per type of element of order 2 or 4.
- **Restriction.** Only H with at most 13 orbits on lines are kept, deduplicated by a conjugacy invariant. Any subset of the conditions is a valid relaxation.
- **Closure.** Labelled containment, then exact containment added lazily until the solution is genuinely down-closed.

**Result: feasible.** Under the 44 distinct conditions, a down-closed GL-invariant family survives: 121 classes, largest with 14 lines, 16 maximal classes. It is **not** a counterexample candidate yet:
1. it has not been checked against the H with more than 13 orbits, including χ(P) = 1 for H trivial, which means counting every face of P;
2. the p-subgroup list is partial;
3. χ conditions are only necessary for nonevasiveness.

The CP-SAT solve uses 2 workers, so the surviving family can differ between runs.

The check of (1) timed out in the cloud: the DFS over faces of P runs in Python. It is in `scripts/LONG_RUNS.md`.

**Next.** First check the family against all H; that is either a quick refutation or a real candidate. Then make the run complete in P: all 2-subgroups up to conjugacy, from the Sylow 2-subgroup's subgroup lattice. If everything survives, test nonevasiveness directly.
