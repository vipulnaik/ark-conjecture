# A linear (q-analogue) ARK conjecture

Exploratory, opened 2026-12-23. Status: **formulated; smallest open case (n, q) = (4, 2) partly tested, not settled.**

## Formulation
**Convention.** Projective language throughout: a *point* of PG(n − 1, q) is a 1-dimensional subspace of F_q^n (k = 1), and a *line* is a 2-dimensional subspace (k = 2). At n = 4, q = 2 there are 16 vectors, 15 points (k = 1) and 35 lines (k = 2).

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
  - **(n, q, k) = (4, 2, 2), lines:** degree 35, group A₈. 35 = 5 · 7 is not a prime power, so Rivest–Vuillemin does not apply.
  - **A₇ on the 15 points of PG(3, 2), k = 1:** degree 15, in the open range of the repo's degree-15 work (`monotone-transitive-note.md` §6).

## What is free
- **Points level.** A Singer cycle is cyclic and regular on points. So for the full group, a nontrivial monotone invariant property has empty fixed-point set, χ = 0 ≠ 1, and is evasive. For other transitive G, the generic cases plausibly contain a transitive cyclic subgroup. This rests on the Cameron–Kantor classification, recalled from memory and not checked here. The exception worth testing is **A₇ on the 15 points of PG(3, 2)**, which has no Oliver-type subgroup transitive on the 15 points. It is not mentioned elsewhere in the repo.
- **Lines level (k = 2), n = 3.** By duality, the lines of PG(2, q) correspond to points, and the Singer cycle is transitive on them.

## What is not free
For n ≥ 4 no obvious Oliver-type subgroup is transitive on lines. In PG(3, q), the Singer group has one short orbit (a spread) and q full orbits. At (4, 2), GL(4, 2) ≅ A₈ has no element of order 35. A remark: for Γ = U ⋊ C (unitriangular Sylow p-subgroup times a cyclic torus subgroup), Γ's fixed complex lives on Schubert cells, which are indexed by the edges of K_n. So the q → 1 picture is graph ARK, but the fixed complex carries no S_n symmetry, so this is not a reduction.

## The (4, 2, 2) test (`scripts/linear_ark_42.py`; `outputs/linear_ark_42.txt`)
This is the χ-forcing system of the OCR work, for the 35 lines with GL(4, 2) built directly, with no GAP.
- **Subgroups.** The conditions are χ = 1 for H = P⟨g⟩, with g normalising P. P runs over the unipotent radicals of the 8 standard parabolics, a Sylow 3-subgroup and its order-3 subgroups, cyclic groups of order 5 and 7, and one cyclic 2-subgroup per type of element of order 2 or 4.
- **Restriction.** Only H with at most 13 orbits on lines are kept, deduplicated by a conjugacy invariant. Any subset of the conditions is a valid relaxation.
- **Closure.** Labelled containment, then exact containment added lazily until the solution is genuinely down-closed.

**Round 1: feasible, then refuted.** Under the 44 distinct conditions, a down-closed GL-invariant family survives: 121 classes in the model, largest with 14 lines, 16 maximal classes. It is saved in `outputs/linear_ark_42_P.txt`. `linear_ark_42_verify.py` checks it against all 7,299 orbit partitions of the tested H, with no orbit limit. It enumerates the family's down-closure by GL-class (313 classes, 2,177,171 configurations) and counts χ(P^H) class by class. **138 partitions violate χ = 1**; `outputs/linear_ark_42_verify.txt` has the details.
- Every H with at most 13 orbits gives χ = 1, as it must.
- The violators have 14–17, 23 and 35 orbits. H trivial gives χ(P) = −52,919.
So the family is not a candidate. The χ conditions just past the orbit cutoff are what kill it.

**Round 2: undecided.** The violators with at most 17 orbits (32 partitions, kept one per conjugacy invariant: 5) were added as conditions (`outputs/linear_ark_42_extra.txt`): 15,563 classes and 49 conditions. The lazy exact-closure loop then ran 7 rounds and added 8,087 containments, and the next CP-SAT solve stopped at its 300 s limit: UNKNOWN (`outputs/linear_ark_42_round2.txt`). So whether these conditions already force evasiveness at (4, 2, 2) is open. The loop (solve, verify, add violated H, repeat) is in `scripts/LONG_RUNS.md`.

**Next.** Run the round-2 solve without a time limit. If it is infeasible, (4, 2, 2) is proved for these subgroups. If it is feasible, verify the result and add the violators. A family that survives every tested H would call for the full 2-subgroup list, then a direct nonevasiveness test.
