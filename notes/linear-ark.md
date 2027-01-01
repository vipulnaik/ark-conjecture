# A linear (q-analogue) ARK conjecture

Exploratory, opened 2026-12-23. Status: **formulated. At q = 2, k = 2: n = 3 and n = 5 are proved; n = 4, (4, 2, 2), is the smallest open case, partly tested.**

## Formulation
**Convention.** Projective language throughout: a *point* of PG(n − 1, q) is a 1-dimensional subspace of F_q^n (k = 1), and a *line* is a 2-dimensional subspace (k = 2). At n = 4, q = 2 there are 16 vectors, 15 points (k = 1) and 35 lines (k = 2).

Let V = F_q^n. The analogue of a graph on n vertices is a set of lines of PG(n − 1, q), that is, 2-dimensional subspaces of V. Queries ask "is this line in the configuration?", and properties are invariant under GL(n, q). There are [n choose 2]_q lines, and their orbitals are "meet in a point" and "skew": the Grassmann graph takes the place of the Johnson graph J(n, 2). The analogue of the monotone-transitive question takes a group G ≤ PΓL(n, q) transitive on the points of PG(n − 1, q), and properties of point sets.

## Lines of PG(3, 2) as bisections of 8 points (`scripts/linear_bisections.py`; `outputs/linear_bisections.txt`)
The 35 lines of PG(3, 2) correspond to the 35 bisections of an 8-set (unordered splits into two 4-sets), compatibly with GL(4, 2) ≅ A₈. *Check.* The skew-lines graph on lines and the graph on bisections where {A, B} ~ {C, D} when |A ∩ C| is odd are isomorphic: both are 16-regular on 35 vertices. nauty gives both automorphism groups order 40,320. The second contains S₈, so equals it. The first contains GL(4, 2) together with a polarity (which preserves skewness), so equals GL(4, 2):2. So S₈ acting on bisections is GL(4, 2):2 acting on lines, and its index-2 subgroup A₈ is GL(4, 2).
- **So linear ARK at (4, 2, 2) is equivalent to:** every nontrivial monotone A₈-invariant property of sets of bisections of 8 points is evasive.
- **Its S₈-invariant sub-case** (bisection properties of 8 points, or equivalently polarity-invariant line properties) is weaker, because odd permutations give extra χ-conditions. It is not free: 35 = 5 · 7, and no subgroup of S₈ with a normal p-subgroup and cyclic quotient has order divisible by 35, so none is transitive. Undecided. Adding the S₈ ∖ A₈ subgroups to the χ-forcing system is a cheap side test.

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
  - **(n, q, k) = (4, 2, 2), lines:** the smallest open case. Degree 35, group A₈. 35 = 5 · 7 is not a prime power, so Rivest–Vuillemin does not apply.
  - **A₇ on the 15 points of PG(3, 2), k = 1:** degree 15, in the open range of the repo's degree-15 work (`monotone-transitive-note.md` §6).

## What is free
- **Points level.** A Singer cycle is cyclic and regular on points. So for the full group, a nontrivial monotone invariant property has empty fixed-point set, χ = 0 ≠ 1, and is evasive. For other transitive G, the generic cases plausibly contain a transitive cyclic subgroup. This rests on the Cameron–Kantor classification, recalled from memory and not checked here. The exception worth testing is **A₇ on the 15 points of PG(3, 2)**, which has no Oliver-type subgroup transitive on the 15 points. It is not mentioned elsewhere in the repo.
- **Lines level (k = 2), n = 3.** By duality, the lines of PG(2, q) correspond to points, and the Singer cycle is transitive on them.
- **Lines level, (n, q) = (5, 2): proved** (`linear_mu.py`). The Singer normaliser 31:5 ≤ GL(5, 2) has a normal 31-subgroup with cyclic quotient, and it is **transitive on the 155 lines** of PG(4, 2). For a nontrivial monotone invariant property, its fixed subcomplex is therefore empty, χ = 0 ≠ 1, so the property is evasive. The counting behind it: |ΓL(1, 2ⁿ)| = n(2ⁿ − 1) projectively, against N = (2ⁿ − 1)(2ⁿ⁻¹ − 1)/3, and these are equal only at n = 5.

## A μ\* analogue (`scripts/linear_mu.py`; `outputs/linear_mu.txt`)
Define **μ\*_lin(n, q, k)** as the largest smallest orbit on k-dimensional subspaces of any H ≤ GL(n, q) with a normal p-subgroup and cyclic quotient. Any nontrivial monotone invariant property all of whose members are smaller is evasive, exactly as with μ\*.
- **k = 1:** μ\*_lin = N for every n and q (Singer). This is the analogue of n a prime power for graphs, but here it holds for every n.
- **(4, 2, 2), exact over every such H:** μ\*_lin = 7 of 35, an exponent log μ\*/log N of 0.547. The best H has a normal 2-subgroup of order 8 and orbits 7 + 28. The Singer cycle alone gives only 5, from the spread orbit.
- **Inside ΓL(1, 2ⁿ), n = 3–9** (a lower bound; best of the Sylow-r-of-Singer extensions and the cyclic subgroups):

| n | N | best smallest orbit | log/log | |
|---|---|---|---|---|
| 3 | 7 | 7 | 1 | transitive |
| 4 | 35 | 5 | 0.45 | |
| 5 | 155 | 155 | 1 | transitive, 31:5 |
| 6 | 651 | 21 | 0.47 | |
| 7 | 2,667 | 889 | 0.86 | 127:7, three regular orbits |
| 8 | 10,795 | 85 | 0.48 | |
| 9 | 43,435 | 511 | 0.58 | |

- **The reading.** Within this family, a semiregular Singer extension gives density 3n/(2ⁿ⁻¹ − 1), so the density goes to 0 exponentially. The exponent tends to 1/2 when the Singer extension carries the bound, and is at most about 1/2 when only a Singer orbit or spread does. n = 3, 5, 7 are small-n exceptions. This supports, but does not prove, the heuristic below: no H of the right form has all orbits beyond N^{1/2 + o(1)}.
- **The heuristic.** A defining-characteristic P fixes a line, since N ≡ 1 (mod q), so the smallest orbit is at most the cyclic part's orbit, at most q^n. A cross-characteristic P lies in a torus normaliser of order about q^{n + o(n)}. Either way, every orbit looks capped at about N^{1/2 + o(1)}. Unverified loophole: a cross-characteristic P of order about q^n normalised by a cyclic group of order about q^n.
- **Comparison.** For k-uniform set ARK, μ\* ≈ n² against N ≈ n^k, an exponent of about 2/k, with constant density at k = 2. Here the heuristic exponent is about 1/k (at k = 2, about 1/2). The graph case has a second ingredient, block decompositions with 2-transitive AGL pieces, and the linear side seems to have only the Singer-type one. So the Smith-theory method alone probably gives a polynomial-exponent bound for linear ARK, not constant density, and the χ-forcing layers matter relatively more.

## Exponent constants (`orbital-evasiveness-notes.md` §12.1)
In that section's vocabulary, with N the number of k-subspaces:
- **AL-exp ≥ 1/k, unconditionally, at q = 2.** A k-subspace's stabiliser in the Singer cycle is the multiplicative group of a subfield GF(2^d), with d | gcd(n, k). So every Singer orbit has at least (2ⁿ − 1)/(2^d − 1) members, and log/log of that tends to n/(k(n − k)) → 1/k.
- **At k = 2, AL-exp = AA-exp = 1/2 if the cross-characteristic lemma holds.** The normal-2-subgroup lemma and the cyclic case already cap those groups at 2ⁿ − 1.
- The coefficient constants are 0. Points, k = 1, have every constant equal to 1.

## The `threshold-beyond-mu.md` ladder for linear ARK
Here G = GL(n, q) acts on the N = [n choose k]_q subspaces of dimension k, and e_max(P) is the largest number of subspaces in a member of P. The ladder of `threshold-beyond-mu.md` §1.8, from μ\* through μ\*_N, μ\*_N\*, μ\*_iso, μ\*_χ and M\*_OCR to M\*_NE, with G\* below μ\*_N\*, is defined for any (N, G), so it transfers unchanged. The rungs built on a vertex set do not have an obvious analogue: M\*_vtOR, μ\*_cyc, U(n), ν\*, the fixed-point-free parts and the biclique quantities. Points of PG(n − 1, q) could play that role, but none of them has been defined here.

**Duality.** k and n − k give equivalent actions, so (n, k) and (n, n − k) have identical ladders. k = 1 and k = n − 1 are the point case, and k = n − 2 is the line case.

**Collapse.** If μ\* = N, every rung equals N, as at prime powers for graphs. That happens for:
- every n and q at k = 1 and k = n − 1 (Singer);
- (n, k) = (3, 2), every q (duality);
- (n, q, k) = (5, 2, 2) and (5, 2, 3) (31:5).

**Known values at q = 2, k = 2:**

| rung | (4, 2, 2), N = 35 | n = 6, 7, 8, 9 (N = 651, 2667, 10795, 43435) |
|---|---|---|
| μ\* | **7**, exact over all subgroups of the right form | ≥ 21, 889, 85, 511 (ΓL(1) family only) |
| μ\*_N, μ\*_N\*, μ\*_iso | **7**, squeezed between μ\* and μ\*_χ | not computed |
| G\* (χ(Δ_P) = 1 alone) | **7** | not computed |
| μ\*_χ | **7** over the tested subgroups | not computed |
| M\*_OCR | ≥ 7. The runs ask whether it is 35, with no budget. Round 1's family was refuted and round 2 is undecided (UNKNOWN at 300 s) | not computed |
| M\*_NE | open: = 35 iff linear ARK holds at (4, 2, 2) | open |

**k = 3, new from n = 6:**
- (6, 2, 3): μ\* ≥ 9 of 1,395, with exponent 0.30. Singer's short orbits come from the GF(8)-structure.
- (7, 2, 3) ≅ (7, 2, 4): μ\* ≥ 127 of 11,811, with exponent 0.52.

These are lower bounds from the ΓL(1) family only (`linear_mu.py` part C), and nothing above μ\* has been computed. Within that family, a semiregular Singer orbit gives exponent n/(k(n − k)), which tends to 1/k. That matches the heuristic above.

**G\* and μ\*_χ at (4, 2, 2)** (`scripts/linear_ark_42_ladder.py`; `outputs/linear_ark_42_ladder.txt`). GL-classes of configurations are enumerated level by level up to 9 lines: 1, 2, 6, 18, 51, 165, 517, 1,522 and 4,158 classes. Closure is exact, from a class to the class of its representative minus each line.
- **G\* = 7.** No invariant down-closed family with at most 6 lines has χ(Δ_P) = 1; one with 7 lines does.
- **μ\*_χ = 7 over the tested subgroups.** These are the p-subgroups of `linear_ark_42.py` extended by normalising elements, as 7,299 orbit partitions, kept one per conjugacy invariant: 56. Every one of the 56 is decided exactly, and the thresholds are 1 (20 subgroups), 2 (10), 3 (13), 4 (2), 5 (4) and 7 (7). The maximum, 7, is attained by the μ\*-optimal H (orbits 7 + 28) and by six others. *Caveat:* the tested list is the structured one, not the full list of p-subgroups used for μ\* in `linear_mu.py`, and the deduplication can merge non-conjugate subgroups. So 7 is a lower bound on μ\*_χ in principle. Since μ\*_χ ≥ μ\* = 7, it is exact unless some untested subgroup needs more.

**Reading.** At (4, 2, 2) the ladder is flat at 7 from μ\* through μ\*_χ; the per-group rungs add nothing. Any gap above 7 opens only at M\*_OCR, where the groups' conditions combine. That is the graph pattern at n = 6 and 10, where μ\*_χ = μ\* and M\*_OCR is the first rung to move (`threshold-beyond-mu.md` §1.8). Budgeted M\*_OCR at (4, 2, 2) is the natural next computation: the existing χ-forcing system with e_max ≤ B, at B = 7, 8, …

## Separation of the cyclic rung from μ\*: a conditional argument (`scripts/linear_device.py`; `outputs/linear_device.txt`)
The graph case knew μ\*_cyc separates from μ\* before finding n = 56 (`threshold-beyond-mu.md` §§3–4). This section gives the linear analogue at q = 2, k = 2. Its number theory is the same kind of hypothesis, and it has one group-theoretic gap.

**The device, linear version.** Write m = 2ⁿ − 1. The Singer group C_m has orbits of size m on lines (for even n, also one short spread orbit). Frobenius x ↦ x² normalises it and preserves every GL-invariant property. So Frobenius permutes the fixed complex of C_m, playing the role of `threshold-beyond-mu.md` §3's multiplier on a foreign block. For prime n ≥ 5, 2 has order n modulo every prime divisor of m. So every ⟨2⟩-orbit on the nonzero residues has size n. A Singer orbit of lines is labelled by a six-element set of differences, so Frobenius fixes one only if n | 6: **for prime n ≥ 5, Frobenius has no fixed Singer orbit, and all its cycles have length n.** Below a budget of nm, a Frobenius-fixed face must be a union of whole cycles, so it has at least nm lines. Every other face lies in an orbit of size n, so χ ≡ 0 (mod n) ≠ 1. **So the Singer group is credited at nm**, the value its Frobenius extension would have if that extension qualified. Like §3's Proposition, this uses the true fixed complex. Frobenius normalises the Singer group, so the credit sits at the normaliser level, and plausibly at the cyclic rung.

**When it matters.** The extension C_m ⋊ C_n qualifies, with a normal p-subgroup and cyclic quotient, only if m is a prime power, i.e. a Mersenne prime. Then μ\* already sees nm and the device adds nothing, as at n = 5 and 7. **So separation is expected exactly at prime n with 2ⁿ − 1 composite: n = 11, 23, 29, 37, 41, 43, 47, …**

**Computed** (n = 5–11):

| n | Singer orbits | Frobenius cycles | device |
|---|---|---|---|
| 5 | 5 × 31 | one 5-cycle | 155 (but 31 is prime: the extension already counts) |
| 6 | 21 + 10 × 63 | lengths 1, 1, 3, 6 | fails (fixed orbits) |
| 7 | 21 × 127 | three 7-cycles | 889 (127 prime: already counts) |
| 8 | 85 + 42 × 255 | lengths 1, 2, 4, 4, 8 × 4 | fails |
| 9 | 85 × 511 | lengths 1, 3, 9 × 9 | fails (a fixed orbit) |
| 10 | 341 + 170 × 1023 | lengths 1, 5 × 4, 10 × 15 | fails |
| **11** | 341 × 2047 | **31 cycles, all of length 11** | **22,517 = 11 · 2047** |

Composite n each have a fixed Singer orbit, so the device needs prime n, as predicted.

**n = 11 within ΓL(1, 2¹¹).** 2047 = 23 · 89, and 2 has order 11 modulo both 23 and 89. A subgroup of ΓL(1) with a normal p-subgroup and cyclic quotient has P = C₂₃ or C₈₉, or trivial. Frobenius acts non-trivially on the complementary Singer factor, so the cyclic quotient has order at most 89 or 23, and |H| ≤ 2047. So **within ΓL(1), the μ\* bound at n = 11 is exactly 2047 = m, and the device gives 22,517**, an elevenfold gap. Separation at n = 11 then needs only that no subgroup outside ΓL(1) reaches 22,517.

**The three ingredients, as in the graph argument:**
1. **Lower bound on the cyclic rung:** the device, nm at prime n with m composite. Proved above.
2. **Infinitely many such n: conditional on the linear case of Bateman–Horn (Dickson's conjecture).** If p ≡ 3 (mod 4), p > 3 and 2p + 1 is prime, then 2p + 1 properly divides 2ᵖ − 1. Writing p = 4t + 3, that asks for 4t + 3 and 8t + 7 to be prime together. The pair is admissible (both forms odd; modulo 3 the product is nonzero at t = 2), so Bateman–Horn predicts about C x/log² x such t up to x. Up to 200, the exponents of this kind are 11, 23, 83, 131, 179, 191. The other composite Mersenne exponents (29, 37, 41, …) count too but need no hypothesis individually. Unconditionally, infinitely many prime p with 2ᵖ − 1 composite is, as far as recalled here, not known. Unlike graphs, the set is a subset of the primes, so the statement is "infinitely many n", not positive density.
3. **Upper bound on μ\*_lin: half proved.**
   - **Lemma (normal 2-subgroup).** If H has a nontrivial normal 2-subgroup P with cyclic quotient, or H is cyclic, then H has an orbit on lines of size at most 2ⁿ − 1. *Proof.* N is odd, so P fixes a line, and the set of P-fixed lines is H-invariant. On it, H acts through the cyclic quotient ⟨gP⟩, so the orbit of a P-fixed line has size at most the order of g. That is at most 2ⁿ − 1, the largest element order in GL(n, 2) (recalled; attained by a Singer cycle). The cyclic case is the same with P trivial. ∎ *So no such group can stop the device.*
   - **Missing lemma (cross characteristic).** Every H with a normal p-subgroup P of odd order p^a > 1 and cyclic quotient has an orbit on lines of size below n(2ⁿ − 1). Counting does not give it: a Sylow 3-subgroup of GL(n, 2) has order about 3^{3n/4} ≈ 2^{1.19n}. A natural attack is Aschbacher-style. P has odd order, so V is completely reducible under it. If P has a 2-dimensional invariant subspace, the lemma above applies verbatim. Otherwise lines inside or across homogeneous components should give short orbits, the analogue of "an orbital inside a block" for graphs. Open.

**Statement, conditional:** assuming Dickson's conjecture for (4t + 3, 8t + 7) and the cross-characteristic lemma, the linear cyclic rung exceeds μ\*_lin(n, 2, 2) at infinitely many prime n, first at n = 11.

## What is not free
For n = 4 and n ≥ 6 no Oliver-type subgroup is transitive on lines, as far as computed: (4, 2) exactly, n = 6–9 within ΓL(1). In PG(3, q), the Singer group has one short orbit (a spread) and q full orbits. At (4, 2), GL(4, 2) ≅ A₈ has no element of order 35. A remark: for Γ = U ⋊ C (unitriangular Sylow p-subgroup times a cyclic torus subgroup), Γ's fixed complex lives on Schubert cells, which are indexed by the edges of K_n. So the q → 1 picture is graph ARK, but the fixed complex carries no S_n symmetry, so this is not a reduction.

## The (4, 2, 2) test (`scripts/linear_ark_42.py`; `outputs/linear_ark_42.txt`)
This is the χ-forcing system of the OCR work, for the 35 lines with GL(4, 2) built directly, with no GAP.
- **Subgroups.** The conditions are χ = 1 for H = P⟨g⟩, with g normalising P. P runs over the unipotent radicals of the 8 standard parabolics, a Sylow 3-subgroup and its order-3 subgroups, cyclic groups of order 5 and 7, and one cyclic 2-subgroup per type of element of order 2 or 4.
- **Restriction.** Only H with at most 13 orbits on lines are kept, deduplicated by a conjugacy invariant. Any subset of the conditions is a valid relaxation.
- **Closure.** Labelled containment, then exact containment added lazily until the solution is genuinely down-closed.

**Round 1: feasible, then refuted.** Under the 44 distinct conditions, a down-closed GL-invariant family survives: 121 classes in the model, largest with 14 lines, 16 maximal classes. It is saved in `outputs/linear_ark_42_P.txt`. `linear_ark_42_verify.py` checks it against all 7,299 orbit partitions of the tested H, with no orbit limit. It enumerates the family's down-closure by GL-class (313 classes, 2,177,171 configurations) and counts χ(P^H) class by class. **138 partitions violate χ = 1**; `outputs/linear_ark_42_verify.txt` has the details.
- Every H with at most 13 orbits gives χ = 1, as it must.
- The violators have 14–17, 23 and 35 orbits. H trivial gives χ(P) = −52,919.
So the family is not a candidate. The χ conditions just past the orbit cutoff are what kill it.

**Round 2: undecided.** The violators with at most 17 orbits (32 partitions, kept one per conjugacy invariant: 5) were added as conditions (`outputs/linear_ark_42_extra.txt`): 15,563 classes and 49 conditions. The lazy exact-closure loop then ran 7 rounds and added 8,087 containments, and the next CP-SAT solve stopped at its 300 s limit: UNKNOWN (`outputs/linear_ark_42_round2.txt`). **Round 2 rerun: feasible, then refuted** (`outputs/linear_ark_42_round2b.txt`). With a 2,400 s limit on 4 workers the same system solved: 8 closure rounds (560 exact containments added), then OPTIMAL. The surviving family has 304 classes in the model, largest with 14 lines, and 20 maximal classes; the smallest class outside P has 6 lines. The verifier (622 GL-classes in the down-closure, 4,953,063 configurations) finds χ = 1 for every tested H with at most 17 orbits, so **round 2's conditions do not force evasiveness**. It fails at 316 partitions, all with 21, 23 or 35 orbits (χ = −95, 97 and −10,079). So the conditions that bite now are well past the old 17-orbit cutoff.

**Round 3: set up, not run.** `linear_ark_42_verify.py` now takes `VERIFY_CUT` (default 17). At 23 it appended the 315 violators with at most 23 orbits to the extra file; after dedupe they give 51 conditions, now including 21- and 23-orbit ones. The class enumeration did not finish within about 20 minutes in the cloud and was stopped. The loop continues on the laptop (`scripts/LONG_RUNS.md`).

**Round 3, first attempt: no convergence.** 125,127 classes and 51 conditions. The lazy closure loop ran 14 rounds in about 7 hours on the laptop, alternating between near-empty and near-full families with no trend, and was stopped. The script now persists learned containments and can take an objective (`LONG_RUNS.md` item 1).

**Round 3, second attempt: FEASIBLE, near-full.** With `OBJECTIVE=max SOLVER_SECONDS=1800` the loop converged in 2 rounds (3 learned containments, then 0 violations), OPTIMAL. The surviving family has 124,863 of the 125,127 classes in the model, 29 maximal classes (`outputs/linear_ark_42_P.txt`), largest 30 lines; the smallest class not in it has 21 lines. It is exactly down-closed and satisfies all 51 conditions. That is not yet a counterexample: it must pass every tested H.

**Verifying a near-full family.** `linear_ark_42_verify.py` enumerates every configuration in P, which here is most of the 2³⁵ configurations, so it cannot run. `linear_ark_42_verify_co.py` uses the complement instead. Over all nonempty unions X of H-orbits, Σ (−1)^(#orbits(X) − 1) = 1, so χ(P^H) = 1 − Σ over the non-members. Non-members form an up-set, so they are enumerated top-down from the full set, stopping at members. Membership is exact: some GL-image of X lies inside a maximal class, memoised by canonical form.
- **Checked against the old verifier** on the round-2 family: χ = 1 at every partition with at most 13 orbits, as the old verifier found. On the round-3 family, χ from the direct sum and from the complement agree on random 13-orbit partitions. (Both use the same membership test, so this checks the identity, not the membership.) **The decisive check:** on round 2's known 21-orbit violator, the complement verifier and a direct sum over all 2²¹ unions both give **χ = −95**, the old verifier's value. So the membership test is right on a case where χ ≠ 1.
- **The round-3 family, partial.** A single-threaded cloud run processed all 6,983 partitions with at most 17 orbits plus 68 of the 210 with 21 orbits in about 2 hours, then slowed to about 40 s per partition. It printed χ values only at the end, so **its results are unknown**: it was stopped before reporting. The script now prints each violation as found and takes `JOBS`. The full check continues on the laptop (`LONG_RUNS.md` item 1).

**Round 3 refuted, at H = 1 only** (`outputs/linear_ark_42_verify_round3.txt`, laptop, 6 jobs, about 4 hours). χ(P^H) = 1 for every tested H ≠ 1: all 7,298 partitions with 2 to 23 orbits. But **χ(P) = −20,159 = 1 − |GL(4,2)|**, so P is not ℤ-acyclic, a fortiori not non-evasive.
- **The miss is exactly one regular orbit.** A free GL-orbit of configurations has no member fixed by any nontrivial H, so it is invisible to every χ(P^H) with H ≠ 1 and counts ±20,160 in χ(P). The subgroup conditions alone cannot see such orbits. That is why a family can pass all 7,298 and still fail, and it is a reason the H = 1 condition, χ(P) = 1, must be imposed explicitly.
- **Where it sits on §7.2's rungs** (`orbital-evasiveness-notes.md`).
  - χ(P) ≡ 1 modulo \|GL(4,2)\| = 20,160 = 2⁶·3²·5·7. So it is **group-order global-χ-resistant**, hence **small global-χ-resistant**, where "small" means the primes dividing \|G\|: 2, 3, 5 and 7.
  - This is forced, not a coincidence. The tested list contains the trivial group, so H = ⟨g⟩ was tested for every g ∈ GL(4,2), and χ = 1 on every nontrivial cyclic subgroup implies χ ≡ 1 (mod \|G\|) (§7.2 fact 9).
  - **Every p-by-cyclic subgroup, settled** (`scripts/linear_ark_42_pcyclic.py`; `outputs/linear_ark_42_pcyclic.txt`, `outputs/linear_ark_42_pcyclic_partitions.txt`, `outputs/linear_ark_42_pcyclic_verify.txt`).
    - *The enumeration.* Every 2-subgroup is conjugate into the unitriangular Sylow U (order 64), so all 225 subgroups of U were taken, with all 6 subgroups of the Sylow 3, and C₅, C₇. For each P, H = ⟨P, g⟩ for every g normalising P gives every p-by-cyclic subgroup: 8,511 orbit partitions of the lines. An **exact** canonical form (least sorted tuple of orbit masks over all 20,160 images) reduces them to **67 conjugacy classes**. 56 were already tested, matching the note's 56, and 11 are new, with 5 to 13 orbits.
    - *Result.* 10 of the 11 give χ = 1. One fails: **χ = 17**, at a 13-orbit partition, confirmed by a direct sum over all 2¹³ unions. It comes only from **H ≅ 2³** (elementary abelian of order 8, as P of order 4 extended by an involution), whose normaliser has order 64.
  - **So the family is not Oliver-χ-resistant, even away from the trivial group.** H is a 2-group, and its condition χ(Δ^H) = 1 is Smith's, which consumes 𝔽₂-acyclicity. So P is **not 𝔽₂-acyclic**, a second and independent refutation alongside χ(P) = −20,159.
  - **But it is nontrivial-top Oliver-χ-resistant.** By §7.2 fact 5's counting, a group with a q-top has χ ≡ χ(core) (mod q), with a p-by-cyclic core. The only p-by-cyclic classes with χ ≠ 1 are:
    - the trivial group, where χ − 1 = −20,160 is divisible by every top prime q, all of which divide 20,160;
    - H ≅ 2³, where χ − 1 = 16 and every top over it is a 2-group, since N(H) has order 64.

    So every nontrivial-top congruence holds. Vipul's guess was right.
  - **It is also χ-resistant on every nontrivial cyclic subgroup,** hence group-order global-χ-resistant (fact 9).
- **No one-step repair.** No maximal class is free (the smallest stabiliser has order 2), so removing one would disturb some χ(P^H). Of the 45 classes one line above the maximal classes, only 2 have all their facets in P, and neither is a free orbit with an odd line count, which is what adding one would need. Repairs through smaller minimal non-members, or through several changes at once, are not searched.
- **Imposing χ(P) = 1 in the solver** is not possible as things stand. Its condition loops over all 2^r unions, 2³⁵ for H = 1, and it needs variables for all GL-classes of configurations (about 1.7 million), not only the 125,127 that arise as unions of tested orbits. `linear_ark_42.py` now skips verifier conditions with more than `MAX_EXTRA_ORBITS` (default 23) orbits, with a message, so the appended H = 1 partition does not stall round 4.

**Next.** Decide how to impose χ(P) = 1:
- (a) enumerate all GL-classes (level by level, as `linear_ark_42_ladder.py` does up to 9 lines) and add the single linear condition Σ_c |c|·(−1)^{|c|−1}·x_c = 1;
- (b) impose it through the Alexander dual, whose members are the complements of non-members, which is small for near-full families;
- (c) search for a repair of round 3's family by free orbits.

Without it, rerunning round 4 can return another family that fails only at H = 1. If it is infeasible, (4, 2, 2) is proved for these subgroups. If it is feasible, verify the result with `VERIFY_CUT=35` (or the largest orbit count among the violators) and add them. A family that survives every tested H would call for the full 2-subgroup list, then a direct nonevasiveness test.
